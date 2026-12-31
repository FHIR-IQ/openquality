# Child and Adolescent Major Depressive Disorder (MDD): Suicide Risk Assessment

## Intent

Percentage of patient visits for those patients aged 6 through 16 at the start of the measurement period with a diagnosis of major depressive disorder (MDD) with an assessment for suicide risk


## Test Cases

`tests/` holds the 41 synthetic test cases upstream publishes for this measure. Each file
is a FHIR Bundle with one patient and the MeasureReport upstream expects for it.
Upstream content, re-serialized onto one line per file.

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

Redistributed unmodified.

Measure steward: Mathematica. The steward is not the publisher of this
package, and Open Quality is not a measure steward. See
[`measures/cms-dqm-2026/README.md`](../README.md) for what the steward line means
on this collection.

Upstream describes this content as draft, translated from the QDM eCQMs as they
existed in MADiE. The package version is the upstream version and reflects that.

## Rights

The upstream repository is offered under CC0-1.0. The Measure resource in this package carries its own copyright and disclaimer text, reproduced verbatim with this statement. Which of these governs the measure content is unresolved, and Open Quality takes no position on it. Read the notice before you reuse this package.

From `fhir/Measure-CMS177FHIRChildMDDSuicideAssmt.json`, element `copyright`:

```text
Copyright 2025 Mathematica Inc. All Rights Reserved.

The PCPI and American Medical Association's (AMA) significant past efforts and contributions to the development and updating of the Measure is acknowledged.

```

From `fhir/Measure-CMS177FHIRChildMDDSuicideAssmt.json`, element `disclaimer`:

```text
The Measure is not a clinical guideline, does not establish a standard of medical care, and has not been tested for all potential applications. The Measure, while copyrighted, can be reproduced and distributed, without modification, for noncommercial purposes, e.g., use by health care providers in connection with their practices. Commercial use is defined as the sale, license, or distribution of the Measure for commercial gain, or incorporation of the Measure into a product or service that is sold, licensed or distributed for commercial gain.

Commercial uses of the Measure require a license agreement between the user and Mathematica. Neither Mathematica, the PCPI, nor the American Medical Association (AMA), nor the former AMA-convened Physician Consortium for Performance Improvement(R) (AMA-PCPI), nor their members shall be responsible for any use of the Measure. Mathematica encourages use of the Measure by other health care professionals, where appropriate.

THE MEASURE AND SPECIFICATIONS ARE PROVIDED "AS IS" WITHOUT WARRANTY OF ANY KIND.

Limited proprietary coding may be contained in the Measure specifications for convenience. A license agreement must be entered prior to a third party's use of Current Procedural Terminology (CPT\[R\]) or other proprietary code set contained in the Measure. Any other use of CPT or other coding by a third party is strictly prohibited. Mathematica, the AMA, and former members of the PCPI disclaim all liability for use or accuracy of any CPT(R) or other coding contained in the specifications.

CPT(R) contained in the Measure specifications is copyright 2004-2024 American Medical Association. LOINC(R) is copyright 2004-2024 Regenstrief Institute, Inc. This material contains SNOMED Clinical Terms(R) (SNOMED CT\[R\]) copyright 2004-2024 International Health Terminology Standards Development Organisation. ICD-10 is copyright 2024 World Health Organization. All Rights Reserved. Due to technical limitations, registered trademarks are indicated by (R) or \[R\].

```
