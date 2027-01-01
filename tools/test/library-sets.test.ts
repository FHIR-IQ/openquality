import { readFile } from 'node:fs/promises'
import { createHash } from 'node:crypto'
import { join } from 'node:path'
import { describe, expect, it } from 'vitest'
import {
  buildPackageBundle,
  readCorpus,
  resolveDependencies,
  type CqlFile,
  type CorpusPackage,
  type FhirResourceFile,
} from '@openquality/core'

/**
 * The guarantee that publishing shared libraries as their own packages lost
 * nothing. Before the change every measure carried copies of the libraries it
 * includes; the fixture records the Library resources each package's bundle
 * held then. Now that measures depend on library packages instead, a bundle
 * with its dependencies resolved must hold exactly the same Libraries: same
 * identity, same CQL bytes, same depends-on edges.
 *
 * If this fails, a dependency edge is wrong or missing. Do not regenerate the
 * fixture to make it pass.
 */
const ROOT = join(import.meta.dirname, '../..')
const BASELINE = join(import.meta.dirname, 'fixtures/library-sets-2026-10-12.json')

/**
 * Six measures whose own library changed after the fixture was recorded: the
 * importer renamed CPT codes to their system and number, and nothing else in
 * the file. Only the hash of that one library is replaced. Its identity and
 * edges, and every other library, are still held to the fixture.
 */
const RENAMED_CODES: Record<string, { name: string; cqlSha256: string }> = {
  'cms/appropriate-testing-for-pharyngitis': {
    name: 'CMS146FHIRAppropriateTestingforPharyngitis',
    cqlSha256: 'ada36ffdf9ba01f19d85a22fddab94f5792274a687a61cebc121f878bf97ee50',
  },
  'cms/childhood-immunization-status': {
    name: 'CMS117FHIRChildhoodImmunizationStatus',
    cqlSha256: '638eceab0883cdeac82aa737e7501a2b014c4cdba9012997bc4bc6b53483eacb',
  },
  'cms/closing-the-referral-loop-receipt-of-specialist-report': {
    name: 'CMS50FHIRCRLReceiptofSpecialistReport',
    cqlSha256: '62383f234cf9de3e72e644f1e75a1cbaff24ad57d737c877f2cc16665aba4cba',
  },
  'cms/diabetes-glycemic-status-assessment-greater-than-9': {
    name: 'CMS122FHIRDiabetesAssessGreaterThan9Percent',
    cqlSha256: '4bc8395ab74d98a123a4faf496b2636457348fb5a2e12a886a43bf37b87c24bb',
  },
  'cms/functional-status-assessment-for-total-hip-replacement': {
    name: 'CMS56FHIRFunctionalStatusAssessmentforTotalHipReplacement',
    cqlSha256: '1d6e5e4a207b10aa8829cfa867afc20fc39400df7565f15905c9cab6ac8f00fa',
  },
  'cms/oncology-medical-and-radiation-pain-intensity-quantified': {
    name: 'OncologyPainIntensityQuantifiedFHIR',
    cqlSha256: '7a1373ae5cf55ac6962d5532d611bbc9efedee116cb089de8c093b752c180b70',
  },
}

async function readPackage(pkg: CorpusPackage): Promise<{ cql: CqlFile[]; resources: FhirResourceFile[] }> {
  const cql: CqlFile[] = []
  const resources: FhirResourceFile[] = []
  for (const artifact of pkg.manifest.artifacts) {
    const text = await readFile(join(pkg.dir, artifact.path), 'utf8')
    if (artifact.path.endsWith('.cql')) cql.push({ path: artifact.path, source: text })
    else if (artifact.path.endsWith('.json')) {
      const resource = JSON.parse(text)
      if (typeof resource.resourceType === 'string') resources.push({ path: artifact.path, resource })
    }
  }
  return { cql, resources }
}

describe('shared library packages', () => {
  it('leave every measure bundle holding the same Libraries it held before', async () => {
    const baseline = JSON.parse(await readFile(BASELINE, 'utf8')) as Record<string, unknown[]>
    const corpus = await readCorpus([join(ROOT, 'measures/cms-fhir-2026'), join(ROOT, 'measures/community')])
    const byId = new Map([...corpus.values()].map((p) => [p.manifest.id, p]))

    for (const [id, expected] of Object.entries(baseline)) {
      const pkg = byId.get(id)
      expect(pkg, `${id} is missing from the corpus`).toBeDefined()
      const { resolved, missing } = resolveDependencies(pkg!.manifest, (depId, version) => corpus.get(`${depId}@${version}`))
      expect(missing, id).toEqual([])

      const own = await readPackage(pkg!)
      const dependencies = []
      for (const dep of resolved) dependencies.push({ manifest: dep.manifest, files: (await readPackage(dep)).cql })

      const bundle = buildPackageBundle(pkg!.manifest, own.cql, own.resources, { license: pkg!.manifest.license }, dependencies) as {
        entry: { resource: Record<string, any> }[]
      }
      const actual = bundle.entry
        .slice(1)
        .map((e) => e.resource)
        .filter((r) => r.resourceType === 'Library')
        .map((r) => ({
          id: r.id,
          url: r.url,
          version: r.version,
          name: r.name,
          cqlSha256: createHash('sha256').update(r.content[0].data).digest('hex'),
          dependsOn: (r.relatedArtifact ?? []).map((x: { resource: string }) => x.resource),
        }))
        .sort((a, b) => (a.id < b.id ? -1 : 1))

      const renamed = RENAMED_CODES[id]
      const wanted = (expected as { name: string }[]).map((library) =>
        library.name === renamed?.name ? { ...library, cqlSha256: renamed.cqlSha256 } : library,
      )
      expect(actual, id).toEqual(wanted)
    }
  })
})
