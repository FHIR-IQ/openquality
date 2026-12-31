# Hospice Visits in the Last Days of Life

> Draft written by AI agents from the public specification named below, and reviewed by AI agents.
> No clinician and no measure steward has reviewed it. Do not use it for reporting or for care.

## Intent

Among Medicare patients whose hospice stay ended in death, the share seen in person by a registered nurse or a medical social worker on two or more of their last three days.

CMS programs that list this measure: Hospice Quality Reporting Program. CMS Measures Inventory Tool (CMIT) measure ID 00329. Steward: Centers for Medicare & Medicaid Services.
The steward did not write, review or endorse this package.

### Why it is measured

Symptoms are usually heaviest in the last days before death, and patients and caregivers need more help then. Medicare sets no minimum number of hospice visits for this time, so the measure shows whether hospices were there.

### What this package computes

Computes the initial population, denominator, both denominator exclusions and the numerator for one patient from hospice claims. It does not compute a hospice's score, the 20-patient reporting minimum, or the state and national averages. The measure has no risk adjustment.

## How the specification was read

- Claims are read as ExplanationOfBenefit resources in the shape of the CARIN Blue Button Institutional profiles, because the measure is calculated from Medicare claims and QI-Core has no profile for ExplanationOfBenefit.
- A hospice claim is an active institutional claim with at least one level of care line (revenue code 0651, 0652, 0655 or 0656). The specification starts from Medicare hospice claims without saying how to pick them out. Home health claims use the same visit codes, so the visit codes alone are not enough.
- The date of death is the end date of the claim that carries discharge status 40, 41 or 42. The claims manual says the last claim of a stay runs through the date of death. If the billing period has no end, the end of the admission period is used.
- Each patient is counted once. The specification counts stays that ended in death, and a patient has one. If more than one active claim shows a death in the period, the latest is used. If two end on the same day, the one with the lower claim id is used. The specification does not cover this, and nothing clinical favors either claim.
- The measurement period is the eight calendar quarters of 2025 and 2026. The specification pools eight quarters but does not fix which ones in the text, so set the period to match the report you compare with. A stay belongs to the period in which the patient died, even if some of the final three days came before it.
- Enrollment counts both the day of admission and the day of death, because the specification says calendar days. Admission two days before death is three days and stays in the measure.
- The admission date is the start of the admission period on the claim that shows the death. The CARIN outpatient profile, which fits hospice claims, does not define an admission period, so without one the package uses the first day billed in the stay. The claims manual says the first claim after an election starts on the admission date. Earlier claims by the same hospice belong to the stay as long as no day is missing between them.
- Respite (0655) and general inpatient (0656) lines are dated on their first day and their units are days, so the package works out the last day from the units. Continuous home care (0652) has a separate line for each day and its units are 15 minutes, so only its date is used.
- The specification writes 055x and 056x, meaning any fourth digit. The CQL tests the first three digits of the revenue code rather than listing fourth digits that the specification does not list.
- A visit needs both the revenue code and the HCPCS code: 055x with G0299, or 056x other than 0569 with G0155.
- A line with modifier PM is not counted. Time before death on the same day is billed on its own line and does count.
- A visit recorded as a period is dated on the day it ended, as the claims manual instructs for visits that cross midnight.
- Visits and levels of care are taken from all claims by the hospice that billed the death, because monthly billing can split the final three days across two claims. After a transfer, only the receiving hospice's claims are used and the stay starts on its own admission date, because the specification asks how long the patient was enrolled with the hospice and scores each hospice.
- No age limit is applied. The CMS inventory record gives a target age of 18 and over, but the measure specification has no age criterion.
- A patient with an exclusion is reported in the denominator and in the denominator exclusion, and not in the numerator. Subtract the exclusions to get the denominator the specification uses.

## Data needed

- ExplanationOfBenefit: status, use, type, provider, billablePeriod
- ExplanationOfBenefit.supportingInfo: discharge-status code, and admissionperiod timing if present
- ExplanationOfBenefit.item: revenue, productOrService, modifier, serviced date or period, quantity

## Terminology

The logic names codes directly and uses no value set.

## Run it

`pnpm oq test` on this directory translates `cql/HospiceVisitsLastDaysOfLife.cql` and runs the 62 synthetic
cases in `tests/`. See [Running measures](../../../docs/running-measures.md).

The same logic is written a second time as SQL on FHIR: views in `views/` turn FHIR resources into
tables, and the query in `sql/` returns one row per patient. `pnpm oq test-sql` on this directory runs
it over the same cases in DuckDB and in PostgreSQL.

## Known Limitations

- The package does not check that the payer is Medicare Fee-for-Service. Run it only on Medicare hospice claims.
- It does not attribute patients to a hospice. Group results by the provider on the claim that shows the death.
- Revenue and discharge status codes must use the National Uniform Billing Committee (NUBC) code systems named by CARIN Blue Button, with all four digits of the revenue code. The CMS Blue Button data dictionary lists CMS's own code system addresses for these two fields, so that data must be mapped first or nobody will enter the population.
- NUBC and CARIN codes could not be looked up on the public terminology server used by this repository, which does not hold those code systems. They were checked by hand against the two CMS manuals and the CARIN Blue Button guide.
- Outpatient claims in the CARIN shape normally carry no admission date, so the short-stay exclusion depends on the hospice's earlier claims. Load at least the claim for the month before each death. Without it, a patient who died on the first or second of a month looks newly admitted and is wrongly excluded.
- Without an admission date, a patient who left the hospice and was admitted again the next day looks like one continuous stay, so a short second stay is not excluded.
- A respite or general inpatient line needs its units, or a service period with an end. Without them, care that began before the final three days and continued into them is not detected, and the patient is not excluded. CARIN Blue Button does not require units.
- Claims are matched to the hospice by the provider reference, or by its identifier if there is no reference. If one hospice is written in different ways on different claims, visits and levels of care on the earlier claim are missed. The same happens when a hospice changes its provider number during a stay. If the provider has neither a reference nor an identifier, only the claim that shows the death is used.
- Cancelled claims are ignored only if their status says so. Remove claims that were replaced before running the measure.

## Provenance

Original CQL and synthetic test cases. The measure definition comes from:

- [Hospice Quality Reporting Program Quality Measure Specifications User's Manual (Chapter 3 and Table 5-2)](https://www.cms.gov/files/document/hqrp-qm-users-manual-v1-04-508c.pdf), Version 1.04, effective February 25, 2026, retrieved 2026-12-31
- [Medicare Claims Processing Manual, Chapter 11, Processing Hospice Claims (section 30.3)](https://www.cms.gov/Regulations-and-Guidance/Guidance/Manuals/Downloads/clm104c11.pdf), Rev. 13190, issued April 24, 2025, retrieved 2026-12-31. The measure manual refers to this chapter for the revenue codes. It is used here for how claim lines are dated and counted.

Evidence cited by the specification:

- [Hui D, et al. Clinical Signs of Impending Death in Cancer Patients. The Oncologist. 2014;19(6):681-687.](https://doi.org/10.1634/theoncologist.2013-0457)
- [Teno JM, et al. Examining Variation in Hospice Visits by Professional Staff in the Last 2 Days of Life. JAMA Internal Medicine. 2016;176(3):364-370.](https://doi.org/10.1001/jamainternmed.2015.7479)
