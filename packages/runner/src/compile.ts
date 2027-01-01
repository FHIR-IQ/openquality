import { createHash } from 'node:crypto'
import { mkdirSync, readFileSync, renameSync, writeFileSync } from 'node:fs'
import { join } from 'node:path'
import {
  CqlCompilerOptions,
  CqlTranslator,
  LibraryBuilder,
  LibraryManager,
  ModelManager,
  createLibrarySourceProvider,
  createModelInfoProvider,
  createUcumService,
  stringAsSource,
} from '@cqframework/cql/cql-to-elm'
import { parseHeader, parseIncludes, stripComments } from '@openquality/core'
import ucum from '@lhncbc/ucum-lhc'

/** CQL source by library name. A corpus publishes one version of each library. */
export type LibrarySources = Map<string, string>

export interface Rebinding {
  /** Library whose include was rebound. */
  library: string
  include: string
  declared: string
  used: string
}

export interface CompileResult {
  /** ELM JSON documents, by library name, for the root and everything it reaches. */
  elm: Map<string, ElmDocument>
  /** Translator errors, prefixed with the library they are in. */
  errors: string[]
  /** Includes compiled against a version other than the one they declare. */
  rebound: Rebinding[]
}

export interface ElmDocument {
  library: {
    identifier: { id: string; version?: string }
    includes?: { def: { path: string; version?: string }[] }
    statements?: { def: { name: string }[] }
    valueSets?: { def: { name: string; id: string }[] }
    [key: string]: unknown
  }
}

