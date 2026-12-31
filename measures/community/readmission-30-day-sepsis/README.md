# Unplanned Readmission Within 30 Days of a Sepsis Hospitalization

> Draft written by AI agents from the public specification named below, and reviewed by AI agents.
> No clinician and no measure steward has reviewed it. Do not use it for reporting or for care.

## Intent

The share of hospital stays for sepsis, for people aged 65 and over with Medicare, that are followed by an unplanned admission to an acute care hospital for any reason within 30 days of discharge.

CMS programs that list this measure: Hospital Readmissions Reduction Program. CMS Measures Inventory Tool (CMIT) measure ID 01858. Steward: Centers for Medicare & Medicaid Services.
The steward did not write, review or endorse this package.

### Why it is measured

Between 18 and 26 percent of people who survive sepsis are back in the hospital within 30 days, according to studies cited in the methodology report. Planning of the discharge, a check of medicines, and early follow-up can prevent some of these readmissions.

### What this package computes

The unadjusted patient-level part of the measure: which stays are index stays, which are excluded, and which are followed by an unplanned readmission. The rate it gives is an observed, unadjusted rate. The CMS measure is a risk-standardized rate, which comes from a statistical model fitted to every hospital in the country, and this package does not compute it. Never present the result as the CMS measure rate.

## How the specification was read

- The unit counted is the hospital stay, and one ExplanationOfBenefit stands for each stay. A patient can have several.
- Acute care hospitals are recognized by the CMS certification number, short-term hospitals (last four digits 0001 to 0879) and critical access hospitals (1300 to 1399). A claim with no such number is not counted, because the claim type alone also covers psychiatric, rehabilitation and long-term care hospitals.
- The cohort is table 1 of the methodology report, which was made with stays from 2022 and 2023. It lacks two codes that the 2026 pneumonia readmission measure lists as sepsis, A41.54 and T81.44XS. They are not added here.
- A stay counts as captured by the pneumonia readmission measure when pneumonia or aspiration pneumonia was present on admission and severe sepsis was not. The report does not list these codes, so they are the ones in the 2026 file of that measure. Present on admission means the indicator Y.
- The report gives no codes for discharge to hospice. This package uses discharge statuses 50 and 51, the two that CMS names for hospice in its article SE21001 on the transfer policy.
- The report has no rule that joins two sepsis stays billed by the same hospital on the day of discharge, as the other CMS readmission measures do. The second stay is therefore a readmission here, also when the first one lasted a single day.
- The report says that a stay within 30 days of the discharge from an index stay is not an index stay. The 30 days run from the last index stay that was kept, and stays removed by another exclusion do not count.
- Claims from one hospital with the same admission date are one stay, and the one with the latest discharge date stands for it. The exception is a claim that begins and ends on that date with a discharge status other than 30 (still a patient). It is a stay of its own, so a longer claim from the same day is a new admission. The report has no rule that would join them.
- When two admissions after discharge have the same first day on the claim, the one that ended first is taken as the first readmission. The report does not say which one counts. The R pack for the other readmission measures puts them in this order.
- Days to readmission run from the discharge date to the first day on the next claim, as the report says, and not to the admission date.
- An admission on the day of discharge or the day after is not a readmission when the discharge status is 62 (rehabilitation), or is 65 (psychiatric care) and the principal diagnosis begins with F. The report counts only admissions to short-term acute care and does not give this rule. It comes from the R pack for the other readmission measures.
- The planned readmission algorithm is version 4.0 with the 2026 code lists, the latest that CMS had published. The report was written with the 2024 lists.
- COVID-19 was an exclusion only while the measure was developed, so there is none here.
- The period is July 2024 to June 2026, the first one that CMS set for the measure, for an early look before it affects payment. It comes from the CMS Measures Inventory Tool, because the methodology report gives no reporting dates. Payment starts with fiscal year 2030, for July 2026 to June 2028.
- Before admission the patient needs Part A and Part B, or Medicare Advantage, for the 12 months that end the day before. During the stay Part A or Medicare Advantage is enough. Enrollment is read to the day.
- A patient who died 1 to 30 days after discharge is kept without 30 days of enrollment. The date of death is Patient.deceasedDateTime or, without it, the discharge date of an inpatient claim with a status that means died.
- When a hospital bills a readmission as two stays, the second from the day the first ended, each is read alone. The first decides whether the readmission was planned. The report does not discuss such a readmission. The R pack for the other conditions applies the planned readmission algorithm to each claim.

