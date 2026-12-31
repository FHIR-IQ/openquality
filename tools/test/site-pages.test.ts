import { existsSync, readFileSync, readdirSync } from 'node:fs'
import { extname, join } from 'node:path'
import { describe, expect, it } from 'vitest'

const SITE = join(import.meta.dirname, '../../site')
const pages = new Map<string, string>()
for (const dir of ['', 'knowledge', 'learn', 'measures']) {
  for (const file of readdirSync(join(SITE, dir)).filter((f) => f.endsWith('.html'))) {
    pages.set(`/${join(dir, file.replace(/(^index)?\.html$/, ''))}`.replace(/\/\.$/, '/'), readFileSync(join(SITE, dir, file), 'utf8'))
  }
}
const { redirects, rewrites } = JSON.parse(readFileSync(join(SITE, 'vercel.json'), 'utf8')) as Record<string, { source: string }[]>
const routed = new Set([...redirects, ...rewrites].map((r) => r.source))
const decode = (text: string) => text.replace(/&amp;/g, '&').replace(/&quot;/g, '"')

describe('the published pages', () => {
  it('link only to pages and headings that exist', () => {
    const ids = new Map([...pages].map(([path, html]) => [path, new Set([...html.matchAll(/ id="([^"]+)"/g)].map((m) => m[1]))]))
    const broken = new Set<string>()
    for (const [from, html] of pages) {
      for (const [, raw] of html.matchAll(/<a [^>]*?href="([/#][^"]*)"/g)) {
        const url = new URL(decode(raw), `https://site.invalid${from}`)
        const path = url.pathname
        if (path.startsWith('/api/auth/') || routed.has(path)) continue
        // library.js opens the measure a fragment names, so those rows are not in the markup.
        const file = extname(path) && existsSync(join(SITE, path))
        const heading = !url.hash || path === '/library' || ids.get(path)?.has(decodeURIComponent(url.hash.slice(1)))
        if (!file && !(pages.has(path) && heading)) broken.add(`${from} -> ${raw}`)
      }
    }
    expect([...broken]).toEqual([])
  })

  it('carry no inline script, which the security policy would block', () => {
    for (const [path, html] of pages) expect(html.match(/<script(?![^>]*\ssrc=)|\son[a-z]+="/g), path).toBeNull()
  })

  it('are all in the sitemap', () => {
    const map = readFileSync(join(SITE, 'sitemap.xml'), 'utf8')
    for (const path of pages.keys()) if (path !== '/account') expect(map, path).toContain(`<loc>https://openquality.us${path}</loc>`)
  })
})
