/**
 * Puts the tables from dist/databricks/ into Databricks, with the sign-in that the
 * `databricks` command line tool already has. Run `pnpm databricks-tables` first.
 *
 *   pnpm databricks-publish            # say what would be done
 *   pnpm databricks-publish --apply    # load the tables privately and check them
 *   pnpm databricks-publish --apply --share
 *
 * --share also puts the tables and the skills in the shares that the Marketplace
 * listings use, so it accepts only a commit on origin/main. Nothing here creates
 * a listing.
 * DATABRICKS_WAREHOUSE_ID names the SQL warehouse.
 */
import { execFileSync } from 'node:child_process'
import { readFile, readdir } from 'node:fs/promises'
import { join } from 'node:path'
import { SCHEMA, SHARE, SKILLS_SCHEMA, SKILLS_SHARE, VOLUME, commentStatements, digest, digestStatement, loadStatement, type Comments } from './load.js'
import { TABLES } from './tables.js'

const ROOT = join(import.meta.dirname, '../..')
const DIST = join(ROOT, 'dist/databricks')
const apply = process.argv.includes('--apply')
const share = process.argv.includes('--share')

function stop(message: string): never {
  console.error(message)
  process.exit(1)
}

const run = (command: string, ...args: string[]): string =>
  execFileSync(command, args, { cwd: ROOT, encoding: 'utf8', maxBuffer: 1 << 28 })

interface Statement {
  statement_id: string
  status: { state: string; error?: { message: string } }
  result?: { data_array?: (string | null)[][] }
}

/** Runs one statement and returns its rows. Without --apply, only prints it. */
async function sql(statement: string): Promise<(string | null)[][]> {
  console.log(`  ${statement.length > 160 ? `${statement.slice(0, 160)}...` : statement}`)
  if (!apply) return []
  const body = { warehouse_id: process.env.DATABRICKS_WAREHOUSE_ID, statement, wait_timeout: '50s' }
  let reply = JSON.parse(run('databricks', 'api', 'post', '/api/2.0/sql/statements', '--json', JSON.stringify(body))) as Statement
  while (['PENDING', 'RUNNING'].includes(reply.status.state)) {
    await new Promise((resolve) => setTimeout(resolve, 2000))
    reply = JSON.parse(run('databricks', 'api', 'get', `/api/2.0/sql/statements/${reply.statement_id}`)) as Statement
  }
  if (reply.status.state !== 'SUCCEEDED') stop(`${reply.status.state}: ${reply.status.error?.message ?? 'no message'}`)
  return reply.result?.data_array ?? []
}

if (apply && !process.env.DATABRICKS_WAREHOUSE_ID) stop('Set DATABRICKS_WAREHOUSE_ID to a SQL warehouse.')

const comments = JSON.parse(await readFile(join(DIST, 'comments.json'), 'utf8')) as Record<string, Comments>
const tables = await Promise.all(TABLES.map(async (name) => {
  const lines = (await readFile(join(DIST, `${name}.jsonl`), 'utf8')).split('\n').filter(Boolean)
  const rows = lines.map((line) => JSON.parse(line) as Record<string, unknown>)
  return { name, rows, columns: Object.keys(rows[0]!) }
}))

const commits = new Set(tables.flatMap(({ rows }) => rows.map((r) => String(r.source_commit))))
const [commit] = commits
if (!commit || commits.size !== 1) stop('The tables name more than one commit. Build them again.')
if (share) {
  run('git', 'fetch', '--quiet', 'origin', 'main')
  try {
    run('git', 'merge-base', '--is-ancestor', commit, 'origin/main')
  } catch {
    stop(`${commit} is not on origin/main, so it cannot be shared.`)
  }
}
console.log(`${apply ? 'Loading' : 'Would load'} commit ${commit} into ${SCHEMA}`)

