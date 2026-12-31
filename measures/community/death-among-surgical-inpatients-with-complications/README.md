# Death Within 30 Days Among Surgical Inpatients With Complications

> Draft written by AI agents from the public specification named below, and reviewed by AI agents.
> No clinician and no measure steward has reviewed it. Do not use it for reporting or for care.

## Intent

Among hospital stays of people aged 18 to 89 with Medicare who had an operation and then a complication, the share in which the patient died within 30 days of the first operation.

CMS programs that list this measure: Hospital Inpatient Quality Reporting Program, Care Compare. CMS Measures Inventory Tool (CMIT) measure ID 00134. Steward: Centers for Medicare & Medicaid Services.
The steward did not write, review or endorse this package.

### Why it is measured

Complications after surgery cannot all be avoided. Whether the patient survives one depends on how soon the hospital sees it and how well it responds. This measure is often called failure to rescue.

### What this package computes

The observed, unadjusted, patient-level part of the measure: which surgical stays had a complication in the hospital, which are left out, and in which the patient died within 30 days of the first operation. CMS publishes a risk-standardized rate from a statistical model fitted to all hospitals, and this package does not compute it. Never present the result as the CMS measure rate.

## How the specification was read

- The unit counted is the hospital stay, and one ExplanationOfBenefit stands for each stay. A patient can have several, and one death can count for each stay that it follows within 30 days.
- The period is 1 July 2023 to 30 June 2025, two years, taken from the CMS reporting period for v16.
- Ages 18 to 89 on the day of admission. One line of the specification leaves out patients older than 90, but the population is defined as 18 to 89, so a patient aged 90 is out.
- On the day of discharge the patient needs Part A or Medicare Advantage. CMS includes both in this measure.
- Hospitals are recognized by the CMS certification number. Only numbers whose last four digits are 0001 to 0879 are used. Critical access hospitals do not report whether a diagnosis was present on admission.
- The first two characters of a certification number are the state code. Newer state codes begin with a letter, such as A0, and hospitals with them count like any other. Section 2779A1 of the CMS State Operations Manual lists these codes.
- The first operation is the earliest dated procedure of the operating room list. It must be from 3 days before the admission to the day of discharge. When the earliest is outside that window, a later one does not take its place.
- MS-DRGs 003 and 004 replace the group that the operation would have given. The specification asks whether the stay would be in an eligible group without the tracheostomy. The package reads that as: a principal diagnosis of major diagnostic categories 5 to 10, an operation that the CMS list marks for this purpose, no extracorporeal membrane oxygenation, and no tracheostomy on or before the day of the first other operation. The category comes from Appendix B of the MS-DRG Definitions Manual.
- The CMS documents differ on how far the rules about extracorporeal membrane oxygenation and tracheostomy reach. The specification puts them only on stays in MS-DRG 003 or 004, and the package follows it, because it is the document that defines the population. The questions and answers, and the note on Table 5 of the code workbook, leave out every stay with membrane oxygenation, and the questions and answers do the same for every tracheostomy on or before the day of the first operation. Few stays should be affected, because the MS-DRG grouper normally puts such stays in 003 or 004.
- A tracheostomy without a date does not remove the stay, because nothing shows that it came first.
- There are 30 categories of complication, and one is enough. A category counts with a diagnosis that was not present on admission or, for some categories, a procedure after the day of the first operation. It does not count when a diagnosis of the same category was the principal diagnosis or present on admission. Another category can still count.
- When the stay was for an injury, the categories for shock and for bleeding or anemia do not count, and the others do.
- A diagnosis on the CMS list of codes exempt from present on admission reporting counts as present, whatever code the claim gives. Hospitals leave the code out for these. Any other diagnosis counts as present with Y (present) or W (clinically undetermined), and as not present with N, U, 1 or no code. The CMS questions and answers name Y and W. The rest comes from the AHRQ Quality Indicator Empirical Methods, v2025, because the CMS software is not public and CMS describes its version 16 as consistent with AHRQ v2025. The principal diagnosis is always treated as present.
- Ten exempt codes are in the complication lists, all in the wound category. They are the later-care and late-effect codes, ending in D or S, of T81.32X, T81.320, T81.321, T81.328 and T81.329. They describe an old wound, so they never count as a new complication. A script took them from the CMS exempt lists of the three fiscal years in the period.
- The admitting diagnosis and the reason for a visit are on the claim but are not diagnoses of the stay, so they are not read as complications.
- Exclusions that repeat a condition of the denominator, such as no operation or all complications present on admission, have nothing left to remove. Those stays are not in the denominator.
- CMS leaves out claims with contradictory information about death. Here that means a recorded death before the admission, a recorded death before the discharge without a discharge status of died, or a status of died followed by a later inpatient discharge.
- The date of death is Patient.deceasedDateTime or, without it, the discharge date of an inpatient claim with a status that means died. Deaths on day 0 to day 30 after the first operation count.
- Long code lists are stored as text, with the first characters that a group of codes shares. A script made them from the CMS files, and then checked that they give the same codes.

