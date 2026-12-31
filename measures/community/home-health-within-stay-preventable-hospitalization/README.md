# Home Health Within Stay Potentially Preventable Hospitalization

> Draft written by AI agents from the public specification named below, and reviewed by AI agents.
> No clinician and no measure steward has reviewed it. Do not use it for reporting or for care.

## Intent

The share of home health stays, for people in fee-for-service Medicare, during which the person had an unplanned hospital stay or observation stay that good care might have prevented.

CMS programs that list this measure: Home Health Quality Reporting Program. CMS Measures Inventory Tool (CMIT) measure ID 01222. Steward: Centers for Medicare & Medicaid Services.
The steward did not write, review or endorse this package.

### Why it is measured

Hospital stays are common and costly among people on Medicare, and many can be prevented. The CMS report cites a study in which 26 percent of 74,580 Medicare home health patients were in a hospital again within 30 days. How an agency manages chronic conditions can decide whether a patient stays out of the hospital.

### What this package computes

The unadjusted patient-level part of the measure: which home health stays are index stays, which are excluded, and during which there was a potentially preventable hospital or observation stay. The rate it gives is an observed, unadjusted rate. CMS publishes a risk-standardized rate, which comes from a statistical model fitted to every agency in the country, and this package does not compute it. Never present the result as the CMS measure rate.

## How the specification was read

- The unit counted is the home health stay: claims in a row, with fewer than two days between one and the next. The report says that stays are separated by at least two days. This package reads that as two full days without care, as older CMS home health measures do: a claim that begins on the third day after the last one ended starts a new stay.
- The stay is built across agencies, because the report excludes stays with more than one. The last claim stands for the stay. The dates of a claim are its billing period.
- A home health claim has the certification number of an agency (last four digits 3100 to 3199, 7000 to 8499 or 9000 to 9799) and type of bill 32 with a last character that is not 0, 2, 8, A or D. Those are claims that are not paid, requests, cancelled claims and notices of admission. The report names no codes for this.
- The initial population is every stay that ends in the calendar year. The report's reasons to remove a stay are denominator exclusions.
- Enrollment is Part A with no day in Medicare Advantage, from 12 months before the first day to the last day of the stay, or to the date of death.
- A stay begins with a low utilization payment when its first claim has the Blue Button indicator for it with code L. A later claim with it does not matter.
- Missing information for risk adjustment is applied where the inventory record names it and claims show it: no birth date, or a gender that is not female or male.
- The report excludes stays whose look-back touches the start of the COVID-19 emergency, January to June 2020. For the year 2025 this can only be a stay that began before July 2021.
- A hospital stay is one in a short-term, critical access or long-term care hospital. The report does not say whether long-term care hospitals count. They are included because the CMS readmission measures for rehabilitation, which the report names as its model, include them. Psychiatric stays are left out, because those measures take them as planned.
- The hospital or observation stay must begin on a day of the home health stay, with the first and last day. The report does not name the days. A stay that ended on or before the first day came before home health care and does not count.
- The report does not define an observation stay. Here it is an outpatient institutional claim with revenue code 0762 or HCPCS code G0378. It begins on the first date of such a line.
- The preventable diagnoses are those for the time in home health, read from the principal diagnosis. Three groups count only with a second diagnosis on the same claim: stomach and bowel illness with dehydration, hypernatremia with dehydration, and acute bronchitis with chronic lung disease.
- Planned admissions follow the CMS Planned Readmission Algorithm version 4.0 with the additions for post-acute care. A stay is planned when it has a procedure or a principal diagnosis that is always planned, or a potentially planned procedure and a principal diagnosis that is not acute. The lists are in the shared libraries PlannedReadmission and PreventableReadmission. The text of the report could be read to look for acute diagnoses anywhere on the claim, and for planned admissions through any diagnosis. The algorithm it names uses the principal diagnosis, so this package does too.
- An observation stay has no ICD-10 procedures. It is planned when its principal diagnosis is always planned, or when it has a CPT or HCPCS code from the CMS list and its principal diagnosis is not acute.
- The CMS table names 35 procedures that count only with an encounter diagnosis for wound closure or stoma care. All 35 are also listed without that condition through a clinical category, so the condition changes nothing and is not written.
- A stay billed in several claims is read as a whole for procedures, because a later claim need not repeat them. The principal and secondary diagnoses come from the claim that ends the stay.

## Data needed

