# Unplanned Readmission Within 30 Days of a Pneumonia Hospitalization

> Draft written by AI agents from the public specification named below, and reviewed by AI agents.
> No clinician and no measure steward has reviewed it. Do not use it for reporting or for care.

## Intent

The share of hospital stays for pneumonia, for people aged 65 and over with Medicare, that are followed by an unplanned admission to an acute care hospital for any reason within 30 days of discharge.

CMS programs that list this measure: Hospital Readmissions Reduction Program, Care Compare. CMS Measures Inventory Tool (CMIT) measure ID 00568. Steward: Centers for Medicare & Medicaid Services.
The steward did not write, review or endorse this package.

### Why it is measured

Many readmissions after pneumonia follow problems that hospitals can influence, such as discharge planning, medicines, and early follow-up. CMS reports the measure to encourage better care across that change of setting.

### What this package computes

The unadjusted patient-level part of the measure: which stays are index stays, which are excluded, and which are followed by an unplanned readmission. The rate it gives is an observed, unadjusted rate. CMS publishes a risk-standardized rate, which comes from a statistical model fitted to every hospital in the country, and this package does not compute it. Never present the result as the CMS measure rate.

## How the specification was read

- The unit counted is the hospital stay, and one ExplanationOfBenefit stands for each stay. A patient can have several.
- Acute care hospitals are recognized by the CMS certification number, short-term hospitals (last four digits 0001 to 0879) and critical access hospitals (1300 to 1399). A claim with no such number is not counted, because the claim type alone also covers psychiatric, rehabilitation and long-term care hospitals.
- Pneumonia includes aspiration pneumonia (J69.0). It counts as the principal diagnosis, or as a secondary diagnosis present on admission when the principal diagnosis is sepsis.
- A sepsis stay does not count when severe sepsis or septic shock was present on admission. When pneumonia is the principal diagnosis, severe sepsis makes no difference.
- Present on admission means that the indicator on the claim is Y, as the code list says and the R pack does. A missing indicator, or any other value, does not count. The longer rule in the report for missing indicators serves risk adjustment only.
- The report says that stays with a principal diagnosis of COVID-19 (U07.1) are no longer left out if they meet all criteria. The cohort list has neither U07.1 nor J12.82, so a stay with U07.1 as the principal diagnosis is not counted here.
- Claims from one hospital with the same admission date are one stay, and the one with the latest discharge date stands for it. The exception is a claim that begins and ends on that date with a discharge status other than 30 (still a patient). It is a stay of its own, so a longer claim from the same day is a new admission. The report counts a return on the day of discharge as a readmission when the condition differs, if it was unplanned.
- When two admissions after discharge have the same first day on the claim, the one that ended first is taken as the first readmission. The report does not say which one counts. The R pack puts them in this order.
- Days to readmission run from the discharge date to the first day on the next claim, as the report says, and not to the admission date.
- The report says that a stay cannot be an index stay within 30 days of the discharge from an index stay. The R pack shows that the 30 days run from the last index stay that was kept, and that stays removed by another exclusion do not count. This package does the same.
- The R pack leaves out an admission on the day of discharge or the day after when the discharge status is 62 (rehabilitation), or is 65 (psychiatric care) and the principal diagnosis begins with F. The report does not mention it. This package follows the R pack.
- When the same hospital bills a second pneumonia stay from the day the first one ends, the two are one admission. As in the R pack, age, prior enrollment and the 30 days since an earlier index stay are taken at the first day of the first claim, and discharge status and follow-up at the end of the last claim. The last claim is the one listed in the result. The whole admission belongs to the period in which the last claim ends. The R pack first drops claims discharged outside the period, so when the second claim ends after the period, it keeps the first claim as an index stay without a readmission, and this package counts no stay.
- A claim from the same hospital that starts on the day of discharge, for pneumonia, is never a readmission, even when the inpatient admission came a day or more later. This follows from counting to the first day on the claim, and the R pack does the same.
- Before admission the patient needs Part A and Part B, or Medicare Advantage, for the 12 months that end the day before. During the stay Part A or Medicare Advantage is enough. Enrollment is read to the day.
- A patient who died 1 to 30 days after discharge is kept without 30 days of enrollment. The date of death is Patient.deceasedDateTime or, without it, the discharge date of an inpatient claim with a status that means died.
- When a hospital bills a readmission as two stays, the second from the day the first ended, each is read alone. The first decides whether the readmission was planned, so a planned procedure that is only on the second does not make it planned. The R pack does the same: it joins such stays only for the index admission, and applies the planned readmission algorithm to each later claim.

## Data needed

- ExplanationOfBenefit for inpatient hospital claims, in the CARIN Blue Button shape: type, subType, billablePeriod, diagnosis with principal type, procedure, and supportingInfo for the admission period and discharge status
- The CMS certification number of the hospital, on ExplanationOfBenefit.provider.identifier or on the Organization it points to, with system http://terminology.hl7.org/NamingSystem/CCN
- ExplanationOfBenefit.diagnosis.onAdmission on secondary diagnoses, with the CMS present-on-admission code Y
- Coverage for each part of Medicare, with the part (Part A, Part B or Part C) in class.value and the dates in period
- Patient.birthDate and Patient.deceasedDateTime

## Terminology

The logic names codes directly and uses no value set.

## Run it

`pnpm oq test` on this directory translates `cql/PneumoniaReadmission30Day.cql` and runs the 86 synthetic
cases in `tests/`. See [Running measures](../../../docs/running-measures.md).

## Known Limitations

- The result is unadjusted. It must not be used to compare hospitals, because patients differ between them.
- Stays in Veterans Affairs hospitals are part of the CMS measure and are not in Medicare claims, so they are left out.
- CMS removes stays with a rehabilitation revenue code. The specification does not list those codes, so this package recognizes a rehabilitation stay only by the certification number or by discharge status 62.
- CMS removes stays whose dates overlap those of another stay, and does not say which of the two goes. This package removes neither, so its counts differ for those patients.
- Two claims from one hospital that both begin and end on the same day count as one stay, even for different conditions, because the claims do not say which came first. The one whose id sorts last stands for the stay.
- Medicare Advantage stays are counted only when the plan's inpatient claims are in the data.
- The code lists are those of the 2026 specification, for discharges from July 2023 to June 2025. Later years need the later lists.
- Medicare Advantage stays are included, as in the 2026 measure. For payment in fiscal year 2027 the Hospital Readmissions Reduction Program counts fee-for-service stays only, and this package does not make that separate count.
- The terminology server does not hold the discharge status, bill type, revenue or CARIN Blue Button codes, so check-codes could not look them up. The R pack uses discharge statuses 07, 20, 62 and 65 with the meaning they have here. The other values come from the shared library and the claim layout.

## Provenance

Original CQL and synthetic test cases. The measure definition comes from:

- [2026 Condition-Specific Readmission Measures Updates and Specifications Report (AMI, COPD, HF, Pneumonia)](https://qualitynet.cms.gov/files/6a03778f0bc8b455c239e213?filename=2026_CSR_AUS_Report.pdf_v2.0), 2026, retrieved 2026-12-31
- [2026 Pneumonia Readmission Measure Code Specifications](https://qualitynet.cms.gov/files/6a03786b0bc8b455c239e35d?filename=2026_PN_Readmission_v0.1.xlsx), 2026, v0.1, retrieved 2026-12-31
- [2026 Readmission R Pack](https://qualitynet.cms.gov/files/6aa1756b8f3395fafef8bd80?filename=2026-Readmission-RPack.zip), 2026, retrieved 2026-12-31. Read to settle points the report leaves open. No code was copied.