const INCLUDE = /^([ \t]*include\s+(?:(?:\w+|"[^"\n]*")\.)*"?(\w+)"?\s+version\s+')([^']+)(')/gm

/**
 * Rewrites include versions, in memory, to the version the corpus publishes.
 *
 * The translator refuses an include whose version is not the one provided, and
 * some imported measures declare a version upstream no longer ships
 * (knowledge/corpus/2026-008). Rebinding is how those run at all, so every one
 * is returned and reported. A result reached this way is a result for the
 * rebound library, not for the one the measure names.
 */
export function rebindIncludes(name: string, cql: string, sources: LibrarySources): { cql: string; rebound: Rebinding[] } {
  const rebound: Rebinding[] = []
  const rewritten = cql.replace(INCLUDE, (whole, before: string, include: string, declared: string, quote: string) => {
    const source = sources.get(include)
    const used = source && parseHeader(source)?.version
    if (!used || used === declared) return whole
    rebound.push({ library: name, include, declared, used })
    return `${before}${used}${quote}`
  })
  return { cql: rewritten, rebound }
}

/**
 * Takes the package name off each include. This build of the translator has no
 * way to register package names, so it is given bare ones. Only an include that
 * `parseIncludes` reads is changed. Any other keeps its package name, and the
 * translator then refuses it instead of taking another library of that name.
 */
export const withoutPackageNames = (cql: string): string =>
  cql.replace(/^(include\s+)(?:(?:[A-Za-z0-9_]+|"[^"\n]*")\.)+([A-Za-z0-9_]+\s+version\s+')/gm, '$1$2')

/**
 * Libraries the translator included that `parseIncludes` does not read, such as
 * an indented or unversioned include. No check saw those, so the library behind
 * the name could be the wrong one. Comments are blanked as well, so that an
 * include inside one cannot stand in for a real one.
 */
function unreadIncludes(cql: string, elm: ElmDocument): string[] {
  const read = [cql, stripComments(cql)].map((text) => parseIncludes(text).map((i) => i.library))
  const count = (names: string[], name: string) => names.filter((n) => n === name).length
  const included = (elm.library.includes?.def ?? []).map((d) => d.path)
  return [...new Set(included)].filter((name) => read.some((names) => count(names, name) < count(included, name)))
}

/** The root library and every library it reaches, sorted, plus any that are absent. */
export function closureOf(root: string, sources: LibrarySources): { names: string[]; missing: string[] } {
  const names = new Set<string>()
  const missing = new Set<string>()
  const queue = [root]
  while (queue.length > 0) {
    const name = queue.shift() as string
    if (names.has(name) || missing.has(name)) continue
    const source = sources.get(name)
    if (source === undefined) {
      missing.add(name)
      continue
    }
    names.add(name)
    for (const include of parseIncludes(source)) queue.push(include.library)
  }
  return { names: [...names].sort(), missing: [...missing].sort() }
}

function ucumService() {
  const utils = ucum.UcumLhcUtils.getInstance()
  const unsupported = (): never => {
    throw new Error('UCUM arithmetic is not needed to translate and is not implemented')
  }
  return createUcumService(
    (value: string, from: string, to: string) => {
      const result = utils.convertUnitTo(from, Number(value), to)
      if (result.status !== 'succeeded') throw new Error(`cannot convert ${from} to ${to}`)
      return String(result.toVal)
    },
    (unit: string) => {
      const result = utils.validateUnitString(unit)
      return result.status === 'valid' ? null : (result.msg ?? ['invalid unit']).join('; ')
    },
    unsupported,
    unsupported,
  )
}

/** Bump when the translator version or the options below change, so old translations are not reused. */
const TRANSLATION = 'cql 5.10.0, options 1'

/** Where translations are kept between runs. */
export const ELM_CACHE_DIR = join('.cache', 'elm')

interface Translation {
  elm: ElmDocument
  errors: string[]
}

/** A translation is a pure function of these inputs, so their hash names it. */
function translationKey(name: string, prepared: LibrarySources, models: string): string {
  const hash = createHash('sha256').update(TRANSLATION).update(models)
  for (const library of closureOf(name, prepared).names) hash.update(`\0${library}\0${prepared.get(library)}`)
  return hash.digest('hex')
}

function readTranslation(path: string): Translation | undefined {
  try {
    return JSON.parse(readFileSync(path, 'utf8')) as Translation
  } catch {
    return undefined
  }
}

/** Translates a library and everything it includes to ELM. Never throws for bad CQL. */
export function compile(
  root: string,
  sources: LibrarySources,
  models: Map<string, string>,
  options: { cacheDir?: string } = {},
): CompileResult {
  const { names, missing } = closureOf(root, sources)
  const errors = missing.map((name) => `${root}: includes ${name}, which is not in the corpus`)
  const rebound: Rebinding[] = []
  const prepared: LibrarySources = new Map()
  for (const name of names) {
    const source = sources.get(name) as string
    const result = rebindIncludes(name, source, sources)
    prepared.set(name, withoutPackageNames(result.cql))
    rebound.push(...result.rebound)
  }

  const elm = new Map<string, ElmDocument>()
  let libraryManager: LibraryManager | undefined
  const modelsHash = createHash('sha256')
  for (const [id, xml] of models) modelsHash.update(`\0${id}\0${xml}`)
  const modelsKey = modelsHash.digest('hex')
  for (const name of names) {
    const cached = options.cacheDir && join(options.cacheDir, `${name}-${translationKey(name, prepared, modelsKey)}.json`)
    let translation = cached ? readTranslation(cached) : undefined
    if (!translation) {
      try {
        // Built on first use: a run answered by the cache never loads the models.
        libraryManager ??= createLibraryManager(prepared, models)
        const translator = CqlTranslator.fromText(prepared.get(name) as string, libraryManager)
        translation = {
          elm: JSON.parse(translator.toJson()) as ElmDocument,
          errors: [...translator.errors.asJsReadonlyArrayView()].map((e) => String(e.message)),
        }
      } catch (err) {
        errors.push(`${name}: ${(err as Error).message}`)
        continue
      }
      if (cached && options.cacheDir) {
        mkdirSync(options.cacheDir, { recursive: true })
        writeFileSync(`${cached}.${process.pid}`, JSON.stringify(translation))
        renameSync(`${cached}.${process.pid}`, cached)
      }
    }
    elm.set(name, translation.elm)
    errors.push(...translation.errors.map((message) => `${name}: ${message}`))
    for (const include of unreadIncludes(sources.get(name) as string, translation.elm)) {
      errors.push(`${name}: cannot read its include of ${include}; write it on its own line, with no indent, as: include ${include} version '...'`)
    }
  }
  return { elm, errors, rebound }
}

function createLibraryManager(prepared: LibrarySources, models: Map<string, string>): LibraryManager {
  const modelManager = new ModelManager(undefined, false)
  modelManager.modelInfoLoader.registerModelInfoProvider(
    createModelInfoProvider((id: string, _system, version) => {
      const exact = version ? models.get(`${id}|${version}`) : undefined
      const xml = exact ?? (version ? undefined : [...models].find(([key]) => key.startsWith(`${id}|`))?.[1])
      return xml === undefined ? null : stringAsSource(xml)
    }),
  )
  const O = CqlCompilerOptions.Options
  const compilerOptions = new CqlCompilerOptions().withOptions([
    O.EnableAnnotations,
    O.EnableLocators,
    O.EnableResultTypes,
    O.DisableListDemotion,
    O.DisableListPromotion,
  ])
  // Without overload signatures the engine cannot tell two same-named functions apart.
  compilerOptions.signatureLevel = LibraryBuilder.SignatureLevel.Overloads
  const libraryManager = new LibraryManager(modelManager, compilerOptions, undefined, ucumService())
  libraryManager.librarySourceLoader.registerProvider(
    createLibrarySourceProvider((id: string) => {
      const source = prepared.get(id)
      return source === undefined ? null : stringAsSource(source)
    }),
  )
  return libraryManager
}
