# Appropriate Workup Prior to Endometrial Ablation

> Draft written by AI agents from the public specification named below, and reviewed by AI agents.
> No clinician and no measure steward has reviewed it. Do not use it for reporting or for care.

## Intent

The share of adults having an endometrial ablation whose uterine lining was sampled, or biopsied at hysteroscopy, with results on record, in the year before the ablation.

CMS programs that list this measure: MIPS. CMS Measures Inventory Tool (CMIT) measure ID 00077. Steward: Centers for Medicare & Medicaid Services.
The steward did not write, review or endorse this package.

### Why it is measured

The specification reports that the guideline it cites lists endometrial cancer and hyperplasia as reasons not to ablate, and makes endometrial sampling and an assessment of the uterine cavity part of the evaluation before ablation (Laberge 2015). The guideline itself was not read for this package.

### What this package computes

Computes the initial population, denominator, denominator exclusion and numerator for one patient. The numerator is read only from the quality data code G9823 that a clinician reports with the ablation. The package does not look for the sampling procedure, the hysteroscopy or the pathology result in the record.

## How the specification was read

- The specification says both that the measure is submitted once per performance period and that it is submitted each time a procedure is performed. The package counts each patient once, because the specification defines the index date as the first ablation in the period and every other date depends on it.
- Age is taken on the index date. The specification says the date of the encounter, and the ablation is the only encounter it describes.
- The 12 months before the index date start on the same calendar day one year earlier, which counts, and end the day before the index date. The specification excludes the index date but does not say whether the first day counts.
- The numerator uses G9823, the only code the specification gives for it. The specification lets implementers use other codes that meet the intent but does not name any, so none were added.
- G9822, G9823 and G9824 are read as Procedure resources and must be dated on the index date. Each code is a statement about the 12 months before the ablation it is reported with, so a code dated with a later ablation describes a different 12 months.
- A patient is excluded by an earlier ablation record or by G9822. The specification lists the code, and the record is direct evidence of the same fact.
- A procedure is dated by the day it started and must have status completed.
- Exclusions are reported as their own population. The specification's flow removes them before it counts the denominator, which gives the same rate once a user subtracts them.
- If G9823 and G9824 are both reported for the index ablation, the numerator is met, because the specification's flow checks G9823 first.

## Data needed

- Patient: birthDate
- Procedure: status, code, performed (ablations, from 12 months before the measurement period, and quality data codes)

## Terminology

The logic names codes directly and uses no value set.

## Run it

`pnpm oq test` on this directory translates `cql/EndometrialAblationWorkup.cql` and runs the 39 synthetic
cases in `tests/`. See [Running measures](../../../docs/running-measures.md).

The same logic is written a second time as SQL on FHIR: views in `views/` turn FHIR resources into
tables, and the query in `sql/` returns one row per patient. `pnpm oq test-sql` on this directory runs
it over the same cases in DuckDB and in PostgreSQL.

## Known Limitations

- A patient whose biopsy and result are in the record but who has no G9823 is counted as not meeting the numerator. An organization without quality data codes must first map its own evidence to G9823.
- The specification leaves a case with neither G9823 nor G9824 out of the performance rate and counts it against data completeness. Here that patient stays in the denominator as not met. The CQL definition Has Performance Reported tells the two apart.
- Quality data codes usually arrive on claims. A Claim or ExplanationOfBenefit resource is not read; the codes must be loaded as Procedure resources.
- The specification removes procedures done by telehealth. The package does not test for this, because the specification gives no code for it and an ablation is done in person.
- The package does not attribute patients to a clinician or group.
- The engine used for the test cases finds a resource only if its meta.profile names the QI-Core profile, so every test resource carries one.

## Provenance

Original CQL and synthetic test cases. The measure definition comes from:

- [2026 MIPS Clinical Quality Measure, Quality ID #448: Appropriate Workup Prior to Endometrial Ablation](https://qpp.cms.gov/docs/QPP_quality_measure_specifications/CQM-Measures/2026_Measure_448_MIPSCQM.pdf), Version 10.0, December 2025, retrieved 2026-12-31

Evidence cited by the specification:

- Laberge P, Leyland N, Murji A, et al. Endometrial Ablation in the Management of Abnormal Uterine Bleeding. J Obstet Gynaecol Can. 2015;37(4):362-376.
