# Dialysis Patients: Hospitalizations and Time at Risk

> Draft written by AI agents from the public specification named below, and reviewed by AI agents.
> No clinician and no measure steward has reviewed it. Do not use it for reporting or for care.

## Intent

Hospital admissions of dialysis patients, and the days on which each dialysis facility answers for them. The first divided by the second is a rate per patient-year. A lower rate is better.

CMS programs that list this measure: End-Stage Renal Disease Quality Incentive Program, Care Compare. CMS Measures Inventory Tool (CMIT) measure ID 00695. Steward: Centers for Medicare & Medicaid Services.
The steward did not write, review or endorse this package.

### Why it is measured

Dialysis patients go to the hospital often: the manual reports close to two admissions a year for each patient, and about 40 percent of what Medicare spends on people with kidney failure. Facilities can act on some of the causes.

### What this package computes

The unadjusted patient-level part of the measure: which facility answers for the patient on each day, which of those days are at risk, and the hospital admissions on them. The rate it gives is an observed, unadjusted rate. CMS publishes the Standardized Hospitalization Ratio, which divides the admissions by the number expected from a statistical model of every facility in the country, and this package does not compute it. Never present the result as the CMS measure rate.

## How the specification was read

- The measure compares admissions with time. A FHIR ratio counts members of two populations and not days, so the measure is written as two sums over the same entries: days at risk in the first group and hospitalizations in the second. The observed rate for a patient-year is the second sum divided by the first, times 365.25. The other groups show the same values as counts of entries.
- An entry is one dialysis facility that answers for the patient in the period. The first dialysis prescription at that facility stands for it, so a patient who moved can have two entries or more.
- CMS takes the treatment history from its ESRD Quality Reporting System (EQRS). Those records have no FHIR profile. As in the other dialysis packages here, a dialysis prescription (ServiceRequest) holds the same facts: the facility as performer, and the start and end dates. It counts if it is active, or completed with an end date.
- The manual names no codes for dialysis. The dialysis types are the SNOMED CT codes of the other dialysis packages, and the kind of dialysis makes no difference here.
- Time on treatment starts at the earliest of three dates: a recorded date on which chronic dialysis began (LOINC 68358-1, the date asked for on form CMS-2728), the first dialysis prescription at any facility, and the first kidney transplant. That day is day 1 and time at risk can begin on day 91, because the text of the manual leaves out the first 90 days. The flowchart says more than 90 days since the start, which could be read as one day later.
- The first 60 days at a facility do not count, so it answers from the 61st day of unbroken treatment there. Treatment must have lasted at least 60 days.
- When a patient moves, the first facility answers for 60 more days, and the new one from the day after that. The same 60 days follow when dialysis stops for any reason: recovery, withdrawal, or a record that ends.
- After two moves within 60 days, the facility in the middle never answers for the patient. The one before it still does for 60 days after the patient left, as the flowchart shows, and then nobody does until 60 days at the last one have passed. A short stay at another facility and a return is read the same way, because the manual makes no exception for it.
- When prescriptions at two facilities cover one day, the patient has moved to the facility whose prescription began later. If both began on the same day, no facility answers. The manual does not discuss this.
- A day without a prescription ends the treatment. If treatment at the same facility starts again, the 60 days start again.
- Time ends three days before a kidney transplant: for a transplant on June 10, June 6 is the last day. A transplant also ends the dialysis before it. Only a prescription that begins after the transplant shows a return to dialysis.
- The day of death is the last day at risk.
- A month counts when it, or one of the two months before it, has an inpatient claim or at least 1,200 dollars of Medicare-paid dialysis claims. A month with any day in a Medicare Advantage plan counts too.
- A dialysis claim is an outpatient institutional claim with type of bill 072x, which the manual uses for dialysis facilities. Its month is the month of its last day. The payments of all such claims in one month are added.
- An inpatient claim here is any inpatient institutional claim, from a hospital or a skilled nursing facility, as the manual says. A claim that runs over several months counts for each of them.
- The manual leaves out patients after a year without any sign of dialysis. Here that needs no rule of its own: time ends 60 days after the last prescription, and an active prescription is a sign of dialysis.
- The manual counts all inpatient hospital admissions and names no kind of hospital. All hospitals count here, including psychiatric, rehabilitation and long-term care hospitals. They are recognized by type of bill 011x. Skilled nursing facilities do not count.
- The date of a hospitalization is the day of admission. Days in the hospital stay in the time at risk, because the manual does not take them out.
- Claims from one hospital with the same admission date are one stay. The exception is a stay that begins and ends on that day, which is a stay of its own, as in the other claims packages here.
- A transfer to another hospital is a second admission. The manual says to count every hospitalization and has no rule for transfers in this measure.
- The first hospital stay of a patient with a COVID-19 diagnosis (B97.29, J12.82 or U07.1, in any position) from February 20, 2020 is not counted, as the manual says for the Quality Incentive Program. Later ones are. The days of that stay remain at risk. Whether a stay falls after that date is read from its admission date.

