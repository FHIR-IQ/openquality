# Percentage of Short-Stay Residents Who Were Re-Hospitalized After a Nursing Home Admission

> Draft written by AI agents from the public specification named below, and reviewed by AI agents.
> No clinician and no measure steward has reviewed it. Do not use it for reporting or for care.

## Intent

The share of nursing home stays, begun within a day of leaving a hospital, in which the resident had an unplanned hospital admission or an observation stay within 30 days of entry. It covers people with fee-for-service Medicare. A lower rate is better.

CMS programs that list this measure: Nursing Home Quality Initiative, Care Compare, Five-Star Quality Rating System. CMS Measures Inventory Tool (CMIT) measure ID 00548. Steward: Centers for Medicare & Medicaid Services.
The steward did not write, review or endorse this package.

### Why it is measured

Frequent returns to the hospital can mean that a nursing home does not assess or care for new residents well enough. CMS reports the measure to the public and uses it in the star ratings.

### What this package computes

The unadjusted patient-level part of the measure: which nursing home stays count, which are excluded, and which were followed by an unplanned hospital admission or an observation stay within 30 days. The rate it gives is an observed, unadjusted rate. CMS publishes a risk-standardized rate, which comes from a statistical model fitted to every nursing home in the country, and this package does not compute it. Never present the result as the CMS measure rate.

## How the specification was read

- The unit counted is the nursing home stay, and one MDS record stands for each. A resident can have several stays. The specification sets no upper limit on the length of a stay, so a long-stay resident who returns from a hospital is counted too.
- One Observation is one MDS record, and its components are the MDS items, as in the other nursing home packages here. Its code is a LOINC panel code for the instrument or for the item set. The item sets used only by swing-bed hospitals are not read.
- A nursing home stay is the MDS records with one facility and one entry date (A1600). It ends on the date of discharge or death. When no record ends it, the date of death does. Without that, it is still going on, unless a later entry at any facility shows that a record is missing. A stay with a missing end is excluded, because the specification excludes missing data.
- The stay must begin on the day of a hospital discharge or the day after. The specification leaves out rehabilitation and long-term care hospitals. Every other kind counts here, by certification number: short-term, critical access, children's and psychiatric hospitals and units.
- Fee-for-service Part A and Part B are needed from the first day of the month of the hospital admission (that of the hospital stay that ended last, when there are several) to the last day of the month after nursing home discharge, or until death. The text asks for the length of the stay only, and the table for this longer time. The table is followed. Time in Medicare Advantage does not count.
- For a resident who is still there, enrollment is needed until the end of the month after the period.
- A hospice claim excludes the stay when any of its days falls between entry and discharge, both included.
- An assessment is any MDS record except an entry or a death in facility record, so a discharge assessment counts. It must be dated no more than 14 days after entry. When the first two assessments have one date, the stay is excluded if either says comatose.
- The specification does not say how to count the 30 days. The day of entry is day 0 here and day 30 is the last.
- Planned admissions follow the CMS Planned Readmission Algorithm with the 2024 hospital-wide code lists, which the specification names. The shared library PlannedReadmission has the 2026 lists. For codes valid in both years they differ in four COVID-19 diagnoses (J12.82, U07.1, U09.9, Z86.16), which are acute only in 2026. The logic treats them as the 2024 lists do.
- An observation stay is an outpatient hospital claim with revenue code 0760 or 0762, for any diagnosis. Its date is the first day of the claim.
- An admission is dated by the admission date. Any unplanned one in the 30 days counts, also after a planned one and also after the resident left the nursing home. Admissions to rehabilitation and long-term care hospitals do not count, as for the hospital stay before.
- Hospital care that ended on the day of entry, inpatient or observation, is taken as care the resident came from, and never as a return. The claims have no time of day. The specification itself treats an inpatient stay that ended on that day as the one before the nursing home, and the same is assumed for observation. A resident who was sent back for observation and released on the day of entry is missed.
- The specification does not list the numbers or codes that show the kind of claim. Hospitals are told apart by the ranges and unit letters in chapter 2 of the CMS State Operations Manual. A hospice claim is one with type of bill 081x or 082x, as in chapter 11 of the Medicare Claims Processing Manual.

## Data needed

- Observation, one per MDS record: status, code (MDS panel, whole instrument or item set), performer (facility)
- Observation.component on every record: A0310A (54583-0), A0310F (58108-2), A1600 entry date (50786-3)
- Observation.component on discharge and death records: A2000 discharge date (52525-3)
- Observation.component on assessments: A2300 assessment reference date (54593-9), B0100 comatose (54597-0)
- ExplanationOfBenefit for inpatient claims of every kind of hospital, in the CARIN Blue Button shape: type, subType, billablePeriod, diagnosis with principal type, procedure, and supportingInfo for the admission period and discharge status
- ExplanationOfBenefit for outpatient hospital claims: billablePeriod and item.revenue
- ExplanationOfBenefit for hospice claims: billablePeriod and supportingInfo for the type of bill
- The CMS certification number of the hospital, on ExplanationOfBenefit.provider.identifier or on the Organization it points to, with system http://terminology.hl7.org/NamingSystem/CCN
- Coverage for each part of Medicare, with the part (Part A, Part B or Part C) in class.value and the dates in period
- Patient.deceasedDateTime

## Terminology

The logic names codes directly and uses no value set.

## Run it

`pnpm oq test` on this directory translates `cql/NursingHomeRehospitalizationShortStay.cql` and runs the 70 synthetic
cases in `tests/`. See [Running measures](../../../docs/running-measures.md).

## Known Limitations

- The result is unadjusted. It must not be used to compare nursing homes, because residents differ between them.
- CMS also excludes residents with missing data for the risk adjustment. The covariates are not read here, so those residents stay in.
- No published FHIR profile for MDS records was used, and the shape of the data is this project's own. MDS submissions have to be converted to it first.
- The logic does not check that a facility is a nursing home. Leave out records of swing-bed hospitals that carry a whole-instrument or shared code.
- LOINC 50786-3 stands for A1600 and 52525-3 for A2000. They were chosen by name, and it was not checked that the LOINC panels for the MDS use these two codes.
- The revenue, type of bill and discharge status codes belong to the National Uniform Billing Committee. The terminology server does not hold them, and the committee's own list is licensed, so it was not used. The revenue codes are the ones that the specification names.

## Provenance

Original CQL and synthetic test cases. The measure definition comes from:

- [Nursing Home Care Compare Claims-Based Quality Measure Technical Specifications](https://www.cms.gov/files/zip/mds-qm-users-manual-v19-1-effective-1-1-2027-associated-user-manuals.zip), July 2025, retrieved 2026-12-31. In the zip file of the MDS 3.0 Quality Measures User's Manual v19.1. Tables 1 to 3 and the text before them define the measure.
- [2024 Hospital-Wide Readmission files, code specifications and map from AHRQ categories to ICD-10 codes](https://qualitynet.cms.gov/inpatient/measures/readmission/resources), 13.0, 2024, retrieved 2026-12-31. The specification names this edition for planned admissions. The files were compared with the 2026 lists in PlannedReadmission.
- [CMS State Operations Manual, chapter 2](https://www.cms.gov/regulations-and-guidance/guidance/manuals/downloads/som107c02.pdf), as retrieved, retrieved 2026-12-31. Read for the certification number ranges of each kind of hospital.
