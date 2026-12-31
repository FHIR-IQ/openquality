library NursingHomeNewAntipsychoticShortStay version '0.1.0'

// Short-stay nursing home residents who received an antipsychotic after their initial assessment
// but not on it, from MDS 3.0 assessments.
// One Observation is one MDS record; its components are the MDS items.
// The "Measurement Period" is the target period, six months.
//
// Sections 1 to 3 follow NursingHomePhysicalRestraintsLongStay: they build
// the resident's records, stays and latest episode. The later sections are this measure.

using QICore version '6.0.0'

include FHIRHelpers version '4.4.000' called FHIRHelpers

codesystem "LOINC": 'http://loinc.org'

// MDS record. A sender can code it with the panel for the whole instrument or with
// the panel for the record's item set, so both are listed for every version.
// Whole instrument
code "MDS 3.0 RAI v1.20.1": '108256-9' from "LOINC" display 'Minimum Data Set (MDS) - version 3.0 - Resident Assessment Instrument (RAI) version 1.20.1 during assessment period [CMS Assessment]'
code "MDS 3.0 RAI v1.19.1": '103563-3' from "LOINC" display 'Minimum Data Set (MDS) - version 3.0 - Resident Assessment Instrument (RAI) version 1.19.1 [CMS Assessment]'
code "MDS 3.0 RAI v1.18.11": '101104-8' from "LOINC" display 'Minimum Data Set (MDS) - version 3.0 - Resident Assessment Instrument (RAI) version 1.18.11 during assessment period [CMS Assessment]'
code "MDS 3.0 RAI v1.17": '90472-2' from "LOINC" display 'Deprecated Minimum Data Set (MDS) - version 3.0 - Resident Assessment Instrument (RAI) version 1.17.1, 1.17.2 during assessment period [CMS Assessment]'
code "MDS 3.0 RAI v1.16.1": '88956-8' from "LOINC" display 'Deprecated Minimum Data Set (MDS) - version 3.0 - Resident Assessment Instrument (RAI) version 1.16.1 [CMS Assessment]'
code "MDS 3.0 RAI v1.15.1": '88278-7' from "LOINC" display 'Deprecated Minimum Data Set (MDS) - version 3.0 - Resident Assessment Instrument (RAI) version 1.15.1 [CMS Assessment]'
code "MDS 3.0 RAI v1.14.1": '86521-2' from "LOINC" display 'Deprecated Minimum Data Set (MDS) - version 3.0 - Resident Assessment and Care Screening (RAI) version 1.14.1 [CMS Assessment]'
code "MDS 3.0 earlier versions": '54580-6' from "LOINC" display 'Deprecated Minimum Data Set - version 3.0'

// Item sets of version 1.20.1
code "MDS 3.0 v1.20.1 NC": '108255-1' from "LOINC" display 'MDS v3.0 - RAI v1.20.1 - Nursing home comprehensive (NC) item set during assessment period [CMS Assessment]'
code "MDS 3.0 v1.20.1 NQ": '108258-5' from "LOINC" display 'MDS v3.0 - RAI v1.20.1- Nursing home quarterly (NQ) item set during assessment period [CMS Assessment]'
code "MDS 3.0 v1.20.1 NP": '108263-5' from "LOINC" display 'MDS v3.0 - RAI v1.20.1 - Nursing home PPS (NP) item set during assessment period [CMS Assessment]'
code "MDS 3.0 v1.20.1 ND": '108257-7' from "LOINC" display 'MDS v3.0 - RAI v1.20.1 - Nursing home discharge (ND) item set during assessment period [CMS Assessment]'
code "MDS 3.0 v1.20.1 NT/ST": '108261-9' from "LOINC" display 'MDS v3.0 - RAI v1.20.1 - Nursing home and Swing bed tracking (NT ST) item set during assessment period [CMS Assessment]'
code "MDS 3.0 v1.20.1 NPE": '108262-7' from "LOINC" display 'MDS v3.0 - RAI v1.20.1 - Nursing home part A PPS discharge (NPE) item set during assessment period [CMS Assessment]'
code "MDS 3.0 v1.20.1 IPA": '108260-1' from "LOINC" display 'MDS v3.0 - RAI v1.20.1- Interim Payment Assessment (IPA) item set during assessment period [CMS Assessment]'

