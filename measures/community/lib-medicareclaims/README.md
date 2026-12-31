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
  without the number is not an acute care stay here. The first two characters are the state code. The first of them can
  be a letter, as in the newer state codes such as A0. A letter in the third place is a unit inside a hospital, and is
  not counted.
- **One stay, several claims.** Claims from one hospital with the same admission date are one stay. The one with the
  latest discharge date stands for it. `Claims Of Stay` returns all of them, `Procedure Codes Of Stay` the procedures
  on any of them, and `First Day Of Care` the earliest first day. Functions that take one claim, such as
  `Statement From Date` and `Procedure Codes`, read that claim only.
- **A stay of one day.** A claim that begins and ends on the admission date, with a discharge status other than 30
  (still a patient), is a stay of its own. A longer claim from the same hospital and day is then a new admission.
- **One admission, two stays.** A second stay for the same condition that starts on the day of discharge is still a stay
  of its own here. The condition decides whether the two are one admission, so
  [PlannedReadmission](../lib-plannedreadmission/README.md) joins them. `Was Enrolled Before And Between` takes the
  dates of such an admission.
- **Transfer.** The patient enters a different acute care hospital on the day of discharge or the day after. The
  discharge status and the diagnosis do not matter.
- **Transfer, then a second bill.** The receiving hospital can bill a second stay from the day its first one ended. With
  the same principal ICD-10-CM code, that stay is part of the transfer, and `Is Transferred In` is true for it too. For
  a condition that several codes describe, `Is Transferred In For Condition` also takes the list of stays for that
  condition, and two stays on the list belong together whatever their codes are. The CMS reports do not discuss such
  stays. They say that later admissions in a series of transfers are not counted.
- **Codes.** ICD-10 codes are returned without the decimal point, because claims are written both ways.
- **Enrollment.** One `Coverage` for each part of Medicare, with `Part A`, `Part B` or `Part C` in `class.value`.
  Periods that touch are joined.

## Known Limitations

- Two claims from one hospital that both begin and end on the same day count as one stay, even for different
  conditions, because the claims do not say which came first.
- Stays longer than 365 days are left out. Overlapping stays, which CMS removes, are not removed.
- Hospitals outside Medicare, including Veterans Affairs hospitals, have no Medicare claims.
- The discharge status, type of bill and revenue code systems belong to the National Uniform Billing Committee.
  Only code values are used here.

## Provenance

Original CQL. The rules come from the CMS
[2026 condition-specific readmission report](https://qualitynet.cms.gov/files/6a03778f0bc8b455c239e213?filename=2026_CSR_AUS_Report.pdf_v2.0)
and the 2026 readmission R pack published with it, retrieved 2026-12-31. No code was copied from the R pack.
The certification number ranges and state codes come from section 2779 of chapter 2 of the
[CMS State Operations Manual](https://www.cms.gov/Regulations-and-Guidance/Guidance/Manuals/downloads/som107c02.pdf),
and the rule for a series of transfers from the
[2025 condition-specific mortality report](https://qualitynet.cms.gov/files/67ff9f8575ffca0f7fb8d062?filename=2025_CSM_AUS_Report_v1.0.pdf).
