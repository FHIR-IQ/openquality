import { readFile, readdir } from 'node:fs/promises'
import { join } from 'node:path'
import { parseHeader, parseIncludes, parseManifest, resolveDependencies, stripComments, type CorpusPackage, type Manifest } from '@openquality/core'
import { ELM_CACHE_DIR, compile, type LibrarySources } from './compile.js'
import { readSharedPackages, usesPackageNames, withShared } from './shared.js'
import { emptyDeck, scoreDeck, type DeckResult, type MeasureResource, type TestBundle } from './score.js'

/** Directory inside a package that holds its test cases, one Bundle per file. */
export const TESTS_DIR = 'tests'

/**
 * The CQL a package runs with: its own files, and those of the packages its
 * manifest depends on. Followed by package id rather than by library name,
 * because two collections can publish different content under one name and version.
 * Files with no readable library name and version are left out, and added to `unread`.
 */
export async function sourcesFor(dir: string, manifest: Manifest, corpus: Map<string, CorpusPackage>, unread: string[] = []): Promise<LibrarySources> {
  const sources: LibrarySources = new Map()
  const { resolved } = resolveDependencies(manifest, (id, version) => corpus.get(`${id}@${version}`))
  for (const dependency of resolved) await addSources(dependency.dir, sources, unread)
  await addSources(dir, sources, unread, true)
  return sources
}

/** A value set declaration in CQL: the name is quoted, in backticks or bare, and the id is any string. */
const VALUESET = /\bvalueset(?:\s*"(?:\\.|[^"\\])*"|\s*`(?:\\.|[^`\\])*`|\s+[A-Za-z_]\w*)\s*:\s*'((?:\\.|[^'\\])*)'/g

/**
 * The value sets a package needs to run: those its manifest lists, and those
 * declared in any CQL it runs with, which includes its dependencies and the
 * libraries of published packages. `blocked` says why the list may not be whole.
 */
export async function valueSetsFor(dir: string, manifest: Manifest, corpus: Map<string, CorpusPackage>, read = readSharedPackages): Promise<{ urls: string[]; blocked?: string }> {
  const unread: string[] = []
  const { sources, blocked } = await withShared(await sourcesFor(dir, manifest, corpus, unread), new Map(), read)
  const absent = [...sources.values()].flatMap((cql) => parseIncludes(cql)).find((i) => !sources.has(i.library))
  const declared = [...sources.values()].flatMap((cql) => [...stripComments(cql).matchAll(VALUESET)].map((m) => m[1]))
  const urls = [...new Set([...(manifest.valueSets ?? []).flatMap((v) => v.url ?? []), ...declared])].sort()
  // First, because a file left out can also be why an include is absent.
  if (unread.length > 0) return { urls, blocked: `oq cannot read a library name and version in ${unread.join(', ')}` }
  return { urls, blocked: blocked ?? (absent && `it includes ${absent.library}, which none of its dependencies provides`) }
}

/** Whether any of these packages has CQL that includes a library by package name. */
export async function needSharedPackages(dirs: string[]): Promise<boolean> {
  const sources: LibrarySources = new Map()
  for (const dir of dirs) {
    await addSources(dir, sources)
    if (usesPackageNames(sources)) return true
  }
  return false
}

/**
 * Reads the CQL in the package's `cql/` folder, which replaces what its
 * dependencies provide, then any that its manifest lists elsewhere. Those only
 * add libraries not found so far, because one can be an old copy. When the package
 * is the one to run (`own`) and its manifest lists none in `cql/`, they are its CQL
 * and replace the rest. Of two with one name, the first one listed is used.
 */
async function addSources(dir: string, sources: LibrarySources, unread: string[] = [], own = false): Promise<void> {
  const folder = (await readdir(join(dir, 'cql')).catch(() => [] as string[])).filter((file) => file.endsWith('.cql')).sort().map((file) => join(dir, 'cql', file))
  for (const path of folder) {
    const cql = await readFile(path, 'utf8')
    const header = parseHeader(cql)
    if (header) sources.set(header.name, cql)
    else unread.push(path)
  }
  const parsed = parseManifest(await readFile(join(dir, 'openquality.yaml'), 'utf8').catch(() => ''))
  const listed = parsed.ok ? parsed.manifest.artifacts.filter((a) => a.type === 'cql').map((a) => join(dir, a.path)) : []
  const elsewhere = listed.filter((path) => !folder.includes(path))
  const replace = own && elsewhere.length === listed.length
  for (const path of replace ? elsewhere.reverse() : elsewhere) {
    const cql = await readFile(path, 'utf8').catch(() => '')
    const header = parseHeader(cql)
    if (!header) unread.push(path)
    else if (replace || !sources.has(header.name)) sources.set(header.name, cql)
  }
}

export interface PackageResult extends DeckResult {
  dir: string
  id: string
}

/** Runs one package's test deck. A library package has no measure to run, so only its translation is checked. */
export async function testPackage(
  dir: string,
  corpus: Map<string, CorpusPackage>,
  models: Map<string, string>,
  valueSetDirs: string[],
): Promise<PackageResult> {
  const empty = emptyDeck()
  const parsed = parseManifest(await readFile(join(dir, 'openquality.yaml'), 'utf8'))
  if (!parsed.ok) return { ...empty, dir, id: dir, blocked: 'openquality.yaml does not parse' }
  const { manifest } = parsed

  const cqlPath = manifest.artifacts.find((a) => a.type === 'cql')?.path
  // A package of SQL views, for example. There is nothing here for a CQL engine to run.
  if (!cqlPath) return { ...empty, dir, id: manifest.id }
  const root = parseHeader(await readFile(join(dir, cqlPath), 'utf8'))?.name
  if (!root) return { ...empty, dir, id: manifest.id, blocked: `oq cannot read a library name and version in ${cqlPath}` }
  const { sources, models: known, blocked } = await withShared(await sourcesFor(dir, manifest, corpus), models)
  if (blocked) return { ...empty, dir, id: manifest.id, blocked }

  const measurePath = manifest.artifacts.find((a) => a.type === 'fhir/Measure')?.path
  if (!measurePath) {
    const { errors, rebound } = compile(root, sources, known, { cacheDir: ELM_CACHE_DIR })
    return { ...empty, dir, id: manifest.id, compileErrors: errors, rebound }
  }
  const measure = JSON.parse(await readFile(join(dir, measurePath), 'utf8')) as MeasureResource
  const files = (await readdir(join(dir, TESTS_DIR)).catch(() => [] as string[])).filter((f) => f.endsWith('.json')).sort()
  const cases = await Promise.all(
    files.map(async (file) => ({
      name: file.replace(/\.json$/, ''),
      bundle: JSON.parse(await readFile(join(dir, TESTS_DIR, file), 'utf8')) as TestBundle,
    })),
  )
  return { ...(await scoreDeck(measure, root, sources, known, valueSetDirs, cases)), dir, id: manifest.id }
}
