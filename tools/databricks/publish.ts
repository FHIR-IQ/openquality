/**
 * Builds the tables from the commit that is checked out and puts them into
 * Databricks, with the sign-in that the `databricks` command line tool has.
 *
 *   pnpm databricks-publish --stage     # load and check in a private schema; any commit
 *   pnpm databricks-publish --publish   # then replace what customers read; only from main
 *
 * --publish also uploads the agent skills, and makes the shares that the Marketplace
 * listings use. Nothing here creates a listing. DATABRICKS_WAREHOUSE_ID names the SQL warehouse.
 */
import { execFileSync } from 'node:child_process'
import { readFile, readdir } from 'node:fs/promises'
import { join } from 'node:path'
import { LIVE, SHARE, STAGING, VOLUME, publish, publishProblem, stage, type Comments, type SharedObject, type Table } from './load.js'
import { SKILLS_SHARE, publishSkills } from './skills.js'
import { TABLES } from './tables.js'

const ROOT = join(import.meta.dirname, '../..')
const DIST = join(ROOT, 'dist/databricks')
const warehouse = process.env.DATABRICKS_WAREHOUSE_ID
const [mode, ...rest] = process.argv.slice(2)

function stop(message: string): never {
  console.error(message)
  process.exit(1)
}

const run = (command: string, ...args: string[]): string =>
  execFileSync(command, args, { cwd: ROOT, encoding: 'utf8', maxBuffer: 1 << 28, stdio: ['ignore', 'pipe', 'inherit'] })

if ((mode !== '--stage' && mode !== '--publish') || rest.length > 0) {
  stop(`Use --stage to load ${STAGING}, or --publish to replace ${LIVE} and share it. Nothing was changed.`)
}
if (!warehouse) stop('Set DATABRICKS_WAREHOUSE_ID to a SQL warehouse.')
if (mode === '--publish') {
  const problem = publishProblem((...args) => run('git', ...args))
  if (problem) stop(problem)
}

interface Statement {
  statement_id: string
  status: { state: string; error?: { message: string } }
  result?: { data_array?: (string | null)[][] }
}

async function sql(statement: string): Promise<(string | null)[][]> {
  console.log(`  ${statement.length > 160 ? `${statement.slice(0, 160)}...` : statement}`)
  const body = { warehouse_id: warehouse, statement, wait_timeout: '50s' }
  let reply = JSON.parse(run('databricks', 'api', 'post', '/api/2.0/sql/statements', '--json', JSON.stringify(body))) as Statement
  while (['PENDING', 'RUNNING'].includes(reply.status.state)) {
    await new Promise((resolve) => setTimeout(resolve, 2000))
    reply = JSON.parse(run('databricks', 'api', 'get', `/api/2.0/sql/statements/${reply.statement_id}`)) as Statement
  }
  if (reply.status.state !== 'SUCCEEDED') stop(`${reply.status.state}: ${reply.status.error?.message ?? 'no message'}`)
  return reply.result?.data_array ?? []
}

const shared = (share: string): SharedObject[] =>
  (JSON.parse(run('databricks', 'shares', 'get', share, '--include-shared-data', '-o', 'json')) as { objects?: SharedObject[] }).objects ?? []

const workspace = {
  sql,
  upload: async (table: string) => void run('databricks', 'fs', 'cp', join(DIST, `${table}.jsonl`), `dbfs:${VOLUME}/${table}.jsonl`, '--overwrite'),
  shared: async () => ((await sql('SHOW SHARES')).some(([name]) => name === SHARE) ? shared(SHARE) : []),
}

// Built here, so the rows are always those of the checked-out commit. The build
// refuses when a file it reads, or the code in this folder, is not committed.
process.stdout.write(run('pnpm', 'databricks-tables'))
const comments = JSON.parse(await readFile(join(DIST, 'comments.json'), 'utf8')) as Record<string, Comments>
const tables: Table[] = await Promise.all(TABLES.map(async (name) => {
  const lines = (await readFile(join(DIST, `${name}.jsonl`), 'utf8')).split('\n').filter(Boolean)
  const rows = lines.map((line) => JSON.parse(line) as Record<string, unknown>)
  return { name, rows, columns: Object.keys(rows[0]!), comments: comments[name]! }
}))

if (mode === '--stage') {
  await stage(tables, workspace)
  console.log(`Loaded and checked ${STAGING}. Nothing is shared.`)
} else {
  await publish(tables, workspace)
  console.log(`Published and checked ${LIVE} and the share ${SHARE}.`)
  const folder = join(ROOT, 'databricks/skills')
  const names = (await readdir(folder, { withFileTypes: true })).filter((d) => d.isDirectory()).map((d) => d.name).sort()
  const skills = await Promise.all(names.map(async (name) => {
    const file = join(folder, name, 'SKILL.md')
    return { name, file, text: await readFile(file, 'utf8') }
  }))
  await sql(`CREATE SHARE IF NOT EXISTS \`${SKILLS_SHARE}\``)
  publishSkills(skills, { databricks: (...args) => run('databricks', ...args), shared: () => shared(SKILLS_SHARE) })
  console.log(`Published and checked ${skills.length} skills and the share ${SKILLS_SHARE}.`)
}
