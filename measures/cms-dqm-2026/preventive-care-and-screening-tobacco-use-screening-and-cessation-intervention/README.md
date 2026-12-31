# Preventive Care and Screening: Tobacco Use: Screening and Cessation Intervention

## Intent

Percentage of patients aged 12 years and older who were screened for tobacco use one or more times during the measurement period AND who received tobacco cessation intervention during the measurement period or in the six months prior to the measurement period if identified as a tobacco user. Three rates are reported: a. Percentage of patients aged 12 years and older who were screened for tobacco use one or more times during the measurement period b. Percentage of patients aged 12 years and older who were identified as a tobacco user during the measurement period who received tobacco cessation intervention during the measurement period or in the six months prior to the measurement period c. Percentage of patients aged 12 years and older who were screened for tobacco use one or more times during the measurement period AND who received tobacco cessation intervention during the measurement period or in the six months prior to the measurement period if identified as a tobacco user

## Test Cases

`tests/` holds the 47 synthetic test cases upstream publishes for this measure. Each file
is a FHIR Bundle with one patient and the MeasureReport upstream expects for it.
Upstream content, re-serialized onto one line per file.
Licensed display text was removed from: CPT 96156, CPT 96158, CPT 98970, CPT 99024, CPT 99381, CPT 99385, CPT 99391, CPT 99395, CPT 99401, CPT 99411, CPT 99429.

Run them with `pnpm oq test <this directory>`. Value set expansions are not in this
repository; [`docs/running-measures.md`](../../../docs/running-measures.md) says how to get them.

## Known Limitations

None recorded yet. This section is deliberately empty rather than filled in
automatically: known limitations are exactly the knowledge that is not written
down anywhere, and inventing them would be worse than leaving the gap visible.

If you have implemented this measure and hit something a future implementer
should know, that is the most useful contribution you can make here. File it
in [`knowledge/`](../../../knowledge/). It needs a GitHub account and nothing else.

## Provenance

Redistributed from [https://github.com/cqframework/dqm-content-qicore-2025](https://github.com/cqframework/dqm-content-qicore-2025) at commit
`c0d733412bcc868feaba91d0f87b2e6e607e57a7`, retrieved 2026-12-31.

Modified from the upstream content:

- removed licensed display text from 4 code declarations in the CQL: CPT 96156, CPT 96158, CPT 99024, CPT 99429
- removed licensed display text from 4 codings in the Measure resource: CPT 96156, CPT 96158, CPT 99024, CPT 99429
- removed licensed display text from the test cases: CPT 96156, CPT 96158, CPT 98970, CPT 99024, CPT 99381, CPT 99385, CPT 99391, CPT 99395, CPT 99401, CPT 99411, CPT 99429

Measure steward: National Committee for Quality Assurance. The steward is not the publisher of this
package, and Open Quality is not a measure steward. See
[`measures/cms-dqm-2026/README.md`](../README.md) for what the steward line means
on this collection.

Upstream describes this content as draft, translated from the QDM eCQMs as they
existed in MADiE. The package version is the upstream version and reflects that.

## Rights

The upstream repository is offered under CC0-1.0. The Measure resource in this package carries its own copyright and disclaimer text, reproduced verbatim with this statement. Which of these governs the measure content is unresolved, and Open Quality takes no position on it. Read the notice before you reuse this package.

From `fhir/Measure-CMS138FHIRTobaccoScrnCessation.json`, element `copyright`:

```text
This Physician Performance Measure (Measure) and related data specifications are owned by the National Committee for Quality Assurance (NCQA). NCQA is not responsible for any use of the Measure. NCQA makes no representations, warranties or endorsements about the quality of any product, test or protocol identified as numerator compliant or otherwise identified as meeting the requirements of the measure or specification. NCQA makes no representations, warranties, or endorsement about the quality of any organization or physician that uses or reports performance measures and NCQA has no liability to anyone who relies on such measures or specifications. NCQA holds a copyright in the Measure. The Measure may be used for internal, noncommercial purposes (e.g., use by healthcare providers in connection with their practices) without obtaining approval from NCQA. All other uses, including a commercial use (including but not limited to vendors using or embedding the measures and specifications into any product or service to calculate measure results for customers for any purpose), must be approved by NCQA and are subject to a license at the discretion of NCQA. The Physician Consortium for Performance Improvement’s (PCPI) and American Medical Association’s (AMA) significant past efforts and contributions to the development and updating of the measure are acknowledged. (C) 2012-2025 National Committee for Quality Assurance. All Rights Reserved. Limited proprietary coding is contained in the Measure specifications for user convenience. Users of proprietary code sets should obtain all necessary licenses from the owners of the code sets. NCQA disclaims all liability for use or accuracy of any third-party codes contained in the specifications. CPT(R) codes, descriptions and other data are copyright 2025. American Medical Association. All rights reserved. CPT is a trademark of the American Medical Association. Fee schedules, relative value units, conversion factors and/or related components are not assigned by the AMA, are not part of CPT, and the AMA is not recommending their use. The AMA does not directly or indirectly practice medicine or dispense medical services. The AMA assumes no liability for data contained or not contained herein. Some measure specifications contain coding from LOINC(R) (https://loinc.org). The LOINC table, LOINC codes, LOINC panels and form file, LOINC linguistic variants file, LOINC/RSNA Radiology Playbook, and LOINC/IEEE Medical Device Code Mapping Table are copyright 2004-2025 Regenstrief Institute, Inc. and the Logical Observation Identifiers Names and Codes (LOINC) Committee, and are available at no cost under the license at https://loinc.org/kb/license/. This material contains SNOMED Clinical Terms(R) (SNOMED CT[R]) copyright 2004-2024 International Health Terminology Standards Development Organisation. ICD-10 copyright 2025 World Health Organization. All Rights Reserved. Some measures use RxNorm, a standardized nomenclature and coding for clinical drugs and drug delivery devices, which is made publicly available courtesy of the U.S. National Library of Medicine (NLM), National Institutes of Health, Department of Health and Human Services. NLM is not responsible for the measures and does not endorse or recommend this or any other product. “HL7” is the registered trademark of Health Level Seven International.
```

From `fhir/Measure-CMS138FHIRTobaccoScrnCessation.json`, element `disclaimer`:

```text
The performance Measure is not a clinical guideline and does not establish a standard of medical care, and has not been tested for all potential applications. THE MEASURE AND SPECIFICATIONS ARE PROVIDED "AS IS" WITHOUT WARRANTY OF ANY KIND. Due to technical limitations, registered trademarks are indicated by (R) or [R] and unregistered trademarks are indicated by (TM) or [TM].
```
