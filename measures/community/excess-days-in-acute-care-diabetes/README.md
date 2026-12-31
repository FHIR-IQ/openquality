# Days in Acute Care Within 30 Days of a Diabetes Hospitalization

> Draft written by AI agents from the public specification named below, and reviewed by AI agents.
> No clinician and no measure steward has reviewed it. Do not use it for reporting or for care.

## Intent

The number of days that people aged 65 and over with Medicare spend in acute care within 30 days of leaving the hospital after a stay for diabetes with complications. Unplanned readmissions, observation stays and emergency department visits all count.

CMS programs that list this measure: Hospital Inpatient Quality Reporting. CMS Measures Inventory Tool (CMIT) measure ID 01864. Steward: Centers for Medicare & Medicaid Services.
The steward did not write, review or endorse this package.

### Why it is measured

A readmission rate misses patients who come back to the emergency department or are kept under observation, and it treats a short return like a long one. Days in acute care show more of what happens to people after a stay for diabetes, and much of it can be influenced by discharge planning, clear instructions and early follow-up.

### What this package computes

The observed, unadjusted, patient-level part of the measure: which stays are index stays, which are excluded, and how many days each patient spent in acute care within 30 days of discharge. The average it gives is an observed average. The CMS measure is the difference between predicted and expected days per 100 discharges, from a statistical model fitted to national data. This package does not compute it. Never present the result as the CMS measure rate.

## How the specification was read

- The unit counted is the hospital stay, and one ExplanationOfBenefit stands for each stay. A patient can have several.
- Acute care hospitals are recognized by the CMS certification number, short-term hospitals (last four digits 0001 to 0879) and critical access hospitals (1300 to 1399). A claim with no such number is not counted, because the claim type alone also covers psychiatric, rehabilitation and long-term care hospitals.
- The outcome is a number of whole days. The first group gives it for each stay. The other groups count index stays with any day, with seven or more days, and with each kind of event. They are there so that the days can be tested, and CMS does not define them.
- The cohort is a principal diagnosis in clinical category 50, diabetes mellitus with complications. Diabetes without complications, such as E11.9, is another category and does not count.
- The report has no exclusion for a stay that ends on the day it began, so such a stay counts.
- The period is the one the report gives results for, discharges in 2022 and 2023. The report says the measure uses two years of data.
- The 30 days run from the day of discharge, day 0, through day 30, so up to 31 calendar days can count. The R pack for the AMI, heart failure and pneumonia measures counts them this way, and the report for this measure does not number the days.
- When two unplanned readmissions share a day, such as the day of a transfer, that day counts once. The report does not cover the case. Adding their lengths of stay would give one more day.
- An unplanned readmission counts its length of stay as this report gives it: discharge date minus admission date, plus one day. The AMI, heart failure and pneumonia measures do not add that day.
- When events overlap, the report counts only the most severe: a readmission before an observation stay, and an observation stay before an emergency visit. Here an event is dropped whole when it shares a day with any more severe event, even one that is itself dropped. The report does not say whether the days outside the overlap should stay. The AMI, heart failure and pneumonia measures count unique days instead.
- The text of the report defines hospital observation by revenue code 0762 and HCPCS code G0378, and its table lists the two codes separately. Here either one is enough, as in the R pack for the other EDAC measures.
- Physician claims count as observation for CPT 99217 to 99220 and 99234 to 99236, the codes in the report, in every year and with any place of service. CPT 99217 to 99220 were retired on January 1, 2023, and the report names no replacement. The AMI, heart failure and pneumonia measures added codes for that year, and this package does not add them.
- The report uses a physician claim only when no hospital claim is available. Here, as in the R pack for the other EDAC measures, that means no hospital observation claim with dates within one day of the physician claim.
- An emergency visit is one day, the day it began, also when it went on past midnight, as the report says. The R pack for the other EDAC measures counts every date with an emergency line, which would make such a visit 2 days. This package follows the report.
- Emergency lines on dates that follow each other, on one claim, are one visit. Lines on other dates are separate visits. A line that is also an observation line is observation.
- Observation hours are the units on the claim line. They are divided by 24 and rounded up, and the days start at the line date. A line without units is read as 1 day, because the specification does not cover it. A line with 0 units adds nothing, as in the R pack.
- The days of a readmission start at the admission date. Emergency or observation care on the same claim in the days before it adds no days, because the claim does not show it as a separate event.
- An admission is not a readmission when the discharge status was 62 (rehabilitation) and it began that day or the next, when the status was 65 (psychiatric care) and it began that day or the next with a principal diagnosis that starts with F, or when it has revenue code 0024, 0118, 0128, 0138, 0148 or 0158. These rules and codes are in the 2025 report for the other EDAC measures. The diabetes report does not repeat them.
- A stay cannot be an index stay within 30 days of the discharge from an index stay. The R pack shows that the 30 days run from the last index stay that was kept, and that stays removed by another exclusion do not count. This package does the same.
- When the same hospital bills a second diabetes stay from the day the first one ends, the two are one admission. Age, prior enrollment and the 30 days since an earlier index stay are taken at the first day of the first claim, and discharge status and follow-up at the end of the last claim, which is the one counted.
- A diabetes stay in the same hospital that begins the day after discharge is a readmission, also when its claim starts on the day of discharge. The report joins only admissions on the same day.
- Fee-for-service Medicare and Medicare Advantage both count. Before admission the patient needs Part A and Part B, or Medicare Advantage, for the 12 months that end the day before. During the stay Part A or Medicare Advantage is enough. Enrollment is read to the day.
- The report lists no COVID-19 exclusion in its cohort or outcome. It notes that rules which left out stays and events with COVID-19 still applied while the measure was being developed, on data from 2022. This package has none, so its results for 2022 can differ from those in the report.
- A patient who died 1 to 30 days after discharge is kept without 30 days of enrollment. The date of death is Patient.deceasedDateTime or, without it, the discharge date of an inpatient claim with a status that means died.
- When a hospital bills a readmission as two stays, the second from the day the first ended, each is read alone. The days of an unplanned first bill count, and the days of a second bill with a planned procedure do not. The report joins such stays only for the index admission. The R pack for the other conditions applies the planned readmission algorithm to each claim.

