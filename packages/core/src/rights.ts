import type { Manifest, RightsNotice } from './manifest.js'
import type { Finding, Severity } from './report.js'

/**
 * The SPDX term for "no licence is asserted here". Not on the allowlist: see
 * `checkLicense` for the one case where a package may use it.
 */
export const NOASSERTION = 'NOASSERTION'

/**
 * The elements a FHIR resource states its terms in. `disclaimer` is read as
 * well as `copyright` because stewards use both: seven measures in the
 * cms-fhir-2026 collection state their terms of use only in `disclaimer`.
 */
const NOTICE_FIELDS = ['copyright', 'disclaimer'] as const
const NOTICE_KEY = /["'](?:copyright|disclaimer)["']\s*:/

/**
 * Every notice a parsed resource carries, including on contained resources, in
 * document order. The text is returned exactly as it is: decoding an entity or
 * fixing a typo here would make the copy differ from what the steward wrote.
 */
export function noticesIn(resource: unknown, path: string): RightsNotice[] {
  const notices: RightsNotice[] = []
  const seen = new Set<string>()
  const visit = (node: unknown): void => {
    if (!node || typeof node !== 'object') return
    if (!Array.isArray(node)) {
      const obj = node as Record<string, unknown>
      for (const field of NOTICE_FIELDS) {
        const text = obj[field]
        if (typeof text !== 'string' || text.trim() === '') continue
        const key = JSON.stringify([field, text])
        if (seen.has(key)) continue
        seen.add(key)
        notices.push({ path, field, text })
      }
    }
    for (const child of Object.values(node)) visit(child)
  }
  visit(resource)
  return notices
}

/** True when the manifest carries a copyright notice taken from one of its files. */
export function carriesCopyright(manifest: Manifest): boolean {
  return (manifest.rights?.notices ?? []).some((n) => n.field === 'copyright' && !!n.text?.trim())
}

/**
 * Holds the manifest to the notices its files embed, in both directions: a file
 * notice the manifest drops or rewords, and a manifest notice no file carries.
 *
 * This checks that the text travels. It does not interpret the text, and it
 * does not decide which terms govern.
 *
 * Dropping a notice is an error on redistributed content, where the text is
 * someone else's, and a warning on original content, where the author wrote it.
 */
export function checkRights(manifest: Manifest, files: ReadonlyMap<string, string>): Finding[] {
  const findings: Finding[] = []
  const report = (severity: Severity, message: string, path = 'openquality.yaml') =>
    findings.push({ check: 'manifest.rights', severity, message, path })
  const severity: Severity = manifest.provenance ? 'error' : 'warning'

  const embedded: RightsNotice[] = []
  for (const [path, content] of files) {
    try {
      embedded.push(...noticesIn(JSON.parse(content), path))
    } catch {
      // Fails closed on the signal, as scanner.ts does: a file nothing could
      // read must not pass as a file with no notice in it.
      if (NOTICE_KEY.test(content)) {
        report('error', 'file names a copyright or disclaimer element but is not valid JSON, so its notice cannot be checked', path)
      }
    }
  }

  const carried = manifest.rights?.notices ?? []
  const key = (n: RightsNotice) => JSON.stringify([n.path, n.field, n.text])
  const carriedKeys = new Set(carried.map(key))
  const embeddedKeys = new Set(embedded.map(key))

  for (const notice of embedded) {
    if (carriedKeys.has(key(notice))) continue
    report(severity, `${notice.path} carries a ${notice.field} notice that rights.notices does not reproduce verbatim`)
  }
  for (const notice of carried) {
    if (embeddedKeys.has(key(notice))) continue
    report(severity, `rights.notices has a ${notice.field ?? 'notice'} entry for ${notice.path ?? 'no file'} that does not match the text in that file`)
  }

  if (manifest.provenance && manifest.license === 'CC0-1.0' && embedded.some((n) => n.field === 'copyright')) {
    report(
      'error',
      `license is CC0-1.0, but a redistributed file carries its own copyright notice. ` +
        `Use ${NOASSERTION}, record the upstream licence in rights.upstreamLicense, and carry the notice in rights.notices.`,
    )
  }
  if (manifest.license === NOASSERTION) {
    if (!manifest.rights?.upstreamLicense) report('error', `license ${NOASSERTION} needs rights.upstreamLicense, the licence the upstream source is offered under`)
    if (!manifest.rights?.statement) report('error', `license ${NOASSERTION} needs rights.statement, saying what is unresolved`)
  }
  return findings
}

/**
 * The rights block as plain text, for places that are not YAML or JSON: the
 * MCP footer and the NOTICE.txt in a FHIR package. Undefined when there is
 * nothing to carry.
 */
export function renderRights(manifest: Pick<Manifest, 'rights'>): string | undefined {
  const rights = manifest.rights
  if (!rights) return undefined
  const parts: string[] = []
  if (rights.statement) parts.push(rights.statement)
  const notices = renderNotices(manifest)
  if (notices) parts.push(notices)
  return parts.length > 0 ? parts.join('\n\n') : undefined
}

/** The notices alone, each introduced by the file and element it came from. */
export function renderNotices(manifest: Pick<Manifest, 'rights'>): string | undefined {
  const notices = manifest.rights?.notices ?? []
  if (notices.length === 0) return undefined
  return notices.map((n) => `Notice carried by ${n.path} (${n.field}):\n\n${n.text}`).join('\n\n')
}
