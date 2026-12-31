import { mkdir, mkdtemp, rm, writeFile } from 'node:fs/promises'
import { readFileSync, readdirSync } from 'node:fs'
import { tmpdir } from 'node:os'
import { join } from 'node:path'
import { readCorpus } from '@openquality/core'
import { afterAll, beforeAll, describe, expect, it } from 'vitest'
import { corpusCptNames, readFacts, type Facts } from '../site/facts.js'

const population = (code: string, rest: object) => ({ code: { coding: [{ code }] }, ...rest })
const setting = (name: string, value: string) => ({ url: `http://hl7.org/fhir/us/cqfmeasures/StructureDefinition/cqfm-${name}`, valueCode: value })
const report = (...counts: [string, number?][]) =>
  JSON.stringify({ resourceType: 'Bundle', entry: [{ resource: { resourceType: 'MeasureReport', group: [{ population: counts.map(([code, count]) => population(code, { count })) }] } }] })

let dir: string
let facts: Facts
beforeAll(async () => {
  dir = await mkdtemp(join(tmpdir(), 'oq-facts-'))
  for (const d of ['cql', 'fhir', 'tests']) await mkdir(join(dir, d))
  await writeFile(join(dir, 'README.md'), '# Small\n\n> Draft written by AI agents from the public specification.\n')
  await writeFile(join(dir, 'openquality.yaml'), `id: test/small
version: 0.1.0
license: CC0-1.0
measure: { title: Small, steward: Nobody }
artifacts:
  - { path: cql/Small.cql, type: cql }
  - { path: fhir/Measure-Small.json, type: fhir/Measure }
`)
  await writeFile(join(dir, 'cql/Small.cql'), `library Small version '0.1.0'
valueset "Office Visit": 'http://cts.nlm.nih.gov/fhir/ValueSet/1.2.3'
define "Seen": exists [Encounter: "Office Visit"]
define "Out A": exists [Condition]
define "Out B": false
`)
  await writeFile(join(dir, 'fhir/Measure-Small.json'), JSON.stringify({
    resourceType: 'Measure', extension: [setting('scoring', 'cohort')],
    group: [{ extension: [setting('scoring', 'proportion'), setting('populationBasis', 'boolean')], population: [
      population('initial-population', { criteria: { expression: 'Seen' } }),
      population('numerator-exclusion', { criteria: { expression: 'Out A' } }),
      population('numerator-exclusion', { criteria: { expression: 'Out B' } }),
      population('numerator', { criteria: { expression: 'Absent' } }),
    ] }],
  }))
  await writeFile(join(dir, 'tests/a.json'), report(['initial-population', 1], ['numerator-exclusion', 0], ['numerator-exclusion', 1]))
  await writeFile(join(dir, 'tests/b.json'), report(['initial-population', 1], ['numerator-exclusion', 0]))
  facts = (await readFacts(dir, new Map()))!
})
afterAll(() => rm(dir, { recursive: true, force: true }))

describe('readFacts', () => {
  it('reads what the measure needs, with each value set address', () => expect(facts.needs).toEqual([
    { type: 'Condition', filter: '', url: '' },
    { type: 'Encounter', filter: 'Office Visit', url: 'http://cts.nlm.nih.gov/fhir/ValueSet/1.2.3' },
  ]))
  it('matches expected counts by kind and position, and does not turn an absent one into 0', () => {
    expect(facts.cases.map((c) => c.counts)).toEqual([[[1, 0, 1, undefined]], [[1, 0, undefined, undefined]]])
    expect(facts.groups[0].populations.map((p) => [p.cases, p.stated])).toEqual([[2, true], [0, true], [1, true], [0, false]])
  })
  it('lets a group setting win over the measure setting', () => expect(facts.groups[0]).toMatchObject({ scoring: 'proportion', basis: 'boolean' }))
  it('knows which packages say AI agents wrote them', () => expect(facts.byAgents).toBe(true))
})

describe('the published measure pages', () => {
  const MEASURES = join(import.meta.dirname, '../../site/measures')
  const pages = readdirSync(MEASURES).filter((f) => f.endsWith('.html')).map((f) => [f, readFileSync(join(MEASURES, f), 'utf8')] as const)

  // FHIR R4 resources the corpus reads, and the QI-Core and US Core names for profiles of them.
  const RECORD = new RegExp('^(AdverseEvent|AllergyIntolerance|Claim|Communication(NotDone)?|Condition(EncounterDiagnosis|ProblemsHealthConcerns)?|Coverage|Device(Request|NotRequested)?|' +
    'DiagnosticReport(Lab|Note)?|Encounter|ExplanationOfBenefit|Immunization(NotDone)?|LaboratoryResultObservation|Location|' +
    'Medication(|Administration|AdministrationNotDone|Dispense|NotDispensed|Request|NotRequested|Statement)|Observation(Cancelled|ClinicalResult|ScreeningAssessment)?|SimpleObservation|Organization|Patient|' +
    'Procedure(NotDone)?|Service(Request|NotRequested)|Task(Rejected|NotDone)?|USCore\\w+Profile)$')
  it('name only real kinds of record', () => {
    const odd = pages.flatMap(([file, html]) => {
      const table = /<section class="part" id="data">[\s\S]*?<\/section>/.exec(html)?.[0] ?? ''
      return [...table.matchAll(/<tr><td>([^<]*)<\/td>/g)].filter((m) => !RECORD.test(m[1])).map((m) => `${file}: ${m[1]}`)
    })
    expect([...new Set(odd)]).toEqual([])
  })
  it('carry no CPT wording that the corpus uses as a code name', async () => {
    const corpus = await readCorpus(['cms-fhir-2026', 'cms-dqm-2026', 'community'].map((c) => join(import.meta.dirname, '../../measures', c)))
    const worded = [...(await corpusCptNames(corpus))].filter(([name, number]) => name !== `CPT ${number}`).map(([name]) => name.toLowerCase())
    expect(worded.length).toBeGreaterThan(0)
    const plain = (html: string) => html.replace(/&quot;/g, '"').replace(/&amp;/g, '&').toLowerCase()
    expect(pages.flatMap(([file, html]) => worded.filter((name) => plain(html).includes(name)).map((name) => `${file}: ${name}`))).toEqual([])
  })
  it('say that the package is a draft', () => {
    expect(pages.length).toBeGreaterThan(0)
    for (const [file, html] of pages) expect(html, file).toContain('<p class="warn">Draft. ')
  })
})
