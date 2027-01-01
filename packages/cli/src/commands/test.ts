import { writeFile } from 'node:fs/promises'
import { fileURLToPath } from 'node:url'
import { findPackages, readCorpus } from '@openquality/core'
import {
  VALUESET_DIR,
  emptyDeck,
  loadModelInfo,
  needSharedPackages,
  readSharedPackages,
  testPackage,
  type PackageResult,
  type Preparation,
} from '@openquality/runner'
import { defaultJobs, runWorkers } from '../workers.js'
import type { Writer } from './validate.js'

export interface TestOptions {
  corpus: string[]
  /** Directories of expansions, in order of preference. */
  valuesets?: string[]
}

/** What a reader needs to know about the CQL and value sets behind any result, tested or scored. */
export function describePreparation({ compileErrors, missingValueSets, fallbackValueSets, rebound }: Preparation, write: Writer): void {
  for (const error of compileErrors) write(`         translator: ${error}`)
  for (const url of missingValueSets) write(`         no complete expansion: ${url}`)
  if (fallbackValueSets.length > 0) {
    write(`         ${fallbackValueSets.length} value sets came from a fallback directory, not the first one`)
  }
  if (rebound.length > 0) {
    const pairs = new Set(rebound.map((r) => `${r.include} ${r.declared} as ${r.used}`))
    write(`         run against other library versions than declared: ${[...pairs].sort().join(', ')}`)
  }
}

/** One line of outcome, then the detail that explains anything short of a full match. */
export function describeResult(result: PackageResult, write: Writer): void {
  const { matched, cases, mismatched, unscored, blocked, compileErrors, unresolvedCriteria } = result
  // Cases can match while the translator still objects. Another engine may
  // refuse such CQL, so it is never reported as a plain match.
  const status = blocked ? 'BLOCKED'
    : mismatched.length > 0 || unscored.length > 0 ? 'DIFFERS'
    : compileErrors.length > 0 || unresolvedCriteria.length > 0 ? 'INVALID'
    : cases > 0 ? 'MATCHES' : 'NO CASES'
  write(`${status.padEnd(8)} ${result.id}  ${matched}/${cases} cases match${blocked ? `; ${blocked}` : ''}`)
  for (const { name, differences } of mismatched) {
    const detail = differences.map((d) => `${d.population} expected ${d.expected}, got ${d.actual}`).join('; ')
    write(`         ${name}: ${detail}`)
  }
  for (const { name, reason } of unscored) write(`         ${name}: not scored, ${reason}`)
  for (const c of unresolvedCriteria) write(`         group ${c.group + 1} ${c.population} not compared: the CQL defines no "${c.expression}"`)
  describePreparation(result, write)
}

async function runOne(dir: string, options: TestOptions): Promise<PackageResult> {
  const [corpus, models] = await Promise.all([readCorpus(options.corpus), loadModelInfo()])
  return testPackage(dir, corpus, models, options.valuesets ?? [VALUESET_DIR])
}

/** Exit code 0 only when the CQL is valid and every case was run and matched. */
function passed(result: PackageResult): boolean {
  return !result.blocked && result.compileErrors.length === 0 && result.unresolvedCriteria.length === 0 && result.matched === result.cases
}

export async function runTest(dir: string, options: TestOptions, write: Writer): Promise<number> {
  const result = await runOne(dir, options)
  describeResult(result, write)
  return passed(result) ? 0 : 1
}

const WORKER = fileURLToPath(new URL('./test-worker.ts', import.meta.url))

/** Runs packages in separate processes: translation and evaluation are single-threaded. */
export async function runTestAll(
  roots: string[],
  options: TestOptions & { json?: string; jobs?: number },
  write: Writer,
): Promise<number> {
  const queue: string[] = []
  for (const root of roots) queue.push(...(await findPackages(root)))
  // Downloaded once here, so that the workers do not each ask for the same files.
  await loadModelInfo()
  if (await needSharedPackages(queue)) await readSharedPackages()
  const tasks = queue.map((dir) => ({ dir, options: { corpus: options.corpus, valuesets: options.valuesets } }))
  const results = await runWorkers<(typeof tasks)[number], PackageResult>(WORKER, tasks, options.jobs ?? defaultJobs(), ({ dir }, blocked) => ({
    ...emptyDeck(), dir, id: dir, blocked,
  }))
  results.sort((a, b) => (a.id < b.id ? -1 : a.id > b.id ? 1 : 0))
  if (options.json) await writeFile(options.json, `${JSON.stringify(results, null, 1)}\n`)
  return summarise(results, write)
}

/** Every result worth a line, the totals, and the exit code: 0 only when nothing failed in any package. */
export function summarise(results: PackageResult[], write: Writer): number {
  const measures = results.filter((r) => r.cases > 0)
  for (const result of results) if (result.cases > 0 || !passed(result)) describeResult(result, write)

  const sum = (pick: (r: PackageResult) => number) => measures.reduce((n, r) => n + pick(r), 0)
  const ran = measures.filter((r) => !r.blocked)
  write('')
  write(`${measures.length} packages with test cases: ${ran.filter(passed).length} match fully, ` +
    `${ran.filter((r) => r.matched !== r.cases).length} differ, ` +
    `${ran.filter((r) => r.matched === r.cases && !passed(r)).length} match but are not valid, ${measures.length - ran.length} blocked`)
  write(`${sum((r) => r.cases)} cases: ${sum((r) => r.matched)} match, ${sum((r) => r.mismatched.length)} differ, ` +
    `${sum((r) => r.unscored.length)} not scored, ${sum((r) => (r.blocked ? r.cases : 0))} in blocked packages`)
  const others = results.filter((r) => r.cases === 0 && !passed(r))
  if (others.length > 0) write(`${others.length} packages without test cases have a problem of their own: ${others.filter((r) => r.blocked).length} blocked, ${others.filter((r) => !r.blocked).length} not valid`)
  return results.every(passed) ? 0 : 1
}

export { runOne }
