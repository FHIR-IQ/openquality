# Hospital Visits After Hospital Outpatient Surgery

> Draft written by AI agents from the public specification named below, and reviewed by AI agents.
> No clinician and no measure steward has reviewed it. Do not use it for reporting or for care.

## Intent

The share of same-day surgeries in hospital outpatient departments, for people aged 65 and over with fee-for-service Medicare, that are followed by an unplanned hospital visit within 7 days. A hospital visit is an emergency visit, an observation stay or an unplanned admission.

CMS programs that list this measure: Hospital Outpatient Quality Reporting. CMS Measures Inventory Tool (CMIT) measure ID 00344. Steward: Centers for Medicare & Medicaid Services.
The steward did not write, review or endorse this package.

### Why it is measured

Pain, bleeding, infection and other problems after same-day surgery can bring a patient back to a hospital or keep the patient there. CMS reports the measure so that hospitals can see these visits, some at other hospitals, and prevent more of them.

### What this package computes

The unadjusted patient-level part of the measure: which surgeries are counted, which are excluded, and which are followed by an unplanned hospital visit. The share it gives is an observed, unadjusted rate. CMS publishes a risk-standardized ratio, which comes from a statistical model fitted to every facility in the country, and this package does not compute it. Never present the result as the CMS measure rate.

## How the specification was read

- The unit counted is the surgery. One professional claim stands for all professional claims of the same date with a listed code and place of service 11, 19 or 22.
- The surgery must also be on a claim of an acute care hospital: an outpatient claim with a listed code for the same date. The two codes need not be the same one. Without such a claim, an admission 0 to 3 days after the surgery takes its place, because Medicare then pays for the surgery as part of the stay. That second rule needs place of service 19 or 22, since an office has no such link to a hospital.
- A surgery is not in the cohort when a high-risk code is billed for the same date on any claim. Eye surgery needs no rule of its own, because no code on the list of eye surgeries is on the cohort list.
- The 2024 release notes say that a same-day admission on a separate claim without a complication of care became an exclusion in September 2024. The user guides since then (March 2025, Fall 2025 and the 2026 facility report) still list five exclusions without it, and the flowchart in the same release notes does not show it. The questions and answers of 2023, before the change, count such an admission as a visit. This package does not apply it, so a same-day unplanned admission counts.
- Two rules compare the emergency visit with the hospital claim that holds the surgery. On another claim of the same hospital, a visit that day excludes the surgery. On the same claim, a visit that day or earlier does. A complication of care as the principal diagnosis lifts both rules for a visit on the day itself, and not for an earlier one.
- The lines of an inpatient claim often have no date. When the surgery was paid as part of a stay and the emergency line has no date, the visit is put on the day of admission, because the visit led to the stay. The first day of the claim is not used, because it can be the day of the surgery itself, and CMS stopped dating emergency visits by it in 2020.
- Observation on the same outpatient claim as the surgery excludes it, on any date.
- The exclusion for enrollment makes no exception for a patient who died, because neither the report nor the user guide has one. It matters only when the Coverage dates end with the death.
- Day 0 is the day of the procedure. Visits count from day 0 through day 7. An admission on day 0 or day 1 always counts as unplanned, and one on days 2 to 7 counts when the planned admission algorithm does not call it planned. Emergency visits and observation stays are never planned.
- One outpatient hospital claim is one visit, dated by its first emergency or observation line. An emergency visit that went on to observation the next day is dated by the emergency visit, so it cannot count for two procedures. A visit that began before the day of the procedure does not count.
- Emergency visits and observation stays count from any outpatient hospital claim, because the CMS reports include rural emergency hospitals and give no rule to recognize them. Admissions count only to short-term acute care and critical access hospitals, recognized by the CMS certification number.
- The patient needs fee-for-service Part A and Part B for the 12 months that end the day before the procedure, and from the day of the procedure through day 7. A day in Medicare Advantage (Part C) is not a fee-for-service day, even when Part A and Part B are also in the data. Enrollment is read to the day.
- When another qualifying procedure follows within 7 days, both are counted, and each hospital visit belongs to one of them only. A visit on the day of the second belongs to the first. The CMS reports put the day of the next procedure in the first follow-up, and the questions and answers give a visit only to the nearest procedure before it. The claims do not show whether a visit that day came before or after the second procedure. An admission that day is therefore judged planned or unplanned by the days since the first procedure.
- A procedure that is excluded does not end the follow-up of another one and takes no visit from it, because CMS shares visits between index procedures only, and its glossary limits that term to procedures in the calculation. The reports give no example of this.
- The next surgery ends a follow-up also when it falls after the performance period.
- The dictionary marks each code with the years it is valid for. Only the codes for 2025 are used here, because some codes that were high-risk before are cohort codes now.
- The planned admission lists come from the shared library PlannedReadmission, which holds the 2026 lists. A script compared them with the 2025 lists in the data dictionary. They differ only in retired codes that the dictionary still shows and in 23 codes new since October 2024 (14 procedures, 9 diagnoses) that the dictionary does not have yet.

