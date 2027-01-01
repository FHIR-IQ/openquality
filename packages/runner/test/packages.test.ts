import { readFileSync } from 'node:fs'
import { mkdir, mkdtemp, writeFile } from 'node:fs/promises'
import { tmpdir } from 'node:os'
import { dirname, join } from 'node:path'
import { describe, expect, it } from 'vitest'
import { prepareScorer, scorePatients, scorePopulation, testPackage, testSqlPackage, type TestBundle } from '../src/index.js'

// Whole packages, written to a temporary directory and run from there.

const MODELS = new Map([
  ['System|1.0.0', readFileSync(new URL('./fixtures/system-modelinfo.xml', import.meta.url), 'utf8')],
  ['FHIR|4.0.1', `<?xml version="1.0" encoding="UTF-8"?>
<modelInfo name="FHIR" version="4.0.1" url="http://hl7.org/fhir" targetQualifier="fhir" patientClassName="FHIR.Patient" patientBirthDatePropertyName="birthDate.value"
  xmlns="urn:hl7-org:elm-modelinfo:r1" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance">
  <requiredModelInfo name="System" version="1.0.0"/>
  <typeInfo xsi:type="ClassInfo" namespace="FHIR" name="boolean" retrievable="false" baseType="System.Any">
    <element name="value" elementType="System.Boolean"/>
  </typeInfo>
  <typeInfo xsi:type="ClassInfo" namespace="FHIR" name="code" retrievable="false" baseType="System.Any">
    <element name="value" elementType="System.String"/>
  </typeInfo>
  <typeInfo xsi:type="ClassInfo" namespace="FHIR" name="Patient" identifier="http://hl7.org/fhir/StructureDefinition/Patient" retrievable="true" baseType="System.Any">
    <element name="active" elementType="FHIR.boolean"/>
    <element name="language" elementType="FHIR.code"/>
  </typeInfo>
</modelInfo>`],
])

// A patient whose language is "broken" stops the engine.
const CQL = `library Example version '1.0.0'
using FHIR version '4.0.1'
parameter "Measurement Period" Interval<DateTime>
context Patient
define "Initial Population": true
define "Denominator": if Patient.language.value = 'broken' then (singleton from {1, 2}) = 1 else true
define "Numerator": Patient.active.value`

const SQL = `-- @param: measurement_period_start timestamp Start
-- @param: measurement_period_end timestamp End
-- @relatedDependency: http://example.org/ViewDefinition/patients as patients
SELECT id AS patient_id, 1 AS initial_population, 1 AS denominator,
  CASE WHEN active AND CAST(seen AS TIMESTAMP) BETWEEN :measurement_period_start AND :measurement_period_end THEN 1 ELSE 0 END AS numerator
FROM patients`

const VIEW = {
  url: 'http://example.org/ViewDefinition/patients', resource: 'Patient',
  select: [{ column: [
    { name: 'id', path: 'getResourceKey()' }, { name: 'active', path: 'active', type: 'boolean' },
    { name: 'seen', path: 'language' }, { name: 'family', path: 'name.family.first()' },
  ] }],
}

const code = (value: string) => ({ coding: [{ system: 'http://terminology.hl7.org/CodeSystem/measure-population', code: value }] })
const EXPRESSIONS: Record<string, string> = { 'initial-population': 'Initial Population', denominator: 'Denominator', numerator: 'Numerator' }
const MEASURE = (scoring: string, extra: object[] = []) => ({
  resourceType: 'Measure', name: 'Example', url: 'http://example.org/Measure/Example', scoring: code(scoring), improvementNotation: code('increase'),
  group: [{ population: [...Object.entries(EXPRESSIONS).map(([key, expression]) => ({ code: code(key), criteria: { language: 'text/cql-identifier', expression } })), ...extra] }],
})

const patient = (id: string, active: boolean, extra: object = {}) => ({ resourceType: 'Patient', id, active, ...extra })
const bundle = (...resources: object[]) => ({ resourceType: 'Bundle', type: 'collection', entry: resources.map((resource) => ({ resource })) })
const report = (numerator: number) => ({
  resourceType: 'MeasureReport', period: { start: '2026-01-01', end: '2026-12-31' },
  group: [{ population: [{ code: code('initial-population'), count: 1 }, { code: code('denominator'), count: 1 }, { code: code('numerator'), count: numerator }] }],
})

