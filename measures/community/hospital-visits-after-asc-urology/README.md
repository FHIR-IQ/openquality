# Hospital Visits After Urology Procedures in an Ambulatory Surgical Center

> Draft written by AI agents from the public specification named below, and reviewed by AI agents.
> No clinician and no measure steward has reviewed it. Do not use it for reporting or for care.

## Intent

The share of urology procedures in ambulatory surgical centers, for people aged 65 and over with fee-for-service Medicare, that are followed by an unplanned hospital visit within 7 days. A hospital visit is an emergency visit, an observation stay or an unplanned admission.

CMS programs that list this measure: Ambulatory Surgical Center Quality Reporting. CMS Measures Inventory Tool (CMIT) measure ID 00346. Steward: Centers for Medicare & Medicaid Services.
The steward did not write, review or endorse this package.

### Why it is measured

Pain, bleeding, infection and other problems after a same-day procedure can send a patient to a hospital, and the facility that did the procedure often never hears of it. CMS reports the measure so that facilities can see these visits and prevent more of them.

### What this package computes

The unadjusted patient-level part of the measure: which urology procedures are counted, which are excluded, and which are followed by an unplanned hospital visit. The share it gives is an observed, unadjusted rate. CMS publishes a risk-standardized ratio, which comes from a statistical model fitted to every facility in the country, and this package does not compute it. Never present the result as the CMS measure rate.

## How the specification was read

- The unit counted is the procedure. One professional claim stands for all claims of the same date with a listed code and place of service 24, because the surgeon and the center each send one. CMS counts the claim of the center. Data in the CARIN Blue Button shape has no standard field that tells the two apart, so either is accepted.
- The code list is the cohort table of the data dictionary. It includes one code that was removed for 2025 and is valid in 2024, because the period covers both years.
- The CMS reports keep a patient who did not live 7 days, and exclude one who did and lost fee-for-service enrollment. The Fall 2025 user guide words the exclusion as a patient who did not survive or was not enrolled. This package follows the reports, because dropping deaths would hide the worst outcomes and no report announces such a change.
- Living 7 days is read as no death on days 0 to 6.
- Day 0 is the day of the procedure. Visits count from day 0 through day 7. An admission on day 0 or day 1 always counts as unplanned, and one on days 2 to 7 counts when the planned admission algorithm does not call it planned. Emergency visits and observation stays are never planned.
- One outpatient hospital claim is one visit, dated by its first emergency or observation line. An emergency visit that went on to observation the next day is dated by the emergency visit, so it cannot count for two procedures. A visit that began before the day of the procedure does not count.
- Emergency visits and observation stays count from any outpatient hospital claim, because the CMS reports include rural emergency hospitals and give no rule to recognize them. Admissions count only to short-term acute care and critical access hospitals, recognized by the CMS certification number.
- The patient needs fee-for-service Part A and Part B for the 12 months that end the day before the procedure, and from the day of the procedure through day 7. A day in Medicare Advantage (Part C) is not a fee-for-service day, even when Part A and Part B are also in the data. Enrollment is read to the day.
- When another qualifying procedure follows within 7 days, both are counted, and each hospital visit belongs to one of them only. A visit on the day of the second belongs to the first. The CMS reports put the day of the next procedure in the first follow-up, and the questions and answers give a visit only to the nearest procedure before it. The claims do not show whether a visit that day came before or after the second procedure. An admission that day is therefore judged planned or unplanned by the days since the first procedure.
- A procedure that is excluded does not end the follow-up of another one and takes no visit from it, because CMS shares visits between index procedures only, and its glossary limits that term to procedures in the calculation. The reports give no example of this.
- The next procedure ends a follow-up also when it falls after the performance period.
- The planned admission lists come from the shared library PlannedReadmission, which holds the 2026 lists. A script compared them with the 2025 lists in the data dictionary. They differ only in retired codes that the dictionary still shows and in 23 codes new since October 2024 (14 procedures, 9 diagnoses) that the dictionary does not have yet.

## Data needed

- ExplanationOfBenefit for professional claims, in the CARIN Blue Button shape: type, billablePeriod, diagnosis, and item with productOrService (CPT or HCPCS), servicedDate and place of service in locationCodeableConcept
- ExplanationOfBenefit for outpatient hospital claims: subType, and item with revenue, productOrService, servicedDate and quantity
- ExplanationOfBenefit for inpatient hospital claims: subType, diagnosis with principal type, procedure, and supportingInfo for the admission period
- The CMS certification number of the hospital, on ExplanationOfBenefit.provider.identifier or on the Organization it points to, with system http://terminology.hl7.org/NamingSystem/CCN
- Coverage for each part of Medicare, with the part (Part A, Part B or Part C) in class.value and the dates in period
- Patient.birthDate and Patient.deceasedDateTime

## Terminology

The logic names codes directly and uses no value set.

## Run it

`pnpm oq test` on this directory translates `cql/UrologySurgeryCenterHospitalVisits.cql` and runs the 65 synthetic
cases in `tests/`. See [Running measures](../../../docs/running-measures.md).

## Known Limitations

- The result is unadjusted. It must not be used to compare surgical centers, because patients differ between them.
- Visits to Veterans Affairs hospitals, and visits paid by a Medicare Advantage plan or another insurer, are not in Medicare fee-for-service claims.
- Revenue codes belong to the National Uniform Billing Committee and are used as code values only. The public terminology server does not hold them, so those that mean an emergency visit or observation were compared with the CMS data dictionary. The CARIN Blue Button codes, and the discharge status, type of bill and other revenue codes in the test cases, could not be checked on that server.
- CPT codes belong to the American Medical Association and are listed without descriptions. A script compared the code lists with the data dictionary.
- Two procedures on one date in two different centers count as one, and one claim with procedures on two dates counts once, on the first.
- The code list is for procedures in 2024 and 2025. Other years need their own list. The dictionary was published in September 2025 and its cover names procedures through May 2025, so a later edition may change codes for the rest of the year.

## Provenance

Original CQL and synthetic test cases. The measure definition comes from:

- [Urology Measure Data Dictionary](https://qualitynet.cms.gov/files/69b3236b072b2f15e7e7a847?filename=ASCUrology-PY2027-202509.xlsx), Payment year 2027, September 2025, retrieved 2026-12-31
- [2023 Measure Updates and Specifications Report: General Surgery, Orthopedic, Urology and Colonoscopy (in the zip file)](https://qualitynet.cms.gov/files/69a5e046cf8dd6ca0fb20a23?filename=ASC-12_CY25_PaymentDtrmn.pdf), 2023, retrieved 2026-12-31
- [Frequently Asked Questions on ASC-12, ASC-17, ASC-18 and ASC-19](https://qualitynet.cms.gov/files/6515cb1170a30f001c387f10?filename=CY23_ASC_12_17_18_19_FAQs.pdf), 2023, retrieved 2026-12-31
- [Fall 2025 Claims Detail Report User Guide, Ambulatory Surgical Center Quality Reporting](https://qualitynet.cms.gov/files/69a5d99644e09670457d1e8c?filename=Fall-2025-ASCQR-CDR-User-Guide.pdf), Fall 2025, retrieved 2026-12-31. Read for the exclusions in use now.
- [Urology ASC Measure Technical Report](https://www.cms.gov/medicare/quality-initiatives-patient-assessment-instruments/hospitalqualityinits/downloads/version-10_hospital-visits_urology-asc-procedures_measure-technical-report_052017.pdf), 2017, retrieved 2026-12-31. Read for the data source and the reasons behind each rule.
