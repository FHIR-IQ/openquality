import { readFile, realpath, stat } from 'node:fs/promises'
import { isAbsolute, join, relative, resolve } from 'node:path'
import { parseManifest, type Manifest } from './manifest.js'
import { checkLicense } from './licenses.js'
import { checkValueSetRefs } from './valuesets.js'
import { checkProvenance } from './provenance.js'
import { checkRights } from './rights.js'
import { checkReadmeSections } from './readme.js'
import { scanContent } from './scanner.js'
import { computeLevel } from './level.js'
import { checkLibraryIdentity } from './library.js'
import { checkCqlPatterns } from './patterns.js'
import { listPackageFiles, listPackageSymlinks } from './pack.js'
import type { CheckId, ConformanceLevel, Finding, ValidationReport } from './report.js'

export interface ValidationResult {
  manifest?: Manifest
  report: ValidationReport
  level: ConformanceLevel
  blockers: string[]
}

async function readIfPresent(path: string): Promise<string | undefined> {
  try {
    return await readFile(path, 'utf8')
  } catch {
    return undefined
  }
}

function escapes(root: string, target: string): boolean {
  const rel = relative(root, target)
  return rel === '' || rel.startsWith('..') || isAbsolute(rel)
}

/**
 * Resolves a package-relative path, or undefined if it escapes the package.
 * The manifest schema already rejects ".." and absolute paths, but this is the
 * layer that actually opens files, so it does not delegate its own safety:
 * validatePackage runs over packages submitted by strangers.
 *
 * Checked twice, before and after following symlinks. `resolve` is purely
 * lexical, so a link sitting inside the package but pointing outside it passes
 * a lexical check untouched. That is the classic bypass.
 */
async function resolveInside(root: string, candidate: string): Promise<string | undefined> {
  const realRoot = await realpath(root).catch(() => resolve(root))
  const full = resolve(realRoot, candidate)
  if (escapes(realRoot, full)) return undefined

  const real = await realpath(full).catch(() => undefined)
  // Nonexistent path: nothing to follow, and the caller reports it as missing.
  if (real === undefined) return full
  return escapes(realRoot, real) ? undefined : real
}

async function exists(path: string): Promise<boolean> {
  try {
    await stat(path)
    return true
  } catch {
    return false
  }
}

/**
 * Validates a package directory. Runs only checks that need no network, so
 * deep checks (cql.translate, fhir.validate, sql.parse) never appear in
 * checksRun here and a locally validated package tops out at Level 1.
 */
