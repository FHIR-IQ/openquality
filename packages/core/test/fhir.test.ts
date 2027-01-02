import { describe, it, expect } from 'vitest'
import {
  CANONICAL_BASE,
  buildFhirPackage,
  buildLibrary,
  buildPackageBundle,
  buildPackageIndex,
  buildPackageJson,
  fhirPackageName,
  fhirVersionFor,
  packagedMeasure,
  packagedResource,
  type CqlFile,
} from '../src/fhir.js'
import { parseManifest, type Manifest } from '../src/manifest.js'

const MANIFEST = {
  id: 'cms/diabetes-glycemic-status',
  version: '0.5.0',
  license: 'CC0-1.0',
  dataModel: 'qi-core',
  measure: { title: 'Diabetes: Glycemic Status Assessment Greater Than 9%' },
  artifacts: [{ path: 'cql/Main.cql', type: 'cql' }],
} as Manifest

const MAIN: CqlFile = {
  path: 'cql/Main.cql',
  source: [
    `library CMS122FHIRDiabetesAssess version '0.5.000'`,
    ``,
    `using QICore version '6.0.0'`,
    ``,
    `include FHIRHelpers version '4.4.000' called FHIRHelpers`,
    `include QICoreCommon version '4.0.000' called QICoreCommon`,
    ``,
    `define "Initial Population": true`,
  ].join('\n'),
}

describe('buildLibrary', () => {
  it('carries the CQL as a base64 attachment that decodes to the original bytes', () => {
    const lib = buildLibrary(MAIN, MANIFEST)
    const content = (lib.content as Array<{ contentType: string; data: string }>)[0]
    expect(content.contentType).toBe('text/cql')
    expect(Buffer.from(content.data, 'base64').toString('utf8')).toBe(MAIN.source)
  })

  it('takes identity from the CQL header, not the file name', () => {
    const lib = buildLibrary({ ...MAIN, path: 'cql/whatever.cql' }, MANIFEST)
    expect(lib.name).toBe('CMS122FHIRDiabetesAssess')
    expect(lib.version).toBe('0.5.000')
    expect(lib.url).toBe(`${CANONICAL_BASE}/Library/CMS122FHIRDiabetesAssess`)
  })

  it('falls back to the file name when the header is unreadable', () => {
    const lib = buildLibrary({ path: 'cql/Broken.cql', source: 'not cql at all' }, MANIFEST)
    expect(lib.name).toBe('Broken')
    // The manifest version is the only version there is in that case.
    expect(lib.version).toBe('0.5.0')
  })

  it('gives no canonical of ours to a library included by package name', () => {
    const source = `library M version '1.0.0'\ninclude hl7.fhir.uv.cql.FHIRHelpers version '4.0.1'\ninclude Status version '1.0.0'`
    const related = buildLibrary({ path: 'cql/M.cql', source }, MANIFEST).relatedArtifact as Array<{ resource: string }>
    expect(related.map((r) => r.resource)).toEqual([`${CANONICAL_BASE}/Library/Status`])
  })

  it('states its includes as depends-on, sorted', () => {
    const related = buildLibrary(MAIN, MANIFEST).relatedArtifact as Array<{ type: string; resource: string }>
    expect(related).toHaveLength(2)
    expect(related.every((r) => r.type === 'depends-on')).toBe(true)
    expect(related.map((r) => r.resource)).toEqual([...related.map((r) => r.resource)].sort())
  })

  it('states an include that names no version by its library name alone', () => {
    const source = "library M version '1.0.0'\ninclude Status called S"
    expect(buildLibrary({ path: 'cql/M.cql', source }, MANIFEST).relatedArtifact).toEqual([
      { type: 'depends-on', display: 'Status', resource: `${CANONICAL_BASE}/Library/Status` },
    ])
  })

  it('omits relatedArtifact entirely when nothing is included', () => {
    const lib = buildLibrary({ path: 'cql/Leaf.cql', source: `library Leaf version '1.0.0'` }, MANIFEST)
    expect(lib.relatedArtifact).toBeUndefined()
  })

  it('is marked experimental, because a repackaged copy is not a publication', () => {
    expect(buildLibrary(MAIN, MANIFEST).experimental).toBe(true)
  })

  it('points its canonical at this project rather than at the steward', () => {
    // Minting a steward-looking canonical for someone else's artifact would be
    // a provenance claim this repository cannot make.
    expect(String(buildLibrary(MAIN, MANIFEST).url)).toContain('openquality.us')
  })

  it('replaces characters a FHIR id cannot hold', () => {
    const lib = buildLibrary({ path: 'x.cql', source: `library My_Lib version '1.0.0'` }, MANIFEST)
    expect(lib.id).toBe('My-Lib')
    expect(String(lib.id)).toMatch(/^[A-Za-z0-9.-]{1,64}$/)
  })
})

