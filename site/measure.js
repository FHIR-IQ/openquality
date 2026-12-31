// Draws the logic map on a measure page from the definitions already in its markup.
const map = document.getElementById('map')
const picks = document.getElementById('picks')
const W = 212, H = 46, GAP_X = 44, GAP_Y = 12, PAD = 16

function el(name, attributes, text) {
  const node = document.createElementNS('http://www.w3.org/2000/svg', name)
  for (const key in attributes) node.setAttribute(key, attributes[key])
  if (text !== undefined) node.textContent = text
  return node
}
/** One or two lines of about `n` characters. The full name is in the box's title. */
function wrap(text, n) {
  if (text.length <= n) return [text]
  const at = text.lastIndexOf(' ', n)
  const [first, rest] = at > 0 ? [text.slice(0, at), text.slice(at + 1)] : [text.slice(0, n), text.slice(n)]
  return [first, rest.length > n ? `${rest.slice(0, n - 1)}…` : rest]
}
const targets = (id) => (document.getElementById(id)?.dataset.to ?? '').split(' ').filter(Boolean)

/** Everything `next` leads to from `id`, and `id` itself. */
function closure(id, next) {
  const found = new Set([id])
  for (const at of found) for (const other of next(at)) found.add(other)
  return found
}

/** Longest distance from the start, so an arrow always points right. Cycles are cut. */
function layers(start, keep) {
  const depth = new Map()
  const visit = (id, d, path) => {
    if (!keep.has(id) || path.has(id) || (depth.get(id) ?? -1) >= d) return
    depth.set(id, d)
    path.add(id)
    for (const to of targets(id)) visit(to, d + 1, path)
    path.delete(id)
  }
  visit(start, 0, new Set())
  // Records sit together in the last column.
  const last = Math.max(1, ...[...depth].map(([id, d]) => (id[0] === 'n' ? d : d + 1)))
  const columns = Array.from({ length: last + 1 }, () => [])
  for (const [id, d] of depth) columns[id[0] === 'n' ? last : d].push(id)
  return columns.filter((c) => c.length)
}

/** Draws what `start` is built from. With `focus`, only the paths through that one box. */
function draw(start, focus) {
  const all = closure(start, targets)
  const parents = new Map()
  for (const id of all) for (const to of targets(id)) parents.set(to, [...(parents.get(to) ?? []), id])
  const keep = focus ? new Set([...closure(focus, targets), ...closure(focus, (id) => parents.get(id) ?? [])]) : all
  const columns = layers(start, keep)
  const at = new Map()
  const tall = (column) => column.length * (H + GAP_Y) - GAP_Y
  const height = Math.max(...columns.map(tall)) + PAD * 2
  columns.forEach((column, x) => {
    const middle = (id) => {
      const ys = (parents.get(id) ?? []).filter((p) => at.has(p)).map((p) => at.get(p).y)
      return ys.length ? ys.reduce((a, b) => a + b, 0) / ys.length : 0
    }
    if (x) column.sort((a, b) => middle(a) - middle(b))
    column.forEach((id, i) => at.set(id, { x: PAD + x * (W + GAP_X), y: (height - tall(column)) / 2 + i * (H + GAP_Y) }))
  })
  const width = PAD * 2 + columns.length * (W + GAP_X) - GAP_X
  const svg = el('svg', { width, height, viewBox: `0 0 ${width} ${height}`, role: 'group', 'aria-label': 'Logic map. The same definitions are listed below.' })
  for (const [id, from] of at) {
    for (const to of targets(id)) {
      const end = at.get(to)
      if (!end || end.x <= from.x) continue
      const x1 = from.x + W, y1 = from.y + H / 2, y2 = end.y + H / 2, bend = (end.x - x1) / 2
      svg.append(el('path', { d: `M${x1} ${y1}C${x1 + bend} ${y1} ${end.x - bend} ${y2} ${end.x} ${y2}` }))
    }
  }
  for (const [id, { x, y }] of at) {
    const { name, sub } = document.getElementById(id).dataset
    const node = el('g', { transform: `translate(${x} ${y})`, class: [id === start && 'start', id[0] === 'n' && 'data', id === focus && 'on'].filter(Boolean).join(' '), tabindex: 0, role: 'button', 'data-to': id })
    node.append(el('title', {}, sub ? `${sub}: ${name}` : name), el('rect', { width: W, height: H, rx: 6 }))
    const lines = wrap(name, 31)
    const top = (H - (lines.length * 14 + (sub ? 12 : 0))) / 2
    lines.forEach((line, i) => node.append(el('text', { x: 10, y: top + 11 + i * 14 }, line)))
    if (sub) node.append(el('text', { x: 10, y: top + 9 + lines.length * 14, class: 'sub' }, wrap(sub, 36)[0]))
    svg.append(node)
  }
  const follow = (id) => {
    draw(start, id === start || id === focus ? undefined : id)
    map.querySelector(`[data-to="${id}"]`).focus({ preventScroll: true })
    const detail = document.getElementById(id)
    if (detail.tagName === 'DETAILS') detail.open = true
  }
  svg.addEventListener('click', (e) => { const g = e.target.closest('g[data-to]'); if (g) follow(g.dataset.to) })
  svg.addEventListener('keydown', (e) => {
    const g = e.target.closest('g[data-to]')
    if (g && (e.key === 'Enter' || e.key === ' ')) { e.preventDefault(); follow(g.dataset.to) }
  })
  map.replaceChildren(svg)
  map.hidden = false
  map.scrollTo(0, Math.max(0, (height - map.clientHeight) / 2))
  document.getElementById('whole').hidden = !focus
  for (const b of picks.querySelectorAll('[data-start]')) b.setAttribute('aria-pressed', String(b.dataset.start === start))
}

if (picks?.children.length) {
  picks.addEventListener('click', (e) => { const b = e.target.closest('button'); if (b) draw(b.dataset.start ?? picks.querySelector('[aria-pressed=true]').dataset.start) })
  // The numerator is what most readers come for.
  draw(([...picks.children].find((b) => /^Numerator(?! excl)/.test(b.textContent)) ?? picks.children[0]).dataset.start)
}
