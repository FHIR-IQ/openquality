---
name: run-a-measure
description: Run an Open Quality measure on its synthetic test cases, or on a folder of FHIR patients, and read the result correctly. Use to test a measure, compare engines or explain a difference. Needs a local clone and Node 22, so it works in a coding agent and not inside Databricks.
---

# Run a measure

This runs on the user's machine. It does not run inside a Databricks workspace.

```bash
git clone https://github.com/FHIR-IQ/openquality && cd openquality
pnpm install
pnpm run-cms125        # a first run that needs no setup
```

## Test a package

```bash
pnpm oq valuesets <package directory>   # once; see the load-value-sets skill
pnpm oq test <package directory>
```

| Outcome | Meaning |
|---|---|
| matches | Every compared count equals the expected one |
| differs | A count is different, or a case could not be scored. The reason is printed |
| invalid | No case differs, but the translator reports an error or a population names no definition |
| no cases | The CQL translates and there is nothing to compare |
| blocked | Nothing ran: a value set is missing or the CQL did not translate. This is not a pass |

When a case differs, read the measure's known issues first. Some published test cases are
wrong, and they are kept as published. Then check the value set release, then the logic.

## Run on a folder of patients

```bash
pnpm oq score <package directory> --patients <folder> --period 2026 --json scores.json
```

The folder holds one FHIR R4 Bundle per patient. The command prints counts, and rates for
proportion measures. `scores.json` lists patients by id.

**If the patients are real, both the folder and `scores.json` are patient data.** Keep them on
approved systems. Do not read them into a chat, commit them or send them to an MCP server.

## Report it correctly

- Give the package id and version, the commit, the engine, the value set release and the
  period.
- A matching test case shows the logic gives the expected answer for that synthetic patient.
  It does not show that a measure is clinically valid or fit for reporting.
- A count from synthetic patients is not a performance rate.
- A measure result is not medical advice for one person.
