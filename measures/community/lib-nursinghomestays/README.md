# NursingHomeStays

> Draft written by AI agents from the public specification named below, and reviewed by AI agents.
> No clinician and no measure steward has reviewed it. Do not use it for reporting or for care.

## Intent

Shared CQL for the four CMS nursing home measures that are computed from Medicare claims: hospitalizations and outpatient
emergency visits, each for short-stay and for long-stay residents. It builds nursing home stays from MDS 3.0 records and
joins them to hospital claims, hospice claims and Medicare enrollment.

It reads `ExplanationOfBenefit` and `Coverage` in the shape of the [CARIN Blue Button](http://hl7.org/fhir/us/carin-bb/)
profiles. One `Observation` is one MDS record, and its components are the MDS items, as in the other nursing home packages here.

## What it decides

- **`Nursing Home Stays`** groups MDS records by facility and entry date (A1600). A stay ends on the date of discharge or
  death. When no record ends it, it is still going on, unless a later entry at any facility shows that a record is missing.
- **`Stays Entered From A Hospital`** gives the stays that began on the day of a hospital discharge or the day after, with one
  true or false element for each exclusion of the short-stay measures.
- **`Long Stays`** gives the stays with a day in the period after the 100th cumulative day in the facility. Days add up over
  stays when each return is within 30 days of the discharge before it, as in the MDS 3.0 Quality Measures User's Manual. The
  day of entry counts and the day of discharge does not. A long-stay resident who left on the first day of the period is
  listed with no long-stay day.
- **`Hospitalization Dates`** are the days on which a resident was sent to a hospital. An admission or observation stay on the day
  after nursing home discharge is dated on the day of discharge when the claims show that hospital care had begun by then.
- **`Long-Stay Days`** counts those days, less days in hospice care and days in a hospital.
- **`Hospital Stays`** are inpatient stays, by CMS certification number: short-term, critical access, children's and
  psychiatric. Rehabilitation and long-term care hospitals are left out. `Unplanned Acute Care Stays` are the unplanned ones in
  short-term and critical access hospitals only.
- **`Observation Claims`** have revenue code 0760 or 0762. **`Emergency Claims`** have 0450, 0451, 0452, 0456, 0459 or 0981 and
  neither observation code.
- **`Is Planned Admission`** applies the CMS Planned Readmission Algorithm with the 2024 code lists that the measures name.

## The 2024 code lists

PlannedReadmission holds the 2026 lists. The two were compared by script, using the CMS files for both years. For codes that are
valid in both years they differ in four diagnoses, all related to COVID-19: J12.82, U07.1, U09.9 and Z86.16. They are acute in
2026 and not in 2024, so this library handles them itself. Codes that were retired before 2026 are not in the 2026 lists.

## Known Limitations

- Risk adjustment is not here, and neither is a check that the data it needs are complete.
- The records must go back to the start of the episode. Days in the nursing home before the first record are not counted.
- MedicareClaims recognizes a short-term or critical access hospital only when all six characters of its number are digits.
- No published FHIR profile for MDS records was used. MDS submissions have to be converted to this shape first.
- LOINC 50786-3 stands for A1600 and 52525-3 for A2000. They were chosen by name. It was not checked that the LOINC panels for
  the MDS use these two codes.
- Revenue, type of bill and discharge status codes belong to the National Uniform Billing Committee. Only code values are used.

## Provenance

Original CQL. The rules come from CMS files retrieved 2026-12-31.

- [Nursing Home Care Compare Claims-Based Quality Measure Technical Specifications](https://www.cms.gov/files/zip/mds-qm-users-manual-v19-1-effective-1-1-2027-associated-user-manuals.zip), July 2025, in the zip file of the MDS 3.0 Quality Measures User's Manual v19.1
- [2024 hospital-wide readmission files](https://qualitynet.cms.gov/inpatient/measures/readmission/resources), version 13.0: code specifications and the map from AHRQ categories to ICD-10 codes
- [2026 map from AHRQ categories to ICD-10 codes](https://qualitynet.cms.gov/files/6a0dd165b58870567d26e47e?filename=2026_CCStoICD10_Mappings.xlsx)
- [CMS State Operations Manual, chapter 2](https://www.cms.gov/regulations-and-guidance/guidance/manuals/downloads/som107c02.pdf), for the certification number ranges and unit letters of each kind of hospital
- Medicare Claims Processing Manual, chapter 11, for the type of bill of a hospice claim
