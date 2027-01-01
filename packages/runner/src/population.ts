import { readFile, readdir } from 'node:fs/promises'
import { join } from 'node:path'
import { parseHeader, parseManifest, type CorpusPackage } from '@openquality/core'
import { directionOf, type Direction } from './direction.js'
import { sourcesFor } from './package.js'
import { sexFromBirthSex, statesSex, withProfiles } from './profiles.js'
import { countOf, evaluatePatients, isCompared, prepareMeasure, type EngineBundle, type MeasureResource, type Preparation, type TestBundle } from './score.js'

/**
 * Runs measures over a population: one FHIR Bundle per patient, with no
 * expected result. This is how a package is used, as opposed to how it is tested.
 */

export interface GroupScore {
  /** Totals over all patients, by population code. */
  counts: Record<string, number>
  /** Numerator over denominator, after exclusions and exceptions. Absent when nobody is left to count, or when `notCalculated` says why. */
  rate?: number
  /** Why this group gets no rate and no gaps: its score is more than one count over another. */
  notCalculated?: string
  /** Patients counted in the rate whose result is the one the measure wants fewer of. */
  gaps: string[]
}

export interface PopulationScore extends Preparation {
  id: string
  title: string
  /** Which way the measure wants its rate to move. Without one there are no gaps. */
  direction?: Direction
  /** The Measure resource codes the opposite of what CMS publishes (see direction.ts). */
  directionCorrected: boolean
  /** Patients who do not state the sex this logic reads, so any test of it fails for them. */
  sexNotStated: number
  /** Files that do not hold exactly one patient. */
  skipped: string[]
  patients: number
  groups: GroupScore[]
  /** Patients the CQL could not evaluate, each with why. They are in no count. */
  failed: { patient: string; reason: string }[]
}

type Json = Record<string, any>

/**
 * A patient Bundle as an engine needs it. Synthea and other exporters link
 * entries by `urn:uuid:`, which logic that follows `Encounter/123` cannot
 * resolve, and QI-Core logic selects resources by profile (see profiles.ts).
 */
export function readPatient(bundle: Json, types: ReadonlySet<string>): { patient: string; bundle: TestBundle } | undefined {
  const entries = (bundle.entry ?? []) as { fullUrl?: string; resource: Json }[]
  const patients = entries.filter((e) => e.resource?.resourceType === 'Patient')
  if (patients.length !== 1 || !patients[0].resource.id) return undefined
  const local = new Map(entries.filter((e) => e.fullUrl?.startsWith('urn:')).map((e) => [e.fullUrl!, `${e.resource.resourceType}/${e.resource.id}`]))
  const relink = (node: unknown): unknown => {
    if (Array.isArray(node)) return node.map(relink)
    if (!node || typeof node !== 'object') return node
    return Object.fromEntries(Object.entries(node).map(([key, value]) => [key, key === 'reference' && typeof value === 'string' ? (local.get(value) ?? value) : relink(value)]))
  }
  const entry = entries
    .filter((e) => types.has(e.resource.resourceType))
    .map((e) => ({ resource: withProfiles(relink(e.resource) as Json) }))
  return { patient: patients[0].resource.id, bundle: { resourceType: 'Bundle', type: 'collection', entry } as unknown as TestBundle }
}

/**
 * The resource types the compiled logic retrieves. The rest of an export, often
 * most of its size, cannot affect the result.
 */
export function retrievedTypes(bundle: { entry?: unknown[] }): Set<string> {
  const types = new Set(['Patient'])
  const walk = (node: unknown): void => {
    if (!node || typeof node !== 'object') return
    const { type, dataType } = node as Json
    if (type === 'Retrieve' && typeof dataType === 'string') types.add(dataType.replace(/^\{.*\}/, ''))
    Object.values(node).forEach(walk)
  }
  for (const { resource } of (bundle.entry ?? []) as { resource?: Json }[]) {
    for (const content of resource?.content ?? []) {
      if (content.contentType === 'application/elm+json') walk(JSON.parse(Buffer.from(content.data, 'base64').toString('utf8')))
    }
  }
  return types
}

