# PreventableReadmission

> Draft written by AI agents from the public specifications named below, and reviewed by AI agents.
> No clinician and no measure steward has reviewed it. Do not use it for reporting or for care.

## Intent

Shared CQL for the CMS measures of potentially preventable hospital care in post-acute care: readmission after inpatient
rehabilitation, readmission during inpatient rehabilitation, and hospital care during home health care. It decides whether a
hospital stay was preventable and whether it was planned, and it builds the rehabilitation stays.

It reads `ExplanationOfBenefit` and `Coverage` in the shape of the [CARIN Blue Button](http://hl7.org/fhir/us/carin-bb/) profiles.

## What it decides

- **`Had Preventable Admission`** is true when a short-term, critical access or long-term care hospital stay begins in a window,
  has a preventable principal diagnosis and is not planned. Any stay in the window can count, not only the first.
- **`Is Preventable`** reads the principal diagnosis. Stomach and bowel illness counts only with dehydration as a secondary
  diagnosis, and acute bronchitis only with chronic lung disease.
- **`Is Planned`** applies the CMS Planned Readmission Algorithm version 4.0 with the additions for post-acute care. Procedures
  come from every claim of the stay, and the principal diagnosis from the claim that ends it. Its `edition` is `'rehabilitation'`
  or `'home-health'`, because CMS lists a few procedures for only one of them.
- **`Last Claim Of Each Stay`** joins the claims of one facility with the same admission date into one stay.
- **`Rehabilitation Stays`** are stays in rehabilitation hospitals and units, by CMS certification number.
- **`Is Eligible Rehabilitation Stay`** has the exclusions that both rehabilitation measures share.
- **`Was In Fee-For-Service Part A Until Death`** needs Part A for every day of a window and no Medicare Advantage in it.

## The code lists

Each list is a text of the shortest beginnings of codes that select the published codes. `Is Listed` in PlannedReadmission reads
it. After the CQL was written, a script read each list from it and compared the codes it selects with the CMS files. They matched,
with one exception. Seven codes that are no longer valid are acute here and are in no CMS category map: A04.7, and S06.347, S06.357
and S06.367 with D or S at the end.

| List | Codes |
|---|---|
| Preventable during the stay | 9,234 |
| Preventable after discharge | 611 |
| Cancer | 1,555 |
| Surgical procedures | 44,513 |
| Always planned procedures | 168 |
| Always planned diagnoses | 173 |
| Potentially planned procedures | 53,219 |
| Acute diagnoses | 20,255 |

The last four rows are the totals after the lists here are joined with those of PlannedReadmission. They are the 2026 lists for
home health, with codes that were retired before 2026 added back from older CMS files.

The `rehabilitation` edition follows table 2 of the 2023 rehabilitation workbook and the CMS hospital list for 2024 reporting. It
differs from the home health lists in three short lists:

- 9 procedures are potentially planned only for rehabilitation (027R0ZZ, and X2C with 3T7 at the end).
- 15 procedures are potentially planned only for home health (12 that begin with 06LY7 or 06LY8, and 0JH63YZ, 0JH73YZ and 0JH83YZ).
- 7 delivery procedures (10D00 and 10D07) are always planned only for home health.

A script compared the rehabilitation edition with those files for codes that were valid from fiscal year 2021 to 2023. The procedure
lists matched. The diagnosis lists matched for every diagnosis that is preventable for rehabilitation. They differ for others, such
as pregnancy and COVID-19, where the result does not depend on them.

## Known Limitations

- Risk adjustment is not here.
- A facility is recognized only by its CMS certification number.
- The preventable diagnoses are those of the 2023 workbook for rehabilitation. The 2026 home health list has 20 more codes and one
  more condition. The home health measure package holds those itself.
- Four surgical procedures ended on 2021-10-01 (X2C0361, X2C1361, X2C2361 and X2C3361). They are kept for hospital stays before that day.
  The terminology server no longer knows them, so no test case uses them.
- CMS gives several lists as clinical categories. They were expanded with the CMS 2026 category maps. CMS may expand them differently.
- Discharge status codes belong to the National Uniform Billing Committee. Only code values are used.

## Provenance

Original CQL. The rules and code lists come from CMS files retrieved 2026-12-31.

- [Inpatient Rehabilitation Facility Claims-Based Measures Specifications Manual](https://www.cms.gov/files/document/1-irf-qrp-claims-based-measures-specifications-manual.pdf), December 2023
- [Supplemental codes for that manual](https://www.cms.gov/files/zip/irf-qrp-claims-based-measures-supplemental-files.zip), 2023, tables 1 to 4
- [2024 hospital-wide readmission files](https://qualitynet.cms.gov/inpatient/measures/readmission/resources), with the planned admission lists and the map from AHRQ categories for that year
- [Home health measure code lists for calendar year 2026](https://www.cms.gov/files/zip/hh-ppr-dtc-pph-ffs-only-code-lists-cy2026-zip.zip)
- [Supplementary code lists of the skilled nursing within-stay readmission measure](https://www.cms.gov/files/document/supplementary-code-lists-snf-within-stay-potentially-preventable-readmission-measure.xlsx)
- [2026 map from AHRQ categories to ICD-10 codes](https://qualitynet.cms.gov/files/6a0dd165b58870567d26e47e?filename=2026_CCStoICD10_Mappings.xlsx)
- [CMS State Operations Manual, chapter 2](https://www.cms.gov/Regulations-and-Guidance/Guidance/Manuals/downloads/som107c02.pdf), for the certification number ranges and state codes
