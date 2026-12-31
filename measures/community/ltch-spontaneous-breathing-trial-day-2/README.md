# Compliance with Spontaneous Breathing Trial (SBT) by Day 2 of the LTCH Stay

> Draft written by AI agents from the public specification named below, and reviewed by AI agents.
> No clinician and no measure steward has reviewed it. Do not use it for reporting or for care.

## Intent

Two rates for long-term care hospital stays of patients who arrive on invasive mechanical ventilation and are expected to wean. The first is the share assessed by day 2 for readiness for a spontaneous breathing trial. The second is the share of the ready patients who had the trial by day 2. Higher rates are better.

CMS programs that list this measure: Long-Term Care Hospital Quality Reporting Program. CMS Measures Inventory Tool (CMIT) measure ID 00143. Steward: Centers for Medicare & Medicaid Services.
The steward did not write, review or endorse this package.

### Why it is measured

The risks of a ventilator, such as pneumonia and lung injury, grow with the time spent on it, and many patients are sent to a long-term care hospital to be weaned. When CMS adopted the measure, it reasoned that checking readiness at the start of the stay leads to earlier weaning. In 2012 about 16 percent of long-term care hospital discharges had received prolonged ventilation.

### What this package computes

Both rates of the measure for one patient and one calendar year, stay by stay. The specification applies no risk adjustment. Rounding and the national average are left out.

## How the specification was read

- Exclusions. The specification lists as excluded the stays of patients who were not on a ventilator at admission, who were not expected to wean, or whose O0150A or O0150A2 is a dash. The denominator asks for O0150A = 1 and O0150A2 = 1, so all of these already fail it. The package has no separate exclusion population, because it would always be empty. These stays are in the initial population only.
- First rate. A stay counts when O0150B is 1 and either O0150C or O0150D is 1. Table 7-5 in version 7.0 of the manual could also be read as O0150D alone being enough. Section 6.5 in both versions, and Table 7-5 in version 8.0, require O0150B.
- Second rate. Its denominator is the stays in the first numerator with O0150C = 1. A stay with a documented reason for not being ready is in the first numerator and not in the second denominator.
- Other dashes. The specification excludes only for a dash in O0150A or O0150A2. A dash in O0150B to O0150E does not remove the stay. It counts as not done.
- Day 2. The logic reads the answers of the hospital. It does not compare the time of a breathing trial with the admission date, because the items already ask about day 2.
- Patients who died. The stay counts whether it ended with a discharge or a death, because both kinds of record make a stay and this measure sets no other condition.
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
- Observation.component on admission records: O0150A (87539-3), O0150A2 (93202-0), O0150B (87538-5), O0150C (87540-1), O0150D (87541-9), O0150E (87542-7)

## Terminology

The logic names codes directly and uses no value set.

## Run it

`pnpm oq test` on this directory translates `cql/LTCHSpontaneousBreathingTrialDay2.cql` and runs the 54 synthetic
cases in `tests/`. See [Running measures](../../../docs/running-measures.md).

The same logic is written a second time as SQL on FHIR: views in `views/` turn FHIR resources into
tables, and the query in `sql/` returns one row per patient. `pnpm oq test-sql` on this directory runs
it over the same cases in DuckDB and in PostgreSQL.

## Known Limitations

- The measure reads what the hospital recorded on the admission record. It does not look for a trial or a ventilator in other data.
- Admissions before October 1, 2022 used other answers for O0150A. The logic does not read them, so such a stay falls outside the denominator.
- No published FHIR profile for LCDS records was used, and the shape of the data described above is this package's own. LCDS submissions have to be converted to it first.
- The engine used for the test cases finds a resource only if its meta.profile names the QI-Core profile, so every test resource carries one. Data without it returns no records on an engine configured that way.
- A record coded with a panel that is not listed in the logic, such as that of a later LCDS version, is ignored without a warning, and its stay is lost. Check the codes first.
- Stays of other years are needed too: a stay outside the period can overlap one inside it and remove it.

## Provenance

Original CQL and synthetic test cases. The measure definition comes from:

- [LTCH QRP Measure Calculations and Reporting User's Manual](https://www.cms.gov/files/zip/ltch-qm-calculationsandreporting-usersmanual-v8-0-zip.zip-0), V8.0, effective October 1, 2026, retrieved 2026-12-31. Sections 1.2 and 4.1 define the stay and how stays are selected. Section 6.5 and Table 7-5 define the measure
- [LTCH QRP Measure Calculations and Reporting User's Manual](https://www.cms.gov/files/document/ltch-qm-calculations-reporting-users-manual-v7-0.pdf), V7.0, effective October 1, 2025 to September 30, 2026, retrieved 2026-12-31. Read to check that the rules for this measure are the same for the first nine months of 2026
- [LTCH CARE Data Set (LCDS) Version 5.3 item sets](https://www.cms.gov/files/zip/ltch-care-data-set-version-5-3-effective-10-01-26.zip-0), Version 5.3, effective October 1, 2026, retrieved 2026-12-31. Items, answers and skip instructions
- [LCDS Manual, Chapter 3, Section O](https://www.cms.gov/files/zip/lcds-manual-version-5-3-effective-10-2026.zip), Version 5.3, effective October 1, 2026, retrieved 2026-12-31. Coding instructions for O0150

Evidence cited by the specification:

- [Medicare Program; Hospital Inpatient Prospective Payment Systems and Long-Term Care Hospital Prospective Payment System, Fiscal Year 2018 final rule. 82 FR 37990, at 38439 to 38443. August 14, 2017.](https://www.govinfo.gov/content/pkg/FR-2017-08-14/html/2017-16434.htm)
