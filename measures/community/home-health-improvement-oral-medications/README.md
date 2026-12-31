# Improvement in Management of Oral Medications

> Draft written by AI agents from the public specification named below, and reviewed by AI agents.
> No clinician and no measure steward has reviewed it. Do not use it for reporting or for care.

## Intent

The share of home health quality episodes, ending in a discharge from the agency, in which patients improved in their ability to take the right oral medicines at the right times between the start or resumption of care and discharge. A higher rate is better. The result here is not adjusted for risk.

CMS programs that list this measure: Home Health Quality Reporting Program, Expanded Home Health Value-Based Purchasing Model. CMS Measures Inventory Tool (CMIT) measure ID 00371. Steward: Centers for Medicare & Medicaid Services.
The steward did not write, review or endorse this package.

### Why it is measured

A medicine taken wrongly can harm the patient or fail to work. Agency staff can review the medicines, teach the patient and set up aids such as a pill organizer, so a better level at discharge is a sign that care met its goal. The specification gives no rationale; this one draws on the CMS inventory entry.

### What this package computes

The unadjusted patient-level part of the measure: quality episodes, age and payer limits, exclusions and numerator for one patient. CMS adjusts each agency's rate for risk, and that step and the agency rate are left out.

## How the specification was read

- OASIS record. One Observation (QI-Core Screening Assessment) holds one OASIS record. Its code is the LOINC panel code for the OASIS version, and each OASIS item is a component with the item's LOINC code. This is the same shape as the MDS record in the nursing-home-physical-restraints-long-stay package. A QuestionnaireResponse was not used because its items carry no code in FHIR R4.
- OASIS answers. A coded answer is the LOINC answer code (M0100 = 01 is LA6390-4), not the OASIS digit. An item that allows several answers, such as M0150, is one component per answer. A date item is a valueDateTime with a date only.
- Panel codes. LOINC has one panel for each OASIS version and one for each time point in it. Either is a correct code for one record, so both are accepted, for versions C2, D, D1, E, E1 and E2. The manual accepts episodes that started since January 1, 2017, so the older versions are needed. The panel code only finds the record; M0100 says what kind it is.
- Quality episode. Records are grouped by agency and start of care date (M0030) and sorted by effective date and then by M0100. An episode is a start (01) or resumption (03) of care whose next record in the group is a transfer (06, 07), death (08) or discharge (09). This gives the same pairs as the manual's step-by-step search: a start followed by another start is dropped, and so is an end with no start before it. Follow-up records (04, 05) are left out first.
- Effective date. It is M0030 for a start of care, M0032 for a resumption and M0906 for an end record. It is read from the items, not from Observation.effective. A record without its effective date or without M0030 cannot be placed and is ignored. A date without a day, such as 2026-06, counts as no date.
- Records with the same date and the same reason. The manual gives no rule for them. A correction replaces what it corrects, so of several records for the same agency, M0030 date, reason and effective date only the one issued last is used, for starts and ends alike. If they are issued in the same second, or have no issued time, the one whose id sorts last is used, so that the order of the data does not matter.
- Agency. The manual groups by CMS Certification Number. Here the first performer that is an organization stands for the agency: its reference contains Organization/ or its type is Organization. A clinician listed as performer is passed over. If the performer has only an identifier, the identifier value is used, for example the certification number. Records that name no organization are grouped together.
- Unit counted. The measure counts quality episodes and one patient can have several in a year. FHIR has no resource for a quality episode, so each one is counted by its end record, the Observation that also decides the reporting period.
- Payer. The measure reports only episodes paid by Medicare or Medicaid (M0150 answers 1 to 4), and one such payer among several is enough. The item is asked only at the start of care. For an episode that begins with a resumption, the answer comes from the start of care record of the same agency and M0030 date, and from the end record if there is none. With no answer anywhere, the episode is not counted.
- Age. Patients under 18 on the start or resumption date are left out, as the manual says. Age comes from Patient.birthDate, not from M0066.
- Initial population. The specification names none. Here it is every quality episode of an adult with a Medicare or Medicaid payer that ended in the reporting period.
- Codes. The LOINC code of each OASIS item and answer was taken from the panel definitions that the National Library of Medicine publishes, which are the same for versions C2 to E2, and checked on the HL7 terminology server.
- Improvement. The M2020 answer at discharge must have a lower number than the answer at the start or resumption of care. LOINC answer codes carry no order, so the logic gives each one its OASIS number. A change of one level counts, and its size does not matter.
- Ending. The denominator is episodes that end in a discharge from the agency (M0100 = 09). The outcome measures table lists transfer and death as exclusions instead. The rate is the same. Here such an episode is in the initial population and not in the denominator.
- Best level at the start. Only answer 0 at the start or resumption of care excludes. With answer 0 there is no better answer to reach.
- Nonresponsive patient. M1700 = 04, or NA in M1710 or M1720, on the start or resumption record. The discharge record is not checked, and a missing item does not exclude.
- Hospice. M2420 = 03 on the discharge record. CMS applies this exclusion to episodes that ended on or after January 1, 2023. The logic has no date test for it, so do not use it for earlier periods.
- Missing answer. If the discharge record has no M2020 answer, no improvement can be shown, and the episode stays in the denominator only. The specification has no rule for this. OASIS does not allow a dash for the item, so it should not happen in accepted records.
- Excluded and improved. An excluded episode is kept out of the numerator, even if the level is better at discharge.
- No oral medicines at the start. The manual writes this as M2020 skipped, and OASIS also has an NA answer with the same meaning. Both exclude the episode. CMS's 2013 technical document excluded both as well. Because a dash is not allowed for this item, a start record with no M2020 answer is read as skipped.
- No oral medicines at discharge. The manual excludes an episode whose discharge record says NA. The 2026 outcome measures table names only episodes that began without oral medicines. The manual is followed, because it gives the item level rule. A discharge record with no M2020 answer at all is not NA, so that episode stays in the denominator only.
- Programs. The Expanded Home Health Value-Based Purchasing Model uses the same measure in performance year 2026. How it turns the rate into points is not part of this package.

