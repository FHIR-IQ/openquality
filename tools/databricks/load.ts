/**
 * Puts the tables into Databricks and checks them there. It reaches Databricks
 * only through the Workspace it is given, so it is tested without one.
 */
import { createHash } from 'node:crypto'

/** Never shared. Every load goes here first, whatever branch it comes from. */
export const STAGING = 'openquality.staging'
/** What customers read, once SHARE is listed. */
export const LIVE = 'openquality.measures'
export const SHARE = 'openquality-measures'
export const VOLUME = '/Volumes/openquality/staging/load'

/** Every column is text unless it is named here. */
const TYPES: Record<string, string> = {
  level: 'INT',
  identifiers: 'ARRAY<STRING>',
  modifications: 'ARRAY<STRING>',
  categories: 'ARRAY<STRING>',
}

const quoted = (text: string): string => `'${text.replace(/\\/g, '\\\\').replace(/'/g, "\\'")}'`

/** Databricks shares a table without its history only when this is off. */
const PROPERTIES = 'TBLPROPERTIES (delta.enableDeletionVectors = false)'

/**
 * Types are declared: a column that is null in every row has none to infer. A row that
 * does not fit stops the load.
 */
export function loadStatement(table: string, columns: string[]): string {
  const schema = columns.map((c) => `\`${c}\` ${TYPES[c] ?? 'STRING'}`).join(', ')
  return (
    `CREATE OR REPLACE TABLE ${STAGING}.${table} ${PROPERTIES} AS SELECT ${columns.map((c) => `\`${c}\``).join(', ')} ` +
    `FROM read_files('${VOLUME}/${table}.jsonl', format => 'json', mode => 'FAILFAST', schema => ${quoted(schema)})`
  )
}

export interface Comments {
  comment: string
  columns: Record<string, string>
}

export function commentStatements(schema: string, table: string, { comment, columns }: Comments): string[] {
  const changes = Object.entries(columns).map(([column, text]) => `\`${column}\` COMMENT ${quoted(text)}`)
  return [
    `COMMENT ON TABLE ${schema}.${table} IS ${quoted(comment)}`,
    `ALTER TABLE ${schema}.${table} ALTER COLUMN ${changes.join(', ')}`,
  ]
}

const sha256 = (text: string): string => createHash('sha256').update(text).digest('hex')
const NULL = '<null>'

/** One hash over every value of every row, whatever order the rows are in. */
export function digest(rows: Record<string, unknown>[], columns: string[]): string {
  const text = (value: unknown) =>
    value === null ? NULL : Array.isArray(value) ? value.map((v) => sha256(String(v))).join(',') : String(value)
  return sha256(rows.map((row) => sha256(columns.map((c) => sha256(text(row[c]))).join('|'))).sort().join('|'))
}

/** The same row count and hash, worked out by Databricks from the loaded table. */
export function digestStatement(schema: string, table: string, columns: string[]): string {
  const text = (c: string) =>
    TYPES[c]?.startsWith('ARRAY')
      ? `array_join(transform(\`${c}\`, v -> sha2(v, 256)), ',')`
      : `CAST(\`${c}\` AS STRING)`
  const row = columns.map((c) => `sha2(coalesce(${text(c)}, '${NULL}'), 256)`).join(', ')
  return (
    `SELECT count(*), sha2(array_join(sort_array(collect_list(sha2(concat_ws('|', ${row}), 256))), '|'), 256) ` +
    `FROM ${schema}.${table}`
  )
}

/** The table's comment in a row with no column name, then each column's. */
function commentsStatement(schema: string, table: string): string {
  const [catalog, name] = schema.split('.')
  const from = (view: string) => `FROM ${catalog}.information_schema.${view} WHERE table_schema = '${name}' AND table_name = '${table}'`
  return `SELECT '', comment ${from('tables')} UNION ALL SELECT column_name, comment ${from('columns')}`
}

export interface Table {
  name: string
  rows: Record<string, unknown>[]
  columns: string[]
  comments: Comments
}

/** One object in a share, as `databricks shares get` lists it. */
export interface SharedObject {
  name: string
  data_object_type: string
  history_data_sharing_status?: string
}

