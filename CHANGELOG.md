# Changelog

What changed for people who use Open Quality, newest first. The repository has no numbered
releases, so entries are by date. The [commit history](https://github.com/FHIR-IQ/openquality/commits/main)
has every change, with its reason in the pull request.

## 2027-01-02

- `oq fhir-package` keeps every test case. Some test cases have the same `id` as another test case of the same measure, and
  only one of each group was in the package: 734 were missing, from 39 of the 52 measures for 2026. Each of those test
  cases now gets an `id` from its file name, there and in the output of `oq fhir-bundle`
  ([#118](https://github.com/FHIR-IQ/openquality/pull/118)). One test case of Hospital Harm, Severe Hypoglycemia gets one
  too, because its own is longer than FHIR allows ([#121](https://github.com/FHIR-IQ/openquality/pull/121)).
- The `.index.json` in the output of `oq fhir-package` has only what each resource says. Before, it gave `Bundle` as the
  `type` of every test case, a `kind` to every library, and an empty `url` or `version` where a resource has none
  ([#122](https://github.com/FHIR-IQ/openquality/pull/122)).
- `oq pack` and `oq fhir-package` use version 8 of the `tar` library, which fixes published security problems. The files
  they write are the same. `oq pack` now refuses a file with a name such as `c:notes.md`, which it used to rename, and a
  file at the top of a package with a name that starts with `@`, which it could replace with other files
  ([#115](https://github.com/FHIR-IQ/openquality/pull/115)).
- `oq` reads the usual layouts of the `library` and `using` lines in CQL: indented, quoted, spread over lines or split
  by comments ([#105](https://github.com/FHIR-IQ/openquality/pull/105),
  [#110](https://github.com/FHIR-IQ/openquality/pull/110)). Some library names are
  [still not read](docs/running-measures.md#value-sets).
- `oq test` and `oq score` run CQL that a manifest lists outside the `cql/` folder
  ([#108](https://github.com/FHIR-IQ/openquality/pull/108)).
- `oq valuesets` names each value set that a terminology server says it left codes out of
  ([#104](https://github.com/FHIR-IQ/openquality/pull/104)), and each CQL file it cannot read
  ([#100](https://github.com/FHIR-IQ/openquality/pull/100)).
- `oq score` leaves out a patient file that holds several versions of a record, or deletes one, and says so
  ([#103](https://github.com/FHIR-IQ/openquality/pull/103)).

## 2027-01-01

- **Five 2027 draft CMS measures**, for testing only, in
  [`measures/cms-fhir-2027-draft/`](measures/cms-fhir-2027-draft/)
  ([#80](https://github.com/FHIR-IQ/openquality/pull/80)).
- `oq test` runs measures written for US Quality Core ([#76](https://github.com/FHIR-IQ/openquality/pull/76)).
  `oq score` does not yet.
- A [guide for connectathon participants](docs/connectathon-guide.md), for HL7 FHIR Connectathon 44 on January 12-14
  ([#73](https://github.com/FHIR-IQ/openquality/pull/73)).
- **Download value sets again if you used `tx.fhir.org` before this date.** `oq` now asks for the US edition of
  SNOMED CT. Before, US-only codes were left out. [How](docs/running-measures.md#value-sets)
  ([#88](https://github.com/FHIR-IQ/openquality/pull/88)).
- `oq` reads the same layouts of an `include` line ([#99](https://github.com/FHIR-IQ/openquality/pull/99)).
- `oq valuesets` counts every value set that a measure's CQL and its shared libraries use
  ([#90](https://github.com/FHIR-IQ/openquality/pull/90)).
- `oq score` names every patient file it cannot use, and why ([#93](https://github.com/FHIR-IQ/openquality/pull/93)).
- The SQL view for CMS122 had 3 of the 5 HbA1c codes in the value set. It now has all five
  ([#61](https://github.com/FHIR-IQ/openquality/pull/61)).
- A package records the upstream version it was copied from ([#97](https://github.com/FHIR-IQ/openquality/pull/97)).
- The hosted MCP server limits request size ([#83](https://github.com/FHIR-IQ/openquality/pull/83)) and accepts the
  longest measure id ([#85](https://github.com/FHIR-IQ/openquality/pull/85)). The npm package is still 0.2.0, from
  2026-10-12, and does not have these changes ([#84](https://github.com/FHIR-IQ/openquality/issues/84)).
- Three [agent skills](databricks/skills/) to find a measure, load its value sets and run it
  ([#53](https://github.com/FHIR-IQ/openquality/pull/53)).

## 2026-12

- **Measures can be run, and not only read.** `oq test` runs a package's synthetic patients through its CQL and
  compares the counts, and `oq score` runs measures over your own patient files
  ([#38](https://github.com/FHIR-IQ/openquality/pull/38)). See [Running measures](docs/running-measures.md).
- Each of the 52 CMS measures for 2026 has the test cases published with it, and `pnpm run-cms125` runs one measure
  with one command ([#39](https://github.com/FHIR-IQ/openquality/pull/39)). One of the 52 cannot be run, because its
  CQL does not translate.
- **Each measure carries its own copyright and disclaimer text.** Before 2026-12-25 the imported measures were labelled
  CC0-1.0, which is what the upstream repository is offered under. Read the notice before you reuse a measure
  ([#28](https://github.com/FHIR-IQ/openquality/pull/28)).
- A packaged `Measure` points at the `Library` in the same package, so FHIR tools can find its logic
  ([#29](https://github.com/FHIR-IQ/openquality/pull/29)).
- CPT codes are named by number and not by their licensed description
  ([#44](https://github.com/FHIR-IQ/openquality/pull/44)).
- Known issue: CMS125 [misses a mammogram](knowledge/cms125/2026-002-mammogram-sent-as-report-or-procedure.md) that is
  sent as a report or a procedure ([#32](https://github.com/FHIR-IQ/openquality/pull/32)).
- The measures and the MCP server are on Databricks Marketplace, free, since 2026-12-31, and the agent skills since
  2027-01-01. [What each listing says](docs/databricks-listings.md).

## 2026-11

- Packages can use US Quality Core as their data model ([#25](https://github.com/FHIR-IQ/openquality/pull/25)).
- `oq validate` reports CMS authoring patterns it can see in CQL text. They never change a package's level
  ([#26](https://github.com/FHIR-IQ/openquality/pull/26)).
- Clinical evidence notes for five CMS measure areas ([#20](https://github.com/FHIR-IQ/openquality/pull/20)).

## 2026-10

- **An MCP server** lets an AI assistant read the measures and their known issues. It is hosted at
  `https://openquality.us/mcp` and published as `@openquality/mcp` ([setup](https://openquality.us/mcp-setup)).
- The 17 CQL libraries that the 2026 measures share are published once each. Before, every measure had its own copies.

## 2026-08

- **The first 52 measures**: CMS eCQMs for the 2026 reporting year. CI compares them with the upstream commit they came
  from.
- The [library](https://openquality.us/library), a page for each knowledge entry, and a
  [catalogue](https://openquality.us/index.json) that tools can read.
- `oq fhir-package` and `oq fhir-bundle` write a package in formats that FHIR tools read.
- The first measure from an outside contributor:
  [Hospital at Home eligibility](measures/community/hospital-at-home-eligibility/)
  ([#4](https://github.com/FHIR-IQ/openquality/pull/4)).

## 2026-07

- The package format, the conformance levels, and `oq validate` and `oq pack`.
