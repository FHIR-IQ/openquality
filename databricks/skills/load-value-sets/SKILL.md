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
UMLS_API_KEY=... pnpm oq valuesets measures/cms-fhir-2026 measures/community
```

This fetches every value set those collections need. For one measure, give it that package's folder
instead. It also gets the sets of the shared libraries the measure uses. Read what it prints: it
names each set it could not get. `hospital-at-home-eligibility` in `measures/community` includes a
library it does not list, so a run over that folder says so and exits with an error each time.

The user sets the key. Never ask for it in chat, print it, or write it to a notebook or file.
Files go to `.cache/`, which git ignores.

For development only, `--server https://tx.fhir.org/r4` uses HL7's public test server and needs
no key. Use VSAC for anything reported. Both save to `.cache/valuesets` and whole sets are kept,
so empty that folder before you switch to VSAC.

## Check them

- `oq` refuses a set that falls short of the total the server states. With another engine, make
  that check yourself: a long set comes in pages, and a partial one gives wrong results that
  look right.
- A server may state no total. Then nothing proves the set is whole, so say so beside the result.
- Record the download date, and the `version` and `expansion.timestamp` in each saved file. `oq`
  does not ask for a particular VSAC release, and it does not refresh a set it already has.
- If one your measure needs cannot be fetched, stop. `oq test` names any that are missing. CQL says an engine
  should raise an error for a missing set, but some may read it as "not a member".

## Keep to the terms

- Do not read real patient data into a chat.
- Do not publish or share the codes, commit them, or put them in a table other organizations
  can read. Each code system has its own terms: see `TERMINOLOGY.md` in the repository.
- CPT has extra limits set by the AMA. Do not show its descriptions.
- Questions about what a licence permits go to NLM, the AMA or a lawyer.