- ExplanationOfBenefit for home health, inpatient hospital and outpatient hospital claims, in the CARIN Blue Button shape: type, subType, billablePeriod, diagnosis with principal type, procedure, and supportingInfo for the admission period and discharge status
- The CMS certification number of each facility, on ExplanationOfBenefit.provider.identifier or on the Organization it points to, with system http://terminology.hl7.org/NamingSystem/CCN
- Coverage for each part of Medicare, with the part (Part A, Part B or Part C) in class.value and the dates in period
- On home health claims, the type of bill and the low utilization payment indicator (https://bluebutton.cms.gov/resources/variables/clm_hha_lupa_ind_cd) in supportingInfo
- Home health claims that begin after the end of the period, at least until a gap of two days without care, to show whether a stay in late December went on. Hospital and outpatient claims that go with such a stay are needed too
- Patient.birthDate, Patient.gender and Patient.deceasedDateTime

## Terminology

The logic names codes directly and uses no value set.

## Run it

`pnpm oq test` on this directory translates `cql/HomeHealthPreventableHospitalization.cql` and runs the 94 synthetic
cases in `tests/`. See [Running measures](../../../docs/running-measures.md).

## Known Limitations

- The result is unadjusted. It must not be used to compare agencies, because their patients differ.
- The inventory record also excludes stays with no payment authorization code or with an unusual Medicare status code. This package does not apply these two.
- An older CMS measure removed home health claims with no covered visits. The current report does not say so, and this package keeps them.
- The low utilization indicator comes from the Blue Button claims of CMS. In data without it, those stays are not excluded.
- The code lists are for calendar year 2026 and the period here is 2025. Codes that began after them are not covered.
- The CPT and HCPCS codes of the CMS list were copied by script and compared with it. They were not checked one by one against their publishers' lists.
- Whether a stay ended in the year is known only from the claims that follow it. If no claims from after the period are loaded, a stay that went on into the next year is counted as ended, and an agency change or a hospital stay later in that stay is missed.
- A facility is recognized only by its CMS certification number. Claims without the number are not counted.
- Discharge status, revenue and type of bill codes belong to the National Uniform Billing Committee. Only code values are used, and the terminology server does not hold them, so they were not checked there.
- The terminology server also does not hold the CARIN Blue Button code systems for claims or the Blue Button low utilization indicator, so those codes are unchecked.

## Provenance

Original CQL and synthetic test cases. The measure definition comes from:

- [Home Health Within-Stay Potentially Preventable Hospitalization Measure: Technical Specification Report](https://www.cms.gov/files/document/hh-pph-technical-specification-report-ffs-only-pdf.pdf), July 2026, updated September 2026, retrieved 2026-12-31. Published on the CMS website. The rules in this package follow it.
- [Home Health Measure Code Lists: Potentially Preventable Readmission, Discharge to Community and Potentially Preventable Hospitalization](https://www.cms.gov/files/zip/hh-ppr-dtc-pph-ffs-only-code-lists-cy2026-zip.zip), Calendar year 2026, retrieved 2026-12-31. A zip file. The preventable diagnoses, the planned admission tables, and the CPT and HCPCS codes for observation stays. Codes only were taken from it.
- [2026 CCS to ICD-10 Mappings](https://qualitynet.cms.gov/files/6a0dd165b58870567d26e47e?filename=2026_CCStoICD10_Mappings.xlsx), 2026, retrieved 2026-12-31. Used to expand clinical categories into ICD-10 codes.
- [State Operations Manual, chapter 2, section 2779](https://www.cms.gov/Regulations-and-Guidance/Guidance/Manuals/downloads/som107c02.pdf), Sections revised 2020 and 2024, retrieved 2026-12-31. Certification number ranges for kinds of facility, and the state codes.
- [Medicare Claims Processing Manual, chapter 10](https://www.cms.gov/Regulations-and-Guidance/Guidance/Manuals/Downloads/clm104c10.pdf), As retrieved, retrieved 2026-12-31. The type of bill of home health claims and of notices of admission.
- [Home Health Claims-Based Utilization Measures: Technical Documentation](https://www.cms.gov/medicare/quality-initiatives-patient-assessment-instruments/homehealthqualityinits/downloads/claims-based-ac-and-ed-use-measures-technical-documentation-and-risk-adjustmentzip.zip), January 2017, retrieved 2026-12-31. Older measures of hospital and emergency care during home health. Used only to see how CMS built home health stays before.
