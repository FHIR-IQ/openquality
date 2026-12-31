# Abdomen Computed Tomography (CT) - Use of Contrast Material

> Draft written by AI agents from the public specification named below, and reviewed by AI agents.
> No clinician and no measure steward has reviewed it. Do not use it for reporting or for care.

## Intent

Of the outpatient hospital claims for a CT of the abdomen, or of the abdomen and pelvis together, the share where the patient was scanned twice in one study, first without contrast and then with it. A lower share is better.

CMS programs that list this measure: Hospital Outpatient Quality Reporting. CMS Measures Inventory Tool (CMIT) measure ID 00005. Steward: Centers for Medicare & Medicaid Services.
The steward did not write, review or endorse this package.

### Why it is measured

Scanning once without contrast and again with it about doubles the radiation dose of a single scan and exposes the patient to the risks of the contrast material. For most reasons to image the abdomen one pass is enough, so a high share of double scans can point to avoidable exposure. The measure leaves out patients with conditions for which the double scan may be the right test.

### What this package computes

For one patient, the package finds outpatient institutional claims with an abdomen or abdominopelvic CT in the period, removes claims with an excluded diagnosis, and flags those with a combined study. It counts claims, while the CMS measure counts studies. It does not check that the patient has Medicare fee-for-service or that the hospital is paid under the Outpatient Prospective Payment System; whoever loads the data must load only such claims. It does not compute a facility's rate or apply the CMS minimum case count.

## How the specification was read

- The measurement period is July 1, 2025 through June 30, 2026. QualityNet gives those dates for the 2028 payment determination. The manual says only that the window is one year of claims.
- Claims are read as ExplanationOfBenefit, because the specification is written for final Medicare claims and QI-Core has no profile for them. A final claim is read as status active, use claim and outcome complete.
- The unit counted is the claim. The specification counts each study once, but a study is a line inside a claim, and the populations and test runner used here work on whole resources, so this package counts claims. That is a choice of this package, not a FHIR rule. A claim with two abdomen CT lines counts once, and meets the numerator if either line is a combined study. Two CQL definitions count the lines on claims that are not excluded: Count Of Studies In Denominator After Exclusions, and Count Of Combined Studies In Numerator After Exclusions. Sum each over patients to get the proportion by study.
- The outpatient hospital setting is read from claim type institutional and the CARIN Blue Button claim subtype outpatient. The specification names the setting but gives no code for it.
- Medicare fee-for-service and the payment system are left to whoever loads the data. The specification gives no code for either, and a claim in FHIR does not reliably state the payment system.
- A study belongs to the period by the date on its claim line. If the line has a period, its first day is used. If the line has no date, the first day of the claim is used. If neither has a date, the study is not counted.
- An excluded diagnosis counts when it is on the same claim as the CT, in any position. The specification says principal or secondary, so a diagnosis marked only as admitting or as the patient's reason for the visit does not count. An entry with one of those types and another type, such as principal, counts. A diagnosis with no type counts.
- A diagnosis on another claim does not exclude the CT, even on the same day. The specification looks at the diagnoses on the CT claim.
- Excluded claims are reported in their own population. The specification removes them from the initial patient population, which gives the same rate once a user subtracts them.
- One line for a scan without contrast and another for a scan with contrast do not make a combined study. The specification defines the numerator by the combined codes alone.
- No age limit is applied. The CMS inventory lists a target population of 18 and over, but the measure information form has no age criterion.

## Data needed

- ExplanationOfBenefit: status, use, outcome, type, subType, billablePeriod
- ExplanationOfBenefit.item: productOrService with a CPT code, serviced
- ExplanationOfBenefit.diagnosis: diagnosis as an ICD-10-CM code, type

## Terminology

Value sets are referenced, not included. Expanding them needs a free UMLS account.

