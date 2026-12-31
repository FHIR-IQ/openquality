library LTCHSpontaneousBreathingTrialDay2 version '0.1.0'

// Spontaneous breathing trial by day 2 of a long-term care hospital (LTCH) stay, for patients
// admitted on a ventilator who are expected to wean. Two rates: assessed for readiness, and
// trial done in patients who were ready.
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

// Ventilator items on the admission record
code "O0150A Invasive mechanical ventilation on admission": '87539-3' from "LOINC" display 'Invasive mechanical ventilation support upon admission during assessment period [CMS Assessment]'
code "O0150A2 Ventilator weaning status": '93202-0' from "LOINC" display 'Ventilator weaning status during assessment period [CMS Assessment]'

// The rest of O0150
code "O0150B Assessed for readiness by day 2": '87538-5' from "LOINC" display 'Assessed for readiness for SBT by day 2 of stay during assessment period [CMS Assessment]'
code "O0150C Medically ready by day 2": '87540-1' from "LOINC" display 'Deemed medically ready for SBT by day 2 of stay during assessment period [CMS Assessment]'
code "O0150D Reason not ready documented": '87541-9' from "LOINC" display 'Is there documentation of reason(s) in the patient\'s medical record that the patient was deemed medically unready for SBT by day 2 of stay during assessment period [CMS Assessment]'
code "O0150E Breathing trial done by day 2": '87542-7' from "LOINC" display 'SBT performed by day 2 of stay during assessment period [CMS Assessment]'

// Answer 1 of O0150A and of O0150A2
code "On invasive mechanical ventilation": 'LA30353-9' from "LOINC" display 'Yes, on invasive mechanical ventilation support upon admission'
code "Weaning": 'LA30355-4' from "LOINC" display 'Yes, determined to be weaning upon admission'

// Answer 1 of O0150B to O0150E
code "Yes": 'LA33-6' from "LOINC" display 'Yes'

parameter "Measurement Period" Interval<DateTime>

context Patient

// ---------------------------------------------------------------- Populations
// Each population is a list of stays. The record that closes a stay stands for it.

define "Initial Population":
  "LTCH Stays" Stay
    return all Stay.closing

define "Denominator 1":
  "LTCH Stays" Stay
    where "Is Weaning On Admission"(Stay.admission)
    return all Stay.closing

define "Numerator 1":
  "LTCH Stays" Stay
    where "Is Weaning On Admission"(Stay.admission)
      and "Is Assessed For Readiness"(Stay.admission)
    return all Stay.closing

define "Denominator 2":
  "LTCH Stays" Stay
    where "Is Ready For Breathing Trial"(Stay.admission)
    return all Stay.closing

define "Numerator 2":
  "LTCH Stays" Stay
    where "Is Ready For Breathing Trial"(Stay.admission)
      and "Is Yes"(Stay.admission, "O0150E Breathing trial done by day 2")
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

// ---------------------------------------- 3. Weaning and readiness on admission

define function "Is Weaning On Admission"(admission ObservationScreeningAssessment):
  Coalesce("Coded Answer"(admission, "O0150A Invasive mechanical ventilation on admission") ~ "On invasive mechanical ventilation", false)
    and Coalesce("Coded Answer"(admission, "O0150A2 Ventilator weaning status") ~ "Weaning", false)

// Assessed, and either ready or not ready with a documented reason.
define function "Is Assessed For Readiness"(admission ObservationScreeningAssessment):
  "Is Yes"(admission, "O0150B Assessed for readiness by day 2")
    and ( "Is Yes"(admission, "O0150C Medically ready by day 2")
        or "Is Yes"(admission, "O0150D Reason not ready documented")
    )

define function "Is Ready For Breathing Trial"(admission ObservationScreeningAssessment):
  "Is Weaning On Admission"(admission)
    and "Is Yes"(admission, "O0150B Assessed for readiness by day 2")
    and "Is Yes"(admission, "O0150C Medically ready by day 2")

// ------------------------------------------------------------------ Functions

// An LCDS dash carries no answer, so these return null for it, as for an item that is absent.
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

define function "Is Yes"(record ObservationScreeningAssessment, item Code):
  Coalesce("Coded Answer"(record, item) ~ "Yes", false)
