# Death Within 30 Days of a Stay in an Acute Care Hospital

> Draft written by AI agents from the public specification named below, and reviewed by AI agents.
> No clinician and no measure steward has reviewed it. Do not use it for reporting or for care.

## Intent

The share of acute care hospital stays, for people aged 65 to 94 with Medicare, that are followed by death from any cause within 30 days of the start of the stay. It covers most conditions and procedures, and reports surgical and non-surgical stays beside the total.

CMS programs that list this measure: Hospital Inpatient Quality Reporting Program, Care Compare. CMS Measures Inventory Tool (CMIT) measure ID 00696. Steward: Centers for Medicare & Medicaid Services.
The steward did not write, review or endorse this package.

### Why it is measured

Measures of death after one condition or procedure show only part of a hospital, and small hospitals often have too few such stays to measure. This one shows most of the older patients of a hospital. It leaves out those for whom survival is unlikely to be the aim of care.

### What this package computes

The unadjusted patient-level part of the measure: which stays are index stays, which are excluded, whether each is surgical, and which are followed by death within 30 days. The rates it gives are observed, unadjusted rates. The CMS measure is a hybrid. It takes vital signs and laboratory results from the electronic health record for risk adjustment, and it leaves out stays that lack too many of them. This package uses neither. CMS draws one stay at random for each patient, and this package takes the first. CMS combines 15 statistical models, fitted to every hospital in the country, into one risk-standardized rate, and this package does not compute it. Never present the result as the CMS measure rate.

## How the specification was read

- The unit counted is the hospital stay, and one ExplanationOfBenefit stands for each stay.
- The newest report is the 2025 edition. QualityNet says that its method is generally that of 2026, and the 2026 frequently asked questions list what changed: Medicare Advantage patients are in the measure, and COVID-19 stays are no longer excluded. This package follows the 2026 rules and the 2026 code lists.
- CMS draws one eligible stay at random for each patient. A random draw cannot be repeated, so this package takes the first eligible stay by admission date, and counts the others under Denominator Exclusions. A first stay ends in death less often than a later one, so the rate comes out lower than with a random draw.
- The measurement period has to be one year, because one stay is taken for each patient in the whole period.
- CMS assigns each stay to one of 15 service-line divisions, 6 surgical and 9 non-surgical, which feed its models. This package tells only surgical stays from non-surgical ones. A stay is surgical when it has a procedure on the list of major surgical procedures.
- When the patient was transferred, a major procedure at the second hospital makes the first stay surgical, because the report looks at the procedures of the whole episode.
- A stay with no major surgery whose principal diagnosis is in none of the non-surgical divisions, or is missing, has no division. It is counted under Denominator Exclusions. The 2025 report dropped the older rule that left out diagnoses with few stays.
- The 30 days run from the first day on the claim, as the report says, and not from the admission date. When a stay is billed in parts, the earliest day on any part is used. Death on day 30 counts.
- The date of death is Patient.deceasedDateTime or, without it, the discharge date of an inpatient claim with a status that means died.
- A stay is excluded for an unknown or inconsistent death date when the death is before the admission, is before a discharge alive, or has no known day. The last part is this package's reading of unknown vital status.
- Acute care hospitals are recognized by the CMS certification number, short-term hospitals (last four digits 0001 to 0879) and critical access hospitals (1300 to 1399). A claim with no such number is not counted.
- A transfer is a stay in another acute care hospital that begins on the day of discharge or the day after. Only the first stay of a series can be an index stay, and a death counts for the hospital that first admitted the patient.
- The receiving hospital can bill a second stay with the same principal ICD-10-CM code from the day its first one ended. This package reads that stay as part of the transfer, so it cannot be an index stay.
- Outside a transfer, a second stay at the same hospital from the day of discharge is a stay of its own, whatever its diagnosis. The mortality report says nothing about such stays, although the readmission report counts two with the same diagnosis as one admission. When the first of the two is eligible, it is the one chosen.
- The 11 cancer hospitals exempt from prospective payment are excluded, because the 2026 frequently asked questions say so. The list of exclusions in the 2025 report does not name them. Their certification numbers come from the CMS page that names them.
- Age and Medicare enrollment are read at the admission date. Medicare Part A or Medicare Advantage is needed for the 12 months that end the day before admission and during the stay, until the day of death when the patient dies in the hospital. Part B is not asked for by the report and is not checked.
- The hospice rule covers the 12 months before admission and the first, second and third day of the stay. The three days are counted from the admission date, also when the patient left before the third. The methodology report speaks of two days from admission, which supports this. A patient who goes home after one night and enters hospice care the next day is therefore excluded.
- For a principal diagnosis of cancer, hospice care on any day of the stay excludes it. The day of discharge counts as a day of the stay, so a patient with cancer who enters hospice care on that day is excluded.
- CMS reads hospice enrollment from its enrollment database. This package reads hospice claims, which have a type of bill that starts with 081 or 082. The discharge status for hospice care does not exclude a stay by itself.
- Metastatic cancer excludes a stay as principal or secondary diagnosis, whether it was present on admission or not. A diagnosis with limited survival excludes it as principal diagnosis, or as secondary diagnosis with a present on admission indicator of Y.
- Some diagnoses with limited survival are exempt from the indicator. For those codes, taken from the CMS file for 2026, a secondary diagnosis is enough. Injuries exclude a stay only as principal diagnosis.
- A stay billed in parts is read as a whole for its procedures, revenue codes, first day, metastatic cancer and diagnoses with limited survival, because a later claim need not repeat what an earlier one shows. The principal diagnosis for every other rule and the discharge status come from the claim that ends the stay.
- A stay whose claim has no discharge status is counted, because the report does not ask for a discharge alive.
- A claim with discharge status 30 (still a patient) does not show a finished stay, so it is not counted.

