library NursingHomeStays version '0.1.0'

// Nursing home stays from MDS 3.0 records, and the hospital claims that meet them, as the CMS
// claims-based nursing home measures use them. One Observation is one MDS record, and its
// components are the MDS items.
using FHIR version '4.0.1'

include FHIRHelpers version '4.4.000' called FHIRHelpers
include MedicareClaims version '0.1.0' called Claims
include PlannedReadmission version '0.1.0' called Readmission

codesystem "LOINC": 'http://loinc.org'
codesystem "C4BBSupportingInfoType": 'http://hl7.org/fhir/us/carin-bb/CodeSystem/C4BBSupportingInfoType'
codesystem "NUBC Revenue Codes": 'https://www.nubc.org/CodeSystem/RevenueCodes'

code "Type of bill": 'typeofbill' from "C4BBSupportingInfoType"

code "Revenue 0450": '0450' from "NUBC Revenue Codes"
code "Revenue 0451": '0451' from "NUBC Revenue Codes"
code "Revenue 0452": '0452' from "NUBC Revenue Codes"
code "Revenue 0456": '0456' from "NUBC Revenue Codes"
code "Revenue 0459": '0459' from "NUBC Revenue Codes"
code "Revenue 0760": '0760' from "NUBC Revenue Codes"
code "Revenue 0762": '0762' from "NUBC Revenue Codes"
code "Revenue 0981": '0981' from "NUBC Revenue Codes"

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
code "A0310F Entry/discharge reporting": '58108-2' from "LOINC" display 'Entry/discharge reporting during assessment period [CMS Assessment]'
code "A1600 Entry date": '50786-3' from "LOINC" display 'Date of entry'
code "A2000 Discharge date": '52525-3' from "LOINC" display 'Discharge date'
code "A2300 Assessment reference date": '54593-9' from "LOINC" display 'Assessment reference date - observation end date during assessment period [CMS Assessment]'

// A0310A answers 01 to 06
code "OBRA admission": 'LA10-4' from "LOINC" display 'Admission assessment (required by day 14)'
code "OBRA quarterly": 'LA15-3' from "LOINC" display 'Quarterly review assessment'
code "OBRA annual": 'LA12-0' from "LOINC" display 'Annual assessment'
code "OBRA significant change": 'LA13-8' from "LOINC" display 'Significant change in status assessment'
code "OBRA correction to comprehensive": 'LA10888-8' from "LOINC" display 'Significant correction to prior comprehensive assessment'
code "OBRA correction to quarterly": 'LA10889-6' from "LOINC" display 'Significant correction to prior quarterly assessment'

// A0310F answers 01, 10, 11, 12 and 99
code "Entry tracking record": 'LA12627-8' from "LOINC" display 'Entry tracking record'
code "Discharge, return not anticipated": 'LA12628-6' from "LOINC" display 'Discharge assessment - return not anticipated'
code "Discharge, return anticipated": 'LA12629-4' from "LOINC" display 'Discharge assessment - return anticipated'
code "Death in facility": 'LA12630-2' from "LOINC" display 'Death in facility tracking record'
code "Not an entry or discharge record": 'LA9-3' from "LOINC" display 'None of the above'

// B0100 and its answers 1 and 0
code "B0100 Comatose": '54597-0' from "LOINC" display 'Comatose during assessment period [CMS Assessment]'
code "Yes": 'LA33-6' from "LOINC" display 'Yes'
code "No": 'LA32-8' from "LOINC" display 'No'

context Patient

// ==== MDS records ====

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
  [Observation] Record
    where Record.status.value in { 'final', 'amended', 'corrected' }
      and "Is Any Of"(Record.code, "MDS Record Codes")

