import { mkdir, mkdtemp, readFile, writeFile } from 'node:fs/promises'
import { tmpdir } from 'node:os'
import { join } from 'node:path'
import { describe, expect, it, vi } from 'vitest'
import { emptyDeck, emptyPreparation, type PackageResult, type PopulationScore } from '@openquality/runner'
import { allScored, describeFiles, describeScore, runScore } from '../src/commands/score.js'
import { summarise } from '../src/commands/test.js'
import { runTestSql } from '../src/commands/test-sql.js'
import { runWorkers } from '../src/workers.js'

// No download and no engine: the score below is what a worker would send back.
vi.mock('@openquality/runner', async (original) => ({ ...(await original<object>()), loadModelInfo: vi.fn() }))
vi.mock('../src/workers.js', async (original) => ({ ...(await original<object>()), runWorkers: vi.fn() }))

const result = (id: string, extra: Partial<PackageResult> = {}): PackageResult => ({ ...emptyDeck(), dir: id, id, ...extra })
const run = (...results: PackageResult[]) => {
  const lines: string[] = []
  return { code: summarise(results, (line) => lines.push(line)), text: lines.join('\n') }
}

describe('the test-all summary', () => {
  it('passes only when every case of every package matches', () => {
    expect(run(result('a', { cases: 2, matched: 2 }), result('library'))).toMatchObject({ code: 0 })
  })

  it.each([
    ['DIFFERS', { cases: 2, matched: 1, mismatched: [{ name: 'x', differences: [{ group: 0, population: 'numerator', expected: 1, actual: 0 }] }] }],
    ['DIFFERS', { cases: 1, unscored: [{ name: 'x', reason: 'why' }] }],
    ['INVALID', { cases: 1, matched: 1, compileErrors: ['bad'] }],
    ['BLOCKED', { cases: 1, blocked: 'why' }],
  ])('fails and prints %s for %j', (status, extra) => {
    const { code, text } = run(result('a', extra))
    expect(code).toBe(1)
    expect(text).toContain(`${status}  a`)
    expect(text).toContain('1 packages with test cases: 0 match fully')
  })

  it('fails for a broken package without cases, and does not count it among those with cases', () => {
    const { code, text } = run(result('a', { compileErrors: ['bad'] }), result('b', { blocked: 'why' }))
    expect(code).toBe(1)
    expect(text).toContain('0 packages with test cases')
    expect(text).toContain('2 packages without test cases have a problem of their own: 1 blocked, 1 not valid')
  })

  it('names a package whose only problem is a population without a definition', () => {
    const { code, text } = run(result('a', { unresolvedCriteria: [{ group: 0, population: 'numerator', expression: 'Numerator' }] }))
    expect(code).toBe(1)
    expect(text).toContain('INVALID  a')
  })
})

describe('test-sql', () => {
  const COUNT = { code: { coding: [{ code: 'numerator' }] } }
  const write = async (expected: number) => {
    const dir = await mkdtemp(join(tmpdir(), 'oq-sql-'))
    await mkdir(join(dir, 'tests'))
    await writeFile(join(dir, 'openquality.yaml'), 'id: example/sql\nversion: 1.0.0\nlicense: MIT\nartifacts:\n  - path: q.sql\n    type: sql\n    dialect: ansi\n')
    await writeFile(join(dir, 'q.sql'), "SELECT 'c0-p' AS patient_id, 1 AS numerator")
    const report = { resourceType: 'MeasureReport', period: { start: '2026-01-01', end: '2026-12-31' }, group: [{ population: [{ ...COUNT, count: expected }] }] }
    await writeFile(join(dir, 'tests', 'a.json'), JSON.stringify({ resourceType: 'Bundle', entry: [{ resource: { resourceType: 'Patient', id: 'p' } }, { resource: report }] }))
    return dir
  }

  it('exits 0 only when every count matches', async () => {
    expect(await runTestSql(await write(1), {}, () => {})).toBe(0)
    expect(await runTestSql(await write(0), {}, () => {})).toBe(1)
  }, 30_000)

  it('says so when a package has no query', async () => {
    const dir = await mkdtemp(join(tmpdir(), 'oq-sql-'))
    await writeFile(join(dir, 'openquality.yaml'), 'id: example/none\nversion: 1.0.0\nlicense: MIT\nartifacts: []\n')
    const lines: string[] = []
    expect(await runTestSql(dir, {}, (line) => lines.push(line))).toBe(1)
    expect(lines[0]).toMatch(/has no SQL query|does not parse/)
  })
})

