# Hospice Care Index

> Draft written by AI agents from the public specification named below, and reviewed by AI agents.
> No clinician and no measure steward has reviewed it. Do not use it for reporting or for care.

## Intent

A score from 0 to 10 for a hospice, with one point for each of ten indicators taken from Medicare claims about care between admission and discharge. This package computes the parts of the indicators that can be worked out for one patient. It does not compute the score.

CMS programs that list this measure: Hospice Quality Reporting Program. CMS Measures Inventory Tool (CMIT) measure ID 00328. Steward: Centers for Medicare & Medicaid Services.
The steward did not write, review or endorse this package.

### Why it is measured

Assessments at admission and surveys after death say little about the weeks in between. Claims show patterns in that time, such as long gaps between nursing visits or many patients leaving hospice alive, that can point to a problem at a hospice.

### What this package computes

Six of the ten indicators count stays, discharges or patients, and each is a rate in this package: nursing gaps (2), early live discharges (3), late live discharges (4), burdensome transitions type 1 (5) and type 2 (6), and visits near death (10). The other four are ratios of a hospice's totals: continuous or general inpatient care days (1), spending per patient (7), nursing minutes per routine day (8) and weekend nursing minutes (9). For these the CQL definition "Contributions By Hospice" gives what one patient adds, and no population reports it. The points and the 0 to 10 score are left out, because nine of the ten points depend on how the hospice ranks among all hospices. The 20-discharge reporting minimum and the state and national averages are also left out. The measure has no risk adjustment.

## How the specification was read

- Claims are read as ExplanationOfBenefit resources in the shape of the CARIN Blue Button Institutional profiles, as in this repository's package for hospice visits in the last days of life. QI-Core has no profile for ExplanationOfBenefit.
- A hospice claim is an active institutional claim with at least one level of care line (revenue code 0651, 0652, 0655 or 0656). The specification does not say how to pick hospice claims out.
- Unit counted. Every rate is a list of hospice claims, because FHIR claims data has no resource for a hospice stay. A stay is represented by the claim that bills its last day, a live discharge by the claim that shows it, and a patient near death by the hospice's last claim with a day in the last three days of life.
- Period. The specification pools eight quarters and does not fix which ones. 2025 and 2026 are the default. A claim belongs to the period by its through date.
- Stay. A run of consecutive days billed by one hospice. The specification defines a stay by the patient's consecutive hospice days and counts stays with the hospice. After a transfer the days are split here, so that no hospice answers for days it did not provide.
- Stays that cross the start of the period. Only claims in the period are read for the nursing gap indicator, because the specification pools the claims of the period. Such a stay is measured from its first day billed on those claims.
- Days billed. Routine, respite and general inpatient lines are dated on their first day and their units are days. If units are missing, the end of the service period is used. Continuous home care has one line for each day and its units are 15 minutes, so only its date is used.
- Nursing gap. Eight or more days in a row, inside the stay, with no 055x line, no continuous home care and no general inpatient care. The days before the first visit and after the last one count. Respite days are part of the stay and do not count as nursing.
- Live discharge. The claim has a NUBC discharge status other than 30, 40, 41, 42, 50 or 51. A claim with no NUBC discharge status is not counted, because it does not show a discharge.
- Lifetime days. Days in hospice are the different days billed by any hospice up to and including the day of the discharge, also on claims before the period. Later days are cut off, because a second hospice can bill from the same day. The day of discharge is billed, so it counts. Early is 7 days or fewer and late is 180 days or more.
- Hospitalization. Active inpatient institutional claims whose type of bill, if given, is 11x. The specification says all inpatient claims. Skilled nursing facility claims have the same CARIN subtype and are left out, because the indicator is about hospital stays. An inpatient claim with a hospice level of care line is the hospice's own bill and is left out too. Claims that overlap or follow on the next day are joined.
- Visits that cross midnight. A visit recorded as a period is dated on the day it ended, as the claims manual says.
- Lines with no date. A nursing, social work or level of care line with no service date is ignored, because it cannot be placed on a day.
- Two days. The hospital stay must start on the day of the live discharge or up to 2 days later. One that started before the discharge does not follow it and is not counted. The return to hospice must be on the last day of the hospital stay or up to 2 days later, at any hospice. Any hospice claim that starts on one of those days shows a return, unless it only carries on care: another hospice claim ended that day or the day before with status 30, 50 or 51.
- The period applies to the live discharge. The hospital stay and the return to hospice can be after the end of the period.
- Date of death. It is the date on the patient record. If there is none, it is the through date of a hospice claim with discharge status 40, 41 or 42.
- Visits near death. A patient belongs to the period in which the patient died. If two hospices each had a day in the last three days of life, each is counted, and only its own visits count for it.
- Social work phone calls. The specification takes any 056x line for visits near death and does not leave out phone calls (0569), although the measure of visits in the last days of life does. The logic follows the text, so a phone call counts.
- Continuous home care near death. The specification assumes a visit on general inpatient days only, so a continuous home care day needs a visit line.
- Post-mortem visits (modifier PM) are left out of visits near death, as the specification says. It does not say so for the other nursing indicators, so they count there.
- The specification writes 055x and 056x, meaning any fourth digit. The CQL tests the first three digits of the revenue code. No HCPCS code is needed, because the specification asks for none.
- Weekend minutes and minutes per day count nursing lines dated on a routine home care day of the same hospice, at 15 minutes a unit. Spending is the payment amount on the claim.