async function write(files: Record<string, unknown>): Promise<string> {
  const dir = await mkdtemp(join(tmpdir(), 'oq-package-'))
  for (const [name, content] of Object.entries(files)) {
    await mkdir(dirname(join(dir, name)), { recursive: true })
    await writeFile(join(dir, name), typeof content === 'string' ? content : JSON.stringify(content))
  }
  return dir
}

const cqlPackage = (measure: object, tests: Record<string, object> = {}) =>
  write({
    'openquality.yaml': 'id: example/cql\nversion: 1.0.0\nlicense: MIT\nmeasure:\n  title: Example\nartifacts:\n  - path: cql/Example.cql\n    type: cql\n  - path: fhir/Measure.json\n    type: fhir/Measure\n',
    'cql/Example.cql': CQL, 'fhir/Measure.json': measure,
    ...Object.fromEntries(Object.entries(tests).map(([name, test]) => [`tests/${name}.json`, test])),
  })

describe('testPackage', () => {
  it('tells a match, a difference and a case the engine could not run apart', async () => {
    const dir = await cqlPackage(MEASURE('proportion'), {
      good: bundle(patient('p1', true), report(1)),
      wrong: bundle(patient('p2', false), report(1)),
      broken: bundle(patient('p3', true, { language: 'broken' }), report(1)),
    })
    const result = await testPackage(dir, new Map(), MODELS, [])
    expect(result).toMatchObject({ id: 'example/cql', cases: 3, matched: 1 })
    expect(result.mismatched).toEqual([{ name: 'wrong', differences: [{ group: 0, population: 'numerator', expected: 1, actual: 0 }] }])
    expect(result.unscored).toEqual([{ name: 'broken', reason: expect.stringMatching(/^the engine stopped: .+/) }])
  })
})

describe('scorePopulation', () => {
  const period: [string, string] = ['2026-01-01', '2026-12-31']
  const score = async (measure: object, patients: Record<string, object>) =>
    scorePopulation(await cqlPackage(measure), new Map(), MODELS, [], await write(patients), period)

  it('gives the rate, the gaps, and each patient it could not score', async () => {
    const result = await score(MEASURE('proportion'), {
      'a.json': bundle(patient('p1', true)), 'b.json': bundle(patient('p2', false)),
      'c.json': bundle(patient('p3', true, { language: 'broken' })), 'd.json': bundle(),
    })
    expect(result).toMatchObject({ patients: 2, skipped: ['d.json'], direction: 'increase' })
    expect(result.groups[0]).toMatchObject({ rate: 0.5, gaps: ['p2'], counts: { denominator: 2, numerator: 1 } })
    expect(result.failed).toEqual([{ patient: 'p3', reason: expect.stringMatching(/.+/) }])
  })

  it('does not count a patient twice when two files have one id', async () => {
    const result = await score(MEASURE('proportion'), { 'a.json': bundle(patient('p1', true)), 'b.json': bundle(patient('p1', false)) })
    expect(result.patients).toBe(1)
    expect(result.groups[0].counts.numerator).toBe(1)
    expect(result.failed).toEqual([{ patient: 'p1', reason: 'b.json was not read, because a.json has the same patient id' }])
  })

  it.each([
    ['ratio', [], 'ratio scoring'],
    ['continuous-variable', [], 'continuous-variable scoring'],
    ['proportion', [{ code: code('measure-observation'), criteria: { expression: 'Numerator' } }], 'it uses observed values'],
  ])('gives counts and no rate for %s scoring that is more than two counts', async (scoring, extra, why) => {
    const [group] = (await score(MEASURE(scoring, extra), { 'a.json': bundle(patient('p1', true)), 'b.json': bundle(patient('p2', false)) })).groups
    expect(group).toEqual({ counts: { 'initial-population': 2, denominator: 2, numerator: 1 }, gaps: [], notCalculated: why })
  })
})

