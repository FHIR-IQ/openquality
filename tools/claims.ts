/**
 * Short forms for the Medicare claims in test cases of `tools/authored/*.yaml`.
 *
 * One hospital claim is about forty lines of FHIR, and an outcome measure needs
 * hundreds. An entry of `resources` may be one of these instead of a resource:
 *
 *   - medicare: { A: 2024-01-01, B: 2024-01-01, C: [2025-01-01, 2025-06-30] }
 *   - hospitalStay: { facility: "010001", admit: 2025-03-01, discharge: 2025-03-05,
 *       from: 2025-02-28, status: "01", principal: I50.9, secondary: [E11.9, { code: J96.01, poa: Y }],
 *       procedures: ["02HA0QZ"] }
 *   - outpatientClaim: { facility: "010001", date: 2025-03-01, principal: R07.9,
 *       lines: [{ cpt: "99284", revenue: "0450" }] }
 *   - professionalClaim: { date: 2025-03-01, principal: R07.9, lines: [{ cpt: "99213", place: "11" }] }
 *
 * They expand to the CARIN Blue Button shape that `MedicareClaims` reads. Any
 * claim also takes `id`, `through`, `billType` and `claimStatus`.
 */
type Json = Record<string, unknown>
type Day = string
interface Diagnosis { code: string; poa?: string }
interface Line { cpt?: string; hcpcs?: string; modifiers?: string[]; revenue?: string; date?: Day; place?: string; quantity?: number }
interface ClaimShort {
  id?: string; facility?: string; from?: Day; through?: Day; date?: Day; admit?: Day; discharge?: Day
  status?: string; billType?: string; claimStatus?: string
  principal?: string; secondary?: (string | Diagnosis)[]; procedures?: (string | { code: string; date?: Day })[]; lines?: Line[]
}

const THO = 'http://terminology.hl7.org/CodeSystem/'
const C4BB = 'http://hl7.org/fhir/us/carin-bb/CodeSystem/'
const NUBC = 'https://www.nubc.org/CodeSystem/'
const CPT = 'http://www.ama-assn.org/go/cpt'
const HCPCS = 'http://www.cms.gov/Medicare/Coding/HCPCSReleaseCodeSets'
const POA = 'https://www.cms.gov/Medicare/Medicare-Fee-for-Service-Payment/HospitalAcqCond/Coding'
const PLACE = 'https://www.cms.gov/Medicare/Coding/place-of-service-codes/Place_of_Service_Code_Set'
const coded = (system: string, code: string): Json => ({ coding: [{ system, code }] })

const KEYS = new Set(['id', 'facility', 'from', 'through', 'date', 'admit', 'discharge', 'status', 'billType', 'claimStatus', 'principal', 'secondary', 'procedures', 'lines'])

