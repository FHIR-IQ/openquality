import { mkdir, mkdtemp, readFile, rename, writeFile } from 'node:fs/promises'
import { tmpdir } from 'node:os'
import { join } from 'node:path'
import { afterEach, beforeEach, describe, expect, it, vi } from 'vitest'
import { valueSetsFor } from '@openquality/runner'
import { runValueSets } from '../src/commands/valuesets.js'

const url = (n: number) => `http://cts.nlm.nih.gov/fhir/ValueSet/1.2.${n}`
let root: string
let lines: string[]
const write = (line: string) => void lines.push(line)

async function pkg(name: string, cql: string, extra = ''): Promise<void> {
  const dir = join(root, name)
  await mkdir(join(dir, 'cql'), { recursive: true })
  await writeFile(join(dir, 'openquality.yaml'), `id: x/${name}\nversion: 1.0.0\nlicense: MIT\nartifacts:\n  - path: cql/a.cql\n    type: cql\n${extra}`)
  await writeFile(join(dir, 'cql', 'a.cql'), cql)
}

const run = (...roots: string[]) => runValueSets(roots, { corpus: [root], out: join(root, 'store') }, write)

beforeEach(async () => {
  vi.stubEnv('UMLS_API_KEY', '')
  root = await mkdtemp(join(tmpdir(), 'oq-vs-'))
  lines = []
  await pkg('m', "library M version '1.0.0'\ninclude L version '1.0.0'", `valueSets:\n  - url: ${url(1)}\n    source: vsac\ndependencies:\n  - id: x/l\n    version: 1.0.0\n`)
  await pkg('l', `library L version '1.0.0'\nvalueset "Two": '${url(2)}'`)
})

afterEach(() => vi.unstubAllGlobals())

