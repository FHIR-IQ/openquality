import { readFileSync } from 'node:fs'
import { describe, expect, it } from 'vitest'
import { SQL_ENGINES, parseSqlQuery, prefixIds } from '../src/sql.js'
import { runView, type ViewDefinition } from '../src/views.js'

const view = (select: ViewDefinition['select'], extra: Partial<ViewDefinition> = {}): ViewDefinition => ({ resource: 'Observation', select, ...extra })

const observation = {
  resourceType: 'Observation',
  id: 'o1',
  subject: { reference: 'Patient/p1' },
  valueQuantity: { value: 9.5, unit: '%' },
  effectiveDateTime: '2026-03-01',
  code: { coding: [{ system: 'a', code: '1' }, { system: 'b', code: '2' }] },
}

describe('runView', () => {
  it('resolves choice types and keys, and gives one row per repeated element', () => {
    const rows = runView(
      view([
        { column: [{ name: 'patient', path: 'subject.getReferenceKey(Patient)' }, { name: 'value', path: 'value.ofType(Quantity).value' }] },
        { forEach: 'code.coding', column: [{ name: 'code', path: 'code' }] },
      ]),
      [observation, { resourceType: 'Patient' }],
    )
    expect(rows).toEqual([{ patient: 'p1', value: 9.5, code: '1' }, { patient: 'p1', value: 9.5, code: '2' }])
  })

  it('gives no key for a reference to another type', () => {
    const rows = runView(view([{ column: [{ name: 'group', path: 'subject.getReferenceKey(Group)' }] }]), [observation])
    expect(rows).toEqual([{ group: null }])
  })

  it('compares a date constant as a date', () => {
    const where = (valueDate: string) =>
      runView(view([{ column: [{ name: 'id', path: 'id' }] }], { constant: [{ name: 'seen_on', valueDate }], where: [{ path: 'effective.ofType(dateTime) = %seen_on' }] }), [observation])
    expect(where('2026-03-01')).toHaveLength(1)
    expect(where('2026-03-02')).toHaveLength(0)
  })

  it('refuses a column with several values that is not marked as a collection', () => {
    expect(() => runView(view([{ column: [{ name: 'code', path: 'code.coding.code' }] }]), [observation])).toThrow('2 values')
  })
})

it('the HbA1c view keeps a result with any of the 5 codes in the value set, and no other', () => {
  const path = '../../../measures/community/glycemic-status-assessment-sql-on-fhir/views/patient-hba1c.json'
  const hba1c = JSON.parse(readFileSync(new URL(path, import.meta.url), 'utf8')) as ViewDefinition
  const codes = ['4548-4', '4549-2', '17855-8', '17856-6', '96595-4']
  const results = [...codes, '2345-7'].map((code) => ({ ...observation, id: code, code: { coding: [{ system: 'http://loinc.org', code }] } }))
  expect(runView(hba1c, results).map((row) => row.observation_id)).toEqual(codes)
})

describe('parseSqlQuery', () => {
  it('reads the annotations and leaves only the query', () => {
    const query = parseSqlQuery(`/*\n@name: X\n*/\n-- @param: start date First day\n-- @relatedDependency: http://x/ValueSet/1 as codes\nSELECT 1 -- one\nFROM codes;\n`)
    expect(query.parameters).toEqual([{ name: 'start', type: 'date' }])
    expect(query.dependencies).toEqual([{ url: 'http://x/ValueSet/1', label: 'codes' }])
    expect(query.text).toBe('SELECT 1 -- one\nFROM codes')
  })

  it('refuses a label that is not a table name', () => {
    expect(() => parseSqlQuery('-- @relatedDependency: http://x as a; DROP TABLE b')).toThrow('needs a label')
  })
})

describe('prefixIds', () => {
  it('renames ids and the references to them, and leaves references to anything else', () => {
    const { entry } = prefixIds(
      { resourceType: 'Bundle', entry: [{ resource: { resourceType: 'Patient', id: 'p' } }, { resource: { resourceType: 'Encounter', id: 'e', subject: { reference: 'Patient/p' }, serviceProvider: { reference: 'Organization/x' } } }] },
      'c0-',
    )
    expect(entry.map((e) => e.resource)).toEqual([
      { resourceType: 'Patient', id: 'c0-p' },
      { resourceType: 'Encounter', id: 'c0-e', subject: { reference: 'Patient/c0-p' }, serviceProvider: { reference: 'Organization/x' } },
    ])
  })
})

describe.each(SQL_ENGINES)('$name', (engine) => {
  it('loads text safely and reads times in UTC', async () => {
    const rows = await engine.run(
      ['CREATE TABLE t (a VARCHAR, b VARCHAR)', "INSERT INTO t VALUES ('it''s', '2026-12-31T22:00:00-05:00')"],
      "SELECT a, EXTRACT(YEAR FROM CAST(b AS TIMESTAMPTZ)) AS y FROM t",
    )
    expect(rows.map((r) => [r.a, Number(r.y)])).toEqual([["it's", 2027]])
  }, 20_000)
})
