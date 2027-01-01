# Open Quality on Databricks: design

Date: 2026-12-31
Status: Approved by the maintainer on 2026-12-31. A throwaway sample engine is on
`spike/databricks-engine`; nothing here is published.

## Intent

Data teams that run on Databricks should be able to find Open Quality's measures in
Databricks Marketplace, read them, ask an agent about them, and later run them on their
own data. The maintainer asked for the measures, the MCP server and agent skills to be
offered there the way AINPI, a sister project, offers provider directory data, followed by
a Genie agent and an ontology for quality measures.

The maintainer chose the order on 2026-12-31: the catalog first, then running measures,
then the full engine.

## Goals

1. **Catalog.** Three free public listings: measure tables, the MCP server, agent skills.
2. **Running measures.** Five measures run on a Databricks SQL warehouse over their
   synthetic patients, with every population count equal to the expected one. A Genie
   agent answers questions about the measures and those results.
3. **Full engine.** A customer maps their own data to the measures. Starts when a real
   customer asks for it.

## Non-goals

- Changing what the corpus holds, or its licence and terminology rules.
- Shipping value set contents. Customers load their own from VSAC.
- Running CQL inside Databricks. The repository's runner already does that elsewhere.
- Paid listings. "Full scope services" is read as paid help on a customer's own data. It
  could be a request-access listing after a first engagement has been delivered.

## Anti-goals: failure even if it works

- A row of measure content that reaches a customer without its rights statement and notice.
- A listing that says something the code does not enforce or nobody has checked.
- Synthetic results that can be mistaken for real performance.
- Wording that suggests CMS, a measure steward or Databricks endorses this.

## What is known

Checked on 2026-12-31 in the FHIR IQ Databricks workspace, in this repository, and in the
Databricks documentation.

| Fact | Consequence |
|---|---|
| FHIR IQ has an approved provider profile and three public AINPI listings. | No new application. |
| `main` has 71 packages: 54 measures and 17 shared libraries. Another 160 are on `site/explorer-and-guides`. | The first load is 71. Later loads follow what merges to `main`. |
| 52 of the 71 have `license: NOASSERTION` and carry notices from the measure's authors. | See "Decisions for the maintainer". |
| `measures/` on `main` is about 41 MB. | Storage and transfer are small. AINPI's move to other storage is not needed. |
| Marketplace lists four sign-in types for an MCP server and no "none". `https://openquality.us/mcp` has no sign-in and returned the same tool list with a made-up bearer token. | List it as bearer token and tell people any text works. Installing it from Marketplace is untested. |
| 59 packages have a SQL version, all on the website branch. Their tests pass in DuckDB and PostgreSQL. They have since run on Databricks: see stage 2. | Stage 2 waits for its five measures to reach `main`. |
| Skill files could not be uploaded to Databricks default storage (AINPI, December 2026). | Use the S3-backed catalog AINPI already has. |
| Sharing a Genie agent is in beta. It is a fixed snapshot and cannot include metric views. | The stage 2 agent uses tables, not metric views. |
| No documented way was found to share an ontology, or for a third party to publish a Genie for Industries engine. | Customers get definitions as table comments and a file. |

## Approaches

| Approach | Trade-off |
|---|---|
| **Catalog, then running, then engine (chosen)** | Something public soon, on features AINPI has already used. At first people can look measures up but not run them. |
| Running measures first | The strongest demo, but nothing is listed until SQL measures merge and pass on Databricks. |
| Everything at once | The largest build, and it depends most on beta features. |

## Stage 1: the catalog

### Tables

`tools/databricks/build-tables.ts` reads the repository and writes one newline-delimited
JSON file per table to an ignored `dist/databricks/`. It uses no network and no clock, so
the same commit always gives the same bytes. Output is not committed.

| Table | One row per | Main columns |
|---|---|---|
| `packages` | package version | id, version, kind, title, steward, identifiers, data model, collection, level, relationship, modifications |
| `files` | file in a package, except test cases | package, path, type, text, SHA-256 |
| `value_set_references` | package and value set | package, OID, canonical URL, version. Never the codes inside |
| `dependencies` | package and library it uses | package, library, version |
| `known_issues` | knowledge entry | id, title, type, status, measure, version, summary, text, page |
| `test_cases` | synthetic patient | package, case, description, FHIR Bundle as text, expected counts |

