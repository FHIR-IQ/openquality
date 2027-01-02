# Open Quality

An open corpus of healthcare quality measures, and a shared record of what
implementers have learned about each one. Founder-stewarded today, with a written
commitment to community governance as it grows; see [GOVERNANCE](GOVERNANCE.md)
and [VISION](VISION.md).

Publish a measure in CQL, SQL, or SQL-on-FHIR. Everything is validated, versioned, and
open for review. Alongside the measures sits the part that usually gets lost: a typed
record of interpretation questions, defects, and test cases, attached to the measure and
pinned to a version.

Site: https://openquality.us

## Why this exists

Quality measurement is rebuilt from scratch inside every organization that does it.
Payers, health systems, and vendors each staff teams to implement the same national
measures against their own data, then pay auditors to certify the result. The same
ambiguities in the same specifications get rediscovered independently, the code is rarely
shared, and what one team learns about a measure rarely reaches the next.

There is no common unit for exchanging measure logic, and no shared place to record what
the community has figured out. Open Quality is an attempt at both: a package format
anyone can publish, and a knowledge corpus anyone can read.

The goal is an open marketplace for measure logic. Somewhere to find a measure, see what
other implementers already learned about it, and take the artifacts, without a vendor
contract, a licensing negotiation, or knowing the right person to ask. Today a researcher
or a small team has none of those things, and pays for access or goes without.

