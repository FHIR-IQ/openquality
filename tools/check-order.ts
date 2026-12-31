/**
 * Looks for measures whose result depends on the order resources are listed in.
 * That order means nothing in FHIR, so such a result can differ between two
 * exports of the same patient. The usual cause is `First` or `Last` over records
 * that tie. Each changed patient is counted twice, the second time in reverse.
 *
 *   node --import tsx tools/check-order.ts <package-dir>... [--count 300] [--seed 1]
 */
import { readFile } from 'node:fs/promises'
import { join } from 'node:path'
import { parseArgs } from 'node:util'
import { parseHeader, parseManifest, readCorpus } from '../packages/core/src/index.js'
import { VALUESET_DIR, loadModelInfo, scoreDeck, sourcesFor, type DeckResult } from '../packages/runner/src/index.js'
import { changedPatients } from './changed-patients.js'

const { values, positionals } = parseArgs({ allowPositionals: true, options: { count: { type: 'string', default: '300' }, seed: { type: 'string', default: '1' } } })
if (positionals.length === 0) throw new Error('usage: check-order.ts <package-dir>... [--count n] [--seed n]')
const [corpus, models] = await Promise.all([readCorpus(['measures/cms-fhir-2026', 'measures/cms-dqm-2026', 'measures/community']), loadModelInfo()])

const counts = (result: DeckResult) =>
  new Map([
    ...result.mismatched.map((m) => [m.name, m.differences.map((d) => `group ${d.group + 1} ${d.population} ${d.actual}`).join(', ')] as const),
    ...result.unscored.map((u) => [u.name, `not scored: ${u.reason}`] as const),
  ])

for (const dir of positionals) {
  const parsed = parseManifest(await readFile(join(dir, 'openquality.yaml'), 'utf8'))
  if (!parsed.ok) throw new Error(`${dir}: openquality.yaml does not parse`)
  const text = (type: string) => readFile(join(dir, parsed.manifest.artifacts.find((a) => a.type === type)!.path), 'utf8')
  const cases = await changedPatients(dir, Number(values.count), Number(values.seed))
  const [measure, root, sources] = [JSON.parse(await text('fhir/Measure')), parseHeader(await text('cql'))!.name, await sourcesFor(dir, parsed.manifest, corpus)]
  const run = (some: typeof cases) => scoreDeck(measure, root, sources, models, [VALUESET_DIR], some)
  const forward = await run(cases)
  const backward = await run(cases.map((c) => ({ ...c, bundle: { ...c.bundle, entry: [...c.bundle.entry].reverse() } })))
  if (forward.blocked) {
    console.log(`BLOCKED  ${parsed.manifest.id}: ${forward.blocked}`)
    process.exitCode = 1
    continue
  }
  const [a, b] = [counts(forward), counts(backward)]
  const differ = cases.filter((c) => a.get(c.name) !== b.get(c.name))
  console.log(`${differ.length === 0 ? 'SAME   ' : 'DEPENDS'}  ${parsed.manifest.id}: ${differ.length} of ${cases.length} changed patients depend on the order`)
  for (const c of differ.slice(0, 3)) console.log(`  ${c.name}: ${a.get(c.name) ?? 'all 0'} | reversed: ${b.get(c.name) ?? 'all 0'}\n    ${c.changes}`)
  if (differ.length > 0) process.exitCode = 1
}