// Item sets of version 1.19.1
code "MDS 3.0 v1.19.1 NC": '103564-1' from "LOINC" display 'MDS v3.0 - RAI v1.19.1 - Nursing home comprehensive (NC) item set during assessment period [CMS Assessment]'
code "MDS 3.0 v1.19.1 NQ": '104554-1' from "LOINC" display 'MDS v3.0 - RAI v1.19.1 - Nursing home quarterly (NQ) item set during assessment period [CMS Assessment]'
code "MDS 3.0 v1.19.1 NP": '104552-5' from "LOINC" display 'MDS v3.0 - RAI v1.19.1 - Nursing home PPS (NP) item set during assessment period [CMS Assessment]'
code "MDS 3.0 v1.19.1 ND": '104606-9' from "LOINC" display 'MDS v3.0 - RAI v1.19.1 - Nursing home discharge (ND) item set during assessment period [CMS Assessment]'
code "MDS 3.0 v1.19.1 NT/ST": '105008-7' from "LOINC" display 'MDS v3.0 - RAI v1.19.1 - Nursing home and Swing bed tracking (NT ST) item set during assessment period [CMS Assessment]'
code "MDS 3.0 v1.19.1 NPE": '105201-8' from "LOINC" display 'MDS v3.0 - RAI v1.19.1 - Nursing home part A PPS discharge (NPE) item set during assessment period [CMS Assessment]'
code "MDS 3.0 v1.19.1 IPA": '104608-5' from "LOINC" display 'MDS v3.0 - RAI v1.19.1 - Interim Payment Assessment (IPA) item set during assessment period [CMS Assessment]'

// Item sets of version 1.18.11
code "MDS 3.0 v1.18.11 NC": '101105-5' from "LOINC" display 'MDS v3.0 - RAI v1.18.11 - Nursing home comprehensive (NC) item set during assessment period [CMS Assessment]'
code "MDS 3.0 v1.18.11 NQ": '101106-3' from "LOINC" display 'MDS v3.0 - RAI v1.18.11 - Nursing home quarterly (NQ) item set during assessment period [CMS Assessment]'
code "MDS 3.0 v1.18.11 NP": '101110-5' from "LOINC" display 'MDS v3.0 - RAI v1.18.11 - Nursing home PPS (NP) item set during assessment period [CMS Assessment]'
code "MDS 3.0 v1.18.11 ND": '101107-1' from "LOINC" display 'MDS v3.0 - RAI v1.18.11 - Nursing home discharge (ND) item set during assessment period [CMS Assessment]'
code "MDS 3.0 v1.18.11 NT/ST": '101108-9' from "LOINC" display 'MDS v3.0 - RAI v1.18.11 - Nursing home and Swing bed tracking (NT and ST) item set [CMS Assessment]'
code "MDS 3.0 v1.18.11 NPE": '101109-7' from "LOINC" display 'MDS v3.0 - RAI v1.18.11 - Nursing home part A PPS discharge (NPE) item set during assessment period [CMS Assessment]'
code "MDS 3.0 v1.18.11 IPA": '101111-3' from "LOINC" display 'MDS v3.0 - RAI v1.18.11 - Interim Payment Assessment (IPA) item set during assessment period [CMS Assessment]'

// Item sets of version 1.17
code "MDS 3.0 v1.17 NC": '90473-0' from "LOINC" display 'Deprecated MDS v3.0 - RAI v1.17.1, 1.17.2 - Nursing home comprehensive (NC) item set during assessment period [CMS Assessment]'
code "MDS 3.0 v1.17 NQ": '90475-5' from "LOINC" display 'Deprecated MDS v3.0 - RAI v1.17.1, 1.17.2 - Nursing home quarterly (NQ) item set during assessment period [CMS Assessment]'
code "MDS 3.0 v1.17 NP": '90474-8' from "LOINC" display 'Deprecated MDS v3.0 - RAI v1.17.1, 1.17.2 - Nursing home PPS (NP) item set during assessment period [CMS Assessment]'
code "MDS 3.0 v1.17 ND": '90477-1' from "LOINC" display 'Deprecated MDS v3.0 - RAI v1.17.1, 1.17.2 - Nursing home discharge (ND) item set during assessment period [CMS Assessment]'
code "MDS 3.0 v1.17 NT/ST": '90479-7' from "LOINC" display 'Deprecated MDS v3.0 - RAI v1.17.1, 1.17.2 - Nursing home and Swing bed tracking (NT and ST) item set during assessment period [CMS Assessment]'
code "MDS 3.0 v1.17 NPE": '90478-9' from "LOINC" display 'Deprecated MDS v3.0 - RAI v1.17.1, 1.17.2 - Nursing home part A PPS discharge (NPE) item set during assessment period [CMS Assessment]'
code "MDS 3.0 v1.17 IPA": '90480-5' from "LOINC" display 'Deprecated MDS v3.0 - RAI v1.17.1, 1.17.2 - Interim Payment Assessment (IPA) item set during assessment period [CMS Assessment]'
code "MDS 3.0 v1.17 OSA": '90481-3' from "LOINC" display 'Deprecated MDS v3.0 - RAI v1.17.1, 1.17.2 - Optional State Assessment (OSA) item set during assessment period [CMS Assessment]'

