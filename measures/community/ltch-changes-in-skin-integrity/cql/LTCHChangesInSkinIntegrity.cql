library LTCHChangesInSkinIntegrity version '0.1.0'

// Pressure ulcers and injuries that are new or worse at the end of a long-term care hospital
// (LTCH) stay. Unadjusted.
//
// One Observation is one record of the LTCH CARE Data Set (LCDS), and its components are
// the LCDS items. Sections 1 and 2 build the stays and hold nothing specific to this
// measure. Section 3 is the measure.

using QICore version '6.0.0'

include FHIRHelpers version '4.4.000' called FHIRHelpers

codesystem "LOINC": 'http://loinc.org'

// LCDS record. A sender can code it with the panel for the whole data set or with the panel
// for the record's item set, so both are listed for every version.
code "LCDS v5.3": '113118-4' from "LOINC" display 'Long-Term Care Hospital (LTCH) Continuity Assessment Record and Evaluation (CARE) Data Set (LCDS) - version 5.3 during assessment period [CMS Assessment]'
code "LCDS v5.3 Admission": '113119-2' from "LOINC" display 'Long-Term Care Hospital (LTCH) Continuity Assessment Record and Evaluation (CARE) Data Set (LCDS) - Admission - version 5.3 during assessment period [CMS Assessment]'
code "LCDS v5.3 Planned Discharge": '113166-3' from "LOINC" display 'Long-Term Care Hospital (LTCH) Continuity Assessment Record and Evaluation (CARE) Data Set (LCDS) - Planned Discharge - version 5.3 during assessment period [CMS Assessment]'
code "LCDS v5.3 Unplanned Discharge": '113165-5' from "LOINC" display 'Long-Term Care Hospital (LTCH) Continuity Assessment Record and Evaluation (CARE) Data Set (LCDS) - Unplanned Discharge - version 5.3 during assessment period [CMS Assessment]'
code "LCDS v5.3 Expired": '113164-8' from "LOINC" display 'Long-Term Care Hospital (LTCH) Continuity Assessment Record and Evaluation (CARE) Data Set (LCDS) - Expired - version 5.3 during assessment period [CMS Assessment]'
code "LCDS v5.1": '107612-4' from "LOINC" display 'Long-Term Care Hospital (LTCH) Continuity Assessment Record and Evaluation (CARE) Data Set (LCDS) - version 5.1 during assessment period [CMS Assessment]'
code "LCDS v5.1 Admission": '103949-4' from "LOINC" display 'Long-Term Care Hospital (LTCH) Continuity Assessment Record and Evaluation (CARE) Data Set (LCDS) - Admission - version 5.1 during assessment period [CMS Assessment]'
code "LCDS v5.1 Planned Discharge": '103946-0' from "LOINC" display 'Long-Term Care Hospital (LTCH) Continuity Assessment Record and Evaluation (CARE) Data Set (LCDS) - Planned Discharge - version 5.1 during assessment period [CMS Assessment]'
code "LCDS v5.1 Unplanned Discharge": '103947-8' from "LOINC" display 'Long-Term Care Hospital (LTCH) Continuity Assessment Record and Evaluation (CARE) Data Set (LCDS) - Unplanned Discharge - version 5.1 during assessment period [CMS Assessment]'
code "LCDS v5.1 Expired": '103948-6' from "LOINC" display 'Long-Term Care Hospital (LTCH) Continuity Assessment Record and Evaluation (CARE) Data Set (LCDS) - Expired - version 5.1 during assessment period [CMS Assessment]'
code "LCDS v5.0": '93223-6' from "LOINC" display 'Long-Term Care Hospital (LTCH) Continuity Assessment Record and Evaluation (CARE) Data Set (LCDS) - version 5.00 during assessment period [CMS Assessment]'
code "LCDS v5.0 Admission": '93222-8' from "LOINC" display 'Long-Term Care Hospital (LTCH) Continuity Assessment Record and Evaluation (CARE) Data Set (LCDS) - Admission - version 5.00 during assessment period [CMS Assessment]'
code "LCDS v5.0 Planned Discharge": '93221-0' from "LOINC" display 'Long-Term Care Hospital (LTCH) Continuity Assessment Record and Evaluation (CARE) Data Set (LCDS) - Planned Discharge - version 5.00 during assessment period [CMS Assessment]'
code "LCDS v5.0 Unplanned Discharge": '93220-2' from "LOINC" display 'Long-Term Care Hospital (LTCH) Continuity Assessment Record and Evaluation (CARE) Data Set (LCDS) - Unplanned Discharge - version 5.00 during assessment period [CMS Assessment]'
code "LCDS v5.0 Expired": '93219-4' from "LOINC" display 'Long-Term Care Hospital (LTCH) Continuity Assessment Record and Evaluation (CARE) Data Set (LCDS) - Expired - version 5.00 during assessment period [CMS Assessment]'

