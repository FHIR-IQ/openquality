# Care gap demo: design

Date: 2026-12-31
Status: Approved by the maintainer on 2026-12-31. Nothing here is built. The maintainer
accepted the changed measure list the same day, with the plan that is built on it.

## Intent

Show one quality measure doing two jobs. For one person, it finds care that may be missing
from their record and tells them through their CareAgents assistant. For a population, the
same measure runs on Databricks and gives a rate. The maintainer wants this as a
demonstration of CareAgents connected to health records through Fasten, with HealthClaw's
guardrails between the assistant and the record.

The maintainer chose on 2026-12-31: one person inside HealthClaw and a population on
Databricks, synthetic patients first, Medplum as the FHIR server.

## Goals

1. A synthetic person asks their assistant what care might be due. The answer comes from a
   published CMS measure run over their whole record.
2. The assistant never receives the record the measure read. It receives the result.
3. The same measures over the same synthetic people give the same answers on Databricks.
4. Records also arrive from the EHR and claims sandboxes the maintainer already uses in
   RX Genie, FHIR IQ's pharmacy connector.

## Non-goals

- Real health records. That is stage 4 and needs its own approval.
- Replacing HealthClaw's own preventive care rules. They stay, and are labelled as different.
- Booking, ordering, messaging a clinician, or writing to the record.
- A score for a clinician or health plan, or anything reported to CMS.

## Anti-goals: failure even if it works

- "Nothing is due", ever. The demo reports what each check found, and says when one did not apply or could not run.
- A gap worded as a medical finding or advice.
- A name, birth date, address or identifier from the record in what the assistant receives.
- Records from two different sandbox people combined into one.
- A real record on Databricks, in this repository, in a log, or in a recording.

## What is known

Checked on 2026-12-31 by reading the code of HealthClaw and RX Genie and running this
repository's scorer.

| Fact | Consequence |
|---|---|
| `oq score` ran five CMS measures over 121 Synthea patients, period 2025. Colorectal screening: 21 eligible, 7 gaps. Blood pressure: 12 eligible, 1 excluded, 2 gaps. Diabetes: 1 eligible, no gap. Antidepressant medication: nobody eligible. | The measures already run on records that are not test cases. |
| Breast cancer screening: 12 eligible and all 12 are gaps. None of the 121 records has a mammogram dated in the measure's window. Synthea also records a mammogram as a SNOMED CT `Procedure`, and the measure counts only an `Observation` from the mammography value set, so a recent one would be missed too. | A gap can mean the care was recorded in another form. The wording and the tests must cover that. |
| HealthClaw reduces a birth date to the year and a name to initials, and removes identifiers and free text, before an agent reads a record. | A measure cannot run on what the agent sees. It runs behind the guardrails. |
| HealthClaw's `$care-gaps` and `$evaluate-measure` read HealthClaw's own database. Its Medplum connection serves ordinary reads and writes. | Putting Medplum behind HealthClaw does not make care gaps use it. That link has to be built. |
| HealthClaw says its blood pressure measure is not the complete CMS measure, and its preventive rules are not a certified measure. | The demo must not present them as CMS measures. |
| HealthClaw's Fasten import keeps clinical records and skips claims. | Claims measures cannot run on those records. |
| HealthClaw has a tested procedure for running Medplum on our own machine, with no Medplum account. Medplum is Apache-2.0. | No signup and no hosting bill for stages 1 to 3. |
| RX Genie has code for Epic, Oracle Health, athenahealth, CMS Blue Button, CMS BCDA and Fasten test mode. | Reuse the registrations. Each needs its own live check in stage 2. |
| The CMS measures chosen here have no SQL version. | On Databricks they need the CQL route, which we have not yet proven. |
| Of the 52 CMS measures on `main`, only antidepressant medication management reads pharmacy fills. | The pharmacy part needs one prepared synthetic person who has fills. |

## Approaches

| | How it works | Trade-off |
|---|---|---|
| A. Inside HealthClaw | Records, measures and results stay behind the guardrails | Does not show Databricks |
| B. All on Databricks | Every record goes to Databricks tables | Real records there need a business associate agreement and security setup first |
| **C. Both, same measures (chosen)** | One person in HealthClaw, a synthetic population on Databricks | Two routes to keep in agreement, which goal 3 tests |

## How it fits together

```text
 Synthetic people, Fasten test mode, EHR and claims sandboxes
                     |
                     v
  +---------------- private network ------------------+
  |  Medplum  ---- full record ---->  Measure service |
  |  (records)                        (Open Quality)  |
  |                                        |          |
  |                                     results       |
  |                                        v          |
  |                         HealthClaw guardrails     |
  |                  consent, audit, one tenant each  |
  +----------------------------|----------------------+
                               v  results only
                      CareAgents assistant --> person

 Synthetic people only --> Databricks tables --> same measures --> rates
```

