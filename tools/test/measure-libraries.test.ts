import { join } from 'node:path'
import { describe, expect, it } from 'vitest'
import { buildFhirPackage, buildPackageBundle, readCorpus, resolveDependencies } from '@openquality/core'
import { collectPackageResources } from '../../packages/cli/src/commands/fhir-package.js'

/**
 * A Measure whose `library` names a Library the package does not hold cannot be
 * run by a tool that resolves canonicals inside the package. Both outputs are
 * checked for every Measure in the corpus, so an import that brings a new
 * naming pattern fails here rather than in a consumer's tool.
 */
const MEASURES = join(import.meta.dirname, '../../measures')

type Resource = Record<string, any>

function expectLibrariesToResolve(resources: Resource[], where: string): number {
  const libraries = new Map(resources.filter((r) => r.resourceType === 'Library').map((r) => [r.url, r]))
  const measures = resources.filter((r) => r.resourceType === 'Measure')
  for (const measure of measures) {
    expect(measure.library, `${where}: ${measure.id} names no library`).toHaveLength(1)
    const [url, version] = measure.library[0].split('|')
    const library = libraries.get(url)
    expect(library, `${where}: ${measure.id} points at ${url}, which is not in the package`).toBeDefined()
    if (version) expect(library!.version, where).toBe(version)
    expect(library!.content[0].contentType, where).toBe('text/cql')
  }
  return measures.length
}

describe('every packaged Measure', () => {
  it('finds its library in its own package, with every resource beside it', async () => {
    const corpus = await readCorpus([join(MEASURES, 'cms-fhir-2026'), join(MEASURES, 'cms-fhir-2027-draft'), join(MEASURES, 'community')])
    let checked = 0
    for (const { dir, manifest } of corpus.values()) {
      const { cql, resources } = await collectPackageResources(dir)
      if (!resources.some((r) => r.resource.resourceType === 'Measure')) continue
      const { resolved, missing } = resolveDependencies(manifest, (id, version) => corpus.get(`${id}@${version}`))
      expect(missing, manifest.id).toEqual([])
      const dependencies = []
      for (const dep of resolved) {
        dependencies.push({ manifest: dep.manifest, files: (await collectPackageResources(dep.dir)).cql })
      }

      const bundle = buildPackageBundle(manifest, cql, resources, {}, dependencies) as { entry: { fullUrl: string; resource: Resource }[] }
      const inBundle = expectLibrariesToResolve(bundle.entry.map((e) => e.resource), `${manifest.id} bundle`)
      const files = buildFhirPackage(manifest, cql, resources, {}, dependencies)
        .filter((f) => f.path.endsWith('.json') && !/\/(package|\.index)\.json$/.test(f.path))
      const inPackage = expectLibrariesToResolve(files.filter((f) => /\/(Library|Measure)-/.test(f.path)).map((f) => JSON.parse(f.content)), `${manifest.id} npm package`)
      expect(inPackage, manifest.id).toBe(inBundle)
      expect(bundle.entry.map((e) => e.resource.id).filter((id) => !/^[A-Za-z0-9.-]{1,64}$/.test(id)), manifest.id).toEqual([])
      // A test case that shares its id with another has to be in both outputs too.
      const members = cql.length + dependencies.flatMap((d) => d.files).length + resources.length
      expect(new Set(files.map((f) => f.path)).size, `${manifest.id} npm package`).toBe(members)
      expect(new Set(bundle.entry.map((e) => e.fullUrl)).size, `${manifest.id} bundle`).toBe(members + 1)
      checked += inBundle
    }
    // Guards the guard: a loop that reads no Measure would pass in silence.
    expect(checked).toBeGreaterThan(0)
  }, 30_000) // It builds every measure's package, which took over 5 seconds on a GitHub runner.
})