Every row carries `license`, `rights_statement`, `notices` and `source_commit`, copied from
the manifest without changes. A known issue takes them from the measure it is about. An
entry about the whole corpus has no single package, so those three fields are empty and its
comment says why. Each table and column has a comment.

`site/index.json` decides which packages and known issues are listed. Tests hold each
package's facts and `dependencies` equal to its manifest, its collection, path and level equal
to the index, and `known_issues` equal to the index. The index does not list READMEs or test
cases, so `files` and `test_cases` are held equal to a walk of each listed package. Notices must equal the manifests. A test runs the
repository's own content scanner over the output.

The tables hold one commit: the latest one published. A reload replaces everything, and
`source_commit` says which commit it was. Older versions stay in git. Reloads are done by
hand after a merge that changes `measures/` or `knowledge/`.

### Publishing

`tools/databricks/publish.ts` calls the `databricks` command line tool with the
maintainer's existing sign-in. It builds the tables from the commit that is checked out.

- `--stage` loads them into the private schema `openquality.staging`, from any commit, and
  reads back every row and comment. AINPI found that Databricks can accept a field and
  silently drop it.
- `--publish` accepts only a commit on `main`. It stages, checks, and only then replaces the
  tables in `openquality.measures`, which the share `openquality-measures` holds. It stops if
  the share holds anything else.
- Skills go into their own schema, `openquality.agent_skills`, and their own share,
  `openquality-agent-skills`.
- No secrets in the repository, and nothing runs from CI. Publishing is done by hand.
- A takedown must make the content unreadable, including in older table versions. AINPI
  found that deleted rows stay readable through a share's history until the old files are
  purged. So tables are shared without history. The steps for each shared listing go in
  `docs/databricks-listings.md` and end with reading the share as a recipient. Copies a
  customer already made are outside our reach, and the terms say so.

### Listings

The wording lives in `docs/databricks-listings.md` and is reviewed like code. Each listing
is free, instantly available and by FHIR IQ. AINPI created its MCP and skills listings by
hand in the provider console, because the MCP type is not in the create API, so these are
too. The provider profile describes only directory data today. The maintainer updates it
before the first listing.

1. **Open Quality measures.** The six tables and one notebook: find a measure, read its
   notice, CQL, value set references, known issues and test cases.
2. **Open Quality MCP server.** The five existing tools at `https://openquality.us/mcp`.
3. **Open Quality skills.** See below.

### Skills

Kept in `databricks/skills/`, one folder each. They install in Claude Code from this
repository as well.

| Skill | Teaches an agent to |
|---|---|
| `find-a-measure` | Search the tables or the MCP server, and always give version, notice and known issues |
| `run-a-measure` | Run a package with the repository's runner and read the differences correctly. Needs a local clone and Node, so in stage 1 it works in Claude Code, not inside Databricks. The skill says so |
| `load-value-sets` | Get value sets with the user's own VSAC account, and not redistribute them |

### Ontology, first part

`databricks/ontology.yaml` defines the concepts: measure, library, population, value set
reference, test case, steward, known issue, and how they relate. It generates the table and
column comments and a Turtle file. A test fails if a table column has no definition.

### Done when

Each listing installs in a workspace, the notebook runs top to bottom, the MCP server
answers from inside Databricks, and each skill completes one real question:
`find-a-measure` and `load-value-sets` inside Databricks, `run-a-measure` in Claude Code.

## Stage 2: running measures

Starts when the five packages are on `main`. Proposed set, all written by this project:
`pqi-01-diabetes-short-term-complications`, `follow-up-after-psychiatric-hospitalization`,
`pharmacotherapy-for-opioid-use-disorder`, `contraceptive-care-postpartum`,
`abdomen-ct-contrast`. The first four name their codes directly. The last is the only one of
the 59 SQL packages that uses value sets, so it proves that step.

