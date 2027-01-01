import { spawnSync } from 'node:child_process'
import { mkdtemp, writeFile } from 'node:fs/promises'
import { request, type Server } from 'node:http'
import type { AddressInfo } from 'node:net'
import { tmpdir } from 'node:os'
import { join } from 'node:path'
import { fileURLToPath } from 'node:url'
import { afterEach, beforeAll, describe, expect, it, vi } from 'vitest'
import type { Scorer } from '@openquality/runner'
import { RecordError, createCheckServer, type Login, type PersonRecord } from '../src/index.js'
import { MEASURE_ID, RIGHTS, exampleScorer, record } from './fixture.js'

// The real engine, counting how many calls to it overlap. It waits for nothing,
// so each call is held open a moment to give the others a chance to start.
const engineCalls = vi.hoisted(() => ({ running: 0, most: 0 }))
vi.mock('@openquality/runner', async (original) => {
  const real = await original<typeof import('@openquality/runner')>()
  const scorePatients: typeof real.scorePatients = async (...args) => {
    engineCalls.most = Math.max(engineCalls.most, ++engineCalls.running)
    await new Promise((resolve) => setImmediate(resolve))
    await new Promise((resolve) => setImmediate(resolve))
    return real.scorePatients(...args).finally(() => engineCalls.running--)
  }
  return { ...real, scorePatients }
})

const SECRET = 's'.repeat(32)
const PERIOD = { start: '2026-01-01', end: '2026-12-31' }
const login = (who: string): Login => ({ baseUrl: `https://example.org/${who}/fhir/R4`, clientId: who, clientSecret: 'x' })
const PEOPLE = new Map([['ann', login('ann')], ['ben', login('ben')]])
const PRESSURE = 'cms/preventive-care-and-screening-screening-for-high-blood-pressure-and-follow-up-documented'

let scorer: Scorer
beforeAll(async () => {
  scorer = await exampleScorer()
})

const servers: Server[] = []
afterEach(() => {
  vi.useRealTimers()
  vi.restoreAllMocks()
  for (const server of servers.splice(0)) {
    server.closeAllConnections()
    server.close()
  }
})

type Read = (login: Login, types: ReadonlySet<string>, signal: AbortSignal) => Promise<PersonRecord>
async function start(read: Read, using: Scorer = scorer) {
  const lines: string[] = []
  const server = createCheckServer({
    secret: SECRET, people: PEOPLE, valueSetRelease: 'release 1', read, log: (line) => lines.push(line),
    measures: new Map([[MEASURE_ID, { scorer: using, rights: RIGHTS }], [PRESSURE, { scorer: { ...using, id: PRESSURE }, rights: RIGHTS }]]),
  }).listen(0, '127.0.0.1')
  servers.push(server)
  await new Promise((resolve) => server.once('listening', resolve))
  const port = (server.address() as AddressInfo).port
  const post = async (body: unknown, headers: Record<string, string> = { authorization: `Bearer ${SECRET}` }, path = '/check') => {
    const response = await fetch(`http://127.0.0.1:${port}${path}`, { method: 'POST', headers, body: typeof body === 'string' ? body : JSON.stringify(body) })
    const text = await response.text()
    return { status: response.status, text, statuses: (JSON.parse(text).results ?? []).map((r: { status: string }) => r.status) as string[] }
  }
  return { port, post, lines }
}
const ask = (person = 'ann', extra: object = {}) => ({ person, period: PERIOD, ...extra })
const fine: Read = async () => record()

describe('who may ask, and for what', () => {
  it('refuses a missing or wrong secret before the body is read', async () => {
    const read = vi.fn(fine)
    const { port, post } = await start(read)
    expect((await post(ask(), {})).status).toBe(401)
    expect((await post(ask(), { authorization: `Bearer ${SECRET}x` })).status).toBe(401)
    expect((await post(ask(), { authorization: SECRET })).status).toBe(401)
    // Promises a body and never sends it. An answer shows that nobody waited for it.
    const status = await new Promise((resolve, reject) => {
      const req = request({ port, host: '127.0.0.1', method: 'POST', path: '/check', headers: { 'content-length': 100 } }, (res) => {
        resolve(res.statusCode)
        req.destroy()
      }).on('error', reject)
      req.flushHeaders()
    })
    expect(status).toBe(401)
    expect(read).not.toHaveBeenCalled()
  })

  it.each([
    ['not JSON', '{'],
    ['no person', { period: PERIOD }],
    ['another period', { person: 'ann', period: { start: '2025-01-01', end: '2025-12-31' } }],
    ['no measures in the list', ask('ann', { measures: [] })],
    ['a field nobody defined', ask('ann', { patient: 'p1' })],
    ['a body over 16 KB', ask('ann', { measures: ['x'.repeat(17_000)] })],
  ])('answers 400 to %s', async (_, body) => {
    const read = vi.fn(fine)
    const { post } = await start(read)
    expect((await post(body)).status).toBe(400)
    expect(read).not.toHaveBeenCalled()
  })

  it('answers 404 to an unknown person, measure or path', async () => {
    const { post, lines } = await start(fine)
    expect((await post(ask('Zebulon'))).status).toBe(404)
    expect((await post(ask('ann', { measures: [MEASURE_ID, 'cms/other'] }))).status).toBe(404)
    expect((await post(ask(), undefined, '/other')).status).toBe(404)
    expect(lines).toEqual([])
  })
})

