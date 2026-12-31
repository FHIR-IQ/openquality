# Changes in Skin Integrity Post-Acute Care: Pressure Ulcer/Injury, in Long-Term Care Hospitals

> Draft written by AI agents from the public specification named below, and reviewed by AI agents.
> No clinician and no measure steward has reviewed it. Do not use it for reporting or for care.

## Intent

The share of long-term care hospital stays in which the patient leaves with a pressure ulcer or injury of stage 2 to 4, or one that cannot be staged, that was not there or was less severe at admission. A lower rate is better. The result is unadjusted.

CMS programs that list this measure: Long-Term Care Hospital Quality Reporting Program. CMS Measures Inventory Tool (CMIT) measure ID 00121. Steward: Centers for Medicare & Medicaid Services.
The steward did not write, review or endorse this package.

### Why it is measured

In the rule that adopted the measure, CMS described pressure ulcers as painful, costly and often avoidable with proper care, and as a condition that can lead to disability and death. This version also counts ulcers that cannot be staged and deep tissue injuries, which the measure before it left out.

### What this package computes

The unadjusted, patient-level part of the measure for one calendar year, stay by stay. Public reports use a risk-adjusted rate with four covariates from the admission record. The covariates, the expected rate and the national average are left out, so the result is not the published rate.

## How the specification was read

- New or worsened. For each of the six kinds of ulcer in M0300B to M0300G, the discharge record gives the number present and how many of these were present on admission. A stay counts when the first number is larger for at least one kind. Stage 1 injuries (M0300A) do not count.
- Admission record. Both numbers come from the discharge record. The admission record is needed for a stay to exist, but its own ulcer counts are not compared.
- Patients who died. The specification asks for a discharge record in the denominator and also lists death as an exclusion. A stay closed by an expired record already fails the first condition, so it is in the initial population only and is not counted again as an exclusion.
- Missing data. A stay is excluded only when all six kinds are missing. One kind is missing when either of its two numbers is a dash. If at least one kind has both numbers, the stay remains in the denominator, and the kinds with a dash add nothing to the numerator.
- Skipped items. When M0210 is 0 the form skips all of M0300, and when a first number is 0 it skips the second. An item left out for one of these reasons is not missing data. The form allows no dash in a skipped item. If a record has one there, the specification's rule on dashes is applied as written, and the kind is missing. An item that is absent for any other reason is treated like a dash, because reading it as no ulcer would favor the hospital.
- LCDS record. One Observation (QI-Core Screening Assessment) holds one LCDS record: an admission, planned discharge, unplanned discharge or expired record. Its code is the LOINC panel code for the LCDS version, and each LCDS item is a component with the item's LOINC code. A QuestionnaireResponse was not used because its items carry a linkId and no code in FHIR R4, so the logic would depend on one vendor's form.
- LCDS answers. A coded answer is the LOINC answer code (A0250 = 10 is LA18067-1), not the LCDS digit. A dash is a component with dataAbsentReason and no value. An item skipped by the form's instructions is left out. A date item is a valueDateTime with a date only.
- Panel codes. LOINC has one panel for the whole data set and one for each of the four item sets, and the logic accepts both. Versions 5.0, 5.1 and 5.3 are listed. LOINC has no panel for a version 5.2, and the CMS page goes from 5.1 to 5.3. The panel code only finds the record. What kind of record it is comes from A0250.
- Item codes. The LOINC codes for the items and answers were read from the definitions of the LCDS panels for the three versions, as published by the National Library of Medicine.
- What is counted. The specification counts stays, so a patient with two stays in the year counts twice. Each population is a list of the Observations that close a stay: the discharge record or the expired record.
- Stays. An admission record and a closing record form a stay when the facility and the admission date (A0220) are the same. When there are several closing records, the latest discharge date is used, then expired before unplanned before planned discharge. A record without a match is not used. A record whose admission or discharge date has no day, such as 2026-11, cannot be placed in time and is not used.
- Records that still tie. The specification takes the highest assessment ID, which the CMS system assigns. Observation.issued replaces it, compared to the second. When that is equal too, the record whose id sorts last is taken.
- Facility. The first performer of the Observation is the facility. Stays in two hospitals are separate and never overlap.
- Overlap. The specification speaks of an overlap of more than one day and explains it as a later admission date that is earlier than the prior discharge date. The explanation is followed, so an overlap of one day is enough. Every pair of stays is compared, not only neighbors, and all stays are compared before the target period is applied, because that is the order of the steps.
- Target period. It is the calendar year. A stay belongs to the year of its discharge date, or date of death, whenever it began.
- Record status. Only final, amended and corrected Observations are read. An inactivated LCDS record is entered-in-error, and a modified record replaces the one it corrects.

