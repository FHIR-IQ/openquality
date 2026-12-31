# Death Within 30 Days of Isolated Coronary Artery Bypass Surgery

> Draft written by AI agents from the public specification named below, and reviewed by AI agents.
> No clinician and no measure steward has reviewed it. Do not use it for reporting or for care.

## Intent

The share of hospital stays with isolated coronary artery bypass graft (CABG) surgery, for people aged 65 and over in fee-for-service Medicare, that are followed by death from any cause within 30 days of the surgery.

CMS programs that list this measure: Hospital Value-Based Purchasing Program, Care Compare. CMS Measures Inventory Tool (CMIT) measure ID 00334. Steward: Centers for Medicare & Medicaid Services.
The steward did not write, review or endorse this package.

### Why it is measured

Bypass surgery is common, and the risk of death after it differs between hospitals. Care during and after the operation can change that risk. CMS reports the measure to encourage hospitals to improve it.

### What this package computes

The unadjusted patient-level part of the measure: which stays are index stays, which are excluded, and which are followed by death within 30 days of the surgery. The rate it gives is an observed, unadjusted rate. CMS chooses one stay for each patient, the first one, and this package does the same. CMS publishes a risk-standardized rate, which comes from a statistical model fitted to every hospital in the country, and this package does not compute it. Never present the result as the CMS measure rate.

## How the specification was read

- The unit counted is the hospital stay, and one ExplanationOfBenefit stands for each stay.
- The newest report is the 2025 edition. The 2026 frequently asked questions list what changed for 2026: discharges from July 2022 to June 2025, new code lists, and COVID-19 stays kept in the cohort. This package follows the 2026 rules, so it does not have the COVID-19 exclusion that the 2025 report describes. The 2026 R pack agrees.
- Only fee-for-service patients count. The 2026 fact sheet says so, and the 2026 R pack removes Medicare Advantage stays. The CMIT entry of September 2026 describes a version for Hospital Inpatient Quality Reporting that also takes Medicare Advantage patients. The 2024 Condition- and Procedure-Specific Mortality/Complication Measures Supplemental Methodology Report may describe that version, but its download link returned a web page and not the report, so it was not read and that version is not written here.
- The CMIT entry of September 2026 also differs from the report on three other rules. It leaves out patients who were transferred in, it draws one stay at random for each year, and it counts the 30 days from the start of the stay. The 2025 report keeps transfers, takes the first surgery in the period and counts from the day of the surgery. The 2026 frequently asked questions and the R pack agree with the report, so this package follows them and not the entry.
- Isolated means that no procedure of table 2 is on any claim of the same stay, on any day of it. Procedures at another hospital before or after a transfer do not matter, because the workbook asks for the index claim.
- Transfers in and out are kept, as the report says. The hospital that did the first bypass surgery has the index stay and the death, also when the patient dies at a second hospital.
- Each patient has one index stay in the whole period, so there is no draw at random as in the mortality measures for medical conditions. The report says that later bypass surgery in the period is excluded. The R pack chooses the first among the stays that no other exclusion removes, and this package does the same, so a stay removed for another reason does not block a later one. First means the earliest day of surgery, and then the earliest admission.
- When a chain of transfers holds bypass surgery at two hospitals, the second stay is counted under Denominator Exclusions as later surgery.
- Bypass surgery before the period, or in a stay that ended outside it, does not exclude a stay in the period. The report speaks only of surgery in the measurement period.
- The 30 days run from the day of the surgery and not from the admission. When a stay has several bypass procedures, the first day counts, as in the R pack. Procedures and their days are read from every claim of a stay billed in parts.
- When the claim gives no day for the surgery, the admission date stands for it. The report does not cover this. The R pack then counts no death after discharge.
- Death on day 30 counts. The date of death is Patient.deceasedDateTime or, without it, the discharge date of an inpatient claim with a status that means died.
- For a death in the hospital with no recorded date, this package puts the death on the discharge date and counts the 30 days from the surgery, as the report says for every death. The R pack has a line meant to count such a death by the length of the stay, but an earlier line has already filled in the date, so the line has no effect and the R pack counts no death.
- Discharge statuses 20, 40, 41 and 42 count as died. The report does not name the codes, and the R pack takes only 20.
- A stay is excluded for an unknown or inconsistent death date when the death is before the admission, is after it and before the surgery, is before a discharge alive, or has no known day. The rule about the surgery comes from the R pack. The last part is this package's reading of unknown vital status.
- There is no exclusion for hospice care or for a short stay. The CABG report has neither.
- Age and Medicare enrollment are read at the admission date. Enrollment is read to the day. When the patient dies in the hospital, enrollment is needed until the day of death.
- A claim with discharge status 30 (still a patient) does not show a finished stay, so it is not counted.
- Left against medical advice is read from the stay with the surgery, as in the R pack, and not from a later hospital.
- The code lists are the same as those of the 2026 CABG readmission measure, as a script confirmed. The 5,086 codes of table 2 are written as the shortest beginnings of codes that select the same codes, checked by a script against the workbook and every ICD-10-PCS code in the 2026 CMS category map.