// Every MDS record names the entry it belongs to in A1600, so a facility and an entry date
// together identify one stay. targetDate is the entry date, the discharge date or the assessment
// reference date. A discharge record is also an assessment, except a death in facility record.
define "MDS Records":
  "MDS Observations" Observation
    let reporting: "Coded Answer"(Observation, "A0310F Entry/discharge reporting"),
      obra: "Coded Answer"(Observation, "A0310A OBRA reason for assessment"),
      kind: case
        when reporting ~ "Entry tracking record" then 'entry'
        when reporting ~ "Death in facility" then 'death'
        when "Is Any Of"(reporting, { "Discharge, return not anticipated", "Discharge, return anticipated" }) then 'discharge'
        when reporting ~ "Not an entry or discharge record" then 'assessment'
        else null
      end,
      entryDate: "Date Answer"(Observation, "A1600 Entry date"),
      targetDate: case
        when kind = 'entry' then entryDate
        when kind in { 'death', 'discharge' } then "Date Answer"(Observation, "A2000 Discharge date")
        when kind = 'assessment' then "Date Answer"(Observation, "A2300 Assessment reference date")
        else null
      end
    where targetDate on or after entryDate
    return all Tuple {
      observation: Observation,
      facility: Coalesce(First(Observation.performer.reference.value), ''),
      entryDate: entryDate,
      targetDate: targetDate,
      endsStay: kind in { 'death', 'discharge' },
      isAssessment: kind in { 'assessment', 'discharge' },
      isQuarterlyOrComprehensive: "Is Any Of"(obra, {
        "OBRA admission", "OBRA quarterly", "OBRA annual", "OBRA significant change",
        "OBRA correction to comprehensive", "OBRA correction to quarterly"
      }),
      isComatose: Coalesce("Coded Answer"(Observation, "B0100 Comatose") ~ "Yes", false),
      isNotComatose: Coalesce("Coded Answer"(Observation, "B0100 Comatose") ~ "No", false),
      position: (if kind = 'entry' then '0' else '1') + Observation.id.value
    }

define function "Coded Answer"(record FHIR.Observation, item System.Code):
  First(record.component Component
      where Component.code ~ item
      return all Component.value as FHIR.CodeableConcept
  )

define function "Date Answer"(record FHIR.Observation, item System.Code):
  date from First(record.component Component
      where Component.code ~ item
      return all Component.value as FHIR.dateTime
  ).value

define function "Is Any Of"(answer FHIR.CodeableConcept, choices List<System.Code>):
  answer is not null
    and exists (choices Allowed where answer ~ Allowed)

// ==== Nursing home stays ====

// One record stands for each stay: the entry record, or without it another record of the stay.
// The end is the date of discharge or death. A stay with no end is still going on, unless a later
// entry at any facility shows that a discharge record is missing.
define "Nursing Home Stays":
  "MDS Records" Record
    let stayRecords: "MDS Records" Same
        where Same.facility = Record.facility and Same.entryDate = Record.entryDate,
      recordedEnd: Max(stayRecords Ending where Ending.endsStay return all Ending.targetDate),
      hasLaterEntry: exists ("MDS Records" Later where Later.entryDate after Record.entryDate),
      endDate: Coalesce(
        recordedEnd,
        if not hasLaterEntry and Claims."Date Of Death" on or after Record.entryDate then Claims."Date Of Death" else null
      )
    where Record.position = Min(stayRecords Each return all Each.position)
    return all Tuple {
      record: Record.observation,
      facility: Record.facility,
      startDate: Record.entryDate,
      endDate: endDate,
      isEndMissing: endDate is null and hasLaterEntry,
      // The day of discharge is not a day in the nursing home, unless it is also the day of entry.
      lastDay: case
        when endDate = Record.entryDate then endDate
        when endDate is not null then endDate - 1 day
        when hasLaterEntry then Max(stayRecords Known return all Known.targetDate)
        else @9999-12-31
      end
    }

// ==== Short stay: stays that began within a day of leaving a hospital ====

// Every stay that began in the period on the day of a hospital discharge or the day after, with what
// the exclusions need to know. A resident who is still there is followed to the end of the period.
define function "Stays Entered From A Hospital"(period Interval<Date>):
  "Nursing Home Stays" Stay
    let priorStays: "Hospital Stays" Hospital
        where difference in days between Claims."Discharge Date"(Hospital) and Stay.startDate between 0 and 1
        return all Hospital,
      priorDischarge: Max(priorStays Hospital return all Claims."Discharge Date"(Hospital)),
      priorAdmission: Min(priorStays Hospital
          where Claims."Discharge Date"(Hospital) = priorDischarge
          return all Claims."Admission Date"(Hospital)),
      followedThrough: case
        when Stay.endDate is not null then Stay.endDate
        when Stay.isEndMissing then Stay.lastDay
        else end of period
      end,
      initialAssessments: "MDS Records" Record
        where Record.isAssessment
          and Record.facility = Stay.facility
          and Record.entryDate = Stay.startDate
          and difference in days between Stay.startDate and Record.targetDate <= 14
        return all Record,
      firstAssessments: initialAssessments Record
        where Record.targetDate = Min(initialAssessments Each return all Each.targetDate)
        return all Record
    where Stay.startDate in period
      and exists priorStays
    return all Tuple {
      record: Stay.record,
      startDate: Stay.startDate,
      wasFeeForService: Claims."Was Fee-For-Service Throughout"("Until Death"(Interval[
        "First Day Of Month"(priorAdmission),
        "First Day Of Month"(followedThrough) + 2 months - 1 day
      ])),
      hadHospice: exists (
        "Hospice Periods" Hospice
          where Hospice overlaps Interval[Stay.startDate, Coalesce(Stay.endDate, Stay.lastDay)]
      ),
      hasInitialAssessment: exists initialAssessments,
      isKnownNotComatose: exists (firstAssessments Record where Record.isNotComatose)
        and not exists (firstAssessments Record where Record.isComatose),
      isEndMissing: Stay.isEndMissing
    }

