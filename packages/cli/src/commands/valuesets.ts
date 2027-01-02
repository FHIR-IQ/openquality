import { readdir, readFile, stat } from 'node:fs/promises'
import { join } from 'node:path'
import { findPackages, parseManifest, readCorpus, resolveDependencies } from '@openquality/core'
import { VALUESET_DIR, addValueSets, fetchExpansions, hasCodes, isWhole, leftOutWarnings, readValueSetDir, terminologyServer, valueSetsFor, vsac, writeValueSets } from '@openquality/runner'
import type { Writer } from './validate.js'

/**
 * Every value set URL the packages need to run, sorted. Each argument is a
 * package, or a directory of packages. `partial` when a package's list may not be
 * whole: the reason is printed, and the sets that are known are still returned.
 */
async function needed(roots: string[], corpusRoots: string[], write: Writer): Promise<{ wanted: string[]; partial: boolean } | undefined> {
  const corpus = await readCorpus(corpusRoots)
  const urls = new Set<string>()
  const absent = new Set<string>()
  let partial = false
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
      if (missing.length > 0) continue
      const { urls: found, blocked } = await valueSetsFor(dir, parsed.manifest, corpus)
      if (blocked) {
        write(`${dir}: ${blocked}, so its list of value sets may not be complete`)
        partial = true
      }
      for (const url of found) urls.add(url)
    }
  }
  if (absent.size > 0) {
    write(`These dependencies were not found, so their value sets are not known: ${[...absent].sort().join(', ')}. --corpus says where to look`)
    return undefined
  }
  return { wanted: [...urls].sort(), partial }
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
  const result = await needed(roots, options.corpus, write)
  if (!result) return 1
  const { wanted, partial } = result
  let store = await readValueSetDir(out)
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
    store = await readValueSetDir(out)
  }
  write(`${wanted.length - missing.length} of ${wanted.length} needed value sets are in ${out}`)
  for (const url of wanted) {
    const n = leftOutWarnings(store.get(url))
    if (n > 0) write(`  warning: codes were left out of ${url} (${n} ${n === 1 ? 'warning' : 'warnings'} from the server)`)
  }
  // With a source, each of these was already named as failed.
  if (!source) for (const url of missing.slice(0, 10)) write(`  missing: ${url}`)
  if (!source && missing.length > 10) write(`  and ${missing.length - 10} more`)
  if (missing.length > 0 && !source) write('Set UMLS_API_KEY to download the rest from VSAC. A UMLS licence is free: https://uts.nlm.nih.gov/uts/signup-login')
  return missing.length === 0 && !partial ? 0 : 1
}
