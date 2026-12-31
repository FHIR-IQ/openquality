/**
 * Looks up every code an authored measure names, in its CQL and its test
 * cases, on the public HL7 terminology server. Prints the server's description
 * beside the author's label so a real code used for the wrong idea is visible.
 *
 *   node --import tsx tools/check-codes.ts <slug>...
 *
 * CPT descriptions are licensed, so for CPT it says only whether the code exists.
 */
import { readFile, readdir } from 'node:fs/promises'
import { join } from 'node:path'

const SERVER = 'https://tx.fhir.org/r4/CodeSystem/$lookup'
const CPT = 'http://www.ama-assn.org/go/cpt'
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
  const add = (system: string, code: string, label: string) => {
    const key = `${system}|${code}`
    if (!codes.get(key)?.label) codes.set(key, { system, code, label })
  }
  for (const file of await readdir(join(dir, 'cql'))) {
    const cql = await readFile(join(dir, 'cql', file), 'utf8')
    const systems = new Map([...cql.matchAll(/^codesystem "([^"]+)": '([^']+)'/gm)].map((m) => [m[1], m[2]]))
    for (const [, label, code, system] of cql.matchAll(/^code "([^"]+)": '([^']+)' from "([^"]+)"/gm)) add(systems.get(system) ?? system, code, label)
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
