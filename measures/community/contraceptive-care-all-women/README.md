# Contraceptive Care - All Women (CCW)

> Draft written by AI agents from the public specification named below, and reviewed by AI agents.
> No clinician and no measure steward has reviewed it. Do not use it for reporting or for care.

## Intent

The share of women ages 15 to 44 at risk of unintended pregnancy who were provided contraception during the year. Rate 1 counts a most or moderately effective method: sterilization, IUD, implant, injection, pill, patch or ring. Rate 2 counts a long-acting reversible method: IUD or implant.

CMS programs that list this measure: Medicaid Adult Core Set, Medicaid and CHIP Child Core Set. CMS Measures Inventory Tool (CMIT) measure ID 01002. Steward: HHS Office of Population Affairs.
The steward did not write, review or endorse this package.

### Why it is measured

The steward uses the measure to show where women may lack access to effective contraception, and to help states and plans find room for improvement. Rate 2 is an access measure: very low use of IUDs and implants can point to barriers. Neither rate has a target, because the right method depends on what each patient wants.

### What this package computes

Both rates for one patient: age, enrollment, the three groups removed from the denominator, and the two numerators, from claims and enrollment spans. It leaves out 285 of the steward's drug codes, among them inner-pack codes of products on the market, so rate 1 is too low where claims use them. It does not stratify the result by age group or by type of Medicaid eligibility.

## How the specification was read

- This package calculates the measure for calendar year 2025, the latest year for which OPA had published a specification and code sets when it was written. The code lists change every year, so another year needs that year's lists.
- Claims are read as ExplanationOfBenefit resources in the shape of the CARIN Blue Button profiles, because the measure is calculated from claims and QI-Core has no profile for that type.
- Every active claim counts whatever the payment decision, because the specification includes paid, suspended, pending and denied claims. Cancelled, draft and entered-in-error records, prior authorizations and predeterminations are not claims for a service and are ignored.
- The specification covers ages 15 to 44 and reports ages 15 to 20 and 21 to 44 separately. The Adult Core Set uses the older group. The population here is 15 to 44, and the definitions Age 15 To 20 and Age 21 To 44 split it. Age is taken on the last day of the year.
- The specification counts women. Patient.gender female is used, as claims carry no other field for it.
- Enrollment allows one gap of up to 45 days and requires enrollment on December 31. The days are counted from the spans. The specification's rule for monthly records, no more than one month missing, gives the same answer.
- The comments in the steward's SAS program say that family planning waiver recipients are included whatever their enrollment. The specification text does not say so, and the text is followed.
- A Coverage resource gives an enrollment span. Active and cancelled records are both read, because an ended span may be marked cancelled. A span without an end runs on, and one without a start is ignored.
- The specification removes women not at risk from the denominator. They are reported here as denominator exclusions. Subtract them to get the denominator the specification uses.
- A woman is still pregnant at the end of the year when a claim in the year has a pregnancy code and none has a birth or pregnancy loss code. The order of the claims is not considered. This is how the specification words it and how the steward's program works.
- A code takes the date of its own line or procedure, or the first day of the claim if it has none, as for a diagnosis. The specification does not say which claim date to use. The steward's program takes one date of service for each claim.
- Live birth codes less than 180 days apart are one delivery. It is dated by the earliest delivery procedure with a date of a single day on any of its claims, and otherwise by the first day of its earliest claim. A delivery after September 30 is in the last three months. The specification does not say where the date comes from, so this follows the Contraceptive Care - Postpartum Women package.
- The steward's program uses the month of the last claim with a birth code instead, so it would also exclude a September birth whose code is repeated on an October claim. The text keeps a woman whose pregnancy ended in the first nine months, and the text is followed.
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

`pnpm oq test` on this directory translates `cql/ContraceptiveCareAllWomen.cql` and runs the 60 synthetic
cases in `tests/`. See [Running measures](../../../docs/running-measures.md).

The same logic is written a second time as SQL on FHIR: views in `views/` turn FHIR resources into
tables, and the query in `sql/` returns one row per patient. `pnpm oq test-sql` on this directory runs
it over the same cases in DuckDB and in PostgreSQL.

## Known Limitations

- 285 of the 1,060 drug codes (NDC) the steward lists are left out: 265 for pills, 9 for patches, 8 for rings and 3 for injections. The rules here allow a code only when the public terminology server finds it by lookup, and it does not find these. Most are not old codes: 260 belong to a product that has another package code in the logic, and the server prints 202 as the inner pack in its description of such a package. A claim for a single ring or a single blister card of pills can carry one of them. A woman whose only contraceptive claim in the year carries such a code is not counted, so rate 1 is too low by an unknown amount. The rate 2 list is complete. The CQL file lists the codes in a closing comment. For reporting, add them back from the steward's file.
- There is no lookback. A woman who was sterilized or received an IUD or implant in an earlier year, with no related claim in this one, counts as having no method.
- A birth shown only by diagnosis is dated on the first day of its earliest claim, which can be before the delivery. A birth code repeated 180 days or more after the delivery looks like a second delivery, and after September 30 it excludes her.
- Claims cannot show whether a woman is sexually active or wants to become pregnant, so the denominator includes women who are not at risk. The steward suggests national survey data to help interpret the rate.
- A woman whose pregnancy ended early in the year and who is pregnant again in December is not excluded, because any outcome in the year ends the pregnancy in this logic.
- The steward's pregnancy list includes some codes for problems after delivery. A woman who gave birth late in the year before and has such a code in January can look still pregnant and be excluded.
- The steward's list for infecundity includes female infertility diagnoses, so women treated for infertility are excluded.
- Every Coverage record is taken as Medicaid or CHIP medical or family planning coverage. Load only that coverage. The package does not check the type of benefit.
- Drug codes must be written as 11 digits without hyphens, as on claims. Hyphenated codes do not match.
- The packaged cases use the standard HCPCS address. The https form used by CARIN Blue Button was tried separately and gave the same result.
- The steward advises against using this measure for payment and against setting a target rate.

## Provenance

Original CQL and synthetic test cases. The measure definition comes from:

- [Contraceptive Care - All Women Ages 15 to 44, measure specification](https://opa.hhs.gov/sites/default/files/2026-08/2025-CCW-Measure-Specs.pdf), 2025, retrieved 2026-12-31. OPA publishes the full specification and code sets on its public website. Both were read in full.
- [2025 Claims Code Sets](https://opa.hhs.gov/sites/default/files/2026-08/2025%20Claims%20Code%20Sets.zip), 2025, retrieved 2026-12-31
- [SAS programs for the contraceptive care measures](https://opa.hhs.gov/sites/default/files/2025-06/SAS%20programs_v5.02.zip), v5.02, retrieved 2026-12-31. Read for the steps the text leaves open. The programs were not run.

Evidence cited by the specification:

- [HHS Office of Population Affairs. Contraceptive Care Measures.](https://opa.hhs.gov/research-evaluation/title-x-services-research/contraceptive-care-measures)
- [HHS Office of Population Affairs. Interpreting rates for the contraceptive care measures.](https://opa.hhs.gov/sites/default/files/2020-07/interpreting-rates-for-contraceptive-care-measures.pdf)
