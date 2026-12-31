# Diagnostic Delay of Venous Thromboembolism in Primary Care

## Intent

Percentage of episodes for patients 18 years of age and older with documented Venous Thromboembolism (VTE) symptoms in the primary care setting and who had a diagnosis of VTE that occurs \> 24 hours and within 30 days following the index primary care visit where symptoms for the VTE were first present.


## Test Cases

`tests/` holds the 65 synthetic test cases upstream publishes for this measure. Each file
is a FHIR Bundle with one patient and the MeasureReport upstream expects for it.
Upstream content, re-serialized onto one line per file.
Licensed display text was removed from: CPT 71260, CPT 99202.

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

- removed licensed display text from the test cases: CPT 71260, CPT 99202

Measure steward: Brigham and Womens Health. The steward is not the publisher of this
package, and Open Quality is not a measure steward. See
[`measures/cms-dqm-2026/README.md`](../README.md) for what the steward line means
on this collection.

Upstream describes this content as draft, translated from the QDM eCQMs as they
existed in MADiE. The package version is the upstream version and reflects that.

## Rights

The upstream repository is offered under CC0-1.0. The Measure resource in this package carries its own copyright and disclaimer text, reproduced verbatim with this statement. Which of these governs the measure content is unresolved, and Open Quality takes no position on it. Read the notice before you reuse this package.

From `fhir/Measure-CMS1173FHIRDiagnosticDelayVTE.json`, element `copyright`:

```text
This electronic Clinical Quality Measure (Measure) and related data specifications are owned and stewarded by the Brigham and Women's Hospital (BWH). BWH is not responsible for any use of the Measure. BWH makes no representations, warranties, or endorsement about the quality of any organization or physician that uses or reports performance measures and BWH has no liability to anyone who relies on such measures or specifications.

CPT(R) contained in the Measure specifications is copyright 2004-2024 American Medical Association.

LOINC(R) copyright 2004-2024 Regenstrief Institute, Inc.

This material contains SNOMED Clinical Terms(R) (SNOMED CT\[R\]) copyright 2004-2024 International Health Terminology Standards Development Organisation.

ICD-10 copyright 2024 World Health Organization. All Rights Reserved.

Due to technical limitations, registered trademarks are indicated by (R) or \[R\].

```

From `fhir/Measure-CMS1173FHIRDiagnosticDelayVTE.json`, element `disclaimer`:

```text
The performance Measure is not a clinical guideline and does not establish a standard of medical care, and has not been tested for all potential applications. THE MEASURE AND SPECIFICATIONS ARE PROVIDED "AS IS" WITHOUT WARRANTY OF ANY KIND.

```
