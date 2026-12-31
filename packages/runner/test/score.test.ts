import { readFileSync } from 'node:fs'
import { mkdtemp, writeFile } from 'node:fs/promises'
import { tmpdir } from 'node:os'
import { join } from 'node:path'
import { beforeAll, describe, expect, it } from 'vitest'
import { MODELINFO, closureOf, compile, rebindIncludes, resolveValueSets, scoreDeck, type LibrarySources, type MeasureResource, type TestBundle } from '../src/index.js'

// The smallest model the translator accepts. The real model files are fetched
// at run time, and these tests must not need the network.
const MODEL = `<?xml version="1.0" encoding="UTF-8"?>
<modelInfo name="FHIR" version="4.0.1" url="http://hl7.org/fhir" targetQualifier="fhir" patientClassName="FHIR.Patient" patientBirthDatePropertyName="birthDate.value"
  xmlns="urn:hl7-org:elm-modelinfo:r1" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance">
  <requiredModelInfo name="System" version="1.0.0"/>
  <typeInfo xsi:type="ClassInfo" namespace="FHIR" name="Patient" identifier="http://hl7.org/fhir/StructureDefinition/Patient" retrievable="true" baseType="System.Any">
    <element name="active" elementType="System.Boolean"/>
  </typeInfo>
</modelInfo>`

const MODELS = new Map([
  ['System|1.0.0', readFileSync(new URL('./fixtures/system-modelinfo.xml', import.meta.url), 'utf8')],
  ['FHIR|4.0.1', MODEL],
])

const CQL = (numerator: string, valueset = '') => `library Example version '1.0.0'
using FHIR version '4.0.1'
${valueset}
parameter "Measurement Period" Interval<DateTime>
context Patient
define "Initial Population": true
define "Denominator": true
define "Numerator": ${numerator}`

const population = (code: string, count?: number) => ({
  code: { coding: [{ system: 'http://terminology.hl7.org/CodeSystem/measure-population', code }] },
  ...(count === undefined ? { criteria: { language: 'text/cql-identifier', expression: { numerator: 'Numerator', denominator: 'Denominator' }[code] ?? 'Initial Population' } } : { count }),
})
const MEASURE = {
  resourceType: 'Measure',
  name: 'Example',
  url: 'http://example.org/Measure/Example',
  scoring: { coding: [{ code: 'proportion' }] },
  group: [{ population: [population('initial-population'), population('denominator'), population('numerator')] }],
} as unknown as MeasureResource

const testCase = (name: string, numerator: number, extra: object[] = []) => ({
  name,
  bundle: {
    resourceType: 'Bundle',
    entry: [
      { resource: { resourceType: 'Patient', id: name } },
      ...extra.map((resource) => ({ resource })),
      {
        resource: {
          resourceType: 'MeasureReport',
          period: { start: '2026-01-01', end: '2026-12-31' },
          group: [{ population: [population('initial-population', 1), population('denominator', 1), population('numerator', numerator), population('measure-population-observation', 7)] }],
        },
      },
    ],
  } as unknown as TestBundle,
})

describe('scoreDeck', () => {
  let valueSets: string
  beforeAll(async () => {
    valueSets = await mkdtemp(join(tmpdir(), 'oq-vs-'))
    await writeFile(join(valueSets, 'empty.json'), JSON.stringify({ resourceType: 'ValueSet', url: 'http://example.org/empty' }))
  })
  const run = (cql: string, cases: ReturnType<typeof testCase>[]) =>
    scoreDeck(MEASURE, 'Example', new Map([['Example', cql]]), MODELS, [valueSets], cases)

  it('counts a case whose populations all agree, and does not compare observation values', async () => {
    const result = await run(CQL('true'), [testCase('a', 1)])
    expect(result).toMatchObject({ cases: 1, matched: 1, mismatched: [], unscored: [] })
  })

  it('reports the population that differs', async () => {
    const result = await run(CQL('false'), [testCase('a', 1), testCase('b', 0)])
    expect(result.matched).toBe(1)
    expect(result.mismatched).toEqual([{ name: 'a', differences: [{ group: 0, population: 'numerator', expected: 1, actual: 0 }] }])
  })

  it('is blocked, not wrong, when a value set has no codes', async () => {
    const result = await run(CQL('true', `valueset "Empty": 'http://example.org/empty'`), [testCase('a', 1)])
    expect(result.blocked).toMatch(/1 of 1 value sets/)
    expect(result.missingValueSets).toEqual(['http://example.org/empty'])
    expect(result.matched).toBe(0)
  })

  it('is blocked when a library it includes is absent', async () => {
    const result = await run(CQL('true').replace('parameter', "include Absent version '1.0.0'\nparameter"), [testCase('a', 1)])
    expect(result.blocked ?? result.compileErrors.join()).toMatch(/Absent|translat/)
    expect(result.matched).toBe(0)
  })

  it('is blocked when a definition has an error, even though the rest translates', async () => {
    const result = await run(CQL('Undefined_Thing'), [testCase('a', 0)])
    expect(result.blocked).toBe('the translator reports errors in the CQL')
  })

  it('says why a case could not be scored', async () => {
    const noReport = testCase('a', 1)
    noReport.bundle.entry.pop()
    const twoPatients = testCase('b', 1, [{ resourceType: 'Patient', id: 'other' }])
    const result = await run(CQL('true'), [noReport, twoPatients])
    expect(result.unscored).toEqual([
      { name: 'a', reason: 'it carries no expected MeasureReport' },
      { name: 'b', reason: 'it has 2 patients, and one is needed' },
    ])
  })
})

