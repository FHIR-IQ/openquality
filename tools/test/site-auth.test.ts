import { createHash } from 'node:crypto'
import { describe, expect, it } from 'vitest'
import { createAuth, safeNext, seal, unseal, type AuthConfig } from '../../site/api/_auth.js'

const config: AuthConfig = { clientId: 'client', clientSecret: 'shh', sessionSecret: 's'.repeat(40), origin: 'https://openquality.us' }
const NOW = 1_800_000_000_000

/** GitHub, as far as sign-in needs it. Records what was asked of it. */
function github(over: { token?: unknown; user?: unknown; userStatus?: number } = {}) {
  const calls: { url: string; init: RequestInit }[] = []
  const fetcher = (async (url: string | URL | Request, init: RequestInit = {}) => {
    calls.push({ url: String(url), init })
    if (String(url).endsWith('/access_token')) return Response.json(over.token ?? { access_token: 'gho_x' })
    if (String(url).endsWith('/user')) return Response.json(over.user ?? { id: 7, login: 'octo-cat', email: 'x@example.org' }, { status: over.userStatus ?? 200 })
    return new Response(null, { status: 204 })
  }) as typeof fetch
  return { calls, fetcher }
}

const cookies = (response: Response) =>
  Object.fromEntries(response.headers.getSetCookie().map((c) => [c.slice(0, c.indexOf('=')), c.slice(c.indexOf('=') + 1).split(';')[0]]))
const get = (path: string, cookie = '') => new Request(`https://openquality.us/api/auth/${path}`, { headers: { cookie } })

async function begin(auth: (r: Request) => Promise<Response>, next = '/explore') {
  const response = await auth(get(`login?next=${encodeURIComponent(next)}`))
  return { response, to: new URL(response.headers.get('location')!), cookie: `__Host-oq_login=${cookies(response)['__Host-oq_login']}` }
}

describe('safeNext', () => {
  it('keeps a path on this site', () => expect(safeNext('/measures/x?a=1#b')).toBe('/measures/x?a=1#b'))
  it.each(['https://evil.example', '//evil.example', '/\\evil.example', '\\\\evil.example', 'javascript:alert(1)', '/\t/evil.example', '', null, '/api/auth/login'])(
    'sends %j to the account page', (value) => expect(safeNext(value)).toBe('/account'))
})

describe('seal', () => {
  const secret = config.sessionSecret
  it('round-trips', () => expect(unseal('session', seal('session', { login: 'a' }, secret, NOW + 1), secret, NOW)).toMatchObject({ login: 'a' }))
  it('refuses an expired value', () => expect(unseal('session', seal('session', { login: 'a' }, secret, NOW), secret, NOW)).toBeNull())
  it('refuses a value sealed for another purpose', () => expect(unseal('session', seal('login', { login: 'a' }, secret, NOW + 1), secret, NOW)).toBeNull())
  it('refuses another key', () => expect(unseal('session', seal('session', { login: 'a' }, 'z'.repeat(40), NOW + 1), secret, NOW)).toBeNull())
  it('refuses an edited payload', () => {
    const [, mac] = seal('session', { login: 'a' }, secret, NOW + 1).split('.')
    const forged = Buffer.from(JSON.stringify({ p: 'session', exp: NOW + 1, login: 'admin' })).toString('base64url')
    expect(unseal('session', `${forged}.${mac}`, secret, NOW)).toBeNull()
  })
  it.each(['', '.', 'a', 'a.b', 'a.b.c', undefined])('refuses %j without throwing', (value) => expect(unseal('session', value, secret, NOW)).toBeNull())
})