describe('fhirPackageName', () => {
  it('turns a package id into a dot separated FHIR package name', () => {
    expect(fhirPackageName('cms/breast-cancer-screening')).toBe('us.openquality.cms.breast-cancer-screening')
  })

  it('lowercases, because FHIR package names are lowercase', () => {
    expect(fhirPackageName('CMS/Foo')).toBe('us.openquality.cms.foo')
  })
})

describe('fhirVersionFor', () => {
  it('uses the version the CQL declares when it uses FHIR directly', () => {
    expect(fhirVersionFor([{ path: 'a.cql', source: `library A version '1.0.0'\nusing FHIR version '4.3.0'` }])).toBe(
      '4.3.0',
    )
  })

  it('answers 4.0.1 for QI-Core, which profiles R4', () => {
    expect(fhirVersionFor([MAIN])).toBe('4.0.1')
  })
})

describe('buildPackageJson', () => {
  it('declares only dependencies the CQL actually names', () => {
    const pkg = buildPackageJson(MANIFEST, [MAIN])
    expect(pkg.dependencies).toEqual({ 'hl7.fhir.r4.core': '4.0.1', 'hl7.fhir.us.qicore': '6.0.0' })
  })

  it('does not invent a QI-Core dependency for plain FHIR logic', () => {
    const plain: CqlFile = { path: 'a.cql', source: `library A version '1.0.0'\nusing FHIR version '4.0.1'` }
    expect(buildPackageJson(MANIFEST, [plain]).dependencies).toEqual({ 'hl7.fhir.r4.core': '4.0.1' })
  })

  it.each(["  using QICore version '6.0.0'", `using "QICore" version '6.0.0'`, "using hl7.fhir.us.qicore.QICore version '6.0.0'"])('declares QI-Core for %j', (using) => {
    expect(buildPackageJson(MANIFEST, [{ path: 'a.cql', source: `library A version '1.0.0'\n${using}` }]).dependencies).toMatchObject({ 'hl7.fhir.us.qicore': '6.0.0' })
  })

  it.each(["using acme.QICore version '1.0.0'", "using acme.FHIR version '9.0.0'"])("does not take another publisher's model for HL7's: %s", (using) => {
    const pkg = buildPackageJson(MANIFEST, [{ path: 'a.cql', source: `library A version '1.0.0'\n${using}` }])
    expect(pkg).toMatchObject({ fhirVersions: ['4.0.1'] })
    expect(pkg.dependencies).toEqual({ 'hl7.fhir.r4.core': '4.0.1' })
  })

  it.each(['USQualityCore', 'fhir.onc."us-quality-core".USQualityCore'])('declares US Quality Core when the CQL uses %s', (model) => {
    const usqc: CqlFile = { path: 'a.cql', source: `library A version '1.0.0'\nusing ${model} version '0.5.0'` }
    expect(fhirVersionFor([usqc])).toBe('4.0.1')
    expect(buildPackageJson(MANIFEST, [usqc]).dependencies).toEqual({
      'hl7.fhir.r4.core': '4.0.1',
      'fhir.onc.us-quality-core': '0.5.0',
    })
  })

  it('carries the licence through from the manifest', () => {
    expect(buildPackageJson(MANIFEST, [MAIN]).license).toBe('CC0-1.0')
    expect(buildPackageJson(MANIFEST, [MAIN], { license: 'MIT' }).license).toBe('MIT')
  })

  it('says in the description that this is not for production reporting', () => {
    expect(String(buildPackageJson(MANIFEST, [MAIN]).description)).toContain('Not for production reporting')
  })
})

