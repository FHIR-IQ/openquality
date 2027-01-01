import { readFile } from 'node:fs/promises'
import { join } from 'node:path'
import { describe, expect, it } from 'vitest'
import { parseManifest, type Manifest } from '@openquality/core'
import { buildTables } from '../databricks/tables.js'

/**
 * The tables are what reaches a Databricks customer, so they are checked
 * against the real corpus: the published index, the manifests and the files.
 */
const ROOT = join(import.meta.dirname, '../..')
const COMMIT = '0'.repeat(40)
const read = (path: string) => readFile(join(ROOT, path), 'utf8')

describe('databricks tables', async () => {
  const tables = await buildTables(ROOT, COMMIT)
  const index = JSON.parse(await read('site/index.json'))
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

  it('hold the packages the index lists, with the same facts', () => {
    const facts = tables.packages.map((r) => ({
      id: r.id, version: r.version, kind: r.kind, title: r.title, steward: r.steward ?? 'Not stated',
      identifiers: r.identifiers, dataModel: r.data_model, collection: r.collection, path: r.path,
      level: r.level, relationship: r.relationship ?? '',
    }))
    const expected = index.packages.map((p: any) =>
      Object.fromEntries(Object.keys(facts[0]!).map((key) => [key, p[key]])))
    // The index is sorted by locale and the table by code unit.
    expect(facts).toEqual(expected.sort((a: any, b: any) => (a.id < b.id ? -1 : 1)))
    for (const r of tables.packages) {
      expect(r.modifications).toEqual(manifests.get(r.id as string)!.provenance?.modifications ?? [])
    }
  })

  it('hold the dependencies the index lists', () => {
    const key = (...parts: unknown[]) => parts.join(' ')
    const expected = index.packages.flatMap((p: any) =>
      p.dependencies.map((d: any) => key(p.id, p.version, d.id, d.version)))
    expect(expected.length).toBeGreaterThan(0)
    expect(tables.dependencies.map((r) => key(r.package_id, r.package_version, r.library_id, r.library_version)).sort())
      .toEqual(expected.sort())
  })

  it('name every value set a manifest names, and never a code', () => {
    const expected = [...manifests].flatMap(([id, m]) => (m.valueSets ?? []).map((v) => `${id} ${v.oid} ${v.url}`))
    expect(expected.length).toBeGreaterThan(0)
    expect(tables.value_set_references.map((r) => `${r.package_id} ${r.oid} ${r.url}`).sort()).toEqual(expected.sort())
    for (const row of tables.value_set_references) {
      expect(Object.keys(row)).toEqual([
        'package_id', 'package_version', 'oid', 'url', 'value_set_version',
        'license', 'rights_statement', 'notices', 'source_commit',
      ])
    }
  })

  it('end every row about a package with its license, statement and notices, verbatim', () => {
    for (const rows of [tables.packages, tables.dependencies, tables.value_set_references]) {
      for (const row of rows) {
        expect(Object.entries(row).slice(-4)).toEqual(rightsOf((row.package_id ?? row.id) as string))
      }
    }
  })
})
