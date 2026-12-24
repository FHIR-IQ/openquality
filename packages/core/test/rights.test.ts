import { mkdtemp, mkdir, rm, writeFile } from 'node:fs/promises'
import { tmpdir } from 'node:os'
import { join } from 'node:path'
import { afterEach, beforeEach, describe, expect, it } from 'vitest'
import { stringify } from 'yaml'
import { buildFhirPackage, buildPackageBundle, checkLicense, checkRights, parseManifest, validatePackage } from '../src/index.js'

const COPYRIGHT = 'Copyright 2025 Example Steward.\n\nFor noncommercial purposes. \n“HL7” is a mark.'
const DISCLAIMER = 'Commercial uses require a license agreement.'
const MEASURE = { resourceType: 'Measure', id: 'M', name: 'M', copyright: COPYRIGHT, disclaimer: DISCLAIMER }
const PATH = 'fhir/Measure-M.json'
const NOTICES = [
  { path: PATH, field: 'copyright', text: COPYRIGHT },
  { path: PATH, field: 'disclaimer', text: DISCLAIMER },
]
const PROVENANCE = {
  upstream: 'https://example.org/repo',
  ref: 'abc',
  retrieved: '2026-08-01',
  relationship: 'unmodified',
}
const RIGHTS = { upstreamLicense: 'CC0-1.0', statement: 'Unresolved.', notices: NOTICES }

function manifest(over: Record<string, unknown> = {}) {
  const parsed = parseManifest(
    stringify({
      id: 'a/b',
      version: '1.0.0',
      license: 'NOASSERTION',
      measure: { title: 'M' },
      dataModel: 'qi-core',
      artifacts: [{ path: PATH, type: 'fhir/Measure' }],
      provenance: PROVENANCE,
      rights: RIGHTS,
      ...over,
    }),
  )
  if (!parsed.ok) throw new Error(JSON.stringify(parsed.findings))
  return parsed.manifest
}
const files = (resource: unknown) => new Map([[PATH, JSON.stringify(resource)]])

describe('checkLicense with NOASSERTION', () => {
  it('is refused on its own, so a package cannot skip the allowlist', () => {
    expect(checkLicense('NOASSERTION')).toHaveLength(1)
    expect(checkLicense('NOASSERTION', manifest({ provenance: undefined }))).toHaveLength(1)
    expect(checkLicense('NOASSERTION', manifest({ rights: undefined }))).toHaveLength(1)
  })

  it('is accepted on redistributed content that carries a copyright notice', () => {
    expect(checkLicense('NOASSERTION', manifest())).toEqual([])
  })

  it('needs a copyright notice, not only a disclaimer', () => {
    const m = manifest({ rights: { ...RIGHTS, notices: [NOTICES[1]] } })
    expect(checkLicense('NOASSERTION', m)).toHaveLength(1)
  })
})

