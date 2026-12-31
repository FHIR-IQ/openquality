library NursingHomeADLHelpIncreasedLongStay version '0.1.0'

// Long-stay nursing home residents who need more help with daily activities than on an earlier assessment.
// One Observation is one MDS 3.0 record; its components
// are the MDS items. The "Measurement Period" is the target period, one quarter.
//
// Sections 1 to 4 build the resident's stays, episode and target assessment and are
// the same as in NursingHomePhysicalRestraintsLongStay. Section 5 finds the prior
// assessment and section 6 is the measure.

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

// The four activities measured
code "GG0170B Sit to lying": '95010-5' from "LOINC" display 'Sit to lying - usual functional ability during assessment period [CMS Assessment]'
code "GG0170D Sit to stand": '95008-9' from "LOINC" display 'Sit to stand - usual functional ability during assessment period [CMS Assessment]'
code "GG0130A Eating": '95019-6' from "LOINC" display 'Eating - usual functional ability during assessment period [CMS Assessment]'
code "GG0170F Toilet transfer": '95006-3' from "LOINC" display 'Toilet transfer - usual functional ability during assessment period [CMS Assessment]'

// Answers of the functional ability items: levels 06 to 01, then the four
// "activity not attempted" answers 07, 09, 10 and 88
code "Independent": 'LA9983-3' from "LOINC"
code "Setup or clean-up assistance": 'LA10073-7' from "LOINC"
code "Supervision or touching assistance": 'LA28225-3' from "LOINC"
code "Partial or moderate assistance": 'LA10055-4' from "LOINC"
code "Substantial or maximal assistance": 'LA11759-0' from "LOINC"
code "Dependent": 'LA27665-1' from "LOINC"
code "Not attempted, refused": 'LA10058-8' from "LOINC"
code "Not attempted, not applicable": 'LA28226-1' from "LOINC"
code "Not attempted, environment": 'LA28227-9' from "LOINC"
code "Not attempted, medical or safety": 'LA26735-3' from "LOINC"

code "B0100 Comatose": '54597-0' from "LOINC" display 'Comatose during assessment period [CMS Assessment]'
code "J1400 Life expectancy under 6 months": '54846-1' from "LOINC" display 'Life expectancy of less than 6 months during assessment period [CMS Assessment]'
// O0110, column b: one component for each treatment that is checked
code "O0110b Treatments while a resident": '86761-4' from "LOINC" display 'Procedures performed during last 14 days - while a resident [CMS Assessment]'
code "Hospice care": 'LA6217-9' from "LOINC" display 'Hospice care'
code "No": 'LA32-8' from "LOINC" display 'No'

parameter "Measurement Period" Interval<DateTime>

context Patient

// ---------------------------------------------------------------- Populations

define "Initial Population":
  "Is Long Stay Resident"

define "Denominator":
  "Initial Population"
    and "Target Assessment" is not null
    and "Prior Assessment" is not null

define "Denominator Exclusions":
  "Denominator"
    and ( "Is Compared Before October 2023"
        or "Prior Has No Room For Decline"
        or "Target Comatose Is Yes Or Unanswered"
        or "Target End Of Life Is Yes Or Unanswered"
        or ( not "Need For Help Has Increased" and "Has Activity Without Level" ) )

define "Numerator":
  "Denominator"
    and not "Denominator Exclusions"
    and "Need For Help Has Increased"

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

define "Is Long Stay Resident":
  Coalesce("Episode End Date" on or after day of date from start of "Measurement Period"
      and "Cumulative Days In Facility" >= 101, false
  )

// ------------------------------------------------------- 4. Target assessment

define "Target Assessment":
  Last(( "Positions"(Count("Data Stream")) ) Position
      let record: "Data Stream"[Position]
      where Position >= "Episode Start Position"
        and record.hasQualifyingReason
        and difference in days between record.targetDate and "Episode End Date" <= 120
      return all record
  ).observation

// ---------------------------------------------------------- 5. Prior assessment

define "Target Date":
  First("Data Stream" Record
      where Record.observation.id = "Target Assessment".id
      return all Record.targetDate
  )

