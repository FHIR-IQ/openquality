---
title: Testing measures with synthetic patients
summary: What synthetic data can and cannot prove, how to write boundary cases, and four tests that find different errors, with commands we ran and what they missed.
section: Data
order: 30
checked: "2026-12-31"
---

Synthetic patients let you test a measure without anyone's health record. They can show that logic does what its author meant. They cannot show that the author meant the right thing, or that your real data has the shape the logic expects.

There are two main kinds, and they do different jobs.

| | Generated populations | Hand-made cases |
|---|---|---|
| Example | Synthea | The `tests/` folder of a package here |
| Made by | Rules and probabilities | Someone who read the specification |
| Expected answer known | No | Yes, written before the run |
| Good for | Loading, speed, dashboards, finding crashes | Proving a boundary, an exclusion or a status rule |
| Weak at | Rare cases, messy data, true rates | Volume, surprise |

## What Synthea gives you

[Synthea](https://github.com/synthetichealth/synthea) is a free, open source generator. Version 4.0.0 came out in March 2026 and needs Java 17 or newer. From a copy of its repository, this asks for 1,000 patients. The seed makes the random choices repeatable:

```bash
./run_synthea -s 12345 -p 1000
```

The options are from its README. We did not run it for this page. Know three limits first.

**Its records are too clean.** Its own FAQ says it produces [complete records, with no missing or incorrect information](https://github.com/synthetichealth/synthea/wiki/Frequently-Asked-Questions). Real problems, such as local codes and results sent as text, are not there to find. See [EHR data quality](/learn/ehr-data-quality).

**Its rates are not real rates.** A [2019 study](https://bmcmedinformdecismak.biomedcentral.com/articles/10.1186/s12911-019-0793-0) ran quality measures on 1.2 million Synthea patients. These are the figures in its abstract:

| Measure | Synthea | National figure in the study |
|---|---|---|
| Colorectal cancer screening | 63% | 69.8% |
| Blood pressure control | 0% | 69.7% |
| Death within 30 days, COPD | 0.7% | 8% |

The body of the same paper gives 68.7% for colorectal screening, not 63%. Synthea has changed since then, so do not quote these numbers for today's version. The lesson holds: never use a generated population as a benchmark.

**A zero may come from the shape of the file.** We ran two measures over Synthea patients and got an empty initial population for both. All 40 records we inspected had `gender` and birth sex, but none had the `us-core-sex` extension that the logic reads. [The entry](https://github.com/FHIR-IQ/openquality/blob/main/knowledge/corpus/2026-012-sex-read-from-one-extension-only.md) has the details.

## Write cases at the edges

Most errors sit at a limit: the first day, the last day, the age, the threshold. For each limit, write one patient just inside and one just outside.

[Dialysis hypercalcemia](/measures/dialysis-hypercalcemia) needs a patient to have been on dialysis for a set time. Two of its 50 cases differ by one day:

| Case | Dialysis began | Days before March 1, 2026 |
|---|---|---|
| `esrd-91-days` | November 30, 2025 | 91 |
| `esrd-90-days` | December 1, 2025 | 90 |

A case is a short block in a YAML file. This one is shortened from [the real file](https://github.com/FHIR-IQ/openquality/blob/main/tools/authored/dialysis-hypercalcemia.yaml):

```yaml
- name: esrd-91-days
  description: "Dialysis began on November 30, 2025, which is 91 days before March 1."
  patient: { gender: female, birthDate: "1960-05-01" }
  resources:
    - resourceType: ServiceRequest      # the dialysis order
      occurrenceTiming: { repeat: { boundsPeriod: { start: "2025-11-30" } } }
    - resourceType: Observation         # the calcium result
      effectiveDateTime: "2026-03-10T10:00:00Z"
      valueQuantity: { value: 9.1, unit: "mg/dL" }
  expect: [{ initial-population: 1, denominator: 1, numerator: 1 }]
```

`tools/build-measure.ts` turns each block into a FHIR Bundle that also holds the expected counts. Write `expect` from the specification. If you copy it from the engine's output, the test can only prove that the engine agrees with itself.

A useful first set of cases:

- each limit, inside and outside
- each exclusion, once alone and once just missing
- each status that must not count, such as `preliminary` or `cancelled`
- a value with the wrong unit, and a value with no number
- two records that tie on the same day
- a patient with nothing in the record

## Run them

We ran these on a laptop on 2026-12-31. This package needs no value sets, so you can repeat them from a [clone](/learn/quick-start-claude-code).

```bash
pnpm oq test measures/community/dialysis-hypercalcemia
# MATCHES  community/dialysis-hypercalcemia  50/50 cases match

pnpm oq test-sql measures/community/dialysis-hypercalcemia
# 50/50 in DuckDB and 50/50 in PostgreSQL
```

A test can also be **blocked**. We ran a package whose value sets were not on the machine. The answer was "0/63 cases match; 14 of 14 value sets have no complete expansion available". That is not a failure and not a pass. An engine that says nothing here would treat every code as "not in the set" and return a clean zero.

Check the period too. We scored the dialysis cases for March 2026 and got 71.0%. We then asked for all of 2026, and every count was 0. The measure works by month, and nothing warned us.

## Test the tests

A set of cases that passes proves little until you know what it would catch. **Mutation testing** answers that: break the logic on purpose, run the tests, and see if one fails.

We made six small changes to copies of this package's SQL.

| Change | Caught by the 50 cases? |
|---|---|
| Dialysis limit: `< 91` days became `<= 91` | Yes, by `esrd-91-days` |
| Stopped accepting `amended` results | Yes |
| Death on the last day of the month handled differently | Yes |
| Age 18 on the first day no longer counted | Yes |
| Stopped rejecting results with a sign, such as "less than 9" | **No** |
| One dialysis code misspelled | **No** |

All 50 cases passed with the last two faults in place. No case has a result with a sign, and no case uses that code. Both are gaps in our tests, and now we know where to add cases. That is the value of the method.

Start with changes people make by accident: swap `<` and `<=`, remove one status, misspell one code, delete one `and` condition.

## Compare two engines

Many packages here have the logic twice, in CQL and in SQL. This tool changes the test patients at random, then counts each one both ways. It moves dates, swaps codes and statuses, and removes or repeats records.

```bash
node --import tsx tools/compare-engines.ts measures/community/dialysis-hypercalcemia --count 100 --seed 1
# 100 changed patients, 100 counted by the CQL engine, 76 with a count above 0
# DuckDB: agrees on 100 of 100
# PostgreSQL: agrees on 100 of 100
```

Look at "76 with a count above 0". If that number were 2, agreement would mean almost nothing.

We then ran it on the broken `<= 91` copy:

| Patients | DuckDB agrees on | Fault found? |
|---|---|---|
| 100 | 100 of 100 | No |
| 1,000 | 988 of 1,000 | Yes |

One hand-made case found the same fault at once. Random patients seldom land on the exact day. They are better at finding combinations that nobody thought of.

Agreement has a limit. If the same person or agent wrote both versions, both can hold the same misreading.

## Change the order of the records

The order of resources in a FHIR Bundle carries no meaning, so it must not change a result. It can when logic asks for the "last" of two results with the same time.

```bash
node --import tsx tools/check-order.ts measures/community/dialysis-hypercalcemia
# SAME     community/dialysis-hypercalcemia: 0 of 300 changed patients depend on the order
```

We also found [a CQL engine that reverses tied records](https://github.com/FHIR-IQ/openquality/blob/main/knowledge/cql/2026-002-tied-dates-reverse-in-one-engine.md). A specification should say what breaks a tie.

## How many patients?

These are our timings for one package on one laptop.

| Job | Size | Time | When |
|---|---|---|---|
| Hand-made cases | 50 | 4 seconds | Every change |
| Two engines | 100 | under 20 seconds | Every change |
| Order check | 300 | about 20 seconds | Before review |
| Two engines | 1,000 | about 70 seconds | Before release |

As advice, 40 to 150 good cases suit most measures. The community packages here that have cases hold 38 to 155. For a load test, use a generated population as large as your real one. Do not read its rates.

## What a pass allows you to say

| You may say | You may not say |
|---|---|
| The logic gives the expected answer on these cases | The measure is correct |
| Two engines agree on these patients | The reading of the specification is right |
| No result depended on order in 300 patients | No result ever will |
| It runs on generated data | It will find your real patients |

Before real use you still need a clinician to read the logic, and a chart review on your own data. Every package here is at Level 1 at most, and those written by AI agents are drafts awaiting human clinical review.

An AI agent wrote this page. No human expert has reviewed it yet.

## Sources

All read on 2026-12-31.

- Synthea README and release 4.0.0. The MITRE Corporation, March 5, 2026. <https://github.com/synthetichealth/synthea>
- Synthea Frequently Asked Questions. Synthea wiki. <https://github.com/synthetichealth/synthea/wiki/Frequently-Asked-Questions>
- The validity of synthetic clinical data: a validation study of a leading synthetic data generator (Synthea) using clinical quality measures. BMC Medical Informatics and Decision Making, 2019. <https://bmcmedinformdecismak.biomedcentral.com/articles/10.1186/s12911-019-0793-0>
- Tools and packages in this repository, run on the date above. <https://github.com/FHIR-IQ/openquality/blob/main/docs/running-measures.md>
