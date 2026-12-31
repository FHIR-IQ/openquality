# Percentage of Short-Stay Residents Who Have Had an Outpatient Emergency Department Visit

> Draft written by AI agents from the public specification named below, and reviewed by AI agents.
> No clinician and no measure steward has reviewed it. Do not use it for reporting or for care.

## Intent

The share of nursing home stays, begun within a day of leaving a hospital, in which the resident had an emergency department visit within 30 days of entry that did not lead to an unplanned admission or an observation stay. It covers people with fee-for-service Medicare. A lower rate is better.

CMS programs that list this measure: Nursing Home Quality Initiative, Care Compare, Five-Star Quality Rating System. CMS Measures Inventory Tool (CMIT) measure ID 00547. Steward: Centers for Medicare & Medicaid Services.
The steward did not write, review or endorse this package.

### Why it is measured

Frequent emergency visits can mean that a nursing home does not assess or care for new residents well enough. Better preventive care and access to clinicians in an emergency may avoid some of them. CMS reports the measure to the public and uses it in the star ratings.

### What this package computes

The unadjusted patient-level part of the measure: which nursing home stays count, which are excluded, and which were followed by an outpatient emergency visit within 30 days. The rate it gives is an observed, unadjusted rate. CMS publishes a risk-standardized rate, which comes from a statistical model fitted to every nursing home in the country, and this package does not compute it. Never present the result as the CMS measure rate.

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
- An emergency visit on the day of entry counts, whichever came first. The claims have no time of day, and the specification leaves out only visits that led to observation or an unplanned admission. The rehospitalization measure of this project treats inpatient and observation care that ended on the day of entry as care before the nursing home. That is not done here, because most residents enter on the day they leave the hospital, and a visit on that day is then more likely to come after entry.
- An emergency visit is an outpatient hospital claim with revenue code 0450, 0451, 0452, 0456, 0459 or 0981. Its date is the first day of the claim. A claim that also has observation code 0760 or 0762 is an observation stay and not an emergency visit.
- A visit does not count when its claim ends on the day that an observation claim or an unplanned hospital claim begins. The dates must be equal, as the specification says, so a visit counts when the admission begins the day after.
- A visit that led to a planned admission counts. The specification takes a visit out only for an unplanned one, unlike in the long-stay measure. An admission to a rehabilitation or long-term care hospital does not take it out either.
- Planned admissions follow the CMS Planned Readmission Algorithm with the 2024 hospital-wide code lists, which the specification names. The shared library PlannedReadmission has the 2026 lists. For codes valid in both years they differ in four COVID-19 diagnoses (J12.82, U07.1, U09.9, Z86.16), which are acute only in 2026. The logic treats them as the 2024 lists do.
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

`pnpm oq test` on this directory translates `cql/NursingHomeEmergencyVisitShortStay.cql` and runs the 69 synthetic
cases in `tests/`. See [Running measures](../../../docs/running-measures.md).

## Known Limitations

- A resident who went home from the hospital, visited an emergency department the next day and entered the nursing home from there is counted as having had a visit after entry. The claims do not show the order.
- The result is unadjusted. It must not be used to compare nursing homes, because residents differ between them.
- CMS also excludes residents with missing data for the risk adjustment. The covariates are not read here, so those residents stay in.
- No published FHIR profile for MDS records was used, and the shape of the data is this project's own. MDS submissions have to be converted to it first.
- The logic does not check that a facility is a nursing home. Leave out records of swing-bed hospitals that carry a whole-instrument or shared code.
- LOINC 50786-3 stands for A1600 and 52525-3 for A2000. They were chosen by name, and it was not checked that the LOINC panels for the MDS use these two codes.
- The revenue, type of bill and discharge status codes belong to the National Uniform Billing Committee. The terminology server does not hold them, and the committee's own list is licensed, so it was not used. The revenue codes are the ones that the specification names.

## Provenance

Original CQL and synthetic test cases. The measure definition comes from:

- [Nursing Home Care Compare Claims-Based Quality Measure Technical Specifications](https://www.cms.gov/files/zip/mds-qm-users-manual-v19-1-effective-1-1-2027-associated-user-manuals.zip), July 2025, retrieved 2026-12-31. In the zip file of the MDS 3.0 Quality Measures User's Manual v19.1. Tables 7 to 9 and the text before them define the measure.
- [2024 Hospital-Wide Readmission files, code specifications and map from AHRQ categories to ICD-10 codes](https://qualitynet.cms.gov/inpatient/measures/readmission/resources), 13.0, 2024, retrieved 2026-12-31. The specification names this edition for planned admissions. The files were compared with the 2026 lists in PlannedReadmission.
- [CMS State Operations Manual, chapter 2](https://www.cms.gov/regulations-and-guidance/guidance/manuals/downloads/som107c02.pdf), as retrieved, retrieved 2026-12-31. Read for the certification number ranges of each kind of hospital.