describe('buildPackageIndex', () => {
  it('indexes every resource, sorted by filename', () => {
    const index = buildPackageIndex([
      { filename: 'Library-B.json', resource: { resourceType: 'Library', id: 'B', url: 'u', version: '1' } },
      { filename: 'Library-A.json', resource: { resourceType: 'Library', id: 'A', url: 'u', version: '1' } },
    ])
    expect(index['index-version']).toBe(2)
    expect((index.files as Array<{ filename: string }>).map((f) => f.filename)).toEqual([
      'Library-A.json',
      'Library-B.json',
    ])
  })

  it('takes each field from the resource, and leaves out one that is not text there', () => {
    const index = buildPackageIndex([
      { filename: 'Bundle-A.json', resource: { resourceType: 'Bundle', id: 'A', type: 'transaction', entry: [] } },
      { filename: 'CodeSystem-B.json', resource: { resourceType: 'CodeSystem', id: 'B', content: 'supplement', supplements: 's' } },
      { filename: 'Library-C.json', resource: { resourceType: 'Library', id: 'C', url: 'u', version: '1', type: { coding: [] }, content: [] } },
      { filename: 'StructureDefinition-D.json', resource: { resourceType: 'StructureDefinition', id: 'D', url: 'u', kind: 'resource', type: 'Patient' } },
    ])
    expect(index.files).toEqual([
      { filename: 'Bundle-A.json', resourceType: 'Bundle', id: 'A', type: 'transaction' },
      { filename: 'CodeSystem-B.json', resourceType: 'CodeSystem', id: 'B', content: 'supplement', supplements: 's' },
      { filename: 'Library-C.json', resourceType: 'Library', id: 'C', url: 'u', version: '1' },
      { filename: 'StructureDefinition-D.json', resourceType: 'StructureDefinition', id: 'D', url: 'u', kind: 'resource', type: 'Patient' },
    ])
  })
})

describe('buildFhirPackage', () => {
  const files = buildFhirPackage(MANIFEST, [MAIN])

  it('puts everything under package/, as the format requires', () => {
    expect(files.every((f) => f.path.startsWith('package/'))).toBe(true)
  })

  it('emits package.json, .index.json and one Library per CQL file', () => {
    expect(files.map((f) => f.path)).toEqual([
      'package/.index.json',
      'package/Library-CMS122FHIRDiabetesAssess.json',
      'package/package.json',
    ])
  })

  it('produces identical output on repeated calls', () => {
    expect(buildFhirPackage(MANIFEST, [MAIN])).toEqual(files)
  })

  it('does not depend on the order the CQL files arrive in', () => {
    const second: CqlFile = { path: 'cql/Zed.cql', source: `library Zed version '1.0.0'` }
    const forwards = buildFhirPackage(MANIFEST, [MAIN, second])
    const backwards = buildFhirPackage(MANIFEST, [second, MAIN])
    expect(backwards).toEqual(forwards)
  })
})

describe('packaging resources the package already holds', () => {
  const VIEW = {
    path: 'views/patient-hba1c.json',
    resource: { resourceType: 'ViewDefinition', name: 'patient_hba1c', status: 'draft', resource: 'Observation' },
  }

  it('gives a resource an id when it has none, derived from its name', () => {
    expect(packagedResource(VIEW).id).toBe('patient-hba1c')
  })

  it('takes an empty id as none', () => {
    expect(packagedResource({ ...VIEW, resource: { ...VIEW.resource, id: '' } }).id).toBe('patient-hba1c')
  })

  it.each([undefined, ''])('takes the id from the file name when the name is %j, with a hash when that is too long', (name) => {
    const resource = { resourceType: 'Bundle', name }
    expect(packagedResource({ path: 'tests/A.json', resource }).id).toBe('A')
    expect(packagedResource({ path: `tests/${'x'.repeat(65)}.json`, resource }).id).toMatch(/^x{55}-[0-9a-f]{8}$/)
  })

  it('leaves an existing id alone', () => {
    const withId = { ...VIEW, resource: { ...VIEW.resource, id: 'already-set' } }
    expect(packagedResource(withId).id).toBe('already-set')
  })

  it.each(['x'.repeat(65), 'under_score', 'a b'])('replaces an id that FHIR does not allow with the file name: %j', (id) => {
    const resource = { resourceType: 'Bundle', id, type: 'transaction' }
    expect(packagedResource({ path: 'tests/NUMERPass-A.json', resource })).toEqual({ ...resource, id: 'NUMERPass-A' })
  })

  it('keeps an id of 64 characters, the most that FHIR allows', () => {
    const resource = { resourceType: 'Bundle', id: 'x'.repeat(64) }
    expect(packagedResource({ path: 'tests/A.json', resource })).toBe(resource)
  })

  it('changes nothing else about the resource', () => {
    const packaged = packagedResource(VIEW)
    const { id, ...rest } = packaged
    expect(rest).toEqual(VIEW.resource)
  })

  it('packages a resource-only package, so SQL-on-FHIR needs no CQL', () => {
    const files = buildFhirPackage(MANIFEST, [], [VIEW])
    expect(files.map((f) => f.path)).toEqual([
      'package/.index.json',
      'package/ViewDefinition-patient-hba1c.json',
      'package/package.json',
    ])
    expect(JSON.parse(files[0]!.content).files).toEqual([
      { filename: 'ViewDefinition-patient-hba1c.json', resourceType: 'ViewDefinition', id: 'patient-hba1c' },
    ])
  })
})

