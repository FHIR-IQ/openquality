import { readFileSync } from 'node:fs'
import { join } from 'node:path'
import { runInNewContext } from 'node:vm'
import { describe, expect, it } from 'vitest'

/** Runs the published script against stand-ins for the page elements it uses. */
function openPage() {
  const elements: Record<string, any> = {}
  const getElementById = (id: string) =>
    (elements[id] ??= { value: '', handlers: {}, addEventListener(type: string, run: () => void) { this.handlers[type] = run } })
  const script = readFileSync(join(import.meta.dirname, '../../site/library.js'), 'utf8')
  runInNewContext(script, { document: { getElementById }, window: { addEventListener() {} }, location: { hash: '' }, URLSearchParams })
  return elements
}

describe('the library search', () => {
  it('finds a measure by a word in its knowledge entries', () => {
    const { q, hits, list } = openPage()
    q.value = 'mammogram'
    q.handlers.input()
    expect(hits.textContent).toMatch(/^[1-9]\d* of \d+$/)
    expect(list.innerHTML).toContain('breast-cancer-screening')
  })
})
