# Use of Pharmacotherapy for Opioid Use Disorder

> Draft written by AI agents from the public specification named below, and reviewed by AI agents.
> No clinician and no measure steward has reviewed it. Do not use it for reporting or for care.

## Intent

Among adults in Medicaid with opioid abuse or dependence, including in remission, the share who received at least one medication for it in the year. One rate covers any medication. Four more cover buprenorphine, oral naltrexone, injectable naltrexone and methadone.

CMS programs that list this measure: Medicaid: Health Home Core Set. CMS Measures Inventory Tool (CMIT) measure ID 00750. Steward: Substance Abuse and Mental Health Services Administration.
The steward did not write, review or endorse this package.

### Why it is measured

Medication for opioid use disorder lowers opioid use, the risk of overdose, and the spread of HIV and hepatitis C. Many people with the disorder do not get it.

### What this package computes

Computes the denominator and the five numerators for one patient from claims and enrollment records. It follows the steward's public specification. It was not compared with the 2026 Health Home Core Set manual, which CMS offers only after a license is accepted. It does not check enrollment in a health home and does not combine patients into a state or program rate. The measure has no risk adjustment.

## How the specification was read

- Claims are read as ExplanationOfBenefit resources in the shape of the CARIN Blue Button profiles, because the measure is calculated from claims and QI-Core has no profile for that type.
- The rules come from the steward's submission for the Spring 2024 cycle, the newest version that could be read without accepting a license. It covers ages 18 and over. The April 2019 manual stopped at 64.
- Age is taken on January 1 of the measurement year, as the 2019 manual says. The newer submission does not give a date.
- Enrollment must cover every day of the year with no gap, as the 2019 manual says. The newer submission does not mention enrollment, but names the CMS page that holds that manual as the measure's web page.
- The diagnosis can be in any position on any claim except a pharmacy claim, because the specification asks for an encounter. No setting is left out.
- A diagnosis counts if any day of the claim is in the year, so a hospital stay that began in December of the year before counts. A medication counts on the first day of its claim line, or of the claim if the line has no date.
- The steward lists F11.189, which ICD-10-CM does not have. The description beside it is that of F11.188, so F11.188 is used.
- The steward's drug table gives each code a group: buprenorphine, oral naltrexone, injectable naltrexone or methadone. Some rows have no group. Those are placed by the drug named in the row.
- The steward's table puts G2215 and G2216, take-home naloxone, in the buprenorphine group. Naloxone reverses an overdose and does not treat the disorder, and the steward's text names only the four medications. The package follows the published code list so that its result matches others who use that list.
- The steward's table puts G2073, a weekly bundle with naltrexone, in the oral group, and it is counted there.
- The total counts a patient once. It is not the sum of the four medication rates.

## Data needed

- Patient: birthDate
- Coverage: status, period
- ExplanationOfBenefit: status, use, type, billablePeriod
- ExplanationOfBenefit.diagnosis: diagnosis code
- ExplanationOfBenefit.item: productOrService, serviced date or period, detail.productOrService

## Terminology

The logic names codes directly and uses no value set.

## Run it

`pnpm oq test` on this directory translates `cql/PharmacotherapyForOpioidUseDisorder.cql` and runs the 51 synthetic
cases in `tests/`. See [Running measures](../../../docs/running-measures.md).

The same logic is written a second time as SQL on FHIR: views in `views/` turn FHIR resources into
tables, and the query in `sql/` returns one row per patient. `pnpm oq test-sql` on this directory runs
it over the same cases in DuckDB and in PostgreSQL.

## Known Limitations

- Patients whose only diagnosis is opioid abuse or dependence in remission are in the denominator, as the steward defines it. A stable patient in remission who takes no medication lowers the rate.
- The 2026 Health Home Core Set manual and its code lists were not read. Check this package against them before any use with that program.
- Naloxone given to take home (G2215 or G2216) meets the buprenorphine rate and the total, as the steward's code list has it. Remove those two codes from the Buprenorphine concept to count treatment only.
- The code list dates from April 2024. It has no codes for the injectable buprenorphine products billed as J0576, J0577 and J0578, or for G0533, a weekly bundle with injectable buprenorphine. Patients whose only medication is billed with those codes are missed.
- The steward lists 462 drug codes and says users must keep them current. Of these, 124 are not in the current FDA directory on the public terminology server and could not be checked, so they are left out. They are listed at the end of the CQL. The package has no drug codes sold after the steward's list was made.
- Drug codes must have 11 digits without hyphens, and diagnosis codes must have the decimal point.
- The test cases use one revenue code, one CARIN Blue Button claim subtype and the https form of the HCPCS address. The public terminology server does not hold those code systems. They were checked against the steward's code lists and the CARIN Blue Button guide. The logic itself uses no revenue code or subtype.
- Methadone counts only when a program bills for it with a HCPCS code. The steward lists no drug codes for methadone, so a methadone prescription filled at a pharmacy does not count.
- Any Coverage record is taken as Medicaid enrollment. Load only Medicaid enrollment records. Enrollment in a health home is not checked.
- Claims are counted whether or not they were paid. The specification does not say how to treat denied claims.

## Provenance

Original CQL and synthetic test cases. The measure definition comes from:

- [Use of Pharmacotherapy for Opioid Use Disorder, CBE 3400: measure submission to the Partnership for Quality Measurement](https://p4qm.org/measures/3400), Spring 2024 maintenance cycle, retrieved 2026-12-31. The page is written by the steward and gives the rules used here.
- [CBE 3400 Value Sets](https://p4qm.org/sites/default/files/2024-05/CBE%203400%20Value%20Sets_2024.04.17.xlsx), dated April 17, 2024, retrieved 2026-12-31
- [Use of Pharmacotherapy for Opioid Use Disorder (OUD) (NQF 3400): Technical Specifications and Resource Manual](https://www.medicaid.gov/sites/default/files/state-resource-center/innovation-accelerator-program/iap-downloads/functional-areas/techspecsmanual-nqf-3400.pdf), April 2019, retrieved 2026-12-31. Used only for what the newer submission does not say: the date on which age is taken and the enrollment rule.
- [Summary of Updates to the 2026 1945 Health Home Core Set](https://www.medicaid.gov/state-resource-center/medicaid-state-technical-assistance/downloads/1945-hh-change-summary-2026.pdf), 2026, retrieved 2026-12-31. Used for one change to this measure: no care setting is left out when looking for the diagnosis.

Evidence cited by the specification:

- [Leshner AI, Mancher M, editors. Medications for Opioid Use Disorder Save Lives. National Academies Press; 2019.](https://doi.org/10.17226/25310)
