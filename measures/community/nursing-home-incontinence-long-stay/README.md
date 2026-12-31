# Percent of Residents with New or Worsened Bowel or Bladder Incontinence (Long Stay)

> Draft written by AI agents from the public specification named below, and reviewed by AI agents.
> No clinician and no measure steward has reviewed it. Do not use it for reporting or for care.

## Intent

The share of long-stay nursing home residents whose bowel or bladder control is worse on the latest MDS 3.0 assessment in the episode than on an assessment 46 to 165 days earlier. A lower rate is better.

CMS programs that list this measure: Nursing Home Quality Initiative. CMS Measures Inventory Tool (CMIT) measure ID 00514. Steward: Centers for Medicare & Medicaid Services.
The steward did not write, review or endorse this package.

### Why it is measured

Incontinence can limit activities, embarrass a resident and raise the risk of skin breakdown, infection and falls, as the CMS assessment manual explains. Federal rules require nursing homes to help residents keep their continence, and to restore it as far as possible (42 CFR 483.25(e)). The specification itself gives no rationale.

### What this package computes

The whole patient-level measure for one resident, one facility and one calendar quarter: stays, episode, days in the facility, target assessment, prior assessment, exclusions and numerator. The result is unadjusted: the risk adjustment that CMS applies to the facility rate is left out. Averaging a facility's quarters, as public reporting does, is left out.

## How the specification was read

