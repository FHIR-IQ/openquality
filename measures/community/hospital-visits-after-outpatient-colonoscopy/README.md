# Hospital Visits After Colonoscopy in an Ambulatory Surgical Center

> Draft written by AI agents from the public specification named below, and reviewed by AI agents.
> No clinician and no measure steward has reviewed it. Do not use it for reporting or for care.

## Intent

The share of colonoscopies in ambulatory surgical centers, for people aged 65 and over with fee-for-service Medicare, that are followed by an unplanned hospital visit within 7 days. A hospital visit is an emergency visit, an observation stay or an unplanned admission.

CMS programs that list this measure: Ambulatory Surgical Center Quality Reporting. CMS Measures Inventory Tool (CMIT) measure ID 00253. Steward: Centers for Medicare & Medicaid Services.
The steward did not write, review or endorse this package.

### Why it is measured

Pain, bleeding, infection and other problems after a same-day procedure can send a patient to a hospital, and the facility that did the procedure often never hears of it. CMS reports the measure so that facilities can see these visits and prevent more of them.

### What this package computes

The unadjusted patient-level part of the measure: which colonoscopies are counted, which are excluded, and which are followed by an unplanned hospital visit. The share it gives is an observed, unadjusted rate. CMS publishes a risk-standardized rate, which comes from a statistical model fitted to every facility in the country, and this package does not compute it. Never present the result as the CMS measure rate. It covers ambulatory surgical centers only (ASC-12). The version for hospital outpatient departments (OP-32) has more exclusions and is not in this package.

## How the specification was read

- The unit counted is the procedure. One professional claim stands for all claims of the same date with a listed code and place of service 24, because the surgeon and the center each send one. CMS counts the claim of the center. Data in the CARIN Blue Button shape has no standard field that tells the two apart, so either is accepted.
- A colonoscopy is not in the cohort when a high-risk colonoscopy code or a total colectomy code is billed for the same date on any professional or outpatient hospital claim. The report names only the high-risk codes. The dictionary lists the total colectomy codes beside them as a check on the data.
- A high-risk upper endoscopy excludes the colonoscopy when it is billed for the same date, on any professional or outpatient hospital claim.
- Inflammatory bowel disease or diverticulitis excludes in any diagnosis position, on any claim that ended in the 12 months before the colonoscopy or on its date, on the colonoscopy claim, and on a claim for a hospital visit on days 0 to 7. A planned admission is a hospital visit here.
- A colonoscopy followed by another on days 1 to 7 is excluded, and the later one is counted when it qualifies. The report says so. The questions and answers of the same year say instead that both count. This package follows the report and the Fall 2025 user guide. The later one can be in a center, a hospital outpatient department or an office.
- The later colonoscopy must have a code of the cohort list and no high-risk code for the same date. The report calls it the index procedure of the two, which a high-risk colonoscopy cannot be, and the questions and answers for hospital outpatient departments speak of another qualifying colonoscopy. The report and the user guide name the exclusion only as a subsequent colonoscopy or another colonoscopy, so CMS may also exclude a colonoscopy that a high-risk one follows. The first is counted here.
- A hospital visit on the day of the colonoscopy always counts, whatever the diagnosis. A table in the 2023 questions and answers for surgical centers takes a colonoscopy out of the cohort for an emergency visit that day at the same hospital without a complication of care, or for observation on the claim of the colonoscopy. The 2023 report for hospital outpatient departments limits those exclusions to colonoscopies done there. The report for surgical centers and the Fall 2025 user guide do not list them. A surgical center is not the hospital of the visit and sends its own claim, so this package does not apply them.
- The exclusion for enrollment makes no exception for a patient who died, because neither the report nor the user guide has one. It matters only when the Coverage dates end with the death.
- Day 0 is the day of the procedure. Visits count from day 0 through day 7. An admission on day 0 or day 1 always counts as unplanned, and one on days 2 to 7 counts when the planned admission algorithm does not call it planned. Emergency visits and observation stays are never planned.
- One outpatient hospital claim is one visit, dated by its first emergency or observation line. An emergency visit that went on to observation the next day is dated by the emergency visit, so it cannot count for two procedures. A visit that began before the day of the procedure does not count.
- Emergency visits and observation stays count from any outpatient hospital claim, because the CMS reports include rural emergency hospitals and give no rule to recognize them. Admissions count only to short-term acute care and critical access hospitals, recognized by the CMS certification number.
- The patient needs fee-for-service Part A and Part B for the 12 months that end the day before the procedure, and from the day of the procedure through day 7. A day in Medicare Advantage (Part C) is not a fee-for-service day, even when Part A and Part B are also in the data. Enrollment is read to the day.
- This measure uses longer lists for planned care than the surgery measures: 13 more procedure categories, and 5 more acute diagnosis codes. A script took both from the dictionary.
- The planned admission lists come from the shared library PlannedReadmission, which holds the 2026 lists. A script compared them with the 2025 lists in the data dictionary. They differ only in retired codes that the dictionary still shows and in 23 codes new since October 2024 (14 procedures, 9 diagnoses) that the dictionary does not have yet.

