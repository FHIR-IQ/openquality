---
title: Checking claims data before you trust a measure
summary: How run-out, reversals, denials, diagnosis position, split stays, enrolment gaps and missing Medicare Advantage records change a claims-based rate, with SQL.
section: Data
order: 20
checked: "2026-12-31"
---

A claim is a request for payment. It says what was billed, not what happened. Most errors in claims-based measures come from five questions that nobody asked first:

1. Is the file complete for these dates?
2. Is each claim the final version?
3. Was the person covered, so that we would have seen the care?
4. Does this file contain all their care, or did another payer or vendor pay for some of it?
5. Is the diagnosis in the position the measure means?

The SQL uses three tables: `claim` (one row per claim version), `claim_diagnosis` and `enrollment`, plus `pharmacy_fill` in one place. Change the names to fit yours. Every query was run on small made-up tables in DuckDB and PostgreSQL.

## Run-out: how late do claims arrive?

Run-out is the time between the service and the day you pull the data. CMS's research warehouse measured it for Original Medicare services in [July 2023](https://resdac.org/sites/default/files/2026-04/ccw-original-medicare-claims-part-d-events-maturity.pdf). The table gives the share of claims already in their final version. Month 1 is the month of service.

| Claim type | Month 2 | Month 3 | Month 5 | Month 7 |
|---|---|---|---|---|
| Inpatient | 86.2% | 91.5% | 95.5% | 97.2% |
| Skilled nursing | 80.0% | 90.7% | 96.0% | 98.0% |
| Home health | 74.6% | 86.2% | 94.5% | 97.2% |
| Hospital outpatient | 88.0% | 92.4% | 95.7% | 97.4% |
| Physician and supplier | 88.7% | 93.5% | 97.0% | 98.4% |