## Data needed

- ExplanationOfBenefit for professional claims, in the CARIN Blue Button shape: type, billablePeriod, diagnosis, and item with productOrService (CPT or HCPCS), servicedDate and place of service in locationCodeableConcept
- ExplanationOfBenefit for outpatient hospital claims: subType, and item with revenue, productOrService, servicedDate and quantity
- ExplanationOfBenefit for inpatient hospital claims: subType, diagnosis with principal type, procedure, and supportingInfo for the admission period
- The CMS certification number of the hospital, on ExplanationOfBenefit.provider.identifier or on the Organization it points to, with system http://terminology.hl7.org/NamingSystem/CCN
- Coverage for each part of Medicare, with the part (Part A, Part B or Part C) in class.value and the dates in period
- Patient.birthDate

## Terminology

The logic names codes directly and uses no value set.

## Run it

`pnpm oq test` on this directory translates `cql/OutpatientSurgeryHospitalVisits.cql` and runs the 94 synthetic
cases in `tests/`. See [Running measures](../../../docs/running-measures.md).

## Known Limitations

- The result is unadjusted. It must not be used to compare hospitals, because patients differ between them.
- Visits to Veterans Affairs hospitals, and visits paid by a Medicare Advantage plan or another insurer, are not in Medicare fee-for-service claims.
- Revenue codes belong to the National Uniform Billing Committee and are used as code values only. The public terminology server does not hold them, so those that mean an emergency visit or observation were compared with the CMS data dictionary. The CARIN Blue Button codes, and the discharge status, type of bill and other revenue codes in the test cases, could not be checked on that server.
- CPT codes belong to the American Medical Association and are listed without descriptions. A script compared the code lists with the data dictionary.
- CMS has announced a sixth exclusion, for a same-day admission on a separate claim, that this package does not apply. If CMS applies it, its count of surgeries and of visits is lower than the one here.
- The CMS program leaves out some hospitals, such as cancer hospitals that are paid outside the outpatient system. The specification gives no list of them, so they are not left out here.
- When a stay holds the surgery and its emergency line has no date, a visit that began before the day of admission cannot be seen. A surgery that followed such a visit is then counted instead of excluded.
- Two surgeries on one date in two different hospitals count as one, and one claim with surgeries on two dates counts once, on the first.
- The code lists are for surgeries in 2025. Other years need their own lists. The dictionary was published in September 2025 and its cover names surgeries through May 2025, so a later edition may change codes for the rest of the year.

## Provenance

Original CQL and synthetic test cases. The measure definition comes from:

- [Outpatient Surgery Measure Data Dictionary](https://qualitynet.cms.gov/files/69b583ba27a46d77890cf6b8?filename=OQR_Surgery_PY2027_202509.xlsx), Payment year 2027, September 2025, retrieved 2026-12-31
- [2023 Measure Updates and Specifications Report: Surgery, Chemotherapy and Colonoscopy (in the zip file)](https://qualitynet.cms.gov/files/69b4473c60cb3bcc37b4aa2b?filename=2025_op-36_PaymentDtrmn.zip), 2023, retrieved 2026-12-31
- [2024 Surgery Measure Release Notes](https://qualitynet.cms.gov/files/6721252bb30d8edd389ff4ff?filename=2024_OQR_Surgery_ReleaseNotes.pdf), 2024, retrieved 2026-12-31
- [Frequently Asked Questions on OP-32, OP-35 and OP-36](https://qualitynet.cms.gov/files/651705b070a30f001c387f69?filename=CY23_OP_32_35_36_FAQ.pdf), 2023, retrieved 2026-12-31
- [Fall 2025 Claims Detail Report User Guide, Hospital Outpatient Quality Reporting](https://qualitynet.cms.gov/files/69b33930072b2f15e7e7cb0c?filename=Fall-2025-Hospital-OQR-CDR-User-Guide.pdf), Fall 2025, retrieved 2026-12-31. Read for the exclusions in use now.
- [2026 CCS to ICD-10 Mappings (YNHHSC/CORE-modified AHRQ categories)](https://qualitynet.cms.gov/files/6a0dd165b58870567d26e47e?filename=2026_CCStoICD10_Mappings.xlsx), 6.0, retrieved 2026-12-31. Used to turn category numbers into ICD-10 codes.
- [Hospital Visits after Hospital Outpatient Surgery Measure Technical Report](https://www.cms.gov/medicare/quality-initiatives-patient-assessment-instruments/hospitalqualityinits/downloads/hospital-visits-after-hospital-outpatient-surgery-measure.pdf), 2016, retrieved 2026-12-31. Read for the data source and the reasons behind each rule.
