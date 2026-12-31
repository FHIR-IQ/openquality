import { describe, expect, it } from 'vitest'
import { emptyDeck, emptyPreparation, type PackageResult, type PopulationScore } from '@openquality/runner'
import { describeScore } from '../src/commands/score.js'
import { summarise } from '../src/commands/test.js'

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
})

describe('a score', () => {
  it('says which library versions were changed, and why there is no rate', () => {
    const score: PopulationScore = {
      ...emptyPreparation(), id: 'a', title: 'A', directionCorrected: false, sexNotStated: 0, skipped: [], patients: 1, failed: [],
      rebound: [{ library: 'A', include: 'Shared', declared: '1.0.0', used: '2.0.0' }],
      groups: [{ counts: { denominator: 1 }, gaps: [], notCalculated: 'ratio scoring' }],
    }
    const lines: string[] = []
    describeScore(score, (line) => lines.push(line))
    expect(lines.join('\n')).toContain('Shared 1.0.0 as 2.0.0')
    expect(lines.join('\n')).toContain('rate not calculated (ratio scoring); denominator 1')
  })
})
