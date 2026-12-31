# Hospital Admissions and Emergency Visits After Outpatient Chemotherapy

> Draft written by AI agents from the public specification named below, and reviewed by AI agents.
> No clinician and no measure steward has reviewed it. Do not use it for reporting or for care.

## Intent

The share of adults with cancer and Medicare who had chemotherapy in a hospital outpatient department and, within 30 days of a treatment, were admitted to a hospital for one of ten conditions such as pain, fever or dehydration. A second rate counts those who were not admitted but had an emergency visit or observation stay for one of them.

CMS programs that list this measure: PPS-Exempt Cancer Hospital Quality Reporting, Hospital Outpatient Quality Reporting. CMS Measures Inventory Tool (CMIT) measure ID 00021. Steward: Centers for Medicare & Medicaid Services.
The steward did not write, review or endorse this package.

### Why it is measured

Side effects of chemotherapy are common and expected. Many can be prevented or treated in the clinic, so a hospital visit for one of them can show a gap in outpatient care. CMS keeps the two rates apart because an admission is more serious and costs more than an emergency visit.

### What this package computes

The unadjusted patient-level part of the measure: which patients are in the cohort, which are excluded, and which had a qualifying admission or emergency visit after chemotherapy at any hospital. The two rates it gives are observed, unadjusted rates. CMS publishes risk-standardized rates for each hospital, which come from two statistical models fitted to all hospitals in a program, and this package does not compute them or assign patients to hospitals. Never present the result as the CMS measure rate.

## How the specification was read

