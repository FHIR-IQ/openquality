import { Calculator, type CalculatorTypes } from 'fqm-execution'
import { ELM_CACHE_DIR, closureOf, compile, type CompileResult, type ElmDocument, type LibrarySources, type Rebinding } from './compile.js'
import { resolveValueSets } from './valuesets.js'

/** The engine's own FHIR Bundle type, taken from its signature. */
export type EngineBundle = Parameters<typeof Calculator.calculate>[0]

interface Resource {
  resourceType: string
  id?: string
  [key: string]: unknown
}
interface ReportPopulation {
  code?: { coding?: { code?: string }[] }
  count?: number
}
interface MeasureReport extends Resource {
  period: { start: string; end: string }
  group?: { population?: ReportPopulation[] }[]
}
export interface TestBundle {
  resourceType: 'Bundle'
  entry: { resource: Resource }[]
}
export interface MeasureResource extends Resource {
  name: string
  library?: string[]
  group?: { population?: { code?: ReportPopulation['code']; criteria?: { expression?: string } }[]; extension?: { url: string; valueCode?: string }[] }[]
}

export interface Difference {
  group: number
  population: string
  expected: number
  actual: number
}

export interface DeckResult {
  cases: number
  matched: number
  mismatched: { name: string; differences: Difference[] }[]
  /** Cases no result was compared for, each with why. */
  unscored: { name: string; reason: string }[]
  /** Set when nothing was run. A blocked deck is neither a pass nor a failure. */
  blocked?: string
  missingValueSets: string[]
  /** Value sets read from a fallback directory rather than the first one. */
  fallbackValueSets: string[]
  compileErrors: string[]
  rebound: Rebinding[]
  /**
   * Populations whose criterion names no definition in the measure's CQL. The
   * engine answers 0 for them, which would look like a clinical result, so
   * nothing is compared and the measure is not reported as passing.
   */
  unresolvedCriteria: { group: number; population: string; expression: string }[]
}

export const emptyPreparation = (): Preparation => ({
  missingValueSets: [], fallbackValueSets: [], compileErrors: [], rebound: [], unresolvedCriteria: [],
})

/** A result in which nothing has run yet. */
export const emptyDeck = (): DeckResult => ({ cases: 0, matched: 0, mismatched: [], unscored: [], ...emptyPreparation() })

const libraryUrl = (name: string) => `http://openquality.us/Library/${name}`

/** The measure, its ELM and its value sets, as the one Bundle the engine takes. */
function measureBundle(measure: MeasureResource, root: string, elm: Map<string, ElmDocument>, valueSets: unknown[]) {
  const libraries = [...elm].map(([name, document]) => ({
    resourceType: 'Library',
    id: name,
    name,
    url: libraryUrl(name),
    version: document.library.identifier.version,
    status: 'active',
    type: { coding: [{ code: 'logic-library' }] },
    content: [{ contentType: 'application/elm+json', data: Buffer.from(JSON.stringify(document)).toString('base64') }],
  }))
  return {
    resourceType: 'Bundle',
    type: 'collection',
    entry: [{ ...measure, library: [libraryUrl(root)] }, ...libraries, ...valueSets].map((resource) => ({ resource })),
  } as unknown as EngineBundle
}

/** A test case with everything needed to compare a result with it. */
export interface TestCase {
  name: string
  patient: string
  report: MeasureReport
  /** First and last day of the measurement period. */
  period: [start: string, end: string]
  /** The case without its expected MeasureReport. */
  bundle: TestBundle
}

/** Reads a test Bundle, or says why no result can be compared with it. */
export function readCase(name: string, bundle: TestBundle): TestCase | { name: string; reason: string } {
  const resources = bundle.entry.map((e) => e.resource)
  const report = resources.find((r) => r.resourceType === 'MeasureReport') as MeasureReport | undefined
  const patients = resources.filter((r) => r.resourceType === 'Patient')
  if (!report || !statesPopulations(report) || patients.length !== 1 || !patients[0].id) return { name, reason: unscorable(report, patients.length) }
  return {
    name,
    patient: patients[0].id,
    report,
    period: [report.period.start.slice(0, 10), report.period.end.slice(0, 10)],
    bundle: { ...bundle, entry: bundle.entry.filter((e) => e.resource.resourceType !== 'MeasureReport') },
  }
}

