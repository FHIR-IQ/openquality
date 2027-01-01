import { readPatient, scoreGroup, scorePatients, statesSex, type Direction, type Scorer } from '@openquality/runner'
import { hasWording, messageFor } from './wording.js'

/**
 * Turns one person's record into results that hold nothing from the record
 * except when it was loaded and from which kinds of source.
 */

export type Status = 'worth_checking' | 'met' | 'not_applicable' | 'could_not_check'

export interface CheckResult {
  measure: string
  version: string
  title: string
  /** 1, or the rate's number when a measure has several. */
  group: number
  status: Status
  message: string
  period: { start: string; end: string }
  /** As stated by whoever runs the service. */
  valueSetRelease: string
  recordsLoadedAt: string | null
  sources: string[]
  rights: { statement?: string; notices: { path: string; field: string; text: string }[] }
}

type Json = Record<string, any>

export interface PersonRecord {
  patient: Json
  /** Everything else that was read. A second Patient here makes the record unusable. */
  resources: Json[]
  loadedAt: string | null
  sources: string[]
}

const SOURCES = new Set(['synthetic', 'fasten', 'epic', 'oracle', 'athena', 'bluebutton', 'bcda'])

/** The runner's own rule for a gap decides, so this and `oq score` cannot disagree. */
export function statusOf(counts: Record<string, number>, direction: Direction): Exclude<Status, 'could_not_check'> {
  const { rate, gaps } = scoreGroup([{ patient: '', counts }], direction)
  // No rate means nobody is left in the denominator.
  if (rate === undefined) return 'not_applicable'
  return gaps.length > 0 ? 'worth_checking' : 'met'
}

/** Why a measure may not be offered, or undefined when it may. */
export function unusable(scorer: Scorer): string | undefined {
  const { state, groups, direction, id } = scorer
  if (state.blocked || !scorer.engine) return state.blocked ?? 'it has no engine'
  const [missing] = state.unresolvedCriteria
  if (missing) return `group ${missing.group + 1} ${missing.population}: the CQL defines no "${missing.expression}"`
  if (groups.length === 0) return 'it has no groups'
  for (const [g, { codes, notCalculated }] of groups.entries()) {
    if (notCalculated) return `group ${g + 1} has no rate: ${notCalculated}`
    const absent = ['denominator', 'numerator'].find((code) => !codes.includes(code))
    if (absent) return `group ${g + 1} has no ${absent}`
  }
  if (!direction) return 'it does not say which direction is better'
  return hasWording(id) ? undefined : 'it has no wording'
}

/** A whole date that exists. With only a year, logic that tests age cannot decide, and the person drops out of the population. */
function isDate(value: unknown): boolean {
  if (typeof value !== 'string' || !/^\d{4}-\d{2}-\d{2}$/.test(value)) return false
  const date = new Date(`${value}T00:00:00Z`)
  return !Number.isNaN(date.getTime()) && date.toISOString().startsWith(value)
}

/** One status per group, or undefined when the record could not be checked. Never says why: an engine's error can quote the record. */
async function statuses(scorer: Scorer, { patient, resources }: PersonRecord, period: [string, string]): Promise<Status[] | undefined> {
  try {
    if (unusable(scorer) || !isDate(patient.birthDate) || (scorer.readsSex && !statesSex(patient))) return undefined
    const read = readPatient({ entry: [patient, ...resources].map((resource) => ({ resource })) }, scorer.types)
    if (!read) return undefined
    const counts = (await scorePatients(scorer, period, [read])).scores.get(read.patient)
    return counts?.map((own) => statusOf(own, scorer.direction as Direction))
  } catch {
    return undefined
  }
}

export async function checkRecord(
  scorer: Scorer,
  rights: CheckResult['rights'],
  record: PersonRecord,
  period: CheckResult['period'],
  valueSetRelease: string,
): Promise<CheckResult[]> {
  const found = await statuses(scorer, record, [period.start, period.end])
  const sources = [...new Set(record.sources.map((s) => (SOURCES.has(s) ? s : 'other')))].sort()
  return resultsFor(scorer, rights, found, period, valueSetRelease, record.loadedAt, sources)
}

/** The results when there is no record to check, because it could not be read. */
export const notChecked = (scorer: Scorer, rights: CheckResult['rights'], period: CheckResult['period'], valueSetRelease: string): CheckResult[] =>
  resultsFor(scorer, rights, undefined, period, valueSetRelease, null, [])

function resultsFor(
  { id, version, title, groups }: Scorer,
  rights: CheckResult['rights'],
  found: Status[] | undefined,
  period: CheckResult['period'],
  valueSetRelease: string,
  recordsLoadedAt: string | null,
  sources: string[],
): CheckResult[] {
  return Array.from({ length: Math.max(1, groups.length) }, (_, g) => {
    const status = found?.[g] ?? 'could_not_check'
    return {
      measure: id, version, title, group: g + 1, status, message: messageFor(id, status),
      period, valueSetRelease, recordsLoadedAt, sources, rights,
    }
  })
}
