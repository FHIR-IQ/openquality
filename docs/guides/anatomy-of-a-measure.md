---
title: Anatomy of a measure
summary: The parts of a digital quality measure, shown file by file in one real package, with a worked example of six patients.
section: Start here
order: 20
checked: "2026-12-31"
---

This page is a developer reference. It walks through one real package, [Breast Cancer Screening](/measures/breast-cancer-screening) (CMS125), and says what each part does. Parts that this measure does not use are shown from other packages.

The package is a copy of draft FHIR content published upstream. It is not the version that clinicians report from. For 2026, CMS publishes [CMS125v14](https://ecqi.healthit.gov/ecqm/ec/2026/cms0125v14), which is written against an older data model, QDM 5.6.

## The files

```text
breast-cancer-screening/
  openquality.yaml     the manifest
  README.md            intent, limitations, provenance, rights
  fhir/Measure-CMS125FHIRBreastCancerScreening.json
  cql/CMS125FHIRBreastCancerScreening.cql
  tests/               66 synthetic patients, each with its expected result
```

You can open the [folder on GitHub](https://github.com/FHIR-IQ/openquality/blob/main/measures/cms-fhir-2026/breast-cancer-screening). The Measure says "the numerator is the CQL definition called Numerator". The CQL says what that means.

## The manifest

`openquality.yaml` is this project's own format, not a FHIR one. It identifies the package and says where it came from.

```yaml
id: cms/breast-cancer-screening
version: 0.4.0
license: NOASSERTION
measurementPeriod: 2026
dataModel: qi-core
dependencies:
  - id: cms/lib-hospice
    version: 6.18.0
valueSets:
  - oid: 2.16.840.1.113883.3.464.1003.108.12.1018
    source: vsac
provenance:
  ref: d4e0edd01b7da2a3b43d5360156b43761438190a
  relationship: derived
```

This is trimmed. `NOASSERTION` means the project claims no license over the content. The steward's copyright text is in the full file. Read it before you reuse the package.

## The populations

A measure sorts patients into groups called populations. The Measure resource names a CQL definition for each one:

```json
{
  "id": "Numerator_1",
  "code": { "coding": [ {
    "system": "http://terminology.hl7.org/CodeSystem/measure-population",
    "code": "numerator" } ] },
  "criteria": {
    "language": "text/cql-identifier",
    "expression": "Numerator"
  }
}
```

The meanings below follow the [glossary of the HL7 Quality Measure guide](https://hl7.org/fhir/us/cqfmeasures/STU5/glossary.html), version 5.0.0.

### Initial population

Everyone the measure looks at. All other groups are drawn from it. This is the real CQL:

```cql
define "Initial Population":
  AgeInYearsAt(date from
    end of "Measurement Period"
  ) in Interval[42, 74]
    and Patient.sex = '248152002'
    and exists AdultOutpatientEncounters."Qualifying Encounters"
```

There are three tests: age at the end of the period, sex, and a qualifying visit. The second is a common trap. `Patient.sex` is read from the `us-core-sex` extension only. If your export has `gender` but not that extension, nobody qualifies and no error appears. See [this knowledge entry](https://github.com/FHIR-IQ/openquality/blob/main/knowledge/corpus/2026-012-sex-read-from-one-extension-only.md).

### Denominator

The bottom of the fraction, before anyone is removed. Here it equals the initial population:

```cql
define "Denominator":
  "Initial Population"
```

### Denominator exclusions

Patients who should not be counted at all, whatever their result. Trimmed:

```cql
define "Denominator Exclusions":
  Hospice."Has Hospice Services"
    or ...
    or exists "Bilateral Mastectomy Diagnosis"
    or exists "Bilateral Mastectomy Procedure"
    or ...
    or PalliativeCare."Has Palliative Care in the Measurement Period"
```

See [Exclusions](/learn/exclusions) for the patterns that recur across measures.

### Numerator

The patients who got the care, or had the event, that the measure is about:

```cql
define "Numerator":
  exists ( ( ( [ObservationClinicalResult: "Mammography"] ).isDiagnosticStudyPerformed ( ) ) Mammogram
      where Mammogram.effective.toInterval ( ) ends during day of
        Interval["October 1 Two Years Prior to the Measurement Period", end of "Measurement Period"]
  )
```

Read it from the inside out:

1. `[ObservationClinicalResult: "Mammography"]` retrieves observations whose code is in the Mammography value set.
2. `isDiagnosticStudyPerformed` keeps those that are final, amended or corrected and have the category `imaging`.
3. The `where` line keeps those that end in the window. For 2026 the window opens on 2024-10-01.

The resource type matters. The same mammogram sent as a `DiagnosticReport` or a `Procedure` is not found. See [cms125-2026-002](https://github.com/FHIR-IQ/openquality/blob/main/knowledge/cms125/2026-002-mammogram-sent-as-report-or-procedure.md).

### Denominator exceptions

An exception removes a patient only when the numerator is **not** met. An exclusion removes the patient either way. CMS125 has no exceptions. The [heart failure beta blocker measure](/measures/heart-failure-hf-beta-blocker-therapy-for-left-ventricular-systolic-dysfunction-lvsd) does. Trimmed:

```cql
define "Denominator Exceptions":
  "Has Consecutive Heart Rates Less than 50"
    or "Has Hypotension Diagnosis"
    or "Has Asthma Diagnosis"
    or ...
```

So a patient with asthma who takes a beta blocker counts as a success. One who does not is taken out of the denominator.

### Measure population and measure observation

Some measures report a time or a quantity, not a share. They have a measure population in place of a denominator, and a measure observation: a function that returns a number for each member. [Median time from ED arrival to departure](/measures/median-time-ed-arrival-to-departure), a draft package, does this:

```cql
define function "Minutes From Arrival To Departure"(EDEncounter Encounter):
  difference in minutes between "Arrival Time"(EDEncounter) and "ED Departure Time"(EDEncounter)
```

Its Measure resource sets the aggregate method to `Median`.

## Settings that change the meaning

### Scoring type

Scoring decides which populations a measure may have. This is the [rule table in the HL7 guide](https://hl7.org/fhir/us/cqfmeasures/measure-conformance.html), shortened:

| Scoring | Result | Needs | Example here |
|---|---|---|---|
| Proportion | A share, 0 to 100% | Initial population, denominator, numerator | [Breast cancer screening](/measures/breast-cancer-screening) |
| Ratio | One count over another | Initial population, denominator, numerator; exceptions not allowed | [Falls with injury](/measures/hospital-harm-falls-with-injury) |
| Continuous variable | A mean, median or similar | Initial population, measure population, measure observation | [Median ED time](/measures/median-time-ed-arrival-to-departure) |
| Cohort | A list or count | Initial population only | [PQI 08, heart failure](/measures/pqi-08-heart-failure) |

### Population basis

The basis is the thing you count. CMS125 has the basis `boolean`: each patient is in or out, once. The ED measure has the basis `Encounter`: one patient with three visits can count three times. The CQL must return the same type as the basis.

### Measurement period

The period is a parameter, not a constant:

```cql
parameter "Measurement Period" Interval<DateTime>
```

Give the engine the full last day. In our tests an end of `2026-12-31`, with no time, missed events on December 31. An end of `2026-12-31T23:59:59.999Z` did not. The details are in [this test case](https://github.com/FHIR-IQ/openquality/blob/main/knowledge/cms125/test-cases/2026-003-same-mammogram-three-resource-types.md).

### Improvement notation

This says whether a higher score is good (`increase`) or bad (`decrease`). CMS125 is `increase`. Do not trust the code blindly: 15 packages copied from upstream have it backwards. [corpus-2026-011](https://github.com/FHIR-IQ/openquality/blob/main/knowledge/corpus/2026-011-improvement-direction-coded-backwards.md) lists them.

### Stratifiers

A stratifier splits the same result into groups. CMS125 reports a total and two age bands:

```cql
define "Stratification 1":
  AgeInYearsAt(date from
    end of "Measurement Period"
  ) in Interval[42, 51]
```

The second band is 52 to 74.

### Supplemental data

These are facts to report beside the result: race, ethnicity, payer and sex. They do not change who counts. In the CQL they are the definitions that start with `SDE`.

## Included libraries

Shared logic lives in separate CQL libraries, each its own package here:

```cql
include AdultOutpatientEncounters version '4.19.000' called AdultOutpatientEncounters
include Hospice version '6.18.000' called Hospice
include PalliativeCare version '1.18.000' called PalliativeCare
```

CMS125 includes eight directly, and one of those brings in a ninth. To read a measure fully you must follow them. The visit test, for example, is in [`lib-adultoutpatientencounters`](https://github.com/FHIR-IQ/openquality/blob/main/measures/cms-fhir-2026/lib-adultoutpatientencounters/cql/AdultOutpatientEncounters.cql).

`pnpm oq fhir-bundle <package>` writes the Measure and every library into one FHIR Bundle.

## Value sets

A value set is a named list of codes. The CQL points to it by URL:

```cql
valueset "Mammography": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113883.3.464.1003.108.12.1018'
```

The codes are not in this repository. You download them with your own free UMLS license from the National Library of Medicine's [Value Set Authority Center](https://www.nlm.nih.gov/vsac/support/index.html). [Quick start](/learn/quick-start-claude-code) shows how, and [Code systems](/learn/code-systems) explains the code systems.

## Test cases and expected results

Each file in `tests/` is a FHIR Bundle with one synthetic patient, the records the logic needs, and a `MeasureReport` with the expected counts. The file name says what is tested. `NUMPass-MammogramOct1DuringInterval.json` has a mammogram on 2024-10-01, the first day of the window.

`pnpm oq test <package>` runs all of them and compares every population count. A match shows that the logic gives the expected answer for those patients. It does not show that the measure is clinically right.

## Worked example: six patients

These are six of the 66 test patients. All are female, and each has one visit in 2026.

| Test file | What is in the record | Initial population and denominator | Exclusion | Numerator |
|---|---|---|---|---|
| `IPFail-41yoWOfficeVisEncJan1OfMP` | Age 41 at year end | No | | |
| `IPPass-42yoWOfficeVisEncJan1OfMP` | Age 42, no mammogram | Yes | No | No |
| `DENEXPass-BilateralMastProcOnDec31OfMP` | Bilateral mastectomy, 2026-12-31 | Yes | Yes | |
| `DENEXPass-HospiceEncOverlapsMP` | Hospice stay into 2026 | Yes | Yes | |
| `NUMPass-MammogramOct1DuringInterval` | Mammogram, 2024-10-01 | Yes | No | Yes |
| `NUMPass-MammogramDec31OfMPDuringInterval` | Mammogram, 2026-12-31 | Yes | No | Yes |
| **Total** | | **5** | **2** | **2** |

The [formula in the HL7 guide](https://hl7.org/fhir/us/cqfmeasures/measure-conformance.html) is:

```text
rate = (numerator - numerator exclusions)
       / (denominator - denominator exclusions - denominator exceptions)

     = (2 - 0) / (5 - 2 - 0) = 2 / 3 = 66.7%
```

We ran `oq score` over a folder with these six files. It agrees:

```text
cms/breast-cancer-screening
  Breast Cancer Screening
  66.7% (higher is better); initial-population 5, denominator 5, denominator-exclusion 2, numerator 2; 1 patients with a gap
```

The one gap is the woman aged 42 with no mammogram. Note two things:

- The denominator is printed as 5, not 3, because it is counted before exclusions. The expected results in the test files do the same.
- By age band, worked out by hand: 0 of 1 for ages 42 to 51, and 2 of 2 for ages 52 to 74. A total can hide a gap in one group.

## SQL on FHIR

CMS125 has no SQL version here. Some draft packages do, such as [Postpartum follow-up](/measures/postpartum-follow-up-care-coordination). They add two folders:

- `views/` holds ViewDefinitions. Each one flattens a FHIR resource into a table.
- `sql/` holds one query. It returns a row per patient, with a 1 or 0 for each population.

`pnpm oq test-sql <package>` runs the query over the same test patients in DuckDB and PostgreSQL.

## Reference table

Paths are inside the CMS125 package unless another package is named. Elements are from [FHIR R4 Measure](https://hl7.org/fhir/R4/measure.html). Extension names start with `cqfm-` and come from the HL7 Quality Measure guide.

| Concept | FHIR Measure element | Where to look |
|---|---|---|
| Steward, version | `publisher`, `version` | `openquality.yaml` |
| Rights | `copyright`, `disclaimer` | `rights.notices` in `openquality.yaml` |
| Logic library | `library` | `cql/CMS125FHIRBreastCancerScreening.cql` |
| Initial population, denominator, numerator | `group.population`, by `code` | CQL definitions with the same names |
| Exclusions | `group.population`, `denominator-exclusion` | `Denominator Exclusions` in the CQL |
| Exceptions | `group.population`, `denominator-exception` | Heart failure beta blocker package |
| Measure population, observation | `group.population`, `measure-population` and `measure-observation` | Median ED time package |
| Scoring | `scoring`; here, extension `cqfm-scoring` on `group` | Measure file |
| Population basis | extension `cqfm-populationBasis` on `group` | Measure file |
| Improvement notation | `improvementNotation`; here, an extension on `group` | Measure file |
| Measurement period | `effectivePeriod` | `Measurement Period` parameter in the CQL |
| Stratifier | `group.stratifier` | `Stratification 1` and `2` in the CQL |
| Supplemental data | `supplementalData` | `SDE ...` definitions in the CQL |
| Data needed | contained `Library`, `effective-data-requirements` | Measure file |
| Included libraries | `Library.relatedArtifact` in the emitted Bundle | `include` lines; `dependencies` in the manifest |
| Value sets | none directly | `valueset` lines; `valueSets` in the manifest |
| Expected result | a `MeasureReport`, not part of Measure | `tests/*.json` |

Scoring and improvement notation can sit on the Measure or on each group. In this file they are on the group only, so a reader that checks only the top level finds nothing.

## Next steps

- [Quick start](/learn/quick-start-claude-code) runs a package on your machine.
- [EHR data quality](/learn/ehr-data-quality) covers why a correct measure can still give a wrong rate.
- [Authoring measures](https://github.com/FHIR-IQ/openquality/blob/main/docs/authoring-measures.md) covers writing one.

An AI agent wrote this page. No human expert has reviewed it yet.

## Sources

- [Quality Measure Implementation Guide 5.0.0, measure conformance](https://hl7.org/fhir/us/cqfmeasures/measure-conformance.html) and [glossary](https://hl7.org/fhir/us/cqfmeasures/STU5/glossary.html), HL7 International, 2024-11-04. Read 2026-12-31.
- [Measure resource, FHIR R4 (4.0.1)](https://hl7.org/fhir/R4/measure.html), HL7 International. Read 2026-12-31.
- [CMS125v14, Breast Cancer Screening, 2026 performance period](https://ecqi.healthit.gov/ecqm/ec/2026/cms0125v14), eCQI Resource Center. Read 2026-12-31.
- [VSAC Support Center](https://www.nlm.nih.gov/vsac/support/index.html), National Library of Medicine, last reviewed 2026-08-03. Read 2026-12-31.
- Package files and knowledge entries in [this repository](https://github.com/FHIR-IQ/openquality), linked where used.
