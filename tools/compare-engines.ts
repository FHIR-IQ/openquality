/**
 * Looks for patients on which a package's CQL and its SQL on FHIR query
 * disagree. It makes random changes to the package's synthetic cases (a date
 * moved, a status or code swapped, a resource removed or repeated), shuffles the
 * order the resources are listed in, counts each
 * changed patient with the CQL engine, and holds the SQL to those counts.
 *
 *   node --import tsx tools/compare-engines.ts <package-dir> [--count 500] [--seed 1]
 *
 * Agreement is not proof that either one is right: both can share a misreading.
 */
import { mkdir, mkdtemp, readFile, rm, writeFile } from 'node:fs/promises'
import { tmpdir } from 'node:os'
import { join } from 'node:path'
import { parseArgs } from 'node:util'
import { parseHeader, parseManifest, readCorpus } from '../packages/core/src/index.js'
import { VALUESET_DIR, loadModelInfo, scoreDeck, sourcesFor, testSqlPackage } from '../packages/runner/src/index.js'
import { changedPatients } from './changed-patients.js'

const { values, positionals } = parseArgs({ allowPositionals: true, options: { count: { type: 'string', default: '500' }, seed: { type: 'string', default: '1' }, keep: { type: 'string' } } })
const dir = positionals[0]
if (!dir) throw new Error('usage: compare-engines.ts <package-dir> [--count n] [--seed n] [--keep dir]')

const cases = await changedPatients(dir, Number(values.count), Number(values.seed))

type Json = Record<string, any>
const parsed = parseManifest(await readFile(join(dir, 'openquality.yaml'), 'utf8'))
if (!parsed.ok) throw new Error('openquality.yaml does not parse')
const { artifacts } = parsed.manifest
const text = (type: string) => readFile(join(dir, artifacts.find((a) => a.type === type)!.path), 'utf8')
const [corpus, models] = await Promise.all([readCorpus(['measures/cms-fhir-2026', 'measures/cms-dqm-2026', 'measures/community']), loadModelInfo()])
const cql = await scoreDeck(JSON.parse(await text('fhir/Measure')), parseHeader(await text('cql'))!.name, await sourcesFor(dir, parsed.manifest, corpus), models, [VALUESET_DIR], cases)
if (cql.blocked) throw new Error(`the CQL did not run: ${cql.blocked}`)

const counted = new Map(cql.mismatched.map((m) => [m.name, m.differences]))
const skipped = new Set(cql.unscored.map((u) => u.name))
const work = values.keep ?? (await mkdtemp(join(tmpdir(), 'oq-compare-')))
await mkdir(join(work, 'tests'), { recursive: true })
for (const { name, bundle } of cases) {
  if (skipped.has(name)) continue
  const report = bundle.entry.find((e) => e.resource.resourceType === 'MeasureReport')!.resource as Json
  for (const { group, population, actual } of counted.get(name) ?? []) {
    report.group[group].population.find((p: Json) => p.code?.coding?.[0]?.code === population).count = actual
  }
  await writeFile(join(work, 'tests', `${name}.json`), JSON.stringify(bundle))
}
const results = await testSqlPackage(dir, [VALUESET_DIR], work)
if (!values.keep) await rm(work, { recursive: true, force: true })

console.log(`${cases.length} changed patients, ${cases.length - skipped.size} counted by the CQL engine, ${counted.size} with a count above 0`)
for (const { engine, blocked, matched, cases: total, mismatched } of results) {
  console.log(blocked ? `${engine}: ${blocked}` : `${engine}: agrees on ${matched} of ${total}`)
  if (engine !== results[0].engine && JSON.stringify(mismatched) === JSON.stringify(results[0].mismatched)) continue
  for (const { name, differences } of mismatched.slice(0, 10)) {
    console.log(`  ${name}: ${differences.map((d) => `${d.population} CQL ${d.expected}, SQL ${d.actual}`).join('; ')}\n    ${cases.find((c) => c.name === name)?.changes}`)
  }
}
process.exitCode = results.every((r) => !r.blocked && r.matched === r.cases) ? 0 : 1
