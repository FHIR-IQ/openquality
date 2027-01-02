import { createHash } from 'node:crypto'
import { gunzipSync } from 'node:zlib'
import { describe, it, expect, beforeEach, afterEach } from 'vitest'
import { mkdtemp, mkdir, writeFile, rm, symlink, readdir } from 'node:fs/promises'
import { tmpdir } from 'node:os'
import { join } from 'node:path'
import { createTarball, listPackageFiles, listPackageSymlinks, packFiles, packPackage } from '../src/pack.js'

let dir: string

async function write(rel: string, content: string) {
  const full = join(dir, rel)
  await mkdir(join(full, '..'), { recursive: true })
  await writeFile(full, content, 'utf8')
}

beforeEach(async () => {
  dir = await mkdtemp(join(tmpdir(), 'oq-pack-'))
  await write('openquality.yaml', 'id: a/b\nversion: 1.0.0\nlicense: MIT\nartifacts: []\n')
  await write('README.md', '# x\n')
  await write('cql/M.cql', 'library M\n')
})
afterEach(async () => { await rm(dir, { recursive: true, force: true }) })

describe('packPackage', () => {
  it('produces a byte identical tarball on repeated runs', async () => {
    const a = await packPackage(dir)
    const b = await packPackage(dir)
    expect(a.digest).toBe(b.digest)
    expect(a.tarball.equals(b.tarball)).toBe(true)
  })

  it('returns a sha256 digest as 64 lowercase hex characters', async () => {
    const { digest } = await packPackage(dir)
    expect(digest).toMatch(/^[0-9a-f]{64}$/)
  })

  it('includes every package file', async () => {
    const { files } = await packPackage(dir)
    expect(files.sort()).toEqual(['README.md', 'cql/M.cql', 'openquality.yaml'])
  })

  it('excludes .git and node_modules', async () => {
    await write('.git/config', 'x')
    await write('node_modules/dep/index.js', 'x')
    const { files } = await packPackage(dir)
    expect(files.some((f) => f.startsWith('.git/'))).toBe(false)
    expect(files.some((f) => f.startsWith('node_modules/'))).toBe(false)
  })

  it('changes the digest when a file changes', async () => {
    const before = await packPackage(dir)
    await write('cql/M.cql', 'library M version \'2\'\n')
    const after = await packPackage(dir)
    expect(after.digest).not.toBe(before.digest)
  })

  it('rejects a directory with no openquality.yaml', async () => {
    const empty = await mkdtemp(join(tmpdir(), 'oq-empty-'))
    await expect(packPackage(empty)).rejects.toThrow(/openquality\.yaml/)
    await rm(empty, { recursive: true, force: true })
  })
})

describe('symlinks in a package', () => {
  // An undeclared symlink used to be invisible: readdir reports it as neither a
  // file nor a directory, so the walk skipped it. A file the content scanner
  // rejects could sit in a package behind one and validate clean at Level 1.
  it('lists a symlink instead of silently dropping it', async () => {
    const outside = await mkdtemp(join(tmpdir(), 'oq-outside-'))
    await writeFile(join(outside, 'licensed.cql'), 'library X\n', 'utf8')
    await symlink(join(outside, 'licensed.cql'), join(dir, 'cql', 'hidden.cql'))

    expect(await listPackageSymlinks(dir)).toEqual(['cql/hidden.cql'])
    // Still not a file, so the two lists stay disjoint and the tarball is not
    // asked to carry something it cannot represent.
    expect(await listPackageFiles(dir)).not.toContain('cql/hidden.cql')

    await rm(outside, { recursive: true, force: true })
  })

  it('finds a symlink nested below the package root', async () => {
    await mkdir(join(dir, 'cql', 'sub'), { recursive: true })
    await symlink(join(dir, 'README.md'), join(dir, 'cql', 'sub', 'link.md'))
    expect(await listPackageSymlinks(dir)).toEqual(['cql/sub/link.md'])
  })

  it('reports no symlinks for an ordinary package', async () => {
    expect(await listPackageSymlinks(dir)).toEqual([])
  })

  it('refuses to pack a package containing one', async () => {
    await symlink(join(dir, 'README.md'), join(dir, 'cql', 'link.md'))
    await expect(packPackage(dir)).rejects.toThrow(/symlink/)
    // The message has to name the offender, or an author cannot act on it.
    await expect(packPackage(dir)).rejects.toThrow(/cql\/link\.md/)
  })
})

describe('createTarball', () => {
  // A tarball that lacks a file, or holds it under another name, is not a copy of the package.
  it.each([
    ['a file that is gone', 'gone.md', /ENOENT/],
    ['a name that tar would change', 'c:a.md', /c:/],
    ['a name that tar reads as another archive', '@a.tgz', /cannot start with @/],
  ])('refuses %s', async (_, path, reason) => {
    if (path !== 'gone.md') await write(path, 'x')
    await expect(createTarball(dir, ['README.md', path])).rejects.toThrow(reason)
  })

  // The bytes before compression, because those after it depend on the zlib that Node has.
  it('writes the same bytes as before tar 8', async () => {
    const { tarball } = await packPackage(dir)
    expect(createHash('sha256').update(gunzipSync(tarball)).digest('hex')).toBe('bd715044e5d2025e7aa1db70fbb816db318524ee6a87043d61b9d7ffe06dcc0d')
  })
})

describe('packFiles', () => {
  const FILES = [
    { path: 'package/package.json', content: '{"name":"x"}\n' },
    { path: 'package/.index.json', content: '{"index-version":2}\n' },
  ]

  it('produces a byte identical tarball on repeated runs', async () => {
    const a = await packFiles(FILES)
    const b = await packFiles(FILES)
    expect(a.digest).toBe(b.digest)
    expect(a.tarball.equals(b.tarball)).toBe(true)
  })

  it('does not depend on the order files are given in', async () => {
    const forwards = await packFiles(FILES)
    const backwards = await packFiles([...FILES].reverse())
    expect(backwards.digest).toBe(forwards.digest)
  })

  it('refuses two files with one path, rather than keep only the last', async () => {
    await expect(packFiles([...FILES, { path: FILES[0]!.path, content: 'other' }])).rejects.toThrow(/EEXIST/)
  })

  it('reports the paths it packed, sorted', async () => {
    const { files } = await packFiles(FILES)
    expect(files).toEqual(['package/.index.json', 'package/package.json'])
  })

  it('leaves nothing behind in the temp directory', async () => {
    const before = (await readdir(tmpdir())).filter((n) => n.startsWith('oq-pack-')).length
    await packFiles(FILES)
    const after = (await readdir(tmpdir())).filter((n) => n.startsWith('oq-pack-')).length
    expect(after).toBe(before)
  })
})
