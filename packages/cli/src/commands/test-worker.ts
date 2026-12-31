import { runOne, type TestOptions } from './test.js'

const { dir, options } = JSON.parse(process.argv[2]) as { dir: string; options: TestOptions }
const result = await runOne(dir, options)
process.send?.(result, () => process.disconnect())
