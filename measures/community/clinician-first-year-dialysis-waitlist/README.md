# Kidney Waitlisting or Living Donor Transplant in the First Year of Dialysis, Clinician Group (FYSWR)

> Draft written by AI agents from the public specification named below, and reviewed by AI agents.
> No clinician and no measure steward has reviewed it. Do not use it for reporting or for care.

## Intent

For patients of a practitioner group who began dialysis in the year before, while under 75: whether their transplant waitlist status was documented, and whether within one year they were placed on the kidney or kidney-pancreas waitlist or received a kidney from a living donor.

CMS programs that list this measure: MIPS. CMS Measures Inventory Tool (CMIT) measure ID 01701. Steward: Centers for Medicare & Medicaid Services.
The steward did not write, review or endorse this package.

### Why it is measured

Time spent on dialysis before a transplant makes the outcome worse, so an early start matters. Practitioners who manage the first months of dialysis can explain transplantation, refer patients and help them through the evaluation. This measure looks only at patients who are new to dialysis.

### What this package computes

The observed, unadjusted, patient-level part of the measure. The first rate is the share of patients whose waitlist status was documented. The second finds the patients with an observed waitlist event. The measure's own result is a ratio of observed to expected events, and the expected number comes from a statistical model fitted to national data, which this package does not compute. Never present either rate as the CMS measure rate. Waitlist status must be supplied: it is not in claims.

## How the specification was read

- The specification has two parts. Part 1, documentation, is the first rate here. Part 2 is a ratio, and the second rate here gives only its observed events. Add up the numerators of the second rate to get the observed number. Its percentage is not a result the measure defines.
- The measurement period is the performance year, and it must be one calendar year. Any other period puts nobody in the population. The patients are those who began dialysis in the calendar year before it, so every patient's first year has ended when the period ends.
- The start of dialysis is LOINC 68358-1, the date chronic dialysis began, which is an item of form CMS-2728. The specification also asks that the first form was filled in (M1265). Having the date shows that, so M1265 is not read. M1265 alone does not give the date, so a patient with only that code is not in the population.
- When several dates are recorded, the earliest is the start. The form is also sent again later, for example after a failed transplant.
- Age is taken on the day dialysis began. The specification has no minimum age, so children count.
- One year is 365 days. The day dialysis began is day 0, and an event on day 365 still counts. The specification says both one year and 365 days after the start.
- An event on the day dialysis began counts. The exclusions ask for a listing or transplant before that day.
- The numerator needs a new placement on the waitlist or a living donor transplant. It does not matter whether the listing later ended. A deceased donor transplant without a listing in the data is not counted.
- Waitlist status is not in claims. The specification names the transplant program or the Organ Procurement and Transplantation Network (OPTN) as the source. No FHIR profile for that registry was found, so the package uses a plain Condition with SNOMED CT 49201000175103, on waiting list for renal transplant, as the other waitlist packages here do. One Condition is one registration, with the date of listing in onsetDateTime. A kidney-pancreas listing uses the same code.
- Any listing before dialysis began excludes the patient, also one that had ended by then.
- Any kidney transplant before dialysis began excludes the patient, from a living or a deceased donor. A living donor transplant is a completed Procedure with SNOMED CT 175901007. The other transplant codes are the SNOMED CT codes below transplant of kidney, without autotransplantation.
- The specification does not say when the stay in a skilled nursing facility must be. The calculation document says at the start of dialysis, and the package follows it. The sources are M1266, the dialysis setting on form CMS-2728 (LOINC 68442-3), and a nursing home stay in MDS records that includes the day dialysis began. The day of discharge is not a day there.
- Form CMS-2728 also has an item about living in a nursing home now or in the last 10 years. No published code was found for it, so it is not read.
- Hospice care excludes the patient on the day dialysis began or in the month of evaluation. The specification does not say which month that is for a measure that is evaluated once. The package takes the calendar month that holds the last day of the first year, because that is the day whose status the measure asks about. The calculation document mentions only the start of dialysis. Hospice care that lies wholly between the two does not exclude.
- The quality codes count from the day dialysis began to the end of the performance year. A code dated outside that time does not count. M1261, M1262, M1263 and M1266 each exclude as reported, because the code does not carry the date of the fact.
- M1259 meets the first rate. Without it the status counts as not documented, whether or not M1260 was reported. A listing in the data does not stand for the group's documentation. The specification names both the end of the first year and the end of the performance period, so the package accepts a report up to the later of the two.
- A patient who died in the first year stays in the denominator, because the measure counts that patient's days at risk. A listing dated after death is not an event.
- The specification is not open to telehealth. It selects patients by the date dialysis began and not by a service, so there is no place of service to test here.

## Data needed

