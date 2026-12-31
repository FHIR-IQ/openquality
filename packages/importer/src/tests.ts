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

/**
 * Reads a measure's upstream test deck. Each case directory holds exactly one
 * Bundle; some also repeat its resources as separate files, which are the same
 * content and are not read. Sorted by name so the output is deterministic.
 */
export async function readTestDeck(root: string, measureName: string): Promise<TestDeck> {
  const dir = join(root, 'input', 'tests', 'measure', measureName)
  const entries = await readdir(dir, { withFileTypes: true }).catch(() => [])
  const cases: TestCase[] = []
  const removed = new Set<string>()
  for (const entry of entries) {
    if (!entry.isDirectory()) continue
    for (const file of await readdir(join(dir, entry.name))) {
      if (!file.endsWith('.json')) continue
      const raw = await readFile(join(dir, entry.name, file), 'utf8')
      if ((JSON.parse(raw) as { resourceType?: string }).resourceType !== 'Bundle') continue
      const stripped = stripMeasureDisplays(raw)
      for (const code of stripped.removed) removed.add(code)
      cases.push({ name: scenarioName(file), json: `${JSON.stringify(JSON.parse(stripped.json))}\n` })
    }
  }
  cases.sort((a, b) => (a.name < b.name ? -1 : a.name > b.name ? 1 : 0))
  const repeated = cases.find((c, i) => i > 0 && cases[i - 1].name === c.name)
  if (repeated) throw new Error(`${measureName}: two test cases are both named ${repeated.name}`)
  return { cases, removed: [...removed].sort() }
}
