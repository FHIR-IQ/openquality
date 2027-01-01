# Care Check Service Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** A private service that reads one synthetic person's record from Medplum, runs CMS measures over it, and returns results that contain nothing from the record.

**Architecture:** The runner gains a way to score records held in memory. A new private package, `packages/check`, reads a record from Medplum, calls the runner, and turns counts into four results with fixed wording. Tools build ten synthetic people, load them into a local Medplum, and compare every answer with the expected one.

**Tech Stack:** TypeScript on Node 22, `node:http` and `fetch`, Zod, Vitest, Medplum in Docker. No new dependency.

**Spec:** `docs/superpowers/specs/2026-12-31-care-gap-demo-design.md`

**Scope:** The part of stage 1 that lives in this repository. HealthClaw's operation and the CareAgents tool are in the HealthClaw repository and get their own plan there, written against "The contract" below.

## Global Constraints

- Synthetic people only. The loader refuses any Medplum that is not on `localhost` or `127.0.0.1`.
- Patient data is never written to disk or to a log by the service. Log only: person key, measure id, status, duration, and a fixed error code.
- A result carries no date, value or id from the record, other than when the record was loaded.
- Anything that goes wrong is `could_not_check`. Never `met` or `not_applicable`.
- Measurement period: 2026-01-01 to 2026-12-31.
- Secrets come from the environment or a file outside the repository.
- `packages/check` is `"private": true`. Dependency direction: `check` → `runner`, `core`.
- Generated packages are not edited.

## The contract

`POST /check`, `Authorization: Bearer <CHECK_SECRET>`, body
`{ "person": string, "period": { "start": "2026-01-01", "end": "2026-12-31" }, "measures"?: string[] }`.

```ts
type Status = 'worth_checking' | 'met' | 'not_applicable' | 'could_not_check'
interface CheckResult {
  measure: string; version: string; title: string
  group: number                // 1, or the rate's number when a measure has several
  status: Status; message: string
  period: { start: string; end: string }
  valueSetRelease: string      // as stated by whoever runs the service
  recordsLoadedAt: string | null
  sources: string[]
  rights: { statement?: string; notices: { path: string; field: string; text: string }[] }
}
// 200: { results: CheckResult[] }   400 bad body   401 bad secret   404 unknown person or measure
```

## Review Focus

1. A Medplum project holding two Patients: `could_not_check` for every measure. Task 3.
2. A `next` link to another host: stop, and never send the token there. Task 3.
3. A Patient with no `birthDate`, or no stated sex when the measure reads it: `could_not_check`, because the engine would answer "not in the population". Task 2.
4. Two people checked at the same moment: each gets their own answer. Task 4.
5. An engine error whose text quotes the record: the text reaches neither the response nor the log. Task 4.

## Files

| File | Responsibility |
|---|---|
| `packages/runner/src/population.ts` | Split into prepare, score in memory, and the existing folder command |
| `packages/check/src/result.ts` | Counts to status; builds a `CheckResult` |
| `packages/check/src/wording.ts` | Fixed sentences per measure |
| `packages/check/src/record.ts` | Reads one person's record from Medplum |
| `packages/check/src/server.ts`, `main.ts` | HTTP; settings and startup |
| `tools/check/people.ts` | The ten people and their expected answers |
| `tools/check/load-people.ts`, `verify.ts` | Load Medplum; compare all answers |
| `docs/care-check.md` | How to run it, and its limits |

---

## Pull request 1

### Task 1: Score records held in memory

**Files:** Modify `packages/runner/src/population.ts`. Test `packages/runner/test/population.test.ts`.

**Interfaces — Produces:**

```ts
interface Scorer {
  id: string; version: string; title: string
  direction?: Direction; directionCorrected: boolean
  groups: { codes: string[]; notCalculated?: string }[]
  types: ReadonlySet<string>; readsSex: boolean
  state: Preparation; engine?: EngineBundle      // absent when state.blocked
}
prepareScorer(dir: string, corpus: Map<string, CorpusPackage>, models: Map<string, string>, valueSetDirs: string[]): Promise<Scorer>
scorePatients(scorer: Scorer, period: [string, string], patients: { patient: string; bundle: TestBundle }[]):
  Promise<{ scores: Map<string, Record<string, number>[]>; failed: Map<string, string> }>   // one counts record per group
```

