/**
 * The SQL that puts the tables into Databricks and checks them there. Pure: it
 * only builds text, so it is tested without a workspace. publish.ts runs it.
 */
import { createHash } from 'node:crypto'

export const SCHEMA = 'openquality.measures'
export const SHARE = 'openquality-measures'
export const SKILLS_SCHEMA = 'openquality.agent_skills'
export const SKILLS_SHARE = 'openquality-agent-skills'
export const VOLUME = '/Volumes/openquality/measures/load'

/** Every column is text unless it is named here. */
const TYPES: Record<string, string> = {
  level: 'INT',
  identifiers: 'ARRAY<STRING>',
  modifications: 'ARRAY<STRING>',
  categories: 'ARRAY<STRING>',
}

const quoted = (text: string): string => `'${text.replace(/\\/g, '\\\\').replace(/'/g, "\\'")}'`
const nameOf = (table: string): string => `${SCHEMA}.${table}`

/**
 * Replaces the table in one step, so a reader never sees half of it. Types are
 * declared: a column that is null in every row has none to infer. A row that
 * does not fit stops the load.
 */
export function loadStatement(table: string, columns: string[]): string {
  const schema = columns.map((c) => `\`${c}\` ${TYPES[c] ?? 'STRING'}`).join(', ')
  return (
    `CREATE OR REPLACE TABLE ${nameOf(table)} AS SELECT ${columns.map((c) => `\`${c}\``).join(', ')} ` +
    `FROM read_files('${VOLUME}/${table}.jsonl', format => 'json', mode => 'FAILFAST', schema => ${quoted(schema)})`
  )
}

export interface Comments {
  comment: string
  columns: Record<string, string>
}

export function commentStatements(table: string, { comment, columns }: Comments): string[] {
  const changes = Object.entries(columns).map(([column, text]) => `\`${column}\` COMMENT ${quoted(text)}`)
  return [
    `COMMENT ON TABLE ${nameOf(table)} IS ${quoted(comment)}`,
    `ALTER TABLE ${nameOf(table)} ALTER COLUMN ${changes.join(', ')}`,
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
export function digestStatement(table: string, columns: string[]): string {
  const text = (c: string) =>
    TYPES[c]?.startsWith('ARRAY')
      ? `array_join(transform(\`${c}\`, v -> sha2(v, 256)), ',')`
      : `CAST(\`${c}\` AS STRING)`
  const row = columns.map((c) => `sha2(coalesce(${text(c)}, '${NULL}'), 256)`).join(', ')
  return (
    `SELECT count(*), sha2(array_join(sort_array(collect_list(sha2(concat_ws('|', ${row}), 256))), '|'), 256) ` +
    `FROM ${nameOf(table)}`
  )
}
