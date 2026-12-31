import { describe, expect, it } from 'vitest'
import { nameCptByNumber, reach, readLibrary, withoutCptNames } from '../site/logic.js'

const COMMON = readLibrary('Common', `library Common version '1.0.0'
using QICore version '6.0.0'
valueset "Office Visit": 'http://cts.nlm.nih.gov/fhir/ValueSet/1.2.3'
define "Visits":
  [Encounter: "Office Visit"]
define fluent function finished(e List<Encounter>):
  e where status = 'finished'
`)
const MAIN = readLibrary('Main', `library Main version '1.0.0'
include Common version '1.0.0' called C
valueset "Diabetes": 'http://cts.nlm.nih.gov/fhir/ValueSet/4.5.6'
parameter "Measurement Period" Interval<DateTime>
context Patient

// Who is counted.
define "Initial Population":
  exists C."Visits" and "Has Diabetes" // not "Commented Out"

/* Two versions of a function are one entry. */
define "Has Diabetes":
  exists [Condition: "Diabetes"] X where X.note != '"Quoted Text"' and "Measurement Period" is not null

define "Commented Out": true
define "Quoted Text": false
define function "Pick"(a Integer): a
define function "Pick"(a String): a
define "Loop": "Loop Back"
define "Loop Back": "Loop"
define "All Notes": [Observation] O return "Pick"(1)
`)
const libraries = new Map([['Common', COMMON], ['Main', MAIN]])

describe('readLibrary', () => {
  it('finds what a definition refers to, and not what comments and strings mention', () => {
    const start = MAIN.definitions.get('Initial Population')!
    expect(start.uses).toEqual(['Has Diabetes'])
    expect(start.imports).toEqual([{ library: 'Common', name: 'Visits' }])
    expect(MAIN.definitions.get('Has Diabetes')!.uses).toEqual([])
  })
  it('shows the source of each definition without the comment on the next one', () => {
    expect(MAIN.definitions.get('Initial Population')!.cql).toMatch(/not "Commented Out"$/)
  })
  it('keeps every version of a function', () => {
    expect(MAIN.definitions.get('Pick')!.cql.match(/define function/g)).toHaveLength(2)
    expect(MAIN.definitions.get('All Notes')).toMatchObject({ uses: ['Pick'], needs: [{ type: 'Observation', filter: '' }] })
  })
})

describe('reach', () => {
  it('follows definitions into other libraries and gives each value set its URL', () => {
    const found = reach('Initial Population', MAIN, libraries)
    expect(found.keys).toEqual(['Main|Initial Population', 'Main|Has Diabetes', 'Common|Visits'])
    expect(found.needs).toEqual([
      { type: 'Condition', filter: 'Diabetes', url: 'http://cts.nlm.nih.gov/fhir/ValueSet/4.5.6' },
      { type: 'Encounter', filter: 'Office Visit', url: 'http://cts.nlm.nih.gov/fhir/ValueSet/1.2.3' },
    ])
  })
  it('ends when definitions refer to each other', () => expect(reach('Loop', MAIN, libraries).keys).toHaveLength(2))
})

/** What one definition asks for, as `Type: filter`. */
const needs = (expression: string) =>
  readLibrary('L', `library L version '1.0.0'\ndefine "X":\n  ${expression}\n`).definitions.get('X')!.needs.map((n) => `${n.type}: ${n.filter}`)

describe('retrieves', () => {
  it.each([
    ['[Observation: "BMI [Ratio]"]', ['Observation: BMI [Ratio]']],
    ['[ServiceNotRequested: code = "EKG study"]', ['ServiceNotRequested: EKG study']],
    ['[Encounter: type in "Office Visit"]', ['Encounter: Office Visit']],
    ['[Observation: { "A", "B" }]', ['Observation: A, B']],
    ['[Observation: { "A", "B", "C", "D" }]', ['Observation: A, B, C and 1 more']],
    ['[Encounter: C."Office Visit"]', ['Encounter: Office Visit']],
    ['[QICore.Encounter]', ['Encounter: ']],
    ['exists ([Claim]) and exists [Coverage: "Payer"]', ['Claim: ', 'Coverage: Payer']],
  ])('reads %s', (cql, expected) => expect(needs(cql)).toEqual(expected))
  it.each(['Records[Position]', '"Medicare Records"[Later]', '"Records"["Target Position"]', 'First(Records)[0]', 'Interval[Start, End]'])(
    'does not take the list index in %s for a record', (cql) => expect(needs(cql)).toEqual([]))
})

describe('fluent functions', () => {
  // The indent on the second function is how several shared upstream libraries are written.
  const claims = readLibrary('Claims', `library Claims version '1.0.0'
define fluent function first(e Encounter):
  e.id
  define fluent function present(e Encounter):
    exists [Claim]
`)
  const main = readLibrary('M', `library M version '1.0.0'
include Claims version '1.0.0' called Claims
define "Injured": "Stays" S where S.present()
define "Stays": [Encounter]
`)
  it('are followed into the library that has them, although the call names none', () => {
    const found = reach('Injured', main, new Map([['Claims', claims], ['M', main]]))
    expect(found.keys).toContain('Claims|present')
    expect(found.needs.map((n) => n.type)).toEqual(['Claim', 'Encounter'])
  })
  it('do not take in an indented definition that comes after them', () => expect(claims.definitions.get('first')!.needs).toEqual([]))
})

describe('withoutCptNames', () => {
  it('replaces the longest name first, in any letter case', () =>
    expect(withoutCptNames('Has SOME visit (long), then some visit', new Map([['Some visit', '1'], ['Some visit (long)', '2']]))).toBe('Has CPT 2, then CPT 1'))
})

describe('nameCptByNumber', () => {
  it('replaces the name of a CPT code everywhere and leaves other codes alone', () => {
    expect(nameCptByNumber(`codesystem "CPT": 'http://www.ama-assn.org/go/cpt'
codesystem "LOINC": 'http://loinc.org'
code "Some descriptor": '00000' from "CPT"
code "Some test": '1-1' from "LOINC"
define "X": [Procedure: "Some descriptor"] union [Observation: "Some test"]`)).toBe(`codesystem "CPT": 'http://www.ama-assn.org/go/cpt'
codesystem "LOINC": 'http://loinc.org'
code "CPT 00000": '00000' from "CPT"
code "Some test": '1-1' from "LOINC"
define "X": [Procedure: "CPT 00000"] union [Observation: "Some test"]`)
  })
})
