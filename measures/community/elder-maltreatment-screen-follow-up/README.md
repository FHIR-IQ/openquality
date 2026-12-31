# Elder Maltreatment Screen and Follow-Up Plan

> Draft written by AI agents from the public specification named below, and reviewed by AI agents.
> No clinician and no measure steward has reviewed it. Do not use it for reporting or for care.

## Intent

The share of patients aged 60 or older with a qualifying visit during the year, not counting telehealth visits, who were screened for elder maltreatment with a named tool at a visit and, if the screen was positive, had a report to protective services or another responsible agency documented that day.

CMS programs that list this measure: MIPS. CMS Measures Inventory Tool (CMIT) measure ID 00228. Steward: Centers for Medicare & Medicaid Services.
The steward did not write, review or endorse this package.

### Why it is measured

The specification argues that abuse of older adults is common, seldom reported by clinicians and linked to worse health, and that a standard tool helps find it. It cites a national survey in which 14 percent of adults aged 70 or older reported some form of abuse in the past year (Rosay 2016), and a review of screening tools (Gallione 2017). It also cites the US Preventive Services Task Force, which found too little evidence to weigh the benefits and harms of screening older adults who show no signs of abuse (USPSTF 2018). These sources were not read for this package.

### What this package computes

Computes the initial population, denominator, denominator exception and numerator for one patient. The result of the screen, the follow-up plan and the reason for not screening are read only from the quality data codes a clinician reports with the visit. The package does not look for the screening tool, its score or the report to protective services in the record.

## How the specification was read

- The package follows the MIPS clinical quality measure, not the Medicare Part B claims version of the same measure. The claims version leaves out the procedure codes that Medicare does not cover.
- Each patient counts once. If different codes are reported at several visits, a performance-met code is used first, then a not-eligible code, then a not-met code. The specification says the most advantageous code is used and checks the codes in that order.
- The numerator uses G8733 and G8734 and the exception uses G8535, the only codes the specification gives for them. The specification lets implementers use other codes that meet the intent but does not name any, so none were added.
- A quality data code that names a visit in Procedure.encounter belongs to that visit whatever the code's own date, because the link says which visit it describes. The code can be recorded after midnight in a visit that began the day before, on a later day of a stay, or in a different time zone.
- A quality data code that names no visit belongs to every qualifying visit that starts on the code's date, because the date is then the only link.
- A visit is telehealth when HCPCS M1437 is reported for it or its Encounter.class is virtual. The specification lists M1437 and says telehealth visits must be removed. The class is FHIR's direct statement of the same fact.
- A patient with a telehealth visit stays in the measure if another qualifying visit was not telehealth. The specification removes the encounter, and only a remaining visit can then carry a report.
- The specification has no denominator exclusion, so telehealth visits are left out of the initial population, not reported as exclusions.
- A visit is dated by the day it starts. The specification asks for age on the date of the encounter and an encounter during the performance period, and a visit can run past midnight.
- Only visits with status finished count, because the specification asks for an encounter that took place.
- Procedure codes marked with an asterisk in the specification, which Medicare does not cover, count. The specification says so for this collection type.

## Data needed

- Patient: birthDate
- Encounter: status, class, type, period
- Procedure: status, code, performed, encounter (quality data codes and the telehealth code)

## Terminology

The logic names codes directly and uses no value set.

## Run it

`pnpm oq test` on this directory translates `cql/ElderMaltreatmentScreenFollowUp.cql` and runs the 44 synthetic
cases in `tests/`. See [Running measures](../../../docs/running-measures.md).

The same logic is written a second time as SQL on FHIR: views in `views/` turn FHIR resources into
tables, and the query in `sql/` returns one row per patient. `pnpm oq test-sql` on this directory runs
it over the same cases in DuckDB and in PostgreSQL.

## Known Limitations

- A patient whose screen is in the record but who has no quality data code is counted as not meeting the numerator. The specification does not require the codes for this collection type, so many records will lack them, and every such patient will show as not met. An organization without these codes must first map its own evidence to them.
- Telehealth is recognized only from M1437 or the encounter class virtual. A telehealth visit marked only by a place of service code, a claim modifier or a virtual location stays in the denominator and is not met if no screen was reported. Map such visits to M1437 or the virtual class first.
- The package does not compare the date of a linked code with the visit, so it cannot tell that a screen was done on another day and linked to the visit.
- A code that names no visit is matched on the calendar date alone. It is missed if it is dated after midnight in a visit that began the day before, on a later day of a stay, or in a different time zone from the visit. An evening visit in the United States that is stored in UTC has the next day's date. Link the codes to their visits to avoid this.
- The date of a visit is read as it is stored, so a visit stored in UTC can fall on the other side of the patient's birthday or of the start or end of the measurement period.
- The code G8733 says a follow-up plan was documented. The package cannot check that the plan was a report to a protective agency, or that it was made on the day of the positive screen.
- M1437 took effect on January 1, 2026. The public terminology server used to check codes holds the January 2025 HCPCS release, so it answers that the code is unknown. The code was checked against the January 2026 HCPCS file published by CMS, which describes it as encounters conducted via telehealth.
- An M1437 code that names no visit removes every visit that starts that day, including one held in person.
- Quality data codes usually arrive on claims. A Claim or ExplanationOfBenefit resource is not read; the codes must be loaded as Procedure resources.
- A visit is found by the code in Encounter.type. Several listed codes name a test or a therapy evaluation, and a system may record those only as a Procedure. Such a visit is missed unless its code is also put in Encounter.type.
- The package does not attribute patients or visits to a clinician or group.
- The specification leaves a case with no quality data code out of the performance rate and counts it against data completeness. Here it stays in the denominator as not met. The CQL definition Has Performance Reported tells the two apart.

## Provenance

Original CQL and synthetic test cases. The measure definition comes from:

- [2026 MIPS Clinical Quality Measure, Quality ID #181: Elder Maltreatment Screen and Follow-Up Plan](https://qpp.cms.gov/docs/QPP_quality_measure_specifications/CQM-Measures/2026_Measure_181_MIPSCQM.pdf), Version 10.0, December 2025, retrieved 2026-12-31
- [2026 Medicare Part B Claims Measure, Quality ID #181: Elder Maltreatment Screen and Follow-Up Plan](https://qpp.cms.gov/docs/QPP_quality_measure_specifications/Claims-Registry-Measures/2026_Measure_181_MedicarePartBClaims.pdf), Version 10.0, December 2025, retrieved 2026-12-31. Read only to compare its visit codes with the clinical quality measure.
- [January 2026 Alpha-Numeric HCPCS File](https://www.cms.gov/files/zip/january-2026-alpha-numeric-hcpcs-file.zip), January 2026, retrieved 2026-12-31. Used only to check the code M1437.

Evidence cited by the specification:

- [Rosay AB, Mulford CF. Prevalence estimates and correlates of elder abuse in the United States: The National Intimate Partner and Sexual Violence Survey. Journal of Elder Abuse & Neglect. 2016;29(1):1-14.](https://doi.org/10.1080/08946566.2016.1249817)
- [Gallione C, Dal Molin A, Cristina FVB, Ferns H, Mattioli M, Suardi B. Screening tools for identification of elder abuse: a systematic review. Journal of Clinical Nursing. 2017;26(15-16):2154-2176.](https://doi.org/10.1111/jocn.13721)
- [US Preventive Services Task Force. Intimate Partner Violence, Elder Abuse, and Abuse of Vulnerable Adults: Screening. 2018.](https://uspreventiveservicestaskforce.org/uspstf/recommendation/intimate-partner-violence-and-abuse-of-elderly-and-vulnerable-adults-screening)
