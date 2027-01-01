import { readFileSync } from 'node:fs'
import { mkdir, mkdtemp, writeFile } from 'node:fs/promises'
import { tmpdir } from 'node:os'
import { join } from 'node:path'
import { prepareScorer, type Scorer } from '@openquality/runner'
import type { CheckResult, PersonRecord } from '../src/index.js'

// A small measure that translates and runs without the network. Its id is one
// that has wording, and its logic is nothing like the real measure's.

const MODELS = new Map([
  ['System|1.0.0', readFileSync(new URL('../../runner/test/fixtures/system-modelinfo.xml', import.meta.url), 'utf8')],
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

// Eligible unless the language is "none", and met when active. The language
// "broken" stops the engine.
const CQL = `library Example version '1.0.0'
using FHIR version '4.0.1'
parameter "Measurement Period" Interval<DateTime>
context Patient
define "Initial Population": if Patient.language.value = 'broken' then (singleton from {1, 2}) = 1 else Coalesce(Patient.language.value, 'en') != 'none'
define "Denominator": "Initial Population"
define "Numerator": Patient.active.value
define "Other Numerator": not Patient.active.value`

const code = (value: string) => ({ coding: [{ system: 'http://terminology.hl7.org/CodeSystem/measure-population', code: value }] })
const group = (numerator: string) => ({
  population: [['initial-population', 'Initial Population'], ['denominator', 'Denominator'], ['numerator', numerator]]
    .map(([key, expression]) => ({ code: code(key), criteria: { language: 'text/cql-identifier', expression } })),
})

export const MEASURE_ID = 'cms/hiv-screening'
export const RIGHTS: CheckResult['rights'] = { statement: 'Read the notice.', notices: [{ path: 'fhir/Measure.json', field: 'copyright', text: 'Example notice.' }] }

export async function exampleScorer(numerators = ['Numerator']): Promise<Scorer> {
  const dir = await mkdtemp(join(tmpdir(), 'oq-check-'))
  await Promise.all(['cql', 'fhir'].map((d) => mkdir(join(dir, d))))
  await writeFile(join(dir, 'openquality.yaml'), `id: ${MEASURE_ID}\nversion: 1.0.0\nlicense: MIT\nmeasure:\n  title: Example\nartifacts:\n  - path: cql/Example.cql\n    type: cql\n  - path: fhir/Measure.json\n    type: fhir/Measure\n`)
  await writeFile(join(dir, 'cql/Example.cql'), CQL)
  await writeFile(join(dir, 'fhir/Measure.json'), JSON.stringify({ resourceType: 'Measure', name: 'Example', url: 'http://example.org/Measure/Example', scoring: code('proportion'), improvementNotation: code('increase'), group: numerators.map(group) }))
  return prepareScorer(dir, new Map(), MODELS, [])
}

export const record = (patient: object = {}, rest: Partial<PersonRecord> = {}): PersonRecord => ({
  patient: { resourceType: 'Patient', id: 'p1', birthDate: '1984-03-10', active: true, ...patient },
  resources: [],
  loadedAt: '2026-12-31T10:00:00.000Z',
  sources: ['synthetic'],
  ...rest,
})
