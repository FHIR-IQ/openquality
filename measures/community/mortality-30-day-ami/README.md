# Death Within 30 Days of an Acute Myocardial Infarction Hospitalization

> Draft written by AI agents from the public specification named below, and reviewed by AI agents.
> No clinician and no measure steward has reviewed it. Do not use it for reporting or for care.

## Intent

The share of hospital stays for acute myocardial infarction (AMI), for people aged 65 and over in fee-for-service Medicare, that are followed by death from any cause within 30 days of the start of the stay.

CMS programs that list this measure: Hospital Value-Based Purchasing Program, Care Compare. CMS Measures Inventory Tool (CMIT) measure ID 00332. Steward: Centers for Medicare & Medicaid Services.
The steward did not write, review or endorse this package.

### Why it is measured

Acute myocardial infarction is a common reason for admission in older people, and many die soon after it. Care in the hospital and the move to care after it can change that risk. CMS reports the measure to encourage hospitals to improve both.

### What this package computes

The unadjusted patient-level part of the measure: which stays are index stays, which are excluded, and which are followed by death within 30 days. The rate it gives is an observed, unadjusted rate. CMS draws one stay at random for each patient and year, and this package takes the first, which pushes the observed rate down. CMS publishes a risk-standardized rate, which comes from a statistical model fitted to every hospital in the country, and this package does not compute it. Never present the result as the CMS measure rate.

## How the specification was read

- The unit counted is the hospital stay, and one ExplanationOfBenefit stands for each stay.
- The newest report is the 2025 edition. The 2026 frequently asked questions list what changed for 2026: discharges from July 2022 to June 2025, new code lists, and COVID-19 stays kept in the cohort. This package follows the 2026 rules, so it does not have the COVID-19 exclusion that the 2025 report describes. The 2026 R pack agrees.
- Only fee-for-service patients count. The 2026 fact sheet says so, and the 2026 R pack removes Medicare Advantage stays. The CMIT entry of September 2026 describes a version for Hospital Inpatient Quality Reporting that also takes Medicare Advantage patients. The 2024 Condition- and Procedure-Specific Mortality/Complication Measures Supplemental Methodology Report may describe that version, but its download link returned a web page and not the report, so it was not read and that version is not written here.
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
- The rule for a discharge alive on the day of admission or the day after counts from the admission date, as the R pack does, and not from the first day on the claim.
- Table 1 of the workbook has 10 codes. It leaves out type 2 and other types of infarction (I21.A1 and I21.A9), an infarction with no type given (I21.9) and subsequent infarctions (I22). The list is taken as published.
- The first two characters of a certification number are the state code. Newer state codes begin with a letter, such as A0, and hospitals with them count like any other. Section 2779A1 of the CMS State Operations Manual lists these codes.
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

`pnpm oq test` on this directory translates `cql/AcuteMyocardialInfarctionMortality30Day.cql` and runs the 98 synthetic
cases in `tests/`. See [Running measures](../../../docs/running-measures.md).

## Known Limitations

- The result is unadjusted. It must not be used to compare hospitals, because patients differ between them.
- Taking the first stay of each year, and not a random one, pushes the observed rate down. A patient who dies after a later stay of the same year, and more than 30 days after the first, always counts as a survivor here. A random draw would count that death some of the time. For one patient and year the first stay never counts a death that a random draw could not.
- Without Patient.deceasedDateTime, a death outside an acute hospital or other inpatient stay is not seen, and the patient counts as alive. Claims alone are not enough for this measure.
- Hospice enrollment without a hospice claim in the data is not seen.
- The type of bill, discharge status and revenue codes belong to the National Uniform Billing Committee. The terminology server does not hold them, and they were not checked against the committee's own list. The server does not hold the CARIN Blue Button codes either. Those were checked against the code systems that the implementation guide publishes.
- Stays in Veterans Affairs hospitals, and hospice care from Veterans Affairs, are part of the CMS measure and are not in Medicare claims, so they are left out.
- Claims with overlapping dates, which CMS removes, are not removed.
- The code lists are those of the 2026 specification, for discharges from July 2022 to June 2025. Later years need the later lists.

## Provenance

Original CQL and synthetic test cases. The measure definition comes from:

- [2025 Condition-Specific Mortality Measures Updates and Specifications Report (AMI, COPD, HF, Pneumonia, Stroke)](https://qualitynet.cms.gov/files/67ff9f8575ffca0f7fb8d062?filename=2025_CSM_AUS_Report_v1.0.pdf), 2025, v1.0, retrieved 2026-12-31
- [2026 Claims-Based Outcome Measures Frequently Asked Questions](https://qualitynet.cms.gov/files/69c59e5d4110de9e75d8df9e?filename=2026_CBM_FAQ.pdf), 2026, retrieved 2026-12-31
- [2026 Mortality Measures Factsheet](https://qualitynet.cms.gov/files/69cd3521346406199a227137?filename=2026-MortMeasFactsheet.pdf), 2026, retrieved 2026-12-31
- [2026 AMI Mortality Measure Code Specifications](https://qualitynet.cms.gov/files/69d968836c16b5dc32a325de?filename=2026_AMI_Mortality_v0.1.xlsx), 2026, v0.1, retrieved 2026-12-31
- [2026 Mortality and Complication R Pack](https://qualitynet.cms.gov/files/6a836358019f38352002faf9?filename=2026-Mortality-Complication-IQR.zip), 2026, retrieved 2026-12-31. Read to settle points the report leaves open. No code was copied.

Evidence cited by the specification:

- [CMS State Operations Manual, chapter 2, section 2779. The certification number ranges for each kind of hospital, and the state codes.](https://www.cms.gov/Regulations-and-Guidance/Guidance/Manuals/downloads/som107c02.pdf)