describe('resources that share an id', () => {
  const testCase = (path: string, patient: string, id = 'shared') => ({
    path,
    resource: { resourceType: 'Bundle', id, type: 'transaction', entry: [{ resource: { resourceType: 'Patient', id: patient } }] },
  })
  const bundles = (resources: ReturnType<typeof testCase>[]) =>
    buildFhirPackage(MANIFEST, [], resources)
      .filter((f) => f.path.startsWith('package/Bundle-'))
      .map((f) => ({ path: f.path, resource: JSON.parse(f.content) }))

  it('keeps each one, with an id from its file name, and changes nothing else', () => {
    const resources = [testCase('tests/NUMERPass-A.json', 'a'), testCase('tests/NUMERPass-B.json', 'b'), testCase('tests/C.json', 'c', 'own')]
    const before = structuredClone(resources)
    expect(bundles(resources)).toEqual([
      { path: 'package/Bundle-NUMERPass-A.json', resource: { ...resources[0]!.resource, id: 'NUMERPass-A' } },
      { path: 'package/Bundle-NUMERPass-B.json', resource: { ...resources[1]!.resource, id: 'NUMERPass-B' } },
      { path: 'package/Bundle-own.json', resource: resources[2]!.resource },
    ])
    expect(resources).toEqual(before)
  })

  it('gives the CRMI Bundle a fullUrl for each', () => {
    const bundle = buildPackageBundle(MANIFEST, [], [testCase('tests/A.json', 'a'), testCase('tests/B.json', 'b')]) as any
    expect(bundle.entry.map((e: any) => e.fullUrl.replace(CANONICAL_BASE, ''))).toEqual(['/Library/cms-diabetes-glycemic-status', '/Bundle/A', '/Bundle/B'])
    expect(bundle.entry[0].resource.relatedArtifact.map((r: any) => r.resource)).toEqual(bundle.entry.slice(1).map((e: any) => e.fullUrl))
  })

  it('tells long file names apart within the 64 characters an id can have', () => {
    const start = 'x'.repeat(64)
    const ids = bundles([testCase(`tests/${start}-one.json`, 'a'), testCase(`tests/${start}-two.json`, 'b')]).map((b) => b.resource.id)
    expect(new Set(ids).size).toBe(2)
    for (const id of ids) expect(id).toMatch(/^[A-Za-z0-9.-]{64}$/)
  })

  it('refuses two that still have one id, rather than lose one', () => {
    const resources = [testCase('tests/A.json', 'a'), testCase('more/A.json', 'b')]
    expect(() => buildFhirPackage(MANIFEST, [], resources)).toThrow(/Bundle-A\.json/)
    expect(() => buildPackageBundle(MANIFEST, [], resources)).toThrow(/Bundle-A\.json/)
  })

  it('refuses a library with the id of the Library that lists the contents', () => {
    const library = { path: 'cql/X.cql', source: "library cms_diabetes_glycemic_status version '1.0.0'" }
    expect(() => buildPackageBundle(MANIFEST, [library])).toThrow(/Library-cms-diabetes-glycemic-status\.json/)
    expect(buildFhirPackage(MANIFEST, [library])).toHaveLength(3)
  })
})