await sql(`CREATE SCHEMA IF NOT EXISTS ${SCHEMA}`)
await sql(`CREATE VOLUME IF NOT EXISTS ${SCHEMA}.load`)
for (const { name, rows, columns } of tables) {
  console.log(`${name}: ${rows.length} rows`)
  if (apply) run('databricks', 'fs', 'cp', join(DIST, `${name}.jsonl`), `dbfs:${VOLUME}/${name}.jsonl`, '--overwrite')
  await sql(loadStatement(name, columns))
  for (const statement of commentStatements(name, comments[name]!)) await sql(statement)

  // Read back what arrived: Databricks can accept a value and drop it silently.
  const [found] = await sql(digestStatement(name, columns))
  const described = await sql(`DESCRIBE TABLE ${SCHEMA}.${name}`)
  if (!apply) continue
  if (Number(found?.[0]) !== rows.length || found?.[1] !== digest(rows, columns)) stop(`${name}: the loaded rows differ from the built ones`)
  for (const column of columns) {
    const comment = described.find(([c]) => c === column)?.[2]
    if (comment !== comments[name]!.columns[column]) stop(`${name}.${column}: the comment did not arrive`)
  }
  console.log('  checked: same rows and comments')
}

/** Runs a databricks command that changes something, or prints it without --apply. */
function change(...args: string[]): void {
  console.log(`  databricks ${args.join(' ').slice(0, 160)}`)
  if (apply) run('databricks', ...args)
}

// Skills have no SQL. The schema must sit on our own S3 storage: Databricks'
// default storage refuses skill files. It was made once by hand.
const SKILLS = join(ROOT, 'databricks/skills')
const skills = (await readdir(SKILLS, { withFileTypes: true })).filter((d) => d.isDirectory()).map((d) => d.name).sort()
const api = '/api/2.1/unity-catalog/skills'
const existing = apply
  ? ((JSON.parse(run('databricks', 'api', 'get', `${api}?parent=schemas/${SKILLS_SCHEMA}`)) as { skills?: { name: string }[] }).skills ?? []).map((s) => s.name)
  : []
for (const skill of skills) {
  console.log(`skill ${skill}`)
  const name = `${SKILLS_SCHEMA}.${skill}`
  const folder = `dbfs:/Skills/${SKILLS_SCHEMA.replace('.', '/')}/${skill}`
  if (!existing.includes(`skills/${name}`)) {
    change('api', 'post', `${api}?parent=schemas/${SKILLS_SCHEMA}&skill_id=${skill}`, '--json', '{}')
    change('fs', 'mkdir', folder)
  }
  change('fs', 'cp', join(SKILLS, skill, 'SKILL.md'), `${folder}/SKILL.md`, '--overwrite')
  change('api', 'post', `${api}/${name}/finalize`, '--json', '{}')
  if (!apply) continue
  if (run('databricks', 'fs', 'cat', `${folder}/SKILL.md`) !== (await readFile(join(SKILLS, skill, 'SKILL.md'), 'utf8'))) stop(`${skill}: the file did not arrive whole`)
}

if (share) {
  await sql(`CREATE SHARE IF NOT EXISTS \`${SHARE}\``)
  const listed = async () => (await sql(`SHOW ALL IN SHARE \`${SHARE}\``)).map(([name]) => name)
  const before = await listed()
  for (const { name } of tables) {
    // Without history, so that a row taken down cannot be read from an older version.
    if (!before.includes(`measures.${name}`)) await sql(`ALTER SHARE \`${SHARE}\` ADD TABLE ${SCHEMA}.${name} WITHOUT HISTORY`)
  }
  const extra = (await listed()).filter((name) => !tables.some((t) => `measures.${t.name}` === name))
  if (extra.length > 0) stop(`The share also holds: ${extra.join(', ')}`)

  await sql(`CREATE SHARE IF NOT EXISTS \`${SKILLS_SHARE}\``)
  const held = (await sql(`SHOW ALL IN SHARE \`${SKILLS_SHARE}\``)).map(([name]) => name)
  for (const skill of skills.filter((s) => !held.some((name) => name?.endsWith(`.${s}`)))) {
    const object = { name: `${SKILLS_SCHEMA}.${skill}`, data_object_type: 'SKILL' }
    change('shares', 'update', SKILLS_SHARE, '--json', JSON.stringify({ updates: [{ action: 'ADD', data_object: object }] }))
  }
}
console.log(apply ? 'Done.' : 'Nothing was changed. Add --apply to do this.')
