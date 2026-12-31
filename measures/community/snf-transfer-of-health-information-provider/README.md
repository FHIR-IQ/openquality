# Transfer of Health Information to the Provider (SNF)

> Draft written by AI agents from the public specification named below, and reviewed by AI agents.
> No clinician and no measure steward has reviewed it. Do not use it for reporting or for care.

## Intent

The share of Medicare Part A stays in a skilled nursing facility, ended by a move to another provider, in which the facility gave that provider a current reconciled medication list. A higher rate is better.

CMS programs that list this measure: Skilled Nursing Facility Quality Reporting Program. CMS Measures Inventory Tool (CMIT) measure ID 00728. Steward: Centers for Medicare & Medicaid Services.
The steward did not write, review or endorse this package.

### Why it is measured

CMS adopted the measure because medication information that is missing or incomplete when a patient changes setting raises the risk of harm. Many patients in post-acute care take several medicines and have several chronic conditions, which makes a complete list matter more (84 FR 38755-38762).

### What this package computes

The whole measure for one resident: Type 1 stays, denominator and numerator. The specification has no exclusions and no risk adjustment. A facility's percentage over 12 months is left out.

## How the specification was read

- MDS record. One Observation (QI-Core Screening Assessment) holds one MDS record. Its code is the LOINC panel code for the MDS version, and each MDS item is a component with the item's LOINC code. This is the shape used by the nursing-home-physical-restraints-long-stay package. A QuestionnaireResponse was not used because its items carry no code in FHIR R4.
- MDS answers. A coded answer is the LOINC answer code, not the MDS digit. A dash is a component with dataAbsentReason and no value. A date item is a valueDateTime with a date only. A date without a day, such as 2026-03, counts as no date, in every date item.
- Items with a shared code. LOINC gives several MDS items one code. The codes for A0310B, A0310F, A0310H, A2000 and A2300 are also those of X0600B, X0600F, X0600H, X0700B and X0700A, which repeat what a corrected record said at first. In a comprehensive assessment, V0100B and V0100C, about the prior assessment, share the codes of A0310B and A2300. The logic takes the first component with the code, and the manual uses only the section A items. X0600, X0700 and V0100 must therefore be left out of the Observation.
- Panel codes. LOINC has one panel for the whole instrument in each MDS version and one for each item set. Either is a correct code for one record, so both are accepted, for versions 1.19.1 and 1.20.1. Swing bed item sets are included, because the manual counts swing beds. The interim payment item set is not. The panel code only finds the record; A0310 says what kind it is.
- Unit counted. The measure counts Medicare Part A stays, and one resident can have several in a year. FHIR has no resource for such a stay, so each one is counted by its Part A PPS Discharge record.
- Initial population. The specification names none. Here it is every Type 1 stay that ended in the period, whatever the destination.
- Facility. The first performer of the Observation is the facility. The manual builds stays for one resident in one facility, so records of different facilities are never joined.
- Search for stays. The logic follows section 4.1.3. It takes the newest Part A discharge or 5-day assessment, then looks only at records dated before that stay began, and so on. If records give overlapping stays in one facility, the earlier one is therefore not found.
- Order of records. They are sorted as the manual says: start date of the Medicare stay (A2400B), target date, record type, then assessment ID. Observation.issued replaces the ID, because the manual calls the processing time a slightly better field. When that is equal too, the record whose id sorts last is taken. A record without A2400B cannot be placed and is ignored.
- 5-day assessment. It is looked for in all of the resident's records, not only those dated in the target period, because the manual says a stay can start before the period. Its A2400B must equal that of the discharge record, and its target date must lie within the stay.
- One record for everything. A record can be the 5-day assessment, the Part A discharge and the OBRA discharge at once. It is treated as a Part A discharge and can be its own match. If it is dated one day after Medicare coverage ended, it falls outside the stay under the manual's matching rule, and no stay is found. The manual's example of such a record speaks only of the period it belongs to.
- End of the period. A stay is counted in the period that holds its end date (A2400C). When the resident leaves the day after coverage ends, the discharge record can be dated one day after the period, and the stay still counts, as the manual says. In the same way, a stay whose coverage ended the day before the period is left out even if the resident left on the first day.
- Death in the facility. A death record dated within the stay, with a Medicare stay since the last entry (A2400A = 1), makes it a Type 2 stay. The measure uses Type 1 stays only, so that stay is not counted.
- Destination. A2105 and A2121 are read from the Part A discharge record that ends the stay. A Part A discharge without an OBRA discharge means the resident stayed in the facility. Its item set has neither item, so that stay is not in the denominator.
- Missing answers. A dash or a missing A2121 is not a Yes, and there is no exclusion for it, so the stay stays in the denominator. A dash or a missing A2105 is not one of the eleven provider answers, so the stay is not in the denominator.
- Interrupted stays. A0310G1 is not read. A stay that resumes within three days keeps its start date, and the manual finds it by that date.
- Observation status. Only final, amended and corrected Observations are read. An inactivated MDS record is entered-in-error, and a modified record replaces the one it corrects.