// Item sets of version 1.16.1
code "MDS 3.0 v1.16.1 NC": '88954-3' from "LOINC" display 'Deprecated MDS v3.0 - RAI v1.16.1 - Nursing home comprehensive (NC) item set [CMS Assessment]'
code "MDS 3.0 v1.16.1 NQ": '88955-0' from "LOINC" display 'Deprecated MDS v3.0 - RAI v1.16.1 - Nursing home quarterly (NQ) item set [CMS Assessment]'
code "MDS 3.0 v1.16.1 NP": '88949-3' from "LOINC" display 'Deprecated MDS v3.0 - RAI v1.16.1 - Nursing home PPS (NP) item set [CMS Assessment]'
code "MDS 3.0 v1.16.1 ND/SD": '88945-1' from "LOINC" display 'Deprecated MDS v3.0 - RAI v1.16.1 - Nursing home discharge (ND) and Swing bed discharge (SD) item set [CMS Assessment]'
code "MDS 3.0 v1.16.1 NT/ST": '88953-5' from "LOINC" display 'Deprecated MDS v3.0 - RAI v1.16.1 - Nursing home and Swing bed tracking (NT and ST) item set [CMS Assessment]'
code "MDS 3.0 v1.16.1 NPE": '88948-5' from "LOINC" display 'Deprecated MDS v3.0 - RAI v1.16.1 - Nursing home part A PPS discharge (NPE) item set [CMS Assessment]'
code "MDS 3.0 v1.16.1 NO/SO": '88951-9' from "LOINC" display 'Deprecated MDS v3.0 - RAI v1.16.1 - Nursing home and Swing bed OMRA (NO and SO) item set [CMS Assessment]'
code "MDS 3.0 v1.16.1 NOD/SOD": '88947-7' from "LOINC" display 'Deprecated MDS v3.0 - RAI v1.16.1 - Nursing home OMRA-discharge (NOD) and Swing bed OMRA-discharge (SOD) item set [CMS Assessment]'
code "MDS 3.0 v1.16.1 NS/SS": '88952-7' from "LOINC" display 'Deprecated MDS v3.0 - RAI v1.16.1 - Nursing home and Swing bed OMRA start of therapy (NS and SS) item set [CMS Assessment]'
code "MDS 3.0 v1.16.1 NSD/SSD": '88946-9' from "LOINC" display 'Deprecated MDS v3.0 - RAI v1.16.1 - Nursing home OMRA start of therapy and discharge (NSD) and Swing bed OMRA start of therapy and discharge (SSD) item set [CMS Assessment]'

// Item sets of version 1.15.1
code "MDS 3.0 v1.15.1 NC": '88282-9' from "LOINC" display 'Deprecated MDS v3.0 - RAI v1.15.1 - Nursing home comprehensive (NC) item set [CMS Assessment]'
code "MDS 3.0 v1.15.1 NQ": '88292-8' from "LOINC" display 'Deprecated MDS v3.0 - RAI v1.15.1 - Nursing home quarterly (NQ) item set [CMS Assessment]'
code "MDS 3.0 v1.15.1 NP": '88287-8' from "LOINC" display 'Deprecated MDS v3.0 - RAI v1.15.1 - Nursing home PPS (NP) item set [CMS Assessment]'
code "MDS 3.0 v1.15.1 ND/SD": '88283-7' from "LOINC" display 'Deprecated MDS v3.0 - RAI v1.15.1 - Nursing home discharge (ND) and Swing bed discharge (SD) item set [CMS Assessment]'
code "MDS 3.0 v1.15.1 NT/ST": '88281-1' from "LOINC" display 'Deprecated MDS v3.0 - RAI v1.15.1 - Nursing home and Swing bed tracking (NT and ST) item set [CMS Assessment]'
code "MDS 3.0 v1.15.1 NPE": '88286-0' from "LOINC" display 'Deprecated MDS v3.0 - RAI v1.15.1 - Nursing home part A PPS discharge (NPE) item set [CMS Assessment]'
code "MDS 3.0 v1.15.1 NO/SO": '88279-5' from "LOINC" display 'Deprecated MDS v3.0 - RAI v1.15.1 - Nursing home and Swing bed OMRA (NO and SO) item set [CMS Assessment]'
code "MDS 3.0 v1.15.1 NOD/SOD": '88285-2' from "LOINC" display 'Deprecated MDS v3.0 - RAI v1.15.1 - Nursing home OMRA-discharge (NOD) and Swing bed OMRA-discharge (SOD) item set [CMS Assessment]'
code "MDS 3.0 v1.15.1 NS/SS": '88280-3' from "LOINC" display 'Deprecated MDS v3.0 - RAI v1.15.1 - Nursing home and Swing bed OMRA start of therapy (NS and SS) item set [CMS Assessment]'
code "MDS 3.0 v1.15.1 NSD/SSD": '88284-5' from "LOINC" display 'Deprecated MDS v3.0 - RAI v1.15.1 - Nursing home OMRA start of therapy and discharge (NSD) and Swing bed OMRA start of therapy and discharge (SSD) item set [CMS Assessment]'

