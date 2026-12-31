# MedicareClaims

> Draft written by AI agents from the public specifications named below, and reviewed by AI agents.
> No clinician and no measure steward has reviewed it. Do not use it for reporting or for care.

## Intent

Shared CQL that outcome measures computed from Medicare claims have in common: which claims are stays in a
short-term acute care hospital, which stays are transfers, what a claim says about diagnoses, procedures and
discharge, when the patient died, and when the patient was enrolled in Medicare.

It reads `ExplanationOfBenefit` and `Coverage` in FHIR R4, in the shape of the
[CARIN Blue Button](http://hl7.org/fhir/us/carin-bb/) profiles.

## What it decides

- **Acute care hospital.** The last four digits of the CMS certification number are 0001 to 0879 (short-term
  hospital) or 1300 to 1399 (critical access hospital). The number is on `ExplanationOfBenefit.provider.identifier`
  or on the Organization the claim points to, with system `http://terminology.hl7.org/NamingSystem/CCN`. A claim
  without the number is not an acute care stay here.
- **One stay, several claims.** Claims from one hospital with the same admission date are one stay. The one with the
  latest discharge date stands for it.
- **Transfer.** The patient enters a different acute care hospital on the day of discharge or the day after. The
  discharge status and the diagnosis do not matter.
- **Codes.** ICD-10 codes are returned without the decimal point, because claims are written both ways.
- **Enrollment.** One `Coverage` for each part of Medicare, with `Part A`, `Part B` or `Part C` in `class.value`.
  Periods that touch are joined.

## Known Limitations

- Stays longer than 365 days are left out. Overlapping stays, which CMS removes, are not removed.
- Hospitals outside Medicare, including Veterans Affairs hospitals, have no Medicare claims.
- The discharge status, type of bill and revenue code systems belong to the National Uniform Billing Committee.
  Only code values are used here.

## Provenance

Original CQL. The rules come from the CMS
[2026 condition-specific readmission report](https://qualitynet.cms.gov/files/6a03778f0bc8b455c239e213?filename=2026_CSR_AUS_Report.pdf_v2.0)
and the 2026 readmission R pack published with it, retrieved 2026-12-31. No code was copied from the R pack.
