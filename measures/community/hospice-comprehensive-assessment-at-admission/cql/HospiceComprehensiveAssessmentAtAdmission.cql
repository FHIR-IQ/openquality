library HospiceComprehensiveAssessmentAtAdmission version '0.1.0'

// Hospice stays in which all seven care processes were completed around admission.
// One Observation is one HOPE record (admission or discharge); its components are
// the HOPE items. The unit counted is the stay, returned as its discharge record.
//
// Section 1 pairs discharge and admission records into stays. Section 2 is the
// seven care processes, one definition each.

using QICore version '6.0.0'

include FHIRHelpers version '4.4.000' called FHIRHelpers

codesystem "LOINC": 'http://loinc.org'

// HOPE records
code "HOPE Admission v1.0": '106623-2' from "LOINC" display 'Hospice Outcomes and Patient Evaluation (HOPE) Admission v1.0 during assessment period [CMS Assessment]'
code "HOPE Admission v1.01": '107632-2' from "LOINC" display 'Hospice Outcomes and Patient Evaluation (HOPE) Admission v1.01 during assessment period [CMS Assessment]'
code "HOPE Discharge v1.0": '106625-7' from "LOINC" display 'Hospice Outcomes and Patient Evaluation (HOPE) Discharge v1.0 during assessment period [CMS Assessment]'
code "HOPE Discharge v1.01": '107631-4' from "LOINC" display 'Hospice Outcomes and Patient Evaluation (HOPE) Discharge v1.01 during assessment period [CMS Assessment]'

// Dates of the stay
code "A0220 Admission date": '52455-3' from "LOINC" display 'Admission date'
code "A0270 Discharge date": '52525-3' from "LOINC" display 'Discharge date'

// Preferences
code "F2000A Asked about CPR": '106637-2' from "LOINC" display 'Was the patient or responsible party asked about preference regarding the use of cardiopulmonary resuscitation during assessment period [CMS Assessment]'
code "F2000B Date asked about CPR": '106635-6' from "LOINC" display 'Date the patient or responsible party was first asked about preference regarding the use of CPR during assessment period [CMS Assessment]'
code "F2100A Asked about other life-sustaining treatment": '106639-8' from "LOINC" display 'Was the patient or responsible party asked about preferences regarding life-sustaining treatments other than CPR during assessment period [CMS Assessment]'
code "F2100B Date asked about other life-sustaining treatment": '106640-6' from "LOINC" display 'Date the patient or responsible party was first asked about preferences regarding life-sustaining treatments other than CPR during assessment period [CMS Assessment]'
code "F2200A Asked about hospitalization": '106646-3' from "LOINC" display 'Was the patient or responsible party asked about preference regarding hospitalization during assessment period [CMS Assessment]'
code "F2200B Date asked about hospitalization": '106645-5' from "LOINC" display 'Date the patient or responsible party was first asked about preference regarding hospitalization during assessment period [CMS Assessment]'

// Beliefs and values
code "F3000A Asked about spiritual concerns": '106643-0' from "LOINC" display 'Was the patient and or caregiver asked about spiritual or existential concerns during assessment period [CMS Assessment]'
code "F3000B Date asked about spiritual concerns": '106642-2' from "LOINC" display 'Date the patient and or caregiver was first asked about spiritual or existential concerns during assessment period [CMS Assessment]'

// Answers 1 and 2 of F2000A, F2100A, F2200A and F3000A
code "Asked, discussion occurred": 'LA34599-3' from "LOINC" display 'Yes, and discussion occurred'
code "Asked, refused to discuss": 'LA34600-9' from "LOINC" display 'Yes, but the patient/responsible party refused to discuss'