// The stays of that list that no exclusion removes.
define function "Eligible Stays Entered From A Hospital"(period Interval<Date>):
  ("Stays Entered From A Hospital"(period)) Stay
    where Stay.wasFeeForService
      and not Stay.hadHospice
      and Stay.hasInitialAssessment
      and Stay.isKnownNotComatose
      and not Stay.isEndMissing
    return all Stay

// The day of entry is day 0. Hospital care that ended on the day of entry, inpatient or observation,
// is care the resident came from.
define function "Had Unplanned Hospitalization Within 30 Days"(entryDate Date):
  exists (
    "Unplanned Hospital Stays" Hospital
      where Claims."Admission Date"(Hospital) in day of "Thirty Days From"(entryDate)
        and Claims."Discharge Date"(Hospital) after entryDate
  )
    or exists (
      "Observation Claims" Claim
        where Claims."Statement From Date"(Claim) in day of "Thirty Days From"(entryDate)
          and Claims."Claim End Date"(Claim) after entryDate
    )

// A visit that led to a planned admission still counts, and so does any visit on the day of entry.
define function "Had Outpatient Emergency Visit Within 30 Days"(entryDate Date):
  exists (
    "Emergency Visits" Visit
      where Claims."Statement From Date"(Visit) in day of "Thirty Days From"(entryDate)
        and not "Led To Observation Or Admission"(Visit, "Unplanned Hospital Stays")
  )

define function "Thirty Days From"(entryDate Date):
  Interval[entryDate, entryDate + 30 days]

// ==== Long stay: days after the 100th day in one nursing home ====

// The stays that make up an episode are in one facility, and each began no more than 30 days after the
// one before it ended. A stay without a discharge record ends, for this purpose, on the day of its
// last record.
define "Stays In Episodes":
  "Nursing Home Stays" Stay
    let episodeStart: Max(
        "Nursing Home Stays" Opening
          where Opening.facility = Stay.facility
            and Opening.startDate on or before Stay.startDate
            and not exists (
              "Nursing Home Stays" Earlier
                where Earlier.facility = Opening.facility
                  and Earlier.startDate before Opening.startDate
                  and difference in days between Coalesce(Earlier.endDate, Earlier.lastDay) and Opening.startDate <= 30
            )
          return all Opening.startDate
      ),
      daysBefore: "Number Of Days"(
        "Nursing Home Stays" Earlier
          where Earlier.facility = Stay.facility
            and Earlier.startDate on or after episodeStart
            and Earlier.startDate before Stay.startDate
          return all Interval[Earlier.startDate, Min({ Earlier.lastDay, Stay.startDate - 1 day })]
      ),
      dayAfterHundredth: "Days Later"(Stay.startDate, Max({ 0, 100 - daysBefore }))
    return all Tuple {
      record: Stay.record,
      facility: Stay.facility,
      episodeStart: episodeStart,
      startDate: Stay.startDate,
      endDate: Stay.endDate,
      lastDay: Stay.lastDay,
      isEndMissing: Stay.isEndMissing,
      firstLongStayDay: if dayAfterHundredth on or before Stay.lastDay then dayAfterHundredth else null
    }

