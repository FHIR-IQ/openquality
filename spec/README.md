# Open Quality package specification

This directory defines the Open Quality package format, the conformance levels, and how both
map onto the HL7 **Canonical Resource Management Infrastructure (CRMI)** Implementation
Guide. The design rationale behind these choices lives in
[`../docs/superpowers/specs/`](../docs/superpowers/specs/).

The guiding decision: the `openquality.yaml` manifest is a friendly, SQL-inclusive front
door for authors, and CRMI is the interoperability target underneath it. A package is
authored as a simple directory and can be emitted as a CRMI artifact bundle that
CRMI-aware tooling — cqframework tooling, Reason Health's toolkit, and DEQM evaluators —
can consume. Open Quality tracks CRMI rather than inventing a parallel model.

## The package

A package is a directory with an `openquality.yaml` manifest and the artifacts it declares.

```yaml
id: cms/diabetes-glycemic-status-assessment-greater-than-9   # namespace/name
version: 0.5.0                             # semver, immutable once published
license: NOASSERTION                       # SPDX id from the allowlist, or NOASSERTION: see Rights
rights:                                    # required when redistributed files carry a notice
  upstreamLicense: CC0-1.0                 # what the upstream source is offered under
  statement: ...                           # what is and is not settled, in plain words
  notices:                                 # every embedded notice, verbatim
    - path: fhir/Measure-CMS122FHIRDiabetesAssessGreaterThan9Percent.json
      field: copyright                     # copyright | disclaimer
      text: ...
measurementPeriod: 2026                    # the measurement year, not the package version
measure:
  title: "Diabetes: Glycemic Status Assessment Greater Than 9%"
  steward: National Committee for Quality Assurance   # the measure steward, not the publisher
  identifiers: [CMS122FHIR]
dataModel: qi-core                         # fhir-r4 | qi-core | us-quality-core | qdm-5.6 | omop-5.4 | sql-on-fhir | custom
artifacts:                                 # the measure's own files
  - path: fhir/Measure-CMS122FHIRDiabetesAssessGreaterThan9Percent.json
    type: fhir/Measure
  - path: cql/CMS122FHIRDiabetesAssessGreaterThan9Percent.cql
    type: cql
dependencies:                              # shared libraries it includes directly, by package
  - id: cms/lib-fhirhelpers
    version: 4.4.0
  - id: cms/lib-qicorecommon
    version: 4.0.0
valueSets:                                 # referenced, never embedded
  - oid: 2.16.840.1.113883.3.464.1003.103.12.1001
    url: http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113883.3.464.1003.103.12.1001
    source: vsac
provenance:                                # required for redistributed content
  upstream: https://github.com/cqframework/ecqm-content-qicore-2025
  ref: d4e0edd01b7da2a3b43d5360156b43761438190a
  version: 0.5.000                         # the upstream Measure's version; keep it if you change yours
  retrieved: 2026-08-01
  relationship: derived                    # unmodified | derived
  modifications:                           # required when derived; say exactly what changed
    - "removed licensed display text from 3 code declarations: CPT 97804, CPT 97802, CPT 97803"
```

This is a real package, trimmed. The full manifest is at
[`measures/cms-fhir-2026/diabetes-glycemic-status-assessment-greater-than-9/`](../measures/cms-fhir-2026/diabetes-glycemic-status-assessment-greater-than-9/),
where it declares its Measure, its own CQL, seven direct dependencies and nine value sets.

Shared CQL libraries such as `FHIRHelpers` are packages of their own. A library package
declares `library` (its CQL `name` and header `version`) in place of `measure`:

```yaml
id: cms/lib-fhirhelpers
version: 4.4.0
library:
  name: FHIRHelpers      # must equal the CQL library header
  version: 4.4.000       # the header string exactly, which include statements use
artifacts:
  - path: cql/FHIRHelpers.cql   # exactly one CQL file
    type: cql
```

A package lists only its **direct** dependencies. Tools resolve them transitively, so
every output built from a measure (`oq fhir-bundle`, `oq fhir-package`, the MCP server's
`get_bundle`) carries every library it needs and still loads on its own. `oq validate-all`
fails if any dependency does not resolve to a package in the corpus. A hand-authored
package may still carry its own copy of a library as an artifact; that remains valid. See
[`../measures/README.md`](../measures/README.md).

Note also that `relationship` is `derived`, not `unmodified`, because licensed CPT display
descriptors were removed from the CQL. `unmodified` is a claim that the bytes match upstream,
and CI checks it by re-running the importer and diffing. Do not write `unmodified` on content
you changed.

### Rights

