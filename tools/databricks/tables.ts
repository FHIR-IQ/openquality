/**
 * The corpus as tables for Databricks: one array of rows per table, in memory.
 * Design: docs/superpowers/specs/2026-12-31-databricks-marketplace-design.md.
 *
 * Reads only files under `root`: no network and no clock, and everything is
 * sorted by code unit, so one commit always gives the same rows. Every row ends
 * with the terms of the package it came from, copied from its manifest.
 */
import { createHash } from 'node:crypto'
import { readFile } from 'node:fs/promises'
import { join } from 'node:path'
import { parse } from 'yaml'
import { listPackageFiles, parseManifest, scanContent, type Manifest } from '@openquality/core'
import { isCompared, readCase, type TestBundle } from '../../packages/runner/src/score.js'

export const TABLES = ['packages', 'files', 'test_cases', 'value_set_references', 'dependencies', 'known_issues'] as const
type TableName = (typeof TABLES)[number]
/** A value is text, a number, a list of texts, or null when there is nothing to state. */
type Row = Record<string, string | number | string[] | null>

/** What is read from site/index.json: where each package is, and its computed level. */
interface IndexedPackage {
  id: string
  path: string
  collection: string
  level: number
}

/** A knowledge entry as site/index.json lists it. */
interface IndexedEntry {
  id: string
  title: string
  type: string
  status: string
  measure?: string
  scope?: string
  measureVersion?: string
  categories: string[]
  summary: string
  reporter?: string
  page: string
  source: string
}

const byCodeUnit = (a: string, b: string): number => (a < b ? -1 : a > b ? 1 : 0)

/** Orders rows by the given columns, so that output never depends on reading order. */
function sortRows(rows: Row[], ...columns: string[]): Row[] {
  const key = (row: Row) => JSON.stringify(columns.map((c) => row[c]))
  return rows.map((row) => ({ row, key: key(row) })).sort((a, b) => byCodeUnit(a.key, b.key)).map(({ row }) => row)
}

/** The columns every row ends with. */
const terms = ({ license, rights }: Manifest, commit: string): Row => ({
  license,
  rights_statement: rights?.statement ?? null,
  notices: JSON.stringify(rights?.notices ?? []),
  source_commit: commit,
})

async function readManifest(root: string, dir: string): Promise<Manifest> {
  const parsed = parseManifest(await readFile(join(root, dir, 'openquality.yaml'), 'utf8'))
  if (!parsed.ok) throw new Error(`${dir}: ${parsed.findings.map((f) => f.message).join('; ')}`)
  return parsed.manifest
}

/** Strict, so that text which would not write back to the same bytes stops the build. */
const utf8 = new TextDecoder('utf-8', { fatal: true, ignoreBOM: true })

const DESCRIPTION = 'http://hl7.org/fhir/us/cqfmeasures/StructureDefinition/cqfm-testCaseDescription'

/** What a test Bundle says should come out, read the way the runner reads it. */
function expectation(name: string, text: string): Row {
  const bundle = JSON.parse(text) as TestBundle
  // The runner reads the first MeasureReport, and some cases hold two.
  const report = bundle.entry.find((e) => e.resource.resourceType === 'MeasureReport')?.resource
  const extensions = (report?.extension ?? []) as { url: string; valueMarkdown?: string }[]
  const description = extensions.find((e) => e.url === DESCRIPTION)?.valueMarkdown ?? null
  const read = readCase(name, bundle)
  if ('reason' in read) return { description, expected_counts: null, not_compared_reason: read.reason }
  const counts = (read.report.group ?? []).flatMap((group, i) =>
    (group.population ?? []).flatMap(({ code, count }) => {
      const population = code?.coding?.[0]?.code
      // The runner compares a count that is left out as 0.
      return isCompared(population) ? [{ group: i, population, count: count ?? 0 }] : []
    }))
  return { description, expected_counts: JSON.stringify(counts), not_compared_reason: null }
}

