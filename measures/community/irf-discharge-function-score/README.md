# Discharge Function Score (IRF)

> Draft written by AI agents from the public specification named below, and reviewed by AI agents.
> No clinician and no measure steward has reviewed it. Do not use it for reporting or for care.

## Intent

The share of Medicare stays in an inpatient rehabilitation facility in which the patient's function score at discharge, from self-care and mobility items together, is at least the score expected for a patient with the same characteristics at admission. A higher share is better.

CMS programs that list this measure: Inpatient Rehabilitation Facility Quality Reporting Program. CMS Measures Inventory Tool (CMIT) measure ID 01698. Steward: Centers for Medicare & Medicaid Services.
The steward did not write, review or endorse this package.

### Why it is measured

Patients come to inpatient rehabilitation to regain independence in caring for themselves and moving about. The measure puts both in one score and compares it with an expected score, which shows whether a patient got as far as similar patients do. CMS uses a measure of the same name in other post-acute programs.

### What this package computes

The whole measure for one patient: selection of stays, exclusions, the observed score at discharge, the expected score from the published regression, and the comparison of the two. The facility's percentage and the national average are left out, so the result is an unadjusted count of stays that met their expected score and not the rate CMS publishes.

## How the specification was read

- IRF-PAI record. One Observation (QI-Core Screening Assessment) holds one IRF-PAI record, which covers a whole stay. Its code is the LOINC panel code for the IRF-PAI version (4.2 or 4.4), and each item is a component with the item's LOINC code. A QuestionnaireResponse was not used because its items carry no code in FHIR R4.
- Admission and discharge items. LOINC has one code for an item such as Eating, whether it is assessed at admission or at discharge. Every component of a quality indicator item therefore carries a second coding, the LOINC code of its section: 93171-7 for admission and 93172-5 for discharge. Item 21A carries 85405-9 in the same way, which keeps the impairment group at discharge apart.
- Answers. A coded answer is the LOINC answer code, not the IRF-PAI digit. An item that allows several answers is one component per answer. A dash is a component with dataAbsentReason and no value. The impairment group is a string, because no public code system for it was found. Diagnoses are ICD-10-CM codes, read with or without the point.
- Stays. The rules are those of the irf-drug-regimen-review package: Medicare or Medicare Advantage among the payers (A1400 A or B), one record for each facility and admission date (the latest discharge, then the latest Observation.issued, which replaces the correction number and the assessment ID, then the record whose id sorts last), and no stays that overlap in one facility. The payer and the period are checked first, because the manual makes the payer part of what a stay is and selects the stays of the period before it compares them. A stay that starts on the day another ends is kept.
- Exclusions. Discharge to a short-term general hospital, a long-term care hospital, a psychiatric facility or a critical access hospital (item 44D), death, leaving against medical advice, a stay of less than three days, an age below 18 at admission, discharge to hospice, and coma, vegetative state, complete tetraplegia, locked-in state or severe brain damage. The last group comes from item 21A or from the codes of Table B-1 in item 22 or item 24. The specification takes these stays out of the denominator, so the logic counts them as denominator exclusions.
- Observed score. It is the sum of ten discharge values, each from 1 to 6: GG0130 A, B and C and GG0170 A, C, D, E, F, I and J. It goes from 10 to 60. The admission score is built in the same way.
- Wheelchair. When walking 10 feet was not attempted at admission and at discharge (07, 09, 10 or 88 both times) and wheeling 50 or 150 feet has a level at either time, the wheeling items take the place of the walking items. Wheeling 50 feet counts twice, in place of walking 10 and 50 feet, so there are still ten values. When only wheeling 150 feet has a level, wheeling 50 feet is estimated. The four codes are read as written: a dash or a missing answer for walking 10 feet does not start this rule.
- Estimated items. An item without a level (codes 07, 09, 10 and 88, a dash, a skipped item or a missing one) is not set to 1. The manual estimates it from an ordered probit model with up to 148 published covariates for each item, and the logic computes that model. The estimate is the mean of the levels 1 to 6, each weighted by its probability.
- Normal distribution. CQL has no function for it, so the logic uses the polynomial approximation 26.2.17 of Abramowitz and Stegun, whose error is below 0.000000075.
- Skipped items. In the estimation models a skipped item and an item that was not attempted have different coefficients. An item is read as skipped when it is absent and the form skips it because of an earlier answer. An item that is absent for no such reason is read as not attempted, as the published definition does for a missing one.
- Imputation models. Discharges until September 30, 2026 use Update ID 3 and later ones Update ID 4. In the discharge table for Update ID 4 one cell is blank, the coefficient for a level on walking 150 feet in the model for oral hygiene. It is read as 0.
- Rounding. For its own reports CMS's system rounds the observed score to two decimals. The steps of the measure do not ask for that before the comparison, so the logic compares the scores at eight decimals.
- Expected score. The regression is fully published, so it is computed here: an intercept, the admission score and its square, and one coefficient for each covariate in Table RA-5. Discharges until September 30, 2026 use Update ID 3 and discharges from October 1, 2026 use Update ID 4. An expected score above 60 is set to 60, as the manual says. A tie counts as met.
- Coefficients. They were copied by a script from the tables CMS publishes with the manual, rounded to eight decimals, which moves a score by less than 0.0001, and then compared with those tables. The expected score is rounded to eight decimals too, so that the order in which an engine adds cannot decide a tie.
- Comorbid conditions. Only item 24 is read, and the code lists are the published crosswalk from ICD-10-CM to condition categories, copied and compared in the same way. Several definitions in Table RA-5 set a condition to 0 when the impairment group or item 22 already stands for it. These rules are followed. Where such a rule names N18.3, its later subdivisions N18.30, N18.31 and N18.32 are read as well.
- Table B-1. Code R40.2A is in the table of Version 8.0 and not in that of Version 7.0. It excludes a stay only when the discharge is on or after October 1, 2026.
- Missing covariates. An item that is absent or dashed sets no covariate. A missing impairment group, or one that Table RA-5 does not assign to a group, therefore falls in the reference group, hip and knee replacement.
- Cognition. The BIMS score (C0500) gives moderate impairment from 8 to 12 and severe impairment from 0 to 7. A score of 99 gives neither by itself. When the interview gave no result, which includes 99, the form asks for the staff assessment (C0900), and it is used: two or more things recalled give moderate impairment, and one or none gives severe impairment.

