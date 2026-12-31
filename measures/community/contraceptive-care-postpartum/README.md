# Contraceptive Care - Postpartum Women (CCP)

> Draft written by AI agents from the public specification named below, and reviewed by AI agents.
> No clinician and no measure steward has reviewed it. Do not use it for reporting or for care.

## Intent

The share of live birth deliveries, among women ages 15 to 44, after which the mother was provided contraception within 3 days and within 90 days. Rate 1 counts a most or moderately effective method: sterilization, IUD, implant, injection, pill, patch or ring. Rate 2 counts a long-acting reversible method: IUD or implant.

CMS programs that list this measure: Medicaid Adult Core Set, Medicaid and CHIP Child Core Set. CMS Measures Inventory Tool (CMIT) measure ID 00166. Steward: HHS Office of Population Affairs.
The steward did not write, review or endorse this package.

### Why it is measured

Contraception after a birth helps women who want to space their pregnancies. The steward cites advice to leave at least 18 months between a birth and the next pregnancy. The 3-day rates show care given around the delivery stay. The 90-day rates cover the whole postpartum period, including a visit by 12 weeks. No rate has a target, because the choice belongs to the patient.

### What this package computes

All four rates for each delivery of one patient: live birth, age, enrollment, exclusions, and contraception within 3 and 90 days, from claims and enrollment spans. It leaves out 285 of the steward's drug codes, among them inner-pack codes of products on the market, so rate 1 is too low where claims use them. It does not stratify the result by age group.

## How the specification was read

- This package calculates the measure for calendar year 2025, the latest year for which OPA had published a specification and code sets when it was written. The code lists change every year, so another year needs that year's lists.
- Claims are read as ExplanationOfBenefit resources in the shape of the CARIN Blue Button profiles, because the measure is calculated from claims and QI-Core has no profile for that type.
- The measure counts deliveries, not women. Each population returns one claim for each delivery, the claim that dates the live birth, because the counted item has to be a resource.
- The follow-up window is 90 days, as in the steward's 2025 specification. The description in the CMS inventory still says 60 days, which the steward replaced in its 2022 update.
- Every active claim counts whatever the payment decision, because the specification includes paid, suspended, pending and denied claims. Cancelled, draft and entered-in-error records, prior authorizations and predeterminations are not claims for a service and are ignored.
- The specification covers ages 15 to 44 and reports ages 15 to 20 and 21 to 44 separately. The Adult Core Set uses the older group. The population here is 15 to 44, and the definitions Age 15 To 20 and Age 21 To 44 split it. Age is taken on the last day of the year.
- The specification counts women. Patient.gender female is used, as claims carry no other field for it.
- Live birth codes less than 180 days apart are one delivery. The first code 180 days or more after the delivery date is a second delivery. A third could only fall in the last week of the year, where it would be excluded, so it is not counted.
- A delivery is dated by the earliest delivery procedure with a date of a single day on any of its claims. Without one, it is dated on the first day of its earliest claim. The specification makes the day of delivery day 0 but does not say where the date comes from. The steward's program takes the earliest claim, but it has one service date for each claim. A labor care claim that starts the day before the birth would then move day 0, even when the hospital claim dates the delivery.
- A delivery after September 30 is excluded by its delivery date, as the text says. The steward's program uses the month of the last claim with a birth code instead, so it would also exclude a September birth whose code is repeated in October. The text is followed.
- The text excludes deliveries that did not end in a live birth but does not say which claims to look at. The steward's program looks at all claims it assigns to the delivery: from day 180 on for a second delivery, and all others in the year for the first. That is followed. A pregnancy loss months before or after a live birth therefore excludes that birth.
- Contraception counts from the day of delivery to day 3 or day 90. A code that has only its claim's dates, such as a diagnosis, counts when any day of the claim is in the window. Otherwise a sterilization diagnosis on a delivery claim that starts the day before the birth would be lost.
- Enrollment must run from the day of delivery to day 90 without a gap. For a delivery after October 2 it is checked to December 31, because the specification stays within the measurement year. Those deliveries are excluded anyway.
- A Coverage resource gives an enrollment span. Active and cancelled records are both read, because an ended span may be marked cancelled. A span without an end runs on, and one without a start is ignored.
- The specification takes excluded deliveries out of the denominator. They are reported here as denominator exclusions. Subtract them to get the denominator the specification uses.
- Surveillance codes count for rate 1 and not for rate 2, as the specification says. The code lists already make this split.
- The steward's rate 2 list has one of the two copper IUD drug codes in its rate 1 list, and leaves out NDC 59365512901. The lists are followed as published, so a claim with only that code meets rate 1 and not rate 2. This may be an oversight in the lists.
- CARIN Blue Button writes the HCPCS code system address with https. The CQL accepts both forms.
- Improvement notation is set to increase because the format needs a direction. The steward says a high rate is not a goal in itself, since the method is the patient's choice.

