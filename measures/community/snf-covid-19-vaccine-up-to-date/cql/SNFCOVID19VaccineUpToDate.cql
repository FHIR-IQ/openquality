library SNFCOVID19VaccineUpToDate version '0.1.0'

// Medicare Part A stays in a skilled nursing facility, and whether the resident was
// recorded as up to date with COVID-19 vaccination. One Observation is one MDS 3.0
// record; its components are the MDS items. The "Measurement Period" is one quarter.
// Each stay is counted by the record that answers for it: the Part A PPS Discharge, or
// the 5-day assessment when the resident died in the facility.

using QICore version '6.0.0'

include FHIRHelpers version '4.4.000' called FHIRHelpers

codesystem "LOINC": 'http://loinc.org'

// MDS record. A sender can code it with the panel for the whole instrument or with the
// panel for the record's item set. The interim payment set is left out: it is never a
// 5-day assessment, a discharge or a death record.
code "MDS 3.0 RAI v1.20.1": '108256-9' from "LOINC" display 'Minimum Data Set (MDS) - version 3.0 - Resident Assessment Instrument (RAI) version 1.20.1 during assessment period [CMS Assessment]'
code "MDS 3.0 v1.20.1 NC": '108255-1' from "LOINC" display 'MDS v3.0 - RAI v1.20.1 - Nursing home comprehensive (NC) item set during assessment period [CMS Assessment]'
code "MDS 3.0 v1.20.1 NQ": '108258-5' from "LOINC" display 'MDS v3.0 - RAI v1.20.1- Nursing home quarterly (NQ) item set during assessment period [CMS Assessment]'
code "MDS 3.0 v1.20.1 NP": '108263-5' from "LOINC" display 'MDS v3.0 - RAI v1.20.1 - Nursing home PPS (NP) item set during assessment period [CMS Assessment]'
code "MDS 3.0 v1.20.1 ND": '108257-7' from "LOINC" display 'MDS v3.0 - RAI v1.20.1 - Nursing home discharge (ND) item set during assessment period [CMS Assessment]'
code "MDS 3.0 v1.20.1 NPE": '108262-7' from "LOINC" display 'MDS v3.0 - RAI v1.20.1 - Nursing home part A PPS discharge (NPE) item set during assessment period [CMS Assessment]'
code "MDS 3.0 v1.20.1 SP": '108264-3' from "LOINC" display 'MDS v3.0 - RAI v1.20.1 - Swing bed PPS (SP) item set during assessment period [CMS Assessment]'
code "MDS 3.0 v1.20.1 SD": '108259-3' from "LOINC" display 'MDS v3.0 - RAI v1.20.1 - Swing Bed discharge (SD) item set during assessment period [CMS Assessment]'
code "MDS 3.0 v1.20.1 NT/ST": '108261-9' from "LOINC" display 'MDS v3.0 - RAI v1.20.1 - Nursing home and Swing bed tracking (NT ST) item set during assessment period [CMS Assessment]'
code "MDS 3.0 RAI v1.19.1": '103563-3' from "LOINC" display 'Minimum Data Set (MDS) - version 3.0 - Resident Assessment Instrument (RAI) version 1.19.1 [CMS Assessment]'
code "MDS 3.0 v1.19.1 NC": '103564-1' from "LOINC" display 'MDS v3.0 - RAI v1.19.1 - Nursing home comprehensive (NC) item set during assessment period [CMS Assessment]'
code "MDS 3.0 v1.19.1 NQ": '104554-1' from "LOINC" display 'MDS v3.0 - RAI v1.19.1 - Nursing home quarterly (NQ) item set during assessment period [CMS Assessment]'
code "MDS 3.0 v1.19.1 NP": '104552-5' from "LOINC" display 'MDS v3.0 - RAI v1.19.1 - Nursing home PPS (NP) item set during assessment period [CMS Assessment]'
code "MDS 3.0 v1.19.1 ND": '104606-9' from "LOINC" display 'MDS v3.0 - RAI v1.19.1 - Nursing home discharge (ND) item set during assessment period [CMS Assessment]'
code "MDS 3.0 v1.19.1 NPE": '105201-8' from "LOINC" display 'MDS v3.0 - RAI v1.19.1 - Nursing home part A PPS discharge (NPE) item set during assessment period [CMS Assessment]'
code "MDS 3.0 v1.19.1 SP": '104609-3' from "LOINC" display 'MDS v3.0 - RAI v1.19.1 - Swing bed PPS (SP) item set during assessment period [CMS Assessment]'
code "MDS 3.0 v1.19.1 SD": '104607-7' from "LOINC" display 'MDS v3.0 - RAI v1.19.1 - Swing Bed discharge (SD) item set during assessment period [CMS Assessment]'
code "MDS 3.0 v1.19.1 NT/ST": '105008-7' from "LOINC" display 'MDS v3.0 - RAI v1.19.1 - Nursing home and Swing bed tracking (NT ST) item set during assessment period [CMS Assessment]'

