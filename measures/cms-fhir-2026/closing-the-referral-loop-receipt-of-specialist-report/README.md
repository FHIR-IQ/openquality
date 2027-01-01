# Closing the Referral Loop: Receipt of Specialist Report

## Intent

Percentage of patients with referrals, regardless of age, for which the referring clinician receives a report from the clinician to whom the patient was referred

## Test Cases

`tests/` holds the 33 synthetic test cases upstream publishes for this measure. Each file
is a FHIR Bundle with one patient and the result upstream expects, as a MeasureReport.
Licensed display text was removed, or replaced by the code, for: CPT 90792, CPT 90839, CPT 96112, CPT 96116, CPT 96136, CPT 96138, CPT 96156, CPT 99381, CPT 99385, CPT 99391, CPT 99395. The files that held it
were rewritten, so a number such as `1.0` reads `1` in them. The others are as published.

Run them with `pnpm oq test <this directory>`. Value set expansions are not in this
repository; [`docs/running-measures.md`](../../../docs/running-measures.md) says how to get them.

## Known Limitations

This file is generated, and known issues are not copied into it. See
[what implementers recorded about this measure](https://openquality.us/library#cms/closing-the-referral-loop-receipt-of-specialist-report),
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

- removed licensed display text from 5 code declarations in the CQL: CPT 96112, CPT 96156, CPT 96136, CPT 96138, CPT 90839
- removed licensed display text from 5 codings in the Measure resource: CPT 90839, CPT 96112, CPT 96136, CPT 96138, CPT 96156
- renamed 5 codes whose name can carry licensed descriptor text, to the code system and number, in the CQL and in the CQL text the Measure resource carries: CPT 96112, CPT 96156, CPT 96136, CPT 96138, CPT 90839
- removed licensed display text from the test cases, or put the code in its place: CPT 90792, CPT 90839, CPT 96112, CPT 96116, CPT 96136, CPT 96138, CPT 96156, CPT 99381, CPT 99385, CPT 99391, CPT 99395
- rewrote each test case that held such text, so a number such as 1.0 is written 1

Measure steward: Centers for Medicare & Medicaid Services (CMS). The steward is not the publisher of this
package, and Open Quality is not a measure steward. See
[`measures/cms-fhir-2026/README.md`](../README.md) for what the steward line means
on this collection.

Upstream describes this content as draft, translated from the QDM eCQMs as they
existed in MADiE. The package version is the upstream version and reflects that.

## Rights

The upstream repository is offered under CC0-1.0. The Measure resource in this package carries its own copyright and disclaimer text, reproduced verbatim with this statement. Which of these governs the measure content is unresolved, and Open Quality takes no position on it. Read the notice before you reuse this package.

From `fhir/Measure-CMS50FHIRCRLReceiptofSpecialistReport.json`, element `copyright`:

```text
This electronic clinical quality measure (Measure) and related data specifications are owned and stewarded by the Centers for Medicare & Medicaid Services (CMS). CMS contracted (Contract # 75FCMC18D0027/ Task Order #: 75FCMC24F0144) with the American Institutes for Research (AIR) to develop this electronic measure. AIR is not responsible for any use of the Measure. AIR makes no representations, warranties, or endorsement about the quality of any organization or physician that uses or reports performance measures and AIR has no liability to anyone who relies on such measures or specifications.

Limited proprietary coding is contained in the Measure specifications for user convenience. Users of proprietary code sets should obtain all necessary licenses from the owners of the code sets. 

AIR disclaims all liability for use or accuracy of any third-party codes contained in the specifications.

CPT(R) contained in the Measure specifications is copyright 2004-2024 American Medical Association. LOINC(R) is copyright 2004-2024 Regenstrief Institute, Inc. This material contains SNOMED Clinical Terms(R) (SNOMED CT[R]) copyright 2004-2024 International Health Terminology Standards Development Organisation.
```

From `fhir/Measure-CMS50FHIRCRLReceiptofSpecialistReport.json`, element `disclaimer`:

```text
This performance Measure is not a clinical guideline, does not establish a standard of medical care, and has not been tested for all potential applications.

THE MEASURE AND SPECIFICATIONS ARE PROVIDED "AS IS" WITHOUT WARRANTY OF ANY KIND.

Due to technical limitations, registered trademarks are indicated by (R) or [R] and unregistered trademarks are indicated by (TM) or [TM].
```
