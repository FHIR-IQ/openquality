# Timely Initiation of Care

> Draft written by AI agents from the public specification named below, and reviewed by AI agents.
> No clinician and no measure steward has reviewed it. Do not use it for reporting or for care.

## Intent

The share of home health quality episodes in which care started or resumed on the date the physician ordered. If no date was ordered, care must begin within two days of the referral, or within two days of an inpatient discharge that came after the referral. A higher rate is better.

CMS programs that list this measure: Home Health Quality Reporting Program. CMS Measures Inventory Tool (CMIT) measure ID 00719. Steward: Centers for Medicare & Medicaid Services.
The steward did not write, review or endorse this package.

### Why it is measured

Federal rules require a home health agency to make its first assessment visit within 48 hours of the referral or of the patient's return home, or on the ordered start date (42 CFR 484.55(a)(1)). The measure shows how often care begins in that time. The user's manual gives no rationale. The CMS inventory entry cites one study of delays after hospital discharge, whose findings it calls mixed (Nuccio and Richard, Home Healthc Nurse 2010;28(8):500-507).

### What this package computes

The measure for one patient: quality episodes, age and payer limits, exclusion and numerator. Of the six general exclusions that apply to every OASIS measure, only age under 18 is applied. The other five cannot be told from the OASIS items used here and are listed under the limitations. The specification applies no risk adjustment. An agency's rate is the total over its patients and is left out.

## How the specification was read

- OASIS record. One Observation (QI-Core Screening Assessment) holds one OASIS record. Its code is the LOINC panel code for the OASIS version, and each OASIS item is a component with the item's LOINC code. This is the same shape as the MDS record in the nursing-home-physical-restraints-long-stay package. A QuestionnaireResponse was not used because its items carry no code in FHIR R4.
- OASIS answers. A coded answer is the LOINC answer code (M0100 = 01 is LA6390-4), not the OASIS digit. An item that allows several answers, such as M0150, is one component per answer. A date item is a valueDateTime with a date only.
- Panel codes. LOINC has one panel for each OASIS version and one for each time point in it. Either is a correct code for one record, so both are accepted, for versions C2, D, D1, E, E1 and E2. The manual accepts episodes that started since January 1, 2017, so the older versions are needed. The panel code only finds the record; M0100 says what kind it is.
- Quality episode. Records are grouped by agency and start of care date (M0030) and sorted by effective date and then by M0100. An episode is a start (01) or resumption (03) of care whose next record in the group is a transfer (06, 07), death (08) or discharge (09). This gives the same pairs as the manual's step-by-step search: a start followed by another start is dropped, and so is an end with no start before it. Follow-up records (04, 05) are left out first.
- Effective date. It is M0030 for a start of care, M0032 for a resumption and M0906 for an end record. It is read from the items, not from Observation.effective. A record without its effective date or without M0030 cannot be placed and is ignored. A date without a day, such as 2026-06, counts as no date. That holds for M0102, M0104 and M1005 too.
- Records with the same date and the same reason. The manual gives no rule for them. The OASIS manual has an agency correct a record by sending a modified one, and does not let it change key fields that way. So when records share the agency, M0030, reason and effective date, only the one with the latest Observation.issued is used, for start and end records alike. A record without issued counts as the oldest. When the times are equal or all missing, which one is used is not defined, so send issued on every record.
- Agency. The manual groups by CMS Certification Number. Here the first performer of the Observation stands for the agency.
- Unit counted. The measure counts quality episodes and one patient can have several in a year. FHIR has no resource for a quality episode, so each one is counted by its end record, the Observation that also decides the reporting period.
- Payer. The measure reports only episodes paid by Medicare or Medicaid (M0150 answers 1 to 4), and one such payer among several is enough. The item is asked only at the start of care. For an episode that begins with a resumption, the answer comes from the start of care record of the same agency and M0030 date, and from the end record if there is none. With no answer anywhere, the episode is not counted.
- Age. The manual leaves out patients under 18 but does not say on which date age is taken. This package uses the start or resumption date, because the reason given is that OASIS data are not required for such patients, and that is settled when the episode begins. Age comes from Patient.birthDate, not from M0066.
- Initial population. The specification names none. Here it is every quality episode of an adult with a Medicare or Medicaid payer that ended in the reporting period.
- Codes. The LOINC code of each OASIS item and answer was taken from the panel definitions that the National Library of Medicine publishes, which are the same for versions C2 to E2, and checked on the HL7 terminology server.
- No ordered date. M0102 = NA is a component with dataAbsentReason not-applicable. If M0102 is missing altogether, it is not known that no date was ordered, so the referral and discharge rules do not apply and the episode stays in the denominator only.
- Unknown inpatient discharge date. M1005 = UK is a component with dataAbsentReason unknown. An M1005 that is merely missing does not exclude the episode, because the specification excludes only on UK.
- Inpatient stay. The specification says M1000 is not NA. Here one of the seven facility answers must be present, so a missing M1000 counts as no known stay.
- Two days. The specification compares dates, so two days means two calendar days. Care that began before the referral date passes, because the rule sets only a latest date. The ordered date must match exactly, and an early start fails.
- Resumption of care. When the episode begins with a resumption, M0032 replaces M0030 in the numerator, as the specification says, and in the exclusion too.