- MDS record. One Observation (QI-Core Screening Assessment) holds one MDS record: an assessment, an entry or discharge record, or a death in facility record. Its code is the LOINC panel code for the MDS version, and each MDS item is a component with the item's LOINC code. A QuestionnaireResponse was not used because its items carry a linkId and no code in FHIR R4, so the logic would depend on one vendor's form. Separate linked Observations were not used because every rule here reads several items of the same record.
- MDS answers. A coded answer is the LOINC answer code (A0310A = 02 is LA15-3), not the MDS digit. A dash is a component with dataAbsentReason and no value. A date item is a valueDateTime with a date only.
- Panel codes. LOINC has one panel for the whole instrument in each MDS version and, for versions 1.14.1 to 1.20.1, one for each item set (such as NQ, the quarterly). The logic accepts both, because either is a correct code for one record. An episode can start years before the target period, so older versions are listed too, including codes LOINC has since deprecated. For versions before 1.14.1 only the whole-instrument code was found. The panel code only finds the record; what kind of record it is comes from A0310. The next MDS version needs new codes here.
- Swing beds. The two item sets used only by swing-bed hospitals (SP and SD) are not read, because the measure is about nursing homes. The tracking item set and some older ones have one LOINC code for both settings, and those are read.
- Item codes for dates. LOINC 50786-3 (Date of entry) stands for A1600 and 52525-3 (Discharge date) for A2000. LOINC's panel definitions for MDS versions 1.18.11, 1.19.1 and 1.20.1, as the National Library of Medicine serves them (clinicaltables.nlm.nih.gov/loinc_form_definitions), list both codes for these items. The other MDS item and answer codes in the logic were found there too, except the older item codes explained below.
- Record status. Only final, amended and corrected Observations are read. An inactivated MDS record is entered-in-error, and a modified record replaces the one it corrects.
- Target period. The measurement period is the long-stay target period, one calendar quarter. Records with a target date after it are ignored, so a resident discharged later counts as still there.
- Target date. It is the entry date for an entry record, the discharge date for a discharge or death record and the assessment reference date for the rest. It is read from the items, not from Observation.effective. A record with no target date, or with no A0310F answer, cannot be placed and is ignored. A date without a day, such as 2026-02, counts as no date. That holds for the entry date on an assessment too.
- Facility. The first performer of the Observation is the facility. The specification builds episodes within one facility, so when a resident has records from several, only those of the facility with the latest record count.
- Long stay. The logic counts the days of every stay in the latest episode and requires 101 or more. The day of entry counts and the day of discharge does not. The specification does not say whether the last day of the target period counts for a resident who is still there. It is counted, because only a day of discharge is excepted.
- Reentry. The dates decide, as Chapter 4 says: a return within 30 days of a discharge with return anticipated continues the episode, and any other return starts a new one. A1700 is read only when the discharge record before the entry is missing. If A1700 is then missing too, the entry is taken as an admission.
- Missing entry record. The entry date is taken from the first record of the stay when it lies within 7 days (PPS 5-day), 13 days (OBRA admission) or 106 days (other OBRA) before that record, and otherwise set to that limit. The specification gives no limit for a record with none of these reasons, such as an interim payment assessment. Its own entry date is used, or its assessment date if it has none.
- Missing discharge record. The stay ends on the date of its last assessment, as the specification says. That day stands in for a discharge date, so it is not counted as a day in the facility.
- Records on the same date. The specification orders them by record type and then by the assessment ID that the CMS system assigns. The item subset that sets the record type is derived from A0310A and A0310B. Observation.issued replaces the ID; the specification calls the processing time a slightly better field for the purpose. It is compared to the second. When that is equal too, the record whose id sorts last is taken.
- Discharge and return on the same date. That order puts an entry before a discharge of the same date, although the resident left first. The logic follows it as written, and the missing-record rules then apply: the earlier stay ends at its last assessment, and the next one starts the day after the discharge. This can lower the count of days.
- Interrupted stays. A0310G1 is not read. An interruption shows in the entry and discharge records around it, and the days between them are not counted.
- Target assessment. It is the latest record in the episode with a qualifying reason and a target date no more than 120 days before the episode ends. The episode ends at the last discharge or death, or at the end of the target period. A long-stay resident without one is in the initial population and not in the denominator.
- Prior assessment. It is the latest record in the same episode with a qualifying reason and a target date 46 to 165 days before that of the target assessment, both days included. A PPS 5-day, admission or discharge assessment can be the prior assessment.
- No prior assessment. The specification asks for a prior assessment in the denominator and names its absence as an exclusion too. The denominator rule is used, so such a resident is in the initial population only. The rate is the same either way.
- New or worse. Bowel control counts as worse at any step up from 0, 1 or 2. Bladder control counts from always or occasionally incontinent to frequently or always, and from frequently to always. The step from always continent to occasionally incontinent of bladder does not count.
- Codes of the continence items. The LOINC panels for MDS versions 1.17 to 1.20.1 give 95735-7 for H0300 and 95736-5 for H0400. LOINC's first MDS 3.0 panel (54580-6, now deprecated) gave 54770-3 and 54771-1, which are still active, so a sender may use them. Both pairs are read. The answer codes are the same in both pairs for assessments from version 1.18.11 on, the only ones that this measure can count. When a record has both codes for an item, the current one decides, also when it has a dash.
- Not rated. The answer 9 is not a dash, so it does not exclude, and it is not a step in the scale, so it does not count as worse. Such residents stay in the denominator unless the catheter or ostomy exclusion applies.
- Exclusions and the numerator. A dash in a continence item excludes only residents outside the numerator. Coma, an indwelling catheter, an ostomy and an admission or 5-day target exclude every resident.
- Check boxes. H0100A and H0100C are check boxes on the MDS form. LOINC has a code for the single box (yes or no), used in LOINC's first MDS 3.0 panel (54580-6, now deprecated), and a code for the whole list, used in the current panels, where every checked box is one component with the box as its answer. Both are read. When a record has both, the single code decides.
- Wording of the codes. The LOINC name of the single ostomy item (54764-6) mentions suprapubic catheters, which the current form counts under the indwelling catheter. Either item excludes, so the result is the same.
- Unchecked and unanswered. In the list form a box that is not among the answers is unchecked, because "none of the above" is an answer too. A list with no answer at all is read as a dash for all its boxes. A dash for one box can only be sent with the single code, as a component without a value.
- Missing items. The specification excludes on a dash. An item that is absent, or whose answer is not one of the MDS answers, is treated the same way, because the absence of an answer is not evidence of a negative one.
- Admission and 5-day assessments. The exclusion looks at the target assessment only, and either reason is enough, also when the same assessment is a quarterly one or a discharge. The logic does not go back to an earlier assessment in that case.
- Start date. Assessments dated before October 1, 2023 are excluded, as the specification says. That cannot happen in a target period in 2026.

## Data needed