Part D pharmacy records behave differently. [99.4% arrive by month 2](https://resdac.org/sites/default/files/2026-04/ccw-original-medicare-claims-part-d-events-maturity.pdf), but only 80.3% are final by then, and 93.0% by month 13. The rest change at the yearly reconciliation.

Medicaid is slower. For services in March 2018, CMS found [fee-for-service claims 95% complete after five months and managed care encounters after eight](https://www.medicaid.gov/dq-atlas/downloads/supplemental/3051-TAF-Data-Run-Out.pdf). States differ.

These are national figures. Measure your own:

```sql
SELECT service_month,
       COUNT(*) AS claims,
       ROUND(100.0 * SUM(CASE WHEN lag_months <= 1 THEN 1 ELSE 0 END) / COUNT(*), 1) AS pct_by_1_month,
       ROUND(100.0 * SUM(CASE WHEN lag_months <= 3 THEN 1 ELSE 0 END) / COUNT(*), 1) AS pct_by_3_months,
       ROUND(100.0 * SUM(CASE WHEN lag_months <= 6 THEN 1 ELSE 0 END) / COUNT(*), 1) AS pct_by_6_months
FROM (
  SELECT DATE_TRUNC('month', service_from) AS service_month,
         (EXTRACT(YEAR FROM received_date) - EXTRACT(YEAR FROM service_from)) * 12
           + EXTRACT(MONTH FROM received_date) - EXTRACT(MONTH FROM service_from) AS lag_months
  FROM claim
) AS arrivals
GROUP BY service_month
ORDER BY service_month;
```

A lag of 0 is the month of service, so `pct_by_1_month` lines up with Month 2 in the table above. Read only the months that are old enough. A service month from eight weeks ago has had no chance to reach six months.

**Effect:** short run-out hides numerator events. A follow-up rate looks too low, and so does a complication rate.

## Adjustments and reversals

One service can leave three rows: the original, a cancellation and a corrected claim. CMS files for accountable care organizations [mark these 0, 1 and 2](https://www.cms.gov/files/document/cclf-information-packet.pdf). The cancellation can arrive months before or after the correction. On hospital bills, the last digit of the type of bill carries the same idea: Medicare uses [7 for a corrected bill and 8 for a cancelled one](https://www.cms.gov/regulations-and-guidance/guidance/manuals/downloads/clm104c03.pdf).

This keeps the last version in a file where each new version names the claim it replaces:

```sql
SELECT c.claim_id, c.patient_id, c.service_from, c.paid_amount
FROM claim AS c
WHERE c.version_type <> 'cancellation'
  AND NOT EXISTS (
    SELECT 1
    FROM claim AS later
    WHERE later.replaces_claim_id = c.claim_id
  );
```

Your file may use another rule. Medicare physician records in the CMS files above have [originals and cancellations but no adjustment rows](https://www.cms.gov/files/document/cclf-information-packet.pdf), and the pairs must be matched on other fields. Read the data dictionary first.

Run the remaining queries on the result of this one, not on the raw file.

Do not drop a row because its payment is zero. The final version of a Medicare claim [can have a zero or a negative payment](https://resdac.org/sites/default/files/2026-04/ccw-original-medicare-claims-part-d-events-maturity.pdf).

## Paid or denied

Whether a denied claim counts depends on the measure:

| Package here | What the source says about denied claims |
|---|---|
| [Contraceptive care](/measures/contraceptive-care-all-women) | Counts paid, suspended, pending and denied claims |
| [Abdomen CT with contrast](/measures/abdomen-ct-contrast) | CMS says it uses paid claims. The package cannot tell, so filter first |
| [Withdrawal management follow-up](/measures/continuity-after-medically-managed-withdrawal) | The specification is silent. The package counts them all |

Not every package here says. The PQI and hospice visit READMEs do not mention denied claims. If a measure you run is silent, ask, and write down your choice. Paid-only logic applied to a measure that accepts denials makes screening look worse than it was.

## Claim type and place of service

An inpatient stay creates a facility claim and several physician claims. Count stays from the facility claim only.

- **Skilled nursing claims can look like hospital claims.** In CARIN Blue Button data both carry the inpatient subtype. [PQI 08](/measures/pqi-08-heart-failure) therefore requires type of bill 11x when the claim states one. A claim with no type of bill is accepted.
- **Most interim bills are not discharges.** Long stays can be billed in parts, as [112, 113 and 114](https://www.cms.gov/regulations-and-guidance/guidance/manuals/downloads/clm104c03.pdf). 112 is the first bill and 113 a continuing one. 114 is the last, so it does mark the discharge. Discharge status 30 means the patient is still there.
- **Place of service** is a [two-digit code on professional claims](https://www.cms.gov/medicare/coding-billing/place-of-service-codes). Hospital claims use type of bill and revenue codes instead. A query on place of service alone never sees them.
- **Leading zeros vanish.** Revenue code 0116 becomes 116 in a spreadsheet. In one CMS codebook we read, [two drug codes had lost theirs](/measures/medication-continuation-after-psychiatric-discharge).

## Diagnosis position

"Has the diagnosis" can mean four things. Count all four before you choose.

```sql
SELECT
  COUNT(DISTINCT CASE WHEN position = 'principal' THEN claim_id END) AS as_principal,
  COUNT(DISTINCT CASE WHEN position = 'secondary' THEN claim_id END) AS as_secondary,
  COUNT(DISTINCT CASE WHEN position = 'admitting' THEN claim_id END) AS as_admitting,
  COUNT(DISTINCT claim_id) AS anywhere
FROM claim_diagnosis
WHERE code LIKE 'I50%';
```

- **Principal** is the main reason for the stay, decided after study. The PQI measures here count it.
- **Admitting** is the reason given at the door. It can be a symptom, or wrong. The abdomen CT package does not accept a diagnosis marked only as admitting or as the reason for the visit.
- **No type at all** happens. One package here then uses the first in sequence, and says so in its README.
- Check the format too. FHIR expects `I50.9`. Claims often carry `I509`, which matches nothing.

## Present on admission

This flag separates a harm that happened in hospital from a condition the patient arrived with. CMS uses [Y, N, U, W and 1](https://www.cms.gov/medicare/payment/fee-for-service-providers/hospital-aquired-conditions-hac/coding). N is not present. U means the record is not clear enough to say. W means the clinician could not tell. 1 means the code is exempt from reporting, and CMS says it equals a blank on the paper form. A blank can therefore mean exempt, not only missing.

A shortcut such as "not Y" is risky, because it mixes U, W, exempt and blank. In [CMS1017, falls with injury](/measures/hospital-harm-falls-with-injury), U is grouped with N and W with Y, and a missing flag is treated as not present on admission. A hospital that does not send the flag will look less safe than it is.

## Transfers and overlapping stays

A patient moved between two hospitals has two claims and one illness. This joins claims into stays when one starts no later than the day after the other ends:

```sql
WITH ordered AS (
  SELECT patient_id, claim_id, admit_date, discharge_date,
         MAX(discharge_date) OVER (
           PARTITION BY patient_id ORDER BY admit_date, discharge_date, claim_id
           ROWS BETWEEN UNBOUNDED PRECEDING AND 1 PRECEDING) AS latest_earlier_discharge
  FROM claim
  WHERE claim_type = 'inpatient'
),
marked AS (
  SELECT *,
         CASE WHEN admit_date <= latest_earlier_discharge + INTERVAL '1 day' THEN 0 ELSE 1 END AS starts_new_stay
  FROM ordered
),
numbered AS (
  SELECT *,
         SUM(starts_new_stay) OVER (
           PARTITION BY patient_id ORDER BY admit_date, discharge_date, claim_id
           ROWS UNBOUNDED PRECEDING) AS stay_number
  FROM marked
)
SELECT patient_id, stay_number,
       MIN(admit_date) AS admitted, MAX(discharge_date) AS discharged, COUNT(*) AS claims
FROM numbered
GROUP BY patient_id, stay_number
ORDER BY patient_id, stay_number;
```

The gap allowed is part of the measure, not a detail. The withdrawal package joins claims up to **two** days apart. The PQI packages do not join. They drop admissions whose point of origin shows a transfer.

## Enrolment gaps

If a person was not enrolled, missing care proves nothing. This finds gaps between spans, including spans that overlap:

```sql
SELECT patient_id, covered_until, next_start, next_start - covered_until - 1 AS gap_days
FROM (
  SELECT patient_id, start_date AS next_start,
         MAX(end_date) OVER (
           PARTITION BY patient_id ORDER BY start_date, end_date
           ROWS BETWEEN UNBOUNDED PRECEDING AND 1 PRECEDING) AS covered_until
  FROM enrollment
) AS spans
WHERE next_start > covered_until + 1
ORDER BY patient_id, next_start;
```

It does not find people who joined late or left early. Test those against the period.

Rules differ. The contraceptive care package allows one gap of up to 45 days and requires enrolment on December 31. The [psychiatric follow-up package](/measures/follow-up-after-psychiatric-hospitalization) needs records that reach into the month after discharge. A discharge in December therefore needs January data.

An ended span is often marked `cancelled`. That status does not mean the person was never covered. Several packages here read both.

## Care that is not in the file

| Reason | What is missing | What to do |
|---|---|---|
| Medicare Advantage | Fee-for-service files are [complete only for fee-for-service members](https://resdac.org/articles/identifying-medicare-managed-care-beneficiaries-master-beneficiary-summary-or-denominator) | Exclude months with managed care enrolment. Hospice is an exception |
| Carve-outs | Behavioral health or pharmacy paid by another vendor | Get that vendor's file, or do not report the measure |
| Capitation | Payment to the provider [may not depend on sending each visit](https://www.medicaid.gov/medicaid/downloads/ed-validation-toolkit.pdf) | Compare visits per 1,000 members by provider group |
| Cash or other insurance | Pharmacy fills paid without the plan | State it as a limit |
| Privacy redaction | Some files have [substance use claims removed](https://www.cms.gov/files/document/2024-data-use-guide.pdf) | Ask before you run any substance use measure |

Encounter records from Medicare Advantage plans need extra care. CMS [accepts them whether paid, denied or pending](https://download.cms.gov/encounter_data/medicare%20advantage%20encounter%20data%20analytical%20methods%20June%202026%20Final.pdf). It found same-day repeats in 6.9% of home health visits, against 1.6% in Original Medicare, and could not say which were true duplicates.

## Providers and pharmacy

**Provider identity.** An NPI can belong to a person or to an organization. The billing NPI is often a group, so a measure about specialists needs the rendering NPI and a taxonomy code. Providers report their own taxonomy codes, and a 2013 CMS journal article says [CMS does not verify the specialty](https://www.cms.gov/mmrr/downloads/mmrr2013_003_03_b03.pdf). Check them against a source you trust. In the [hospice visits package](/measures/hospice-visits-last-days-of-life), one hospice written two ways on two claims loses its earlier visits.

**Days supply.** The pharmacy types it in. In Part D it [can be 0 to 999](https://resdac.org/cms-data/variables/days-supply-part-d).

```sql
SELECT days_supply, COUNT(*) AS fills
FROM pharmacy_fill
WHERE days_supply IS NULL OR days_supply NOT IN (7, 14, 15, 28, 30, 60, 84, 90, 100)
GROUP BY days_supply
ORDER BY fills DESC;
```

An inhaler or insulin pen with the wrong days supply creates a false gap. Remove reversed fills first. A Part D record can exist for a prescription that nobody collected, until the plan [sends a deletion record](https://www.cms.gov/medicare/prescription-drug-coverage/drugcoverageclaimsdata/downloads/pdeguidance.pdf).

## Checklist and direction

The thresholds are the author's advice and come from no standard.

| Check | Likely effect if ignored | Stop when |
|---|---|---|
| Run-out | Numerator events missing, rates too low | Under 95% of expected final claims |
| Reversals left in | Services and stays counted twice | Any cancelled claim in the final set |
| Denials handled wrongly | Either way | The rule is not written down |
| Admitting diagnosis counted | Too many people in the population | Any, unless the measure asks for it |
| Missing present-on-admission flag | Harm rate too high in measures like CMS1017 | Over 2% blank on inpatient diagnoses, after you remove codes on the CMS exempt list |
| Stays not joined | Too many stays, false readmissions | Any overlapping stay left |
| Enrolment ignored | People look untreated, rates too low | Any member not tested |
| Medicare Advantage months kept | People look untreated, rates too low | Any |

Last, compare claims per 1,000 members by month, claim type and plan. A break in that line is the fastest sign of a lost file.

See also [EHR data quality](/learn/ehr-data-quality) and [exclusions](/learn/exclusions). The claims packages named here are drafts written by AI agents from public specifications, and await human clinical review. An AI agent also wrote this page, and no human expert has reviewed it yet.

## Sources

All read on 2026-12-31.

- Original Medicare Claims and Part D Events Maturity, version 1.0. Chronic Conditions Warehouse for CMS, April 2026. <https://resdac.org/sites/default/files/2026-04/ccw-original-medicare-claims-part-d-events-maturity.pdf>
- Time Required for Complete TAF Data, brief 3051. CMS, June 2025. <https://www.medicaid.gov/dq-atlas/downloads/supplemental/3051-TAF-Data-Run-Out.pdf>
- Claim and Claim Line Feed Information Packet, version 43. CMS, May 13, 2026. <https://www.cms.gov/files/document/cclf-information-packet.pdf>
- Medicare Claims Processing Manual, chapter 3, sections on repeat admissions and adjustment bills. CMS. <https://www.cms.gov/regulations-and-guidance/guidance/manuals/downloads/clm104c03.pdf>
- Present on Admission coding page. CMS. <https://www.cms.gov/medicare/payment/fee-for-service-providers/hospital-aquired-conditions-hac/coding>
- Place of Service Codes. CMS, February 9, 2026. <https://www.cms.gov/medicare/coding-billing/place-of-service-codes>
- Identifying Medicare Managed Care Beneficiaries. ResDAC, June 22, 2021. <https://resdac.org/articles/identifying-medicare-managed-care-beneficiaries-master-beneficiary-summary-or-denominator>
- Medicare Advantage Encounter Data Analytical Methods. CMS, June 2026. <https://download.cms.gov/encounter_data/medicare%20advantage%20encounter%20data%20analytical%20methods%20June%202026%20Final.pdf>
- 2024 Data Use Guide for the enrollee-level EDGE limited data set. CMS. <https://www.cms.gov/files/document/2024-data-use-guide.pdf>
- Days Supply (Part D) variable. ResDAC. <https://resdac.org/cms-data/variables/days-supply-part-d>
- State Toolkit for Validating Medicaid Managed Care Encounter Data. Mathematica for CMS, August 2019. <https://www.medicaid.gov/medicaid/downloads/ed-validation-toolkit.pdf>
- Using the National Provider Identifier for Health Care Workforce Evaluation. Medicare & Medicaid Research Review, volume 3, number 3. CMS, 2013. <https://www.cms.gov/mmrr/downloads/mmrr2013_003_03_b03.pdf>
- Prescription drug event guidance. CMS, April 27, 2006. <https://www.cms.gov/medicare/prescription-drug-coverage/drugcoverageclaimsdata/downloads/pdeguidance.pdf>
- Package READMEs and CQL in this repository. <https://github.com/FHIR-IQ/openquality/tree/main/measures>
