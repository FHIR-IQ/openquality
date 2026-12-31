# Functional Outcome Measure: Change in Mobility Among Long-Term Care Hospital Patients Requiring Ventilator Support

> Draft written by AI agents from the public specification named below, and reviewed by AI agents.
> No clinician and no measure steward has reviewed it. Do not use it for reporting or for care.

## Intent

The average change in mobility score between admission and discharge for long-term care hospital patients who were on invasive mechanical ventilation at admission. A larger gain is better. The change is unadjusted. A second result gives the change that the published regression expects for the same stays.

CMS programs that list this measure: Long-Term Care Hospital Quality Reporting Program. CMS Measures Inventory Tool (CMIT) measure ID 00275. Steward: Centers for Medicare & Medicaid Services.
The steward did not write, review or endorse this package.

### Why it is measured

The Pathway for SGR Reform Act of 2013 told CMS to adopt a measure of change in mobility for long-term care hospital inpatients who need ventilator support. Commenters on the rule that adopted it called functional improvement an outcome that matters to patients.

### What this package computes

The patient-level part of the measure for one calendar year, stay by stay. Group 1 is the unadjusted change in mobility. Group 2 is the change expected from the published regression. Groups 3 and 4 are counts added by this package, of stays that reached the expected change and of stays with any gain. CMS reports a risk-adjusted score for a hospital: its observed mean less its expected mean plus the national average (5.3374 for discharges until September 30, 2026 and 5.1552 after that). That last step is left out, so no result here is the score CMS publishes.

## How the specification was read

- LCDS records. One Observation (QI-Core Screening Assessment) holds one LCDS record: an admission, planned discharge, unplanned discharge or expired record. Codes, answers and dashes are represented as in the ltch-ventilator-liberation package. The admission and the discharge record are separate, so an item needs no second coding to tell the two times apart.
- Stays. The rules are those of the ltch-ventilator-liberation package: an admission record and a closing record with the same facility and admission date form a stay, the latest closing record is used, and stays that overlap in one facility are left out. When records tie, Observation.issued replaces the assessment ID, and after that the record whose id sorts last is used. A stay that starts on the day another ends is kept. Each population is a list of the Observations that close a stay.
- Ventilator support. The manual says that stays not on invasive ventilation at admission (O0150A = 1) are excluded. Here they are in the initial population and not in the measure population. A dash is not read as ventilation.
- Exclusions. Unplanned discharge or death (A0250 11 or 12), leaving against medical advice, discharge to another hospital or to hospice (A2105 04, 05, 07, 11, 09 or 10), a stay of less than three days, an age below 18 at admission, coma, complete tetraplegia, locked-in state, severe brain damage, four progressive neurological conditions, and level 06 on all seven mobility items at admission.
- Score. It is the sum of seven values from GG0170, each from 1 to 6, so it goes from 7 to 42: A, C, D, E, F, I and J. When walking 10 feet was not attempted at admission and at discharge and wheeling 50 feet has a level at either time, wheeling 50 feet counts twice in place of the two walking items.
- Wheelchair covariate. The rule for the score reads only wheeling 50 feet. The covariate of the imputation models is defined with wheeling 150 feet as well. Both are followed as written, so a patient can have the covariate and still be scored on the walking items.
- Estimated items. An item without a level (codes 07, 09, 10 and 88, a dash, a skipped item or a missing one) is not set to 1. The manual estimates it from an ordered probit model with up to 97 published covariates for each item, and the logic computes that model. The estimate is the mean of the levels 1 to 6, each weighted by its probability.
- Normal distribution. CQL has no function for it, so the logic uses the polynomial approximation 26.2.17 of Abramowitz and Stegun, whose error is below 0.000000075.
- Skipped items. In the estimation models a skipped item and an item that was not attempted have different coefficients. An item is read as skipped when it is absent and the form skips it because of an earlier answer. An item that is absent for no such reason is read as not attempted, as the published definition does for a missing one.
- Expected score. The regression is fully published, so it is computed here. It uses the admission score, the age and the covariates of Table RA-5 from the admission record. The manual sets no maximum for it, unlike for the IRF scores. Discharges until September 30, 2026 use Update ID 9 (imputation Update ID 3) and later ones Update ID 10 (imputation Update ID 4).
- Coefficients. They were copied by a script from the tables CMS publishes with the manual, rounded to eight decimals, which moves a score by less than 0.0001, and then compared with those tables. A cell with NA in the imputation tables is read as 0.
- Dialysis covariate. Table RA-5 names item I5101 for stage 5 kidney disease. That item is complete tetraplegia, which is an exclusion, and the imputation file names I1501. The logic reads I1501.
- Interaction covariates. The table calls them the primary condition with the admission function score. This model has only the admission mobility score, so that is used.
- Counts. Groups 3 and 4 are not part of the measure. They count the stays whose change is at least the expected change, and the stays with a gain, both from the values of the two observations. They let the test cases check those values, which the runner does not compare.
- Discharge score. Two lists in the manual name admission items or a misspelled item for the discharge score. The heading and the steps leave no doubt that the discharge items are meant, and those are used.

