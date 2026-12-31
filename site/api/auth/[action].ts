import { createAuth } from '../_auth.js'

/** /api/auth/login, /callback, /me and /logout. Setup: docs/github-sign-in.md. */
const handle = createAuth({
  clientId: process.env.GITHUB_OAUTH_CLIENT_ID ?? '',
  clientSecret: process.env.GITHUB_OAUTH_CLIENT_SECRET ?? '',
  sessionSecret: process.env.SESSION_SECRET ?? '',
  origin: process.env.SITE_ORIGIN || 'https://openquality.us',
})

export const GET = handle
export const POST = handle
