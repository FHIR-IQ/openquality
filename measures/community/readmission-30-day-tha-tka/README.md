# Unplanned Readmission Within 30 Days of Elective Total Hip or Knee Replacement

> Draft written by AI agents from the public specification named below, and reviewed by AI agents.
> No clinician and no measure steward has reviewed it. Do not use it for reporting or for care.

## Intent

The share of hospital stays with an elective first-time total hip or knee replacement, for people aged 65 and over with Medicare, that are followed by an unplanned admission to an acute care hospital for any reason within 30 days.

CMS programs that list this measure: Hospital Readmissions Reduction Program, Care Compare. CMS Measures Inventory Tool (CMIT) measure ID 00349. Steward: Centers for Medicare & Medicaid Services.
The steward did not write, review or endorse this package.

### Why it is measured

These operations are chosen and planned ahead, so a return to the hospital is often a complication that better preparation, surgery or follow-up can prevent. CMS counted readmissions after 5.8 percent of these stays from July 2023 to June 2025.

### What this package computes

The unadjusted patient-level part of the measure: which stays are index stays, which are excluded, and which are followed by an unplanned readmission. The rate it gives is an observed, unadjusted rate. CMS publishes a risk-standardized rate, which comes from a statistical model fitted to every hospital in the country, and this package does not compute it. Never present the result as the CMS measure rate.

## How the specification was read

- The unit counted is the hospital stay, and one ExplanationOfBenefit stands for each stay. A patient can have several.
- Elective is not read from the claim. As in the report, a replacement counts as elective and primary when the claim lists no fracture of the pelvis or legs, no partial replacement, no revision, resurfacing or removal of an implant, and has no mechanical complication or bone tumor as its principal diagnosis.
- A fracture around an implant as a secondary diagnosis removes the stay only when its present on admission indicator is Y. A missing indicator is not taken as Y. The codes that the CMS file marks as not needing the indicator always count.
- A transfer is an admission to a different acute care hospital on the day of discharge or the day after. A stay transferred out is not in the initial population, and a stay transferred in is an exclusion, as the report places them.
- The hospital that received the patient can bill a second stay with the same principal ICD-10-CM code from the day its first one ended. A replacement on that second stay is part of the transfer, so the stay is excluded. The report does not discuss such stays.
- More than two replacement codes means more than two procedure entries from table 1, as the report words it, so a code written twice on one claim counts twice. The R pack counts at most two for the hips and two for the knees and adds them, so it removes a stay only when both kinds of joint are involved. This package therefore excludes some stays that the R pack keeps, such as one with three knee entries. A code that a later claim of the same stay repeats is not counted again.
- The 30 days that keep a stay from being an index stay run from the last index stay that was kept, and stays removed by another exclusion do not count. This follows the R pack.
- A planned second replacement within 30 days is not a readmission of the first stay, because replacement of a joint is on the list of potentially planned procedures. It is not an index stay either.
- When the same hospital bills a second stay from the day the first one ends, with the same principal diagnosis and a replacement of the same kind of joint, the two are one admission. The report does not mention it, and this follows the R pack. The first claim stands for it: its procedures, diagnoses, age and prior enrollment are read. Discharge status, transfer out and follow-up are taken at the end of the last claim, and so is the place in the period.
- For such an admission a transfer in is read at the first claim. The R pack reads it from the transfer flags of the last claim.
- An admission to the same hospital on the day of discharge with the same first procedure is not a readmission, whatever the diagnosis. This comes from the R pack.
- Acute care hospitals are recognized by the CMS certification number, short-term hospitals (last four digits 0001 to 0879) and critical access hospitals (1300 to 1399). A claim with no such number is not counted, because the claim type alone also covers psychiatric, rehabilitation and long-term care hospitals.
- Claims from one hospital with the same admission date are one stay, and the one with the latest discharge date stands for it. The exception is a claim that begins and ends on that date with a discharge status other than 30 (still a patient). It is a stay of its own, so a longer claim from the same day is a new admission.
- A stay billed in parts is read as a whole. Procedures, fractures and their present on admission indicators come from all its claims, because a later claim need not repeat them. The principal diagnosis, which decides about mechanical complications and tumors, and the discharge status come from the claim that ends the stay. The first day of care is the earliest first day or admission date on any of them, because the first day on a later claim is only the start of that bill.
- Discharged alive is read from the discharge status of the last claim. A stay with no status, or with 30 (still a patient), is not taken as discharged alive, and 20, 40, 41 and 42 count as died. The report does not name the codes. The R pack takes only 20 as a death, so it keeps a stay with status 30, 40, 41 or 42. A missing status drops out there too.
- Days to readmission run from the discharge date to the first day of care at the next hospital, as the report says. That day can be up to three days before the admission.
- When two admissions after discharge have the same first day of care, the one that ended first is taken as the first readmission. The report does not say which one counts.
- The R pack leaves out an admission on the day of discharge or the day after when the discharge status is 62 (rehabilitation), or is 65 (psychiatric care) and the principal diagnosis begins with F. The report does not mention it. This package follows the R pack.
- Before admission the patient needs Part A and Part B, or Medicare Advantage, for the 12 months that end the day before. During the stay Part A or Medicare Advantage is enough. Enrollment is read to the day.
- A patient who died 1 to 30 days after discharge is kept without 30 days of enrollment. The date of death is Patient.deceasedDateTime or, without it, the discharge date of an inpatient claim with a status that means died.
- The 6,654 codes for fractures of the pelvis and legs are written as the shortest beginnings of codes that select the same codes. They were computed by a script against every ICD-10-CM code in the 2026 CMS category map, and the finished list was compared with the CMS file.
- When a hospital bills a readmission as two stays, the second from the day the first ended, each is read alone. The first decides whether the readmission was planned, so a planned procedure that is only on the second does not make it planned. The R pack does the same: it joins such stays only for the index admission, and applies the planned readmission algorithm to each later claim.

