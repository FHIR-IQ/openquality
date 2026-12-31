# Death Within 30 Days of an Ischemic Stroke Hospitalization

> Draft written by AI agents from the public specification named below, and reviewed by AI agents.
> No clinician and no measure steward has reviewed it. Do not use it for reporting or for care.

## Intent

The share of hospital stays for ischemic stroke, for people aged 65 and over with Medicare, that are followed by death from any cause within 30 days of the start of the stay.

CMS programs that list this measure: Hospital Inpatient Quality Reporting Program, Care Compare. CMS Measures Inventory Tool (CMIT) measure ID 00333. Steward: Centers for Medicare & Medicaid Services.
The steward did not write, review or endorse this package.

### Why it is measured

Ischemic stroke is a common reason for admission in older people, and many die soon after it. Care in the hospital and the move to care after it can change that risk. CMS reports the measure to encourage hospitals to improve both.

### What this package computes

The unadjusted patient-level part of the measure: which stays are index stays, which are excluded, and which are followed by death within 30 days. The rate it gives is an observed, unadjusted rate. CMS draws one stay at random for each patient and year, and this package takes the first, which pushes the observed rate down. CMS publishes a risk-standardized rate, which comes from a statistical model fitted to every hospital in the country, and this package does not compute it. Never present the result as the CMS measure rate.

## How the specification was read

- The unit counted is the hospital stay, and one ExplanationOfBenefit stands for each stay.
- The newest report is the 2025 edition. The 2026 frequently asked questions list what changed for 2026: discharges from July 2023 to June 2025, two years and not three, new code lists, Medicare Advantage patients in the cohort, and COVID-19 stays kept in the cohort. This package follows the 2026 rules, so it does not have the COVID-19 exclusion that the 2025 report describes. The 2026 R pack agrees.
- Medicare Advantage patients count as well as fee-for-service patients. The 2025 report describes fee-for-service only. The CMIT entry of September 2025 names fee-for-service patients in its description, but its denominator takes patients in fee-for-service or Medicare Advantage. The 2026 fact sheet and frequently asked questions say that Medicare Advantage patients were added for 2026, and the 2026 R pack keeps their stays.
- Before admission the patient needs Part A and Part B, or Medicare Advantage, on each day of the 12 months that end the day before. During the stay Part A or Medicare Advantage is enough. Question 3 of the 2026 frequently asked questions says that a patient who moves between the two before the stay, during it or in the 30 days that follow is eligible. It also says that the rule for Part A and Part B does not apply to Medicare Advantage stays. That all 12 months must be covered by one or the other comes from the R pack, which asks for it for every stay.
- A hospital and a Medicare Advantage plan can both send a claim for one stay. Claims from one hospital with the same admission date are one stay here.
- CMS draws one eligible stay at random for each patient and year. A random draw cannot be repeated, so this package takes the first eligible stay of each year by admission date. Years start on the first day of the measurement period and go by discharge date. The other eligible stays are counted under Denominator Exclusions.
- When stays chosen from two years are both within 30 days of the death, the later stay is dropped, as the report says.
- The 30 days run from the first day on the claim, as the report says, and not from the admission date. The R pack uses a field that it calls the admission date. When a stay is billed in parts, the earliest day on any part is used.
- Death on day 30 counts. The date of death is Patient.deceasedDateTime or, without it, the discharge date of an inpatient claim with a status that means died.
- Discharge statuses 20, 40, 41 and 42 count as died. The report does not name the codes, and the R pack takes only 20.
- A stay is excluded for an unknown or inconsistent death date when the death is before the admission, is before a discharge alive, or has no known day. The last part is this package's reading of unknown vital status.
- The hospice rule covers the 12 months before the first day on the claim and that day. CMS reads hospice enrollment from its enrollment database. This package reads hospice claims, which have a type of bill that starts with 081 or 082.
- Age and Medicare enrollment are read at the admission date. Enrollment is read to the day. When the patient dies in the hospital, enrollment is needed until the day of death.
- Only the principal diagnosis at discharge puts a stay in the measure. A diagnosis given at admission, or a secondary one, does not.
- A claim with discharge status 30 (still a patient) does not show a finished stay, so it is not counted.
- There is no exclusion for a stay of one day or less. The report has it only for AMI, heart failure and pneumonia.
- Table 1 of the workbook also lists cerebrovascular syndromes (G46.0 to G46.7) and I67.81, I67.82 and I67.89. The list is taken as published.
- The hospital that received the patient can bill a second stay for the same condition from the day its first one ended. This package reads that stay as part of the transfer, so it does not count either. The condition is the same when both stays have the same principal ICD-10-CM code, or when both have a principal diagnosis that qualifies for this measure. The report does not discuss such stays. It says only that later admissions in a series of transfers are left out.

