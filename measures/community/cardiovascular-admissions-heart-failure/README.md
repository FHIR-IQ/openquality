# Cardiovascular Hospital Admissions for People with Heart Failure

> Draft written by AI agents from the public specification named below, and reviewed by AI agents.
> No clinician and no measure steward has reviewed it. Do not use it for reporting or for care.

## Intent

Unplanned hospital admissions for cardiovascular causes per 100 person-years at risk, for people aged 65 and over with fee-for-service Medicare and heart failure or cardiomyopathy. A lower rate is better.

CMS programs that list this measure: MIPS. CMS Measures Inventory Tool (CMIT) measure ID 01016. Steward: Centers for Medicare & Medicaid Services.
The steward did not write, review or endorse this package.

### Why it is measured

People with heart failure are at high risk of being admitted when symptoms get worse. Studies cited by the specification link care coordination, recommended medicines and early follow-up to fewer admissions. CMS uses the measure to encourage such care.

### What this package computes

The unadjusted patient-level part of the measure: who is in the group, how many days each person was at risk, and which cardiovascular admissions count. It leaves out attribution to a clinician or group, and with it the later start of time at risk for new patients. CMS counts only people it can attribute to a primary care clinician or a cardiologist, and this package also counts the others. The rate it gives is an observed, unadjusted rate for whatever group of people it is run on. CMS publishes a risk-standardized rate, which comes from a statistical model fitted to all attributed patients in the country, and this package does not compute it. Never present the result as the CMS measure rate.

## How the specification was read

