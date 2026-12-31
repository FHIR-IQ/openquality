# NHSN Glycemic Control Hypoglycemia Initial Population

## Intent

All inpatient encounters (including ED/Observation visits that end within 1 hour of the start of the inpatient encounter) for patients of all ages where at least one diabetes medication was ordered or administered during the encounter that is during the measurement period.


## Test Cases

`tests/` holds the 80 synthetic test cases upstream publishes for this measure. Each file
is a FHIR Bundle with one patient and the MeasureReport upstream expects for it.
Upstream content, re-serialized onto one line per file.
Licensed display text was removed from: CPT 64450, CPT 70490, CPT 99212.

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

- removed licensed display text from the test cases: CPT 64450, CPT 70490, CPT 99212

Measure steward: Centers for Disease Control and Prevention (CDC). The steward is not the publisher of this
package, and Open Quality is not a measure steward. See
[`measures/cms-dqm-2026/README.md`](../README.md) for what the steward line means
on this collection.

Upstream describes this content as draft, translated from the QDM eCQMs as they
existed in MADiE. The package version is the upstream version and reflects that.

## Rights

The upstream repository is offered under CC0-1.0. The Measure resource in this package carries its own copyright and disclaimer text, reproduced verbatim with this statement. Which of these governs the measure content is unresolved, and Open Quality takes no position on it. Read the notice before you reuse this package.

From `fhir/Measure-NHSNGlycemicControlHypoglycemiaInitialPopulation.json`, element `copyright`:

```text
Limited proprietary coding is contained in the Measure specifications for user convenience. Users of proprietary code sets should obtain all necessary licenses from the owners of the code sets.

```

From `fhir/Measure-NHSNGlycemicControlHypoglycemiaInitialPopulation.json`, element `disclaimer`:

```text
Disclaimer This performance measure is not a clinical guideline, does not establish a standard of medical care and has not been tested for all potential applications.

THE MEASURES AND SPECIFICATIONS ARE PROVIDED "AS IS" WITHOUT WARRANTY OF ANY KIND.

This measure and specifications are subject to further revisions.

```
