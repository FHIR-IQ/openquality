/**
 * Builds the generated files of an authored measure package from two sources a
 * person writes: `tools/authored/<slug>.yaml` and the package's CQL.
 *
 *   node --import tsx tools/build-measure.ts <slug>... | --all
 *
 * Writes the FHIR Measure, openquality.yaml, README.md and one test Bundle per
 * case into measures/community/<slug>/. Edit the sources, never those files.
 */
import { mkdir, readFile, readdir, rm, writeFile } from 'node:fs/promises'
import { join } from 'node:path'
import { parse, stringify } from 'yaml'
import { expandClaims } from './claims.js'
import { findPackages, parseHeader, parseIncludes, parseManifest } from '../packages/core/src/index.js'

const SOURCES = 'tools/authored'
const OUT = 'measures/community'
const VSAC = 'http://cts.nlm.nih.gov/fhir/ValueSet/'
const POPULATIONS: Record<string, string> = {
  'initial-population': 'Initial Population',
  denominator: 'Denominator',
  'denominator-exclusion': 'Denominator Exclusion',
  numerator: 'Numerator',
  'numerator-exclusion': 'Numerator Exclusion',
  'denominator-exception': 'Denominator Exception',
  'measure-population': 'Measure Population',
  'measure-population-exclusion': 'Measure Population Exclusion',
  'measure-observation': 'Measure Observation',
}

interface Population { expression: string; description: string; aggregate?: string }
interface Group { description?: string; populations: Record<string, Population> }
interface Case {
  name: string
  description: string
  patient: Record<string, unknown>
  resources?: Record<string, unknown>[]
  expect: Record<string, number>[]
}
export interface MeasureSource {
  title: string
  cmitId: string
  identifiers?: string[]
  programs: string[]
  steward: string
  type: string
  improvementNotation: 'increase' | 'decrease'
  domain: string[]
  setting: string[]
  scoring: string
  basis: string
  period: { start: string; end: string }
  description: string
  rationale: string
  /** Who owns what, when the specification reserves rights. Goes into the manifest and the README. */
  rights?: string
  specification: { title: string; url: string; version: string; retrieved: string; access?: string }[]
  references?: { citation: string; url?: string }[]
  coverage: string
  decisions: string[]
  limitations: string[]
  dataNeeded: string[]
  valueSetNotes?: Record<string, string>
  groups: Group[]
  cases: Case[]
}

const coding = (system: string, code: string, display?: string) => ({ coding: [{ system, code, ...(display ? { display } : {}) }] })
const THO = 'http://terminology.hl7.org/CodeSystem/'
const CQFM = 'http://hl7.org/fhir/us/cqfmeasures/StructureDefinition/'
/** One line of prose from a YAML block. */
const line = (text: string) => text.trim().replace(/\s*\n\s*/g, ' ')

export function buildMeasure(slug: string, library: string, version: string, source: MeasureSource) {
  return {
    resourceType: 'Measure',
    id: library,
    url: `http://openquality.us/Measure/${library}`,
    version,
    name: library,
    title: source.title,
    status: 'draft',
    experimental: true,
    publisher: 'Open Quality contributors',
    description: line(source.description),
    effectivePeriod: source.period,
    library: [`http://openquality.us/Library/${library}`],
    rationale: line(source.rationale),
    relatedArtifact: [
      ...source.specification.map((s) => ({ type: 'derived-from', display: `${s.title}, ${s.version}`, url: s.url })),
      ...(source.references ?? []).map((r) => ({ type: 'citation', citation: line(r.citation), ...(r.url ? { url: r.url } : {}) })),
    ],
    group: source.groups.map((group, g) => ({
      id: `Group_${g + 1}`,
      extension: [
        { url: `${CQFM}cqfm-scoring`, valueCodeableConcept: coding(`${THO}measure-scoring`, source.scoring) },
        { url: `${CQFM}cqfm-populationBasis`, valueCode: source.basis },
        { url: `${CQFM}cqfm-type`, valueCodeableConcept: coding(`${THO}measure-type`, source.type) },
        { url: `${CQFM}cqfm-improvementNotation`, valueCodeableConcept: coding(`${THO}measure-improvement-notation`, source.improvementNotation) },
      ],
      ...(group.description ? { description: line(group.description) } : {}),
      population: Object.entries(group.populations).map(([code, population]) => {
        if (!POPULATIONS[code]) throw new Error(`${slug}: unknown population "${code}"`)
        const id = (c: string) => `${POPULATIONS[c].replaceAll(' ', '')}_${g + 1}`
        return {
          id: id(code),
          ...(code === 'measure-observation'
            ? { extension: [
                { url: `${CQFM}cqfm-aggregateMethod`, valueString: population.aggregate ?? 'Median' },
                { url: `${CQFM}cqfm-criteriaReference`, valueString: id('measure-population') },
              ] }
            : {}),
          code: coding(`${THO}measure-population`, code, POPULATIONS[code]),
          description: line(population.description),
          criteria: { language: 'text/cql-identifier', expression: population.expression },
        }
      }),
    })),
  }
}

