import { readFileSync } from 'node:fs'
import { mkdir, mkdtemp, writeFile } from 'node:fs/promises'
import { tmpdir } from 'node:os'
import { join } from 'node:path'
import { afterEach, beforeAll, describe, expect, it, vi } from 'vitest'
import { MODELINFO, closureOf, compile, fetchExpansions, leftOutWarnings, rebindIncludes, resolveValueSets, scoreDeck, scorePopulation, terminologyServer, type LibrarySources, type MeasureResource, type TestBundle } from '../src/index.js'

// The smallest model the translator accepts. The real model files are fetched
// at run time, and these tests must not need the network.
const MODEL = `<?xml version="1.0" encoding="UTF-8"?>
<modelInfo name="FHIR" version="4.0.1" url="http://hl7.org/fhir" targetQualifier="fhir" patientClassName="FHIR.Patient" patientBirthDatePropertyName="birthDate.value"
  xmlns="urn:hl7-org:elm-modelinfo:r1" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance">
  <requiredModelInfo name="System" version="1.0.0"/>
  <typeInfo xsi:type="ClassInfo" namespace="FHIR" name="Patient" identifier="http://hl7.org/fhir/StructureDefinition/Patient" retrievable="true" baseType="System.Any">
    <element name="active" elementType="System.Boolean"/>
  </typeInfo>
</modelInfo>`

const MODELS = new Map([
  ['System|1.0.0', readFileSync(new URL('./fixtures/system-modelinfo.xml', import.meta.url), 'utf8')],
  ['FHIR|4.0.1', MODEL],
])

const CQL = (numerator: string, valueset = '') => `library Example version '1.0.0'
using FHIR version '4.0.1'
${valueset}
parameter "Measurement Period" Interval<DateTime>
context Patient
define "Initial Population": true
define "Denominator": true
define "Numerator": ${numerator}`

const population = (code: string, count?: number) => ({
  code: { coding: [{ system: 'http://terminology.hl7.org/CodeSystem/measure-population', code }] },
  ...(count === undefined ? { criteria: { language: 'text/cql-identifier', expression: { numerator: 'Numerator', denominator: 'Denominator' }[code] ?? 'Initial Population' } } : { count }),
})
const MEASURE = {
  resourceType: 'Measure',
  name: 'Example',
  url: 'http://example.org/Measure/Example',
  scoring: { coding: [{ code: 'proportion' }] },
  group: [{ population: [population('initial-population'), population('denominator'), population('numerator')] }],
} as unknown as MeasureResource

const testCase = (name: string, numerator: number, extra: object[] = []) => ({
  name,
  bundle: {
    resourceType: 'Bundle',
    entry: [
      { resource: { resourceType: 'Patient', id: name } },
      ...extra.map((resource) => ({ resource })),
      {
        resource: {
          resourceType: 'MeasureReport',
          period: { start: '2026-01-01', end: '2026-12-31' },
          group: [{ population: [population('initial-population', 1), population('denominator', 1), population('numerator', numerator), population('measure-population-observation', 7)] }],
        },
      },
    ],
  } as unknown as TestBundle,
})

