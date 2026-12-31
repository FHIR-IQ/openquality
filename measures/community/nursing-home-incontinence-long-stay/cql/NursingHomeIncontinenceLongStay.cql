library NursingHomeIncontinenceLongStay version '0.1.0'

// Long-stay nursing home residents whose bowel or bladder control got worse
// between a prior and their target MDS 3.0 assessment. One Observation is one
// MDS record; its components are the MDS items. The "Measurement Period" is the
// target period, one quarter.
//
// Sections 1 to 4 build the resident's stays, episode and target assessment and
// hold nothing about incontinence. They are the same in the physical restraints
// long-stay package. Sections 5 and 6 are the measure.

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

// Continence items and their answers 0 to 3 and 9 (not rated). Answer 0 has one code for both.
// The older item codes are from the first MDS 3.0 panel; the answers are the same.
code "H0300 Urinary continence": '95735-7' from "LOINC" display 'Bladder continence during assessment period [CMS Assessment]'
code "H0400 Bowel continence": '95736-5' from "LOINC" display 'Bowel continence during assessment period [CMS Assessment]'
code "H0300 Urinary continence (older)": '54770-3' from "LOINC" display 'Urinary continence in last 7 days [CMS Assessment]'
code "H0400 Bowel continence (older)": '54771-1' from "LOINC" display 'Bowel continence in last 7 days [CMS Assessment]'
code "Always continent": 'LA11042-1' from "LOINC" display 'Always continent'
code "Bladder occasionally incontinent": 'LA11043-9' from "LOINC" display 'Occasionally incontinent (less than 7 episodes of incontinence)'
code "Bladder frequently incontinent": 'LA11044-7' from "LOINC" display 'Frequently incontinent (7 or more episodes of urinary incontinence, but with at least one episode of continent voiding)'
code "Bladder always incontinent": 'LA11045-4' from "LOINC" display 'Always incontinent (no episodes of continent voiding)'
code "Bladder not rated": 'LA11046-2' from "LOINC" display 'Not rated, resident had a catheter (indwelling, condom), urinary ostomy, or no urine output for the entire 7 days'
code "Bowel occasionally incontinent": 'LA11048-8' from "LOINC" display 'Occasionally incontinent (one episode of bowel incontinence)'
code "Bowel frequently incontinent": 'LA11049-6' from "LOINC" display 'Frequently incontinent (2 or more episodes of bowel incontinence, but at least one continent bowel movement)'
code "Bowel always incontinent": 'LA11050-4' from "LOINC" display 'Always incontinent (no episodes of continent bowel movements)'
code "Bowel not rated": 'LA11051-2' from "LOINC" display 'Not rated, patient had an ostomy or did not have a bowel movement for the entire 7 days'

// Items that exclude a resident
code "B0100 Comatose": '54597-0' from "LOINC" display 'Comatose during assessment period [CMS Assessment]'

// Check boxes. LOINC has one code for the single box (older) and one code for the
// whole list of boxes, where each box that is checked is an answer.
code "H0100A Indwelling catheter": '54762-0' from "LOINC" display 'Indwelling catheter used in last 7 days [MDSv3]'
code "H0100C Ostomy": '54764-6' from "LOINC" display 'Ostomy (including suprapubic catheter, ileostomy, and colostomy) present in last 7 days [MDSv3]'
code "H0100 Appliances": '86624-4' from "LOINC" display 'Bladder and bowel appliances used during assessment period [CMS Assessment]'
code "Indwelling catheter checked": 'LA27819-4' from "LOINC" display 'Indwelling catheter (including suprapubic catheter and nephrostomy tube)'
code "Ostomy checked": 'LA27821-0' from "LOINC" display 'Ostomy (including urostomy, ileostomy, and colostomy)'

// Answers of the yes or no items
code "Yes": 'LA33-6' from "LOINC" display 'Yes'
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
    and ( "Target Is Admission Or 5-Day Assessment"
        or "Prior Date" before day of @2023-10-01
        or "Target Date" before day of @2023-10-01
        or "Has Excluding Condition"("Target Assessment")
        or "Has Excluding Condition"("Prior Assessment")
        or ( not "Has New Or Worsened Incontinence"
            and "Has Continence Item Without Answer"
        )
    )

define "Numerator":
  "Denominator"
    and "Has New Or Worsened Incontinence"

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

// -------------------------------------------------------- 5. Prior assessment

// The position of the target assessment, found by the same rule as in section 4.
define "Target Position":
  Max(( "Positions"(Count("Data Stream")) ) Position
      let record: "Data Stream"[Position]
      where Position >= "Episode Start Position"
        and record.hasQualifyingReason
        and difference in days between record.targetDate and "Episode End Date" <= 120
      return all Position
  )

define "Target Date":
  "Data Stream"["Target Position"].targetDate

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

define "Prior Date":
  "Prior Record".targetDate

// ------------------------------------------------------------ 6. Incontinence

