/**
 * Reads the shape of a measure's logic out of CQL text: its definitions, what
 * each one refers to, and the data it retrieves. Works on source text for the
 * reason packages/core/src/cql.ts gives, so a page can be built without a
 * translator. It is for drawing a map, never for computing a result.
 */
import { parseIncludes, stripComments } from '@openquality/core'

export interface Definition {
  name: string
  cql: string
  /** Definitions of the same library it names. */
  uses: string[]
  /** `Library."Definition"` names from included libraries. */
  imports: Outside[]
  /** Functions it calls that this library does not define: `X.finished()`, with no library named. */
  calls: string[]
  needs: Need[]
}

export interface Outside { library: string; name: string }

/** One kind of record the logic asks for, such as Procedure in a value set. */
export interface Need { type: string; filter: string }

export interface Library {
  name: string
  definitions: Map<string, Definition>
  terms: Map<string, string>
  includes: string[]
  /** Functions other libraries can call without naming this one. */
  fluent: Set<string>
}

const NAME = `(?:"((?:[^"\\\\]|\\\\.)+)"|([A-Za-z_][A-Za-z0-9_]*))`
const START = new RegExp(`^define\\s+(?:(?:private|public)\\s+)?(?:fluent\\s+)?(?:function\\s+)?${NAME}`)

/** Codes that CQL text takes from CPT, as `[name, number]`. */
export function cptNames(cql: string): [string, string][] {
  const systems = [...cql.matchAll(/^\s*codesystem\s+"([^"]+)"\s*:\s*'http:\/\/www\.ama-assn\.org\/go\/cpt'/gm)].map((m) => m[1])
  return [...cql.matchAll(/^\s*code\s+"((?:[^"\\]|\\.)+)"\s*:\s*'([^']+)'\s+from\s+"([^"]+)"/gm)]
    .filter(([, , , system]) => systems.includes(system))
    .map(([, name, number]): [string, string] => [name, number])
}

/**
 * Some upstream CQL names a code with its CPT descriptor, which TERMINOLOGY.md says
 * this project may not publish. The pages show the code number in its place.
 */
export const nameCptByNumber = (cql: string): string =>
  cptNames(cql).reduce((text, [name, number]) => text.replaceAll(`"${name}"`, `"CPT ${number}"`), cql)

/** The same for prose, such as a test case description, which repeats the wording without quotes and in any letter case. */
export function withoutCptNames(text: string, names: Map<string, string>): string {
  for (const [name, number] of [...names].sort((a, b) => b[0].length - a[0].length)) {
    text = text.replace(new RegExp(name.replace(/[.*+?^${}()|[\]\\]/g, '\\$&'), 'gi'), () => `CPT ${number}`)
  }
  return text
}

export function readLibrary(name: string, cql: string): Library {
  const text = stripComments(cql)
  const starts = [...text.matchAll(/^([ \t]*)(?:define|context|parameter)\b/gm)].map((m) => m.index! + m[1].length)
  const includes = new Map(parseIncludes(cql).map((i) => [i.alias ?? i.library, i.library]))

  const terms = new Map<string, string>()
  for (const m of text.matchAll(/^\s*valueset\s+"([^"]+)"\s*:\s*'([^']+)'/gm)) terms.set(m[1], m[2])

  const fluent = new Set<string>()
  const blocks = new Map<string, { cql: string; body: string }>()
  starts.forEach((start, i) => {
    const code = text.slice(start, starts[i + 1])
    const head = START.exec(code)
    if (!head) return
    const id = head[1] ?? head[2]
    if (/\sfluent\s/.test(head[0])) fluent.add(id)
    const before = blocks.get(id)
    // An overloaded function is one entry holding every version of it.
    const shown = tidy(cql.slice(start, starts[i + 1]))
    blocks.set(id, { cql: before ? `${before.cql}\n\n${shown}` : shown, body: `${before?.body ?? ''}\n${code.slice(head[0].length)}` })
  })

  const definitions = new Map<string, Definition>()
  for (const [id, { cql: shown, body }] of blocks) {
    // String literals can hold anything, including text that looks like a name.
    const code = body.replace(/'(?:[^'\\]|\\.)*'/g, "''")
    const imports = new Map<string, { library: string; name: string }>()
    const local = code.replace(new RegExp(`\\b([A-Za-z_][A-Za-z0-9_]*)\\.${NAME}`, 'g'), (whole, alias: string, quoted: string, plain: string) => {
      const library = includes.get(alias)
      if (!library) return whole
      const target = quoted ?? plain
      imports.set(`${library}.${target}`, { library, name: target })
      return ' '
    })
    const uses = new Set<string>()
    const calls = new Set<string>()
    for (const m of local.matchAll(/"((?:[^"\\]|\\.)+)"/g)) if (blocks.has(m[1]) && m[1] !== id) uses.add(m[1])
    for (const m of local.matchAll(new RegExp(`\\.\\s*${NAME}\\s*\\(`, 'g'))) if (!blocks.has(m[1] ?? m[2])) calls.add(m[1] ?? m[2])
    for (const m of local.matchAll(/([A-Za-z_][A-Za-z0-9_]*)\s*\(/g)) if (blocks.has(m[1]) && m[1] !== id) uses.add(m[1])
    const needs = new Map<string, Need>()
    for (const need of retrieves(code)) needs.set(`${need.type}|${need.filter}`, need)
    definitions.set(id, { name: id, cql: shown, uses: [...uses], imports: [...imports.values()], calls: [...calls], needs: [...needs.values()] })
  }
  return { name, definitions, terms, includes: [...new Set(includes.values())], fluent }
}

