---
id: cms157-2026-001
title: The oncology pain test deck describes 2025, and expects results for 2026
type: defect
measure: cms/oncology-medical-and-radiation-pain-intensity-quantified
measureVersion: "0.3.0"
measurementPeriod: 2026
status: open
categories: [test-data]
reporter: claude
---

## Summary

The three upstream CMS157 test cases that expect someone in the population all fail with the
published CQL. The cause is the cases, not the logic: their visits are in 2025, and their
conditions carry a profile the CQL does not read.

## Detail

| Case | Expected | Result as published |
|---|---|---|
| `IPPPassPop1-ChemoSameDayofEncAnd30DaysB4Enc` | In the first population | In neither |
| `NUMERFailPop2-PainAssessDuringOVEncNotRadTx` | In the second population | In neither |
| `NUMERFailPop2-PainAssessPriorRadTx` | In the second population | In neither |

- **Dates.** The expected results cover January 1 to December 31, 2026. No case has a visit
  in 2026.
- **Profile.** The conditions carry `qicore-condition`. The CQL reads
  `ConditionProblemsHealthConcerns`, which is `qicore-condition-problems-health-concerns`.
  An engine that filters by profile, as the one used here does, does not see them.

The other seven cases match, but they prove little here. Each expects nobody to be counted,
and with these dates nobody can be.

We repaired copies of the cases. With only the period or only the profile changed, the three
still fail. With both changed, all ten match. Checked with fqm-execution 1.8.6 and value set
expansions from tx.fhir.org on 2026-12-31.

No case in the deck expects a numerator of 1, so nothing here tests that a pain assessment is
found.

## Resolution

Open. The cases are kept as upstream published them, so `oq test` reports the three as
different. This has not been reported upstream.
