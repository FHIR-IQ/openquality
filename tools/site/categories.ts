/** Sorts measures. The definitions are written out for readers in docs/guides/measure-categories.md. */
import { readFile } from 'node:fs/promises'
import { parse } from 'yaml'
import type { Facts } from './facts.js'

export const FACETS = {
  program: {
    title: 'Program',
    values: {
      medicare: 'Medicare', 'health-plans': 'Health plans', medicaid: 'Medicaid', aco: 'ACO',
      'value-based-care': 'Value-based care', 'pay-for-reporting': 'Pay for reporting',
    },
  },
  timing: { title: 'Timing', values: { prospective: 'Prospective', retrospective: 'Retrospective' } },
  enrollment: { title: 'Enrollment', values: { continuous: 'Continuous enrollment', 'not-continuous': 'No continuous enrollment' } },
  scoring: { title: 'Scoring', values: { proportion: 'Proportion', ratio: 'Ratio', 'continuous-variable': 'Continuous variable', cohort: 'Cohort' } },
  counts: { title: 'Counts', values: { patients: 'Patients', events: 'Stays, visits or records' } },
  runs: { title: 'Runs as', values: { cql: 'CQL', sql: 'SQL on FHIR' } },
} as const

export type Facet = keyof typeof FACETS
export interface Categories {
  values: Record<Facet, string[]>
  programs: { code: string; name: string }[]
  /** Programs that use another version of the same measure. */
  otherPrograms: { code: string; name: string }[]
  /** Why a value was set by hand, where it was. */
  notes: Partial<Record<Facet, string>>
}

interface Traits { timing: Record<string, Record<string, string>>; enrollment: Record<string, Record<string, string>> }
interface Family { code: string; name: string; family: string[] }

const yaml = async (path: string) => parse(await readFile(path, 'utf8'))

/** Finds a package in a `{ value: { slug: why } }` table. */
function curated(table: Record<string, Record<string, string>>, slug: string): { value: string; why: string } | undefined {
  for (const [value, slugs] of Object.entries(table)) if (slug in slugs) return { value, why: slugs[slug] }
  return undefined
}

export async function categorizer(): Promise<(facts: Facts) => Categories> {
  const traits = (await yaml('docs/guides/data/measure-traits.yaml')) as Traits
  const programs = await yaml('docs/guides/data/program-families.yaml')
  const families = new Map((programs.programs as Family[]).map((p) => [p.code, p]))
  const appPlus = new Set<string>((programs.appPlus.ecqms as { cmsId: string }[]).map((m) => m.cmsId.replace(/^CMS/, '')))
  const cmit = new Map((JSON.parse(await readFile('tools/inventory/cmit.json', 'utf8')) as { id: string; follows: string; variants: string[] }[]).map((m) => [m.id, m]))
  const byPackage = new Map<string, string[]>()
  for (const [id, dirs] of Object.entries((await yaml('tools/inventory/status.yaml')).packages as Record<string, string[]>)) {
    for (const dir of dirs) byPackage.set(`measures/${dir}`, [...(byPackage.get(`measures/${dir}`) ?? []), id])
  }

  return (facts) => {
    const identifiers = facts.manifest.measure?.identifiers ?? []
    const ids = new Set(byPackage.get(facts.dir))
    for (const identifier of identifiers) {
      const id = /^CMIT (\d{5})$/.exec(identifier)?.[1]
      if (id) ids.add(id)
    }
    // A measure can have several versions, each used by different programs. Only the one a package follows is its own.
    const codes = new Set<string>()
    const others = new Set<string>()
    for (const id of ids) {
      for (const variant of cmit.get(id)?.variants ?? []) {
        const [version, program] = [variant.slice(0, variant.indexOf(' ')), variant.slice(variant.indexOf(' ') + 1)]
        ;(version === cmit.get(id)!.follows ? codes : others).add(program)
      }
    }
    if (identifiers.some((i) => appPlus.has(/^CMS0*(\d+)/.exec(i)?.[1] ?? ''))) codes.add('APP-PLUS')
    const describe = (list: Set<string>) => [...list].sort().map((code) => {
      const family = families.get(code)
      if (!family) throw new Error(`docs/guides/data/program-families.yaml does not describe ${code}, used by ${facts.dir}`)
      return family
    })
    const listed = describe(codes)

    const basis = facts.groups[0]?.basis ?? ''
    const timing = curated(traits.timing, facts.slug)
    const enrollment = curated(traits.enrollment, facts.slug)
    if (!enrollment && facts.needs.some((n) => n.type === 'Coverage')) {
      throw new Error(`${facts.slug} reads Coverage. Say in docs/guides/data/measure-traits.yaml whether it requires continuous enrollment.`)
    }
    const measured = facts.groups.length > 0
    return {
      programs: listed.map(({ code, name }) => ({ code, name })),
      otherPrograms: describe(new Set([...others].filter((code) => !codes.has(code)))).map(({ code, name }) => ({ code, name })),
      values: {
        program: Object.keys(FACETS.program.values).filter((f) => listed.some((p) => p.family.includes(f))),
        timing: measured ? [timing?.value ?? (basis === 'boolean' ? 'prospective' : 'retrospective')] : [],
        enrollment: measured ? [enrollment?.value === 'continuous' ? 'continuous' : 'not-continuous'] : [],
        scoring: [...new Set(facts.groups.map((g) => g.scoring))].sort(),
        counts: measured ? [basis === 'boolean' ? 'patients' : 'events'] : [],
        runs: [...(facts.library && measured ? ['cql'] : []), ...(facts.sql.length ? ['sql'] : [])],
      },
      notes: { ...(timing ? { timing: timing.why } : {}), ...(enrollment ? { enrollment: enrollment.why } : {}) },
    }
  }
}
