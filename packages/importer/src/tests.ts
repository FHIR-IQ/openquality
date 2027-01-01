import { readFile, readdir } from 'node:fs/promises'
import { join } from 'node:path'
import { stripMeasureDisplays } from './measure.js'

/** One upstream test case: a synthetic patient and the MeasureReport it should produce. */
export interface TestCase {
  /** Scenario name from the upstream file name, for example `DENEXPass-HospiceDiagnosisOverlapsMP`. */
  name: string
  /** The Bundle to write, without licensed display text. */
  json: string
}

export interface TestDeck {
  cases: TestCase[]
  /** Every display removed, as "<system name> <code>", sorted and deduplicated. */
  removed: string[]
  /** True when upstream publishes separate resource files and they were put into Bundles here. */
  assembled: boolean
}

// The American Dental Association licenses the wording of CDT codes. TERMINOLOGY.md
// has no rule for CDT yet, so the importer leaves the wording out of the test cases.
const CDT = { name: 'CDT', match: /ada\.org\/cdt/i, displayAllowed: false }

/** Upstream also copies the wording into some case descriptions. Each becomes the code, such as "CPT 97804". */
function replaceWording(json: string, wording: Map<string, string>): string {
  for (const [text, label] of wording) {
    // A short text could match something unrelated. The shortest upstream wording has 15 characters.
    if (text.length < 10) throw new Error(`${label}: its display text is too short to replace safely`)
    const inJson = JSON.stringify(text).slice(1, -1).replace(/[.*+?^${}()|[\]\\]/g, '\\$&')
    json = json.replace(new RegExp(inJson, 'gi'), label)
  }
  return json
}

/** `CMS125FHIR-v0.4.000-DENEXPass-Hospice.json` to `DENEXPass-Hospice`. */
export function scenarioName(fileName: string): string {
  return fileName
    .replace(/\.json$/, '')
    .replace(/^.*?-v[\d.]+-/, '')
    .replace(/[^A-Za-z0-9._-]+/g, '_')
}

/** The name and id MADiE gives the case in each patient folder, from the deck's `.madie` file. Empty when there is none. */
async function madieCases(dir: string): Promise<Map<string, { name: string; id: string }>> {
  const text = await readFile(join(dir, '.madie'), 'utf8').catch(() => '[]')
  const cases = JSON.parse(text) as { patientId: string; testCaseId: string; series?: string; title: string }[]
  return new Map(cases.map((c) => [c.patientId, { name: scenarioName([c.series, c.title].filter(Boolean).join('-')), id: c.testCaseId }]))
}

/** The base upstream's own Bundles use. Without a fullUrl, a relative reference has no defined meaning in a Bundle. */
const BASE = 'https://madie.cms.gov'

/** One transaction Bundle from a case's separate resource files, in file name order. */
async function assemble(dir: string, files: string[], id: string): Promise<string> {
  const entry = []
  for (const file of files) {
    const resource = JSON.parse(await readFile(join(dir, file), 'utf8'))
    const url = `${resource.resourceType}/${resource.id}`
    entry.push({ fullUrl: `${BASE}/${url}`, resource, request: { method: 'PUT', url } })
  }
  return `${JSON.stringify({ resourceType: 'Bundle', id, type: 'transaction', entry }, null, 2)}\n`
}

/**
 * Reads a measure's upstream test deck: one directory per case, holding one
 * Bundle, sometimes beside separate copies of its resources that are not read.
 * A file is kept as upstream wrote it unless licensed display text was removed
 * from it. A newer deck has no Bundle and names its cases in `.madie`; there the
 * separate files are put into one. Sorted by name so the output is deterministic.
 */
export async function readTestDeck(root: string, measureName: string): Promise<TestDeck> {
  const decks = join(root, 'input', 'tests', 'measure')
  // One upstream folder puts the CMS number before the measure's name.
  const numbered = (await readdir(decks).catch(() => [] as string[])).filter((d) => d.replace(/^CMS\d+/, '') === measureName).sort()
  const dir = join(decks, numbered.includes(measureName) ? measureName : (numbered[0] ?? measureName))
  const entries = await readdir(dir, { withFileTypes: true }).catch(() => [])
  const cases: TestCase[] = []
  const removed = new Set<string>()
  const madie = await madieCases(dir)
  let assembled = false
  for (const entry of entries) {
    if (!entry.isDirectory()) continue
    let found = false
    const add = (name: string, raw: string): void => {
      const stripped = stripMeasureDisplays(raw, [CDT])
      for (const code of stripped.removed) removed.add(code)
      cases.push({ name, json: replaceWording(stripped.json, stripped.wording) })
      found = true
    }
    const files = (await readdir(join(dir, entry.name))).filter((f) => f.endsWith('.json')).sort()
    for (const file of files) {
      const raw = await readFile(join(dir, entry.name, file), 'utf8')
      if (JSON.parse(raw).resourceType !== 'Bundle') continue
      add(scenarioName(file), raw)
    }
    const named = madie.get(entry.name)
    if (!found && named) {
      add(named.name, await assemble(join(dir, entry.name), files, named.id))
      assembled = true
    }
    if (!found) throw new Error(`${measureName}: no Bundle in test case ${entry.name}`)
  }
  cases.sort((a, b) => (a.name < b.name ? -1 : a.name > b.name ? 1 : 0))
  // Compared without case, because two such names are one file on some systems.
  const seen = new Set<string>()
  for (const { name } of cases) {
    if (seen.has(name.toLowerCase())) throw new Error(`${measureName}: two test cases are both named ${name}`)
    seen.add(name.toLowerCase())
  }
  return { cases, removed: [...removed].sort(), assembled }
}
