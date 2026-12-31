# Unplanned Hospital Admissions for People with Multiple Chronic Conditions

> Draft written by AI agents from the public specification named below, and reviewed by AI agents.
> No clinician and no measure steward has reviewed it. Do not use it for reporting or for care.

## Intent

Unplanned hospital admissions per 100 person-years at risk, for people aged 65 and over with fee-for-service Medicare and at least two of nine chronic conditions. A lower rate is better.

CMS programs that list this measure: Medicare Shared Savings Program, MIPS. CMS Measures Inventory Tool (CMIT) measure ID 00668. Steward: Centers for Medicare & Medicaid Services.
The steward did not write, review or endorse this package.

### Why it is measured

People with several chronic conditions are often admitted to hospital for problems that good outpatient care can prevent. Studies cited by the specification link care coordination and continuity of primary care to fewer admissions. CMS uses the measure to encourage such care.

### What this package computes

The unadjusted patient-level part of the measure: who is in the group, how many days each person was at risk, and which admissions count. It leaves out attribution to a clinician or group, and with it the exclusion of people attributed to hematologists and oncologists and the later start of time at risk for new patients. CMS counts only people it can attribute to a primary care clinician or a relevant specialist, and this package also counts the others. The rate it gives is an observed, unadjusted rate for whatever group of people it is run on. CMS publishes a risk-standardized rate, which comes from a statistical model fitted to all attributed patients in the country, and this package does not compute it. Never present the result as the CMS measure rate.

## How the specification was read

- The measure is a rate of admissions per 100 person-years at risk. A FHIR ratio counts members of two populations and not days, so the measure is written as two sums over the same people: days at risk in the first group and admissions in the second. The observed rate is the second sum divided by the first, times 365.25, times 100. The specification does not say how many days a person-year has. The other groups show the same two values as counts of people.
- CMIT lists the measure twice, as 00668 for the Medicare Shared Savings Program and as 00873 for MIPS, with the same title, outcome and nine conditions. One package serves both. The logic follows the 2026 MIPS form and workbook. No separate specification for the Shared Savings Program was found.
- Each condition is found with the kinds of claims, the diagnosis positions and the look-back years in table 1 of the workbook. The years are whole years that end the day before the period.
- Chronic obstructive pulmonary disease and asthma are one of the nine conditions, and the workbook lists their codes apart with the same rule. The two lists are read as one, so one visit for each makes two visits.
- The first or second diagnosis on a claim means the principal diagnosis and the next one by sequence number. The diagnosis given at admission and the patient's reason for the visit are not read.
- For stroke, the workbook says to exclude when a qualifying claim shows a head injury or has Z51.89 as its principal diagnosis. This is read as leaving out that claim, and not the person. In the list of head injury codes, S060X0AA is read as S060X0A, because no code has eight characters. The list also names 25 codes that are in neither the CMS category map nor the terminology server: S02.10X, S02.3XX, S02.61X to S02.65X, S02.67X and S02.8XX with A or B, and S06.0X2A to S06.0X8A. They are left out, so a claim that carries one of them is not seen as a head injury.
- Enrollment in fee-for-service Part A and Part B is needed to the end of the period, or until death or the first day of hospice care. The MIPS form asks for continuous enrollment and does not mention death. The ACO REACH report, for the same outcome, ends the requirement at death or hospice.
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
- Complications, accidents and COVID-19 are left out by the principal diagnosis, as table 2 says. Table 2 gives clinical categories, which the 2026 map turns into codes.
- Planned admissions follow tables PAA1 to PAA4 of the code workbook, which are based on the 2025 lists of the CMS Planned Readmission Algorithm. The shared library PlannedReadmission has the 2026 lists. They were compared code by code over the 2026 map. The later lists add 14 procedures (new technology codes that begin with X2K, X2U or XNS) and nine acute diagnoses (T45.AX and T81.32 codes). Two short lists take them out again.
- The specification does not say how to tell kinds of claims apart. Skilled nursing, home health and hospice claims are recognized by the ranges of the CMS certification number, and hospice claims also by type of bill 081x or 082x. An outpatient institutional claim that is neither home health nor hospice is a hospital outpatient claim.
- A claim belongs to a look-back year by the last day it covers.

