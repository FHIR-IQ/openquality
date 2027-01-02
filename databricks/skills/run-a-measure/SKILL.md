---
name: run-a-measure
description: Run an Open Quality measure on its synthetic test cases, or on a folder of FHIR patients, and read the result correctly. Use to test a measure, compare engines or explain a difference. Needs a local clone and Node 22, so it works in a coding agent and not inside Databricks.
---

# Run a measure

This runs on the user's machine. It does not run inside a Databricks workspace.

```bash
git clone https://github.com/FHIR-IQ/openquality && cd openquality
pnpm install
pnpm run-cms125        # a first run that needs no key. It downloads its own value sets
```

## Test a package

```bash
grep -l CMS125FHIR measures/*/*/openquality.yaml               # find the package folder
pnpm oq valuesets measures/cms-fhir-2026 measures/community   # once, with a free VSAC key; see load-value-sets
pnpm oq test measures/cms-fhir-2026/breast-cancer-screening
```

| Outcome | Meaning |
|---|---|
| matches | Every compared population count equals the expected one. Observation values, which ratio and continuous variable scores use, are not compared |
| differs | A count is different, or a case could not be scored. The reason is printed |
| invalid | No case differs, but the translator reports an error or a population names no definition |
| no cases | There is nothing to compare, so this is not a pass. A package with only a view definition has nothing that `oq` can test |
| blocked | Nothing ran: a value set is missing or the CQL did not translate. This is not a pass |

Read the measure's known issues in `knowledge/<cms number>/`, such as `knowledge/cms125/`, even
when every case matches. They can change what real data gives. When a case differs, start there
too: some published test cases are wrong, and they are kept as published. Then check the value
set release, then the logic.

## Run on a folder of patients

```bash
pnpm oq score <package folder> --patients <folder> --period 2026 --json <file outside the clone>
```

Ask the user which period to use, and whether the patients are real. The folder holds one FHIR R4
Bundle per patient, each in its own `.json` file. When at least one
measure runs, the command names the files that it does not count: files it could not use, each with
the reason (such as a file that is not valid JSON, or a `history` Bundle), files without exactly one
patient, and files whose names do not end in `.json` (except names that start with a dot).

The command prints counts, and rates for proportion measures. The rate leaves out exclusions and
exceptions, but the denominator count includes them. A gap is a patient to look at, not a finding.
The JSON file lists patients by id.

Read the warnings before the counts:

- **Sex.** Some measures, such as breast and cervical cancer screening, read sex only from the
  `us-core-sex` extension. If the patients lack it, the command still prints counts, with a
  warning, and leaves those patients out. Treat that result as invalid. `--sex-from-birthsex`
  uses birth sex instead, where the patient has that extension. That is the user's decision, not yours.
- **Nobody in the initial population.** The command warns about this. Check the period and the data
  before you report the zeros.
- Report patients that were not scored, files that were not read, and any population the command
  says is always 0.

**If the patients are real, both the folder and the JSON file are patient data.** Keep them on
approved systems. Do not read them into a chat, commit them or send them to an MCP server.

## Report it correctly

- Give the package id, version and test period (`openquality.yaml`), the commit (`git log -1`), the
  engine (`fqm-execution`, version in `packages/runner/package.json`), and the value sets' download
  date and `expansion.timestamp`.
- Name any library the command says it ran at a different version from the one the CQL asks for.
- A matching test case shows the logic gives the expected answer for that synthetic patient.
  It does not show that a measure is clinically valid or fit for reporting.
- A count from synthetic patients is not a performance rate.
- A measure result is not medical advice for one person.
