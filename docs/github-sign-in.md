# Sign in with GitHub

How to switch it on. Until then the site works as before, and `/account` says that sign-in is off.

## What it is

Four routes under `/api/auth`, in [site/api/_auth.ts](../site/api/_auth.ts). There is no database. A visitor's
GitHub name is kept in a signed cookie for 30 days. GitHub is asked for no scope, so only the public profile can be
read, and the site asks GitHub to cancel the access token right after that.

## Switch it on

A maintainer does this once. The two secrets go only into Vercel, never into the repository or a chat.

1. In GitHub, open the organization's settings, then **Developer settings**, **OAuth apps**, **New OAuth app**.
   - Homepage URL: `https://openquality.us`
   - Authorization callback URL: `https://openquality.us/api/auth/callback`
   - Leave **Enable Device Flow** off.
2. Generate a client secret.
3. In the Vercel project, add these environment variables for **Production**, marked sensitive:

| Name | Value |
|---|---|
| `GITHUB_OAUTH_CLIENT_ID` | the client ID |
| `GITHUB_OAUTH_CLIENT_SECRET` | the client secret |
| `SESSION_SECRET` | the output of `openssl rand -base64 48` |

4. Deploy again. Open `https://openquality.us/account` and sign in.

Preview deployments have other addresses, and GitHub sends visitors only to the registered one. Leave the variables
out of Preview.

## Change or stop it

- To sign everyone out, replace `SESSION_SECRET` and deploy.
- To switch it off, remove any of the three variables and deploy.

## Try it on your computer

Register a second OAuth app with the callback `http://localhost:3000/api/auth/callback`. Put its values and
`SITE_ORIGIN=http://localhost:3000` in `site/.env.local`, which git ignores, and run `vercel dev` in `site/`.
