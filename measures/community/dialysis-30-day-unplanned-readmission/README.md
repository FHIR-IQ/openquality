# Dialysis Patients: Unplanned Readmission 4 to 30 Days After a Hospital Stay

> Draft written by AI agents from the public specification named below, and reviewed by AI agents.
> No clinician and no measure steward has reviewed it. Do not use it for reporting or for care.

## Intent

The share of hospital discharges of dialysis patients that are followed by an unplanned admission to an acute care hospital 4 to 30 days later. A lower share is better.

CMS programs that list this measure: End-Stage Renal Disease Quality Incentive Program. CMS Measures Inventory Tool (CMIT) measure ID 00697. Steward: Centers for Medicare & Medicaid Services.
The steward did not write, review or endorse this package.

### Why it is measured

The manual reports that more than 30 percent of hospital stays of dialysis patients were followed by an unplanned readmission within 30 days in 2010. The measure asks dialysis facilities to work with hospitals on what happens after discharge.

### What this package computes

The unadjusted patient-level part of the measure, as the ESRD Quality Incentive Program defines it: which hospital discharges are index discharges, which are excluded, and which are followed by an unplanned readmission. The rate it gives is an observed, unadjusted rate. CMS publishes the Standardized Readmission Ratio, which divides the readmissions by the number expected from a statistical model of every facility and hospital in the country, and this package does not compute it. Never present the result as the CMS measure rate.

## How the specification was read

- The CBE number 5110 comes from the CMS Measures Inventory entry for CMIT 00697. The two manuals still call the Standardized Readmission Ratio CBE 2496 in other sections, and section 2.11 gives no number.
- The unit counted is the hospital stay, and one ExplanationOfBenefit stands for each stay. A patient can have several, and a readmission can be an index discharge itself.
- The manual has two versions of this measure. This is the one for the Quality Incentive Program.
- The initial population is every discharge in the period from a short-term or critical access hospital while the patient is on dialysis for kidney failure. The conditions that the manual lists as index discharge exclusions are the denominator exclusions.
- The first two characters of a certification number are the state code. Newer state codes begin with a letter, such as A0, and hospitals with them count like any other. Section 2779A1 of the CMS State Operations Manual lists these codes.
- CMS takes the treatment history from its ESRD Quality Reporting System (EQRS). Those records have no FHIR profile. As in the other dialysis packages here, a dialysis prescription (ServiceRequest) holds the same facts: the facility as performer, and the start and end dates. It counts if it is active, or completed with an end date. The manual names no codes for dialysis, so the dialysis types are the SNOMED CT codes of those packages.
- On dialysis at discharge means that a prescription covers the day of discharge. One that begins the day after does not count, because the manual takes the facility used on the date of discharge.
- The hospitalization measure waits for 90 days of treatment and 60 days at the facility. This one does not mention such a wait, so none is applied.
- A transplant ends the dialysis before it. A patient whose transplant came on or before the day of discharge is in the population only when a prescription that began after the transplant covers that day.
- The manual covers stays paid by Medicare and the records that hospitals send for Medicare Advantage members. It asks for no enrollment before or after the stay, so Coverage is not read.
- Days to readmission run from the discharge date to the admission date. The manual does not count from emergency care before the admission, as the hospital readmission measures do.
- The first admission within 30 days decides, planned or not. When it is planned, the discharge stays in the denominator without a readmission, even when an unplanned admission follows.
- An unplanned admission on days 1 to 3 removes the index discharge. An unplanned return to the same hospital on the day of discharge does too. The manual speaks of days 1 to 30 and does not mention that day, and its rule for transfers is only for another hospital.
- The flowchart in figure 12 lists any readmission within 3 days as an exclusion and does not limit it to unplanned ones. The text of sections 2.11.8 and 2.11.11 does, and says that a planned first admission on days 1 to 30 means no readmission. The text is more exact, so it was followed.
- A discharge is a transfer when the patient enters another short-term or critical access hospital on that day or the next, for any reason.
- Death on the day of discharge is a discharge that ended in death. Death on days 1 to 30 removes the discharge only when no admission, planned or not, came within 30 days.
- A stay is left out of every step when the recorded date of death is before its discharge date, as the manual says. A stay that ended with death on the last day can be a readmission.
- A stay is excluded when 12 or more admissions came before it in the calendar year of its discharge. All stays in short-term and critical access hospitals count for this, transfers and planned ones included, by admission date.
- The 11 cancer hospitals that are exempt from the prospective payment system cannot have an index discharge. An admission to one can be a readmission, because the manual does not list them where it limits readmissions.
- The excluded cancer, mental health and rehabilitation diagnoses are read from the principal diagnosis only.
- Planned admissions follow the rule of the CMS Planned Readmission Algorithm: an always planned procedure or diagnosis, or a potentially planned procedure without an acute principal diagnosis. The code lists are the ones CMS publishes for this measure. They differ from the lists of the hospital measures in the shared library PlannedReadmission, mostly in procedures, so that library is not used.
- Claims from one hospital with the same admission date are one stay, and the one with the latest discharge date stands for it. A stay that begins and ends on that day is a stay of its own. Procedures are read from all claims of a stay, and the principal diagnosis from the last one.
- When two admissions after discharge have the same date, the one that ended first is taken as the first. The manual does not say which one counts.
- A claim with discharge status 30 (still a patient) and no later claim is not a discharge and is not counted.

