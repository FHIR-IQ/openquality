# HipKneeReplacement

> Draft written by AI agents from the public specifications named below, and reviewed by AI agents.
> No clinician and no measure steward has reviewed it. Do not use it for reporting or for care.

## Intent

Shared CQL for the two CMS measures of complications after elective first-time total hip or knee replacement, one for
hospitals and one for clinicians in MIPS. It finds the hospital stays with such an operation and says whether a
complication followed. Each measure adds its own period, enrollment rules and exclusions.

It reads `ExplanationOfBenefit` in the shape of the [CARIN Blue Button](http://hl7.org/fhir/us/carin-bb/) profiles.

## What it decides

- **`Elective Replacement Stays`**: stays in an acute care hospital, at age 65 or over, with a total hip or knee
  replacement and none of these on the claim: a fracture of the pelvis or legs, a partial replacement, a revision,
  resurfacing or removal of an implant, or a principal diagnosis of a mechanical complication or of a listed cancer. A
  fracture around an implant as a secondary diagnosis counts only when it was present on admission.
- **`Had Complication`**: the patient died or had a listed complication, during the stay or on a later admission to an
  acute care hospital.

| Complication | Days from the start of the stay |
|---|---|
| Heart attack, pneumonia and other respiratory complications, sepsis or shock | 7 |
| Surgical site bleeding, pulmonary embolism, death | 30 |
| Mechanical complication, joint or wound infection | 90 |

- During the stay the number of days does not matter, and only a secondary diagnosis with the present on admission
  indicator N counts.
- On a later admission, a heart attack or pneumonia counts as the principal diagnosis, or as a secondary diagnosis with
  the indicator Y. The other complications count in any position.
- Bleeding and infection need a listed diagnosis and a listed procedure on the same claim.
- Days run from the first day on one claim to the first day on the next.
- Complications on a planned second replacement, and on every admission after it, do not count against the first
  operation. A death within 30 days of the start of the first stay still does.
- A complication or death that could belong to two index stays belongs to the later one.
- **`Is Transferred In`** is also true for a second stay that the receiving hospital billed from the day its first one
  ended, with the same principal ICD-10-CM code.
- When a hospital bills one admission in two claims, `Last Claim Of Admission` gives the one that ends it.

## Known Limitations

- The code lists are those of the 2026 files. The lists in the hospital file and in the MIPS file are the same. The
  Hospital Value-Based Purchasing Program leaves out 26 of the codes for mechanical complications.
- T81.32XA, T81.32XD and T81.32XS are on the CMS list for older claims. The current ICD-10-CM edition on the terminology
  server no longer has them.
- Claims with overlapping dates, which CMS removes, are not removed. A later admission counts only when it began on or
  after the day of discharge.
- When a hospital bills a stay in parts, only the claim with the latest discharge date is read.
- Care in Veterans Affairs hospitals has no Medicare claims.

## Provenance

Original CQL. The rules come from CMS files retrieved 2026-12-31. The code lists were copied from the two workbooks by a
script and compared with them. No code was copied from the R pack.

- [2025 procedure-specific complication report](https://qualitynet.cms.gov/files/67ff9fa575ffca0f7fb8d06b?filename=2025_PSC_AUS_Report_v1.0.pdf), the latest published
- [2026 questions and answers on the claims-based measures](https://qualitynet.cms.gov/files/69c59e5d4110de9e75d8df9e?filename=2026_CBM_FAQ.pdf), which lists the changes for 2026
- [2026 THA/TKA complication code specifications](https://qualitynet.cms.gov/files/69f8e4facc117044f74178bd?filename=2026_THATKA_Complication_v0.1.xlsx)
- [MIPS 2026 measure information form and code specifications](https://qpp-cm-prod-content.s3.amazonaws.com/uploads/3556/2026-THATKA-Complications-Measure.zip)
- [2026 mortality and complication R pack](https://qualitynet.cms.gov/files/6a836358019f38352002faf9?filename=2026-Mortality-Complication-IQR.zip)