function claim(kind: 'inpatient' | 'outpatient' | 'professional', short: ClaimShort): Json {
  // A misspelled key would silently leave its fact out of the test.
  for (const key of Object.keys(short)) if (!KEYS.has(key)) throw new Error(`unknown key "${key}" in a claim`)
  const start = short.from ?? short.admit ?? short.date
  const end = short.through ?? short.discharge ?? short.date ?? short.from
  if (!start || !end) throw new Error('a claim needs admit and discharge, or date')
  const info: Json[] = []
  const add = (category: string, rest: Json) => info.push({ sequence: info.length + 1, category: coded(`${C4BB}C4BBSupportingInfoType`, category), ...rest })
  if (short.admit) add('admissionperiod', { timingPeriod: { start: short.admit, ...(short.discharge ? { end: short.discharge } : {}) } })
  const status = short.status ?? (kind === 'inpatient' ? '01' : undefined)
  if (status) add('discharge-status', { code: coded(`${NUBC}PatDischargeStatus`, status) })
  const bill = short.billType ?? (kind === 'inpatient' ? '0111' : kind === 'outpatient' ? '0131' : undefined)
  if (bill) add('typeofbill', { code: coded(`${NUBC}TypeOfBill`, bill) })
  const diagnoses = [
    ...(short.principal ? [{ code: short.principal, type: 'principal', poa: undefined as string | undefined }] : []),
    ...(short.secondary ?? []).map((d) => (typeof d === 'string' ? { code: d, poa: undefined } : d)).map((d) => ({ ...d, type: 'secondary' })),
  ]
  const lines = short.lines ?? [{ revenue: kind === 'inpatient' ? '0120' : '0500' }]
  return {
    resourceType: 'ExplanationOfBenefit',
    ...(short.id ? { id: short.id } : {}),
    status: short.claimStatus ?? 'active',
    type: coded(`${THO}claim-type`, kind === 'professional' ? 'professional' : 'institutional'),
    ...(kind === 'professional' ? {} : { subType: coded(`${C4BB}C4BBInstitutionalClaimSubType`, kind) }),
    use: 'claim',
    billablePeriod: { start, end },
    created: end,
    insurer: { display: 'Medicare' },
    provider: short.facility
      ? { identifier: { system: 'http://terminology.hl7.org/NamingSystem/CCN', value: short.facility } }
      : { display: 'Synthetic provider' },
    outcome: 'complete',
    ...(info.length ? { supportingInfo: info } : {}),
    ...(diagnoses.length
      ? { diagnosis: diagnoses.map((d, i) => ({
          sequence: i + 1,
          diagnosisCodeableConcept: coded('http://hl7.org/fhir/sid/icd-10-cm', d.code),
          type: [coded(d.type === 'principal' ? `${THO}ex-diagnosistype` : `${C4BB}C4BBClaimDiagnosisType`, d.type)],
          ...(d.poa ? { onAdmission: coded(POA, d.poa) } : {}),
        })) }
      : {}),
    ...(short.procedures?.length
      ? { procedure: short.procedures.map((p) => (typeof p === 'string' ? { code: p, date: undefined } : p)).map((p, i) => ({
          sequence: i + 1,
          date: p.date ?? short.admit ?? start,
          procedureCodeableConcept: coded('http://www.cms.gov/Medicare/Coding/ICD10', p.code),
        })) }
      : {}),
    insurance: [{ focal: true, coverage: { display: 'Medicare' } }],
    item: lines.map((line, i) => ({
      sequence: i + 1,
      ...(line.revenue ? { revenue: coded(`${NUBC}RevenueCodes`, line.revenue) } : {}),
      productOrService: line.cpt
        ? coded(CPT, line.cpt)
        : line.hcpcs
          ? coded(HCPCS, line.hcpcs)
          : { coding: [{ system: `${THO}data-absent-reason`, code: 'not-applicable' }] },
      ...(line.modifiers ? { modifier: line.modifiers.map((m) => coded(HCPCS, m)) } : {}),
      servicedDate: line.date ?? short.admit ?? start,
      ...(line.place ? { locationCodeableConcept: coded(PLACE, line.place) } : {}),
      ...(line.quantity === undefined ? {} : { quantity: { value: line.quantity } }),
    })),
  }
}

function medicare(parts: Record<string, Day | [Day, Day] | [Day, Day][]>): Json[] {
  return Object.entries(parts).flatMap(([part, value]) => {
    if (!/^[ABCD]$/.test(part)) throw new Error(`medicare: unknown part "${part}"`)
    const periods = typeof value === 'string' ? [[value]] : typeof value[0] === 'string' ? [value as string[]] : (value as string[][])
    return periods.map(([start, end]) => ({
      resourceType: 'Coverage',
      status: end ? 'cancelled' : 'active',
      type: coded(`${THO}v3-ActCode`, 'SUBSIDIZ'),
      period: { start, ...(end ? { end } : {}) },
      payor: [{ display: 'Medicare' }],
      class: [{ type: coded(`${THO}coverage-class`, 'plan'), value: `Part ${part}` }],
    }))
  })
}

/** The FHIR resources an entry stands for: itself, unless it is a short form. */
export function expandClaims(entry: Json): Json[] {
  if (entry.resourceType) return [entry]
  const keys = Object.keys(entry)
  if (keys.length !== 1) throw new Error(`a resource needs a resourceType or one short form, and this one has ${keys.join(', ') || 'nothing'}`)
  const value = entry[keys[0]!]
  switch (keys[0]) {
    case 'medicare': return medicare(value as Parameters<typeof medicare>[0])
    case 'hospitalStay': return [claim('inpatient', value as ClaimShort)]
    case 'outpatientClaim': return [claim('outpatient', value as ClaimShort)]
    case 'professionalClaim': return [claim('professional', value as ClaimShort)]
    default: throw new Error(`unknown short form "${keys[0]}"`)
  }
}