/** The element that points at the patient, for the types whose element is not `subject`. */
const PATIENT_ELEMENT: Record<string, string> = {
  AllergyIntolerance: 'patient', Claim: 'patient', ClaimResponse: 'patient', Coverage: 'beneficiary', Device: 'patient',
  ExplanationOfBenefit: 'patient', FamilyMemberHistory: 'patient', Immunization: 'patient', Task: 'for',
  Location: '', Organization: '', Practitioner: '', PractitionerRole: '', Medication: '', Questionnaire: '',
}

const QICORE = 'http://hl7.org/fhir/us/qicore/StructureDefinition/qicore-'
/** Types with more than one QI-Core profile, where only the author knows which is meant. */
const SEVERAL_PROFILES = new Set(['Observation', 'Condition', 'ServiceRequest', 'MedicationRequest', 'Procedure', 'Immunization', 'Communication', 'DeviceRequest', 'MedicationAdministration', 'MedicationDispense', 'Task'])
const PLAIN_PROFILE = new Set(['Procedure', 'ServiceRequest', 'MedicationRequest', 'Immunization', 'Communication', 'DeviceRequest', 'MedicationAdministration', 'MedicationDispense', 'Task'])

/** An engine finds QI-Core resources by `meta.profile`, so every one must carry it. */
function withProfile(resource: Record<string, unknown>, testName: string): Record<string, unknown> {
  const meta = resource.meta as { profile?: string[] } | undefined
  if (meta?.profile?.length) return resource
  const type = String(resource.resourceType)
  // The negation profiles of these types set a status or doNotPerform; the plain one is the default.
  const negated = resource.doNotPerform === true || resource.status === 'not-done'
  if (SEVERAL_PROFILES.has(type) && (!PLAIN_PROFILE.has(type) || negated)) {
    throw new Error(`case "${testName}": give the ${type} a meta.profile, because QI-Core has several for it`)
  }
  return { ...resource, meta: { ...meta, profile: [`${QICORE}${type.toLowerCase()}`] } }
}

export function buildCase(library: string, source: MeasureSource, test: Case, qicore = false) {
  const patient = `${test.name}-patient`.toLowerCase()
  if (!/^[a-z0-9-]{1,64}$/.test(patient)) throw new Error(`case "${test.name}": use letters, digits and hyphens, at most 56 characters`)
  if (test.expect.length !== source.groups.length) throw new Error(`case "${test.name}": expect needs one entry per group`)
  const resources = (test.resources ?? []).flatMap(expandClaims).map((resource, i) => {
    const type = String(resource.resourceType)
    const element = PATIENT_ELEMENT[type] ?? 'subject'
    const { resourceType, id, ...rest } = resource
    return {
      resourceType, id: id ?? `${test.name.toLowerCase()}-${i + 1}`,
      ...(element && !(element in rest) ? { [element]: { reference: `Patient/${patient}` } } : {}),
      ...rest,
    }
  })
  const report = {
    resourceType: 'MeasureReport',
    id: `${test.name}-expected`.toLowerCase(),
    modifierExtension: [{ url: `${CQFM}cqfm-isTestCase`, valueBoolean: true }],
    extension: [{ url: `${CQFM}cqfm-testCaseDescription`, valueMarkdown: line(test.description) }],
    status: 'complete',
    type: 'individual',
    measure: `http://openquality.us/Measure/${library}`,
    subject: { reference: `Patient/${patient}` },
    period: source.period,
    group: source.groups.map((group, g) => {
      for (const code of Object.keys(test.expect[g])) if (!group.populations[code]) throw new Error(`case "${test.name}": group ${g + 1} has no "${code}"`)
      return {
        population: Object.keys(group.populations).filter((c) => c !== 'measure-observation').map((code) => ({
          code: coding(`${THO}measure-population`, code, POPULATIONS[code]),
          count: test.expect[g][code] ?? 0,
        })),
      }
    }),
  }
  return {
    resourceType: 'Bundle',
    type: 'collection',
    entry: [{ resourceType: 'Patient', id: patient, ...test.patient }, ...resources].map((r) => (qicore ? withProfile(r, test.name) : r)).concat(report).map((resource) => ({ resource })),
  }
}