describe('packagedMeasure', () => {
  const STEWARD = 'https://madie.cms.gov'
  const LIBRARIES = [buildLibrary(MAIN, MANIFEST)]
  const OURS = `${CANONICAL_BASE}/Library/CMS122FHIRDiabetesAssess`
  const MEASURE = {
    resourceType: 'Measure',
    id: 'CMS122',
    url: `${STEWARD}/Measure/CMS122`,
    version: '0.5.000',
    relatedArtifact: [{ type: 'citation', citation: 'A reference' }],
    library: [`${STEWARD}/Library/CMS122FHIRDiabetesAssess`],
  }

  it('points the measure at the Library in the package', () => {
    expect(packagedMeasure(MEASURE, LIBRARIES).library).toEqual([OURS])
  })

  it('gives the copy its own canonical and records the original as derived-from', () => {
    const copy = packagedMeasure({ ...MEASURE, version: '0.5.000-demo' }, LIBRARIES, '0.5.000')
    expect(copy.url).toBe(`${CANONICAL_BASE}/Measure/CMS122`)
    const related = copy.relatedArtifact as Record<string, unknown>[]
    expect(related).toHaveLength(2)
    expect(related[0]).toEqual(MEASURE.relatedArtifact[0])
    expect(related[1]).toMatchObject({ type: 'derived-from', resource: `${STEWARD}/Measure/CMS122|0.5.000` })
  })

  it('takes the version of the original from the manifest, in the Bundle and the FHIR package', () => {
    const parsed = parseManifest("id: cms/a\nversion: 0.5.0-demo\nlicense: CC0-1.0\nartifacts: []\nprovenance:\n  version: '0.5.000'\n")
    if (!parsed.ok) throw new Error(JSON.stringify(parsed.findings))
    const files = [{ path: 'fhir/Measure.json', resource: { ...MEASURE, version: '0.5.000-demo' } }]
    const original = `"resource":"${STEWARD}/Measure/CMS122|0.5.000"`
    expect(JSON.stringify(buildPackageBundle(parsed.manifest, [MAIN], files))).toContain(original)
    const packaged = buildFhirPackage(parsed.manifest, [MAIN], files).find((f) => f.path.includes('/Measure-'))!
    expect(JSON.stringify(JSON.parse(packaged.content))).toContain(original)
  })

  it('names no version of the original when the manifest records none', () => {
    const related = packagedMeasure(MEASURE, LIBRARIES).relatedArtifact as Record<string, unknown>[]
    expect(related[1]!.resource).toBe(`${STEWARD}/Measure/CMS122`)
  })

  it('changes nothing else, and leaves its input alone', () => {
    const before = structuredClone(MEASURE)
    const { url, library, relatedArtifact, ...rest } = packagedMeasure(MEASURE, LIBRARIES)
    expect(rest).toEqual({ resourceType: 'Measure', id: 'CMS122', version: '0.5.000' })
    expect(MEASURE).toEqual(before)
  })

  it('keeps a pinned version, and does not move a reference to a different one', () => {
    const pinned = (v: string) => ({ ...MEASURE, library: [`${MEASURE.library[0]}|${v}`] })
    expect(packagedMeasure(pinned('0.5.000'), LIBRARIES).library).toEqual([`${OURS}|0.5.000`])
    const other = pinned('0.4.000')
    expect(packagedMeasure(other, LIBRARIES)).toBe(other)
  })

  it('returns a measure as it is when there is nothing to move', () => {
    const missing = { ...MEASURE, library: [`${STEWARD}/Library/SomethingElse`] }
    const resolved = { ...MEASURE, library: [OURS] }
    const { library, ...without } = MEASURE
    for (const m of [missing, resolved, without]) expect(packagedMeasure(m, LIBRARIES)).toBe(m)
  })
})

/**
 * The CRMI artifact Bundle, asked for by Bryn Rhodes on Zulip: the shape
 * `$package` returns, emitted as a file because this repository has no server
 * to run the operation on.
 */