## Data needed

- Patient: birthDate
- Observation, one per OASIS record: status, category (survey), code (OASIS panel, whole instrument or time point), performer (agency), issued
- Observation.component on every record: M0030 start of care date (46497-4), M0100 reason for assessment (57200-8)
- Observation.component on start of care records: M0150 payment sources (57199-2)
- Observation.component on resumption of care records: M0032 resumption of care date (46498-2)
- Observation.component on transfer, death and discharge records: M0906 date (46582-3)
- Observation.component on start and resumption of care records: M0102 physician-ordered date (57201-6), M0104 referral date (57202-4), M1000 inpatient facilities (57204-0), M1005 inpatient discharge date (86470-2)

## Terminology

The logic names codes directly and uses no value set.

## Run it

`pnpm oq test` on this directory translates `cql/HomeHealthTimelyInitiationOfCare.cql` and runs the 74 synthetic
cases in `tests/`. See [Running measures](../../../docs/running-measures.md).

The same logic is written a second time as SQL on FHIR: views in `views/` turn FHIR resources into
tables, and the query in `sql/` returns one row per patient. `pnpm oq test-sql` on this directory runs
it over the same cases in DuckDB and in PostgreSQL.

## Known Limitations

- The measure reads dates that the agency recorded. It does not check them against orders, referrals or hospital claims.
- Patients who get only maternity care, only personal care, homemaker or chore services, outpatient therapy without a home health plan of care, or care under a loaned employee agreement are outside the measure. No OASIS item marks them, so the logic cannot remove them. OASIS is not required for them; leave their records out.
- Single visit episodes are outside the measure too. No OASIS item used here says how many visits were made, so the logic cannot remove them. Agencies are told not to send a discharge record after a single visit, and without an end record there is no episode here. But if a transfer or death record exists, or a discharge record was sent anyway, the episode is counted. Leave the records of single visit episodes out of the data.
- The result is one patient's episodes. The published figure is an agency's percentage over 12 months, and CMS computes it from the records it accepted.
- No published FHIR profile for OASIS records was used, and the shape of the data described above is this package's own. OASIS submissions have to be converted to it first. M0030 must be present on every record, although LOINC lists it only in the start of care panel.
- A record coded with a panel that is not listed in the logic, such as that of a later OASIS version, is ignored without a warning. Its episode then disappears or pairs with the wrong record.
- The engine used for the test cases finds a resource only if its meta.profile names the QI-Core profile, so every test resource carries one. Data without it returns no episodes on an engine configured that way.

## Provenance

Original CQL and synthetic test cases. The measure definition comes from:

- [Home Health Quality Reporting Program Measure Calculations and Reporting User's Manual](https://www.cms.gov/files/document/hh-qrp-qm-manual-v3-1.pdf), Version 3.1, effective January 2026, retrieved 2026-12-31. Table 7-1 defines the measure. Chapter 3 defines the quality episode and chapter 5 the episodes counted in a period. The cover says version 3.1; the page footers of the same file say 3.2
- [Home Health Process Measures Table](https://www.cms.gov/files/document/home-health-process-measures-table-2026-pdf.pdf), Updated April 1, 2026, retrieved 2026-12-31. Used for the exclusions that apply to every OASIS measure
- [OASIS-E2 Guidance Manual](https://www.cms.gov/files/document/final-oasis-e2-manual-04-01-2026.pdf), OASIS-E2, effective April 1, 2026, retrieved 2026-12-31. Used for the meaning and timing of M0030, M0032, M0100, M0102, M0104, M0150, M0906, M1000 and M1005
