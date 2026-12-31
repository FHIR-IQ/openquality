# Unplanned Readmission Within 30 Days of a Heart Failure Hospitalization

> Draft written by AI agents from the public specification named below, and reviewed by AI agents.
> No clinician and no measure steward has reviewed it. Do not use it for reporting or for care.

## Intent

The share of heart failure hospital stays, for people aged 65 and over with Medicare, that are followed by an unplanned admission to an acute care hospital for any reason within 30 days of discharge.

CMS programs that list this measure: Hospital Readmissions Reduction Program, Care Compare. CMS Measures Inventory Tool (CMIT) measure ID 00304. Steward: Centers for Medicare & Medicaid Services.
The steward did not write, review or endorse this package.

### Why it is measured

Many readmissions after heart failure follow problems that hospitals can influence, such as discharge planning, medicines, and early follow-up. CMS reports the measure to encourage better care across that change of setting.

### What this package computes

The unadjusted patient-level part of the measure: which stays are index stays, which are excluded, and which are followed by an unplanned readmission. The rate it gives is an observed, unadjusted rate. CMS publishes a risk-standardized rate, which comes from a statistical model fitted to every hospital in the country, and this package does not compute it. Never present the result as the CMS measure rate.

## How the specification was read

- The unit counted is the hospital stay, and one ExplanationOfBenefit stands for each stay. A patient can have several.
- Acute care hospitals are recognized by the CMS certification number, short-term hospitals (last four digits 0001 to 0879) and critical access hospitals (1300 to 1399). A claim with no such number is not counted, because the claim type alone also covers psychiatric, rehabilitation and long-term care hospitals.
- Days to readmission run from the discharge date to the first day on the next claim, as the report says, and not to the admission date.
- The report says that a stay cannot be an index stay within 30 days of the discharge from an index stay. The R pack shows that the 30 days run from the last index stay that was kept, and that stays removed by another exclusion do not count. This package does the same.
- The R pack leaves out an admission on the day of discharge or the day after when the discharge status is 62 (rehabilitation), or is 65 (psychiatric care) and the principal diagnosis begins with F. The report does not mention it. This package follows the R pack.
- When the same hospital bills a second heart failure stay from the day the first one ends, the two are one admission. The second claim stands for it, so its diagnoses, procedures and discharge status are the ones read, and age and prior enrollment are taken at its start.
- Before admission the patient needs Part A and Part B, or Medicare Advantage, for the 12 months that end the day before. During the stay Part A or Medicare Advantage is enough. Enrollment is read to the day.
- A patient who died 1 to 30 days after discharge is kept without 30 days of enrollment. The date of death is Patient.deceasedDateTime or, without it, the discharge date of an inpatient claim with a status that means died.

## Data needed

- ExplanationOfBenefit for inpatient hospital claims, in the CARIN Blue Button shape: type, subType, billablePeriod, diagnosis with principal type, procedure, and supportingInfo for the admission period and discharge status
- The CMS certification number of the hospital, on ExplanationOfBenefit.provider.identifier or on the Organization it points to, with system http://terminology.hl7.org/NamingSystem/CCN
- All claims with diagnoses or procedures from the 12 months before admission, for the heart transplant and assist device exclusion
- Coverage for each part of Medicare, with the part (Part A, Part B or Part C) in class.value and the dates in period
- Patient.birthDate and Patient.deceasedDateTime

## Terminology

The logic names codes directly and uses no value set.

## Run it

`pnpm oq test` on this directory translates `cql/HeartFailureReadmission30Day.cql` and runs the 59 synthetic
cases in `tests/`. See [Running measures](../../../docs/running-measures.md).

## Known Limitations

- The result is unadjusted. It must not be used to compare hospitals, because patients differ between them.
- Stays in Veterans Affairs hospitals are part of the CMS measure and are not in Medicare claims, so they are left out.
- CMS removes stays with a rehabilitation revenue code. The specification does not list those codes, so this package recognizes a rehabilitation stay only by the certification number or by discharge status 62.
- Medicare Advantage stays are counted only when the plan's inpatient claims are in the data.
- The code lists are those of the 2026 specification, for discharges from July 2023 to June 2025. Later years need the later lists.

## Provenance

Original CQL and synthetic test cases. The measure definition comes from:

- [2026 Condition-Specific Readmission Measures Updates and Specifications Report (AMI, COPD, HF, Pneumonia)](https://qualitynet.cms.gov/files/6a03778f0bc8b455c239e213?filename=2026_CSR_AUS_Report.pdf_v2.0), 2026, retrieved 2026-12-31
- [2026 HF Readmission Measure Code Specifications](https://qualitynet.cms.gov/files/6a0378440bc8b455c239e33d?filename=2026_HF_Readmission_v0.1.xlsx), 2026, v0.1, retrieved 2026-12-31
- [2026 Readmission R Pack](https://qualitynet.cms.gov/files/6aa1756b8f3395fafef8bd80?filename=2026-Readmission-RPack.zip), 2026, retrieved 2026-12-31. Read to settle points the report leaves open. No code was copied.
