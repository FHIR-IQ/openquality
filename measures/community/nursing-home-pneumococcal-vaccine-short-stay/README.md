# Percent of Residents Assessed and Appropriately Given the Pneumococcal Vaccine (Short Stay)

> Draft written by AI agents from the public specification named below, and reviewed by AI agents.
> No clinician and no measure steward has reviewed it. Do not use it for reporting or for care.

## Intent

The share of short-stay nursing home residents whose most recent MDS 3.0 assessment in the episode shows that their pneumococcal vaccination is up to date, or that they declined it or could not have it for a medical reason. A higher rate is better.

CMS programs that list this measure: Nursing Home Quality Initiative. CMS Measures Inventory Tool (CMIT) measure ID 01125. Steward: Centers for Medicare & Medicaid Services.
The steward did not write, review or endorse this package.

### Why it is measured

Federal rules require a nursing home to offer each resident a pneumococcal vaccine, unless it is contraindicated or the resident has already had it, and to record whether it was given, refused or contraindicated (42 CFR 483.80(d)(2)). This measure counts the residents for whom one of these is on record. The specification itself gives no rationale.

### What this package computes

The whole measure for one resident, one facility and one six-month target period: stays, episode, days in the facility, target assessment, exclusion and numerator. The specification applies no risk adjustment to it. Combining several target periods into a facility rate is left out, and so are the three component rates that CMS lists as separate measures (up to date, declined, contraindicated).

## How the specification was read

- MDS record. One Observation (QI-Core Screening Assessment) holds one MDS record: an assessment, an entry or discharge record, or a death in facility record. Its code is the LOINC panel code for the MDS version, and each MDS item is a component with the item's LOINC code. A QuestionnaireResponse was not used because its items carry a linkId and no code in FHIR R4, so the logic would depend on one vendor's form. Separate linked Observations were not used because every rule here reads several items of the same record.
- MDS answers. A coded answer is the LOINC answer code (A0310A = 02 is LA15-3), not the MDS digit. A dash is a component with dataAbsentReason and no value. A date item is a valueDateTime with a date only.
- Panel codes. LOINC has one panel for the whole instrument in each MDS version and, for versions 1.14.1 to 1.20.1, one for each item set (such as NQ, the quarterly). The logic accepts both, because either is a correct code for one record. An episode can start years before the target period, so older versions are listed too, including codes LOINC has since deprecated. For versions before 1.14.1 only the whole-instrument code was found. The panel code only finds the record; what kind of record it is comes from A0310. The next MDS version needs new codes here.
- Swing beds. The two item sets used only by swing-bed hospitals (SP and SD) are not read, because the measure is about nursing homes. The tracking item set and some older ones have one LOINC code for both settings, and those are read.
- Item codes. The LOINC codes for the items, and the answer lists, were taken from the National Library of Medicine's copy of the LOINC panel for MDS version 1.20.1 (clinicaltables.nlm.nih.gov, LOINC 108256-9), which names the MDS item beside each code. They include 50786-3 for A1600 (entry date) and 52525-3 for A2000 (discharge date).
- Record status. Only final, amended and corrected Observations are read. An inactivated MDS record is entered-in-error, and a modified record replaces the one it corrects.
- Target period. The measurement period is the short-stay target period, six months. Records with a target date after it are ignored, so a resident discharged later counts as still there. The description in the specification mentions a 12-month reporting period, but its selection rules use six months. The rules are followed.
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
- Numerator. O0300A = 1, or O0300B = 1 or 2. The three criteria are joined by or, so an accepted reason counts even when O0300A has a dash.
- Unanswered items. The specification has no exclusion for a dash in O0300. Such a resident stays in the denominator and is not in the numerator.
- Age. It is counted from Patient.birthDate and not from A0900 on the record. A resident whose fifth birthday is after the date of the target assessment is excluded. Without a full birth date the resident is not excluded.

## Data needed

- Patient: birthDate
- Observation, one per MDS record: status, category (survey), code (MDS panel, whole instrument or item set), performer (facility), issued
- Observation.component on every record: A0310A (54583-0), A0310B (54584-8), A0310F (58108-2), A1600 entry date (50786-3)
- Observation.component on entry records: A1700 type of entry (54590-5)
- Observation.component on discharge and death records: A2000 discharge date (52525-3)
- Observation.component on assessments: A2300 assessment reference date (54593-9)
- Observation.component on assessments and discharges: O0300A (55022-8), O0300B (45956-0)

## Terminology

The logic names codes directly and uses no value set.

## Run it

`pnpm oq test` on this directory translates `cql/NursingHomePneumococcalVaccineShortStay.cql` and runs the 60 synthetic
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
- The result shows what the facility recorded on one assessment, not a vaccination record. It does not check the vaccine product, the date or the doses.

## Provenance

Original CQL and synthetic test cases. The measure definition comes from:

- [MDS 3.0 Quality Measures User's Manual](https://www.cms.gov/files/zip/mds-qm-users-manual-v18-0-effective-1-1-2026-associated-user-manuals-march-2026.zip), v18.0, effective January 1, 2026, March 2026 errata release, retrieved 2026-12-31. Table 2-6 defines the measure. Chapter 1 defines the target period, short stay and target assessment. Chapter 4 defines stays and episodes, and what to do when a record is missing
