import { fork } from 'node:child_process'
import { availableParallelism, totalmem } from 'node:os'

/** Each worker can hold about 2 GB, so memory limits the count as well as cores. */
export function defaultJobs(): number {
  return Math.max(1, Math.min(availableParallelism() - 2, Math.floor(totalmem() / 3e9)))
}

/**
 * Runs one process per task, `jobs` at a time: translation and evaluation are
 * single-threaded. `failed` makes the result for a process that ends without one.
 */
export async function runWorkers<T, R>(worker: string, tasks: T[], jobs: number, failed: (task: T, reason: string) => R): Promise<R[]> {
  const queue = tasks.map((task, i) => ({ task, i }))
  const results: R[] = new Array(tasks.length)
  const run = (task: T) =>
    new Promise<R>((resolve) => {
      const child = fork(worker, [JSON.stringify(task)], { silent: true })
      let result: R | undefined
      let stderr = ''
      // The engine writes a line for every element it does not know. Nobody
      // reads them, but an unread pipe fills up and stops the process.
      child.stdout?.resume()
      child.stderr?.on('data', (chunk) => (stderr = `${stderr}${chunk}`.slice(-2000)))
      child.on('message', (message) => (result = message as R))
      child.on('close', (code) =>
        resolve(result ?? failed(task, `the runner exited with code ${code} and no result: ${/^\w*Error.*$/m.exec(stderr)?.[0] ?? 'no error text'}`)),
      )
    })
  await Promise.all(
    Array.from({ length: Math.min(jobs, queue.length) }, async () => {
      for (let next = queue.shift(); next !== undefined; next = queue.shift()) results[next.i] = await run(next.task)
    }),
  )
  return results
}
