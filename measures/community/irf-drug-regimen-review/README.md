# Drug Regimen Review Conducted with Follow-Up for Identified Issues (IRF)

> Draft written by AI agents from the public specification named below, and reviewed by AI agents.
> No clinician and no measure steward has reviewed it. Do not use it for reporting or for care.

## Intent

The share of Medicare stays in an inpatient rehabilitation facility in which the patient's medicines were reviewed at admission and each clinically significant issue, then and later in the stay, was taken to a physician and dealt with by midnight of the next day. A higher rate is better.

CMS programs that list this measure: Inpatient Rehabilitation Facility Quality Reporting Program. CMS Measures Inventory Tool (CMIT) measure ID 00225. Steward: Centers for Medicare & Medicaid Services.
The steward did not write, review or endorse this package.

### Why it is measured

CMS adopted the measure for the medication reconciliation domain of the IMPACT Act. Conflicting medication records can lead to adverse drug events, and reviewing the full list is a recognized way to reduce them (81 FR 52056).

### What this package computes

The whole measure for one patient: selection of stays, denominator and numerator. The specification has no exclusions and no risk adjustment. A facility's percentage over 12 months is left out.

## How the specification was read

- IRF-PAI record. One Observation (QI-Core Screening Assessment) holds one IRF-PAI record, which covers a whole stay with admission and discharge data. Its code is the LOINC panel code for the IRF-PAI version, and each item is a component with the item's LOINC code. This is the shape used for MDS records by the nursing-home-physical-restraints-long-stay package. A QuestionnaireResponse was not used because its items carry no code in FHIR R4.
- IRF-PAI answers. A coded answer is the LOINC answer code, not the IRF-PAI digit. An item that allows several answers, such as A1400, is one component per answer. A dash is a component with dataAbsentReason and no value. A date item is a valueDateTime with a date only. A date without a day, such as 2026-04, counts as no date. A record whose admission or discharge date has no day cannot be placed in time and is not used.
- Versions. A discharge in 2026 is recorded on IRF-PAI version 4.2 before October 1 and on version 4.4 from that date. Only the codes for the whole instrument are accepted, because one record holds both the admission and the discharge items.
- Unit counted. The measure counts stays, and one patient can have several in a year. Each stay is counted by its IRF-PAI record.
- Initial population. The specification names none. Here it is the same as the denominator.
- Payer. Facilities send the IRF-PAI for all patients, but the manual counts only stays paid by original Medicare or Medicare Advantage (A1400 A or B). One of these among several payers is enough. The payer is checked before duplicates and overlaps are, because the manual makes it part of what a stay is.
- Duplicates. Of several records with the same facility and admission date, the one with the latest discharge date counts. The manual then uses the correction number and the assessment ID. Observation.issued replaces both. When that is equal too, the record whose id sorts last is taken.
- Overlapping stays. The manual removes both stays when they overlap by more than one day, and explains this as an admission before the earlier discharge. That explanation is followed, so a stay that starts on the day the other ends is kept. Any two stays are compared, not only neighbors, and only stays discharged in the period are, because the manual selects those first.
- Facility. The first performer of the Observation is the facility.
- Missing answers. A dash or a missing N2001, N2003 or N2005 does not meet the numerator, and there is no exclusion for it. N2003 is read only when N2001 found an issue, as the specification says.
- Interrupted stays. An absence of up to three days is part of the same IRF-PAI record, so items 42 and 43 are not read.
- Observation status. Only final, amended and corrected Observations are read. An inactivated record is entered-in-error, and a corrected record replaces the one it corrects.

## Data needed

- Patient
- Observation, one per IRF-PAI record: status, category (survey), code (IRF-PAI panel), performer (facility), issued
- Observation.component: item 12 admission date (52455-3), item 40 discharge date (52525-3), A1400 payer (52556-8)
- Observation.component: N2001 drug regimen review (57255-2), N2003 medication follow-up (57281-8), N2005 medication intervention (57256-0)

## Terminology

The logic names codes directly and uses no value set.

## Run it

`pnpm oq test` on this directory translates `cql/IRFDrugRegimenReview.cql` and runs the 41 synthetic
cases in `tests/`. See [Running measures](../../../docs/running-measures.md).

The same logic is written a second time as SQL on FHIR: views in `views/` turn FHIR resources into
tables, and the query in `sql/` returns one row per patient. `pnpm oq test-sql` on this directory runs
it over the same cases in DuckDB and in PostgreSQL.

## Known Limitations

- No published FHIR profile for IRF-PAI records was used, and the shape of the data described above is this package's own. IRF-PAI submissions have to be converted to it first.
- The engine used for the test cases finds a resource only if its meta.profile names the QI-Core profile, so every test resource carries one. Data without it returns no stays on an engine configured that way.
- The admission date and the discharge date use general LOINC codes (52455-3 and 52525-3), as the LOINC panels do.
- A record coded with a panel that is not listed in the logic, such as that of a later IRF-PAI version, is ignored without a warning.
- The measure reads what the facility recorded. It does not check the review, the call to the physician or the time of either against the chart.
- CMIT 00225 covers the same measure in several post-acute programs. This package is the one for inpatient rehabilitation facilities; the others find their stays in other ways.

## Provenance

Original CQL and synthetic test cases. The measure definition comes from:

- [IRF QRP Measure Calculations and Reporting User's Manual](https://www.cms.gov/files/zip/irf-qm-calculationsandreporting-usersmanual-v8-0-zip.zip-0), Version 8.0, effective October 1, 2026, retrieved 2026-12-31. Table 7-5 and section 6.5 define the measure. Section 1.2 defines the stay and section 4.1 selects the stays
- [IRF QRP Measure Calculations and Reporting User's Manual](https://www.cms.gov/files/document/irf-qm-calculations-reporting-users-manual-v7-0.pdf), Version 7.0, effective October 1, 2025, retrieved 2026-12-31. Read for discharges before October 1, 2026. Its Table 7-5 is the same
- [IRF-PAI Version 4.4](https://www.cms.gov/files/document/irf-pai-version-4-4-effective-10-01-26.pdf), Version 4.4, effective October 1, 2026, retrieved 2026-12-31. The assessment form. Used for the payer item, which allows several answers
- [LOINC panel definition, IRF-PAI version 4.4](https://clinicaltables.nlm.nih.gov/loinc_form_definitions?loinc_num=113114-3), As published by the National Library of Medicine, retrieved 2026-12-31. Used for the item and answer codes and for the items in each record type
- [LOINC panel definition, IRF-PAI version 4.2](https://clinicaltables.nlm.nih.gov/loinc_form_definitions?loinc_num=103991-6), As published by the National Library of Medicine, retrieved 2026-12-31. Used for the item and answer codes and for the items in each record type

Evidence cited by the specification:

- [Medicare Program; IRF PPS Final Rule for FY 2017. 81 FR 52056, August 5, 2016](https://www.federalregister.gov/documents/2016/08/05/2016-18196/medicare-program-inpatient-rehabilitation-facility-prospective-payment-system-for-federal-fiscal)
