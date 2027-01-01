import { createHash } from 'node:crypto'
import { readFile, readdir } from 'node:fs/promises'
import { join } from 'node:path'
import { describe, expect, it } from 'vitest'
import { parse } from 'yaml'
import { parseManifest, scanContent, type Manifest } from '@openquality/core'
import { readCase } from '../../packages/runner/src/score.js'
import { TABLES, buildComments, buildTables, serialize } from '../databricks/tables.js'

/**
 * The tables are what reaches a Databricks customer, so they are checked
 * against the real corpus: the manifests and the files of every package the
 * published index lists. The index is not compared with the disk here. A pull
 * request may add a package without regenerating it, and CI checks it on main.
 */
const ROOT = join(import.meta.dirname, '../..')
const COMMIT = '0'.repeat(40)
const read = (path: string) => readFile(join(ROOT, path), 'utf8')

describe('databricks tables', async () => {
  const tables = await buildTables(ROOT, COMMIT)
  const index = JSON.parse(await read('site/index.json'))
  const listed = index.packages.length
  index.packages = index.packages.filter((p: any) => p.collection !== 'cms-fhir-2027-draft')
  const manifests = new Map<string, Manifest>()
  for (const { id, manifest } of index.packages) {
    const parsed = parseManifest(await read(manifest))
    if (!parsed.ok) throw new Error(parsed.findings[0]!.message)
    manifests.set(id, parsed.manifest)
  }
  /** The four columns every row must end with, for a row about this package. */
  const rightsOf = (id: string) => {
    const { license, rights } = manifests.get(id)!
    return [
      ['license', license],
      ['rights_statement', rights?.statement ?? null],
      ['notices', JSON.stringify(rights?.notices ?? [])],
      ['source_commit', COMMIT],
    ]
  }

  it('leave the drafts out', () => {
    expect(listed - index.packages.length).toBe(13)
    expect(tables.packages.some((r) => (r.id as string).startsWith('cms-2027-draft/'))).toBe(false)
  })

  it('hold the packages the index lists, with the facts their manifests state', () => {
    const expected = index.packages.map(({ id, collection, path, level }: any) => {
      const { version, measure, library, dataModel, provenance } = manifests.get(id)!
      return {
        id, version, kind: library ? 'library' : 'measure', title: (library?.name ?? measure?.title) ?? null,
        steward: measure?.steward ?? null, identifiers: measure?.identifiers ?? [], data_model: dataModel ?? null,
        collection, path, level,
        upstream: provenance?.upstream ?? null, upstream_ref: provenance?.ref ?? null,
        relationship: provenance?.relationship ?? null, modifications: provenance?.modifications ?? [],
      }
    })
    // The index is sorted by locale and the table by code unit.
    expect(tables.packages.map((r) => Object.fromEntries(Object.entries(r).slice(0, -4))))
      .toEqual(expected.sort((a: any, b: any) => (a.id < b.id ? -1 : 1)))
    expect(tables.packages.some((r) => r.upstream !== null && r.upstream_ref !== null)).toBe(true)
  })

  it('name the version of the package in every row about one', () => {
    for (const rows of [tables.files, tables.test_cases, tables.value_set_references, tables.dependencies]) {
      for (const r of rows) expect(r.package_version).toBe(manifests.get(r.package_id as string)!.version)
    }
  })

  it('hold the dependencies the manifests list', () => {
    const key = (...parts: unknown[]) => parts.join(' ')
    const expected = [...manifests].flatMap(([id, m]) =>
      (m.dependencies ?? []).map((d) => key(id, m.version, d.id, d.version)))
    expect(expected.length).toBeGreaterThan(0)
    expect(tables.dependencies.map((r) => key(r.package_id, r.package_version, r.library_id, r.library_version)).sort())
      .toEqual(expected.sort())
  })

  it('name every value set a manifest names, and never a code', () => {
    const expected = [...manifests].flatMap(([id, m]) => (m.valueSets ?? []).map((v) => `${id} ${v.oid} ${v.url}`))
    expect(expected.length).toBeGreaterThan(0)
    expect(tables.value_set_references.map((r) => `${r.package_id} ${r.oid} ${r.url}`).sort()).toEqual(expected.sort())
    for (const row of tables.value_set_references) {
      expect(row.value_set_version).toBe(/\|(.+)$/.exec(row.url as string ?? '')?.[1] ?? null)
      expect(Object.keys(row)).toEqual([
        'package_id', 'package_version', 'oid', 'url', 'value_set_version',
        'license', 'rights_statement', 'notices', 'source_commit',
      ])
    }
  })

  it('hold every file on disk once, byte for byte', async () => {
    const onDisk = new Map<string, Buffer>()
    for (const { path: dir } of index.packages) {
      for (const entry of await readdir(join(ROOT, dir), { withFileTypes: true, recursive: true })) {
        const path = join(entry.parentPath, entry.name).slice(ROOT.length + 1)
        if (!entry.isFile() || entry.name === '.DS_Store') continue
        onDisk.set(path, await readFile(join(ROOT, path)))
      }
    }
    const pathOf = new Map(tables.packages.map((r) => [r.id, r.path]))
    const rows = [
      ...tables.files.map((r) => ({ path: `${pathOf.get(r.package_id!)}/${r.path}`, text: r.text as string, sha256: r.sha256 })),
      ...tables.test_cases.map((r) => ({ path: `${pathOf.get(r.package_id!)}/tests/${r.case_name}.json`, text: r.bundle as string, sha256: undefined })),
    ]
    expect(rows.map((r) => r.path).sort()).toEqual([...onDisk.keys()].sort())
    for (const { path, text, sha256 } of rows) {
      const bytes = onDisk.get(path)!
      if (!Buffer.from(text, 'utf8').equals(bytes)) throw new Error(`${path} differs from the file on disk`)
      if (sha256 !== undefined) expect(sha256, path).toBe(createHash('sha256').update(bytes).digest('hex'))
    }
  }, 60_000)

  it('give each file the type its manifest declares', () => {
    const declared = [...manifests].flatMap(([id, m]) => m.artifacts.map((a) => `${id} ${a.path} ${a.type}`))
    const typed = tables.files.filter((r) => r.type !== null).map((r) => `${r.package_id} ${r.path} ${r.type}`)
    expect(typed.sort()).toEqual(declared.sort())
  })

  it('state the counts the test runner would compare, or why there are none', () => {
    for (const row of tables.test_cases) {
      const bundle = JSON.parse(row.bundle as string)
      const first = bundle.entry.find((e: any) => e.resource.resourceType === 'MeasureReport')?.resource
      const described = first?.extension?.find((e: any) => e.url.endsWith('/cqfm-testCaseDescription'))
      expect(row.description, row.case_name as string).toBe(described?.valueMarkdown ?? null)
      const read = readCase(row.case_name as string, bundle)
      const counts = JSON.parse(row.expected_counts as string)
      if ('reason' in read) {
        expect([counts, row.not_compared_reason]).toEqual([null, read.reason])
        continue
      }
      const stated = read.report.group!.flatMap((g, group) =>
        g.population!.map((p) => ({ group, population: p.code!.coding![0]!.code!, count: p.count })))
      expect(counts, row.case_name as string).toEqual(stated.filter((p) => !p.population.endsWith('-observation')))
      expect(row.not_compared_reason).toBeNull()
    }
    const hospice = tables.test_cases.find((r) => r.case_name === 'DENEXFail-65yoInNursingHomeOnDec31OfMP')!
    expect(hospice.description).toMatch(/^Patient 65 years, 11 months & 30 days old/)
    expect(JSON.parse(hospice.expected_counts as string)).toEqual([
      { group: 0, population: 'initial-population', count: 1 },
      { group: 0, population: 'denominator', count: 1 },
      { group: 0, population: 'denominator-exclusion', count: 0 },
      { group: 0, population: 'numerator', count: 0 },
    ])
  }, 60_000)

  it('hold every knowledge entry the index lists, with the terms of the measure it is about', async () => {
    const facts = tables.known_issues.map((r) => ({
      id: r.id, title: r.title, type: r.type, status: r.status, scope: r.scope ?? undefined,
      measure: r.measure_id ?? undefined, measureVersion: r.measure_version ?? undefined,
      categories: r.categories, summary: r.summary, reporter: r.reporter ?? undefined, page: r.page,
    }))
    const expected = index.knowledge.map((k: any) =>
      Object.fromEntries(Object.keys(facts[0]!).map((key) => [key, k[key]])))
    expect(facts).toEqual(expected.sort((a: any, b: any) => (a.id < b.id ? -1 : 1)))

    const sources = new Map<string, string>(index.knowledge.map((k: any) => [k.id, k.source]))
    for (const row of tables.known_issues) {
      const text = await read(sources.get(row.id as string)!)
      const rejected = scanContent(row.id as string, text).find((f) => f.severity === 'error')
      expect([row.text, row.text_withheld_reason]).toEqual(rejected ? [null, rejected.message] : [text, null])
      const end = row.measure_id === null
        ? [['license', null], ['rights_statement', null], ['notices', null], ['source_commit', COMMIT]]
        : rightsOf(row.measure_id as string)
      expect(Object.entries(row).slice(-4), row.id as string).toEqual(end)
    }
    // This entry shows a CPT code with display text, which the scanner rejects even though the text is made up.
    expect(tables.known_issues.filter((r) => r.text === null).map((r) => r.id)).toEqual(['corpus-2026-007'])
    expect(JSON.stringify(tables.known_issues)).not.toContain('licensed wording, removed here')
    // Both kinds are present, so neither branch above passes by being empty.
    expect(tables.known_issues.some((r) => r.measure_id === null)).toBe(true)
    expect(tables.known_issues.some((r) => (r.notices as string | null)?.includes('NCQA holds a copyright'))).toBe(true)
  })

  it('hold nothing the content scanner rejects', () => {
    const errors = [
      ...tables.files.map((r) => [`${r.package_id} ${r.path}`, r.text] as const),
      ...tables.test_cases.map((r) => [`${r.package_id} ${r.case_name}`, r.bundle] as const),
      ...tables.known_issues.map((r) => [r.id, `${r.title}\n${r.summary}\n${r.text ?? ''}`] as const),
    ].flatMap(([name, text]) => scanContent(name as string, text as string).filter((f) => f.severity === 'error'))
    expect(errors).toEqual([])
  }, 300_000)

  it('end every row about a package with its license, statement and notices, verbatim', () => {
    for (const rows of [tables.packages, tables.dependencies, tables.value_set_references, tables.files, tables.test_cases]) {
      for (const row of rows) {
        expect(Object.entries(row).slice(-4)).toEqual(rightsOf((row.package_id ?? row.id) as string))
      }
    }
  })

  it('have a definition for every table and column, and none for a column that does not exist', async () => {
    const comments = await buildComments(ROOT)
    expect(Object.keys(comments).sort()).toEqual([...TABLES].sort())
    for (const name of TABLES) {
      const { comment, columns } = comments[name]
      expect(comment).toMatch(/\.$/)
      for (const definition of Object.values(columns)) expect(definition).toMatch(/\.$/)
      for (const row of tables[name]) expect(Object.keys(row).sort(), name).toEqual(Object.keys(columns).sort())
    }
  })

  it('rest on concepts that only relate to other defined concepts', async () => {
    const { concepts } = parse(await read('databricks/ontology.yaml'))
    for (const { definition, relations = [] } of Object.values<any>(concepts)) {
      expect(definition).toMatch(/\.$/)
      for (const { object } of relations) expect(Object.keys(concepts)).toContain(object)
    }
  })

  it('are sorted, whatever order the files were read in', () => {
    const order = {
      packages: ['id'], files: ['package_id', 'path'], test_cases: ['package_id', 'case_name'],
      value_set_references: ['package_id', 'oid'], dependencies: ['package_id', 'library_id'], known_issues: ['id'],
    }
    for (const name of TABLES) {
      const keys = tables[name].map((r) => JSON.stringify(order[name].map((column) => r[column])))
      expect(keys, name).toEqual([...keys].sort())
    }
  })

  it('give the same bytes for the same commit, one JSON object per line', async () => {
    const again = await buildTables(ROOT, COMMIT)
    for (const name of TABLES) {
      const text = serialize(tables[name])
      expect(serialize(again[name]) === text, name).toBe(true)
      expect(text.endsWith('\n')).toBe(true)
      expect(text.trimEnd().split('\n').map((line) => JSON.parse(line))).toEqual(tables[name])
    }
  }, 60_000)
})