## Data needed

- Patient: birthDate
- Observation, one per IRF-PAI record: status, category (survey), code (IRF-PAI panel), performer (facility), issued
- Observation.component for the stay: item 12 admission date (52455-3), item 40 discharge date (52525-3), A1400 payer (52556-8), item 41 left against medical advice (85411-7), item 44C discharged alive (85415-8), item 44D destination (55128-3)
- Observation.component for diagnoses: item 21A impairment group (85845-6 with 85405-9), item 22 etiologic diagnosis (52797-8), item 24 comorbid conditions (75618-9)
- Observation.component for the scores and the estimates: GG0130 A, B, C, E, F, G and H and GG0170 A to G, I to S, once with 93171-7 (admission) and once with 93172-5 (discharge)
- Observation.component for admission covariates: GG0100, GG0110, BB0700, BB0800, C0500, C0900, H0350, H0400, J1750, J2000, K0520, M0300 and, where the model uses them, items 25A and 26A

## Terminology

The logic names codes directly and uses no value set.

## Run it

`pnpm oq test` on this directory translates `cql/IRFDischargeFunctionScore.cql` and runs the 123 synthetic
cases in `tests/`. See [Running measures](../../../docs/running-measures.md).

## Known Limitations

- The result is one yes or no for each stay. The percentage of a facility, its rounding and the national average are not computed, and a count from this package is not a rate that CMS publishes.
- The crosswalk from ICD-10-CM to condition categories was found only in its October 1, 2026 edition. It is used for the whole year, so a code that was added or moved on that date can be read differently for earlier discharges.
- The coefficients cover discharges from October 1, 2025 to the end of the models published with Version 8.0. Earlier stays are left out of the initial population. Later models have to be added.
- A stay without a birth date is not excluded for age and gets no age covariate.
- Height and weight are read only in inches and pounds ([in_i] and [lb_av]), the units of the form.
- No published FHIR profile for IRF-PAI records was used, and the shape of the data described above is this package's own. IRF-PAI submissions have to be converted to it first, including the second coding for the section.
- The engine used for the test cases finds a resource only if its meta.profile names the QI-Core profile, so every test resource carries one. Data without it returns no stays on an engine configured that way.
- A record coded with a panel that is not listed in the logic, such as that of a later IRF-PAI version, is ignored without a warning.
- The logic for stays, exclusions and covariates is repeated in the three IRF function packages, because each package holds one library. A correction has to be made in all three.

## Provenance

Original CQL and synthetic test cases. The measure definition comes from:

- [IRF QRP Measure Calculations and Reporting User's Manual](https://www.cms.gov/files/zip/irf-qm-calculationsandreporting-usersmanual-v8-0-zip.zip-0), Version 8.0, effective October 1, 2026, retrieved 2026-12-31. Table 7-8 and section 6.8 define the measure. The same download holds the risk adjustment file (Tables RA-5 and RA-8), the imputation file (Tables IA-1 and IA-8 to IA-9), the diagnosis crosswalk and Table B-1
- [IRF QRP Measure Calculations and Reporting User's Manual](https://www.cms.gov/files/document/irf-qm-calculations-reporting-users-manual-v7-0.pdf), Version 7.0, effective October 1, 2025, retrieved 2026-12-31. Read for discharges before October 1, 2026. The steps are the same. Table B-1 differs by one code
- [IRF-PAI Version 4.4](https://www.cms.gov/files/document/irf-pai-version-4-4-effective-10-01-26.pdf), Version 4.4, effective October 1, 2026, retrieved 2026-12-31. Items, answers and skip instructions
- [LOINC panel definition, IRF-PAI version 4.4](https://clinicaltables.nlm.nih.gov/loinc_form_definitions?loinc_num=113114-3), As published by the National Library of Medicine, retrieved 2026-12-31. LOINC codes of the items and answers
- [LOINC panel definition, IRF-PAI version 4.2](https://clinicaltables.nlm.nih.gov/loinc_form_definitions?loinc_num=103991-6), As published by the National Library of Medicine, retrieved 2026-12-31. LOINC codes of the items and answers
