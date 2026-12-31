import { describe, expect, it } from 'vitest'
import { expandClaims } from '../claims.js'

describe('expandClaims', () => {
  it('leaves a FHIR resource alone', () => {
    const resource = { resourceType: 'Encounter', status: 'finished' }
    expect(expandClaims(resource)).toEqual([resource])
  })

  it('writes a hospital stay in the shape the claims library reads', () => {
    const [claim] = expandClaims({ hospitalStay: { facility: '010001', admit: '2025-03-01', discharge: '2025-03-05', from: '2025-02-28', status: '62', principal: 'I50.9', secondary: [{ code: 'J96.01', poa: 'Y' }], procedures: ['02HA0QZ'] } })
    expect(claim).toMatchObject({
      resourceType: 'ExplanationOfBenefit',
      billablePeriod: { start: '2025-02-28', end: '2025-03-05' },
      provider: { identifier: { value: '010001' } },
      supportingInfo: [{ timingPeriod: { start: '2025-03-01', end: '2025-03-05' } }, { code: { coding: [{ code: '62' }] } }, { code: { coding: [{ code: '0111' }] } }],
      procedure: [{ date: '2025-03-01' }],
    })
    const diagnosis = claim!.diagnosis as { type: { coding: { code: string }[] }[]; onAdmission?: { coding: { code: string }[] } }[]
    expect(diagnosis.map((d) => [d.type[0]!.coding[0]!.code, d.onAdmission?.coding[0]!.code])).toEqual([['principal', undefined], ['secondary', 'Y']])
  })

  it('writes one Coverage for each period of each part of Medicare', () => {
    const covers = expandClaims({ medicare: { A: '2020-01-01', C: [['2021-01-01', '2021-06-30'], ['2022-01-01', '2022-06-30']] } })
    expect(covers.map((c) => [(c.class as { value: string }[])[0]!.value, c.status, c.period])).toEqual([
      ['Part A', 'active', { start: '2020-01-01' }],
      ['Part C', 'cancelled', { start: '2021-01-01', end: '2021-06-30' }],
      ['Part C', 'cancelled', { start: '2022-01-01', end: '2022-06-30' }],
    ])
  })

  it('refuses a misspelled key, which would leave a fact out of a test', () => {
    expect(() => expandClaims({ hospitalStay: { facility: '010001', admit: '2025-03-01', discharge: '2025-03-05', princpal: 'I50.9' } })).toThrow('unknown key "princpal"')
    expect(() => expandClaims({ hospitalStays: {} })).toThrow('unknown short form')
    expect(() => expandClaims({})).toThrow('needs a resourceType')
  })
})
