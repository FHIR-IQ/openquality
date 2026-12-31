# Continuity of Care After Medically Managed Withdrawal from Alcohol and/or Drugs

> Draft written by AI agents from the public specification named below, and reviewed by AI agents.
> No clinician and no measure steward has reviewed it. Do not use it for reporting or for care.

## Intent

Among episodes of medically managed withdrawal from alcohol or drugs in adults with Medicaid, the share followed by treatment for substance use disorder within 7 days and within 14 days. Both rates are also given without the episodes managed as outpatient or ambulatory care.

CMS programs that list this measure: Medicaid: Innovation Accelerator Program. CMS Measures Inventory Tool (CMIT) measure ID 00965. Steward: Substance Abuse and Mental Health Services Administration.
The steward did not write, review or endorse this package.

### Why it is measured

Managing withdrawal is a first step and does not treat the disorder. People who go on to treatment soon afterwards return for withdrawal management less often and are less likely to die.

### What this package computes

Computes the denominator and the 7-day and 14-day numerators for each episode of one patient, for all episodes and again without outpatient and ambulatory episodes, from claims and enrollment records. It does not give separate rates for each setting or combine episodes into a state rate. The measure has no risk adjustment.

## How the specification was read

- The rules are those the steward submitted in the Fall 2026 cycle, which was still under review when read. The CMS inventory record and the April 2019 manual describe an older version, with ages 18 to 64, discharges through December 15, and follow-up found with other code lists.
- Claims are read as ExplanationOfBenefit resources in the shape of the CARIN Blue Button profiles, because the measure is calculated from claims and QI-Core has no profile for that type.
- The measure counts episodes. FHIR has no resource for an episode made of several claims, so each one is counted as its first claim. If two claims start on the same day, the one whose id sorts first stands for the episode. This does not change any count.
- The three denominator exclusions in the specification (age, date of discharge and enrollment) are conditions for entering the initial population here. The rates are the same.
- Two claims are joined into one episode when the second starts no more than two days after the first ends: discharge on March 10 and a new claim on March 12.
- An inpatient claim runs from admission to discharge. Another claim can also hold later treatment, so only its withdrawal management lines set the dates of the episode, from the first to the last. Its other lines can be follow-up.
- Enrollment must cover every day of the month of discharge and of the next month. The specification asks for enrollment for both months and does not mention part of a month.
- Follow-up on the day of discharge counts only if it is a medication filled at a pharmacy. Other care counts from the next day.
- A claim line that covers several days, such as a month of residential treatment, is care on each of those days. A patient who moves straight to residential treatment therefore has follow-up from day 1. A line without a date takes the first day of the claim. A medication is dated on the first day of its line.
- A hospital stay is dated on the day of admission, because the 2019 manual asks for an admission on the day after discharge or later. The newer text does not address it.
- The specification has two ways for care to count: substance use disorder as the primary diagnosis, or a listed service with substance use disorder as a diagnosis that is not primary. It gives its exceptions (withdrawal management, emergency visits, overdose, laboratory, transport) only for the first way, and they are applied only there. A claim with a primary substance use diagnosis is judged only in the first way. Otherwise a second such diagnosis would get around the exceptions.
- Emergency visits and overdose rule out the whole claim. Withdrawal management, laboratory and ambulance codes rule out only their own lines, so a visit billed with a drug test still counts, and so does treatment billed after withdrawal management on the same claim.
- The specification leaves out later withdrawal episodes and not only the claims that carry the withdrawal code. Care with a primary substance use diagnosis therefore does not count on any day of a later episode, whichever claim bills it. This includes the last day, for the reason the specification gives for the day of discharge: such care may belong to the withdrawal episode. It applies only to the first way.
- An inpatient claim that shows emergency department charges still counts as follow-up, because the patient was admitted. The 2019 manual says so and the newer text does not address it.
- The older rule that care on the same day as an emergency visit does not count is not in the newer text and is not applied.
- The primary diagnosis is the one marked principal. If none is marked, it is the first in sequence.
- The steward gives the diagnoses as families, such as F10.1xx. The CQL tests the first characters of the code instead of listing every code in each family.
- The first claim gives the setting. If claims in both kinds of setting start on the same day, the episode is treated as a stay. On one claim, a procedure code for the setting decides over a revenue code.

## Data needed

- Patient: birthDate
- Coverage: status, period
- ExplanationOfBenefit: id, status, use, type, subType, billablePeriod
- ExplanationOfBenefit.diagnosis: diagnosis code, type, sequence
- ExplanationOfBenefit.procedure: procedure code, date
- ExplanationOfBenefit.item: productOrService, revenue, serviced date or period, detail.productOrService

## Terminology

The logic names codes directly and uses no value set.

## Run it

`pnpm oq test` on this directory translates `cql/ContinuityAfterMedicallyManagedWithdrawal.cql` and runs the 90 synthetic
cases in `tests/`. See [Running measures](../../../docs/running-measures.md).

