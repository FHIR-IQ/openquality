# Dialysis Patients on the Kidney Waitlist Each Month, and in Active Status, Clinician Group (PPPW and aPPPW)

> Draft written by AI agents from the public specification named below, and reviewed by AI agents.
> No clinician and no measure steward has reviewed it. Do not use it for reporting or for care.

## Intent

The share of patient-months, for dialysis patients under 75 in a practitioner group, in which the patient is on the waitlist for a kidney or kidney-pancreas transplant on the last day of the month. A second rate counts only patients whose listing is active on that day.

CMS programs that list this measure: MIPS. CMS Measures Inventory Tool (CMIT) measure ID 01702. Steward: Centers for Medicare & Medicaid Services.
The steward did not write, review or endorse this package.

### Why it is measured

Most patients wait years for a kidney from a deceased donor, and only a patient in active status can be offered one. Practitioners who manage dialysis can help patients stay healthy enough, and complete the tests they need, to remain listed and active.

### What this package computes

The observed, unadjusted, patient-level part of the measure: for one patient in one calendar month, whether the month is in the denominator, whether it is excluded, whether the patient was on the waitlist on the last day, and whether in active status. CMS adjusts both percentages with national statistical models, and this package does not. It also does not add months together. Never present either rate as the CMS measure rate. Waitlist status must be supplied: it is not in claims.

## How the specification was read

- The measure counts patient-months. The package evaluates one reporting month for one patient, so the measurement period must be one calendar month. A period of any other length puts nobody in the population. The test cases use March 2026.
- The first rate counts every listing, active or on hold. The second counts only active ones, and it is the one MIPS scores. Both use the same denominator and exclusions.
- This measure is not the facility measure with the same name (CMIT 00546). That one places patients by dialysis facility, has other exclusions and does not ask for active status. It has its own package, dialysis-kidney-transplant-waitlist.
- Waitlist status is not in claims. The specification names the transplant program or the Organ Procurement and Transplantation Network (OPTN) as the source. No FHIR profile for that registry was found, so the package uses a plain Condition with SNOMED CT 49201000175103, on waiting list for renal transplant, as the other waitlist packages here do. One Condition is one registration: onsetDateTime is the date of listing and abatementDateTime the date of removal. A kidney-pancreas listing uses the same code.
- A registration that is on hold stays a Condition that is active in FHIR, as in the other packages. So clinicalStatus cannot say whether the registration is active on the OPTN list, and it does not keep the dates of changes. No published code for that status was found either. The package reads it from an Observation with the same SNOMED CT code, a value of 55561003 (active) or 73425007 (inactive), and the date of the change in effectiveDateTime. This is a choice made here and not a published profile.
- The latest status dated from the day of listing to the last day of the month holds. If the records of that date disagree, active counts. A listing with no status in the data is on the waitlist but not in active status.
- The Observation names its registration in focus. Without a focus it speaks for all of the patient's registrations. A patient registered at several centers is active when one of the registrations is.
- M1272, reported in the month, also shows that the patient is on the waitlist, and M1268 that the patient is there in active status. M1268 meets both rates. M1270 and M1267 say the opposite and are not read, because without the other codes or a listing the answer is no anyway.
- The day of removal still counts as a day on the waitlist, as in the facility package. Otherwise a transplant on the last day of the month would count against the group.
- Dialysis under the monthly capitation payment is shown by M1269, or by a professional claim with CPT 90951 to 90970. The specification allows other codes with the same meaning. The calculation document leaves out months without a bill for that payment, so a month needs one of them. The range has the monthly codes and the daily codes for less than a full month of care.
- A service counts in the month of the first date on its claim line. The claims manual has a separate claim for each calendar month.
- The specification asks about the last day of the month, and a claim speaks of the month. A patient who died before the last day is not counted, and neither is one who had a kidney transplant on or after the date of the service and before the last day. A death or transplant on the last day keeps the month. M1269 speaks of the last day itself, so an earlier transplant does not cancel it.
- The specification does not allow telehealth. A monthly service or M1269 at place of service 02 or 10 does not put the month in the population. Another service in person does.
- Age is taken on the last day of the month. The specification has no minimum age, so children count.
- Skilled nursing care in the month is shown by M1274 or by a nursing home stay in MDS records with any day in the month, also for a resident who entered earlier. The day of discharge is not a day there.
- The specification also excludes patients who were in a skilled nursing facility within one year of starting dialysis, according to form CMS-2728. It does not say before or after. The form is filled in when dialysis begins, so the package reads it as the year up to and including that day. The sources are M1273, the dialysis setting on the form (LOINC 68442-3), and MDS records compared with the recorded start of dialysis (LOINC 68358-1). The exclusion holds for every month, so M1273 counts whatever its date.
- Form CMS-2728 also has an item about living in a nursing home now or in the last 10 years. No published code was found for it, and its time span is not the one the specification asks for, so it is not read.
- Hospice care excludes its month and the rest of the reporting period. The package takes that period to be the calendar year. Any hospice care from January 1 to the last day of the month excludes the month. The calculation document says from the month of admission forward and names no end. Hospice care that ended in an earlier year does not exclude.
- Dementia is shown only by M1271, dated on or before the last day of the month in any year. The calculation document says diagnosed in the prior calendar year instead, and the specification decides. Neither document lists diagnosis codes for it, and neither does the workbook that comes with the calculation document.

## Data needed

