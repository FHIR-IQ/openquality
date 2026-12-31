# AcuteCareReturnDays

> Draft written by AI agents from the public specifications named below, and reviewed by AI agents.
> No clinician and no measure steward has reviewed it. Do not use it for reporting or for care.

## Intent

Shared CQL for what happens in a hospital without a planned admission after a patient goes home: emergency department
visits, observation stays, and unplanned readmissions, counted in days. The CMS measures of excess days in acute care
(EDAC) use it. The functions for emergency visits and observation stays take any interval of dates, so other measures
from Medicare claims can use them too.

It reads `ExplanationOfBenefit` in the shape of the [CARIN Blue Button](http://hl7.org/fhir/us/carin-bb/) profiles.

## What it decides

For any interval of dates (`window`):

- **`Emergency Visits`** gives the outpatient hospital claims with an emergency visit that began in the window: a line
  with revenue code 0450, 0451, 0452, 0456, 0459 or 0981. `Emergency Visit Periods` gives the visits on one claim. Lines
  on dates that follow each other are one visit, and lines on other dates are separate visits. A visit that ended in admission to the same hospital is billed on the inpatient
  claim, so it is not in the result.
- **`Treat-And-Release Emergency Visits`** leaves out the visits that went on to observation on the same claim. It does
  not look for an admission to another hospital.
- **`Observation Stays`** gives the outpatient hospital claims with observation that began in the window: a line with
  HCPCS code G0378 or revenue code 0762. `Observation Periods` gives the days of one claim. The units on the line are
  hours, divided by 24 and rounded up. A line without units is one day, and a line with 0 units is none.
- **`Physician Observation Days`** gives the days on which a physician billed observation and no hospital claim for
  observation has dates within one day of the physician claim.
- **`Number Of Days`** counts calendar days. A day in two periods counts once.

For a hospital stay:

- **`Days In Acute Care`** counts the days from discharge (day 0) through day 30. `edition` selects the rules of a
  measure:

| | `condition-specific` (AMI, heart failure, pneumonia) | `diabetes` |
|---|---|---|
| Last day of a readmission | The day before discharge | The day of discharge |
| Events that overlap | Every calendar day once | Only the most severe event: readmission, then observation, then emergency visit |
| Physician codes for observation | By service date, before or from January 1, 2023, and from then with place of service 19 or 22 | One list for all dates, any place of service |

  An emergency visit is one day, the day it began, also when it went on past midnight. Both CMS reports say so. The CMS
  R pack instead counts every date that has an emergency line.
- **`Unplanned Readmissions`** uses the planned readmission rules of PlannedReadmission, and also leaves out stays with
  a revenue code for rehabilitation (0024, 0118, 0128, 0138, 0148, 0158). When a hospital bills one readmission as two
  stays, the second from the day the first ended, each is read alone, as in the R pack for AMI, heart failure and
  pneumonia. The first can be unplanned and the second planned.
- **`First Day`**, **`Continues In A Second Claim`** and **`Without Stays Within 30 Days Of An Index Stay`** choose
  index stays when a hospital bills one admission in several claims. They take the list of stays for the condition.
- **`Was Fee-For-Service Before And During`** and **`Was Fee-For-Service Or Died After Discharge`** do not count a day
  in Medicare Advantage (Part C), even when Part A and Part B are also in the data.

## Known Limitations

- Two separate emergency visits on dates that follow each other count as one when one claim holds both.
- A physician claim is compared with hospital claims one claim at a time. The CMS R pack also drops the other physician
  claims of the same date, so the two can differ when a patient has several physician claims for one date.
- Revenue codes, place of service codes and CPT codes are used as code values only. Revenue codes belong to the National
  Uniform Billing Committee, and CPT codes to the American Medical Association.
- Units on observation lines are taken as hours. A hospital that bills days would be counted too low.
- Care in Veterans Affairs hospitals has no Medicare claims.
- The planned readmission lists are those for 2026.

## Provenance

Original CQL. The rules come from CMS files retrieved 2026-12-31. No code was copied from the R pack.

- [2025 condition-specific EDAC report](https://qualitynet.cms.gov/files/6826495a662c6b68b52c49ba?filename=2025_EDAC_AUS_Report_.pdf), the latest published
- [2026 AMI EDAC code specifications](https://qualitynet.cms.gov/files/69fa3363d96ed8d8d2c0a70f?filename=2026_AMI_EDAC_v0.1.xlsx), table 5, and the same table in the files for heart failure and pneumonia
- [2026 questions and answers on the claims-based measures](https://qualitynet.cms.gov/files/69c59e5d4110de9e75d8df9e?filename=2026_CBM_FAQ.pdf)
- [2026 EDAC R pack](https://qualitynet.cms.gov/files/6a835e21019f38352002f5bf?filename=2026-EDAC-RPack.zip)
- [Report on excess days in acute care after hospitalization for diabetes](https://qualitynet.cms.gov/files/6afdc68e1f79dd380514e01e?filename=EDAC_After_Hospitalization_Diabetes.pdf), March 2026
