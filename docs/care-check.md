# The care check service

A private service that reads one synthetic person's record from Medplum, runs three CMS
measures over it, and answers with results. It is a demonstration, and its design is in
[the care gap demo design](superpowers/specs/2026-12-31-care-gap-demo-design.md).

## Limits

- **Synthetic data only.** Do not point it at a real person's record.
- **No clinician has reviewed it.** The sentences it returns are not medical advice.
- **A thin record reads as "did not apply".** These measures count a person only after a visit,
  so a record with no visit gives `not_applicable`. That says nothing about the person's care.
- It trusts that a Medplum project holds one person. It refuses a project with no Patient or with
  more than one. It does not check whom each of the other resources is about.
- The value set release in an answer is the text you set. The service does not check it.

## Run it

It needs the value sets described in [Running measures](running-measures.md), and a Medplum project
for each person with a client that can read it.

```bash
export CHECK_SECRET=...        # 32 characters or more; the caller sends it
export CHECK_PEOPLE=...        # path to the logins, outside this repository
export CHECK_VALUE_SETS=.cache/valuesets
export VALUE_SET_RELEASE='...' # the release you fetched, in your own words
pnpm check-service
```

| Setting | Meaning |
|---|---|
| `CHECK_SECRET` | The shared secret |
| `CHECK_PEOPLE` | A JSON file of person key to login |
| `CHECK_VALUE_SETS` | Directories of value sets, separated by `:` (`;` on Windows). The first with a whole list wins |
| `VALUE_SET_RELEASE` | Copied into every answer |
| `PORT` | Default 8117 |

```json
{ "a-person-key": { "baseUrl": "http://localhost:8103/fhir/R4", "clientId": "...", "clientSecret": "..." } }
```

`baseUrl` must use the same host name as the links Medplum returns. If one says `localhost` and the
other `127.0.0.1`, a record of more than one page is refused. Plain `http` is accepted only for
those two hosts.

The service listens on `127.0.0.1`. It does not start when a setting is missing, when the logins are
inside this repository, or when a measure cannot be run in full. It prints the reason.

## Ask it

```
POST /check
Authorization: Bearer <CHECK_SECRET>

{ "person": "a-person-key", "period": { "start": "2026-01-01", "end": "2026-12-31" }, "measures": ["cms/hiv-screening"] }
```

`measures` is optional. Without it, every measure is checked. No other period is accepted.

The answer is `{ "results": [...] }`, with one result for each rate of each measure:

| Field | Content |
|---|---|
| `measure`, `version`, `title` | The package that was run |
| `group` | 1, or the rate's number when a measure has several |
| `status`, `message` | The result, and its fixed sentence |
| `period`, `valueSetRelease` | What it was run for, and with |
| `recordsLoadedAt`, `sources` | When the newest part of the record was loaded, and from which kinds of source. A source the service does not know is `other` |
| `rights` | The package's rights statement and notices |

| Status | Meaning |
|---|---|
| `worth_checking` | The measure counts this person, and the record does not meet it |
| `met` | The measure counts this person, and the record meets it |
| `not_applicable` | The measure does not count this person, or excludes them, based on the records held |
| `could_not_check` | The check did not run or did not finish |

Anything that goes wrong with the record or the measure is `could_not_check`: a page that fails, a
count that differs from the server's total, more than 30 seconds of reading, a Patient with no full
birth date, or an error in the engine. Other answers are 400 for a bad body, 401 for a bad secret,
and 404 for an unknown person or measure.

## What it keeps

Records are held in memory for the length of a request. The service writes none of a record to disk.
It logs one line per result, with the person key, measure, status, duration and, after a failure, a
fixed code. Text from Medplum or the engine is neither logged nor returned, because it can quote the
record.