## Data needed

- ExplanationOfBenefit for inpatient hospital claims, in the CARIN Blue Button shape: type, subType, billablePeriod, diagnosis with principal type, procedure, item.revenue, and supportingInfo for the admission period and discharge status
- ExplanationOfBenefit for outpatient hospital claims: item with revenue, productOrService, servicedDate and quantity
- ExplanationOfBenefit for professional claims: item with productOrService, servicedDate and locationCodeableConcept (place of service)
- The CMS certification number of the hospital, on ExplanationOfBenefit.provider.identifier or on the Organization it points to, with system http://terminology.hl7.org/NamingSystem/CCN
- Coverage for each part of Medicare, with the part (Part A, Part B or Part C) in class.value and the dates in period
- Patient.birthDate and Patient.deceasedDateTime

## Terminology

The logic names codes directly and uses no value set.

## Run it

`pnpm oq test` on this directory translates `cql/DiabetesExcessDays.cql` and runs the 111 synthetic
cases in `tests/`. See [Running measures](../../../docs/running-measures.md).

## Known Limitations

- The result is unadjusted. It must not be used to compare hospitals, because patients differ between them.
- CMS also takes into account how many of the 30 days each patient was alive. This package does not: it gives the days in acute care and not the days at risk.
- Stays in Veterans Affairs hospitals are not in Medicare claims, so they are left out.
- The codes for revenue, discharge status and type of bill belong to the National Uniform Billing Committee and could not be looked up on a public terminology server. The revenue codes were compared with the lists that CMS publishes.
- The engine that pnpm oq test uses, fqm-execution, leaves out an observation of 0 days. An average taken from its output is therefore over the stays with at least one day, and is too high. Average over all index stays instead.
- Revenue code 0762 and code G0378 are read as billed in hours. A hospital that bills days in the units would be counted too low.
- The planned readmission rules use the 2026 code lists. The report used the 2024 lists.
- The report names clinical category 50 and publishes no code list. The codes here are that category in the CMS map for 2026. Codes that were added or retired in other years need the map for that year.
- The report was written for development data, discharges in 2022 and 2023. CMS has not published yearly code files for this measure, so check for them before using another period.
- The CMS Measures Inventory entry of 12/14/2026 says that this measure is not on Care Compare, so there may be no published hospital results to compare with.
- Medicare Advantage stays and visits are counted only when the plan's claims are in the data.

## Provenance

Original CQL and synthetic test cases. The measure definition comes from:

- [Excess Days in Acute Care After Hospitalization for Diabetes, measure methodology report](https://qualitynet.cms.gov/files/6afdc68e1f79dd380514e01e?filename=EDAC_After_Hospitalization_Diabetes.pdf), March 2026, retrieved 2026-12-31
- [2026 CCS to ICD-10 map for the EDAC measures](https://qualitynet.cms.gov/files/69fdfce9cc117044f745860b?filename=2026_CCS_ICD10_Map.xlsx), 2026, retrieved 2026-12-31
- [2025 Condition-Specific Excess Days in Acute Care Measures Updates and Specifications Report (AMI, HF, Pneumonia)](https://qualitynet.cms.gov/files/6826495a662c6b68b52c49ba?filename=2025_EDAC_AUS_Report_.pdf), 2025, retrieved 2026-12-31. Read for the rehabilitation and psychiatric care rules, which the diabetes report does not repeat.
- [2026 EDAC R Pack](https://qualitynet.cms.gov/files/6a835e21019f38352002f5bf?filename=2026-EDAC-RPack.zip), 2026, retrieved 2026-12-31. For the AMI, heart failure and pneumonia measures. Read to settle points the diabetes report leaves open. No code was copied.
