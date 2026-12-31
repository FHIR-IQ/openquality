# Unplanned Readmission Within 30 Days of a Stay in an Acute Care Hospital

> Draft written by AI agents from the public specification named below, and reviewed by AI agents.
> No clinician and no measure steward has reviewed it. Do not use it for reporting or for care.

## Intent

The share of acute care hospital stays, for people aged 65 and over with Medicare, that are followed by an unplanned admission to an acute care hospital for any reason within 30 days of discharge. It covers nearly all conditions and procedures, and reports five specialty cohorts beside the total.

CMS programs that list this measure: Hospital Inpatient Quality Reporting Program, Care Compare. CMS Measures Inventory Tool (CMIT) measure ID 00356. Steward: Centers for Medicare & Medicaid Services.
The steward did not write, review or endorse this package.

### Why it is measured

A return to the hospital soon after discharge can follow from problems that hospitals can influence, such as planning for discharge and care after it. Measures for one condition show only part of a hospital. This one shows nearly all of its older patients.

### What this package computes

The unadjusted patient-level part of the measure: which stays are index stays, which are excluded, which specialty cohort each belongs to, and which are followed by an unplanned readmission. The rates it gives are observed, unadjusted rates. The CMS measure is a hybrid. It takes vital signs and laboratory results from the electronic health record for risk adjustment, and it leaves out stays that lack too many of them. This package uses neither. CMS combines five statistical models, fitted to every hospital in the country, into one risk-standardized rate, and this package does not compute it. Never present the result as the CMS measure rate.

## How the specification was read

- The unit counted is the hospital stay, and one ExplanationOfBenefit stands for each stay. A patient can have several.
- The newest report is the 2025 edition. QualityNet says that its method is generally that of 2026, and the 2026 frequently asked questions list what changed: Medicare Advantage patients are in the measure, and COVID-19 stays are no longer excluded, neither as index stays nor as readmissions. This package follows the 2026 rules and the 2026 code lists.
- The first group is every stay. The other five are the specialty cohorts, which CMS uses to build its result. A stay with a listed procedure is in the surgery and gynecology cohort, and every other stay goes by its principal diagnosis. Excluded stays without surgery whose diagnosis is on no cohort list, such as cancer and psychiatric stays, appear only in the first group.
- A cancer diagnosis excludes a stay only when there was no surgery on the list, because the report keeps patients admitted for surgical treatment of cancer. A psychiatric or rehabilitation diagnosis excludes a stay with surgery too, because the report makes no exception there.
- The code specifications place every category that is meant for the measure in a cohort. About 10,000 codes, for example those for pregnancy and for external causes, are in none. A stay with such a principal diagnosis, or with none, and without surgery is counted under Denominator Exclusions.
- A readmission can be an index stay as well, as the report says. The rule of the single-condition measures, that no index stay begins within 30 days of another, does not apply here.
- Acute care hospitals are recognized by the CMS certification number, short-term hospitals (last four digits 0001 to 0879) and critical access hospitals (1300 to 1399). A claim with no such number is not counted.
- The 11 cancer hospitals exempt from prospective payment come from the CMS page that names them, because the code specifications do not list them. They are excluded as index hospitals. An admission to one still counts as a readmission.
- The report treats a second stay at the same hospital on the day of discharge as one admission when it has the same diagnosis, and as a readmission when the condition differs. It does not say how alike the diagnoses must be. This package asks for the same principal ICD-10-CM code. Age, prior enrollment and procedures are then read from the whole admission, and discharge status, diagnosis and follow-up from its last claim.
- Such an admission belongs to the period in which its last claim ends.
- The report words the same-day rule for the index admission. This package applies it to a readmission too, so that both are read alike. A readmission billed as two stays counts once, and a procedure or a rehabilitation revenue code on either bill counts for all of it.
- The packages for single conditions read a readmission billed as two stays differently. They take each bill alone, because the R pack for those measures does. For the hospital-wide measure CMS has published no such code, so the reading here is this package's own.
- A stay whose claim has no discharge status is not counted, because it does not show that the patient was discharged alive. The report does not say what to do with one. The R pack for the single-condition measures looks only for the status that means died.
- Medicare Part A or Medicare Advantage is needed for the 12 months that end the day before admission, during the stay, and for 30 days after discharge. The report asks for Part A only, so Part B is not checked. Enrollment is read to the day.
- A patient who died within 30 days of discharge, the day of discharge included, is kept without 30 days of enrollment. The report keeps such patients and gives no first day.
- Planned readmissions are found with the shared PlannedReadmission library. Tables PR.1 to PR.4 for this measure were compared with the lists in it, code by code over the 2026 CMS map, and select the same 121, 40, 47,818 and 20,091 codes.
- Days to readmission run from the discharge date to the first day of care at the next hospital, as the report says, and not to the admission date.
- An admission with a rehabilitation revenue code is not a readmission, and the one after it is then looked at. The report and the frequently asked questions do not state this rule. It comes from the R pack for the single-condition measures. The report treats rehabilitation as care that is always planned, and it uses the revenue codes to find rehabilitation among index stays.
- The R pack for the single-condition measures also passes over an admission on the day of discharge or the day after when the discharge status is 62 (rehabilitation), or is 65 (psychiatric care) and the principal diagnosis begins with F. The shared library does this, and it is kept here. The hospital-wide report and the frequently asked questions do not state this rule. The questions leave out only separate facilities and units that bill under their own certification number, which the check of that number already removes.
- A transfer is a stay in another acute care hospital that begins on the day of discharge or the day after. Neither the discharge status nor the condition matters. Only the last stay of a series can be an index stay.
- A stay billed in parts is read as a whole for its procedures, revenue codes and first day. The principal diagnosis and the discharge status come from the claim that ends it.

