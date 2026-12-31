# Dialysis Patients on the Kidney Transplant Waitlist (PPPW)

> Draft written by AI agents from the public specification named below, and reviewed by AI agents.
> No clinician and no measure steward has reviewed it. Do not use it for reporting or for care.

## Intent

The share of patient-months, for people under 75 who are with a dialysis facility on the last day of the month, in which the patient is on the waitlist for a kidney or kidney-pancreas transplant on that day.

CMS programs that list this measure: End-Stage Renal Disease Quality Incentive Program. CMS Measures Inventory Tool (CMIT) measure ID 00546. Steward: Centers for Medicare & Medicaid Services.
The steward did not write, review or endorse this package.

### Why it is measured

A patient must be on the waitlist to receive a kidney from a deceased donor. Dialysis facilities can explain transplantation, refer patients for evaluation, and help them stay healthy enough to remain listed. Rates differ widely between regions and facilities, which suggests that many could do better.

### What this package computes

The observed, unadjusted, patient-level part of the measure: for one patient in one calendar month, whether the month is in the denominator, whether it is excluded, and whether the patient was on the waitlist on the last day. CMS adjusts each facility's percentage for age with a national statistical model, and this package does not. It also does not apply the facility exclusions or add months together. Never present the result as the CMS measure rate. Waitlist status must be supplied: it is not in claims.

## How the specification was read

- The measure counts patient-months. The package evaluates one reporting month for one patient, so the measurement period must be one calendar month. A period of any other length puts nobody in the population. The test cases use March 2026.
- Waitlist status is not in claims or in any nursing home or dialysis assessment. CMS takes it from the registry of the Organ Procurement and Transplantation Network (OPTN). No FHIR profile for that registry was found, so the package uses a plain Condition with SNOMED CT 49201000175103, on waiting list for renal transplant. It was chosen because a Condition holds what the measure needs: the date of listing (onsetDateTime), the date of removal (abatementDateTime) and whether it still holds (clinicalStatus).
- One Condition is one registration. A patient registered at several centers has several, and any one of them is enough.
- The specification counts any kidney or kidney-pancreas listing. A kidney-pancreas listing is written with the same code, because that patient waits for a kidney too.
- The measure does not ask for active status. A registration that is on hold (inactive on the OPTN list) counts, and must be sent as a Condition that is still active in FHIR.
- The day of removal still counts as a day on the waitlist, so a patient removed on the last day of the month is in the numerator. The specification asks, as of the last day, both who is with the facility and who is on the waitlist, and does not say how to read a date that ends on that day. The package reads both end dates the same way. Otherwise a patient transplanted on the last day would be with the facility but not on the waitlist, and the transplant would count against the facility.
- A listing whose Condition is no longer active and has no removal date is not counted, because it is not known to last to the end of the month.
- EQRS, the CMS system that places patients at facilities, has no FHIR profile. A dialysis prescription (ServiceRequest) stands for a treatment record, as in the other dialysis packages here: dialysis type, dates, and the facility as performer. It counts if it is active, or completed with an end date.
- The patient must have a prescription that covers the last day of the month and names a performer. The facility at the start of the month does not matter.
- The specification asks for no minimum time on dialysis or at the facility and no minimum age, so neither is tested.
- Hemodialysis, hemodiafiltration and peritoneal dialysis all count, in a center or at home.
- A patient who died before the last day of the month is not with a facility on that day. A death on the last day keeps the month, because the manual removes only data dated after the death.
- The specification excludes patients admitted to a skilled nursing facility in the month. The manual names nursing home status in the current month as the data element, so any day in a nursing home in the month excludes it, also for a resident who entered earlier. The stays come from MDS records, which do not separate skilled care from other nursing home care.
- The day of discharge from a nursing home is not a day there, as the shared library NursingHomeStays reads it. A patient discharged on the first day of the month is not excluded.
- Hospice care is read from hospice claims, by type of bill. Any day of the claim in the month excludes it. That is the source the manual names.
- Patients who were in a nursing home when dialysis began or before are excluded, according to form CMS-2728. The form has two items for this. The dialysis setting has a LOINC code (68442-3) and is read directly. The other item asks about a nursing home now or in the last 10 years. No published code was found for it, so the package reads the MDS records instead: any day in a nursing home from 10 years before dialysis began through the day it began.
- The date dialysis began is the earlier of a recorded date (LOINC 68358-1, an item of the same form) and the start of the first dialysis prescription in the data.
- The denominator equals the initial population, and excluded months are reported in the denominator and in the exclusions. Subtract the exclusions to get the denominator the specification uses.

## Data needed