// Item sets of version 1.14.1
code "MDS 3.0 v1.14.1 NC": '86522-0' from "LOINC" display 'Deprecated MDS v3.0 - RAI v1.14.1 - Nursing home comprehensive (NC) item set [CMS Assessment]'
code "MDS 3.0 v1.14.1 NP/NQ": '86856-2' from "LOINC" display 'Deprecated MDS v3.0 - RAI v1.14.1 - Nursing home PPS (NP) and Nursing home quarterly (NQ) item set [CMS Assessment]'
code "MDS 3.0 v1.14.1 ND/SD": '86872-9' from "LOINC" display 'Deprecated MDS v3.0 - RAI v1.14.1 - Nursing home discharge (ND) and Swing bed discharge (SD) item set [CMS Assessment]'
code "MDS 3.0 v1.14.1 NT/ST": '86875-2' from "LOINC" display 'Deprecated MDS v3.0 - RAI v1.14.1 - Nursing home and Swing bed tracking (NT/ST) item set [CMS Assessment]'
code "MDS 3.0 v1.14.1 NPE": '86877-8' from "LOINC" display 'Deprecated MDS v3.0 - RAI v1.14.1 - Nursing home part A PPS discharge (NPE) item set [CMS Assessment]'
code "MDS 3.0 v1.14.1 NO/SO": '86870-3' from "LOINC" display 'Deprecated MDS v3.0 - RAI v1.14.1 - Nursing home and Swing bed OMRA (NO/SO) item set [CMS Assessment]'
code "MDS 3.0 v1.14.1 NOD/SOD": '86873-7' from "LOINC" display 'Deprecated MDS v3.0 - RAI v1.14.1 - Nursing home OMRA-discharge (NOD) and Swing bed OMRA-discharge (SOD) item set [CMS Assessment]'
code "MDS 3.0 v1.14.1 NS/SS": '86874-5' from "LOINC" display 'Deprecated MDS v3.0 - RAI v1.14.1 - Nursing home and Swing bed OMRA start of therapy (NS/SS) item set [CMS Assessment]'
code "MDS 3.0 v1.14.1 NSD/SSD": '86871-1' from "LOINC" display 'Deprecated MDS v3.0 - RAI v1.14.1 - Nursing home OMRA start of therapy and discharge (NSD) and Swing bed OMRA start of therapy and discharge (SSD) item set [CMS Assessment]'

// MDS items that place a record in time and say what kind it is
code "A0310A OBRA reason for assessment": '54583-0' from "LOINC" display 'Federal OBRA reason for assessment during assessment period [CMS Assessment]'
code "A0310B PPS assessment": '54584-8' from "LOINC" display 'PPS Assessment during assessment period [CMS Assessment]'
code "A0310F Entry/discharge reporting": '58108-2' from "LOINC" display 'Entry/discharge reporting during assessment period [CMS Assessment]'
code "A1600 Entry date": '50786-3' from "LOINC" display 'Date of entry'
code "A1700 Type of entry": '54590-5' from "LOINC" display 'Entry type during assessment period [CMS Assessment]'
code "A2000 Discharge date": '52525-3' from "LOINC" display 'Discharge date'
code "A2300 Assessment reference date": '54593-9' from "LOINC" display 'Assessment reference date - observation end date during assessment period [CMS Assessment]'

