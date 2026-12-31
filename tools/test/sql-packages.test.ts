import { readdir } from 'node:fs/promises'
import { join } from 'node:path'
import { describe, expect, it } from 'vitest'
import { testSqlPackage } from '../../packages/runner/src/sql.js'

/** Only packages whose query uses no value set, because expansions are not in the repository. */
const ROOT = join(import.meta.dirname, '../../measures/community')

describe('SQL on FHIR in packages', () => {
  it('gives the expected counts for the endometrial ablation cases in every engine', async () => {
    const results = await testSqlPackage(join(ROOT, 'endometrial-ablation-workup'), [])
    const files = await readdir(join(ROOT, 'endometrial-ablation-workup/tests'))
    for (const { engine, blocked, matched } of results) expect({ engine, blocked, matched }).toEqual({ engine, blocked: undefined, matched: files.length })
    expect(results).toHaveLength(2)
  }, 30_000)
})
