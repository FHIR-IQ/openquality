# Discharge to Community-Post Acute Care (PAC) Skilled Nursing Facility (SNF)

> Draft written by AI agents from the public specification named below, and reviewed by AI agents.
> No clinician and no measure steward has reviewed it. Do not use it for reporting or for care.

## Intent

The share of skilled nursing stays, for people on Medicare who had been in a hospital, that end with a return to the community and no unplanned hospital readmission or death in the next 31 days.

CMS programs that list this measure: Skilled Nursing Facility Quality Reporting Program, Skilled Nursing Facility Value-Based Purchasing Program. CMS Measures Inventory Tool (CMIT) measure ID 00210. Steward: Centers for Medicare & Medicaid Services.
The steward did not write, review or endorse this package.

### Why it is measured

Returning home is the goal of most people who enter skilled nursing after a hospital stay. CMS found that about half of these stays end with a successful return to the community. Rehabilitation, training for family caregivers and good discharge planning raise the share.

### What this package computes

The unadjusted patient-level part of the measure: which skilled nursing stays are index stays, which are excluded, and which ended in a successful return to the community. The rate it gives is an observed, unadjusted rate. CMS publishes a risk-standardized rate, which comes from a statistical model fitted to every facility in the country, and this package does not compute it. One exclusion, for people who lived in a nursing home before, needs assessment data and is not applied. Never present the result as the CMS measure rate.

## How the specification was read

- The unit counted is the skilled nursing stay. Facilities bill by the month, so claims from one facility with the same admission date are one stay. The last claim stands for it and gives the discharge status.
- A stay whose last claim says that the person is still a patient (status 30) has no discharge, so it is not counted. The report selects stays by discharge date and does not name this status. CMS's 2021 report for the measure of infections requiring hospitalization does keep such stays. If CMS keeps them here too, they are stays without a return to the community, and the CMS denominator is larger.
- A skilled nursing stay is recognized by the CMS certification number: last four digits 5000 to 6499, or U, W or Z in the third place for swing beds. Z is a critical access hospital, and those stays are excluded.
- The measure uses two years. The period here is fiscal years 2024 and 2025.
- The initial population is every skilled nursing stay that ends in the period. The report's reasons to remove a stay are denominator exclusions.
- The hospital stay before is the last stay in a short-term, critical access or psychiatric hospital that ended in the 30 days up to the day skilled nursing began. Psychiatric units of hospitals count as psychiatric hospitals.
- The first two characters of a certification number are the state code. Newer state codes begin with a letter, such as A0, and hospitals with them count like any other. Section 2779A1 of the CMS State Operations Manual lists these codes.
- The report names discharge destinations and not their status codes, except for the community. The codes used are 65 and 93 for a psychiatric hospital, 03 and 83 for skilled nursing, 61 and 89 for a swing bed, 43 and 88 for a federal hospital, 69 for a disaster care site, 21 and 87 for law enforcement, and 50 and 51 for hospice. A swing bed is read as the same level of care as skilled nursing.
- The report finds hospice care by a benefit period that begins or ends within 31 days of discharge. Claims do not carry the benefit period, so hospice claims stand for it. Any hospice claim that overlaps the 31 days excludes the stay.
- A planned admission on the day of discharge or the day after excludes the stay, whatever the discharge status says. The report counts these from the first date on the hospital claim, and so does this package. A bill that begins before the day of discharge is not read as an admission at discharge.
- The 31 days include the day of discharge. An admission or a death on day 31 counts.
- Enrollment is Part A or Medicare Advantage, from 90 days before admission to 31 days after discharge. After a death it is needed only until the date of death. Otherwise nobody who died could be counted, and the report counts deaths.
- Medical treatment of cancer means a principal diagnosis in the cancer categories (11 to 45) and no surgical procedure in the stay. The report does not list the codes. The surgical procedures are the 99 clinical categories in table 3 of the 2023 CMS workbook for this measure. The cancer categories are the same in that workbook and in the newer one used for planned admissions.
- The newer CMS workbook, made for the within-stay readmission measure, has another list of surgical procedures. It leaves out category 67 (procedures on the lymphatic system) part of category 49 (heart procedures) and most childbirth categories, and adds category 163. This package does not use it. With that list, a person whose only cancer operation was removal of lymph nodes would be excluded.
- Planned admissions follow the CMS Planned Readmission Algorithm version 4.0 with the additions for post-acute care. The shared library PlannedReadmission has the hospital lists. They differ from the lists for skilled nursing, so this package adds and removes the codes that make the result equal to the published tables. The additions include procedures such as feeding tube placement, and pregnancy and delivery care, which is always planned.
- The tables name 35 procedures that count only with an encounter diagnosis for wound closure or stoma care. All 35 are also listed without that condition through a clinical category, so the condition changes nothing and is not written.
- The facility's country is read from the certification number. State codes 56 (Canada), 59 (Mexico) and 99 (other countries) are outside the United States.
- A stay billed in several claims is read as a whole for procedures, because a later claim need not repeat them. The principal diagnosis comes from the last claim. The first day is the earliest one on any of them, because the first day on a later claim is only the start of that bill.