## Data needed

- ExplanationOfBenefit for inpatient hospital claims, in the CARIN Blue Button shape: type, subType, billablePeriod, diagnosis with principal type and present on admission indicator, procedure, item.revenue, and supportingInfo for the admission period, discharge status and type of bill
- ExplanationOfBenefit for hospice claims, with the type of bill and the dates of care
- The CMS certification number of the hospital, on ExplanationOfBenefit.provider.identifier or on the Organization it points to, with system http://terminology.hl7.org/NamingSystem/CCN
- Coverage for each part of Medicare, with the part (Part A or Part C) in class.value and the dates in period
- Patient.birthDate and Patient.deceasedDateTime

## Terminology

The logic names codes directly and uses no value set.

## Run it

`pnpm oq test` on this directory translates `cql/HospitalWideMortality30Day.cql` and runs the 87 synthetic
cases in `tests/`. See [Running measures](../../../docs/running-measures.md).

## Known Limitations

- The results are unadjusted. They must not be used to compare hospitals, because patients differ between them.
- CMS leaves out stays that lack too many vital signs and laboratory results. This package does not read those, so it keeps such stays.
- The rate of a population measured here can differ from the CMS count of deaths because of the choice of stay for patients with several stays.
- Where CMS joins two bills of one hospital for the same day and condition, its choice of index stay can differ from the one made here.
- A death outside the hospital is seen only when Patient.deceasedDateTime is filled in.
- Hospice enrollment without a hospice claim in the data is not seen.
- Stays in Veterans Affairs hospitals are part of the CMS measure and are not in Medicare claims, so they are left out.
- Medicare Advantage stays are counted only when the plan's inpatient claims are in the data.
- CMS makes the analytic package for this measure available on request only. It was not read, so points that the reports leave open are settled here from the reports, the frequently asked questions and the public R pack for the single-condition measures.
- The code lists are those of 2026 reporting, for discharges from July 2024 to June 2025. Later years need the later lists.
- The lists of clinical categories come to more than 100,000 codes, written as beginnings of codes. They were compared with the CMS files, code by code. check-codes does not look them up.
- The terminology server does not hold the discharge status, bill type, revenue or CARIN Blue Button codes. The rehabilitation revenue codes are those in table 3 of the code specifications. The other values come from the shared library and the claim layout, and were not checked against the list of the National Uniform Billing Committee.

## Provenance

Original CQL and synthetic test cases. The measure definition comes from:

- [2025 Hybrid Hospital-Wide Mortality Measure Updates and Specifications Report](https://qualitynet.cms.gov/files/683f3887416b533f04e50fe5?filename=2025%20Hybrid%20HWM%20AUS%20Report_v1.0.pdf), 2025, v1.0, retrieved 2026-12-31
- [2026 Hybrid HWM Measure Code Specifications Supplemental File](https://qualitynet.cms.gov/files/69f8ed0cd96ed8d8d2bf9a74?filename=2026_HWM_MeasCodeSpecs.xlsx), 2026, retrieved 2026-12-31
- [2026 Hybrid Measures Frequently Asked Questions](https://qualitynet.cms.gov/files/69f8f38fd96ed8d8d2bfae35?filename=Hybrid_FAQs_2026.pdf), 2026, retrieved 2026-12-31
- [2026 CCS to ICD-10 Mappings, YNHHSC/CORE-modified v6.0](https://qualitynet.cms.gov/files/69fa491dcc117044f742c45c?filename=2026_CCS_ICD10_Mappings.xlsx), 2026, v6.0, retrieved 2026-12-31
- [PPS-Exempt Cancer Hospitals](https://www.cms.gov/medicare/payment/prospective-payment-systems/acute-inpatient-pps/pps-exempt-cancer-hospitals-pchs), 2026-03-17, retrieved 2026-12-31
- [Hybrid Hospital-Wide Mortality Measure methodology report](https://qualitynet.cms.gov/files/66674233afe5ab12add5972c?filename=2024_Hybrid_HWMort_Msr_Mthd.pdf), 2.2, April 2024, retrieved 2026-12-31
- [Supporting Specifications for the POA Algorithm](https://qualitynet.cms.gov/files/69f8f513d96ed8d8d2bfb129?filename=POA_Alg_Supp_2026.xlsx), 2026, retrieved 2026-12-31
- [2026 Mortality and Complication R Pack](https://qualitynet.cms.gov/files/6a836358019f38352002faf9?filename=2026-Mortality-Complication-IQR.zip), 2026, retrieved 2026-12-31. It covers the measures for single conditions, not this one. Read to settle points the reports leave open. No code was copied.
