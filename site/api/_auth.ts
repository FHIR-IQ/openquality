import { createHash, createHmac, randomBytes, timingSafeEqual } from 'node:crypto'

/**
 * Sign in with GitHub, without a database.
 *
 * It asks GitHub for no scope, so it can only read a public profile. It keeps the
 * GitHub login in a signed cookie, revokes the access token, and stores nothing on
 * a server. Vercel does not serve files in api/ whose name starts with `_`.
 */
export interface AuthConfig {
  clientId: string
  clientSecret: string
  /** Signs the cookies. At least 32 characters. */
  sessionSecret: string
  /** The one origin registered with GitHub as the callback. */
  origin: string
}

const LOGIN = '__Host-oq_login'
const SESSION = '__Host-oq_session'
/** Readable by the page, so the menu can show a name. Never trusted by a server. */
const SHOWN = 'oq_user'
const TEN_MINUTES = 600
const THIRTY_DAYS = 30 * 24 * 3600

const sign = (body: string, secret: string) => createHmac('sha256', secret).update(body).digest()

export function seal(purpose: string, value: Record<string, string>, secret: string, expires: number): string {
  const body = Buffer.from(JSON.stringify({ ...value, p: purpose, exp: expires })).toString('base64url')
  return `${body}.${sign(body, secret).toString('base64url')}`
}

export function unseal(purpose: string, sealed: string | undefined, secret: string, now: number): Record<string, string> | null {
  const parts = (sealed ?? '').split('.')
  if (parts.length !== 2) return null
  const given = Buffer.from(parts[1], 'base64url')
  const wanted = sign(parts[0], secret)
  if (given.length !== wanted.length || !timingSafeEqual(given, wanted)) return null
  try {
    const value = JSON.parse(Buffer.from(parts[0], 'base64url').toString('utf8'))
    return value.p === purpose && typeof value.exp === 'number' && value.exp > now ? value : null
  } catch {
    return null
  }
}

/** Where to go after signing in: a page of this site, or the account page. */
export function safeNext(next: string | null): string {
  const fallback = '/account'
  if (!next || !/^\/(?![/\\])[\x21-\x7e]*$/.test(next)) return fallback
  const url = new URL(next, 'https://site.invalid')
  if (url.origin !== 'https://site.invalid' || url.pathname.startsWith('/api/')) return fallback
  return url.pathname + url.search + url.hash
}

function readCookie(request: Request, name: string): string | undefined {
  for (const pair of (request.headers.get('cookie') ?? '').split(';')) {
    const at = pair.indexOf('=')
    if (at > 0 && pair.slice(0, at).trim() === name) return pair.slice(at + 1).trim()
  }
  return undefined
}

const secret = (name: string, value: string, age: number) => `${name}=${value}; Path=/; Max-Age=${age}; HttpOnly; Secure; SameSite=Lax`
const shown = (value: string, age: number) => `${SHOWN}=${value}; Path=/; Max-Age=${age}; Secure; SameSite=Lax`

export function createAuth(config: AuthConfig, fetcher: typeof fetch = fetch, now: () => number = Date.now): (request: Request) => Promise<Response> {
  const configured = Boolean(config.clientId && config.clientSecret && config.sessionSecret.length >= 32)

  const go = (path: string, cookies: string[] = [], status = 302) => {
    const headers = new Headers({ location: config.origin + path, 'cache-control': 'no-store' })
    for (const cookie of cookies) headers.append('set-cookie', cookie)
    return new Response(null, { status, headers })
  }
  const fail = (error: string) => go(`/account?error=${error}`, [secret(LOGIN, '', 0)])

  function login(url: URL): Response {
    const state = randomBytes(24).toString('base64url')
    const verifier = randomBytes(32).toString('base64url')
    const to = new URL('https://github.com/login/oauth/authorize')
    to.search = new URLSearchParams({
      client_id: config.clientId,
      redirect_uri: `${config.origin}/api/auth/callback`,
      state,
      code_challenge: createHash('sha256').update(verifier).digest('base64url'),
      code_challenge_method: 'S256',
    }).toString()
    const kept = seal('login', { state, verifier, next: safeNext(url.searchParams.get('next')) }, config.sessionSecret, now() + TEN_MINUTES * 1000)
    return new Response(null, { status: 302, headers: { location: to.href, 'cache-control': 'no-store', 'set-cookie': secret(LOGIN, kept, TEN_MINUTES) } })
  }

  /** The visitor's GitHub login, or null when GitHub did not confirm one. */
  async function whoSigned(code: string, verifier: string): Promise<string | null> {
    try {
      const answer = await fetcher('https://github.com/login/oauth/access_token', {
        method: 'POST',
        headers: { accept: 'application/json', 'content-type': 'application/json' },
        body: JSON.stringify({
          client_id: config.clientId, client_secret: config.clientSecret, code,
          redirect_uri: `${config.origin}/api/auth/callback`, code_verifier: verifier,
        }),
      })
      const token = ((await answer.json()) as { access_token?: unknown }).access_token
      if (typeof token !== 'string') return null
      const api = { accept: 'application/vnd.github+json', 'user-agent': 'openquality-site' }
      try {
        const profile = await fetcher('https://api.github.com/user', { headers: { ...api, authorization: `Bearer ${token}` } })
        const name = profile.ok ? ((await profile.json()) as { login?: unknown }).login : null
        return typeof name === 'string' && /^[A-Za-z0-9_-]{1,64}$/.test(name) ? name : null
      } finally {
        // The token has done its one job, or failed at it. A failure to revoke it must not undo the sign-in.
        await fetcher(`https://api.github.com/applications/${config.clientId}/token`, {
          method: 'DELETE',
          headers: { ...api, authorization: `Basic ${Buffer.from(`${config.clientId}:${config.clientSecret}`).toString('base64')}` },
          body: JSON.stringify({ access_token: token }),
        }).catch(() => undefined)
      }
    } catch {
      return null
    }
  }

  async function callback(request: Request, url: URL): Promise<Response> {
    const kept = unseal('login', readCookie(request, LOGIN), config.sessionSecret, now())
    if (!kept || url.searchParams.get('state') !== kept.state) return fail('state')
    const code = url.searchParams.get('code')
    if (!code) return fail('denied')
    const name = await whoSigned(code, kept.verifier)
    if (!name) return fail('github')
    const session = seal('session', { login: name }, config.sessionSecret, now() + THIRTY_DAYS * 1000)
    return go(safeNext(kept.next), [secret(LOGIN, '', 0), secret(SESSION, session, THIRTY_DAYS), shown(name, THIRTY_DAYS)])
  }

  return async (request) => {
    const url = new URL(request.url)
    const action = `${request.method} ${url.pathname.split('/').pop()}`
    if (action === 'GET me') {
      const session = configured ? unseal('session', readCookie(request, SESSION), config.sessionSecret, now()) : null
      return Response.json({ configured, login: session?.login ?? null }, { headers: { 'cache-control': 'no-store' } })
    }
    if (action === 'POST logout') {
      if (request.headers.get('origin') !== config.origin) return new Response('Sign out from the site itself.\n', { status: 403 })
      return go('/account', [secret(SESSION, '', 0), shown('', 0)], 303)
    }
    if (action !== 'GET login' && action !== 'GET callback') return new Response('Not found\n', { status: 404 })
    if (!configured) return go('/account?error=unavailable')
    return action === 'GET login' ? login(url) : callback(request, url)
  }
}