- The unit counted is the patient. The first group is the admission rate and the second is the emergency visit rate, over the same patients. A patient with a qualifying admission after any treatment is never counted in the second.
- The codes and dates are those of the fiscal year 2027 data dictionary for the cancer hospital program. Its cohort, exclusion and outcome lists hold every code in the September 2025 dictionary for the hospital outpatient program (OP-35) and 93 more. The rules of the two programs are the same.
- No current report was available for fiscal year 2027. The rules come from the October 2023 report, and the September 2025 release notes show the same cohort and exclusions, with changes to code lists only.
- A visit on the day of treatment does not count for that treatment. The CMS documents do not agree on this. The 2016 and 2023 reports say that the 30 days include the day of treatment, and so does question 21 of the Spring 2024 FAQ, which explains the length of the period. Question 18 of the same FAQ is about same-day visits and says that they are not counted, and the FAQ for OP-35 says the same. This package follows question 18, the specific answer, so days 1 to 30 count. If CMS does count the day of treatment, this package misses those visits.
- A visit on the day of one treatment still counts when it falls 1 to 30 days after an earlier one, because the measure looks at the 30 days after any treatment. The FAQ does not discuss this case.
- A treatment on the day the patient was admitted to a hospital, or during the stay, is not an outpatient treatment and is left out. The 2023 report lists this change under 2020. The CMS documents do not agree here either: question 11 of the Spring 2024 FAQ still takes a treatment on an inpatient claim that is dated on the day of admission, as the 2016 report did. This package follows the 2020 change, so a patient whose only treatment was on the day of admission is not in the cohort. A treatment on the day of discharge is kept, because the patient can have had it after leaving.
- The 2020 change does not name a kind of hospital. A stay in a short-term, critical access, long-term care, rehabilitation, psychiatric or children's hospital, or in a psychiatric or rehabilitation unit, therefore removes a treatment. The CMS certification number tells them apart, with the ranges and unit letters of the State Operations Manual. A stay in a skilled nursing facility or a swing bed does not, although it is also billed as inpatient, because it is not a hospital admission.
- Treatments are found on claims from acute care hospitals, recognized by the CMS certification number: short-term hospitals (last four digits 0001 to 0879), which include the cancer hospitals, and critical access hospitals (1300 to 1399). Physician claims do not show a treatment, because the specification uses only hospital claims for this.
- On an outpatient claim a treatment has the date of its line or procedure. One claim can bill a month of treatments, and each date is one treatment. When the claim has the diagnosis code Z51.11 and no other chemotherapy code, the first day of the claim is the treatment date, because a diagnosis has no date. The same day is used for a line or procedure that has no date.
- On an inpatient claim only listed ICD-10-PCS procedures dated before the admission are outpatient treatments. This finds the care that Medicare pays for as part of the stay. A procedure without a date is not used, because nothing shows that it came before the admission. The number of days before the admission is not checked.
- A cancer or leukemia diagnosis counts in any position on an inpatient, outpatient or physician claim with any day in the performance period. The admitting diagnosis and the patient's reason for the visit do not count. The report does not say how a claim that crosses the edge of the period is handled.
- A treatment is for an autoimmune condition when its claim has a listed autoimmune diagnosis and no listed cancer diagnosis, and the treatment date has one of the 18 listed CPT codes or the claim has Z51.11. The 2018 report gives this rule. The patient is excluded only when every treatment is of this kind.
- The list of codes for that exclusion does not have CPT 96409, 61517, 96542, 96547 or 96548, the drug codes or the revenue codes. A treatment that has only those is kept, as the dictionary is written.
- The release notes for 2026 describe the same exclusion as chemotherapy for conditions other than cancer, such as autoimmune diseases. The dictionary lists only autoimmune diagnoses, so only those exclude a treatment.
- The 12 months of enrollment end the day before the first treatment in the period that was not for an autoimmune condition. The 2023 report says before any treatment in one sentence and before the first in another. Its cohort figure and the 2026 figure say the first.
- Fee-for-service means Part A and Part B and no Medicare Advantage plan (Part C). Enrollment is read to the day.
- Only treatments followed by 30 days of fee-for-service enrollment count for the outcomes, as the CMS guide to the hospital reports says (in the 2026 archive). A patient who died within 30 days is kept when enrolled until death, which has been the rule since 2017. A patient with no such treatment is excluded.
- The admission date places an admission in the 30 days. For a claim that also holds the treatment, the same guide shows hospitals the first day of the claim instead. Used as the date of the outcome, that day would turn most of those admissions into same-day visits.
- When a hospital bills one stay in parts, the claims share an admission date, and the diagnoses come from the claim that ends the stay. Procedures that make a stay planned come from all its claims.
- An admission is planned when it has a procedure in AHRQ category 64, 105 or 176 or a principal diagnosis in category 45 or 254. The lists are those of the shared PlannedReadmission library. They were compared with the CMS category map of 2025 and select the same codes, except for 34 procedure codes that were retired in fiscal year 2022.
- An emergency visit or observation stay is a line with a listed code on an outpatient claim from any institution. Days that follow each other on one claim are one visit, dated by its first day. An observation stay that began on the day of treatment is therefore a same-day visit.
- Emergency care that led to admission in the same hospital is on the inpatient claim, so it is not a visit of its own. Emergency care at one hospital before an admission at another counts when the admission does not qualify.

## Data needed

- ExplanationOfBenefit for inpatient and outpatient hospital claims and physician claims, in the CARIN Blue Button shape: type, subType, billablePeriod, diagnosis with principal type, procedure with date, item with revenue, productOrService, servicedDate and quantity, and supportingInfo for the admission period and discharge status
- The CMS certification number of the hospital, on ExplanationOfBenefit.provider.identifier or on the Organization it points to, with system http://terminology.hl7.org/NamingSystem/CCN
- Coverage for each part of Medicare, with the part (Part A, Part B or Part C) in class.value and the dates in period
- Patient.birthDate and Patient.deceasedDateTime

## Terminology

The logic names codes directly and uses no value set.

## Run it

`pnpm oq test` on this directory translates `cql/ChemotherapyHospitalVisits.cql` and runs the 90 synthetic
cases in `tests/`. See [Running measures](../../../docs/running-measures.md).

## Known Limitations

