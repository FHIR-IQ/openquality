# Running measures

Measure packages in this repository carry CQL, and a package can carry synthetic test cases in `tests/`. This page says how to run
them, here or in another engine. The imported CMS measures have the test cases their upstream repository publishes.
The packages in `measures/community` have none yet, so for those `oq test` checks only that the CQL translates and
that its value sets are at hand.

To see one measure run first, use [`pnpm run-cms125`](run-cms125.md). It needs no setup beyond the install.

## With the tools in this repository

```bash
pnpm install
pnpm oq valuesets measures/cms-fhir-2026 measures/community   # once: fetch value set expansions
pnpm oq test measures/community/<package>                    # one package
pnpm oq test-all measures/cms-fhir-2026 measures/community   # every package with test cases
```

`oq test` translates the CQL to ELM with `@cqframework/cql`, runs every Bundle in `tests/` with
[`fqm-execution`](https://github.com/projecttacoma/fqm-execution), and compares each population count
with the `MeasureReport` inside that Bundle. It compares counts of patients or episodes, and not the
values of a measure observation. It prints one of five outcomes:

| Outcome | Meaning |
|---|---|
| matches | Every case ran, and every count that was compared equals the expected one |
| differs | A count does not equal the expected one, or a case could not be scored; the reason is printed |
| invalid | No case differs, but the translator reports an error or a population names no definition in the CQL, so another engine may refuse the measure |
| no cases | The CQL translates and there is nothing to compare |
| blocked | Nothing was run, because the CQL did not translate or a value set has no codes to hand |

A blocked package is not a pass. An engine that lacks a value set answers "not a member", which would
look like a clinical result, so the runner stops instead.

On 2026-12-31, 2,625 of the 2,653 test cases of the 2026 measures matched. Of the 52 measures, 41 matched fully. Seven had
a case that differs or could not be scored, three matched but have a translator error, and one is blocked because its
CQL does not translate. The cases are kept as published, so these show up in your run too. Those counts used
value sets from more than one source. With only the expansions `cqframework/dqm-content-qicore-2025` publishes,
11 of the 52 are blocked. The reasons we have
worked out are in [CMS157](../knowledge/cms157/2026-001-test-deck-dated-one-year-early.md),
[CMS1017](../knowledge/cms1017/2026-001-test-cases-that-contradict-the-measure.md) and
[CMS1028](../knowledge/cms1028/2026-001-exclusion-criterion-names-no-definition.md). Four other CMS1028 cases
and one case in each of four other measures also differ or cannot be scored; those have no entry yet. The value sets you load can change
the result: see [corpus-2026-013](../knowledge/corpus/2026-013-value-sets-published-with-one-page-of-codes.md).

The results for the five 2027 drafts are in [their collection](../measures/cms-fhir-2027-draft/README.md#results).

A matching test case shows that the logic gives the expected answer for that synthetic patient. It does
not show that the measure is clinically valid or fit for reporting.

### SQL

A package can also carry the logic as [SQL on FHIR](https://hl7.org/fhir/uv/sql-on-fhir/): ViewDefinitions in
`views/` and one query in `sql/`. No package has such a query yet.

```bash
pnpm oq test-sql measures/community/<package>
```

This builds the tables from the same test cases, runs the query in DuckDB and in PostgreSQL (as
[PGlite](https://pglite.dev)), and compares every population count with the expected one. The view evaluator is in
[`packages/runner/src/views.ts`](../packages/runner/src/views.ts). `tools/sql-on-fhir-suite.ts` runs the
[standard's shared test suite](https://github.com/FHIR/sql-on-fhir.js) against it. At commit `7fba790`
it passes 140 of 144 tests. The four it fails are tagged experimental and cover `lowBoundary` and `highBoundary`.

To use a query in your own database, create the tables with any SQL on FHIR view runner, load each value
set as a table with the columns `system` and `code`, and bind the two date parameters.

### Your own patients

```bash
pnpm oq score measures/cms-fhir-2026/colorectal-cancer-screening measures/cms-fhir-2026/hiv-screening \
  --patients path/to/bundles --period 2026 --json scores.json
```

The patients directory holds one FHIR R4 Bundle per patient, such as Synthea
writes. When two files have the same patient id, only the first is read, and the
command reports the other. When at least one measure runs, it also names any
file it could not use and why, and then exits with code 1. Such a file cannot be opened
(a folder, for example), is not valid JSON, cannot be read as FHIR, has a
Patient with no id, is a `history` Bundle, which can hold several versions of a
record and its deletion, has an entry that deletes a record (`request.method` is `DELETE`), or
has more than one entry of the same resource type with the same id, or more than one with the
same `fullUrl`, among the resource types the measure reads. `oq`
does not choose between versions. Records merged from two systems can share an id too, and
such a file is also refused. Any other file with no patient, or with
several that are all different, is named too but does not change the exit code, even when it
deletes a record or repeats one. Files whose names do not end
in `.json`, such as `.ndjson`, are not read, and the command lists them, except names
that start with a dot. It warns when no patient is in the initial
population, which often means that the period does not match the data.

For each measure it prints the counts, the rate, and
how many patients have a gap. The JSON file also lists those patients by id, so treat it
as patient data.

The command calculates a rate for proportion measures only. A ratio or continuous
variable measure can add up observed values, such as inpatient days. For those
the command prints the counts and says that the rate is not calculated.

A gap is a patient who is left in the denominator after exclusions and
exceptions, and who misses the numerator. When a lower rate is better, it is a
patient who is in the numerator. A gap is a prompt to look at the record. It is
not a finding about the patient's care.

What the command does to the data before it runs the logic:

- It resolves `urn:uuid:` references to `Type/id`.
- QI-Core logic selects resources by `meta.profile`. A resource that names no
  QI-Core profile gets the ones that fit its status, category and code
  ([profiles.ts](../packages/runner/src/profiles.ts)). This is not a conformance
  check.
- It ignores resource types the logic never retrieves.

Some measures, such as breast and cervical cancer screening, read sex from the
`us-core-sex` extension and from nothing else. An export with only `gender` or
`us-core-birthsex` leaves every patient out of them, with no error. The command
warns when that happens. `--sex-from-birthsex` copies birth sex across where the
extension is missing. Decide whether that is right for your data first.

Fourteen Measure resources code their improvement direction backwards. For those
the command uses the direction CMS publishes, and says so
([direction.ts](../packages/runner/src/direction.ts)).

A rate from this command is a calculation on the data you gave it. It is not a
reported score. No package calculates a CMS star rating.

### Value sets

This repository references value sets and does not hold their expansions; see
[TERMINOLOGY](../TERMINOLOGY.md). `oq valuesets` takes packages, or directories of packages. It looks for every value
set their CQL needs, with the libraries they depend on, and writes them to `.cache/`, which git ignores:

- With `UMLS_API_KEY` set, from the National Library of Medicine's Value Set Authority Center (VSAC).
  A key is free with a [UMLS account](https://uts.nlm.nih.gov/uts/signup-login).
- With `--server https://tx.fhir.org/r4`, from HL7's public terminology server, which holds many VSAC sets
  and needs no key. It is a shared test server: use it to develop, and use VSAC for anything you report.
  `oq` asks for the US edition of SNOMED CT. Without that the server uses the International edition and leaves
  out US-only codes. `oq` does not check which edition a server used. Older versions of `oq` did not ask for
  the US edition, and `oq` keeps what they downloaded. If you used one with this server, delete
  `.cache/valuesets/` and `.cache/cms125/`, and download again.
- With `--upstream <dir>`, from a local checkout of
  [`cqframework/ecqm-content-qicore-2025`](https://github.com/cqframework/ecqm-content-qicore-2025), which
  carries expansions for many of the sets its measures use.

The command exits with an error if a set is missing, if a package includes a library it does not list, or if
`oq` cannot read a library name and version in a CQL file. CQL also allows a library with no version and one with
a qualified name, such as `a.b.Name`. `oq` reads neither. It reads a quoted name only when the name holds nothing but
unaccented letters, digits and underscores. `oq test` and `oq score` do not run a measure whose own CQL file has
this problem. `hospital-at-home-eligibility` in `measures/community` includes a library it does not list, so a run
over that directory gets the other sets and still ends with an error.

A terminology server can leave codes out of a set when its version of the code system does not have them. When
the server says so the way `tx.fhir.org` does, the command names the set and prints how many warnings the server gave.
That server gives one warning for each code that a set lists. When a set is defined by a filter that names an unknown
code, one warning can stand for everything the filter would have added. The saved file in `.cache/valuesets/` has the
text of each warning. The set still counts as present and the exit code does not change, unless no codes are left:
then the download fails. `oq test` and `oq score` use the set without repeating the warning. A patient with only a
code that was left out is not found by that set.

An expansion changes from one VSAC release to the next, so record which release you used beside any result.

### Library versions

Some CMS measures include an older version of a shared library than the one published here. The
translator rejects that, so the runner changes the version in memory to the published one and prints each
change. The files are not touched. See
[`knowledge/corpus/2026-008`](../knowledge/corpus/).

### Measures written for US Quality Core

Some newer CMS drafts include libraries by package name, such as `hl7.fhir.uv.cql.FHIRHelpers`, and use the US Quality
Core 0.5.0 model. For those, the runner downloads three published packages to `.cache/`, about 3 MB in all, and
refuses a file whose SHA-256 is not the one recorded in [`shared.ts`](../packages/runner/src/shared.ts). The
[2027 drafts](../measures/cms-fhir-2027-draft/) need them.

The translator gets each library by its bare name, so a measure that reaches two libraries with one name is blocked.
Include a package's library by its package name and version, and your own libraries by bare name and version, as usual.
`oq fhir-bundle` and `oq fhir-package` do not include those libraries, and do not list them as dependencies of the
Library resources, so another engine needs the packages too.
`oq score` is blocked for these measures: it does not know the US Quality Core profiles yet, and would miss records
with no sign that it had.

## In another CQL engine

`pnpm oq fhir-bundle <package>` writes a FHIR Bundle with the Measure, its Library and every library it
depends on, and `pnpm oq fhir-package <package>` writes the same content as a FHIR NPM package. Libraries
included by package name are the exception: see the section above. Load
either one, load the value sets from VSAC, then post the test Bundles and evaluate the measure for the
period in each `MeasureReport`.

Only the engine named above has been run against these packages. Results from another engine are welcome
as a [knowledge entry](../knowledge/README.md).
