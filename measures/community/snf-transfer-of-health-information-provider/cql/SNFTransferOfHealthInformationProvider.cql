library SNFTransferOfHealthInformationProvider version '0.1.0'

// Medicare Part A stays in a skilled nursing facility that ended with a move to another
// provider, and whether that provider was given a current reconciled medication list.
// One Observation is one MDS 3.0 record; its components are the MDS items.
// Each stay is counted by its Part A PPS Discharge record.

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

// A2105, where the resident went, and its answers 02 to 12
code "A2105 Discharge status": '55128-3' from "LOINC" display 'Discharge disposition'
code "Nursing home": 'LA30345-5' from "LOINC" display 'Nursing Home (long-term care facility)'
code "Skilled nursing facility": 'LA30346-3' from "LOINC" display 'Skilled Nursing Facility (SNF, swing beds)'
code "Short-term general hospital": 'LA30347-1' from "LOINC" display 'Short-Term General Hospital (acute hospital, IPPS)'
code "Long-term care hospital": 'LA10000-0' from "LOINC" display 'Long-Term Care Hospital (LTCH)'
code "Inpatient rehabilitation facility": 'LA30348-9' from "LOINC" display 'Inpatient Rehabilitation Facility (IRF, free standing facility or unit)'
code "Inpatient psychiatric facility": 'LA30349-7' from "LOINC" display 'Inpatient Psychiatric Facility (psychiatric hospital or unit)'
code "Intermediate care facility": 'LA30350-5' from "LOINC" display 'Intermediate Care Facility (ID/DD facility)'
code "Hospice at home": 'LA30351-3' from "LOINC" display 'Hospice (home/non-institutional)'
code "Hospice in an institution": 'LA27342-7' from "LOINC" display 'Hospice (institutional facility)'
code "Critical access hospital": 'LA30261-4' from "LOINC" display 'Critical Access Hospital (CAH)'
code "Home health": 'LA27340-1' from "LOINC" display 'Home under care of organized home health service organization'

// A2121 and its answer 1
code "A2121 Medication list given to provider": '93182-4' from "LOINC" display 'Provision of current reconciled medication list to subsequent provider at discharge during assessment period [CMS Assessment]'
code "List provided": 'LA30263-0' from "LOINC" display 'Yes - Current reconciled medication list provided to the subsequent provider'

parameter "Measurement Period" Interval<DateTime>

context Patient

// ---------------------------------------------------------------- Populations

define "Initial Population":
  "Type 1 Stays" Stay
    return all Stay.dischargeRecord

define "Denominator":
  "Initial Population" DischargeRecord
    where "Is Any Of"("Coded Answer"(DischargeRecord, "A2105 Discharge status"), "Subsequent Provider Answers")

define "Numerator":
  "Denominator" DischargeRecord
    where "Coded Answer"(DischargeRecord, "A2121 Medication list given to provider") ~ "List provided"

define "Subsequent Provider Answers":
  { "Nursing home",
    "Skilled nursing facility",
    "Short-term general hospital",
    "Long-term care hospital",
    "Inpatient rehabilitation facility",
    "Inpatient psychiatric facility",
    "Intermediate care facility",
    "Hospice at home",
    "Hospice in an institution",
    "Critical access hospital",
    "Home health" }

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
define "PPS Records":
  "MDS Records" Record
    let placedOn: if Record.isPartADischarge
        and Record.isOBRADischarge
        and Record.stayEnd = Record.targetDate - 1 day then Record.stayEnd else Record.targetDate
    where ( Record.isFiveDay or Record.isPartADischarge )
      and Record.stayStart is not null
      and placedOn during "Target Period"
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

// A Type 1 stay has a Part A discharge, a 5-day assessment with the same start date,
// and no death. A stay with a death is a Type 2 stay, which this measure leaves out.
define "Type 1 Stays":
  "Newest Records" Record
    where Record.isPartADischarge
      and Record.stayEnd during "Target Period"
      and exists "Matched 5-Day Assessments"(Record.facility, Record.stayStart, Record.stayEnd)
      and not exists "Deaths Within"(Record.facility, Record.stayStart, Record.stayEnd)
    return all Tuple {
      dischargeRecord: Record.observation,
      startDate: Record.stayStart,
      endDate: Record.stayEnd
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
