# Databricks tables: implementation plan

Design: `docs/superpowers/specs/2026-12-31-databricks-marketplace-design.md`, stage 1.
This plan covers the first pull request only: building the tables. Publishing, listings and
skills get their own plans.

**Result:** `pnpm databricks-tables` writes six `.jsonl` files and `comments.json` to
`dist/databricks/`. No network, no clock, nothing committed.

| File | Responsibility |
|---|---|
| `databricks/ontology.yaml` | Every concept, table and column, each with a definition |
| `tools/databricks/tables.ts` | `buildTables(root, commit): Promise<Record<TableName, Row[]>>`. No writing |
| `tools/databricks/build-tables.ts` | Command: calls `buildTables`, writes sorted output, prints row counts |
| `tools/test/databricks-tables.test.ts` | The tests below |

Every row ends with `license`, `rights_statement`, `notices` (JSON text) and `source_commit`.

## Task 1: packages, dependencies, value set references

Read `site/index.json` and each `openquality.yaml` through `parseManifest`.
Tests: the packages are those the index lists (71 rows today, compared with the index and not
with the number); their facts and dependencies equal the manifests; no value set row has a code or display column;
`license`, statement and notices equal the manifest's exactly.

## Task 2: files and test cases

Walk package directories with core's file walk. `tests/*.json` go to `test_cases`, all else
to `files` with the text and its SHA-256. Expected counts come from `readCase` in the runner.
Tests: every file on disk appears exactly once across the two tables; text equals the bytes
on disk; core's scanner reports no error on any `text` or `bundle`.

## Task 3: known issues

One row per entry in the index, with rights from the measure it names. Entries about the whole
corpus have empty rights fields.
Tests: ids equal the index; an entry naming a measure carries that measure's notices.

## Task 4: definitions and output

`ontology.yaml` supplies `comments.json`. The Turtle file waits for the skills pull request.
Tests: every column of every table has a definition, and no definition names a missing column;
two builds of the same commit give identical bytes.

## Before the pull request

Typecheck, the full test run, `oq validate-all`, both drift checks, then the council.
