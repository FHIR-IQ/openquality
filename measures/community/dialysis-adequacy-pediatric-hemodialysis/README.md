# Pediatric Hemodialysis Adequacy (Kt/V)

> Draft written by AI agents from the public specification named below, and reviewed by AI agents.
> No clinician and no measure steward has reviewed it. Do not use it for reporting or for care.

## Intent

The share of patient-months, for children under 18 on in-center hemodialysis three times a week, in which the last usable Kt/V was at least 1.2. Kt/V measures the dose of dialysis delivered.

CMS programs that list this measure: End-Stage Renal Disease Quality Incentive Program. CMS Measures Inventory Tool (CMIT) measure ID 00544. Steward: Centers for Medicare & Medicaid Services.
The steward did not write, review or endorse this package.

### Why it is measured

Children on hemodialysis need at least the minimum dose set for adults, because growth raises their nutritional needs. CMS cites data in which adolescents below that dose were admitted to hospital more often.

### What this package computes

Computes the initial population, denominator, patient-level exclusions and numerator for one patient in one calendar month, from dialysis prescriptions and Kt/V results. It does not read Medicare claims, apply the facility-level exclusions, add months together, or compute the facility score. The measure has no risk adjustment.

## How the specification was read

- The measure counts patient-months. The package evaluates one reporting month for one patient, so the measurement period must be one calendar month. A period of any other length puts nobody in the population. The test cases use March 2026.
- The technical specifications list no codes for dialysis type or test results, because CMS reads its own ESRD Quality Reporting System (EQRS) and Medicare claims. The dialysis types here are SNOMED CT codes and the results are LOINC codes, chosen for this package by their meaning.
- EQRS treatment records have no FHIR profile. A dialysis prescription (ServiceRequest) holds the same facts: dialysis type, sessions per week, start and end dates, and the facility as performer. A prescription counts if it is active, or completed with an end date. On-hold and revoked prescriptions do not count.
- Age is taken on the first day of the reporting month, as the specification says for EQRS data. The specification gives the age limit in both the denominator and the exclusions. The package applies it in the initial population, which gives the same rate.
- A prescription must be for more than two and fewer than four sessions a week. Every prescription in the month must meet this. One session every two days is 3.5 a week and qualifies.
- A month with no recorded number of sessions is excluded, as the manual says.
- Hemodiafiltration counts as hemodialysis for entering the population and then excludes the month. The specification lists it as an exclusion, so it must start inside the population.
- Hemodialysis is in-center unless the prescription code or its location says home, skilled nursing facility or nursing facility. The manual counts those settings as home hemodialysis.
- A child who has both in-center and home hemodialysis in the month is excluded, because the specification asks for in-center treatment for the entire month.
- Only Kt/V results whose code names the Daugirdas II formula or urea kinetic modeling count, because the specification accepts those two methods.
- The result must be measured in the reporting month. Results from any facility count, as the specification says for EQRS data.
- A Kt/V above 5.0 is out of range. The specification sets it to missing, so the package skips it and uses the last value in range.
- The specification sets no lower limit. A last value of 0 is used like any other number, and the month does not meet the target.
- Only results with status final, amended or corrected count. Only prescriptions whose intent is an order count, not proposals or plans.
- The last result is the one with the latest time, allowing for time zone offsets. A result recorded over a period counts at the end of that period. A result with a date and no time counts as the start of that day. The month is taken from the date as written in the record, with its own time zone offset.
- Time on treatment runs from the earlier of two dates: a recorded date on which chronic dialysis began (LOINC 68358-1, the date asked for on form CMS-2728) and the start of the first dialysis prescription at any facility. The manual also takes the earliest of its sources. A start exactly 91 days before the first day of the month is long enough.
- Prescriptions at one facility may follow each other. Together they must cover every day of the month.
- The specification excludes both a patient who was not at the same facility all month and a patient with more than one facility. Both are one test here: a single facility must be the performer of every dialysis prescription in the month, and no day may be uncovered. A patient who dies during the month is excluded, including on the last day.
- The denominator equals the initial population, and excluded months are reported in the denominator and in the exclusions. Subtract the exclusions to get the denominator the specification uses.
- The technical specifications for calendar year 2027, last revised November 19, 2026, were compared with the 2026 ones. The rules for this measure are the same.

