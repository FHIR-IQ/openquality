# Potentially Preventable Within Stay Readmission Measure for Inpatient Rehabilitation Facilities

> Draft written by AI agents from the public specification named below, and reviewed by AI agents.
> No clinician and no measure steward has reviewed it. Do not use it for reporting or for care.

## Intent

The share of inpatient rehabilitation stays, for people in fee-for-service Medicare who came from a hospital, during which the person had an unplanned hospital stay that good care might have prevented.

CMS programs that list this measure: Inpatient Rehabilitation Facility Quality Reporting Program. CMS Measures Inventory Tool (CMIT) measure ID 00576. Steward: Centers for Medicare & Medicaid Services.
The steward did not write, review or endorse this package.

### Why it is measured

Many people return to a hospital soon after they leave one. The 2016 CMS specification cites estimates that 17 to 20 percent of people on Medicare were readmitted within 30 days and that most of those readmissions could have been avoided. Good care in rehabilitation can prevent some of them.

### What this package computes

The unadjusted patient-level part of the measure: which rehabilitation stays are index stays, which are excluded, and during which there was a potentially preventable readmission. The rate it gives is an observed, unadjusted rate. CMS publishes a risk-standardized rate, which comes from a statistical model fitted to every facility in the country, and this package does not compute it. Never present the result as the CMS measure rate.

## How the specification was read

- The unit counted is the rehabilitation stay. Claims from one facility with the same admission date are one stay. The claim that ends last stands for it and gives the discharge status.
- A stay whose last claim says that the person is still a patient (status 30) has no discharge, so it is not counted.
- A rehabilitation facility is recognized by the CMS certification number: last four digits 3025 to 3099, or T in the third place for a unit of a hospital, or R for a unit of a critical access hospital.
- The manual uses claims from two consecutive fiscal years. The period here is fiscal years 2022 and 2023, which the 2023 code lists fit.
- The initial population is every rehabilitation stay that ends in the period. The manual's reasons to remove a stay are denominator exclusions.
- The hospital stay before is the last stay in a short-term, critical access or psychiatric hospital that ended in the 30 days up to the day rehabilitation began. Of two that ended on one day it is the one that began later. The manual says acute care facility. Psychiatric hospitals are included because the CMS discharge to community measure for the same facilities takes them so. A long-term care hospital is not one.
- Medical treatment of cancer means a principal diagnosis in the cancer categories and no procedure from the surgical categories in the hospital stay before.
- The manual asks for enrollment in Part A and calls the people counted Medicare fee-for-service beneficiaries. So Part A is required with no day in Medicare Advantage. Part B is not required.
- The window is from the day of admission to the day of discharge, with both days. A move to a hospital on the day of discharge counts.
- A hospital stay that ended on or before the day rehabilitation began is the stay before, so it is not a readmission. The manual does not say this. It matters only for a hospital stay that began and ended on that one day.
- Enrollment is required from 365 days before rehabilitation to the day of discharge. After a death it is required only until the date of death.
- Discharges to a hospital and deaths are not exclusions in this measure, because the manual does not list them. Only a discharge against medical advice (status 07) or to a federal hospital (43 and 88) is.
- The inventory record of this measure does not list the exclusion for facilities outside the United States. The manual does, and this package applies it.
- Psychiatric hospitals are not acute care hospitals here, so a psychiatric stay never counts.
- The 2016 specification differs in two ways, and the 2023 manual is followed in both. It ran the window through the day after discharge, and it required the hospital stay before to end within 1 day of the admission to rehabilitation. The manual ends the window on the day of discharge and allows 30 days.
- Facilities with state code 56 (Canada), 59 (Mexico) or 99 (other countries) are outside the United States. Territories are inside.
- A readmission is a stay in a short-term, critical access or long-term care hospital. Any stay in the window can count, not only the first, because the manual looks at every admission in the window.
- The preventable diagnoses are those of table 1 for this window, read from the principal diagnosis. Two groups count only with a second diagnosis on the same claim: stomach and bowel illness with dehydration, and acute bronchitis with chronic lung disease.
- Planned admissions follow the CMS Planned Readmission Algorithm version 4.0 with the additions for post-acute care. A stay is planned when it has a procedure or a principal diagnosis that is always planned, or a potentially planned procedure and a principal diagnosis that is not acute. The lists are in the shared libraries PlannedReadmission and PreventableReadmission.
- The CMS table names 35 procedures that count only with an encounter diagnosis for wound closure or stoma care. All 35 are also listed without that condition through a clinical category, so the condition changes nothing and is not written.
- A stay billed in several claims is read as a whole for procedures, because a later claim need not repeat them. The principal and secondary diagnoses come from the claim that ends the stay.

## Data needed

