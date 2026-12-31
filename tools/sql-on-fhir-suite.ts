/**
 * Runs the SQL on FHIR shared test suite against this repository's view
 * evaluator. The suite is not copied here; pass a checkout of its `tests`
 * directory (https://github.com/FHIR/sql-on-fhir.js).
 *
 *   node --import tsx tools/sql-on-fhir-suite.ts <tests-dir>
 */
import { readFile, readdir } from 'node:fs/promises'
import { join } from 'node:path'
import { columnsOf, runView } from '../packages/runner/src/views.js'

const dir = process.argv[2]
if (!dir) throw new Error('usage: sql-on-fhir-suite.ts <tests-dir>')

/** Row order and key order are not part of the expectation. */
const canonical = (rows: Record<string, unknown>[]) =>
  JSON.stringify(rows.map((r) => JSON.stringify(Object.entries(r).sort(([a], [b]) => (a < b ? -1 : 1)))).sort())

let passed = 0
let total = 0
for (const file of (await readdir(dir)).filter((f) => f.endsWith('.json')).sort()) {
  const { resources, tests } = JSON.parse(await readFile(join(dir, file), 'utf8'))
  for (const test of tests) {
    total++
    let outcome: string
    try {
      const rows = runView(test.view, resources)
      if (test.expectError) outcome = 'expected an error and got rows'
      else if (test.expectColumns && columnsOf(test.view.select).map((c) => c.name).join() !== test.expectColumns.join()) outcome = 'columns differ'
      else outcome = canonical(rows) === canonical(test.expect) ? '' : `got ${JSON.stringify(rows)}, expected ${JSON.stringify(test.expect)}`
    } catch (err) {
      outcome = test.expectError ? '' : String((err as Error).message ?? err)
    }
    if (outcome === '') passed++
    else console.log(`FAIL ${file}: ${test.title} [${test.tags}]\n     ${outcome.slice(0, 400)}`)
  }
}
console.log(`${passed} of ${total} pass`)
process.exitCode = passed === total ? 0 : 1