// Every stay of a long-stay resident in the period. `longStay` runs from the first day in the period
// that is after the 100th cumulative day to the last. `atRisk` runs through the day of discharge,
// because hospital care on the day the resident left belongs to the stay. A long-stay resident who
// left on the first day of the period has no `longStay` day and is at risk for that one day. When
// another long stay ended on the day this one began, that day belongs to the earlier one.
define function "Long Stays"(period Interval<Date>):
  "Stays In Episodes" Stay
    let firstDay: Max({ Stay.firstLongStayDay, start of period }),
      lastDay: Min({ Stay.lastDay, end of period }),
      isFirstDayTaken: exists (
        "Stays In Episodes" Previous
          where Previous.startDate before Stay.startDate
            and Previous.endDate = firstDay
            and Previous.firstLongStayDay is not null
      ),
      firstDayAtRisk: if isFirstDayTaken then firstDay + 1 day else firstDay,
      lastDayAtRisk: Min({ Coalesce(Stay.endDate, lastDay), end of period }),
      episode: "Stays In Episodes" Member
        where Member.facility = Stay.facility and Member.episodeStart = Stay.episodeStart
        return all Member,
      becameLongStay: Min(episode Member return all Member.firstLongStayDay)
    where Stay.firstLongStayDay is not null
      and firstDay on or before lastDayAtRisk
    return all Tuple {
      record: Stay.record,
      longStay: if firstDay on or before lastDay then Interval[firstDay, lastDay] else null,
      atRisk: if firstDayAtRisk on or before lastDayAtRisk then Interval[firstDayAtRisk, lastDayAtRisk] else null,
      wasFeeForService: Claims."Was Fee-For-Service Throughout"("Until Death"(Interval[Stay.startDate, lastDayAtRisk])),
      hadPriorAssessment: "Had Assessment Before"(Stay.facility, becameLongStay),
      hasMissingEnd: exists (episode Member where Member.isEndMissing and Member.startDate on or before end of period)
    }

// The stays of that list that no exclusion removes.
define function "Eligible Long Stays"(period Interval<Date>):
  ("Long Stays"(period)) Stay
    where Stay.wasFeeForService
      and Stay.hadPriorAssessment
      and not Stay.hasMissingEnd
    return all Stay

define function "Had Assessment Before"(facility String, becameLongStay Date):
  exists (
    "MDS Records" Record
      where Record.facility = facility
        and Record.isAssessment
        and Record.isQuarterlyOrComprehensive
        and difference in days between Record.targetDate and becameLongStay between 1 and 120
  )

// Days of a long stay, less days in hospice care and days in a hospital of any kind.
define function "Long-Stay Days"(longStay Interval<Date>):
  "Number Of Days"({ longStay })
    - "Number Of Days"(
        ("Hospice Periods" union "Days In Hospital") Away
          where Away overlaps longStay
          return all Away intersect longStay
      )

// Two hospitals on one day are one departure from the nursing home, so each date counts once.
define "Hospitalization Dates":
  ( ( "Unplanned Acute Care Stays" Hospital
        return all "Day Sent To Hospital"(Claims."Admission Date"(Hospital), "First Statement Date"(Hospital)) )
      union ( "Observation Claims" Claim
        return all "Day Sent To Hospital"(Claims."Statement From Date"(Claim), Claims."Statement From Date"(Claim)) )
  ) EventDate
    where not "Was In Hospice Care"(EventDate)
      and not "Was Already In Hospital"(EventDate)

// The day of admission, or the day before it for a resident who left the nursing home that day and was
// admitted after midnight. That is so when the hospital's own claim starts before the admission, or
// when emergency care began before it and ended on the day the claim starts.
define function "Day Sent To Hospital"(admitted Date, careBegan Date):
  if exists ("Nursing Home Stays" Stay where Stay.endDate = admitted - 1 day)
      and not exists (
        "Nursing Home Stays" Stay
          where Stay.startDate before admitted
            and Coalesce(Stay.endDate, Stay.lastDay) on or after admitted
      )
      and ( careBegan before admitted
        or exists (
          "Emergency Claims" Claim
            where Claims."Claim End Date"(Claim) = careBegan
              and Claims."Statement From Date"(Claim) before careBegan
        ) )
    then admitted - 1 day
    else admitted

// One entry for each visit, so a date can be listed twice. A visit that led to an admission of any
// kind does not count, even a planned one.
define "Emergency Visit Dates":
  "Emergency Visits" Visit
    let visitDate: Claims."Statement From Date"(Visit)
    where not "Led To Observation Or Admission"(Visit, "Claims Of Any Hospital")
      and not "Was In Hospice Care"(visitDate)
      and not "Was Already In Hospital"(visitDate)
    return all visitDate

