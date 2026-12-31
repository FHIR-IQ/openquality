/** Renders docs/guides/*.md at /learn, and the recommendations in docs/guides/data/guidelines.yaml. */
import { mkdir, readFile, readdir, rm, writeFile } from 'node:fs/promises'
import { Marked, Renderer } from 'marked'
import { parse } from 'yaml'
import { ENTRY_STYLE, REPO, SITE, esc, pageOpen } from './chrome.js'

const SOURCE = 'docs/guides'
const OUT = 'site/learn'
const SECTIONS = ['Start here', 'Measures', 'Data', 'Standards']

export interface Recommendation {
  id: string; body: string; topic: string; grade?: string; published: string; status: string; population: string
  statement: string; url: string
  measures: { package: string; relation: string; detail: string }[]
}
export interface Guidelines {
  asOf: string
  scanned: { body: string; what: string; url: string; date: string }[]
  recommendations: Recommendation[]
  cmsChanges: { topic: string; change: string; effective: string; url: string; packages: string[] }[]
}

export const RELATIONS: Record<string, string> = {
  same: 'Matches', narrower: 'Measure is narrower', broader: 'Measure is broader', older: 'Measure follows an older version', different: 'Measure asks something else',
}

export const readGuidelines = async (): Promise<Guidelines> => parse(await readFile(`${SOURCE}/data/guidelines.yaml`, 'utf8'))

const STYLE = `${ENTRY_STYLE}
  .toc{font-size:14px; max-width:760px; margin:24px 0 0; padding:0 0 0 18px; color:var(--muted)}
  .toc a{color:var(--muted); text-decoration:none} .toc a:hover{color:var(--accent)}
  .shelf{padding:26px 0; border-top:1px solid var(--hairline)}
  .shelf h2{font-size:22px; font-weight:600; letter-spacing:-.02em; margin:0 0 16px}
  .cards{display:grid; grid-template-columns:repeat(auto-fill,minmax(270px,1fr)); gap:14px}
  .card{display:block; background:var(--surface); border:1px solid var(--hairline); border-radius:var(--radius); padding:16px 18px; text-decoration:none}
  .card:hover{border-color:var(--accent)}
  .card b{font-weight:600; font-size:16px} .card p{margin:6px 0 0; font-size:14px; line-height:1.55; color:var(--muted)}
`

const slugify = (text: string) => text.toLowerCase().replace(/<[^>]+>|&[a-z]+;/g, '').replace(/[^a-z0-9]+/g, '-').replace(/^-|-$/g, '')

const footer = `<footer>
    Generated from <code>docs/guides</code> by <code>pnpm build-library</code>. Found a mistake? <a href="${REPO}/issues/new">Tell us</a>.
    Open Quality is not a measure steward and is not affiliated with or endorsed by CMS, NCQA, or HL7.
  </footer>
</div>
</body>
</html>
`

interface Guide { slug: string; title: string; summary: string; section: string; order: number; checked: string; body: string }

async function readGuides(): Promise<Guide[]> {
  const guides: Guide[] = []
  for (const file of (await readdir(SOURCE)).filter((f) => f.endsWith('.md')).sort()) {
    const m = /^---\r?\n([\s\S]*?)\r?\n---\r?\n([\s\S]*)$/.exec(await readFile(`${SOURCE}/${file}`, 'utf8'))
    if (!m) throw new Error(`${SOURCE}/${file} has no front matter`)
    const guide = { slug: file.replace(/\.md$/, ''), ...parse(m[1]), body: m[2] } as Guide
    if (!SECTIONS.includes(guide.section)) throw new Error(`${SOURCE}/${file}: section must be one of ${SECTIONS.join(', ')}`)
    guides.push(guide)
  }
  return guides.sort((a, b) => SECTIONS.indexOf(a.section) - SECTIONS.indexOf(b.section) || a.order - b.order || a.slug.localeCompare(b.slug))
}

function article(guide: Guide): string {
  const renderer = new Renderer()
  const headings: { id: string; text: string }[] = []
  // Raw HTML is shown as text, for the reason makeMarkdown in build-library.ts gives.
  renderer.html = ({ text }: { text: string }) => esc(text)
  renderer.heading = function ({ tokens, depth }) {
    const text = this.parser.parseInline(tokens)
    const id = slugify(text)
    if (depth === 2) headings.push({ id, text })
    return `<h${depth} id="${id}">${text}</h${depth}>\n`
  }
  const html = new Marked({ renderer, gfm: true }).parse(guide.body) as string
  return `${pageOpen({ title: `${guide.title} — Open Quality`, description: guide.summary, canonical: `${SITE}/learn/${guide.slug}`, extraStyle: STYLE })}
<div class="wrap">
  <div class="crumbs"><a href="/learn">Learn</a> &nbsp;/&nbsp; ${esc(guide.section)}</div>
  <div class="entry-head">
    <h1>${esc(guide.title)}</h1>
    <div class="facts"><span class="fact">Facts checked by an AI agent ${esc(guide.checked)}</span><span class="fact">Not reviewed by a human expert</span>
      <a class="fact" href="${REPO}/blob/main/${SOURCE}/${guide.slug}.md">Source</a></div>
    <ul class="toc">${headings.map((h) => `<li><a href="#${h.id}">${h.text}</a></li>`).join('')}</ul>
  </div>
  <article class="prose">
${html}
  </article>
  ${footer}`
}

