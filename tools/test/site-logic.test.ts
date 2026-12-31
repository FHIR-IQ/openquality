import { describe, expect, it } from 'vitest'
import { reach, readLibrary } from '../site/logic.js'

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
