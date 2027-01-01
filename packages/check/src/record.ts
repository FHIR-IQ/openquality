import type { PersonRecord } from './result.js'

/** Reads one person's whole record from a Medplum project that holds nobody else's. */

export interface Login {
  /** Ends in /fhir/R4. */
  baseUrl: string
  clientId: string
  clientSecret: string
}

export type RecordErrorCode = 'login' | 'http' | 'patients' | 'incomplete' | 'link' | 'timeout'

/** Carries a code and nothing else: a server's own message can quote the record. */
export class RecordError extends Error {
  constructor(readonly code: RecordErrorCode) {
    super(code)
    this.name = 'RecordError'
  }
}

type Json = Record<string, any>

const SOURCE_SYSTEM = 'https://openquality.us/record-source'

/** Plain http would send the secret and the record in the clear, so it is for this machine only. */
function baseOf({ baseUrl }: Login): URL {
  const url = URL.canParse(baseUrl) ? new URL(baseUrl) : undefined
  const local = url?.hostname === 'localhost' || url?.hostname === '127.0.0.1'
  if (!url || !(url.protocol === 'https:' || (url.protocol === 'http:' && local))) throw new RecordError('login')
  return url
}

async function fetchJson(url: URL, init: RequestInit, signal: AbortSignal, refused: RecordErrorCode): Promise<Json> {
  let response: Response
  let body: unknown
  try {
    response = await fetch(url, { ...init, signal, redirect: 'error' })
    body = response.ok ? await response.json() : await response.body?.cancel()
  } catch {
    throw new RecordError(signal.aborted ? 'timeout' : 'http')
  }
  if (!response.ok) throw new RecordError(refused)
  return (body ?? {}) as Json
}

export async function readRecord(login: Login, types: ReadonlySet<string>, signal: AbortSignal): Promise<PersonRecord> {
  const base = baseOf(login)
  const form = new URLSearchParams({ grant_type: 'client_credentials', client_id: login.clientId, client_secret: login.clientSecret })
  const { access_token: token } = await fetchJson(new URL('/oauth2/token', base), { method: 'POST', body: form }, signal, 'login')
  if (typeof token !== 'string' || !token) throw new RecordError('login')

  /** Every resource of one type, or an error. A short list would read as care that did not happen. */
  const readType = async (type: string): Promise<Json[]> => {
    const found = new Map<string, Json>()
    const visited = new Set<string>()
    let total: number | undefined
    let url: URL | undefined = new URL(`${base.pathname.replace(/\/$/, '')}/${type}?_count=100&_total=accurate`, base)
    while (url) {
      if (visited.has(url.href)) throw new RecordError('incomplete')
      visited.add(url.href)
      const page = await fetchJson(url, { headers: { authorization: `Bearer ${token}`, accept: 'application/fhir+json' } }, signal, 'http')
      if (page.resourceType !== 'Bundle') throw new RecordError('incomplete')
      total ??= page.total
      for (const entry of page.entry ?? []) {
        const resource = entry?.resource
        if (resource?.resourceType !== type || typeof resource.id !== 'string') throw new RecordError('incomplete')
        found.set(resource.id, resource)
      }
      const next: unknown = page.link?.find((l: Json) => l?.relation === 'next')?.url
      if (next === undefined) break
      url = typeof next === 'string' && URL.canParse(next, base) ? new URL(next, base) : undefined
      // The token goes only to the server it came from.
      if (url?.origin !== base.origin) throw new RecordError('link')
    }
    if (found.size !== total) throw new RecordError('incomplete')
    return [...found.values()]
  }

  const patients = await readType('Patient')
  if (patients.length !== 1) throw new RecordError('patients')
  const resources: Json[] = []
  for (const type of [...types].filter((t) => t !== 'Patient').sort()) resources.push(...(await readType(type)))

  const all = [patients[0], ...resources]
  const times = all.map((r) => Date.parse(r.meta?.lastUpdated)).filter((t) => !Number.isNaN(t))
  const tags: Json[] = all.flatMap((r) => (Array.isArray(r.meta?.tag) ? r.meta.tag : []))
  return {
    patient: patients[0],
    resources,
    loadedAt: times.length > 0 ? new Date(times.reduce((a, b) => Math.max(a, b))).toISOString() : null,
    sources: [...new Set(tags.filter((t) => t?.system === SOURCE_SYSTEM && typeof t.code === 'string').map((t) => t.code as string))],
  }
}
