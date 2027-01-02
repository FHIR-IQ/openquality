/**
 * Builds a FHIR NPM package from an Open Quality package.
 *
 * The point is to meet the ecosystem's format rather than ask it to take ours.
 * CQL Studio loads FHIR npm `.tgz` files, the FHIR package registry serves
 * them, and IG Publisher emits them, so a measure expressed that way is
 * consumable by tools nobody had to modify.
 *
 * Pure functions over strings and objects. Writing the tarball needs a
 * filesystem and belongs in the CLI, the same split as manifest.ts and pack.ts.
 */
import { createHash } from 'node:crypto'
import type { Manifest } from './manifest.js'
import { parseHeader, parseIncludes } from './cql.js'
import { NOASSERTION, renderNotices, renderRights } from './rights.js'

/**
 * Canonical base for resources this repository packages.
 *
 * Deliberately under a domain this project controls. The CQL it wraps was
 * published elsewhere, and minting a canonical that looked authoritative for
 * someone else's artifact would be a provenance claim we cannot make. A reader
 * resolving one of these URLs should land on the repackager, not be misled into
 * thinking they found the steward.
 */
export const CANONICAL_BASE = 'https://openquality.us/fhir'

/** FHIR ids allow letters, digits, hyphen and dot, up to 64 characters. */
function fhirId(name: string): string {
  return name.replace(/[^A-Za-z0-9.-]/g, '-').slice(0, 64)
}

/**
 * An id from a file's name. A name too long for one is cut and ends in a hash of
 * the whole name, because long names here often differ only at the end.
 */