## Data needed

- Patient: gender, birthDate
- Coverage: status, period
- ExplanationOfBenefit: status, use, billablePeriod
- ExplanationOfBenefit.diagnosis: diagnosisCodeableConcept (ICD-10-CM)
- ExplanationOfBenefit.procedure: procedureCodeableConcept (ICD-10-PCS), date
- ExplanationOfBenefit.item: productOrService (CPT, HCPCS or NDC), serviced date or period, detail.productOrService (NDC)

## Terminology

The logic names codes directly and uses no value set.

## Run it

`pnpm oq test` on this directory translates `cql/ContraceptiveCarePostpartum.cql` and runs the 55 synthetic
cases in `tests/`. See [Running measures](../../../docs/running-measures.md).

The same logic is written a second time as SQL on FHIR: views in `views/` turn FHIR resources into
tables, and the query in `sql/` returns one row per patient. `pnpm oq test-sql` on this directory runs
it over the same cases in DuckDB and in PostgreSQL.

## Known Limitations

- 285 of the 1,060 drug codes (NDC) the steward lists are left out: 265 for pills, 9 for patches, 8 for rings and 3 for injections. The rules here allow a code only when the public terminology server finds it by lookup, and it does not find these. Most are not old codes: 260 belong to a product that has another package code in the logic, and the server prints 202 as the inner pack in its description of such a package. A claim for a single ring or a single blister card of pills can carry one of them. A delivery whose only contraceptive claim in the window carries such a code is not counted, so rate 1 is too low by an unknown amount. The rate 2 list is complete. The CQL file lists the codes in a closing comment. For reporting, add them back from the steward's file.
- There is no lookback. A birth code on a claim in early January for a December birth looks like a new delivery.
- When no claim dates the delivery procedure on a single day, day 0 is the first day of the earliest claim with a birth code. If that claim starts before the birth, care on the last days of a window can be missed.
- A delivery procedure billed with the wrong date moves day 0, because its date is used before any claim date.
- A birth code repeated 180 days or more after the delivery looks like a second delivery.
- Breastfeeding as a method of contraception is not counted, and claims do not show it.
- Every Coverage record is taken as Medicaid or CHIP medical or family planning coverage. Load only that coverage. The package does not check the type of benefit.
- Drug codes must be written as 11 digits without hyphens, as on claims. Hyphenated codes do not match.
- The packaged cases use the standard HCPCS address. The https form used by CARIN Blue Button was tried separately and gave the same result.
- The steward advises against using this measure for payment and against setting a target rate.

## Provenance

Original CQL and synthetic test cases. The measure definition comes from:

- [Contraceptive Care - Postpartum Women Ages 15 to 44, measure specification](https://opa.hhs.gov/sites/default/files/2026-08/2025-CCP-Measure-Specs.pdf), 2025, retrieved 2026-12-31. OPA publishes the full specification and code sets on its public website. Both were read in full.
- [2025 Claims Code Sets](https://opa.hhs.gov/sites/default/files/2026-08/2025%20Claims%20Code%20Sets.zip), 2025, retrieved 2026-12-31
- [SAS programs for the contraceptive care measures](https://opa.hhs.gov/sites/default/files/2025-06/SAS%20programs_v5.02.zip), v5.02, retrieved 2026-12-31. Read for the steps the text leaves open. The programs were not run.

Evidence cited by the specification:

- [HHS Office of Population Affairs. Contraceptive Care Measures.](https://opa.hhs.gov/research-evaluation/title-x-services-research/contraceptive-care-measures)
- [HHS Office of Population Affairs. Interpreting rates for the contraceptive care measures.](https://opa.hhs.gov/sites/default/files/2020-07/interpreting-rates-for-contraceptive-care-measures.pdf)
- [American College of Obstetricians and Gynecologists. Optimizing Postpartum Care. Committee Opinion 736. Obstetrics and Gynecology. 2018;131(5):e140-e150.](https://doi.org/10.1097/AOG.0000000000002633)
