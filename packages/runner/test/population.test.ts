import { readFile, readdir } from 'node:fs/promises'
import { describe, expect, it } from 'vitest'
import { PUBLISHED_DIRECTION, directionOf, profilesFor, readPatient, retrievedTypes, scoreGroup, sexFromBirthSex, statesSex, withProfiles } from '../src/index.js'

const names = (r: object) => profilesFor(r).map((p) => p.split('/').pop())
const coding = (code: string) => ({ coding: [{ code }] })

describe('profiles for resources that name none', () => {
  it('keeps what was not done out of the retrieve for what was done', () => {
    expect(names({ resourceType: 'Procedure', status: 'completed' })).toEqual(['qicore-procedure'])
    expect(names({ resourceType: 'Procedure', status: 'not-done' })).toEqual(['qicore-procedurenotdone'])
    expect(names({ resourceType: 'MedicationRequest', status: 'active', doNotPerform: true })).toEqual(['qicore-medicationnotrequested'])
    expect(names({ resourceType: 'Immunization', status: 'not-done' })).toEqual(['qicore-immunizationnotdone'])
    expect(names({ resourceType: 'MedicationDispense', status: 'declined' })).toEqual(['qicore-medicationdispensedeclined'])
    const refused = (valueBoolean: boolean) => ({
      resourceType: 'DeviceRequest', status: 'active',
      modifierExtension: [{ url: 'http://hl7.org/fhir/5.0/StructureDefinition/extension-DeviceRequest.doNotPerform', valueBoolean }],
    })
    expect(names(refused(true))).toEqual(['qicore-devicenotrequested'])
    expect(names(refused(false))).toEqual(['qicore-devicerequest'])
    expect(names({ resourceType: 'Task', status: 'rejected' })).toEqual(['qicore-taskrejected'])
  })

  it('separates conditions and observations by category, and offers all when there is none', () => {
    expect(names({ resourceType: 'Condition', category: [coding('encounter-diagnosis')] })).toEqual(['qicore-condition-encounter-diagnosis'])
    expect(names({ resourceType: 'Condition' })).toHaveLength(2)
    expect(names({ resourceType: 'Observation', category: [coding('vital-signs')], code: coding('85354-9') })).toEqual([
      'qicore-simple-observation', 'us-core-vital-signs', 'us-core-blood-pressure',
    ])
    expect(names({ resourceType: 'Observation', category: [coding('laboratory')] })).toContain('qicore-observation-lab')
  })

  it('adds to US Core profiles, and leaves a stated QI-Core profile alone', () => {
    const us = 'http://hl7.org/fhir/us/core/StructureDefinition/us-core-patient'
    const qi = 'http://hl7.org/fhir/us/qicore/StructureDefinition/qicore-patient'
    expect(withProfiles({ resourceType: 'Patient', meta: { profile: [us] } }).meta.profile).toEqual([us, qi])
    const own = { resourceType: 'Procedure', status: 'not-done', meta: { profile: [`${qi}`] } }
    expect(withProfiles(own)).toBe(own)
  })
})

describe('reading a patient', () => {
  const entry = [
    { fullUrl: 'urn:uuid:p', resource: { resourceType: 'Patient', id: 'p1' } },
    { fullUrl: 'urn:uuid:e', resource: { resourceType: 'Encounter', id: 'e1', subject: { reference: 'urn:uuid:p' } } },
    { fullUrl: 'urn:uuid:c', resource: { resourceType: 'Claim', id: 'c1' } },
  ]
  it('resolves urn references and drops types the logic does not retrieve', () => {
    const read = readPatient({ entry }, new Set(['Patient', 'Encounter'])) as { patient: string; bundle: { entry: any[] } }
    const resources = (read.bundle as any).entry.map((e: any) => e.resource)
    expect(resources.map((r: any) => r.resourceType)).toEqual(['Patient', 'Encounter'])
    expect(resources[1].subject.reference).toBe('Patient/p1')
  })
  it('passes over an entry without a resource', () => {
    const types = new Set(['Patient', 'Encounter'])
    expect(readPatient({ entry: [...entry, { fullUrl: 'urn:uuid:9', request: { method: 'GET', url: 'Patient/p1' } }, null] }, types)).toEqual(readPatient({ entry }, types))
  })
  it('passes over a bundle with no patient or with two different ones', () => {
    expect(readPatient({ entry: entry.slice(1) }, new Set())).toBeUndefined()
    expect(readPatient({ entry: [...entry, { resource: { resourceType: 'Patient', id: 'p2' } }, entry[1]] }, new Set(['Patient', 'Encounter']))).toBeUndefined()
    expect(readPatient({ entry: [{ request: { method: 'DELETE', url: 'Patient/p1' } }] }, new Set())).toBeUndefined()
    expect(readPatient({ entry: {} }, new Set())).toBeUndefined()
  })
  it('refuses more than one version of a resource the logic retrieves, by id or by fullUrl', () => {
    const types = new Set(['Patient', 'Encounter'])
    const reason = { unreadable: 'more than one entry with the same id or fullUrl: Encounter' }
    expect(readPatient({ entry: [...entry, { resource: { resourceType: 'Encounter', id: 'e1', meta: { versionId: '2' } } }] }, types)).toEqual(reason)
    expect(readPatient({ entry: [...entry, { fullUrl: 'urn:uuid:e', resource: { resourceType: 'Encounter' } }] }, types)).toEqual(reason)
    expect(readPatient({ entry: [...entry, entry[2]] }, types)).toEqual(readPatient({ entry }, types))
    expect(readPatient({ entry: [entry[0], { resource: { resourceType: 'Encounter', id: 'p1' } }] }, types)).toMatchObject({ patient: 'p1' })
    const noIds = [{ resource: { resourceType: 'Encounter' } }, { resource: { resourceType: 'Encounter' } }]
    expect(readPatient({ entry: [entry[0], ...noIds] }, types)).toMatchObject({ patient: 'p1', bundle: { entry: { length: 3 } } })
  })
  it('refuses more than one version of the patient, by id or by fullUrl', () => {
    const reason = { unreadable: 'more than one entry with the same id or fullUrl: Patient' }
    const { fullUrl, resource } = entry[0] as { fullUrl: string; resource: object }
    expect(readPatient({ entry: [...entry, { resource: { ...resource, meta: { versionId: '2' } } }] }, new Set(['Patient']))).toEqual(reason)
    expect(readPatient({ entry: [...entry, { fullUrl, resource: { resourceType: 'Patient' } }] }, new Set(['Patient']))).toEqual(reason)
  })
  it.each(['batch', 'transaction'])('refuses a %s bundle that deletes a record', (type) => {
    expect(readPatient({ type, entry: [...entry, { request: { method: 'DELETE', url: 'Encounter/e1' } }] }, new Set(['Patient']))).toEqual({ unreadable: 'it deletes a record' })
  })
  it('takes the types from the retrieves in the compiled logic', () => {
    const elm = { library: { statements: { def: [{ expression: { type: 'Query', source: [{ expression: { type: 'Retrieve', dataType: '{http://hl7.org/fhir}Encounter' } }] } }] } } }
    const data = Buffer.from(JSON.stringify(elm)).toString('base64')
    expect([...retrievedTypes({ entry: [{ resource: { content: [{ contentType: 'application/elm+json', data }] } }] })]).toEqual(['Patient', 'Encounter'])
  })
})