## Data needed

- ExplanationOfBenefit for inpatient claims of every kind of hospital, skilled nursing and rehabilitation facility, in the CARIN Blue Button shape: type, subType, billablePeriod, diagnosis with principal type, procedure, and supportingInfo for the admission period and discharge status
- ExplanationOfBenefit for hospital outpatient, home health and hospice claims: billablePeriod, diagnosis, and supportingInfo for the type of bill
- ExplanationOfBenefit for professional claims: diagnosis, and item with productOrService, servicedDate and place of service
- The CMS certification number of the facility, on ExplanationOfBenefit.provider.identifier or on the Organization it points to, with system http://terminology.hl7.org/NamingSystem/CCN
- Claims from the three years before the period, and hospital claims to the end of the period
- Coverage for each part of Medicare, with the part (Part A, Part B or Part C) in class.value and the dates in period
- Patient.birthDate and Patient.deceasedDateTime

## Terminology

The logic names codes directly and uses no value set.

## Run it

`pnpm oq test` on this directory translates `cql/AdmissionsMultipleChronicConditions.cql` and runs the 114 synthetic
cases in `tests/`. See [Running measures](../../../docs/running-measures.md).

## Known Limitations

- The result is unadjusted. It must not be used to compare clinicians or groups, because patients differ between them.
- Nothing is attributed to a clinician, group or accountable care organization. CMS counts only people attributed to a primary care clinician or a relevant specialist. It leaves out a person who saw only other specialists, or who saw several relevant specialists, none of them dominant, and no primary care clinician. This package keeps them. CMS excludes people attributed to hematologists or oncologists, and this package keeps them. CMS also starts the time at risk at the first visit for new patients, so the days and admissions here can be higher than in the CMS data. A person whose first visit in the period, as a new patient, comes after hospice care began has no time at risk for CMS and is left out. This package keeps that person, with the days before hospice care.
- The accident categories in table 2 hold only external cause codes, V to Y, which are rarely a principal diagnosis. An admission for an injury such as a hip fracture therefore counts, although the form says that admissions for accidents and injuries are left out. The table also has no category for falls or for one group of other causes (2603 and 2617). The table was followed.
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

- [PY 2026 measure information form: Risk-standardized Hospital Admission Rates for Patients with Multiple Chronic Conditions, with code workbook Version_2025_MIPS_MCC_01.09.26](https://qpp-cm-prod-content.s3.amazonaws.com/uploads/3571/2026-MIPS-MCC-Measure-Specification.zip), Performance year 2026, retrieved 2026-12-31. A PDF form and an Excel workbook in one zip file.
- [ACO REACH Model: Quality Measurement Methodology Report, section 3.2](https://www.cms.gov/files/document/py25-reach-qual-meas-meth-report.pdf), Performance year 2025, May 2025, retrieved 2026-12-31. The same outcome for another program. Read for enrollment after hospice entry and for what counts as an acute care admission.
- [CMS Measures Inventory Tool, measures 668 and 873](https://cmit.cms.gov/cmit/), Records of 04/07/2025 and 02/05/2026, retrieved 2026-12-31. Read for the program identifiers and the exclusion of people who are never at risk.
- [YNHHSC/CORE-modified map from AHRQ clinical categories to ICD-10 codes, version 6.0](https://qualitynet.cms.gov/files/6a0dd165b58870567d26e47e?filename=2026_CCStoICD10_Mappings.xlsx), 2026, version 6.0, retrieved 2026-12-31. The code workbook names clinical categories and does not list their codes. This map expands them.

Evidence cited by the specification:

- [CMS State Operations Manual, chapter 2, section 2779. The certification number ranges for each kind of hospital, and the state codes.](https://www.cms.gov/Regulations-and-Guidance/Guidance/Manuals/downloads/som107c02.pdf)