## Data needed

- ExplanationOfBenefit for inpatient hospital claims, in the CARIN Blue Button shape: type, subType, billablePeriod, diagnosis with principal type and the present on admission indicator, procedure, and supportingInfo for the admission period and discharge status
- The CMS certification number of the hospital, on ExplanationOfBenefit.provider.identifier or on the Organization it points to, with system http://terminology.hl7.org/NamingSystem/CCN
- Coverage for each part of Medicare, with the part (Part A, Part B or Part C) in class.value and the dates in period
- Patient.birthDate and Patient.deceasedDateTime

## Terminology

The logic names codes directly and uses no value set.

## Run it

`pnpm oq test` on this directory translates `cql/HipKneeReplacementReadmission30Day.cql` and runs the 120 synthetic
cases in `tests/`. See [Running measures](../../../docs/running-measures.md).

## Known Limitations

- The result is unadjusted. It must not be used to compare hospitals, because patients differ between them.
- Stays in Veterans Affairs hospitals are part of the CMS measure and are not in Medicare claims, so they are left out.
- Only inpatient stays count. Many replacements are done as outpatient surgery, and neither the CMS measure nor this package sees them.
- CMS removes stays with a rehabilitation revenue code. The specification does not list those codes, so this package recognizes a rehabilitation stay only by the certification number or by discharge status 62.
- CMS removes stays whose dates overlap those of another stay, and does not say which of the two goes. This package removes neither, so its counts differ for those patients.
- Two claims from one hospital that both begin and end on the same day count as one stay, because the claims do not say which came first. The one whose id sorts last stands for the stay.
- The cohort is the one for public reporting, with Medicare Advantage stays. For fiscal year 2027 the Hospital Readmissions Reduction Program still calculates payments from fee-for-service data only. This package does not separate the two, so its result does not describe the payment calculation.
- Medicare Advantage stays are included, as in the 2026 report, but only when the plan's inpatient claims are in the data. The entry in the CMS measures inventory dated September 2025 still describes fee-for-service patients only.
- A diagnosis code that is not in the 2026 CMS category map is matched by its beginning in the list of fractures. The code lists are those of the 2026 specification, for discharges from July 2023 to June 2025, and later years need the later lists.
- The terminology server does not hold the discharge status, bill type, revenue or CARIN Blue Button codes, so check-codes could not look them up. The R pack uses discharge statuses 07, 20, 62 and 65 with the meaning they have here. The other values come from the shared library and the claim layout.

## Provenance

Original CQL and synthetic test cases. The measure definition comes from:

- [2026 Procedure-Specific Readmission Measures Updates and Specifications Report (CABG, THA/TKA)](https://qualitynet.cms.gov/files/6a0378c2b58870567d20a896?filename=2026_PSR_AUS_Report.pdf), April 2026, THA/TKA version 15.0, retrieved 2026-12-31
- [2026 THA/TKA Readmission Measure Code Specifications](https://qualitynet.cms.gov/files/6a03791e0bc8b455c239e472?filename=2026_THATKA_Readmission_v0.1.xlsx), 2026, v0.1, retrieved 2026-12-31
- [2026 Readmission R Pack](https://qualitynet.cms.gov/files/6aa1756b8f3395fafef8bd80?filename=2026-Readmission-RPack.zip), 2026, retrieved 2026-12-31. Read to settle points the report leaves open. No code was copied.
