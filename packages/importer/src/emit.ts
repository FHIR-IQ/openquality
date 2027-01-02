import { NOASSERTION, type RightsNotice } from '@openquality/core'
import { stringify } from 'yaml'
import type { CqlValueSet } from './cql.js'
import type { Collection } from './collections.js'

export interface PlanProvenance {
  upstream: string
  ref: string
  /** The upstream Measure's version, as it is written there. */
  version?: string
  retrieved: string
  relationship: 'unmodified' | 'derived'
  modifications?: string[]
}

export interface PackageRef {
  id: string
  version: string
}

export interface PackagePlan {
  collection: Collection
  id: string
  version: string
  slug: string
  title: string
  description?: string
  steward?: string
  identifiers: string[]
  measurementPeriod?: number
  dataModel: string
  cqlFileName: string
  /**
   * The FHIR Measure resource written into the package, as `fhir/<name>.json`.
   * Without it a package carries the logic but not the measure: nothing states
   * the populations, the scoring, or the canonical identity, so no evaluator
   * can run it. It is also what the Shareable Measure Repository role in
   * CQFMeasures expects a repository to represent.
   */
  measureFileName: string
  /**
   * The shared library packages this measure's CQL includes directly. The
   * libraries are published once as their own packages rather than copied into
   * every measure, and resolved transitively by whatever reads the package.
   */
  dependencies: PackageRef[]
  valueSets: CqlValueSet[]
  /** The Measure resource's own copyright and disclaimer text, verbatim. */
  notices: RightsNotice[]
  /** The upstream test cases written to `tests/`, and the licensed displays removed from them. */
  tests?: { cases: number; removed: string[]; assembled: boolean }
  provenance: PlanProvenance
}

/** The licence each upstream repository is offered under. */
const UPSTREAM_LICENSE = 'CC0-1.0'

/**
 * Says what is known and what is not, and takes no position. The upstream
 * repository's licence and the notice inside a file are both facts; which one
 * governs is a question this project cannot answer for a reader.
 */
const RIGHTS_STATEMENT =
  `The upstream repository is offered under ${UPSTREAM_LICENSE}. The Measure resource in this package ` +
  'carries its own copyright and disclaimer text, reproduced verbatim with this statement. Which of these ' +
  'governs the measure content is unresolved, and Open Quality takes no position on it. Read the notice ' +
  'before you reuse this package.'

/**
 * A package whose files carry a copyright notice asserts no licence of its own.
 * One whose files carry none keeps the upstream licence.
 */
function licenseFor(notices: RightsNotice[]): string {
  return notices.some((n) => n.field === 'copyright') ? NOASSERTION : UPSTREAM_LICENSE
}

function valueSetsFor(input: CqlValueSet[]): Record<string, unknown>[] {
  // Only value sets that resolved to an OID or a URL are emitted. The core
  // check rejects an entry with neither, and a value set the parser could not
  // resolve is a skip condition rather than something to emit half of.
  //
  // Deduplicated because CQL legitimately declares one value set under two
  // names, and the manifest lists value sets rather than the names logic gives
  // them. CMS1028 declares 2.16.840.1.113762.1.4.1029.302 as both
  // "Placenta Accreta" and "Placental Accreta Spectrum", which put the same OID
  // in that manifest twice.
  //
  // The key is the oid and url together, not the oid alone. Two entries sharing
  // an OID but disagreeing on its URL are contradictory rather than redundant,
  // and collapsing them here would hide a real problem from the validator that
  // exists to report it.
  const seen = new Set<string>()
  return input
    .filter((v) => v.oid || v.url)
    .filter((v) => {
      const key = `${v.oid ?? ''}|${v.url ?? ''}`
      if (seen.has(key)) return false
      seen.add(key)
      return true
    })
    .map((v) => {
      const entry: Record<string, unknown> = {}
      if (v.oid) entry.oid = v.oid
      if (v.url) entry.url = v.url
      entry.source = 'vsac'
      return entry
    })
}

