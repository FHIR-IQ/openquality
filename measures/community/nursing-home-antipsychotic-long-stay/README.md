# Percent of Residents Who Received an Antipsychotic Medication (Long Stay)

> Draft written by AI agents from the public specification named below, and reviewed by AI agents.
> No clinician and no measure steward has reviewed it. Do not use it for reporting or for care.

## Intent

The share of long-stay nursing home residents who received an antipsychotic drug in the quarter, according to their MDS 3.0 assessment or to Medicare and Medicaid claims. Residents with schizophrenia, Tourette syndrome or Huntington disease, in hospice care, or with gaps in Medicare or Medicaid enrollment are left out. A lower rate is better.

CMS programs that list this measure: Nursing Home Quality Initiative. CMS Measures Inventory Tool (CMIT) measure ID 00526. Steward: Centers for Medicare & Medicaid Services.
The steward did not write, review or endorse this package.

### Why it is measured

Federal rules for nursing homes class antipsychotics as psychotropic drugs. They may be given only for a diagnosed and documented condition, and the facility must try to reduce the dose unless that is clinically contraindicated (42 CFR 483.45(c)(3) and (e)). Counting residents who receive them shows where use is high. The specification itself gives no rationale.

### What this package computes

The whole measure for one resident, one facility and one calendar quarter: stays, episode, target and prior assessment, enrollment, claims, exclusions and numerator, except for the codes named under limitations. The specification applies no risk adjustment to it. Averaging a facility's quarters, as public reporting does, is left out.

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
- Antipsychotic on the assessment. It counts only when the target assessment is dated in the target period. The target assessment can be up to 120 days older than the end of the episode, so an earlier one is still the target but its drug item does not count. A claim can still put the resident in the numerator.
- Missing drug item. The specification gives no exclusion for a dash on N0415A1, so the resident stays in the denominator.
- Days in the facility. A fill or a service counts when its date is in the target period and in a stay of the episode, from the day of entry to the day of discharge. The specification for 2026 does not say whether the day of discharge counts. The next version of the manual (version 19.1) says it does, and that reading is used here.
- Date of a claim line. The fill date or the first day of service on the line decides. A line without a date takes the first day of the claim. So does a line whose servicedPeriod has an end and no start.
- Claims that count. Only active claims with use "claim" that name a Medicare or Medicaid coverage are read. Drugs given by a clinician are read from professional claims and from institutional claims with the subtype outpatient, not from inpatient claims.
- Continuous enrollment. The specification asks for enrollment in each month and does not say how many days a month needs. One day is enough here. The condition is tested month by month, so a resident who changes from Medicaid only to Medicare, or from Original Medicare to Medicare Advantage, stays in when no month is missed.
- Medicaid only means Medicaid and no part of Medicare in that month.
- Admission. The day of admission is the first day of the latest episode, not a return after a stay elsewhere. Admitted within one year before the end of the target period includes the same date one year earlier. If the birth date is missing, the resident is handled as under 65.
- Related conditions. The target or the prior assessment and a claim must both report the same condition. The window depends on age and admission for schizophrenia only. For Tourette syndrome and Huntington disease it is always the year before the target assessment, as the specification says.
- Prior assessment. It is the latest record with a qualifying reason in the same episode whose target date is 46 to 165 days before that of the target assessment. This measure uses it only for the related conditions. A resident without one is not excluded.
- Settings of the claims with a diagnosis. The specification names inpatient, outpatient, physician, home health and hospice claims, and leaves out skilled nursing and long-term care claims. The type of bill tells them apart: 018x, 021x, 065x and 066x are not used. An institutional claim without a type of bill is not used. A diagnosis that is only the admitting diagnosis does not count, because the specification names the principal diagnosis and the diagnosis fields.
- Hospice. A Medicare claim counts only if it is institutional, because the specification asks for a Part A hospice claim; type of bill 081x or 082x identifies one, although the CMS list prints the types of bill in its Medicaid table only. Any Medicaid claim other than a pharmacy claim counts if it has a code on the CMS list. The dates of the whole claim decide whether it overlaps the time from the start of the target period to the end of the episode.
- All exclusions apply with or without an antipsychotic. A resident cannot be excluded and in the numerator.
- Drug lists. The lists are the CMS supplemental files for version 18 of the manual, as updated in August 2026. The update removed four National Drug Codes from the March list and added none. The lists of procedure, diagnosis and hospice codes did not change.
- Drug classes and active diagnoses. LOINC codes this MDS item as one question with a list of boxes, not as one yes/no item for each box. The record has one component for each box that is checked, or one for "none of the above". A box that is not listed counts as not checked. A dash counts as not checked, because this measure has no rule for missing answers.

