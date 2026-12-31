# Days in Acute Care Within 30 Days of a Heart Failure Hospitalization

> Draft written by AI agents from the public specification named below, and reviewed by AI agents.
> No clinician and no measure steward has reviewed it. Do not use it for reporting or for care.

## Intent

The number of days that people aged 65 and over with fee-for-service Medicare spend in acute care within 30 days of leaving the hospital after a stay for heart failure. Unplanned readmissions, observation stays and emergency department visits all count.

CMS programs that list this measure: Hospital Inpatient Quality Reporting. CMS Measures Inventory Tool (CMIT) measure ID 00248. Steward: Centers for Medicare & Medicaid Services.
The steward did not write, review or endorse this package.

### Why it is measured

A readmission rate misses patients who come back to the emergency department or are kept under observation, and it treats a short return like a long one. Days in acute care show more of what happens to people after a stay for heart failure, and much of it can be influenced by discharge planning, clear instructions and early follow-up.

### What this package computes

The observed, unadjusted, patient-level part of the measure: which stays are index stays, which are excluded, and how many days each patient spent in acute care within 30 days of discharge. The average it gives is an observed average. CMS publishes excess days for each hospital, which is the difference between predicted and expected days per 100 discharges from a statistical model fitted to every hospital in the country. This package does not compute it. Never present the result as the CMS measure rate.

## How the specification was read

- The unit counted is the hospital stay, and one ExplanationOfBenefit stands for each stay. A patient can have several.
- Acute care hospitals are recognized by the CMS certification number, short-term hospitals (last four digits 0001 to 0879) and critical access hospitals (1300 to 1399). A claim with no such number is not counted, because the claim type alone also covers psychiatric, rehabilitation and long-term care hospitals.
- The outcome is a number of whole days. The first group gives it for each stay. The other groups count index stays with any day, with seven or more days, and with each kind of event. They are there so that the days can be tested, and CMS does not define them.
- The cohort is the 26 principal diagnosis codes of the 2026 list, which include hypertensive heart disease with heart failure.
- A stay is excluded when a heart transplant or assist device procedure is on it or on any claim that ended in the 12 months before admission, up to the day before. A heart transplant complication excludes it as a secondary diagnosis of the stay, or in any position on an earlier claim.
- The same exclusion looks at every claim of the admission when the hospital billed it in more than one, and at an acute care stay that ended on the day the admission began. The R pack adds the earlier hospitals of a transfer in the same way. The report does not mention these cases.
- The 30 days run from the day of discharge, day 0, through day 30, so up to 31 calendar days can count. The R pack for the AMI, heart failure and pneumonia measures counts them this way.
- An unplanned readmission counts from the admission date to the day before discharge, and a stay of a single day counts as 1. The part after day 30, or after death, does not count.
- Events that fall on the same day count that day once. Every unplanned readmission counts, also one that follows a planned readmission.
- Hospital observation is a claim line with HCPCS code G0378 or revenue code 0762. Either one is enough, as in the R pack.
- Physician claims count as observation when no hospital observation claim has dates within one day of them. The codes depend on the service date, before or from January 1, 2023, and from then on the place of service must be 19 or 22, as the code list says. The R pack does not show the check of the place of service.
- An emergency visit is one day, the day it began, also when it went on past midnight, as the 2025 report says. The 2026 R pack counts every date with an emergency line, which would make such a visit 2 days. This package follows the report.
- Emergency lines on dates that follow each other, on one claim, are one visit. Lines on other dates are separate visits. A line that is also an observation line is observation.
- Observation hours are the units on the claim line. They are divided by 24 and rounded up, and the days start at the line date. A line without units is read as 1 day, because the specification does not cover it. A line with 0 units adds nothing, as in the R pack.
- The days of a readmission start at the admission date. Emergency or observation care on the same claim in the days before it adds no days, because the claim does not show it as a separate event.
- An admission is not a readmission when the discharge status was 62 (rehabilitation) and it began that day or the next, when the status was 65 (psychiatric care) and it began that day or the next with a principal diagnosis that starts with F, or when it has revenue code 0024, 0118, 0128, 0138, 0148 or 0158. The report lists these rules and codes.
- A stay cannot be an index stay within 30 days of the discharge from an index stay. The R pack shows that the 30 days run from the last index stay that was kept, and that stays removed by another exclusion do not count. This package does the same.
- When the same hospital bills a second heart failure stay from the day the first one ends, the two are one admission. Age, prior enrollment and the 30 days since an earlier index stay are taken at the first day of the first claim, and discharge status and follow-up at the end of the last claim, which is the one counted.
- A heart failure stay in the same hospital that begins the day after discharge is a readmission, also when its claim starts on the day of discharge. The report joins only admissions on the same day.
- Only fee-for-service patients count: Part A and Part B for the 12 months that end the day before admission, Part A during the stay, and Part A and Part B for 30 days after discharge. A day in Part C is not a fee-for-service day, even when the data also show Part A and Part B, because members of Medicare Advantage plans keep both. Enrollment is read to the day.
- The CMS Measures Inventory entry says that Medicare Advantage counts for enrollment before and during the stay. The report and the R pack include fee-for-service patients only, and this package follows them.
- The 2025 report leaves out stays and events with COVID-19. CMS removed those rules for 2026, so this package has none.
- A patient who died 1 to 30 days after discharge is kept without 30 days of enrollment. The date of death is Patient.deceasedDateTime or, without it, the discharge date of an inpatient claim with a status that means died.
- When a hospital bills a readmission as two stays, the second from the day the first ended, each is read alone. The days of an unplanned first bill count, and the days of a second bill with a planned procedure do not. The R pack does the same: it joins such stays only for the index admission, and applies the planned readmission algorithm to each later claim.