describe('buildPackageBundle', () => {
  const bundle = () => buildPackageBundle(MANIFEST, [MAIN])
  const entries = (b: Record<string, unknown>) =>
    b.entry as { fullUrl: string; resource: Record<string, unknown> }[]

  it('is a collection Bundle', () => {
    const b = bundle()
    expect(b.resourceType).toBe('Bundle')
    expect(b.type).toBe('collection')
  })

  it('leads with an asset-collection Library describing the rest', () => {
    const [first, ...rest] = entries(bundle())
    expect(first.resource.resourceType).toBe('Library')
    const type = first.resource.type as { coding: { code: string }[] }
    expect(type.coding[0].code).toBe('asset-collection')
    const related = first.resource.relatedArtifact as { type: string; resource: string }[]
    expect(related).toHaveLength(rest.length)
    expect(related.every((r) => r.type === 'composed-of')).toBe(true)
  })

  it('every composed-of reference resolves to an entry in the same bundle', () => {
    // A manifest that points at artifacts the bundle does not carry is worse
    // than no manifest: it reads as complete while being unresolvable.
    const b = bundle()
    const urls = new Set(entries(b).map((e) => e.fullUrl))
    const related = entries(b)[0].resource.relatedArtifact as { resource: string }[]
    expect(related.every((r) => urls.has(r.resource))).toBe(true)
  })

  it('gives every entry a fullUrl under the project canonical base', () => {
    expect(entries(bundle()).every((e) => e.fullUrl.startsWith(CANONICAL_BASE))).toBe(true)
  })

  it('carries FHIR resources the package already holds, not only the CQL', () => {
    const measure = { resourceType: 'Measure', id: 'CMS122', status: 'active' }
    const b = buildPackageBundle(MANIFEST, [MAIN], [{ path: 'fhir/Measure-CMS122.json', resource: measure }])
    const types = entries(b).slice(1).map((e) => e.resource.resourceType)
    expect(types).toContain('Measure')
    expect(types).toContain('Library')
  })

  it('holds exactly the resources the npm package holds', () => {
    // Two containers, one list. If these ever diverge, a consumer choosing a
    // format is choosing different content, which is the thing to prevent.
    const measure = { resourceType: 'Measure', id: 'CMS122', status: 'active' }
    const resources = [{ path: 'fhir/Measure-CMS122.json', resource: measure }]
    const inBundle = entries(buildPackageBundle(MANIFEST, [MAIN], resources))
      .slice(1)
      .map((e) => `${String(e.resource.resourceType)}-${String(e.resource.id)}.json`)
      .sort()
    const inPackage = buildFhirPackage(MANIFEST, [MAIN], resources)
      .map((f) => f.path.replace('package/', ''))
      .filter((n) => n !== 'package.json' && n !== '.index.json')
      .sort()
    expect(inBundle).toEqual(inPackage)
  })

  it('is byte-identical across runs', () => {
    expect(JSON.stringify(bundle())).toBe(JSON.stringify(bundle()))
  })
})

describe('packages with dependencies', () => {
  const LIB_MANIFEST = {
    id: 'cms/lib-fhirhelpers',
    version: '4.4.0',
    license: 'CC0-1.0',
    dataModel: 'fhir-r4',
    library: { name: 'FHIRHelpers', version: '4.4.000' },
    artifacts: [{ path: 'cql/FHIRHelpers.cql', type: 'cql' }],
  } as Manifest
  const LIB: CqlFile = { path: 'cql/FHIRHelpers.cql', source: `library FHIRHelpers version '4.4.000'\n\nusing FHIR version '4.0.1'\n` }
  const deps = [{ manifest: LIB_MANIFEST, files: [LIB] }]

  it('includes each dependency Library in the bundle, built against its own package', () => {
    const bundle = buildPackageBundle(MANIFEST, [MAIN], [], {}, deps) as any
    const helpers = bundle.entry.map((e: any) => e.resource).find((r: any) => r.id === 'FHIRHelpers')
    expect(helpers.version).toBe('4.4.000')
    expect(helpers.description).toMatch(/cms\/lib-fhirhelpers/)
  })

  it('lists own artifacts as composed-of and dependencies as depends-on', () => {
    const bundle = buildPackageBundle(MANIFEST, [MAIN], [], {}, deps) as any
    const related = bundle.entry[0].resource.relatedArtifact
    expect(related).toContainEqual({ type: 'composed-of', resource: `${CANONICAL_BASE}/Library/CMS122FHIRDiabetesAssess` })
    expect(related).toContainEqual({ type: 'depends-on', resource: `${CANONICAL_BASE}/Library/FHIRHelpers` })
  })

  it('keeps the npm package and the bundle holding the same resources', () => {
    const bundle = buildPackageBundle(MANIFEST, [MAIN], [], {}, deps) as any
    const inBundle = bundle.entry.slice(1).map((e: any) => `${e.resource.resourceType}/${e.resource.id}`).sort()
    const inPackage = buildFhirPackage(MANIFEST, [MAIN], [], {}, deps)
      .filter((f) => !f.path.endsWith('package.json') && !f.path.endsWith('.index.json'))
      .map((f) => { const r = JSON.parse(f.content); return `${r.resourceType}/${r.id}` })
      .sort()
    expect(inPackage).toEqual(inBundle)
  })
})