define "Target Is Admission Or 5-Day Assessment":
  "Coded Answer"("Target Assessment", "A0310A OBRA reason for assessment") ~ "OBRA admission"
    or "Coded Answer"("Target Assessment", "A0310B PPS assessment") ~ "PPS 5-day"

// 0 always continent, 1 occasionally, 2 frequently, 3 always incontinent, 9 not rated.
// Null: a dash or no answer.
define "Bowel Before": "Bowel Level"("Prior Assessment")
define "Bowel Now": "Bowel Level"("Target Assessment")
define "Bladder Before": "Bladder Level"("Prior Assessment")
define "Bladder Now": "Bladder Level"("Target Assessment")

define "Has New Or Worsened Incontinence":
  "Has New Bowel Incontinence"
    or "Has Worsened Bowel Incontinence"
    or "Has New Bladder Incontinence"
    or "Has Worsened Bladder Incontinence"

define "Has New Bowel Incontinence":
  Coalesce("Bowel Before" = 0 and "Bowel Now" in { 1, 2, 3 }, false)

define "Has Worsened Bowel Incontinence":
  Coalesce("Bowel Before" = 1 and "Bowel Now" in { 2, 3 }, false)
    or Coalesce("Bowel Before" = 2 and "Bowel Now" = 3, false)

// Occasional bladder incontinence counts as a starting point, not as a new case.
define "Has New Bladder Incontinence":
  Coalesce("Bladder Before" in { 0, 1 } and "Bladder Now" in { 2, 3 }, false)

define "Has Worsened Bladder Incontinence":
  Coalesce("Bladder Before" = 2 and "Bladder Now" = 3, false)

define "Has Continence Item Without Answer":
  "Bowel Before" is null
    or "Bowel Now" is null
    or "Bladder Before" is null
    or "Bladder Now" is null

// Comatose, indwelling catheter or ostomy, or no answer to one of these items.
define function "Has Excluding Condition"(record ObservationScreeningAssessment):
  Coalesce("Is Yes"(record, "B0100 Comatose"), true)
    or Coalesce("Is Checked"(record, "H0100A Indwelling catheter", "H0100 Appliances", "Indwelling catheter checked"), true)
    or Coalesce("Is Checked"(record, "H0100C Ostomy", "H0100 Appliances", "Ostomy checked"), true)

// The current code decides when the record has it, also when it carries a dash.
define function "Coded Answer In Either Code"(record ObservationScreeningAssessment, item Code, olderItem Code):
  if exists ( record.component Component where Component.code ~ item ) then "Coded Answer"(record, item)
    else "Coded Answer"(record, olderItem)

define function "Bowel Level"(record ObservationScreeningAssessment):
  case
    when "Coded Answer In Either Code"(record, "H0400 Bowel continence", "H0400 Bowel continence (older)") ~ "Always continent" then 0
    when "Coded Answer In Either Code"(record, "H0400 Bowel continence", "H0400 Bowel continence (older)") ~ "Bowel occasionally incontinent" then 1
    when "Coded Answer In Either Code"(record, "H0400 Bowel continence", "H0400 Bowel continence (older)") ~ "Bowel frequently incontinent" then 2
    when "Coded Answer In Either Code"(record, "H0400 Bowel continence", "H0400 Bowel continence (older)") ~ "Bowel always incontinent" then 3
    when "Coded Answer In Either Code"(record, "H0400 Bowel continence", "H0400 Bowel continence (older)") ~ "Bowel not rated" then 9
    else null
  end

define function "Bladder Level"(record ObservationScreeningAssessment):
  case
    when "Coded Answer In Either Code"(record, "H0300 Urinary continence", "H0300 Urinary continence (older)") ~ "Always continent" then 0
    when "Coded Answer In Either Code"(record, "H0300 Urinary continence", "H0300 Urinary continence (older)") ~ "Bladder occasionally incontinent" then 1
    when "Coded Answer In Either Code"(record, "H0300 Urinary continence", "H0300 Urinary continence (older)") ~ "Bladder frequently incontinent" then 2
    when "Coded Answer In Either Code"(record, "H0300 Urinary continence", "H0300 Urinary continence (older)") ~ "Bladder always incontinent" then 3
    when "Coded Answer In Either Code"(record, "H0300 Urinary continence", "H0300 Urinary continence (older)") ~ "Bladder not rated" then 9
    else null
  end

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

// True for a checked box, false for an unchecked one, null for a dash or no answer.
// The code of the single box decides when the record has it. In a list, a box that
// is not among the answers is unchecked, because "none of the above" is an answer too.
define function "Is Checked"(record ObservationScreeningAssessment, item Code, itemList Code, box Code):
  case
    when exists ( record.component Component where Component.code ~ item ) then "Is Yes"(record, item)
    when exists ( record.component Component where Component.code ~ itemList and Component.value as Concept ~ box ) then true
    when exists ( record.component Component where Component.code ~ itemList and Component.value is not null ) then false
    else null
  end

define function "Is Yes"(record ObservationScreeningAssessment, item Code):
  case
    when "Coded Answer"(record, item) ~ "Yes" then true
    when "Coded Answer"(record, item) ~ "No" then false
    else null
  end
