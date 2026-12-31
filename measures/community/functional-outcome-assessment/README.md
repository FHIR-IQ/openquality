# Functional Outcome Assessment

> Draft written by AI agents from the public specification named below, and reviewed by AI agents.
> No clinician and no measure steward has reviewed it. Do not use it for reporting or for care.

## Intent

The share of visits by adults for which a current assessment of function with a standardized tool is on record and, if the assessment found deficits, a care plan was documented within two days.

CMS programs that list this measure: MIPS. CMS Measures Inventory Tool (CMIT) measure ID 00274. Steward: Centers for Medicare & Medicaid Services.
The steward did not write, review or endorse this package.

### Why it is measured

The specification argues that standardized tools make limits in function measurable, so that a clinician can plan care around them and see whether the patient improves, and that clinicians use such tools less than they should. The specification has no reference list, and its rationale names sources by author and year only, so none are cited here.

### What this package computes

Computes the initial population, denominator, denominator exceptions and numerator for each visit of one patient. The assessment, its result, the care plan and the reasons for not doing them are read only from the quality data codes a clinician reports with the visit. The package does not look for the tool, its score or the care plan in the record.

## How the specification was read

- The unit counted is the visit. The specification asks for a report at every qualifying visit.
- The numerator uses G8539, G8542 and G8942 and the exceptions use G8540 and G9227, the only codes the specification gives for them. The specification lets implementers use other codes that meet the intent but does not name any, so none were added.
- An assessment from the previous 30 days counts only when G8942 is reported for the visit. The specification tells clinicians to report that code at such a visit, so an earlier G8539 or G8542 is not carried forward.
- If codes from different outcomes are reported for one visit, a performance-met code is used first, then a not-eligible code, then a not-met code. The specification checks them in that order.
- A quality data code that names a visit in Procedure.encounter belongs to that visit whatever the code's own date, because the link says which visit it describes. The specification lets the care plan be documented up to two calendar days after the visit, so G8539 can be recorded then.
- A quality data code that names no visit belongs to every qualifying visit that starts on the code's date, because the date is then the only link.
- Telehealth visits count. The specification says they do if the visit has a listed code.
- A visit is dated by the day it starts. The specification asks for age on the date of the encounter and an encounter during the performance period, and a visit can run past midnight.
- Only visits with status finished count, because the specification asks for an encounter that took place.
- Procedure codes marked with an asterisk in the specification, which Medicare does not cover, count. The specification says so for this collection type.

## Data needed

- Patient: birthDate
- Encounter: status, type, period
- Procedure: status, code, performed, encounter (quality data codes)

## Terminology

The logic names codes directly and uses no value set.

## Run it

`pnpm oq test` on this directory translates `cql/FunctionalOutcomeAssessment.cql` and runs the 40 synthetic
cases in `tests/`. See [Running measures](../../../docs/running-measures.md).

The same logic is written a second time as SQL on FHIR: views in `views/` turn FHIR resources into
tables, and the query in `sql/` returns one row per patient. `pnpm oq test-sql` on this directory runs
it over the same cases in DuckDB and in PostgreSQL.

## Known Limitations

- A visit whose assessment is in the record but which has no quality data code is counted as not meeting the numerator. The specification does not require the codes for this collection type, so many records will lack them, and every such visit will show as not met. An organization without these codes must first map its own evidence to them.
- The two-day limit for the care plan and the 30-day limit for an earlier assessment are part of what the codes state. The package does not check either against dates in the record, and does not compare the date of a linked code with the visit.
- A code recorded a day or two after the visit, when the care plan was documented, counts only if it names the visit.
- A code that names no visit is matched on the calendar date alone. It is missed if it is dated after midnight in a visit that began the day before, on a later day of a stay, or in a different time zone from the visit. An evening visit in the United States that is stored in UTC has the next day's date. Link the codes to their visits to avoid this.
- The date of a visit is read as it is stored, so a visit stored in UTC can fall on the other side of the patient's birthday or of the start or end of the measurement period.
- The package does not check that the tool is standardized or that it measures more than pain, both of which the specification requires.
- Quality data codes usually arrive on claims. A Claim or ExplanationOfBenefit resource is not read; the codes must be loaded as Procedure resources.
- A visit is found by the code in Encounter.type. Several listed codes name a test or a therapy evaluation, and a system may record those only as a Procedure. Such a visit is missed unless its code is also put in Encounter.type.
- The package does not attribute patients or visits to a clinician or group.
- The specification leaves a case with no quality data code out of the performance rate and counts it against data completeness. Here it stays in the denominator as not met. The CQL definition Visits With Performance Reported tells the two apart.

## Provenance

Original CQL and synthetic test cases. The measure definition comes from:

- [2026 MIPS Clinical Quality Measure, Quality ID #182: Functional Outcome Assessment](https://qpp.cms.gov/docs/QPP_quality_measure_specifications/CQM-Measures/2026_Measure_182_MIPSCQM.pdf), Version 10.0, December 2025, retrieved 2026-12-31