A FHIR resource can state its own terms in `copyright` and `disclaimer`. When a package
redistributes such a file, the manifest reproduces each notice in `rights.notices`, character
for character, and `license` is `NOASSERTION`: the package does not claim a license over text
that carries someone else's. `rights.upstreamLicense` records what the upstream source is
offered under, and `rights.statement` says what is unresolved. Recording both is not a
position on which one governs.

`oq validate` checks this (`manifest.rights`). On redistributed content, a notice that is
missing, reworded, or not found in the file it names is an error, and so is `CC0-1.0` beside
an embedded copyright notice. `NOASSERTION` is accepted only with `provenance` and a carried
copyright notice, so original work still needs a license from the allowlist.

Two fields carry more weight than their size suggests. `dataModel` is what makes shared SQL
usable by anyone other than its author. `valueSets` are references only — a licensing
control and a correctness control, since embedded expansions go stale.

## Conformance levels

Levels measure rigor, not FHIR adoption. A SQL-only package can reach the top.

| Level | Name | Requires |
|-------|------|----------|
| 0 | Shared | Valid manifest, at least one artifact, and either an open license or, for redistributed content, the notices its files carry. Any language. |
| 1 | Described | Level 0, plus a declared data model, typed artifacts, value sets resolvable by OID or canonical URL, and a README stating intent, known limitations, and provenance. |
| 2 | Verified | Level 1, plus deep validation passing per artifact: CQL translates to ELM; FHIR resources validate against the CRMI and QI-Core profiles; SQL parses against its declared dialect and ships its schema. |

Local validation reaches Level 1, and today that is the ceiling for every package: the
deep validators do not exist yet. Level 2 will be computed on publish once they do.

## Mapping to CRMI

CRMI models a knowledge artifact along four independent capability axes — **Shareable**,
**Computable**, **Publishable**, and **Executable** — and packages an artifact plus its
dependencies as a FHIR Bundle. Open Quality's fields and levels map onto that model as
follows.

### Fields

| Open Quality | CRMI / FHIR |
|--------------|-------------|
| `id` (namespace/name) | Canonical `url` (globally unique, version-independent) |
| `version` (semver, immutable) | Business `version` (CRMI CR 3.3), independent of resource history; immutability = CRMI released content |
| `license` | `crmi-license` extension, SPDX code |
| `rights.notices` | `copyright` on the bundle's asset-collection Library and on the package's own CQL Libraries; `NOTICE.txt` in the FHIR package |
| `measurementPeriod` | `effectivePeriod` |
| `measure.title` / `steward` / `identifiers` | `Measure.title` / `publisher` / `identifier` |
| `library.name` / `library.version` | `Library.name` / `Library.version`, from the CQL header |
| `dataModel` | The declared model (QI-Core, US Core, OMOP, SQL-on-FHIR ViewDefinition) |
| `artifacts[type: cql]` | A `Library` with `Library.content` |
| `valueSets` (OID reference) | A `depends-on` dependency, resolved through the version manifest; expansions never embedded |
| `provenance` | `RelatedArtifact` of type `derived-from`, plus `Provenance` on the bundle |
| `dependencies` | On the bundle's asset-collection Library, `relatedArtifact` of type `depends-on`; the package's own artifacts are `composed-of` |
| the package as a whole | A CRMI artifact Bundle whose first entry is an `asset-collection` Library (`CRMIManifestLibrary`) |

### Levels

| Open Quality level | CRMI capability |
|--------------------|-----------------|
| Level 0, Shared | **Shareable** — `url`, `version`, `title`, `status`, `description` |
| Level 1, Described | Shareable plus **Publishable** metadata — data model, provenance, resolvable references |
| Level 2, Verified | **Computable** and, where applicable, **Executable** — CQL translates to ELM; profiles validate |

### Lifecycle and versioning

Open Quality follows CRMI's status model: an artifact is **draft**, **active**, or
**retired**, an active artifact never returns to draft (a new version is required instead),
and a retired artifact never returns to active. Versions are immutable once published;
withdrawal carries a stated reason and nothing is deleted, so a measure cited in an audit
stays resolvable. Value-set version stability is handled the CRMI way, through a version
manifest that pins the versions used, rather than by embedding expansions.

### Distribution

A package is emitted as a CRMI artifact bundle in the `$package` shape by
`oq fhir-bundle` — the target
artifact plus its traced dependencies, first entry an outcome manifest that characterizes
the bundle. This is what lets an Open Quality package be installed and evaluated by tooling
that has never heard of `openquality.yaml`. Packaging measures as standard FHIR NPM
packages, registered through the FHIR package registry, is the near-term interoperability
goal.

## Status of this spec

Draft, and tracking CRMI as it ballots. Where this document and CRMI, the Quality Measure
IG, or CQL disagree, those specifications win and this one is corrected. Corrections and
proposals go through the process in [GOVERNANCE](../GOVERNANCE.md).
