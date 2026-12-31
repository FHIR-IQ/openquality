# Complications After Elective Total Hip or Knee Replacement (MIPS)

> Draft written by AI agents from the public specification named below, and reviewed by AI agents.
> No clinician and no measure steward has reviewed it. Do not use it for reporting or for care.

## Intent

The share of hospital stays with an elective first-time total hip or knee replacement, for people aged 65 and over in fee-for-service Medicare, that are followed by death within 30 days or by a serious complication within 7, 30 or 90 days. In MIPS the result belongs to the surgeon and the surgeon's group.

CMS programs that list this measure: MIPS. CMS Measures Inventory Tool (CMIT) measure ID 00665. Steward: Centers for Medicare & Medicaid Services.
The steward did not write, review or endorse this package.

### Why it is measured

Complications after these operations are uncommon but can do lasting harm and add to the cost of care. CMS uses the hospital measure's definition for clinicians, so that surgeons and hospitals are measured on the same events.

### What this package computes

The unadjusted patient-level part of the measure: which stays are index stays, which are excluded, and which are followed by a complication. The rate it gives is an observed, unadjusted rate. It does not assign a stay to a surgeon or a group, and it does not leave out stays that CMS cannot assign. The 2018 draft methodology and the hospital measure draw one stay at random for each patient and year. The 2026 form does not mention a draw. This package takes the first stay of the year. CMS scores clinicians on a risk-standardized rate from a national statistical model, and this package does not compute it. Never present the result as the CMS measure rate.

## How the specification was read

- The form counts index admissions from October 1, 2023 to September 30, 2026. This package reads that as the admission date. The hospital measure goes by discharge date, so a stay across the first or last day could be placed differently.
- The unit counted is the hospital stay, and one ExplanationOfBenefit stands for each stay. A patient can have several.
- Elective is not read from the claim. A replacement counts as elective and primary when the claim lists no fracture of the pelvis or legs, no partial replacement, no revision, resurfacing or removal of an implant, and has no mechanical complication or listed cancer as its principal diagnosis.
- A fracture around an implant as a secondary diagnosis removes the stay only when its present on admission indicator is Y. With the indicator N it is a complication. Without an indicator it is neither. The codes that the CMS file marks as not needing the indicator always remove the stay.
- More than two replacements means more than two procedure entries from table 1, so a code written twice counts twice. The R pack counts at most two hips and two knees, so it would keep three entries for the same kind of joint. The written specification has no such cap.
- The CMS sources differ on fractures. The measures inventory entry of April 2026 and the 2018 draft methodology leave out a stay only when the fracture is the principal diagnosis. The form gives no position. The 2026 code file marks the fracture codes for principal and secondary diagnoses, and the hospital report says the same. This package follows the code file, so a fracture as a secondary diagnosis also removes the stay.
- The form lists transfer from another hospital as an exclusion, so it is one here. The hospital measure keeps such stays out of the initial population instead.
- The hospital that received the patient can bill a second stay with the same principal ICD-10-CM code from the day its first one ended. A replacement on that second stay is part of the transfer, so the stay is excluded. The form does not discuss such stays.
- The form asks for Part A for 90 days after discharge, and in one place for 90 days after the admission. This package counts from the day of discharge. Part B is not needed after admission. A patient who died during the stay or within 90 days of its start is kept.
- Only fee-for-service patients count. Medicare Advantage enrollees still have Part A and Part B, so any day with Part C in the 12 months before, the stay or the 90 days after it means that the condition is not met.
- The form does not say how a patient with two operations is counted. The 2018 draft methodology and the hospital report draw one eligible stay at random for each patient and year. A random draw cannot be repeated, so this package takes the first eligible stay of each year by admission date. Years start on October 1. The other eligible stays are counted under Denominator Exclusions.
- The form does not mention COVID-19 and its code file lists no code for it, so later admissions with COVID-19 count like any other.
- The follow-up starts on the first day on the claim of the stay, and a later admission is placed by the first day on its own claim. The CMS questions and answers for 2026 say so for the hospital measure. For most stays it is the admission date.
- During the stay a complication counts only as a secondary diagnosis with the present on admission indicator N, as the CMS code file asks. A missing or unknown indicator does not count. The number of days does not matter.
- On a later admission a heart attack or pneumonia counts as the principal diagnosis, or as a secondary diagnosis with the indicator Y. The other complications count in any position. Bleeding and infection need a listed diagnosis and a listed procedure on the same claim.
- The R pack counts a complication on an admission that begins on the day of discharge even when the 7, 30 or 90 days have passed. The written specification asks that a later admission be within the days, and this package follows it.
- A later stay with a replacement and a principal diagnosis from the CMS list, such as arthritis of the other knee, is a planned second operation. The hospital report leaves out complications on that stay. The R pack also leaves out every admission after it, and does not treat a stay with a partial replacement, revision or removal as planned. This package follows the R pack on both. A death within 30 days of the start of the first stay still counts for the first stay, because the report counts a death wherever it happens and the R pack applies the rule only to later admissions.
- When one complication falls within the days of two index stays, it belongs to the later stay. The R pack counts a death for both. The hospital report makes no exception for death, so here a death also belongs to the later stay.
- The R pack leaves out an admission on the day of discharge or the day after when the discharge status is 62 (rehabilitation), or is 65 (psychiatric care) and the principal diagnosis begins with F. The documents do not mention it. This package follows the R pack.
- When the same hospital bills a second stay from the day the first one ends, with the same principal diagnosis and a replacement of the same kind of joint, the two are one admission. This comes from the R pack. The first claim gives the procedures, diagnoses, age and prior enrollment, and the last one the discharge. The R pack looks for complications during the stay on the first claim only. This package reads both, because the specification counts any complication during the stay.
- Acute care hospitals are recognized by the CMS certification number, short-term hospitals (last four digits 0001 to 0879) and critical access hospitals (1300 to 1399). A claim with no such number is not counted, because the claim type alone also covers psychiatric, rehabilitation and long-term care hospitals.
- Claims from one hospital with the same admission date are one stay, and the one with the latest discharge date stands for it. The exception is a claim that begins and ends on that date with a discharge status other than 30 (still a patient). It is a stay of its own, so a longer claim from the same day is a new admission.
- A claim with discharge status 30 does not show a finished stay, so it is not counted.
- The date of death is Patient.deceasedDateTime or, without it, the discharge date of an inpatient claim with a status that means died.
- The 6,654 codes for fractures of the pelvis and legs are written as the shortest beginnings of codes that select the same codes. They were computed by a script against every ICD-10-CM code in the 2026 CMS category map, and the finished list was compared with the CMS file.

