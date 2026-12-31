# NHSN Acute Care Hospital Monthly Initial Population 1

## Intent

Patients of all ages with inpatient (Inpt), emergency department (ED), observation (OBS), or short stay (SS) encounter type or with Inpt, ED, OBS, SS encounter class or with an Inpt, ED, OBS, SS location during the measurement period.


## Test Cases

`tests/` holds the 27 synthetic test cases upstream publishes for this measure. Each file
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

Measure steward: Centers for Disease Control and Prevention (CDC). The steward is not the publisher of this
package, and Open Quality is not a measure steward. See
[`measures/cms-dqm-2026/README.md`](../README.md) for what the steward line means
on this collection.

Upstream describes this content as draft, translated from the QDM eCQMs as they
existed in MADiE. The package version is the upstream version and reflects that.

## Rights

The upstream repository is offered under CC0-1.0. The Measure resource in this package carries its own copyright and disclaimer text, reproduced verbatim with this statement. Which of these governs the measure content is unresolved, and Open Quality takes no position on it. Read the notice before you reuse this package.

From `fhir/Measure-NHSNAcuteCareHospitalMonthlyInitialPopulation1.json`, element `copyright`:

```text
UNKNOWN

```

From `fhir/Measure-NHSNAcuteCareHospitalMonthlyInitialPopulation1.json`, element `disclaimer`:

```text
UNKNOWN

```