function provenanceFor(p: PlanProvenance): Record<string, unknown> {
  const provenance: Record<string, unknown> = {
    upstream: p.upstream,
    ref: p.ref,
    ...(p.version ? { version: p.version } : {}),
    retrieved: p.retrieved,
    relationship: p.relationship,
  }
  if (p.modifications?.length) provenance.modifications = p.modifications
  return provenance
}

export function emitManifest(plan: PackagePlan): string {
  const manifest: Record<string, unknown> = {
    id: plan.id,
    version: plan.version,
    license: licenseFor(plan.notices),
  }
  if (plan.notices.length > 0) {
    manifest.rights = {
      upstreamLicense: UPSTREAM_LICENSE,
      statement: RIGHTS_STATEMENT,
      notices: plan.notices,
    }
  }
  if (plan.measurementPeriod) manifest.measurementPeriod = plan.measurementPeriod

  const measure: Record<string, unknown> = { title: plan.title }
  if (plan.steward) measure.steward = plan.steward
  if (plan.identifiers.length > 0) measure.identifiers = plan.identifiers
  manifest.measure = measure

  manifest.dataModel = plan.dataModel

  // The Measure and its own CQL. Shared libraries are dependencies, published
  // once each as library packages, not copied in: a copy in every measure meant
  // a fix had to be made up to 52 times, and nothing said whether all were made.
  manifest.artifacts = [
    { path: `fhir/${plan.measureFileName}`, type: 'fhir/Measure' },
    { path: `cql/${plan.cqlFileName}`, type: 'cql' },
  ]
  if (plan.dependencies.length > 0) manifest.dependencies = plan.dependencies

  const valueSets = valueSetsFor(plan.valueSets)
  if (valueSets.length > 0) manifest.valueSets = valueSets

  manifest.provenance = provenanceFor(plan.provenance)

  return stringify(manifest, { lineWidth: 0 })
}

/** What was done to the upstream test cases, in a reader's words. */
function changesToTests({ removed, assembled }: NonNullable<PackagePlan['tests']>): string[] {
  const wording = `Licensed display text was removed, or replaced by the code, for: ${removed.join(', ')}.`
  if (assembled) {
    return [
      'Upstream publishes each resource as its own file. The importer put those of each case into one Bundle,',
      'where a number such as `1.0` reads `1`.',
      ...(removed.length > 0 ? [wording] : []),
    ]
  }
  if (removed.length === 0) return ['They are as published.']
  return [`${wording} The files that held it`, 'were rewritten, so a number such as `1.0` reads `1` in them. The others are as published.']
}

export function emitReadme(plan: PackagePlan): string {
  const lines: string[] = [`# ${plan.title}`, '']
  if (plan.collection.notice) {
    lines.push(...plan.collection.notice, `The Measure resource gives ${plan.measurementPeriod ?? 'no year'} as its measurement period.`, '')
  }

  lines.push('## Intent', '')
  lines.push(plan.description ?? plan.title, '')

  if (plan.tests && plan.tests.cases > 0) {
    lines.push('## Test Cases', '')
    lines.push(
      `\`tests/\` holds the ${plan.tests.cases} synthetic test cases upstream publishes for this measure. Each file`,
      'is a FHIR Bundle with one patient and the result upstream expects, as a MeasureReport.',
      ...changesToTests(plan.tests),
      '',
      'Run them with `pnpm oq test <this directory>`. Value set expansions are not in this',
      'repository; [`docs/running-measures.md`](../../../docs/running-measures.md) says how to get them.',
      '',
    )
  }

  lines.push('## Known Limitations', '')
  lines.push(
    'This file is generated, and known issues are not copied into it. See',
    `[what implementers recorded about this measure](https://openquality.us/library#${plan.id}),`,
    'and the entries under `corpus/` and `cql/` in [`knowledge/`](../../../knowledge/), which cover',
    'more than one measure. Some of those name the measures they affect. If you find nothing,',
    'nothing has been recorded here. It does not mean that there are no problems.',
    '',
    'If you have implemented this measure and hit something a future implementer',
    'should know, that is the most useful contribution you can make here. File it',
    'in [`knowledge/`](../../../knowledge/). It needs a GitHub account and nothing else.',
    '',
  )

  lines.push('## Provenance', '')
  lines.push(
    `Redistributed from [${plan.provenance.upstream}](${plan.provenance.upstream}) at commit`,
    `\`${plan.provenance.ref}\`, retrieved ${plan.provenance.retrieved}.`,
    '',
  )

  if (plan.provenance.relationship === 'derived' && plan.provenance.modifications?.length) {
    lines.push('Modified from the upstream content:', '')
    for (const modification of plan.provenance.modifications) lines.push(`- ${modification}`)
    lines.push('')
  } else {
    lines.push('Redistributed unmodified.', '')
  }

  if (plan.steward) {
    lines.push(
      `Measure steward: ${plan.steward}. The steward is not the publisher of this`,
      'package, and Open Quality is not a measure steward. See',
      `[\`${plan.collection.dir}/README.md\`](../README.md) for what the steward line means`,
      'on this collection.',
      '',
    )
  }

  lines.push(...plan.collection.status, '')

  lines.push('## Rights', '')
  if (plan.notices.length > 0) {
    lines.push(RIGHTS_STATEMENT, '')
    for (const notice of plan.notices) {
      lines.push(`From \`${notice.path}\`, element \`${notice.field}\`:`, '', '```text', notice.text ?? '', '```', '')
    }
  } else {
    lines.push(`Redistributed under ${UPSTREAM_LICENSE}, the licence of the upstream repository.`, '')
  }

  return lines.join('\n')
}