// The latest qualifying record of the episode dated 46 to 165 days before the target.
define "Prior Record":
  Last(( "Positions"(Count("Data Stream")) ) Position
      let record: "Data Stream"[Position]
      where Position >= "Episode Start Position"
        and record.hasQualifyingReason
        and difference in days between record.targetDate and "Target Date" between 46 and 165
      return all record
  )

define "Prior Assessment":
  "Prior Record".observation

// The specification uses these items only for assessments from October 1, 2023. It sends
// earlier dates to version 15 of the manual.
define "Is Compared Before October 2023":
  Coalesce("Target Date" before day of @2023-10-01, false)
    or Coalesce("Prior Record".targetDate before day of @2023-10-01, false)

// --------------------------------------------------------- 6. Daily activities

define "Activity Levels":
  ( { "GG0170B Sit to lying",
    "GG0170D Sit to stand",
    "GG0130A Eating",
    "GG0170F Toilet transfer" } ) Item
    return all Tuple {
      prior: "Performance Level"("Prior Assessment", Item),
      target: "Performance Level"("Target Assessment", Item)
    }

// Two levels lower in one activity, or one level lower in two.
define "Need For Help Has Increased":
  exists ( "Activity Levels" Activity
      where Activity.target - Activity.prior < -1
  )
    or Count("Activity Levels" Activity
        where Activity.target - Activity.prior < 0
        return all Activity
    ) >= 2

define "Has Activity Without Level":
  exists ( "Activity Levels" Activity
      where Activity.prior is null
        or Activity.target is null
  )

// At least three activities at the lowest level, and the fourth no more than one above it.
define "Prior Has No Room For Decline":
  Count("Activity Levels" Activity where Activity.prior = 1 return all Activity) >= 3
    and Count("Activity Levels" Activity where Activity.prior <= 2 return all Activity) = 4

define "Target Comatose Is Yes Or Unanswered":
  "Is Yes Or Unanswered"("Target Assessment", "B0100 Comatose")

define "Target End Of Life Is Yes Or Unanswered":
  "Is Yes Or Unanswered"("Target Assessment", "J1400 Life expectancy under 6 months")
    or "Is Checked"("Target Assessment", "O0110b Treatments while a resident", "Hospice care")
    or "Is Checklist Unanswered"("Target Assessment", "O0110b Treatments while a resident")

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

// An MDS dash carries no answer code.
define function "Is Yes Or Unanswered"(record ObservationScreeningAssessment, item Code):
  not Coalesce("Coded Answer"(record, item) ~ "No", false)

// A check-all-that-apply item has one component for each box that is checked.
define function "Is Checked"(record ObservationScreeningAssessment, item Code, box Code):
  exists ( record.component Component
      where Component.code ~ item
        and (Component.value as Concept) ~ box
  )

// No box is checked, not even "none of the above", or the item holds a dash.
define function "Is Checklist Unanswered"(record ObservationScreeningAssessment, item Code):
  not exists ( record.component Component
      where Component.code ~ item
        and Component.value is not null
  )
    or exists ( record.component Component
        where Component.code ~ item
          and Component.value is null
    )

// 6 is independent and 1 is dependent. An activity that was not attempted counts as 1.
define function "Level Of Answer"(answer Concept):
  case
    when answer ~ "Independent" then 6
    when answer ~ "Setup or clean-up assistance" then 5
    when answer ~ "Supervision or touching assistance" then 4
    when answer ~ "Partial or moderate assistance" then 3
    when answer ~ "Substantial or maximal assistance" then 2
    when "Is Any Of"(answer, { "Dependent", "Not attempted, refused", "Not attempted, not applicable", "Not attempted, environment", "Not attempted, medical or safety" }) then 1
    else null
  end

// Null for a dash, for an item that is absent, and for an item sent twice with
// different answers, because the LOINC code does not say which MDS column it is from.
define function "Performance Level"(record ObservationScreeningAssessment, item Code):
  "Only Level"(record.component Component
      where Component.code ~ item
      return all "Level Of Answer"(Component.value as Concept)
  )

// "return all true", because exists does not count a null in a list.
define function "Only Level"(levels List<Integer>):
  if exists ( (levels) Level where Level is null return all true ) then null
    else if Min(levels) = Max(levels) then Min(levels)
    else null
