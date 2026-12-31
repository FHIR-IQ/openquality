# Hospital-Onset Clostridioides difficile LabID Events (Observed Events Only)

> Draft written by AI agents from the public specification named below, and reviewed by AI agents.
> No clinician and no measure steward has reviewed it. Do not use it for reporting or for care.

## Intent

Counts positive stool tests for Clostridioides difficile toxin collected on or after the fourth day in hospital, leaving out repeats and recurrences. The reported measure divides this count by a predicted number, which is not computed here.

CMS programs that list this measure: Hospital-Acquired Condition Reduction Program. CMS Measures Inventory Tool (CMIT) measure ID 00462. Steward: Centers for Disease Control and Prevention.
The steward did not write, review or endorse this package.

### Why it is measured

The protocol says that C. difficile causes illness from simple diarrhea to toxic megacolon, and can lead to sepsis and death. Counting cases from laboratory results takes much less work than reviewing each chart, and shows where spread in the hospital needs attention.

### What this package computes

Finds the observed events in one patient's records: the numerator of the ratio, unadjusted. It does not compute the predicted number of events, the standardized infection ratio, or a hospital's score in the program. The count alone must not be reported as the measure.

## How the specification was read

- The reported measure is a standardized infection ratio. Only its numerator, the observed events, can be found in patient records. It is written as a cohort with one population, so that nobody reads a rate into it.
- The unit counted is the event, given as the laboratory result that started it. Add the counts of all patients to get the hospital's observed number.
- The place that counts is the unit the patient was in, not the class of the visit or its billing status, because the protocol says so. Units are read from Encounter.location and typed with CDC's Healthcare Service Location codes.
- Inpatient units are the ones CDC's vendor file marks as inpatient, open to hospitals and open to LabID reporting. Operating rooms and other inpatient areas without beds start the hospital stay, as the form instructions say, but an event is never placed in them. It goes to the unit the patient was assigned to before. The same holds for places a patient visits for a test or treatment, such as radiology or an endoscopy suite.
- A specimen belongs to the last unit reached by the collection time that the patient had not yet left. If that unit has no recognized type, no event is placed, because the unit could be one that must be left out. A specimen collected after the visit ended is not placed in the visit. If either time is a date only, the whole last day belongs to the visit. When a patient reached two units at the same moment, the data do not say which came later. The unit of the visit whose id sorts last is then taken, and within one visit the unit listed last, so that the result does not depend on the order of the resources.
- Hospital day 1 is the calendar day the patient first reaches an inpatient area. Emergency department and observation area time does not count. An event is hospital onset from day 4.
- Visits that overlap or follow each other with no day missed are one stay. The protocol treats a move to or from a rehabilitation or psychiatric unit as one stay, and counts a new admission only when the patient was not present on the previous calendar day. This package applies the second rule to the admission date too, so a patient discharged one day and admitted the next keeps the first admission date.
- Days are counted as CDC counts them, with the earlier collection date as day 1. A result on day 14 is a repeat and one on day 15 is not.
- Two steps remove repeats. First, a positive is not an event if the same unit had any positive in the last 14 days, and every positive restarts that count. A unit is one Location record, so a return to the same unit continues the count. Second, an event is counted only if it is incident, meaning that the patient had no event in the last 56 days in any inpatient, emergency or observation unit. Day 56 is a recurrence and day 57 is incident. CDC's vendor file states the same limit as more than 55 days between the dates.
- The second step looks back to earlier events, not to every earlier positive. The protocol uses both wordings in different places. NHSN receives only events, so it can only compare events.
- When two positives fall on the same day, NHSN treats the first one entered as first. The order of entry is not in FHIR data, so the earlier collection time is used, and then the resource id.
- A rehabilitation or psychiatric unit with its own CCN is left out of the hospital's count but still counts when looking for earlier events. FHIR has no field for this. The package reads it from a second type on the Location: 1264-1 (inpatient rehabilitation facility unit) or 1265-8 (inpatient psychiatric facility unit).
- The collection date is the specimen's collection time. If there is none, the effective time of the result is used. A date with no time is placed in the last unit of that day.
- A positive result is a stool test for toxin A, toxin B or their genes with a value or interpretation of positive or detected. The protocol lists no test codes. The LOINC codes are the toxin and toxin gene presence tests on stool in CDC NHSN's own VSAC value set, Lab Tests for Clostridioides difficile (2.16.840.1.113762.1.4.1190.62, version 20261208). The value set itself is not used, because it also holds antigen tests, plain cultures, amounts and multi-organism panels, which do not show toxin on their own.
- When one specimen has several toxin tests, the last one decides, as the protocol says. FHIR has no time of testing, so the time the result was issued is used. Tests with no time, or the same time, count as done together, and then any positive is enough.
- Results from neonatal units are ignored, and so are results for patients under 1 year old on labor, delivery and postpartum units, because the protocol does not watch babies there. The age of 1 year is this package's reading of babies.

## Data needed

