# Percent of Residents Who Newly Received an Antipsychotic Medication (Short Stay)

> Draft written by AI agents from the public specification named below, and reviewed by AI agents.
> No clinician and no measure steward has reviewed it. Do not use it for reporting or for care.

## Intent

The share of short-stay nursing home residents with no antipsychotic on their first MDS 3.0 assessment who have one on a later assessment of the same episode. Residents with schizophrenia, Tourette syndrome or Huntington disease are left out. A lower rate is better.

CMS programs that list this measure: Nursing Home Quality Initiative. CMS Measures Inventory Tool (CMIT) measure ID 01183. Steward: Centers for Medicare & Medicaid Services.
The steward did not write, review or endorse this package.

### Why it is measured

Federal rules say that a nursing home resident who has not used psychotropic drugs, a group that includes antipsychotics, may not be given them unless they are necessary for a specific condition that is diagnosed and documented (42 CFR 483.45(e)). Counting residents who start one during a short stay shows where to look at prescribing. The specification itself gives no rationale.

### What this package computes

The whole measure for one resident, one facility and one six-month target period: stays, episode, days in the facility, target and initial assessments, look-back scan, exclusions and numerator. The specification applies no risk adjustment to it. Combining several target periods into a facility rate is left out.

## How the specification was read

- MDS record. One Observation (QI-Core Screening Assessment) holds one MDS record: an assessment, an entry or discharge record, or a death in facility record. Its code is the LOINC panel code for the MDS version, and each MDS item is a component with the item's LOINC code. A QuestionnaireResponse was not used because its items carry a linkId and no code in FHIR R4, so the logic would depend on one vendor's form. Separate linked Observations were not used because every rule here reads several items of the same record.
- MDS answers. A coded answer is the LOINC answer code (A0310A = 02 is LA15-3), not the MDS digit. A dash is a component with dataAbsentReason and no value. A date item is a valueDateTime with a date only. An item that allows several answers, such as N0415, is one component per answer.
- Panel codes. LOINC has one panel for the whole instrument in each MDS version and, for versions 1.14.1 to 1.20.1, one for each item set (such as NQ, the quarterly). The logic accepts both, because either is a correct code for one record. An episode can start years before the target period, so older versions are listed too, including codes LOINC has since deprecated. For versions before 1.14.1 only the whole-instrument code was found. The panel code only finds the record; what kind of record it is comes from A0310. The next MDS version needs new codes here.
- Swing beds. The two item sets used only by swing-bed hospitals (SP and SD) are not read, because the measure is about nursing homes. The tracking item set and some older ones have one LOINC code for both settings, and those are read.
- Item codes. The LOINC codes for the items, and the answer lists, were taken from the National Library of Medicine's copy of the LOINC panel for MDS version 1.20.1 (clinicaltables.nlm.nih.gov, LOINC 108256-9), which names the MDS item beside each code. They include 50786-3 for A1600 (entry date) and 52525-3 for A2000 (discharge date).
- Record status. Only final, amended and corrected Observations are read. An inactivated MDS record is entered-in-error, and a modified record replaces the one it corrects.
- Target period. The measurement period is the short-stay target period, six months. Records with a target date after it are ignored, so a resident discharged later counts as still there.
- Target date. It is the entry date for an entry record, the discharge date for a discharge or death record and the assessment reference date for the rest. It is read from the items, not from Observation.effective. A record with no target date, or with no A0310F answer, cannot be placed and is ignored. A date without a day, such as 2026-02, counts as no date. That holds for the entry date on an assessment too.
- Facility. The first performer of the Observation is the facility. The specification builds episodes within one facility, so when a resident has records from several, only those of the facility with the latest record count.
- Short stay. The logic counts the days of every stay in the latest episode and requires 100 or fewer. The day of entry counts and the day of discharge does not. The specification does not say whether the last day of the target period counts for a resident who is still there. It is counted, because only a day of discharge is excepted.
- Reentry. The dates decide, as Chapter 4 says: a return within 30 days of a discharge with return anticipated continues the episode, and any other return starts a new one. A1700 is read only when the discharge record before the entry is missing. If A1700 is then missing too, the entry is taken as an admission.
- Missing entry record. The entry date is taken from the first record of the stay when it lies within 7 days (PPS 5-day), 13 days (OBRA admission) or 106 days (other OBRA) before that record, and otherwise set to that limit. The specification gives no limit for a record with none of these reasons, such as an interim payment assessment. Its own entry date is used, or its assessment date if it has none.
- Missing discharge record. The stay ends on the date of its last assessment, as the specification says. That day stands in for a discharge date, so it is not counted as a day in the facility.
- Records on the same date. The specification orders them by record type and then by the assessment ID that the CMS system assigns. The item subset that sets the record type is derived from A0310A and A0310B. Observation.issued replaces the ID; the specification calls the processing time a slightly better field for the purpose. It is compared to the second. When that is equal too, the record whose id sorts last is taken.
- Discharge and return on the same date. That order puts an entry before a discharge of the same date, although the resident left first. The logic follows it as written, and the missing-record rules then apply: the earlier stay ends at its last assessment, and the next one starts the day after the discharge. This can lower the count of days.
- Interrupted stays. A0310G1 is not read. An interruption shows in the entry and discharge records around it, and the days between them are not counted.
- Target assessment. It is the latest record in the episode with a qualifying reason and a target date no more than 120 days before the episode ends. The episode ends at the last discharge or death, or at the end of the target period. A short-stay resident without one is in the initial population and not in the denominator.
- Initial assessment. It is the first record of the episode that is an OBRA admission assessment, a PPS 5-day assessment or a discharge assessment. It counts as missing when it is the target assessment itself or is dated more than 130 days before it. When the first one is too old, a later one does not take its place, as the rationale in the specification says.
- Look-back scan. For a short stay it covers every record of the episode with a qualifying reason up to the target assessment, with no limit in days.
- Unknown drug class. LOINC has one item for the whole first column of N0415, with one answer for each class, so a dash for the antipsychotic row alone cannot be told from a dash in another row. If the antipsychotic answer is there, the drug was received. Otherwise it was not received when the item has at least one answer and no component without one, and is unknown in every other case.
- Diagnoses. I5250, I5350 and I6000 are answers of one LOINC item, active diagnoses (86671-5), sent as one component per diagnosis. The specification excludes only on a checked diagnosis, so an unanswered section does not exclude. The scan for diagnoses includes the initial assessment, and the scan for unknown drug answers does not.
- Assessments before October 1, 2023. For these the specification points to an older manual and item N0410A. They are not read, because an initial assessment lies within 130 days of a target assessment in 2026.

