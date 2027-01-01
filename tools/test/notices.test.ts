import { readFile, readdir } from 'node:fs/promises'
import { join } from 'node:path'
import { describe, expect, it } from 'vitest'
import { parseManifest } from '@openquality/core'
import { FsSource } from '../../packages/mcp/src/source.js'
import { getArtifact, getBundle, getMeasure } from '../../packages/mcp/src/tools.js'

/**
 * Every imported Measure resource carries its steward's `copyright` and
 * `disclaimer` text. Both are read, because seven measures state their terms of
 * use only in `disclaimer`. This holds every surface that publishes a measure
 * to those exact strings, over the real corpus.
 */
const ROOT = join(import.meta.dirname, '../..')
const source = new FsSource(ROOT)
const read = (path: string) => readFile(join(ROOT, path), 'utf8')

async function measures(collection: string) {
  const out = []
  for (const slug of (await readdir(join(ROOT, collection))).sort()) {
    const dir = `${collection}/${slug}`
    const files = await readdir(join(ROOT, dir, 'fhir')).catch(() => [] as string[])
    for (const file of files) {
      const resource = JSON.parse(await read(`${dir}/fhir/${file}`))
      out.push({ dir, path: `fhir/${file}`, copyright: resource.copyright as string, disclaimer: resource.disclaimer as string })
    }
  }
  return out
}

describe('steward notices', async () => {
  const all = await measures('measures/cms-fhir-2026')
  const drafts = await measures('measures/cms-fhir-2027-draft')
  const index = JSON.parse(await read('site/index.json'))

  it('exist on all 52 imported measures, in both fields', () => {
    expect(all).toHaveLength(52)
    expect(all.filter((m) => m.copyright && m.disclaimer)).toHaveLength(52)
  })

  it('exist on all five 2027 drafts, in both fields', () => {
    expect(drafts.filter((m) => m.copyright && m.disclaimer)).toHaveLength(5)
  })

  it('match the counts by wording that knowledge entry corpus-2026-010 states', () => {
    const count = (test: (m: (typeof all)[number]) => boolean) => all.filter(test).length
    expect(count((m) => m.copyright.includes('without modification, for noncommercial purposes'))).toBe(7)
    expect(count((m) => m.disclaimer.includes('without modification, for noncommercial purposes'))).toBe(7)
    expect(count((m) => m.copyright.includes('internal, noncommercial purposes'))).toBe(5)
    expect(count((m) => /non-?commercial/i.test(m.copyright + m.disclaimer))).toBe(19)
    expect(count((m) => m.copyright.includes('Measure specifications are in the Public Domain'))).toBe(7)
    expect(count((m) => m.copyright.includes('All uses of the CDT codes require a license from the ADA'))).toBe(2)
  })

  it.each([...all, ...drafts])('are carried verbatim on every surface for $dir', async ({ dir, path, copyright, disclaimer }) => {
    const parsed = parseManifest(await read(`${dir}/openquality.yaml`))
    if (!parsed.ok) throw new Error(parsed.findings[0]!.message)
    const { manifest } = parsed
    const notices = [
      { path, field: 'copyright', text: copyright },
      { path, field: 'disclaimer', text: disclaimer },
    ]
    expect(manifest.license).toBe('NOASSERTION')
    expect(manifest.rights?.upstreamLicense).toBe('CC0-1.0')
    expect(manifest.rights?.notices).toEqual(notices)

    const readme = await read(`${dir}/README.md`)
    const entry = index.packages.find((p: any) => p.path === dir)
    expect(entry.license).toBe('NOASSERTION')
    expect(entry.rights).toEqual(manifest.rights)

    const last = (r: any) => r.content.at(-1).text as string
    const surfaces = [
      readme,
      last(await getMeasure(source, { id: manifest.id })),
      last(await getBundle(source, { id: manifest.id })),
      ...(await Promise.all(entry.artifacts.map(async (a: string) => last(await getArtifact(source, { path: a }))))),
    ]
    for (const text of surfaces) {
      expect(text).toContain(copyright)
      expect(text).toContain(disclaimer)
      expect(text).toContain(manifest.rights!.statement)
      expect(text).not.toMatch(/license: CC0|under CC0-1\.0\.$/m)
    }
  })
})