describe('sign in', () => {
  it('sends the visitor to GitHub asking for no scope', async () => {
    const { response, to } = await begin(createAuth(config, github().fetcher, () => NOW))
    expect(response.status).toBe(302)
    expect(to.origin + to.pathname).toBe('https://github.com/login/oauth/authorize')
    expect(to.searchParams.has('scope')).toBe(false)
    expect(to.searchParams.get('redirect_uri')).toBe('https://openquality.us/api/auth/callback')
    expect(to.searchParams.get('code_challenge_method')).toBe('S256')
    expect(response.headers.getSetCookie()[0]).toMatch(/HttpOnly; Secure; SameSite=Lax/)
  })

  it('signs in, returns to the page, keeps only the login, and revokes the token', async () => {
    const hub = github()
    const auth = createAuth(config, hub.fetcher, () => NOW)
    const { to, cookie } = await begin(auth)
    const done = await auth(get(`callback?code=c&state=${to.searchParams.get('state')}`, cookie))
    expect(done.status).toBe(302)
    expect(done.headers.get('location')).toBe('https://openquality.us/explore')
    const set = cookies(done)
    expect(set.oq_user).toBe('octo-cat')
    expect(set['__Host-oq_login']).toBe('')
    const stored = JSON.parse(Buffer.from(set['__Host-oq_session'].split('.')[0], 'base64url').toString())
    expect(Object.keys(stored).sort()).toEqual(['exp', 'login', 'p'])
    expect(JSON.stringify([...done.headers])).not.toContain('gho_x')
    expect(hub.calls.at(-1)).toMatchObject({ url: 'https://api.github.com/applications/client/token', init: { method: 'DELETE' } })
    const { code_verifier } = JSON.parse(String(hub.calls[0].init.body))
    expect(to.searchParams.get('code_challenge')).toBe(createHash('sha256').update(code_verifier).digest('base64url'))
    const session = done.headers.getSetCookie().find((c) => c.startsWith('__Host-oq_session='))
    expect(session).toMatch(/; Path=\/; Max-Age=2592000; HttpOnly; Secure; SameSite=Lax$/)
    const me = await auth(get('me', `__Host-oq_session=${set['__Host-oq_session']}`))
    expect(await me.json()).toEqual({ configured: true, login: 'octo-cat' })
    expect(me.headers.get('cache-control')).toBe('no-store')
  })

  it('refuses a callback whose state is not the one this browser was given', async () => {
    const hub = github()
    const auth = createAuth(config, hub.fetcher, () => NOW)
    const { cookie } = await begin(auth)
    for (const [query, jar] of [['code=c&state=other', cookie], ['code=c&state=', cookie], ['code=c', cookie], ['code=c&state=x', '']]) {
      const done = await auth(get(`callback?${query}`, jar))
      expect(done.headers.get('location')).toBe('https://openquality.us/account?error=state')
      expect(cookies(done)['__Host-oq_session']).toBeUndefined()
    }
    expect(hub.calls).toHaveLength(0)
  })

  it('reports a refusal by the visitor and a failure at GitHub', async () => {
    for (const [hub, query, error] of [
      [github(), 'error=access_denied', 'denied'],
      [github({ token: { error: 'bad_verification_code' } }), 'code=c', 'github'],
      [github({ userStatus: 500 }), 'code=c', 'github'],
      [github({ user: { login: 'a; Domain=evil' } }), 'code=c', 'github'],
    ] as const) {
      const auth = createAuth(config, hub.fetcher, () => NOW)
      const { to, cookie } = await begin(auth)
      const done = await auth(get(`callback?${query}&state=${to.searchParams.get('state')}`, cookie))
      expect(done.headers.get('location')).toBe(`https://openquality.us/account?error=${error}`)
      expect(cookies(done)['__Host-oq_session']).toBeUndefined()
    }
  })

  it('revokes the token when the profile cannot be read', async () => {
    const hub = github()
    const auth = createAuth(config, (async (url: string, init: RequestInit) => {
      const answer = await hub.fetcher(url, init)
      if (url.endsWith('/user')) throw new Error('reset')
      return answer
    }) as unknown as typeof fetch, () => NOW)
    const { to, cookie } = await begin(auth)
    const done = await auth(get(`callback?code=c&state=${to.searchParams.get('state')}`, cookie))
    expect(done.headers.get('location')).toBe('https://openquality.us/account?error=github')
    expect(hub.calls.at(-1)).toMatchObject({ url: 'https://api.github.com/applications/client/token', init: { method: 'DELETE' } })
  })

  it('does not fail a sign-in when GitHub cannot be reached', async () => {
    const auth = createAuth(config, (async () => { throw new Error('offline') }) as unknown as typeof fetch, () => NOW)
    const { to, cookie } = await begin(auth)
    const done = await auth(get(`callback?code=c&state=${to.searchParams.get('state')}`, cookie))
    expect(done.headers.get('location')).toBe('https://openquality.us/account?error=github')
  })
})

describe('sign out', () => {
  const out = (headers: Record<string, string>) => new Request('https://openquality.us/api/auth/logout', { method: 'POST', headers })
  it('clears both cookies', async () => {
    const done = await createAuth(config, github().fetcher, () => NOW)(out({ origin: 'https://openquality.us' }))
    expect(done.status).toBe(303)
    expect(cookies(done)).toEqual({ '__Host-oq_session': '', oq_user: '' })
  })
  it('refuses another site', async () => {
    const auth = createAuth(config, github().fetcher, () => NOW)
    expect((await auth(out({ origin: 'https://evil.example' }))).status).toBe(403)
    expect((await auth(out({}))).status).toBe(403)
    expect((await auth(get('logout'))).status).toBe(404)
  })
})

describe('without settings', () => {
  it('says so instead of failing', async () => {
    for (const missing of [{ clientId: '' }, { clientSecret: '' }, { sessionSecret: 'short' }]) {
      const auth = createAuth({ ...config, ...missing }, github().fetcher, () => NOW)
      expect((await auth(get('login'))).headers.get('location')).toBe('https://openquality.us/account?error=unavailable')
      expect(await (await auth(get('me'))).json()).toEqual({ configured: false, login: null })
    }
  })
})