export interface Workspace {
  sql(statement: string): Promise<(string | null)[][]>
  upload(table: string): Promise<void>
  /** What the share holds now. Empty when it does not exist yet. */
  shared(): Promise<SharedObject[]>
}

/** Reads a table back: Databricks can accept a value and drop it silently. */
async function check(schema: string, { name, rows, columns, comments }: Table, { sql }: Workspace): Promise<void> {
  const [found] = await sql(digestStatement(schema, name, columns))
  if (Number(found?.[0]) !== rows.length || found?.[1] !== digest(rows, columns)) {
    throw new Error(`${schema}.${name}: the loaded rows differ from the built ones`)
  }
  const arrived = new Map((await sql(commentsStatement(schema, name))).map(([column, text]) => [column, text]))
  const wanted = Object.entries({ '': comments.comment, ...comments.columns })
  const lost = wanted.filter(([column, text]) => arrived.get(column) !== text).map(([column]) => column || 'the table')
  if (lost.length > 0) throw new Error(`${schema}.${name}: the comment did not arrive on ${lost.join(', ')}`)
}

/** Loads every table into the private staging schema and checks it there. */
export async function stage(tables: Table[], workspace: Workspace): Promise<void> {
  await workspace.sql(`CREATE SCHEMA IF NOT EXISTS ${STAGING}`)
  await workspace.sql(`CREATE VOLUME IF NOT EXISTS ${STAGING}.load`)
  for (const table of tables) {
    await workspace.upload(table.name)
    await workspace.sql(loadStatement(table.name, table.columns))
    for (const statement of commentStatements(STAGING, table.name, table.comments)) await workspace.sql(statement)
    await check(STAGING, table, workspace)
  }
}

/** Objects that should not be in the share as they are. */
function shareProblems(objects: SharedObject[], tables: Table[]): string[] {
  const expected = new Set(tables.map(({ name }) => `${LIVE}.${name}`))
  return objects.flatMap((o) => {
    if (o.data_object_type !== 'TABLE' || !expected.has(o.name)) return [`${o.name} should not be in the share`]
    // With history, a row taken down could still be read from an older version.
    return o.history_data_sharing_status === 'DISABLED' ? [] : [`${o.name} is not shared without history`]
  })
}

/**
 * Replaces the live tables with the staged ones and shares them. A table's rows
 * change in one step and its comments follow, but the set does not change at once:
 * if this stops half way, run it again.
 */
export async function publish(tables: Table[], workspace: Workspace): Promise<void> {
  const stopOn = (problems: string[]) => {
    if (problems.length > 0) throw new Error(problems.join('\n'))
  }
  const before = await workspace.shared()
  stopOn(shareProblems(before, tables))
  await stage(tables, workspace)
  await workspace.sql(`CREATE SCHEMA IF NOT EXISTS ${LIVE}`)
  for (const table of tables) {
    await workspace.sql(`CREATE OR REPLACE TABLE ${LIVE}.${table.name} DEEP CLONE ${STAGING}.${table.name} ${PROPERTIES}`)
    // A clone keeps the column comments and loses the table's own.
    for (const statement of commentStatements(LIVE, table.name, table.comments)) await workspace.sql(statement)
    await check(LIVE, table, workspace)
  }
  await workspace.sql(`CREATE SHARE IF NOT EXISTS \`${SHARE}\``)
  for (const { name } of tables) {
    if (before.some((o) => o.name === `${LIVE}.${name}`)) continue
    await workspace.sql(`ALTER SHARE \`${SHARE}\` ADD TABLE ${LIVE}.${name} WITHOUT HISTORY`)
  }
  const after = await workspace.shared()
  const missing = tables.filter(({ name }) => !after.some((o) => o.name === `${LIVE}.${name}`))
  stopOn([...shareProblems(after, tables), ...missing.map(({ name }) => `${LIVE}.${name} is missing from the share`)])
}

/** Why this commit may not be published, or null. `git` throws when a command fails. */
export function publishProblem(git: (...args: string[]) => string): string | null {
  git('fetch', '--quiet', 'origin', 'main')
  const head = git('rev-parse', 'HEAD').trim()
  try {
    git('merge-base', '--is-ancestor', head, 'origin/main')
    return null
  } catch {
    return `${head} is not on origin/main, so customers must not read it.`
  }
}
