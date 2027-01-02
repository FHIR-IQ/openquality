import { describe, expect, it } from 'vitest'
import { CMS_2026, CMS_2027_DRAFT } from '../src/collections.js'
import { directDependencies, planLibrary, planPackage, resolveLibraries } from '../src/plan.js'
import type { UpstreamMeasure } from '../src/measure.js'

const MEASURE: UpstreamMeasure = {
  name: 'CMS122FHIRDiabetesAssessGreaterThan9Percent',
  version: '0.5.000',
  title: 'Diabetes: Glycemic Status Assessment Greater Than 9%',
  description: 'Percentage of patients 18-75 years of age with diabetes.',
  steward: 'National Committee for Quality Assurance',
  identifiers: ['CMS122FHIR'],
  measurementPeriod: 2026,
  library: 'CMS122FHIRDiabetesAssessGreaterThan9Percent',
  status: 'active',
}

const CQL = [
  `library CMS122FHIRDiabetesAssessGreaterThan9Percent version '0.5.000'`,
  `using QICore version '6.0.0'`,
  `include FHIRHelpers version '4.4.000' called FHIRHelpers`,
  `valueset "Diabetes": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113883.3.464.1003.103.12.1001'`,
].join('\n')

const CONTEXT = { ref: 'abc123', retrieved: '2026-08-01', upstream: 'https://example.org/upstream', collection: CMS_2026 }

describe('planPackage', () => {
  it('plans a complete measure', () => {
    const result = planPackage(MEASURE, CQL, CONTEXT)
    expect(result.skipped).toBeUndefined()
    expect(result.plan?.id).toBe('cms/diabetes-glycemic-status-assessment-greater-than-9')
    expect(result.plan?.version).toBe('0.5.0')
    expect(result.plan?.dataModel).toBe('qi-core')
  })

  it('leaves dependencies empty; the caller resolves them against upstream', () => {
    const result = planPackage(MEASURE, CQL, CONTEXT)
    expect(result.plan?.dependencies).toEqual([])
  })

  it('marks the package derived and lists what was stripped', () => {
    const withCpt = [
      CQL,
      `codesystem "CPT": 'http://www.ama-assn.org/go/cpt'`,
      `code "MNT": '97804' from "CPT" display 'Example wording'`,
    ].join('\n')
    const result = planPackage(MEASURE, withCpt, CONTEXT)
    expect(result.plan?.provenance.relationship).toBe('derived')
    expect(result.plan?.provenance.modifications?.[0]).toContain('CPT 97804')
    expect(result.cql).not.toContain('display')
  })

  const CPT = `codesystem "CPT": 'http://www.ama-assn.org/go/cpt'`

  it('renames a CPT code in the CQL and in the CQL the Measure resource carries', () => {
    const define = 'define "Visit": exists [Encounter: "Example name"]'
    const cql = [CQL, CPT, `code "Example name": '99211' from "CPT"`, define].join('\n')
    const renamed = 'define "Visit": exists [Encounter: "CPT 99211"]'
    const result = planPackage(MEASURE, cql, CONTEXT, JSON.stringify({ statement: define }))
    expect(result.cql).toContain(`code "CPT 99211": '99211' from "CPT"`)
    expect(result.cql).toContain(renamed)
    expect(result.cql).not.toContain('Example name')
    expect(JSON.parse(result.measureJson ?? '').statement).toBe(renamed)
    expect(result.plan?.provenance.modifications?.[0]).toContain('in the CQL and in the CQL text the Measure')

    const cqlOnly = planPackage(MEASURE, cql, CONTEXT, '{}')
    expect(cqlOnly.plan?.provenance.modifications?.[0]).toContain('in the CQL: CPT 99211')
  })

  it.each([
    ['the new name is already a definition', 'define private "CPT 99211": true'],
    ['the new name is already an include alias', `include Other version '1' called "CPT 99211"`],
    ['two names would become one', `code "Second name": '99211' from "CPT"`],
  ])('skips the measure when %s', (_, other) => {
    const cql = [CQL, CPT, `code "Example name": '99211' from "CPT"`, other].join('\n')
    const result = planPackage(MEASURE, cql, CONTEXT)
    expect(result.plan).toBeUndefined()
    expect(result.skipped?.reason).toContain('CPT 99211')
  })

  it('marks the package unmodified when nothing was stripped', () => {
    expect(planPackage(MEASURE, CQL, CONTEXT).plan?.provenance.relationship).toBe('unmodified')
  })

  it('skips a measure with no parseable version', () => {
    const result = planPackage({ ...MEASURE, version: 'draft' }, CQL, CONTEXT)
    expect(result.plan).toBeUndefined()
    expect(result.skipped?.reason).toContain('version')
  })

  it('skips a measure with no description', () => {
    const result = planPackage({ ...MEASURE, description: undefined }, CQL, CONTEXT)
    expect(result.skipped?.reason).toContain('description')
  })

  it('skips a measure with no title', () => {
    const result = planPackage({ ...MEASURE, title: undefined }, CQL, CONTEXT)
    expect(result.skipped?.reason).toContain('title')
  })

  it('skips when the CQL declares no library header', () => {
    const result = planPackage(MEASURE, 'define "X": true', CONTEXT)
    expect(result.skipped?.reason).toBe('oq cannot read a library name and version in the CQL')
  })

  it('records the measure name on every skip so the report can name it', () => {
    const result = planPackage({ ...MEASURE, version: 'draft' }, CQL, CONTEXT)
    expect(result.skipped?.measure).toBe('CMS122FHIRDiabetesAssessGreaterThan9Percent')
  })
})

