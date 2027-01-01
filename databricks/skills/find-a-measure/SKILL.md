---
name: find-a-measure
description: Find and explain a healthcare quality measure in Open Quality, from its Databricks tables or its MCP server. Use for questions about a CMS eCQM, its CQL logic, value sets, copyright terms, test cases or known problems.
---

# Find a measure

Open Quality publishes quality measures as code, with their terms, origin, synthetic test
cases and known issues. It is not a measure steward. CMS, the stewards and Databricks do not
endorse it.

## Where to look

| You have | Use |
|---|---|
| The Marketplace tables | SQL on the catalog the listing was installed into |
| The MCP server (`https://openquality.us/mcp`, no account needed) | `search_measures`, `get_measure`, `get_artifact`, `get_bundle`, `known_issues` |

| Table | Holds |
|---|---|
| `packages` | One row per measure or shared library |
| `files` | The text of every file except the test cases, such as CQL and the FHIR Measure |
| `test_cases` | Synthetic patients and the counts they should give |
| `value_set_references` | Identifiers of the value sets a package names, never their codes |
| `dependencies` | The shared libraries a package uses directly |
| `known_issues` | What people have learned about a measure |

Run one statement at a time. CMS identifiers in the tables end in `FHIR`, such as `CMS122FHIR`.

```sql
SELECT id, version, title, steward, source_commit, license, rights_statement, notices FROM packages
WHERE kind = 'measure'
  AND (array_contains(identifiers, 'CMS122FHIR') OR lower(title) LIKE '%glycemic%');

-- What the package is for, and its limits.
SELECT text FROM files WHERE package_id = '<id>' AND path = 'README.md';

-- The logic, with every shared library it uses. Exclusions are often defined in a library.
WITH RECURSIVE needed(id) AS (
  SELECT '<id>'
  UNION ALL
  SELECT d.library_id FROM dependencies d JOIN needed n ON d.package_id = n.id
)
SELECT package_id, path, text FROM files
WHERE type IN ('cql', 'sql-on-fhir/ViewDefinition') AND package_id IN (SELECT id FROM needed);

-- Its own issues, those that mention it, and those about CQL or the whole corpus.
SELECT id, measure_id, title, status, summary, text, page FROM known_issues
WHERE measure_id = '<id>' OR measure_id IS NULL OR text LIKE '%<id>%' OR text LIKE '%<CMS number, such as CMS122>%';
```

More than one package can carry the same CMS id, each with its own terms. Name every match, and
say which one the answer is about. The logic can be long, so select `path` first. Recursive
queries need a SQL warehouse, serverless compute or Databricks Runtime 17.0 or later.

With the MCP server:

- `known_issues` with a `measure` leaves out entries that only mention it and those about the whole
  corpus. Call it without `measure` and with `limit` 50, then look for the id and the CMS number.
- It does not serve a package's README. Read that in the GitHub repository, because it states limits.
- Use `get_measure`, then `get_artifact` for each file, and do the same for every library it depends
  on. `get_bundle` returns everything at once, with the CQL in base64.
- Give `served-from` in the result's footer as `source_commit`. `provenance` names the upstream one.

Either way, read an issue's text, not only its summary. It may name a shared library or value set
the measure uses, and not the measure. The FHIR Measure file describes the measure in plain words.

## Every answer must include

1. The package id and version, and `source_commit`.
2. The terms: `license`, `rights_statement` and a pointer to `notices`. `NOASSERTION` means
   Open Quality asserts no license. It does not mean free to use. Some notices limit
   commercial use. Quote the notice and do not interpret it. When a package has no notice but
   another with the same CMS id has one, quote that too.
3. The known issues that affect it, or a statement that you found none.

## Do not

- Say a measure is verified or certified, even when its test cases match. `level` 1 means the package is described, and no
  package can reach level 2 today.
- Give a real performance rate. The tables hold synthetic patients only.
- Give the codes in a value set. Use the `load-value-sets` skill. Codes written in the logic are fine.
- Read real patient data into a chat, or send it to the MCP server.
- Supply HEDIS logic. Open Quality does not carry it.
- Guess. If the tables and tools do not hold the answer, say so. Label what you worked out yourself
  from the code as your reading, not a recorded issue.
