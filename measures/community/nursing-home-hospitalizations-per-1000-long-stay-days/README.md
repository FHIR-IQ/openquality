# Number of Hospitalizations per 1,000 Long-Stay Resident Days

> Draft written by AI agents from the public specification named below, and reviewed by AI agents.
> No clinician and no measure steward has reviewed it. Do not use it for reporting or for care.

## Intent

Unplanned hospital admissions and observation stays of long-stay nursing home residents, for every 1,000 days that they were in the nursing home after their 100th day there. It covers people with fee-for-service Medicare. A lower rate is better.

CMS programs that list this measure: Nursing Home Quality Initiative, Care Compare, Five-Star Quality Rating System. CMS Measures Inventory Tool (CMIT) measure ID 00471. Steward: Centers for Medicare & Medicaid Services.
The steward did not write, review or endorse this package.

### Why it is measured

A nursing home that sends long-term residents to the hospital more often than expected may not be assessing or caring for them well enough. CMS reports the measure to the public and uses it in the star ratings.

### What this package computes

The unadjusted patient-level part of the measure: the long-stay days of each nursing home stay, the hospitalizations in it, and the exclusions. The rate it gives is an observed, unadjusted rate. CMS publishes a risk-standardized rate, which comes from a statistical model fitted to every nursing home in the country, and this package does not compute it. Never present the result as the CMS measure rate.

## How the specification was read

- The measure is a rate of events per 1,000 days. A FHIR ratio counts members of two populations and not days, so the measure is written as two sums over the same nursing home stays: long-stay days in the first group and events in the second. The observed rate is 1,000 times the second sum divided by the first. The other groups show the same values as counts of stays.
- The unit counted is the nursing home stay, and one MDS record stands for each. A resident who goes to a hospital and comes back has two stays.
- One Observation is one MDS record, and its components are the MDS items, as in the other nursing home packages here. Its code is a LOINC panel code for the instrument or for the item set. The item sets used only by swing-bed hospitals are not read.
- A nursing home stay is the MDS records with one facility and one entry date (A1600). It ends on the date of discharge or death. When no record ends it, the date of death does. Without that, it is still going on, unless a later entry at any facility shows that a record is missing. A stay with a missing end is excluded, because the specification excludes missing data.
- The first long-stay day is the day after the 100th cumulative day. Days add up over stays in one facility. The day of entry counts, and the day of discharge or death does not, unless it is also the day of entry. The specification says that days run until the day of discharge, which can be read either way. The MDS 3.0 Quality Measures User's Manual leaves the day of discharge out.
- The specification breaks the count at a gap of 30 days in a row and does not say how the days of discharge and return are counted. The MDS 3.0 Quality Measures User's Manual continues an episode when the resident returns within 30 days of discharge, and that is followed. A return 30 days after discharge, with 29 full days away, continues the count. One after 31 days starts again. The manual also ends an episode at a discharge with no return anticipated. The specification does not, so only the dates decide here.
- A resident is a long-stay resident from day 101. Someone discharged on day 101 had 100 days in the nursing home, because the day of discharge is not a day there, and is not counted.
- Days in hospice care and days in any kind of hospital are taken out of the long-stay days, by claims. Hospital days are the nights from admission to discharge. MDS records already leave out other time away. For the first 100 days only MDS records are used.
- An event counts from the first long-stay day through the day of discharge, although the day of discharge is not a long-stay day. Most residents who go to a hospital are discharged on that day, and without it nearly all their events would be lost. Hospital care that began later does not count.
- The date of a hospitalization is the day of admission. The specification does not name a date. A resident sent out in the evening may be admitted after midnight, so an admission or observation stay on the day after nursing home discharge is dated on the day of discharge in two cases: the hospital's own claim starts by the day of discharge, or an emergency claim that began by then ends on the day the claim for the new stay starts. The long-stay emergency visit measure leaves that visit out because it led to the admission.
- A long-stay resident who was discharged on the first day of the period has no long-stay day in it. The stay is counted with 0 days, so that an event on that day is not lost.
- When one long stay ends and another begins on one day, an event of that day belongs to the first.
- An event does not count when the resident was already in a hospital, because it did not begin in the nursing home. On the day that a hospital stay ends, it counts only if a nursing home stay begins on that day.
- Fee-for-service Part A and Part B, with no Medicare Advantage, are needed from entry through the day of discharge or the end of the period, or until death. This is asked of each stay and not of all stays of the resident together.
- The assessment needed is an OBRA admission, quarterly, annual, significant change or correction assessment at the same facility, 1 to 120 days before the first long-stay day of the episode.
- When any stay in the episode lacks a discharge record, all stays of the episode are excluded, because the count of days is then unknown.
- The admissions counted are to short-term and critical access hospitals, as the specification says. Psychiatric, rehabilitation, long-term care and children's hospitals are not counted, and the nights there are still taken out of the days.
- An observation stay is an outpatient hospital claim with revenue code 0760 or 0762, for any diagnosis. Its date is the first day of the claim.
- Planned admissions follow the CMS Planned Readmission Algorithm with the 2024 hospital-wide code lists, which the specification names. The shared library PlannedReadmission has the 2026 lists. For codes valid in both years they differ in four COVID-19 diagnoses (J12.82, U07.1, U09.9, Z86.16), which are acute only in 2026. The logic treats them as the 2024 lists do.
- Each date counts once. Observation in one hospital and admission to another on the same day are one departure from the nursing home, and one hospitalization. The specification does not discuss it.
- The specification does not list the numbers or codes that show the kind of claim. Hospitals are told apart by the ranges and unit letters in chapter 2 of the CMS State Operations Manual. A hospice claim is one with type of bill 081x or 082x, as in chapter 11 of the Medicare Claims Processing Manual.
- The first two characters of a certification number are the state code. Newer state codes begin with a letter, such as A0, and hospitals with them count like any other. Section 2779A1 of the CMS State Operations Manual lists these codes.