// Moved from another hospital, and so not from the nursing home. Someone who left a hospital on this
// day was back in the nursing home only if a stay there began on the day.
define function "Was Already In Hospital"(onDate Date):
  exists (
    ( ( "Claims Of Any Hospital" Claim
          return all Interval[Claims."Admission Date"(Claim), Claims."Discharge Date"(Claim)] )
        union ( "Observation Claims" Claim
          where Claims."Claim End Date"(Claim) on or after Claims."Statement From Date"(Claim)
          return all Interval[Claims."Statement From Date"(Claim), Claims."Claim End Date"(Claim)] )
    ) Care
      where start of Care before onDate
        and ( end of Care after onDate
          or ( end of Care = onDate
            and not exists ("Nursing Home Stays" Stay where Stay.startDate = onDate) ) )
  )

// ==== Hospital care ====

// Inpatient stays in short-term, critical access, children's and psychiatric hospitals. The measures
// leave out rehabilitation and long-term care hospitals. The last claim stands for a stay that was
// billed in parts. As in MedicareClaims, a claim that admits and discharges on one day is a stay of
// its own.
define "Hospital Stays":
  "Hospital Claims" Claim
    where not exists (
      "Hospital Claims" Other
        where Other.id != Claim.id
          and Claims."Same Facility"(Other, Claim)
          and Claims."Admission Date"(Other) = Claims."Admission Date"(Claim)
          and ( ( Claims."Discharge Date"(Other) after Claims."Discharge Date"(Claim)
              and not Claims."Is Complete One-Day Stay"(Claim) )
            or ( Claims."Discharge Date"(Other) = Claims."Discharge Date"(Claim) and Other.id.value > Claim.id.value ) )
    )
    return all Claim

define "Hospital Claims":
  "Claims Of Any Hospital" Claim
    where not "Has Certification Number In"(Claim, "Rehabilitation And Long-Term Care Hospitals")
    return all Claim

define "Claims Of Any Hospital":
  Claims."Inpatient Claims" Claim
    where ( "Has Certification Number In"(Claim, "Other Hospitals")
        or "Has Certification Number In"(Claim, "Rehabilitation And Long-Term Care Hospitals") )
      and Claims."Discharge Date"(Claim) on or after Claims."Admission Date"(Claim)
    return all Claim

define "Unplanned Hospital Stays":
  "Hospital Stays" Hospital
    where not "Is Planned Admission"(Hospital)
    return all Hospital

// Short-term and critical access hospitals only, which is what the long-stay measures count.
define "Unplanned Acute Care Stays":
  "Unplanned Hospital Stays" Hospital
    where Claims."Is Short-Term Acute Care Hospital"(Hospital)
    return all Hospital

// The two characters for the state come first. The four after them name the kind of facility:
// 2000 to 2299 long-term care, 3025 to 3099 rehabilitation, and T or R for a rehabilitation unit.
define "Rehabilitation And Long-Term Care Hospitals":
  '^..(2[0-2][0-9]{2}|30(2[5-9]|[3-9][0-9])|[TR][0-9]{3})$'

// 0001 to 0879 short-term, 1300 to 1399 critical access, 3300 to 3399 children's, 4000 to 4499
// psychiatric, and S or M for a psychiatric unit.
define "Other Hospitals":
  '^..(0[0-7][0-9]{2}|08[0-7][0-9]|13[0-9]{2}|33[0-9]{2}|4[0-4][0-9]{2}|[SM][0-9]{3})$'

define function "Has Certification Number In"(claim FHIR.ExplanationOfBenefit, pattern String):
  exists ((Claims."Certification Numbers"(claim)) Number where Matches(Number, pattern))

// The night of admission is the first one away. The day of discharge is a day back in the nursing home.
define "Days In Hospital":
  "Claims Of Any Hospital" Claim
    where Claims."Discharge Date"(Claim) after Claims."Admission Date"(Claim)
    return all Interval[Claims."Admission Date"(Claim), Claims."Discharge Date"(Claim) - 1 day]

define "Observation Claims":
  Claims."Outpatient Institutional Claims" Claim
    where "Has Revenue Code"(Claim, { "Revenue 0760", "Revenue 0762" })
    return all Claim

