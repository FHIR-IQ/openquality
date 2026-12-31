// Filters the list on /explore. The page already holds every measure, so it reads without this file.
const form = document.getElementById('facets')
const search = document.getElementById('q')
const rows = [...document.querySelectorAll('#res li')].map((el) => ({ el, text: el.textContent.toLowerCase() }))

const start = new URLSearchParams(location.search)
search.value = start.get('q') ?? ''
for (const box of form.elements) if (box.name && start.getAll(box.name).includes(box.value)) box.checked = true

function apply() {
  const chosen = new Map()
  for (const box of form.querySelectorAll(':checked')) chosen.set(box.name, [...(chosen.get(box.name) ?? []), box.value])
  const words = search.value.toLowerCase().split(/\s+/).filter(Boolean)
  let shown = 0
  for (const { el, text } of rows) {
    // Any value within a group, every group.
    const fits = words.every((w) => text.includes(w)) &&
      [...chosen].every(([name, values]) => values.some((v) => el.dataset[name].split(' ').includes(v)))
    el.hidden = !fits
    if (fits) shown++
  }
  document.getElementById('hits').textContent = `${shown} of ${rows.length} measures`
  document.getElementById('empty').hidden = shown > 0
  const query = new URLSearchParams([...chosen].flatMap(([name, values]) => values.map((v) => [name, v])))
  if (search.value) query.set('q', search.value)
  history.replaceState(null, '', query.size ? `?${query}` : location.pathname)
}
form.addEventListener('change', apply)
form.addEventListener('submit', (e) => e.preventDefault())
search.addEventListener('input', apply)
apply()
