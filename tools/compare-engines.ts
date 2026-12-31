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
import { mkdir, mkdtemp, readFile, readdir, rm, writeFile } from 'node:fs/promises'
import { tmpdir } from 'node:os'
import { join } from 'node:path'
import { parseArgs } from 'node:util'
import { parseHeader, parseManifest, readCorpus } from '../packages/core/src/index.js'
import { VALUESET_DIR, loadModelInfo, scoreDeck, sourcesFor, testSqlPackage, type TestBundle } from '../packages/runner/src/index.js'

const { values, positionals } = parseArgs({ allowPositionals: true, options: { count: { type: 'string', default: '500' }, seed: { type: 'string', default: '1' }, keep: { type: 'string' } } })
const dir = positionals[0]
if (!dir) throw new Error('usage: compare-engines.ts <package-dir> [--count n] [--seed n] [--keep dir]')

/** A small seeded generator, so that a disagreement can be found again. */
let state = Number(values.seed) >>> 0
const random = () => {
  state = (state + 0x6d2b79f5) >>> 0
  let t = Math.imul(state ^ (state >>> 15), 1 | state)
  t = (t + Math.imul(t ^ (t >>> 7), 61 | t)) ^ t
  return ((t ^ (t >>> 14)) >>> 0) / 2 ** 32
}
const pick = <T>(items: readonly T[]): T => items[Math.floor(random() * items.length)]

type Json = Record<string, any>
/** Every place in a resource whose value passes the test, as the object that holds it and its key. */
function places(node: unknown, test: (key: string, value: unknown) => boolean, found: [Json, string][] = []): [Json, string][] {
  if (node && typeof node === 'object') {
    for (const [key, value] of Object.entries(node)) {
      if (test(key, value)) found.push([node as Json, key])
      places(value, test, found)
    }
  }
  return found
}

const DATE = /^\d{4}-\d{2}-\d{2}/
const DAYS = [-366, -365, -181, -90, -31, -30, -7, -2, -1, 1, 2, 7, 30, 31, 90, 181, 365, 366]

function moveDate(text: string): string {
  const day = new Date(`${text.slice(0, 10)}T00:00:00Z`)
  day.setUTCDate(day.getUTCDate() + pick(DAYS))
  return day.toISOString().slice(0, 10) + text.slice(10)
}

const files = (await readdir(join(dir, 'tests'))).filter((f) => f.endsWith('.json')).sort()
const deck = await Promise.all(files.map(async (f) => JSON.parse(await readFile(join(dir, 'tests', f), 'utf8')) as TestBundle))
const clinical = (bundle: TestBundle) => bundle.entry.map((e) => e.resource as Json).filter((r) => r.resourceType !== 'MeasureReport')
const everything = deck.flatMap(clinical)
/** The values each element takes anywhere in the deck, so that a swap stays plausible. */
const pool = (type: string, key: string) =>
  everything.filter((r) => r.resourceType === type).flatMap((r) => places(r, (k, v) => k === key && typeof v === 'string').map(([o, k]) => o[k] as string))
const codings = (type: string) => everything.filter((r) => r.resourceType === type).flatMap((r) => places(r, (_, v) => !!v && typeof v === 'object' && 'system' in v && 'code' in v).map(([o, k]) => o[k] as Json))

function change(bundle: TestBundle): string {
  const others = clinical(bundle).filter((r) => r.resourceType !== 'Patient')
  const target = random() < 0.1 || others.length === 0 ? clinical(bundle).find((r) => r.resourceType === 'Patient')! : pick(others)
  const name = `${target.resourceType}/${target.id}`
  const kind = random()
  if (kind < 0.5) {
    const dates = places(target, (_, v) => typeof v === 'string' && DATE.test(v))
    if (dates.length > 0) {
      const [holder, key] = pick(dates)
      const before = holder[key]
      holder[key] = moveDate(before)
      return `${name} ${key} ${before} -> ${holder[key]}`
    }
  } else if (kind < 0.65) {
    if (typeof target.status === 'string') {
      const before = target.status
      target.status = pick(pool(target.resourceType, 'status'))
      return `${name} status ${before} -> ${target.status}`
    }
  } else if (kind < 0.85) {
    const held = places(target, (_, v) => !!v && typeof v === 'object' && 'system' in v && 'code' in v)
    if (held.length > 0) {
      const [holder, key] = pick(held)
      const { system, code } = pick(codings(target.resourceType))
      const before = holder[key].code
      holder[key] = { ...holder[key], system, code }
      return `${name} code ${before} -> ${code}`
    }
  } else if (kind < 0.93 && target.resourceType !== 'Patient') {
    bundle.entry = bundle.entry.filter((e) => e.resource !== target)
    return `${name} removed`
  } else if (target.resourceType !== 'Patient') {
    const copy = structuredClone(target)
    // Sorts before or after the original, so that a tie broken by id shows up either way.
    copy.id = random() < 0.5 ? `${target.id}-again` : `again-${target.id}`
    const dates = places(copy, (_, v) => typeof v === 'string' && DATE.test(v))
    if (dates.length > 0) {
      const [holder, key] = pick(dates)
      holder[key] = moveDate(holder[key])
    }
    bundle.entry.push({ resource: copy as TestBundle['entry'][number]['resource'] })
    return `${name} repeated`
  }
  return ''
}

const cases: { name: string; bundle: TestBundle; changes: string }[] = []
for (let n = 0; n < Number(values.count); n++) {
  const index = Math.floor(random() * deck.length)
  const bundle = structuredClone(deck[index])
  const changes = Array.from({ length: 1 + Math.floor(random() * 3) }, () => change(bundle)).filter(Boolean)
  // Order in the bundle means nothing, so a count that depends on it is an error.
  for (let i = bundle.entry.length - 1; i > 0; i--) {
    const j = Math.floor(random() * (i + 1))
    ;[bundle.entry[i], bundle.entry[j]] = [bundle.entry[j], bundle.entry[i]]
  }
  // Expecting nothing makes every difference the engine reports its count.
  for (const { resource } of bundle.entry as { resource: Json }[]) {
    if (resource.resourceType === 'Patient') continue
    if (resource.resourceType === 'MeasureReport') for (const g of resource.group ?? []) for (const p of g.population ?? []) p.count = 0
  }
  cases.push({ name: `${String(n).padStart(4, '0')}-${files[index].replace('.json', '')}`, bundle, changes: changes.join('; ') })
}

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
