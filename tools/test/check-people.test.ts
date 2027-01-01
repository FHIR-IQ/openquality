import { describe, expect, it } from 'vitest'
import { MEASURES } from '../../packages/check/src/wording.js'
import { people } from '../check/people.js'

type Json = Record<string, any>
const resources = (bundle: Json, type: string): Json[] => bundle.entry.map((e: Json) => e.resource).filter((r: Json) => r.resourceType === type)

describe('the ten people', () => {
  it('have ten keys, and an expected answer for every measure the service offers', () => {
    expect(new Set(people().map((p) => p.key)).size).toBe(10)
    for (const { key, expected } of people()) expect(Object.keys(expected).sort(), key).toEqual([...MEASURES].sort())
  })

  it('are one Patient each, with a name, an identifier and an address for the leak check to look for', () => {
    for (const { key, bundle } of people()) {
      const [patient, ...others] = resources(bundle, 'Patient')
      expect(others, key).toEqual([])
      expect(patient).toMatchObject({ birthDate: '1984-03-10', name: [{ family: 'Testperson' }] })
      expect(patient.identifier[0].value, key).toContain(key)
      expect(patient.address[0].line[0], key).toBeTruthy()
    }
  })

  it('hold no display or text, which could be licensed', () => {
    const keys = (node: unknown): string[] => (node && typeof node === 'object' ? [...(Array.isArray(node) ? [] : Object.keys(node)), ...Object.values(node).flatMap(keys)] : [])
    for (const { key, bundle } of people()) expect(keys(bundle).filter((k) => k === 'display' || k === 'text'), key).toEqual([])
  })

  it('give every resource its own id, and refer to their own Patient', () => {
    const ids = people().flatMap(({ bundle }) => bundle.entry.map((e: Json) => `${e.resource.resourceType}/${e.resource.id}`))
    expect(new Set(ids).size).toBe(ids.length)
    for (const { bundle } of people()) {
      const own = `Patient/${resources(bundle, 'Patient')[0].id}`
      for (const { resource } of bundle.entry) if (resource.resourceType !== 'Patient') expect(resource.subject.reference).toBe(own)
    }
  })

  it('differ from the first only as their names say', () => {
    const of = (key: string, type: string) => resources(people().find((p) => p.key === key)!.bundle, type).length
    expect([of('all-met', 'Encounter'), of('all-met', 'Observation'), of('all-met', 'Condition')]).toEqual([1, 3, 0])
    expect(of('no-visit', 'Encounter')).toBe(0)
    expect([of('no-hiv-test', 'Observation'), of('no-reading', 'Observation'), of('no-depression-screen', 'Observation')]).toEqual([2, 2, 2])
    expect([of('known-hiv', 'Condition'), of('known-hiv', 'Observation')]).toEqual([1, 2])
    expect([of('known-bipolar', 'Condition'), of('known-bipolar', 'Observation')]).toEqual([1, 3])
  })
})