describe('checkRights', () => {
  it('accepts a manifest that carries every embedded notice verbatim', () => {
    expect(checkRights(manifest(), files(MEASURE))).toEqual([])
  })

  it.each(['copyright', 'disclaimer'])('reports a dropped %s', (field) => {
    const m = manifest({ rights: { ...RIGHTS, notices: NOTICES.filter((n) => n.field !== field) } })
    const findings = checkRights(m, files(MEASURE))
    expect(findings).toHaveLength(1)
    expect(findings[0]).toMatchObject({ check: 'manifest.rights', severity: 'error' })
    expect(findings[0]!.message).toContain(field)
  })

  it('reports a notice that was reworded, by one character', () => {
    const reworded = [{ ...NOTICES[0], text: COPYRIGHT.replace('2025', '2024') }, NOTICES[1]]
    expect(checkRights(manifest({ rights: { ...RIGHTS, notices: reworded } }), files(MEASURE)).length).toBeGreaterThan(0)
  })

  it('reports a notice no file carries', () => {
    const findings = checkRights(manifest(), files({ resourceType: 'Measure' }))
    expect(findings).toHaveLength(2)
  })

  it('refuses CC0-1.0 on redistributed content that carries a copyright notice', () => {
    const findings = checkRights(manifest({ license: 'CC0-1.0' }), files(MEASURE))
    expect(findings.map((f) => f.severity)).toEqual(['error'])
    expect(findings[0]!.message).toContain('CC0-1.0')
  })

  it('requires the statement and the upstream license beside NOASSERTION', () => {
    expect(checkRights(manifest({ rights: { notices: NOTICES } }), files(MEASURE))).toHaveLength(2)
  })

  it('only warns on original content, whose author wrote the notice', () => {
    const m = manifest({ license: 'MIT', provenance: undefined, rights: undefined })
    expect(checkRights(m, files(MEASURE)).map((f) => f.severity)).toEqual(['warning', 'warning'])
  })

  it('fails closed on a file it cannot parse that names a notice field', () => {
    const findings = checkRights(manifest({ rights: undefined, license: 'MIT' }), new Map([[PATH, '{"copyright": "x",,']]))
    expect(findings.map((f) => f.severity)).toEqual(['error'])
  })

  it('says nothing about a package with no notices', () => {
    const m = manifest({ license: 'CC0-1.0', rights: undefined })
    expect(checkRights(m, files({ resourceType: 'Measure' }))).toEqual([])
  })
})

describe('validatePackage', () => {
  let dir: string
  beforeEach(async () => {
    dir = await mkdtemp(join(tmpdir(), 'oq-rights-'))
    await mkdir(join(dir, 'fhir'))
    await writeFile(join(dir, PATH), JSON.stringify(MEASURE))
    await writeFile(join(dir, 'README.md'), '# M\n\n## Intent\n\nx\n\n## Known Limitations\n\nx\n\n## Provenance\n\nx\n')
  })
  afterEach(() => rm(dir, { recursive: true, force: true }))

  it('reaches Level 1 with the notices carried, and Level 0 when they are dropped', async () => {
    await writeFile(join(dir, 'openquality.yaml'), stringify(manifest()))
    const good = await validatePackage(dir)
    expect(good.report.checksRun).toContain('manifest.rights')
    expect(good.level).toBe(1)

    await writeFile(join(dir, 'openquality.yaml'), stringify(manifest({ license: 'CC0-1.0', rights: undefined })))
    const dropped = await validatePackage(dir)
    expect(dropped.level).toBe(0)
    expect(dropped.blockers.join(' ')).toContain('manifest.rights')
  })
})

describe('FHIR output', () => {
  const cql = [{ path: 'cql/M.cql', source: "library M version '1.0.0'\nusing QICore version '6.0.0'" }]
  const resources = [{ path: PATH, resource: MEASURE }]

  it('puts the notices on the collection and on the Library built from the package CQL', () => {
    const bundle = buildPackageBundle(manifest(), cql, resources) as any
    for (const entry of bundle.entry.slice(0, 2)) {
      expect(entry.resource.copyright).toContain(COPYRIGHT)
      expect(entry.resource.copyright).toContain(DISCLAIMER)
      expect(entry.resource.copyright).toContain(PATH)
    }
  })

  it('points package.json at a NOTICE file that holds them', () => {
    const out = buildFhirPackage(manifest(), cql, resources, { license: 'NOASSERTION' })
    const text = (path: string) => out.find((f) => f.path === path)!.content
    expect(JSON.parse(text('package/package.json')).license).toBe('SEE LICENSE IN NOTICE.txt')
    expect(text('package/NOTICE.txt')).toContain(COPYRIGHT)
    expect(text('package/NOTICE.txt')).toContain('Unresolved.')
  })

  it('adds nothing to a package that carries no notices', () => {
    const m = manifest({ license: 'MIT', rights: undefined })
    expect((buildPackageBundle(m, cql) as any).entry[0].resource.copyright).toBeUndefined()
    expect(buildFhirPackage(m, cql).some((f) => f.path.endsWith('NOTICE.txt'))).toBe(false)
  })
})