## Data needed

- Patient
- Observation, one per LCDS record: status, category (survey), code (LCDS panel, whole data set or item set), performer (facility), issued
- Observation.component on every record: A0250 reason for assessment (52454-6), A0220 admission date (52455-3)
- Observation.component on discharge and expired records: A0270 discharge date or date of death (52525-3)
- Observation.component on discharge records: M0210 any unhealed pressure ulcer or injury (58214-8)
- Observation.component on discharge records, as valueInteger, number present: M0300B1 (55124-2), M0300C1 (55125-9), M0300D1 (55126-7), M0300E1 (54893-3), M0300F1 (54946-9), M0300G1 (54950-1)
- Observation.component on discharge records, as valueInteger, number of these present on admission: M0300B2 (54886-7), M0300C2 (54887-5), M0300D2 (54890-9), M0300E2 (54894-1), M0300F2 (54947-7), M0300G2 (54951-9)

## Terminology

The logic names codes directly and uses no value set.

## Run it

`pnpm oq test` on this directory translates `cql/LTCHChangesInSkinIntegrity.cql` and runs the 63 synthetic
cases in `tests/`. See [Running measures](../../../docs/running-measures.md).

The same logic is written a second time as SQL on FHIR: views in `views/` turn FHIR resources into
tables, and the query in `sql/` returns one row per patient. `pnpm oq test-sql` on this directory runs
it over the same cases in DuckDB and in PostgreSQL.

## Known Limitations

- The published rate is risk-adjusted. Do not compare the result of this package with Care Compare.
- The numbers of ulcers are read from valueInteger only. A count sent as a Quantity is treated as missing.
- The measure reads what the hospital recorded at discharge. It does not look for pressure ulcers in other data.
- No published FHIR profile for LCDS records was used, and the shape of the data described above is this package's own. LCDS submissions have to be converted to it first.
- The engine used for the test cases finds a resource only if its meta.profile names the QI-Core profile, so every test resource carries one. Data without it returns no records on an engine configured that way.
- A record coded with a panel that is not listed in the logic, such as that of a later LCDS version, is ignored without a warning, and its stay is lost. Check the codes first.
- Stays of other years are needed too: a stay outside the period can overlap one inside it and remove it.

## Provenance

Original CQL and synthetic test cases. The measure definition comes from:

- [LTCH QRP Measure Calculations and Reporting User's Manual](https://www.cms.gov/files/zip/ltch-qm-calculationsandreporting-usersmanual-v8-0-zip.zip-0), V8.0, effective October 1, 2026, retrieved 2026-12-31. Sections 1.2 and 4.1 define the stay and how stays are selected. Section 6.1 and Table 7-1 define the measure
- [LTCH QRP Measure Calculations and Reporting User's Manual](https://www.cms.gov/files/document/ltch-qm-calculations-reporting-users-manual-v7-0.pdf), V7.0, effective October 1, 2025 to September 30, 2026, retrieved 2026-12-31. Read to check that the rules for this measure are the same for the first nine months of 2026
- [LTCH CARE Data Set (LCDS) Version 5.3 item sets](https://www.cms.gov/files/zip/ltch-care-data-set-version-5-3-effective-10-01-26.zip-0), Version 5.3, effective October 1, 2026, retrieved 2026-12-31. Items, answers and skip instructions
- [LCDS Manual, Chapter 3, Section M](https://www.cms.gov/files/zip/lcds-manual-version-5-3-effective-10-2026.zip), Version 5.3, effective October 1, 2026, retrieved 2026-12-31. Coding instructions for M0210 and M0300

Evidence cited by the specification:

- [Medicare Program; Hospital Inpatient Prospective Payment Systems and Long-Term Care Hospital Prospective Payment System, Fiscal Year 2018 final rule. 82 FR 37990, at 38433 to 38439. August 14, 2017.](https://www.govinfo.gov/content/pkg/FR-2017-08-14/html/2017-16434.htm)
