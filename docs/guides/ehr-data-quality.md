---
title: Checking EHR data before you trust a measure
summary: Ten checks to run on an EHR export before you believe a quality rate, with SQL, the direction each fault moves the rate, and what conformance tests miss.
section: Data
order: 10
checked: "2026-12-31"
---

A quality measure does not report bad data. It returns a number. We took one synthetic patient from the published test cases for [CMS122](/measures/diabetes-glycemic-status-assessment-greater-than-9), the measure of poor glycemic control. Her HbA1c is 9.1%, so she belongs in the numerator, and for this measure a lower rate is better. We changed one thing at a time and ran `oq score` on 2026-12-31.

| What we changed | In the denominator | In the numerator | What a report would show |
|---|---|---|---|
| Nothing | yes | yes | Poor control. Correct |
| Result sent as the text `9.1 %` | yes | **no** | Looks controlled |
| Result sent as 80 mmol/mol | yes | **no** | Looks controlled |
| Result date is only `2026-06` | yes | **no** | Looks controlled |
| Result date is only `2026-12` | yes | yes | Looks untested |
| Local lab code instead of LOINC | yes | yes | Looks untested |
| Status `preliminary` | yes | yes | Looks untested |
| Diabetes recorded as a problem list entry only | **no** | no | Not in the measure at all |

None of these gave an error. Three of them made poor control look like good control. The results are for one engine (fqm-execution) and one patient. Another engine may treat some of them differently.

## Three questions, in order

