# New Kidney Transplant Waitlistings Among Dialysis Patients, Clinician Group (PSWR)

> Draft written by AI agents from the public specification named below, and reviewed by AI agents.
> No clinician and no measure steward has reviewed it. Do not use it for reporting or for care.

## Intent

For dialysis patients under 75 in a practitioner group: whether their transplant waitlist status was documented, and whether in the year they were placed on the kidney or kidney-pancreas waitlist or received a kidney from a living donor.

CMS programs that list this measure: MIPS. CMS Measures Inventory Tool (CMIT) measure ID 01811. Steward: Centers for Medicare & Medicaid Services.
The steward did not write, review or endorse this package.

### Why it is measured

Being listed is the step before a transplant from a deceased donor. Practitioners who manage dialysis can explain transplantation, refer patients and help them through the evaluation. Many patients are not ready when dialysis begins, so the measure looks for new listings in every later year too.

### What this package computes

The observed, unadjusted, patient-level part of the measure. The first rate is the share of patients whose waitlist status was documented. The second finds the patients with an observed waitlist event. The measure's own result is a ratio of observed to expected events, and the expected number comes from a statistical model fitted to national data, which this package does not compute. Never present either rate as the CMS measure rate. Waitlist status must be supplied: it is not in claims.

## How the specification was read

- The specification has two parts. Part 1, documentation, is the first rate here. Part 2 is a ratio, and the second rate here gives only its observed events. Add up the numerators of the second rate to get the observed number. Its percentage is not a result the measure defines.
- The measurement period must be one calendar year. Any other period puts nobody in the population.
- The specification is not clear about the year. Its criteria and flow charts ask for dialysis services in the performance period. Its denominator text and note ask for dialysis in the period before, 2025 for the 2026 performance period. The package follows the criteria: dialysis, age, exclusions and events all belong to the one year evaluated. The calculation document does the same, and counts patients from the day they start dialysis in that year. To read it the other way, evaluate 2025.
- Waitlist status is not in claims. The specification names the transplant program or the Organ Procurement and Transplantation Network (OPTN) as the source. No FHIR profile for that registry was found, so the package uses a plain Condition with SNOMED CT 49201000175103, on waiting list for renal transplant. A Condition holds what the measure needs: the date of listing (onsetDateTime), the date of removal (abatementDateTime) and whether it still holds (clinicalStatus). One Condition is one registration, and a kidney-pancreas listing uses the same code.
- An event counts only while the patient could have one. The specification counts time at risk from the start or restart of dialysis, January 1 or removal from the waitlist, up to the event, death or December 31. So a patient who is on the waitlist all year is in the denominator and has no event.
- For the same reason, a living donor transplant in a patient who was already on the waitlist before January 1 is not an event. The short definition of an observed event, read alone, would count it. The ratio needs observed and expected events from the same time at risk, and this patient had none.
- A second registration while another lasts is not a new placement. Neither is a listing on the day another one ends, which is a move between centers. A listing on the day after a removal, or later, is a new placement.
- The rate counts patients, as the specification defines an observed event. A patient with two events in the year counts once.
- The calculation document also excludes patients who were listed or transplanted before dialysis first began. The specification does not have this exclusion. The package applies it to the second rate only, because the document describes the ratio. It needs a recorded date on which dialysis began (LOINC 68358-1).
- Where the two documents differ, the specification decides. Age is taken on January 1 and not on the first day at risk.
- Dialysis under the monthly capitation payment is shown by M1491, the code the specification gives, or by a professional claim with CPT 90951 to 90970. The specification allows other codes with the same meaning. That range has the monthly codes and the daily codes for less than a full month of care.
- A service counts from the first date on its claim line. The claims manual has the first month of dialysis billed from the day treatment began.
- The specification does not allow telehealth. A monthly service or M1491 at place of service 02 or 10 does not put a patient in the population. A patient with another one in person stays in. The specification removes these patients from the population and does not say that they were off dialysis, so a telehealth service still shows that the patient was on dialysis.
- Without a recorded date, dialysis is taken to begin with the first monthly service in the data, or with M1491 if that was reported earlier. With M1491 alone, the start is not known and the patient is taken to have been on dialysis all along.
- After a kidney transplant, a new listing or another living donor transplant is an event only when the patient was back on dialysis. A monthly service dated after the transplant and no later than the event shows that. So does M1491 when the transplant was in an earlier calendar year than the code. If M1491 was reported only after the event, it counts unless a monthly service in the data shows that dialysis began again later than the event. For a transplant in the same year M1491 is not enough, because it may stand for dialysis before the transplant.
- A living donor transplant is a completed Procedure with SNOMED CT 175901007. The other transplant codes are the SNOMED CT codes below transplant of kidney, without autotransplantation. They are used only to see a transplant before dialysis or a return to dialysis.
- Skilled nursing facility care is shown by M1486 or by a nursing home stay in MDS records with a day in the year. The specification names the MDS as a source. Someone who entered before the year and was still there is excluded too. The day of discharge is not a day there.
- Hospice care is shown by M1487 or by a hospice claim with a day in the year or the year before.
- Dementia is shown only by M1488. The specification lists no diagnosis codes for it, and neither does the workbook that comes with the calculation document.
- M1486, M1487 and M1488 count when their claim line is dated in the year evaluated. M1487 and M1488 cover that year and the one before, and a code does not say which of the two it means. One reported the year before could stand for care two years back, so it is not used.
- M1489 on a claim line dated in the year meets the first rate. Without it the status counts as not documented, whether or not M1490 was reported. A listing in the data does not stand for the group's documentation.