- Encounter: status, period, location with its status and period (times with the hospital's own offset)
- Location: type (CDC Healthcare Service Location code)
- Specimen: type, collection time
- Observation: status, code, value, interpretation, effective time, issued, specimen (C. difficile toxin and toxin gene tests)
- Patient: birth date

## Terminology

The logic names codes directly and uses no value set.

## Run it

`pnpm oq test` on this directory translates `cql/HospitalOnsetCDifficileLabID.cql` and runs the 81 synthetic
cases in `tests/`. See [Running measures](../../../docs/running-measures.md).

The same logic is written a second time as SQL on FHIR: views in `views/` turn FHIR resources into
tables, and the query in `sql/` returns one row per patient. `pnpm oq test-sql` on this directory runs
it over the same cases in DuckDB and in PostgreSQL.

## Known Limitations

- This is not the measure's rate. It leaves out the predicted number of events, the ratio, the reliability-adjusted score and any comparison between hospitals. The predicted number comes from CDC's regression model and needs hospital data such as bed counts, medical school affiliation and community-onset rates.
- Load one hospital at a time. The package does not check which hospital a unit or a result belongs to, and events from another hospital would hide or add events.
- Every unit must have a Location record with a CDC location code. A positive collected in a unit without one gives no event, without a warning, and is not seen when looking for repeats, so a later positive may be counted. Days in such a unit do not start the hospital stay. If units are recorded as rooms or beds, point the visit at the ward instead. Coded rooms make repeats within one ward count as new events, and uncoded rooms hide events.
- Every unit in Encounter.location needs a start time. If a visit names one unit with no start, the visit's start is used. If it names several and one has no start, the visit gives no event, without a warning.
- All times must carry the hospital's own offset from UTC. Hospital days, repeat windows and the measurement period use the calendar date as written. If times are exported in UTC, evening specimens and admissions move to the next day, which adds and removes events. The hospital's time zone is not in the data, so the package cannot correct this.
- If separately certified units are not marked with 1264-1 or 1265-8, their events are counted.
- It covers acute care hospitals, which is the setting of this program. Long-term acute care hospitals, freestanding rehabilitation facilities, rehabilitation units scored on their own, and nursing homes use other rules or location codes.
- A finished visit with no end date is ignored.
- Load results and visits from at least three months before the measurement period. Without them, earlier events are not seen and repeats are counted. Set the period to the one you compare with. The test cases use calendar year 2026.
- Specimens taken only for screening do not count under the protocol. The package cannot tell them from clinical specimens, so remove them first.
- The form instructions allow a clinic specimen taken on the day of admission to be reported by the admitting unit. This package does not do that.
- The protocol accepts only unformed stool. The package does not check this, because the form of the stool is rarely coded. It relies on the laboratory to test only unformed stool.
- Positive results are missed when they are reported as an amount, as toxigenic culture, as an answer that combines antigen and toxin, as one organism in a multi-organism panel, as a test for one epidemic strain, or with a code for C. difficile DNA that does not name toxin.
- If a laboratory issues a corrected or late result, its issue time may not show the order of testing.

## Provenance

Original CQL and synthetic test cases. The measure definition comes from:

- [NHSN Patient Safety Component Manual, Chapter 12: Multidrug-Resistant Organism and Clostridioides difficile Infection (MDRO/CDI) Module](https://www.cdc.gov/nhsn/pdfs/pscmanual/12pscmdro_cdadcurrent.pdf), January 2026, retrieved 2026-12-31. Pages 12-5, 12-22 to 12-35 and Appendix 2 set the C. difficile rules.
- [The NHSN Standardized Infection Ratio (SIR): A Guide to the SIR](https://www.cdc.gov/nhsn/2022rebaseline/sir-guide.pdf), 2022 baseline, file dated July 31, 2026, retrieved 2026-12-31. Lists which events count in an acute care hospital's ratio.
- [Troubleshooting the MRSA Bacteremia and CDI LabID Event SIR](https://www.cdc.gov/nhsn/pdfs/ps-analysis-resources/mrsacdi_tips.pdf), January 2020, retrieved 2026-12-31. The January 2026 protocol links to this file for the rules on which events are counted.
- [Instructions for Completion of Laboratory-identified MDRO or CDI Event form (CDC 57.128)](https://www.cdc.gov/nhsn/forms/instr/57_128.pdf), January 2026, retrieved 2026-12-31
- [NHSN Patient Safety Component Manual, Chapter 15: CDC Locations and Descriptions](https://www.cdc.gov/nhsn/pdfs/pscmanual/15locationsdescriptions_current.pdf), January 2026, retrieved 2026-12-31
- [NHSN CDA Vendor Information Data Model (IDM)](https://www.cdc.gov/nhsn/pdfs/cda/idm-vendors-14.3.0.xlsx), Release 14.3.0, retrieved 2026-12-31. CDC's file for vendors. It gives the organism, specimen and location codes, and the program rules for onset. It also gives the rule for incident events.

Evidence cited by the specification:

- [Healthcare Infection Control Practices Advisory Committee. Management of Multidrug-Resistant Organisms in Healthcare Settings.](https://www.cdc.gov/infection-control/hcp/mdro-management/)
- Cohen AL, et al. Recommendations for metrics for multidrug-resistant organisms in healthcare settings: SHEA/HICPAC position paper. Infection Control and Hospital Epidemiology. 2008;29:901-913.
