import { readdir, readFile, stat } from 'node:fs/promises'
import { join } from 'node:path'
import { findPackages, parseManifest, readCorpus, resolveDependencies } from '@openquality/core'
import { VALUESET_DIR, addValueSets, fetchExpansions, hasCodes, isWhole, readValueSetDir, terminologyServer, valueSetsFor, vsac, writeValueSets } from '@openquality/runner'
import type { Writer } from './validate.js'

/**
 * Every value set URL the packages need to run, sorted. Each argument is a
 * package, or a directory of packages.
 */
async function needed(roots: string[], corpusRoots: string[], write: Writer): Promise<string[] | undefined> {
  const corpus = await readCorpus(corpusRoots)
  const urls = new Set<string>()
  const absent = new Set<string>()
  for (const root of roots) {
    const isPackage = await stat(join(root, 'openquality.yaml')).then(() => true, () => false)
    const dirs = isPackage ? [root] : await findPackages(root)
    if (dirs.length === 0) {
      write(`${root} is not a package and holds none`)
      return undefined
    }
    for (const dir of dirs) {
      const parsed = parseManifest(await readFile(join(dir, 'openquality.yaml'), 'utf8'))
      if (!parsed.ok) {
        write(`${dir}: openquality.yaml does not parse, so its value sets are not known`)
        return undefined
      }
      const { missing } = resolveDependencies(parsed.manifest, (id, version) => corpus.get(`${id}@${version}`))
      for (const m of missing) absent.add(`${m.id} ${m.version}`)
      for (const url of await valueSetsFor(dir, parsed.manifest, corpus)) urls.add(url)
    }
  }
  if (absent.size > 0) {
    write(`These dependencies were not found, so their value sets are not known: ${[...absent].sort().join(', ')}`)
    return undefined
  }
  return [...urls].sort()
}

/** Reads ValueSet files from an upstream checkout: its vocabulary folder and its measure bundles. */
async function* upstreamFiles(root: string): AsyncGenerator<string> {
  const external = join(root, 'input', 'vocabulary', 'valueset', 'external')
  for (const name of (await readdir(external).catch(() => [] as string[])).sort()) {
    if (name.endsWith('.json')) yield join(external, name)
  }
  const bundles = join(root, 'bundles', 'measure')
  for (const name of (await readdir(bundles).catch(() => [] as string[])).sort()) {
    const file = join(bundles, name, `${name}-bundle.json`)
    if (await stat(file).catch(() => undefined)) yield file
  }
}

/**
 * Fills the local value set store, which is outside every package and
 * gitignored. Reads an upstream checkout when given one, then asks for whatever is
 * still missing: from the given terminology server, or from VSAC when
 * UMLS_API_KEY is set.
 */
export async function runValueSets(roots: string[], options: { corpus: string[]; upstream?: string; server?: string; out?: string }, write: Writer): Promise<number> {
  const out = options.out ?? VALUESET_DIR
  const wanted = await needed(roots, options.corpus, write)
  if (!wanted) return 1
  const store = await readValueSetDir(out)
  if (options.upstream) {
    const found = new Map()
    for await (const file of upstreamFiles(options.upstream)) addValueSets(found, JSON.parse(await readFile(file, 'utf8')))
    const added = new Map([...found].filter(([url, v]) => hasCodes(v) && (!hasCodes(store.get(url)) || (isWhole(v) && !isWhole(store.get(url))))))
    await writeValueSets(added, out)
    for (const [url, v] of added) store.set(url, v)
    write(`${added.size} value sets read from ${options.upstream}`)
  }
  let missing = wanted.filter((url) => !isWhole(store.get(url)))
  const key = process.env.UMLS_API_KEY
  const source = options.server ? terminologyServer(options.server) : key ? vsac(key) : undefined
  if (missing.length > 0 && source) {
    const { fetched, failed } = await fetchExpansions(missing, source, out)
    write(`${fetched.length} value sets downloaded from ${options.server ?? 'VSAC'}`)
    for (const f of failed) write(`  failed: ${f.url} (${f.reason})`)
    missing = failed.map((f) => f.url)
  }
  write(`${wanted.length - missing.length} of ${wanted.length} needed value sets are in ${out}`)
  // With a source, each of these was already named as failed.
  if (!source) for (const url of missing.slice(0, 10)) write(`  missing: ${url}`)
  if (!source && missing.length > 10) write(`  and ${missing.length - 10} more`)
  if (missing.length > 0 && !source) write('Set UMLS_API_KEY to download the rest from VSAC. A UMLS licence is free: https://uts.nlm.nih.gov/uts/signup-login')
  return missing.length === 0 ? 0 : 1
}
