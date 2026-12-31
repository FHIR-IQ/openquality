import { mkdir, mkdtemp, rm, writeFile } from 'node:fs/promises'
import { readFileSync, readdirSync } from 'node:fs'
import { tmpdir } from 'node:os'
import { join } from 'node:path'
import { readCorpus } from '@openquality/core'
import { afterAll, beforeAll, describe, expect, it } from 'vitest'
import { categorizer } from '../site/categories.js'
import { render, type MeasurePage } from '../site/explorer.js'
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
  await writeFile(join(dir, 'README.md'), '# Small\n\n> Draft written by AI agents from the public specification.\n\n### What this package computes\n\nThe unadjusted part. It is not the CMS rate.\n\n## Next\n')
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
  it('reads what the package leaves out', () => expect(facts.computes).toBe('The unadjusted part. It is not the CMS rate.'))
  it('knows which packages say AI agents wrote them', () => expect(facts.byAgents).toBe(true))
})

describe('a measure page', () => {
  const page = async (change: Partial<Facts> = {}): Promise<string> => {
    const shown = { ...facts, ...change }
    const measure: MeasurePage = { id: 'test/small', url: '/measures/small', title: 'Small', facts: shown, categories: (await categorizer())(shown) }
    return render(measure, [], [])
  }
  it('shows a count that no test states as not stated, never as 0', async () => {
    const html = await page()
    expect(html).toContain('<b>Numerator</b><span class="bar"><i style="width:0%"></i></span><span class="n">not stated</span>')
    expect(html).toContain('<td class="num">not stated</td>')
  })
  it('names a population whose definition the CQL does not have', async () =>
    expect(await page()).toContain('so they are not drawn: Numerator (&quot;Absent&quot;).'))
  it('says at the top what the package leaves out', async () => expect((await page()).split('<section')[0]).toContain('It is not the CMS rate.'))
  it('escapes a file name in its link', async () => {
    const manifest = { ...facts.manifest, artifacts: [...facts.manifest.artifacts, { path: 'cql/a"><b>.cql', type: 'cql' as const }] }
    const html = await page({ manifest })
    expect(html).toContain('cql/a&quot;&gt;&lt;b&gt;.cql')
    expect(html).not.toContain('a"><b>.cql')
  })
  it('says when the timing is a guess, and gives the reason when it is not', async () => {
    expect(await page()).toContain('Timing is a guess, made only from the fact that this measure counts patients.')
    const read = await page({ slug: 'hospice-visits-last-days-of-life' })
    expect(read).toContain('Timing: The patient has died.')
    expect(read).not.toContain('Timing is a guess')
  })
})

describe('the categories of real packages', () => {
  const values = async (path: string) => {
    const root = join(import.meta.dirname, '../../measures')
    const corpus = await readCorpus(['cms-fhir-2026', 'cms-dqm-2026', 'community'].map((c) => join(root, c)))
    // Facts carry the repository path, which the CMIT link is looked up by.
    const read = (await readFacts(`measures/${path}`, corpus))!
    return (await categorizer())(read).values
  }
  it.each([
    ['cms-fhir-2026/controlling-high-blood-pressure', { timing: ['prospective'], enrollment: ['not-continuous'], scoring: ['proportion'], counts: ['patients'] }],
    ['cms-fhir-2026/hospital-harm-pressure-injury', { timing: ['retrospective'], enrollment: ['not-continuous'], scoring: ['proportion'], counts: ['events'] }],
    ['cms-dqm-2026/use-of-high-risk-medications-in-older-adults', { timing: ['retrospective'], counts: ['patients'] }],
    ['community/contraceptive-care-all-women', { timing: ['prospective'], enrollment: ['continuous'], counts: ['patients'] }],
  ])('%s', async (path, expected) => expect(await values(path)).toMatchObject(expected))
  it('files breast cancer screening under a Medicare program', async () =>
    expect((await values('cms-fhir-2026/breast-cancer-screening')).program).toContain('medicare'))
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