// Pain
code "J0900B Date of pain screening": '106666-1' from "LOINC" display 'Date of first screening for pain during assessment period [CMS Assessment]'
code "J0900C Pain severity": '106667-9' from "LOINC" display 'Patient\'s pain severity during assessment period [CMS Assessment]'
code "J0900D Pain tool": '106669-5' from "LOINC" display 'Type of standardized pain tool used during assessment period [CMS Assessment]'
code "J0910B Date of comprehensive pain assessment": '106672-9' from "LOINC" display 'Date of comprehensive pain assessment during assessment period [CMS Assessment]'
code "J0910C Pain assessment included": '106673-7' from "LOINC" display 'Comprehensive pain assessment included during assessment period [CMS Assessment]'

// J0900C answers 0 to 3
code "No pain": 'LA137-2' from "LOINC" display 'None'
code "Mild pain": 'LA6752-5' from "LOINC" display 'Mild'
code "Moderate pain": 'LA6751-7' from "LOINC" display 'Moderate'
code "Severe pain": 'LA6750-9' from "LOINC" display 'Severe'

// J0900D answers 1 to 4
code "Numeric tool": 'LA34570-4' from "LOINC" display 'Numeric'
code "Verbal descriptor tool": 'LA34608-2' from "LOINC" display 'Verbal descriptor'
code "Patient visual tool": 'LA34609-0' from "LOINC" display 'Patient visual'
code "Staff observation tool": 'LA34610-8' from "LOINC" display 'Staff observation'

// J0910C answers 1 to 7
code "Pain location": 'LA34614-0' from "LOINC" display 'Location'
code "Pain severity": 'LA34615-7' from "LOINC" display 'Severity'
code "Pain character": 'LA34616-5' from "LOINC" display 'Character'
code "Pain duration": 'LA34617-3' from "LOINC" display 'Duration'
code "Pain frequency": 'LA34619-9' from "LOINC" display 'Frequency'
code "What relieves or worsens pain": 'LA34620-7' from "LOINC" display 'What relieves/worsens pain'
code "Pain effect on function": 'LA34621-5' from "LOINC" display 'Effect on function or quality of life'

// Shortness of breath
code "J2030B Date of dyspnea screening": '106677-8' from "LOINC" display 'Date of first screening for shortness of breath during assessment period [CMS Assessment]'
code "J2030C Screened positive for dyspnea": '106678-6' from "LOINC" display 'Did the screening indicate the patient had shortness of breath during assessment period [CMS Assessment]'
code "J2040A Dyspnea treatment initiated": '106680-2' from "LOINC" display 'Was treatment for shortness of breath initiated during assessment period [CMS Assessment]'
code "J2040B Date dyspnea treatment initiated": '106681-0' from "LOINC" display 'Date treatment for shortness of breath initiated during assessment period [CMS Assessment]'
code "Declined treatment": 'LA34625-6' from "LOINC" display 'No, patient declined treatment'

// Opioid and bowel regimen
code "N0500A Scheduled opioid": '106719-8' from "LOINC" display 'Was a scheduled opioid initiated or continued during assessment period [CMS Assessment]'
code "N0500B Date of scheduled opioid": '106720-6' from "LOINC" display 'Date scheduled opioid initiated or continued during assessment period [CMS Assessment]'
code "N0520A Bowel regimen": '106713-1' from "LOINC" display 'Was a bowel regimen initiated or continued during assessment period [CMS Assessment]'
code "N0520B Date of bowel regimen": '106712-3' from "LOINC" display 'Date bowel regimen initiated or continued during assessment period [CMS Assessment]'
code "Reason for no bowel regimen documented": 'LA34636-3' from "LOINC" display 'No, but there is documentation of why a bowel regimen was not initiated or continued'

code "No": 'LA32-8' from "LOINC" display 'No'
code "Yes": 'LA33-6' from "LOINC" display 'Yes'

parameter "Measurement Period" Interval<DateTime>

context Patient

// ---------------------------------------------------------------- Populations

define "Initial Population":
  "Discharged Stays"

define "Denominator":
  "Initial Population"

define "Denominator Exclusions":
  "Denominator" Stay
    where "Is Under 18 At Admission"(Stay)
      or "Admission Record"(Stay) is null

