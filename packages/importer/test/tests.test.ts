import { mkdir, mkdtemp, writeFile } from 'node:fs/promises'
import { tmpdir } from 'node:os'
import { join } from 'node:path'
import { describe, expect, it } from 'vitest'
import { readTestDeck } from '../src/tests.js'

const patient = (id: string) => ({ resourceType: 'Patient', id })
const report = { resourceType: 'MeasureReport', id: 'a-report' }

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

  it('assembles separate resources, patient first and report last, named from .madie', async () => {
    const root = await deck({
      '.madie': [{ patientId: 'p', series: 'IPPass', title: 'One' }],
      'p/a-report.json': report,
      'p/z-encounter.json': { resourceType: 'Encounter', id: 'e' },
      'p/p.json': patient('p'),
    })
    const { cases } = await readTestDeck(root, 'M')
    expect(cases.map((c) => c.name)).toEqual(['IPPass-One'])
    const types = JSON.parse(cases[0]!.json).entry.map((e: any) => e.resource.resourceType)
    expect(types).toEqual(['Patient', 'Encounter', 'MeasureReport'])
  })

  it('refuses two cases whose names differ only in case', async () => {
    const root = await deck({
      '.madie': [
        { patientId: 'p', title: 'Same' },
        { patientId: 'q', title: 'same' },
      ],
      'p/p.json': patient('p'),
      'q/q.json': patient('q'),
    })
    await expect(readTestDeck(root, 'M')).rejects.toThrow('two test cases are both named')
  })

  it('finds a deck whose folder starts with the CMS number', async () => {
    const root = await deck({ '../CMS157N/p/CMS157-v0.1.000-IPPass-One.json': { resourceType: 'Bundle', entry: [{ resource: patient('p') }] } })
    expect((await readTestDeck(root, 'N')).cases.map((c) => c.name)).toEqual(['IPPass-One'])
  })

  it('returns no cases for a measure without a deck', async () => {
    expect(await readTestDeck(await deck({}), 'M')).toEqual({ cases: [], removed: [] })
  })
})