/**
 * Why a group's score is not a numerator count over a denominator count. A
 * ratio or continuous variable measure can add up observed values, such as
 * inpatient days, and this command does not read those values.
 */
export function notCalculated(measure: Json, group: Json): string | undefined {
  const own = (group.extension ?? []).find((e: Json) => String(e.url).endsWith('/cqfm-scoring'))?.valueCodeableConcept
  const scoring: string | undefined = (own ?? measure.scoring)?.coding?.[0]?.code
  if (scoring !== 'proportion') return scoring ? `${scoring} scoring` : 'no scoring type stated'
  return (group.population ?? []).some((p: Json) => p.code?.coding?.[0]?.code?.endsWith('-observation')) ? 'it uses observed values' : undefined
}

/** Scores one proportion group from the counts of each patient in it. */
export function scoreGroup(patients: { patient: string; counts: Record<string, number> }[], direction: Direction | undefined): GroupScore {
  const counts: Record<string, number> = {}
  const gaps: string[] = []
  for (const { patient, counts: own } of patients) {
    for (const [code, n] of Object.entries(own)) counts[code] = (counts[code] ?? 0) + n
    const eligible = (own.denominator ?? 0) - (own['denominator-exclusion'] ?? 0) - (own['denominator-exception'] ?? 0)
    const met = (own.numerator ?? 0) - (own['numerator-exclusion'] ?? 0)
    if (eligible > 0 && direction && (direction === 'decrease' ? met > 0 : met < eligible)) gaps.push(patient)
  }
  if (!('denominator' in counts)) return { counts, gaps: [] }
  const denominator = counts.denominator - (counts['denominator-exclusion'] ?? 0) - (counts['denominator-exception'] ?? 0)
  const numerator = (counts.numerator ?? 0) - (counts['numerator-exclusion'] ?? 0)
  return { counts, gaps, ...(denominator > 0 ? { rate: numerator / denominator } : {}) }
}

/** A measure made ready to run, or why it cannot be. Holds nothing about any patient. */
export interface Scorer {
  id: string
  version: string
  title: string
  direction?: Direction
  directionCorrected: boolean
  /** The populations counted in each group, and why a group gets no rate, if it does not. */
  groups: { codes: string[]; notCalculated?: string }[]
  /** Resource types the logic retrieves. Empty when blocked. */
  types: ReadonlySet<string>
  /** Whether the measure's own logic reads the patient's sex. */
  readsSex: boolean
  state: Preparation
  /** Absent when `state.blocked` says why. */
  engine?: EngineBundle
}

export async function prepareScorer(
  dir: string,
  corpus: Map<string, CorpusPackage>,
  models: Map<string, string>,
  valueSetDirs: string[],
): Promise<Scorer> {
  const parsed = parseManifest(await readFile(join(dir, 'openquality.yaml'), 'utf8'))
  if (!parsed.ok) throw new Error(`${dir}: openquality.yaml does not parse`)
  const { manifest } = parsed
  const path = (type: string) => manifest.artifacts.find((a) => a.type === type)?.path
  const cqlPath = path('cql')
  const measurePath = path('fhir/Measure')
  if (!cqlPath || !measurePath) throw new Error(`${manifest.id} has no CQL measure`)
  const root = parseHeader(await readFile(join(dir, cqlPath), 'utf8'))?.name
  if (!root) throw new Error(`${cqlPath} declares no library name and version`)
  const measure = JSON.parse(await readFile(join(dir, measurePath), 'utf8')) as MeasureResource & Json
  const sources = await sourcesFor(dir, manifest, corpus)
  const { state, bundle } = await prepareMeasure(measure, root, sources, models, valueSetDirs)
  const { direction, corrected } = directionOf(manifest.id, measure)
  return {
    id: manifest.id,
    version: manifest.version,
    title: manifest.measure?.title ?? manifest.id,
    ...(direction ? { direction } : {}),
    directionCorrected: corrected,
    groups: (measure.group ?? []).map((g: Json) => {
      const why = notCalculated(measure, g)
      return { codes: (g.population ?? []).map((p: Json) => p.code?.coding?.[0]?.code).filter(isCompared), ...(why ? { notCalculated: why } : {}) }
    }),
    types: bundle ? retrievedTypes(bundle) : new Set(),
    // The measure's own library only: supplemental data reads sex too, but in no population.
    readsSex: /\bPatient\.sex\b/.test(sources.get(root) ?? ''),
    state,
    ...(bundle ? { engine: bundle } : {}),
  }
}

