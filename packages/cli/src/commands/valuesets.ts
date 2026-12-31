import { readdir, readFile, stat } from 'node:fs/promises'
import { join } from 'node:path'
import { findPackages, parseManifest } from '@openquality/core'
import { VALUESET_DIR, addValueSets, fetchFromVsac, hasCodes, readValueSetDir, writeValueSets } from '@openquality/runner'
import type { Writer } from './validate.js'

/** Every value set URL the packages under these roots reference, sorted. */
async function referenced(roots: string[]): Promise<string[]> {
  const urls = new Set<string>()
  for (const root of roots) {
    for (const dir of await findPackages(root)) {
      const parsed = parseManifest(await readFile(join(dir, 'openquality.yaml'), 'utf8'))
      if (parsed.ok) for (const v of parsed.manifest.valueSets ?? []) if (v.url) urls.add(v.url)
    }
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
 * gitignored. Reads an upstream checkout when given one, then asks VSAC for
 * whatever is still missing when UMLS_API_KEY is set.
 */
export async function runValueSets(roots: string[], options: { upstream?: string; out?: string }, write: Writer): Promise<number> {
  const out = options.out ?? VALUESET_DIR
  const store = await readValueSetDir(out)
  const wanted = await referenced(roots)
  if (options.upstream) {
    const found = new Map()
    for await (const file of upstreamFiles(options.upstream)) addValueSets(found, JSON.parse(await readFile(file, 'utf8')))
    const added = new Map([...found].filter(([url, v]) => hasCodes(v) && !hasCodes(store.get(url))))
    await writeValueSets(added, out)
    for (const [url, v] of added) store.set(url, v)
    write(`${added.size} value sets read from ${options.upstream}`)
  }
  let missing = wanted.filter((url) => !hasCodes(store.get(url)))
  const key = process.env.UMLS_API_KEY
  if (missing.length > 0 && key) {
    const { fetched, failed } = await fetchFromVsac(missing, key, out)
    write(`${fetched.length} value sets downloaded from VSAC`)
    for (const f of failed) write(`  failed: ${f.url} (${f.reason})`)
    missing = failed.map((f) => f.url)
  }
  write(`${wanted.length - missing.length} of ${wanted.length} referenced value sets are in ${out}`)
  if (missing.length > 0 && !key) write('Set UMLS_API_KEY to download the rest from VSAC. A UMLS licence is free: https://uts.nlm.nih.gov/uts/signup-login')
  return missing.length === 0 ? 0 : 1
}