## Data needed

- ExplanationOfBenefit for professional claims, in the CARIN Blue Button shape: type, billablePeriod, diagnosis, and item with productOrService (CPT or HCPCS), servicedDate and place of service in locationCodeableConcept
- ExplanationOfBenefit for outpatient hospital claims: subType, and item with revenue, productOrService, servicedDate and quantity
- ExplanationOfBenefit for inpatient hospital claims: subType, diagnosis with principal type, procedure, and supportingInfo for the admission period
- The CMS certification number of the hospital, on ExplanationOfBenefit.provider.identifier or on the Organization it points to, with system http://terminology.hl7.org/NamingSystem/CCN
- Coverage for each part of Medicare, with the part (Part A, Part B or Part C) in class.value and the dates in period
- All claims with diagnoses from the 12 months before the colonoscopy
- Patient.birthDate

## Terminology

The logic names codes directly and uses no value set.

## Run it

`pnpm oq test` on this directory translates `cql/ColonoscopyHospitalVisits.cql` and runs the 74 synthetic
cases in `tests/`. See [Running measures](../../../docs/running-measures.md).

## Known Limitations

- The result is unadjusted. It must not be used to compare surgical centers, because patients differ between them.
- Visits to Veterans Affairs hospitals, and visits paid by a Medicare Advantage plan or another insurer, are not in Medicare fee-for-service claims.
- Revenue codes belong to the National Uniform Billing Committee and are used as code values only. The public terminology server does not hold them, so those that mean an emergency visit or observation were compared with the CMS data dictionary. The CARIN Blue Button codes, and the discharge status, type of bill and other revenue codes in the test cases, could not be checked on that server.
- CPT codes belong to the American Medical Association and are listed without descriptions. A script compared the code lists with the data dictionary.
- Two colonoscopies on one date count as one, and one claim with colonoscopies on two dates counts once, on the first.
- Two of the five extra acute diagnosis codes, I48.1 and I48.2, have been split into longer codes. The dictionary does not list the longer ones, so persistent and chronic atrial fibrillation do not make an admission acute here.
- The four ICD-10-PCS codes for total colectomy in the dictionary are not used, because a surgical center does not bill them.
- The code lists are for procedures from January 2023 to December 2025. Other years need their own lists. The dictionary was published in September 2025 and its cover names procedures through May 2025, so a later edition may change codes for the rest of the year.

## Provenance

Original CQL and synthetic test cases. The measure definition comes from:

- [Colonoscopy Measure Data Dictionary, ambulatory surgical centers](https://qualitynet.cms.gov/files/69a5d718cf8dd6ca0fb1f4e5?filename=ASCColonoscopy-PY2027-202509.xlsx), Payment year 2027, September 2025, retrieved 2026-12-31
- [2023 Measure Updates and Specifications Report: General Surgery, Orthopedic, Urology and Colonoscopy (in the zip file)](https://qualitynet.cms.gov/files/69a5e046cf8dd6ca0fb20a23?filename=ASC-12_CY25_PaymentDtrmn.pdf), 2023, retrieved 2026-12-31
- [Frequently Asked Questions on ASC-12, ASC-17, ASC-18 and ASC-19](https://qualitynet.cms.gov/files/6515cb1170a30f001c387f10?filename=CY23_ASC_12_17_18_19_FAQs.pdf), 2023, retrieved 2026-12-31
- [Fall 2025 Claims Detail Report User Guide, Ambulatory Surgical Center Quality Reporting](https://qualitynet.cms.gov/files/69a5d99644e09670457d1e8c?filename=Fall-2025-ASCQR-CDR-User-Guide.pdf), Fall 2025, retrieved 2026-12-31. Read for the exclusions in use now.
- [2026 CCS to ICD-10 Mappings (YNHHSC/CORE-modified AHRQ categories)](https://qualitynet.cms.gov/files/6a0dd165b58870567d26e47e?filename=2026_CCStoICD10_Mappings.xlsx), 6.0, retrieved 2026-12-31. Used to turn category numbers into ICD-10 codes.
- [Facility 7-Day Risk-Standardized Hospital Visit Rate after Outpatient Colonoscopy: Measure Technical Report](https://qualitynet.cms.gov/files/5d0d37ae764be766b010196e?filename=ClnscpyMsr_TechReport.pdf), 2014, retrieved 2026-12-31. Read for the data source and the reasons behind each rule.
