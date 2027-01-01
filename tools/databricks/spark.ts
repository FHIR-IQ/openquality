import { spawn } from 'node:child_process'
import { createInterface } from 'node:readline'
import { fileURLToPath } from 'node:url'
import type { SqlEngine, Table } from '../../packages/runner/src/sql.js'

/**
 * SPIKE. Runs a measure's published SQL on Apache Spark. The query text changes
 * in type names only, because Spark SQL has no VARCHAR without a length and
 * calls a timestamp with a time zone TIMESTAMP.
 */
const TYPES: [RegExp, string][] = [[/\bVARCHAR\b(?!\s*\()/g, 'STRING'], [/\bTIMESTAMPTZ\b/g, 'TIMESTAMP'], [/\bDOUBLE PRECISION\b/g, 'DOUBLE']]

/** Applies `change` to the code of a query and leaves quoted strings alone. */
const outsideStrings = (sql: string, change: (code: string) => string) =>
  sql.split(/('(?:[^']|'')*')/).map((part, i) => (i % 2 ? part : change(part))).join('')

export const toSparkTypes = (sql: string) => outsideStrings(sql, (code) => TYPES.reduce((t, [from, to]) => t.replace(from, to), code))

/** Spark reads a backslash as an escape and joins 'a''b' into ab. */
export const sparkLiteral = (value: unknown) =>
  value === null || value === undefined
    ? 'NULL'
    : `'${(typeof value === 'object' ? JSON.stringify(value) : String(value)).replace(/\\/g, '\\\\').replace(/'/g, "\\'").replace(/\n/g, '\\n')}'`

export function sparkTable({ name, columns, rows }: Table, kind: 'TABLE' | 'TEMPORARY VIEW'): string {
  const casts = columns.map((c, i) => `CAST(${rows.length ? `col${i + 1}` : 'NULL'} AS ${toSparkTypes(c.type)}) AS \`${c.name}\``).join(', ')
  const from = rows.length ? `FROM VALUES ${rows.map((row) => `(${columns.map((c) => sparkLiteral(row[c.name])).join(', ')})`).join(', ')}` : 'WHERE false'
  return `CREATE OR REPLACE ${kind} ${name} AS SELECT ${casts} ${from}`
}

/** The period as literals, in the dialect the query is published in. */
const bound = (query: string, values: string[]) => outsideStrings(query, (code) => code.replace(/\$(\d+)/g, (_, n) => `'${values[Number(n) - 1]}'`))

/** One Spark process for the whole run, driven by one JSON line per query. */
export function sparkEngine(python: string, script = 'spark-server.py', args: string[] = []): SqlEngine & { close(): void } {
  const child = spawn(python, [fileURLToPath(new URL(`./${script}`, import.meta.url)), ...args], { stdio: ['pipe', 'pipe', 'inherit'] })
  const waiting: ((line: string) => void)[] = []
  createInterface({ input: child.stdout }).on('line', (line) => waiting.shift()?.(line))
  child.on('exit', () => waiting.splice(0).forEach((done) => done('{"error":"Spark stopped"}')))
  return {
    name: 'Spark',
    close: () => child.stdin.end(),
    async run(tables, query, values = []) {
      const job = { statements: tables.map((t) => sparkTable(t, 'TEMPORARY VIEW')), query: bound(query, values), schema: Object.fromEntries(tables.map((t) => [t.name, Object.fromEntries(t.columns.map((c) => [c.name, c.type]))])) }
      const answer = JSON.parse(await new Promise<string>((done) => { waiting.push(done); child.stdin.write(`${JSON.stringify(job)}\n`) }))
      if (answer.error) throw new Error(answer.error)
      return answer.rows
    },
  }
}