define "Numerator":
  "Denominator" Stay
    let admission: "Admission Record"(Stay)
    where admission is not null
      and "Preferences Addressed"(admission)
      and "Beliefs And Values Addressed"(admission)
      and "Pain Screened"(admission)
      and "Pain Assessed Or No Pain"(admission)
      and "Dyspnea Screened"(admission)
      and "Dyspnea Treated Or No Dyspnea"(admission)
      and "Bowel Regimen Addressed Or No Scheduled Opioid"(admission)

// ------------------------------------------------------------------- 1. Stays

define "Admission Record Codes":
  { "HOPE Admission v1.0", "HOPE Admission v1.01" }

define "Discharge Record Codes":
  { "HOPE Discharge v1.0", "HOPE Discharge v1.01" }

define "Admission Records":
  [ObservationScreeningAssessment: "Admission Record Codes"] Record
    where Record.status in { 'final', 'amended', 'corrected' }
      and "Date Answer"(Record, "A0220 Admission date") is not null

define "Discharge Records":
  [ObservationScreeningAssessment: "Discharge Record Codes"] Record
    where Record.status in { 'final', 'amended', 'corrected' }
      and "Date Answer"(Record, "A0220 Admission date") is not null

// A stay belongs to the period in which the patient was discharged. The admission
// can be earlier than the period.
define "Discharged Stays":
  "Discharge Records" Discharge
    where "Date Answer"(Discharge, "A0270 Discharge date") during day of "Measurement Period Dates"
      and "Date Answer"(Discharge, "A0270 Discharge date") on or after day of "Date Answer"(Discharge, "A0220 Admission date")
      and not exists (
        "Discharge Records" Other
          where "Is Same Stay"(Other, Discharge)
            and "Replaces"(Other, Discharge)
      )

define "Measurement Period Dates":
  Interval[date from start of "Measurement Period", date from end of "Measurement Period"]

define function "Admission Record"(discharge ObservationScreeningAssessment):
  First(
    "Admission Records" Admission
      where "Is Same Stay"(Admission, discharge)
        and not exists (
          "Admission Records" Other
            where "Is Same Stay"(Other, Admission)
              and "Replaces"(Other, Admission)
        )
  )

// Records of one stay share the hospice and the admission date.
define function "Is Same Stay"(a ObservationScreeningAssessment, b ObservationScreeningAssessment):
  "Hospice"(a) = "Hospice"(b)
    and "Date Answer"(a, "A0220 Admission date") same day as "Date Answer"(b, "A0220 Admission date")

// The record submitted last is the one used.
define function "Replaces"(a ObservationScreeningAssessment, b ObservationScreeningAssessment):
  "Submission Second"(a) > "Submission Second"(b)
    or ( "Submission Second"(a) = "Submission Second"(b) and a.id > b.id )

define function "Submission Second"(record ObservationScreeningAssessment):
  Coalesce(difference in seconds between @2000-01-01T00:00:00.0Z and record.issued, minimum Integer)

define function "Hospice"(record ObservationScreeningAssessment):
  Coalesce(First(record.performer.reference), '')

define function "Is Under 18 At Admission"(record ObservationScreeningAssessment):
  Coalesce(AgeInYearsAt("Date Answer"(record, "A0220 Admission date")) < 18, false)

// ---------------------------------------------------------- 2. Care processes

// 1. Any one of the three preferences is enough.
define function "Preferences Addressed"(admission ObservationScreeningAssessment):
  "Asked Around Admission"(admission, "F2000A Asked about CPR", "F2000B Date asked about CPR")
    or "Asked Around Admission"(admission, "F2100A Asked about other life-sustaining treatment", "F2100B Date asked about other life-sustaining treatment")
    or "Asked Around Admission"(admission, "F2200A Asked about hospitalization", "F2200B Date asked about hospitalization")

// 2.
define function "Beliefs And Values Addressed"(admission ObservationScreeningAssessment):
  "Asked Around Admission"(admission, "F3000A Asked about spiritual concerns", "F3000B Date asked about spiritual concerns")