## Data needed

- ServiceRequest for each dialysis prescription: status, intent, code, performer (the facility), and occurrencePeriod or occurrenceTiming.repeat.boundsPeriod
- Observation: LOINC 68358-1 with valueDateTime, the date chronic dialysis began, if known
- Procedure for a kidney transplant: status, code, performed
- ExplanationOfBenefit for inpatient claims of hospitals and skilled nursing facilities, in the CARIN Blue Button shape: type, subType, billablePeriod, diagnosis, procedure, and supportingInfo for the admission period, discharge status and type of bill
- ExplanationOfBenefit for dialysis facility claims: billablePeriod, payment.amount and supportingInfo for the type of bill
- The CMS certification number of the hospital, on ExplanationOfBenefit.provider.identifier or on the Organization it points to, with system http://terminology.hl7.org/NamingSystem/CCN
- Coverage for Medicare Advantage, with Part C in class.value and the dates in period
- Patient.deceasedDateTime

## Terminology

The logic names codes directly and uses no value set.

## Run it

`pnpm oq test` on this directory translates `cql/DialysisHospitalizations.cql` and runs the 68 synthetic
cases in `tests/`. See [Running measures](../../../docs/running-measures.md).

## Known Limitations

- The result is unadjusted. It must not be used to compare facilities, because patients differ between them.
- To get a facility's result, add up the two sums over the entries whose prescription names that facility. CMS reports a facility only with at least 5 patient-years at risk.
- Months in which a facility had an extraordinary circumstances exception are not removed. They need facility data.
- Load the whole dialysis history of each patient, or at least the date on which chronic dialysis began and the prescriptions of the months before the period. If only recent prescriptions are present, a long-term patient looks new.
- Claims from the two months before the period are needed, and hospital claims back to February 2020 to find the first COVID-19 stay. Without them a later COVID-19 stay is taken for the first one.
- CMS also uses dialysis claims to place patients at facilities and to find the start of treatment, and it corrects start dates that disagree. This package reads only prescriptions and recorded dates for that.
- Leave out prescriptions for acute kidney injury and for dialysis during a hospital stay. The package cannot tell them from outpatient treatment for kidney failure, and a hospital as performer would look like a move.
- A facility is matched by its performer reference, or by its identifier when there is no reference. Every prescription must name it in the same way.
- Two prescriptions at one facility must follow each other without a gap, and a stopped prescription must be completed with its end date. A gap of a few days costs 60 days of time at risk after it.
- Transplants are found from a Procedure with SNOMED CT 70536003 or one of six ICD-10-PCS codes, and from hospital claims with those ICD-10-PCS codes. Map other codes first.
- The amount that Medicare paid must be in ExplanationOfBenefit.payment.amount, in US dollars. That place is this package's choice. A claim without it counts as nothing paid.
- Stays of Medicare Advantage members are counted only when their claims are in the data.
- A stay counts once only when the certification number of the hospital is on its claims. Without it, a stay billed in parts counts once for each claim.
- The engine used for the test cases does not compare the two sums. The groups that count entries with 30 or more days, with one hospitalization and with two or more are compared. When the package was written, a separate script compared the days and hospitalizations of every case with values worked out by hand, and all agreed.
- The type of bill, revenue and discharge status codes belong to the National Uniform Billing Committee. The terminology server does not hold them or the CARIN Blue Button codes, so check-codes could not look them up. The manual names type of bill 72 for dialysis. The other bill types were not checked against the committee's own list, which is licensed.

## Provenance

Original CQL and synthetic test cases. The measure definition comes from:

- [CMS ESRD Measures Manual for the 2026 Performance Period](https://www.cms.gov/files/document/esrd-measures-manual-v11-2.pdf), Version 11.2, April 2026, retrieved 2026-12-31. Section 2.13 defines the measure, with its flowchart in figure 16. Section 3.1 explains time on treatment and dates of death.
- [CMS ESRD Measures Manual for the 2027 Performance Period](https://www.cms.gov/files/document/esrd-measures-manual-v12-1.pdf), Version 12.1, November 2026, retrieved 2026-12-31. Compared with version 11.2. The rules used here are the same.
- [Code maps for the ESRD measures, January 30, 2026](https://www.cms.gov/files/zip/international-statistical-classification-diseases-related-health-problems-icd-codes-manual-10-2.zip), January 30, 2026, retrieved 2026-12-31. Source of the ICD-10-PCS codes for a kidney transplant only.