The [harmonized framework of Kahn and colleagues](https://pmc.ncbi.nlm.nih.gov/articles/PMC5051581/) (2016) sorts data quality into three groups. The order below is our advice, not theirs: a missing or badly formed value cannot be judged as true or false.

| Question | Framework term | Example |
|---|---|---|
| Is the value in the expected form? | Conformance | The unit is a UCUM code. The code is LOINC |
| Is the value there? | Completeness | Every visit has a status and a date |
| Can the value be true? | Plausibility | Discharge is after admission. One person has one record |

The paper also separates two ways to check. **Verification** compares the data with your own rules. **Validation** compares it with something outside, such as a lab system or a published national rate. You need both. A feed that lost one clinic can pass every internal rule.

## What a conformance test tells you, and what it does not

EHR software certified to the federal [(g)(10) criterion](https://www.ecfr.gov/current/title-45/section-170.315) must share a set of data called USCDI through a FHIR API. On 2026-12-28 the federal rules named [USCDI version 3](https://www.ecfr.gov/current/title-45/section-170.213) and [US Core 6.1.0](https://www.ecfr.gov/current/title-45/section-170.215). The newest US Core is [9.0.0](https://hl7.org/fhir/us/core/), which [matches USCDI v6](https://hl7.org/fhir/us/core/uscdi.html). Developers [may adopt it voluntarily](https://healthit.gov/blog/standards/advancements-in-health-it-oncs-2026-approved-svap-standards/) since August 29, 2026.

The [(g)(10) test kit](https://github.com/onc-healthit/onc-certification-g10-test-kit), built on Inferno, checks this. It acts as a client, sends requests and tests the answers against the standards.

| A pass tells you | A pass does not tell you |
|---|---|
| The software **can** send the element | Your clinics fill the element in |
| The test records had valid structure | Your local lab codes are mapped to LOINC |
| The API follows the standard | The measure looks in the same resource your EHR uses |

The reason is in the rule itself. "Must support" means a server [must be capable of populating the element](https://hl7.org/fhir/us/core/must-support.html). When the data is missing, an optional element is [left out](https://hl7.org/fhir/us/core/general-requirements.html). If a system has text and no code, US Core tells it to send the text alone for most coded fields. That is valid, and a value set will never match it.

## Ten checks

The SQL uses four flat tables: `patient`, `lab`, `vital` and `condition`, with one row per record. Change the names to fit yours. Every query on this page was run on small made-up tables in DuckDB and PostgreSQL.

### 1. Local codes that nobody mapped

```sql
SELECT code_text, COUNT(*) AS results, COUNT(DISTINCT patient_id) AS patients
FROM lab
WHERE code_system IS NULL OR code_system <> 'http://loinc.org'
GROUP BY code_text
ORDER BY results DESC;
```

Read the top 50 names with someone from the lab. Look for the tests your measures need, not for a high overall percentage.

### 2. Numbers sent as text, and units

```sql
SELECT code, value_unit,
       COUNT(*) AS results,
       SUM(CASE WHEN value_num IS NULL AND value_text IS NOT NULL THEN 1 ELSE 0 END) AS text_only,
       MIN(value_num) AS lowest, MAX(value_num) AS highest
FROM lab
GROUP BY code, value_unit
ORDER BY code, results DESC;
```

One test with two units is a warning. So is an HbA1c of 80 with the unit `%`. In CQL, this definition finds results with no number:

```cql
define "HbA1c Without A Number":
  [LaboratoryResultObservation: "HbA1c Laboratory Test"] Result
    where Result.status in { 'final', 'amended', 'corrected' }
      and not (Result.value is Quantity)
```

We added it to a copy of CMS122 and ran it on the changed records above. It found the text result and nothing else.

### 3. Blood pressure in two pieces

US Core puts [systolic and diastolic in one Observation](https://hl7.org/fhir/us/core/StructureDefinition-us-core-blood-pressure.html), as components. [CMS165](/measures/controlling-high-blood-pressure) reads them there. We split a reading of 139 over 89 into two Observations. The patient went from controlled to not controlled.

```sql
SELECT code, COUNT(*) AS standalone_rows
FROM vital
WHERE code IN ('8480-6', '8462-4') AND parent_observation_id IS NULL
GROUP BY code;
```

### 4. Status

The shared [Status library](https://github.com/FHIR-IQ/openquality/blob/main/measures/cms-fhir-2026/lib-status/cql/Status.cql) keeps lab results that are `final`, `amended` or `corrected`. For visits it keeps only `finished`.

```sql
SELECT status, COUNT(*) AS results,
       ROUND(100.0 * COUNT(*) / SUM(COUNT(*)) OVER (), 1) AS percent
FROM lab
GROUP BY status
ORDER BY results DESC;
```

A site where every visit stays `in-progress` has an empty denominator.

### 5. Dates with no day

FHIR allows `2026-06`. A comparison by day may then have no answer, and the patient falls out of one side of the measure without a message.

```sql
SELECT LENGTH(effective) AS date_length, COUNT(*) AS results
FROM lab
GROUP BY LENGTH(effective)
ORDER BY date_length;
```

A length of 4 is a year and 7 is a month. A missing start can do the opposite and make a condition [look present for all time](https://github.com/FHIR-IQ/openquality/blob/main/knowledge/corpus/2026-014-condition-with-an-unknown-start.md).

### 6. The right fact in the wrong resource

[CMS125](/measures/breast-cancer-screening) counts a mammogram only when it comes as an `Observation`. A contributor looked at exports from nine practices on eight EHRs. Where mammograms had a LOINC code from the value set, they came only as a `DiagnosticReport` or a `Procedure`, so the measure found none. The sample is small, and we have not seen the exports. We did reproduce the effect with [three synthetic patients](https://github.com/FHIR-IQ/openquality/blob/main/knowledge/cms125/test-cases/2026-003-same-mammogram-three-resource-types.md). See the [full entry](https://github.com/FHIR-IQ/openquality/blob/main/knowledge/cms125/2026-002-mammogram-sent-as-report-or-procedure.md).

For each concept a measure needs, count it in **every** resource type before you run the measure.

### 7. Problem list or visit diagnosis

QI-Core has one profile for problem list entries and another for visit diagnoses. Measures differ in which they read:

| Measure | Reads the qualifying diagnosis from |
|---|---|
| CMS122, diabetes | Visit diagnoses only |
| [CMS22](/measures/preventive-care-and-screening-screening-for-high-blood-pressure-and-follow-up-documented), hypertension exclusion | Problem list and health concern entries only |

```sql
SELECT
  COUNT(*) FILTER (WHERE on_problem_list AND NOT on_visit) AS problem_list_only,
  COUNT(*) FILTER (WHERE on_visit AND NOT on_problem_list) AS visit_only,
  COUNT(*) FILTER (WHERE on_visit AND on_problem_list) AS both_places
FROM (
  SELECT patient_id,
         BOOL_OR(category = 'problem-list-item') AS on_problem_list,
         BOOL_OR(category = 'encounter-diagnosis') AS on_visit
  FROM condition
  WHERE code LIKE 'E11%'
  GROUP BY patient_id
) AS diabetes;
```

### 8. The same person twice

```sql
SELECT LOWER(family_name) AS family_name, birth_date, COUNT(*) AS records
FROM patient
GROUP BY LOWER(family_name), birth_date
HAVING COUNT(*) > 1
ORDER BY records DESC;
```

This finds candidates, including twins and people who share a name. A person must confirm each match. If the visit is on one record and the test on the other, the patient has a gap that does not exist.

### 9. "Not done" with no reason, or read as done

A refused screening can be a denominator exception, but only if the record says it was not done and gives an accepted reason. [CMS2](/measures/preventive-care-and-screening-screening-for-depression-and-follow-up-plan) looks for a cancelled Observation for this. If the reason is missing, the patient stays in the denominator. If your loader drops the status, a refusal can look like a completed service.

### 10. Sex, in the element the logic reads

Four measures here read sex from the `us-core-sex` extension and nowhere else. If it is absent, three of them, including breast cancer screening, can return [an empty population](https://github.com/FHIR-IQ/openquality/blob/main/knowledge/corpus/2026-012-sex-read-from-one-extension-only.md). `gender` does not help.

## What each fault does to a rate

"Up" and "down" mean the number, not better or worse. The thresholds are the author's advice. They come from no standard, so set your own before you look at the data.

| Check | Why it moves the rate | Screening rate | CMS122 poor control rate | Stop and fix when |
|---|---|---|---|---|
| Unmapped codes | Evidence is not found | Down | Up | Any high-volume test the measure needs is unmapped |
| Text results | The value cannot be compared | Often no change | Down | Over 1% of results for that test |
| Wrong units | The comparison fails or is false | No change | Either | Any unexpected unit |
| Split blood pressure | No complete reading | Not used | Not used. CMS165 goes down | Any |
| Status not final | The record is ignored | Down | Up | Over 2%, or one site differs from the rest |
| Date without a day | The comparison has no answer | Down | Either | Over 1% of records the measure uses |
| Wrong resource type | Evidence is not found | Down | Up | Any concept found only outside the expected type |
| Problem list only | The patient is not selected | Denominator changes | Denominator falls | Over 5% of patients with the condition |
| Duplicate patients | Evidence is split | Usually down | Usually up | Over 1% of patients |
| No reason for "not done" | The exception is lost | Down | Not used | Over 10% of refusals |

## A working order

1. List what the measure reads. The CQL names every resource type and value set.
2. Run the ten checks by site and by month. A total hides the one clinic that changed its lab interface.
3. Fix the mapping, not the measure. Record each change you make to the data.
4. Read 30 charts: ten in the numerator, ten with a gap, ten who were left out. The third group finds the errors that a rate never shows.
5. Repeat after every EHR upgrade and every new value set release.

For the claims side, see [claims data quality](/learn/claims-data-quality). For codes and units, see [code systems](/learn/code-systems). For making test patients like the ones above, see [synthetic data](/learn/synthetic-data).

An AI agent wrote this page. No human expert has reviewed it yet.

## Sources

All read on 2026-12-31.

- A Harmonized Data Quality Assessment Terminology and Framework for the Secondary Use of Electronic Health Record Data. Kahn and others, eGEMs, 2016. <https://pmc.ncbi.nlm.nih.gov/articles/PMC5051581/>
- 45 CFR 170.213, 170.215 and 170.315(g)(10), text in force on 2026-12-28. Electronic Code of Federal Regulations. <https://www.ecfr.gov/current/title-45/section-170.213>, <https://www.ecfr.gov/current/title-45/section-170.215>, <https://www.ecfr.gov/current/title-45/section-170.315>
- US Core Implementation Guide 9.0.0: home, USCDI, Must Support, General Requirements and Blood Pressure pages. HL7, 2026. <https://hl7.org/fhir/us/core/>
- Advancements in Health IT: ONC's 2026 Approved SVAP Standards. ONC, June 30, 2026. <https://healthit.gov/blog/standards/advancements-in-health-it-oncs-2026-approved-svap-standards/>
- ONC Certification (g)(10) Standardized API Test Kit, README and release 8.1.1. ONC, December 8, 2026. <https://github.com/onc-healthit/onc-certification-g10-test-kit>
- CQL, test cases and knowledge entries in this repository. <https://github.com/FHIR-IQ/openquality>
