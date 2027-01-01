import { createServer, type IncomingMessage, type Server, type ServerResponse } from 'node:http'
import type { AddressInfo } from 'node:net'
import { afterEach, describe, expect, it } from 'vitest'
import { RecordError, readRecord } from '../src/index.js'

// A FHIR server as small as these tests need, started for each of them.

const servers: Server[] = []
async function listen(handle: (req: IncomingMessage, res: ServerResponse) => void): Promise<string> {
  const server = createServer(handle).listen(0, '127.0.0.1')
  servers.push(server)
  await new Promise((resolve) => server.once('listening', resolve))
  return `http://127.0.0.1:${(server.address() as AddressInfo).port}`
}
afterEach(() => {
  for (const server of servers.splice(0)) {
    server.closeAllConnections()
    server.close()
  }
})

const json = (res: ServerResponse, body: unknown, status = 200) => res.writeHead(status, { 'content-type': 'application/json' }).end(JSON.stringify(body))
const PATIENT = { resourceType: 'Patient', id: 'p1', birthDate: '1984-03-10' }
const observation = (id: string, meta?: object) => ({ resourceType: 'Observation', id, ...(meta ? { meta } : {}) })
const page = (resources: object[], total: number | undefined, next?: string) => ({
  resourceType: 'Bundle', type: 'searchset', total, entry: resources.map((resource) => ({ resource })), link: next ? [{ relation: 'next', url: next }] : [],
})

type Pages = (origin: string) => Record<string, unknown>
/** Serves pages by the path and query after /fhir/R4/. A function answers by itself. */
async function medplum(pages: Pages) {
  const seen: { url: string; authorization?: string; body: string }[] = []
  let origin = ''
  origin = await listen((req, res) => {
    let body = ''
    req.on('data', (chunk) => (body += chunk))
    req.on('end', () => {
      seen.push({ url: req.url!, authorization: req.headers.authorization, body })
      if (req.url === '/oauth2/token') return json(res, { access_token: 'token-1' })
      const found = pages(origin)[req.url!.replace('/fhir/R4/', '').replace('?_count=100&_total=accurate', '')]
      if (typeof found === 'function') return found(res)
      json(res, found ?? page([], 0))
    })
  })
  return { login: { baseUrl: `${origin}/fhir/R4`, clientId: 'id', clientSecret: 'a secret&' }, seen, origin }
}
const read = (login: { baseUrl: string; clientId: string; clientSecret: string }, signal = new AbortController().signal) =>
  readRecord(login, new Set(['Observation', 'Patient']), signal)
const failure = async (pages: Pages) => read((await medplum(pages)).login).then(() => 'read', (err) => [err instanceof RecordError, err.code, err.message])