## Data needed

- Patient
- Observation, one per MDS record: status, category (survey), code (MDS panel, whole instrument or item set), performer (facility), issued
- Observation.component on every record: A0310A (54583-0), A0310B (54584-8), A0310F (58108-2), A1600 entry date (50786-3)
- Observation.component on entry records: A1700 type of entry (54590-5)
- Observation.component on discharge and death records: A2000 discharge date (52525-3)
- Observation.component on assessments: A2300 assessment reference date (54593-9)
- Observation.component on assessments and discharges: N0415 column 1 (93153-5), active diagnoses (86671-5), one component per answer

## Terminology

The logic names codes directly and uses no value set.

## Run it

`pnpm oq test` on this directory translates `cql/NursingHomeNewAntipsychoticShortStay.cql` and runs the 69 synthetic
cases in `tests/`. See [Running measures](../../../docs/running-measures.md).

The same logic is written a second time as SQL on FHIR: views in `views/` turn FHIR resources into
tables, and the query in `sql/` returns one row per patient. `pnpm oq test-sql` on this directory runs
it over the same cases in DuckDB and in PostgreSQL.

## Known Limitations

- CMS is replacing this version of the manual. Version 19.1, effective January 1, 2027, keeps this measure with the same definition. This package follows version 18.0, for target periods in 2026.
- The engine used for the test cases finds a resource only if its meta.profile names the QI-Core profile, so every test resource carries one. Data without it returns no records on an engine configured that way.
- No published FHIR profile for MDS records was used, and the shape of the data described above is this package's own. MDS submissions have to be converted to it first.
- The resident's records must go back to the admission that started the episode. With a shorter history the missing-record rules apply and can turn a long stay into a short one, which puts the resident in this measure by mistake.
- The logic does not check that the facility is a nursing home. It skips the item sets used only by swing-bed hospitals, but their records can also carry a whole-instrument or shared code. Leave those records out.
- A record coded with a panel that is not listed in the logic, such as that of a later MDS version or of one section of the instrument, is ignored without a warning. An older assessment could then be taken as the target. Check the codes first.
- Leave out item V0100 and Section X when you convert an MDS record. In LOINC, V0100A to C and X0600A, X0600B, X0600F and X0700A to C share their codes with A0310A, A0310B, A0310F, A2300, A2000 and A1600, but describe the prior assessment or the erroneous record. The logic takes the first component with a code, so one of these sent first would be read as the record's own answer.
- The result is one resident in one six-month period. For a resident with episodes in two facilities in it, run it once for each facility with only that facility's records.
- The measure reads what the facility recorded on its assessments. It does not see drug orders or claims, or an antipsychotic given only between assessments. It does not judge whether the drug was appropriate.
- Look at how the sender writes N0415. A sender that omits the item when no listed drug was taken, instead of sending "none of the above", makes every resident unknown and so excluded.

## Provenance

Original CQL and synthetic test cases. The measure definition comes from:

- [MDS 3.0 Quality Measures User's Manual](https://www.cms.gov/files/zip/mds-qm-users-manual-v18-0-effective-1-1-2026-associated-user-manuals-march-2026.zip), v18.0, effective January 1, 2026, March 2026 errata release, retrieved 2026-12-31. Table 2-10 defines the measure. Chapter 1 defines the target period, short stay, target and initial assessments and look-back scan. Chapter 4 defines stays and episodes, and what to do when a record is missing