## Data needed

- ExplanationOfBenefit for inpatient hospital claims, in the CARIN Blue Button shape: type, subType, billablePeriod, diagnosis with principal type and the present on admission indicator, procedure, and supportingInfo for the admission period and discharge status
- The CMS certification number of the hospital, on ExplanationOfBenefit.provider.identifier or on the Organization it points to, with system http://terminology.hl7.org/NamingSystem/CCN
- Coverage for each part of Medicare, with the part (Part A, Part B or Part C) in class.value and the dates in period
- Patient.birthDate and Patient.deceasedDateTime

## Terminology

The logic names codes directly and uses no value set.

## Run it

`pnpm oq test` on this directory translates `cql/HipKneeReplacementComplicationsMIPS.cql` and runs the 140 synthetic
cases in `tests/`. See [Running measures](../../../docs/running-measures.md).

## Known Limitations

- The result is unadjusted. It must not be used to compare clinicians, because patients differ between them.
- Stays are not assigned to a clinician. CMS looks for the surgeon who billed for the operation and then for the operator on the hospital claim, and excludes a stay when it finds neither. The form does not list the procedure codes for this. The 2018 draft does, but it may be out of date, so the package does not use it. The package keeps those stays and its denominator can be larger. A user must add the assignment.
- The first stay of a year is not a random one, so the counts here can differ from a random draw for patients with two operations in a year.
- Only inpatient stays count. Many replacements are done as outpatient surgery, and neither the CMS measure nor this package sees them. Complications treated without admission do not count either.
- CMS removes stays with a rehabilitation revenue code. The specification does not list those codes, so this package recognizes a rehabilitation stay only by the certification number or by discharge status 62.
- CMS removes stays whose dates overlap those of another stay, and does not say which of the two goes. This package removes neither. A later admission counts only when it begins on or after the day of discharge.
- When a hospital bills a stay in parts, only the claim with the latest discharge date is read. A diagnosis or procedure that is only on an earlier part is missed.
- A diagnosis code that is not in the 2026 CMS category map is matched by its beginning in the list of fractures. The code lists are those of the 2026 files, and other years need their own lists. T81.32XA, T81.32XD and T81.32XS are on the CMS list for older claims. The terminology server's current ICD-10-CM edition no longer has them.
- The terminology server does not hold the discharge status, bill type, revenue or CARIN Blue Button codes, so check-codes could not look them up. The R pack uses discharge statuses 07, 20, 62 and 65 with the meaning they have here. The other values come from the shared library and the claim layout.

## Provenance

Original CQL and synthetic test cases. The measure definition comes from:

- [2026 MIPS THA/TKA Complication Measure Information Form](https://qpp-cm-prod-content.s3.amazonaws.com/uploads/3556/2026-THATKA-Complications-Measure.zip), Performance year 2026, retrieved 2026-12-31
- [MIPS 2026 THA/TKA Complication Measure Code Specifications (in the same file)](https://qpp-cm-prod-content.s3.amazonaws.com/uploads/3556/2026-THATKA-Complications-Measure.zip), Performance year 2026, retrieved 2026-12-31
- [Clinician and Clinician Group Risk-Standardized Complication Rate Following Elective Primary THA and/or TKA: Measure Methodology Report for Public Comment](https://www.aahks.org/wp-content/uploads/2018/12/MIPS_THATKA_methodology_report_for_PC_v2.3-508.pdf), 2.3, 2018 draft, retrieved 2026-12-31. Read for points the form leaves open. The final report of 2019 was not found.
- [2025 Procedure-Specific Complication Measure Updates and Specifications Report (THA/TKA, hospital measure)](https://qualitynet.cms.gov/files/67ff9fa575ffca0f7fb8d06b?filename=2025_PSC_AUS_Report_v1.0.pdf), 2025, v1.0, retrieved 2026-12-31. The form names it as a reference. Read for points the form leaves open.
- [2026 Mortality and Complication R Pack (Hospital IQR)](https://qualitynet.cms.gov/files/6a836358019f38352002faf9?filename=2026-Mortality-Complication-IQR.zip), 2026, retrieved 2026-12-31. For the hospital measure. Read to settle points the documents leave open. No code was copied.