// A0310A answers 01 to 06
code "OBRA admission": 'LA10-4' from "LOINC" display 'Admission assessment (required by day 14)'
code "OBRA quarterly": 'LA15-3' from "LOINC" display 'Quarterly review assessment'
code "OBRA annual": 'LA12-0' from "LOINC" display 'Annual assessment'
code "OBRA significant change": 'LA13-8' from "LOINC" display 'Significant change in status assessment'
code "OBRA correction to comprehensive": 'LA10888-8' from "LOINC" display 'Significant correction to prior comprehensive assessment'
code "OBRA correction to quarterly": 'LA10889-6' from "LOINC" display 'Significant correction to prior quarterly assessment'

// A0310B answer 01
code "PPS 5-day": 'LA10894-6' from "LOINC" display '5-day scheduled assessment'

// A0310F answers 01, 10, 11, 12 and 99
code "Entry tracking record": 'LA12627-8' from "LOINC" display 'Entry tracking record'
code "Discharge, return not anticipated": 'LA12628-6' from "LOINC" display 'Discharge assessment - return not anticipated'
code "Discharge, return anticipated": 'LA12629-4' from "LOINC" display 'Discharge assessment - return anticipated'
code "Death in facility": 'LA12630-2' from "LOINC" display 'Death in facility tracking record'
code "Not an entry or discharge record": 'LA9-3' from "LOINC" display 'None of the above'

// A1700 answer 2
code "Reentry": 'LA54-2' from "LOINC" display 'Reentry'

// Drug class item N0415 column 1 (is taking) and its answer A
code "N0415 Drug classes taken": '93153-5' from "LOINC" display 'Drug classes of medications taken during assessment period [CMS Assessment]'
code "Antipsychotic": 'LA30297-8' from "LOINC" display 'Antipsychotic'

// Active diagnoses (section I) and the answers I5250, I5350 and I6000
code "Section I Active diagnoses": '86671-5' from "LOINC" display 'Active diagnoses during assessment period [CMS Assessment]'
code "Huntington disease": 'LA27532-3' from "LOINC" display 'Huntington\'s disease'
code "Tourette syndrome": 'LA27862-4' from "LOINC" display 'Tourette\'s syndrome'
code "Schizophrenia": 'LA27870-7' from "LOINC" display 'Schizophrenia (e.g., schizoaffective and schizophreniform disorders)'

parameter "Measurement Period" Interval<DateTime>

context Patient

// ---------------------------------------------------------------- Populations

define "Initial Population":
  "Is Short Stay Resident"

define "Denominator":
  "Initial Population"
    and "Target Assessment" is not null
    and "Initial Assessment Position" is not null

define "Denominator Exclusions":
  "Denominator"
    and ( "Has No Antipsychotic Answer After Initial Assessment"
        or "Has Excluding Diagnosis"
        or "Initial Assessment Status" in { 'received', 'unknown' }
    )

define "Numerator":
  "Denominator"
    and "Has Antipsychotic After Initial Assessment"

// ------------------------------------------------- 1. MDS records, oldest first

define "Target Period End":
  date from end of "Measurement Period"

