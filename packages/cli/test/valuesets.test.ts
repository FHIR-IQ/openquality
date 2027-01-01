import { mkdir, mkdtemp, writeFile } from 'node:fs/promises'
import { tmpdir } from 'node:os'
import { join } from 'node:path'
import { beforeEach, describe, expect, it, vi } from 'vitest'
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
})

it('needs the value sets of a library from a published package', async () => {
  await pkg('p', "library P version '1.0.0'\ninclude a.b.C version '1.0.0'")
  const shared = new Map([['a.b', { libraries: new Map([['C', `library C version '1.0.0'\nvalueset "Three": '${url(3)}'`]]), models: new Map() }]])
  const manifest = { id: 'x/p', version: '1.0.0', license: 'MIT', artifacts: [] } as unknown as Parameters<typeof valueSetsFor>[1]
  expect(await valueSetsFor(join(root, 'p'), manifest, new Map(), async () => shared)).toEqual([url(3)])
})
