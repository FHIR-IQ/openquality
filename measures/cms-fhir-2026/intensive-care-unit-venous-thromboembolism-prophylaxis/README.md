# Intensive Care Unit Venous Thromboembolism Prophylaxis

## Intent

This measure assesses the number of patients who received Venous Thromboembolism (VTE) prophylaxis on the day of or the day after the initial admission (or transfer) to the Intensive Care Unit (ICU) or on the day of or the day after surgery end date for surgeries that end the day after ICU admission (or transfer) or have documentation why no VTE prophylaxis was given between the day of arrival and the day after ICU admission (for patients directly admitted as inpatients to the ICU) or on the day of or the day after surgery end date for surgeries that end the day after ICU admission (or transfer)

## Test Cases

`tests/` holds the 125 synthetic test cases upstream publishes for this measure. Each file
is a FHIR Bundle with one patient and the result upstream expects, as a MeasureReport.
They are as published.

Run them with `pnpm oq test <this directory>`. Value set expansions are not in this
repository; [`docs/running-measures.md`](../../../docs/running-measures.md) says how to get them.

## Known Limitations

This file is generated, and known issues are not copied into it. See
[what implementers recorded about this measure](https://openquality.us/library#cms/intensive-care-unit-venous-thromboembolism-prophylaxis),
and the entries under `corpus/` and `cql/` in [`knowledge/`](../../../knowledge/), which cover
more than one measure. Some of those name the measures they affect. If you find nothing,
nothing has been recorded here. It does not mean that there are no problems.

If you have implemented this measure and hit something a future implementer
should know, that is the most useful contribution you can make here. File it
in [`knowledge/`](../../../knowledge/). It needs a GitHub account and nothing else.

## Provenance

Redistributed from [https://github.com/cqframework/ecqm-content-qicore-2025](https://github.com/cqframework/ecqm-content-qicore-2025) at commit
`d4e0edd01b7da2a3b43d5360156b43761438190a`, retrieved 2026-08-01.

Redistributed unmodified.

Measure steward: The Joint Commission. The steward is not the publisher of this
package, and Open Quality is not a measure steward. See
[`measures/cms-fhir-2026/README.md`](../README.md) for what the steward line means
on this collection.

Upstream describes this content as draft, translated from the QDM eCQMs as they
existed in MADiE. The package version is the upstream version and reflects that.

## Rights

The upstream repository is offered under CC0-1.0. The Measure resource in this package carries its own copyright and disclaimer text, reproduced verbatim with this statement. Which of these governs the measure content is unresolved, and Open Quality takes no position on it. Read the notice before you reuse this package.

From `fhir/Measure-CMS190VTEProphylaxisICUFHIR.json`, element `copyright`:

```text
Measure specifications are in the Public Domain.

LOINC(R) copyright 2004-2024 Regenstrief Institute, Inc. This material contains SNOMED Clinical Terms(R) (SNOMED CT[R]) copyright 2004-2024 International Health Terminology Standards Development Organisation. ICD-10 copyright 2024 World Health Organization. All Rights Reserved.
```

From `fhir/Measure-CMS190VTEProphylaxisICUFHIR.json`, element `disclaimer`:

```text
These performance measures are not clinical guidelines, do not establish a standard of medical care, and have not been tested for all potential applications. The measures and specifications are provided without warranty.
```
