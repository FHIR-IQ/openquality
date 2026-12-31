# Ten Hospital Patient Safety Indicators (Components of CMS PSI 90)

> Draft written by AI agents from the public specification named below, and reviewed by AI agents.
> No clinician and no measure steward has reviewed it. Do not use it for reporting or for care.

## Intent

Ten complications of hospital care that good care can often prevent, such as pressure ulcers, falls with a fracture, and bleeding, clots, or sepsis after surgery. Each is counted by itself, as the share of the hospital stays at risk in which it happened.

CMS programs that list this measure: Hospital-Acquired Condition Reduction Program, Care Compare. CMS Measures Inventory Tool (CMIT) measure ID 00135. Steward: Centers for Medicare & Medicaid Services.
The steward did not write, review or endorse this package.

### Why it is measured

These ten indicators make up CMS PSI 90, one of the measures that decide which hospitals lose part of their Medicare payment in the Hospital-Acquired Condition Reduction Program. Counting each one separately shows a hospital where the harm happens.

### What this package computes

The observed, unadjusted, patient-level part of the ten component indicators, one group for each, in this order: PSI 03, 06, 08, 09, 10, 11, 12, 13, 14, 15. For each hospital stay the package decides whether it is at risk, whether it is left out, and whether the event happened. It does not compute CMS PSI 90. That is a weighted average of ten rates that are risk-adjusted and reliability-adjusted with national reference values. Never present a result as the CMS rate for an indicator or as a PSI 90 score.

## How the specification was read

- The unit counted is the hospital stay, and one ExplanationOfBenefit stands for each stay. A patient can have several.
- The package follows CMS PSI 90 v16, not the AHRQ PSI v2026 specifications. CMS is the steward of PSI 90, and v16 is the version that goes with these discharge dates. It is based on AHRQ v2025.
- The period is 1 July 2023 to 30 June 2025, two years, taken from the CMS reporting period for v16.
- Only stays paid by traditional Medicare count: Part A, and no Medicare Advantage, on the day of discharge.
- Hospitals are recognized by the CMS certification number. Only numbers whose last four digits are 0001 to 0879 are used. Critical access hospitals do not report whether a diagnosis was present on admission, and CMS leaves them out.
- The first two characters of a certification number are the state code. Newer state codes begin with a letter, such as A0, and hospitals with them count like any other. Section 2779A1 of the CMS State Operations Manual lists these codes.
- A diagnosis on the CMS list of codes exempt from present on admission reporting counts as present, whatever code the claim gives. Hospitals leave the code out for these. Any other diagnosis counts as present with Y (present) or W (clinically undetermined), and as not present with N, U, 1 or no code. The CMS questions and answers name Y and W. The rest comes from the AHRQ Quality Indicator Empirical Methods, v2025, because the CMS software is not public and CMS describes its version 16 as consistent with AHRQ v2025. The principal diagnosis is always treated as present.
- Eight exempt codes are in lists that ask about presence on admission: Z90.5, Q60.0, Q60.2 and Q60.6 for a single kidney in PSI 10, and Z43.0, Z93.0, Z99.11 and Z99.12 for a tracheostomy or a ventilator in PSI 11. A script took them from the CMS exempt lists of the three fiscal years in the period, which agree on all eight.
- The admitting diagnosis and the reason for a visit are on the claim but are not diagnoses of the stay, so they are not read as secondary diagnoses.
- The length of stay and the tenth day are counted from the first day on the claim, as the CMS questions and answers say. That day can be before the admission when the same hospital gave emergency care first. The first operation is late when it is 10 or more days after that day.
- Age is taken on the day of admission.
- CMS leaves out claims with contradictory information about death. Here that means a recorded death before the admission, a recorded death before the discharge without a discharge status of died, or a status of died followed by a later inpatient discharge.
- A rule that compares two dates applies only when both dates are known. An event that needs a diagnosis and a procedure, with no rule about days, counts when the procedure has no date.
- PSI 03: a principal diagnosis of an ulcer leaves the stay out only when the new ulcer is at the same site, as the specification says. A principal diagnosis at another site does not.
- PSI 03 and PSI 15: the footnotes describe stays that CMS leaves out for technical reasons (a deep tissue injury present at all 18 sites, or an injury present to all six organs). The package does this too.
- PSI 08 counts every fracture in the CMS list. The CMS Measures Inventory still calls it a hip fracture rate, but v16 widened it to fractures associated with a fall.
- PSI 11 leaves out the respiratory category (MDC 4). Claims do not carry the category, so it is taken from the principal diagnosis with Appendix B of the MS-DRG Definitions Manual. MS-DRGs 955 to 959, 969 and 970 belong to other categories whatever the principal diagnosis is, so they do not count as respiratory.
- PSI 14 has no test of the MS-DRG, because the specification gives none. The stay is left out when the last repair of the abdominal wall was on or before the day of the first abdominal operation, open or not.
- PSI 15 leaves out a stay with no dated abdominopelvic procedure, or with several of which only one has a date. That is how the package reads a missing first date or all later dates missing.
- The operating room list in Appendix A has the code 473366, which has six characters. It is read as 0473366, the code that the matching list of another CMS measure of the same year has. The spreadsheet lost the zero.
- Long code lists are stored as text, with the first characters that a group of codes shares. A script made them from the CMS files, and then checked that they give the same codes.