describe('a score', () => {
  it('succeeds only when every measure ran and every patient was evaluated', () => {
    const score = (extra: Partial<PopulationScore> = {}): PopulationScore => ({
      ...emptyPreparation(), id: 'a', title: 'A', directionCorrected: false, sexNotStated: 0, skipped: [], unreadable: [], patients: 1, failed: [], groups: [], ...extra,
    })
    expect(allScored([score()])).toBe(true)
    for (const bad of [{ blocked: 'why' }, { patients: 0 }, { unreadable: ['a.json'] }, { failed: [{ patient: 'p', reason: 'why' }] }]) expect(allScored([score(), score(bad)])).toBe(false)
  })

  it('says which library versions were changed, and why there is no rate', () => {
    const score: PopulationScore = {
      ...emptyPreparation(), id: 'a', title: 'A', directionCorrected: false, sexNotStated: 0, skipped: [], unreadable: [], patients: 1, failed: [],
      rebound: [{ library: 'A', include: 'Shared', declared: '1.0.0', used: '2.0.0' }],
      groups: [{ counts: { denominator: 1 }, gaps: [], notCalculated: 'ratio scoring' }],
    }
    const lines: string[] = []
    describeScore(score, (line) => lines.push(line))
    expect(lines.join('\n')).toContain('Shared 1.0.0 as 2.0.0')
    expect(lines.join('\n')).toContain('rate not calculated (ratio scoring); denominator 1')
  })

  const scored = (...counts: Record<string, number>[]): PopulationScore => ({
    ...emptyPreparation(), id: 'a', title: 'A', directionCorrected: false, sexNotStated: 0, skipped: ['two.json'], unreadable: ['bad.json (not valid JSON)'], patients: 2, failed: [],
    groups: counts.map((c) => ({ counts: c, gaps: [] })),
  })
  const printed = (print: (write: (line: string) => void) => void) => {
    const lines: string[] = []
    print((line) => lines.push(line))
    return lines.join('\n')
  }

  it('warns when nobody is in any initial population, and not when one group has somebody', () => {
    expect(printed((write) => describeScore(scored({ 'initial-population': 0 }, { 'initial-population': 0 }), write))).toContain('no patient is in the initial population')
    expect(printed((write) => describeScore(scored({ 'initial-population': 0 }, { 'initial-population': 1 }), write))).not.toContain('WARNING')
  })

  it('names each file it did not read once, and why', () => {
    const text = printed((write) => describeFiles([scored(), scored()], ['.DS_Store', 'bad.json', 'more.ndjson', 'ok.json', 'two.json'], write))
    expect(text.split('\n')).toEqual([
      'Files without exactly one patient, not read: two.json',
      'WARNING: files that could not be used, not read: bad.json (not valid JSON)',
      'Files whose names do not end in .json, not read: more.ndjson',
    ])
  })

  it('prints those files in a run, writes the scores and fails', async () => {
    const dir = await mkdtemp(join(tmpdir(), 'oq-score-'))
    await writeFile(join(dir, 'more.ndjson'), '')
    const json = join(await mkdtemp(join(tmpdir(), 'oq-score-')), 'scores.json')
    const scores = [scored({ 'initial-population': 1 })]
    vi.mocked(runWorkers).mockResolvedValue(scores)
    const lines: string[] = []
    expect(await runScore(['a'], { corpus: [], patients: dir, period: '2026', json }, (line) => lines.push(line))).toBe(1)
    expect(lines.slice(-3)).toEqual([expect.stringContaining('two.json'), expect.stringContaining('bad.json'), expect.stringContaining('more.ndjson')])
    expect(JSON.parse(await readFile(json, 'utf8'))).toEqual(JSON.parse(JSON.stringify(scores)))
  })

  it('says that the patients folder cannot be read', async () => {
    const lines: string[] = []
    expect(await runScore(['a'], { corpus: [], patients: '/no/such/folder', period: '2026' }, (line) => lines.push(line))).toBe(1)
    expect(lines).toEqual([expect.stringContaining('--patients folder cannot be read')])
  })
})
