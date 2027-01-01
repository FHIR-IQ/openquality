import { PGlite } from '@electric-sql/pglite'
import { DuckDBInstance } from '@duckdb/node-api'
import { readFile, readdir } from 'node:fs/promises'
import { join } from 'node:path'
import { parseManifest } from '@openquality/core'
import { TESTS_DIR, type PackageResult } from './package.js'
import { emptyDeck, isCompared, readCase, type Difference, type TestBundle, type TestCase } from './score.js'
import { resolveValueSets, type ExpandedValueSet } from './valuesets.js'
import { columnsOf, runView, type Row, type ViewDefinition } from './views.js'

/**
 * Runs a measure written as SQL on FHIR: ViewDefinitions that turn FHIR
 * resources into tables, and one SQL query over them. The query declares what it
 * depends on with the annotations of the SQL on FHIR SQLQuery profile, and
 * value sets reach it as tables of codes, as that specification describes.
 *
 * The same text is run in every engine here, so a query that needs one
 * engine's dialect fails.
 */

export interface SqlQuery {
  /** The query text without its comments. */
  text: string
  parameters: { name: string; type: string }[]
  /** Canonical URL of each ViewDefinition or ValueSet, and the table name the query uses for it. */
  dependencies: { url: string; label: string }[]
}

const IDENTIFIER = /^[A-Za-z_][A-Za-z0-9_]*$/

