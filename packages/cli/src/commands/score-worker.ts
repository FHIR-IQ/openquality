import { readCorpus } from '@openquality/core'
import { loadModelInfo, scorePopulation } from '@openquality/runner'
import type { ScoreTask } from './score.js'

const { dir, corpus, valuesets, patients, period } = JSON.parse(process.argv[2]) as ScoreTask
const [packages, models] = await Promise.all([readCorpus(corpus), loadModelInfo()])
const result = await scorePopulation(dir, packages, models, valuesets, patients, period)
process.send?.(result, () => process.disconnect())