/** Builds every table from the repository at `root`, stating `commit` as the source of each row. */
export async function buildTables(root: string, commit: string): Promise<Record<TableName, Row[]>> {
  const index = JSON.parse(await readFile(join(root, 'site/index.json'), 'utf8')) as { packages: IndexedPackage[]; knowledge: IndexedEntry[] }
  const tables: Record<TableName, Row[]> = { packages: [], files: [], test_cases: [], value_set_references: [], dependencies: [], known_issues: [] }
  const termsOf = new Map<string, Row>()

  for (const { path: dir, collection, level } of index.packages) {
    const manifest = await readManifest(root, dir)
    const { id, version, measure, library, provenance } = manifest
    const end = terms(manifest, commit)
    termsOf.set(id, end)
    // The Marketplace listing does not describe the draft measures, so they are left out.
    if (collection.endsWith('-draft')) continue
    const pkg = { package_id: id, package_version: version }

    tables.packages.push({
      id,
      version,
      kind: library ? 'library' : 'measure',
      title: library?.name ?? measure?.title ?? null,
      steward: measure?.steward ?? null,
      identifiers: measure?.identifiers ?? [],
      data_model: manifest.dataModel ?? null,
      collection,
      path: dir,
      level,
      upstream: provenance?.upstream ?? null,
      upstream_ref: provenance?.ref ?? null,
      relationship: provenance?.relationship ?? null,
      modifications: provenance?.modifications ?? [],
      ...end,
    })
    for (const { oid, url } of manifest.valueSets ?? []) {
      // A canonical URL names a version after "|".
      tables.value_set_references.push({ ...pkg, oid: oid ?? null, url: url ?? null, value_set_version: url?.split('|')[1] ?? null, ...end })
    }
    for (const dependency of manifest.dependencies ?? []) {
      tables.dependencies.push({ ...pkg, library_id: dependency.id, library_version: dependency.version, ...end })
    }
    const types = new Map(manifest.artifacts.map((a) => [a.path, a.type]))
    for (const path of await listPackageFiles(join(root, dir))) {
      const bytes = await readFile(join(root, dir, path))
      const text = utf8.decode(bytes)
      const testCase = /^tests\/([^/]+)\.json$/.exec(path)?.[1]
      if (testCase !== undefined) {
        tables.test_cases.push({ ...pkg, case_name: testCase, ...expectation(testCase, text), bundle: text, ...end })
      } else {
        const sha256 = createHash('sha256').update(bytes).digest('hex')
        tables.files.push({ ...pkg, path, type: types.get(path) ?? null, text, sha256, ...end })
      }
    }
  }

  for (const entry of index.knowledge) {
    const end = entry.scope ? { license: null, rights_statement: null, notices: null, source_commit: commit } : termsOf.get(entry.measure ?? '')
    // Without this, content about a measure could leave here without its notice.
    if (!end) throw new Error(`${entry.source} names neither a scope nor a measure in site/index.json`)
    // Knowledge entries are not packages, so validation never scanned them.
    const text = utf8.decode(await readFile(join(root, entry.source)))
    const reject = (content: string) => scanContent(entry.source, content).find((f) => f.severity === 'error')
    const rejected = reject(text)
    // The title and summary are given even when the text is withheld.
    const kept = reject(`${entry.title}\n${entry.summary}`)
    if (kept) throw new Error(`${entry.source}: title or summary: ${kept.message}`)
    tables.known_issues.push({
      id: entry.id,
      title: entry.title,
      type: entry.type,
      status: entry.status,
      measure_id: entry.measure || null,
      measure_version: entry.measureVersion ?? null,
      scope: entry.scope ?? null,
      categories: entry.categories,
      summary: entry.summary,
      text: rejected ? null : text,
      text_withheld_reason: rejected?.message ?? null,
      reporter: entry.reporter ?? null,
      page: entry.page,
      ...end,
    })
  }

  return {
    packages: sortRows(tables.packages, 'id', 'version'),
    files: sortRows(tables.files, 'package_id', 'package_version', 'path'),
    test_cases: sortRows(tables.test_cases, 'package_id', 'package_version', 'case_name'),
    value_set_references: sortRows(tables.value_set_references, 'package_id', 'package_version', 'oid', 'url'),
    dependencies: sortRows(tables.dependencies, 'package_id', 'package_version', 'library_id', 'library_version'),
    known_issues: sortRows(tables.known_issues, 'id'),
  }
}

/** Newline-delimited JSON, one row per line. */
export const serialize = (rows: Row[]): string => rows.map((row) => `${JSON.stringify(row)}\n`).join('')

interface TableComment {
  comment: string
  columns: Record<string, string>
}

/** The comment for each table and column, from databricks/ontology.yaml. */
export async function buildComments(root: string): Promise<Record<string, TableComment>> {
  const ontology = parse(await readFile(join(root, 'databricks/ontology.yaml'), 'utf8')) as {
    shared_columns: Record<string, string>
    tables: Record<string, { definition: string; columns: Record<string, string> }>
  }
  return Object.fromEntries(Object.entries(ontology.tables).map(([name, { definition, columns }]) =>
    [name, { comment: definition, columns: { ...ontology.shared_columns, ...columns } }]))
}