- Patient: birthDate, deceasedDateTime
- Condition, one per waitlist registration: code (SNOMED CT 49201000175103), onsetDateTime (listed), abatementDateTime (removed), clinicalStatus, verificationStatus
- ServiceRequest: status, intent, code, performer, occurrence, for every dialysis prescription
- Observation: LOINC 68358-1 with valueDateTime, the date chronic dialysis began, and LOINC 68442-3 with a coded value, the dialysis setting, both from form CMS-2728
- Observation, one per MDS record, with its items as components, as in the library NursingHomeStays
- ExplanationOfBenefit for hospice claims: type of bill and billablePeriod

## Terminology

The logic names codes directly and uses no value set.

## Run it

`pnpm oq test` on this directory translates `cql/DialysisKidneyTransplantWaitlist.cql` and runs the 52 synthetic
cases in `tests/`. See [Running measures](../../../docs/running-measures.md).

## Known Limitations

- National registry data is needed. Without OPTN waitlist records, or the same facts from the transplant centers, this package cannot give a useful answer: every patient looks as if not listed.
- A problem-list entry made by a clinic is not a registration. It can stay after the patient was removed, or stand for a patient who was only referred. Load the listings from the registry or a transplant center.
- The result is unadjusted. Do not use it to compare facilities, because patients differ in age, and do not compare it with the published CMS percentage. The version CMS uses for its public dialysis facility measures also adjusts, in the 2027 manual, for other conditions, area deprivation, dual eligibility and transplant center.
- To get an observed percentage, run every month of the year for every patient, then add up the numerators and the denominators after exclusions.
- The facility exclusions are not applied: fewer than 11 eligible patients in the year, and months with a granted extraordinary circumstances exception.
- The package does not say which facility the month belongs to. When prescriptions from two facilities both cover the last day, it counts the month once.
- CMS also uses dialysis claims to place patients at facilities. This package reads only prescriptions.
- A kidney transplant does not end the month by itself. The dialysis prescription must be completed with its end date and the listing must have its removal date. If the listing ended before the last day and the prescription is still open, the month counts as not listed.
- A nursing home box ticked on form CMS-2728 for a stay that is not in the MDS records is missed. MDS records from up to 10 years before dialysis began are needed.
- If the data hold no recorded start date and only recent prescriptions, dialysis seems to begin later than it did, and a nursing home stay from the years between can exclude a patient wrongly.
- No published FHIR profile for MDS records was used. MDS submissions have to be converted first, to the shape the library NursingHomeStays describes.
- The terminology server does not hold the bill type, revenue or CARIN Blue Button code systems, so those codes could not be looked up. They are read by the shared libraries or used in test claims, as code values only.

## Provenance

Original CQL and synthetic test cases. The measure definition comes from:

- [End-Stage Renal Disease Quality Incentive Program (ESRD QIP) Calendar Year 2026 Measure Technical Specifications](https://www.cms.gov/files/document/cy2026-final-rule-tech-specs-revised-04292026.pdf), last revised April 29, 2026, retrieved 2026-12-31. Pages 31 and 32. This is the specification of record for 2026 and it decides every rule it states.
- [CMS ESRD Measures Manual for the 2026 Performance Period](https://www.cms.gov/files/document/esrd-measures-manual-v11-2.pdf), Version 11.2, April 2026, retrieved 2026-12-31. Section 2.16, for data sources and details the technical specifications leave open.
- [CMS ESRD Measures Manual for the 2027 Performance Period](https://www.cms.gov/files/document/esrd-measures-manual-v12-1.pdf), Version 12.1, November 2026, retrieved 2026-12-31. Section 2.16, compared with version 11.2. It words one exclusion differently. For a patient who was in a skilled nursing facility when dialysis began or before, according to form CMS-2728, it says that the patient is excluded from that month. The package keeps the 2026 reading, which excludes every month of such a patient. The other patient-level rules are the same.
- [End Stage Renal Disease Medical Evidence Report, form CMS-2728-U3](https://www.cms.gov/medicare/cms-forms/cms-forms/downloads/cms2728.pdf), June 2025, retrieved 2026-12-31. Read for its items on nursing homes and on the dialysis setting.

Evidence cited by the specification:

- Ashby VB, et al. Geographic variability in access to primary kidney transplantation in the United States, 1996-2005. American Journal of Transplantation. 2007;7(5 Pt 2):1412-1423.
- Patzer RE, et al. Dialysis facility and network factors associated with low kidney transplantation rates among United States dialysis facilities. American Journal of Transplantation. 2014;14(7):1562-1572.
- Grams ME, et al. Trends in the inactive kidney transplant waitlist and implications for candidate survival. American Journal of Transplantation. 2013;13(4):1012-1018.
