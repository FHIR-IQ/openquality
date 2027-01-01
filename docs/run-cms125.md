# Run CMS125 with one command

This runs the CMS breast cancer screening measure (CMS125, 2026 reporting year) in
[fqm-execution](https://github.com/projecttacoma/fqm-execution), an open source engine, on your
own computer. All patients are synthetic.

You need [Git](https://git-scm.com), [Node.js 22](https://nodejs.org) or later, and an internet connection.

```bash
git clone --depth 1 https://github.com/FHIR-IQ/openquality.git
cd openquality
npx --yes pnpm@10.28.2 install --frozen-lockfile
npx pnpm@10.28.2 run-cms125
```

## What you should see

```text
CMS125 published test cases: 66 of 66 match

The same mammogram, sent three ways:
  Observation       counts as screened
  DiagnosticReport  looks unscreened
  Procedure         looks unscreened

All as expected.
```

The three patients had the same completed mammogram. The measure counts only the one sent as an
`Observation`, because that is the only place its numerator looks. Why that matters is in
[`cms125-2026-002`](../knowledge/cms125/2026-002-mammogram-sent-as-report-or-procedure.md), and the
patients are in [`cms125-2026-003`](../knowledge/cms125/test-cases/2026-003-same-mammogram-three-resource-types.md).
We have not heard from the measure's developers whether they intend this.

## What it does

1. Downloads the value set expansions the measure needs (17 MB) into `.cache/`, which git ignores. The
   next run uses them again. This repository does not hold expansions; see [TERMINOLOGY](../TERMINOLOGY.md).
2. Translates the [published CQL](../measures/cms-fhir-2026/breast-cancer-screening/) to ELM.
3. Runs the 66 test cases published with the measure and compares every population count.
4. Runs the three mammogram patients.

The expansions come from the public repository
[`cqframework/dqm-content-qicore-2025`](https://github.com/cqframework/dqm-content-qicore-2025/tree/c0d733412bcc868feaba91d0f87b2e6e607e57a7),
at a fixed commit. Its Advanced Illness list stops at 1,000 of 1,997 codes, so the command gets that list
from HL7's public test server, `tx.fhir.org`. Asked for the US edition of SNOMED CT, the server returned 2,032
codes on 2027-01-01. For anything you report, use expansions from the
[Value Set Authority Center](https://vsac.nlm.nih.gov), which needs a free UMLS account. The code systems in a
value set have their own license terms.

## If you use another engine

Two things gave wrong answers with no error:

- **End of the period.** Set it to `2026-12-31T23:59:59.999Z`. With midnight at the start of that day
  (`2026-12-31T00:00:00.000Z`), events on December 31 are missed and two of the 66 cases fail. fqm-execution
  1.8.6 extends a plain date to the end of the day. Check whether your engine does.
- **Short value sets.** Compare the number of codes with `expansion.total`. All 66 cases also pass with the
  1,000-code Advanced Illness list, so a full match does not show that your value sets are complete.

`pnpm oq fhir-bundle measures/cms-fhir-2026/breast-cancer-screening` writes the measure and its libraries as
one FHIR Bundle. It holds CQL text, not ELM, and no value set expansions, so an engine that needs ELM has to
translate it first. If your engine gives a different count, please
[tell us](https://github.com/FHIR-IQ/openquality/issues): that is the most useful result there is.

A match here shows that the logic gives the expected answer for these patients. It does not show that a
result is right for reporting.
