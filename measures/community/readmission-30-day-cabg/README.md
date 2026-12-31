# Unplanned Readmission Within 30 Days of Isolated Coronary Artery Bypass Surgery

> Draft written by AI agents from the public specification named below, and reviewed by AI agents.
> No clinician and no measure steward has reviewed it. Do not use it for reporting or for care.

## Intent

The share of hospital stays with isolated coronary artery bypass graft (CABG) surgery, for people aged 65 and over with Medicare, that are followed by an unplanned admission to an acute care hospital for any reason within 30 days.

CMS programs that list this measure: Hospital Readmissions Reduction Program, Care Compare. CMS Measures Inventory Tool (CMIT) measure ID 00337. Steward: Centers for Medicare & Medicaid Services.
The steward did not write, review or endorse this package.

### Why it is measured

A return to the hospital soon after heart surgery can follow a complication of the operation or a weak handover to care at home. CMS reports the measure so that hospitals look at the surgery, the discharge and the follow-up together.

### What this package computes

The unadjusted patient-level part of the measure: which stays are index stays, which are excluded, and which are followed by an unplanned readmission. The rate it gives is an observed, unadjusted rate. CMS publishes a risk-standardized rate, which comes from a statistical model fitted to every hospital in the country, and this package does not compute it. Never present the result as the CMS measure rate.

## How the specification was read

- The unit counted is the hospital stay with the surgery, and one ExplanationOfBenefit stands for each stay.
- A transfer is an admission to a different acute care hospital on the day of discharge or the day after. Unlike the CMS measures for medical conditions, this one keeps stays that were transferred in or out. The first hospital that did isolated bypass surgery has the index stay, and a transfer is never a readmission.
- After a transfer, the 30 days, the discharge status, the 30 days of enrollment and death after discharge are all taken from the last stay in the chain of transfers. Age and prior enrollment are taken at the admission for surgery. The report states this for the 30 days, and the R pack does it for the others.
- The surgery stay must itself end in the period. The later stays of its chain are followed past the end of the period. The R pack first drops every stay discharged outside the period, so for a patient moved to a second hospital at the very end it counts the 30 days from the surgery stay.
- When the same hospital bills a second stay with isolated bypass surgery from the day the first one ends, the two are one admission. As in the R pack, the first claim stands for it, and its discharge date places it in the period.
- Isolated means that no procedure of table 2 is on any claim of the same stay. Procedures in the hospital before or after a transfer do not matter, as in the R pack.
- Each patient has one index stay at most: the first in the period that no other exclusion removes. The report says only that later bypass surgery in the period is excluded. The R pack chooses the first among the stays that remain, so a stay removed for another reason does not block a later one.
- The R pack keeps the first stay of each transfer chain in its input file and then asks whether that stay had the surgery. CMS does not publish the file, so it is not clear what happens there to a patient who was transferred in for surgery. This package follows the report, which counts that stay.
- When a chain holds surgery stays at two hospitals, the second is left out of the initial population. It is not counted as an exclusion.
- Acute care hospitals are recognized by the CMS certification number, short-term hospitals (last four digits 0001 to 0879) and critical access hospitals (1300 to 1399). A claim with no such number is not counted, because the claim type alone also covers psychiatric, rehabilitation and long-term care hospitals.
- Claims from one hospital with the same admission date are one stay, and the one with the latest discharge date stands for it. The exception is a claim that begins and ends on that date with a discharge status other than 30 (still a patient). It is a stay of its own, so a longer claim from the same day is a new admission.
- A stay billed in parts is read as a whole. Procedures come from all its claims, because a later claim need not repeat them. The principal diagnosis and the discharge status come from the claim that ends the stay. The first day of care is the earliest first day or admission date on any of them, because the first day on a later claim is only the start of that bill.
- Discharged alive is read from the discharge status of the last claim. A stay with no status, or with 30 (still a patient), is not taken as discharged alive, and 20, 40, 41 and 42 count as died. The report does not name the codes. The R pack takes only 20 as a death, so it keeps a stay with status 30, 40, 41 or 42. A missing status drops out there too.
- Days to readmission run from the discharge date to the first day of care at the next hospital, as the report says. That day can be up to three days before the admission.
- When two admissions after discharge have the same first day of care, the one that ended first is taken as the first readmission. The report does not say which one counts.
- The R pack leaves out an admission on the day of discharge or the day after when the discharge status is 62 (rehabilitation), or is 65 (psychiatric care) and the principal diagnosis begins with F. The report does not mention it. This package follows the R pack.
- Before admission the patient needs Part A and Part B, or Medicare Advantage, for the 12 months that end the day before. During the stay Part A or Medicare Advantage is enough. Enrollment is read to the day.
- A patient who died 1 to 30 days after discharge is kept without 30 days of enrollment. The date of death is Patient.deceasedDateTime or, without it, the discharge date of an inpatient claim with a status that means died.
- The 5,086 codes of table 2 are written as the shortest beginnings of codes that select the same codes. They were computed by a script against every ICD-10-PCS code in the 2026 CMS category map, and the finished list was compared with the CMS file.
- When a hospital bills a readmission as two stays, the second from the day the first ended, each is read alone. The first decides whether the readmission was planned, so a planned procedure that is only on the second does not make it planned. The R pack does the same: it joins such stays only for the index admission, and applies the planned readmission algorithm to each later claim.

