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
  imports: { library: string; name: string }[]
  needs: Need[]
}

/** One kind of record the logic asks for, such as Procedure in a value set. */
export interface Need { type: string; filter: string }

export interface Library { name: string; definitions: Map<string, Definition>; terms: Map<string, string> }

const NAME = `(?:"((?:[^"\\\\]|\\\\.)+)"|([A-Za-z_][A-Za-z0-9_]*))`
const START = new RegExp(`^define\\s+(?:(?:private|public)\\s+)?(?:fluent\\s+)?(?:function\\s+)?${NAME}`)

export function readLibrary(name: string, cql: string): Library {
  const text = stripComments(cql)
  const starts = [...text.matchAll(/^(?:define|context|parameter)\b/gm)].map((m) => m.index!)
  const includes = new Map(parseIncludes(cql).map((i) => [i.alias ?? i.library, i.library]))

  const terms = new Map<string, string>()
  for (const m of text.matchAll(/^\s*valueset\s+"([^"]+)"\s*:\s*'([^']+)'/gm)) terms.set(m[1], m[2])

  const blocks = new Map<string, { cql: string; body: string }>()
  starts.forEach((start, i) => {
    const code = text.slice(start, starts[i + 1])
    const head = START.exec(code)
    if (!head) return
    const id = head[1] ?? head[2]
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
    for (const m of local.matchAll(/"((?:[^"\\]|\\.)+)"/g)) if (blocks.has(m[1]) && m[1] !== id) uses.add(m[1])
    for (const m of local.matchAll(/([A-Za-z_][A-Za-z0-9_]*)\s*\(/g)) if (blocks.has(m[1]) && m[1] !== id) uses.add(m[1])
    const needs = new Map<string, Need>()
    for (const m of code.matchAll(/\[\s*(?:FHIR\.|QICore\.)?"?([A-Z][A-Za-z ]+?)"?\s*(?::\s*(?:[a-z][A-Za-z]*\s*(?:in|~)\s*)?(?:([A-Za-z_][A-Za-z0-9_]*)\.)?"([^"]+)"\s*)?\]/g)) {
      const need = { type: m[1], filter: m[3] ?? '' }
      needs.set(`${need.type}|${need.filter}`, need)
    }
    definitions.set(id, { name: id, cql: shown, uses: [...uses], imports: [...imports.values()], needs: [...needs.values()] })
  }
  return { name, definitions, terms }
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
    for (const used of definition.imports) {
      const next = libraries.get(used.library)
      if (next) visit(next, used.name)
    }
  }
  visit(root, start)
  return { keys: [...seen], needs: [...needs.values()].sort((a, b) => a.type.localeCompare(b.type) || a.filter.localeCompare(b.filter)) }
}
