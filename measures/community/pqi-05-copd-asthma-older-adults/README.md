# PQI 05: Chronic Obstructive Pulmonary Disease (COPD) or Asthma in Older Adults Admission Rate

> Draft written by AI agents from the public specification named below, and reviewed by AI agents.
> No clinician and no measure steward has reviewed it. Do not use it for reporting or for care.

## Intent

Counts a person's hospital discharges at age 40 and older with chronic obstructive pulmonary disease (COPD) or asthma as the principal diagnosis. Those discharges are the numerator of an admission rate for an area or a Medicaid program, where lower is better.

CMS programs that list this measure: Medicaid Adult Core Set. CMS Measures Inventory Tool (CMIT) measure ID 00578. Steward: Agency for Healthcare Research and Quality.
The steward did not write, review or endorse this package.

### Why it is measured

Good outpatient care, inhaler treatment and help to stop smoking can prevent many flare-ups of COPD and asthma that end in hospital. A high admission rate in an area points to gaps in that care. It does not show that any one admission was avoidable.

### What this package computes

For one patient, the package gives the number of discharges that count toward the numerator, unadjusted, after removing transfers from another institution, stays with cystic fibrosis or a respiratory system anomaly, stays with an endobronchial valve or lung reduction procedure, ungroupable stays and records with no sex. It gives no denominator and no rate. The rate needs the number of people in the area, or the months of enrollment, from another source.

## How the specification was read

- Each result is a count of discharges, not of patients. The specification counts every hospital discharge, so a patient admitted twice adds two.
- The package is written as a cohort of claims with one population. The steward's measure is a rate, but its denominator is a count of people in an area, which no patient's record contains. A proportion of patients or of discharges would be a different measure.
- The CQL keeps the specification's terms: Numerator is the discharges that match on age and principal diagnosis, Numerator Exclusions is the ones the specification removes, and Initial Population is what is left.
- Discharges are read from inpatient institutional claims as ExplanationOfBenefit, in the shape of the CARIN Blue Button Inpatient Institutional profile. That profile carries the principal diagnosis, point of origin, DRG and ICD-10-PCS procedures the specification needs, and QI-Core has no profile for ExplanationOfBenefit.
- A final claim is read as status active, use claim and outcome complete.
- A discharge belongs to the period by its discharge date, because the specification counts discharges and the software data dictionary uses the discharge quarter. The date is the end of the admission period on the claim, which the CARIN Blue Button profile defines as the date of discharge or death. If the claim has no admission period, the end of the billing period is used.
- An admission period with a start and no end means the patient has not left, so the claim is not a discharge. The exception is a claim that states a discharge in another way: a discharge status other than 30, or type of bill 0111 (admission through discharge) or 0114 (last bill of a series). The end of the billing period is then the discharge date.
- Age is taken on the day of admission, as the software data dictionary defines it.
- Skilled nursing claims carry the same inpatient subtype as hospital claims. If the claim states a type of bill, it must be 11x, hospital inpatient. A claim with no type of bill is accepted.
- An interim bill is not a discharge. Claims with discharge status 30, still a patient, or type of bill 0112 or 0113, first and continuing interim bills, are left out. The last bill of the series, 0114, counts the stay once.
- A bill of type 0118 cancels an earlier claim and is left out, even if its status is still active. A replacement bill, 0117, counts.
- Transfers are points of origin 4, 5, 6 and F. The text of the measure names 4, 5 and 6 and refers to Appendix A, and Appendix A also lists F, transfer from a hospice facility. The package follows the appendix.
- The specification also excludes admission source 2 and 3. Those belong to an older admission source field that the national uniform bill no longer has. In the current point of origin code set, 2 means a clinic or physician office, so it is not treated as a transfer.
- A claim with no point of origin counts, because nothing on it shows a transfer.
- Sex is missing when the patient has no gender or one other than male or female, because the software accepts only those two values. A discharge with a missing age, discharge date or principal diagnosis cannot meet the numerator.
- A missing county is not tested. The specification drops those discharges because it cannot place them in an area, and this package does not assign areas.
- Obstetric stays need no separate test. The specification says that a principal diagnosis on its list already rules them out.
- The cystic fibrosis and respiratory anomaly codes exclude a discharge from any position on its own claim. A diagnosis marked only as admitting is not a discharge diagnosis and does not exclude. Diagnoses on other claims are ignored.
- The exclusion for endobronchial valves and lung reduction procedures is new in the 2026 version. Results from earlier versions include those stays.

## Data needed

