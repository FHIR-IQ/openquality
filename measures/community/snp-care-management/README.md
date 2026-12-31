# Special Needs Plan (SNP) Care Management

> Draft written by AI agents from the public specification named below, and reviewed by AI agents.
> No clinician and no measure steward has reviewed it. Do not use it for reporting or for care.

## Intent

Whether a member of a Medicare Advantage Special Needs Plan had the health risk assessment that was due in the year: an initial one within 90 days of joining, and a new one within 365 days of the last. A higher rate is better.

CMS programs that list this measure: Medicare Part C Star Ratings. CMS Measures Inventory Tool (CMIT) measure ID 00685. Steward: Centers for Medicare & Medicaid Services.
The steward did not write, review or endorse this package.

### Why it is measured

Federal rules require these plans to assess the physical, psychosocial and functional needs of every member, first around the time of enrollment and then every year (42 CFR 422.101(f)). A plan uses the answers to build the member's care plan. The measure shows how often the assessment took place on time. The specification itself gives no rationale.

### What this package computes

The two counts behind the rate, for one member, one contract and one calendar year. The first group is the initial assessment (data elements A and C) and the second is the annual reassessment (elements B and F). CMS publishes one rate per contract: add the two numerators, add the two denominators, then divide. The package does not do that sum. It also leaves out the refusal and unable-to-reach counts (D, E, G and H), which the rate does not use, and the contract-level rules on data validation, contract termination and a minimum of 30 members.

## How the specification was read

- Two groups. A member can be due for an initial assessment and a reassessment in the same year and then counts twice in the CMS denominator. One yes-or-no result per member cannot show that, so each part is a group.
- Year. The logic follows the 2026 technical specifications. The Star Ratings notes for data collected in 2026 are not published yet, so the formula comes from the 2027 notes, which use 2025 data.
- Enrollment. A Coverage resource is one enrollment span, and its class of type plan holds the contract number (such as H1234). Spans of one contract that overlap or follow each other without a day between are one enrollment. The Star Rating is given to a contract, so a move between benefit packages of one contract is not a new enrollment.
- Coverage status. Only active records are read. A cancelled record is an enrollment that never took effect. A member who left has an active record with an end date.
- Several contracts. CMS counts a member once in each contract. The result here is for the contract joined last.
- Assessment. The specification gives no code. SNOMED CT 710824005 was chosen because the regulation asks for an assessment of physical, psychosocial and functional needs, which is wider than any single screening tool. CPT 96160 is not read, because it is also used for narrow questionnaires.
- Assessment date. The end of Procedure.performed is used, because the specification counts the completion date.
- Counting days. The effective date is day 0 and the date of an assessment is day 0 of the next 365, as the specification says. "Enrolled for at least 90 days" is read the same way: day 90 must be reached, by the end of the year. Counting the first day as day 1 would put a member who joined on October 3 in two years.
- Leaving. The last day of coverage is a day of enrollment. An assessment after it does not count.
- Joining late in the year. When day 90 falls in the next year, the member counts in the year of joining if the assessment was done by December 31, and otherwise in the next year.
- Returning to the same contract. Every return is handled as a new enrollment. The specification says to include a returning member who had no initial assessment before leaving, and to credit an assessment from the earlier enrollment that is no more than 365 days old on the date of return. It does not say how to count a member whose earlier assessment is older than that. This package counts that member as a new enrollee who is due, under the general rule for an effective date in the year, and starts the clock on the date of return.
- Assessed before an earlier enrollment. An assessment in the 90 days before the earlier enrollment began was the initial one for it, so it is carried over like one made during it. The specification mentions only assessments made during the earlier enrollment, but also says that a member with an initial assessment before leaving is not due for another.
- Reassessment after a return. A credited earlier assessment also sets the reassessment deadline, 365 days after it. A reassessment by then counts, and a later one does not. A missed reassessment is counted only when 365 days of enrollment have passed since the return, because the specification excludes members who were not continuously enrolled for 365 days after the last assessment. Until then, a member reassessed late is in neither count of the second group.
- Assessed again within 90 days of a return. The specification calls an assessment within 90 days of re-enrollment an initial one. When the return is in the year, that assessment is taken as the initial one even if an earlier one could be credited, so the member is not eligible for reassessment in that year. When the return was in the year before and the earlier assessment was credited then, it is a reassessment.
- Eligible for reassessment. A member counts when a reassessment was done on time in the year, or when 365 days passed during enrollment without one. A member who left before day 365 and was not reassessed does not count.
- Joining on January 1. The specification can be read two ways for a member who joins on January 1, stays all year and is never assessed. It includes a new enrollee who missed both deadlines and was enrolled for all 365 days of the year. It also excludes one whose 365-day deadline falls in the next calendar year. With the effective date as day 0, day 365 is January 1 of the next year (December 31 in a leap year), so the exclusion is followed and the member is not in the second group for that year. This gives a smaller denominator, and so a higher rate, than the other reading. The member counts in the next year if still enrolled on January 1.
- Overdue members. Someone whose deadline passed in an earlier year still counts as eligible each year until assessed, because the specification includes anyone enrolled for 365 days or more since the last assessment. A late assessment does not meet the measure. It starts a new 365 days.
- Initial assessment in the year. A new member whose initial assessment was completed in the year is not eligible for reassessment in it, even if assessed twice. One whose initial assessment was done before the year began can be.