describe('scoring a group', () => {
  const patients: { patient: string; counts: Record<string, number> }[] = [
    { patient: 'met', counts: { denominator: 1, numerator: 1 } },
    { patient: 'unmet', counts: { denominator: 1, numerator: 0 } },
    { patient: 'excluded', counts: { denominator: 1, 'denominator-exclusion': 1, numerator: 0 } },
    { patient: 'elsewhere', counts: { denominator: 0, numerator: 0 } },
  ]
  it('leaves excluded patients out of the rate and the gaps', () => {
    expect(scoreGroup(patients, 'increase')).toMatchObject({ rate: 0.5, gaps: ['unmet'] })
  })
  it('counts the numerator as the gap when lower is better, and lists none without a direction', () => {
    expect(scoreGroup(patients, 'decrease').gaps).toEqual(['met'])
    expect(scoreGroup(patients, undefined).gaps).toEqual([])
  })
  it('gives no rate when nobody is left to count', () => {
    expect(scoreGroup([patients[2]], 'increase').rate).toBeUndefined()
  })
})

describe('sex', () => {
  const birthsex = (valueCode: string) => ({ resourceType: 'Patient', gender: 'female', extension: [{ url: 'http://hl7.org/fhir/us/core/StructureDefinition/us-core-birthsex', valueCode }] })
  it('is filled from birth sex, never from gender', () => {
    expect(statesSex(birthsex('F'))).toBe(false)
    expect(sexFromBirthSex(birthsex('F')).extension[1]).toEqual({ url: 'http://hl7.org/fhir/us/core/StructureDefinition/us-core-sex', valueCode: '248152002' })
    expect(statesSex(sexFromBirthSex(birthsex('UNK')))).toBe(false)
    expect(statesSex(sexFromBirthSex({ resourceType: 'Patient', gender: 'female' }))).toBe(false)
  })
})

describe('direction', () => {
  it('corrects only packages that are here and do code the opposite', async () => {
    for (const id of Object.keys(PUBLISHED_DIRECTION)) {
      const dir = new URL(`../../../measures/cms-fhir-2026/${id.replace('cms/', '')}/fhir/`, import.meta.url)
      const [file] = await readdir(dir)
      expect(directionOf(id, JSON.parse(await readFile(new URL(file, dir), 'utf8'))).corrected, id).toBe(true)
    }
  })

  const measure = (code: string) => ({ group: [{ extension: [{ url: 'x', valueCodeableConcept: coding(code) }] }] })
  it('reads the code, and prefers what CMS published where the code is known to be backwards', () => {
    expect(directionOf('example/measure', measure('decrease'))).toEqual({ direction: 'decrease', corrected: false })
    expect(directionOf('cms/hiv-screening', measure('decrease'))).toEqual({ direction: 'increase', corrected: true })
    // Once upstream fixes it, nothing is reported as corrected.
    expect(directionOf('cms/hiv-screening', measure('increase'))).toEqual({ direction: 'increase', corrected: false })
    expect(directionOf('example/measure', {})).toEqual({ corrected: false })
  })
})