// LCDS items that say what kind of record it is and place it in time
code "A0250 Reason for assessment": '52454-6' from "LOINC" display 'Reason for assessment'
code "A0220 Admission date": '52455-3' from "LOINC" display 'Admission date'
code "A0270 Discharge date": '52525-3' from "LOINC" display 'Discharge date'

// A0250 answers 01, 10, 11 and 12
code "Admission": 'LA10922-5' from "LOINC" display 'Admission'
code "Planned discharge": 'LA18067-1' from "LOINC" display 'Planned discharge'
code "Unplanned discharge": 'LA18068-9' from "LOINC" display 'Unplanned discharge'
code "Expired": 'LA10325-1' from "LOINC" display 'Expired'

// Pressure ulcer items on the discharge record: any, number now, and number of these present on admission
code "M0210 Any unhealed pressure ulcer": '58214-8' from "LOINC" display 'One or more unhealed pressure injuries stage 1 or higher during assessment period [CMS Assessment]'
code "M0300B1 Stage 2": '55124-2' from "LOINC" display 'Number of pressure injuries - stage 2 during assessment period [CMS Assessment]'
code "M0300B2 Stage 2 on admission": '54886-7' from "LOINC" display 'Number of pressure injuries present upon admission/reentry - stage 2 during assessment period [CMS Assessment]'
code "M0300C1 Stage 3": '55125-9' from "LOINC" display 'Number of pressure injuries - stage 3 during assessment period [CMS Assessment]'
code "M0300C2 Stage 3 on admission": '54887-5' from "LOINC" display 'Number of pressure injuries present upon admission/reentry - stage 3 during assessment period [CMS Assessment]'
code "M0300D1 Stage 4": '55126-7' from "LOINC" display 'Number of pressure injuries - stage 4 during assessment period [CMS Assessment]'
code "M0300D2 Stage 4 on admission": '54890-9' from "LOINC" display 'Number of pressure injuries present upon admission/reentry - stage 4 during assessment period [CMS Assessment]'
code "M0300E1 Unstageable, dressing or device": '54893-3' from "LOINC" display 'Number of pressure injuries - unstageable due to non-removable dressing or device during assessment period [CMS Assessment]'
code "M0300E2 Unstageable, dressing or device, on admission": '54894-1' from "LOINC" display 'Number of pressure injuries present upon admission/reentry - unstageable due to non-removable dressing during assessment period [CMS Assessment]'
code "M0300F1 Unstageable, slough or eschar": '54946-9' from "LOINC" display 'Number of pressure injuries - unstageable due to coverage of wound bed by slough/eschar during assessment period [CMS Assessment]'
code "M0300F2 Unstageable, slough or eschar, on admission": '54947-7' from "LOINC" display 'Number of pressure injuries present upon admission/reentry - unstageable due to coverage of wound bed by slough/eschar during assessment period [CMS Assessment]'
code "M0300G1 Deep tissue injury": '54950-1' from "LOINC" display 'Number of pressure injuries - unstageable with suspected deep tissue injury in evolution during assessment period [CMS Assessment]'
code "M0300G2 Deep tissue injury on admission": '54951-9' from "LOINC" display 'Number of pressure injuries present upon admission/reentry - unstageable with suspected deep tissue injury in evolution during assessment period [CMS Assessment]'

