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
| `files` | Every file's text, such as CQL and the FHIR Measure |
| `test_cases` | Synthetic patients and the counts they should give |
| `value_set_references` | Identifiers of the value sets a package names, never their codes |
| `dependencies` | The shared libraries a package uses directly |
| `known_issues` | What people have learned about a measure |

```sql
SELECT id, version, title, steward FROM packages
WHERE kind = 'measure'
  AND (array_contains(identifiers, 'CMS122FHIR') OR lower(title) LIKE '%glycemic%');

-- The logic, with every shared library it uses. Exclusions are often defined in a library.
WITH RECURSIVE needed(id) AS (
  SELECT '<id>'
  UNION ALL
  SELECT d.library_id FROM dependencies d JOIN needed n ON d.package_id = n.id
)
SELECT package_id, path, text FROM files
WHERE type = 'cql' AND package_id IN (SELECT id FROM needed);

SELECT title, type, status, summary, page FROM known_issues WHERE measure_id = '<id>';
```

More than one package can carry the same CMS id, each with its own terms. Show every match and
let the user choose. Recursive queries need a SQL warehouse, serverless compute or Databricks
Runtime 17.0 or later. With the MCP server, `get_bundle` returns a measure with its libraries.

Some known issues have no `measure_id`. They are about CQL or the whole corpus, so check
`scope` too.

## Every answer must include

1. The package id and version, and `source_commit`.
2. The terms: `license`, `rights_statement` and a pointer to `notices`. `NOASSERTION` means
   Open Quality asserts no license. It does not mean free to use. Some notices limit
   commercial use. Quote the notice and do not interpret it.
3. Its known issues, or a statement that none are recorded.

## Do not

- Say a measure is verified or certified. `level` 1 means the package is described, and no
  package can reach level 2 today.
- Give a real performance rate. The tables hold synthetic patients only.
- Give the codes in a value set. Use the `load-value-sets` skill.
- Read real patient data into a chat, or send it to the MCP server.
- Supply HEDIS logic. Open Quality does not carry it.
- Guess. If the tables and tools do not hold the answer, say so.