## Data needed

- ExplanationOfBenefit for inpatient hospital claims, in the CARIN Blue Button shape: type, subType, billablePeriod, diagnosis with principal type, procedure, and supportingInfo for the admission period and discharge status
- The CMS certification number of the hospital, on ExplanationOfBenefit.provider.identifier or on the Organization it points to, with system http://terminology.hl7.org/NamingSystem/CCN
- ExplanationOfBenefit.diagnosis.onAdmission on secondary diagnoses, with the CMS present-on-admission code Y
- Coverage for each part of Medicare, with the part (Part A, Part B or Part C) in class.value and the dates in period
- Patient.birthDate and Patient.deceasedDateTime

## Terminology

The logic names codes directly and uses no value set.

## Run it

`pnpm oq test` on this directory translates `cql/SepsisReadmission30Day.cql` and runs the 79 synthetic
cases in `tests/`. See [Running measures](../../../docs/running-measures.md).

## Known Limitations

- The result is unadjusted. It must not be used to compare hospitals, because patients differ between them.
- CMS removes stays with a rehabilitation revenue code. The specification does not list those codes, so this package recognizes a rehabilitation stay only by the certification number or by discharge status 62.
- If CMS joins two sepsis stays billed by the same hospital on the day of discharge, as it does in its other readmission measures, its count differs from this one for those stays.
- No separate code file or program from CMS for the sepsis measure was found when this was written. Check the code lists when one appears.
- CMS removes stays whose dates overlap those of another stay, and does not say which of the two goes. This package removes neither, so its counts differ for those patients.
- Two claims from one hospital that both begin and end on the same day count as one stay, even for different conditions, because the claims do not say which came first. The one whose id sorts last stands for the stay.
- Medicare Advantage stays are counted only when the plan's inpatient claims are in the data.
- The pneumonia, severe sepsis and planned readmission lists are those of the 2026 specifications. Codes that took effect in October 2025 or later are not in them.
- The terminology server does not hold the discharge status, bill type, revenue or CARIN Blue Button codes, so check-codes could not look them up. The R pack uses discharge statuses 07, 20, 62 and 65 with the meaning they have here. The other values come from the shared library and the claim layout.

## Provenance

Original CQL and synthetic test cases. The measure definition comes from:

- [Hospital-Level, Risk-Standardized 30-day All-Cause Readmission Following Hospitalization for Sepsis: Measure Methodology Report](https://qualitynet.cms.gov/files/6b0ed865523556c46d6f04b0?filename=Sepsis_Readm_Method_Report_11052026.pdf), February 2026, revised November 2026, retrieved 2026-12-31
- [CMS Measures Inventory Tool, measure 01858, Hospital Readmissions Reduction Program](https://cmit.cms.gov/cmit/), Revision 6, December 14, 2026, retrieved 2026-12-31. Used for the reporting periods and the program years.
- [2026 Pneumonia Readmission Measure Code Specifications](https://qualitynet.cms.gov/files/6a03786b0bc8b455c239e35d?filename=2026_PN_Readmission_v0.1.xlsx), 2026, v0.1, retrieved 2026-12-31. Used for the codes of the stays that the pneumonia readmission measure counts.
- [2026 Condition-Specific Readmission Measures Updates and Specifications Report (AMI, COPD, HF, Pneumonia)](https://qualitynet.cms.gov/files/6a03778f0bc8b455c239e213?filename=2026_CSR_AUS_Report.pdf_v2.0), 2026, retrieved 2026-12-31. Used for the definition of the pneumonia cohort, whose stays are excluded.
- [MLN Matters SE21001: Review of Hospital Compliance with Medicare’s Transfer Policy](https://www.cms.gov/files/document/se21001-review-hospital-compliance-medicares-transfer-policy-resumption-home-health-services-other.pdf), SE21001, retrieved 2026-12-31. Used only for the two discharge statuses that mean hospice.
