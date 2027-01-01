import { readFile, realpath } from 'node:fs/promises'
import { delimiter, isAbsolute, join, relative } from 'node:path'
import { fileURLToPath } from 'node:url'
import { readCorpus, type Manifest } from '@openquality/core'
import { loadModelInfo, prepareScorer } from '@openquality/runner'
import { z } from 'zod'
import { createCheckServer, type CheckServerOptions } from './server.js'
import { unusable, type CheckResult } from './result.js'
import { MEASURES } from './wording.js'

// Reads the settings, prepares the measures and listens. docs/care-check.md
// describes the settings.

const REPOSITORY = fileURLToPath(new URL('../../..', import.meta.url))

const People = z.record(z.strictObject({ baseUrl: z.string().regex(/\/fhir\/R4$/), clientId: z.string().min(1), clientSecret: z.string().min(1) }))

function stop(reason: string): never {
  process.stderr.write(`${reason}\n`)
  process.exit(1)
}

const setting = (name: string): string => process.env[name] || stop(`${name} is not set`)

async function readPeople(path: string): Promise<CheckServerOptions['people']> {
  const real = await realpath(path).catch(() => stop('CHECK_PEOPLE names a file that cannot be read'))
  const inside = relative(await realpath(REPOSITORY), real)
  if (!inside.startsWith('..') && !isAbsolute(inside)) stop('CHECK_PEOPLE must be a file outside this repository')
  try {
    return new Map(Object.entries(People.parse(JSON.parse(await readFile(real, 'utf8')))))
  } catch {
    return stop('CHECK_PEOPLE is not a JSON object of person key to baseUrl, clientId and clientSecret')
  }
}

const rightsOf = ({ rights }: Manifest): CheckResult['rights'] => ({
  ...(rights?.statement ? { statement: rights.statement } : {}),
  notices: (rights?.notices ?? []).map(({ path = '', field = '', text = '' }) => ({ path, field, text })),
})

const secret = setting('CHECK_SECRET')
if (secret.length < 32) stop('CHECK_SECRET must have 32 characters or more')
const peoplePath = setting('CHECK_PEOPLE')
const valueSetDirs = setting('CHECK_VALUE_SETS').split(delimiter)
const valueSetRelease = setting('VALUE_SET_RELEASE')
const port = Number(process.env.PORT || 8117)
if (!Number.isInteger(port) || port < 1 || port > 65_535) stop('PORT is not a port number')
const people = await readPeople(peoplePath)

const [corpus, models] = await Promise.all([readCorpus([join(REPOSITORY, 'measures/cms-fhir-2026')]), loadModelInfo()])
const measures: CheckServerOptions['measures'] = new Map()
for (const id of MEASURES) {
  const found = [...corpus.values()].find((p) => p.manifest.id === id) ?? stop(`${id} is not in the corpus`)
  const scorer = await prepareScorer(found.dir, corpus, models, valueSetDirs)
  const problem = unusable(scorer)
  if (problem) stop(`${id} cannot be offered: ${problem}`)
  measures.set(id, { scorer, rights: rightsOf(found.manifest) })
}

// From here on records are in memory. Node prints an uncaught error in full, and its text could quote one.
for (const event of ['uncaughtException', 'unhandledRejection']) process.on(event, () => stop('stopped by an unexpected error'))

const server = createCheckServer({ secret, people, valueSetRelease, measures })
server.on('error', () => stop(`cannot listen on port ${port}`))
server.listen(port, '127.0.0.1', () => process.stdout.write(`listening on 127.0.0.1:${port} with ${measures.size} measures and ${people.size} people\n`))