- The measure is a rate of admissions per 100 person-years at risk. A FHIR ratio counts members of two populations and not days, so the measure is written as two sums over the same people: days at risk in the first group and admissions in the second. The observed rate is the second sum divided by the first, times 365.25, times 100. The specification does not say how many days a person-year has. The other groups show the same two values as counts of people.
- The group needs heart failure or cardiomyopathy as the principal diagnosis of one inpatient claim, or in any position on two claims. The specification says two diagnoses. Two codes on one claim are read as one.
- Inpatient claims are those of hospitals of any kind, and outpatient claims are hospital outpatient and professional claims, as section G of the form names them. Skilled nursing, home health and hospice claims are not read for diagnoses.
- Table 1 marks the cardiomyopathy codes and I50.9 for use only when no other heart failure code is present. That sorts people into types of heart failure. Any code in the table brings a person into the group.
- Kidney failure, heart transplant, assist device and inotropic therapy exclude a person when they are on a claim in the 12 months before the period, which is the look-back in the heading of table 2. Diagnoses are dated by the last day of the claim, procedures by their own date, and drugs by the date of the line.
- A transplant, assist device or inotropic therapy in the period ends the time at risk. As CMIT says, an admission on that date or later does not count. The codes come from table 5, which is shorter than table 2, and each table is used as published.
- An admission does not count when its own inpatient claim shows a transplant or an assist device of table 5, on whichever day of the stay it was done. The heading of table 5 names the claim of the admission itself as well as claims of the 12 months before it. The form is narrower and leaves out admissions that follow such care. The table was followed, because it is the more exact. When the person is first admitted to one hospital and moved to another for the device, the first admission counts, because the device is not on its claim.
- Kidney failure that first appears in the period changes nothing, because table 5 does not list it.
- Dobutamine (J1250) does not count on a day with a cardiac stress test on a hospital outpatient claim, or on a professional claim at place of service 11 or 22. The workbook says co-occurring. The same day is used, because the hospital can bill the drug and a physician the test.
- Enrollment in fee-for-service Part A and Part B is needed to the end of the period or until death. The form asks for continuous enrollment, and CMIT adds until death. Neither ends it at hospice entry.
- A person with no evaluation and management visit is excluded. The specification asks for a visit to a clinician type that is eligible for MIPS. Here a visit code from the workbook on any professional claim in the period is enough, because the clinician's specialty is not read.
- Days at risk begin on the first day of the period for everyone. In the CMS measure they begin at the first visit when the person had no visit with the attributed clinician in the year before. That needs attribution, which is left out.
- The day of death counts as a day at risk, because the person was alive on it. The first day of hospice care does not count, and no day after it does, even when hospice care ends again: the specification runs the time until enrollment in hospice.
- Days in care are all days from admission through discharge, both included. The 10 days are the 10 calendar days after the day of discharge. An admission on the 11th day counts.
- The specification takes out days in a hospital, a skilled nursing facility or an acute rehabilitation facility. Those are the facilities that bill Medicare for inpatient stays, so every inpatient claim takes its days out, for any kind of hospital. Days of planned admissions and of others that do not count are taken out too, and the 10 days follow them as well.
- Stays and buffers that began before the period still take out the days that fall in it.
- An admission counts when the day it began would have been a day at risk without it. One rule therefore serves for admissions from a skilled nursing or rehabilitation facility, transfers, and the 10 days.
- A transfer is one admission, dated at the first hospital. The specification does not say which stay of a chain decides whether the admission was planned and what it was for. Here the first one does, because it is the one that began in the community.
- When two stays began on one day, the one that ended first came first. If they also ended on one day, neither came first, and the date counts once if either stay counts.
- The admissions counted are to short-term acute care and critical access hospitals, recognized by the CMS certification number. The specification says acute hospital admissions and gives no list. An admission belongs to the period by its admission date.
- The first two characters of a certification number are the state code. Newer state codes begin with a letter, such as A0, and hospitals with them count like any other. Section 2779A1 of the CMS State Operations Manual lists these codes.
- Observation care is outpatient care. It is not an admission and takes no days away.
- An admission is cardiovascular when its principal diagnosis is in a clinical category of table 3 or is a code of table 4. The 2026 map turns the categories into codes. The two tables are kept in one list.
- Planned admissions follow tables PAA1 to PAA4 of the code workbook, which are based on the 2025 lists of the CMS Planned Readmission Algorithm. The shared library PlannedReadmission has the 2026 lists. They were compared code by code over the 2026 map. The later lists add 14 procedures (new technology codes that begin with X2K, X2U or XNS) and nine acute diagnoses (T45.AX and T81.32 codes). A short list takes the procedures out again. The nine diagnoses make no difference, because none of them is a cardiovascular diagnosis in tables 3 and 4.
- The specification does not say how to tell kinds of claims apart. Skilled nursing, home health and hospice claims are recognized by the ranges of the CMS certification number, and hospice claims also by type of bill 081x or 082x. An outpatient institutional claim that is neither home health nor hospice is a hospital outpatient claim.
- A claim belongs to a look-back year by the last day it covers.

## Data needed

- ExplanationOfBenefit for inpatient claims of every kind of hospital, skilled nursing and rehabilitation facility, in the CARIN Blue Button shape: type, subType, billablePeriod, diagnosis with principal type, procedure, and supportingInfo for the admission period and discharge status
- ExplanationOfBenefit for hospital outpatient, home health and hospice claims: billablePeriod, diagnosis, and supportingInfo for the type of bill, and item with productOrService and servicedDate
- ExplanationOfBenefit for professional claims: diagnosis, and item with productOrService, servicedDate and place of service
- The CMS certification number of the facility, on ExplanationOfBenefit.provider.identifier or on the Organization it points to, with system http://terminology.hl7.org/NamingSystem/CCN
- Claims from the two years before the period, and hospital claims to the end of the period
- Coverage for each part of Medicare, with the part (Part A, Part B or Part C) in class.value and the dates in period
- Patient.birthDate and Patient.deceasedDateTime

## Terminology

The logic names codes directly and uses no value set.

## Run it

`pnpm oq test` on this directory translates `cql/CardiovascularAdmissionsHeartFailure.cql` and runs the 117 synthetic
cases in `tests/`. See [Running measures](../../../docs/running-measures.md).

## Known Limitations

