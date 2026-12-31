/** The measure explorer: /explore, and one page per measure at /measures/<slug>. */
import { mkdir, rm, writeFile } from 'node:fs/promises'
import type { CorpusPackage } from '@openquality/core'
import { FACETS, categorizer, type Categories, type Facet } from './categories.js'
import { ENTRY_STYLE, REPO, SITE, esc, pageOpen } from './chrome.js'
import { corpusCptNames, readFacts, type Facts, type Group } from './facts.js'
import { RELATIONS, type Guidelines, type Recommendation } from './guides.js'
import { outside as elsewhere, reach, type Need } from './logic.js'

const OUT = 'site/measures'

export interface Known { measure: string; title: string; url: string; type: string; status: string; summary: string }
export interface MeasurePage { id: string; url: string; title: string; facts: Facts; categories: Categories }

/** Reads every measure and gives each a URL. */
export async function readMeasures(corpus: Map<string, CorpusPackage>): Promise<MeasurePage[]> {
  const categorize = await categorizer()
  const pages: MeasurePage[] = []
  const taken = new Set<string>()
  // Two CMS collections carry some measures under one directory name. The first keeps the short URL.
  const cpt = await corpusCptNames(corpus)
  const read = await Promise.all([...corpus.values()].map(({ dir }) => readFacts(dir, corpus, cpt)))
  for (const facts of read) {
    if (!facts) continue
    const slug = taken.has(facts.slug) ? `${facts.slug}-${facts.dir.split('/')[1]}` : facts.slug
    if (taken.has(slug)) throw new Error(`two measures would be published at /measures/${slug}`)
    taken.add(slug)
    pages.push({ id: facts.manifest.id, url: `/measures/${slug}`, title: facts.title, facts, categories: categorize(facts) })
  }
  return pages.sort((a, b) => a.title.localeCompare(b.title) || a.url.localeCompare(b.url))
}

const STYLE = `${ENTRY_STYLE}
  .entry-head p{white-space:pre-line; max-width:760px; margin:0 0 16px; font-size:16px}
  .fact{text-decoration:none} a.fact:hover{border-color:var(--accent); color:var(--accent)}
  .entry-head p.warn{margin-top:20px} .entry-head p.computes{font-size:15px; margin-top:16px} .computes b{font-weight:600}
  .part{padding:30px 0; border-bottom:1px solid var(--hairline)}
  .part h2{font-size:22px; font-weight:600; letter-spacing:-.02em; margin:0 0 8px}
  .part h3{font-size:16px; font-weight:600; margin:24px 0 6px}
  .note{max-width:760px; font-size:14px; color:var(--muted); margin:0 0 16px}
  .warn{border-left:2px solid var(--accent); padding:4px 0 4px 16px; max-width:760px; margin:20px 0 0; font-size:14px}
  .flow{display:grid; gap:8px; margin:0 0 12px; padding:0; list-style:none; max-width:900px}
  .flow li{display:grid; grid-template-columns:190px minmax(80px,1fr) 64px; gap:14px; align-items:center; font-size:14px}
  .flow .bar{height:16px; background:var(--hairline); border-radius:0 4px 4px 0}
  .flow .bar i{display:block; height:16px; background:var(--accent); border-radius:0 4px 4px 0}
  .flow b{font-weight:500} .flow .n{font-variant-numeric:tabular-nums; text-align:right}
  .flow small{white-space:pre-line; grid-column:1/-1; color:var(--muted); font-size:13px; line-height:1.5; margin:-4px 0 6px}
  .picks{display:flex; gap:8px; flex-wrap:wrap; margin:0 0 14px}
  .pick{font:inherit; font-size:13px; font-weight:500; padding:7px 12px; background:var(--surface); color:var(--ink); border:1px solid var(--hairline); border-radius:var(--radius); cursor:pointer}
  .pick:hover{border-color:var(--accent)} .pick[aria-pressed=true]{background:var(--ink); color:var(--bg); border-color:var(--ink)}
  .map{overflow:auto; max-height:620px; border:1px solid var(--hairline); border-radius:var(--radius); background:var(--surface)}
  .map text{font-family:"Inter Tight",sans-serif; font-size:12px; fill:var(--ink)} .map .sub{font-size:10.5px; fill:var(--muted)}
  .map rect{fill:var(--bg); stroke:var(--hairline)} .map .data rect{stroke-dasharray:3 3} .map .start rect{fill:var(--ink)} .map .start text{fill:var(--bg)}
  .map path{fill:none; stroke:var(--muted); stroke-opacity:.35} .map g[data-to]{cursor:pointer}
  .map g:focus-visible{outline:2px solid var(--accent)} .map .on rect{stroke:var(--accent); stroke-width:2}
  .def{border-bottom:1px solid var(--hairline); padding:10px 0} .def summary{cursor:pointer; font-weight:500}
  .def summary span{color:var(--muted); font-weight:300; font-size:13px; margin-left:8px}
  .def pre,.cmd{font-family:"JetBrains Mono",monospace; background:var(--panel); color:var(--panel-ink); border-radius:var(--radius); padding:14px 16px; font-size:12.5px; line-height:1.65; overflow:auto; max-height:520px; margin:10px 0}
  table.data{border-collapse:collapse; width:100%; font-size:14px} .scroll{overflow-x:auto}
  .data th,.data td{text-align:left; vertical-align:top; padding:8px 14px 8px 0; border-bottom:1px solid var(--hairline)}
  .data th{font-weight:500; font-size:13px; color:var(--muted)} .data td.num{font-variant-numeric:tabular-nums}
  details.more>summary{cursor:pointer; font-weight:500; margin:6px 0 12px} .legal{font-size:13px; color:var(--muted); white-space:pre-wrap}
  .entry-head .note{font-size:14px} .flow .n{white-space:nowrap}
  @media(max-width:640px){.flow li{grid-template-columns:104px minmax(40px,1fr) 64px; gap:8px}}
`