## Data needed

- ExplanationOfBenefit for inpatient hospital claims, in the CARIN Blue Button shape: type, subType, billablePeriod, diagnosis with principal type, and supportingInfo for the admission period and discharge status
- The CMS certification number of the hospital, on ExplanationOfBenefit.provider.identifier or on the Organization it points to, with system http://terminology.hl7.org/NamingSystem/CCN
- Hospice claims from the 12 months before the stay, with the type of bill in supportingInfo
- Coverage for each part of Medicare, with the part (Part A, Part B or Part C) in class.value and the dates in period
- Patient.birthDate, Patient.gender and Patient.deceasedDateTime

## Terminology

The logic names codes directly and uses no value set.

## Run it

`pnpm oq test` on this directory translates `cql/IschemicStrokeMortality30Day.cql` and runs the 90 synthetic
cases in `tests/`. See [Running measures](../../../docs/running-measures.md).

## Known Limitations

- The result is unadjusted. It must not be used to compare hospitals, because patients differ between them.
- Taking the first stay of each year, and not a random one, pushes the observed rate down. A patient who dies after a later stay of the same year, and more than 30 days after the first, always counts as a survivor here. A random draw would count that death some of the time. For one patient and year the first stay never counts a death that a random draw could not.
- Without Patient.deceasedDateTime, a death outside an acute hospital or other inpatient stay is not seen, and the patient counts as alive. Claims alone are not enough for this measure.
- Hospice enrollment without a hospice claim in the data is not seen.
- Medicare Advantage stays are counted only when claims for them are in the data and give the CMS certification number of the hospital. A claim that comes only from the plan can name the hospital by its National Provider Identifier alone. Such a stay, and a transfer to or from it, is not seen here. CMS finds the certification number for these claims in a provider file, so add it to the claims first.
- The 2024 Condition- and Procedure-Specific Mortality/Complication Measures Supplemental Methodology Report, which the frequently asked questions name for the 2026 changes, was not read, because its download link returned a web page. The rules for Medicare Advantage come from the questions, the fact sheet and the R pack.
- The type of bill, discharge status and revenue codes belong to the National Uniform Billing Committee. The terminology server does not hold them, and they were not checked against the committee's own list. The server does not hold the CARIN Blue Button codes either. Those were checked against the code systems that the implementation guide publishes.
- Claims with overlapping dates, which CMS removes, are not removed.
- The code lists are those of the 2026 specification, for discharges from July 2023 to June 2025. Later years need the later lists.

## Provenance

Original CQL and synthetic test cases. The measure definition comes from:

- [2025 Condition-Specific Mortality Measures Updates and Specifications Report (AMI, COPD, HF, Pneumonia, Stroke)](https://qualitynet.cms.gov/files/67ff9f8575ffca0f7fb8d062?filename=2025_CSM_AUS_Report_v1.0.pdf), 2025, v1.0, retrieved 2026-12-31
- [2026 Claims-Based Outcome Measures Frequently Asked Questions](https://qualitynet.cms.gov/files/69c59e5d4110de9e75d8df9e?filename=2026_CBM_FAQ.pdf), 2026, retrieved 2026-12-31
- [2026 Mortality Measures Factsheet](https://qualitynet.cms.gov/files/69cd3521346406199a227137?filename=2026-MortMeasFactsheet.pdf), 2026, retrieved 2026-12-31
- [2026 Stroke Mortality Measure with NIHSS Code Specifications](https://qualitynet.cms.gov/files/69f8e3c1cc117044f74174b6?filename=2026_Stroke_Mortality_v0.1), 2026, v0.1, retrieved 2026-12-31
- [2026 Mortality and Complication R Pack](https://qualitynet.cms.gov/files/6a836358019f38352002faf9?filename=2026-Mortality-Complication-IQR.zip), 2026, retrieved 2026-12-31. Read to settle points the report leaves open. No code was copied.
