# Ventilator Liberation Rate

> Draft written by AI agents from the public specification named below, and reviewed by AI agents.
> No clinician and no measure steward has reviewed it. Do not use it for reporting or for care.

## Intent

The share of long-term care hospital stays in which a patient who arrived on invasive mechanical ventilation, and was expected to wean, left the hospital alive and free of the ventilator. A higher rate is better. The result is unadjusted.

CMS programs that list this measure: Long-Term Care Hospital Quality Reporting Program. CMS Measures Inventory Tool (CMIT) measure ID 00759. Steward: Centers for Medicare & Medicaid Services.
The steward did not write, review or endorse this package.

### Why it is measured

When CMS adopted the measure, it cited studies that link weaning in long-term care hospitals to lower mortality after discharge. The studies it cited reported rates from 13 to 60 percent, and trials show that weaning protocols can raise them. It took this as a sign that the care given makes a difference.

### What this package computes

The unadjusted, patient-level part of the measure for one calendar year, stay by stay. Public reports use a risk-adjusted rate with ten covariates from the admission record. The covariates, the expected rate and the national average are left out, so the result is not the published rate.

## How the specification was read

- Exclusions. The specification lists as excluded the stays of patients who were not on a ventilator at admission, who were not expected to wean, or whose O0150A or O0150A2 is a dash. The denominator asks for O0150A = 1 and O0150A2 = 1, so all of these already fail it. The package has no separate exclusion population, because it would always be empty. These stays are in the initial population only.
- Liberated. Only answer 1 of O0200A counts, on a planned or unplanned discharge record. The item itself asks for two calendar days without invasive ventilation before discharge, so the logic does not count days.
- Patients who died. The specification does not exclude them. A stay that ends with an expired record is in the denominator when the patient was expected to wean, and it can never be in the numerator.
- Dash or answer 9 in O0200A. The specification names no exclusion for either. The stay remains in the denominator and does not count as liberated.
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
- Observation.component on admission records: O0150A (87539-3), O0150A2 (93202-0)
- Observation.component on discharge records: O0200A liberation status at discharge (86851-3)

## Terminology

The logic names codes directly and uses no value set.

## Run it

`pnpm oq test` on this directory translates `cql/LTCHVentilatorLiberation.cql` and runs the 50 synthetic
cases in `tests/`. See [Running measures](../../../docs/running-measures.md).

The same logic is written a second time as SQL on FHIR: views in `views/` turn FHIR resources into
tables, and the query in `sql/` returns one row per patient. `pnpm oq test-sql` on this directory runs
it over the same cases in DuckDB and in PostgreSQL.

## Known Limitations

- The published rate is risk-adjusted. Do not compare the result of this package with Care Compare.
- The measure reads what the hospital recorded at admission and discharge. It does not look for a ventilator in other data.
- Admissions before October 1, 2022 used other answers for O0150A. The logic does not read them, so such a stay falls outside the denominator.
- No published FHIR profile for LCDS records was used, and the shape of the data described above is this package's own. LCDS submissions have to be converted to it first.
- The engine used for the test cases finds a resource only if its meta.profile names the QI-Core profile, so every test resource carries one. Data without it returns no records on an engine configured that way.
- A record coded with a panel that is not listed in the logic, such as that of a later LCDS version, is ignored without a warning, and its stay is lost. Check the codes first.
- Stays of other years are needed too: a stay outside the period can overlap one inside it and remove it.

## Provenance

Original CQL and synthetic test cases. The measure definition comes from:

- [LTCH QRP Measure Calculations and Reporting User's Manual](https://www.cms.gov/files/zip/ltch-qm-calculationsandreporting-usersmanual-v8-0-zip.zip-0), V8.0, effective October 1, 2026, retrieved 2026-12-31. Sections 1.2 and 4.1 define the stay and how stays are selected. Section 6.6 and Table 7-6 define the measure
- [LTCH QRP Measure Calculations and Reporting User's Manual](https://www.cms.gov/files/document/ltch-qm-calculations-reporting-users-manual-v7-0.pdf), V7.0, effective October 1, 2025 to September 30, 2026, retrieved 2026-12-31. Read to check that the rules for this measure are the same for the first nine months of 2026
- [LTCH CARE Data Set (LCDS) Version 5.3 item sets](https://www.cms.gov/files/zip/ltch-care-data-set-version-5-3-effective-10-01-26.zip-0), Version 5.3, effective October 1, 2026, retrieved 2026-12-31. Items, answers and skip instructions
- [LCDS Manual, Chapter 3, Section O](https://www.cms.gov/files/zip/lcds-manual-version-5-3-effective-10-2026.zip), Version 5.3, effective October 1, 2026, retrieved 2026-12-31. Coding instructions for O0150 and O0200

Evidence cited by the specification:

- [Medicare Program; Hospital Inpatient Prospective Payment Systems and Long-Term Care Hospital Prospective Payment System, Fiscal Year 2018 final rule. 82 FR 37990, at 38443 to 38446. August 14, 2017.](https://www.govinfo.gov/content/pkg/FR-2017-08-14/html/2017-16434.htm)
