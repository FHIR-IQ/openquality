# Percent of Residents Whose Ability to Walk Independently Worsened (Long Stay)

> Draft written by AI agents from the public specification named below, and reviewed by AI agents.
> No clinician and no measure steward has reviewed it. Do not use it for reporting or for care.

## Intent

The share of long-stay nursing home residents who need more help to walk 10 feet on their most recent MDS 3.0 assessment than on one 46 to 165 days earlier. Unadjusted. A lower rate is better.

CMS programs that list this measure: Nursing Home Quality Initiative. CMS Measures Inventory Tool (CMIT) measure ID 00530. Steward: Centers for Medicare & Medicaid Services.
The steward did not write, review or endorse this package.

### Why it is measured

Federal rules require nursing homes to see that a resident's ability to walk and carry out other daily activities does not decline unless the clinical condition makes that unavoidable (42 CFR 483.24(a) and (b)). A fall of one level between two assessments shows a loss while the resident is in the facility's care. The specification itself gives no rationale.

### What this package computes

The unadjusted, resident-level part of the measure for one facility and one calendar quarter: stays, episode, target and prior assessment, exclusions and numerator. The steward's risk adjustment, and the average of a facility's quarters used in public reporting, are left out.

## How the specification was read

- MDS record. One Observation (QI-Core Screening Assessment) holds one MDS record: an assessment, an entry or discharge record, or a death in facility record. Its code is the LOINC panel code for the MDS version, and each MDS item is a component with the item's LOINC code. A QuestionnaireResponse was not used because its items carry a linkId and no code in FHIR R4, so the logic would depend on one vendor's form. Separate linked Observations were not used because every rule here reads several items of the same record.
- MDS answers. A coded answer is the LOINC answer code (A0310A = 02 is LA15-3), not the MDS digit. A dash is a component with dataAbsentReason and no value. A date item is a valueDateTime with a date only.
- Panel codes. LOINC has one panel for the whole instrument in each MDS version and, for versions 1.14.1 to 1.20.1, one for each item set (such as NQ, the quarterly). The logic accepts both, because either is a correct code for one record. An episode can start years before the target period, so older versions are listed too, including codes LOINC has since deprecated. For versions before 1.14.1 only the whole-instrument code was found. The panel code only finds the record; what kind of record it is comes from A0310. The next MDS version needs new codes here.
- Swing beds. The two item sets used only by swing-bed hospitals (SP and SD) are not read, because the measure is about nursing homes. The tracking item set and some older ones have one LOINC code for both settings, and those are read.
- Item codes. The LOINC code of every MDS item and answer was checked against the membership of the MDS 3.0 panels in the LOINC forms service of the National Library of Medicine (item sets NC, NQ and ND, versions 1.19.1 and 1.20.1).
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
- Shared logic. Sections 1 to 4 of the CQL (records, stays, episode, target assessment) are the same, line for line, as in the package for physical restraints (CMIT 00529). The test cases there cover more record sequences, such as missing entry and discharge records.
- Prior assessment. It is the latest record with a qualifying reason in the same episode whose target date is 46 to 165 days before that of the target assessment. The window runs back from the target assessment, not from the end of the episode.
- No prior assessment. The specification requires a prior assessment in the denominator and also lists its absence as an exclusion. Here such a resident is in the initial population and not in the denominator. The rate is the same either way.
- Performance columns. The manual picks the column of section GG by the reason for the assessment: discharge column for a discharge, OBRA/interim column for an OBRA assessment other than admission with no PPS reason, admission column for an admission or 5-day assessment. LOINC gives all three columns the same item code, so a flat list of components cannot tell them apart. The record must therefore carry the answer from the column the manual picks. If an item is sent twice with different answers, the logic treats it as missing and does not guess.
- Missing performance answers. The specification excludes on a dash. An item that is absent is treated the same way. The RAI manual requires section GG on every assessment type used here, so a blank in the chosen column is missing data and not a skipped item.
- Levels. 06 is independent and 01 is dependent, so a lower number means more help. The four "not attempted" answers count as 01.
- Exclusions and assessments. Comatose, life expectancy and hospice care are read on the prior assessment only, as the specification says. The same facts on the target assessment do not exclude.
- Hospice care. LOINC codes this MDS item as one question with a list of boxes, not as one yes/no item for each box. The record has one component for each box that is checked, or one for "none of the above". A box that is not listed counts as not checked. A component with dataAbsentReason, or no component at all, is read as a dash on the box the measure needs (O0110K1b). For B0100 and J1400 an absent item is also treated like a dash.
- First assessment after entry. A0310E excludes when it is yes. When it is missing the resident stays in, because the specification names only the answer yes.
- Prior discharge. A discharge with return anticipated can be the prior assessment. One with return not anticipated ends the episode, so it cannot be, and no test case shows it.

