# Follow-Up After Psychiatric Hospitalization

> Draft written by AI agents from the public specification named below, and reviewed by AI agents.
> No clinician and no measure steward has reviewed it. Do not use it for reporting or for care.

## Intent

Of discharges from an inpatient psychiatric facility after treatment for a mental illness or a substance use disorder, the share followed by an outpatient visit for one of those conditions. There is one rate for visits within 7 days and one for visits within 30 days.

CMS programs that list this measure: Inpatient Psychiatric Facility Quality Reporting Program. CMS Measures Inventory Tool (CMIT) measure ID 00269. Steward: Centers for Medicare & Medicaid Services.
The steward did not write, review or endorse this package.

### Why it is measured

The weeks after a psychiatric discharge carry a high risk of relapse and readmission. CMS replaced an older measure with this one because it covers more patients, among them people with dementia or a substance use disorder, and credits visits to any kind of provider. CMS reported that many patients still had no timely visit.

### What this package computes

Computes both rates for one patient from Medicare claims, enrollment and the date of death: the initial population, denominator, all four exclusions and the numerator. The unit is the discharge, so one patient can count more than once. It does not compute a facility's score. The measure has no risk adjustment.

## How the specification was read

- Claims are read as ExplanationOfBenefit in the shape of the CARIN Blue Button profiles, because CMS calculates the measure from Medicare claims and QI-Core has no profile for that type.
- The specification's claim type 60 is read as an institutional claim whose subtype is inpatient. The facility test uses the CMS Certification Number rules in the manual.
- The day of discharge is day 0 and a visit on that day counts. The current manual says only that a visit must fall within 7 or 30 days after discharge. The CMS public comment summary from the measure's development points the same way but does not settle it. One commenter describes the follow-up period as starting at day 0. Another, in an entry of February 12, 2019, reads same-day visits as not counted and asks CMS to count them, and the reply notes that Medicare does allow and recognize same-day visits.
- The type of provider is not tested. The manual says a mental health provider gives the visit, but it lists no provider codes, and the final rule that adopted the measure says it does not limit the provider type when the claim has a mental illness or substance use diagnosis.
- Part A claims are read as institutional claims and Part B claims as professional claims. Inpatient claims are not searched for visits, because the manual says the codes are found in the outpatient and carrier files.
- The first digit of a type of bill after the leading zero is read as the facility type, and the next as the type of service, which is how the bill type is built.
- Facility type 9 is accepted because the manual's Table A1 lists it. The codebook does not.
- H0014, H0015 and H2035 are in the codebook with no visit type marked and are not in the manual's table, so they do not count as visits.
- A visit is dated by its claim line, or by the first day of the claim when the line has no date.
- One emergency room code anywhere on a claim removes the whole claim, because the manual speaks of claims with those codes.
- Discharged alive means a discharge status other than 20. Status 30, still a patient, is also left out, because that claim does not end a stay.
- An admission or transfer is any other claim with a listed room and board revenue code whose admission date falls on day 0 to day 30. The hospital claim itself is not compared with itself, and a later bill for a stay that began earlier does not count.
- Hospice use is any claim with a listed hospice code that overlaps the 12 months of the measurement period. The manual says measurement year here, and its other term, measurement period, adds 30 days. The 12 months are used. A claim with an end and no start is taken to have begun earlier. A claim with no dates does not exclude, because nothing shows that it falls in the period.
- Enrollment is read from Coverage in the shape of CMS Blue Button: one resource for each part, named in the plan class. A Part C period in either month stands for the health maintenance organization indicator. An ended part has status cancelled and still counts for the time it covers.
- The initial population and the denominator are the same, because the specification gives one list of conditions.
- Six self-harm codes in the codebook, T40.4X2 and T40.7X2 with each seventh character, are left out. They are not in the CMS ICD-10-CM files for 2024 or 2025, so no claim in the period can carry them validly. Their replacements, which the codebook also lists, are included.

## Data needed

- ExplanationOfBenefit (inpatient): status, use, type, subType, provider, billablePeriod, admission period, discharge status, principal diagnosis, revenue codes
- ExplanationOfBenefit (outpatient and professional): status, use, type, subType, billablePeriod, type of bill, diagnoses, and for each line the procedure code, revenue code, place of service and date
- Organization: CMS Certification Number, when it is not on the claim
- Coverage: status, plan class, period
- Patient: birth date, date of death

## Terminology

The logic names codes directly and uses no value set.

## Run it

`pnpm oq test` on this directory translates `cql/FollowUpAfterPsychiatricHospitalization.cql` and runs the 93 synthetic
cases in `tests/`. See [Running measures](../../../docs/running-measures.md).

The same logic is written a second time as SQL on FHIR: views in `views/` turn FHIR resources into
tables, and the query in `sql/` returns one row per patient. `pnpm oq test-sql` on this directory runs
it over the same cases in DuckDB and in PostgreSQL.

## Known Limitations

- Revenue codes, types of bill and discharge status codes belong to the National Uniform Billing Committee, and the CARIN Blue Button codes to its implementation guide. The public terminology server holds none of them. The revenue codes, hospice bill types and discharge codes 20 and 07 were copied from the CMS codebook by script. The CARIN codes were read from the published guide or from a package already in this repository. The https form of the HCPCS code system is also not on that server; each code was checked under the http form.
- ICD-10-CM codes are compared with their decimal point. Data that leaves the point out will not match.
- Claims must carry the CMS Certification Number, on the claim or on an Organization in the same data. Without it no stay is found.
- Coverage without a start date cannot show enrollment, and a Part C Coverage without a start date does not remove a patient.
- A patient marked as deceased with no date is not excluded, because the 30 days cannot be tested.
- Denied claims are not told apart from paid ones.
- The code lists are for discharges from July 1, 2024 to June 30, 2025. CMS changes them every year.

## Provenance

Original CQL and synthetic test cases. The measure definition comes from:

- [Inpatient Psychiatric Facility Quality Reporting Program: Claims-Based Measure Specifications (Section 1, FAPH)](https://qualitynet.cms.gov/files/6a60cef0019f383520f11ba0?filename=FY2027-IPFQR-CBM-SpecMan.pdf.pdf), FAPH Version 4.0, FY 2027 payment determination, June 2026, retrieved 2026-12-31
- [FY 2027 FAPH codebook](https://qualitynet.cms.gov/files/6a60cf34019f383520f11be0?filename=FY2027_FAPH_CB.xlsx), June 20, 2026, for discharges July 1, 2024 to June 30, 2025, retrieved 2026-12-31. Every code list in the CQL comes from this workbook.
- [FY 2022 Inpatient Psychiatric Facilities Prospective Payment System final rule](https://www.govinfo.gov/content/pkg/FR-2021-08-04/html/2021-16336.htm), 86 FR 42608, August 4, 2021, retrieved 2026-12-31. Used for one point: the measure does not limit the type of provider.
- [Follow-Up After Psychiatric Hospitalization, Public Comment Summary](https://www.cms.gov/Medicare/Quality-Initiatives-Patient-Assessment-Instruments/MMS/Downloads/IPF_-Follow-Up-After-Psychiatric-Hospitalization_Public-Comment-Summary.pdf), comments received January 25 to February 13, 2019, retrieved 2026-12-31. Used for one point: whether the day of discharge counts.