## Data needed

- ExplanationOfBenefit for inpatient hospital claims, in the CARIN Blue Button shape: type, subType, billablePeriod, diagnosis with type and onAdmission, and procedure with date
- On the same claim, supportingInfo for the admission period, discharge status, MS-DRG and point of origin
- The CMS certification number of the hospital, on ExplanationOfBenefit.provider.identifier or on the Organization it points to, with system http://terminology.hl7.org/NamingSystem/CCN
- Coverage for each part of Medicare, with the part (Part A or Part C) in class.value and the dates in period
- Patient.birthDate, Patient.gender and Patient.deceasedDateTime

## Terminology

The logic names codes directly and uses no value set.

## Run it

`pnpm oq test` on this directory translates `cql/DeathAfterSurgicalComplication30Day.cql` and runs the 123 synthetic
cases in `tests/`. See [Running measures](../../../docs/running-measures.md).

## Known Limitations

- The result is unadjusted. It must not be used to compare hospitals, because patients differ between them.
- MS-DRGs 521 and 522, hip replacement for a hip fracture, are not in the CMS list of eligible groups, although 469 and 470 are. The package follows the list, so those stays are not counted.
- CMS uses only dates of death that Social Security has confirmed. FHIR data does not show which dates are confirmed.
- A death after discharge is seen only when Patient.deceasedDateTime is recorded.
- Medicare Advantage stays are counted only when the plan's inpatient claims are in the data.
- CMS also includes stays in Veterans Affairs hospitals. They are not Medicare claims and are not counted here.
- The code lists are those of v16. Later discharges need the later lists.
- CMS reads the first 25 diagnoses and procedures of a claim. This package reads all that the claim has.
- Hospitals exempt from the inpatient payment system can have a certification number in the same range. The number alone cannot tell them apart, so they are counted here.
- The terminology server does not know five codes that CMS lists: J16.69, T81.32XA, T81.32XD, T81.32XS and 5A05A0L. The three wound codes were valid until 30 September 2024, which is inside the period. 5A05A0L is in the CMS files for fiscal years 2025 to 2027, and only the server lacks it. J16.69 is in none of the CMS files for fiscal years 2023 to 2027, and may be a misprint. They are kept because the package copies the CMS lists as published.
- The terminology server does not have the systems for discharge status, point of origin, MS-DRG, or claim information categories. Those codes come from the CMS specification and the CARIN Blue Button guide.
- Code lists that are stored as text are not looked up by the code checker. They were compared with the CMS files by a script.

## Provenance

Original CQL and synthetic test cases. The measure definition comes from:

- [Thirty-day Risk-Standardized Death Rate Among Surgical Inpatients With Complications, v16 Specifications](https://qualitynet.cms.gov/files/6a83520810de309ba0bc8772?filename=CMS_ISCMR_v16_Specs.zip), v16, September 2025, retrieved 2026-12-31
- [CMS PSI 90 and ISCMR Frequently Asked Questions](https://qualitynet.cms.gov/files/6a7a2612019f383520fe4652?filename=CMS-PSI-90-ISCMR-FAQ-v16.pdf), v16, retrieved 2026-12-31. Settles who is included and which hospitals report.
- [ICD-10 MS-DRG Definitions Manual, Appendix B](https://www.cms.gov/files/zip/icd-10-ms-drg-definitions-manual-files-v42.zip), v42, compared with v41 and v40.1, retrieved 2026-12-31. Gives the major diagnostic category of each principal diagnosis, for stays in MS-DRG 003 and 004.
- [Present on Admission Exempt List, Fiscal Year 2025](https://www.cms.gov/files/zip/fy-2025-present-admission-poa-exempt-list.zip), FY 2025, compared with FY 2024 and FY 2023 (updated March 2023), retrieved 2026-12-31. Gives the diagnoses that count as present on admission without a code on the claim.
- [AHRQ Quality Indicator Empirical Methods, v2025](https://qualityindicators.ahrq.gov/Downloads/Resources/Publications/2025/Empirical_Methods_2025.pdf), v2025, August 2025, retrieved 2026-12-31. Settles how each present on admission code is read, in section D.3.

Evidence cited by the specification:

- [CMS State Operations Manual, chapter 2, section 2779. The certification number ranges for each kind of hospital, and the state codes.](https://www.cms.gov/Regulations-and-Guidance/Guidance/Manuals/downloads/som107c02.pdf)
