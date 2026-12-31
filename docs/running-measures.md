# Running measures

Measure packages in this repository carry CQL and synthetic test cases. This page says how to run
them, here or in another engine.

## With the tools in this repository

```bash
pnpm install
pnpm oq valuesets measures/cms-fhir-2026 measures/cms-dqm-2026 measures/community   # once: fetch value set expansions
pnpm oq test measures/community/<package>                    # one package
pnpm oq test-all measures/cms-fhir-2026 measures/cms-dqm-2026 measures/community   # every package with test cases
```

`oq test` translates the CQL to ELM with `@cqframework/cql`, runs every Bundle in `tests/` with
[`fqm-execution`](https://github.com/projecttacoma/fqm-execution), and compares each population count
with the `MeasureReport` inside that Bundle. It prints one of four outcomes:

| Outcome | Meaning |
|---|---|
| match | Every population count equals the expected one |
| differ | At least one count does not; the case and the counts are printed |
| invalid | Every case matches, but the translator reports an error, so another engine may refuse the CQL |
| blocked | Nothing was run, because the CQL did not translate or a value set has no codes to hand |

A blocked package is not a pass. An engine that lacks a value set answers "not a member", which would
look like a clinical result, so the runner stops instead.

A matching test case shows that the logic gives the expected answer for that synthetic patient. It does
not show that the measure is clinically valid or fit for reporting.

### Value sets

This repository references value sets and does not hold their expansions; see
[TERMINOLOGY](../TERMINOLOGY.md). `oq valuesets` writes them to `.cache/`, which git ignores:

- With `UMLS_API_KEY` set, from the National Library of Medicine's Value Set Authority Center (VSAC).
  A key is free with a [UMLS account](https://uts.nlm.nih.gov/uts/signup-login).
- With `--server https://tx.fhir.org/r4`, from HL7's public terminology server, which holds many VSAC sets
  and needs no key. It is a shared test server: use it to develop, and use VSAC for anything you report.
- With `--upstream <dir>`, from a local checkout of
  [`cqframework/ecqm-content-qicore-2025`](https://github.com/cqframework/ecqm-content-qicore-2025), which
  carries expansions for many of the sets its measures use.

An expansion changes from one VSAC release to the next, so record which release you used beside any result.

### Library versions

Some CMS measures include an older version of a shared library than the one published here. The
translator rejects that, so the runner changes the version in memory to the published one and prints each
change. The files are not touched. See
[`knowledge/corpus/2026-008`](../knowledge/corpus/).

## In another CQL engine

`pnpm oq fhir-bundle <package>` writes a FHIR Bundle with the Measure, its Library and every library it
depends on, and `pnpm oq fhir-package <package>` writes the same content as a FHIR NPM package. Load
either one, load the value sets from VSAC, then post the test Bundles and evaluate the measure for the
period in each `MeasureReport`.

Only the engine named above has been run against these packages. Results from another engine are welcome
as a [knowledge entry](../knowledge/README.md).