function fileId(path: string): string {
  const name = path.replace(/^.*\//, '').replace(/\.json$/, '')
  if (name.length <= 64) return fhirId(name)
  return `${fhirId(name).slice(0, 55)}-${createHash('sha256').update(name).digest('hex').slice(0, 8)}`
}

export interface CqlFile {
  /** Package-relative path, for example `cql/FHIRHelpers.cql`. */
  path: string
  source: string
}

export interface FhirPackageOptions {
  /** Overrides the licence written into package.json. Defaults to the manifest's. */
  license?: string
  /** Who the content is attributed to. */
  author?: string
}

/**
 * A `Library` carrying the CQL as an attachment, which is how the FHIR
 * ecosystem ships CQL.
 *
 * `experimental` is true on purpose. These are repackaged copies published for
 * reading and teaching, and the upstream describes its own content as draft.
 * Saying otherwise would overstate what the package is for.
 */
export function buildLibrary(file: CqlFile, manifest: Manifest, opts: FhirPackageOptions = {}): Record<string, unknown> {
  const header = parseHeader(file.source)
  const name = header?.name ?? file.path.replace(/^.*\//, '').replace(/\.cql$/, '')
  const id = fhirId(name)

  const dependsOn = parseIncludes(file.source)
    // A library named with its package is not ours, so this canonical would be wrong for it.
    .filter((inc) => !inc.package)
    .map((inc) => ({
      type: 'depends-on',
      display: inc.version ? `${inc.library} version ${inc.version}` : inc.library,
      resource: `${CANONICAL_BASE}/Library/${fhirId(inc.library)}`,
    }))
    // Sorted so the resource is byte-identical across runs regardless of the
    // order the includes happen to appear in.
    .sort((a, b) => byCodeUnit(a.resource, b.resource))

  const library: Record<string, unknown> = {
    resourceType: 'Library',
    id,
    url: `${CANONICAL_BASE}/Library/${id}`,
    version: header?.version ?? manifest.version,
    name,
    status: 'active',
    experimental: true,
    type: {
      coding: [
        { system: 'http://terminology.hl7.org/CodeSystem/library-type', code: 'logic-library' },
      ],
    },
    publisher: opts.author ?? 'Open Quality',
    description:
      `CQL library ${name}, repackaged from the Open Quality package ${manifest.id} ` +
      `version ${manifest.version}. Not an authoritative publication of this logic.`,
  }

  // The CQL implements the resource that carries the notice, so the notice goes
  // with it, introduced by the file it came from.
  const notices = renderNotices(manifest)
  if (notices) library.copyright = notices
  if (dependsOn.length > 0) library.relatedArtifact = dependsOn
  library.content = [{ contentType: 'text/cql', data: Buffer.from(file.source, 'utf8').toString('base64') }]
  return library
}

/**
 * FHIR package ids are dot separated and lowercase. `cms/breast-cancer` becomes
 * `us.openquality.cms.breast-cancer`, which keeps the publisher, the collection
 * and the measure all readable in the name a tool displays.
 */
export function fhirPackageName(manifestId: string): string {
  return `us.openquality.${manifestId.toLowerCase().replace(/[^a-z0-9./-]/g, '-').split('/').join('.')}`
}

/**
 * The FHIR version the logic targets, taken from the CQL rather than guessed.
 *
 * A `using FHIR version 'x'` states it outright. QI-Core does not, but every
 * published QI-Core release profiles R4, so 4.0.1 is the answer for it. An
 * unrecognised model gets 4.0.1 too, and the caller can override.
 */
export function fhirVersionFor(files: CqlFile[]): string {
  for (const file of files) {
    const header = parseHeader(file.source)
    if (header?.model === 'FHIR' && header.modelVersion) return header.modelVersion
  }
  return '4.0.1'
}

/**
 * The FHIR package that defines each CQL data model a measure may declare.
 * US Quality Core's id is taken from the cms-qmd IG's own package.json, which
 * lists `fhir.onc.us-quality-core#0.5.0`. A model with any other namespace is not
 * one of these, whatever its name.
 */
const MODEL_PACKAGES: Record<string, string> = {
  QICore: 'hl7.fhir.us.qicore',
  'hl7.fhir.us.qicore.QICore': 'hl7.fhir.us.qicore',
  USQualityCore: 'fhir.onc.us-quality-core',
  'fhir.onc.us-quality-core.USQualityCore': 'fhir.onc.us-quality-core',
}

export function buildPackageJson(
  manifest: Manifest,
  files: CqlFile[],
  opts: FhirPackageOptions = {},
): Record<string, unknown> {
  const fhirVersion = fhirVersionFor(files)
  const license = opts.license ?? manifest.license

  // Only what the CQL actually declares. A dependency we inferred would be a
  // claim the package cannot support, and a wrong one breaks a consumer's
  // install rather than merely misinforming them.
  const dependencies: Record<string, string> = { 'hl7.fhir.r4.core': fhirVersion }
  for (const file of files) {
    const header = parseHeader(file.source)
    const pkg = header?.model ? MODEL_PACKAGES[header.model] : undefined
    if (pkg && header?.modelVersion) dependencies[pkg] = header.modelVersion
  }

  return {
    name: fhirPackageName(manifest.id),
    version: manifest.version,
    title: manifest.measure?.title ?? manifest.id,
    description:
      `${manifest.measure?.title ?? manifest.id}. Repackaged by Open Quality from ` +
      `openquality.us for reading, teaching and testing. Not for production reporting.`,
    fhirVersions: [fhirVersion],
    type: 'Conformance',
    canonical: CANONICAL_BASE,
    url: 'https://openquality.us/library',
    homepage: 'https://openquality.us',
    author: opts.author ?? 'Open Quality',
    // npm's own form for terms that are not one SPDX licence.
    license: license === NOASSERTION && renderRights(manifest) ? 'SEE LICENSE IN NOTICE.txt' : license,
    keywords: ['cql', 'quality-measure', 'ecqm', manifest.dataModel ?? 'fhir'].filter(Boolean),
    dependencies: Object.fromEntries(Object.entries(dependencies).sort(([a], [b]) => byCodeUnit(a, b))),
  }
}

/** A FHIR resource the package already holds as JSON, such as a ViewDefinition. */
export interface FhirResourceFile {
  /** Package-relative path, for example `views/patient-hba1c.json`. */
  path: string
  resource: Record<string, unknown>
}

/**
 * A packaged copy of a resource the package already carries.
 *
 * An `id` is added when the resource has none, because a package index is keyed
 * by one and a resource without an id cannot be referenced. It is derived from
 * the resource's own name, or failing that its filename, so the same input
 * always yields the same id. An id that FHIR does not allow is replaced by one
 * from the filename, because a server may refuse it. Nothing else about the
 * resource is touched: this is packaging, not authorship, and rewriting
 * someone's resource would make the copy differ from the thing it claims to be.
 */
export function packagedResource(file: FhirResourceFile): Record<string, unknown> {
  const { id, name } = file.resource
  if (typeof id === 'string' && /^[A-Za-z0-9.-]{1,64}$/.test(id)) return file.resource
  return { ...file.resource, id: id || name == null ? fileId(file.path) : fhirId(String(name)) }
}

/**
 * A packaged copy of a Measure, pointed at the Library that ships beside it.
 *
 * The upstream Measure names its logic by the steward's canonical, while the
 * Library in the package has one of ours, so a tool that resolves
 * `Measure.library` inside the package finds nothing. The reference is moved to
 * our Library, matched by name and, where the reference pins one, by version.
 *
 * That makes the copy differ from the original, so it stops using the original's
 * canonical and records it as `derived-from`, at the version the manifest's
 * provenance records. The Measure's own version is not used for that, because
 * someone who changes a copy gives it a new one. A Measure whose Library is not in
 * the package, or already resolves, is returned as it is.
 */
export function packagedMeasure(
  measure: Record<string, unknown>,
  libraries: Record<string, unknown>[],
  upstreamVersion?: string,
): Record<string, unknown> {
  if (!Array.isArray(measure.library)) return measure
  const shipped = new Set(libraries.map((l) => l.url))

  const library = measure.library.map((reference: unknown) => {
    if (typeof reference !== 'string') return reference
    const [url, version] = reference.split('|')
    if (shipped.has(url)) return reference
    const name = url.split('/').pop()
    const match = libraries.find((l) => l.name === name && (version === undefined || l.version === version))
    if (!match) return reference
    return version === undefined ? match.url : `${String(match.url)}|${version}`
  })
  if (library.every((reference, i) => reference === (measure.library as unknown[])[i])) return measure

  const copy: Record<string, unknown> = {
    ...measure,
    url: `${CANONICAL_BASE}/Measure/${String(measure.id)}`,
    library,
  }
  if (typeof measure.url === 'string') {
    const related = Array.isArray(measure.relatedArtifact) ? measure.relatedArtifact : []
    copy.relatedArtifact = [
      ...related,
      {
        type: 'derived-from',
        display: 'The original Measure. This copy differs in its url, its library reference and this entry.',
        resource: upstreamVersion ? `${measure.url}|${upstreamVersion}` : measure.url,
      },
    ]
  }
  return copy
}

export interface IndexedFile {
  filename: string
  resource: Record<string, unknown>
}

/** The `.index.json` a FHIR package carries so a consumer need not open every file. */
export function buildPackageIndex(files: IndexedFile[]): Record<string, unknown> {
  return {
    'index-version': 2,
    files: files
      .map(({ filename, resource }) => ({
        filename,
        resourceType: String(resource.resourceType ?? ''),
        id: String(resource.id ?? ''),
        url: String(resource.url ?? ''),
        version: String(resource.version ?? ''),
        // `kind` describes a Library's flavour and means nothing for anything
        // else, so it is only emitted where it applies.
        ...(resource.resourceType === 'Library' ? { kind: 'logic-library' } : {}),
        type: String(resource.resourceType ?? ''),
      }))
      .sort((a, b) => byCodeUnit(a.filename, b.filename)),
  }
}

/**
 * Orders by code unit, not by locale.
 *
 * `localeCompare` uses the runtime's default locale, which differs between
 * machines and CI images. These names decide the order of entries in a tarball,
 * so a locale-sensitive comparison would give the same content different
 * digests on different machines, which is the one thing the digest exists to
 * rule out.
 */
export function byCodeUnit(a: string, b: string): number {
  return a < b ? -1 : a > b ? 1 : 0
}

export interface FhirPackageFile {
  /** Path inside the tarball, already prefixed with `package/`. */
  path: string
  content: string
}

/**
 * Every file the FHIR package contains, ready to be written.
 *
 * Sorted, and with no timestamp anywhere, so the same input always produces the
 * same bytes. That is the same requirement the tarball in pack.ts has, for the
 * same reason: a digest that changes between runs cannot address content.
 */
/**
 * Every resource a package contributes, in a stable order. Shared by the npm
 * package and the CRMI bundle so the two forms can never disagree about what
 * the package contains: they are two containers for one list.
 */
/**
 * Another package this one depends on, already resolved, with its CQL read.
 * Shared libraries arrive this way: published once as their own package, and
 * pulled into every output of a package that uses them, as CRMI `$package` does.
 */
export interface PackageDependency {
  manifest: Manifest
  files: CqlFile[]
}

interface Member extends IndexedFile {
  /** True for the package's own artifacts, false for one pulled in as a dependency. */
  own: boolean
}

function memberFilename(resource: Record<string, unknown>): string {
  return `${String(resource.resourceType)}-${String(resource.id)}.json`
}

/** The names that more than one of these resources has. */
function repeatedNames(resources: Record<string, unknown>[]): Set<string> {
  const names = resources.map(memberFilename)
  return new Set(names.filter((name, i) => names.indexOf(name) !== i))
}

/** Stops when a container would hold two resources under one name, because a reader keeps only one of them. */
function refuseRepeated(manifest: Manifest, resources: Record<string, unknown>[]): void {
  const [repeated] = repeatedNames(resources)
  if (repeated) throw new Error(`two resources in ${manifest.id} would both be ${repeated}`)
}

function packageMembers(
  manifest: Manifest,
  files: CqlFile[],
  resources: FhirResourceFile[],
  opts: FhirPackageOptions,
  dependencies: PackageDependency[] = [],
): Member[] {
  const fromCql: Member[] = files.map((file) => {
    const resource = buildLibrary(file, manifest, opts)
    return { filename: memberFilename(resource), resource, own: true }
  })

  // Each dependency's Library is built against its own manifest, so it says
  // which package it came from rather than claiming to be part of this one.
  const fromDependencies: Member[] = dependencies.flatMap((dep) =>
    dep.files.map((file) => {
      const resource = buildLibrary(file, dep.manifest, opts)
      return { filename: memberFilename(resource), resource, own: false }
    }),
  )

  // Resources the package already holds go in as they are. A ViewDefinition is
  // a FHIR resource, so a SQL-on-FHIR package needs no conversion to become a
  // FHIR package: it only needed someone to put it in the format. The exceptions
  // are a Measure, whose library reference has to resolve in here, and a resource
  // that shares its id with another or has one that FHIR does not allow.
  const libraries = [...fromCql, ...fromDependencies].map((m) => m.resource)
  const withIds = resources.map((file) => ({ path: file.path, resource: packagedResource(file) }))
  const shared = repeatedNames([...libraries, ...withIds.map((w) => w.resource)])
  const fromJson: Member[] = withIds.map(({ path, resource: own }) => {
    // Upstream gives some test cases the id of another. Here an id names one
    // resource, so each of those gets one from its file name instead.
    const packaged = shared.has(memberFilename(own)) ? { ...own, id: fileId(path) } : own
    const resource = packaged.resourceType === 'Measure' ? packagedMeasure(packaged, libraries, manifest.provenance?.version) : packaged
    return { filename: memberFilename(resource), resource, own: true }
  })

  return [...fromCql, ...fromDependencies, ...fromJson].sort((a, b) => byCodeUnit(a.filename, b.filename))
}

/**
 * The package as a CRMI artifact Bundle, the shape CRMI's `$package` operation
 * returns: a collection whose first entry is an `asset-collection` Library
 * describing the contents, followed by the artifacts themselves.
 *
 * Open Quality has no server, so it cannot offer `$package` as an operation.
 * That was taken for a while to mean it could not produce the output either,
 * which was wrong: the Bundle is a file. Emitting it statically gives CRMI-aware
 * tooling the artifact it already knows how to consume, with nothing to stand up.
 *
 * The npm tarball remains, because it is what a package registry and the tools
 * built on one consume. They are two containers for the same resources, built
 * from one list, rather than two formats that might drift.
 */
export function buildPackageBundle(
  manifest: Manifest,
  files: CqlFile[],
  resources: FhirResourceFile[] = [],
  opts: FhirPackageOptions = {},
  dependencies: PackageDependency[] = [],
): Record<string, unknown> {
  const members = packageMembers(manifest, files, resources, opts, dependencies)
  const id = fhirId(manifest.id.split('/').join('-'))

  const collection: Record<string, unknown> = {
    resourceType: 'Library',
    id,
    url: `${CANONICAL_BASE}/Library/${id}`,
    version: manifest.version,
    name: id,
    title: manifest.measure?.title ?? manifest.id,
    status: 'active',
    experimental: true,
    type: {
      coding: [
        { system: 'http://terminology.hl7.org/CodeSystem/library-type', code: 'asset-collection' },
      ],
    },
    publisher: opts.author ?? 'Open Quality',
    description:
      `Contents of the Open Quality package ${manifest.id} version ${manifest.version}. ` +
      `Not an authoritative publication of this logic.`,
    relatedArtifact: members.map((m) => ({
      type: m.own ? 'composed-of' : 'depends-on',
      resource: `${CANONICAL_BASE}/${String(m.resource.resourceType)}/${String(m.resource.id)}`,
    })),
  }

  const notices = renderNotices(manifest)
  if (notices) collection.copyright = notices

  const contents = [collection, ...members.map((m) => m.resource)]
  refuseRepeated(manifest, contents)
  return {
    resourceType: 'Bundle',
    id,
    type: 'collection',
    entry: contents.map((resource) => ({
      fullUrl: `${CANONICAL_BASE}/${String(resource.resourceType)}/${String(resource.id)}`,
      resource,
    })),
  }
}

export function buildFhirPackage(
  manifest: Manifest,
  files: CqlFile[],
  resources: FhirResourceFile[] = [],
  opts: FhirPackageOptions = {},
  dependencies: PackageDependency[] = [],
): FhirPackageFile[] {
  const indexed = packageMembers(manifest, files, resources, opts, dependencies)
  refuseRepeated(manifest, indexed.map((m) => m.resource))
  // The FHIR version and QI-Core dependency come from every CQL file that ships,
  // including the ones pulled in from dependencies.
  const allCql = [...files, ...dependencies.flatMap((d) => d.files)]

  const rights = renderRights(manifest)
  const out: FhirPackageFile[] = [
    ...(rights ? [{ path: 'package/NOTICE.txt', content: `${rights}\n` }] : []),
    { path: 'package/package.json', content: `${JSON.stringify(buildPackageJson(manifest, allCql, opts), null, 2)}\n` },
    { path: 'package/.index.json', content: `${JSON.stringify(buildPackageIndex(indexed), null, 2)}\n` },
    ...indexed.map((entry) => ({
      path: `package/${entry.filename}`,
      content: `${JSON.stringify(entry.resource, null, 2)}\n`,
    })),
  ]
  return out.sort((a, b) => byCodeUnit(a.path, b.path))
}