// 3. A tool is required only when the patient has pain.
define function "Pain Screened"(admission ObservationScreeningAssessment):
  "Days After"("Date Answer"(admission, "A0220 Admission date"), "Date Answer"(admission, "J0900B Date of pain screening")) <= 2
    and ( "Has No Pain"(admission)
        or ( "Has Pain"(admission)
            and "Is Any Of"("Coded Answer"(admission, "J0900D Pain tool"), { "Numeric tool", "Verbal descriptor tool", "Patient visual tool", "Staff observation tool" }) ) )

// 4.
define function "Pain Assessed Or No Pain"(admission ObservationScreeningAssessment):
  "Has No Pain"(admission)
    or ( "Has Pain"(admission)
        and "Days After"("Date Answer"(admission, "J0900B Date of pain screening"), "Date Answer"(admission, "J0910B Date of comprehensive pain assessment")) <= 1
        and Count("Pain Characteristics Assessed"(admission)) >= 5 )

// 5.
define function "Dyspnea Screened"(admission ObservationScreeningAssessment):
  "Days After"("Date Answer"(admission, "A0220 Admission date"), "Date Answer"(admission, "J2030B Date of dyspnea screening")) <= 2

// 6.
define function "Dyspnea Treated Or No Dyspnea"(admission ObservationScreeningAssessment):
  "Coded Answer"(admission, "J2030C Screened positive for dyspnea") ~ "No"
    or ( "Coded Answer"(admission, "J2030C Screened positive for dyspnea") ~ "Yes"
        and ( "Coded Answer"(admission, "J2040A Dyspnea treatment initiated") ~ "Declined treatment"
            or "Days After"("Date Answer"(admission, "J2030B Date of dyspnea screening"), "Date Answer"(admission, "J2040B Date dyspnea treatment initiated")) <= 1 ) )

// 7.
define function "Bowel Regimen Addressed Or No Scheduled Opioid"(admission ObservationScreeningAssessment):
  "Coded Answer"(admission, "N0500A Scheduled opioid") ~ "No"
    or ( "Coded Answer"(admission, "N0500A Scheduled opioid") ~ "Yes"
        and ( "Coded Answer"(admission, "N0520A Bowel regimen") ~ "Reason for no bowel regimen documented"
            or "Days After"("Date Answer"(admission, "N0500B Date of scheduled opioid"), "Date Answer"(admission, "N0520B Date of bowel regimen")) <= 1 ) )

define function "Has No Pain"(admission ObservationScreeningAssessment):
  "Coded Answer"(admission, "J0900C Pain severity") ~ "No pain"

define function "Has Pain"(admission ObservationScreeningAssessment):
  "Is Any Of"("Coded Answer"(admission, "J0900C Pain severity"), { "Mild pain", "Moderate pain", "Severe pain" })

// J0910C is a list of boxes: one component for each box checked.
define function "Pain Characteristics Assessed"(admission ObservationScreeningAssessment):
  ( { "Pain location",
    "Pain severity",
    "Pain character",
    "Pain duration",
    "Pain frequency",
    "What relieves or worsens pain",
    "Pain effect on function" } ) Characteristic
    where exists (
      admission.component Component
        where Component.code ~ "J0910C Pain assessment included"
          and (Component.value as Concept) ~ Characteristic
    )

// From 7 days before admission to 5 days after it. A refusal to discuss counts.
define function "Asked Around Admission"(admission ObservationScreeningAssessment, question Code, dateAsked Code):
  "Is Any Of"("Coded Answer"(admission, question), { "Asked, discussion occurred", "Asked, refused to discuss" })
    and "Days After"("Date Answer"(admission, "A0220 Admission date"), "Date Answer"(admission, dateAsked)) between -7 and 5

// ------------------------------------------------------------ Reading a record

// Negative when the second date comes first. Null when either date is missing.
define function "Days After"(earlier Date, later Date):
  difference in days between earlier and later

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
