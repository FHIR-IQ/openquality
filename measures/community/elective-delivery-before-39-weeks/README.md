# Maternity Care: Elective Delivery (Without Medical Indication) at < 39 Weeks (Overuse)

> Draft written by AI agents from the public specification named below, and reviewed by AI agents.
> No clinician and no measure steward has reviewed it. Do not use it for reporting or for care.

## Intent

Of deliveries of one live baby before 39 weeks of pregnancy, the share that were cesareans or inductions chosen without a medical reason. A lower share is better.

CMS programs that list this measure: MIPS. CMS Measures Inventory Tool (CMIT) measure ID 00419. Steward: Centers for Medicare & Medicaid Services.
The steward did not write, review or endorse this package.

### Why it is measured

The specification says that babies born before 39 weeks have more breathing and other problems, and more intensive care stays, than babies born later (Clark 2009), and that early elective cesareans have been more common among Black women than White women (Kozhimannil 2018). The cited papers were not read for this package.

### What this package computes

Computes the initial population, denominator, denominator exception and numerator for each delivery procedure. Gestational age, whether the delivery was elective, and the medical reason are read only from the quality data codes a clinician reports. The package does not work them out from the clinical record.

## How the specification was read

- The unit counted is the delivery procedure, because the specification says the measure is submitted each time a procedure is performed.
- Delivery before 39 weeks is read from M1444, the only code the specification gives for it.
- The specification does not say how the birth diagnosis and the quality data codes are tied to a delivery. The package accepts one that names the same encounter as the delivery procedure, or that is dated the same day.
- The birth diagnosis Z37.0 is read as a Condition, either an encounter diagnosis or a problem list entry, dated by recordedDate or onset. It counts if its verification status is confirmed or absent.
- The specification's flow checks the performance codes in the order G9355, G9361, G9356. When more than one is reported for a delivery, the first in that order decides, so a delivery is never in both the exception and the numerator.
- The quality data codes are read as Procedure resources with status completed.
- A delivery is dated by the day its procedure started and must have status completed.

## Data needed

- Procedure: status, code, performed, encounter (deliveries and quality data codes)
- Condition: code, verificationStatus, recordedDate or onset, encounter (birth outcome diagnosis)

## Terminology

The logic names codes directly and uses no value set.

## Run it

`pnpm oq test` on this directory translates `cql/ElectiveDeliveryBefore39Weeks.cql` and runs the 54 synthetic
cases in `tests/`. See [Running measures](../../../docs/running-measures.md).

The same logic is written a second time as SQL on FHIR: views in `views/` turn FHIR resources into
tables, and the query in `sql/` returns one row per patient. `pnpm oq test-sql` on this directory runs
it over the same cases in DuckDB and in PostgreSQL.

## Known Limitations

- An early elective delivery with no G9356 counts as not meeting the numerator, which makes the result look better than it is. An organization without quality data codes must first map its own evidence to them.
- The specification leaves a delivery with none of the three performance codes out of the rate and counts it against data completeness. Here it stays in the denominator. The CQL definition Deliveries With Performance Reported tells the two apart.
- Two procedure records for one birth, for example from two clinicians, are counted twice. Filter to one clinician or group before running.
- Some of the CPT codes cover care before and after the birth as well. The procedure must be dated with the delivery date, not the span of that care.
- The public terminology server used to check codes holds the January 2025 HCPCS release, which is older than M1444, and reports that code as unknown. M1444 was checked instead in the CMS January 2026 HCPCS file, which lists it as added on 2026-01-01.
- Quality data codes and diagnoses usually arrive on claims. A Claim or ExplanationOfBenefit resource is not read.
- The specification removes deliveries done by telehealth. The package does not test for this, because the specification gives no code for it and a delivery is done in person.
- The package does not attribute deliveries to a clinician or group.

## Provenance

Original CQL and synthetic test cases. The measure definition comes from:

- [2026 MIPS Clinical Quality Measure, Quality ID #335: Maternity Care: Elective Delivery (Without Medical Indication) at < 39 Weeks (Overuse)](https://qpp.cms.gov/docs/QPP_quality_measure_specifications/CQM-Measures/2026_Measure_335_MIPSCQM.pdf), Version 10.0, December 2025, retrieved 2026-12-31

Evidence cited by the specification:

- [Clark SL, Miller DD, Belfort MA, et al. Neonatal and maternal outcomes associated with elective term delivery. Am J Obstet Gynecol. 2009;200(2):156.e1-156.e4.](https://doi.org/10.1016/j.ajog.2008.08.068)
- [Kozhimannil KB, Muoto I, Darney BG, et al. Early elective delivery disparities between non-Hispanic Black and White women after statewide policy implementation. Womens Health Issues. 2018;28(3):224-231.](https://doi.org/10.1016/j.whi.2017.11.008)