describe('what comes back', () => {
  it('answers for every measure, or only those asked for', async () => {
    const { post, lines } = await start(fine)
    const all = await post(ask())
    expect(all.status).toBe(200)
    expect(all.statuses).toEqual(['met', 'met'])
    const one = JSON.parse((await post(ask('ann', { measures: [MEASURE_ID, MEASURE_ID] }))).text)
    expect(one).toEqual({
      results: [{
        measure: MEASURE_ID, version: '1.0.0', title: 'Example', group: 1, status: 'met', message: 'Your records show an HIV test result.',
        period: PERIOD, valueSetRelease: 'release 1', recordsLoadedAt: '2026-12-31T10:00:00.000Z', sources: ['synthetic'], rights: RIGHTS,
      }],
    })
    expect(lines).toHaveLength(3)
    expect(Object.keys(JSON.parse(lines[0])).sort()).toEqual(['durationMs', 'measure', 'person', 'status'])
  })

  it('could not check anything when the record could not be read', async () => {
    const { post, lines } = await start(async () => {
      throw new RecordError('incomplete')
    })
    expect(await post(ask())).toMatchObject({ status: 200, statuses: ['could_not_check', 'could_not_check'] })
    expect(lines.map((l) => JSON.parse(l).code)).toEqual(['incomplete', 'incomplete'])
  })

  it('gives two people who ask at once their own answers', async () => {
    // The same patient id for both, and the first to ask is the last to be read.
    const { post } = await start(async ({ clientId }) => {
      await new Promise((resolve) => setTimeout(resolve, clientId === 'ann' ? 30 : 0))
      return record({ active: clientId === 'ann' })
    })
    const original = console.error
    const answers = await Promise.all(['ann', 'ben', 'ann', 'ben'].map((who) => post(ask(who))))
    expect(answers.map((a) => a.statuses)).toEqual([['met', 'met'], ['worth_checking', 'worth_checking'], ['met', 'met'], ['worth_checking', 'worth_checking']])
    expect(console.error).toBe(original)
  })

  it('runs one engine call at a time', async () => {
    const { post } = await start(fine)
    engineCalls.most = 0
    await Promise.all([post(ask('ann')), post(ask('ben')), post(ask('ann'))])
    expect(engineCalls).toEqual({ running: 0, most: 1 })
  })

  it('lets no text from the record into the response, the log or the console', async () => {
    const printed = (['log', 'info', 'warn', 'error', 'debug'] as const).map((method) => vi.spyOn(console, method).mockImplementation(() => {}))
    const person = record({ name: [{ family: 'Zebulon' }] })
    const reader = await start(async () => {
      throw new Error('cannot read Zebulon')
    })
    const broken = {
      ...scorer,
      engine: { get entry() {
        console.error('Failed to locate typeInfo for Zebulon')
        console.log('Zebulon')
        throw new Error('cannot evaluate Zebulon')
      } } as unknown as Scorer['engine'],
    }
    const engine = await start(async () => person, broken)
    for (const { post, lines } of [reader, engine]) {
      const answer = await post(ask())
      expect(answer).toMatchObject({ status: 200, statuses: ['could_not_check', 'could_not_check'] })
      expect(lines).toHaveLength(2)
      expect(`${answer.text}${lines.join()}`).not.toContain('Zebulon')
    }
    for (const spy of printed) expect(spy).not.toHaveBeenCalled()
  })

  it('stops reading after 30 seconds, even if the reader does not', async () => {
    vi.useFakeTimers({ toFake: ['setTimeout', 'clearTimeout'] })
    let reading = (_: AbortSignal) => {}
    const began = new Promise<AbortSignal>((resolve) => (reading = resolve))
    const { post, lines } = await start((_, __, signal) => {
      reading(signal)
      return new Promise(() => {})
    })
    const answer = post(ask())
    const signal = await began
    vi.advanceTimersByTime(29_999)
    expect(signal.aborted).toBe(false)
    vi.advanceTimersByTime(1)
    expect(signal.aborted).toBe(true)
    expect(await answer).toMatchObject({ status: 200, statuses: ['could_not_check', 'could_not_check'] })
    expect(JSON.parse(lines[0]).code).toBe('timeout')
  })
})

describe('starting the service', () => {
  const root = fileURLToPath(new URL('../../..', import.meta.url))
  const run = (env: Record<string, string>) => {
    const { status, stderr } = spawnSync(process.execPath, ['--import', 'tsx', 'packages/check/src/main.ts'], { cwd: root, env: { PATH: process.env.PATH, ...env }, encoding: 'utf8', timeout: 20_000 })
    return { status, stderr }
  }

  it('refuses missing settings, a short secret, and logins kept in the repository', async () => {
    const people = join(await mkdtemp(join(tmpdir(), 'oq-people-')), 'people.json')
    await writeFile(people, '{"ann": {"clientSecret": "Zebulon"}')
    const settings = { CHECK_SECRET: SECRET, CHECK_PEOPLE: people, CHECK_VALUE_SETS: 'none', VALUE_SET_RELEASE: 'release 1' }
    expect(run({})).toEqual({ status: 1, stderr: 'CHECK_SECRET is not set\n' })
    expect(run({ ...settings, CHECK_SECRET: 'short' })).toEqual({ status: 1, stderr: 'CHECK_SECRET must have 32 characters or more\n' })
    expect(run({ ...settings, CHECK_PEOPLE: 'package.json' })).toEqual({ status: 1, stderr: 'CHECK_PEOPLE must be a file outside this repository\n' })
    // The file holds secrets, so a syntax error in it is not quoted.
    expect(run(settings)).toEqual({ status: 1, stderr: 'CHECK_PEOPLE is not a JSON object of person key to baseUrl, clientId and clientSecret\n' })
  }, 60_000)
})