// MDS items that place a record in time, say what kind it is and name the Part A stay
code "A0310B PPS assessment": '54584-8' from "LOINC" display 'PPS Assessment during assessment period [CMS Assessment]'
code "A0310F Entry/discharge reporting": '58108-2' from "LOINC" display 'Entry/discharge reporting during assessment period [CMS Assessment]'
code "A0310H Part A PPS discharge": '86525-3' from "LOINC" display 'SNF Part A PPS discharge assessment during assessment period [CMS Assessment]'
code "A2000 Discharge date": '52525-3' from "LOINC" display 'Discharge date'
code "A2300 Assessment reference date": '54593-9' from "LOINC" display 'Assessment reference date - observation end date during assessment period [CMS Assessment]'
code "A2400A Medicare-covered stay": '54594-7' from "LOINC" display 'Medicare-covered stay since the most recent entry during assessment period [CMS Assessment]'
code "A2400B Start of Medicare stay": '54595-4' from "LOINC" display 'Start date of most recent Medicare stay during assessment period [CMS Assessment]'
code "A2400C End of Medicare stay": '54596-2' from "LOINC" display 'End date of most recent Medicare stay during assessment period [CMS Assessment]'

// A0310B answer 01
code "PPS 5-day": 'LA10894-6' from "LOINC" display '5-day scheduled assessment'

// A0310F answers 10, 11, 12 and 99
code "Discharge, return not anticipated": 'LA12628-6' from "LOINC" display 'Discharge assessment - return not anticipated'
code "Discharge, return anticipated": 'LA12629-4' from "LOINC" display 'Discharge assessment - return anticipated'
code "Death in facility": 'LA12630-2' from "LOINC" display 'Death in facility tracking record'
code "Not an entry or discharge record": 'LA9-3' from "LOINC" display 'None of the above'

// Answer 1 to A0310H and A2400A
code "Yes": 'LA33-6' from "LOINC" display 'Yes'

// O0350 and its answer 1. LOINC codes both differently in each MDS version.
code "O0350 Up to date v1.20.1": '103568-2' from "LOINC" display 'MDS v3.0 - RAI v1.19.1 - COVID-19 Vaccine [CMS Assessment]'
code "O0350 Up to date v1.19.1": '103569-0' from "LOINC" display 'MDS v3.0 - RAI v1.19.1 - Is the resident\'s COVID-19 vaccination up to date? [CMS Assessment]'
code "Patient is up to date": 'LA33894-9' from "LOINC" display 'Yes, patient is up to date'
code "Resident is up to date": 'LA34102-6' from "LOINC" display 'Yes, resident is up to date'

parameter "Measurement Period" Interval<DateTime>

context Patient

// ---------------------------------------------------------------- Populations

define "Initial Population":
  "Part A Stays" Stay
    return all Stay.answeringRecord

define "Denominator":
  "Initial Population"

define "Numerator":
  "Denominator" Record
    where "Coded Answer"(Record, "O0350 Up to date v1.20.1") ~ "Patient is up to date"
      or "Coded Answer"(Record, "O0350 Up to date v1.19.1") ~ "Resident is up to date"

// ------------------------------------------------------------- 1. MDS records

define "Target Period":
  Interval[date from start of "Measurement Period", date from end of "Measurement Period"]

define "MDS Record Codes":
  { "MDS 3.0 RAI v1.20.1",
    "MDS 3.0 v1.20.1 NC",
    "MDS 3.0 v1.20.1 NQ",
    "MDS 3.0 v1.20.1 NP",
    "MDS 3.0 v1.20.1 ND",
    "MDS 3.0 v1.20.1 NPE",
    "MDS 3.0 v1.20.1 SP",
    "MDS 3.0 v1.20.1 SD",
    "MDS 3.0 v1.20.1 NT/ST",
    "MDS 3.0 RAI v1.19.1",
    "MDS 3.0 v1.19.1 NC",
    "MDS 3.0 v1.19.1 NQ",
    "MDS 3.0 v1.19.1 NP",
    "MDS 3.0 v1.19.1 ND",
    "MDS 3.0 v1.19.1 NPE",
    "MDS 3.0 v1.19.1 SP",
    "MDS 3.0 v1.19.1 SD",
    "MDS 3.0 v1.19.1 NT/ST" }