/** Whether a report has any count to compare. One with none would match whatever the logic does. */
const statesPopulations = (report: MeasureReport): boolean =>
  (report.group ?? []).some((g) => g.population?.some((p) => isCompared(p.code?.coding?.[0]?.code)))

/**
 * Whether a population's count is a membership count. An observation is a
 * value, not a count. MADiE writes it under several codes, all ending the same way.
 */
export const isCompared = (code: string | undefined): code is string => code !== undefined && !code.endsWith('-observation')

function unscorable(report: MeasureReport | undefined, patients: number): string {
  if (!report) return 'it carries no expected MeasureReport'
  if (!statesPopulations(report)) return 'its MeasureReport states no expected populations'
  return patients === 1 ? 'its Patient has no id' : `it has ${patients} patients, and one is needed`
}

/** Population counts for one group: episodes when the measure counts them, otherwise 0 or 1. */
export function countOf(group: CalculatorTypes.DetailedPopulationGroupResult | undefined, population: string): number {
  const holds = (results: { populationType: string; result: boolean }[] | undefined) =>
    results?.some((r) => r.populationType === population && r.result) ?? false
  if (group?.episodeResults) return group.episodeResults.filter((e) => holds(e.populationResults)).length
  return holds(group?.populationResults) ? 1 : 0
}

/** What stands behind a result: the state of the CQL and of the value sets it was run with. */
export type Preparation = Pick<DeckResult, 'blocked' | 'missingValueSets' | 'fallbackValueSets' | 'compileErrors' | 'rebound' | 'unresolvedCriteria'>

/**
 * Everything the engine needs to run a measure, or why it cannot be run.
 *
 * Fails closed. A measure that does not translate, or that references a value
 * set with no codes to hand, is reported as blocked instead of being run: an
 * engine answers "not a member" for a value set it does not have, and that
 * would look like a clinical result.
 */
export async function prepareMeasure(
  measure: MeasureResource,
  root: string,
  sources: LibrarySources,
  models: Map<string, string>,
  valueSetDirs: string[],
): Promise<{ state: Preparation; bundle?: EngineBundle }> {
  const compiled: CompileResult = compile(root, sources, models, { cacheDir: ELM_CACHE_DIR })
  const state: Preparation = { ...emptyPreparation(), compileErrors: compiled.errors, rebound: compiled.rebound }
  if (compiled.elm.size < closureOf(root, sources).names.length || compiled.elm.size === 0) {
    return { state: { ...state, blocked: 'the CQL does not translate' } }
  }
  // A definition with an error in it is left out of the ELM, and the engine then
  // answers for a measure nobody wrote. The one error it can still run with is
  // overload ambiguity, which describes a choice the engine makes at run time.
  if (compiled.errors.some((error) => !error.includes('indistinguishable at runtime'))) {
    return { state: { ...state, blocked: 'the translator reports errors in the CQL' } }
  }
  const defined = new Set((compiled.elm.get(root)?.library.statements?.def ?? []).map((d) => d.name))
  measure.group?.forEach((group, i) => {
    for (const { code, criteria } of group.population ?? []) {
      if (!criteria?.expression || defined.has(criteria.expression)) continue
      state.unresolvedCriteria.push({ group: i, population: code?.coding?.[0]?.code ?? '', expression: criteria.expression })
    }
  })
  const needed = new Set<string>()
  for (const document of compiled.elm.values()) for (const v of document.library.valueSets?.def ?? []) needed.add(v.id)
  const { store: valueSets, fallback } = await resolveValueSets([...needed], valueSetDirs)
  state.fallbackValueSets = fallback
  state.missingValueSets = [...needed].filter((url) => !valueSets.has(url)).sort()
  if (state.missingValueSets.length > 0) {
    return { state: { ...state, blocked: `${state.missingValueSets.length} of ${needed.size} value sets have no complete expansion available` } }
  }
  return { state, bundle: measureBundle(measure, root, compiled.elm, [...needed].sort().map((url) => valueSets.get(url))) }
}