describe('scoreDeck', () => {
  let valueSets: string
  beforeAll(async () => {
    valueSets = await mkdtemp(join(tmpdir(), 'oq-vs-'))
    await writeFile(join(valueSets, 'empty.json'), JSON.stringify({ resourceType: 'ValueSet', url: 'http://example.org/empty' }))
  })
  const run = (cql: string, cases: ReturnType<typeof testCase>[]) =>
    scoreDeck(MEASURE, 'Example', new Map([['Example', cql]]), MODELS, [valueSets], cases)

  it('counts a case whose populations all agree, and does not compare observation values', async () => {
    const result = await run(CQL('true'), [testCase('a', 1)])
    expect(result).toMatchObject({ cases: 1, matched: 1, mismatched: [], unscored: [] })
  })

  it('reports the population that differs', async () => {
    const result = await run(CQL('false'), [testCase('a', 1), testCase('b', 0)])
    expect(result.matched).toBe(1)
    expect(result.mismatched).toEqual([{ name: 'a', differences: [{ group: 0, population: 'numerator', expected: 1, actual: 0 }] }])
  })

  it('is blocked, not wrong, when a value set has no codes', async () => {
    const result = await run(CQL('true', `valueset "Empty": 'http://example.org/empty'`), [testCase('a', 1)])
    expect(result.blocked).toMatch(/1 of 1 value sets/)
    expect(result.missingValueSets).toEqual(['http://example.org/empty'])
    expect(result.matched).toBe(0)
  })

  it('is blocked when a library it includes is absent', async () => {
    const result = await run(CQL('true').replace('parameter', "include Absent version '1.0.0'\nparameter"), [testCase('a', 1)])
    expect(result.blocked ?? result.compileErrors.join()).toMatch(/Absent|translat/)
    expect(result.matched).toBe(0)
  })

  it('is blocked when a definition has an error, even though the rest translates', async () => {
    const result = await run(CQL('Undefined_Thing'), [testCase('a', 0)])
    expect(result.blocked).toBe('the translator reports errors in the CQL')
  })

  it('does not count a report that states no population as a match', async () => {
    const cases = [[], [{ population: [] }], [{ population: [population('measure-observation', 7)] }]].map((group, i) => {
      const empty = testCase(`c${i}`, 1)
      ;(empty.bundle.entry.at(-1)!.resource as any).group = group
      return empty
    })
    const result = await run(CQL('true'), cases)
    expect(result.matched).toBe(0)
    expect(result.unscored.map((u) => u.reason)).toEqual(Array(3).fill('its MeasureReport states no expected populations'))
  })

  it('says why a case could not be scored', async () => {
    const noReport = testCase('a', 1)
    noReport.bundle.entry.pop()
    const twoPatients = testCase('b', 1, [{ resourceType: 'Patient', id: 'other' }])
    const result = await run(CQL('true'), [noReport, twoPatients])
    expect(result.unscored).toEqual([
      { name: 'a', reason: 'it carries no expected MeasureReport' },
      { name: 'b', reason: 'it has 2 patients, and one is needed' },
    ])
  })
})

describe('results that would look clinical and are not', () => {
  it('does not compare a population whose criterion names no definition, and says so', async () => {
    const result = await scoreDeck(MEASURE, 'Example', new Map([['Example', CQL('true').replace('define "Numerator"', 'define "numerator"')]]), MODELS, [], [testCase('a', 1)])
    expect(result.unresolvedCriteria).toEqual([{ group: 0, population: 'numerator', expression: 'Numerator' }])
    expect(result.mismatched).toEqual([])
  })

  it('does not score a case in which two episodes share an id', async () => {
    const byEncounter = { ...MEASURE, group: [{ ...MEASURE.group![0], extension: [{ url: 'http://example.org/cqfm-populationBasis', valueCode: 'Encounter' }] }] } as MeasureResource
    const encounter = { resourceType: 'Encounter', id: 'e1' }
    const result = await scoreDeck(byEncounter, 'Example', new Map([['Example', CQL('true')]]), MODELS, [], [testCase('a', 1, [encounter, encounter])])
    expect(result.unscored).toEqual([{ name: 'a', reason: 'two resources in it are Encounter/e1' }])
  })
})

