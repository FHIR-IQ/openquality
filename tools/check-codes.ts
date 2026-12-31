/**
 * Looks up every code an authored measure names, in its CQL and its test
 * cases, on the public HL7 terminology server. Prints the server's description
 * beside the author's label so a real code used for the wrong idea is visible.
 *
 *   node --import tsx tools/check-codes.ts <slug>...
 *
 * CPT descriptions are licensed, so for CPT it says only whether the code exists.
 *
 * Claims write ICD-10-CM with and without the decimal point, so the point is put
 * back before the lookup. A CQL list of plain code strings is checked when the
 * line above its define is `// codes: icd-10-cm` or `// codes: icd-10-pcs`.
 */
import { readFile, readdir } from 'node:fs/promises'
import { join } from 'node:path'

const SERVER = 'https://tx.fhir.org/r4/CodeSystem/$lookup'
const CPT = 'http://www.ama-assn.org/go/cpt'
const ICD10CM = 'http://hl7.org/fhir/sid/icd-10-cm'
const LISTED: Record<string, string> = { 'icd-10-cm': ICD10CM, 'icd-10-pcs': 'http://www.cms.gov/Medicare/Coding/ICD10' }
type Status = { found: boolean | undefined; text: string }

async function lookup(system: string, code: string): Promise<Status> {
  const url = `${SERVER}?${new URLSearchParams({ system, code })}`
  for (let attempt = 0; attempt < 3; attempt++) {
    try {
      const response = await fetch(url, { headers: { Accept: 'application/fhir+json' }, signal: AbortSignal.timeout(20_000) })
      const body = (await response.json()) as { resourceType: string; parameter?: { name: string; valueString?: string }[]; issue?: { details?: { text?: string } }[] }
      if (body.resourceType === 'Parameters') {
        const display = body.parameter?.find((p) => p.name === 'display')?.valueString ?? ''
        return { found: true, text: system === CPT ? '(licensed description not shown)' : display }
      }
      const text = body.issue?.[0]?.details?.text ?? `HTTP ${response.status}`
      return { found: /unknown code/i.test(text) ? false : undefined, text }
    } catch {
      await new Promise((resolve) => setTimeout(resolve, 1000 * (attempt + 1)))
    }
  }
  return { found: undefined, text: 'no answer from the terminology server' }
}

function codingsIn(node: unknown, add: (system: string, code: string, label: string) => void): void {
  if (!node || typeof node !== 'object') return
  const o = node as Record<string, unknown>
  if (typeof o.system === 'string' && typeof o.code === 'string') add(o.system, o.code, String(o.display ?? ''))
  for (const child of Object.values(node)) codingsIn(child, add)
}

let bad = 0
let unchecked = 0
for (const slug of process.argv.slice(2)) {
  const dir = join('measures/community', slug)
  const codes = new Map<string, { system: string; code: string; label: string }>()
  const add = (system: string, written: string, label: string) => {
    const code = system === ICD10CM && written.length > 3 && !written.includes('.') ? `${written.slice(0, 3)}.${written.slice(3)}` : written
    const key = `${system}|${code}`
    if (!codes.get(key)?.label) codes.set(key, { system, code, label })
  }
  for (const file of await readdir(join(dir, 'cql'))) {
    const cql = await readFile(join(dir, 'cql', file), 'utf8')
    const systems = new Map([...cql.matchAll(/^codesystem "([^"]+)": '([^']+)'/gm)].map((m) => [m[1], m[2]]))
    for (const [, label, code, system] of cql.matchAll(/^code "([^"]+)": '([^']+)' from "([^"]+)"/gm)) add(systems.get(system) ?? system, code, label)
    for (const [, kind, name, body] of cql.matchAll(/^\/\/ codes: (\S+)\ndefine "([^"]+)":\s*\{([^}]*)\}/gm)) {
      if (!LISTED[kind]) throw new Error(`${file}: "${name}" names code system "${kind}", and only ${Object.keys(LISTED).join(' and ')} are known`)
      for (const [, code] of body.matchAll(/'([^']+)'/g)) add(LISTED[kind], code, name)
    }
  }
  for (const file of await readdir(join(dir, 'tests')).catch(() => [] as string[])) codingsIn(JSON.parse(await readFile(join(dir, 'tests', file), 'utf8')), add)
  const queue = [...codes.values()].sort((a, b) => (a.system + a.code < b.system + b.code ? -1 : 1))
  const lines: string[] = new Array(queue.length)
  let next = 0
  await Promise.all(Array.from({ length: 4 }, async () => {
    while (next < queue.length) {
      const i = next++
      const { system, code, label } = queue[i]
      const { found, text } = await lookup(system, code)
      if (found === false) bad++
      if (found === undefined) unchecked++
      lines[i] = `${found ? 'ok     ' : found === false ? 'UNKNOWN' : 'UNCHECKED'} ${system} ${code}  author: ${label || '-'}  server: ${text}`
    }
  }))
  console.log(`== ${slug}\n${lines.join('\n')}`)
}
if (unchecked) console.log(`\n${unchecked} codes could not be checked: the server does not hold their code system. Check each one against its publisher's list and say so in the package's limitations.`)
if (bad) console.log(`\n${bad} codes are UNKNOWN.`)
if (bad || unchecked) process.exitCode = 1