- Patient: birthDate, deceasedDateTime
- Observation with LOINC 68358-1 and valueDateTime, the date chronic dialysis began, and LOINC 68442-3 with a coded value, the dialysis setting, both from form CMS-2728
- Condition, one per waitlist registration, with its whole history: code (SNOMED CT 49201000175103), onsetDateTime (listed), verificationStatus
- Procedure for each kidney transplant: status, code (SNOMED CT), performed
- ExplanationOfBenefit for professional claims with the quality codes: type, billablePeriod, and item with productOrService and servicedDate or servicedPeriod
- ExplanationOfBenefit for hospice claims: type of bill and billablePeriod
- Observation, one per MDS record, with its items as components, as in the library NursingHomeStays

## Terminology

The logic names codes directly and uses no value set.

## Run it

`pnpm oq test` on this directory translates `cql/ClinicianFirstYearDialysisWaitlist.cql` and runs the 57 synthetic
cases in `tests/`. See [Running measures](../../../docs/running-measures.md).

## Known Limitations

- National registry data is needed. Without OPTN waitlist records, or the same facts from the transplant program, the second rate finds no listings, and patients listed before dialysis are not excluded.
- The CMS result cannot be computed here. It divides the observed events by expected events from a national model with age, other conditions, dual eligibility, area deprivation and transplant center.
- The result is unadjusted. Do not use it to compare groups.
- The group is not known to the package. It must be given the patients of one practitioner group.
- The group-level rules are not applied: status documented for at least 90% of patients before the ratio may be submitted, and no reporting for fewer than 11 patients or 2 expected events.
- Quality codes do not have to be sent on claims. A group that keeps this information elsewhere must map it to the codes first. Otherwise the first rate is zero.
- A patient whose start of dialysis is not recorded is left out. The first dialysis claim is not used instead, because it shows only where the data begin.
- A problem-list entry made by a clinic is not a registration. Load the listings from the registry or a transplant center.
- A transplant that is coded only on a hospital claim, with CPT or ICD-10-PCS, is not seen. ICD-10-PCS does not say whether the donor was living.
- No published FHIR profile for MDS records was used. MDS submissions have to be converted first, to the shape the library NursingHomeStays describes. They do not separate skilled care from other nursing home care.
- The specification reserves all rights for its text. This package states the rules in its own words and does not reproduce that text, its flow charts or the tables of the national model.
- The terminology server does not hold the bill type, revenue or CARIN Blue Button code systems, so those codes could not be looked up. They are read by the shared libraries or used in test claims, as code values only.

## Rights

The files in this package are offered under CC0-1.0. They are an independent implementation: the logic, the descriptions and the synthetic test cases were written for Open Quality from the facts of what the measure counts. The Centers for Medicare & Medicaid Services (CMS) is the steward of the measure. The University of Michigan Kidney Epidemiology and Cost Center developed it under contract to CMS, and the published specification reserves all rights. The specification is not copied or redistributed here, and CC0-1.0 does not cover it. Neither CMS nor the University of Michigan has reviewed or endorsed this package.

## Provenance

Original CQL and synthetic test cases. The measure definition comes from:

- [2026 MIPS Clinical Quality Measure 510, First Year Standardized Kidney Transplant Waitlist Ratio (FYSWR)](https://qpp.cms.gov/docs/QPP_quality_measure_specifications/CQM-Measures/2026_Measure_510_MIPSCQM.pdf), Version 10.0, December 2025, retrieved 2026-12-31. This decides every rule it states.
- [First Year Standardized Waitlist Ratio (FYSWR) Measure Calculation Description](https://dialysisdata.org/sites/default/files/content/MIPS/FYSWR_Measure_Calculation_Description_04042024.pdf), Version 3, April 4, 2024, retrieved 2026-12-31. The specification sends users to it for the calculation. Used for time at risk and for the timing of the nursing facility exclusion.
- [January 2026 Alpha-Numeric HCPCS File](https://www.cms.gov/files/zip/january-2026-alpha-numeric-hcpcs-file.zip), January 12, 2026, retrieved 2026-12-31. The meaning of each quality code was read in this file, which CMS publishes separately from the specification.
- [End Stage Renal Disease Medical Evidence Report, form CMS-2728-U3](https://www.cms.gov/medicare/cms-forms/cms-forms/downloads/cms2728.pdf), June 2025, retrieved 2026-12-31. Read for its items on the start of dialysis, on nursing homes and on the dialysis setting.

Evidence cited by the specification:

- Tonelli M, et al. Systematic review: kidney transplantation compared with dialysis in clinically relevant outcomes. American Journal of Transplantation. 2011;11:2093-2109.
- Meier-Kriesche HU, Kaplan B. Waiting time on dialysis as the strongest modifiable risk factor for renal transplant outcomes. Transplantation. 2002;74(10):1377-1381.