// Swing bed item sets (SP, SD) are left out: they come from hospitals, not nursing homes.
define "MDS Record Codes":
  { "MDS 3.0 RAI v1.20.1",
    "MDS 3.0 RAI v1.19.1",
    "MDS 3.0 RAI v1.18.11",
    "MDS 3.0 RAI v1.17",
    "MDS 3.0 RAI v1.16.1",
    "MDS 3.0 RAI v1.15.1",
    "MDS 3.0 RAI v1.14.1",
    "MDS 3.0 earlier versions",
    "MDS 3.0 v1.20.1 NC",
    "MDS 3.0 v1.20.1 NQ",
    "MDS 3.0 v1.20.1 NP",
    "MDS 3.0 v1.20.1 ND",
    "MDS 3.0 v1.20.1 NT/ST",
    "MDS 3.0 v1.20.1 NPE",
    "MDS 3.0 v1.20.1 IPA",
    "MDS 3.0 v1.19.1 NC",
    "MDS 3.0 v1.19.1 NQ",
    "MDS 3.0 v1.19.1 NP",
    "MDS 3.0 v1.19.1 ND",
    "MDS 3.0 v1.19.1 NT/ST",
    "MDS 3.0 v1.19.1 NPE",
    "MDS 3.0 v1.19.1 IPA",
    "MDS 3.0 v1.18.11 NC",
    "MDS 3.0 v1.18.11 NQ",
    "MDS 3.0 v1.18.11 NP",
    "MDS 3.0 v1.18.11 ND",
    "MDS 3.0 v1.18.11 NT/ST",
    "MDS 3.0 v1.18.11 NPE",
    "MDS 3.0 v1.18.11 IPA",
    "MDS 3.0 v1.17 NC",
    "MDS 3.0 v1.17 NQ",
    "MDS 3.0 v1.17 NP",
    "MDS 3.0 v1.17 ND",
    "MDS 3.0 v1.17 NT/ST",
    "MDS 3.0 v1.17 NPE",
    "MDS 3.0 v1.17 IPA",
    "MDS 3.0 v1.17 OSA",
    "MDS 3.0 v1.16.1 NC",
    "MDS 3.0 v1.16.1 NQ",
    "MDS 3.0 v1.16.1 NP",
    "MDS 3.0 v1.16.1 ND/SD",
    "MDS 3.0 v1.16.1 NT/ST",
    "MDS 3.0 v1.16.1 NPE",
    "MDS 3.0 v1.16.1 NO/SO",
    "MDS 3.0 v1.16.1 NOD/SOD",
    "MDS 3.0 v1.16.1 NS/SS",
    "MDS 3.0 v1.16.1 NSD/SSD",
    "MDS 3.0 v1.15.1 NC",
    "MDS 3.0 v1.15.1 NQ",
    "MDS 3.0 v1.15.1 NP",
    "MDS 3.0 v1.15.1 ND/SD",
    "MDS 3.0 v1.15.1 NT/ST",
    "MDS 3.0 v1.15.1 NPE",
    "MDS 3.0 v1.15.1 NO/SO",
    "MDS 3.0 v1.15.1 NOD/SOD",
    "MDS 3.0 v1.15.1 NS/SS",
    "MDS 3.0 v1.15.1 NSD/SSD",
    "MDS 3.0 v1.14.1 NC",
    "MDS 3.0 v1.14.1 NP/NQ",
    "MDS 3.0 v1.14.1 ND/SD",
    "MDS 3.0 v1.14.1 NT/ST",
    "MDS 3.0 v1.14.1 NPE",
    "MDS 3.0 v1.14.1 NO/SO",
    "MDS 3.0 v1.14.1 NOD/SOD",
    "MDS 3.0 v1.14.1 NS/SS",
    "MDS 3.0 v1.14.1 NSD/SSD" }

define "MDS Observations":
  [ObservationScreeningAssessment: "MDS Record Codes"] Record
    where Record.status in { 'final', 'amended', 'corrected' }

// kind: which of the three record types the stay logic distinguishes.
// targetDate: entry date, discharge date or assessment reference date, by kind.
// rank: order of records that share a target date.
define "MDS Records":
  "MDS Observations" Observation
    let tracking: "Coded Answer"(Observation, "A0310F Entry/discharge reporting"),
      obra: "Coded Answer"(Observation, "A0310A OBRA reason for assessment"),
      isFiveDay: Coalesce("Coded Answer"(Observation, "A0310B PPS assessment") ~ "PPS 5-day", false),
      isOBRA: "Is Any Of"(obra, { "OBRA admission", "OBRA quarterly", "OBRA annual", "OBRA significant change", "OBRA correction to comprehensive", "OBRA correction to quarterly" }),
      kind: case
        when tracking ~ "Entry tracking record" then 'entry'
        when "Is Any Of"(tracking, { "Discharge, return not anticipated", "Discharge, return anticipated", "Death in facility" }) then 'discharge'
        when tracking ~ "Not an entry or discharge record" then 'assessment'
        else null
      end,
      entryDate: "Date Answer"(Observation, "A1600 Entry date")
    return all Tuple {
      observation: Observation,
      facility: Coalesce(First(Observation.performer.reference), ''),
      kind: kind,
      targetDate: case kind
        when 'entry' then entryDate
        when 'discharge' then "Date Answer"(Observation, "A2000 Discharge date")
        when 'assessment' then "Date Answer"(Observation, "A2300 Assessment reference date")
        else null
      end,
      entryDate: entryDate,
      isReentry: Coalesce("Coded Answer"(Observation, "A1700 Type of entry") ~ "Reentry", false),
      isReturnAnticipated: Coalesce(tracking ~ "Discharge, return anticipated", false),
      isFiveDay: isFiveDay,
      isOBRAAdmission: Coalesce(obra ~ "OBRA admission", false),
      isOBRA: isOBRA,
      hasInitialReason: isFiveDay
        or Coalesce(obra ~ "OBRA admission", false)
        or "Is Any Of"(tracking, { "Discharge, return not anticipated", "Discharge, return anticipated" }),
      hasQualifyingReason: isOBRA
        or isFiveDay
        or "Is Any Of"(tracking, { "Discharge, return not anticipated", "Discharge, return anticipated" }),
      rank: case
        when kind = 'entry' then 1
        when tracking ~ "Death in facility" then 10
        when tracking ~ "Discharge, return anticipated" then 9
        when tracking ~ "Discharge, return not anticipated" then 8
        when "Is Any Of"(obra, { "OBRA admission", "OBRA annual", "OBRA significant change", "OBRA correction to comprehensive" }) then 7
        when isOBRA then 6
        when isFiveDay then 5
        else 2
      end,
      issuedSecond: Coalesce(difference in seconds between @2000-01-01T00:00:00.0Z and Observation.issued, minimum Integer),
      recordId: Observation.id
    }