// Answer 0 of M0210
code "No": 'LA32-8' from "LOINC" display 'No'

parameter "Measurement Period" Interval<DateTime>

context Patient

// ---------------------------------------------------------------- Populations
// Each population is a list of stays. The record that closes a stay stands for it.

define "Initial Population":
  "LTCH Stays" Stay
    return all Stay.closing

define "Denominator":
  "LTCH Stays" Stay
    where Stay.isDischargedAlive
    return all Stay.closing

define "Denominator Exclusions":
  "LTCH Stays" Stay
    where Stay.isDischargedAlive
      and "Is Every Kind Missing"(Stay.closing)
    return all Stay.closing

define "Numerator":
  "LTCH Stays" Stay
    where Stay.isDischargedAlive
      and "Has New Or Worsened Ulcer"(Stay.closing)
    return all Stay.closing

// ------------------------------------------------------------ 1. LCDS records

define "LCDS Record Codes":
  { "LCDS v5.3",
    "LCDS v5.3 Admission",
    "LCDS v5.3 Planned Discharge",
    "LCDS v5.3 Unplanned Discharge",
    "LCDS v5.3 Expired",
    "LCDS v5.1",
    "LCDS v5.1 Admission",
    "LCDS v5.1 Planned Discharge",
    "LCDS v5.1 Unplanned Discharge",
    "LCDS v5.1 Expired",
    "LCDS v5.0",
    "LCDS v5.0 Admission",
    "LCDS v5.0 Planned Discharge",
    "LCDS v5.0 Unplanned Discharge",
    "LCDS v5.0 Expired" }

define "LCDS Observations":
  [ObservationScreeningAssessment: "LCDS Record Codes"] Record
    where Record.status in { 'final', 'amended', 'corrected' }

// closingRank orders records that close a stay on the same date: the value of A0250, highest first.
define "LCDS Records":
  "LCDS Observations" Observation
    let reason: "Coded Answer"(Observation, "A0250 Reason for assessment"),
      closingDate: "Date Answer"(Observation, "A0270 Discharge date")
    return all Tuple {
      observation: Observation,
      facility: Coalesce(First(Observation.performer.reference), ''),
      isAdmission: Coalesce(reason ~ "Admission", false),
      closingRank: case
        when reason ~ "Expired" then 3
        when reason ~ "Unplanned discharge" then 2
        when reason ~ "Planned discharge" then 1
        else 0
      end,
      admissionDate: "Date Answer"(Observation, "A0220 Admission date"),
      closingDate: closingDate,
      closingDay: difference in days between @2000-01-01 and closingDate,
      issuedSecond: Coalesce(difference in seconds between @2000-01-01T00:00:00.0Z and Observation.issued, minimum Integer),
      recordId: Observation.id
    }

define "Admission Records":
  "LCDS Records" Record
    where Record.isAdmission
      and Record.admissionDate is not null
    sort by issuedSecond desc, recordId desc

// Planned and unplanned discharge records and expired records, the one to use first.
define "Closing Records":
  "LCDS Records" Record
    where Record.closingRank > 0
      and Record.admissionDate is not null
      and Record.closingDate is not null
    sort by closingDay desc, closingRank desc, issuedSecond desc, recordId desc

// ------------------------------------------------------------------- 2. Stays

// One stay for each facility and admission date that has both an admission record and a closing record.
define "Matched Stays":
  "Closing Records" Closing
    let admission: First("Admission Records" Record
          where Record.facility = Closing.facility
            and Record.admissionDate = Closing.admissionDate
      ),
      firstClosing: First("Closing Records" Record
          where Record.facility = Closing.facility
            and Record.admissionDate = Closing.admissionDate
      )
    where Closing.observation.id = firstClosing.observation.id
      and admission is not null
      and Closing.closingDate same day or after Closing.admissionDate
    return all Tuple {
      facility: Closing.facility,
      admission: admission.observation,
      closing: Closing.observation,
      isDischargedAlive: Closing.closingRank < 3,
      admissionDate: Closing.admissionDate,
      closingDate: Closing.closingDate
    }