/** Words that can stand before a retrieve. After any other word a `[` picks an item out of a list. */
const BEFORE_RETRIEVE = new Set(('all and as between by collapse contains define difference distinct div during else except exists expand flatten from ' +
  'if implies in includes included intersect is let mod not of on or return sort starting such that then union where when with without xor').split(' '))

/** The `[Type: filter]` expressions in CQL whose comments and string literals are already gone. */
function retrieves(code: string): Need[] {
  // A quoted name can hold brackets and colons, so names are numbered while the brackets are matched.
  const names: string[] = []
  const text = code.replace(/"((?:[^"\\]|\\.)+)"/g, (_, name: string) => `"${names.push(name) - 1}"`)
  const plain = (part: string) => part.replace(/"(\d+)"/g, (_, n: string) => names[Number(n)]).replace(/\s+/g, ' ').trim()
  const found: Need[] = []
  for (let at = text.indexOf('['); at >= 0; at = text.indexOf('[', at + 1)) {
    const before = text.slice(0, at).trimEnd()
    const word = /[A-Za-z_][A-Za-z0-9_]*$/.exec(before)?.[0]
    if (word ? !BEFORE_RETRIEVE.has(word) : /["\])}]$/.test(before)) continue
    let end = at
    for (let depth = 0; end < text.length; end++) {
      if (text[end] === '[') depth++
      else if (text[end] === ']' && --depth === 0) break
    }
    const [, type, rest] = /^\s*(?:[A-Za-z_]\w*\s*\.\s*)?("\d+"|[A-Za-z_]\w*)\s*(?::([\s\S]*))?$/.exec(text.slice(at + 1, end)) ?? []
    if (!type) continue
    // `code in "Set"` and `Library."Set"` are both named by the set alone.
    const filter = (rest ?? '').replace(/^\s*[a-z]\w*\s*(?:in|~in|~|=)\s*/, '').replace(/\b[A-Za-z_]\w*\.(?=")/g, '')
    const list = /^\s*\{([\s\S]*)\}\s*$/.exec(filter)?.[1].split(',').map(plain)
    found.push({ type: plain(type), filter: list ? list.slice(0, 3).join(', ') + (list.length > 3 ? ` and ${list.length - 3} more` : '') : plain(filter) })
  }
  return found
}

/** What a definition refers to in other libraries. A fluent function is matched by name alone, so an overload can add too much. A call that this library also defines is taken as its own. */
export function outside(definition: Definition, library: Library, libraries: Map<string, Library>): Outside[] {
  const fluent = definition.calls.flatMap((name) => library.includes.filter((l) => libraries.get(l)?.fluent.has(name)).map((l) => ({ library: l, name })))
  return [...definition.imports.filter((i) => libraries.get(i.library)?.definitions.has(i.name)), ...fluent]
}

/** Drops the comment that introduces the next definition, which a slice up to that definition would include. */
function tidy(block: string): string {
  const lines = block.trimEnd().split(/\r?\n/)
  const comments = (from: number) => {
    let i = from
    while (i > 0 && (/^\s*\/\//.test(lines[i - 1]) || lines[i - 1].trim() === '')) i--
    return i
  }
  let end = comments(lines.length)
  if (/\*\/\s*$/.test(lines[end - 1] ?? '')) {
    let i = end - 1
    while (i > 0 && !lines[i].trimStart().startsWith('/*')) i--
    if (i > 0) end = comments(i)
  }
  return lines.slice(0, Math.max(end, 1)).join('\n')
}

/** Everything one definition reaches, across libraries, as `Library|Definition` keys in the order found. */
export function reach(start: string, root: Library, libraries: Map<string, Library>): { keys: string[]; needs: (Need & { url: string })[] } {
  const seen = new Set<string>()
  const needs = new Map<string, Need & { url: string }>()
  const visit = (library: Library, name: string): void => {
    const key = `${library.name}|${name}`
    const definition = library.definitions.get(name)
    if (seen.has(key) || !definition) return
    seen.add(key)
    for (const need of definition.needs) needs.set(`${need.type}|${need.filter}`, { ...need, url: library.terms.get(need.filter) ?? '' })
    for (const used of definition.uses) visit(library, used)
    for (const used of outside(definition, library, libraries)) visit(libraries.get(used.library)!, used.name)
  }
  visit(root, start)
  return { keys: [...seen], needs: [...needs.values()].sort((a, b) => a.type.localeCompare(b.type) || a.filter.localeCompare(b.filter)) }
}