// Sorts by whole numbers. Some engines do not see two equal dates as a tie, and
// would then never reach the later keys.
define "Dated Records":
  "MDS Records" Record
    where Record.targetDate on or before "Target Period End"
    sort by (difference in days between @2000-01-01 and targetDate), rank, issuedSecond, recordId

// Stays and episodes never cross facilities.
define "Reporting Facility":
  Last("Dated Records").facility

define "Facility Records":
  "Dated Records" Record
    where Record.facility = "Reporting Facility"

// Of adjacent entry records, and of adjacent discharge records, only the last counts.
define "Data Stream":
  ( "Positions"(Count("Facility Records")) ) Position
    let record: "Facility Records"[Position],
      next: "Facility Records"[Position + 1]
    where record.kind = 'assessment'
      or next is null
      or next.kind != record.kind
    return all record

// ------------------------------------------------------------------- 2. Stays

// A stay starts at an entry record. Where that record is missing, it starts at
// the first record after a discharge, or at the first record of all.
define "Stay Starts":
  ( "Positions"(Count("Data Stream")) ) Position
    where Position = 0
      or "Data Stream"[Position].kind = 'entry'
      or "Data Stream"[Position - 1].kind = 'discharge'

define "Stay Bounds":
  "Stay Starts" Position
    let first: "Data Stream"[Position],
      previous: if Position = 0 then null else "Data Stream"[Position - 1],
      nextStart: Min("Stay Starts" Later where Later > Position),
      last: "Data Stream"[Coalesce(nextStart, Count("Data Stream")) - 1]
    return all Tuple {
      position: Position,
      previous: previous,
      entryIsReentry: first.isReentry,
      startDate: case
        when first.kind = 'entry' then first.entryDate
        when previous is null then "Tentative Entry Date"(first.targetDate, first.entryDate, "Longest Days Since Entry"(first.isFiveDay, first.isOBRAAdmission, first.isOBRA))
        else Max({
          previous.targetDate + 1 day,
          "Tentative Entry Date"(first.targetDate, first.entryDate, "Longest Days Since Entry"(first.isFiveDay, first.isOBRAAdmission, first.isOBRA))
        })
      end,
      isOngoing: nextStart is null and last.kind != 'discharge',
      endDate: if nextStart is null and last.kind != 'discharge' then "Target Period End" else last.targetDate
    }

// The day of discharge is not a day in the facility, unless it is also the day
// of entry. The last day of the target period is one for a resident still there.
define "Stays":
  "Stay Bounds" Stay
    return all Tuple {
      position: Stay.position,
      endDate: Stay.endDate,
      isAdmission: case
        when Stay.previous is null then true
        when Stay.previous.kind = 'discharge' then not (
          Stay.previous.isReturnAnticipated
            and difference in days between Stay.previous.targetDate and Stay.startDate <= 30
        )
        else not Stay.entryIsReentry
      end,
      daysInFacility: if Stay.isOngoing
        then (difference in days between Stay.startDate and Stay.endDate) + 1
        else Max({ 1, difference in days between Stay.startDate and Stay.endDate })
    }

// ---------------------------------------------------------- 3. Latest episode

define "Episode Start Position":
  Max("Stays" Stay where Stay.isAdmission return all Stay.position)

define "Episode End Date":
  Last("Stays" Stay sort by position).endDate

define "Cumulative Days In Facility":
  Sum("Stays" Stay
      where Stay.position >= "Episode Start Position"
      return all Stay.daysInFacility
  )

