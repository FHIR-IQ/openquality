/**
 * Reading identity out of CQL source text.
 *
 * This lives in core rather than in the importer because two packages now need
 * it and the dependency direction only allows one of them to reach the other.
 * The importer parses headers to plan an import; the FHIR package emitter
 * parses them to name a Library resource and to state what it depends on.
 * core already parses CQL text in terminology.ts, so this is where it belongs.
 *
 * Regexes over source rather than a parse, for the same reason terminology.ts
 * gives: Level 1 does not require translation, so a file that is close to valid
 * CQL but not quite still has to be readable here.
 */

export interface CqlHeader {
  name: string
  version: string
  model?: string
  modelVersion?: string
}

export interface CqlInclude {
  library: string
  /** The package named before the library, as in `hl7.fhir.uv.cql.FHIRHelpers`. */
  package?: string
  /** Absent when the include names none, which CQL allows. */
  version?: string
  alias?: string
}

// Quoted names and strings are one token each, so nothing inside them is read as CQL.
// One that is never closed takes the rest of the file, which keeps the cost linear.
const TOKEN = /"[^"\\]*(?:\\.?[^"\\]*)*(?:"|$)|`[^`\\]*(?:\\.?[^`\\]*)*(?:`|$)|'[^'\\]*(?:\\.?[^'\\]*)*(?:'|$)|\w+|\S/gs

const unquoted = (text: string) => (/^["`']/.test(text) ? text.slice(1, -1) : text)

/**
 * The name and version in the library declaration, and the model. In CQL only
 * directives (`#AllowFluent`) and comments can come before the declaration.
 * Undefined when the file does not start that way, or the declaration has no
 * version or an empty one, a qualified name (`a.b.C`), or a quoted name that holds
 * anything but unaccented letters, digits and underscores. The model is the one in
 * the first `using`, with its namespace if it has one (`acme.QICore`). CQL puts it
 * before the first `define` or `context`, so reading stops there. Inside braces, or
 * after a dot or `by`, those words are names.
 */
export function parseHeader(cql: string): CqlHeader | undefined {
  const tokens = stripComments(cql).matchAll(TOKEN)
  const next = (): string => tokens.next().value?.[0] ?? ''
  let library = next()
  // The CQL guide shows words after a directive's value, which its grammar does not allow, so skip to the next one.
  while (library === '#') {
    next()
    do library = next()
    while (library && library !== '#' && library !== 'library')
  }
  const [name, keyword, version] = [next(), next(), next()]
  if (library !== 'library' || !/^(\w+|"\w+"|`\w+`)$/.test(name) || keyword !== 'version' || !/^'.+'$/s.test(version)) return undefined
  const header: CqlHeader = { name: unquoted(name), version: unquoted(version) }
  let depth = 0
  for (let before = version, token = next(); token; before = token, token = next()) {
    if (token === '{') depth++
    if (token === '}') depth--
    if (depth > 0 || before === '.' || before === 'by') continue
    if (token === 'define' || token === 'context') break
    if (token !== 'using') continue
    let [model, after] = [next(), next()]
    if (!/^["`\w]/.test(model)) break
    model = unquoted(model)
    while (after === '.') {
      model += `.${unquoted(next())}`
      after = next()
    }
    const modelVersion = after === 'version' ? next() : ''
    return { ...header, model, ...(/^'.+'$/s.test(modelVersion) ? { modelVersion: unquoted(modelVersion) } : {}) }
  }
  return header
}

/** An include, and where in the source its package name (with the last dot) and its version string are. */
export interface LocatedInclude extends CqlInclude {
  packageAt?: [number, number]
  versionAt?: [number, number]
}

/**
 * The includes in the source, whatever their layout. CQL puts includes before
 * the first definition, so reading stops there. Inside braces or after a dot,
 * `include`, `define` and `context` are names.
 */
export function locateIncludes(cql: string): LocatedInclude[] {
  const tokens = [...stripComments(cql).matchAll(TOKEN)].map((m) => ({ text: m[0], start: m.index, end: m.index + m[0].length }))
  const isName = (text?: string) => text !== undefined && /^["`\w]/.test(text)
  const found: LocatedInclude[] = []
  let depth = 0
  for (let i = 0; i < tokens.length; i++) {
    const { text } = tokens[i]
    if (text === '{') depth++
    if (text === '}') depth--
    if (depth > 0 || tokens[i - 1]?.text === '.') continue
    if (text === 'define' || text === 'context') break
    if (text !== 'include' || !isName(tokens[i + 1]?.text)) continue
    const first = ++i
    while (tokens[i + 1]?.text === '.' && isName(tokens[i + 2]?.text)) i += 2
    const include: LocatedInclude = { library: unquoted(tokens[i].text) }
    if (i > first) {
      include.package = tokens.slice(first, i - 1).map((t) => unquoted(t.text)).join('')
      include.packageAt = [tokens[first].start, tokens[i].start]
    }
    if (tokens[i + 1]?.text === 'version' && tokens[i + 2]?.text.startsWith("'")) {
      i += 2
      include.version = unquoted(tokens[i].text)
      include.versionAt = [tokens[i].start, tokens[i].end]
    }
    if (tokens[i + 1]?.text === 'called' && isName(tokens[i + 2]?.text)) {
      i += 2
      include.alias = unquoted(tokens[i].text)
    }
    found.push(include)
  }
  return found
}

export const parseIncludes = (cql: string): CqlInclude[] =>
  locateIncludes(cql).map(({ packageAt: _package, versionAt: _version, ...include }) => include)

/**
 * Replaces every comment with spaces, keeping the file the same length and the
 * same shape.
 *
 * This exists because the alternative did not survive contact. Matching
 * "whitespace or a comment" between tokens, as an alternation of whitespace,
 * a block comment and a line comment, is
 * ambiguous: a newline at the end of a line comment can be consumed by the
 * comment branch or by the whitespace branch, so a run of `n` comment lines has
 * 2^n ways to match. On a failing match the engine tries all of them. Reported
 * by an outside contributor whose file had a block of empty `// ` lines: 20 of
 * them took a quarter of a second, 40 would take hours, and the validator
 * appeared to hang with no error.
 *
 * A scanner rather than a regex, so the cost is linear in the length of the
 * file and provably so.
 *
 * String aware, which is the part that is easy to get wrong: a CQL file is full
 * of `'http://...'`, and a naive strip of `//` to end of line destroys every
 * code system URL in the file and takes the checks that read them with it.
 */
export function stripComments(cql: string): string {
  const out = cql.split('')
  const n = cql.length
  let i = 0

  while (i < n) {
    const c = cql[i]

    // Single quotes hold strings, double quotes and backticks hold identifiers.
    // None can contain a comment, and all can contain something that looks like one.
    if (c === "'" || c === '"' || c === '`') {
      const quote = c
      i++
      while (i < n) {
        if (cql[i] === '\\') {
          i += 2
          continue
        }
        if (cql[i] === quote) {
          i++
          break
        }
        i++
      }
      continue
    }

    if (c === '/' && cql[i + 1] === '*') {
      const start = i
      i += 2
      while (i < n && !(cql[i] === '*' && cql[i + 1] === '/')) i++
      i = Math.min(i + 2, n)
      // Newlines survive, so line numbers and the `m` flag still behave.
      for (let k = start; k < i; k++) if (out[k] !== '\n') out[k] = ' '
      continue
    }

    if (c === '/' && cql[i + 1] === '/') {
      const start = i
      while (i < n && cql[i] !== '\n' && cql[i] !== '\r') i++
      for (let k = start; k < i; k++) out[k] = ' '
      continue
    }

    i++
  }

  return out.join('')
}
