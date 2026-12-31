# Hospice and Palliative Care Composite Process Measure: Comprehensive Assessment at Admission

> Draft written by AI agents from the public specification named below, and reviewed by AI agents.
> No clinician and no measure steward has reviewed it. Do not use it for reporting or for care.

## Intent

Among completed hospice stays of adults, the share in which the hospice did all seven checks that belong to a good admission: care preferences, spiritual concerns, pain screening and assessment, shortness of breath screening and treatment, and a bowel regimen for patients on a scheduled opioid. Missing one means no credit.

CMS programs that list this measure: Hospice Quality Reporting Program. CMS Measures Inventory Tool (CMIT) measure ID 00322. Steward: Centers for Medicare & Medicaid Services.
The steward did not write, review or endorse this package.

### Why it is measured

A separate score for each check does not show whether one patient got all of them. Counting a stay only when nothing was missed does, and it gives families one figure to compare. The measure manual listed below calls this an "all or none" design.

### What this package computes

The whole measure for each stay of one patient: which stays count, both exclusions and the composite numerator. Each of the seven care processes is a separate CQL function, but only the composite is reported. A hospice's score, the 20-stay reporting minimum, rounding, and state and national averages are left out. The measure has no risk adjustment.

## How the specification was read

- Unit counted. The measure counts stays and a patient can have several. Each stay is represented by its discharge record, so the populations are lists of Observations.
- HOPE record. One Observation (QI-Core Screening Assessment) holds one HOPE record. Its code is the LOINC panel for the HOPE admission or discharge record, and each HOPE item is a component with the item's LOINC code. This is the shape the nursing home restraint package in this repository uses for MDS records.
- HOPE answers. A coded answer is the LOINC answer code, not the HOPE number (F2000A = 1 is LA34599-3). A dash is a component with dataAbsentReason and no value. J0910C, where several boxes can be checked, is one component for each checked box. A date without a day, such as 2026-03, counts as no date. That holds for the admission and discharge dates and for the dates of care.
- Kind of record. The panel code tells an admission record from a discharge record, so item A0250 is not read. A record coded only with the panel for the whole HOPE instrument is ignored.
- Type 1, 2 and 3 stays. The manual samples stays that have a discharge record in the period, then excludes stays of type 2 (no admission record) and type 3 (no discharge record). Type 3 stays are never sampled, so here they are outside the initial population. Type 2 stays are in the denominator and in the denominator exclusions.
- Pairing. An admission and a discharge record belong to one stay when the first performer (the hospice) and the admission date are the same, as the manual says.
- Duplicate records. For one hospice and admission date only the last submitted record of each kind is used. Observation.issued stands for the submission time. The manual breaks ties by the assessment number that the CMS system assigns; the resource id is used instead. The choice is made before the discharge date is tested against the period, so a correction can move a stay out of it.
- Invalid stay. A discharge date before the admission date is ignored, because the manual says a stay cannot end before it starts.
- Admission date. Item A0220 on the record is used everywhere, including for age, not Observation.effective.
- Windows. Preferences and spiritual concerns must be asked about from 7 days before to 5 days after admission. For the pain and shortness of breath screenings the manual gives only a latest day, 2 days after admission. An earlier screening therefore counts, however early. The same holds for the pain assessment, treatment and bowel regimen, which only have a limit of 1 day after the event they follow.
- Gate questions. The manual does not test J0900A, J0910A or J2030A (was it done), only the dates and results that follow them. The logic does the same.
- Treatment date. The manual accepts a treatment for shortness of breath by its date alone and does not test for J2040A = 2. The bowel regimen is read the same way. HOPE skips the date unless the answer is yes.
- Missing answers. An item that is absent or a dash never meets a criterion. A stay with no answer on pain, shortness of breath or scheduled opioid fails, because the manual asks for an explicit 0 to waive the second step.
- Exclusions. An excluded stay is reported in the denominator and the denominator exclusion, and not in the numerator. Subtract the exclusions to get the manual's denominator.
- Period. The manual says to determine the reporting period and does not fix one. Calendar year 2026 is the default here. Set it to match the report you compare with.

## Data needed

- Patient: birthDate
- Observation, one per HOPE record: status, category (survey), code (HOPE admission or discharge panel), performer (hospice), issued
- Observation.component on every record: A0220 admission date (52455-3)
- Observation.component on discharge records: A0270 discharge date (52525-3)
- Observation.component on admission records, preferences: F2000A and B (106637-2, 106635-6), F2100A and B (106639-8, 106640-6), F2200A and B (106646-3, 106645-5), F3000A and B (106643-0, 106642-2)
- Observation.component on admission records, pain: J0900B, C and D (106666-1, 106667-9, 106669-5), J0910B and C (106672-9, 106673-7)
- Observation.component on admission records, shortness of breath: J2030B and C (106677-8, 106678-6), J2040A and B (106680-2, 106681-0)
- Observation.component on admission records, opioid and bowel regimen: N0500A and B (106719-8, 106720-6), N0520A and B (106713-1, 106712-3)

## Terminology

The logic names codes directly and uses no value set.

## Run it

`pnpm oq test` on this directory translates `cql/HospiceComprehensiveAssessmentAtAdmission.cql` and runs the 84 synthetic
cases in `tests/`. See [Running measures](../../../docs/running-measures.md).

The same logic is written a second time as SQL on FHIR: views in `views/` turn FHIR resources into
tables, and the query in `sql/` returns one row per patient. `pnpm oq test-sql` on this directory runs
it over the same cases in DuckDB and in PostgreSQL.

## Known Limitations

- No published FHIR profile for HOPE records was used. The shape described above is this package's own, and HOPE submissions must be converted to it first.
- LOINC panels were found for HOPE versions 1.0 and 1.01 only. CMS has since released 1.02 and 1.03. Code records of those versions with the 1.01 panels, or add their panels when LOINC publishes them. A record with any other code is ignored without a warning.
- The item codes were matched to HOPE items by their names on the public HL7 terminology server. LOINC 52455-3 (Admission date) and 52525-3 (Discharge date) are general codes chosen for A0220 and A0270. The membership of the LOINC HOPE panels was not checked.
- HOPE replaced the Hospice Item Set (HIS) on October 1, 2025. A stay that began earlier has an HIS admission record. Convert it to the same shape, or the stay will look like it has no admission record and be excluded.
- Hospices are matched by the performer reference. If one hospice is written in different ways on its two records, the stay is excluded as having no admission record.
- The engine used for the test cases finds a resource only if its meta.profile names the QI-Core profile, so every test resource carries one.
- The logic reads what the hospice recorded. It does not judge whether a pain tool, treatment or bowel regimen was right for the patient.

## Provenance

Original CQL and synthetic test cases. The measure definition comes from:

- [Hospice Quality Reporting Program Quality Measure Specifications User's Manual (Chapter 2, Table 5-1 and Appendix 1)](https://www.cms.gov/files/document/hqrp-qm-users-manual-v1-04-508c.pdf), Version 1.04, effective February 25, 2026, retrieved 2026-12-31
- [Hospice Outcomes and Patient Evaluation (HOPE) Admission and Discharge item sets](https://www.cms.gov/files/document/hope-v1-03-all-item-508c-pdf.pdf), Version 1.03, effective October 1, 2026, retrieved 2026-12-31. Used for the meaning of each answer number that the measure manual cites.