## Data needed

- ExplanationOfBenefit for inpatient hospital claims, in the CARIN Blue Button shape: type, subType, billablePeriod, diagnosis with principal type, procedure, and supportingInfo for the admission period and discharge status
- The CMS certification number of the hospital, on ExplanationOfBenefit.provider.identifier or on the Organization it points to, with system http://terminology.hl7.org/NamingSystem/CCN
- ServiceRequest for each dialysis prescription: status, intent, code, performer (the facility), and occurrencePeriod or occurrenceTiming.repeat.boundsPeriod
- Procedure for a kidney transplant: status, code, performed
- Patient.deceasedDateTime

## Terminology

The logic names codes directly and uses no value set.

## Run it

`pnpm oq test` on this directory translates `cql/DialysisReadmission30Day.cql` and runs the 76 synthetic
cases in `tests/`. See [Running measures](../../../docs/running-measures.md).

## Known Limitations

- The result is unadjusted. It must not be used to compare facilities, because patients and hospitals differ between them.
- To get a facility's result, group the stays by the CQL function Dialysis Facilities At Discharge, which gives the facility whose prescription covers the day of discharge. CMS reports a facility only with at least 11 index discharges.
- Months in which a facility had an extraordinary circumstances exception are not removed. They need facility data.
- A patient who starts at a dialysis facility a day or more after leaving the hospital, and had no prescription before, is not counted.
- Leave out prescriptions for acute kidney injury and for dialysis during a hospital stay. The package cannot tell them from outpatient treatment for kidney failure.
- CMS also uses dialysis claims to find who is on dialysis. This package reads only prescriptions.
- Transplants are found from a Procedure with SNOMED CT 70536003 or one of six ICD-10-PCS codes, and from hospital claims with those ICD-10-PCS codes. Map other codes first.
- Hospital claims are needed for the whole calendar year and for the 30 days after it. Without them a readmission in January is missed.
- Hospital claims with more than 365 days between admission and discharge are left out of every step, as an index discharge, as a readmission and in the count of 12 admissions. The shared library MedicareClaims does this, and section 2.11 does not ask for it.
- Stays of Medicare Advantage members are counted only when their claims are in the data.
- CMS leaves out stays in hospice, rehabilitation and psychiatric units of a hospital. They are recognized here only by the certification number.
- The code files are dated January 30, 2026. Codes added later need the later file. The five long lists are written as the shortest beginnings of codes, and check-codes does not look those up. When the package was written, a script expanded each list over the ICD-10 codes of 2023 to 2026 and found exactly the codes of the CMS file.
- The terminology server does not hold the discharge status, bill type, revenue or CARIN Blue Button codes, so check-codes could not look them up. Their meaning comes from the shared library and the claim layout.

## Provenance

Original CQL and synthetic test cases. The measure definition comes from:

- [CMS ESRD Measures Manual for the 2026 Performance Period](https://www.cms.gov/files/document/esrd-measures-manual-v11-2.pdf), Version 11.2, April 2026, retrieved 2026-12-31. Section 2.11 defines the measure for the Quality Incentive Program, with its flowchart in figure 12. Section 2.10, for the public Dialysis Facility Measures, was not used.
- [CMS ESRD Measures Manual for the 2027 Performance Period](https://www.cms.gov/files/document/esrd-measures-manual-v12-1.pdf), Version 12.1, November 2026, retrieved 2026-12-31. Compared with version 11.2. The rules used here are the same.
- [Code maps for the ESRD measures, January 30, 2026](https://www.cms.gov/files/zip/international-statistical-classification-diseases-related-health-problems-icd-codes-manual-10-2.zip), January 30, 2026, retrieved 2026-12-31. The SRR files for cancer, mental health and rehabilitation diagnoses, always planned diagnoses and procedures, potentially planned procedures, and acute diagnoses. Only their ICD-10 codes were taken.
- [PPS-Exempt Cancer Hospitals (PCHs)](https://www.cms.gov/medicare/payment/prospective-payment-systems/acute-inpatient-pps/pps-exempt-cancer-hospitals-pchs), as retrieved, retrieved 2026-12-31. The certification numbers of the 11 hospitals.

Evidence cited by the specification:

- [CMS State Operations Manual, chapter 2, section 2779. The certification number ranges for each kind of hospital, and the state codes.](https://www.cms.gov/Regulations-and-Guidance/Guidance/Manuals/downloads/som107c02.pdf)