## Data needed

- Patient: birthDate, deceasedDateTime
- ServiceRequest: status, intent, code, performer, occurrence
- ServiceRequest.occurrenceTiming.repeat: boundsPeriod, and either frequency with period and periodUnit, or dayOfWeek
- ServiceRequest.locationCode: the setting, for home or nursing facility treatment not shown by the code
- Observation (QI-Core simple observation or laboratory result): status, code, effective, valueQuantity with unit {ratio} or 1 for Kt/V
- Observation (QI-Core simple observation): LOINC 68358-1 with valueDateTime, the date chronic dialysis began, if known

## Terminology

The logic names codes directly and uses no value set.

## Run it

`pnpm oq test` on this directory translates `cql/DialysisAdequacyPediatricHemodialysis.cql` and runs the 80 synthetic
cases in `tests/`. See [Running measures](../../../docs/running-measures.md).

The same logic is written a second time as SQL on FHIR: views in `views/` turn FHIR resources into
tables, and the query in `sql/` returns one row per patient. `pnpm oq test-sql` on this directory runs
it over the same cases in DuckDB and in PostgreSQL.

## Known Limitations

- To get a facility's result, run every month of the year for every patient, then add up the numerators and the denominators after exclusions.
- The facility exclusions are not applied: fewer than 11 eligible patients in the year, months with a granted extraordinary circumstances exception, and the first months of a new facility. They need facility data. Remove those months before adding up.
- CMS falls back to Medicare claims when EQRS has no data. This package does not read claims, so a patient-month documented only on claims is missed or counted as having no result.
- Load each patient's full dialysis history, or the recorded date on which chronic dialysis began. If only recent prescriptions are present, a long-term patient looks new and is wrongly excluded.
- The manual has special rules for start dates that disagree by a long time and for kidney transplants. They are not applied.
- Leave out prescriptions for acute kidney injury. The package cannot tell them from prescriptions for ESRD.
- If your system marks a stopped prescription as revoked, map it to completed with its end date. Otherwise the treatment before the stop is not seen.
- A facility that treats a visiting patient may write its own prescription. That counts as a second facility and excludes the month.
- A facility is matched by its performer reference. Every prescription must name the facility, not only a clinician, and always in the same way.
- A local system may use other codes for dialysis types or results. Map them to the codes in the CQL first; an unmapped code counts as no dialysis or no result.
- LOINC 70961-8, a hemodialysis Kt/V with no method in the code, is not counted. If your results use it, map each one to the code for its method.
- The specification says the value must not include residual kidney function. The package cannot check this.
- If your system stores 0 to mean no result, leave those results out. The package reads 0 as a measured value.
- Two different results with exactly the same time cannot be put in order, and either one may decide.
- The specification asks for a single pool Kt/V, the dose of one session. The LOINC codes name the formula and do not say single pool. Leave out equilibrated and weekly standard Kt/V values: they are on other scales and must not be compared with 1.2.
- If the setting is not recorded, home hemodialysis with a general hemodialysis code is counted as in-center.

## Provenance

Original CQL and synthetic test cases. The measure definition comes from:

- [End-Stage Renal Disease Quality Incentive Program (ESRD QIP) Calendar Year 2026 Measure Technical Specifications](https://www.cms.gov/files/document/cy2026-final-rule-tech-specs-revised-04292026.pdf), last revised April 29, 2026, retrieved 2026-12-31. Pages 22 to 24. This is the specification of record for 2026 and it decides every rule it states.
- [CMS ESRD Measures Manual for the 2026 Performance Period](https://www.cms.gov/files/document/esrd-measures-manual-v110.pdf), Version 11.0, June 2025, retrieved 2026-12-31. Marked as proposed. Used only for details the technical specifications leave open: how patients are assigned to a facility and a dialysis type, how time on treatment is counted, and which result is selected.

Evidence cited by the specification:

- Frankenfield DL, et al. Adolescent hemodialysis: results of the 2000 ESRD Clinical Performance Measures Project. Pediatric Nephrology. 2002;17:10-15.
- Leonard MB, et al. Racial and center differences in hemodialysis adequacy in children treated at pediatric centers. Journal of the American Society of Nephrology. 2004;15(11):2923-2932.
