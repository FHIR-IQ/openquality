import { readFile, readdir } from 'node:fs/promises'
import { join } from 'node:path'
import { stripMeasureDisplays } from './measure.js'

/** One upstream test case: a synthetic patient and the MeasureReport it should produce. */
export interface TestCase {
  /** Scenario name from the upstream file name, for example `DENEXPass-HospiceDiagnosisOverlapsMP`. */
  name: string
  /** The Bundle to write, on one line, without licensed display text. */
  json: string
}

export interface TestDeck {
  cases: TestCase[]
  /** Every display removed, as "<system name> <code>", sorted and deduplicated. */
  removed: string[]
}

/** `CMS125FHIR-v0.4.000-DENEXPass-Hospice.json` to `DENEXPass-Hospice`. */
export function scenarioName(fileName: string): string {
  return fileName
    .replace(/\.json$/, '')
    .replace(/^.*?-v[\d.]+-/, '')
    .replace(/[^A-Za-z0-9._-]+/g, '_')
}

interface Resource {
  resourceType?: string
  id?: string
}

/** `DENEXPass-Hospice` for each case directory, from the index MADiE exports beside them. */
async function madieNames(dir: string): Promise<Map<string, string>> {
  const text = await readFile(join(dir, '.madie'), 'utf8').catch(() => '[]')
  const index = JSON.parse(text) as { patientId: string; series?: string; title: string }[]
  return new Map(index.map((c) => [c.patientId, [c.series, c.title].filter(Boolean).join('-').replace(/[^A-Za-z0-9._-]+/g, '_')]))
}

/** Patient first and MeasureReport last, the rest by type and id, so the order never depends on the file system. */
function bundleOf(resources: Resource[]): unknown {
  const rank = (r: Resource) => (r.resourceType === 'Patient' ? '0' : r.resourceType === 'MeasureReport' ? '2' : '1')
  const key = (r: Resource) => `${rank(r)}/${r.resourceType}/${r.id}`
  const sorted = [...resources].sort((a, b) => (key(a) < key(b) ? -1 : key(a) > key(b) ? 1 : 0))
  return { resourceType: 'Bundle', type: 'collection', entry: sorted.map((resource) => ({ resource })) }
}

/**
 * Reads a measure's upstream test deck, one directory per case. A directory
 * holds either one Bundle, sometimes beside separate copies of its resources
 * that are not read, or only separate resources, which are put in a Bundle
 * here. Sorted by name so the output is deterministic.
 */
export async function readTestDeck(root: string, measureName: string): Promise<TestDeck> {
  const decks = join(root, 'input', 'tests', 'measure')
  // One upstream folder puts the CMS number before the measure's name.
  const numbered = (await readdir(decks).catch(() => [] as string[])).filter((d) => d.replace(/^CMS\d+/, '') === measureName).sort()
  const dir = join(decks, numbered.includes(measureName) ? measureName : (numbered[0] ?? measureName))
  const entries = await readdir(dir, { withFileTypes: true }).catch(() => [])
  const names = await madieNames(dir)
  const cases: TestCase[] = []
  const removed = new Set<string>()
  const add = (name: string, raw: string) => {
    const stripped = stripMeasureDisplays(raw)
    for (const code of stripped.removed) removed.add(code)
    cases.push({ name, json: `${JSON.stringify(JSON.parse(stripped.json))}\n` })
  }
  for (const entry of entries) {
    if (!entry.isDirectory()) continue
    const files = (await readdir(join(dir, entry.name))).filter((f) => f.endsWith('.json')).sort()
    const contents = await Promise.all(files.map((f) => readFile(join(dir, entry.name, f), 'utf8')))
    const parsed = contents.map((c) => JSON.parse(c) as Resource)
    const bundles = files.map((_, i) => i).filter((i) => parsed[i].resourceType === 'Bundle')
    if (bundles.length > 0) for (const i of bundles) add(scenarioName(files[i]), contents[i])
    else if (parsed.length > 0) add(names.get(entry.name) ?? entry.name, JSON.stringify(bundleOf(parsed)))
  }
  cases.sort((a, b) => (a.name < b.name ? -1 : a.name > b.name ? 1 : 0))
  // Compared without case, because two such names are one file on some systems.
  const seen = new Set<string>()
  for (const { name } of cases) {
    if (seen.has(name.toLowerCase())) throw new Error(`${measureName}: two test cases are both named ${name}`)
    seen.add(name.toLowerCase())
  }
  return { cases, removed: [...removed].sort() }
}
