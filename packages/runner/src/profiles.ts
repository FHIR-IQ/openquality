/**
 * QI-Core logic selects resources by the profile in `meta.profile`, and most
 * exports carry US Core profiles or none. These rules name the profiles a
 * resource fits by its own status, category and code. Ignoring profiles instead
 * would make "procedure not done" return the procedures that were done.
 *
 * This says which retrieves may see a resource. It does not check conformance.
 */

type Json = Record<string, any>

const QICORE = 'http://hl7.org/fhir/us/qicore/StructureDefinition/qicore-'
const USCORE = 'http://hl7.org/fhir/us/core/StructureDefinition/us-core-'

/** Types whose record of something not done has a profile of its own. */
const NEGATED: Record<string, string> = {
  Communication: 'communicationnotdone',
  DeviceRequest: 'devicenotrequested',
  Immunization: 'immunizationnotdone',
  MedicationAdministration: 'medicationadministrationnotdone',
  MedicationDispense: 'medicationdispensedeclined',
  MedicationRequest: 'medicationnotrequested',
  Observation: 'observationcancelled',
  Procedure: 'procedurenotdone',
  ServiceRequest: 'servicenotrequested',
  Task: 'taskrejected',
}

/** US Core vital sign profiles by LOINC code. */
const VITALS: Record<string, string> = {
  '85354-9': 'blood-pressure',
  '39156-5': 'bmi',
  '8302-2': 'body-height',
  '8310-5': 'body-temperature',
  '29463-7': 'body-weight',
  '8867-4': 'heart-rate',
  '2708-6': 'pulse-oximetry',
  '59408-5': 'pulse-oximetry',
  '9279-1': 'respiratory-rate',
}

function codes(concepts: unknown): string[] {
  const list = Array.isArray(concepts) ? concepts : concepts ? [concepts] : []
  return list.flatMap((c: Json) => (c?.coding ?? []).map((x: Json) => x?.code)).filter((c) => typeof c === 'string')
}

function isNegated(r: Json): boolean {
  if (r.doNotPerform === true) return true
  // R4 has no such element on DeviceRequest, so QI-Core carries it as an extension.
  if ((Array.isArray(r.modifierExtension) ? r.modifierExtension : []).some((e: Json) => String(e?.url).endsWith('.doNotPerform') && e.valueBoolean === true)) return true
  if (r.resourceType === 'Observation') return r.status === 'cancelled'
  if (r.resourceType === 'MedicationDispense') return r.status === 'declined'
  if (r.resourceType === 'Task') return r.status === 'rejected'
  return r.status === 'not-done'
}

function observation(r: Json): string[] {
  const category = codes(r.category)
  const own = codes(r.code)
  const profiles = [`${QICORE}simple-observation`]
  if (category.includes('vital-signs')) {
    profiles.push(`${USCORE}vital-signs`, ...own.filter((c) => c in VITALS).map((c) => USCORE + VITALS[c]))
    return profiles
  }
  if (own.includes('72166-2')) profiles.push(`${USCORE}smokingstatus`)
  if (own.includes('82810-3')) profiles.push(`${USCORE}observation-pregnancystatus`)
  if (category.includes('laboratory')) return [...profiles, `${QICORE}observation-lab`]
  if (category.includes('survey') || category.includes('social-history')) return [...profiles, `${QICORE}observation-screening-assessment`]
  if (category.length > 0) return [...profiles, `${QICORE}observation-clinical-result`]
  return [...profiles, `${QICORE}observation-lab`, `${QICORE}observation-screening-assessment`, `${QICORE}observation-clinical-result`]
}

/** Profiles for a resource that names no QI-Core profile itself. */
export function profilesFor(r: Json): string[] {
  const type = r.resourceType as string
  if (type in NEGATED && isNegated(r)) return [QICORE + NEGATED[type]]
  const category = codes(r.category)
  switch (type) {
    case 'Observation':
      return observation(r)
    case 'Condition': {
      const problem = category.some((c) => c === 'problem-list-item' || c === 'health-concern')
      const diagnosis = category.includes('encounter-diagnosis')
      return [
        ...(diagnosis || !problem ? [`${QICORE}condition-encounter-diagnosis`] : []),
        ...(problem || !diagnosis ? [`${QICORE}condition-problems-health-concerns`] : []),
      ]
    }
    case 'DiagnosticReport': {
      const lab = category.includes('LAB')
      return [...(lab || category.length === 0 ? [`${QICORE}diagnosticreport-lab`] : []), ...(lab ? [] : [`${QICORE}diagnosticreport-note`])]
    }
    case 'Specimen':
      return [`${USCORE}specimen`]
    default:
      return [QICORE + type.toLowerCase()]
  }
}

/** The resource with its profiles filled in, or as it is when it already names a QI-Core one. */
export function withProfiles<T extends Json>(r: T): T {
  const stated: string[] = Array.isArray(r.meta?.profile) ? r.meta.profile : []
  if (stated.some((p) => String(p).startsWith(QICORE))) return r
  return { ...r, meta: { ...r.meta, profile: [...new Set([...stated, ...profilesFor(r)])] } }
}

const SEX = `${USCORE}sex`
const BIRTH_SEX = `${USCORE}birthsex`
const SNOMED_SEX: Record<string, string> = { F: '248152002', M: '248153007' }

const extension = (r: Json, url: string) => (Array.isArray(r.extension) ? r.extension : []).find((e: Json) => e?.url === url)

/** Whether the patient carries the extension that QI-Core logic reads as `Patient.sex`. */
export const statesSex = (patient: Json): boolean => Boolean(extension(patient, SEX)?.valueCode)

/**
 * Copies birth sex into `us-core-sex` where that is missing. Only on request:
 * the two are different statements about a person. Administrative gender is never used.
 */
export function sexFromBirthSex<T extends Json>(patient: T): T {
  const code = SNOMED_SEX[extension(patient, BIRTH_SEX)?.valueCode]
  if (statesSex(patient) || !code) return patient
  return { ...patient, extension: [...patient.extension, { url: SEX, valueCode: code }] }
}