- Patient: birthDate, deceasedDateTime
- ExplanationOfBenefit for professional claims: type, billablePeriod, and item with productOrService, servicedDate or servicedPeriod, and locationCodeableConcept
- ExplanationOfBenefit for hospice claims in the calendar year: type of bill and billablePeriod
- Condition, one per waitlist registration: id, code (SNOMED CT 49201000175103), onsetDateTime (listed), abatementDateTime (removed), clinicalStatus, verificationStatus
- Observation for each change of waitlist status: status, code (SNOMED CT 49201000175103), effectiveDateTime, valueCodeableConcept (55561003 active or 73425007 inactive), focus (the Condition)
- Procedure for each kidney transplant: status, code (SNOMED CT), performed
- Observation with LOINC 68358-1 and valueDateTime, the date chronic dialysis began, and LOINC 68442-3 with a coded value, the dialysis setting, both from form CMS-2728
- Observation, one per MDS record, with its items as components, as in the library NursingHomeStays

## Terminology

The logic names codes directly and uses no value set.

## Run it

`pnpm oq test` on this directory translates `cql/ClinicianMonthlyDialysisWaitlist.cql` and runs the 74 synthetic
cases in `tests/`. See [Running measures](../../../docs/running-measures.md).

## Known Limitations

- National registry data is needed. Without OPTN waitlist records with their status changes, or the same facts from the transplant centers, every patient looks as if not listed or not active.
- The CMS result cannot be computed here. It divides the observed months by an adjusted number of months from a national model with age, many other conditions, dual eligibility, area deprivation and transplant center.
- The result is unadjusted. Do not use it to compare groups.
- To get an observed percentage, run every month of the year for every patient, then add up the numerators and the denominators after exclusions.
- The group is not known to the package. It must be given the patients and claims of one practitioner group. A patient who left the group during the month has to be removed first.
- The rule that a group with fewer than 11 patients does not report is not applied.
- Quality codes do not have to be sent on claims. A group that keeps this information elsewhere must map it to the codes first. Otherwise dementia is never excluded.
- A dementia diagnosis on a claim, a problem list or form CMS-2728 is not recognized. Report M1271 or remove those patients first.
- A patient who stopped dialysis during the month, for a reason other than death or transplant, is still counted when there is a claim for the month.
- A transplant that failed within the same month is missed unless a later service in the month shows dialysis again.
- A transplant that is coded only on a hospital claim, with CPT or ICD-10-PCS, is not seen.
- A problem-list entry made by a clinic is not a registration. Load the listings from the registry or a transplant center.
- If the start of dialysis is not recorded, an earlier nursing home stay cannot be compared with it and does not exclude.
- No published FHIR profile for MDS records was used. MDS submissions have to be converted first, to the shape the library NursingHomeStays describes. They do not separate skilled care from other nursing home care.
- The specification reserves all rights for its text. This package states the rules in its own words and does not reproduce that text, its flow charts or the tables of the national model. No CPT descriptor is copied either.
- The terminology server does not hold the bill type, revenue or CARIN Blue Button code systems, so those codes could not be looked up. They are read by the shared libraries or used in test claims, as code values only.

## Rights

The files in this package are offered under CC0-1.0. They are an independent implementation: the logic, the descriptions and the synthetic test cases were written for Open Quality from the facts of what the measure counts. The Centers for Medicare & Medicaid Services (CMS) is the steward of the measure. The University of Michigan Kidney Epidemiology and Cost Center developed it under contract to CMS, and the published specification reserves all rights. The specification is not copied or redistributed here, and CC0-1.0 does not cover it. Neither CMS nor the University of Michigan has reviewed or endorsed this package.

## Provenance

Original CQL and synthetic test cases. The measure definition comes from:

- [2026 MIPS Clinical Quality Measure 511, Percentage of Prevalent Patients Waitlisted for Kidney Transplant (PPPW) and in Active Status (aPPPW)](https://qpp.cms.gov/docs/QPP_quality_measure_specifications/CQM-Measures/2026_Measure_511_MIPSCQM.pdf), Version 10.0, December 2025, retrieved 2026-12-31. This decides every rule it states.
- [Percentage of Prevalent Patients Waitlisted (PPPW) and Percentage of Prevalent Patients Waitlisted in Active Status (aPPPW) Measures Calculation Descriptions](https://dialysisdata.org/sites/default/files/content/MIPS/PPPW_aPPPW_Measures_Calculation_Description_04042024.pdf), Version 3, April 4, 2024, retrieved 2026-12-31. The specification sends users to it for the calculation. Used for what places a patient-month in the measure and for what the model adjusts.
- [January 2026 Alpha-Numeric HCPCS File](https://www.cms.gov/files/zip/january-2026-alpha-numeric-hcpcs-file.zip), January 12, 2026, retrieved 2026-12-31. The meaning of each quality code was read in this file, which CMS publishes separately from the specification.
- [Medicare Claims Processing Manual, chapter 8, sections 140 to 140.4](https://www.cms.gov/regulations-and-guidance/guidance/manuals/downloads/clm104c08.pdf), Revision 13740, April 17, 2026, retrieved 2026-12-31. For what the monthly capitation payment covers and which dates of service its claims carry.
- [List of Medicare Telehealth Services, calendar year 2026](https://www.cms.gov/files/zip/list-telehealth-services-calendar-year-2026.zip), CY 2026 final list, retrieved 2026-12-31. For the code values CPT 90951 to 90970.
- [End Stage Renal Disease Medical Evidence Report, form CMS-2728-U3](https://www.cms.gov/medicare/cms-forms/cms-forms/downloads/cms2728.pdf), June 2025, retrieved 2026-12-31. Read for its items on nursing homes and on the dialysis setting.

Evidence cited by the specification:

- Tonelli M, et al. Systematic review: kidney transplantation compared with dialysis in clinically relevant outcomes. American Journal of Transplantation. 2011;11:2093-2109.
- Grams ME, et al. Trends in the inactive kidney transplant waitlist and implications for candidate survival. American Journal of Transplantation. 2013;13(4):1012-1018.