describe('runValueSets', () => {
  it('reads a package given directly, follows its dependencies, and names what is missing', async () => {
    expect(await run(join(root, 'm'))).toBe(1)
    expect(lines.slice(0, 3)).toEqual([`0 of 2 needed value sets are in ${join(root, 'store')}`, `  missing: ${url(1)}`, `  missing: ${url(2)}`])
  })

  it('succeeds when every one is there', async () => {
    await mkdir(join(root, 'store'))
    for (const n of [1, 2]) await writeFile(join(root, 'store', `1.2.${n}.json`), JSON.stringify({ resourceType: 'ValueSet', url: url(n), expansion: { contains: [{ code: 'a' }] } }))
    expect(await run(root)).toBe(0)
    expect(lines).toEqual([`2 of 2 needed value sets are in ${join(root, 'store')}`])
  })

  it('fails when an argument holds no package, or a dependency is not found', async () => {
    expect(await run(join(root, 'nowhere'))).toBe(1)
    expect(lines.join()).toContain('is not a package and holds none')
    await pkg('n', "library N version '1.0.0'", 'dependencies:\n  - id: x/gone\n    version: 1.0.0\n')
    expect(await run(join(root, 'n'))).toBe(1)
    expect(lines.join()).toContain('x/gone 1.0.0')
  })

  it.each(["include Gone version '1.0.0'", "  include Gone version '1.0.0'", 'include Gone'])('fails, but still handles the rest, when no dependency provides the library of: %s', async (include) => {
    await pkg('q', `library Q version '1.0.0'\n${include}`)
    await mkdir(join(root, 'store'))
    await writeFile(join(root, 'store', '1.2.2.json'), JSON.stringify({ resourceType: 'ValueSet', url: url(2), expansion: { contains: [{ code: 'a' }] } }))
    expect(await run(join(root, 'q'), join(root, 'l'))).toBe(1)
    expect(lines).toEqual([
      `${join(root, 'q')}: it includes Gone, which none of its dependencies provides, so its list of value sets may not be complete`,
      `1 of 1 needed value sets are in ${join(root, 'store')}`,
    ])
  })

  it.each(['library L', "library a.L version '1.0.0'"])('fails and names the file, in a package or its dependency, when it cannot read: %s', async (header) => {
    await pkg('l', `${header}\nvalueset "Two": '${url(2)}'`)
    for (const name of ['l', 'm']) {
      lines = []
      expect(await run(join(root, name))).toBe(1)
      expect(lines[0]).toBe(`${join(root, name)}: oq cannot read a library name and version in ${join(root, 'l', 'cql', 'a.cql')}, so its list of value sets may not be complete`)
    }
    // The sets that are known are still handled.
    expect(lines).toContain(`  missing: ${url(1)}`)
  })

  it('reads CQL that the manifest lists outside cql/, in a package or its dependency', async () => {
    for (const name of ['l', 'm']) {
      await rename(join(root, name, 'cql', 'a.cql'), join(root, name, 'a.cql'))
      const manifest = join(root, name, 'openquality.yaml')
      await writeFile(manifest, (await readFile(manifest, 'utf8')).replace('cql/a.cql\n', 'a.cql\n').replace('type: cql\n', 'type: cql\n  - path: fhir/Measure.json\n    type: fhir/Measure\n'))
    }
    expect(await run(join(root, 'l'))).toBe(1)
    expect(lines.slice(0, 2)).toEqual([`0 of 1 needed value sets are in ${join(root, 'store')}`, `  missing: ${url(2)}`])
    lines = []
    expect(await run(join(root, 'm'))).toBe(1)
    expect(lines[0]).toBe(`0 of 2 needed value sets are in ${join(root, 'store')}`)
  })

  it('fails and names a CQL file that the manifest lists and the package does not have', async () => {
    await pkg('q', "library Q version '1.0.0'")
    await writeFile(join(root, 'q', 'openquality.yaml'), `id: x/q\nversion: 1.0.0\nlicense: MIT\nartifacts:\n  - path: gone.cql\n    type: cql\n`)
    expect(await run(join(root, 'q'))).toBe(1)
    expect(lines[0]).toBe(`${join(root, 'q')}: oq cannot read a library name and version in ${join(root, 'q', 'gone.cql')}, so its list of value sets may not be complete`)
  })

  it('fails on a manifest that does not parse', async () => {
    await pkg('bad', "library Bad version '1.0.0'")
    await writeFile(join(root, 'bad', 'openquality.yaml'), 'id: [')
    expect(await run(join(root, 'bad'))).toBe(1)
    expect(lines).toEqual([`${join(root, 'bad')}: openquality.yaml does not parse, so its value sets are not known`])
  })

  it('names ten missing sets and counts the rest', async () => {
    await pkg('many', `library Many version '1.0.0'\n${Array.from({ length: 12 }, (_, i) => `valueset "V${i}": '${url(10 + i)}'`).join('\n')}`)
    expect(await run(join(root, 'many'))).toBe(1)
    expect(lines.filter((l) => l.startsWith('  missing'))).toHaveLength(10)
    expect(lines).toContain('  and 2 more')
  })

  it('names a set the server refused once, as failed', async () => {
    vi.stubGlobal('fetch', async () => new Response('', { status: 422 }))
    expect(await runValueSets([join(root, 'l')], { corpus: [root], server: 'http://x.org', out: join(root, 'store') }, write)).toBe(1)
    expect(lines.filter((l) => l.includes(url(2)))).toEqual([`  failed: ${url(2)} (HTTP 422)`])
  })

  it('says how often the server warned of codes left out of each needed set, when it downloads one and when it has one already', async () => {
    // As tx.fhir.org answers: one warning per code, in an outcome that the expansion points to.
    const left = (code: string) => ({ severity: 'warning', code: 'code-invalid', details: { text: `The value set includes the code '${code}', which is not in the code system 's', so it is not in the expansion` } })
    const answer = (issue: object[], extra = {}) => ({
      ...extra,
      resourceType: 'ValueSet',
      contained: [{ resourceType: 'OperationOutcome', id: 'oo1', issue }, { resourceType: 'OperationOutcome', id: 'other', issue: [left('z')] }, { resourceType: 'Basic', id: 'oo1', issue: [left('z')] }],
      expansion: { extension: [{ url: 'http://hl7.org/fhir/StructureDefinition/expansion-issue', valueReference: { reference: '#oo1' } }, { url: 'http://x.org/else', valueReference: { reference: '#other' } }], contains: [{ code: 'a' }] },
    })
    const issues = new Map([[url(1), [left('b'), left('c'), { severity: 'information', code: 'informational' }]], [url(2), [left('d')]]])
    vi.stubGlobal('fetch', async (address: string) => new Response(JSON.stringify(answer(issues.get(new URL(address).searchParams.get('url')!)!))))
    const warnings = [`  warning: codes were left out of ${url(1)} (2 warnings from the server)`, `  warning: codes were left out of ${url(2)} (1 warning from the server)`]
    await mkdir(join(root, 'store'))
    await writeFile(join(root, 'store', '1.2.3.json'), JSON.stringify(answer([left('e')], { url: url(3) })))
    const server = { corpus: [root], server: 'http://x.org', out: join(root, 'store') }
    expect(await runValueSets([join(root, 'm')], server, write)).toBe(0)
    expect(lines).toEqual(['2 value sets downloaded from http://x.org', `2 of 2 needed value sets are in ${join(root, 'store')}`, ...warnings])
    lines = []
    expect(await run(join(root, 'm'))).toBe(0)
    expect(lines).toEqual([`2 of 2 needed value sets are in ${join(root, 'store')}`, ...warnings])
  })

  it('reads every form of declaration the CQL grammar allows, and none in a comment', async () => {
    await pkg('f', `library F version '1.0.0'
public valueset "A": 'http://x.org/1'
valueset B: 'http://x.org/2' version '2024'
private valueset \`C\`: 'urn:oid:1.2.3'
valueset"D":'http://x.org/4' valueset "E": 'http://x.org/5'
// valueset "F": 'http://x.org/6'
/*
valueset "G": 'http://x.org/7'
*/`)
    expect(await run(join(root, 'f'))).toBe(1)
    expect(lines.filter((l) => l.startsWith('  missing'))).toEqual(['http://x.org/1', 'http://x.org/2', 'http://x.org/4', 'http://x.org/5', 'urn:oid:1.2.3'].map((u) => `  missing: ${u}`))
  })
})

describe('valueSetsFor', () => {
  const manifest = { id: 'x/p', version: '1.0.0', license: 'MIT', artifacts: [] } as unknown as Parameters<typeof valueSetsFor>[1]

  it('counts the value sets of a library from a published package', async () => {
    await pkg('p', "library P version '1.0.0'\ninclude a.b.C version '1.0.0'")
    const shared = new Map([['a.b', { libraries: new Map([['C', `library C version '1.0.0'\nvalueset "Three": '${url(3)}'`]]), models: new Map() }]])
    expect(await valueSetsFor(join(root, 'p'), manifest, new Map(), async () => shared)).toEqual({ urls: [url(3)], blocked: undefined })
  })

  it('says so when the runner does not have the published library', async () => {
    await pkg('p', "library P version '1.0.0'\ninclude a.b.C version '1.0.0'")
    expect((await valueSetsFor(join(root, 'p'), manifest, new Map(), async () => new Map())).blocked).toContain('a.b.C')
  })
})
