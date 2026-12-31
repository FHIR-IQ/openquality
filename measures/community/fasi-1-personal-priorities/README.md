# Identifying Personal Priorities for Functional Needs (FASI-1)

> Draft written by AI agents from the public specification named below, and reviewed by AI agents.
> No clinician and no measure steward has reviewed it. Do not use it for reporting or for care.

## Intent

Among adults in Medicaid home and community-based services whose latest functional assessment (FASI) shows a need for help, the share who named at least as many personal priorities as they have needs. Three priorities are always enough, and they need not be about the same activities as the needs.

CMS programs that list this measure: Medicaid. CMS Measures Inventory Tool (CMIT) measure ID 00969. Steward: Centers for Medicare & Medicaid Services.
The steward did not write, review or endorse this package.

### Why it is measured

A service plan should start from what matters to the person, not only from what the person cannot do. Asking for personal priorities in the same assessment that finds the needs is a first step. When CMS tested the measure in 2018, 44 percent of 675 people with a need had named enough priorities.

### What this package computes

The whole measure for one person and one reporting period: age, latest assessment, number of needs and number of priorities. The specification has no risk adjustment. Left out are the check that the person receives Medicaid home and community-based services, the drawing of a sample, and the grouping of results by type of program.

## How the specification was read

- Assessment. One Observation (QI-Core Screening Assessment) holds one FASI. Its code is the LOINC panel code for version 1.0, 1.1 or 1.2 of the form, and each form item is a component with the item's LOINC code. A QuestionnaireResponse was not used because in FHIR R4 its items carry a linkId and no code, so the logic would depend on one vendor's form.
- Finished assessments. Only final, amended and corrected Observations are read. The specification leaves out people with an incomplete assessment.
- Reporting period. The specification lets the state choose it and expects at least one calculation a year, so the package uses the calendar year. Change the measurement period to match the report you compare with.
- Latest assessment. The needs and the priorities both come from the latest assessment in the period, by Observation.effective. Earlier assessments are ignored, even when the latest one shows no need.
- Age. The specification says 18 or older without a date. Age is taken on the day of the assessment.
- Need. An activity is a need when the answer is 05, 04, 03, 02, 01 or 88. The testing form says that either the usual or the most dependent answer is enough. The two answers are about one activity, so together they are one need. The testing form supports this: it reports a highest total of 43 needs, and the form has 43 activities for a person who uses one kind of wheelchair.
- Answer 88. Version 1.1 of the form prints 90 where the specification's text has 88, for an activity not attempted because of a medical condition or safety. Both are read as LOINC answer LA26735-3, which has that meaning. The answers for refused, not applicable and environmental limits are not needs.
- Walking and wheelchair items. The specification counts them only when the form says that the person walks, or uses that kind of chair. The logic ignores walking answers when the person does not walk, and wheelchair answers when the person uses neither kind of chair. It cannot do so for the other chair when the person uses one kind; see the limitations.
- Two kinds of wheelchair. The form has separate items for a manual and a motorized chair, but LOINC gives both the same codes. For a person who uses both, the same component appears once for each chair, and each one that shows a need is counted.
- Priorities. Each text entry under self-care, mobility or household activities (GG0135, GG0180, GG0190) is one priority, and the three areas are added together. They need not be about the same activities as the needs. Priorities about living arrangements and caregiving are not counted.
- Exclusions. The specification calls its exclusions part of the denominator definition: under 18, no assessment in the period, or no need found. They are applied in the initial population and the denominator, and there is no separate exclusion.

## Data needed

- Patient: birth date
- Observation: one for each FASI, with code, status, effective date and one component for each form item
- Observation components: the usual and most dependent answers for self-care, mobility and household activities; whether the person walks and which wheelchair is used; each personal priority as text

## Terminology

The logic names codes directly and uses no value set.

## Run it

`pnpm oq test` on this directory translates `cql/FASI1PersonalPriorities.cql` and runs the 55 synthetic
cases in `tests/`. See [Running measures](../../../docs/running-measures.md).

The same logic is written a second time as SQL on FHIR: views in `views/` turn FHIR resources into
tables, and the query in `sql/` returns one row per patient. `pnpm oq test-sql` on this directory runs
it over the same cases in DuckDB and in PostgreSQL.

## Known Limitations

- The logic does not check that the person receives Medicaid home and community-based services. Run it only on people in the program being measured.
- Medicaid.gov refused automated requests, so CMS's own FASI pages were not read. The submission is from 2020. The CMS inventory record dated September 23, 2026 gives the same numerator, denominator and exclusions, but a later CMS manual, if there is one, was not compared.
- The form tells the assessor to write a note when the person has no priority in an area. The logic cannot tell such a note from a priority. Send it as a dataAbsentReason or leave the component out, not as text.
- Two priorities typed into one box count as one. Send one component for each priority.
- For a person who uses one kind of wheelchair, an answer left in the part for the other kind is counted as if it were about the chair in use, because LOINC gives both parts the same codes. This can add a need that the specification does not count, and so put a person in the denominator or raise the number of priorities required. Do not send components for a part that the form skips.
- For a person who uses both kinds of wheelchair, the count is exact when both the usual and the most dependent answers are recorded, as the form asks. If one chair has only the usual answer and the other only the most dependent one, a need can be missed.
- Observation.effective must be a date or date and time, not a period. If two assessments have the same effective value, either one may be used, so send the time as well when there are two on one day.
- Answers must carry LOINC answer codes. The two-digit codes printed on the form are not read.

## Provenance

Original CQL and synthetic test cases. The measure definition comes from:

- [CBE 3593 measure submission by CMS, with the FASI form, item list and testing form](https://p4qm.org/sites/default/files/nqf-files/3593.zip), Last updated November 23, 2020; FASI form version 1.1 (June 1, 2020), retrieved 2026-12-31
- [CBE 3593 measure record, Partnership for Quality Measurement](https://p4qm.org/measures/3593), Endorsed July 2021, next maintenance review Fall 2026, retrieved 2026-12-31

Evidence cited by the specification:

- Kim KM, Fox MH, White GW. Comparing outcomes of persons choosing consumer-directed or agency-directed personal assistance services. Journal of Rehabilitation. 2006;72(2):32-43. Cited by the submission.
- Ratti V, et al. The effectiveness of person-centered planning for people with intellectual disabilities: A systematic review. Research in Developmental Disabilities. 2016;57:63-84. Cited by the submission.