/**
 * Counts for patients held in memory, one record per group. Their ids must be
 * distinct, because the engine keys results by id. A patient is in `scores` or
 * in `failed`, never in both.
 */
export async function scorePatients(
  scorer: Scorer,
  period: [string, string],
  patients: { patient: string; bundle: TestBundle }[],
): Promise<{ scores: Map<string, Record<string, number>[]>; failed: Map<string, string> }> {
  if (!scorer.engine) throw new Error(`${scorer.id} is blocked: ${scorer.state.blocked}`)
  const scores = new Map<string, Record<string, number>[]>()
  const { results, failed } = await evaluatePatients(scorer.engine, period, patients)
  for (const { patient } of patients) {
    const result = results.get(patient)
    if (!result) {
      if (!failed.has(patient)) failed.set(patient, 'the engine returned no result')
      continue
    }
    scores.set(patient, scorer.groups.map(({ codes }, g) => Object.fromEntries(codes.map((code) => [code, countOf(result.detailedResults?.[g], code)]))))
  }
  return { scores, failed }
}

export async function scorePopulation(
  dir: string,
  corpus: Map<string, CorpusPackage>,
  models: Map<string, string>,
  valueSetDirs: string[],
  patientsDir: string,
  period: [string, string],
  options: { sexFromBirthSex?: boolean } = {},
): Promise<PopulationScore> {
  const scorer = await prepareScorer(dir, corpus, models, valueSetDirs)
  const { id, title, direction, directionCorrected, state, types, readsSex } = scorer
  const score: PopulationScore = { id, title, ...(direction ? { direction } : {}), directionCorrected, patients: 0, groups: [], failed: [], skipped: [], sexNotStated: 0, ...state }
  if (!scorer.engine) return score

  const perGroup: { patient: string; counts: Record<string, number> }[][] = scorer.groups.map(() => [])

  const seen = new Map<string, string>()
  const files = (await readdir(patientsDir)).filter((f) => f.endsWith('.json')).sort()
  // A few at a time: one export can be tens of megabytes.
  for (let i = 0; i < files.length; i += 10) {
    const batch = []
    for (const file of files.slice(i, i + 10)) {
      const raw = JSON.parse(await readFile(join(patientsDir, file), 'utf8')) as Json
      const read = readPatient(raw, types)
      if (!read) {
        score.skipped.push(file)
        continue
      }
      // The engine keys results by patient id, so a second file would be counted
      // with the first one's result, or the first with the second's.
      const earlier = seen.get(read.patient)
      if (earlier !== undefined) {
        score.failed.push({ patient: read.patient, reason: `${file} was not read, because ${earlier} has the same patient id` })
        continue
      }
      seen.set(read.patient, file)
      if (readsSex) {
        for (const e of (read.bundle as Json).entry as { resource: Json }[]) {
          if (e.resource.resourceType !== 'Patient') continue
          if (options.sexFromBirthSex) e.resource = sexFromBirthSex(e.resource)
          if (!statesSex(e.resource)) score.sexNotStated++
        }
      }
      batch.push(read)
    }
    if (batch.length === 0) continue
    const { scores, failed } = await scorePatients(scorer, period, batch)
    for (const { patient } of batch) {
      const counts = scores.get(patient)
      if (!counts) {
        score.failed.push({ patient, reason: failed.get(patient) as string })
        continue
      }
      score.patients++
      counts.forEach((own, g) => perGroup[g].push({ patient, counts: own }))
    }
  }
  score.groups = perGroup.map((patients, g) => {
    const why = scorer.groups[g].notCalculated
    if (!why) return scoreGroup(patients, direction)
    return { counts: scoreGroup(patients, undefined).counts, gaps: [], notCalculated: why }
  })
  return score
}