- The result is unadjusted. It must not be used to compare hospitals, because patients differ between them.
- CMS counts a patient once for each hospital that gave chemotherapy, and assigns a visit to every hospital that treated the patient in the 30 days before it. This package counts each patient once over all hospitals. To describe one hospital, only its own treatments would have to be used, together with the visits at every hospital.
- The programs report separately, one for the 11 cancer hospitals and one for other hospitals. This package does not separate them. The period of the hospital outpatient program is the calendar year.
- The number of treatments and the other risk factors in the CMS models are not computed.
- Chemotherapy taken by mouth is not found unless a hospital claim has a listed code, as in the CMS measure.
- A claim's status and use are checked, but not whether Medicare denied single lines on it.
- The code lists are for July 2024 to June 2025. Other years need the lists of those years.
- The terminology server does not hold the revenue, bill type, discharge status or CARIN Blue Button codes, so check-codes could not look them up. The revenue codes were compared with the CMS data dictionary. The other values come from the shared library and the claim layout.
- Four ICD-10-PCS codes come back as unknown, because the terminology server holds an older edition: XW0333A, XW0335A, XW043CA and XW043NA. The first three are in the CMS code file for fiscal year 2025 and all four are in the file for 2026. XW043NA is therefore too new for the period, and is kept because the CMS data dictionary lists it.
- check-codes does not read the two lists of CPT and HCPCS codes. They were looked up on the same server by a separate script, which found all but 12. Those 12 are newer than its January 2025 edition and are in the CMS HCPCS file of October 2025.
- All code lists, the CPT and HCPCS lists included, were copied by a script from the CMS data dictionary and then compared with it, and they are the same.

## Provenance

Original CQL and synthetic test cases. The measure definition comes from:

- [2023 Measure Updates and Specifications Report: Admissions and Emergency Department Visits for Patients Receiving Outpatient Chemotherapy, Version 7.0 (in the FY 2025 program year archive)](https://qualitynet.cms.gov/files/687a954583f2a2e0af20db7f?filename=FY25-Materials-PCH-30-31.zip), Version 7.0, October 2023, retrieved 2026-12-31
- [Chemotherapy Measure Data Dictionary, PCH-30 and PCH-31, fiscal year 2027 program year](https://qualitynet.cms.gov/files/6a7e243510de309ba0ba69b2?filename=FY27_PCH_30_31_Chemotherapy_DD.xlsx), August 14, 2026, for treatments from July 2024 to June 2025, retrieved 2026-12-31
- [Admissions (PCH-30) and Emergency Department Visits (PCH-31) for Patients Receiving Outpatient Chemotherapy, release notes for program year 2026](https://qualitynet.cms.gov/files/6a7e276610de309ba0ba6c89?filename=FY26-Materials-PCH-30-31.zip), September 2025, retrieved 2026-12-31
- [Frequently Asked Questions, PCH-30, PCH-31 and PCH-37, fiscal year 2025](https://qualitynet.cms.gov/files/662a50c333598ce52ca73f68?filename=FY25_PCH_30-31-37_FAQs.pdf), Spring 2024, retrieved 2026-12-31

Evidence cited by the specification:

- [Admissions and Emergency Department Visits for Patients Receiving Outpatient Chemotherapy, Measure Technical Report. March 2016. The first specification.](https://qualitynet.cms.gov/files/5ec6dd586c4799002344a0b1?filename=Chemo_Measure_Tech_Report%202016.pdf)
- [2018 Measure Updates report for the chemotherapy measure (in the FY 2020 program year archive). It introduced the exclusion for autoimmune conditions and says how it works.](https://qualitynet.cms.gov/files/5eb499418c08a600235b3f97?filename=FY_2020_Materials_PCH_30_31.zip)
- [Frequently Asked Questions on OP-32, OP-35 and OP-36, calendar year 2025 payment determination. Question 18 is about same-day visits.](https://qualitynet.cms.gov/files/651705b070a30f001c387f69?filename=CY23_OP_32_35_36_FAQ.pdf)
- [CMS State Operations Manual, chapter 2, section 2779. The certification number ranges and unit letters for each kind of hospital.](https://www.cms.gov/regulations-and-guidance/guidance/manuals/downloads/som107c02.pdf)