- [ ] **Step 1:** Write failing tests using the file's existing fixtures: `scores a patient without a directory` (counts equal those `scorePopulation` gives for the same bundle) and `a blocked measure has no engine`.
- [ ] **Step 2:** Run `pnpm vitest run packages/runner/test/population.test.ts`. Expected: the two fail, the rest pass.
- [ ] **Step 3:** Implement both functions by moving code out of `scorePopulation`, which then calls them. Its output and batching stay the same.
- [ ] **Step 4:** Run the same command and `pnpm typecheck`. Expected: all pass, with no existing test edited.
- [ ] **Step 5:** Run `oq score` on two measures over one folder of Synthea patients before and after, with `--json`, and `diff` the files. Expected: no difference.
- [ ] **Step 6:** Commit.

---

## Pull request 2

### Task 2: Results and wording

**Files:** Create `packages/check/{package.json,src/result.ts,src/wording.ts,src/index.ts}`. Test `packages/check/test/result.test.ts`. Modify the architecture section of `CLAUDE.md` for the sixth package.

**Interfaces — Consumes:** `Scorer`, `scorePatients`. **Produces:**

```ts
statusOf(counts: Record<string, number>, direction: Direction): Exclude<Status, 'could_not_check'>
unusable(scorer: Scorer): string | undefined            // why a measure may not be offered
messageFor(measure: string, status: Status): string     // throws when a measure has no wording
checkRecord(scorer: Scorer, rights: CheckResult['rights'], record: PersonRecord, period, valueSetRelease: string): Promise<CheckResult[]>
interface PersonRecord { patient: Json; resources: Json[]; loadedAt: string | null; sources: string[] }
```

Wording, exact:

| Measure | `worth_checking` | `met` |
|---|---|---|
| `cms/hiv-screening` | We did not find an HIV test result in your records. It may be recorded somewhere else. Worth asking your clinician. | Your records show an HIV test result. |
| `cms/preventive-care-and-screening-screening-for-high-blood-pressure-and-follow-up-documented` | For at least one visit, your records do not show a normal blood pressure, or a high one with a follow-up plan. It may be recorded somewhere else. Worth asking your clinician. | Your records show a blood pressure check at the visits this measure looks at, with follow-up where the measure asks for it. |
| `cms/preventive-care-and-screening-screening-for-depression-and-follow-up-plan` | Your records do not show a negative depression screening, or a positive one with a follow-up plan. It may be recorded somewhere else. Worth asking your clinician. | Your records show a depression screening, with follow-up if the measure asks for it. |

For every measure, `not_applicable`: "This check did not apply, based on the records we have."
and `could_not_check`: "We could not check this."

- [ ] **Step 1:** Write failing tests:

```ts
const c = (d: number, x: number, e: number, n: number) => ({ denominator: d, 'denominator-exclusion': x, 'denominator-exception': e, numerator: n })
expect(statusOf(c(1, 0, 0, 1), 'increase')).toBe('met')
expect(statusOf(c(1, 0, 0, 0), 'increase')).toBe('worth_checking')
expect(statusOf(c(2, 0, 0, 1), 'increase')).toBe('worth_checking')   // one of two visits
expect(statusOf(c(1, 0, 0, 1), 'decrease')).toBe('worth_checking')
expect(statusOf(c(1, 0, 0, 0), 'decrease')).toBe('met')
expect(statusOf(c(1, 1, 0, 0), 'increase')).toBe('not_applicable')
expect(statusOf(c(1, 0, 1, 0), 'increase')).toBe('not_applicable')
expect(statusOf(c(0, 0, 0, 0), 'increase')).toBe('not_applicable')
```

  Also: `unusable` gives a reason when `state.blocked` is set, when `unresolvedCriteria` is not empty, when a group has `notCalculated`, and when there is no direction; `checkRecord` gives `could_not_check` for a Patient with no `birthDate`, for one with no stated sex when `readsSex`, and when the engine fails; the keys of a result equal exactly those of `CheckResult`; a two-group measure gives groups 1 and 2; a source outside `synthetic`, `fasten`, `epic`, `oracle`, `athena`, `bluebutton`, `bcda` is reported as `other`.