/** Runs a prepared measure over patients with distinct ids. A patient the CQL cannot evaluate is in `failed`. */
export async function evaluatePatients(bundle: EngineBundle, [measurementPeriodStart, measurementPeriodEnd]: [string, string], patients: { patient: string; bundle: TestBundle }[]) {
  const evaluate = async (some: typeof patients) =>
    (await Calculator.calculate(bundle, some.map((c) => c.bundle as unknown as EngineBundle), {
      measurementPeriodStart,
      measurementPeriodEnd,
      calculateHTML: false,
      calculateSDEs: false,
      calculateClauseCoverage: false,
    })).results
  // One patient the CQL cannot evaluate stops the engine for the whole batch.
  // Then each case is run alone, so that only that patient goes unscored.
  const failed = new Map<string, string>()
  const results = await evaluate(patients).catch(async () => {
    const alone = []
    for (const one of patients) {
      try {
        alone.push(...(await evaluate([one])))
      } catch (err) {
        failed.set(one.patient, String((err as Error)?.message ?? err).split('\n')[0])
      }
    }
    return alone
  })
  return { results: new Map(results.map((r) => [r.patientId, r])), failed }
}

/**
 * Runs a measure over its test cases and compares every population count with
 * the MeasureReport each case carries.
 */
export async function scoreDeck(
  measure: MeasureResource,
  root: string,
  sources: LibrarySources,
  models: Map<string, string>,
  valueSetDirs: string[],
  cases: { name: string; bundle: TestBundle }[],
): Promise<DeckResult> {
  const { state, bundle } = await prepareMeasure(measure, root, sources, models, valueSetDirs)
  const result: DeckResult = { ...emptyDeck(), ...state, cases: cases.length }
  if (!bundle) return result

  // The engine takes many patients at once and keys results by patient id, so a
  // batch is one measurement period and no repeated patient id.
  const batches = new Map<string, TestCase[]>()
  const bases = new Set(measure.group?.flatMap((g) => g.extension ?? []).filter((e) => e.url.endsWith('-populationBasis')).map((e) => e.valueCode))
  const unresolved = new Set(state.unresolvedCriteria.map((c) => `${c.group}|${c.population}`))
  for (const { name, bundle: testCase } of cases) {
    const read = readCase(name, testCase)
    if ('reason' in read) {
      result.unscored.push(read)
      continue
    }
    // The engine keys episodes by id, so two episodes with one id come back as one.
    const episodes = testCase.entry.filter((e) => bases.has(e.resource.resourceType)).map((e) => `${e.resource.resourceType}/${e.resource.id}`)
    const repeated = episodes.find((id, i) => episodes.indexOf(id) !== i)
    if (repeated) {
      result.unscored.push({ name, reason: `two resources in it are ${repeated}` })
      continue
    }
    const period = read.period.join('|')
    let key = period
    for (let n = 1; batches.get(key)?.some((c) => c.patient === read.patient); n++) key = `${period}|${n}`
    batches.set(key, [...(batches.get(key) ?? []), read])
  }

  for (const [key, batch] of batches) {
    const [measurementPeriodStart, measurementPeriodEnd] = key.split('|')
    const { results: byPatient, failed } = await evaluatePatients(bundle, [measurementPeriodStart, measurementPeriodEnd], batch)
    for (const testCase of batch) {
      const actual = byPatient.get(testCase.patient)
      if (!actual) {
        result.unscored.push({ name: testCase.name, reason: failed.has(testCase.patient) ? `the engine stopped: ${failed.get(testCase.patient)}` : 'the engine returned no result' })
        continue
      }
      const differences: Difference[] = []
      testCase.report.group?.forEach((group, i) => {
        for (const population of group.population ?? []) {
          const code = population.code?.coding?.[0]?.code
          if (!isCompared(code) || unresolved.has(`${i}|${code}`)) continue
          const expected = population.count ?? 0
          const got = countOf(actual.detailedResults?.[i], code)
          if (got !== expected) differences.push({ group: i, population: code, expected, actual: got })
        }
      })
      if (differences.length > 0) result.mismatched.push({ name: testCase.name, differences })
      else result.matched++
    }
  }
  result.mismatched.sort((a, b) => (a.name < b.name ? -1 : 1))
  return result
}
