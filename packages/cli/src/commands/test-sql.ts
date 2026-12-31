import { VALUESET_DIR, testSqlPackage } from '@openquality/runner'
import { describeResult } from './test.js'
import type { Writer } from './validate.js'

/** Exit code 0 only when every engine ran every case and every count matched. */
export async function runTestSql(dir: string, options: { valuesets?: string[]; tests?: string }, write: Writer): Promise<number> {
  const results = await testSqlPackage(dir, options.valuesets ?? [VALUESET_DIR], options.tests ?? dir)
  for (const result of results) describeResult({ ...result, id: `${result.id} in ${result.engine}` }, write)
  return results.every((r) => !r.blocked && r.cases > 0 && r.matched === r.cases) ? 0 : 1
}
