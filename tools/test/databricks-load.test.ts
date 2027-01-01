import { describe, expect, it } from 'vitest'
import { LIVE, SHARE, STAGING, commentStatements, digest, digestStatement, loadStatement, publish, publishProblem, stage, type SharedObject, type Table, type Workspace } from '../databricks/load.js'

describe('loading the tables into Databricks', () => {
  it('declares every type, so a column that is always null is still text', () => {
    const sql = loadStatement('packages', ['id', 'level', 'identifiers'])
    expect(sql).toContain("schema => '`id` STRING, `level` INT, `identifiers` ARRAY<STRING>'")
    expect(sql).toContain("mode => 'FAILFAST'")
    expect(sql).toContain('delta.enableDeletionVectors = false')
  })

  it('keeps quotes and backslashes in a comment from ending the text', () => {
    const [table, columns] = commentStatements(STAGING, 'files', { comment: "a file's \\ path", columns: { path: "it's" } })
    expect(table).toBe("COMMENT ON TABLE openquality.staging.files IS 'a file\\'s \\\\ path'")
    expect(columns).toContain("`path` COMMENT 'it\\'s'")
  })

  it('has a digest that ignores row order and sees any change', () => {
    const rows = [{ a: 'x', b: ['1', '2'] }, { a: null, b: [] }]
    const same = digest([...rows].reverse(), ['a', 'b'])
    expect(digest(rows, ['a', 'b'])).toBe(same)
    for (const changed of [[{ a: 'x', b: ['12'] }, rows[1]!], [{ a: 'x', b: ['1,2'] }, rows[1]!], [rows[0]!, { a: '', b: [] }], [rows[0]!]]) {
      expect(digest(changed, ['a', 'b'])).not.toBe(same)
    }
  })

  it('asks Databricks for a digest over every column', () => {
    const sql = digestStatement(LIVE, 'packages', ['id', 'level', 'identifiers'])
    for (const column of ['`id`', '`level`', '`identifiers`']) expect(sql).toContain(column)
  })
})

const table = (name: string): Table => ({
  name,
  rows: [{ id: name, source_commit: 'c1' }],
  columns: ['id', 'source_commit'],
  comments: { comment: `about ${name}`, columns: { id: 'its id', source_commit: 'its commit' } },
})
const TABLES = [table('packages'), table('files')]
const shared = (name: string, over: Partial<SharedObject> = {}): SharedObject =>
  ({ name: `${LIVE}.${name}`, data_object_type: 'TABLE', history_data_sharing_status: 'DISABLED', ...over })

/** A Databricks that does what it is told, except what `broken` changes. */
function fake(options: { share?: SharedObject[]; broken?: (statement: string) => (string | null)[][] | undefined; drops?: string } = {}) {
  const ran: string[] = []
  const share = [...(options.share ?? [])]
  const workspace: Workspace = {
    upload: async (name) => void ran.push(`upload ${name}`),
    shared: async () => [...share],
    sql: async (statement) => {
      ran.push(statement)
      const broken = options.broken?.(statement)
      if (broken) return broken
      const added = /ADD TABLE \S+\.(\w+) WITHOUT HISTORY/.exec(statement)?.[1]
      if (added && added !== options.drops) share.push(shared(added))
      const found = TABLES.find(({ name }) => statement.endsWith(`.${name}`) || statement.endsWith(`table_name = '${name}'`))
      if (statement.startsWith('SELECT count') && found) return [[String(found.rows.length), digest(found.rows, found.columns)]]
      if (statement.startsWith("SELECT ''") && found) return [['', found.comments.comment], ...Object.entries(found.comments.columns)]
      return []
    },
  }
  return { ran, workspace }
}
const touchesCustomers = (statement: string) => statement.includes(SHARE) || (statement.includes(LIVE) && !statement.startsWith('SELECT'))

