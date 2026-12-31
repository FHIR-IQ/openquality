---
id: cms125-2026-002
type: implementation-note
measure: cms/breast-cancer-screening
measureVersion: "0.4.0"
measurementPeriod: 2026
status: open
externalRef:
  tracker: github
  id: FHIR-IQ/openquality#30
categories: [measure-logic, data-mapping]
reporter: paulocandre
---

## Summary

The CMS125 numerator reads a mammogram only from an `Observation`. A completed,
correctly coded mammogram sent as a `DiagnosticReport` or a `Procedure` is not
found, so the patient looks unscreened.

## Detail

"Numerator" in the pinned [CQL](https://github.com/FHIR-IQ/openquality/blob/main/measures/cms-fhir-2026/breast-cancer-screening/cql/CMS125FHIRBreastCancerScreening.cql)
retrieves `[ObservationClinicalResult: "Mammography"]` and applies
`isDiagnosticStudyPerformed()` from [Status 1.15.000](https://github.com/FHIR-IQ/openquality/blob/main/measures/cms-fhir-2026/lib-status/cql/Status.cql).
That function keeps only observations that are final, amended or corrected and
carry the `imaging` category. The code can be right and the date can be right,
and the mammogram is still missed because of the resource type.

### What the reporter saw in EHR exports

The reporter looked at FHIR exports from nine practices on eight different EHRs.
In every export that had mammograms with a LOINC code from the measure's value
set, they came only as a `DiagnosticReport` or a `Procedure`. The measure found
none of them.

Limits, as the reporter states them: most of the EHRs are represented by a single
practice, so this is not a representative sample. The check was where the
mammogram was sent, not whether its date fell in the measure's window. Open
Quality has not seen the exports and cannot confirm this part independently.

### Why it is not surprising

Every LOINC code in the Mammography value set has the scale `Doc` (document), and
US Core has a `DiagnosticReport` profile for reports and notes. An HbA1c code such
as 4548-4 has a quantitative scale: its answer is a number, which fits naturally
in an `Observation`.

### What the reporter does about it

Before running the measure, they add an `Observation` for each completed mammogram
that came as a report or a procedure, and record which resource it came from.
Orders and cancelled exams are left out. This changes the input, not the measure.
Whether it is acceptable for a given reporting program is a question for that
program.

## What Open Quality checked

On 2026-12-30:

- Reproduced with synthetic patients in fqm-execution 1.8.5. The same mammogram
  counts as an `Observation` and does not count as a `DiagnosticReport` or a
  `Procedure`. The inputs are in [`cms125-2026-003`](https://github.com/FHIR-IQ/openquality/blob/main/knowledge/cms125/test-cases/2026-003-same-mammogram-three-resource-types.md).
- None of the 66 upstream CMS125 test cases at the pinned commit contains a
  `DiagnosticReport`, so passing all of them does not reveal this.
- The numerator is the same in a later upstream draft,
  [CMS125FHIRBreastCancerScreen 1.0.000](https://github.com/cqframework/dqm-content-qicore-2025/blob/c0d733412bcc868feaba91d0f87b2e6e607e57a7/input/cql/CMS125FHIRBreastCancerScreen.cql).
- The `Doc` scale was looked up for each code in LOINC 2.83 on tx.fhir.org.

## Resolution

Open. The CQL does what it says, so this is not recorded as a defect. The question
for the measure developers is whether the numerator is meant to read only an
`Observation`, and if so, what guidance applies to EHRs that send mammograms as a
`DiagnosticReport`.