## Data needed

- ExplanationOfBenefit for inpatient hospital claims, in the CARIN Blue Button shape: type, subType, billablePeriod, diagnosis with type and onAdmission, and procedure with date
- On the same claim, supportingInfo for the admission period, discharge status, MS-DRG and type of admission
- The CMS certification number of the hospital, on ExplanationOfBenefit.provider.identifier or on the Organization it points to, with system http://terminology.hl7.org/NamingSystem/CCN
- Coverage for each part of Medicare, with the part (Part A or Part C) in class.value and the dates in period
- Patient.birthDate, Patient.gender and Patient.deceasedDateTime

## Terminology

The logic names codes directly and uses no value set.

## Run it

`pnpm oq test` on this directory translates `cql/PatientSafetyIndicators90.cql` and runs the 190 synthetic
cases in `tests/`. See [Running measures](../../../docs/running-measures.md).

## Known Limitations

- The result is unadjusted. It must not be used to compare hospitals, because patients differ between them.
- The PSI 90 composite, its weights, the risk adjustment, the smoothing, the hip and other parts of PSI 08, and the open and not open parts of PSI 14 are not computed.
- AHRQ PSI v2026 differs in several indicators, among them exclusions and events of PSI 09, 11 and 12 and the MS-DRG lists. Results do not match software of that version.
- The CMS result on Care Compare also has the stays in Veterans Affairs hospitals. They are not Medicare claims and are not counted here. The result in the Hospital-Acquired Condition Reduction Program does not have them.
- The code lists are those of v16. Later discharges need the later lists.
- CMS reads the first 25 diagnoses and procedures of a claim. This package reads all that the claim has.
- Hospitals exempt from the inpatient payment system, such as some cancer hospitals, can have a number in the same range. The number alone cannot tell them apart, so they are counted here.
- The stay must have an MS-DRG and an admission type on the claim. Without the MS-DRG a stay is in PSI 14 only. Without the admission type it is not planned surgery.
- The terminology server does not know seven codes that CMS lists: I60.20, I60.21, I60.22, T81.32XA, 5A15223, 5A1D00Z and 5A1D60Z. T81.32XA was valid until 30 September 2024, which is inside the period. The other six are in none of the CMS code files for fiscal years 2023 to 2027. They are kept because the package copies the CMS lists as published.
- The terminology server does not have the systems for discharge status, admission type, MS-DRG, or claim information categories. Those codes come from the CMS specification and the CARIN Blue Button guide.
- Code lists that are stored as text are not looked up by the code checker. They were compared with the CMS files by a script.

## Provenance

Original CQL and synthetic test cases. The measure definition comes from:

- [CMS PSI 90 v16 Specifications (one workbook for each indicator, and Appendices A to F)](https://qualitynet.cms.gov/files/6a834f92019f38352002df6a?filename=CMS_PSI_90_v16_Specs.zip), v16, August 2025, retrieved 2026-12-31
- [CMS PSI 90 and ISCMR Frequently Asked Questions](https://qualitynet.cms.gov/files/6a7a2612019f383520fe4652?filename=CMS-PSI-90-ISCMR-FAQ-v16.pdf), v16, retrieved 2026-12-31. Settles who is included, how days are counted, and which hospitals report.
- [ICD-10 MS-DRG Definitions Manual, Appendix B](https://www.cms.gov/files/zip/icd-10-ms-drg-definitions-manual-files-v42.zip), v42, compared with v41 and v40.1, retrieved 2026-12-31. Gives the major diagnostic category of each principal diagnosis, for the respiratory category in PSI 11.
- [Present on Admission Exempt List, Fiscal Year 2025](https://www.cms.gov/files/zip/fy-2025-present-admission-poa-exempt-list.zip), FY 2025, compared with FY 2024 and FY 2023 (updated March 2023), retrieved 2026-12-31. Gives the diagnoses that count as present on admission without a code on the claim.
- [AHRQ Quality Indicator Empirical Methods, v2025](https://qualityindicators.ahrq.gov/Downloads/Resources/Publications/2025/Empirical_Methods_2025.pdf), v2025, August 2025, retrieved 2026-12-31. Settles how each present on admission code is read, in section D.3.

Evidence cited by the specification:

- [CMS State Operations Manual, chapter 2, section 2779. The certification number ranges for each kind of hospital, and the state codes.](https://www.cms.gov/Regulations-and-Guidance/Guidance/Manuals/downloads/som107c02.pdf)