- ExplanationOfBenefit for rehabilitation and inpatient hospital claims, in the CARIN Blue Button shape: type, subType, billablePeriod, diagnosis with principal type, procedure, and supportingInfo for the admission period and discharge status
- The CMS certification number of each facility, on ExplanationOfBenefit.provider.identifier or on the Organization it points to, with system http://terminology.hl7.org/NamingSystem/CCN
- Coverage for each part of Medicare, with the part (Part A, Part B or Part C) in class.value and the dates in period
- Rehabilitation and hospital claims that ended soon after the period, so that a stay billed in parts is complete, and claims for the 30 days and enrollment for the 365 days before each admission to rehabilitation
- Patient.birthDate and Patient.deceasedDateTime

## Terminology

The logic names codes directly and uses no value set.

## Run it

`pnpm oq test` on this directory translates `cql/RehabilitationPreventableReadmissionWithinStay.cql` and runs the 95 synthetic
cases in `tests/`. See [Running measures](../../../docs/running-measures.md).

## Known Limitations

- The result is unadjusted. It must not be used to compare facilities, because their patients differ.
- CMS also removes stays with overlapping or contradictory records, claims with zero utilization days, and stays in which Part A benefits ran out. The claims used here do not show these reliably, so this package does not remove them.
- A readmission is found only if the hospital sent its own claim. When the rehabilitation facility paid for a short hospital stay under arrangement, there may be no such claim.
- A hospital stay that begins the day after discharge is not counted here. If the discharge status was a hospital, the post-discharge measure excludes the rehabilitation stay, so neither measure counts that readmission.
- The preventable diagnoses are from the 2023 workbook. Codes that began later are not in it. A new code that begins like a listed one is matched, so check later years against a later list.
- The manual points to the CMS hospital list of planned admissions without naming its year. The one used is the edition for 2024 reporting, together with table 2 of the 2023 workbook. For the diagnoses and procedures that were valid from fiscal year 2021 to 2023 and that can change this measure, a script found no difference from those lists. Newer codes come from the 2026 home health files, so check them before using a later period.
- CMS gives the surgical and cancer lists as clinical categories. They were expanded with the CMS 2026 category maps, and CMS may expand them differently.
- A facility is recognized only by its CMS certification number. Claims without the number are not counted.
- Discharge status, revenue and type of bill codes belong to the National Uniform Billing Committee. Only code values are used, and the terminology server does not hold them, so they were not checked there. The specification names discharge destinations and not codes. The values used were not checked against the publisher's list, which is licensed.
- The terminology server also does not hold the CARIN Blue Button code systems for claims, so those codes are unchecked.

## Provenance

Original CQL and synthetic test cases. The measure definition comes from:

- [Inpatient Rehabilitation Facility Quality Reporting Program: Claims-Based Measures Specifications Manual](https://www.cms.gov/files/document/1-irf-qrp-claims-based-measures-specifications-manual.pdf), December 2023, retrieved 2026-12-31. Section 5 defines the measure. The rules in this package follow it.
- [Inpatient Rehabilitation Facility Claims-Based Measures: Supplemental Codes and Covariates](https://www.cms.gov/files/zip/irf-qrp-claims-based-measures-supplemental-files.zip), 2023, retrieved 2026-12-31. A zip file with a workbook. Table 1 has the preventable diagnoses, table 2 the additions to the planned admissions for post-acute care, table 3 the surgical categories and table 4 the cancer categories.
- [2024 Hospital-Wide Readmission files, code specifications and map from AHRQ categories to ICD-10 codes](https://qualitynet.cms.gov/inpatient/measures/readmission/resources), 13.0, 2024, retrieved 2026-12-31. The hospital lists of the Planned Readmission Algorithm version 4.0, and the category map used to expand and check the lists for rehabilitation.
- [Measure Specifications for Measures in the Fiscal Year 2017 Inpatient Rehabilitation Facility Quality Reporting Program Final Rule](https://www.cms.gov/Medicare/Quality-Initiatives-Patient-Assessment-Instruments/IRF-Quality-Reporting/Downloads/Measure-Specifications-for-FY17-IRF-QRP-Final-Rule.pdf), July 2016, retrieved 2026-12-31. The first specification. Used for the reasons behind the measure and for comparison. Where it differs from the manual, the manual is followed.
- [Home Health Measure Code Lists: Potentially Preventable Readmission, Discharge to Community and Potentially Preventable Hospitalization](https://www.cms.gov/files/zip/hh-ppr-dtc-pph-ffs-only-code-lists-cy2026-zip.zip), Calendar year 2026, retrieved 2026-12-31. Used only for planned admission codes that began after the 2023 workbook.
- [2026 CCS to ICD-10 Mappings](https://qualitynet.cms.gov/files/6a0dd165b58870567d26e47e?filename=2026_CCStoICD10_Mappings.xlsx), 2026, retrieved 2026-12-31. Used to expand clinical categories into ICD-10 codes.
- [State Operations Manual, chapter 2, section 2779](https://www.cms.gov/Regulations-and-Guidance/Guidance/Manuals/downloads/som107c02.pdf), Sections revised 2020 and 2024, retrieved 2026-12-31. Certification number ranges for kinds of facility, and the state codes.