/** One shared CQL library, published as its own package for measures to depend on. */
export interface LibraryPlan {
  collection: Collection
  id: string
  version: string
  slug: string
  /** The CQL library name, as `include` statements use it. */
  name: string
  /** The CQL header version exactly, which is what an include resolves against. */
  cqlVersion: string
  dataModel: string
  cqlFileName: string
  valueSets: CqlValueSet[]
  dependencies: PackageRef[]
  /** Ids of the measure packages that reach this library, directly or not. */
  includedBy: string[]
  provenance: PlanProvenance
}

export function emitLibraryManifest(plan: LibraryPlan): string {
  const manifest: Record<string, unknown> = {
    id: plan.id,
    version: plan.version,
    license: UPSTREAM_LICENSE,
    library: { name: plan.name, version: plan.cqlVersion },
    dataModel: plan.dataModel,
    artifacts: [{ path: `cql/${plan.cqlFileName}`, type: 'cql' }],
  }
  if (plan.dependencies.length > 0) manifest.dependencies = plan.dependencies
  const valueSets = valueSetsFor(plan.valueSets)
  if (valueSets.length > 0) manifest.valueSets = valueSets
  manifest.provenance = provenanceFor(plan.provenance)
  return stringify(manifest, { lineWidth: 0 })
}

export function emitLibraryReadme(plan: LibraryPlan): string {
  const lines: string[] = [`# ${plan.name}`, '']
  if (plan.collection.notice) lines.push(...plan.collection.notice, '')

  lines.push('## Intent', '')
  lines.push(
    `Shared CQL library ${plan.name} version '${plan.cqlVersion}', published once so that`,
    'measures depend on it instead of each carrying a copy. Included by these measure',
    'packages in this collection, directly or through another library:',
    '',
  )
  for (const id of [...plan.includedBy].sort()) lines.push(`- \`${id}\``)
  lines.push('')

  lines.push('## Known Limitations', '')
  lines.push(
    'This file is generated, and known issues are not copied into it. Look in',
    '[`knowledge/`](../../../knowledge/) for entries that name this library or a measure',
    'that uses it. If you have found something a future implementer should know, file it there.',
    '',
  )

  lines.push('## Provenance', '')
  lines.push(
    `Redistributed from [${plan.provenance.upstream}](${plan.provenance.upstream}) at commit`,
    `\`${plan.provenance.ref}\`, retrieved ${plan.provenance.retrieved}, under ${UPSTREAM_LICENSE}.`,
    '',
  )
  if (plan.provenance.relationship === 'derived' && plan.provenance.modifications?.length) {
    lines.push('Modified from the upstream content:', '')
    for (const modification of plan.provenance.modifications) lines.push(`- ${modification}`)
    lines.push('')
  } else {
    lines.push('Redistributed unmodified.', '')
  }

  return lines.join('\n')
}