## Data needed

- Patient
- Observation, one per MDS record: status, category (survey), code (MDS panel, whole instrument or item set), performer (facility), issued
- Observation.component on every record: A0310A (54583-0), A0310B (54584-8), A0310F (58108-2), A1600 entry date (50786-3)
- Observation.component on entry records: A1700 type of entry (54590-5)
- Observation.component on discharge and death records: A2000 discharge date (52525-3)
- Observation.component on assessments: A2300 assessment reference date (54593-9)
- Observation.component on the target and prior assessments: N0415 column 1 (93153-5), section I active diagnoses (86671-5)
- Claim: status, use, type, subType, billablePeriod, insurance.coverage, type of bill in supportingInfo, diagnosis, and for each item the product or service, revenue code, service date and place of service
- Coverage: status, period, type (Source of Payment Typology) for Medicaid, and class "plan" with the value Part A, Part B, Part C or Part D for Medicare
- Patient.birthDate

## Terminology

The logic names codes directly and uses no value set.

## Run it

`pnpm oq test` on this directory translates `cql/NursingHomeAntipsychoticLongStay.cql` and runs the 158 synthetic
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
- The public terminology server used to check codes holds the January 2025 HCPCS release, which is older than J2428, and reports that code as unknown. J2428 is on the CMS antipsychotic list and in the CMS January 2026 HCPCS file.
- The 7,634 National Drug Codes are written into the CQL as text, copied by script from the CMS file. They were not looked up one by one on a terminology server. A drug code matches only with 11 digits and no hyphens. Orders and dispensing records coded in RxNorm do not match.
- The terminology server does not hold the NUBC revenue codes and types of bill, the CARIN Blue Button codes or the Source of Payment Typology. The hospice revenue codes and types of bill were checked against the CMS supplemental files, the other types of bill against the Medicare Claims Processing Manual (chapter 1) and the CMS Blue Button data dictionary, the CARIN codes against the published implementation guide, and the payment codes against the Payer Type value set in VSAC.
- Three kinds of hospice evidence for Medicaid are not read, because no FHIR code system for them was found: eligibility group 44, CMS-64 service category 26 and type of service 087. A resident known to be in hospice only from one of these is not excluded.
- CMS does not use the type of bill to find Medicaid hospice claims in New Jersey, because of data quality. This package does not know the state and uses it everywhere.
- Claims are read as QI-Core Claim resources. QI-Core has no profile for ExplanationOfBenefit, which is what Medicare and most payers send, so those records must be converted first.
- The measure needs MDS records, Medicare and Medicaid claims and enrollment for the same person. A nursing home does not normally hold the claims. Without the enrollment records every resident is excluded.
- A check-all item in LOINC cannot say which box has a dash. A dash is therefore read as not checked for every box.

## Provenance

Original CQL and synthetic test cases. The measure definition comes from:

- [MDS 3.0 Quality Measures User's Manual](https://www.cms.gov/files/zip/mds-qm-users-manual-v18-0-effective-1-1-2026-associated-user-manuals-march-2026.zip), v18.0, effective January 1, 2026, March 2026 errata release, retrieved 2026-12-31. Table 2-31 defines the measure. Chapter 1 defines the target period, long stay, target assessment and prior assessment. Chapter 4 defines stays and episodes, and what to do when a record is missing
- [Supplemental files for the MDS Quality Measures User's Manual V18.0](https://www.cms.gov/files/zip/supplemental-files-mds-qm-users-manual-v18-0-effective-1-1-2026-associated-user-manuals-august-2026.zip), August 2026 update, retrieved 2026-12-31. The lists of National Drug Codes, HCPCS codes, ICD-10-CM codes and hospice codes that the measure uses