const list = (items: string[]) => items.map((item) => `- ${line(item)}`).join('\n')

function readme(source: MeasureSource, library: string, valueSets: { name: string; url: string }[], hasSql: boolean): string {
  const vsac = (url: string) => `https://vsac.nlm.nih.gov/valueset/${url.slice(VSAC.length)}/expansion`
  return `# ${source.title}

> Draft written by AI agents from the public specification named below, and reviewed by AI agents.
> No clinician and no measure steward has reviewed it. Do not use it for reporting or for care.

## Intent

${line(source.description)}

CMS programs that list this measure: ${source.programs.join(', ')}. CMS Measures Inventory Tool (CMIT) measure ID ${source.cmitId}. Steward: ${source.steward}.
The steward did not write, review or endorse this package.

### Why it is measured

${line(source.rationale)}

### What this package computes

${line(source.coverage)}

## How the specification was read

${list(source.decisions)}

## Data needed

${list(source.dataNeeded)}

## Terminology

${valueSets.length === 0 ? 'The logic names codes directly and uses no value set.' : `Value sets are referenced, not included. Expanding them needs a free UMLS account.

${valueSets.map((v) => `- [${v.name}](${v.url.startsWith(VSAC) ? vsac(v.url) : v.url})${source.valueSetNotes?.[v.name] ? `: ${line(source.valueSetNotes[v.name])}` : ''}`).join('\n')}`}

## Run it

\`pnpm oq test\` on this directory translates \`cql/${library}.cql\` and runs the ${source.cases.length} synthetic
cases in \`tests/\`. See [Running measures](../../../docs/running-measures.md).
${hasSql ? `
The same logic is written a second time as SQL on FHIR: views in \`views/\` turn FHIR resources into
tables, and the query in \`sql/\` returns one row per patient. \`pnpm oq test-sql\` on this directory runs
it over the same cases in DuckDB and in PostgreSQL.
` : ''}
## Known Limitations

${list(source.limitations)}
${source.rights ? `
## Rights

${line(source.rights)}
` : ''}
## Provenance

Original CQL and synthetic test cases. The measure definition comes from:

