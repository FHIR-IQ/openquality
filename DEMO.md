# Five minutes with Open Quality

I ran every command below against this repository and copied every block of
output from that run. Nothing here is illustrative.

You need Node 22 and pnpm.

```bash
git clone https://github.com/FHIR-IQ/openquality
cd openquality
pnpm install
```

## 1. Look at a package

A package is a directory. There is no database and no account.

```bash
ls measures/cms-fhir-2026/breast-cancer-screening
```

```text
README.md
cql
fhir
openquality.yaml
tests
```

The manifest is the whole format. This is the end of `openquality.yaml` for that
package:

```yaml
valueSets:
  - oid: 2.16.840.1.113883.3.464.1003.198.12.1071
    url: http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113883.3.464.1003.198.12.1071
    source: vsac
provenance:
  upstream: https://github.com/cqframework/ecqm-content-qicore-2025
  ref: d4e0edd01b7da2a3b43d5360156b43761438190a
  version: 0.4.000
  retrieved: 2026-08-01
  relationship: derived
  modifications:
    - "removed licensed display text from the test cases, or put the code in its place: CPT 99386, CPT 99395, CPT 99457, CPT 99509"
    - rewrote each test case that held such text, so a number such as 1.0 is written 1
```

Two things there are load bearing.

A package references value sets by OID and embeds no expansion. To run a measure you
need the expansions. For testing, step 4 downloads them from public sources. For
anything you report, get them from VSAC with your own account, which is free.

`relationship` is checked rather than asserted. CI re-runs the importer against
that exact upstream commit and fails if the result differs from the committed
tree by a single byte. `derived` means the importer changed something, and the
manifest names what. Where it changed nothing, the manifest says `unmodified`.

The manifest also holds the copyright and disclaimer text the measure carries,
under `rights`. Read it before you reuse the measure.

## 2. Validate it

```bash
pnpm oq validate measures/cms-fhir-2026/breast-cancer-screening
```

The last lines are below. Before them comes a warning for each test case that
uses the CPT code system.

```text
Level 1 (Described)

To reach the next level:
  - fhir.validate did not run
  - cql.translate did not run

Note: cql.translate, fhir.validate, and sql.parse will run on publish once
the deep validators exist. Until then Level 1 is the ceiling.
```

Read the last two lines carefully. Level 2 requires checks for CQL translation,
FHIR profiles and SQL. None of those checks exist yet. Every package in
the corpus sits at Level 1, and the tool says so instead of printing a badge it
has not earned.

Across the 2026 measures and the community ones:

```bash
pnpm oq validate-all measures/cms-fhir-2026 measures/community
```

```text
Checked 71 packages, 0 below Level 1
```

That is 54 measures and the 17 CQL libraries they share. Warnings come before and
after that line. They are about packages that include a library at a version not
published here, or one they do not list, and they are
[known](knowledge/corpus/2026-008-included-library-versions-not-published.md).

## 3. Watch the licensing rule fire

The terminology policy is code, not a paragraph in a README. Write a package
that gives a CPT code display text. Copy the template, which has
a manifest and a README, and put this file in place of its CQL:

```bash
cp -R measures/TEMPLATE demo-pkg
mv demo-pkg/cql/TemplateMeasure.cql demo-pkg/cql/Demo.cql
sed -i.bak 's/TemplateMeasure/Demo/' demo-pkg/openquality.yaml && rm demo-pkg/openquality.yaml.bak
```

Replace the text of `demo-pkg/cql/Demo.cql` with this. The wording is made up:

```cql
library Demo version '0.1.0'

codesystem "CPT": 'http://www.ama-assn.org/go/cpt'

code "Example visit": '99213' from "CPT" display 'Example visit wording'
```

```bash
pnpm oq validate ./demo-pkg
```

```text
error  cql/Demo.cql code '99213' from "CPT" carries display text. CPT descriptors are licensed and cannot be redistributed. Keep the code and the code system, remove the display string.
warn   cql/Demo.cql file references the CPT code system, which is AMA licensed and cannot be redistributed
warn   cql/Demo.cql code '99213' from "CPT" is not named by its system and number. If its name is the descriptor, that is licensed text. Name the code "CPT 99213" instead.

Level 0 (Shared)

To reach the next level:
  - content.forbidden reported an error
```

The note about the deep validators follows, as in step 2.

The package drops to Level 0 and the exit code is 1. You may reference the CPT
code and the code system. The descriptor is the licensed expression, so it stays
out. The policy permits LOINC and SNOMED CT display text, and the corpus carries
it with the attribution those licenses require in
[TERMINOLOGY.md](TERMINOLOGY.md).

## 4. Run a measure

```bash
pnpm run-cms125
```

```text
CMS125 published test cases: 66 of 66 match

The same mammogram, sent three ways:
  Observation       counts as screened
  DiagnosticReport  looks unscreened
  Procedure         looks unscreened

All as expected.
```

The first run downloads 17 MB of value sets, and prints that before these lines.
The patients are synthetic. [Run CMS125](docs/run-cms125.md) explains the result, and
[Running measures](docs/running-measures.md) covers the other measures and your own
patient files.

## 5. Read what someone already learned

This is the part that does not exist anywhere else, and the part with the least
in it. From `knowledge/cms122/2026-001-missing-hba1c-counts-as-poor-control.md`:

> A patient with diabetes and **no** HbA1c result during the measurement period
> counts in the numerator of CMS122 (poor control), not the denominator only.
> This trips up first-time implementers who assume "poor control > 9%" requires
> an actual result above 9%.

The entry carries structured front matter, so it is queryable rather than prose
in a wiki:

```yaml
id: cms122-2026-001
type: interpretation-issue
measure: cms/diabetes-glycemic-status-assessment-greater-than-9
measureVersion: "0.5.0"
status: resolved
categories: [measure-logic, cql]
```

An implementer who reads that before writing their numerator does not ship the
bug. On 2027-01-02 there were 28 entries: 16 on eight measures, and 12 on CQL and
on this corpus. The [library](https://openquality.us/library) lists them all.

## What this cannot do yet

- No hosted registry. Git is the distribution channel.
- No results fit for reporting. `oq score` runs measures over your patient files with
  an open source engine, and its rates are calculations, not reported scores.
- No Level 2. The deep validators are not written.
- No HEDIS logic, permanently. NCQA licensing excludes it.
- Knowledge entries on eight measures. Most measures here have none.

That last line is the project. Closing that distance is the whole ask.

## Contribute

The lowest-friction contribution needs no code and no employer sign-off battle:
file one interpretation issue for a measure you have implemented. If you have
ever written an internal memo explaining what a measure spec really means, that
memo is a contribution. See [CONTRIBUTING](CONTRIBUTING.md).