## Data needed

- Patient
- Observation, one per MDS record: status, category (survey), code (MDS panel, whole instrument or item set), performer (facility), issued
- Observation.component on every record: A0310F (58108-2)
- Observation.component on assessments and discharges: A0310B (54584-8), A0310H (86525-3), A2300 assessment reference date (54593-9), A2400B start of Medicare stay (54595-4)
- Observation.component on discharge and death records: A2000 discharge date (52525-3)
- Observation.component on death records: A2400A Medicare-covered stay (54594-7)
- Observation.component on Part A discharge records: A2400C end of Medicare stay (54596-2), A2105 discharge status (55128-3), A2121 medication list given to the next provider (93182-4)
- Not in Observation.component: X0600B, X0600F, X0600H, X0700A, X0700B, V0100B and V0100C. They share LOINC codes with the section A items above

## Terminology

The logic names codes directly and uses no value set.

## Run it

`pnpm oq test` on this directory translates `cql/SNFTransferOfHealthInformationProvider.cql` and runs the 62 synthetic
cases in `tests/`. See [Running measures](../../../docs/running-measures.md).

The same logic is written a second time as SQL on FHIR: views in `views/` turn FHIR resources into
tables, and the query in `sql/` returns one row per patient. `pnpm oq test-sql` on this directory runs
it over the same cases in DuckDB and in PostgreSQL.

## Known Limitations

- No published FHIR profile for MDS records was used, and the shape of the data described above is this package's own. MDS submissions have to be converted to it first.
- An Observation that holds X0600, X0700 or V0100 components can be read with the wrong record type or date, without a warning, because they share LOINC codes with the section A items. Leave them out when converting.
- The engine used for the test cases finds a resource only if its meta.profile names the QI-Core profile, so every test resource carries one. Data without it returns no stays on an engine configured that way.
- Critical access hospitals with swing beds, and facilities that are not certified for Medicare, are outside the program. No MDS item in this logic shows that; leave their records out.
- A record coded with a panel that is not listed in the logic, such as that of a later MDS version, is ignored without a warning, and its stay disappears. On December 31, 2026, no version after 1.20.1 was found on the HL7 terminology server.
- The records must go back to the 5-day assessment of each stay, which can be in the year before. Without it the stay is not found.
- The measure reads what the facility recorded. It does not check that the list was received or that it was right. How the list was sent (A2122) is not part of the measure.

## Provenance

Original CQL and synthetic test cases. The measure definition comes from:

- [SNF QRP Measure Calculations and Reporting User's Manual](https://www.cms.gov/files/zip/snf-qm-calculationsandreporting-usersmanual-v8-0-zip.zip-1), Version 8.0, effective October 1, 2026, retrieved 2026-12-31. Table 8-6 defines the measure. Chapter 1 defines the stay types, and sections 4.1 and 4.2 the search for stays
- [SNF QRP Measure Calculations and Reporting User's Manual](https://www.cms.gov/files/document/snf-qm-calculations-and-reporting-users-manual-v70.pdf), Version 7.0, effective October 1, 2025, retrieved 2026-12-31. Read for stays that ended before October 1, 2026. Its Table 8-6 and its rules for finding stays are the same
- [LOINC panel definition, MDS version 1.20.1](https://clinicaltables.nlm.nih.gov/loinc_form_definitions?loinc_num=108256-9), As published by the National Library of Medicine, retrieved 2026-12-31. Used for the item and answer codes and for the items in each record type

Evidence cited by the specification:

- [Medicare Program; SNF PPS Final Rule for FY 2020. 84 FR 38728, August 7, 2019](https://www.federalregister.gov/documents/2019/08/07/2019-16485/medicare-program-prospective-payment-system-and-consolidated-billing-for-skilled-nursing-facilities)
