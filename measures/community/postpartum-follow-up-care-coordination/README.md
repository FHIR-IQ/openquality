# Maternity Care: Postpartum Follow-up and Care Coordination

> Draft written by AI agents from the public specification named below, and reviewed by AI agents.
> No clinician and no measure steward has reviewed it. Do not use it for reporting or for care.

## Intent

Of patients who gave birth and came to a postpartum visit within 12 weeks, the share who received at a postpartum visit all the parts of care that apply to them, from breastfeeding and depression to contraception and immunizations. The measure lists eight parts. Glucose screening applies only after gestational diabetes, cessation help only to tobacco users, and lifestyle advice to the patients the clinician judges it right for.

CMS programs that list this measure: MIPS. CMS Measures Inventory Tool (CMIT) measure ID 00420. Steward: Centers for Medicare & Medicaid Services.
The steward did not write, review or endorse this package.

### Why it is measured

The specification describes the weeks after birth as a period that shapes the long-term health of mother and child. It cites guidance that a postpartum visit should assess physical, social and psychological well-being (ACOG Committee Opinion 736). The guidance was not read for this package.

### What this package computes

Computes the initial population, denominator and numerator for one patient. The numerator is read only from G9357, the quality data code by which a clinician reports that the required parts were done. The package does not check the parts one by one in the clinical record.

## How the specification was read

- Each patient counts once. The specification asks for at least one submission per patient and uses the most favorable code if there are more, so one G9357 meets the numerator even when G9358 is also reported.
- The measurement period limits the date of the maternity procedure only. The denominator criteria put no period limit on the visit, while the reporting instructions speak of patients seen during the performance period. The package follows the criteria, so a visit early in the next year counts.
- The postpartum visit is read from M1445, the only code the specification gives for it.
- M1445 and the performance code must be dated from the day of the maternity procedure through the day 12 weeks (84 days) later. The specification defines the visit and each component by that limit after the birth, and the procedure date is the only birth date in its criteria.
- The performance code must follow a maternity procedure that also has a qualifying visit, so a report for one pregnancy does not count for another.
- The specification removes procedures and visits done by telehealth but gives no code for them. A maternity procedure, M1445, G9357 or G9358 is ignored when it names an Encounter whose class is virtual, unless that Encounter was cancelled or entered in error. The specification does not say outright that a telehealth visit cannot meet the numerator. The package reads it that way because such a visit is not eligible for the measure.
- The quality data codes are read as Procedure resources with status completed.
- A maternity procedure is dated by the day it started and must have status completed.

## Data needed

- Procedure: status, code, performed, encounter (maternity procedures and quality data codes)
- Encounter: class, status (to find telehealth visits)

## Terminology

The logic names codes directly and uses no value set.

## Run it

`pnpm oq test` on this directory translates `cql/PostpartumFollowUpCareCoordination.cql` and runs the 48 synthetic
cases in `tests/`. See [Running measures](../../../docs/running-measures.md).

The same logic is written a second time as SQL on FHIR: views in `views/` turn FHIR resources into
tables, and the query in `sql/` returns one row per patient. `pnpm oq test-sql` on this directory runs
it over the same cases in DuckDB and in PostgreSQL.

## Known Limitations

- A patient whose record shows all the parts that apply but who has no G9357 counts as not meeting the numerator. An organization without quality data codes must first map its own evidence to G9357. That mapping must not require glucose screening without gestational diabetes, cessation help for a patient who does not use tobacco, or lifestyle advice the clinician judged unsuitable.
- The specification leaves a patient with neither G9357 nor G9358 out of the rate and counts the patient against data completeness. Here that patient stays in the denominator as not met. The CQL definition Has Performance Reported tells the two apart.
- CPT 59430 is not a delivery code, so its date is not the birth date. For those patients the 12-week limit rests on M1445, which itself states it.
- The other CPT codes cover the delivery and care around it. They must be dated with the delivery date. If a biller dates them, or CPT 59430, later than the visit, the visit is missed.
- Telehealth is seen only through the Encounter that a code itself names. A code that names no Encounter, or one whose class is not virtual, is taken as in person, even if another code from the same visit names a virtual Encounter.
- A visit after the period ends counts here, but the program may not accept it for that year. See the reading of the measurement period above.
- Results for deliveries late in the period are complete only 12 weeks after the period ends.
- The public terminology server used to check codes holds the January 2025 HCPCS release, which is older than M1445, and reports that code as unknown. M1445 was checked instead in the CMS January 2026 HCPCS file, which lists it as added on 2026-01-01.
- Quality data codes usually arrive on claims. A Claim or ExplanationOfBenefit resource is not read; the codes must be loaded as Procedure resources.
- The package does not attribute patients to a clinician or group.

## Provenance

Original CQL and synthetic test cases. The measure definition comes from:

- [2026 MIPS Clinical Quality Measure, Quality ID #336: Maternity Care: Postpartum Follow-up and Care Coordination](https://qpp.cms.gov/docs/QPP_quality_measure_specifications/CQM-Measures/2026_Measure_336_MIPSCQM.pdf), Version 10.0, December 2025, retrieved 2026-12-31

Evidence cited by the specification:

- American College of Obstetricians and Gynecologists. Committee Opinion No. 736: Optimizing Postpartum Care. 2018, reaffirmed 2021.
