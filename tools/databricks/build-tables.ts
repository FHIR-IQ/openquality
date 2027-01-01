/**
 * Writes the Databricks tables to dist/databricks/: one .jsonl file per table,
 * and comments.json with the definition of every table and column.
 *
 *   pnpm databricks-tables
 *
 * Uses no network and no clock. Publishing them is a separate, manual step.
 */
import { execFileSync } from 'node:child_process'
import { mkdir, writeFile } from 'node:fs/promises'
import { join } from 'node:path'
import { TABLES, buildComments, buildTables, serialize } from './tables.js'

const ROOT = join(import.meta.dirname, '../..')
const OUT = 'dist/databricks'
const INPUTS = ['measures', 'knowledge', 'site/index.json', 'databricks']
const CODE = ['tools/databricks', 'packages/core', 'packages/runner']

const git = (...args: string[]): string => execFileSync('git', args, { cwd: ROOT, encoding: 'utf8' }).trimEnd()

// Every row names the commit it came from. That is only true when the files read
// and the code that shapes them are the committed ones. Ignored input files count
// too, because the file walk sees them.
const changed = [
  git('status', '--porcelain', '--ignored', '--', ...INPUTS),
  git('status', '--porcelain', '--', ...CODE),
]
  .flatMap((status) => status.split('\n'))
  .filter((line) => line !== '' && !line.endsWith('.DS_Store'))
if (changed.length > 0) {
  console.error(`These files differ from the commit the rows would name. Commit or remove them first:\n${changed.join('\n')}`)
  process.exit(1)
}

const tables = await buildTables(ROOT, git('rev-parse', 'HEAD'))
const comments = await buildComments(ROOT)
await mkdir(join(ROOT, OUT), { recursive: true })
for (const name of TABLES) {
  await writeFile(join(ROOT, OUT, `${name}.jsonl`), serialize(tables[name]))
  console.log(`${name}: ${tables[name].length} rows`)
}
await writeFile(join(ROOT, OUT, 'comments.json'), `${JSON.stringify(comments, null, 2)}\n`)
console.log(`wrote ${TABLES.length} tables and comments.json to ${OUT}/`)
