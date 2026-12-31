# Skilled Nursing Facility (SNF) Healthcare-Associated Infections (HAI) Requiring Hospitalization

> Draft written by AI agents from the public specification named below, and reviewed by AI agents.
> No clinician and no measure steward has reviewed it. Do not use it for reporting or for care.

## Intent

The share of skilled nursing stays, for people on Medicare who had been in a hospital, that led to a hospital admission for an infection acquired during skilled nursing.

CMS programs that list this measure: Skilled Nursing Facility Quality Reporting Program, Skilled Nursing Facility Value-Based Purchasing Program. CMS Measures Inventory Tool (CMIT) measure ID 00680. Steward: Centers for Medicare & Medicaid Services.
The steward did not write, review or endorse this package.

### Why it is measured

Infections acquired in care lengthen illness, raise costs and can be fatal. Most can be prevented with good infection control. CMS found that about 6 in 100 skilled nursing stays led to a hospital admission for such an infection, most often sepsis.

### What this package computes

The unadjusted patient-level part of the measure: which skilled nursing stays are index stays, which are excluded, and which led to a hospital admission for an infection. The rate it gives is an observed, unadjusted rate. CMS publishes a risk-standardized rate, which comes from a statistical model fitted to every facility in the country, and this package does not compute it. Never present the result as the CMS measure rate.

## How the specification was read

- The unit counted is the skilled nursing stay. Facilities bill by the month, so claims from one facility with the same admission date are one stay. The last claim stands for it and gives the discharge status.
- A stay whose last claim says that the person is still a patient (status 30) is counted, and the last day on that claim is the end of the stay. This is the rule in the 2021 report. The 2026 report selects stays by discharge date and does not say what to do when there is none. Such stays include people who remain in the building after their covered days end.
- A skilled nursing stay is recognized by the CMS certification number: last four digits 5000 to 6499, or U, W or Z in the third place for swing beds. Z is a critical access hospital, and those stays are excluded.
- The initial population is every skilled nursing stay that ends in the period. The report's reasons to remove a stay are denominator exclusions.
- The day of admission is day 1, so the fourth day is three days after it. Length of stay is the discharge date minus the admission date, and a stay of fewer than 4 days is excluded.
- Any acute care admission from the fourth day to three days after discharge is looked at, and not only the first one.
- An acute care hospital is a short-term or critical access hospital. Admissions to psychiatric, rehabilitation and long-term care hospitals do not count.
- The first two characters of a certification number are the state code. Newer state codes begin with a letter, such as A0, and hospitals with them count like any other. Section 2779A1 of the CMS State Operations Manual lists these codes.
- The infection must be the principal diagnosis and marked Y for present on admission. A missing mark, or any other value, does not count.
- An infection fewer than 14 days after the last hospital discharge does not count if that hospital stay had a diagnosis that the CMS table lists for the infection. The table is used as published and in one direction.
- The hospital stay before is the last acute stay of at least one night that ended in the 30 days up to the day skilled nursing began. It is also the stay used for the 14-day rule.
- The report does not give the status codes for a federal hospital. The codes used are 43 and 88.
- Enrollment is Part A or Medicare Advantage, from 365 days before admission to 3 days after discharge. After a death it is needed only until the date of death, which the report does not discuss.
- The facility's country is read from the certification number. State codes 56 (Canada), 59 (Mexico) and 99 (other countries) are outside the United States.
- The diagnoses of the hospital stay before are the principal and the other discharge diagnoses, on all the claims that bill the stay. The diagnosis given at admission is left out, because the report names principal and comorbid diagnoses.
- The report does not say which claim gives the infection when the later admission is billed in several claims. The last claim is read.

## Data needed

- ExplanationOfBenefit for skilled nursing and inpatient hospital claims, in the CARIN Blue Button shape: type, subType, billablePeriod, diagnosis with principal type, procedure, and supportingInfo for the admission period and discharge status
- The CMS certification number of each facility, on ExplanationOfBenefit.provider.identifier or on the Organization it points to, with system http://terminology.hl7.org/NamingSystem/CCN
- Coverage for each part of Medicare, with the part (Part A, Part B or Part C) in class.value and the dates in period
- ExplanationOfBenefit.diagnosis.onAdmission, the present on admission mark, on hospital claims
- Patient.birthDate and Patient.deceasedDateTime

## Terminology

The logic names codes directly and uses no value set.

## Run it

`pnpm oq test` on this directory translates `cql/SkilledNursingInfectionHospitalization.cql` and runs the 67 synthetic
cases in `tests/`. See [Running measures](../../../docs/running-measures.md).

## Known Limitations

- The result is unadjusted. It must not be used to compare facilities, because residents differ between them.
- A skilled nursing claim is recognized only by the CMS certification number. Claims without the number are not counted.
- Discharge status codes belong to the National Uniform Billing Committee. The terminology server does not hold them. The report names a federal hospital and gives no code, and the two values used here were not checked against the publisher's list, which is licensed.
- CMS also removes stays with contradictory records or with missing data for its statistical model. The claims used here do not show these reliably, so this package does not remove them.
- Stays in Medicare Advantage are part of the measure. They are found only if the plan's encounter records are supplied as claims.
- Supply claims from after the end of the period too. A stay that goes on past the period is recognized only by its later claim. Without that claim, the stay appears to end on the last day billed in the period and is counted a year early.
- The infection list is the CMS list for fiscal year 2025. Later years need the later list.
- The terminology server also does not hold the CARIN Blue Button code systems for claims, or the billing codes for revenue and type of bill that the test cases carry. Those codes are unchecked. The measure logic does not read the billing codes.

## Provenance

Original CQL and synthetic test cases. The measure definition comes from:

- [Skilled Nursing Facility (SNF) Healthcare-Associated Infections (HAI) Requiring Hospitalization Measure Technical Specification Report, with supplemental codes](https://www.cms.gov/files/zip/snfhai-technical-specification-report-zip.zip), September 2026, codes for fiscal year 2025, retrieved 2026-12-31. A zip file with the report and the workbook of codes. Table 1 of the workbook lists the infections and their related diagnoses.
- [Skilled Nursing Facility Healthcare-Associated Infections Requiring Hospitalization: Technical Report](https://www.cms.gov/files/document/snf-hai-technical-report.pdf), February 2021, retrieved 2026-12-31. The first report, read for details the current one leaves out.
- [Skilled Nursing Facility Quality Reporting Program: Claims-Based Measures Specifications Manual](https://www.cms.gov/files/document/snf-qrp-claims-based-measures-specifications-manual.pdf), December 2023, retrieved 2026-12-31. The version before this one, read for comparison.
- [State Operations Manual, chapter 2, section 2779](https://www.cms.gov/Regulations-and-Guidance/Guidance/Manuals/downloads/som107c02.pdf), Sections revised 2020 and 2024, retrieved 2026-12-31. Certification number ranges for kinds of facility, and the state codes.