## Data needed

- ExplanationOfBenefit for inpatient hospital claims, in the CARIN Blue Button shape: type, subType, billablePeriod, diagnosis with principal type, procedure, item.revenue, and supportingInfo for the admission period and discharge status
- The CMS certification number of the hospital, on ExplanationOfBenefit.provider.identifier or on the Organization it points to, with system http://terminology.hl7.org/NamingSystem/CCN
- Coverage for each part of Medicare, with the part (Part A or Part C) in class.value and the dates in period
- Patient.birthDate and Patient.deceasedDateTime

## Terminology

The logic names codes directly and uses no value set.

## Run it

`pnpm oq test` on this directory translates `cql/HospitalWideReadmission30Day.cql` and runs the 97 synthetic
cases in `tests/`. See [Running measures](../../../docs/running-measures.md).

## Known Limitations

- The results are unadjusted. They must not be used to compare hospitals, because patients differ between them.
- CMS leaves out stays that lack more than half of the vital signs and laboratory results for their cohort. This package does not read those, so it keeps such stays.
- Stays in Veterans Affairs hospitals are part of the CMS measure and are not in Medicare claims, so they are left out.
- The rule for discharge status 62 passes over any acute care admission on the day of discharge or the day after, whatever its diagnosis and also in the same hospital. If CMS does not use this rule for the hospital-wide measure, this package misses those readmissions.
- CMS removes stays whose dates overlap those of another stay, and does not say which of the two goes. This package removes neither.
- Medicare Advantage stays are counted only when the plan's inpatient claims are in the data.
- CMS makes the analytic package for this measure available on request only. It was not read, so points that the reports leave open are settled here from the reports, the frequently asked questions and the public R pack for the single-condition measures.
- The code lists are those of 2026 reporting, for discharges from July 2024 to June 2025. Later years need the later lists.
- The lists of clinical categories come to more than 100,000 codes, written as beginnings of codes. They were compared with the CMS files, code by code. check-codes does not look them up.
- The terminology server does not hold the discharge status, bill type, revenue or CARIN Blue Button codes. The rehabilitation revenue codes are those in table 3 of the code specifications. The other values come from the shared library and the claim layout, and were not checked against the list of the National Uniform Billing Committee.

## Provenance

Original CQL and synthetic test cases. The measure definition comes from:

- [2025 Hybrid Hospital-Wide Readmission Measure Updates and Specifications Report](https://qualitynet.cms.gov/files/683f38a2416b533f04e50fec?filename=2025_Hybrid_HWR_AUSReport_v2.0.pdf), 2025, v2.0, retrieved 2026-12-31
- [2026 Hybrid HWR Measure Code Specifications Supplemental File](https://qualitynet.cms.gov/files/69f8ed1ed96ed8d8d2bf9a89?filename=2026_HWR_MeasCodeSpecs.xlsx), 2026, retrieved 2026-12-31
- [2026 Hybrid Measures Frequently Asked Questions](https://qualitynet.cms.gov/files/69f8f38fd96ed8d8d2bfae35?filename=Hybrid_FAQs_2026.pdf), 2026, retrieved 2026-12-31
- [2026 CCS to ICD-10 Mappings, YNHHSC/CORE-modified v6.0](https://qualitynet.cms.gov/files/69fa491dcc117044f742c45c?filename=2026_CCS_ICD10_Mappings.xlsx), 2026, v6.0, retrieved 2026-12-31
- [PPS-Exempt Cancer Hospitals](https://www.cms.gov/medicare/payment/prospective-payment-systems/acute-inpatient-pps/pps-exempt-cancer-hospitals-pchs), 2026-03-17, retrieved 2026-12-31
- [Hybrid Hospital-Wide Readmission Measure with Electronic Health Record Extracted Risk Factors](https://qualitynet.cms.gov/files/6667421aafe5ab12add59729?filename=2024_Hybrid_HWRdmsn_Msr_Mthd.pdf), 1.3, April 2024, retrieved 2026-12-31
- [2026 Readmission R Pack](https://qualitynet.cms.gov/files/6aa1756b8f3395fafef8bd80?filename=2026-Readmission-RPack.zip), 2026, retrieved 2026-12-31. It covers the measures for single conditions, not this one. Read to settle points the reports leave open. No code was copied.