const word = (n: number, one: string, many = `${one}s`) => `${n} ${n === 1 ? one : many}`
const humanFacet = (facet: Facet, value: string) => (FACETS[facet].values as Record<string, string>)[value] ?? value

/** Upstream runs its bullets together in one line ("criteria: - One - Two"). Shows each on its own; the words are unchanged. */
const lines = (text: string) => esc(text.replace(/ - (?=[A-Z])/g, '\n- '))

/** An observation is a value, such as minutes, and a case can hold several. Its test case file is the place to read them. */
const isCount = (p: { code: string }) => p.code !== 'measure-observation'

function flow(group: Group, total: number): string {
  return `<ul class="flow">${group.populations
    .filter(isCount)
    .map((p) => `<li><b>${esc(p.label)}</b><span class="bar"><i style="width:${total ? Math.round((p.cases / total) * 1000) / 10 : 0}%"></i></span><span class="n">${p.stated ? `${p.cases} of ${total}` : 'not stated'}</span>${p.description ? `<small>${lines(p.description)}</small>` : ''}</li>`)
    .join('')}</ul>`
}

/** `[populations] / [definitions] / [data]`, as markup that site/measure.js turns into a map. */
function logic(page: MeasurePage): string {
  const { library, libraries, groups, dir, manifest } = page.facts
  if (!library || groups.length === 0) return ''
  const own = new Map<string, string>()
  const outside = new Map<string, string>()
  const data = new Map<string, string>()
  // Records that share a value set are one box, which names each kind of record.
  const kinds = new Map<string, Set<string>>()
  const record = (n: Need) => {
    const id = idFor(data, n.filter || `|${n.type}`, 'n')
    kinds.set(id, (kinds.get(id) ?? new Set()).add(n.type))
    return id
  }
  const starts: { label: string; id: string }[] = []
  const unmatched: string[] = []
  const idFor = (map: Map<string, string>, key: string, prefix: string) => map.get(key) ?? map.set(key, `${prefix}${map.size + 1}`).get(key)!

  for (const [i, group] of groups.entries()) {
    for (const p of group.populations) {
      const label = groups.length > 1 ? `${p.label} ${i + 1}` : p.label
      if (library.definitions.has(p.expression)) starts.push({ label, id: p.expression })
      else unmatched.push(`${label} ("${p.expression}")`)
    }
  }
  for (const s of starts) for (const key of reach(s.id, library, new Map()).keys) idFor(own, key.slice(library.name.length + 1), 'd')

  const definitions = [...own].map(([name, id]) => {
    const d = library.definitions.get(name)!
    const to = [
      ...d.uses.map((u) => own.get(u)!),
      // A helper that reads no records would only add clutter.
      ...elsewhere(d, library, libraries)
        .filter((u) => d.imports.includes(u) || reach(u.name, libraries.get(u.library)!, libraries).needs.length)
        .map((u) => idFor(outside, `${u.library}|${u.name}`, 'x')),
      ...new Set(d.needs.map(record)),
    ]
    return `<details class="def" id="${id}" data-name="${esc(name)}" data-to="${to.join(' ')}"><summary>${esc(name)}</summary><pre>${esc(d.cql)}</pre></details>`
  })
  const shared = [...outside].map(([key, id]) => {
    const at = key.indexOf('|')
    const [from, name] = [key.slice(0, at), key.slice(at + 1)]
    const to = [...new Set(reach(name, libraries.get(from)!, libraries).needs.map(record))]
    return `<li id="${id}" data-name="${esc(name)}" data-sub="${esc(from)}" data-to="${to.join(' ')}"><code>${esc(from)}</code> ${esc(name)}</li>`
  })
  const kindLabel = (of: Set<string>) => [...of].sort().slice(0, 1).join('') + (of.size > 1 ? ` + ${of.size - 1} more` : '')
  const records = [...data].map(([key, id]) => `<li id="${id}" data-name="${esc(key[0] === '|' ? 'Any code' : key)}" data-sub="${esc(kindLabel(kinds.get(id)!))}"></li>`)
  const unique = starts.filter((s, i) => starts.findIndex((o) => o.id === s.id) === i)
  const cqlPath = manifest.artifacts.find((a) => a.type === 'cql')!.path
  return `<section class="part" id="logic"><h2>How the logic fits together</h2>
    <p class="note">Pick a population to see what it is built from: definitions in this measure, definitions from shared libraries, and the records they read (dashed). Select a box to see only the paths through it and open its CQL below.</p>
    ${unmatched.length ? `<p class="warn">The Measure file names definitions that the CQL does not have under exactly that name, so they are not drawn: ${esc(unmatched.join('; '))}.</p>` : ''}
    <div class="picks" id="picks">${unique.map((s) => `<button class="pick" type="button" data-start="${own.get(s.id)}" aria-pressed="false">${esc(starts.filter((o) => o.id === s.id).map((o) => o.label).join(', '))}</button>`).join('')}<button class="pick" type="button" id="whole" hidden>Show everything</button></div>
    <div class="map" id="map" hidden></div>
    <h3>Definitions</h3>
    <p class="note">Drawn from the text of <a href="${REPO}/blob/main/${dir}/${esc(cqlPath)}">${esc(cqlPath)}</a>, without a CQL translator. The file is what runs. CPT codes are shown by number.</p>
    ${definitions.join('\n')}
    ${shared.length ? `<details class="more"><summary>${word(shared.length, 'definition')} from shared libraries</summary><ul>${shared.join('')}</ul></details>` : ''}
    <ul hidden>${records.join('')}</ul></section>`
}