- [ ] **Step 2:** Run `pnpm vitest run packages/check`. Expected: FAIL, module not found.
- [ ] **Step 3:** Implement. `statusOf` uses the runner's `scoreGroup` for the gap, so the two cannot disagree. Records pass through `readPatient`.
- [ ] **Step 4:** Run again with `pnpm typecheck`. Expected: PASS.
- [ ] **Step 5:** Commit.

### Task 3: Read one person's record

**Files:** Create `packages/check/src/record.ts`. Test `packages/check/test/record.test.ts`, against a small `node:http` server started by the test.

**Interfaces — Produces:**

```ts
interface Login { baseUrl: string; clientId: string; clientSecret: string }   // baseUrl ends in /fhir/R4
readRecord(login: Login, types: ReadonlySet<string>, signal: AbortSignal): Promise<PersonRecord>
class RecordError extends Error { code: 'login' | 'http' | 'patients' | 'incomplete' | 'link' | 'timeout' }   // message is the code only
```

One token by client credentials from `<origin>/oauth2/token`. Then for each type,
`GET <baseUrl>/<Type>?_count=100&_total=accurate`, following `next`. The project holds one person,
so every resource in it is theirs. `loadedAt` is the newest `meta.lastUpdated`; `sources` come
from `meta.tag` with system `https://openquality.us/record-source`.

- [ ] **Step 1:** Write failing tests: three pages are read in full; unique ids fewer than `total` gives `incomplete`; no Patient, or two, gives `patients`; a `next` link on another origin gives `link`, and that server receives no request; a redirect gives `http`; a 500 on page two gives `http`; an aborted signal gives `timeout`; plain `http` is refused unless the host is `localhost` or `127.0.0.1`.
- [ ] **Step 2:** Run `pnpm vitest run packages/check/test/record.test.ts`. Expected: FAIL.
- [ ] **Step 3:** Implement with `fetch` and `redirect: 'error'`.
- [ ] **Step 4:** Run again. Expected: PASS.
- [ ] **Step 5:** Commit.

### Task 4: The service

**Files:** Create `packages/check/src/{server.ts,main.ts}`, `docs/care-check.md`. Test `packages/check/test/server.test.ts`. Modify root `package.json`: `"check-service": "node --import tsx packages/check/src/main.ts"`.

**Interfaces — Produces:**

```ts
createCheckServer(options: {
  secret: string; people: Map<string, Login>; valueSetRelease: string
  measures: Map<string, { scorer: Scorer; rights: CheckResult['rights'] }>
  read?: typeof readRecord; log?: (line: string) => void
}): http.Server
```

Settings: `CHECK_SECRET` (32 characters or more), `CHECK_PEOPLE` (path to a JSON file of person
key to `Login`), `CHECK_VALUE_SETS` (directories), `VALUE_SET_RELEASE`, `PORT` (default 8117).
It listens on `127.0.0.1`. `main.ts` exits with the reason when a setting is missing, when
`CHECK_PEOPLE` is inside the repository, or when `unusable` names a problem with any measure.

- [ ] **Step 1:** Write failing tests with an injected `read`: no secret or a wrong one gives 401 before the body is read; a body over 16 KB or of the wrong shape gives 400; an unknown person or measure gives 404; a `RecordError` gives 200 with `could_not_check` for every measure; two requests at once for two people give each their own answer; when the record holds the name `Zebulon` and the engine or reader throws an error containing it, neither the response nor any log line contains `Zebulon`; reading stops after 30 seconds (use fake timers).
- [ ] **Step 2:** Run `pnpm vitest run packages/check/test/server.test.ts`. Expected: FAIL.
- [ ] **Step 3:** Implement with `node:http`. Compare secrets with `timingSafeEqual` over SHA-256 digests. Run one engine call at a time through a promise queue. Discard anything the engine writes to `console` during a call.
- [ ] **Step 4:** Write `docs/care-check.md`: settings, the contract, the four results, and these limits: synthetic data only, not reviewed by a clinician, and a thin record reads as "did not apply".
- [ ] **Step 5:** Run `pnpm vitest run packages/check` and `pnpm typecheck`. Expected: PASS. Commit.

---

## Pull request 3

### Task 5: Ten people

**Files:** Create `tools/check/people.ts`. Test `tools/test/check-people.test.ts`.