${source.specification.map((s) => `- [${s.title}](${s.url}), ${s.version}, retrieved ${s.retrieved}${s.access ? `. ${line(s.access)}` : ''}`).join('\n')}
${source.references?.length ? `\nEvidence cited by the specification:\n\n${source.references.map((r) => `- ${r.url ? `[${line(r.citation)}](${r.url})` : line(r.citation)}`).join('\n')}\n` : ''}`
}

/** The version of every library package in the corpus, by CQL library name. */
async function libraryPackages(): Promise<Map<string, { id: string; version: string }>> {
  const found = new Map<string, { id: string; version: string }>()
  // A library written here wins over an imported one of the same name.
  for (const root of ['measures/cms-fhir-2026', OUT]) {
    for (const dir of await findPackages(root)) {
      const parsed = parseManifest(await readFile(join(dir, 'openquality.yaml'), 'utf8'))
      if (parsed.ok && parsed.manifest.library?.name) found.set(parsed.manifest.library.name, { id: parsed.manifest.id, version: parsed.manifest.version })
    }
  }
  return found
}

/** The SQL on FHIR version of the logic, when the package has one. */
async function sqlArtifacts(dir: string): Promise<{ path: string; type: string; dialect?: string }[]> {
  const named = async (folder: string, extension: string) =>
    (await readdir(join(dir, folder)).catch(() => [] as string[])).filter((f) => f.endsWith(extension)).sort().map((f) => `${folder}/${f}`)
  return [
    ...(await named('sql', '.sql')).map((path) => ({ path, type: 'sql', dialect: 'postgresql' })),
    ...(await named('views', '.json')).map((path) => ({ path, type: 'sql-on-fhir/ViewDefinition' })),
  ]
}

async function build(slug: string, libraries: Map<string, { id: string; version: string }>): Promise<void> {
  const source = parse(await readFile(join(SOURCES, `${slug}.yaml`), 'utf8')) as MeasureSource
  const dir = join(OUT, slug)
  const files = (await readdir(join(dir, 'cql'))).filter((f) => f.endsWith('.cql'))
  if (files.length !== 1) throw new Error(`${slug}: expected one CQL file, found ${files.length}`)
  const cql = await readFile(join(dir, 'cql', files[0]), 'utf8')
  const header = parseHeader(cql)
  if (!header || `${header.name}.cql` !== files[0]) throw new Error(`${slug}: the CQL file name must match its library name`)
  const valueSets = [...cql.matchAll(/^valueset "([^"]+)": '([^']+)'/gm)].map(([, name, url]) => ({ name, url }))
  const dependencies = parseIncludes(cql).map((include) => {
    const found = libraries.get(include.library)
    if (!found) throw new Error(`${slug}: no library package provides ${include.library}`)
    return found
  })
  const manifest = {
    id: `community/${slug}`,
    version: header.version,
    license: 'CC0-1.0',
    ...(source.rights ? { rights: { statement: line(source.rights) } } : {}),
    measurementPeriod: Number(source.period.end.slice(0, 4)),
    measure: {
      title: source.title,
      steward: source.steward,
      identifiers: [`CMIT ${source.cmitId}`, ...(source.identifiers ?? [])],
      type: source.type,
      improvementNotation: source.improvementNotation,
      domain: source.domain,
      setting: source.setting,
    },
    dataModel: /^using QICore\b/m.test(cql) ? 'qi-core' : 'fhir-r4',
    artifacts: [
      { path: `fhir/Measure-${header.name}.json`, type: 'fhir/Measure' },
      { path: `cql/${header.name}.cql`, type: 'cql' },
      ...(await sqlArtifacts(dir)),
    ],
    ...(dependencies.length ? { dependencies } : {}),
    valueSets: valueSets.map(({ url }) => ({ ...(url.startsWith(VSAC) ? { oid: url.slice(VSAC.length) } : {}), url, source: 'vsac' })),
  }
  for (const generated of ['fhir', 'tests']) {
    await rm(join(dir, generated), { recursive: true, force: true })
    await mkdir(join(dir, generated), { recursive: true })
  }
  await writeFile(join(dir, 'openquality.yaml'), stringify(manifest, { lineWidth: 0 }))
  await writeFile(join(dir, 'README.md'), readme(source, header.name, valueSets, manifest.artifacts.some((a) => a.type === 'sql')))
  await writeFile(join(dir, 'fhir', `Measure-${header.name}.json`), `${JSON.stringify(buildMeasure(slug, header.name, header.version, source), null, 2)}\n`)
  const names = new Set(source.cases.map((c) => c.name.toLowerCase()))
  if (names.size !== source.cases.length) throw new Error(`${slug}: case names must be unique`)
  for (const test of source.cases) {
    await writeFile(join(dir, 'tests', `${test.name}.json`), `${JSON.stringify(buildCase(header.name, source, test, manifest.dataModel === 'qi-core'))}\n`)
  }
  console.log(`${slug}: ${source.cases.length} cases, ${valueSets.length} value sets`)
}

const args = process.argv.slice(2)
if (args.length) {
  const slugs = args[0] === '--all'
    ? (await readdir(SOURCES)).filter((f) => f.endsWith('.yaml')).sort().map((f) => f.replace(/\.yaml$/, ''))
    : args
  const libraries = await libraryPackages()
  for (const slug of slugs) await build(slug, libraries)
}