describe('resolveLibraries', () => {
  const available = new Map([
    ['FHIRHelpers', `library FHIRHelpers version '4.4.000'`],
    ['QICoreCommon', [`library QICoreCommon version '4.0.000'`, `include FHIRHelpers version '4.4.000'`].join('\n')],
    ['Deep', `library Deep version '1.0.000'\ninclude QICoreCommon version '4.0.000'`],
  ])

  it('resolves a direct include', () => {
    const { resolved, missing } = resolveLibraries(`include FHIRHelpers version '4.4.000'`, available)
    expect(resolved).toEqual(['FHIRHelpers'])
    expect(missing).toEqual([])
  })

  it('resolves transitively', () => {
    const { resolved } = resolveLibraries(`include Deep version '1.0.000'`, available)
    expect(resolved).toEqual(['Deep', 'FHIRHelpers', 'QICoreCommon'])
  })

  it('returns a stable sorted order so importer output is deterministic', () => {
    const a = resolveLibraries(`include Deep version '1.0.000'`, available).resolved
    const b = resolveLibraries(`include Deep version '1.0.000'`, available).resolved
    expect(a).toEqual(b)
    expect(a).toEqual([...a].sort())
  })

  it('reports a missing library rather than guessing', () => {
    const { resolved, missing } = resolveLibraries(`include Absent version '1.0.000'`, available)
    expect(resolved).toEqual([])
    expect(missing).toEqual(['Absent'])
  })

  it('terminates on a circular include', () => {
    const cyclic = new Map([
      ['A', `library A version '1.0.000'\ninclude B version '1.0.000'`],
      ['B', `library B version '1.0.000'\ninclude A version '1.0.000'`],
    ])
    const { resolved } = resolveLibraries(`include A version '1.0.000'`, cyclic)
    expect(resolved).toEqual(['A', 'B'])
  })
})

describe('a US Quality Core library', () => {
  const cql = `library M version '1.0.000'\nusing USQualityCore version '0.5.0'\ninclude hl7.fhir.uv.cql.FHIRHelpers version '4.0.1' called FHIRHelpers\ninclude Status version '2.1.000' called Status`
  const available = new Map([['M', cql], ['Status', `library Status version '2.1.000'\nusing USQualityCore version '0.5.0'`], ['FHIRHelpers', `library FHIRHelpers version '4.0.1'`]])

  it('depends on its own libraries only, under the id of its collection', () => {
    expect(resolveLibraries(cql, available)).toEqual({ resolved: ['Status'], missing: [] })
    const plan = planLibrary('M', available, { ...CONTEXT, collection: CMS_2027_DRAFT }, []).plan
    expect(plan).toMatchObject({ id: 'cms-2027-draft/lib-m', dataModel: 'us-quality-core' })
    expect(plan?.dependencies).toEqual([{ id: 'cms-2027-draft/lib-status', version: '2.1.0' }])
  })
})

describe('directDependencies', () => {
  it('maps each direct include to a library package id and its header version', () => {
    const available = new Map([
      ['FHIRHelpers', `library FHIRHelpers version '4.4.000'`],
      ['QICoreCommon', [`library QICoreCommon version '4.0.000'`, `include FHIRHelpers version '4.4.000'`].join('\n')],
    ])
    const cql = [`include QICoreCommon version '4.0.000' called Q`, `include FHIRHelpers version '4.4.000' called FHIRHelpers`].join('\n')
    expect(directDependencies(cql, available, 'cms')).toEqual([
      { id: 'cms/lib-fhirhelpers', version: '4.4.0' },
      { id: 'cms/lib-qicorecommon', version: '4.0.0' },
    ])
  })
})

describe('planLibrary', () => {
  const available = new Map([
    ['FHIRHelpers', `library FHIRHelpers version '4.4.000'\nusing FHIR version '4.0.1'`],
    ['QICoreCommon', [`library QICoreCommon version '4.0.000'`, `using QICore version '6.0.0'`, `include FHIRHelpers version '4.4.000'`].join('\n')],
  ])

  it('plans a shared library as its own package', () => {
    const result = planLibrary('QICoreCommon', available, CONTEXT, ['cms/m'])
    expect(result.skipped).toBeUndefined()
    expect(result.plan).toMatchObject({
      id: 'cms/lib-qicorecommon',
      version: '4.0.0',
      name: 'QICoreCommon',
      cqlVersion: '4.0.000',
      dataModel: 'qi-core',
      dependencies: [{ id: 'cms/lib-fhirhelpers', version: '4.4.0' }],
      includedBy: ['cms/m'],
    })
  })

  it('maps FHIR to fhir-r4', () => {
    expect(planLibrary('FHIRHelpers', available, CONTEXT, ['cms/m']).plan?.dataModel).toBe('fhir-r4')
  })

  it('skips a library that names a CPT code, since other packages may refer to the name', () => {
    const source = [
      `library Shared version '1.0.000'`,
      `using QICore version '6.0.0'`,
      `codesystem "CPT": 'http://www.ama-assn.org/go/cpt'`,
      `code "Example name": '99211' from "CPT"`,
    ].join('\n')
    const result = planLibrary('Shared', new Map([['Shared', source]]), CONTEXT, ['cms/m'])
    expect(result.plan).toBeUndefined()
    expect(result.skipped?.reason).toContain('descriptors are licensed')
  })

  it('skips a library with no header rather than guessing its identity', () => {
    const result = planLibrary('Bad', new Map([['Bad', 'define X: 1']]), CONTEXT, ['cms/m'])
    expect(result.skipped?.reason).toBe('oq cannot read a library name and version in the CQL')
  })
})