- [Abdomen CT Without Contrast](https://vsac.nlm.nih.gov/valueset/2.16.840.1.113883.3.3157.1/expansion): named by the specification, denominator
- [Abdomen CT With Contrast](https://vsac.nlm.nih.gov/valueset/2.16.840.1.113883.3.3157.2/expansion): named by the specification, denominator
- [Abdomen CT Without then With Contrast](https://vsac.nlm.nih.gov/valueset/2.16.840.1.113883.3.3157.21/expansion): named by the specification, denominator and numerator
- [Adrenal Mass](https://vsac.nlm.nih.gov/valueset/2.16.840.1.113883.3.3157.1017/expansion): named by the specification, exclusion
- [Diseases of the Urinary System](https://vsac.nlm.nih.gov/valueset/2.16.840.1.113883.3.3157.1019/expansion): named by the specification, exclusion
- [Hematuria](https://vsac.nlm.nih.gov/valueset/2.16.840.1.113883.3.3157.1020/expansion): named by the specification, exclusion
- [Infections of the Kidney](https://vsac.nlm.nih.gov/valueset/2.16.840.1.113883.3.3157.1021/expansion): named by the specification, exclusion
- [Jaundice](https://vsac.nlm.nih.gov/valueset/2.16.840.1.113883.3.3157.1022/expansion): named by the specification, exclusion
- [Liver Lesion (Mass or Neoplasm)](https://vsac.nlm.nih.gov/valueset/2.16.840.1.113883.3.3157.1023/expansion): named by the specification, exclusion
- [Malignant Neoplasm of Bladder](https://vsac.nlm.nih.gov/valueset/2.16.840.1.113883.3.3157.1024/expansion): named by the specification, exclusion
- [Malignant Neoplasm of the Pancreas](https://vsac.nlm.nih.gov/valueset/2.16.840.1.113883.3.3157.1025/expansion): named by the specification, exclusion
- [Non-Traumatic Aortic Disease](https://vsac.nlm.nih.gov/valueset/2.16.840.1.113883.3.3157.1026/expansion): named by the specification, exclusion
- [Pancreatic Diseases](https://vsac.nlm.nih.gov/valueset/2.16.840.1.113883.3.3157.1027/expansion): named by the specification, exclusion
- [Unspecified Disorder of the Kidney And Ureter](https://vsac.nlm.nih.gov/valueset/2.16.840.1.113883.3.3157.1028/expansion): named by the specification, exclusion

## Run it

`pnpm oq test` on this directory translates `cql/AbdomenCTContrast.cql` and runs the 63 synthetic
cases in `tests/`. See [Running measures](../../../docs/running-measures.md).

The same logic is written a second time as SQL on FHIR: views in `views/` turn FHIR resources into
tables, and the query in `sql/` returns one row per patient. `pnpm oq test-sql` on this directory runs
it over the same cases in DuckDB and in PostgreSQL.

## Known Limitations

- Counting claims gives a different number from CMS whenever one claim carries more than one abdomen or abdominopelvic CT. The two study counts in the CQL are not populations, so the test cases do not check them.
- Claims from Medicare Advantage or other payers, and from hospitals not paid under the Outpatient Prospective Payment System, are counted if they are loaded.
- A claim without the CARIN Blue Button outpatient subtype is not counted. Data in another claim format must be mapped first.
- A diagnosis given as a reference to a Condition resource is not read. The code must be on the claim.
- The package does not check that a claim or a claim line was paid. A denied claim or line is counted if it is loaded. CMS says in its April 2024 questions and answers on the imaging efficiency measures that it uses paid claims.
- Some of the CMS exclusion value sets hold more than their names suggest. For example, in the expansions used for testing, Adrenal Mass includes some brain and thyroid neoplasms, and Pancreatic Diseases includes some hypoglycemia codes. The package uses the value sets as published.
- The synthetic cases were run with value set expansions from the public HL7 terminology server, tx.fhir.org, dated 2023 to 2026. They were not compared with a VSAC download.
- The CARIN Blue Button codes for claim subtype and diagnosis type are not on the terminology server used to check codes. They were checked against the code systems published in that implementation guide, version 2.2.0.

## Provenance

Original CQL and synthetic test cases. The measure definition comes from:

- [Rural Emergency Hospital Quality Reporting Specifications Manual, Measure Information Form OP-10](https://edge.sitecorecloud.io/michigansta4a14-msu70a4-prod718c-8cd0/media/project/msu/mcrh/docs/programs/hospital/reh_v30a_fullmanual.pdf), v3.0a, encounters 2026-01-01 through 2026-12-31, retrieved 2026-12-31. This is the CMS manual for a sister program that reports the same OP-10 measure, read from a copy a university hosts. The Hospital Outpatient Quality Reporting manual, v19.0a for 2026, sits behind a CPT license agreement on QualityNet and was not opened, so its OP-10 form has not been compared line by line.
- [Imaging Efficiency Measures Overview, QualityNet](https://qualitynet.cms.gov/outpatient/measures/imaging-efficiency), calendar year 2028 payment determination, retrieved 2026-12-31. Source of the measurement period.
- [OP-10 2024 Annual Reevaluation Report](https://qualitynet.cms.gov/files/66d9a1d42702fb414b4fdf5b?filename=OP-10_2024_ReevalReport.pdf), 2024, retrieved 2026-12-31. Source for who is in the initial patient population and for the use of final claims.

Evidence cited by the specification:

- [Mazloumi M, Van Gompel G, Kersemans V, de Mey J, Buls N. The presence of contrast agent increases organ radiation dose in contrast-enhanced CT. European Radiology. 2021;31(10):7540-7549.](https://doi.org/10.1007/s00330-021-07763-7)