## Data needed

- ExplanationOfBenefit for skilled nursing and inpatient hospital claims, in the CARIN Blue Button shape: type, subType, billablePeriod, diagnosis with principal type, procedure, and supportingInfo for the admission period and discharge status
- The CMS certification number of each facility, on ExplanationOfBenefit.provider.identifier or on the Organization it points to, with system http://terminology.hl7.org/NamingSystem/CCN
- Coverage for each part of Medicare, with the part (Part A, Part B or Part C) in class.value and the dates in period
- Claims from hospice providers, for the hospice exclusion
- Patient.birthDate and Patient.deceasedDateTime

## Terminology

The logic names codes directly and uses no value set.

## Run it

`pnpm oq test` on this directory translates `cql/SkilledNursingDischargeToCommunity.cql` and runs the 94 synthetic
cases in `tests/`. See [Running measures](../../../docs/running-measures.md).

## Known Limitations

- The result is unadjusted. It must not be used to compare facilities, because residents differ between them.
- A skilled nursing claim is recognized only by the CMS certification number. Claims without the number are not counted.
- Discharge status codes belong to the National Uniform Billing Committee. The terminology server does not hold them, so they are unchecked there. The report gives the values for discharge to the community. The other values were not checked against the publisher's list, which is licensed.
- CMS excludes people who lived in a nursing home for the long term in the 180 days before the hospital stay. This comes from resident assessments (the Minimum Data Set) and not from claims, so this package does not apply it. The result includes these stays and is likely lower than a rate without them.
- CMS also removes stays with contradictory or overlapping records, missing data, or Medicare benefits that ran out during the stay. The claims used here do not show these reliably, so this package does not remove them.
- Stays in Medicare Advantage are part of the measure. They are found only if the plan's encounter records are supplied as claims.
- The planned admission lists come from the CMS workbook for data of fiscal years 2024 and 2025. Its clinical categories were expanded with the CMS 2026 category maps. Later years need the later lists.
- The surgical categories are from 2023, the latest CMS list for this measure, and were expanded into codes with the CMS 2026 category maps. CMS may expand them differently.
- The planned admission lists in the CMS files made for this measure are from 2023. This package uses the newer lists that CMS published for the skilled nursing within-stay readmission measure, which are built on the same algorithm. Individual codes can differ.
- Twelve femur procedures (codes that begin with XNSA to XNSF) are on the hospital list of planned procedures and not on the skilled nursing list. They are in the CMS 2026 category map, but the terminology server does not know them yet, so no test case uses one.
- The terminology server also does not hold the CARIN Blue Button code systems for claims, or the billing codes for revenue and type of bill that the test cases carry. Those codes are unchecked. The measure logic does not read the billing codes.

## Provenance

Original CQL and synthetic test cases. The measure definition comes from:

- [Discharge to Community-Post Acute Care (DTC-PAC) Skilled Nursing Facility (SNF) Measure Technical Specification Report](https://www.cms.gov/files/document/dtc-technicalspecificationreport-snf-pdf.pdf), September 2026, retrieved 2026-12-31. Published on the CMS website. The rules in this package follow it.
- [Skilled Nursing Facility Quality Reporting Program: Claims-Based Measures Specifications Manual](https://www.cms.gov/files/document/snf-qrp-claims-based-measures-specifications-manual.pdf), December 2023, retrieved 2026-12-31. The version before this one, read for comparison.
- [Supplementary Code Lists: SNF Within-Stay Potentially Preventable Readmission Measure](https://www.cms.gov/files/document/supplementary-code-lists-snf-within-stay-potentially-preventable-readmission-measure.xlsx), Data of fiscal years 2024 and 2025, retrieved 2026-12-31. Tables PR.1 to PR.5 (planned admissions) and 3 (cancer).
- [Skilled Nursing Facility Discharge to Community, Potentially Preventable Readmissions Post-Discharge, and Potentially Preventable Readmissions Within-Stay: Secondary Codes and Covariates](https://www.cms.gov/files/zip/snf-qrp-claims-based-measures-supplemental-files.zip), 2023, retrieved 2026-12-31. A zip file. The workbook with DTC in its name has the surgical categories for this measure in table 3.
- [2026 CCS to ICD-10 Mappings](https://qualitynet.cms.gov/files/6a0dd165b58870567d26e47e?filename=2026_CCStoICD10_Mappings.xlsx), 2026, retrieved 2026-12-31. Used to expand the clinical categories in the code lists into ICD-10 codes.
- [State Operations Manual, chapter 2, section 2779](https://www.cms.gov/Regulations-and-Guidance/Guidance/Manuals/downloads/som107c02.pdf), Sections revised 2020 and 2024, retrieved 2026-12-31. Certification number ranges for kinds of facility, and the state codes.