describe('publishing to customers', () => {
  it('stages without touching anything customers read', async () => {
    const { ran, workspace } = fake()
    await stage(TABLES, workspace)
    for (const t of ['packages', 'files']) {
      expect(ran.indexOf(`upload ${t}`)).toBeGreaterThan(-1)
      expect(ran.indexOf(`upload ${t}`)).toBeLessThan(ran.findIndex((s) => s.includes(`${STAGING}.${t} TBLPROPERTIES`)))
      expect(ran).toContain(`COMMENT ON TABLE ${STAGING}.${t} IS 'about ${t}'`)
    }
    expect(ran.filter(touchesCustomers)).toEqual([])
  })

  it('shares every table without history', async () => {
    const { ran, workspace } = fake()
    await publish(TABLES, workspace)
    expect(ran.filter((s) => s.startsWith('ALTER SHARE'))).toHaveLength(2)
    expect(await workspace.shared()).toEqual([shared('packages'), shared('files')])
  })

  it('replaces each live table with its own staged one, and leaves the share alone the second time', async () => {
    const { ran, workspace } = fake({ share: [shared('packages'), shared('files')] })
    await publish(TABLES, workspace)
    expect(ran.filter((s) => s.includes('DEEP CLONE'))).toEqual(
      ['packages', 'files'].map((t) => `CREATE OR REPLACE TABLE ${LIVE}.${t} DEEP CLONE ${STAGING}.${t} TBLPROPERTIES (delta.enableDeletionVectors = false)`),
    )
    for (const t of ['packages', 'files']) expect(ran).toContain(`COMMENT ON TABLE ${LIVE}.${t} IS 'about ${t}'`)
    expect(ran.filter((s) => s.startsWith('ALTER SHARE'))).toEqual([])
  })

  it('changes nothing customers read until every staged table is checked', async () => {
    const wrong = {
      rows: (s: string) => (s.startsWith('SELECT count') && s.endsWith(`${STAGING}.files`) ? [['1', 'other']] : undefined),
      'table comment': (s: string) => (s.startsWith("SELECT ''") && s.endsWith("'files'") ? [['id', 'its id'], ['source_commit', 'its commit']] : undefined),
      'column comment': (s: string) => (s.startsWith("SELECT ''") && s.endsWith("'files'") ? [['', 'about files'], ['id', 'its id']] : undefined),
    }
    for (const broken of Object.values(wrong)) {
      const { ran, workspace } = fake({ broken })
      await expect(publish(TABLES, workspace)).rejects.toThrow('files')
      expect(ran.filter(touchesCustomers)).toEqual([])
    }
  })

  it('stops before any change when the share holds something it should not', async () => {
    for (const object of [shared('old'), shared('files', { data_object_type: 'VIEW' }), shared('files', { history_data_sharing_status: 'ENABLED' })]) {
      const { ran, workspace } = fake({ share: [object] })
      await expect(publish(TABLES, workspace)).rejects.toThrow(object.name)
      expect(ran).toEqual([])
    }
  })

  it('notices a live table that differs, or a table the share did not take', async () => {
    const broken = (s: string) => (s.startsWith('SELECT count') && s.endsWith(`${LIVE}.files`) ? [['0', '']] : undefined)
    await expect(publish(TABLES, fake({ broken }).workspace)).rejects.toThrow(`${LIVE}.files`)
    await expect(publish(TABLES, fake({ drops: 'files' }).workspace)).rejects.toThrow('missing from the share')
  })

  it('reads the share again at the end, and reports what should not be there', async () => {
    const { workspace } = fake()
    const { shared: read } = workspace
    let reads = 0
    workspace.shared = async () => [...(await read()), ...(++reads > 1 ? [shared('old')] : [])]
    await expect(publish(TABLES, workspace)).rejects.toThrow('old should not be in the share')
  })

  it('refuses a commit that is not on main', () => {
    const asked: string[] = []
    const git = (merged: boolean) => (...args: string[]) => {
      asked.push(args.join(' '))
      if (args[0] === 'merge-base' && !merged) throw new Error('exit 1')
      return args[0] === 'rev-parse' ? 'abc\n' : ''
    }
    expect(publishProblem(git(true))).toBeNull()
    // The order of the two commits matters: swapped, an unmerged commit would pass.
    expect(asked).toEqual(['fetch --quiet origin main', 'rev-parse HEAD', 'merge-base --is-ancestor abc origin/main'])
    expect(publishProblem(git(false))).toContain('abc is not on origin/main')
  })
})
