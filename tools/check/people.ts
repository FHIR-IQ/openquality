import type { Status } from '../../packages/check/src/result.js'

/**
 * Ten made-up people and the answer expected for each of them from the three
 * measures. Nobody here is real. Codes carry no display text, because some of
 * it is licensed (TERMINOLOGY.md).
 */

type Json = Record<string, any>

const SCT = 'http://snomed.info/sct'
const LOINC = 'http://loinc.org'
const UCUM = 'http://unitsofmeasure.org'
const HL7 = 'http://terminology.hl7.org/CodeSystem'

const concept = (system: string, code: string) => ({ coding: [{ system, code }] })

const observation = (category: string, code: string, content: Json): Json => ({
  resourceType: 'Observation', status: 'final', category: [concept(`${HL7}/observation-category`, category)],
  code: concept(LOINC, code), effectiveDateTime: '2026-06-15T09:10:00Z', ...content,
})

const visit: Json = {
  resourceType: 'Encounter', status: 'finished', class: { system: `${HL7}/v3-ActCode`, code: 'AMB' }, type: [concept(SCT, '185463005')],
  period: { start: '2026-06-15T09:00:00Z', end: '2026-06-15T09:30:00Z' },
}
const hivTest = observation('laboratory', '75622-1', { valueCodeableConcept: concept(SCT, '260385009') })
const pressure = (systolic: number, diastolic: number) =>
  observation('vital-signs', '85354-9', {
    component: [['8480-6', systolic] as const, ['8462-4', diastolic] as const].map(([code, value]) => ({
      code: concept(LOINC, code), valueQuantity: { value, unit: 'mm[Hg]', system: UCUM, code: 'mm[Hg]' },
    })),
  })
const screen = (result: string) => observation('survey', '73832-8', { valueCodeableConcept: concept(SCT, result) })
const negative = screen('428171000124102')
const positive = screen('428181000124104')
const problem = (code: string, onsetDateTime: string): Json => ({
  resourceType: 'Condition', clinicalStatus: concept(`${HL7}/condition-clinical`, 'active'), verificationStatus: concept(`${HL7}/condition-ver-status`, 'confirmed'),
  category: [concept(`${HL7}/condition-category`, 'problem-list-item')], code: concept(SCT, code), onsetDateTime,
})

type Answers = [hiv: Status, pressure: Status, depression: Status]

const ROWS: [key: string, resources: Json[], answers: Answers][] = [
  ['all-met', [visit, hivTest, pressure(112, 72), negative], ['met', 'met', 'met']],
  ['no-hiv-test', [visit, pressure(112, 72), negative], ['worth_checking', 'met', 'met']],
  ['known-hiv', [visit, problem('111880001', '2015-01-10'), pressure(112, 72), negative], ['not_applicable', 'met', 'met']],
  ['high-reading-no-follow-up', [visit, hivTest, pressure(150, 95), negative], ['met', 'worth_checking', 'met']],
  ['no-reading', [visit, hivTest, negative], ['met', 'worth_checking', 'met']],
  ['known-hypertension', [visit, problem('1201005', '2020-01-10'), hivTest, pressure(128, 78), negative], ['met', 'not_applicable', 'met']],
  ['positive-screen-no-follow-up', [visit, hivTest, pressure(112, 72), positive], ['met', 'met', 'worth_checking']],
  ['no-depression-screen', [visit, hivTest, pressure(112, 72)], ['met', 'met', 'worth_checking']],
  ['known-bipolar', [visit, problem('10875004', '2015-01-10'), hivTest, pressure(112, 72), negative], ['met', 'met', 'not_applicable']],
  ['no-visit', [hivTest, pressure(112, 72), negative], ['not_applicable', 'not_applicable', 'not_applicable']],
]

const patient = (key: string): Json => ({
  resourceType: 'Patient', id: key, gender: 'female', birthDate: '1984-03-10',
  extension: [{ url: 'http://hl7.org/fhir/us/core/StructureDefinition/us-core-sex', valueCode: '248152002' }],
  name: [{ family: 'Testperson', given: [key] }],
  identifier: [{ system: 'urn:example:mrn', value: `MRN-${key}` }],
  address: [{ line: ['1 Example Street'], city: 'Exampleton', postalCode: '00000' }],
})

export function people(): { key: string; bundle: Json; expected: Record<string, Status> }[] {
  return ROWS.map(([key, resources, [hiv, bloodPressure, depression]]) => ({
    key,
    bundle: {
      resourceType: 'Bundle', type: 'collection',
      entry: [patient(key), ...resources.map((r, i) => ({ ...r, id: `${key}-${i + 1}`, subject: { reference: `Patient/${key}` } }))].map((resource) => ({ resource })),
    },
    expected: {
      'cms/hiv-screening': hiv,
      'cms/preventive-care-and-screening-screening-for-high-blood-pressure-and-follow-up-documented': bloodPressure,
      'cms/preventive-care-and-screening-screening-for-depression-and-follow-up-plan': depression,
    },
  }))
}
