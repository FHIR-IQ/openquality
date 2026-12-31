import { readFile, readdir } from 'node:fs/promises'
import { join } from 'node:path'
import type { TestBundle } from '../packages/runner/src/index.js'

/**
 * Makes patients by changing a package's synthetic cases at random: a date
 * moved, a status or code swapped, a resource removed or repeated, and the
 * order the resources are listed in shuffled. The seed makes a run repeatable.
 */
export async function changedPatients(dir: string, count: number, seed: number): Promise<{ name: string; bundle: TestBundle; changes: string }[]> {
  /** A small seeded generator, so that a disagreement can be found again. */
  let state = seed >>> 0
  const random = () => {
    state = (state + 0x6d2b79f5) >>> 0
    let t = Math.imul(state ^ (state >>> 15), 1 | state)
    t = (t + Math.imul(t ^ (t >>> 7), 61 | t)) ^ t
    return ((t ^ (t >>> 14)) >>> 0) / 2 ** 32
  }
  const pick = <T>(items: readonly T[]): T => items[Math.floor(random() * items.length)]

  type Json = Record<string, any>
  /** Every place in a resource whose value passes the test, as the object that holds it and its key. */
  function places(node: unknown, test: (key: string, value: unknown) => boolean, found: [Json, string][] = []): [Json, string][] {
    if (node && typeof node === 'object') {
      for (const [key, value] of Object.entries(node)) {
        if (test(key, value)) found.push([node as Json, key])
        places(value, test, found)
      }
    }
    return found
  }

  const DATE = /^\d{4}-\d{2}-\d{2}/
  const DAYS = [-366, -365, -181, -90, -31, -30, -7, -2, -1, 1, 2, 7, 30, 31, 90, 181, 365, 366]

  function moveDate(text: string): string {
    const day = new Date(`${text.slice(0, 10)}T00:00:00Z`)
    day.setUTCDate(day.getUTCDate() + pick(DAYS))
    return day.toISOString().slice(0, 10) + text.slice(10)
  }

  const files = (await readdir(join(dir, 'tests'))).filter((f) => f.endsWith('.json')).sort()
  const deck = await Promise.all(files.map(async (f) => JSON.parse(await readFile(join(dir, 'tests', f), 'utf8')) as TestBundle))
  const clinical = (bundle: TestBundle) => bundle.entry.map((e) => e.resource as Json).filter((r) => r.resourceType !== 'MeasureReport')
  const everything = deck.flatMap(clinical)
  /** The values each element takes anywhere in the deck, so that a swap stays plausible. */
  const pool = (type: string, key: string) =>
    everything.filter((r) => r.resourceType === type).flatMap((r) => places(r, (k, v) => k === key && typeof v === 'string').map(([o, k]) => o[k] as string))
  const codings = (type: string) => everything.filter((r) => r.resourceType === type).flatMap((r) => places(r, (_, v) => !!v && typeof v === 'object' && 'system' in v && 'code' in v).map(([o, k]) => o[k] as Json))

  function change(bundle: TestBundle): string {
    const others = clinical(bundle).filter((r) => r.resourceType !== 'Patient')
    const target = random() < 0.1 || others.length === 0 ? clinical(bundle).find((r) => r.resourceType === 'Patient')! : pick(others)
    const name = `${target.resourceType}/${target.id}`
    const kind = random()
    if (kind < 0.5) {
      const dates = places(target, (_, v) => typeof v === 'string' && DATE.test(v))
      if (dates.length > 0) {
        const [holder, key] = pick(dates)
        const before = holder[key]
        holder[key] = moveDate(before)
        return `${name} ${key} ${before} -> ${holder[key]}`
      }
    } else if (kind < 0.65) {
      if (typeof target.status === 'string') {
        const before = target.status
        target.status = pick(pool(target.resourceType, 'status'))
        return `${name} status ${before} -> ${target.status}`
      }
    } else if (kind < 0.85) {
      const held = places(target, (_, v) => !!v && typeof v === 'object' && 'system' in v && 'code' in v)
      if (held.length > 0) {
        const [holder, key] = pick(held)
        const { system, code } = pick(codings(target.resourceType))
        const before = holder[key].code
        holder[key] = { ...holder[key], system, code }
        return `${name} code ${before} -> ${code}`
      }
    } else if (kind < 0.93 && target.resourceType !== 'Patient') {
      bundle.entry = bundle.entry.filter((e) => e.resource !== target)
      return `${name} removed`
    } else if (target.resourceType !== 'Patient') {
      const copy = structuredClone(target)
      // Sorts before or after the original, so that a tie broken by id shows up either way.
      copy.id = random() < 0.5 ? `${target.id}-again` : `again-${target.id}`
      // One resource can be repeated twice, and an engine drops a patient with two resources under one id.
      while (bundle.entry.some((e) => e.resource.id === copy.id)) copy.id = copy.id!.startsWith('again-') ? `again-${copy.id}` : `${copy.id}-again`
      const dates = places(copy, (_, v) => typeof v === 'string' && DATE.test(v))
      if (dates.length > 0) {
        const [holder, key] = pick(dates)
        holder[key] = moveDate(holder[key])
      }
      bundle.entry.push({ resource: copy as TestBundle['entry'][number]['resource'] })
      return `${name} repeated`
    }
    return ''
  }

  const cases: { name: string; bundle: TestBundle; changes: string }[] = []
  for (let n = 0; n < count; n++) {
    const index = Math.floor(random() * deck.length)
    const bundle = structuredClone(deck[index])
    const changes = Array.from({ length: 1 + Math.floor(random() * 3) }, () => change(bundle)).filter(Boolean)
    // Order in the bundle means nothing, so a count that depends on it is an error.
    for (let i = bundle.entry.length - 1; i > 0; i--) {
      const j = Math.floor(random() * (i + 1))
      ;[bundle.entry[i], bundle.entry[j]] = [bundle.entry[j], bundle.entry[i]]
    }
    // Expecting nothing makes every difference the engine reports its count.
    for (const { resource } of bundle.entry as { resource: Json }[]) {
      if (resource.resourceType === 'Patient') continue
      if (resource.resourceType === 'MeasureReport') for (const g of resource.group ?? []) for (const p of g.population ?? []) p.count = 0
    }
    cases.push({ name: `${String(n).padStart(4, '0')}-${files[index].replace('.json', '')}`, bundle, changes: changes.join('; ') })
  }
  return cases
}