describe('results that would look clinical and are not', () => {
  it('does not compare a population whose criterion names no definition, and says so', async () => {
    const result = await scoreDeck(MEASURE, 'Example', new Map([['Example', CQL('true').replace('define "Numerator"', 'define "numerator"')]]), MODELS, [], [testCase('a', 1)])
    expect(result.unresolvedCriteria).toEqual([{ group: 0, population: 'numerator', expression: 'Numerator' }])
    expect(result.mismatched).toEqual([])
  })

  it('does not score a case in which two episodes share an id', async () => {
    const byEncounter = { ...MEASURE, group: [{ ...MEASURE.group![0], extension: [{ url: 'http://example.org/cqfm-populationBasis', valueCode: 'Encounter' }] }] } as MeasureResource
    const encounter = { resourceType: 'Encounter', id: 'e1' }
    const result = await scoreDeck(byEncounter, 'Example', new Map([['Example', CQL('true')]]), MODELS, [], [testCase('a', 1, [encounter, encounter])])
    expect(result.unscored).toEqual([{ name: 'a', reason: 'two resources in it are Encounter/e1' }])
  })
})

describe('value sets that hold one page of a longer list', () => {
  const codes = (...list: string[]) => list.map((code) => ({ system: 's', code }))
  const url = (name: string) => `http://example.org/${name}`
  const write = async (sets: Record<string, object>) => {
    const dir = await mkdtemp(join(tmpdir(), 'oq-page-'))
    for (const [name, set] of Object.entries(sets)) await writeFile(join(dir, `${name}.json`), JSON.stringify({ resourceType: 'ValueSet', url: url(name), ...set }))
    return dir
  }
  const page = { expansion: { total: 3, contains: codes('1') } }

  it('are rebuilt from the codes and member sets they list', async () => {
    const dir = await write({
      group: { ...page, compose: { include: [{ valueSet: [url('member')] }, { system: 's', concept: [{ code: '3' }] }] } },
      member: { expansion: { total: 2, contains: codes('1', '2') } },
    })
    const { store } = await resolveValueSets([url('group')], [dir])
    expect(store.get(url('group'))?.expansion?.contains).toEqual(codes('1', '2', '3'))
  })

  it('count as missing when they cannot be made whole, and a later directory may supply them', async () => {
    const short = await write({ a: { ...page, compose: { include: [{ system: 's', concept: [{ code: '1' }] }] } } })
    // Two value sets in one include mean the codes in both, not in either.
    const intersect = await write({ a: { ...page, compose: { include: [{ valueSet: [url('m'), url('n')] }] } }, m: { expansion: { contains: codes('1', '2') } }, n: { expansion: { contains: codes('3') } } })
    const whole = await write({ a: { expansion: { total: 3, contains: codes('1', '2', '3') } } })
    expect((await resolveValueSets([url('a')], [short, intersect])).store.size).toBe(0)
    expect(await resolveValueSets([url('a')], [short, whole])).toMatchObject({ fallback: [url('a')] })
  })
})

describe('library versions', () => {
  const sources: LibrarySources = new Map([
    ['Root', `library Root version '1.0.0'\ninclude Shared version '1.0.0' called S\ndefine A: S.B`],
    ['Shared', `library Shared version '2.0.0'\ndefine B: 1`],
  ])

  it('follows includes to every library a measure needs', () => {
    expect([...closureOf('Root', sources).names].sort()).toEqual(['Root', 'Shared'])
  })

  it('reports each include it changes and leaves the source alone', () => {
    const { rebound } = rebindIncludes('Root', sources.get('Root')!, sources)
    expect(rebound).toEqual([{ library: 'Root', include: 'Shared', declared: '1.0.0', used: '2.0.0' }])
    expect(sources.get('Root')).toContain(`include Shared version '1.0.0'`)
  })

  it('does not translate a mismatched include unless told to rebind', () => {
    expect(compile('Root', sources, MODELS, { rebind: false }).errors.length).toBeGreaterThan(0)
    expect(compile('Root', sources, MODELS).errors).toEqual([])
  })
})

it('pins the model files to a commit', () => {
  expect(MODELINFO.ref).toMatch(/^[0-9a-f]{40}$/)
})
