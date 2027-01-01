import { createHash, timingSafeEqual } from 'node:crypto'
import { createServer, type IncomingMessage, type Server, type ServerResponse } from 'node:http'
import type { Scorer } from '@openquality/runner'
import { z } from 'zod'
import { RecordError, readRecord, type Login } from './record.js'
import { checkRecord, notChecked, type CheckResult, type PersonRecord } from './result.js'

/** The service. It keeps no record after a request, and writes no record anywhere. */

export interface CheckServerOptions {
  secret: string
  people: Map<string, Login>
  valueSetRelease: string
  measures: Map<string, { scorer: Scorer; rights: CheckResult['rights'] }>
  read?: typeof readRecord
  /** Must not write through `console`, which is silenced while the engine runs. */
  log?: (line: string) => void
}

const READ_MS = 30_000
const MAX_BODY = 16 * 1024

const Body = z.strictObject({
  person: z.string().min(1),
  // The one period these measures are run for.
  period: z.strictObject({ start: z.literal('2026-01-01'), end: z.literal('2026-12-31') }),
  measures: z.array(z.string()).min(1).optional(),
})

const ERRORS = { 400: 'bad request', 401: 'unauthorized', 404: 'not found', 500: 'internal error' } as const

/** Ends a request with an answer that says nothing about why. */
class Refusal extends Error {
  constructor(readonly status: keyof typeof ERRORS) {
    super(ERRORS[status])
  }
}

const digest = (text: string) => createHash('sha256').update(text).digest()

async function readBody(req: IncomingMessage): Promise<z.infer<typeof Body>> {
  const chunks: Buffer[] = []
  let size = 0
  for await (const chunk of req.iterator({ destroyOnReturn: false })) {
    size += chunk.length
    if (size > MAX_BODY) throw new Refusal(400)
    chunks.push(chunk)
  }
  try {
    return Body.parse(JSON.parse(Buffer.concat(chunks).toString('utf8')))
  } catch {
    throw new Refusal(400)
  }
}

/** Reads within the time limit, whether or not the reader heeds the signal. */
async function readInTime(read: typeof readRecord, login: Login, types: ReadonlySet<string>): Promise<PersonRecord> {
  const controller = new AbortController()
  let timer: NodeJS.Timeout | undefined
  const late = new Promise<never>((_, reject) => {
    timer = setTimeout(() => {
      reject(new RecordError('timeout'))
      controller.abort()
    }, READ_MS)
  })
  try {
    return await Promise.race([read(login, types, controller.signal), late])
  } finally {
    clearTimeout(timer)
  }
}

const METHODS = ['log', 'info', 'warn', 'error', 'debug', 'trace', 'dir'] as const

/** The engine prints parts of a record it does not understand. */
async function silently<T>(run: () => Promise<T>): Promise<T> {
  const kept = METHODS.map((method) => [method, console[method]] as const)
  for (const method of METHODS) console[method] = () => {}
  try {
    return await run()
  } finally {
    for (const [method, own] of kept) console[method] = own as typeof console.log
  }
}

export function createCheckServer(options: CheckServerOptions): Server {
  const { people, measures, valueSetRelease, read = readRecord, log = (line: string) => void process.stdout.write(`${line}\n`) } = options
  const expected = digest(`Bearer ${options.secret}`)

  // One engine call at a time, so that no two records are in it together.
  let last: Promise<unknown> = Promise.resolve()
  const inTurn = <T>(run: () => Promise<T>): Promise<T> => {
    const mine = last.then(() => silently(run))
    last = mine.catch(() => {})
    return mine
  }

  async function check(req: IncomingMessage): Promise<{ results: CheckResult[] }> {
    if (!timingSafeEqual(digest(req.headers.authorization ?? ''), expected)) throw new Refusal(401)
    if (req.method !== 'POST' || req.url !== '/check') throw new Refusal(404)
    const { person, period, measures: asked } = await readBody(req)
    const login = people.get(person)
    const chosen = [...new Set(asked ?? measures.keys())].map((id) => measures.get(id))
    if (!login || !chosen.every((m) => m !== undefined)) throw new Refusal(404)

    const report = (results: CheckResult[], since: number, code?: string) => {
      const durationMs = Math.round(performance.now() - since)
      for (const { measure, status } of results) log(JSON.stringify({ person, measure, status, durationMs, ...(code ? { code } : {}) }))
      return results
    }

    const began = performance.now()
    let record: PersonRecord
    try {
      record = await readInTime(read, login, new Set(chosen.flatMap(({ scorer }) => [...scorer.types])))
    } catch (err) {
      const code = err instanceof RecordError ? err.code : 'internal'
      return { results: chosen.flatMap(({ scorer, rights }) => report(notChecked(scorer, rights, period, valueSetRelease), began, code)) }
    }
    const results: CheckResult[] = []
    for (const { scorer, rights } of chosen) {
      const since = performance.now()
      const found = await inTurn(() => checkRecord(scorer, rights, record, period, valueSetRelease))
      results.push(...report(found, since, found.some((r) => r.status === 'could_not_check') ? 'not_checked' : undefined))
    }
    return { results }
  }

  const send = (res: ServerResponse, status: number, body: unknown) =>
    // A refused request may still be sending its body, so its connection is not reused.
    res.writeHead(status, { 'content-type': 'application/json', 'cache-control': 'no-store', ...(status === 200 ? {} : { connection: 'close' }) }).end(JSON.stringify(body))

  return createServer((req, res) => {
    check(req).then(
      (body) => send(res, 200, body),
      (err) => {
        const status = err instanceof Refusal ? err.status : 500
        send(res, status, { error: ERRORS[status] })
      },
    )
  })
}