function guidelinesPage(g: Guidelines, pages: Map<string, { url: string; title: string }>): string {
  const bodies = [...new Set(g.recommendations.map((r) => r.body))]
  const link = (id: string) => {
    const page = pages.get(id)
    return page ? `<a href="${page.url}">${esc(page.title)}</a>` : `<code>${esc(id)}</code>`
  }
  const row = (r: Recommendation) => `<tr id="${esc(r.id)}">
<td><a href="${esc(r.url)}" rel="noopener">${esc(r.topic)}</a><br>${esc([r.grade && `Grade ${r.grade}`, r.published, r.status !== 'final' && r.status].filter(Boolean).join(' · '))}</td>
<td>${r.population ? `<b>${esc(r.population)}.</b> ` : ''}${esc(r.statement)}</td>
<td>${r.measures.length ? r.measures.map((m) => `<p>${link(m.package)}<br><b>${esc(RELATIONS[m.relation] ?? m.relation)}.</b> ${esc(m.detail)}</p>`).join('') : 'No package here'}</td></tr>`
  const covered = g.recommendations.filter((r) => r.measures.length).length
  return `${pageOpen({ title: 'Guidelines and measures — Open Quality', description: 'Current clinical recommendations beside the measures that touch them, and where the two differ.', canonical: `${SITE}/learn/guidelines`, extraStyle: `${STYLE}
  .prose.wide{max-width:none} .prose td{vertical-align:top} .prose td p{margin:0 0 10px} .prose td:nth-child(1){min-width:190px} .prose td:nth-child(2){min-width:260px}` })}
<div class="wrap">
  <div class="crumbs"><a href="/learn">Learn</a> &nbsp;/&nbsp; Measures</div>
  <div class="entry-head">
    <h1>Guidelines and measures</h1>
    <div class="facts"><span class="fact">Read ${esc(g.asOf)}</span><span class="fact">${g.recommendations.length} recommendations</span><span class="fact">${covered} touch a measure here</span></div>
    <ul class="toc">${bodies.map((b) => `<li><a href="#${slugify(b)}">${esc(b)}</a></li>`).join('')}<li><a href="#cms-changes">CMS rule changes</a></li><li><a href="#read">What was read</a></li></ul>
  </div>
  <article class="prose wide">
  <p>A measure is written once and updated yearly. The recommendation behind it can move first. This page puts the two side by side and says where they differ. The statements are short summaries in our words: open the link for the recommendation itself.</p>
  <p>An AI agent read the sources and compared them with the measure logic. No clinician has reviewed the comparison. It is not clinical advice, and a difference is not a reason to change a measure you report.</p>
  ${bodies.map((b) => `<h2 id="${slugify(b)}">${esc(b)}</h2>
  <table><thead><tr><th>Topic</th><th>Recommendation</th><th>Measures here</th></tr></thead><tbody>${g.recommendations.filter((r) => r.body === b).map(row).join('\n')}</tbody></table>`).join('\n')}
  <h2 id="cms-changes">CMS rule changes</h2>
  <table><thead><tr><th>Topic</th><th>Change</th><th>Measures here</th></tr></thead><tbody>${g.cmsChanges.map((c) => `<tr><td><a href="${esc(c.url)}" rel="noopener">${esc(c.topic)}</a><br>${esc(String(c.effective))}</td><td>${esc(c.change)}</td><td>${(c.packages ?? []).map(link).join('<br>') || 'No package here'}</td></tr>`).join('\n')}</tbody></table>
  <h2 id="read">What was read</h2>
  <ul>${g.scanned.map((s) => `<li>${esc(s.body)}: <a href="${esc(s.url)}" rel="noopener">${esc(s.what)}</a> (${esc(String(s.date))})</li>`).join('')}</ul>
  </article>
  ${footer}`
}

/** Writes every guide page. Returns their paths, for the sitemap. */
export async function buildGuides(guidelines: Guidelines, pages: Map<string, { url: string; title: string }>): Promise<string[]> {
  const guides = await readGuides()
  await rm(OUT, { recursive: true, force: true })
  await mkdir(OUT, { recursive: true })
  for (const guide of guides) await writeFile(`${OUT}/${guide.slug}.html`, article(guide))
  await writeFile(`${OUT}/guidelines.html`, guidelinesPage(guidelines, pages))

  const cards = [...guides, { slug: 'guidelines', title: 'Guidelines and measures', section: 'Measures', summary: 'Current recommendations from USPSTF, CDC and others, beside the measures that touch them.' }]
  await writeFile('site/learn.html', `${pageOpen({ title: 'Learn — Open Quality', description: 'Guides to quality measures, the data behind them, and the standards they use.', canonical: `${SITE}/learn`, extraStyle: STYLE })}
<div class="wrap">
  <header><h1>Learn</h1><p class="lede">How quality measures work, what goes wrong in the data behind them, and the standards that carry it. New here? Start with the <a href="/learn/quick-start-claude-code">quick start</a>. An AI agent wrote these guides, and no human expert has reviewed them.</p></header>
  ${SECTIONS.map((s) => `<section class="shelf"><h2>${s}</h2><div class="cards">${cards.filter((c) => c.section === s).map((c) => `<a class="card" href="/learn/${c.slug}"><b>${esc(c.title)}</b><p>${esc(c.summary)}</p></a>`).join('')}</div></section>`).join('\n  ')}
  ${footer}`)
  return ['/learn', ...guides.map((g) => `/learn/${g.slug}`), '/learn/guidelines']
}