// A claim for both emergency care and observation is an observation stay.
define "Emergency Claims":
  Claims."Outpatient Institutional Claims" Claim
    where "Has Revenue Code"(Claim, {
        "Revenue 0450", "Revenue 0451", "Revenue 0452", "Revenue 0456", "Revenue 0459", "Revenue 0981"
      })
      and not "Has Revenue Code"(Claim, { "Revenue 0760", "Revenue 0762" })
    return all Claim

// Claims from one hospital that begin on one day are one visit. The last to end stands for it.
define "Emergency Visits":
  "Emergency Claims" Claim
    where not exists (
      "Emergency Claims" Other
        where Other.id != Claim.id
          and Claims."Same Facility"(Other, Claim)
          and Claims."Statement From Date"(Other) = Claims."Statement From Date"(Claim)
          and ( Claims."Claim End Date"(Other) after Claims."Claim End Date"(Claim)
            or ( Claims."Claim End Date"(Other) = Claims."Claim End Date"(Claim) and Other.id.value > Claim.id.value ) )
    )
    return all Claim

// The emergency claim ends on the day that an observation claim or one of the admissions begins.
define function "Led To Observation Or Admission"(emergency FHIR.ExplanationOfBenefit, admissions List<FHIR.ExplanationOfBenefit>):
  exists (
    "Observation Claims" Next
      where Claims."Statement From Date"(Next) = Claims."Claim End Date"(emergency)
  )
    or exists (
      admissions Next
        where "First Statement Date"(Next) = Claims."Claim End Date"(emergency)
    )

// A stay billed in parts began with the first of its claims.
define function "First Statement Date"(stay FHIR.ExplanationOfBenefit):
  Min(
    "Claims Of Any Hospital" Part
      where Part.id = stay.id
        or ( Claims."Same Facility"(Part, stay)
          and Claims."Admission Date"(Part) = Claims."Admission Date"(stay) )
      return all Claims."Statement From Date"(Part)
  )

define function "Has Revenue Code"(claim FHIR.ExplanationOfBenefit, codes List<System.Code>):
  exists (
    claim.item Line
      where exists (codes Entry where Line.revenue ~ Entry)
  )

// ---- Planned admissions ----

// The CMS Planned Readmission Algorithm version 4.0 with the code lists of 2024, which the measures
// name. PlannedReadmission holds the lists of 2026. For codes that are valid in both years they
// differ in four diagnoses, which are acute in 2026 and not in 2024.
define function "Is Planned Admission"(admission FHIR.ExplanationOfBenefit):
  Readmission."Is Planned"(admission, 'standard')
    or ( exists (Claims."Principal Diagnosis Codes"(admission) intersect "Acute In 2026 And Not In 2024")
      and exists (
        (Claims."Procedure Codes Of Stay"(admission)) Entry
          where Readmission."Is Potentially Planned"(Entry, 'standard')
      ) )

// codes: icd-10-cm
define "Acute In 2026 And Not In 2024":
  { 'J1282', 'U071', 'U099', 'Z8616' }

// ==== Hospice ====

// The type of bill begins with 081 or 082 on a hospice claim. The first 0 is often left out.
define "Hospice Periods":
  Claims."Active Claims" Claim
    where exists (
        Claim.supportingInfo Info
          where Info.category ~ "Type of bill"
            and exists (
              Info.code.coding Coding
                where Coding.system.value = 'https://www.nubc.org/CodeSystem/TypeOfBill'
                  and Matches(Coding.code.value, '^0?8[12][0-9A-Z]?$')
            )
      )
      and Claims."Claim End Date"(Claim) on or after Claims."Statement From Date"(Claim)
    return all Interval[Claims."Statement From Date"(Claim), Claims."Claim End Date"(Claim)]

define function "Was In Hospice Care"(onDate Date):
  exists ("Hospice Periods" Hospice where onDate in day of Hospice)

// ==== Dates ====

// Enrollment ends with death, so no day after it is asked for.
define function "Until Death"(window Interval<Date>):
  Interval[
    start of window,
    Max({ start of window, Min({ end of window, Claims."Date Of Death" }) })
  ]

// A day in two of the periods counts once.
define function "Number Of Days"(periods List<Interval<Date>>):
  Coalesce(
    Sum((collapse periods) Period return all (difference in days between start of Period and end of Period) + 1),
    0
  )

define function "Days Later"(onDate Date, dayCount Integer):
  onDate + System.Quantity { value: ToDecimal(dayCount), unit: 'days' }

define function "First Day Of Month"(onDate Date):
  Date(year from onDate, month from onDate, 1)