## Data needed

- ExplanationOfBenefit for inpatient hospital claims, in the CARIN Blue Button shape: type, subType, billablePeriod, diagnosis with principal type, procedure, item.revenue, and supportingInfo for the admission period and discharge status
- ExplanationOfBenefit for outpatient hospital claims: item with revenue, productOrService, servicedDate and quantity
- ExplanationOfBenefit for professional claims: item with productOrService, servicedDate and locationCodeableConcept (place of service)
- The CMS certification number of the hospital, on ExplanationOfBenefit.provider.identifier or on the Organization it points to, with system http://terminology.hl7.org/NamingSystem/CCN
- Coverage for each part of Medicare, with the part (Part A, Part B or Part C) in class.value and the dates in period
- Patient.birthDate and Patient.deceasedDateTime
- All claims with diagnoses or procedures from the 12 months before admission, for the heart transplant and assist device exclusion

## Terminology

The logic names codes directly and uses no value set.

## Run it

`pnpm oq test` on this directory translates `cql/HeartFailureExcessDays.cql` and runs the 134 synthetic
cases in `tests/`. See [Running measures](../../../docs/running-measures.md).

## Known Limitations

- The result is unadjusted. It must not be used to compare hospitals, because patients differ between them.
- CMS also takes into account how many of the 30 days each patient was alive. This package does not: it gives the days in acute care and not the days at risk.
- Stays in Veterans Affairs hospitals are part of the CMS measure and are not in Medicare claims, so they are left out. So is emergency and observation care there.
- The codes for revenue, discharge status and type of bill belong to the National Uniform Billing Committee and could not be looked up on a public terminology server. The revenue codes were compared with the lists that CMS publishes.
- The engine that pnpm oq test uses, fqm-execution, leaves out an observation of 0 days. An average taken from its output is therefore over the stays with at least one day, and is too high. Average over all index stays instead.
- Revenue code 0762 and code G0378 are read as billed in hours. A hospital that bills days in the units would be counted too low.
- The code lists are those of the 2026 specification, for discharges from July 2022 to June 2025. Later years need the later lists.
- CMS has not published a 2026 report for this measure. The logic is the 2025 report with the changes that the 2026 questions and answers, code list and R pack show, so a change that none of them mentions would be missed.

## Provenance

Original CQL and synthetic test cases. The measure definition comes from:

- [2025 Condition-Specific Excess Days in Acute Care Measures Updates and Specifications Report (AMI, HF, Pneumonia)](https://qualitynet.cms.gov/files/6826495a662c6b68b52c49ba?filename=2025_EDAC_AUS_Report_.pdf), 2025, retrieved 2026-12-31. The latest report CMS has published for these measures. The 2026 changes to it are in the 2026 questions and answers.
- [2026 HF EDAC Measure Code Specifications](https://qualitynet.cms.gov/files/69fa3398cc117044f7429d9b?filename=2026_HF_EDAC_v0.1.xlsx), 2026, v0.1, retrieved 2026-12-31
- [2026 Claims-Based Measures Frequently Asked Questions](https://qualitynet.cms.gov/files/69c59e5d4110de9e75d8df9e?filename=2026_CBM_FAQ.pdf), 2026, retrieved 2026-12-31
- [2026 EDAC R Pack](https://qualitynet.cms.gov/files/6a835e21019f38352002f5bf?filename=2026-EDAC-RPack.zip), 2026, retrieved 2026-12-31. Read to settle points the reports leave open. No code was copied.