export function parseSqlQuery(source: string): SqlQuery {
  const query: SqlQuery = { text: source, parameters: [], dependencies: [] }
  for (const [, key, value] of source.matchAll(/^\s*(?:--)?\s*@(\w+):\s*(.+?)\s*$/gm)) {
    if (key === 'param') {
      const [name, type] = value.split(/\s+/)
      if (!IDENTIFIER.test(name)) throw new Error(`${name} is not a parameter name`)
      query.parameters.push({ name, type })
    } else if (key === 'relatedDependency') {
      const [url, label] = value.split(/\s+as\s+/)
      if (!label || !IDENTIFIER.test(label)) throw new Error(`the dependency ${url} needs a label that is a table name`)
      query.dependencies.push({ url, label })
    }
  }
  query.text = source.replace(/\/\*[\s\S]*?\*\//g, '').replace(/^\s*--.*$/gm, '').trim().replace(/;$/, '')
  return query
}

/** One table to load: every value is written as text and cast by the engine to the column's type. */
export interface Table { name: string; columns: { name: string; type: string }[]; rows: Row[] }

/** Dates stay text, as FHIR allows partial ones. The query says how it reads them. */
const SQL_TYPES: Record<string, string> = {
  boolean: 'BOOLEAN', integer: 'BIGINT', positiveInt: 'BIGINT', unsignedInt: 'BIGINT', integer64: 'BIGINT', decimal: 'DOUBLE PRECISION',
}

const quote = (value: unknown): string => {
  if (value === null || value === undefined) return 'NULL'
  return `'${(typeof value === 'object' ? JSON.stringify(value) : String(value)).replaceAll("'", "''")}'`
}

function viewTable(view: ViewDefinition, label: string, resources: { resourceType?: string }[]): Table {
  return {
    name: label,
    columns: columnsOf(view.select).map(({ name, type, collection }) => ({ name, type: (!collection && type && SQL_TYPES[type]) || 'VARCHAR' })),
    rows: runView(view, resources),
  }
}

function valueSetTable(valueSet: ExpandedValueSet, label: string): Table {
  const rows: Row[] = []
  const visit = (codes: any[]) => {
    for (const { system, version, code, display, inactive, abstract, contains } of codes) {
      if (code && !abstract) rows.push({ system, version, code, display, inactive })
      if (contains) visit(contains)
    }
  }
  visit((valueSet.expansion?.contains as any[]) ?? [])
  if (rows.length === 0) {
    for (const { system, version, concept } of (valueSet.compose?.include as any[]) ?? []) {
      for (const { code, display } of concept ?? []) rows.push({ system, version, code, display })
    }
  }
  const text = ['system', 'version', 'code', 'display'].map((name) => ({ name, type: 'VARCHAR' }))
  return { name: label, columns: [...text, { name: 'inactive', type: 'BOOLEAN' }], rows }
}

function* loadStatements({ name, columns, rows }: Table): Generator<string> {
  yield `CREATE TABLE ${name} (${columns.map((c) => `"${c.name}" ${c.type}`).join(', ')})`
  for (let i = 0; i < rows.length; i += 500) {
    const values = rows.slice(i, i + 500).map((row) => `(${columns.map((c) => quote(row[c.name])).join(', ')})`)
    yield `INSERT INTO ${name} VALUES ${values.join(', ')}`
  }
}

/** Gives each named parameter a numbered placeholder, cast to its type, and the values in that order. */
function bind({ text, parameters }: SqlQuery, values: Record<string, string>): { sql: string; values: string[] } {
  const used: string[] = []
  const sql = parameters.reduce((sql, { name, type }) => {
    const value = values[name]
    if (value === undefined) throw new Error(`the query asks for a parameter this runner does not supply: ${name}`)
    const named = new RegExp(`(?<![:\\w]):${name}\\b`, 'g')
    if (sql.search(named) < 0) return sql
    used.push(type === 'date' ? value.slice(0, 10) : value.replace('T', ' '))
    return sql.replace(named, `CAST($$${used.length} AS ${type === 'date' ? 'DATE' : 'TIMESTAMP'})`)
  }, text)
  return { sql, values: used }
}

export interface SqlEngine {
  name: string
  /** Loads the tables into a new empty database in UTC, then returns the rows of the query. */
  run(tables: Table[], query: string, values?: string[]): Promise<Row[]>
}

export const duckdb: SqlEngine = {
  name: 'DuckDB',
  async run(tables, query, values = []) {
    const statements = tables.flatMap((t) => [...loadStatements(t)])
    const instance = await DuckDBInstance.create(':memory:')
    const connection = await instance.connect()
    try {
      await connection.run("SET TimeZone = 'UTC'")
      for (const statement of statements) await connection.run(statement)
      return (await connection.runAndReadAll(query, values)).getRowObjects() as Row[]
    } finally {
      connection.closeSync()
      instance.closeSync()
    }
  },
}

export const postgres: SqlEngine = {
  name: 'PostgreSQL',
  async run(tables, query, values = []) {
    const statements = tables.flatMap((t) => [...loadStatements(t)])
    const database = new PGlite()
    try {
      await database.exec("SET TIME ZONE 'UTC'")
      for (const statement of statements) await database.exec(statement)
      return (await database.query(query, values)).rows as Row[]
    } finally {
      await database.close()
    }
  },
}

export const SQL_ENGINES: readonly SqlEngine[] = [duckdb, postgres]

/**
 * Gives every resource in a case an id no other case uses, so that a whole deck
 * can sit in one database as real patients would. A query that forgets to join
 * on the patient then gives a wrong answer instead of passing one case at a time.
 */
export function prefixIds(bundle: TestBundle, prefix: string): TestBundle {
  const ids = new Set(bundle.entry.map(({ resource }) => `${resource.resourceType}/${resource.id}`))
  const rewrite = (node: unknown): unknown => {
    if (Array.isArray(node)) return node.map(rewrite)
    if (!node || typeof node !== 'object') return node
    return Object.fromEntries(
      Object.entries(node).map(([key, value]) => {
        if (key !== 'reference' || typeof value !== 'string') return [key, rewrite(value)]
        const local = value.split('/_history')[0].split('/').slice(-2)
        return [key, ids.has(local.join('/')) ? `${local[0]}/${prefix}${local[1]}` : value]
      }),
    )
  }
  return {
    ...bundle,
    entry: bundle.entry.map(({ resource }) => {
      const copy = rewrite(resource) as typeof resource
      return { resource: resource.id ? { ...copy, id: `${prefix}${resource.id}` } : copy }
    }),
  }
}

/** `denominator-exclusion` is the column `denominator_exclusion`. A patient the query does not return counts 0 throughout. */
function compare(testCase: TestCase, rows: Row[]): Difference[] {
  const differences: Difference[] = []
  testCase.report.group?.forEach((group, i) => {
    const row = rows.find((r) => Number(r.group_index ?? 0) === i)
    for (const population of group.population ?? []) {
      const code = population.code?.coding?.[0]?.code
      if (!isCompared(code)) continue
      const column = code.replaceAll('-', '_')
      if (row && !(column in row)) throw new Error(`the query returns no column ${column}`)
      const expected = population.count ?? 0
      const actual = Number(row?.[column] ?? 0)
      if (actual !== expected) differences.push({ group: i, population: code, expected, actual })
    }
  })
  return differences
}

export interface SqlDeckResult extends PackageResult { engine: string }

async function runDeck(engine: SqlEngine, query: SqlQuery, views: Map<string, ViewDefinition>, valueSets: Table[], cases: TestCase[]) {
  const found: { name: string; differences: Difference[] }[] = []
  const periods = new Map<string, TestCase[]>()
  for (const testCase of cases) periods.set(testCase.period.join(), [...(periods.get(testCase.period.join()) ?? []), testCase])
  for (const batch of periods.values()) {
    const bundles = batch.map((c, i) => prefixIds(c.bundle, `c${i}-`))
    const resources = bundles.flatMap((b) => b.entry.map((e) => e.resource))
    const tables = [...valueSets]
    for (const { url, label } of query.dependencies) {
      const view = views.get(url)
      if (view) tables.push(viewTable(view, label, resources))
    }
    const [start, end] = batch[0].period
    const { sql, values } = bind(query, { measurement_period_start: `${start}T00:00:00`, measurement_period_end: `${end}T23:59:59.999` })
    const rows = await engine.run(tables, sql, values)
    const byPatient = new Map<string, Row[]>()
    for (const row of rows) byPatient.set(String(row.patient_id), [...(byPatient.get(String(row.patient_id)) ?? []), row])
    batch.forEach((testCase, i) => found.push({ name: testCase.name, differences: compare(testCase, byPatient.get(`c${i}-${testCase.patient}`) ?? []) }))
  }
  return found
}

/** Runs a package's SQL over the test cases in `testsFrom`, once per engine. */
export async function testSqlPackage(
  dir: string,
  valueSetDirs: string[],
  testsFrom: string = dir,
  engines: readonly SqlEngine[] = SQL_ENGINES,
): Promise<SqlDeckResult[]> {
  const parsed = parseManifest(await readFile(join(dir, 'openquality.yaml'), 'utf8'))
  if (!parsed.ok) throw new Error('openquality.yaml does not parse')
  const { manifest } = parsed
  const queryPath = manifest.artifacts.find((a) => a.type === 'sql')?.path
  if (!queryPath) throw new Error(`${manifest.id} has no SQL query`)
  const query = parseSqlQuery(await readFile(join(dir, queryPath), 'utf8'))

  const views = new Map<string, ViewDefinition>()
  for (const { path } of manifest.artifacts.filter((a) => a.type === 'sql-on-fhir/ViewDefinition')) {
    const view = JSON.parse(await readFile(join(dir, path), 'utf8')) as ViewDefinition
    if (view.url) views.set(view.url, view)
  }
  const urls = query.dependencies.map((d) => d.url).filter((url) => !views.has(url))
  const unknown = urls.filter((url) => !url.includes('/ValueSet/'))
  if (unknown.length > 0) throw new Error(`the package has no ViewDefinition for ${unknown.join(', ')}`)
  const { store, fallback } = await resolveValueSets(urls, valueSetDirs)

  const files = (await readdir(join(testsFrom, TESTS_DIR)).catch(() => [] as string[])).filter((f) => f.endsWith('.json')).sort()
  const cases: TestCase[] = []
  const base: PackageResult = {
    ...emptyDeck(), dir, id: manifest.id, cases: files.length,
    missingValueSets: urls.filter((url) => !store.has(url)), fallbackValueSets: fallback,
  }
  for (const file of files) {
    const read = readCase(file.replace(/\.json$/, ''), JSON.parse(await readFile(join(testsFrom, TESTS_DIR, file), 'utf8')))
    if ('reason' in read) base.unscored.push(read)
    else cases.push(read)
  }
  const valueSets = query.dependencies.filter((d) => store.has(d.url)).map((d) => valueSetTable(store.get(d.url)!, d.label))
  return Promise.all(
    engines.map(async (engine) => {
      if (base.missingValueSets.length > 0) {
        return { ...base, engine: engine.name, blocked: `${base.missingValueSets.length} of ${urls.length} value sets have no complete expansion available` }
      }
      try {
        const found = await runDeck(engine, query, views, valueSets, cases)
        const mismatched = found.filter((f) => f.differences.length > 0).sort((a, b) => (a.name < b.name ? -1 : 1))
        return { ...base, engine: engine.name, matched: found.length - mismatched.length, mismatched }
      } catch (err) {
        return { ...base, engine: engine.name, blocked: `${engine.name} stopped: ${String((err as Error).message ?? err).split('\n')[0]}` }
      }
    }),
  )
}