define "Is Short Stay Resident":
  Coalesce("Episode End Date" on or after day of date from start of "Measurement Period"
      and "Cumulative Days In Facility" <= 100, false
  )

// ------------------------------------------------------- 4. Target assessment

define "Target Assessment Position":
  Last(( "Positions"(Count("Data Stream")) ) Position
      let record: "Data Stream"[Position]
      where Position >= "Episode Start Position"
        and record.hasQualifyingReason
        and difference in days between record.targetDate and "Episode End Date" <= 120
      return all Position
  )

define "Target Record":
  "Data Stream"["Target Assessment Position"]

define "Target Assessment":
  "Target Record".observation

// ------------------------------------- 5. Initial assessment and look-back scan

define "Earliest Admission Assessment Position":
  First(( "Positions"(Count("Data Stream")) ) Position
      where Position >= "Episode Start Position"
        and "Data Stream"[Position].hasInitialReason
      return all Position
  )

// Missing when it is the target assessment itself or lies more than 130 days before it.
define "Initial Assessment Position":
  if "Earliest Admission Assessment Position" < "Target Assessment Position"
    and difference in days between "Data Stream"["Earliest Admission Assessment Position"].targetDate and "Target Record".targetDate <= 130
    then "Earliest Admission Assessment Position"
    else null

define "Look-Back Scan":
  ( "Positions"(Count("Data Stream")) ) Position
    let record: "Data Stream"[Position]
    where Position between "Episode Start Position" and "Target Assessment Position"
      and record.hasQualifyingReason
    return all Tuple { position: Position, observation: record.observation }

// -------------------------------------------------------------- 6. Antipsychotics

define "Initial Assessment Status":
  "Antipsychotic Status"("Data Stream"["Initial Assessment Position"].observation)

// The target assessment is always one of these.
define "Statuses After Initial Assessment":
  "Look-Back Scan" Scanned
    where Scanned.position != "Initial Assessment Position"
    return all "Antipsychotic Status"(Scanned.observation)

define "Has Antipsychotic After Initial Assessment":
  exists ( "Statuses After Initial Assessment" Status
      where Status = 'received'
  )

define "Has No Antipsychotic Answer After Initial Assessment":
  not exists ( "Statuses After Initial Assessment" Status
      where Status != 'unknown'
  )

// The initial assessment counts here.
define "Has Excluding Diagnosis":
  exists ( "Look-Back Scan" Scanned
      where "Has Answer"(Scanned.observation, "Section I Active diagnoses", "Schizophrenia")
        or "Has Answer"(Scanned.observation, "Section I Active diagnoses", "Tourette syndrome")
        or "Has Answer"(Scanned.observation, "Section I Active diagnoses", "Huntington disease")
  )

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

// For an item that allows several answers, sent as one component per answer.
define function "Has Answer"(record ObservationScreeningAssessment, item Code, answer Code):
  exists ( record.component Component
      where Component.code ~ item
        and ( Component.value as Concept ) ~ answer
  )

// N0415A column 1: received (1), not received (0) or unknown (dash). An item with no
// answer, or with a component that carries none, leaves the drug class unknown.
define function "Antipsychotic Status"(record ObservationScreeningAssessment):
  case
    when "Has Answer"(record, "N0415 Drug classes taken", "Antipsychotic") then 'received'
    when exists ( record.component Component
        where Component.code ~ "N0415 Drug classes taken"
    )
      and not exists ( record.component Component
          where Component.code ~ "N0415 Drug classes taken"
            and Component.value is null
      ) then 'not received'
    else 'unknown'
  end

// 0, 1, ... size - 1
define function "Positions"(size Integer):
  if size < 1 then List<Integer>{ }
    else ( expand { Interval[0, size - 1] } ) Unit
      return all start of Unit

// Greatest number of days an entry can precede the first record of a stay whose
// entry record is missing. Null: the entry date on the record is used as it is.
define function "Longest Days Since Entry"(isFiveDay Boolean, isOBRAAdmission Boolean, isOBRA Boolean):
  case
    when isFiveDay then 7
    when isOBRAAdmission then 13
    when isOBRA then 106
    else null
  end

define function "Tentative Entry Date"(targetDate Date, entryDate Date, longest Integer):
  case
    when longest is null then Coalesce(entryDate, targetDate)
    when entryDate between targetDate - System.Quantity { value: longest, unit: 'days' } and targetDate then entryDate
    else targetDate - System.Quantity { value: longest, unit: 'days' }
  end