describe('value sets that hold one page of a longer list', () => {
  const codes = (...list: string[]) => list.map((code) => ({ system: 's', code }))
  const url = (name: string) => `http://example.org/${name}`
  const write = async (sets: Record<string, object>) => {
    const dir = await mkdtemp(join(tmpdir(), 'oq-page-'))
    for (const [name, set] of Object.entries(sets)) await writeFile(join(dir, `${name}.json`), JSON.stringify({ resourceType: 'ValueSet', url: url(name), ...set }))
    return dir
  }
  const page = { expansion: { total: 3, contains: codes('1') } }

  it('are rebuilt from the codes and member sets they list', async () => {
    const dir = await write({
      group: { ...page, compose: { include: [{ valueSet: [url('member')] }, { system: 's', concept: [{ code: '3' }] }] } },
      member: { expansion: { total: 2, contains: codes('1', '2') } },
    })
    const { store } = await resolveValueSets([url('group')], [dir])
    expect(store.get(url('group'))?.expansion?.contains).toEqual(codes('1', '2', '3'))
  })

  it('count as missing when a code system is named beside a member set', async () => {
    const dir = await write({ group: { compose: { include: [{ system: 't', valueSet: [url('m')] }] } }, m: { expansion: { contains: codes('1') } } })
    expect((await resolveValueSets([url('group')], [dir])).store.size).toBe(0)
  })

  it('take the codes under a heading in a member set, and not an abstract heading', async () => {
    const dir = await write({
      group: { compose: { include: [{ valueSet: [url('member')] }] } },
      member: { expansion: { contains: [{ system: 's', code: 'P', abstract: true, contains: codes('C') }] } },
    })
    const { store } = await resolveValueSets([url('group')], [dir])
    expect(store.get(url('group'))?.expansion?.contains).toEqual(codes('C'))
  })

  it('count as missing when they cannot be made whole, and a later directory may supply them', async () => {
    const short = await write({ a: { ...page, compose: { include: [{ system: 's', concept: [{ code: '1' }] }] } } })
    // Two value sets in one include mean the codes in both, not in either.
    const intersect = await write({ a: { ...page, compose: { include: [{ valueSet: [url('m'), url('n')] }] } }, m: { expansion: { contains: codes('1', '2') } }, n: { expansion: { contains: codes('3') } } })
    const whole = await write({ a: { expansion: { total: 3, contains: codes('1', '2', '3') } } })
    expect((await resolveValueSets([url('a')], [short, intersect])).store.size).toBe(0)
    expect(await resolveValueSets([url('a')], [short, whole])).toMatchObject({ fallback: [url('a')] })
  })
})

describe('value sets defined by more than the codes they list', () => {
  const listed = { system: 's', concept: [{ code: '1' }] }
  const resolve = async (compose: object) => {
    const dir = await mkdtemp(join(tmpdir(), 'oq-compose-'))
    await writeFile(join(dir, 'a.json'), JSON.stringify({ resourceType: 'ValueSet', url: 'http://example.org/a', compose }))
    return (await resolveValueSets(['http://example.org/a'], [dir])).store.size
  }

  it('are used when every include lists its codes', async () => {
    expect(await resolve({ include: [listed, { system: 't', concept: [{ code: '2' }] }] })).toBe(1)
  })

  it.each([
    ['a filter', { include: [listed, { system: 's', filter: [{ property: 'concept', op: 'is-a', value: '9' }] }] }],
    ['a member set that is absent', { include: [listed, { valueSet: ['http://example.org/b'] }] }],
    ['a whole code system', { include: [listed, { system: 't' }] }],
    ['an exclusion', { include: [listed], exclude: [{ system: 's', concept: [{ code: '1' }] }] }],
  ])('count as missing when there is %s', async (_, compose) => {
    expect(await resolve(compose)).toBe(0)
  })
})

