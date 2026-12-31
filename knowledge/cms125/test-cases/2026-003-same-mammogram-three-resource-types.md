---
id: cms125-2026-003
type: test-case
measure: cms/breast-cancer-screening
measureVersion: "0.4.0"
measurementPeriod: 2026
status: open
externalRef:
  tracker: github
  id: FHIR-IQ/openquality#31
categories: [measure-logic, test-data, data-mapping]
reporter: paulocandre
---

## Summary

Three synthetic patients who differ only in how the same mammogram is sent. Only
the one sent as an `Observation` is in the CMS125 numerator.

## Input

Synthetic data only. Each patient is female, born 1970-06-15, with one office visit
on 2026-02-02 and one completed screening mammogram on 2026-03-10, LOINC 24606-6.

| Case | The mammogram is sent as | File |
|---|---|---|
| A | `DiagnosticReport`, category Radiology (LP29684-5) | [`2026-003-diagnosticreport.json`](https://github.com/FHIR-IQ/openquality/blob/main/knowledge/cms125/test-cases/2026-003-diagnosticreport.json) |
| B | `Observation`, category `imaging` | [`2026-003-observation.json`](https://github.com/FHIR-IQ/openquality/blob/main/knowledge/cms125/test-cases/2026-003-observation.json) |
| C | `Procedure`, status `completed` | [`2026-003-procedure.json`](https://github.com/FHIR-IQ/openquality/blob/main/knowledge/cms125/test-cases/2026-003-procedure.json) |

A and B are the reporter's. They report that both pass the HL7 FHIR Validator with
no errors against QI-Core 6.0.0. C was added here to cover the `Procedure` case
described in [`cms125-2026-002`](https://github.com/FHIR-IQ/openquality/blob/main/knowledge/cms125/2026-002-mammogram-sent-as-report-or-procedure.md),
and has not been run through the validator.

## Expected result

| Population | A (report) | B (observation) | C (procedure) |
|---|---|---|---|
| initial-population | 1 | 1 | 1 |
| denominator | 1 | 1 | 1 |
| denominator-exclusion | 0 | 0 | 0 |
| numerator | **0** | **1** | **0** |

This is what the published CQL returns. It is not a statement that A and C should
be missed.

## Why this one

It catches the assumption that a completed, correctly coded mammogram always
counts. If an EHR sends it only as a report, the patient looks unscreened. Running
the three together shows that the cause is the resource type, not the code or the
date.

## Status

Open. The reporter ran A and B in fqm-execution 1.8.5. Open Quality ran all three
on 2026-12-30, in the same version, and got the results above.

To run it again you need two things this package does not carry:

- **Compiled logic (ELM).** We used the upstream measure bundle at the pinned
  commit, `bundles/mat/CMS125FHIR-R2-MeasureExport/CMS125FHIR-v0.4.000-FHIR.json`.
  Its CMS125 CQL is identical to the file in this package.
- **Value sets.** The pinned commit lacks 8 of the 29 that the measure needs,
  Mammography among them. All 29 are in
  [cqframework/dqm-content-qicore-2025](https://github.com/cqframework/dqm-content-qicore-2025/tree/c0d733412bcc868feaba91d0f87b2e6e607e57a7/input/vocabulary/valueset/external).

Correction, 2026-12-30: this entry first pointed to `ecqm-content-cms-2025` for the
value sets. That repository has the previous year's Mammography codes. We ran
everything again with the source above and the results are the same. See
[`cms125-2026-004`](https://github.com/FHIR-IQ/openquality/blob/main/knowledge/cms125/2026-004-one-value-set-version-two-code-lists.md).

Set the end of the measurement period to the end of the day,
`2026-12-31T23:59:59.999Z`. With `2026-12-31` alone, fqm-execution missed events on
December 31, and two of the 66 upstream CMS125 cases failed. With the full
timestamp, all 66 matched.