## Data needed

- ExplanationOfBenefit for inpatient hospital claims, in the CARIN Blue Button shape: type, subType, billablePeriod, procedure with its date, and supportingInfo for the admission period and discharge status
- The CMS certification number of the hospital, on ExplanationOfBenefit.provider.identifier or on the Organization it points to, with system http://terminology.hl7.org/NamingSystem/CCN
- Coverage for each part of Medicare, with the part (Part A, Part B or Part C) in class.value and the dates in period
- Patient.birthDate, Patient.gender and Patient.deceasedDateTime

## Terminology

The logic names codes directly and uses no value set.

## Run it

`pnpm oq test` on this directory translates `cql/BypassSurgeryMortality30Day.cql` and runs the 76 synthetic
cases in `tests/`. See [Running measures](../../../docs/running-measures.md).

## Known Limitations

- The result is unadjusted. It must not be used to compare hospitals, because patients differ between them.
- Without Patient.deceasedDateTime, a death outside an acute hospital or other inpatient stay is not seen, and the patient counts as alive. Claims alone are not enough for this measure.
- The type of bill, discharge status and revenue codes belong to the National Uniform Billing Committee. The terminology server does not hold them, and they were not checked against the committee's own list. The server does not hold the CARIN Blue Button codes either. Those were checked against the code systems that the implementation guide publishes.
- The list of other major procedures is matched by the beginnings of codes. A code that is not in the 2026 CMS category map could match without being on the CMS list. The tool check-codes does not look up the codes in that list.
- Claims with overlapping dates, which CMS removes, are not removed.
- The code lists are those of the 2026 specification, for discharges from July 2022 to June 2025. Later years need the later lists.

## Provenance

Original CQL and synthetic test cases. The measure definition comes from:

- [2025 Procedure-Specific Mortality Measure Updates and Specifications Report (CABG Surgery)](https://qualitynet.cms.gov/files/67ff9fc82e39a50d4cc8f368?filename=2025_PSM_AUS_Report_v1.0.pdf), 2025, v1.0, retrieved 2026-12-31
- [2026 Claims-Based Outcome Measures Frequently Asked Questions](https://qualitynet.cms.gov/files/69c59e5d4110de9e75d8df9e?filename=2026_CBM_FAQ.pdf), 2026, retrieved 2026-12-31
- [2026 Mortality Measures Factsheet](https://qualitynet.cms.gov/files/69cd3521346406199a227137?filename=2026-MortMeasFactsheet.pdf), 2026, retrieved 2026-12-31
- [2026 CABG Surgery Mortality Measure Code Specifications](https://qualitynet.cms.gov/files/69d96a5b6c16b5dc32a32fd8?filename=2026_CABG_Mortality_v0.1.xlsx), 2026, v0.1, retrieved 2026-12-31
- [2026 Mortality and Complication R Pack](https://qualitynet.cms.gov/files/6a836358019f38352002faf9?filename=2026-Mortality-Complication-IQR.zip), 2026, retrieved 2026-12-31. Read to settle points the report leaves open. No code was copied.