function valueSet(url: string): string {
  const oid = /(?:ValueSet\/|urn:oid:)(\d[\d.]+)$/.exec(url)?.[1]
  return oid ? `<a href="https://vsac.nlm.nih.gov/valueset/${oid}/expansion" rel="noopener">${oid}</a>` : esc(url)
}

export function render(page: MeasurePage, known: Known[], advice: { r: Recommendation; relation: string; detail: string }[]): string {
  const { facts, categories } = page
  const { manifest, groups, cases, dir } = facts
  const file = (path: string) => esc(`${REPO}/blob/main/${dir}/${path}`)
  const facets = (Object.keys(FACETS) as Facet[]).filter((f) => categories.values[f].length)
  const parts: string[] = []

  if (groups.length && !cases.length) {
    parts.push(`<section class="part" id="flow"><h2>Who lands where</h2>
    <p class="note">This package has no test cases yet.</p>${groups.map((g) => `<ul class="flow">${g.populations.map((p) => `<li><b>${esc(p.label)}</b>${p.description ? `<small>${lines(p.description)}</small>` : ''}</li>`).join('')}</ul>`).join('')}</section>`)
  } else if (groups.length) {
    parts.push(`<section class="part" id="flow"><h2>Who lands where</h2>
    <p class="note">Each bar is the share of this package's ${word(cases.length, 'synthetic test case')} that the expected results put in that population. It shows what the tests cover. It is not a performance rate.</p>
    ${groups.map((g, i) => `${groups.length > 1 ? `<h3>Rate ${i + 1}</h3>` : ''}${g.description ? `<p class="note">${lines(g.description)}</p>` : ''}${flow(g, cases.length)}`).join('\n')}</section>`)
  }
  parts.push(logic(page))
  if (facts.needs.length) {
    parts.push(`<section class="part" id="data"><h2>Data it needs</h2>
    <p class="note">The kinds of record the populations read, through shared libraries too, found in the CQL text. Where a medication record points to a separate Medication, send that too. Value set contents need a free <a href="https://uts.nlm.nih.gov/uts/signup-login">UMLS account</a>, so this site links to them and does not copy them.</p>
    <div class="scroll"><table class="data"><thead><tr><th>Record</th><th>Limited to</th><th>Value set</th></tr></thead><tbody>${facts.needs.map((n) => `<tr><td>${esc(n.type)}</td><td>${esc(n.filter || 'No code filter')}</td><td class="mono">${valueSet(n.url)}</td></tr>`).join('')}</tbody></table></div></section>`)
  }
  if (advice.length) {
    parts.push(`<section class="part" id="guidelines"><h2>Beside current recommendations</h2>
    <p class="note">Compared by an AI agent, not reviewed by a clinician. <a href="/learn/guidelines">All recommendations</a></p>
    ${advice.map(({ r, relation, detail }) => `<div class="entry"><div class="eh"><span class="et">${esc(RELATIONS[relation] ?? relation)}</span><span class="es">${esc([r.body, r.grade && `grade ${r.grade}`, r.published].filter(Boolean).join(', '))}</span></div><p><a class="elink" href="${esc(r.url)}" rel="noopener">${esc(r.topic)}</a></p><p>${esc(r.statement)}</p><p>${esc(detail)}</p></div>`).join('')}</section>`)
  }
  parts.push(`<section class="part" id="known"><h2>What implementers found</h2>
    ${known.length ? known.map((k) => `<div class="entry"><div class="eh"><span class="et">${esc(k.type.replace(/-/g, ' '))}</span><span class="es">${esc(k.status)}</span></div><p><a class="elink" href="${k.url}">${esc(k.title)}</a></p><p>${esc(k.summary)}</p></div>`).join('') : '<p class="note">Nothing recorded yet.</p>'}
    <div class="acts"><a href="${REPO}/issues/new?${esc(new URLSearchParams({ template: 'question.yml', scope: 'One specific measure', measure: page.id ?? '', version: manifest.version ?? '' }).toString())}">Ask a question</a><a href="${REPO}/issues/new?${esc(new URLSearchParams({ template: 'defect.yml', measure: page.id }).toString())}">Report a defect</a></div></section>`)

  if (groups.length) {
    parts.push(`<section class="part" id="run"><h2>Run it</h2>
    <p class="note">From a clone of the repository, on the test cases it carries. <a href="${REPO}/blob/main/docs/running-measures.md">Running measures</a> covers your own patients and other engines.</p>
    <pre class="cmd">${facts.library && cases.length ? `pnpm oq test ${dir}\n` : ''}${facts.sql.length ? `pnpm oq test-sql ${dir}\n` : ''}pnpm oq fhir-bundle ${dir}</pre>
    ${cases.length ? `<details class="more"><summary>${word(cases.length, 'test case')}</summary><div class="scroll"><table class="data"><thead><tr><th>Case</th>${groups.map((g, i) => g.populations.filter(isCount).map((p) => `<th>${esc(p.label)}${groups.length > 1 ? ` ${i + 1}` : ''}</th>`).join('')).join('')}</tr></thead><tbody>${cases.map((c) => `<tr><td><a href="${file(`tests/${encodeURIComponent(c.name)}.json`)}">${esc(c.name)}</a>${c.description ? `<br>${esc(c.description)}` : ''}</td>${c.counts.flatMap((row, g) => row.filter((_, p) => isCount(groups[g].populations[p]))).map((n) => `<td class="num">${n ?? 'not stated'}</td>`).join('')}</tr>`).join('')}</tbody></table></div></details>` : ''}</section>`)
  }
  parts.push(`<section class="part" id="files"><h2>Files and terms</h2>
    <ul>${['README.md', 'openquality.yaml', ...manifest.artifacts.map((a) => a.path)].map((p) => `<li><a class="mono" href="${file(p)}">${esc(p)}</a></li>`).join('')}</ul>
    <p class="note">${manifest.rights ? esc(manifest.rights.statement ?? '') : `Licence of this package: ${esc(manifest.license ?? '')}.`}</p>
    ${(manifest.rights?.notices ?? []).map((n) => `<details class="more"><summary>${esc(n.field ?? 'notice')} in ${esc(n.path ?? '')}</summary><p class="legal">${esc(n.text ?? '')}</p></details>`).join('')}</section>`)

  return `${pageOpen({ title: `${page.title} — Open Quality`, description: (facts.description || page.title).replace(/\s+/g, ' ').slice(0, 300), canonical: `${SITE}${page.url}`, sheet: '/measure.css' })}
<div class="wrap">
  <div class="crumbs"><a href="/explore">Explore</a></div>
  <div class="entry-head">
    <h1>${esc(page.title)}</h1>
    ${facts.description ? `<p>${lines(facts.description)}</p>` : ''}
    <div class="facts">${(manifest.measure?.identifiers ?? []).map((i) => `<span class="fact mono">${esc(i)}</span>`).join('')}<span class="fact">${esc(manifest.measure?.steward ?? '')}</span>${categories.programs.map((p) => `<span class="fact">${esc(p.name)}</span>`).join('')}</div>
    <div class="facts" style="margin-top:8px">${facets.flatMap((f) => categories.values[f].map((v) => `<a class="fact" href="/explore?${f}=${v}">${esc(humanFacet(f, v))}</a>`)).join('')}</div>
    ${categories.otherPrograms.length ? `<p class="note" style="margin-top:14px">Other versions of this measure, with their own rules, are used in: ${esc(categories.otherPrograms.map((p) => p.name).join(', '))}.</p>` : ''}
    <p class="warn">Draft. ${facts.byAgents ? 'AI agents wrote it from the public specification, and no clinician has reviewed it.' : 'Open Quality has not validated it clinically.'} Do not use it for reporting or care. Its <a href="${file('README.md')}">README</a> lists known limits.</p>
    ${facts.computes ? `<p class="computes"><b>What it computes.</b> ${esc(facts.computes)}</p>` : ''}
    ${Object.values(categories.notes).length ? `<p class="note" style="margin-top:14px">${Object.entries(categories.notes).map(([f, why]) => `${FACETS[f as Facet].title}: ${esc(why)}`).join(' ')} (This project's own reading.)</p>` : ''}
    ${categories.values.timing.length && !categories.notes.timing ? `<p class="note" style="margin-top:14px">Timing is a guess, made only from the fact that this measure counts ${categories.values.counts[0] === 'patients' ? 'patients' : 'stays, visits or records'}.</p>` : ''}
  </div>
  ${parts.filter(Boolean).join('\n  ')}
  <footer>Generated from the repository by <code>pnpm build-library</code>. How measures are sorted: <a href="/learn/measure-categories">Measure categories</a>.
    Open Quality is not a measure steward and is not affiliated with or endorsed by CMS, NCQA, or HL7.</footer>
</div>
<script src="/measure.js" defer></script>
</body>
</html>
`
}

function index(pages: MeasurePage[]): string {
  const count = (f: Facet, v: string) => pages.filter((p) => p.categories.values[f].includes(v)).length
  return `${pageOpen({ title: 'Explore measures — Open Quality', description: 'Find a quality measure by program, timing, enrollment and scoring, and see how its logic works.', canonical: `${SITE}/explore`, extraStyle: `
  .cols{display:grid; grid-template-columns:270px minmax(0,1fr); gap:40px; padding:10px 0 40px}
  fieldset{min-width:0; border:0; padding:0; margin:0 0 22px} .find{flex-wrap:wrap} .find input{min-width:0; flex:1 1 200px} legend{font-size:13px; font-weight:600; padding:0; margin:0 0 8px}
  .opt{display:grid; grid-template-columns:18px 1fr auto; gap:8px; align-items:center; font-size:14px; padding:3px 0; cursor:pointer}
  .opt input{margin:0; accent-color:var(--accent)} .opt span:last-child{color:var(--muted); font-variant-numeric:tabular-nums}
  .find{display:flex; gap:12px; align-items:center; margin:0 0 6px}
  .res{list-style:none; margin:0; padding:0} .res li{border-bottom:1px solid var(--hairline); padding:14px 0}
  .res a{font-size:17px; font-weight:500; text-decoration:none} .res a:hover{color:var(--accent)}
  .res p{margin:4px 0 0; font-size:13px; color:var(--muted)}
  @media(max-width:800px){.cols{grid-template-columns:minmax(0,1fr); gap:10px} #facets{display:grid; grid-template-columns:repeat(2,minmax(0,1fr)); gap:0 20px}}
` })}
<div class="wrap">
  <header><h1>Explore measures</h1><p class="lede">Pick what matters to you, then open a measure to see who it counts, how its logic fits together and what data it reads. Every package here is a draft, not approved for reporting or care. <a href="/learn/measure-categories">What the categories mean</a></p></header>
  <div class="cols">
    <form id="facets">${(Object.keys(FACETS) as Facet[]).map((f) => `<fieldset><legend>${FACETS[f].title}${f === 'timing' ? ' (partly a guess)' : ''}</legend>${Object.entries(FACETS[f].values).filter(([v]) => count(f, v)).map(([v, label]) => `<label class="opt"><input type="checkbox" name="${f}" value="${v}"><span>${label}</span><span>${count(f, v)}</span></label>`).join('')}</fieldset>`).join('')}</form>
    <div>
      <div class="find"><input id="q" type="search" placeholder="Search by name, CMS number, steward or program" aria-label="Search measures" autocomplete="off"><span class="hits" id="hits" role="status">${pages.length} measures</span></div>
      <ul class="res" id="res">${pages.map((p) => {
        const { values, programs } = p.categories
        const ids = p.facts.manifest.measure?.identifiers ?? []
        return `<li ${(Object.keys(FACETS) as Facet[]).map((f) => `data-${f}="${values[f].join(' ')}"`).join(' ')}><a href="${p.url}">${esc(p.title)}</a><p>${esc([ids.join(', '), p.facts.manifest.measure?.steward, programs.map((x) => x.name).join(', '), word(p.facts.cases.length, 'test case')].filter(Boolean).join(' · '))}</p></li>`
      }).join('\n')}</ul>
      <p class="empty" id="empty" hidden>No measure matches. Clear a filter or try another word.</p>
    </div>
  </div>
  <footer>Generated from the repository by <code>pnpm build-library</code>.
    Open Quality is not a measure steward and is not affiliated with or endorsed by CMS, NCQA, or HL7.</footer>
</div>
<script src="/explore.js" defer></script>
</body>
</html>
`
}

export async function buildExplorer(pages: MeasurePage[], known: Known[], guidelines: Guidelines): Promise<string[]> {
  await rm(OUT, { recursive: true, force: true })
  await mkdir(OUT, { recursive: true })
  for (const page of pages) {
    const advice = guidelines.recommendations.flatMap((r) => r.measures.filter((m) => m.package === page.id).map((m) => ({ r, relation: m.relation, detail: m.detail })))
    await writeFile(`site${page.url}.html`, render(page, known.filter((k) => k.measure === page.id), advice).replace(/\r\n/g, '\n'))
  }
  await writeFile('site/measure.css', STYLE)
  await writeFile('site/explore.html', index(pages))
  return ['/explore', ...pages.map((p) => p.url)]
}