## Data needed

- ExplanationOfBenefit for inpatient hospital claims, in the CARIN Blue Button shape: type, subType, billablePeriod, diagnosis with principal type, procedure, and supportingInfo for the admission period and discharge status
- The CMS certification number of the hospital, on ExplanationOfBenefit.provider.identifier or on the Organization it points to, with system http://terminology.hl7.org/NamingSystem/CCN
- Coverage for each part of Medicare, with the part (Part A, Part B or Part C) in class.value and the dates in period
- Patient.birthDate and Patient.deceasedDateTime

## Terminology

The logic names codes directly and uses no value set.

## Run it

`pnpm oq test` on this directory translates `cql/BypassSurgeryReadmission30Day.cql` and runs the 92 synthetic
cases in `tests/`. See [Running measures](../../../docs/running-measures.md).

## Known Limitations

- The result is unadjusted. It must not be used to compare hospitals, because patients differ between them.
- CMS removes stays with a rehabilitation revenue code. The specification does not list those codes, so this package recognizes a rehabilitation stay only by the certification number or by discharge status 62.
- CMS removes stays whose dates overlap those of another stay, and does not say which of the two goes. This package removes neither, so its counts differ for those patients.
- Two claims from one hospital that both begin and end on the same day count as one stay, because the claims do not say which came first. The one whose id sorts last stands for the stay.
- The cohort is the one for public reporting, with Medicare Advantage stays. For fiscal year 2027 the Hospital Readmissions Reduction Program still calculates payments from fee-for-service data only. This package does not separate the two, so its result does not describe the payment calculation.
- Medicare Advantage stays are included, as in the 2026 report, but only when the plan's inpatient claims are in the data. The entry in the CMS measures inventory dated September 2025 still describes fee-for-service patients only.
- A procedure code that is not in the 2026 CMS category map is matched by its beginning in the list of other major procedures. The code lists are those of the 2026 specification, for discharges from July 2023 to June 2025, and later years need the later lists.
- The terminology server does not hold the discharge status, bill type, revenue or CARIN Blue Button codes, so check-codes could not look them up. The R pack uses discharge statuses 07, 20, 62 and 65 with the meaning they have here. The other values come from the shared library and the claim layout.

## Provenance

Original CQL and synthetic test cases. The measure definition comes from:

- [2026 Procedure-Specific Readmission Measures Updates and Specifications Report (CABG, THA/TKA)](https://qualitynet.cms.gov/files/6a0378c2b58870567d20a896?filename=2026_PSR_AUS_Report.pdf), April 2026, CABG version 13.0, retrieved 2026-12-31
- [2026 CABG Readmission Measure Code Specifications](https://qualitynet.cms.gov/files/6a0378f70bc8b455c239e424?filename=2026_CABG_Readmission_v0.1.xlsx), 2026, v0.1, retrieved 2026-12-31
- [2026 Readmission R Pack](https://qualitynet.cms.gov/files/6aa1756b8f3395fafef8bd80?filename=2026-Readmission-RPack.zip), 2026, retrieved 2026-12-31. Read to settle points the report leaves open. No code was copied.