define "MDS Observations":
  [ObservationScreeningAssessment: "MDS Record Codes"] Record
    where Record.status in { 'final', 'amended', 'corrected' }

// targetDate: discharge date (A2000) on a discharge or death record, assessment
// reference date (A2300) on the rest. Entry records are not used and drop out.
define "MDS Records":
  "MDS Observations" Observation
    let tracking: "Coded Answer"(Observation, "A0310F Entry/discharge reporting"),
      isOBRADischarge: "Is Any Of"(tracking, { "Discharge, return not anticipated", "Discharge, return anticipated" }),
      isDeath: Coalesce(tracking ~ "Death in facility", false),
      isFiveDay: Coalesce("Coded Answer"(Observation, "A0310B PPS assessment") ~ "PPS 5-day", false),
      isPartADischarge: Coalesce("Coded Answer"(Observation, "A0310H Part A PPS discharge") ~ "Yes", false),
      targetDate: case
        when isOBRADischarge or isDeath then "Date Answer"(Observation, "A2000 Discharge date")
        when tracking ~ "Not an entry or discharge record" then "Date Answer"(Observation, "A2300 Assessment reference date")
        else null
      end
    where targetDate is not null
    return all Tuple {
      observation: Observation,
      facility: Coalesce(First(Observation.performer.reference), ''),
      targetDate: targetDate,
      stayStart: "Date Answer"(Observation, "A2400B Start of Medicare stay"),
      stayEnd: "Date Answer"(Observation, "A2400C End of Medicare stay"),
      isOBRADischarge: isOBRADischarge,
      isDeathInMedicareStay: isDeath
        and Coalesce("Coded Answer"(Observation, "A2400A Medicare-covered stay") ~ "Yes", false),
      isFiveDay: isFiveDay,
      isPartADischarge: isPartADischarge,
      typeRank: case
        when isFiveDay then 2
        when isPartADischarge then 3
        when isDeath then 4
        else 1
      end,
      issuedSecond: Coalesce(difference in seconds between @2000-01-01T00:00:00.0Z and Observation.issued, minimum Integer),
      recordId: Observation.id
    }

// ------------------------------------------------- 2. Medicare Part A stays

// 5-day assessments and Part A discharges that can close a stay in the target period,
// newest first. A Part A discharge combined with an OBRA discharge can be dated one day
// after the stay ends. Its place is then the last day of the stay, not the target date.
// An assessment before the period is kept when the resident died in the period, unless a
// Part A discharge had already closed that stay before the period.
define "PPS Records":
  "MDS Records" Record
    let placedOn: if Record.isPartADischarge
        and Record.isOBRADischarge
        and Record.stayEnd = Record.targetDate - 1 day then Record.stayEnd else Record.targetDate
    where ( Record.isFiveDay or Record.isPartADischarge )
      and Record.stayStart is not null
      and ( placedOn during "Target Period"
          or ( placedOn before start of "Target Period"
              and Record.isFiveDay
              and exists "Later Deaths"(Record.facility, Record.stayStart, Record.targetDate)
              and not exists "Discharges Before Period"(Record.facility, Record.stayStart)
          )
      )
    return all Tuple {
      observation: Record.observation,
      facility: Record.facility,
      placedOn: placedOn,
      targetDate: Record.targetDate,
      stayStart: Record.stayStart,
      stayEnd: Record.stayEnd,
      isPartADischarge: Record.isPartADischarge,
      typeRank: Record.typeRank,
      issuedSecond: Record.issuedSecond,
      recordId: Record.recordId
    }
    // Whole numbers only. Some engines do not see two equal dates as a tie.
    sort by (difference in days between stayStart and @2100-01-01), (difference in days between targetDate and @2100-01-01), (-typeRank), (-issuedSecond), recordId desc