## Data needed

- Coverage: status, period, class of type plan with the contract number
- Procedure: code, status, performed

## Terminology

The logic names codes directly and uses no value set.

## Run it

`pnpm oq test` on this directory translates `cql/SNPCareManagement.cql` and runs the 72 synthetic
cases in `tests/`. See [Running measures](../../../docs/running-measures.md).

The same logic is written a second time as SQL on FHIR: views in `views/` turn FHIR resources into
tables, and the query in `sql/` returns one row per patient. `pnpm oq test-sql` on this directory runs
it over the same cases in DuckDB and in PostgreSQL.

## Known Limitations

- The package does not check that coverage is a Special Needs Plan. No code for it could be confirmed for all three kinds of plan (chronic condition, dual eligible, institutional). Load only Special Needs Plan enrollment records. Any other coverage with a contract number will be counted.
- The package cannot tell which organization did an assessment. Load only those the contract may report: its own and, for dual eligible plans, a Medicaid assessment by the same parent organization that meets 42 CFR 422.101(f).
- The assessment code is this package's choice and is a general one. A plan has to map its health risk assessments to it, and should check that nothing else in its data uses it. An assessment made only from claims, without the member or caregiver, does not count under the specification and must not be mapped.
- Plans that merged or were moved to a new contract number look like a new enrollment here. The specification treats those members as continuously enrolled. Give both spans the same contract number.
- The history must reach back to the last assessment before the year. Without it, a member seems never assessed, and the clock is taken from the effective date.
- If a member left one contract and joined another in the year, only the later one is measured. For the earlier contract, run the package again with that contract's records alone.
- Two contracts that start on the same date cannot be ordered, and either may be chosen.

## Provenance

Original CQL and synthetic test cases. The measure definition comes from:

- [Medicare Part C Technical Specifications, Contract Year 2026](https://www.cms.gov/files/document/cy2026-part-c-technical-specifications-12-01-2025.pdf), December 1, 2025, retrieved 2026-12-31. Section IV defines who and what each data element counts
- [Medicare Part C Reporting Requirements, Contract Year 2026](https://www.cms.gov/files/document/cy2026-part-c-reporting-requirements-12-01-2025.pdf), December 1, 2025, retrieved 2026-12-31. Lists the data elements
- [Medicare 2027 Part C and D Star Ratings Technical Notes](https://www.cms.gov/files/document/2027-star-ratings-technical-notes.pdf), updated November 4, 2026, retrieved 2026-12-31. Measure C07 and Attachment E give the formula. This edition applies it to data for 2025

Evidence cited by the specification:

- [42 CFR 422.101(f), Special needs plan model of care](https://www.ecfr.gov/current/title-42/section-422.101)
