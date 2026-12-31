# Hypercalcemia (Calcium Reporting for Dialysis Patients)

> Draft written by AI agents from the public specification named below, and reviewed by AI agents.
> No clinician and no measure steward has reviewed it. Do not use it for reporting or for care.

## Intent

The share of patient-months, for adults on dialysis, in which a total calcium result was reported that was not corrected for albumin.

CMS programs that list this measure: End-Stage Renal Disease Quality Incentive Program. CMS Measures Inventory Tool (CMIT) measure ID 00360. Steward: Centers for Medicare & Medicaid Services.
The steward did not write, review or endorse this package.

### Why it is measured

Large observational studies link high blood calcium in dialysis patients to a higher risk of death. Monthly results let the care team find and treat it, so the program checks that a value is reported for each patient each month.

### What this package computes

Computes the initial population, denominator, patient-level exclusions and numerator for one patient in one calendar month, from dialysis prescriptions and calcium results. It does not check that the value was sent to CMS, apply the facility-level exclusions, add months together, or compute the facility score. The measure has no risk adjustment.

## How the specification was read

- The measure counts patient-months. The package evaluates one reporting month for one patient, so the measurement period must be one calendar month. A period of any other length puts nobody in the population. The test cases use March 2026.
- The technical specifications list no codes for dialysis type or test results, because CMS reads its own ESRD Quality Reporting System (EQRS) and Medicare claims. The dialysis types here are SNOMED CT codes and the results are LOINC codes, chosen for this package by their meaning.
- EQRS treatment records have no FHIR profile. A dialysis prescription (ServiceRequest) holds the same facts: dialysis type, start and end dates, and the facility as performer. A prescription counts if it is active, or completed with an end date. On-hold and revoked prescriptions do not count.
- Age is taken on the first day of the reporting month, as the specification says for EQRS data. The specification gives the age limit in both the denominator and the exclusions. The package applies it in the initial population, which gives the same rate.
- Despite its name, the 2026 program measure does not test for high calcium. It asks only whether a calcium value was reported. The manual also describes an older clinical version, used outside the program, with a limit of 10.2 mg/dL; that version is not computed here.
- The specification counts values reported in EQRS. A final calcium result in the clinical record during the month stands in for a report. The package cannot see whether the facility sent it.
- Any number counts, however high or low. The manual sets a valid range only for the older clinical version.
- Only results with status final, amended or corrected count. Only prescriptions whose intent is an order count, not proposals or plans.
- A result recorded over a period counts on the last day of that period. The month is taken from the date as written in the record, with its own time zone offset.
- Uncorrected means not adjusted for albumin. Total calcium in serum or plasma counts, in mass or molar units. Ionized calcium and albumin-corrected calcium do not.
- In-center hemodialysis, home hemodialysis, hemodiafiltration and peritoneal dialysis all count. A change between them at the same facility is allowed.
- The technical specifications exclude patients with fewer than 91 days of ESRD treatment. The manual says 90 in its text and flowchart. The package follows the technical specifications.
- Time on treatment runs from the earlier of two dates: a recorded date on which chronic dialysis began (LOINC 68358-1, the date asked for on form CMS-2728) and the start of the first dialysis prescription at any facility. The manual also takes the earliest of its sources. A start exactly 91 days before the first day of the month is long enough.
- Prescriptions at one facility may follow each other. Together they must cover every day of the month.
- One facility must be the performer of prescriptions that cover every day of the month. A second facility in the same month does not exclude it, because the manual lets this measure assign a patient to more than one facility.
- A patient who died before the last day of the month is excluded. Death on the last day is not an exclusion, following the manual's flowchart.
- The denominator equals the initial population, and excluded months are reported in the denominator and in the exclusions. Subtract the exclusions to get the denominator the specification uses.

## Data needed

- Patient: birthDate, deceasedDateTime
- ServiceRequest: status, intent, code, performer, occurrence
- Observation (QI-Core laboratory result): status, code, effective, valueQuantity for calcium
- Observation (QI-Core simple observation): LOINC 68358-1 with valueDateTime, the date chronic dialysis began, if known

## Terminology

The logic names codes directly and uses no value set.

## Run it

`pnpm oq test` on this directory translates `cql/DialysisHypercalcemia.cql` and runs the 50 synthetic
cases in `tests/`. See [Running measures](../../../docs/running-measures.md).

The same logic is written a second time as SQL on FHIR: views in `views/` turn FHIR resources into
tables, and the query in `sql/` returns one row per patient. `pnpm oq test-sql` on this directory runs
it over the same cases in DuckDB and in PostgreSQL.

## Known Limitations

- A high rate here says nothing about whether patients have high calcium.
- The CMS technical specifications for calendar year 2027, dated November 19, 2026, do not include this measure. Check the program rules before using it for months after 2026.
- To get a facility's result, run every month of the year for every patient, then add up the numerators and the denominators after exclusions.
- The facility exclusions are not applied: fewer than 11 eligible patients in the year, certification on or after September 1 of the year, months with a granted extraordinary circumstances exception, and the first months of a new facility. They need facility data. Remove those months before adding up.
- If two facilities each treated the patient for the entire month, CMS can count the month for both. This package counts it once and does not say which facility reported the calcium.
- CMS can also use Medicare claims to show that a patient was on dialysis. This package does not read claims.
- Load each patient's full dialysis history, or the recorded date on which chronic dialysis began. If only recent prescriptions are present, a long-term patient looks new and is wrongly excluded.
- The manual has special rules for start dates that disagree by a long time and for kidney transplants. They are not applied.
- Leave out prescriptions for acute kidney injury. The package cannot tell them from prescriptions for ESRD.
- If your system marks a stopped prescription as revoked, map it to completed with its end date. Otherwise the treatment before the stop is not seen.
- A facility is matched by its performer reference. Every prescription must name the facility, not only a clinician, and always in the same way.
- A local system may use other codes for dialysis types or results. Map them to the codes in the CQL first; an unmapped code counts as no dialysis or no result.

## Provenance

Original CQL and synthetic test cases. The measure definition comes from:

- [End-Stage Renal Disease Quality Incentive Program (ESRD QIP) Calendar Year 2026 Measure Technical Specifications](https://www.cms.gov/files/document/cy2026-final-rule-tech-specs-revised-04292026.pdf), last revised April 29, 2026, retrieved 2026-12-31. Pages 29 and 30. This is the specification of record for 2026 and it decides every rule it states.
- [CMS ESRD Measures Manual for the 2026 Performance Period](https://www.cms.gov/files/document/esrd-measures-manual-v110.pdf), Version 11.0, June 2025, retrieved 2026-12-31. Marked as proposed. Used only for details the technical specifications leave open: how patients are assigned to a facility and a dialysis type, how time on treatment is counted, and which result is selected.

Evidence cited by the specification:

- Block GA, et al. Mineral metabolism, mortality, and morbidity in maintenance hemodialysis. Journal of the American Society of Nephrology. 2004;15:2208-2218.
- Tentori F, et al. Mortality risk for dialysis patients with different levels of serum calcium, phosphorus, and PTH: the Dialysis Outcomes and Practice Patterns Study (DOPPS). American Journal of Kidney Diseases. 2008;52:519-530.