describe('fetchExpansions', () => {
  const all = ['1', '2', '3', '4'].map((code) => ({ system: 's', code }))
  afterEach(() => vi.unstubAllGlobals())
  /** A server that answers `page` codes at a time. */
  const serve = (expansion: (offset: number) => object) =>
    vi.stubGlobal('fetch', async (address: string) => {
      const offset = Number(new URL(address).searchParams.get('offset'))
      return new Response(JSON.stringify({ resourceType: 'ValueSet', expansion: expansion(offset) }))
    })
  const fetchAll = async () => {
    const dir = await mkdtemp(join(tmpdir(), 'oq-fetch-'))
    const result = await fetchExpansions(['http://example.org/a'], terminologyServer('http://example.org'), dir)
    const { store } = await resolveValueSets(['http://example.org/a'], [dir])
    const expansion = store.get('http://example.org/a')?.expansion
    return { ...result, expansion, codes: expansion?.contains }
  }

  it('reads every page, with or without a stated total', async () => {
    serve((offset) => ({ total: 4, contains: all.slice(offset, offset + 2) }))
    expect((await fetchAll()).codes).toEqual(all)
    serve((offset) => ({ contains: all.slice(offset, offset + 2) }))
    expect((await fetchAll()).codes).toEqual(all)
  })

  it('asks a terminology server for the US edition of SNOMED CT, a page at a time', () => {
    const asked = new URL(terminologyServer('http://example.org/r4/').request('http://example.org/a', 1000).url)
    expect(asked.pathname).toBe('/r4/ValueSet/$expand')
    expect(Object.fromEntries(asked.searchParams)).toEqual({
      url: 'http://example.org/a',
      offset: '1000',
      count: '1000',
      'system-version': 'http://snomed.info/sct|http://snomed.info/sct/731000124108',
    })
  })

  it('stops when a server ignores the offset', async () => {
    serve(() => ({ contains: all }))
    expect((await fetchAll()).codes).toEqual(all)
  })

  it('refuses a full page sent twice with no total, which may be cut short', async () => {
    const page = Array.from({ length: 1000 }, (_, i) => ({ system: 's', code: String(i) }))
    serve(() => ({ contains: page }))
    expect((await fetchAll()).failed).toEqual([{ url: 'http://example.org/a', reason: 'the server sent the same 1000 codes twice and no total' }])
  })

  it('does not say that the joined pages are one page', async () => {
    const edition = { name: 'system-version', valueUri: 'x' }
    serve((offset) => ({ total: 4, offset, parameter: [{ name: 'offset', valueInteger: offset }, { name: 'count', valueInteger: 2 }, edition], contains: all.slice(offset, offset + 2) }))
    expect((await fetchAll()).expansion).toEqual({ total: 4, parameter: [edition], contains: all })
  })

  it('keeps the warnings of the page that has the most', async () => {
    const warnings = [0, 2, 1]
    vi.stubGlobal('fetch', async (address: string) => {
      const offset = Number(new URL(address).searchParams.get('offset'))
      const issue = Array.from({ length: warnings[offset] }, () => ({ severity: 'warning', code: 'code-invalid' }))
      const extension = [{ url: 'http://hl7.org/fhir/StructureDefinition/expansion-issue', valueReference: { reference: '#oo1' } }]
      return new Response(JSON.stringify({ resourceType: 'ValueSet', ...(issue.length ? { contained: [{ resourceType: 'OperationOutcome', id: 'oo1', issue }] } : {}), expansion: { total: 3, ...(issue.length ? { extension } : {}), contains: [all[offset]] } }))
    })
    const dir = await mkdtemp(join(tmpdir(), 'oq-fetch-'))
    await fetchExpansions(['http://example.org/a'], terminologyServer('http://example.org'), dir)
    const { store } = await resolveValueSets(['http://example.org/a'], [dir])
    expect(leftOutWarnings(store.get('http://example.org/a'))).toBe(2)
    expect(store.get('http://example.org/a')?.expansion?.contains).toEqual(all.slice(0, 3))
  })

  it('refuses a first page sent again and again, when the total says there is more', async () => {
    serve(() => ({ total: 4, contains: all.slice(0, 2) }))
    expect((await fetchAll()).failed).toEqual([{ url: 'http://example.org/a', reason: 'only 2 of 4 codes were returned' }])
  })

  it('reports a set that ends short of its total, and does not write it', async () => {
    serve((offset) => ({ total: 4, contains: all.slice(offset, 3) }))
    expect(await fetchAll()).toMatchObject({ fetched: [], failed: [{ url: 'http://example.org/a', reason: 'only 3 of 4 codes were returned' }], codes: undefined })
  })
})

it('does not turn a single value into a list of one, which other engines may refuse', () => {
  expect(compile('A', new Map([['A', "library A version '1.0.0'\ndefine B: Count(1)"]]), MODELS).errors).not.toEqual([])
})