## Data needed

- Observation, one per MDS record: status, code (MDS panel, whole instrument or item set), performer (facility)
- Observation.component on every record: A0310A (54583-0), A0310F (58108-2), A1600 entry date (50786-3)
- Observation.component on discharge and death records: A2000 discharge date (52525-3)
- Observation.component on assessments: A2300 assessment reference date (54593-9)
- ExplanationOfBenefit for inpatient claims of every kind of hospital, in the CARIN Blue Button shape: type, subType, billablePeriod, diagnosis with principal type, procedure, and supportingInfo for the admission period and discharge status
- ExplanationOfBenefit for outpatient hospital claims: billablePeriod and item.revenue
- ExplanationOfBenefit for hospice claims: billablePeriod and supportingInfo for the type of bill
- The CMS certification number of the hospital, on ExplanationOfBenefit.provider.identifier or on the Organization it points to, with system http://terminology.hl7.org/NamingSystem/CCN
- Coverage for each part of Medicare, with the part (Part A, Part B or Part C) in class.value and the dates in period
- Patient.deceasedDateTime

## Terminology

The logic names codes directly and uses no value set.

## Run it

`pnpm oq test` on this directory translates `cql/NursingHomeHospitalizationsLongStay.cql` and runs the 75 synthetic
cases in `tests/`. See [Running measures](../../../docs/running-measures.md).

## Known Limitations

- An overnight transfer is recognized only from the claims and only when the admission is on the day after nursing home discharge. One that took longer is missed. A resident who went home and used the same hospital before midnight can be counted in error, because the claims have no time of day.
- The result is unadjusted. It must not be used to compare nursing homes, because residents differ between them.
- CMS also excludes residents with missing data for the risk adjustment. The covariates are not read here, so those residents stay in.
- The records must go back to the start of the episode, which can be years before the period. Days before the first record are not counted. Enrollment data must go back to the start of the stay.
- CMS reports the measure only for nursing homes with 20 or more long-stay residents in the period. That is for whoever adds up the results.
- The engine used for the test cases does not compare the two sums. The groups that count stays with 30 or more days, with one event and with two or more are compared. When the package was written, a separate script compared the days and events of every case with values worked out by hand, and all agreed.
- No published FHIR profile for MDS records was used, and the shape of the data is this project's own. MDS submissions have to be converted to it first.
- The logic does not check that a facility is a nursing home. Leave out records of swing-bed hospitals that carry a whole-instrument or shared code.
- LOINC 50786-3 stands for A1600 and 52525-3 for A2000. They were chosen by name, and it was not checked that the LOINC panels for the MDS use these two codes.
- The revenue, type of bill and discharge status codes belong to the National Uniform Billing Committee. The terminology server does not hold them, and the committee's own list is licensed, so it was not used. The revenue codes are the ones that the specification names.

## Provenance

Original CQL and synthetic test cases. The measure definition comes from:

- [Nursing Home Care Compare Claims-Based Quality Measure Technical Specifications](https://www.cms.gov/files/zip/mds-qm-users-manual-v19-1-effective-1-1-2027-associated-user-manuals.zip), July 2025, retrieved 2026-12-31. In the zip file of the MDS 3.0 Quality Measures User's Manual v19.1. Tables 4 to 6 and the text around them define the measure.
- [2024 Hospital-Wide Readmission files, code specifications and map from AHRQ categories to ICD-10 codes](https://qualitynet.cms.gov/inpatient/measures/readmission/resources), 13.0, 2024, retrieved 2026-12-31. The specification names this edition for planned admissions. The files were compared with the 2026 lists in PlannedReadmission.
- [CMS State Operations Manual, chapter 2](https://www.cms.gov/regulations-and-guidance/guidance/manuals/downloads/som107c02.pdf), as retrieved, retrieved 2026-12-31. Read for the certification number ranges of each kind of hospital.
