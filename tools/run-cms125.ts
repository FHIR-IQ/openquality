/**
 * One command for the connectathon: run CMS125 against the 66 test cases its
 * authors published, then against three patients who differ only in how the
 * same mammogram was sent.
 *
 *   pnpm run-cms125
 *
 * Exits 0 only when all 66 cases match and the three patients come out as
 * knowledge/cms125/test-cases/2026-003 says.
 */
import { mkdir, readFile, rename, writeFile } from 'node:fs/promises'
import { join } from 'node:path'
import { readCorpus } from '../packages/core/src/index.js'
import { addValueSets, fetchExpansions, isWhole, loadModelInfo, scorePopulation, terminologyServer, testPackage, writeValueSets, type ValueSetStore } from '../packages/runner/src/index.js'

const PACKAGE = 'measures/cms-fhir-2026/breast-cancer-screening'
const PATIENTS = 'knowledge/cms125/test-cases'
const CASES = 66

// The expansions are read from the measure publisher's repository when the
// command runs, and kept in .cache. This repository does not hold them
// (TERMINOLOGY.md). The commit is fixed because one version of the Mammography
// set has two published code lists; this one has the 2026 list (cms125-2026-004).
const REPO = 'cqframework/dqm-content-qicore-2025'
const COMMIT = 'c0d733412bcc868feaba91d0f87b2e6e607e57a7'
const NAME = 'CMS125FHIRBreastCancerScreen'
const URL = `https://raw.githubusercontent.com/${REPO}/${COMMIT}/bundles/measure/${NAME}/${NAME}-bundle.json`
// That repository publishes some expansions one page long (corpus-2026-013). HL7's
// public test server has them whole. All 66 cases pass with the short list too, so
// a passing run would not show the codes that are missing.
const SERVER = 'https://tx.fhir.org/r4'
const CACHE = join('.cache', 'cms125', COMMIT.slice(0, 12))

/** What each patient's record should give: the numerator count. */
const EXPECTED: Record<string, { sentAs: string; numerator: number }> = {
  'cms125-observation': { sentAs: 'Observation', numerator: 1 },
  'cms125-report-only': { sentAs: 'DiagnosticReport', numerator: 0 },
  'cms125-procedure': { sentAs: 'Procedure', numerator: 0 },
}

async function valueSets(): Promise<string> {
  const marker = join(CACHE, 'complete')
  if (await readFile(marker).then(() => true, () => false)) return CACHE
  console.log(`Downloading value set expansions (17 MB) from ${REPO} at ${COMMIT.slice(0, 7)}`)
  const response = await fetch(URL, { signal: AbortSignal.timeout(300_000) })
  if (!response.ok) throw new Error(`HTTP ${response.status} for ${URL}`)
  const store: ValueSetStore = new Map()
  addValueSets(store, await response.json())
  await mkdir(CACHE, { recursive: true })
  const short = [...store].filter(([, v]) => !isWhole(v)).map(([url]) => url)
  for (const url of short) store.delete(url)
  await writeValueSets(store, CACHE)
  if (short.length > 0) {
    console.log(`${short.length} of them hold only their first page of codes; asking ${SERVER} for the whole list`)
    const { failed } = await fetchExpansions(short, terminologyServer(SERVER), CACHE)
    if (failed.length > 0) throw new Error(`could not download ${failed.map((f) => `${f.url} (${f.reason})`).join(', ')}`)
  }
  // Written last, so an interrupted run starts the download again.
  await writeFile(`${marker}.partial`, `${store.size}\n`)
  await rename(`${marker}.partial`, marker)
  return CACHE
}

const dir = await valueSets()
const [corpus, models] = await Promise.all([readCorpus(['measures/cms-fhir-2026']), loadModelInfo()])

const deck = await testPackage(PACKAGE, corpus, models, [dir])
for (const error of deck.compileErrors) console.log(`  translator: ${error}`)
for (const url of deck.missingValueSets) console.log(`  value set missing: ${url}`)
if (deck.blocked) console.log(`  not run: ${deck.blocked}`)
for (const m of deck.mismatched) console.log(`  ${m.name}: ${m.differences.map((d) => `${d.population} expected ${d.expected}, got ${d.actual}`).join('; ')}`)
console.log(`\nCMS125 test cases from the measure's authors: ${deck.matched} of ${deck.cases} match`)
let ok = !deck.blocked && deck.compileErrors.length === 0 && deck.cases === CASES && deck.matched === CASES

const score = await scorePopulation(PACKAGE, corpus, models, [dir], PATIENTS, ['2026-01-01', '2026-12-31'])
const group = score.groups[0]
console.log('\nThe same mammogram, sent three ways:')
if (score.blocked || !group) {
  console.log(`  not run: ${score.blocked}`)
  ok = false
} else {
  const patients = Object.entries(EXPECTED)
  // Everyone must reach the denominator, or a missing patient would look like a patient without a gap.
  ok &&= score.patients === patients.length && score.failed.length === 0 && group.counts.denominator === patients.length && !group.counts['denominator-exclusion']
  for (const [id, { sentAs, numerator }] of patients) {
    const actual = group.gaps.includes(id) ? 0 : 1
    ok &&= actual === numerator
    console.log(`  ${sentAs.padEnd(17)} ${actual ? 'counts as screened' : 'looks unscreened'}${actual === numerator ? '' : '   UNEXPECTED'}`)
  }
}
console.log(ok ? '\nAll as expected.' : '\nNOT as expected; see above.')
process.exitCode = ok ? 0 : 1
