import { existsSync, readdirSync } from 'node:fs'
import { testSqlPackage } from '../../packages/runner/src/sql.js'
import { sparkEngine } from './spark.js'

/** SPIKE. usage: run-spark.ts <python> <shard>/<shards> <value set dir>... */
const [python, shard, ...valueSets] = process.argv.slice(2)
const [index, count] = shard.split('/').map(Number)
const root = 'measures/community'
const packages = readdirSync(root).filter((p) => existsSync(`${root}/${p}/sql`)).sort().filter((p) => !process.env.ONLY || process.env.ONLY.split(',').includes(p)).filter((_, i) => i % count === index)
const engine = process.env.WAREHOUSE ? sparkEngine(python, 'warehouse-server.py', process.env.WAREHOUSE.split(',')) : sparkEngine(python)
for (const name of packages) {
  const [r] = await testSqlPackage(`${root}/${name}`, valueSets, undefined, [engine])
  console.log(JSON.stringify({ name, cases: r.cases, matched: r.matched, unscored: r.unscored.length, blocked: r.blocked, mismatched: r.mismatched.slice(0, 2) }))
}
engine.close()
