import { createHash } from 'node:crypto'
import { readFileSync } from 'node:fs'
import { mkdir, mkdtemp, readdir, readFile, writeFile } from 'node:fs/promises'
import { tmpdir } from 'node:os'
import { join } from 'node:path'
import { create } from 'tar'
import { afterEach, describe, expect, it, vi } from 'vitest'
import { compile, needSharedPackages, readSharedPackage, scorePopulation, withShared, type SharedPackage } from '../src/index.js'

const MODELS = new Map([['System|1.0.0', readFileSync(new URL('./fixtures/system-modelinfo.xml', import.meta.url), 'utf8')]])

const base64 = (text: string) => Buffer.from(text).toString('base64')
const library = (name: string, version: string, contentType: string, text: string) =>
  JSON.stringify({ resourceType: 'Library', name, version, content: [{ contentType, data: base64(text) }] })

async function tarball(): Promise<{ dir: string; sha256: string }> {
  const dir = await mkdtemp(join(tmpdir(), 'oq-shared-'))
  await mkdir(join(dir, 'package', 'example'), { recursive: true })
  await writeFile(join(dir, 'package', 'Library-Common.json'), library('Common', '2.0.0', 'text/cql', "library Common version '2.0.0'\r\ndefine B: 1"))
  await writeFile(join(dir, 'package', 'Library-M-ModelInfo.json'), library('M', '1.0.0-derived', 'application/xml', '<modelInfo/>'))
  await writeFile(join(dir, 'package', 'example', 'Library-Other.json'), library('Other', '1.0.0', 'text/cql', "library Other version '1.0.0'"))
  await create({ gzip: true, cwd: dir, file: join(dir, 'a.b-1.0.0.tgz') }, ['package'])
  return { dir, sha256: createHash('sha256').update(await readFile(join(dir, 'a.b-1.0.0.tgz'))).digest('hex') }
}

afterEach(() => void vi.unstubAllGlobals())

describe('readSharedPackage', () => {
  it('reads the libraries and models a package publishes, and not its examples', async () => {
    const { dir, sha256 } = await tarball()
    const { libraries, models } = await readSharedPackage('a.b', { version: '1.0.0', sha256 }, dir)
    expect([...libraries]).toEqual([['Common', "library Common version '2.0.0'\ndefine B: 1"]])
    expect([...models]).toEqual([['M|1.0.0-derived', '<modelInfo/>']])
  })

  it('refuses a cached file that is not the recorded one', async () => {
    const { dir } = await tarball()
    await expect(readSharedPackage('a.b', { version: '1.0.0', sha256: '0'.repeat(64) }, dir)).rejects.toThrow('is not the recorded file')
  })

  it('refuses a download that is not the recorded one, and does not keep it', async () => {
    const dir = await mkdtemp(join(tmpdir(), 'oq-shared-'))
    vi.stubGlobal('fetch', async () => new Response('something else'))
    await expect(readSharedPackage('a.b', { version: '1.0.0', sha256: '0'.repeat(64) }, dir)).rejects.toThrow('is not the recorded file')
    await expect(readFile(join(dir, 'a.b-1.0.0.tgz'))).rejects.toThrow()
  })

  it('names the address when the network fails', async () => {
    vi.stubGlobal('fetch', async () => Promise.reject(new TypeError('fetch failed')))
    await expect(readSharedPackage('a.b', { version: '1.0.0', sha256: '' }, tmpdir())).rejects.toThrow('cannot download https://packages.fhir.org/a.b/1.0.0: fetch failed')
  })
})