- Patient
- Observation, one per MDS record: status, category (survey), code (MDS panel, whole instrument or item set), performer (facility), issued
- Observation.component on every record: A0310A (54583-0), A0310B (54584-8), A0310F (58108-2), A1600 entry date (50786-3)
- Observation.component on entry records: A1700 type of entry (54590-5)
- Observation.component on discharge and death records: A2000 discharge date (52525-3)
- Observation.component on assessments: A2300 assessment reference date (54593-9)
- Observation.component on assessments and discharges: H0300 urinary continence (95735-7, or the older 54770-3) and H0400 bowel continence (95736-5, or the older 54771-1)
- Observation.component on assessments and discharges: B0100 comatose (54597-0)
- Observation.component on assessments and discharges: H0100A indwelling catheter (54762-0) and H0100C ostomy (54764-6) as yes or no items, or as answers (LA27819-4, LA27821-0) in the list of appliances (86624-4)

## Terminology

The logic names codes directly and uses no value set.

## Run it

`pnpm oq test` on this directory translates `cql/NursingHomeIncontinenceLongStay.cql` and runs the 122 synthetic
cases in `tests/`. See [Running measures](../../../docs/running-measures.md).

The same logic is written a second time as SQL on FHIR: views in `views/` turn FHIR resources into
tables, and the query in `sql/` returns one row per patient. `pnpm oq test-sql` on this directory runs
it over the same cases in DuckDB and in PostgreSQL.

## Known Limitations

- This package follows version 18.0 of the manual, for target periods in 2026. Version 19.1 applies from January 1, 2027 and defines this measure in the same way.
- The package gives the unadjusted result for one resident. CMS publishes a facility rate that is adjusted for resident characteristics by logistic regression and by the national rate. The covariates are severe cognitive impairment on the target assessment and three mobility items on the prior one. Neither the covariates nor the regression is computed here, so a rate made from this package is not the published rate.
- The measure reads what the facility recorded on the assessment. It is not checked against diagnoses, orders, results or notes.
- The test cases do not cover the exclusion of assessments dated before October 1, 2023, because all cases share a target period in 2026.
- The engine used for the test cases finds a resource only if its meta.profile names the QI-Core profile, so every test resource carries one. Data without it returns no records on an engine configured that way.
- No published FHIR profile for MDS records was used, and the shape of the data described above is this package's own. MDS submissions have to be converted to it first.
- The resident's records must go back to the admission that started the episode, or at least far enough to count 101 days. With a shorter history the missing-record rules apply and can turn a long stay into a short one.
- The logic does not check that the facility is a nursing home. It skips the item sets used only by swing-bed hospitals, but their records can also carry a whole-instrument or shared code. Leave those records out.
- A record coded with a panel that is not listed in the logic, such as that of a later MDS version or of one section of the instrument, is ignored without a warning. An older assessment could then be taken as the target. Check the codes first.
- The result is one resident in one quarter. For a resident with episodes in two facilities in the same quarter, run it once for each facility with only that facility's records.

## Provenance

Original CQL and synthetic test cases. The measure definition comes from:

- [MDS 3.0 Quality Measures User's Manual](https://www.cms.gov/files/zip/mds-qm-users-manual-v18-0-effective-1-1-2026-associated-user-manuals-march-2026.zip), v18.0, effective January 1, 2026, March 2026 errata release, retrieved 2026-12-31. Table 2-30 defines the measure. Chapter 1 defines the target period, long stay, target assessment and prior assessment. Chapter 4 defines stays and episodes, and what to do when a record is missing. Chapter 3 defines the risk adjustment
- [MDS 3.0 Item Sets](https://www.cms.gov/files/zip/final-mds-3-0-item-sets-v1-20-1v4-update-j1900-october-2025.zip), v1.20.1v4, effective October 1, 2025, retrieved 2026-12-31. The forms give the answers of B0100, H0300 and H0400 and show that H0100A and H0100C are check boxes in a list that ends with "none of the above"
- [Long-Term Care Facility Resident Assessment Instrument 3.0 User's Manual](https://www.cms.gov/files/document/final-mds-3-0-rai-manual-v1-20-11-october-2026.pdf), v1.20.11, October 2026, retrieved 2026-12-31. Used for the reasons given for the measure and for how the items are coded. It does not define the measure
