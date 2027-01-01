import { createHash } from 'node:crypto'
import { mkdir, readFile, rename, writeFile } from 'node:fs/promises'
import { join } from 'node:path'
import { parseHeader, parseIncludes } from '@openquality/core'
import { list } from 'tar'
import type { LibrarySources } from './compile.js'

/**
 * Published FHIR packages that hold the libraries a measure includes by package
 * name, such as `include hl7.fhir.uv.cql.FHIRHelpers`, and the models they use.
 * Each declares CC0-1.0. Downloaded once and never committed.
 */
export const PACKAGES: Record<string, { version: string; sha256: string }> = {
  'hl7.fhir.uv.cql': { version: '2.0.0', sha256: 'a7c201465e98a7a528bf0ce1fff55e3d6f974efc8e19f99f476d88b3a063c35a' },
  'hl7.fhir.us.cql': { version: '2.0.0', sha256: 'd7c62f7990becba1a071188039ad4db83a614b22c3988e4d9e1fbd89e9deb487' },
  'fhir.onc.us-quality-core': { version: '0.5.0', sha256: '76860ec2def8cbc7fd8cc6989df17c04046cfadd7877e85e4a24f49887115396' },
}

const CACHE_DIR = join('.cache', 'fhir-packages')

export interface SharedPackage {
  /** CQL source by library name. */
  libraries: Map<string, string>
  /** Model definitions, keyed `name|version`. */
  models: Map<string, string>
}

/** Downloads a package if it is not cached, and refuses a file that is not the recorded one. */
export async function readSharedPackage(name: string, { version, sha256 }: { version: string; sha256: string }, dir = CACHE_DIR): Promise<SharedPackage> {
  const path = join(dir, `${name}-${version}.tgz`)
  const url = `https://packages.fhir.org/${name}/${version}`
  const cached = await readFile(path).catch(() => undefined)
  let bytes = cached
  if (!bytes) {
    const response = await fetch(url).catch((err: Error) => {
      throw new Error(`cannot download ${url}: ${err.message}`)
    })
    if (!response.ok) throw new Error(`cannot download ${url}: HTTP ${response.status}`)
    bytes = Buffer.from(await response.arrayBuffer())
  }
  const actual = createHash('sha256').update(bytes).digest('hex')
  if (actual !== sha256) throw new Error(`${cached ? path : url} is not the recorded file: its SHA-256 is ${actual}, expected ${sha256}`)
  if (!cached) {
    await mkdir(dir, { recursive: true })
    await writeFile(`${path}.${process.pid}.partial`, bytes)
    await rename(`${path}.${process.pid}.partial`, path)
  }

  const shared: SharedPackage = { libraries: new Map(), models: new Map() }
  await list({
    file: path,
    onReadEntry: (entry) => {
      if (!/^package\/Library-[^/]+\.json$/.test(entry.path)) return
      const chunks: Buffer[] = []
      entry.on('data', (chunk: Buffer) => chunks.push(chunk))
      entry.on('end', () => addLibrary(shared, JSON.parse(Buffer.concat(chunks).toString('utf8'))))
    },
  })
  return shared
}

function addLibrary(shared: SharedPackage, library: { name: string; version: string; content?: { contentType: string; data?: string }[] }): void {
  for (const { contentType, data } of library.content ?? []) {
    if (!data || (contentType !== 'text/cql' && contentType !== 'application/xml')) continue
    const text = Buffer.from(data, 'base64').toString('utf8').replace(/\r\n/g, '\n')
    if (contentType === 'application/xml') shared.models.set(`${library.name}|${library.version}`, text)
    else if (parseHeader(text)) shared.libraries.set(library.name, text)
  }
}

/** Every pinned package, downloaded if it is not cached. */
export const readSharedPackages = async (): Promise<Map<string, SharedPackage>> =>
  new Map(await Promise.all(Object.entries(PACKAGES).map(async ([name, pin]) => [name, await readSharedPackage(name, pin)] as const)))

export interface WithShared {
  sources: LibrarySources
  models: Map<string, string>
  /** Why the sources cannot be run as written. */
  blocked?: string
}

/** Whether any library is included by package name. */
export const usesPackageNames = (sources: LibrarySources): boolean =>
  [...sources.values()].some((cql) => parseIncludes(cql).some((i) => i.package))

/**
 * Adds the libraries that the sources include by package name, and the models
 * in those packages. Sources that use no package name come back as they are,
 * with nothing downloaded.
 */
export async function withShared(own: LibrarySources, models: Map<string, string>, read = readSharedPackages): Promise<WithShared> {
  if (!usesPackageNames(own)) return { sources: own, models }

  const packages = await read()
  const sources: LibrarySources = new Map(own)
  const from = new Map<string, string>()
  const result: WithShared = { sources, models: new Map(models) }
  for (const { models: more } of packages.values()) for (const [key, xml] of more) if (!result.models.has(key)) result.models.set(key, xml)

  const queue = [...own.values()].flatMap((cql) => parseIncludes(cql)).flatMap((i) => (i.package ? [{ library: i.library, package: i.package }] : []))
  for (const include of queue) {
    const name = `${include.package}.${include.library}`
    if (from.get(include.library) === include.package) continue
    const cql = packages.get(include.package)?.libraries.get(include.library)
    if (cql === undefined) return { ...result, blocked: `it includes ${name}, which the runner does not have` }
    // The translator is given bare names, so one name can hold one library.
    if (sources.has(include.library)) return { ...result, blocked: `it uses two different libraries named ${include.library}, and one is ${name}` }
    sources.set(include.library, cql)
    from.set(include.library, include.package)
    // Inside a package, a bare name means a library of the same package.
    for (const inner of parseIncludes(cql)) queue.push({ library: inner.library, package: inner.package ?? include.package })
  }
  // The measure's own bare name does not mean a package's library, even when one was loaded for another reason.
  for (const { library, package: named } of [...own.values()].flatMap((cql) => parseIncludes(cql))) {
    if (!named && from.has(library)) return { ...result, blocked: `it includes ${library} with no package name, and only ${from.get(library)}.${library} is available` }
  }
  return result
}