export async function validatePackage(dir: string): Promise<ValidationResult> {
  const findings: Finding[] = []
  const checksRun: CheckId[] = ['manifest.schema']

  const manifestSource = await readIfPresent(join(dir, 'openquality.yaml'))
  if (manifestSource === undefined) {
    findings.push({
      check: 'manifest.schema',
      severity: 'error',
      message: 'openquality.yaml not found at the package root',
      path: 'openquality.yaml',
    })
    return { report: { checksRun, findings }, level: 0, blockers: ['manifest.schema reported an error'] }
  }

  const parsed = parseManifest(manifestSource)
  if (!parsed.ok) {
    findings.push(...parsed.findings)
    return { report: { checksRun, findings }, level: 0, blockers: ['manifest.schema reported an error'] }
  }
  const manifest = parsed.manifest

  checksRun.push('manifest.license')
  findings.push(...checkLicense(manifest.license, manifest))

  // Emitted as a Finding rather than handled specially inside computeLevel, so
  // it behaves like every other Level 1 requirement: it prints under `error`
  // and it sets the CLI exit code. It previously did neither.
  checksRun.push('manifest.dataModel')
  if (!manifest.dataModel) {
    findings.push({
      check: 'manifest.dataModel',
      severity: 'error',
      message:
        'manifest does not declare a dataModel, which Level 1 requires. Without it, ' +
        'shared SQL is unreadable to anyone but its author.',
      path: 'openquality.yaml',
    })
  }

  // Spec 4.2 lists machine readable measure identity as a Level 1 requirement
  // alongside dataModel. Nothing enforced it, so a package could be Described
  // without saying which measure it implements. A shared library package has
  // library identity instead, which manifest.library checks below.
  checksRun.push('manifest.measure')
  if (!manifest.measure?.title && !manifest.library) {
    findings.push({
      check: 'manifest.measure',
      severity: 'error',
      message:
        'manifest declares neither measure.title nor library, so the package does not say ' +
        'which measure or shared library it is',
      path: 'openquality.yaml',
    })
  }

  checksRun.push('manifest.library')
  const librarySources = new Map<string, string>()
  if (manifest.library) {
    for (const artifact of manifest.artifacts.filter((a) => a.type === 'cql')) {
      const full = await resolveInside(dir, artifact.path)
      const source = full === undefined ? undefined : await readIfPresent(full)
      if (source !== undefined) librarySources.set(artifact.path, source)
    }
  }
  findings.push(...checkLibraryIdentity(manifest, (path) => librarySources.get(path)))

  checksRun.push('manifest.provenance')
  findings.push(...checkProvenance(manifest.provenance))

  // Every JSON file, not only the declared artifacts, because the whole
  // directory ships. A declared FHIR artifact is read whatever its extension.
  checksRun.push('manifest.rights')
  const packageFiles = await listPackageFiles(dir)
  const declaredFhir = new Set(manifest.artifacts.filter((a) => a.type.startsWith('fhir/')).map((a) => a.path))
  const noticeSources = new Map<string, string>()
  for (const relPath of packageFiles) {
    if (!relPath.endsWith('.json') && !declaredFhir.has(relPath)) continue
    const full = await resolveInside(dir, relPath)
    const source = full === undefined ? undefined : await readIfPresent(full)
    if (source !== undefined) noticeSources.set(relPath, source)
  }
  findings.push(...checkRights(manifest, noticeSources))

  checksRun.push('artifacts.present', 'artifacts.typed')
  if (manifest.artifacts.length === 0) {
    findings.push({
      check: 'artifacts.present',
      severity: 'error',
      message: 'package declares no artifacts',
      path: 'openquality.yaml',
    })
  }
  for (const artifact of manifest.artifacts) {
    const full = await resolveInside(dir, artifact.path)
    if (full === undefined) {
      findings.push({
        check: 'artifacts.present',
        severity: 'error',
        message: `declared artifact ${artifact.path} resolves outside the package`,
        path: artifact.path,
      })
    } else if (!(await exists(full))) {
      findings.push({
        check: 'artifacts.present',
        severity: 'error',
        message: `declared artifact ${artifact.path} does not exist in the package`,
        path: artifact.path,
      })
    }
  }

  checksRun.push('valuesets.referenced')
  findings.push(...checkValueSetRefs(manifest.valueSets))

  checksRun.push('readme.sections')
  findings.push(...checkReadmeSections(await readIfPresent(join(dir, 'README.md'))))

  // Runs before content.forbidden because it is what makes that check's promise
  // true. A symlink is neither a file nor a directory to readdir, so the walk
  // below never saw one and never reported it. Licensed content could therefore
  // sit in a package behind an undeclared symlink and validate clean at Level 1.
  //
  // An error rather than a warning: a package is a self-contained unit of
  // exchange, a tarball cannot carry a link to a file the recipient does not
  // have, and there is no legitimate use for one inside a measure package. This
  // is the rare case where the check is not about what the content says but
  // about whether the validator was able to read it at all.
  checksRun.push('package.symlinks')
  for (const relPath of await listPackageSymlinks(dir)) {
    findings.push({
      check: 'package.symlinks',
      severity: 'error',
      message:
        `${relPath} is a symlink. A package must contain only real files, because ` +
        `nothing can verify what a link points to at the time someone reads it. ` +
        `Replace it with the file it points to.`,
      path: relPath,
    })
  }

  // Scans every file in the package, not only the declared artifacts. packPackage
  // ships the whole directory, so scanning only what the manifest lists would let
  // an author carry an embedded expansion in an undeclared file, or NCQA copyright
  // text in the README, straight past the one error-severity check there is.
  checksRun.push('content.forbidden')
  for (const relPath of packageFiles) {
    const full = await resolveInside(dir, relPath)
    if (full === undefined) continue
    const content = await readIfPresent(full)
    if (content !== undefined) findings.push(...scanContent(relPath, content))
  }

  // Guidance, not a gate: every finding is a warning or info, so it never
  // changes the level. See patterns.ts.
  checksRun.push('cql.patterns')
  for (const artifact of manifest.artifacts.filter((a) => a.type === 'cql')) {
    const full = await resolveInside(dir, artifact.path)
    const source = full === undefined ? undefined : await readIfPresent(full)
    if (source !== undefined) findings.push(...checkCqlPatterns(artifact.path, source))
  }

  const report: ValidationReport = { checksRun, findings }
  const { level, blockers } = computeLevel(manifest, report)
  return { manifest, report, level, blockers }
}