- The result is unadjusted. It must not be used to compare clinicians or groups, because patients differ between them.
- Nothing is attributed to a clinician, group or accountable care organization. CMS counts only people attributed to a primary care clinician or a cardiologist. CMS also starts the time at risk at the first visit for new patients, so the days and admissions here can be higher than in the CMS data. A person whose first visit in the period, as a new patient, comes after hospice care began has no time at risk for CMS and is left out. This package keeps that person, with the days before hospice care.
- The workbook lists J7514 (mycophenolate) and J9076 (cyclophosphamide) as home inotropic therapy. Neither is an inotropic drug, and they look like an error in the workbook. They were kept, because CMS published them. They exclude people who take these drugs for other reasons.
- A heart transplant or assist device more than 12 months before the period is found only when a claim in those 12 months has a diagnosis code for it.
- Visits are read only from professional claims. A visit that is billed only on an institutional outpatient claim is not seen. That is so for most G0463 clinic visits, although the code is in the list, and for visits billed by rural health clinics, federally qualified health centers and some critical access hospitals. A person with no other visit is excluded. The form names hospital outpatient claims among its sources and does not say on which kind of claim a visit must be.
- Medicare claims show skilled nursing days only while Medicare pays for them. Later days in the same facility count as days at risk.
- A stay without a final bill ends on the last day billed. A person who is still in a hospital or facility after that is counted as at risk from the 11th day.
- The specification does not ask that two outpatient claims be on different days. A hospital claim and a physician claim for one visit are therefore two claims.
- The specification lists codes through fiscal year 2026, but the latest map of clinical categories has descriptions as of October 2024. A diagnosis code that was new in October 2025 is found only when the workbook names it.
- A death shown only as Patient.deceasedBoolean, without a date, is not seen.
- Durable medical equipment claims have the professional claim type and cannot be told from physician claims, so they are read as physician claims.
- The engine used for the test cases does not compare the two sums. The groups that count people with 180 or more days at risk, with one admission and with two or more are compared. When the package was written, a separate script compared the days and admissions of every case with values worked out by hand, and all agreed.
- Fourteen procedures are potentially planned in the 2026 edition of the shared lists and not in the tables for this measure: X2KA30A, X2U93YA, and twelve femur procedures that begin with XNSA to XNSF. They are in the CMS category map, but the terminology server does not know them. They are held as beginnings of codes, which check-codes does not look up. A script compared them with the CMS map, and no test case uses one.
- The terminology server does not hold the discharge status, type of bill, revenue, place of service or CARIN Blue Button codes, so check-codes could not look them up. The place of service values are those that the workbook names.

## Provenance

Original CQL and synthetic test cases. The measure definition comes from:

- [PY 2026 measure information form: Risk-standardized Acute Cardiovascular-related Hospital Admission Rates for Patients with Heart Failure, with code workbook Version_2025_MIPS_HF_01.13.26](https://qpp-cm-prod-content.s3.amazonaws.com/uploads/3572/2026-MIPS-Heart-Failure-Measure-Specification.zip), Performance year 2026, retrieved 2026-12-31. A PDF form and an Excel workbook in one zip file.
- [CMS Measures Inventory Tool, measure 1016](https://cmit.cms.gov/cmit/), Record of 09/23/2025, retrieved 2026-12-31. Read for the day on which time at risk ends after a heart transplant, assist device or inotropic therapy, and for enrollment until death.
- [YNHHSC/CORE-modified map from AHRQ clinical categories to ICD-10 codes, version 6.0](https://qualitynet.cms.gov/files/6a0dd165b58870567d26e47e?filename=2026_CCStoICD10_Mappings.xlsx), 2026, version 6.0, retrieved 2026-12-31. The code workbook names clinical categories and does not list their codes. This map expands them.

Evidence cited by the specification:

- [CMS State Operations Manual, chapter 2, section 2779. The certification number ranges for each kind of hospital, and the state codes.](https://www.cms.gov/Regulations-and-Guidance/Guidance/Manuals/downloads/som107c02.pdf)
