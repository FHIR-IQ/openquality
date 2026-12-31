import { writeFile } from 'node:fs/promises'
import { fileURLToPath } from 'node:url'
import { VALUESET_DIR, emptyPreparation, loadModelInfo, type PopulationScore } from '@openquality/runner'
import { defaultJobs, runWorkers } from '../workers.js'
import { describePreparation } from './test.js'
import type { Writer } from './validate.js'

export interface ScoreTask {
  dir: string
  corpus: string[]
  valuesets: string[]
  patients: string
  period: [string, string]
  sexFromBirthSex?: boolean
}

const WORKER = fileURLToPath(new URL('./score-worker.ts', import.meta.url))

export function describeScore(score: PopulationScore, write: Writer): void {
  write(`${score.id}`)
  write(`  ${score.title.trim()}`)
  if (score.blocked) {
    write(`  not scored: ${score.blocked}`)
    return describePreparation(score, write)
  }
  const better = score.direction === 'decrease' ? 'lower is better' : score.direction === 'increase' ? 'higher is better' : 'no direction stated'
  score.groups.forEach((group, i) => {
    const name = score.groups.length > 1 ? `group ${i + 1}: ` : ''
    const counts = Object.entries(group.counts).map(([code, n]) => `${code} ${n}`).join(', ')
    const rate = group.notCalculated ? `rate not calculated (${group.notCalculated})` : group.rate === undefined ? 'no rate' : `${(group.rate * 100).toFixed(1)}% (${better})`
    write(`  ${name}${rate}; ${counts}${score.direction && group.rate !== undefined ? `; ${group.gaps.length} patients with a gap` : ''}`)
  })
  if (score.directionCorrected) write("  direction taken from CMS's published measure, because the Measure resource codes the opposite")
  for (const c of score.unresolvedCriteria) write(`  WARNING: group ${c.group + 1} ${c.population} is always 0, because the CQL defines no "${c.expression}"`)
  if (score.sexNotStated > 0) {
    write(`  WARNING: this logic reads the us-core-sex extension, and ${score.sexNotStated} of ${score.patients + score.failed.length} patients do not carry it, so its tests of sex fail for them`)
  }
  for (const { patient, reason } of score.failed) write(`  patient ${patient} not scored: ${reason}`)
  describePreparation(score, write)
}

export const allScored = (scores: PopulationScore[]): boolean => scores.every((s) => !s.blocked && s.patients > 0 && s.failed.length === 0)

/** Exit code 0 only when every measure ran and every patient was evaluated in it. */
export async function runScore(
  dirs: string[],
  options: { corpus: string[]; valuesets?: string[]; patients: string; period: string; jobs?: number; json?: string; sexFromBirthsex?: boolean },
  write: Writer,
): Promise<number> {
  const dates = /^\d{4}$/.test(options.period) ? [`${options.period}-01-01`, `${options.period}-12-31`] : options.period.split('/')
  if (dates.length !== 2 || !dates.every((d) => /^\d{4}-\d{2}-\d{2}$/.test(d)) || dates[0] > dates[1]) {
    write(`--period must be a year or start/end dates such as 2026-01-01/2026-12-31, not ${options.period}`)
    return 1
  }
  await loadModelInfo()
  const tasks: ScoreTask[] = dirs.map((dir) => ({
    dir, corpus: options.corpus, valuesets: options.valuesets ?? [VALUESET_DIR], patients: options.patients, period: dates as [string, string],
    sexFromBirthSex: options.sexFromBirthsex,
  }))
  const scores = await runWorkers<ScoreTask, PopulationScore>(WORKER, tasks, options.jobs ?? defaultJobs(), ({ dir }, blocked) => ({
    ...emptyPreparation(), id: dir, title: dir, directionCorrected: false, skipped: [], sexNotStated: 0, patients: 0, groups: [], failed: [], blocked,
  }))
  for (const score of scores) describeScore(score, write)
  const skipped = new Set(scores.flatMap((s) => s.skipped))
  if (skipped.size > 0) write(`Files without exactly one patient, not read: ${[...skipped].sort().join(', ')}`)
  if (options.json) await writeFile(options.json, `${JSON.stringify(scores, null, 1)}\n`)
  return allScored(scores) ? 0 : 1
}
