import { readFile } from 'node:fs/promises'
import { join } from 'node:path'
import { describe, expect, it } from 'vitest'
import { OUT, buildInventory } from '../build-inventory.js'

describe('the CMS measure inventory page', () => {
  it('matches its sources and the packages in the corpus', async () => {
    expect(await readFile(join(import.meta.dirname, '../..', OUT), 'utf8')).toBe(await buildInventory())
  })
})