- Patient: birthDate, gender
- ExplanationOfBenefit: status, type, subType, use, outcome, billablePeriod
- ExplanationOfBenefit.supportingInfo: admission period, point of origin, discharge status, type of bill and DRG
- ExplanationOfBenefit.diagnosis: ICD-10-CM code and type
- ExplanationOfBenefit.procedure: ICD-10-PCS code

## Terminology

The logic names codes directly and uses no value set.

## Run it

`pnpm oq test` on this directory translates `cql/PQI05COPDAsthmaOlderAdults.cql` and runs the 63 synthetic
cases in `tests/`. See [Running measures](../../../docs/running-measures.md).

The same logic is written a second time as SQL on FHIR: views in `views/` turn FHIR resources into
tables, and the query in `sql/` returns one row per patient. `pnpm oq test-sql` on this directory runs
it over the same cases in DuckDB and in PostgreSQL.

## Known Limitations

- This is not the admission rate. For AHRQ's observed rate, add up the counts for all residents of an area, divide by the number of residents aged 40 and older and multiply by 100,000. The population figures come from the Census, not from FHIR.
- For the Medicaid Adult Core Set, the CMS inventory describes the denominator as months of enrollment of beneficiaries aged 40 and older. This package does not count those months, does not check Medicaid enrollment, and does not split results by age group.
- The Core Set technical manual sits behind a license agreement on Medicaid.gov and was not opened. Its instructions may differ from the AHRQ specification used here. The 2026 Core Set reports discharges from calendar year 2025, and may use an earlier AHRQ version than v2026.
- The result is unadjusted. AHRQ also publishes rates adjusted for age and sex, and optionally poverty, which this package does not compute.
- Each remaining claim is counted as one discharge. Remove claims that a later claim cancelled or replaced, and merge claims that split one stay in any other way, before running it. An interim bill that has no admission period, no discharge status and no type of bill cannot be recognized and is counted.
- The package does not tell a community hospital from a rehabilitation, psychiatric or long-term care hospital, because all bill as type 11x. AHRQ builds its national figures from community hospitals.
- Codes must be written as FHIR writes them: ICD-10-CM with the decimal point, point of origin, discharge status and type of bill in the National Uniform Billing Committee (NUBC) code systems, and the DRG in the CMS MS-DRG code system. A state that groups with another DRG system has its own ungroupable code, which is not tested.
- The public terminology server used by this repository does not hold the NUBC, MS-DRG or CARIN Blue Button code systems. The transfer points of origin and DRG 999 were checked by hand against the AHRQ documents, point of origin 2 against CMS transmittal R1929CP of 2010, discharge status 30 and bill types 0111 to 0114, 0117 and 0118 against the Medicare Claims Processing Manual, chapter 3, and the CARIN codes against the CARIN Blue Button guide, version 2.2.0.
- The steward's COPD list has no J44.8x code. ICD-10-CM J44.89, other specified chronic obstructive pulmonary disease, and J44.81, bronchiolitis obliterans, are active codes in 2026, so a stay with either as principal diagnosis is not counted. The package follows the published list.
- AHRQ describes the 2026 version as covering codes in effect through September 30, 2026. Discharges from October 1, 2026 can also carry newer codes that the lists do not have.

## Provenance

Original CQL and synthetic test cases. The measure definition comes from:

- [AHRQ Prevention Quality Indicator 05 technical specification](https://qualityindicators.ahrq.gov/Downloads/Modules/PQI/V2026/TechSpecs/PQI_05_Chronic_Obstructive_Pulmonary_Disease_COPD_or_Asthma_in_Older_Adults_Admission_Rate.pdf), ICD-10-CM/PCS Specification v2026, retrieved 2026-12-31
- [AHRQ Prevention Quality Indicators, Appendix A: Admission Codes for Incoming Transfers](https://qualityindicators.ahrq.gov/Downloads/Modules/PQI/V2026/TechSpecs/PQI_Appendix_A.pdf), v2026, retrieved 2026-12-31
- [AHRQ Quality Indicators Software Instructions and Data Dictionary, SAS QI](https://qualityindicators.ahrq.gov/Downloads/Software/SAS/V2026/Software_Inst_SASQI_v2026.pdf), v2026, retrieved 2026-12-31. Source for how age, sex, discharge quarter and point of origin are defined.
- [2026 Adult Core Set Measurement Periods](https://www.medicaid.gov/medicaid/quality-of-care/downloads/2026-adult-core-set-measurement-periods.pdf), 2026 Core Set, retrieved 2026-12-31. Source of the Core Set measurement period only.
