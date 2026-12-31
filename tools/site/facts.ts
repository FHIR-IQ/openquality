/** What a measure page says about one package, read from the package's own files. */
import { readFile, readdir } from 'node:fs/promises'
import { join } from 'node:path'
import { parseHeader, parseManifest, resolveDependencies, type CorpusPackage, type Manifest } from '@openquality/core'
import { cptNames, nameCptByNumber, reach, readLibrary, withoutCptNames, type Library, type Need } from './logic.js'

export interface Population { code: string; label: string; expression: string; description: string; cases: number; stated: boolean }
export interface Group { description: string; scoring: string; basis: string; populations: Population[] }
export interface TestCase { name: string; description: string; counts: (number | undefined)[][] }

export interface Facts {
  dir: string
  slug: string
  manifest: Manifest
  title: string
  description: string
  groups: Group[]
  cases: TestCase[]
  library?: Library
  libraries: Map<string, Library>
  needs: (Need & { url: string })[]
  sql: string[]
  /** The README says AI agents wrote the package. */
  byAgents: boolean
  /** What the README says the package computes and leaves out, such as risk adjustment. Empty when it does not say. */
  computes: string
}

type Json = Record<string, any>
const LABELS: Record<string, string> = {
  'initial-population': 'Initial population', denominator: 'Denominator', 'denominator-exclusion': 'Denominator exclusion',
  'denominator-exception': 'Denominator exception', numerator: 'Numerator', 'numerator-exclusion': 'Numerator exclusion',
  'measure-population': 'Measure population', 'measure-population-exclusion': 'Measure population exclusion', 'measure-observation': 'Measure observation',
}

const extensions = (node: Json, name: string): Json[] => (node.extension ?? []).filter((e: Json) => String(e.url).endsWith(`/cqfm-${name}`))
const code = (concept: Json | undefined): string => concept?.coding?.[0]?.code ?? ''
/** Set on the measure, or on each group. The group wins. */
const setting = (measure: Json, group: Json, name: string): string => {
  const found = extensions(group, name)[0] ?? extensions(measure, name)[0]
  return found?.valueCode ?? code(found?.valueCodeableConcept)
}

/** Every CPT code name in the corpus. A test case can repeat one that its own package does not declare. */
export async function corpusCptNames(corpus: Map<string, CorpusPackage>): Promise<Map<string, string>> {
  const names = new Map<string, string>()
  for (const { dir } of corpus.values()) {
    for (const file of await readdir(join(dir, 'cql')).catch(() => [] as string[])) {
      if (file.endsWith('.cql')) for (const [name, number] of cptNames(await readFile(join(dir, 'cql', file), 'utf8'))) names.set(name, number)
    }
  }
  return names
}

export async function readFacts(dir: string, corpus: Map<string, CorpusPackage>, cpt = new Map<string, string>()): Promise<Facts | undefined> {
  const parsed = parseManifest(await readFile(join(dir, 'openquality.yaml'), 'utf8'))
  if (!parsed.ok || parsed.manifest.library) return undefined
  const { manifest } = parsed
  const measurePath = manifest.artifacts.find((a) => a.type === 'fhir/Measure')?.path
  const cqlPath = manifest.artifacts.find((a) => a.type === 'cql')?.path
  const measure: Json = measurePath ? JSON.parse(await readFile(join(dir, measurePath), 'utf8')) : {}

  const libraries = new Map<string, Library>()
  const { resolved } = resolveDependencies(manifest, (id, version) => corpus.get(`${id}@${version}`))
  for (const from of [...resolved.map((r) => r.dir), dir]) {
    for (const file of (await readdir(join(from, 'cql')).catch(() => [] as string[])).sort()) {
      if (!file.endsWith('.cql')) continue
      const text = nameCptByNumber(await readFile(join(from, 'cql', file), 'utf8'))
      const header = parseHeader(text)
      if (header) libraries.set(header.name, readLibrary(header.name, text))
    }
  }
  const cql = cqlPath ? await readFile(join(dir, cqlPath), 'utf8') : undefined
  const library = libraries.get((cql && parseHeader(cql)?.name) || '')

  const groups: Group[] = (measure.group ?? []).map((g: Json) => ({
    description: g.description ?? '',
    scoring: setting(measure, g, 'scoring') || code(measure.scoring),
    basis: setting(measure, g, 'populationBasis'),
    populations: (g.population ?? []).map((p: Json) => ({
      code: code(p.code), label: LABELS[code(p.code)] ?? code(p.code), expression: p.criteria?.expression ?? '', description: p.description ?? '', cases: 0, stated: false,
    })),
  }))

  const cases: TestCase[] = []
  for (const file of (await readdir(join(dir, 'tests')).catch(() => [] as string[])).filter((f) => f.endsWith('.json')).sort()) {
    const bundle: Json = JSON.parse(await readFile(join(dir, 'tests', file), 'utf8'))
    const report: Json | undefined = (bundle.entry ?? []).map((e: Json) => e.resource).find((r: Json) => r?.resourceType === 'MeasureReport')
    if (!report) continue
    // Matched by code and position, because a group can hold two populations of one kind.
    const counts = groups.map((group, g) => {
      const taken = new Map<string, number>()
      return group.populations.map((population) => {
        const nth = taken.get(population.code) ?? 0
        taken.set(population.code, nth + 1)
        const same = (report.group?.[g]?.population ?? []).filter((p: Json) => code(p.code) === population.code)
        return same[nth]?.count as number | undefined
      })
    })
    counts.forEach((row, g) => row.forEach((n, p) => {
      const population = groups[g].populations[p]
      if (n !== undefined) population.stated = true
      if (n) population.cases++
    }))
    cases.push({ name: file.replace(/\.json$/, ''), description: withoutCptNames(String(extensions(report, 'testCaseDescription')[0]?.valueMarkdown ?? ''), cpt), counts })
  }

  const needs = new Map<string, Need & { url: string }>()
  if (library) for (const g of groups) for (const p of g.populations) for (const n of reach(p.expression, library, libraries).needs) needs.set(`${n.type}|${n.filter}`, n)
  const paths = manifest.artifacts.map((a) => a.path)
  const readme = await readFile(join(dir, 'README.md'), 'utf8').catch(() => '')
  return {
    dir, slug: dir.split('/').pop()!, manifest, title: manifest.measure?.title ?? dir, groups, cases, library, libraries,
    description: measure.description ?? '',
    needs: [...needs.values()].sort((a, b) => a.type.localeCompare(b.type) || a.filter.localeCompare(b.filter)),
    byAgents: readme.includes('written by AI agents'),
    computes: withoutCptNames(/^### What this package computes\n+([\s\S]*?)(?=\n#|$(?![\s\S]))/m.exec(readme)?.[1].trim() ?? '', cpt),
    sql: paths.filter((p) => p.endsWith('.sql')).sort(),
  }
}
