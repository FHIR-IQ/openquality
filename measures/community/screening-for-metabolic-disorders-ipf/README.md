# Screening for Metabolic Disorders in Inpatient Psychiatric Facilities

> Draft written by AI agents from the public specification named below, and reviewed by AI agents.
> No clinician and no measure steward has reviewed it. Do not use it for reporting or for care.

## Intent

Of patients discharged from an inpatient psychiatric facility on at least one regularly scheduled antipsychotic, the share who had a body mass index, a blood pressure, a blood glucose test and a lipid panel in the 12 months before discharge.

CMS programs that list this measure: Inpatient Psychiatric Facility Quality Reporting Program. CMS Measures Inventory Tool (CMIT) measure ID 00673. Steward: Centers for Medicare & Medicaid Services.
The steward did not write, review or endorse this package.

### Why it is measured

Antipsychotics raise the risk of weight gain, diabetes and abnormal lipids, which lead to heart disease and stroke. These changes can be found with simple tests. The measure shows whether each patient who leaves on one of these drugs has had all four.

### What this package computes

Computes the denominator, the exclusions and the numerator for each discharge of one patient. It uses all discharges and does not draw the optional sample. The manual is written for people who read charts, so this package counts only what is recorded as structured data.

## How the specification was read

- The manual names no FHIR data. A psychiatric facility is read as an inpatient Encounter at a Location whose type is a psychiatric unit or psychiatric care facility.
- The manual counts the stay from admission to inpatient psychiatric care until discharge from it. On the psychiatric unit of a general hospital the two dates are the first start and the last end of the unit in Encounter.location, not the dates of the whole hospital stay. The Encounter's dates are used where the location has none. Planned and reserved locations are ignored.
- Several times on the unit during one hospital stay make one record, because the manual says to record such a stay once. Its length runs from the first start to the last end, with any days between them.
- The manual removes stays of three days or less, stays of 365 days or more, and deaths before it counts drugs. Here they are denominator exclusions. The rate is the same.
- A discharge drug is a MedicationRequest in the discharge category, written from the day of admission to psychiatric care to the day the patient left the hospital. The manual says to record the drugs once, at discharge from the hospital, when the patient was on its psychiatric unit. Community orders are not used, because the manual asks what was prescribed at discharge.
- The manual lists drugs by name and gives no codes. The RxNorm codes are the current products that contain a listed ingredient, taken from the RxNorm service of the National Library of Medicine. Each concept in the CQL was built from that list by script.
- Newer brands and long-acting products of a listed ingredient are included, because the manual tells staff to count new antipsychotics that the table does not name.
- Short-acting injections are left out, as the manual directs. Ziprasidone powder for injection is in both of the manual's tables and is treated as short-acting.
- Chlorpromazine suppositories are left out, because the manual lists only its tablets, solution and syrup.
- An order is as needed when every one of its instructions says so, by a true flag or by a reason.
- Twelve months before discharge includes the same calendar date one year earlier and the day of discharge.
- The manual uses the date of the result. For laboratory tests that is the time the result was issued, or the time of collection when no issue time is given. For BMI and blood pressure it is the time of measurement.
- Blood glucose is hemoglobin A1c, fasting glucose in serum or plasma, or glucose two hours after 75 g by mouth. LOINC codes were chosen for these definitions.
- Each of the four lipid tests may come from a different day, because the manual asks for one value for each.
- A lipid test counts when the laboratory says that the value could not be calculated (data absent reason not-a-number). The manual gives this rule for lipids only.
- The manual removes a patient for an unstable condition only after it finds a screening missing. A patient with that wording and a complete screening stays in and meets the numerator.
- The reason for an incomplete screening is read from an observation recorded as not done during this stay, for any test. The manual accepts only its exact wording, so the text is compared, ignoring capital letters.

## Data needed

- Encounter: status, class, period, discharge disposition, and each location with its status and period
- Location: type
- MedicationRequest: status, intent, category, RxNorm code, date, as-needed flag
- Medication: code, when the order points to one
- Observation: BMI, blood pressure, hemoglobin A1c or glucose, total cholesterol, triglycerides, HDL and LDL cholesterol, each with status, value and date
- Observation not done: reason and date

## Terminology

The logic names codes directly and uses no value set.

## Run it

`pnpm oq test` on this directory translates `cql/ScreeningForMetabolicDisordersIPF.cql` and runs the 88 synthetic
cases in `tests/`. See [Running measures](../../../docs/running-measures.md).

The same logic is written a second time as SQL on FHIR: views in `views/` turn FHIR resources into
tables, and the query in `sql/` returns one row per patient. `pnpm oq test-sql` on this directory runs
it over the same cases in DuckDB and in PostgreSQL.

## Known Limitations

- The manual accepts the reason for an incomplete screening only from a physician, an advanced practice nurse or a physician assistant. The author is not checked here, so the same wording recorded by anyone else also removes the patient.
- Where a general hospital records the psychiatric unit without dates, the whole hospital stay is used, and a short time on the unit inside a longer stay is not removed.
- The LOINC and RxNorm codes were chosen for this package from the manual's words. The steward has not reviewed them.
- Results that exist only in notes or scanned reports are not seen. Staff who read the chart would count them.
- A plain serum glucose test counts for the manual if the chart says that the patient had fasted. Here it counts only when the LOINC code itself says fasting.
- Point-of-care lipid tests must not count, but many are reported with the same LOINC codes as laboratory tests. They can be told apart only if the source codes them differently.
- A blood pressure is treated as self-reported only when the patient is named as the performer.
- A result written as greater than or less than a value is not counted, as the manual directs. This depends on the comparator element.
- The manual keeps a patient when the number of antipsychotics cannot be determined, and counts an antipsychotic with no further name. Neither can be found in coded orders, so those patients are left out.
- Six RxNorm codes for a new long-acting olanzapine injection (Weltruza, 318, 425 and 531 mg, brand and generic) are left out, because the terminology server used to check this package does not hold them yet. A patient discharged on that drug alone is missed.
- RxNorm changes every month. A product added after December 7, 2026 does not match.
- Where a facility does not record the type of a Location, its stays are not found.

## Provenance

Original CQL and synthetic test cases. The measure definition comes from:

- [Specifications Manual for National Inpatient Psychiatric Facility Quality Measures: Screening for Metabolic Disorders](https://qualitynet.cms.gov/files/686bd1e3e1b47e03cd8451aa?filename=2b_SMD_v1.4.pdf), 1.4, for discharges from January 1, 2026, retrieved 2026-12-31
- [Alphabetical data dictionary](https://qualitynet.cms.gov/files/6ac666fb361e9bc6bc8813a3?filename=1b_AlphaDD_v1.4a.pdf), 1.4a, retrieved 2026-12-31. Defines each screening element and what may not be used for it.
- [Appendix B: Medication Tables](https://qualitynet.cms.gov/files/686bd2d096c76c98be884590?filename=AppendixB_v1.4.pdf), 1.4, retrieved 2026-12-31. Lists the antipsychotic drugs by name.