## Data needed

- Patient: deceased date
- ExplanationOfBenefit (hospice): status, use, type, provider, billablePeriod, payment amount
- ExplanationOfBenefit.supportingInfo (hospice): discharge-status code
- ExplanationOfBenefit.item (hospice): revenue, modifier, serviced date or period, quantity
- ExplanationOfBenefit (hospital inpatient): status, use, type, subType, billablePeriod, type of bill if present

## Terminology

The logic names codes directly and uses no value set.

## Run it

`pnpm oq test` on this directory translates `cql/HospiceCareIndex.cql` and runs the 88 synthetic
cases in `tests/`. See [Running measures](../../../docs/running-measures.md).

The same logic is written a second time as SQL on FHIR: views in `views/` turn FHIR resources into
tables, and the query in `sql/` returns one row per patient. `pnpm oq test-sql` on this directory runs
it over the same cases in DuckDB and in PostgreSQL.

## Known Limitations

- This is not the Hospice Care Index score. The specification does not give the national percentile cutoffs as numbers, so the points cannot be worked out from this package alone.
- Direction. The package has one improvement direction, for the index, where higher is better. For the first five rates (nursing gaps, both kinds of live discharge and both burdensome transitions) lower is better. Only for visits near death is higher better. The FHIR Measure marks all six rates as increase, which is wrong for those five.
- The test cases do not cover the definition Contributions By Hospice, because the test runner compares population counts only. Its values were checked by hand on one made-up patient.
- The package does not check that the payer is Medicare Fee-for-Service. Run it only on Medicare claims.
- It does not attribute results to a hospice. Group them by the provider on each claim returned.
- Lifetime days need every hospice claim the patient ever had. With a shorter history, late live discharges are missed and some discharges look early.
- Hospital claims must be loaded for burdensome transitions. Data from one hospice does not have them, and the rates will then be 0. Load claims for some weeks after the period too.
- A patient record that says only that the patient is deceased, with no date, gives no date of death.
- Revenue, discharge status and bill type codes must use the National Uniform Billing Committee (NUBC) code systems named by CARIN Blue Button, with all four digits of the revenue code. Data coded with CMS's own code system addresses must be mapped first.
- NUBC and CARIN codes could not be looked up on the public terminology server used by this repository, which does not hold those code systems. The hospice codes were checked by hand against the two CMS manuals, bill type 11x against this repository's prevention quality indicator packages, and the CARIN codes against the CARIN Blue Button guide, version 2.2.0. Bill type 0211 and the other claim codes that appear only in test cases were not checked.
- Hospices are told apart by the provider reference, or by its identifier if there is no reference. One hospice written in two ways looks like a transfer. Claims with neither are treated as one hospice.
- Cancelled claims are ignored only if their status says so. Remove claims that were replaced before running the measure.

## Provenance

Original CQL and synthetic test cases. The measure definition comes from:

- [Hospice Quality Reporting Program Quality Measure Specifications User's Manual (Chapter 4 and Table 5-3)](https://www.cms.gov/files/document/hqrp-qm-users-manual-v1-04-508c.pdf), Version 1.04, effective February 25, 2026, retrieved 2026-12-31
- [Medicare Claims Processing Manual, Chapter 11, Processing Hospice Claims (section 30.3)](https://www.cms.gov/Regulations-and-Guidance/Guidance/Manuals/Downloads/clm104c11.pdf), Rev. 13190, issued April 24, 2025, retrieved 2026-12-31. Used for how claim lines are dated and counted.