describe('readRecord', () => {
  it('reads three pages in full, with one token', async () => {
    const SOURCE = 'https://openquality.us/record-source'
    const { login, seen } = await medplum((origin) => ({
      Patient: page([PATIENT], 1),
      Observation: page([observation('1', { lastUpdated: '2026-12-30T23:30:00-05:00', tag: [{ system: SOURCE, code: 'synthetic' }] }), observation('2')], 5, `${origin}/fhir/R4/Observation?page=2`),
      'Observation?page=2': page([observation('3', { lastUpdated: '2026-12-31T01:00:00Z', tag: [{ system: 'x', code: 'no' }] }), observation('4')], 5, '/fhir/R4/Observation?page=3'),
      'Observation?page=3': page([observation('5', { lastUpdated: 'Zebulon', tag: [{ system: SOURCE, code: 'epic' }] })], 5),
    }))
    const record = await read(login)
    expect(record.patient).toEqual(PATIENT)
    expect(record.resources.map((r) => r.id)).toEqual(['1', '2', '3', '4', '5'])
    expect(record.loadedAt).toBe('2026-12-31T04:30:00.000Z')
    expect(record.sources.sort()).toEqual(['epic', 'synthetic'])
    expect(seen[0]).toMatchObject({ url: '/oauth2/token', body: 'grant_type=client_credentials&client_id=id&client_secret=a+secret%26' })
    expect(seen.slice(1).every((r) => r.authorization === 'Bearer token-1')).toBe(true)
    expect(seen.map((r) => r.url)[1]).toBe('/fhir/R4/Patient?_count=100&_total=accurate')
  })

  it('has no load time when the server gives none', async () => {
    const { login } = await medplum(() => ({ Patient: page([PATIENT], 1) }))
    expect(await read(login)).toMatchObject({ loadedAt: null, sources: [], resources: [] })
  })

  it.each<[string, Pages]>([
    ['a resource is repeated in place of another', () => ({ Patient: page([PATIENT], 1), Observation: page([observation('1'), observation('1')], 2) })],
    ['the server gives no total', () => ({ Patient: page([PATIENT], 1), Observation: page([observation('1')], undefined) })],
    ['a page holds a warning in place of a resource', () => ({ Patient: page([PATIENT], 1), Observation: page([{ resourceType: 'OperationOutcome', id: 'o' }], 1) })],
    ['the answer is not a Bundle', () => ({ Patient: page([PATIENT], 1), Observation: { resourceType: 'OperationOutcome' } })],
    ['the pages go round in a circle', (origin) => ({ Patient: page([PATIENT], 1), Observation: page([observation('1')], 2, `${origin}/fhir/R4/Observation?_count=100&_total=accurate`) })],
  ])('is incomplete when %s', async (_, pages) => {
    expect(await failure(pages)).toEqual([true, 'incomplete', 'incomplete'])
  })

  it('refuses a project that holds no Patient, or two', async () => {
    expect(await failure(() => ({}))).toEqual([true, 'patients', 'patients'])
    expect(await failure(() => ({ Patient: page([PATIENT, { ...PATIENT, id: 'p2' }], 2) }))).toEqual([true, 'patients', 'patients'])
  })

  it('stops at a next link to another origin, and sends nothing there', async () => {
    let requests = 0
    const other = await listen((_, res) => {
      requests++
      json(res, page([observation('2')], 2))
    })
    expect(await failure(() => ({ Patient: page([PATIENT], 1), Observation: page([observation('1')], 2, `${other}/fhir/R4/Observation?page=2`) }))).toEqual([true, 'link', 'link'])
    expect(requests).toBe(0)
  })

  it('does not follow a redirect', async () => {
    let requests = 0
    const other = await listen((_, res) => {
      requests++
      json(res, page([PATIENT], 1))
    })
    expect(await failure(() => ({ Patient: (res: ServerResponse) => res.writeHead(302, { location: `${other}/` }).end() }))).toEqual([true, 'http', 'http'])
    expect(requests).toBe(0)
  })

  it('fails when page two does, or is not JSON', async () => {
    const withSecond = (second: (res: ServerResponse) => void): Pages => (origin) => ({
      Patient: page([PATIENT], 1), Observation: page([observation('1')], 2, `${origin}/fhir/R4/Observation?page=2`), 'Observation?page=2': second,
    })
    expect(await failure(withSecond((res) => json(res, { text: 'Zebulon' }, 500)))).toEqual([true, 'http', 'http'])
    expect(await failure(withSecond((res) => res.end('Zebulon')))).toEqual([true, 'http', 'http'])
  })

  it('reports a refused login', async () => {
    const origin = await listen((_, res) => json(res, { error: 'invalid_client' }, 400))
    await expect(read({ baseUrl: `${origin}/fhir/R4`, clientId: 'id', clientSecret: 'x' })).rejects.toMatchObject({ code: 'login' })
  })

  it('gives timeout when the signal is aborted, before or during a read', async () => {
    const { login } = await medplum(() => ({ Patient: () => controller.abort() }))
    const controller = new AbortController()
    await expect(read(login, controller.signal)).rejects.toMatchObject({ code: 'timeout' })
    await expect(read(login, AbortSignal.abort())).rejects.toMatchObject({ code: 'timeout' })
  })

  it.each(['http://example.org/fhir/R4', 'http://localhost.example.org/fhir/R4', 'ftp://localhost/fhir/R4', 'not a url'])('refuses %s before it sends a secret', async (baseUrl) => {
    const fetched = globalThis.fetch
    let calls = 0
    globalThis.fetch = async () => (calls++, new Response('{}'))
    try {
      await expect(read({ baseUrl, clientId: 'id', clientSecret: 'x' })).rejects.toMatchObject({ code: 'login' })
      expect(calls).toBe(0)
    } finally {
      globalThis.fetch = fetched
    }
  })
})