### Measure service (this repository)

A small HTTP service around the runner that `oq score` uses. The runner reads patients from a
folder today, so it first gains a way to score a record held in memory.

- **Input:** an opaque person key, a measurement period, and a list of measures. HealthClaw is
  its only caller, and proves it with a shared secret.
- **Person to record:** each synthetic person has their own Medplum project. The service's
  settings map a person key to that project's read-only login. HealthClaw's Medplum
  connection has one login for the whole server, and whether it keeps two people apart has
  not been checked, so it is not used here.
- **Reading:** it follows every page. If a page or a resource type fails, the answer is
  `could_not_check`.
- **Memory only:** it writes no patient data to disk or to logs.
- **Startup:** it refuses a measure whose CQL does not translate, whose value sets are not
  whole, or whose populations name a definition the CQL lacks. The runner only records that
  last case today; the service blocks it.

It returns one result per measure, or one per rate when a measure has several. Antidepressant
medication management has two: 84 days and 180 days.

| Result | Meaning |
|---|---|
| `worth_checking` | Eligible, and the record does not meet the measure |
| `met` | Eligible, and the record meets it |
| `not_applicable` | Not in the measure's population, or excluded, based on the records held |
| `could_not_check` | The check did not run or did not finish |

`worth_checking` and `met` follow the direction the runner already works out for each measure.
Each result also carries its wording, the package id and version, the period, the value set
release, when the records were last loaded and from which sources, and the measure's rights
statement and notices. It carries no dates, values or ids from the record.

**Wording** is written per measure and result, in one file in this repository, because "does
not meet the measure" means different things:

| Measure | `worth_checking` |
|---|---|
| Colorectal screening | "We did not find a recent colorectal screening in your records. It may be recorded somewhere else. Worth asking your clinician." |
| Blood pressure | "Your records do not show a latest blood pressure within the range this measure looks for. It may be higher, or there may be no reading on file. Worth asking your clinician." |
| Diabetes | "Your records show either no recent blood sugar test or a result above the level this measure looks for. Worth asking your clinician." |

A thin record usually gives `not_applicable`, because these measures need a visit or a fill
before anyone counts. So it always reads "This check did not apply, based on the records we
have", and the assistant says how many checks did not apply. It is never reported as good news.

**Period:** calendar year 2026 throughout, set by HealthClaw and stated in every answer. The
year has ended, so nobody shows a gap only because the year has just begun.

### Changes in HealthClaw

Made in the HealthClaw repository under its own rules and review.

1. A new operation that calls the measure service for the signed-in person. It uses the same
   tenant check, consent check and audit event as its other reads. `$care-gaps` is unchanged.
2. The person key comes from the signed-in tenant, never from the assistant.
3. A test that the response has only the fields listed above, so a new field cannot pass
   through unnoticed.
4. For stage 2, a step that copies a person's Fasten import into their Medplum project.
   HealthClaw's import writes to its own database today.

### Changes in CareAgents

One tool, "check my care measures", which shows the wording it is given. The demo assistant has
no other tool that reads records, so the results-only claim can be tested. The assistant may
explain a result in plain language. It may not turn `could_not_check` or `not_applicable` into
reassurance.

### Population on Databricks

The CQL is compiled by `cql-on-databricks`, described in the
[marketplace design](2026-12-31-databricks-marketplace-design.md). It must first reproduce this
repository's expected counts for each measure shown. A measure that does not is left out of the
Databricks part, and the demo says so.
The loader accepts only folders on a fixed list of synthetic sources and refuses anything
else. It has no connection to Medplum or HealthClaw.

## Measures

| Measure | Why | Condition |
|---|---|---|
| Colorectal cancer screening | 21 eligible people and both outcomes in the trial run | None |
| Controlling high blood pressure | Both outcomes, and a comparison with HealthClaw's simpler version | None |
| Diabetes: glycemic status above 9% | Familiar, and tests the "lower is better" direction | Prepared people, as the trial had one |
| Breast cancer screening | Shows why a gap is a question and not a finding | Prepared people: one with the result the measure counts, one with the mammogram recorded only as a procedure |
| Antidepressant medication management | The pharmacy story, through fills | A prepared person with fills |

### Changed measure list (2026-12-31, accepted with the plan)

All five measures in the first list, above, are owned by NCQA. Four of the notices allow
"internal, noncommercial purposes" without approval, and name vendors that embed the measures
in a product or service as a use NCQA must approve. The notice for antidepressant medication
management is different. It allows use "without modification, for noncommercial purposes", and
counts putting the measure into a product that is sold, licensed or distributed for commercial
gain as commercial use. CareAgents is a product, so showing any of the five in it needs that
question answered first.

Stage 1 uses these instead, from the same CMS release:

| Measure | Owner named in the notice |
|---|---|
| HIV screening | None named. The steward is CDC |
| Screening for high blood pressure and follow-up | CMS |
| Screening for depression and follow-up plan | CMS |

