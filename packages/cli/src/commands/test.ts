import { fork } from 'node:child_process'
import { availableParallelism, totalmem } from 'node:os'
import { fileURLToPath } from 'node:url'
import { findPackages, readCorpus } from '@openquality/core'
import {
  VALUESET_DIR,
  loadModelInfo,
  testPackage,
  type PackageResult,
} from '@openquality/runner'
import type { Writer } from './validate.js'

export interface TestOptions {
  corpus: string[]
  /** Directories of expansions, in order of preference. */
  valuesets?: string[]
}

/** One line of outcome, then the detail that explains anything short of a full match. */
export function describeResult(result: PackageResult, write: Writer): void {
  const { matched, cases, mismatched, unscored, blocked, compileErrors, missingValueSets, fallbackValueSets, rebound } = result
  // Cases can match while the translator still objects. Another engine may
  // refuse such CQL, so it is never reported as a plain match.
  const status = blocked ? 'BLOCKED'
    : mismatched.length > 0 || unscored.length > 0 ? 'DIFFERS'
    : compileErrors.length > 0 ? 'INVALID'
    : cases > 0 ? 'MATCHES' : 'NO CASES'
  write(`${status.padEnd(8)} ${result.id}  ${matched}/${cases} cases match${blocked ? `; ${blocked}` : ''}`)
  for (const { name, differences } of mismatched) {
    const detail = differences.map((d) => `${d.population} expected ${d.expected}, got ${d.actual}`).join('; ')
    write(`         ${name}: ${detail}`)
  }
  for (const { name, reason } of unscored) write(`         ${name}: not scored, ${reason}`)
  for (const error of compileErrors) write(`         translator: ${error}`)
  for (const url of missingValueSets) write(`         no expansion: ${url}`)
  if (fallbackValueSets.length > 0) {
    write(`         ${fallbackValueSets.length} value sets came from a fallback directory, not the first one`)
  }
  if (rebound.length > 0) {
    const pairs = new Set(rebound.map((r) => `${r.include} ${r.declared} as ${r.used}`))
    write(`         run against other library versions than declared: ${[...pairs].sort().join(', ')}`)
  }
}

async function runOne(dir: string, options: TestOptions): Promise<PackageResult> {
  const [corpus, models] = await Promise.all([readCorpus(options.corpus), loadModelInfo()])
  return testPackage(dir, corpus, models, options.valuesets ?? [VALUESET_DIR])
}

/** Exit code 0 only when the CQL is valid and every case was run and matched. */
function passed(result: PackageResult): boolean {
  return !result.blocked && result.compileErrors.length === 0 && result.matched === result.cases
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
  // Each worker can hold about 2 GB, so memory limits the count as well as cores.
  const limit = options.jobs ?? Math.max(1, Math.min(availableParallelism() - 2, Math.floor(totalmem() / 3e9)))
  await loadModelInfo()

  const results: PackageResult[] = []
  const run = (dir: string) =>
    new Promise<PackageResult>((resolve) => {
      const child = fork(WORKER, [JSON.stringify({ dir, options: { corpus: options.corpus, valuesets: options.valuesets } })], {
        silent: true,
      })
      let result: PackageResult | undefined
      let stderr = ''
      child.stderr?.on('data', (chunk) => (stderr = `${stderr}${chunk}`.slice(-2000)))
      child.on('message', (message) => (result = message as PackageResult))
      child.on('close', (code) =>
        resolve(
          result ?? {
            dir, id: dir, cases: 0, matched: 0, mismatched: [], unscored: [], missingValueSets: [], fallbackValueSets: [], rebound: [],
            compileErrors: [], blocked: `the runner exited with code ${code} and no result: ${/^\w*Error.*$/m.exec(stderr)?.[0] ?? 'no error text'}`,
          },
        ),
      )
    })
  await Promise.all(
    Array.from({ length: Math.min(limit, queue.length) }, async () => {
      for (let dir = queue.shift(); dir !== undefined; dir = queue.shift()) results.push(await run(dir))
    }),
  )
  results.sort((a, b) => (a.id < b.id ? -1 : a.id > b.id ? 1 : 0))
  const measures = results.filter((r) => r.cases > 0 || r.blocked)
  for (const result of results) if (result.cases > 0 || result.blocked || result.compileErrors.length > 0) describeResult(result, write)

  const sum = (pick: (r: PackageResult) => number) => measures.reduce((n, r) => n + pick(r), 0)
  const ran = measures.filter((r) => !r.blocked)
  write('')
  write(`${measures.length} packages with test cases: ${ran.filter(passed).length} match fully, ` +
    `${ran.filter((r) => r.matched !== r.cases).length} differ, ` +
    `${ran.filter((r) => r.matched === r.cases && !passed(r)).length} match but have translator errors, ${measures.length - ran.length} blocked`)
  write(`${sum((r) => r.cases)} cases: ${sum((r) => r.matched)} match, ${sum((r) => r.mismatched.length)} differ, ` +
    `${sum((r) => r.unscored.length)} not scored, ${sum((r) => (r.blocked ? r.cases : 0))} in blocked packages`)
  if (options.json) {
    const { writeFile } = await import('node:fs/promises')
    await writeFile(options.json, `${JSON.stringify(results, null, 1)}\n`)
  }
  return measures.every(passed) ? 0 : 1
}

export { runOne }
