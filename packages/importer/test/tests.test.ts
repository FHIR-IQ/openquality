import { mkdir, mkdtemp, writeFile } from 'node:fs/promises'
import { tmpdir } from 'node:os'
import { join } from 'node:path'
import { describe, expect, it } from 'vitest'
import { readTestDeck } from '../src/tests.js'

const patient = (id: string) => ({ resourceType: 'Patient', id })

/** Writes `files` under the measure's deck directory and returns the content root. */
async function deck(files: Record<string, unknown>): Promise<string> {
  const root = await mkdtemp(join(tmpdir(), 'oq-deck-'))
  for (const [path, value] of Object.entries(files)) {
    const full = join(root, 'input/tests/measure/M', path)
    await mkdir(join(full, '..'), { recursive: true })
    await writeFile(full, JSON.stringify(value))
  }
  return root
}

describe('readTestDeck', () => {
  it('reads the Bundle and ignores separate copies beside it', async () => {
    const bundle = { resourceType: 'Bundle', entry: [{ resource: patient('p') }] }
    const root = await deck({ 'p/M-v0.1.000-IPPass-One.json': bundle, 'p/Patient-p.json': patient('p') })
    const { cases } = await readTestDeck(root, 'M')
    expect(cases.map((c) => c.name)).toEqual(['IPPass-One'])
    expect(JSON.parse(cases[0]!.json)).toEqual(bundle)
  })

  it('keeps a file as published, and refuses a case with no Bundle', async () => {
    const root = await deck({ 'p/M-v0.1.000-One.json': {} })
    const raw = '{ "resourceType": "Bundle",\n "value": 1.0 }'
    await writeFile(join(root, 'input/tests/measure/M/p/M-v0.1.000-One.json'), raw)
    expect((await readTestDeck(root, 'M')).cases[0]!.json).toBe(raw)
    await expect(readTestDeck(await deck({ 'p/p.json': patient('p') }), 'M')).rejects.toThrow('no Bundle in test case p')
  })

  it('refuses two cases whose names differ only in case', async () => {
    const root = await deck({
      'p/M-v0.1.000-Same.json': { resourceType: 'Bundle' },
      'q/M-v0.1.000-same.json': { resourceType: 'Bundle' },
    })
    await expect(readTestDeck(root, 'M')).rejects.toThrow('two test cases are both named')
  })

  it('finds a deck whose folder starts with the CMS number', async () => {
    const root = await deck({ '../CMS157N/p/CMS157-v0.1.000-IPPass-One.json': { resourceType: 'Bundle', entry: [{ resource: patient('p') }] } })
    expect((await readTestDeck(root, 'N')).cases.map((c) => c.name)).toEqual(['IPPass-One'])
  })

  it('removes CPT and CDT wording, keeps other names, and puts no name near a CPT system', async () => {
    const coding = [
      { system: 'http://www.ama-assn.org/go/cpt', code: '99386', display: 'licensed wording' },
      { system: 'http://www.ada.org/cdt', code: 'D0120', display: 'licensed dental wording' },
      { system: 'http://loinc.org', code: '1-1', display: 'kept' },
    ]
    const root = await deck({ 'p/M-v0.1.000-IPPass-One.json': { resourceType: 'Bundle', entry: [{ resource: { ...patient('p'), coding, note: 'Visit is Licensed wording' } }] } })
    const { cases, removed } = await readTestDeck(root, 'M')
    expect(removed).toEqual(['CDT D0120', 'CPT 99386'])
    expect(cases[0]!.json).not.toMatch(/licensed/i)
    expect(cases[0]!.json).toMatch(/Visit is CPT 99386/)
    expect(cases[0]!.json).toContain('kept')
    // What the "No licensed display text" step in ci.yml searches for.
    const lines = cases[0]!.json.split('\n')
    const cpt = lines.findIndex((l) => l.includes('ama-assn.org/go/cpt'))
    expect(lines.slice(cpt, cpt + 4).join()).not.toContain('"display"')
  })

  it('puts separate resource files into one Bundle, named from .madie, without licensed wording', async () => {
    const coding = [{ system: 'http://www.ama-assn.org/go/cpt', code: '99386', display: 'licensed wording' }]
    const root = await deck({
      '.madie': [{ patientId: 'p', testCaseId: 'c1', series: 'IPPass', title: 'One Visit' }],
      'p/Patient-p.json': patient('p'),
      'p/Encounter-e.json': { resourceType: 'Encounter', id: 'e', type: [{ coding }] },
    })
    const { cases, removed, assembled } = await readTestDeck(root, 'M')
    expect({ removed, assembled, name: cases[0]!.name }).toEqual({ removed: ['CPT 99386'], assembled: true, name: 'IPPass-One_Visit' })
    expect(JSON.parse(cases[0]!.json)).toEqual({
      resourceType: 'Bundle',
      id: 'c1',
      type: 'transaction',
      entry: [
        { fullUrl: 'https://madie.cms.gov/Encounter/e', resource: { resourceType: 'Encounter', id: 'e', type: [{ coding: [{ system: coding[0]!.system, code: '99386' }] }] }, request: { method: 'PUT', url: 'Encounter/e' } },
        { fullUrl: 'https://madie.cms.gov/Patient/p', resource: patient('p'), request: { method: 'PUT', url: 'Patient/p' } },
      ],
    })
  })

  it('refuses a folder that .madie does not name', async () => {
    const root = await deck({ '.madie': [{ patientId: 'other', title: 'One' }], 'p/Patient-p.json': patient('p') })
    await expect(readTestDeck(root, 'M')).rejects.toThrow('no Bundle in test case p')
  })

  it('returns no cases for a measure without a deck', async () => {
    expect(await readTestDeck(await deck({}), 'M')).toEqual({ cases: [], removed: [], assembled: false })
  })
})
