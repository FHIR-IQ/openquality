import { mkdir, readFile, readdir, rename, writeFile } from 'node:fs/promises'
import { join } from 'node:path'

/** As much of a FHIR ValueSet as an engine needs to test membership. */
export interface ExpandedValueSet {
  resourceType: 'ValueSet'
  url: string
  version?: string
  expansion?: { timestamp?: string; total?: number; contains?: unknown[]; extension?: { url?: string; valueReference?: { reference?: string } }[] }
  contained?: { resourceType?: string; id?: string; issue?: { code?: string }[] }[]
  compose?: { include?: { system?: string; concept?: { code?: string }[]; valueSet?: string[]; filter?: unknown[] }[]; exclude?: unknown[] }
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

/** True when the expansion is one page of a longer list. A code past the page would silently test as "not a member". */
function isPartial(valueSet: ExpandedValueSet): boolean {
  const { total, contains } = valueSet.expansion ?? {}
  return total !== undefined && total > (contains?.length ?? 0)
}

/**
 * Whether the codes in the file are the whole set: an expansion that is not one
 * page of a longer list, or a definition that does nothing but list codes. A
 * filter, a member set or an exclusion says more than the codes beside it.
 */
export function isWhole(valueSet: ExpandedValueSet | undefined): boolean {
  if (!valueSet || !hasCodes(valueSet) || isPartial(valueSet)) return false
  if (valueSet.expansion?.contains?.length) return true
  const { include = [], exclude } = valueSet.compose ?? {}
  return !exclude?.length && include.every((part) => part.concept?.length && !part.filter?.length && !part.valueSet?.length)
}

/** A value set with no codes is treated as absent: evaluating against it silently answers "no". */
export function hasCodes(valueSet: ExpandedValueSet | undefined): boolean {
  return valueSet !== undefined && size(valueSet) > 0
}

/** No published definition was found. It is what tx.fhir.org sends, and HL7's tests for terminology servers use it. */
const EXPANSION_ISSUE = 'http://hl7.org/fhir/StructureDefinition/expansion-issue'

/**
 * How many times the server warned that it left codes out of the expansion,
 * because their code system does not have them. tx.fhir.org gives one warning for
 * each code that a value set lists, but one for a whole filter that names such a
 * code, so this is not a count of codes. A server need not say anything.
 */
export function leftOutWarnings(valueSet: ExpandedValueSet | undefined): number {
  const outcomes = (valueSet?.expansion?.extension ?? []).filter((e) => e.url === EXPANSION_ISSUE).map((e) => e.valueReference?.reference)
  return (valueSet?.contained ?? [])
    .filter((r) => r.resourceType === 'OperationOutcome' && outcomes.includes(`#${r.id}`))
    .reduce((n, r) => n + (r.issue ?? []).filter((i) => i.code === 'code-invalid').length, 0)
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

interface Contained { system?: string; code?: string; abstract?: boolean; contains?: Contained[] }

/**
 * The codes a definition lists, following the value sets it groups. Undefined
 * when the list cannot be known to be whole: a member is absent, is itself one
 * page, or is defined by a filter.
 */
async function listedCodes(valueSet: ExpandedValueSet, read: (url: string) => Promise<ExpandedValueSet | undefined>, seen: string[] = []): Promise<Map<string, unknown> | undefined> {
  const codes = new Map<string, unknown>()
  if (valueSet.expansion?.contains?.length && !isPartial(valueSet)) {
    // Codes can sit under a heading, and an abstract heading is not itself a member.
    const visit = (entries: Contained[]) => {
      for (const { system, code, abstract, contains } of entries) {
        if (code && !abstract) codes.set(`${system}|${code}`, { system, code })
        if (contains) visit(contains)
      }
    }
    visit(valueSet.expansion.contains as Contained[])
    return codes
  }
  const include = valueSet.compose?.include ?? []
  if (include.length === 0 || valueSet.compose?.exclude?.length || seen.includes(valueSet.url)) return undefined
  for (const part of include) {
    // Within one include, FHIR intersects the value sets with each other and with the codes.
    // The same goes for a code system named beside a value set.
    if (part.filter?.length || (part.system && part.valueSet?.length) || (part.concept?.length ? 1 : 0) + (part.valueSet?.length ?? 0) !== 1) return undefined
    for (const { code } of part.concept ?? []) codes.set(`${part.system}|${code}`, { system: part.system, code })
    for (const url of part.valueSet ?? []) {
      const member = await read(url.split('|')[0])
      const listed = member && (await listedCodes(member, read, [...seen, valueSet.url]))
      if (!listed) return undefined
      for (const [key, code] of listed) codes.set(key, code)
    }
  }
  return codes.size >= (valueSet.expansion?.total ?? 0) ? codes : undefined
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
        const read = async (from: string) => {
          const text = await readFile(join(dir, `${from.split('/').pop()}.json`), 'utf8').catch(() => undefined)
          return text === undefined ? undefined : (JSON.parse(text) as ExpandedValueSet)
        }
        let valueSet = await read(url)
        if (!valueSet) continue
        if (!isWhole(valueSet)) {
          const listed = await listedCodes(valueSet, read)
          if (!listed?.size) continue
          valueSet = { ...valueSet, expansion: { ...valueSet.expansion, total: listed.size, contains: [...listed.values()] } }
        }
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

/** Where expansions are asked for: VSAC with a UMLS key, or any FHIR terminology server that holds the sets. */
export interface ExpansionSource {
  /** The `$expand` request for one value set, starting at `offset`. */
  request(url: string, offset: number): { url: string; headers?: Record<string, string> }
}

export const vsac = (apiKey: string): ExpansionSource => ({
  request: (url, offset) => ({
    url: `${VSAC_FHIR}${url.split('/').pop()}/$expand?offset=${offset}`,
    headers: { authorization: `Basic ${Buffer.from(`apikey:${apiKey}`).toString('base64')}` },
  }),
})

/**
 * The US edition of SNOMED CT. Asked for no edition, tx.fhir.org expands against the
 * International one and leaves out every code that only the US edition has.
 */
const US_SNOMED = 'http://snomed.info/sct|http://snomed.info/sct/731000124108'

const PAGE = 1000

/** Asks in pages, because tx.fhir.org refuses to return a set of over 10,000 codes at once. */
export const terminologyServer = (base: string): ExpansionSource => ({
  request: (url, offset) => ({
    url: `${base.replace(/\/$/, '')}/ValueSet/$expand?${new URLSearchParams({ url, offset: String(offset), count: String(PAGE), 'system-version': US_SNOMED })}`,
  }),
})

/** Downloads expansions into `dir`, page by page. A set that cannot be read whole is reported and not written. */
export async function fetchExpansions(
  urls: string[],
  source: ExpansionSource,
  dir: string = VALUESET_DIR,
): Promise<{ fetched: string[]; failed: { url: string; reason: string }[] }> {
  await mkdir(dir, { recursive: true })
  const fetched: string[] = []
  const failed: { url: string; reason: string }[] = []
  for (const url of urls) {
    const oid = url.split('/').pop() as string
    try {
      const contains: unknown[] = []
      let total: number | undefined
      let first: ExpandedValueSet | undefined
      // tx.fhir.org can stop at 10,000 codes on an early page, before it reaches every code it will warn about.
      let warned: ExpandedValueSet | undefined
      for (;;) {
        const { url: address, headers } = source.request(url, contains.length)
        const response = await fetch(address, { headers: { ...headers, accept: 'application/fhir+json' }, signal: AbortSignal.timeout(60_000) })
        if (!response.ok) throw new Error(`HTTP ${response.status}`)
        const page = (await response.json()) as ExpandedValueSet
        const codes = page.expansion?.contains ?? []
        // A server that ignores the offset sends the first page again. With a total,
        // the check below decides. Without one, that page is the whole list, unless it
        // is exactly as long as the page asked for: then it may have been cut there.
        if (first && JSON.stringify(codes) === JSON.stringify(first.expansion?.contains)) {
          if (total === undefined && codes.length === PAGE) throw new Error(`the server sent the same ${PAGE} codes twice and no total`)
          break
        }
        first ??= page
        if (!warned || leftOutWarnings(page) > leftOutWarnings(warned)) warned = page
        contains.push(...codes)
        total = page.expansion?.total
        if (codes.length === 0 || (total !== undefined && contains.length >= total)) break
      }
      if (contains.length === 0) throw new Error('expansion is empty')
      if (total !== undefined && contains.length < total) throw new Error(`only ${contains.length} of ${total} codes were returned`)
      // The pages are joined, so the first page's offset and count no longer describe it.
      const { offset: _, parameter, ...expansion } = { ...first?.expansion, extension: warned?.expansion?.extension } as { offset?: number; parameter?: { name: string }[] }
      const kept = parameter?.filter(({ name }) => name !== 'offset' && name !== 'count')
      const whole = { ...first, contained: warned?.contained, url, expansion: { ...expansion, ...(kept?.length ? { parameter: kept } : {}), contains } }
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
