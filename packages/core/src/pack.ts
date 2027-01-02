import { createHash } from 'node:crypto'
import { mkdir, mkdtemp, readdir, rm, stat, writeFile } from 'node:fs/promises'
import { tmpdir } from 'node:os'
import { dirname, join, relative, sep } from 'node:path'
import { create } from 'tar'

const EXCLUDED_DIRS = new Set(['.git', 'node_modules', '.DS_Store', 'dist'])

export interface PackResult {
  tarball: Buffer
  /** SHA-256 of the tarball, lowercase hex. The registry's content address. */
  digest: string
  /** Package-relative POSIX paths included, sorted. */
  files: string[]
}

/**
 * Every file the package contains, as sorted package-relative POSIX paths.
 * Shared with the validator on purpose: the set of files scanned for forbidden
 * content must be the same set that ends up in the tarball, or an author can
 * ship content the scanner never looked at.
 *
 * Symlinks are not files for this purpose and are reported separately by
 * `listPackageSymlinks`. See the note there: this function used to drop them
 * silently, which broke the guarantee in the paragraph above.
 */
export async function listPackageFiles(dir: string): Promise<string[]> {
  const files: string[] = []
  await collect(dir, dir, files, [])
  files.sort()
  return files
}

/**
 * Every symlink the package contains, as sorted package-relative POSIX paths.
 *
 * A symlink dirent is neither `isFile()` nor `isDirectory()`, so the walk below
 * skipped it entirely and the package appeared to contain nothing. A file whose
 * content the scanner rejects could therefore sit in a package as a symlink and
 * validate clean, which defeated the one error-severity content check there is.
 * `packPackage` dropped it from the tarball at the same time, so `oq pack`
 * produced an archive that did not match the directory it was given.
 *
 * Reported rather than followed. Following would mean deciding what a link
 * pointing outside the package means, and there is no answer to that which is
 * both safe and useful: a package is a self-contained unit of exchange, and a
 * tarball cannot carry a link to a file the recipient does not have.
 */
export async function listPackageSymlinks(dir: string): Promise<string[]> {
  const links: string[] = []
  await collect(dir, dir, [], links)
  links.sort()
  return links
}

async function collect(root: string, dir: string, files: string[], links: string[]): Promise<void> {
  for (const entry of await readdir(dir, { withFileTypes: true })) {
    if (EXCLUDED_DIRS.has(entry.name)) continue
    const full = join(dir, entry.name)
    const rel = relative(root, full).split(sep).join('/')
    // Tested before isDirectory and isFile. readdir does not follow links, so a
    // symlink reports as neither, but ordering this first keeps the intent
    // obvious to the next reader and survives a change to that behaviour.
    if (entry.isSymbolicLink()) links.push(rel)
    else if (entry.isDirectory()) await collect(root, full, files, links)
    else if (entry.isFile()) files.push(rel)
  }
}

/**
 * The settings that make a tarball reproducible: entries in the order given,
 * no mtime, no ownership metadata. Shared by every packer here so two of them
 * cannot disagree about what deterministic means, which is the way a digest
 * quietly stops addressing content. `strict` because tar otherwise leaves out a
 * file it cannot find, and renames `c:a.txt` to `a.txt`, with no error.
 */
const DETERMINISTIC = { gzip: { level: 9 as const }, portable: true, noMtime: true, preservePaths: false, strict: true }

/** The files at these paths under `cwd` as a tarball, in the order given. Throws if it cannot hold each one under its own path. */
export async function createTarball(cwd: string, files: string[]): Promise<Buffer> {
  // tar reads `@name` as "add what the archive `name` holds", and `strict` does not stop that.
  const at = files.find((f) => f.startsWith('@'))
  if (at !== undefined) throw new Error(`cannot pack ${at}: a name at the top of a package cannot start with @`)
  const chunks: Uint8Array[] = []
  for await (const chunk of create({ cwd, ...DETERMINISTIC }, files)) chunks.push(chunk)
  return Buffer.concat(chunks)
}

/** A file to pack that does not exist on disk yet. */
export interface VirtualFile {
  path: string
  content: string
}

/**
 * Packs files held in memory into a deterministic tarball.
 *
 * Staged through a temporary directory because tar reads from a filesystem.
 * The staging directory is removed even when packing throws, so a failure
 * cannot leave the contents of a package lying in the system temp directory.
 */
export async function packFiles(files: VirtualFile[]): Promise<PackResult> {
  const ordered = [...files].sort((a, b) => (a.path < b.path ? -1 : a.path > b.path ? 1 : 0))
  const staging = await mkdtemp(join(tmpdir(), 'oq-pack-'))
  try {
    for (const file of ordered) {
      const full = join(staging, file.path)
      await mkdir(dirname(full), { recursive: true })
      // `wx` stops at a second file with the same path, which would replace the first.
      await writeFile(full, file.content, { encoding: 'utf8', flag: 'wx' })
    }
    const tarball = await createTarball(staging, ordered.map((f) => f.path))
    return {
      tarball,
      digest: createHash('sha256').update(tarball).digest('hex'),
      files: ordered.map((f) => f.path),
    }
  } finally {
    await rm(staging, { recursive: true, force: true })
  }
}

/**
 * Packs a package directory into a deterministic tarball. Entries are sorted,
 * mtime is fixed, and ownership metadata is stripped, so the same content
 * always yields the same digest regardless of machine or checkout time.
 */
export async function packPackage(dir: string): Promise<PackResult> {
  try {
    await stat(join(dir, 'openquality.yaml'))
  } catch {
    throw new Error(`cannot pack ${dir}: openquality.yaml not found at the package root`)
  }

  // Refused rather than skipped. A tarball that quietly omits something the
  // directory contains is not a faithful copy of it, and the digest below is
  // meant to be the content address of the package as submitted.
  const symlinks = await listPackageSymlinks(dir)
  if (symlinks.length > 0) {
    throw new Error(
      `cannot pack ${dir}: package contains ${symlinks.length} symlink` +
        `${symlinks.length === 1 ? '' : 's'} (${symlinks.join(', ')}). ` +
        `Replace each one with the file it points to.`,
    )
  }

  const files = await listPackageFiles(dir)

  const tarball = await createTarball(dir, files)
  const digest = createHash('sha256').update(tarball).digest('hex')
  return { tarball, digest, files }
}
