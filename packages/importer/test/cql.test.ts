import { describe, expect, it } from 'vitest'
import { parseHeader, parseIncludes, parseValueSets } from '../src/cql.js'

const CMS122 = [
  `library CMS122FHIRDiabetesAssessGreaterThan9Percent version '0.5.000'`,
  ``,
  `using QICore version '6.0.0'`,
  ``,
  `include FHIRHelpers version '4.4.000' called FHIRHelpers`,
  `include QICoreCommon version '4.0.000' called QICoreCommon`,
  `include AdvancedIllnessandFrailty version '1.27.000' called AIFrailLTCF`,
  ``,
  `codesystem "LOINC": 'http://loinc.org'`,
  ``,
  `valueset "Diabetes": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113883.3.464.1003.103.12.1001'`,
  `valueset "HbA1c Laboratory Test": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113883.3.464.1003.198.12.1013'`,
  ``,
].join('\n')

describe('parseHeader', () => {
  it('reads the library name, version and data model', () => {
    expect(parseHeader(CMS122)).toEqual({
      name: 'CMS122FHIRDiabetesAssessGreaterThan9Percent',
      version: '0.5.000',
      model: 'QICore',
      modelVersion: '6.0.0',
    })
  })

  it('reads a plain FHIR data model', () => {
    const cql = [`library Example version '1.0.000'`, `using FHIR version '4.0.1'`].join('\n')
    expect(parseHeader(cql)?.model).toBe('FHIR')
  })

  it('returns undefined when there is no library declaration', () => {
    expect(parseHeader('define "X": true')).toBeUndefined()
  })
})

describe('parseIncludes', () => {
  it.each([
    ['indented', "  include A version '1' called X"],
    ['quoted', 'include "A" version \'1\' called "X"'],
    ['second on its line', "using FHIR include A version '1' called X"],
    ['over several lines, with comments', "include // one\n A /* two */ version\n'1' called X"],
  ])('reads an include that is %s', (_layout, cql) => {
    expect(parseIncludes(cql)).toEqual([{ library: 'A', version: '1', alias: 'X' }])
  })

  it('reads an include whose package name is an address in backticks', () => {
    expect(parseIncludes("include `http://example.org/ns`.D version '1' called E")).toEqual([
      { library: 'D', package: 'http://example.org/ns', version: '1', alias: 'E' },
    ])
  })

  it.each([
    "codesystem `a/*b`: 'urn:x'",
    'parameter P default Tuple { context: 1, define: 2, include: 3 }',
    'parameter P Tuple { context Integer, define Integer, include Integer }',
    'parameter P default Q.context parameter R default Q.include',
  ])('reads an include after %s', (before) => {
    expect(parseIncludes(`${before}\ninclude A version '1'`)).toEqual([{ library: 'A', version: '1' }])
  })

  it('stops at a context statement', () => {
    expect(parseIncludes("context Patient\ninclude A version '1'")).toEqual([])
  })

  it('reads past an escaped quote in a name', () => {
    expect(parseIncludes(`codesystem "a\\" include B": 'urn:x'\ninclude A`)).toEqual([{ library: 'A' }])
  })

  it('takes linear time on a quote that is never closed', () => {
    const start = performance.now()
    expect(parseIncludes('"' + '\\"'.repeat(100_000))).toEqual([])
    expect(performance.now() - start).toBeLessThan(2000)
  })

  it('reads an include that names no version', () => {
    expect(parseIncludes('include A called X')).toEqual([{ library: 'A', alias: 'X' }])
  })

  it('reads no include out of a comment, a string, a quoted name or the definitions', () => {
    const cql = `// include A version '1'\n/*\ninclude B version '1'\n*/\ncodesystem "x\ninclude C version '1'": 'include D'\ndefine E: 1\ninclude F version '1'`
    expect(parseIncludes(cql)).toEqual([])
  })

  it('reads every include with its version and alias', () => {
    expect(parseIncludes(CMS122)).toEqual([
      { library: 'FHIRHelpers', version: '4.4.000', alias: 'FHIRHelpers' },
      { library: 'QICoreCommon', version: '4.0.000', alias: 'QICoreCommon' },
      { library: 'AdvancedIllnessandFrailty', version: '1.27.000', alias: 'AIFrailLTCF' },
    ])
  })

  it('reads an include with no alias', () => {
    expect(parseIncludes(`include Hospice version '6.18.000'`)).toEqual([
      { library: 'Hospice', version: '6.18.000', alias: undefined },
    ])
  })

  it('returns an empty list when there are none', () => {
    expect(parseIncludes('define "X": true')).toEqual([])
  })

  it('reads a package name before the library, with or without quotes', () => {
    expect(parseIncludes(`include hl7.fhir.uv.cql.FHIRHelpers version '4.0.1' called FHIRHelpers\ninclude fhir.onc."us-quality-core".USQualityCoreCommon version '0.5.0'`)).toEqual([
      { package: 'hl7.fhir.uv.cql', library: 'FHIRHelpers', version: '4.0.1', alias: 'FHIRHelpers' },
      { package: 'fhir.onc.us-quality-core', library: 'USQualityCoreCommon', version: '0.5.0', alias: undefined },
    ])
  })
})

describe('parseValueSets', () => {
  it('reads canonical URLs and derives the OID', () => {
    expect(parseValueSets(CMS122)).toEqual([
      {
        name: 'Diabetes',
        url: 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113883.3.464.1003.103.12.1001',
        oid: '2.16.840.1.113883.3.464.1003.103.12.1001',
      },
      {
        name: 'HbA1c Laboratory Test',
        url: 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113883.3.464.1003.198.12.1013',
        oid: '2.16.840.1.113883.3.464.1003.198.12.1013',
      },
    ])
  })

  it('derives the OID from a urn:oid reference', () => {
    const cql = `valueset "Diabetes": 'urn:oid:2.16.840.1.113883.3.464.1003.103.12.1001'`
    expect(parseValueSets(cql)[0]).toEqual({
      name: 'Diabetes',
      url: undefined,
      oid: '2.16.840.1.113883.3.464.1003.103.12.1001',
    })
  })

  it('leaves the OID undefined when the URL does not end in one', () => {
    expect(parseValueSets(`valueset "Local": 'http://example.org/ValueSet/local-thing'`)[0]).toEqual({
      name: 'Local',
      url: 'http://example.org/ValueSet/local-thing',
      oid: undefined,
    })
  })
})
