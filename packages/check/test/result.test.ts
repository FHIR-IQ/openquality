import { beforeAll, describe, expect, it } from 'vitest'
import type { Scorer } from '@openquality/runner'
import { checkRecord, messageFor, statusOf, unusable } from '../src/index.js'
import { MEASURE_ID, RIGHTS, exampleScorer, record } from './fixture.js'

const c = (d: number, x: number, e: number, n: number) => ({ denominator: d, 'denominator-exclusion': x, 'denominator-exception': e, numerator: n })
const PERIOD = { start: '2026-01-01', end: '2026-12-31' }

describe('statusOf', () => {
  it.each([
    [c(1, 0, 0, 1), 'increase', 'met'],
    [c(1, 0, 0, 0), 'increase', 'worth_checking'],
    [c(2, 0, 0, 1), 'increase', 'worth_checking'], // one of two visits
    [c(1, 0, 0, 1), 'decrease', 'worth_checking'],
    [c(1, 0, 0, 0), 'decrease', 'met'],
    [c(1, 1, 0, 0), 'increase', 'not_applicable'],
    [c(1, 0, 1, 0), 'increase', 'not_applicable'],
    [c(0, 0, 0, 0), 'increase', 'not_applicable'],
  ] as const)('%j, %s is better: %s', (counts, direction, status) => {
    expect(statusOf(counts, direction)).toBe(status)
  })
})

describe('messageFor', () => {
  it('has a sentence for every result of the three measures, and throws for any other measure', () => {
    const depression = 'cms/preventive-care-and-screening-screening-for-depression-and-follow-up-plan'
    const pressure = 'cms/preventive-care-and-screening-screening-for-high-blood-pressure-and-follow-up-documented'
    expect(messageFor(MEASURE_ID, 'worth_checking')).toBe('We did not find an HIV test result in your records. It may be recorded somewhere else. Worth asking your clinician.')
    expect(messageFor(pressure, 'met')).toBe('Your records show a blood pressure check at the visits this measure looks at, with follow-up where the measure asks for it.')
    expect(messageFor(depression, 'not_applicable')).toBe('This check did not apply, based on the records we have.')
    expect(messageFor(depression, 'could_not_check')).toBe('We could not check this.')
    expect(() => messageFor('cms/other', 'could_not_check')).toThrow('no wording')
    expect(() => messageFor('toString', 'met')).toThrow('no wording')
  })
})

describe('checkRecord', () => {
  let scorer: Scorer
  beforeAll(async () => {
    scorer = await exampleScorer()
  })
  const check = (person = record(), using = scorer) => checkRecord(using, RIGHTS, person, PERIOD, 'release 1')
  const status = async (...args: Parameters<typeof check>) => (await check(...args)).map((r) => r.status)

  it('tells the three clinical results apart', async () => {
    expect(await status()).toEqual(['met'])
    expect(await status(record({ active: false }))).toEqual(['worth_checking'])
    expect(await status(record({ language: 'none' }))).toEqual(['not_applicable'])
  })

  it('has exactly the fields of the contract', async () => {
    const [result] = await check()
    expect(result).toEqual({
      measure: MEASURE_ID, version: '1.0.0', title: 'Example', group: 1, status: 'met', message: 'Your records show an HIV test result.',
      period: PERIOD, valueSetRelease: 'release 1', recordsLoadedAt: '2026-12-31T10:00:00.000Z', sources: ['synthetic'], rights: RIGHTS,
    })
    const [failed] = await check(record({ birthDate: undefined }))
    expect(Object.keys(failed).sort()).toEqual(Object.keys(result).sort())
  })

  it('numbers the groups of a measure that has several', async () => {
    const two = await exampleScorer(['Numerator', 'Other Numerator'])
    expect((await check(record(), two)).map((r) => [r.group, r.status])).toEqual([[1, 'met'], [2, 'worth_checking']])
    expect((await check(record({ birthDate: undefined }), two)).map((r) => [r.group, r.status])).toEqual([[1, 'could_not_check'], [2, 'could_not_check']])
  })

  // Without a whole birth date the engine cannot tell the person's age, and
  // would leave them out of the population.
  it.each([undefined, '1984', '1984-03', '1984-02-31', ''])('does not check a patient whose birth date is %j', async (birthDate) => {
    expect(await status(record({ birthDate }))).toEqual(['could_not_check'])
    expect(await status(record({ birthDate, language: 'none' }))).toEqual(['could_not_check'])
  })

  it('does not check a patient with no stated sex when the measure reads it', async () => {
    const extension = [{ url: 'http://hl7.org/fhir/us/core/StructureDefinition/us-core-sex', valueCode: '248152002' }]
    const reads = { ...scorer, readsSex: true }
    expect(await status(record({ gender: 'female' }), reads)).toEqual(['could_not_check'])
    expect(await status(record({ extension }), reads)).toEqual(['met'])
  })

  it('does not check when the engine fails, or when the record does not hold one patient', async () => {
    expect(await status(record({ language: 'broken' }))).toEqual(['could_not_check'])
    expect(await status(record({ id: undefined }))).toEqual(['could_not_check'])
    expect(await status(record({}, { resources: [{ resourceType: 'Patient', id: 'p2' }] }))).toEqual(['could_not_check'])
    expect(await status(record({}, { resources: [null as never] }))).toEqual(['could_not_check'])
  })

  it('does not check with a measure that may not be offered', async () => {
    const { engine: _, ...without } = scorer
    expect(await status(record(), { ...without, state: { ...scorer.state, blocked: 'the CQL does not translate' } })).toEqual(['could_not_check'])
  })

  it('names only known sources', async () => {
    const [result] = await check(record({}, { sources: ['epic', 'Dr Zebulon', 'bcda', 'epic', 'another'] }))
    expect(result.sources).toEqual(['bcda', 'epic', 'other'])
  })
})

describe('unusable', () => {
  it('accepts a measure that can be offered, and names what is wrong with any other', async () => {
    const scorer = await exampleScorer()
    const { direction: _, ...undirected } = scorer
    expect(unusable(scorer)).toBeUndefined()
    expect(unusable({ ...scorer, state: { ...scorer.state, blocked: 'the CQL does not translate' } })).toBe('the CQL does not translate')
    expect(unusable({ ...scorer, state: { ...scorer.state, unresolvedCriteria: [{ group: 0, population: 'numerator', expression: 'X' }] } })).toMatch(/no "X"/)
    expect(unusable({ ...scorer, groups: [...scorer.groups, { codes: ['denominator', 'numerator'], notCalculated: 'ratio scoring' }] })).toMatch(/group 2.*ratio scoring/)
    expect(unusable({ ...scorer, groups: [{ codes: ['initial-population', 'numerator'] }] })).toMatch(/no denominator/)
    expect(unusable({ ...scorer, groups: [] })).toMatch(/no groups/)
    expect(unusable(undirected)).toMatch(/direction/)
    expect(unusable({ ...scorer, id: 'cms/other' })).toMatch(/wording/)
  })
})
