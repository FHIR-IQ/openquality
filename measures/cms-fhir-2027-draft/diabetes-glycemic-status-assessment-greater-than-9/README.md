# Diabetes: Glycemic Status Assessment Greater Than 9%

**Draft for the 2027 annual update. For testing only.** Upstream says that all of this content is
under development and is included for the purposes of testing only.
The Measure resource gives 2028 as its measurement period.

## Intent

Percentage of patients 18-75 years of age with diabetes who had a glycemic status assessment (hemoglobin A1c \[HbA1c\] or glucose management indicator \[GMI\]) \> 9.0% during the measurement period

## Test Cases

`tests/` holds the 60 synthetic test cases upstream publishes for this measure. Each file
is a FHIR Bundle with one patient and the result upstream expects, as a MeasureReport.
Licensed display text was removed, or replaced by the code, for: CPT 97802, CPT 97803, CPT 97804, CPT 99386, CPT 99395, CPT 99509.
Upstream publishes each resource as its own file. The importer put those of each case into one Bundle,
where a number such as `1.0` reads `1`.

Run them with `pnpm oq test <this directory>`. Value set expansions are not in this
repository; [`docs/running-measures.md`](../../../docs/running-measures.md) says how to get them.

## Known Limitations

This file is generated, and known issues are not copied into it. See
[what implementers recorded about this measure](https://openquality.us/library#cms-2027-draft/diabetes-glycemic-status-assessment-greater-than-9),
and the entries under `corpus/` and `cql/` in [`knowledge/`](../../../knowledge/), which cover
more than one measure. Some of those name the measures they affect. If you find nothing,
nothing has been recorded here. It does not mean that there are no problems.

If you have implemented this measure and hit something a future implementer
should know, that is the most useful contribution you can make here. File it
in [`knowledge/`](../../../knowledge/). It needs a GitHub account and nothing else.

## Provenance

Redistributed from [https://github.com/cqframework/dqm-content-cms-2027](https://github.com/cqframework/dqm-content-cms-2027) at commit
`1467b811717bc6e9ec38e10d6d4b8d7eb9093998`, retrieved 2027-01-01.

Modified from the upstream content:

- removed licensed display text from 3 code declarations in the CQL: CPT 97804, CPT 97802, CPT 97803
- removed licensed display text from 3 codings in the Measure resource: CPT 97802, CPT 97803, CPT 97804
- renamed 3 codes whose name can carry licensed descriptor text, to the code system and number, in the CQL and in the CQL text the Measure resource carries: CPT 97804, CPT 97802, CPT 97803
- put the separate resource files of each test case into one transaction Bundle, where a number such as 1.0 is written 1
- removed licensed display text from the test cases, or put the code in its place: CPT 97802, CPT 97803, CPT 97804, CPT 99386, CPT 99395, CPT 99509

Measure steward: National Committee for Quality Assurance. The steward is not the publisher of this
package, and Open Quality is not a measure steward. See
[`measures/cms-fhir-2027-draft/README.md`](../README.md) for what the steward line means
on this collection.

The package version is the upstream version.

## Rights

The upstream repository is offered under CC0-1.0. The Measure resource in this package carries its own copyright and disclaimer text, reproduced verbatim with this statement. Which of these governs the measure content is unresolved, and Open Quality takes no position on it. Read the notice before you reuse this package.

From `fhir/Measure-CMS0122FHIRDiabetesAssessGT9Pct.json`, element `copyright`:

```text
This Physician Performance Measure (Measure) and related data specifications are owned and were developed by the National Committee for Quality Assurance (NCQA). NCQA is not responsible for any use of the Measure. NCQA makes no representations, warranties or endorsements about the quality of any product, test or protocol identified as numerator compliant or otherwise identified as meeting the requirements of the measure or specification. NCQA makes no representations, warranties, or endorsement about the quality of any organization or physician that uses or reports performance measures and NCQA has no liability to anyone who relies on such measures or specifications. NCQA holds a copyright in the Measure. The Measure may be used for internal, noncommercial purposes (e.g., use by healthcare providers in connection with their practices) without obtaining approval from NCQA. All other uses, including a commercial use (including but not limited to vendors using or embedding the measures and specifications into any product or service to calculate measure results for customers for any purpose), must be approved by NCQA and are subject to a license at the discretion of NCQA. (C) 2012-2027 National Committee for Quality Assurance. All Rights Reserved.

Limited proprietary coding is contained in the Measure specifications for user convenience. Users of proprietary code sets should obtain all necessary licenses from the owners of the code sets. NCQA disclaims all liability for use or accuracy of any third-party codes contained in the specifications.

CPT (R) only Copyright 2026 American Medical Association. All rights Reserved. No fee schedules, basic unit, relative values or related listings are included in CPT (R). AMA does not directly or indirectly practice medicine or dispense medical services. AMA assumes no liability for data contained herein.

This material contains content from LOINC (<http://loinc.org>). LOINC is copyright (C) Regenstrief Institute, Inc. and the Logical Observation Identifiers Names and Codes (LOINC) Committee and is available at no cost under the license at <http://loinc.org/license>. LOINC (R) is a registered United States trademark of Regenstrief Institute, Inc.

This material includes SNOMED Clinical Terms (R) (SNOMED CT \[R\]) which is used by permission of the International Health Terminology Standards Development Organisation (IHTSDO). All rights reserved. SNOMED CT (R), was originally created by The College of American Pathologists. "SNOMED" and "SNOMED CT" are registered trademarks of the IHTSDO.

ICD-10 is copyright 2026 World Health Organization. All Rights Reserved.

Some measures use RxNorm, a standardized nomenclature and coding for clinical drugs and drug delivery devices, which is made publicly available courtesy of the U.S. National Library of Medicine (NLM), National Institutes of Health, Department of Health and Human Services. NLM is not responsible for the measures and does not endorse or recommend this or any other product.

Certain codes are derived from the HL7 Terminology THO. THO is copyright (C)1989+ Health Level Seven International (HL7(R)) and is made available under the CC0 designation. For more licensing information see: <https://terminology.hl7.org/en/license.html>. "HL7" is a registered trademark of Health Level Seven International.
```

From `fhir/Measure-CMS0122FHIRDiabetesAssessGT9Pct.json`, element `disclaimer`:

```text
The performance Measure is not a clinical guideline and does not establish a standard of medical care, and has not been tested for all potential applications. THE MEASURE AND SPECIFICATIONS ARE PROVIDED "AS IS" WITHOUT WARRANTY OF ANY KIND.

Due to technical limitations, registered trademarks are indicated by (R) or \[R\] and unregistered trademarks are indicated by (TM) or \[TM\].
```
