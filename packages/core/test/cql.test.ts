import { describe, it, expect } from 'vitest'
import { parseHeader, stripComments } from '../src/cql.js'

describe('parseHeader', () => {
  const identity = { name: 'L', version: '1.0.0' }

  it.each([
    "library L version '1.0.0'",
    "  library L version '1.0.0'",
    "library\n  L\n  version\n  '1.0.0'",
    `library "L" version '1.0.0'`,
    "library `L` version '1.0.0'",
    "/* a */ library /* b */ L // c\nversion '1.0.0'",
    "/*\nlibrary Old version '0.1.0'\n*/\nlibrary L version '1.0.0'",
    "library L version '1.0.0'\n/*\nusing FHIR version '3.0.0'\n*/",
    "#AllowFluent\nlibrary L version '1.0.0'",
    "#DefaultComparisonPrecision: 'minutes' check included libraries\nlibrary L version '1.0.0'",
    "#AllowFluent\n#library: 'library Old'\nlibrary L version '1.0.0'",
    "#DefaultComparisonPrecision: 'minutes'\n#Other: minutes\n#AllowFluent\nlibrary L version '1.0.0'",
  ])('reads %j', (cql) => {
    expect(parseHeader(`${cql}\nusing QICore version '6.0.0'\ndefine A: true`)).toEqual({ ...identity, model: 'QICore', modelVersion: '6.0.0' })
  })

  it.each(['', '#', '#A:', '#AllowFluent', 'library L', "library L foo '1.0.0'", "library a.b.L version '1.0.0'", `library "../L" version '1.0.0'`, "library L version ''", "// library L version '1.0.0'", "/*\nlibrary L version '1.0.0'\n*/"])('does not read %j', (cql) => {
    expect(parseHeader(`${cql}\nusing QICore version '6.0.0'`)).toBeUndefined()
  })
})

describe('the model parseHeader reads', () => {
  const model = (cql: string) => {
    const header = parseHeader(`library L version '1.0.0'\n${cql}`)
    return [header?.model, header?.modelVersion]
  }

  it.each([
    "using QICore version '6.0.0'",
    "  using QICore version '6.0.0'",
    "using\n  QICore\n  version\n  '6.0.0'",
    `using "QICore" version '6.0.0'`,
    "using `QICore` version '6.0.0'",
    "using /* a */ QICore // b\n version '6.0.0'",
    "using QICore version '6.0.0' called Q\nusing FHIR version '4.0.1'",
    "parameter P default Tuple { using: 1 }\nusing QICore version '6.0.0'",
    "parameter P default A.using\nusing QICore version '6.0.0'",
    "parameter P default (X L sort by using)\nusing QICore version '6.0.0'",
  ])('reads %j', (cql) => {
    expect(model(`${cql}\ndefine A: true`)).toEqual(['QICore', '6.0.0'])
  })

  it('keeps the namespace, because two publishers can use one name', () => {
    expect(model("using acme . \"models\".QICore version '1.0.0'")).toEqual(['acme.models.QICore', '1.0.0'])
  })

  it.each(['using QICore', "using QICore version ''", "using QICore '6.0.0'"])('reads no version from %j', (cql) => {
    expect(model(cql)).toEqual(['QICore', undefined])
  })

  it.each(['', 'using', "define A: 1\nusing QICore version '6.0.0'", "context Patient\nusing QICore version '6.0.0'", `parameter P default 'using QICore'`])('reads none from %j', (cql) => {
    expect(model(cql)).toEqual([undefined, undefined])
  })
})

describe('stripComments', () => {
  it('blanks a line comment but keeps the newline', () => {
    const out = stripComments('a // gone\nb')
    expect(out).toMatch(/^a {8}\nb$/)
    expect(out).not.toContain('gone')
  })

  it('ends a line comment at a carriage return', () => {
    expect(stripComments('a // gone\rb')).toMatch(/^a {8}\rb$/)
  })

  it('blanks a block comment and keeps its newlines', () => {
    expect(stripComments('a /* one\ntwo */ b')).toBe('a       \n       b')
  })

  it('leaves the file the same length, so offsets still line up', () => {
    const cql = `library X version '1.0.0'\n// note\n/* block */\ncode "A": '1' from "S"\n`
    expect(stripComments(cql)).toHaveLength(cql.length)
  })

  it('does not touch a URL inside a single quoted string', () => {
    const cql = `codesystem "CPT": 'http://www.ama-assn.org/go/cpt'`
    expect(stripComments(cql)).toBe(cql)
  })

  it('does not touch what looks like a comment inside a quoted identifier', () => {
    for (const cql of [`code "a // b": '1' from "S"`, "code `a // b /*`: '1' from S"]) expect(stripComments(cql)).toBe(cql)
  })

  it('survives an escaped quote inside a string', () => {
    // The escaped quote must not end the string, or everything after it would
    // be read as code and the trailing comment would not be blanked.
    const cql = `define X: 'it\\'s fine' // gone`
    const out = stripComments(cql)
    expect(out.startsWith(`define X: 'it\\'s fine'`)).toBe(true)
    expect(out).not.toContain('gone')
    expect(out).toHaveLength(cql.length)
  })

  it('survives an unterminated block comment', () => {
    expect(stripComments('a /* never closed')).toBe('a                ')
  })

  it('survives an unterminated string', () => {
    const cql = `define X: 'never closed`
    expect(stripComments(cql)).toBe(cql)
  })

  it('leaves a file with no comments untouched', () => {
    const cql = `library X version '1.0.0'\ndefine "A": true\n`
    expect(stripComments(cql)).toBe(cql)
  })
})