## Data needed

- Patient: birthDate
- Observation, one per LCDS record: status, category (survey), code (LCDS panel), performer (facility), issued
- Observation.component on every record: A0250 reason for assessment (52454-6), A0220 admission date (52455-3), GG0130 A to C and GG0170 A to G and I to S
- Observation.component on closing records: A0270 discharge date or date of death (52525-3), A1990 left against medical advice (85411-7), A2105 discharge location (55128-3)
- Observation.component on admission records: O0150A (87539-3), B0100 (54597-0), I0050 (96095-5), comorbidities (83243-6), O0110 (83252-7), GG0100B, GG0110, BB0700, BB0800, H0350, H0400, K0200A, K0200B, K0520 and M0300

## Terminology

The logic names codes directly and uses no value set.

## Run it

`pnpm oq test` on this directory translates `cql/LTCHChangeInMobilityVentilator.cql` and runs the 115 synthetic
cases in `tests/`. See [Running measures](../../../docs/running-measures.md).

## Known Limitations

- The test runner checks counts and does not compare the values of the two observations. Groups 3 and 4 show on which side of the expected change, or of no change, a value falls. The values themselves were compared outside this repository with a separate calculator that reads the published tables, on random patients and on the test cases. The case descriptions give the values.
- The target period of CMS is 24 months. The package uses one calendar year.
- The coefficients cover discharges from October 1, 2025 to the end of the models published with Version 8.0. Earlier stays are left out of the initial population. Later models have to be added.
- The published score of a hospital cannot be compared with any result here. See what this package computes.
- A stay without a birth date is not excluded for age and gets no age covariate.
- Height and weight are read only in inches and pounds ([in_i] and [lb_av]), the units of the form.
- No published FHIR profile for LCDS records was used, and the shape of the data described above is this package's own. LCDS submissions have to be converted to it first.
- The engine used for the test cases finds a resource only if its meta.profile names the QI-Core profile, so every test resource carries one. Data without it returns no records on an engine configured that way.
- A record coded with a panel that is not listed in the logic, such as that of a later LCDS version, is ignored without a warning, and its stay is lost.
- Stays of other years are needed too: a stay outside the period can overlap one inside it and remove it.

## Provenance

Original CQL and synthetic test cases. The measure definition comes from:

- [LTCH QRP Measure Calculations and Reporting User's Manual](https://www.cms.gov/files/zip/ltch-qm-calculationsandreporting-usersmanual-v8-0-zip.zip-0), Version 8.0, effective October 1, 2026, retrieved 2026-12-31. Sections 1.2 and 4.1 define the stay and how stays are selected. Section 6.3 and Table 7-3 define the measure. The same download holds the risk adjustment file (Tables RA-2, RA-5 and RA-6) and the imputation file (Tables IA-1 and IA-6 to IA-9)
- [LTCH QRP Measure Calculations and Reporting User's Manual](https://www.cms.gov/files/document/ltch-qm-calculations-reporting-users-manual-v7-0.pdf), Version 7.0, effective October 1, 2025, retrieved 2026-12-31. Read for discharges before October 1, 2026
- [LTCH CARE Data Set (LCDS) Version 5.3 item sets](https://www.cms.gov/files/zip/ltch-care-data-set-version-5-3-effective-10-01-26.zip-0), Version 5.3, effective October 1, 2026, retrieved 2026-12-31. Items, answers and skip instructions
- [LOINC panel definition, LCDS version 5.3 admission](https://clinicaltables.nlm.nih.gov/loinc_form_definitions?loinc_num=113119-2), As published by the National Library of Medicine, retrieved 2026-12-31. LOINC codes of the items and answers
- [LOINC panel definition, LCDS version 5.3 planned discharge](https://clinicaltables.nlm.nih.gov/loinc_form_definitions?loinc_num=113166-3), As published by the National Library of Medicine, retrieved 2026-12-31. LOINC codes of the items and answers
- [LOINC panel definition, LCDS version 5.1 admission](https://clinicaltables.nlm.nih.gov/loinc_form_definitions?loinc_num=103949-4), As published by the National Library of Medicine, retrieved 2026-12-31. LOINC codes of the items and answers

Evidence cited by the specification:

- [Medicare Program; Hospital Inpatient Prospective Payment Systems and Long-Term Care Hospital Prospective Payment System, Fiscal Year 2015 final rule. 79 FR 49854, at 50298 to 50301. August 22, 2014.](https://www.govinfo.gov/content/pkg/FR-2014-08-22/html/2014-18545.htm)
