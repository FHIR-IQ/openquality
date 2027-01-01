#!/usr/bin/env node
import { InvalidArgumentError, Command } from 'commander'
import { runValidate } from './commands/validate.js'
import { runValidateAll } from './commands/validate-all.js'
import { runPack } from './commands/pack.js'
import { runFhirPackage } from './commands/fhir-package.js'
import { runFhirBundle } from './commands/fhir-bundle.js'
import { runTest, runTestAll } from './commands/test.js'
import { runTestSql } from './commands/test-sql.js'
import { runScore } from './commands/score.js'
import { runValueSets } from './commands/valuesets.js'

const write = (line: string) => console.log(line)

const program = new Command()
program.name('oq').description('Open Quality package tools').version('0.1.0')

program
  .command('validate')
  .description('Validate a package directory and report its conformance level')
  .argument('[dir]', 'package directory', '.')
  .action(async (dir: string) => {
    process.exitCode = await runValidate(dir, write)
  })

program
  .command('validate-all')
  .description('Validate every package under one or more collection roots')
  .argument('<roots...>', 'collection directories')
  .option('--floor <level>', 'minimum acceptable conformance level', '1')
  .action(async (roots: string[], opts: { floor: string }) => {
    process.exitCode = await runValidateAll(roots, Number(opts.floor), write)
  })

program
  .command('pack')
  .description('Pack a package directory into a deterministic tarball')
  .argument('[dir]', 'package directory', '.')
  .option('-o, --out <path>', 'output path')
  .action(async (dir: string, opts: { out?: string }) => {
    process.exitCode = await runPack(dir, opts.out, write)
  })

program
  .command('fhir-package')
  .description('Emit a FHIR NPM package (.tgz) carrying the package CQL as Library resources')
  .argument('[dir]', 'package directory', '.')
  .option('-o, --out <path>', 'output path')
  .option('--corpus <dir>', 'measures directory to resolve dependencies against (default: the nearest measures/)')
  .action(async (dir: string, opts: { out?: string; corpus?: string }) => {
    process.exitCode = await runFhirPackage(dir, opts.out, write, opts.corpus)
  })

program
  .command('fhir-bundle')
  .description("Emit the package as a CRMI artifact Bundle, the shape CRMI's $package returns")
  .argument('[dir]', 'package directory', '.')
  .option('-o, --out <path>', 'output path')
  .option('--corpus <dir>', 'measures directory to resolve dependencies against (default: the nearest measures/)')
  .action(async (dir: string, opts: { out?: string; corpus?: string }) => {
    process.exitCode = await runFhirBundle(dir, opts.out, write, opts.corpus)
  })

function atLeastOne(value: string): number {
  if (!/^[1-9]\d*$/.test(value)) throw new InvalidArgumentError('It must be a whole number, 1 or more.')
  return Number(value)
}

const COLLECTIONS = ['measures/cms-fhir-2026', 'measures/cms-fhir-2027-draft', 'measures/community']

program
  .command('test')
  .description('Translate a package, run its test cases and compare every population count')
  .argument('[dir]', 'package directory', '.')
  .option('--corpus <roots...>', 'collection directories to resolve libraries from', COLLECTIONS)
  .option('--valuesets <dirs...>', 'directories of expanded ValueSet resources, first match wins (default: .cache/valuesets)')
  .action(async (dir: string, opts: { corpus: string[]; valuesets?: string[] }) => {
    process.exitCode = await runTest(dir, opts, write)
  })

program
  .command('test-all')
  .description('Run the test cases of every package under one or more collection roots')
  .argument('<roots...>', 'collection directories')
  .option('--corpus <roots...>', 'collection directories to resolve libraries from', COLLECTIONS)
  .option('--valuesets <dirs...>', 'directories of expanded ValueSet resources, first match wins (default: .cache/valuesets)')
  .option('--jobs <n>', 'packages to run at once', atLeastOne)
  .option('--json <path>', 'also write every result to a file')
  .action(async (roots: string[], opts: { corpus: string[]; valuesets?: string[]; jobs?: number; json?: string }) => {
    process.exitCode = await runTestAll(roots, opts, write)
  })

program
  .command('test-sql')
  .description("Run a package's SQL on FHIR query over test cases in DuckDB and in PostgreSQL, and compare every population count")
  .argument('[dir]', 'package directory', '.')
  .option('--valuesets <dirs...>', 'directories of expanded ValueSet resources, first match wins (default: .cache/valuesets)')
  .action(async (dir: string, opts: { valuesets?: string[] }) => {
    process.exitCode = await runTestSql(dir, opts, write)
  })

program
  .command('score')
  .description('Run measures over a directory of patient Bundles and report rates and the patients with a gap')
  .argument('<dirs...>', 'package directories')
  .requiredOption('--patients <dir>', 'directory with one FHIR Bundle per patient')
  .requiredOption('--period <period>', 'measurement period: a year, or start/end dates')
  .option('--corpus <roots...>', 'collection directories to resolve libraries from', COLLECTIONS)
  .option('--valuesets <dirs...>', 'directories of expanded ValueSet resources, first match wins (default: .cache/valuesets)')
  .option('--jobs <n>', 'measures to run at once', atLeastOne)
  .option('--sex-from-birthsex', 'where a patient has no us-core-sex extension, use us-core-birthsex')
  .option('--json <path>', 'also write every score, with the patients in each gap, to a file')
  .action(async (dirs: string[], opts: { patients: string; period: string; corpus: string[]; valuesets?: string[]; jobs?: number; json?: string; sexFromBirthsex?: boolean }) => {
    process.exitCode = await runScore(dirs, opts, write)
  })

program
  .command('valuesets')
  .description('Fill the local value set store from an upstream checkout, a terminology server, or VSAC (needs UMLS_API_KEY)')
  .argument('<roots...>', 'packages, or directories of packages, whose value sets are wanted')
  .option('--corpus <roots...>', 'collection directories to resolve libraries from', COLLECTIONS)
  .option('--upstream <dir>', 'an extracted upstream checkout to read expansions from')
  .option('--server <url>', 'FHIR terminology server to ask instead of VSAC, for example https://tx.fhir.org/r4')
  .option('--out <dir>', 'where to keep them (default: .cache/valuesets)')
  .action(async (roots: string[], opts: { corpus: string[]; upstream?: string; server?: string; out?: string }) => {
    process.exitCode = await runValueSets(roots, opts, write)
  })

await program.parseAsync()
