# Application of Percent of Residents Experiencing One or More Falls with Major Injury (Long Stay), in Long-Term Care Hospitals

> Draft written by AI agents from the public specification named below, and reviewed by AI agents.
> No clinician and no measure steward has reviewed it. Do not use it for reporting or for care.

## Intent

The share of long-term care hospital stays in which the patient had one or more falls with a major injury between admission and discharge or death. A lower rate is better.

CMS programs that list this measure: Long-Term Care Hospital Quality Reporting Program. CMS Measures Inventory Tool (CMIT) measure ID 00520. Steward: Centers for Medicare & Medicaid Services.
The steward did not write, review or endorse this package.

### Why it is measured

The LCDS Manual names falls as a leading cause of illness and death, and notes that the fear of falling limits activity. The same measure is used in nursing homes. CMS first adopted it for long-term care hospitals in the fiscal year 2014 rule, as an important safety concern there. In the fiscal year 2016 rule it adopted the measure again, unchanged, as one shared by the settings after acute care.

### What this package computes

The whole measure for one patient and one calendar year, stay by stay. The specification applies no risk adjustment. Rounding and the national average are left out.

## How the specification was read

- Major falls. A stay counts when J1900C is 1 (one) or 2 (two or more). It counts once, whatever the number of falls.
- No falls. When J1800 is 0 the form skips J1900, so J1900C is absent. That is not a dash. The stay remains in the denominator and is not excluded.
- Missing count. The specification excludes a stay when J1900C is a dash. An absent J1900C is treated the same way unless J1800 is 0, because reading it as no fall would favor the hospital. With J1800 = 0 the form allows no dash in J1900C. If a record has one there, the specification's rule is applied as written, and the stay is excluded.
- Patients who died. An expired record carries the same items, so a stay that ends with a death counts like any other.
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
- Observation.component on discharge and expired records: J1800 any falls since admission (83280-8), J1900C falls with major injury (54857-8)

## Terminology

The logic names codes directly and uses no value set.

## Run it

`pnpm oq test` on this directory translates `cql/LTCHFallsWithMajorInjury.cql` and runs the 52 synthetic
cases in `tests/`. See [Running measures](../../../docs/running-measures.md).

The same logic is written a second time as SQL on FHIR: views in `views/` turn FHIR resources into
tables, and the query in `sql/` returns one row per patient. `pnpm oq test-sql` on this directory runs
it over the same cases in DuckDB and in PostgreSQL.

## Known Limitations

- CMS has announced a new version of this measure that adds claims and encounter data to the LCDS, starting with the December 2027 update of Care Compare. This package is the LCDS-only version in the current manual.
- CMS changed its guidance on what is a fall and a major injury from January 1, 2026. The logic reads the hospital's answer and cannot tell which guidance was used.
- The measure reads what the hospital recorded at the end of the stay. It does not look for injuries in other data.
- No published FHIR profile for LCDS records was used, and the shape of the data described above is this package's own. LCDS submissions have to be converted to it first.
- The engine used for the test cases finds a resource only if its meta.profile names the QI-Core profile, so every test resource carries one. Data without it returns no records on an engine configured that way.
- A record coded with a panel that is not listed in the logic, such as that of a later LCDS version, is ignored without a warning, and its stay is lost. Check the codes first.
- Stays of other years are needed too: a stay outside the period can overlap one inside it and remove it.

## Provenance

Original CQL and synthetic test cases. The measure definition comes from:

- [LTCH QRP Measure Calculations and Reporting User's Manual](https://www.cms.gov/files/zip/ltch-qm-calculationsandreporting-usersmanual-v8-0-zip.zip-0), V8.0, effective October 1, 2026, retrieved 2026-12-31. Sections 1.2 and 4.1 define the stay and how stays are selected. Section 6.2 and Table 7-2 define the measure
- [LTCH QRP Measure Calculations and Reporting User's Manual](https://www.cms.gov/files/document/ltch-qm-calculations-reporting-users-manual-v7-0.pdf), V7.0, effective October 1, 2025 to September 30, 2026, retrieved 2026-12-31. Read to check that the rules for this measure are the same for the first nine months of 2026
- [LTCH CARE Data Set (LCDS) Version 5.3 item sets](https://www.cms.gov/files/zip/ltch-care-data-set-version-5-3-effective-10-01-26.zip-0), Version 5.3, effective October 1, 2026, retrieved 2026-12-31. Items, answers and skip instructions
- [LCDS Manual, Chapter 3, Section J](https://www.cms.gov/files/zip/lcds-manual-version-5-3-effective-10-2026.zip), Version 5.3, section dated January 1, 2026, retrieved 2026-12-31. Coding instructions for J1800 and J1900

Evidence cited by the specification:

- [Medicare Program; Hospital Inpatient Prospective Payment Systems and Long-Term Care Hospital Prospective Payment System, Fiscal Year 2014 final rule. 78 FR 50496, at 50874 to 50877. August 19, 2013.](https://www.govinfo.gov/content/pkg/FR-2013-08-19/html/2013-18956.htm)
- [Medicare Program; Hospital Inpatient Prospective Payment Systems and Long-Term Care Hospital Prospective Payment System, Fiscal Year 2016 final rule. 80 FR 49325, at 49736 to 49739. August 17, 2015.](https://www.govinfo.gov/content/pkg/FR-2015-08-17/html/2015-19049.htm)