// Two stays in one facility overlap when the later one starts before the earlier one ends. Both are left out.
define "Stays Without Overlap":
  "Matched Stays" Stay
    where not exists ( "Matched Stays" Other
        where Other.facility = Stay.facility
          and Other.admissionDate != Stay.admissionDate
          and Other.admissionDate before day of Stay.closingDate
          and Stay.admissionDate before day of Other.closingDate
    )

define "LTCH Stays":
  "Stays Without Overlap" Stay
    where Stay.closingDate same day or after date from start of "Measurement Period"
      and Stay.closingDate same day or before date from end of "Measurement Period"

// --------------------------------------------------------- 3. Pressure ulcers

define "Ulcer Kinds":
  { Tuple { present: "M0300B1 Stage 2", onAdmission: "M0300B2 Stage 2 on admission" },
    Tuple { present: "M0300C1 Stage 3", onAdmission: "M0300C2 Stage 3 on admission" },
    Tuple { present: "M0300D1 Stage 4", onAdmission: "M0300D2 Stage 4 on admission" },
    Tuple { present: "M0300E1 Unstageable, dressing or device", onAdmission: "M0300E2 Unstageable, dressing or device, on admission" },
    Tuple { present: "M0300F1 Unstageable, slough or eschar", onAdmission: "M0300F2 Unstageable, slough or eschar, on admission" },
    Tuple { present: "M0300G1 Deep tissue injury", onAdmission: "M0300G2 Deep tissue injury on admission" } }

define function "Has New Or Worsened Ulcer"(closing ObservationScreeningAssessment):
  exists ( "Ulcer Kinds" Kind
      where "Count Answer"(closing, Kind.present) - "Count Answer"(closing, Kind.onAdmission) > 0
  )

define function "Is Every Kind Missing"(closing ObservationScreeningAssessment):
  not exists ( "Ulcer Kinds" Kind
      where "Is Number Present Known"(closing, Kind.present)
        and "Is Number On Admission Known"(closing, Kind.present, Kind.onAdmission)
  )

// The form skips all counts when M0210 says that there is no ulcer. A dash is missing data all the same.
define function "Is Number Present Known"(closing ObservationScreeningAssessment, present Code):
  "Count Answer"(closing, present) is not null
    or ( "Has No Ulcer"(closing)
        and not "Is Dash"(closing, present)
    )

// The form also skips the number on admission when the number present is 0.
define function "Is Number On Admission Known"(closing ObservationScreeningAssessment, present Code, onAdmission Code):
  "Count Answer"(closing, onAdmission) is not null
    or ( ( "Has No Ulcer"(closing)
          or Coalesce("Count Answer"(closing, present) = 0, false)
      )
        and not "Is Dash"(closing, onAdmission)
    )

define function "Has No Ulcer"(closing ObservationScreeningAssessment):
  Coalesce("Coded Answer"(closing, "M0210 Any unhealed pressure ulcer") ~ "No", false)

// ------------------------------------------------------------------ Functions

// An LCDS dash is a component without a value. The answer functions return null for it, as for an
// item that is absent. "Is Dash" tells the two apart.
define function "Coded Answer"(record ObservationScreeningAssessment, item Code):
  First(record.component Component
      where Component.code ~ item
      return all Component.value as Concept
  )

define function "Is Dash"(record ObservationScreeningAssessment, item Code):
  exists ( record.component Component
      where Component.code ~ item
        and Component.value is null
  )

// A date without a day, such as 2026-11, cannot place a record in time, so it counts as no date.
define function "Date Answer"(record ObservationScreeningAssessment, item Code):
  "Date With Day"(date from First(record.component Component
      where Component.code ~ item
      return all Component.value as DateTime
  ))

define function "Date With Day"(value Date):
  if day from value is null then null else value

define function "Count Answer"(record ObservationScreeningAssessment, item Code):
  First(record.component Component
      where Component.code ~ item
      return all Component.value as Integer
  )