**Interfaces — Produces:** `people(): { key: string; bundle: Json; expected: Record<string, Status> }[]`

Everyone is born 1984-03-10 and named Testperson. Unless the row says otherwise, each has:

| Resource | Content |
|---|---|
| Encounter | SNOMED CT 185463005, finished, 2026-06-15 09:00 to 09:30 UTC, class AMB |
| Observation, laboratory | LOINC 75622-1, value SNOMED CT 260385009 |
| Observation, vital signs | LOINC 85354-9, 112 over 72, 2026-06-15 09:10 UTC |
| Observation, survey | LOINC 73832-8, value SNOMED CT 428171000124102 |

| Key | Change | HIV | Blood pressure | Depression |
|---|---|---|---|---|
| `all-met` | none | met | met | met |
| `no-hiv-test` | no laboratory result | worth_checking | met | met |
| `known-hiv` | problem 111880001 from 2015-01-10 in place of the laboratory result | not_applicable | met | met |
| `high-reading-no-follow-up` | 150 over 95 | met | worth_checking | met |
| `no-reading` | no blood pressure | met | worth_checking | met |
| `known-hypertension` | problem 1201005 from 2020-01-10; 128 over 78 | met | not_applicable | met |
| `positive-screen-no-follow-up` | value 428181000124104 | met | met | worth_checking |
| `no-depression-screen` | no survey | met | met | worth_checking |
| `known-bipolar` | problem 10875004 from 2015-01-10 added | met | met | not_applicable |
| `no-visit` | no Encounter | not_applicable | not_applicable | not_applicable |

These answers were confirmed with `oq score` on 2026-12-31 using a trial copy of the same people.

- [ ] **Step 1:** Write failing tests: ten distinct keys; each has one Patient; no `display` or `text` anywhere; every Patient has a name, an identifier and an address, so the leak check has something to find.
- [ ] **Step 2:** Run `pnpm vitest run tools/test/check-people.test.ts`. Expected: FAIL.
- [ ] **Step 3:** Implement.
- [ ] **Step 4:** Run again. Expected: PASS.
- [ ] **Step 5:** Write the bundles to a temporary folder and run `oq score` on the three measures for 2026. Expected: gaps are `no-hiv-test`; `high-reading-no-follow-up` and `no-reading`; `positive-screen-no-follow-up` and `no-depression-screen`. Commit.

### Task 6: End to end on Medplum

**Files:** Create `tools/check/{load-people.ts,verify.ts}`. Modify root `package.json` (`check-load`, `check-verify`) and `docs/care-check.md`.

**Interfaces — Consumes:** `people()`, the contract. **Produces:** `check-load --medplum <url> --out <file outside the repository>`, which writes `CHECK_PEOPLE` with mode 600; and `check-verify --service <url>`.

Medplum is started by following HealthClaw's `docs/runbooks/medplum-self-host-qa.md`. Each person
gets a new project holding only their record, loaded as one transaction with `urn:uuid:`
references and the tag `synthetic`, and a client limited to reading. Check the calls for a
read-only client against Medplum's documentation first; they have not been tried.

- [ ] **Step 1:** Write the loader. It refuses any host except `localhost` and `127.0.0.1`.
- [ ] **Step 2:** Run it. Expected: ten projects, and a write with each written client is refused.
- [ ] **Step 3:** Write `verify.ts`. It asks for all 30 answers and prints any that differ. It then searches every response for each person's name, identifier, address, full birth date, and every id Medplum assigned. Expected: 30 of 30, and nothing found.
- [ ] **Step 4:** Plant a fault: change one expected answer, run, see it fail, and change it back.
- [ ] **Step 5:** Stop Medplum and run one check. Expected: `could_not_check` three times.
- [ ] **Step 6:** Record the results, commit and machine in the pull request. Commit.

## Before each pull request

Typecheck, the full test run, `oq validate-all`, and both drift checks, on the final commit. Then
the council. Tasks 5 and 6 need value set files and Docker, so continuous integration does not
run them, and the pull request says so.

## Not in this plan

HealthClaw's operation with its tenant, consent and audit checks; the CareAgents tool; the test
that one login cannot get another's result; and refusal after consent is withdrawn. These are
stage 1 requirements, and stage 1 is not done until they pass.