## Data needed

- Patient
- Observation, one per MDS record: status, category (survey), code (MDS panel, whole instrument or item set), performer (facility), issued
- Observation.component on every record: A0310A (54583-0), A0310B (54584-8), A0310F (58108-2), A1600 entry date (50786-3)
- Observation.component on entry records: A1700 type of entry (54590-5)
- Observation.component on discharge and death records: A2000 discharge date (52525-3)
- Observation.component on assessments: A2300 assessment reference date (54593-9)
- Observation.component on the target assessment: A0310E (54587-1), GG0170I (95004-8)
- Observation.component on the prior assessment: B0100 (54597-0), J1400 (54846-1), O0110 column b (86761-4), GG0170I (95004-8)

## Terminology

The logic names codes directly and uses no value set.

## Run it

`pnpm oq test` on this directory translates `cql/NursingHomeWalkingWorsenedLongStay.cql` and runs the 81 synthetic
cases in `tests/`. See [Running measures](../../../docs/running-measures.md).

The same logic is written a second time as SQL on FHIR: views in `views/` turn FHIR resources into
tables, and the query in `sql/` returns one row per patient. `pnpm oq test-sql` on this directory runs
it over the same cases in DuckDB and in PostgreSQL.

## Known Limitations

- The engine used for the test cases finds a resource only if its meta.profile names the QI-Core profile, so every test resource carries one. Data without it returns no records on an engine configured that way.
- No published FHIR profile for MDS records was used, and the shape of the data described above is this package's own. MDS submissions have to be converted to it first.
- The resident's records must go back to the admission that started the episode, or at least far enough to count 101 days. With a shorter history the missing-record rules apply and can turn a long stay into a short one.
- The logic does not check that the facility is a nursing home. It skips the item sets used only by swing-bed hospitals, but their records can also carry a whole-instrument or shared code. Leave those records out.
- A record coded with a panel that is not listed in the logic, such as that of a later MDS version or of one section of the instrument, is ignored without a warning. An older assessment could then be taken as the target. Check the codes first.
- The result is one resident in one quarter. For a resident with episodes in two facilities in the same quarter, run it once for each facility with only that facility's records.
- The result is unadjusted. The steward adjusts this measure with a regression on eating, transfers, walking, cognition, age, sex, vision and oxygen use, and none of that is here. Do not compare facilities with it or call it the measure score.
- The converter that turns an MDS submission into FHIR has to choose the section GG column by the rule above. The logic cannot detect a single answer taken from the wrong column.
- A check-all item in LOINC cannot say which box has a dash. Send the dash component only when the box this measure reads has the dash; a dash on another box, sent the same way, would exclude the resident by mistake.
- Assessments dated before October 1, 2023 are excluded, as the specification says. With target periods in 2026 the rule is never reached, so no test case covers it.
- The measure reads what the facility recorded on the assessments it uses. It does not see changes between them.

## Provenance

Original CQL and synthetic test cases. The measure definition comes from:

- [MDS 3.0 Quality Measures User's Manual](https://www.cms.gov/files/zip/mds-qm-users-manual-v18-0-effective-1-1-2026-associated-user-manuals-march-2026.zip), v18.0, effective January 1, 2026, March 2026 errata release, retrieved 2026-12-31. Table 2-27 defines the measure. Chapter 1 defines the target period, long stay, target assessment and prior assessment. Chapter 4 defines stays and episodes, and what to do when a record is missing
- [Long-Term Care Facility Resident Assessment Instrument 3.0 User's Manual](https://www.cms.gov/files/document/final-mds-3-0-rai-manual-v1-20-11-october-2026.pdf), v1.20.11, October 2026, retrieved 2026-12-31. Chapter 3, section GG: which assessments need the performance items, and what the answers mean