describe('withShared', () => {
  const shared = (libraries: Record<string, string>, models: [string, string][] = []): SharedPackage => ({ libraries: new Map(Object.entries(libraries)), models: new Map(models) })
  const packages = async () => new Map([
    ['a.b', shared({ Common: "library Common version '2.0.0'\ninclude Helpers version '1.0.0'\ndefine B: Helpers.C", Helpers: "library Helpers version '1.0.0'\ndefine C: 1" }, [['System|1.0.0', 'not this one'], ['M|1.0.0', '<m/>']])],
    ['a.quoted-name', shared({ Extra: "library Extra version '1.0.0'\ninclude a.b.Helpers version '1.0.0' called H\ndefine D: H.C" })],
  ])
  const root = (...includes: string[]) => new Map([['Root', `library Root version '1.0.0'\n${includes.join('\n')}\ndefine A: 1`]])

  it('downloads nothing when no library is included by package name', async () => {
    const own = root("include Common version '1.0.0'")
    const read = vi.fn(packages)
    expect(await withShared(own, MODELS, read)).toEqual({ sources: own, models: MODELS })
    expect(read).not.toHaveBeenCalled()
  })

  it('adds what is reached by package name, and the result translates', async () => {
    const own = root("include a.b.Common version '2.0.0' called C", 'include a."quoted-name".Extra version \'1.0.0\' called E')
    const { sources, models, blocked } = await withShared(own, MODELS, packages)
    expect(blocked).toBeUndefined()
    expect([...sources.keys()].sort()).toEqual(['Common', 'Extra', 'Helpers', 'Root'])
    expect(models.get('M|1.0.0')).toBe('<m/>')
    expect(models.get('System|1.0.0')).toBe(MODELS.get('System|1.0.0'))
    expect(compile('Root', sources, MODELS)).toMatchObject({ errors: [], rebound: [] })
  })

  it('reports a version the package does not carry', async () => {
    const { sources } = await withShared(root("include a.b.Common version '2.0.0-ballot' called C", 'include a."quoted-name".Extra version \'9.0.0\' called E'), MODELS, packages)
    expect(compile('Root', sources, MODELS)).toMatchObject({
      errors: [],
      rebound: [
        { library: 'Root', include: 'Common', declared: '2.0.0-ballot', used: '2.0.0' },
        { library: 'Root', include: 'Extra', declared: '9.0.0', used: '1.0.0' },
      ],
    })
  })

  it('is blocked when the package or the library is not one it has', async () => {
    expect((await withShared(root("include x.y.Common version '1.0.0'"), MODELS, packages)).blocked).toContain('x.y.Common, which the runner does not have')
    expect((await withShared(root("include a.b.Absent version '1.0.0'"), MODELS, packages)).blocked).toContain('a.b.Absent')
  })

  it('is blocked when a bare name matches only a library loaded from a package', async () => {
    const own = root("include a.b.Common version '2.0.0' called C", "include Helpers version '1.0.0' called H")
    expect((await withShared(own, MODELS, packages)).blocked).toContain('Helpers with no package name')
  })

  it.each([
    'include a.b.Common called C',
    'include a.b."Common" version \'2.0.0\' called C',
    "  include a.b.Common version '2.0.0' called C",
    "include a . b /* x */ . Common\n  version '2.0.0'\n  called C",
    "include Own version '1.0.0' include a.b.Common version '2.0.0' called C",
  ])('runs an include by package name in any layout: %s', async (include) => {
    const own = root(include).set('Own', "library Own version '1.0.0'")
    const { sources, blocked } = await withShared(own, MODELS, packages)
    expect(blocked).toBeUndefined()
    const { elm, errors } = compile('Root', sources, MODELS)
    expect(errors).toEqual([])
    expect(elm.get('Root')!.library.includes!.def).toContainEqual(expect.objectContaining({ path: 'Common' }))
  })

  it.each([
    'include Helpers called H',
    'include "Helpers" version \'1.0.0\' called H',
    "  include Helpers version '1.0.0' called H",
    "include /* x */ Helpers version '1.0.0' called H",
    "/*\ninclude a.b.Helpers version '1.0.0' called H\n*/ include Helpers called H",
    "include a.b.Helpers version '1.0.0' called P include Helpers version '1.0.0' called H",
  ])('is blocked by a bare name that only a package provides: %s', async (include) => {
    const { blocked } = await withShared(root("include a.b.Common version '2.0.0' called C", include), MODELS, packages)
    expect(blocked).toContain('it includes Helpers with no package name')
  })

  it('refuses a translation, also from the cache, with an include the runner did not read', async () => {
    const cacheDir = await mkdtemp(join(tmpdir(), 'oq-elm-'))
    const sources = root("  include Own called O").set('Own', "library Own version '1.0.0'")
    expect(compile('Root', sources, MODELS, { cacheDir }).errors).toEqual([])
    expect(compile('Root', sources, MODELS, { cacheDir }).errors).toEqual([])
    const file = join(cacheDir, (await readdir(cacheDir)).find((name) => name.startsWith('Root-'))!)
    const translation = JSON.parse(await readFile(file, 'utf8'))
    // A second include of a library that is also included in a way the runner reads.
    translation.elm.library.includes.def.push({ localIdentifier: 'P', path: 'Own' })
    await writeFile(file, JSON.stringify(translation))
    expect(compile('Root', sources, MODELS, { cacheDir }).errors).toEqual([expect.stringContaining('Root: the translator includes Own')])
  })

  it('is blocked when two libraries share a name', async () => {
    const own = root("include a.b.Common version '2.0.0' called C", "include Helpers version '9.0.0' called H").set('Helpers', "library Helpers version '9.0.0'")
    expect((await withShared(own, MODELS, packages)).blocked).toContain('two different libraries named Helpers')
  })
})

it('does not score patients with a measure that uses package names', async () => {
  const dir = await mkdtemp(join(tmpdir(), 'oq-shared-'))
  await writeFile(join(dir, 'openquality.yaml'), 'id: example/a\nversion: 1.0.0\nlicense: MIT\nartifacts:\n  - path: cql/a.cql\n    type: cql\n  - path: a.json\n    type: fhir/Measure\n')
  await mkdir(join(dir, 'cql'))
  await writeFile(join(dir, 'cql', 'a.cql'), "library Root version '1.0.0'\ninclude a.b.Common version '2.0.0'")
  await writeFile(join(dir, 'a.json'), JSON.stringify({ resourceType: 'Measure', name: 'Root', group: [] }))
  expect(await needSharedPackages([dir])).toBe(true)
  expect(await needSharedPackages([tmpdir()])).toBe(false)
  expect(await scorePopulation(dir, new Map(), MODELS, [], dir, ['2028-01-01', '2028-12-31'])).toMatchObject({ patients: 0, blocked: expect.stringContaining('US Quality Core') })
})