Browsing and downloading work now, through the [library](https://openquality.us/library),
a machine-readable [catalogue](https://openquality.us/index.json), and git. Publishing
still goes through a pull request. See [Status](#status).

### Who this is for

Today, getting an answer about a measure depends on knowing the right person.

A recent example. A PhD candidate wrote a Hospital at Home eligibility library that ran
at 30 to 40 seconds per patient. He could not tell whether the cause was his logic, his
engine, or his data. Someone made an introduction to an engineer who had spent years
optimizing CQL. That engineer explained it in one email: defines cache, functions do not,
every retrieve iterates the whole bundle. The library now runs in under a second, and
returns the same results.

That answer existed because of one introduction. It is not searchable, it is not attached
to a measure, and the next person will not find it.

Most people doing this work are not on Zulip, do not attend connectathons, hold no NCQA
support contract, and do not work at an insurer with a staff of analysts. As quality
measurement moves from manual abstraction to digital, they need somewhere to go that does
not depend on who they happen to know.

This is early and honest about it. The package format and the validation core work; the
hosted registry does not exist yet. See [Status](#status).

## How this fits the ecosystem

Open Quality is not another measure engine and not a competitor to the tools people
already rely on. It is the open corpus and community layer that sits alongside them.

- **[cqframework](https://github.com/cqframework)** builds the CQL language, the
  translator, the execution engines, and the annual eCQM/dQM content. Open Quality reuses
  that tooling and shared libraries rather than reinventing them, and points its content
  at the same connectathons.
- **[HL7 CRMI](https://build.fhir.org/ig/HL7/crmi-ig/)** (Canonical Resource Management
  Infrastructure) defines how knowledge artifacts are packaged, versioned, and moved
  through a lifecycle. That is the interoperability target, and Open Quality tracks it
  rather than inventing a parallel model. `oq fhir-bundle` emits the package as a CRMI
  artifact Bundle, the shape CRMI's `$package` operation returns, written as a file
  because there is no server here to run an operation on. `oq fhir-package` emits a FHIR
  NPM package that CQL Studio, the FHIR package registry, and IG Publisher already read.
  Both are built from one list of resources, so the two forms cannot drift apart.

  What still does not exist is a repository *service*: no `$package`, no `$data-requirements`,
  no search API. The artifacts are CRMI-shaped; the operations are not implemented.

  Format is deliberately not the product. Open Quality aims to ingest whatever standard
  format a tool already emits, so nobody has to adopt anything of ours to publish here.
  What is missing from the ecosystem is not another way to package a measure. It is an
  open place to find one. See [`spec/`](spec/).
- **Reason Health / ReasonHub** and other CRMI-native platforms are authoring and
  syndication systems. Open Quality is deliberately the *open, public-good* end of the
  same space, and aims to interoperate, not overlap.
- **[The FHIR package registry](https://registry.fhir.org)** distributes FHIR conformance
  artifacts, and does that well. It answers "where do I get this package." It is not built
  to answer "why is this measure slow," "does a missing HbA1c count as poor control," or
  "how did someone else read this denominator." Different problem, not a smaller one.
- **[NCQA's Digital Quality Implementers Community](https://www.ncqa.org/digital-quality-implementers-community/)**
  (DQIC) is a consensus effort focused, in NCQA's own description, first on *CQL engines*,
  with other tooling and languages as future work. Engines are well covered. Measures and
  analytics practice are not.

What Open Quality adds that isn't already covered: radical openness, first-class support
for **SQL and SQL-on-FHIR** (not just FHIR-canonical artifacts), and the
[knowledge corpus](#the-knowledge-corpus) of interpretation issues.

Being open source is also what makes the corpus possible. There is no HEDIS license to
negotiate and no legacy vendor to pay for the right to discuss a measure in public.

## Status

Pre-launch. The [changelog](CHANGELOG.md) lists what is new.

| Piece | State | What it is |
|-------|-------|------------|
| Package format | shipped | Manifest schema, conformance levels, license policy, content scanning, provenance |
| Validation core | shipped | Validates a package directory and computes its level |
| `oq` CLI | shipped | Check a package (`validate`, `validate-all`), package it (`pack`, `fhir-package`, `fhir-bundle`) and run it (`test`, `test-all`, `test-sql`, `score`, `valuesets`) |
| Running measures | shipped | `oq test` compares a measure's results with its published test cases, and `oq score` runs measures over your own patient files. Uses the open source engine `fqm-execution`; see [Running measures](docs/running-measures.md). Not for reporting |
| Seed corpus | shipped | 52 eCQM packages imported from cqframework, each with the copyright and disclaimer text its Measure carries, plus the 17 shared CQL libraries they depend on as packages of their own, with a CI drift check. Each measure has the synthetic test cases upstream publishes for it |
| 2027 drafts | shipped, for testing only | Five draft CMS measures for the 2027 annual update, in [`measures/cms-fhir-2027-draft/`](measures/cms-fhir-2027-draft/), generated and checked for drift the same way |
| MCP server | shipped | Read-only, five tools, at `https://openquality.us/mcp`; see [below](#connecting-an-agent-or-ide-mcp) |
| Deep validators | next | CQL to ELM, FHIR profile validation, SQL parsing, VSAC resolution. `oq test` translates CQL, but that does not count towards a level yet |
| Registry | planned | Publish, search, install |
| Registry-hosted feedback | planned | The [`knowledge/`](knowledge/) corpus, searchable and writable from a web UI instead of a pull request |

Local validation stops at Level 1, and so does the seeded corpus. Level 2 needs
the deep validators, which do not exist yet.

## Repository map

This is a single repository, laid out so the intent is legible at a glance.

| Path | What lives here |
|------|-----------------|
| [VISION.md](VISION.md) | The problem, the mission, and the next year's goals |
| [`spec/`](spec/) | The package format, the conformance levels, and the CRMI mapping |
| [`measures/`](measures/) | Measure package collections, indexed by data model and year |
| [`knowledge/`](knowledge/) | The interpretation-issue corpus — questions, defects, and test cases per measure |
| [`TERMINOLOGY.md`](TERMINOLOGY.md) | Which code systems may be redistributed, and with or without display text |
| `packages/` | The tooling: `@openquality/core`, the `oq` CLI, the importer, the runner, and the MCP server (`@openquality/mcp`) |
| `site/` | The openquality.us front end, and the hosted MCP endpoint (`site/api/mcp.ts`) |
| [CHANGELOG.md](CHANGELOG.md) | What changed, by date |
| `databricks/` | A notebook, agent skills and table descriptions for Databricks |
| `docs/` | How to [run measures](docs/running-measures.md), design specs, implementation plans, the [connectathon scenario](docs/connectathon-clinical-reasoning.md), and its [participant guide](docs/connectathon-guide.md) |

## Try it

Requires Node 22 and pnpm.

```bash
pnpm install
pnpm test
pnpm oq validate-all measures/cms-fhir-2026
```

Expected output:

```text
Checked 69 packages, 0 below Level 1
```

That is 52 measures and the 17 shared CQL libraries they depend on, each published once. The
warnings around that line are about included library versions, and are [known](knowledge/corpus/2026-008-included-library-versions-not-published.md).

To run a measure and compare it with its published test cases:

```bash
pnpm run-cms125
```

The first run downloads 17 MB of value sets. [Run CMS125](docs/run-cms125.md) shows what you should see.

## Reading the corpus from a tool

There is no registry server, and a tool that wants to list or fetch packages does not
need one. The whole read interface is one static document:

```text
https://openquality.us/index.json
```

No credentials, no OAuth, no host for anyone to run. It lists every package with its
id, version, steward, data model, licence, conformance level, and the repository paths
of its manifest and artifacts, plus every knowledge entry. A client reads it, decides
what it wants, and fetches those paths from the `raw` base URL the document names.

The conformance level in that file is computed by running the same validator
`oq validate` runs, not asserted, and CI fails if the file drifts from the corpus it
describes.

`ref` is `main`, which moves. Pin a commit or tag and substitute it into `raw` if you
need the same bytes twice.

## Connecting an agent or IDE (MCP)

The corpus is also served over the [Model Context Protocol](https://modelcontextprotocol.io),
so a coding agent can read a measure's code and the context around it while you work:

```text
https://openquality.us/mcp
```

Streamable HTTP, read-only, no account or key. In Claude Code:

```bash
claude mcp add --transport http openquality https://openquality.us/mcp
```

It is listed in the official [MCP Registry](https://registry.modelcontextprotocol.io)
as `us.openquality/mcp`. Configs for Cursor, VS Code and the MCP Inspector are at
[openquality.us/mcp-setup](https://openquality.us/mcp-setup).

| Tool | Returns |
|------|---------|
| `search_measures` | Packages matching a CMS id, title words, steward or package id |
| `get_measure` | License, provenance (upstream commit, `unmodified` or `derived`, and exactly what changed), value set references, file list, known issue summaries |
| `get_artifact` | The raw text of one file the package lists |
| `get_bundle` | The CRMI artifact Bundle, the shape `$package` returns |
| `known_issues` | Knowledge entries with their full text |

Every result ends with the commit it was served from, the package license, and the
content policy, so the terms travel with the code into the agent's context. The
server reads only the files `index.json` lists. The hosted endpoint reads the
repository at the commit it was deployed from.

To run it locally over stdio, from npm:

```bash
npx -y @openquality/mcp                  # GitHub, main
npx -y @openquality/mcp --ref <sha>      # GitHub, a fixed commit
npx -y @openquality/mcp --root <clone>   # a local clone, no network
```

## Using a measure in CQL Studio or another FHIR tool

A package can be emitted as a FHIR NPM package, which is the format CQL Studio
loads, the FHIR package registry serves, and IG Publisher produces:

```bash
pnpm oq fhir-package measures/cms-fhir-2026/diabetes-glycemic-status-assessment-greater-than-9
```

Each CQL file becomes a `Library` resource carrying the CQL as a `text/cql`
attachment, with its `include` statements stated as `depends-on`. FHIR resources
the package already holds, such as a SQL-on-FHIR `ViewDefinition`, are packaged
as they are. A `Measure` is the exception: its `library` is pointed at the
`Library` in the package, and the copy gets its own canonical URL and names the
original as `derived-from`, at the upstream version the manifest's `provenance`
records.

The resources are marked `experimental` and their canonical URLs point at
`openquality.us` rather than at the measure steward, because a repackaged copy is
not an authoritative publication of the logic. The tarball is byte-for-byte
reproducible, so its digest addresses its content.

## What a package looks like

A package is a directory with an `openquality.yaml` manifest and the artifacts the
manifest declares.

```yaml
id: cms/diabetes-glycemic-status-assessment-greater-than-9
version: 0.5.0
license: NOASSERTION          # the files carry their own notice
rights:
  upstreamLicense: CC0-1.0    # what the upstream repository is offered under
  statement: ...              # says which terms govern is unresolved
  notices:
    - path: fhir/Measure-CMS122FHIRDiabetesAssessGreaterThan9Percent.json
      field: copyright        # and a second entry for disclaimer
      text: ...               # verbatim, in full
measurementPeriod: 2026
measure:
  title: "Diabetes: Glycemic Status Assessment Greater Than 9%"
  steward: National Committee for Quality Assurance
  identifiers: [CMS122FHIR]
dataModel: qi-core
artifacts:
  - path: cql/CMS122FHIRDiabetesAssessGreaterThan9Percent.cql
    type: cql
valueSets:
  - oid: 2.16.840.1.113883.3.464.1003.198.12.1013
    url: http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113883.3.464.1003.198.12.1013
    source: vsac
```

Trimmed from the real package in
[`measures/cms-fhir-2026/diabetes-glycemic-status-assessment-greater-than-9/`](measures/cms-fhir-2026/diabetes-glycemic-status-assessment-greater-than-9/),
which declares nine artifacts and nine value sets in full.

A package references value sets by OID and never embeds the expansions. This keeps VSAC
and CPT licensed content out of the artifact, so the file is safe to publish.

`dataModel` is what makes shared SQL usable by anyone other than its author. SQL written
against an undeclared warehouse schema is unreadable to a stranger.

## Conformance levels

Levels measure rigor, not FHIR adoption. A SQL-only package can reach the top. Most
organizations doing quality measurement write SQL against a warehouse, not CQL. A level
system that required FHIR to reach the top would exclude them.

- **Level 0, Shared.** Valid manifest, at least one artifact, and either an open license or,
  for redistributed content, the notices its files carry. Any language.
- **Level 1, Described.** Declared data model, typed artifacts, resolvable value sets, and
  a README stating intent, known limitations, and provenance.
- **Level 2, Verified.** Deep validation passes for every artifact. CQL translates to ELM.
  FHIR resources validate against the CRMI and QI-Core profiles. SQL parses against its
  declared dialect and ships its schema.

Full definitions, including the CRMI mapping, are in [`spec/`](spec/).

## The knowledge corpus

The measures are half the value. The other half is what the community learns about them.

[`knowledge/`](knowledge/) holds typed feedback attached to a measure and pinned to a
version — a question, an interpretation issue, a defect report, an implementation note, or
a validation result. "Known interpretation issues for CMS122" becomes a query instead of
an archaeology project.

This is also the contribution an employer will often approve when they will not approve
releasing the SQL itself. The schema is built as a machine-readable superset of the
categories in the [ONC eCQM Issue Tracker](https://oncprojectracking.healthit.gov/support/projects/CQM/summary),
so the corpus is continuous with where implementers already file questions.

## Content policy

Original work needs an open license. Redistributed content must carry, verbatim, any
copyright and disclaimer text its files embed. No HEDIS logic. No redistributed VSAC expansions. No CPT
display descriptors, which are AMA licensed; a CPT code and code system may be
referenced. Full rules per code system are in [TERMINOLOGY](TERMINOLOGY.md).

NCQA holds copyright on the HEDIS specifications, so that logic cannot be published here.
You can publish your own implementation written against a public specification. You can
also publish test cases and review comments, which is often the part an employer will
approve releasing even when they will not release the SQL.

The forbidden content scanner is a heuristic first filter. It will miss things and it will
produce false positives. It is backed by a takedown process, not presented as a guarantee.

## Get involved

Community is the point, and none of these ask you to publish code.

Everyone who has contributed so far arrived holding a problem rather than a package: a
bug in the validator, a claim that was not true, or a use case the tool did not serve.
That is the normal way in, not the exception.

1. **Bring a problem.** Open the [library](https://openquality.us/library), find a measure
   you have implemented, and use the links on it. Question, ambiguity, defect or test case,
   each opens a form with the measure and version already filled in. You do not need to be
   sure you are right. "I could not tell which of two readings was intended" is a complete
   contribution.
2. **Publish a measure package.** See [CONTRIBUTING](CONTRIBUTING.md).
3. **Review** what others have published.

[What the first reviewers found](docs/2026-08-16-what-the-first-reviewers-found.md) records
what four outside readers caught in the first twenty days, what changed because of it, and
what is still open. The open list is the short version of where help is worth most right
now.

The measure and clinical-reasoning community mostly gathers on the FHIR Zulip
([`#cql`](https://chat.fhir.org/#narrow/stream/179220-cql)) and in the HL7 Clinical
Quality Information work group. We show up there too.

Please read the [Code of Conduct](CODE_OF_CONDUCT.md) and the [Governance](GOVERNANCE.md)
model. Governance is worth a look up front: Open Quality is founded and stewarded by
FHIR IQ today, with a written commitment to broaden to community governance as it grows.

## Not a measure steward

Open Quality is not a measure steward and is not affiliated with or endorsed by CMS, NCQA,
or HL7. Seeded content is redistributed from public sources with provenance stated on each
package.

## License

The tooling is MIT. See [LICENSE](LICENSE). Measure content is under the terms
its manifest states.

The 52 imported CMS eCQMs come from an upstream repository offered under CC0-1.0, and each
Measure resource also carries its own copyright and disclaimer text. Some of those notices
limit use to noncommercial purposes. Which governs is unresolved, and Open Quality takes no
position on it. Each package's manifest and README reproduce the text in full; read it before
you reuse a package. See [`corpus-2026-010`](knowledge/corpus/2026-010-seeded-measures-carry-their-own-notices.md).