## Data needed

- Patient: birthDate, deceasedDateTime
- ExplanationOfBenefit for professional claims: type, billablePeriod, and item with productOrService, servicedDate or servicedPeriod, and locationCodeableConcept
- ExplanationOfBenefit for hospice claims in the year and the year before: type of bill and billablePeriod
- Condition, one per waitlist registration, with its whole history: code (SNOMED CT 49201000175103), onsetDateTime (listed), abatementDateTime (removed), clinicalStatus, verificationStatus
- Procedure for each kidney transplant: status, code (SNOMED CT), performed
- Observation with LOINC 68358-1 and valueDateTime, the date chronic dialysis began, from form CMS-2728
- Observation, one per MDS record, with its items as components, as in the library NursingHomeStays

## Terminology

The logic names codes directly and uses no value set.

## Run it

`pnpm oq test` on this directory translates `cql/ClinicianPrevalentDialysisWaitlist.cql` and runs the 76 synthetic
cases in `tests/`. See [Running measures](../../../docs/running-measures.md).

## Known Limitations

- National registry data is needed. Without OPTN waitlist records, or the same facts from the transplant program, the second rate finds no listings at all.
- The CMS result cannot be computed here. It divides the observed events by expected events from a national model with age, time on dialysis, other conditions, income, area and transplant center.
- The result is unadjusted. Do not use it to compare groups.
- The group is not known to the package. It must be given the patients and claims of one practitioner group. CMS counts only time in the group, so an event before the patient joined or after the patient left has to be removed first.
- The group-level rules are not applied: status documented for at least 90% of patients before the ratio may be submitted, and no reporting for fewer than 11 patients or 2 expected events.
- Quality codes do not have to be sent on claims. A group that keeps this information elsewhere must map it to the codes first. Otherwise the first rate is zero and dementia is never excluded.
- A dementia diagnosis on a claim or problem list is not recognized. Report M1488 or remove those patients first.
- M1487 and M1488 must be reported again in each year evaluated. A patient reported with dementia only the year before stays in the denominator, even if the diagnosis was made in that year.
- When M1491 is the only sign of dialysis, the day on which it began or began again is not known. An event from before that day can then be counted.
- A problem-list entry made by a clinic is not a registration. Load the listings from the registry or a transplant center.
- If the start of dialysis is not recorded and no claims from the first month are in the data, a listing from before dialysis began can be counted wrongly or missed.
- A failed transplant is not recorded as such. Only a later monthly service shows the return to dialysis.
- A transplant that is coded only on a hospital claim, with CPT or ICD-10-PCS, is not seen. ICD-10-PCS does not say whether the donor was living.
- The terminology server holds the January 2025 HCPCS release, which is older than M1486 to M1491, and reports those codes as unknown. They were checked instead in the CMS January 2026 HCPCS file, which lists each one as added on 2026-01-01 with the meaning used here.
- The specification's copyright section names no owner of the measure. It says that the University of Michigan, which developed the measure for CMS, disclaims liability for third-party codes. No specification text and no CPT descriptor is copied here.
- No published FHIR profile for MDS records was used. MDS submissions have to be converted first, to the shape the library NursingHomeStays describes.
- The terminology server does not hold the bill type, revenue or CARIN Blue Button code systems, so those codes could not be looked up. They are read by the shared libraries or used in test claims, as code values only.

## Provenance

Original CQL and synthetic test cases. The measure definition comes from:

- [2026 MIPS Clinical Quality Measure 512, Prevalent Standardized Kidney Transplant Waitlist Ratio (PSWR)](https://qpp.cms.gov/docs/QPP_quality_measure_specifications/CQM-Measures/2026_Measure_512_MIPSCQM.pdf), Version 10.0, December 2025, retrieved 2026-12-31. This decides every rule it states.
- [Prevalent Standardized Waitlist Ratio (PSWR) Measure Calculation Description](https://dialysisdata.org/sites/default/files/content/MIPS/PSWR_Measure_Calculation_Description_052026.pdf), Version 1, November 6, 2025, retrieved 2026-12-31. The specification sends users to it for the calculation. Used for time at risk, one further exclusion and the worked example.
- [Medicare Claims Processing Manual, chapter 8, sections 140 to 140.4](https://www.cms.gov/regulations-and-guidance/guidance/manuals/downloads/clm104c08.pdf), Revision 13740, April 17, 2026, retrieved 2026-12-31. For what the monthly capitation payment covers and which dates of service its claims carry.
- [List of Medicare Telehealth Services, calendar year 2026](https://www.cms.gov/files/zip/list-telehealth-services-calendar-year-2026.zip), CY 2026 final list, retrieved 2026-12-31. For the code values CPT 90951 to 90970.

Evidence cited by the specification:

- Tonelli M, et al. Systematic review: kidney transplantation compared with dialysis in clinically relevant outcomes. American Journal of Transplantation. 2011;11:2093-2109.
- Melanson TA, et al. Variation in Waitlisting Rates at the Dialysis Facility Level in the Context of Goals for Improving Kidney Health in the United States. Kidney International Reports. 2021;6:1965-1968.
