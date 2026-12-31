# Medication Continuation Following Inpatient Psychiatric Discharge

> Draft written by AI agents from the public specification named below, and reviewed by AI agents.
> No clinician and no measure steward has reviewed it. Do not use it for reporting or for care.

## Intent

Of adults discharged home from an inpatient psychiatric facility after treatment for major depressive disorder, schizophrenia or bipolar disorder, the share who were dispensed a listed drug for that condition from two days before discharge to 30 days after it.

CMS programs that list this measure: Inpatient Psychiatric Facility Quality Reporting Program. CMS Measures Inventory Tool (CMIT) measure ID 00438. Steward: Centers for Medicare & Medicaid Services.
The steward did not write, review or endorse this package.

### Why it is measured

Medication is the main treatment for these three conditions after a hospital stay. Stopping it early is linked to relapse, readmission and a higher risk of suicide. The measure shows whether the first fill happened when the patient moved from hospital to home.

### What this package computes

Computes the initial population, denominator, exclusions and the numerator for one patient from Medicare claims, enrollment and the date of death. One exclusion is incomplete: two electroconvulsive therapy codes that were valid only until September 30, 2023 are left out. The unit is the discharge, so one patient can count more than once. It does not compute a facility's score. The measure has no risk adjustment.

## How the specification was read

- Claims are read as ExplanationOfBenefit in the shape of the CARIN Blue Button profiles, because CMS calculates the measure from Medicare claims and QI-Core has no profile for that type.
- The manual does not say how to recognize an inpatient psychiatric facility in this section. The CMS Certification Number rules from the follow-up measure in the same manual are used.
- Home or home health care without a planned readmission is read as discharge status 01 or 06. Status 81 and 86 say the same places with a planned readmission, so they do not qualify.
- Alive during the follow-up period means no date of death up to and including day 30.
- Parts A and B must cover every day from admission to 30 days after discharge, and Part D every day from two days before discharge to 30 days after it. For a stay shorter than two days, Parts A and B must start two days before discharge.
- Fee-for-service means no Part C period on any of those days.
- Enrollment is read from Coverage in the shape of CMS Blue Button: one resource for each part, named in the plan class. An ended part has status cancelled and still counts for the time it covers.
- A drug is dispensed on the date of its pharmacy claim line. An injection counts on the date of a professional or hospital outpatient claim line with a listed HCPCS code. Injections during the hospital stay are on the inpatient claim and are not searched for.
- The drug must be listed for the patient's own principal condition. The codebook gives each code its conditions, and in this version many antidepressants and mood stabilizers are also listed for schizophrenia.
- The codebook lists J0401 twice for bipolar disorder, once beside aripiprazole lauroxil, whose own code J1944 is listed only for schizophrenia. The codebook is followed as written, so J1944 does not count for bipolar disorder.
- Two drug codes in the workbook have nine digits because a spreadsheet dropped their leading zeros. They are written here with 11 digits.
- Codebook rows marked Removed are left out. The manual's appendix says that 1,439 drug codes were added and 2,234 removed, but the workbook marks 2,234 rows Added and 1,439 Removed. The workbook's labels are followed, because they say which codes changed and the manual gives only counts. The labels also fit the data: for 18 of the 25 labelers with rows of both kinds, the Added rows have the higher product numbers, which are usually the newer ones. The two counts look exchanged in the manual.
- The codebook's drug list is followed as written, although the manual describes only oral forms and long-acting injections. A fill of doxepin cream, mirtazapine ointment, prochlorperazine suppositories, a selegiline or asenapine patch, or a short-acting injection such as haloperidol or ziprasidone therefore counts for the conditions that the codebook gives it.
- Secondary diagnoses are all diagnoses on the hospital claim that are not typed as principal or admitting. Pregnancy at discharge is read from them.
- The codebook lists CPT 90870 under both electroconvulsive therapy and magnetic stimulation, so the two treatments share one list.
- Electroconvulsive therapy with no date counts only when it is on the hospital claim itself.
- The initial population and the denominator are the same, because the specification gives one list of conditions.
- The manual heads this section Version 6.0, and its appendix calls the FY 2027 changes Version 7.0. The FY 2027 text and codebook are used.

## Data needed

- ExplanationOfBenefit (inpatient): status, use, type, subType, provider, billablePeriod, admission period, discharge status, diagnoses with their type, procedures
- ExplanationOfBenefit (pharmacy): status, use, type, and for each line the National Drug Code and date
- ExplanationOfBenefit (outpatient and professional): status, use, type, subType, and for each line the procedure code and date
- Organization: CMS Certification Number, when it is not on the claim
- Coverage: status, plan class, period
- Patient: birth date, date of death

## Terminology

The logic names codes directly and uses no value set.

## Run it

`pnpm oq test` on this directory translates `cql/MedicationContinuationAfterPsychiatricDischarge.cql` and runs the 85 synthetic
cases in `tests/`. See [Running measures](../../../docs/running-measures.md).

## Known Limitations

- Two electroconvulsive therapy procedure codes from the codebook, GZB1ZZZ and GZB3ZZZ, are left out, because this project uses only codes that its terminology server can confirm, and that server no longer holds them. They are in the CMS ICD-10-PCS file for 2023 and not in the file for 2024, so they were valid until September 30, 2023. A patient whose only such treatment from July 1 to September 30, 2023 has one of these codes should be excluded and is not.
- The 21,847 National Drug Codes are written into the CQL as lists of text, not as code declarations, because no published value set holds them and the codebook is the only source. They were copied by script. Only the drug codes used in the test cases were looked up on a terminology server.
- A drug code matches only with 11 digits and no hyphens, as on a Medicare pharmacy claim. Orders and dispensing records coded in RxNorm do not match.
- Discharge status codes belong to the National Uniform Billing Committee, and the CARIN Blue Button codes to its implementation guide. The public terminology server holds neither. Status 01, 06 and 81 were not checked against the committee's own list, which is sold under license. The https form of the HCPCS code system is also not on that server; each code was checked under the http form.
- ICD-10-CM codes are compared with their decimal point. Data that leaves the point out will not match.
- Claims must carry the CMS Certification Number, on the claim or on an Organization in the same data. Without it no stay is found.
- Coverage without a start date cannot show enrollment, and a Part C Coverage without a start date does not remove a patient.
- A patient marked as deceased with no date is left out, because survival through day 30 cannot be shown.
- Drugs paid for in cash or by another insurer leave no Medicare claim and are not seen. This is true of the CMS measure as well.
- The code lists are for discharges from July 1, 2023 to June 30, 2025. CMS changes them every year.

## Provenance

Original CQL and synthetic test cases. The measure definition comes from:

- [Inpatient Psychiatric Facility Quality Reporting Program: Claims-Based Measure Specifications (Section 3, MedCont)](https://qualitynet.cms.gov/files/6a60cef0019f383520f11ba0?filename=FY2027-IPFQR-CBM-SpecMan.pdf.pdf), FY 2027 payment determination, June 2026, retrieved 2026-12-31
- [FY 2027 MedCont codebook](https://qualitynet.cms.gov/files/6a60cf5e10de309ba0aac613?filename=FY2027_MedCont_CB.xlsx), June 19, 2026, for discharges July 1, 2023 to June 30, 2025, retrieved 2026-12-31. Every code list in the CQL comes from this workbook.