Their notices contain no noncommercial limit that we found. They still carry third-party code
set terms, including CPT. This is a reading of the notices, not legal advice. Both sets were run
over ten prepared people on 2026-12-31, and every answer was the intended one. HIV and
depression are sensitive topics, so their wording needs the clinician's review most.

### What ran on Databricks (2026-12-31)

Our packages were run through `cql-on-databricks` v0.4.3 in the sandbox, and each test case was
compared with its expected counts.

| Measure | Result |
|---|---|
| HIV screening | 36 of 36 cases match |
| Screening for depression and follow-up plan | Refused by the compiler: a list it does not plan yet, in `Most Recent Adolescent Depression Screening Positive and Follow Up Provided` |
| Screening for high blood pressure and follow-up | Refused by the compiler: a property of a value of type Any, in `Laboratory Test or ECG for Hypertension Not Ordered` |
| Five community measures over claims | Refused by the compiler: it does not model `ExplanationOfBenefit` |

So the Databricks part of the demo can show HIV screening through CQL today. By the rule above,
the other two are left out of it until they run there. The claims measures have SQL, which
matched every expected count on a Databricks warehouse. The compiler stopped with an error each
time and returned no wrong count.

## Stages

### Stage 1: one synthetic person, end to end

Ten prepared synthetic people with known answers, covering the first three results, a high blood
pressure reading, and a person with no reading. `could_not_check` is tested by making a page of
the record fail.

Done when:

- Every result equals the expected one, and the population counts behind it equal `oq score` on
  the same record.
- A search of everything the assistant received finds no name, birth date, address,
  identifier or record id from any of the ten people.
- One person's login cannot get another's result.
- With Medplum stopped, and with the measure service stopped, the answer is
  `could_not_check`.
- After consent is withdrawn, the operation is refused.

### Stage 2: sandbox records

Each sandbox person is a different made-up person. They are loaded separately and never
combined.

| Source | Gives | Used for |
|---|---|---|
| Fasten test mode | Clinical record, by the route a real person would use | The main demo |
| Epic, Oracle Health, athenahealth sandboxes | Clinical records | Seeing how each vendor's data meets the measures |
| CMS Blue Button sandbox | One person's Medicare claims | One person's claims measures |
| CMS BCDA sandbox | Claims for many made-up people | Claims measures, run locally here and on Databricks in stage 3 |

The claims measures are ones this project wrote. They are on the website branch, so the claims
rows wait until those packages are on `main`.

Sandbox records are often thin. This stage produces a table of which measures each source
can support and what is missing. A source with too little data is reported that way, and
nobody adds data to make it look better.

Credentials stay in each service's own settings, entered by the maintainer. None goes in a
repository. Each sandbox's terms are read before its records are loaded to Databricks.

### Stage 3: population on Databricks

The same synthetic people from stage 1, plus a larger synthetic set. Done when each person's
populations on Databricks equal the measure service's, for every measure shown. Any
difference is explained in writing before the demo.

### Stage 4: one real record (not approved here)

The first would be the maintainer's own. Before asking for approval, these need answers:

- Where the record sits, who can reach it, and how it is encrypted and deleted.
- Which companies would handle it, including the AI model's provider, and whether each has
  the right agreement. This may need a lawyer.
- Whether the consent screen names measure checks as a use.
- A review of the wording by a clinician. No clinician has reviewed it.
- A recording plan that shows synthetic people only.

## Where it runs

Medplum, the measure service, HealthClaw and CareAgents run on the maintainer's own machines,
with Medplum in Docker. Stage 3 also uses the maintainer's Databricks workspace. Nothing is public.
A public demo is a separate decision.

## How the work is split

Each item is one pull request, in order. Items in this repository follow the operating model:
a `ready` label, the council, and local checks.

1. This repository: scoring a record in memory, the measure service, the wording file, and the ten
   prepared people with a loader for Medplum. Two pull requests if it passes 400 lines.
2. HealthClaw: the new operation, then the copy from Fasten imports to Medplum.
3. CareAgents: the tool.
4. This repository: sandbox loaders and the support table.
5. This repository: the Databricks comparison.

## Decisions for the maintainer

1. Approve this design. Done on 2026-12-31.
2. Choose the measures. Done on 2026-12-31: see "Changed measure list" under Measures.

Calls made by the author, open to correction:

- Four result states, and a new operation beside `$care-gaps`.
- No dates or values in a result. Answers are less specific, and the record stays out of the
  conversation.
- One Medplum project per person.
- The demo assistant has no other record-reading tool.
- A thin record reads as "did not apply, based on the records we have". A rule that judges
  whether a record is complete enough would be new clinical logic, so there is none.

## Left to the builder

The service's language and framework, route names, ports, how the prepared people are written,
and how Medplum is reset between runs.
