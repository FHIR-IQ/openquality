import { describe, expect, it } from 'vitest'
import { commentStatements, digest, digestStatement, loadStatement } from '../databricks/load.js'

describe('loading the tables into Databricks', () => {
  it('declares every type, so a column that is always null is still text', () => {
    const sql = loadStatement('packages', ['id', 'level', 'identifiers'])
    expect(sql).toContain("schema => '`id` STRING, `level` INT, `identifiers` ARRAY<STRING>'")
    expect(sql).toContain("mode => 'FAILFAST'")
  })

  it('keeps quotes and backslashes in a comment from ending the text', () => {
    const [table, columns] = commentStatements('files', { comment: "a file's \\ path", columns: { path: "it's" } })
    expect(table).toBe("COMMENT ON TABLE openquality.measures.files IS 'a file\\'s \\\\ path'")
    expect(columns).toContain("`path` COMMENT 'it\\'s'")
  })

  it('has a digest that ignores row order and sees any change', () => {
    const rows = [{ a: 'x', b: ['1', '2'] }, { a: null, b: [] }]
    const same = digest([...rows].reverse(), ['a', 'b'])
    expect(digest(rows, ['a', 'b'])).toBe(same)
    for (const changed of [[{ a: 'x', b: ['12'] }, rows[1]!], [{ a: 'x', b: ['1,2'] }, rows[1]!], [rows[0]!, { a: '', b: [] }], [rows[0]!]]) {
      expect(digest(changed, ['a', 'b'])).not.toBe(same)
    }
  })

  it('asks Databricks for a digest over every column', () => {
    const sql = digestStatement('packages', ['id', 'level', 'identifiers'])
    for (const column of ['`id`', '`level`', '`identifiers`']) expect(sql).toContain(column)
  })
})
