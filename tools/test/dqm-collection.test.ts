import { basename, join } from 'node:path'
import { describe, expect, it } from 'vitest'
import { findPackages, readCorpus, resolveDependencies, validatePackage } from '@openquality/core'

/**
 * The CI job that validates the corpus names two collections, so this holds
 * the third to the same floor.
 */
const ROOT = join(import.meta.dirname, '../../measures/cms-dqm-2026')

const dirs = await findPackages(ROOT)

describe('measures/cms-dqm-2026', () => {
  it('holds 39 packages', () => {
    expect(dirs).toHaveLength(39)
  })

  it.each(dirs.map((d) => [basename(d), d]))('%s reaches Level 1', async (_, dir) => {
    const { level, blockers } = await validatePackage(dir)
    expect(blockers).toEqual(expect.not.arrayContaining([expect.stringContaining('reported an error')]))
    expect(level).toBeGreaterThanOrEqual(1)
  })

  it('resolves every dependency inside the collection', async () => {
    const corpus = await readCorpus([ROOT])
    for (const { manifest } of corpus.values()) {
      const { missing } = resolveDependencies(manifest, (id, version) => corpus.get(`${id}@${version}`))
      expect(missing, manifest.id).toEqual([])
    }
  })
})