## Data needed

- Patient: birthDate
- Observation, one per OASIS record: status, category (survey), code (OASIS panel, whole instrument or time point), performer (the agency as an Organization), issued
- Observation.component on every record: M0030 start of care date (46497-4), M0100 reason for assessment (57200-8)
- Observation.component on start of care records: M0150 payment sources (57199-2)
- Observation.component on resumption of care records: M0032 resumption of care date (46498-2)
- Observation.component on transfer, death and discharge records: M0906 date (46582-3)
- Observation.component on start and resumption of care records: M2020 management of oral medications (57285-9), M1700 cognitive functioning (46589-8), M1710 when confused (58104-1), M1720 when anxious (86495-9)
- Observation.component on discharge records: M2020 management of oral medications (57285-9), M2420 discharge disposition (55128-3)

## Terminology

The logic names codes directly and uses no value set.

## Run it

`pnpm oq test` on this directory translates `cql/HomeHealthImprovementOralMedications.cql` and runs the 82 synthetic
cases in `tests/`. See [Running measures](../../../docs/running-measures.md).

The same logic is written a second time as SQL on FHIR: views in `views/` turn FHIR resources into
tables, and the query in `sql/` returns one row per patient. `pnpm oq test-sql` on this directory runs
it over the same cases in DuckDB and in PostgreSQL.

## Known Limitations

- This is the observed result, not the published one. CMS adjusts the agency rate for patient risk factors with a regression model, and none of that is here. Do not compare agencies with it.
- The measure reads the clinician's answers to M2020 at two times. It does not check them against notes, therapy records or other observations.
- Patients who get only maternity care, only personal care, homemaker or chore services, outpatient therapy without a home health plan of care, or care under a loaned employee agreement are outside the measure. No OASIS item marks them, so the logic cannot remove them. OASIS is not required for them; leave their records out.
- Single visit episodes are outside the measure too. Agencies are told not to send a discharge record for them, which leaves them without an episode here. If one is sent, the episode is counted.
- The result is one patient's episodes. The published figure is an agency's percentage over 12 months, and CMS computes it from the records it accepted.
- No published FHIR profile for OASIS records was used, and the shape of the data described above is this package's own. OASIS submissions have to be converted to it first. M0030 must be present on every record, although LOINC lists it only in the start of care panel.
- Every record of an agency must name it in the same way. If one record uses a relative reference and another a full URL or an identifier, or if only one of them names the agency, the start and the end do not match and the episode is lost without a warning.
- A record coded with a panel that is not listed in the logic, such as that of a later OASIS version, is ignored without a warning. Its episode then disappears or pairs with the wrong record.
- The engine used for the test cases finds a resource only if its meta.profile names the QI-Core profile, so every test resource carries one. Data without it returns no episodes on an engine configured that way.

## Provenance

Original CQL and synthetic test cases. The measure definition comes from:

- [Home Health Quality Reporting Program Measure Calculations and Reporting User's Manual](https://www.cms.gov/files/document/hh-qrp-qm-manual-v3-1.pdf), Version 3.1, effective January 2026, retrieved 2026-12-31. Table 7-10 defines the measure. Chapter 3 defines the quality episode and chapter 5 the episodes counted in a period. The cover says version 3.1; the page footers of the same file say 3.2
- [Home Health Outcome Measures Table](https://www.cms.gov/files/document/home-health-outcome-measures-table-2026-pdf.pdf), Updated April 1, 2026, retrieved 2026-12-31. Used to confirm the definition, and for the exclusions that apply to every OASIS measure
- [Expanded Home Health Value-Based Purchasing Model Guide](https://www.cms.gov/priorities/innovation/media/document/hhvbp-exp-model-guide), December 2026, retrieved 2026-12-31. Exhibit C-2 lists the measure for performance year 2026, with its OASIS item
- [Home Health Agency Quality Measures: Technical Documentation of OASIS-Based Patient Outcome Measures](https://www.cms.gov/files/document/oasiscoutcomemeasures50820130619pdf), Revised June 2013, retrieved 2026-12-31. Older than the current rules. Used only to see which answer CMS took as the exclusion at the start of care
- [OASIS-E2 Guidance Manual](https://www.cms.gov/files/document/final-oasis-e2-manual-04-01-2026.pdf), OASIS-E2, effective April 1, 2026, retrieved 2026-12-31. Used for the meaning and timing of M0030, M0032, M0100, M0150, M0906, M1700, M1710, M1720, M2020 and M2420
