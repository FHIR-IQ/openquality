import { mkdir, readFile, readdir, rename, writeFile } from 'node:fs/promises'
import { join } from 'node:path'

/** As much of a FHIR ValueSet as an engine needs to test membership. */
export interface ExpandedValueSet {
  resourceType: 'ValueSet'
  url: string
  version?: string
  expansion?: { timestamp?: string; total?: number; contains?: unknown[] }
  compose?: { include?: { concept?: unknown[] }[] }
}

export type ValueSetStore = Map<string, ExpandedValueSet>

/**
 * Where expansions are kept. Outside every package, and gitignored: Open
 * Quality references value sets and does not redistribute them (TERMINOLOGY.md).
 */
export const VALUESET_DIR = join('.cache', 'valuesets')

const VSAC_FHIR = 'https://cts.nlm.nih.gov/fhir/ValueSet/'

function size(valueSet: ExpandedValueSet): number {
  return (
    valueSet.expansion?.contains?.length ||
    (valueSet.compose?.include ?? []).reduce((n, include) => n + (include.concept?.length ?? 0), 0)
  )
}

/** A value set with no codes is treated as absent: evaluating against it silently answers "no". */
export function hasCodes(valueSet: ExpandedValueSet | undefined): boolean {
  return valueSet !== undefined && size(valueSet) > 0
}

/** Adds a ValueSet, or every ValueSet in a Bundle. The larger expansion wins. */
export function addValueSets(store: ValueSetStore, doc: unknown): void {
  const resource = doc as { resourceType?: string; entry?: { resource?: unknown }[] }
  if (resource?.resourceType === 'Bundle') {
    for (const entry of resource.entry ?? []) addValueSets(store, entry.resource)
    return
  }
  if (resource?.resourceType !== 'ValueSet') return
  const valueSet = doc as ExpandedValueSet
  if (!valueSet.url) return
  const current = store.get(valueSet.url)
  if (!current || size(valueSet) > size(current)) store.set(valueSet.url, valueSet)
}

/** Reads every ValueSet, or Bundle of them, in a directory. */
export async function readValueSetDir(dir: string): Promise<ValueSetStore> {
  const store: ValueSetStore = new Map()
  const names = (await readdir(dir).catch(() => [] as string[])).filter((n) => n.endsWith('.json')).sort()
  for (const name of names) addValueSets(store, JSON.parse(await readFile(join(dir, name), 'utf8')))
  return store
}

/** Where a value set came from: the index of the directory it was found in. */
export interface ResolvedValueSets {
  store: ValueSetStore
  /** URLs answered by a directory after the first, so a result can say it used a fallback. */
  fallback: string[]
}

/**
 * Reads only the named value sets, each from the first directory that has codes
 * for it. Directories hold one file per value set, named by the last segment of
 * its URL, which is what writeValueSets produces.
 */
export async function resolveValueSets(urls: string[], dirs: string[]): Promise<ResolvedValueSets> {
  const store: ValueSetStore = new Map()
  const fallback: string[] = []
  await Promise.all(
    urls.map(async (url) => {
      for (const [i, dir] of dirs.entries()) {
        const text = await readFile(join(dir, `${url.split('/').pop()}.json`), 'utf8').catch(() => undefined)
        if (text === undefined) continue
        const valueSet = JSON.parse(text) as ExpandedValueSet
        if (!hasCodes(valueSet)) continue
        store.set(url, valueSet)
        if (i > 0) fallback.push(url)
        return
      }
    }),
  )
  return { store, fallback: fallback.sort() }
}

/** Writes each value set to its own file, named by the last segment of its URL. */
export async function writeValueSets(store: ValueSetStore, dir: string = VALUESET_DIR): Promise<void> {
  await mkdir(dir, { recursive: true })
  for (const [url, valueSet] of store) {
    await writeFile(join(dir, `${url.split('/').pop()}.json`), JSON.stringify(valueSet))
  }
}

/**
 * Downloads expansions from VSAC with the caller's own UMLS API key. The key is
 * sent only to cts.nlm.nih.gov and never logged.
 */
export async function fetchFromVsac(
  urls: string[],
  apiKey: string,
  dir: string = VALUESET_DIR,
): Promise<{ fetched: string[]; failed: { url: string; reason: string }[] }> {
  await mkdir(dir, { recursive: true })
  const authorization = `Basic ${Buffer.from(`apikey:${apiKey}`).toString('base64')}`
  const fetched: string[] = []
  const failed: { url: string; reason: string }[] = []
  for (const url of urls) {
    const oid = url.split('/').pop() as string
    try {
      const contains: unknown[] = []
      let first: ExpandedValueSet | undefined
      for (;;) {
        const response = await fetch(`${VSAC_FHIR}${oid}/$expand?offset=${contains.length}`, {
          headers: { authorization, accept: 'application/fhir+json' },
        })
        if (!response.ok) throw new Error(`HTTP ${response.status}`)
        const page = (await response.json()) as ExpandedValueSet
        first ??= page
        const codes = page.expansion?.contains ?? []
        contains.push(...codes)
        if (codes.length === 0 || contains.length >= (page.expansion?.total ?? 0)) break
      }
      if (contains.length === 0) throw new Error('expansion is empty')
      const whole = { ...first, url, expansion: { ...first?.expansion, contains } }
      const path = join(dir, `${oid}.json`)
      await writeFile(`${path}.partial`, JSON.stringify(whole))
      await rename(`${path}.partial`, path)
      fetched.push(url)
    } catch (err) {
      failed.push({ url, reason: (err as Error).message })
    }
  }
  return { fetched, failed }
}
