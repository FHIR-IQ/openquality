---
name: load-value-sets
description: Get the value sets a quality measure needs with the user's own VSAC account, and check that they are complete before running it. Use when a measure is blocked for a missing value set, or someone asks for the codes in one.
---

# Load value sets

A measure names its value sets by identifier. Open Quality does not carry the codes. Most come
from the National Library of Medicine's Value Set Authority Center (VSAC), which needs a free
UMLS account: <https://uts.nlm.nih.gov/uts/signup-login>.

## List what is needed

```sql
WITH RECURSIVE needed(id) AS (
  SELECT '<measure id>'
  UNION ALL
  SELECT d.library_id FROM dependencies d JOIN needed n ON d.package_id = n.id
)
SELECT DISTINCT oid, url, value_set_version
FROM value_set_references WHERE package_id IN (SELECT id FROM needed);
```

A measure also needs the value sets of the shared libraries it uses, so follow `dependencies`.

## Get them

In a clone of <https://github.com/FHIR-IQ/openquality>, with the user's own key:

```bash
pnpm install
UMLS_API_KEY=... pnpm oq valuesets <package directory>
```

The user sets the key. Never ask for it in chat, print it, or write it to a notebook or file.
Files go to `.cache/`, which git ignores.

For development only, `--server https://tx.fhir.org/r4` uses HL7's public test server and needs
no key. Use VSAC for anything reported.

## Check them

- A long value set comes in pages. Confirm the number of codes equals the total the server
  states. A partial set gives wrong results that look right.
- Record the date and the VSAC release used beside any result. Value sets change.
- If one cannot be fetched, stop. An engine reads a missing set as "not a member".

## Keep to the terms

- Do not publish or share the codes, commit them, or put them in a table other organizations
  can read. The user's UMLS licence covers their own use.
- CPT has extra limits set by the AMA. Do not show its descriptions.
- Questions about what a licence permits go to NLM, the AMA or a lawyer.
