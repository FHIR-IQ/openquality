# Heart Failure (HF): Angiotensin-Converting Enzyme (ACE) Inhibitor or Angiotensin Receptor Blocker (ARB) or Angiotensin Receptor-Neprilysin Inhibitor (ARNI) Therapy for Left Ventricular Systolic Dysfunction (LVSD)

## Intent

Percentage of patients aged 18 years and older with a diagnosis of heart failure (HF) with a current or prior left ventricular ejection fraction (LVEF) <=40% who were prescribed or already taking ACE inhibitor or ARB or ARNI therapy during the measurement period

## Test Cases

`tests/` holds the 35 synthetic test cases upstream publishes for this measure. Each file
is a FHIR Bundle with one patient and the result upstream expects, as a MeasureReport.
Licensed display text was removed, or replaced by the code, for: CPT 33976. The files that held it
were rewritten, so a number such as `1.0` reads `1` in them. The others are as published.

Run them with `pnpm oq test <this directory>`. Value set expansions are not in this
repository; [`docs/running-measures.md`](../../../docs/running-measures.md) says how to get them.

## Known Limitations

This file is generated, and known issues are not copied into it. See
[what implementers recorded about this measure](https://openquality.us/library#cms/heart-failure-hf-angiotensin-converting-enzyme-ace-inhibitor-or-angiotensin-receptor-blocker-arb-or-angiotensin-receptor-neprilysin-inhibitor-arni-therapy-for-left-ventricular-systolic-dysfunction-lvsd),
and the entries under `corpus/` and `cql/` in [`knowledge/`](../../../knowledge/), which cover
more than one measure. Some of those name the measures they affect. If you find nothing,
nothing has been recorded here. It does not mean that there are no problems.

If you have implemented this measure and hit something a future implementer
should know, that is the most useful contribution you can make here. File it
in [`knowledge/`](../../../knowledge/). It needs a GitHub account and nothing else.

## Provenance

Redistributed from [https://github.com/cqframework/ecqm-content-qicore-2025](https://github.com/cqframework/ecqm-content-qicore-2025) at commit
`d4e0edd01b7da2a3b43d5360156b43761438190a`, retrieved 2026-08-01.

Modified from the upstream content:

- removed licensed display text from the test cases, or put the code in its place: CPT 33976
- rewrote each test case that held such text, so a number such as 1.0 is written 1

Measure steward: American Heart Association. The steward is not the publisher of this
package, and Open Quality is not a measure steward. See
[`measures/cms-fhir-2026/README.md`](../README.md) for what the steward line means
on this collection.

Upstream describes this content as draft, translated from the QDM eCQMs as they
existed in MADiE. The package version is the upstream version and reflects that.

## Rights

The upstream repository is offered under CC0-1.0. The Measure resource in this package carries its own copyright and disclaimer text, reproduced verbatim with this statement. Which of these governs the measure content is unresolved, and Open Quality takes no position on it. Read the notice before you reuse this package.

From `fhir/Measure-CMS135FHIRHFACEIorARBorARNIforLVSD.json`, element `copyright`:

```text
Copyright 2025 American College of Cardiology and American Heart Association. All Rights Reserved.
```

From `fhir/Measure-CMS135FHIRHFACEIorARBorARNIforLVSD.json`, element `disclaimer`:

```text
The Measure is not a clinical guideline, does not establish a standard of medical care, and has not been tested for all potential applications. 

The Measure, while copyrighted, can be reproduced and distributed, without modification, for noncommercial purposes, e.g., use by health care providers in connection with their practices. Commercial use is defined as the sale, license, or distribution of the Measure for commercial gain, or incorporation of the Measure into a product or service that is sold, licensed or distributed for commercial gain.
 
Commercial uses of the Measure require a license agreement between the user and the American College of Cardiology (ACC) or the American Heart Association (AHA). Neither the ACC, nor AHA, nor their members shall be responsible for any use of the Measure.

ACC and AHA encourage use of the Measure by other health care professionals, where appropriate.
THE MEASURE AND SPECIFICATIONS ARE PROVIDED "AS IS" WITHOUT WARRANTY OF ANY KIND.

Limited proprietary coding is contained in the Measure specifications for convenience. Users of the proprietary code sets should obtain all necessary licenses from the owners of these code sets. The ACC and AHA and their members disclaim all liability for use or accuracy of any Current Procedural Terminology (CPT[R]) or other coding contained in the specifications.

CPT(R) contained in the Measure specifications is copyright 2004-20234 American Medical Association. LOINC(R) is copyright 2004-20234 Regenstrief Institute, Inc. This material contains SNOMED Clinical Terms(R) (SNOMED CT[R]) copyright 2004-20234 International Health Terminology Standards Development Organisation. ICD-10 is copyright 20234 World Health Organization. All Rights Reserved.

The American Medical Association’s and the PCPI(R) Foundation’s significant past efforts and contributions to the performance measure are gratefully acknowledged.
Due to technical limitations, registered trademarks are indicated by (R) or [R].
```