The same logic is written a second time as SQL on FHIR: views in `views/` turn FHIR resources into
tables, and the query in `sql/` returns one row per patient. `pnpm oq test-sql` on this directory runs
it over the same cases in DuckDB and in PostgreSQL.

## Known Limitations

- The specification may change before its review ends. Check the steward's page before use.
- Any Coverage record is taken as Medicaid enrollment. Load only Medicaid enrollment records. Dates of enrollment must be complete.
- Load claims and enrollment through January of the next year. A discharge in December needs enrollment through January 31.
- The steward lists 996 drug codes. Of these, 190 are not in the current FDA directory on the public terminology server and could not be checked, so they are left out. They are listed at the end of the CQL.
- The steward's list of drug codes includes two kinds of buprenorphine product used for pain: skin patches, and a buccal film without naloxone (seven codes that start with 47781: 0400, 0425, 0471, 0472, 0473, 0474 and 0475, each with package 74). They are counted because they are on the list. No label for the film codes was found on DailyMed. The label of Belbuca, a buccal film with the same drug, gives only pain as its use. Remove these codes to count treatment only.
- The steward's diagram names methadone, but the drug code list has none. Methadone from a treatment program counts through its service code when the claim also has a substance use diagnosis, and only from the day after discharge.
- Five other listed codes are left out. S0485 is not in the HCPCS code system on the terminology server. T40.4X1A, T40.4X4A, T40.7X1A and T40.7X4A are not in the current ICD-10-CM. The steward also lists the newer codes T40.41, T40.42, T40.71 and T40.72.
- The specification leaves out medical supplies but lists no codes for them, so a claim for supplies with a primary substance use diagnosis counts as follow-up. The same is true of laboratory tests billed with CPT codes, because the steward lists only HCPCS and revenue codes for them, and of trips billed with HCPCS codes such as A0428 or T2003, because the steward lists only the ambulance revenue codes 0540 to 0549. Medicaid pays for many trips to care, so check how they are billed.
- A direct transfer to another hospital stay on the day of discharge does not count, because a stay is dated on admission. This includes residential or long-term care billed as an inpatient claim.
- If a claim gives dates only for the whole claim and not for its lines, only its first day is used. Residential treatment billed that way from the day of discharge is missed.
- A listed service with a substance use diagnosis that is not primary counts even during a later withdrawal episode, because the specification gives no exceptions for that way.
- Withdrawal management billed only as an ordinary visit cannot be found. The steward says this is common in outpatient care and differs between states. State-specific codes are not included.
- Revenue codes must use the National Uniform Billing Committee (NUBC) code system named by CARIN Blue Button, with four digits. The steward lists three digits for withdrawal management rooms (116), written here as 0116. NUBC and CARIN codes, and the https form of the HCPCS and ICD-10-PCS addresses, are not on the public terminology server. The codes were checked against the steward's list and the CARIN Blue Button guide. NUBC codes belong to the American Hospital Association, which licenses commercial use.
- Diagnosis codes must have the decimal point, and drug codes must have 11 digits without hyphens.
- The logic depends on the CARIN claim subtype to recognize an inpatient claim. Without it, a stay is dated from its lines and an admission through the emergency department is read as an emergency visit.
- Claims are counted whether or not they were paid. The specification does not say how to treat denied claims.

## Provenance

Original CQL and synthetic test cases. The measure definition comes from:

- [Rate of Receipt of Continuity of Care After Medically Managed Withdrawal from Alcohol and/or Drugs, CBE 3312: measure submission to the Partnership for Quality Measurement](https://p4qm.org/measures/3312), Fall 2026 maintenance cycle, under review, retrieved 2026-12-31. The page is written by the steward and gives the rules used here.
- [CBE 3312 Data Dictionary (item 1.13a)](https://p4qm.org/sites/default/files/2026-10/3312-1.13a-DataDictionary.xlsx), Fall 2026, drug codes updated July 2026, retrieved 2026-12-31
- [CBE 3312 Measure Score Calculation Diagram (item 1.18a)](https://p4qm.org/sites/default/files/2026-11/3312-1.18a-MeasureCalculation-Fall2026_rev.pdf), Fall 2026, revised, retrieved 2026-12-31
- [Continuity of Care After Medically Managed Withdrawal from Alcohol and/or Drugs (NQF 3312): Technical Specifications and Resource Manual](https://www.medicaid.gov/sites/default/files/state-resource-center/innovation-accelerator-program/iap-downloads/functional-areas/techspecsmanual-nqf-3312.pdf), April 2019, retrieved 2026-12-31. The older version on the CMS program page. Used only for one point the newer text leaves open: a hospital admission through the emergency department.

Evidence cited by the specification:

- Lee MT, et al. A performance measure for continuity of care after detoxification: relationship with outcomes. Journal of Substance Abuse Treatment. 2014;47(2):130-139.
- Walley AY, et al. Association between mortality rates and medication and residential treatment after in-patient medically managed opioid withdrawal: a cohort analysis. Addiction. 2020;115(8):1496-1508.