describe('scoring records held in memory', () => {
  const period: [string, string] = ['2026-01-01', '2026-12-31']

  it('scores a patient without a directory', async () => {
    const dir = await cqlPackage(MEASURE('proportion'))
    const scorer = await prepareScorer(dir, new Map(), MODELS, [])
    expect(scorer).toMatchObject({ id: 'example/cql', version: '1.0.0', title: 'Example', direction: 'increase', readsSex: false })
    expect(scorer.groups).toEqual([{ codes: ['initial-population', 'denominator', 'numerator'] }])
    for (const active of [true, false]) {
      const one = bundle(patient('p1', active))
      const { scores, failed } = await scorePatients(scorer, period, [{ patient: 'p1', bundle: one as unknown as TestBundle }])
      const fromFolder = await scorePopulation(dir, new Map(), MODELS, [], await write({ 'a.json': one }), period)
      expect(scores.get('p1')).toEqual([{ 'initial-population': 1, denominator: 1, numerator: active ? 1 : 0 }])
      expect(scores.get('p1')).toEqual(fromFolder.groups.map((g) => g.counts))
      expect(failed.size).toBe(0)
    }
  })

  it('gives no score to a patient the engine could not evaluate', async () => {
    const scorer = await prepareScorer(await cqlPackage(MEASURE('proportion')), new Map(), MODELS, [])
    const broken = { patient: 'p1', bundle: bundle(patient('p1', true, { language: 'broken' })) as unknown as TestBundle }
    const { scores, failed } = await scorePatients(scorer, period, [broken])
    expect(scores.size).toBe(0)
    expect([...failed.keys()]).toEqual(['p1'])
  })

  it('a blocked measure has no engine', async () => {
    const dir = await cqlPackage(MEASURE('proportion'))
    await writeFile(join(dir, 'cql/Example.cql'), CQL.replace('Patient.active.value', 'Undefined_Thing'))
    const scorer = await prepareScorer(dir, new Map(), MODELS, [])
    expect(scorer.state.blocked).toBe('the translator reports errors in the CQL')
    expect(scorer.engine).toBeUndefined()
    await expect(scorePatients(scorer, period, [])).rejects.toThrow('is blocked')
  })
})

describe('testSqlPackage', () => {
  const sqlPackage = (tests: Record<string, object>) =>
    write({
      'openquality.yaml': 'id: example/sql\nversion: 1.0.0\nlicense: MIT\nartifacts:\n  - path: sql/q.sql\n    type: sql\n    dialect: ansi\n  - path: views/patients.json\n    type: sql-on-fhir/ViewDefinition\n',
      'sql/q.sql': SQL, 'views/patients.json': VIEW,
      ...Object.fromEntries(Object.entries(tests).map(([name, test]) => [`tests/${name}.json`, test])),
    })

  it('compares every count in both engines, and includes the last second of the period', async () => {
    const dir = await sqlPackage({
      good: bundle(patient('p', true, { language: '2026-12-31 23:59:59' }), report(1)),
      wrong: bundle(patient('p', false, { language: '2026-06-01 00:00:00' }), report(1)),
    })
    const results = await testSqlPackage(dir, [])
    expect(results.map((r) => r.engine)).toEqual(['DuckDB', 'PostgreSQL'])
    for (const result of results) {
      expect(result).toMatchObject({ cases: 2, matched: 1 })
      expect(result.blocked).toBeUndefined()
      expect(result.mismatched).toEqual([{ name: 'wrong', differences: [{ group: 0, population: 'numerator', expected: 1, actual: 0 }] }])
    }
  }, 30_000)

  it('loads text from a record as text, whatever it holds', async () => {
    const name = [{ family: `O'Brien'); DROP TABLE patients; --` }]
    const dir = await sqlPackage({ one: bundle(patient('p', true, { language: '2026-06-01 00:00:00', name }), report(1)) })
    for (const result of await testSqlPackage(dir, [])) expect(result).toMatchObject({ matched: 1, mismatched: [] })
  }, 30_000)
})