// The manual searches back in time: take the newest record, then look only at records
// dated before that record's stay began, and so on. Each facility is searched separately.
define "Newest Record Positions":
  ( "Positions"(Count("PPS Records")) ) Position
    aggregate all Selected starting ( List<Integer>{ } ):
      if exists ( ( Selected ) Newer
          where "PPS Records"[Newer].facility = "PPS Records"[Position].facility
            and "PPS Records"[Position].placedOn on or after "PPS Records"[Newer].stayStart
      ) then Selected
        else flatten { Selected, { Position } }

define "Newest Records":
  ( "Newest Record Positions" ) Position
    return all "PPS Records"[Position]

define "Part A Stays":
  ( "Stays With Discharge" union "Stays Ended By Death" ) Stay
    where Stay.endDate during "Target Period"

// The newest record is a Part A discharge. Without a 5-day assessment that has the same
// start date there is no stay to report. A death within the stay makes it a Type 2 stay.
define "Stays With Discharge":
  "Newest Records" Record
    let fiveDay: First("Matched 5-Day Assessments"(Record.facility, Record.stayStart, Record.stayEnd)),
      death: First("Deaths Within"(Record.facility, Record.stayStart, Record.stayEnd))
    where Record.isPartADischarge
      and fiveDay is not null
    return all Tuple {
      answeringRecord: if death is null then Record.observation else fiveDay.observation,
      endDate: if death is null then Record.stayEnd else death.targetDate
    }

// The newest record is a 5-day assessment. Only a death that ended the Medicare stay
// makes this a stay to report, always of Type 2.
define "Stays Ended By Death":
  "Newest Records" Record
    let death: First("Later Deaths"(Record.facility, Record.stayStart, Record.targetDate))
    where not Record.isPartADischarge
      and death is not null
      and ( death.stayEnd is null or death.stayEnd on or after death.targetDate )
    return all Tuple {
      answeringRecord: Record.observation,
      endDate: death.targetDate
    }

// ------------------------------------------------------------------ Functions

define function "Coded Answer"(record ObservationScreeningAssessment, item Code):
  First(record.component Component
      where Component.code ~ item
      return all Component.value as Concept
  )

// A date without a day, such as 2026-11, cannot place a record in time, so it counts as no date.
define function "Date Answer"(record ObservationScreeningAssessment, item Code):
  "Date With Day"(date from First(record.component Component
      where Component.code ~ item
      return all Component.value as DateTime
  ))

define function "Date With Day"(value Date):
  if day from value is null then null else value

define function "Is Any Of"(answer Concept, choices List<Code>):
  answer is not null
    and exists ( (choices) Allowed where answer ~ Allowed )

// 0, 1, ... size - 1
define function "Positions"(size Integer):
  if size < 1 then List<Integer>{ }
    else ( expand { Interval[0, size - 1] } ) Unit
      return all start of Unit

// The 5-day assessment of a stay that starts and ends on the given dates
define function "Matched 5-Day Assessments"(facility String, stayStart Date, stayEnd Date):
  "MDS Records" Record
    where Record.isFiveDay
      and Record.facility = facility
      and Record.stayStart = stayStart
      and Record.targetDate on or after stayStart
      and Record.targetDate on or before stayEnd
    // Newest first
    sort by (difference in days between targetDate and @2100-01-01), (-issuedSecond), recordId desc

// Deaths during a Medicare stay, between the given dates
define function "Deaths Within"(facility String, stayStart Date, stayEnd Date):
  "MDS Records" Record
    where Record.isDeathInMedicareStay
      and Record.facility = facility
      and Record.targetDate on or after stayStart
      and Record.targetDate on or before stayEnd
    // Newest first
    sort by (difference in days between targetDate and @2100-01-01), (-issuedSecond), recordId desc

// Deaths during the Medicare stay that starts on the given date, after a 5-day assessment
// and no later than the end of the target period
define function "Later Deaths"(facility String, stayStart Date, assessmentDate Date):
  "MDS Records" Record
    where Record.isDeathInMedicareStay
      and Record.facility = facility
      and Record.stayStart = stayStart
      and Record.targetDate on or after assessmentDate
      and Record.targetDate during "Target Period"
    // Newest first
    sort by (difference in days between targetDate and @2100-01-01), (-issuedSecond), recordId desc

// Part A discharges that closed the stay with the given start date before the target period.
// The target date stands in for a stay end date that is missing.
define function "Discharges Before Period"(facility String, stayStart Date):
  "MDS Records" Record
    where Record.isPartADischarge
      and Record.facility = facility
      and Record.stayStart = stayStart
      and Coalesce(Record.stayEnd, Record.targetDate) before start of "Target Period"