1. **Same query, new engine.** The repository's view evaluator makes the input tables from
   the synthetic patients, and they are loaded into a private schema. The value set tables
   hold only codes the synthetic patients already carry, worked out on the laptop, so no
   VSAC expansion is uploaded. Each query runs on the warehouse and every count must equal
   the expected one. An edited query must still pass in DuckDB and PostgreSQL.
2. **Results.** Two tables join the share: `synthetic_results` (case, population, expected,
   actual) and `engine_runs` (package, commit, engine, date, matched, compared). The value
   set tables are never shared.
3. **Customer data.** A notebook uses Pathling, an open-source Spark library, to turn a
   customer's FHIR files into the same input tables. It is accepted when it reproduces
   step 1. Pathling's documentation names Databricks Runtime 17.3 LTS and a cluster; it does
   not say whether serverless works.
4. **Genie agent.** Built over the shared tables with written instructions and example SQL.
   At least 30 benchmark questions have answers taken from the repository, and at least 8
   must be refused, such as HEDIS logic, real performance rates, or a value set's codes.
   Sharing it with customers waits until the beta is tested.
5. **Ontology in the workspace.** A "Quality Measures" domain with pages generated from
   `ontology.yaml`, created as drafts for the maintainer to publish.

### Two ways to run a measure (added 2026-12-31)

| | Published SQL, translated | CQL, compiled by `cql-on-databricks` |
|---|---|---|
| Source | This project | [databricks-industry-solutions/cql-on-databricks](https://github.com/databricks-industry-solutions/cql-on-databricks), first commit October 2026 |
| Covers | The 59 packages with SQL | In principle every package with CQL. Its README reports 68 of the 71 draft 2026 CMS measures running in full and agreeing with the CQF reference engine. We have not checked that |
| Licence | CC0-1.0, as each package's manifest declares | The Databricks licence: use only with Databricks services. It is never copied into this repository |
| Evidence so far | On a Databricks SQL warehouse, 59 of 59 packages match in every case (4,060 of 4,060) on 2026-12-31, after one step in five dialysis queries was rewritten. On local Apache Spark 4.3.0, 56 match and three stop on an internal Spark error | None of ours yet |

The warehouse run did not follow the value set rule in stage 2. For `abdomen-ct-contrast` it
sent the whole value set files, with code descriptions, including those of six CPT codes, inside
the query text to the maintainer's private workspace. It created no table and shared nothing.
Before stage 2 runs again, the loader must send only codes the patients carry, and no
descriptions.

Stage 2 tries both on the same test patients. The CQL route is preferred if it reproduces our
expected counts, because it runs the published logic itself. The SQL route stays as the open
alternative and as an independent check.

A FHIR server is not needed: both routes read FHIR files loaded into tables. A customer who
wants a live FHIR API on Databricks can look at Aidbox on Lakebase (commercial, free for
development) or dbxplum, a small community deployment of Medplum. The maintainer knows both
teams and is open to using their servers in development.

## Stage 3: the full engine

Not designed in detail. It adds a skill that maps a customer's tables to the measure
inputs, metric views for rates, and an approval step by a clinician or quality lead. It
starts with a named customer and gets its own design.

## Cost

Loading and testing use the existing small warehouse, which stops itself when idle. A full
copy of the stage 1 tables is about 56 MB as uncompressed JSON, so AINPI's transfer bill ($29.91 in 30 days, for a
much larger archive) is an upper guide, not an estimate. The publish check prints the
warehouse time used.

## How the work is split

One pull request at a time, each passing the council: (1) table builder and ontology file,
(2) publisher and listing wording, (3) skills. Then stage 2: (4) running on Databricks,
(5) the customer notebook, (6) the Genie agent and workspace ontology. Each needs an issue
the maintainer labels `ready`.

## Decisions for the maintainer

1. **Measures with unresolved rights.** Decided 2026-12-31: list all 54 measures, with
   notices on every row, and say at the top of the listing that the governing terms of 52
   of them are unresolved.
2. **Terms and privacy pages.** Listings take public links to both, and openquality.us has
   neither. The loop can draft them; the maintainer approves them.
3. **Each public listing** is created only after the maintainer approves that listing.

## Left to the builder

File names inside `tools/databricks/`, exact column types, how the notebook is exported,
and the wording of comments.
