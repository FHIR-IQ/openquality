import { codeSystemAliases, parseHeader, parseIncludes, policyFor } from '@openquality/core'

// parseHeader and parseIncludes moved to @openquality/core so the CLI can reach
// them without depending on the importer. Re-exported here because this
// module's own callers, and its tests, address them at this path.
export { parseHeader, parseIncludes } from '@openquality/core'
export type { CqlHeader, CqlInclude } from '@openquality/core'

export interface CqlValueSet {
  name: string
  url?: string
  oid?: string
}

const VALUESET = /^valueset\s+"([^"]+)"\s*:\s*'([^']+)'/gm

/** Dotted decimal OID, matching the rule in @openquality/core valuesets.ts. */
const OID = /^\d+(\.\d+)+$/
const URN_OID = 'urn:oid:'

/**
 * Derives the OID from a value set reference. Upstream writes canonical URLs
 * ending in the OID; hand-written CQL in this repository writes urn:oid.
 * Both forms appear, so both are handled here rather than at the call site.
 */
export function oidFrom(reference: string): string | undefined {
  if (reference.startsWith(URN_OID)) {
    const candidate = reference.slice(URN_OID.length)
    return OID.test(candidate) ? candidate : undefined
  }
  const last = reference.split('/').pop() ?? ''
  return OID.test(last) ? last : undefined
}

export function parseValueSets(cql: string): CqlValueSet[] {
  return [...cql.matchAll(VALUESET)].map((m) => {
    const reference = m[2]
    return {
      name: m[1],
      // A urn:oid reference is not a URL, and the manifest's valuesets.referenced
      // check rejects a url that is not http or https.
      url: reference.startsWith(URN_OID) ? undefined : reference,
      oid: oidFrom(reference),
    }
  })
}

export interface StripResult {
  cql: string
  /** One entry per removed display, as "<system name> <code>". */
  removed: string[]
}

/**
 * A code declaration carrying display text. Group 1 is everything up to and
 * including the code system alias, so a replacement can keep it and drop only
 * the display clause. Group 2 is the code, group 3 the alias.
 */
const CODE_WITH_DISPLAY =
  /^(\s*code\s+"(?:[^"\\]|\\.)*"\s*:\s*'((?:[^'\\]|\\.)*)'\s+from\s+"((?:[^"\\]|\\.)*)")\s+display\s+'(?:[^'\\]|\\.)*'/gim

/**
 * Removes display text for code systems whose licence does not permit
 * redistributing it, keeping the code and the code system. Metadata only, so
 * the CQL stays valid. Removing the code declaration outright would break every
 * definition that references it.
 */
export function stripRestrictedDisplays(cql: string): StripResult {
  const restricted = new Map<string, string>()
  for (const [alias, url] of codeSystemAliases(cql)) {
    const policy = policyFor(url)
    if (policy && !policy.displayAllowed) restricted.set(alias, policy.name)
  }
  if (restricted.size === 0) return { cql, removed: [] }

  const removed: string[] = []
  const rewritten = cql.replace(CODE_WITH_DISPLAY, (match, head: string, code: string, alias: string) => {
    const system = restricted.get(alias)
    if (!system) return match
    removed.push(`${system} ${code}`)
    return head
  })

  return { cql: rewritten, removed }
}

/** A declared code name: group 1 is the quoted name as written, group 2 the code, group 3 the alias. */
const CODE_NAME = /^\s*code\s+("(?:[^"\\]|\\.)*")\s*:\s*'((?:[^'\\]|\\.)*)'\s+from\s+"((?:[^"\\]|\\.)*)"/gim

export interface CodeRename {
  /** The quoted name upstream declares, quotes included. */
  from: string
  /** The quoted name to use instead, such as `"CPT 99211"`. */
  to: string
  /** "<system name> <code>". */
  code: string
}

/**
 * Upstream often names a code after its descriptor, so stripping the display
 * clause leaves the same licensed words in the name. This gives each code from
 * a restricted system its system and number as a name.
 */
export function restrictedCodeRenames(cql: string): CodeRename[] {
  const aliases = codeSystemAliases(cql)
  const renames: CodeRename[] = []
  for (const [, from, code, alias] of cql.matchAll(CODE_NAME)) {
    const policy = policyFor(aliases.get(alias) ?? '')
    if (!policy || policy.displayAllowed) continue
    const label = `${policy.name} ${code}`
    if (from !== `"${label}"`) renames.push({ from, to: `"${label}"`, code: label })
  }
  return renames
}

/** Applies renames to CQL text: the declaration and every reference to it. */
export function renameCodes(cql: string, renames: CodeRename[]): string {
  return renames.reduce((text, r) => text.replaceAll(r.from, r.to), cql)
}

/**
 * Applies renames to the CQL text a FHIR resource carries inside JSON strings.
 * Works on the raw text, so a resource with no such text keeps its bytes.
 */
export function renameCodesInJson(json: string, renames: CodeRename[]): string {
  const escaped = (quoted: string) => JSON.stringify(quoted).slice(1, -1)
  return renames.reduce((text, r) => text.replaceAll(escaped(r.from), escaped(r.to)), json)
}