describe('library versions', () => {
  const sources: LibrarySources = new Map([
    ['Root', `library Root version '1.0.0'\ninclude Shared version '1.0.0' called S\ndefine A: S.B`],
    ['Shared', `library Shared version '2.0.0'\ndefine B: 1`],
  ])

  it('follows includes to every library a measure needs', () => {
    expect([...closureOf('Root', sources).names].sort()).toEqual(['Root', 'Shared'])
  })

  it('reports each include it changes and leaves the source alone', () => {
    const { rebound } = rebindIncludes('Root', sources.get('Root')!, sources)
    expect(rebound).toEqual([{ library: 'Root', include: 'Shared', declared: '1.0.0', used: '2.0.0' }])
    expect(sources.get('Root')).toContain(`include Shared version '1.0.0'`)
  })

  it('changes only the version, whatever the layout, and leaves an include with none', () => {
    const own = new Map([['A', "library A version '2'"], ['B', "library B version '10'"]])
    const cql = `include "A" /* v '1' */ version '1' called X  include B\n version '9' include A`
    const result = rebindIncludes('Root', cql, own)
    expect(result.cql).toBe(`include "A" /* v '1' */ version '2' called X  include B\n version '10' include A`)
    expect(result.rebound.map((r) => r.include)).toEqual(['A', 'B'])
  })

  it('translates a library whose include it rebound', () => {
    expect(compile('Root', sources, MODELS).errors).toEqual([])
  })
})

it('scores the other patients when some files cannot be used, and names each with why', async () => {
  const [dir, patients] = [await mkdtemp(join(tmpdir(), 'oq-package-')), await mkdtemp(join(tmpdir(), 'oq-patients-'))]
  await writeFile(join(dir, 'openquality.yaml'), 'id: example/a\nversion: 1.0.0\nlicense: MIT\nartifacts:\n  - path: cql/a.cql\n    type: cql\n  - path: a.json\n    type: fhir/Measure\n')
  await mkdir(join(dir, 'cql'))
  await writeFile(join(dir, 'cql', 'a.cql'), CQL('true'))
  await writeFile(join(dir, 'a.json'), JSON.stringify(MEASURE))
  await writeFile(join(patients, 'bad.json'), '{"resourceType": "Bundle", ')
  await writeFile(join(patients, 'null.json'), 'null')
  await mkdir(join(patients, 'folder.json'))
  const other = (extra: object, patient: object = { id: 'q' }, entry: object = {}) => JSON.stringify({ resourceType: 'Bundle', ...extra, entry: [{ ...entry, resource: { resourceType: 'Patient', ...patient } }] })
  await writeFile(join(patients, 'history.json'), other({ type: 'history' }))
  await writeFile(join(patients, 'noid.json'), other({}, {}))
  await writeFile(join(patients, 'url.json'), other({}, { id: 'q' }, { fullUrl: 7 }))
  await writeFile(join(patients, 'shape.json'), other({}, { id: 'q', category: { coding: 'private' } }))
  await writeFile(join(patients, 'ok.json'), JSON.stringify({ resourceType: 'Bundle', entry: [{ resource: { resourceType: 'Patient', id: 'p' } }] }))
  const score = await scorePopulation(dir, new Map(), MODELS, [], patients, ['2026-01-01', '2026-12-31'])
  const unreadable = [
    'bad.json (not valid JSON)',
    'folder.json (cannot be opened as a file)',
    'history.json (a history Bundle)',
    'noid.json (its Patient has no id)',
    'shape.json (cannot be read as FHIR)',
    'url.json (cannot be read as FHIR)',
  ]
  expect(score).toMatchObject({ patients: 1, unreadable, skipped: ['null.json'], groups: [{ counts: { 'initial-population': 1, numerator: 1 } }] })
})

it('pins the model files to a commit', () => {
  expect(MODELINFO.ref).toMatch(/^[0-9a-f]{40}$/)
})
