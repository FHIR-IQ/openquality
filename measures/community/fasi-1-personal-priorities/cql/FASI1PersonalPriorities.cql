library FASI1PersonalPriorities version '0.1.0'

// Functional Assessment Standardized Items (FASI). One Observation is one completed
// assessment. Its components are the form's items, each with the LOINC code of the item.
// Item numbers such as GG0130A are those of the FASI form, version 1.1.

using QICore version '6.0.0'

include FHIRHelpers version '4.4.000' called FHIRHelpers

codesystem "LOINC": 'http://loinc.org'

// The assessment form, by version
code "FASI version 1.2": '106517-6' from "LOINC" display 'Functional assessment standardized items (FASI) - v1.2 during assessment period [CMS Assessment]'
code "FASI version 1.1": '105175-4' from "LOINC" display 'Functional assessment standardized items (FASI) - v1.1 during assessment period [CMS Assessment]'
code "FASI version 1.0": '94848-9' from "LOINC" display 'Functional assessment standardized items (FASI) - version 1.0 during assessment period [CMS Assessment]'

// Every activity has two answers: usual performance in the past three days, and
// most dependent performance in the past month.
// Self-Care Activities
code "GG0130A Eating, usual": '95019-6' from "LOINC" display 'Eating - usual functional ability during assessment period [CMS Assessment]'
code "GG0130A Eating, most dependent": '94933-9' from "LOINC" display 'Eating - most dependent performance during the past month [CMS Assessment]'
code "GG0130B Oral hygiene, usual": '95018-8' from "LOINC" display 'Oral hygiene - usual functional ability during assessment period [CMS Assessment]'
code "GG0130B Oral hygiene, most dependent": '94934-7' from "LOINC" display 'Oral hygiene - most dependent performance during the past month [CMS Assessment]'
code "GG0130CC Toileting hygiene, usual": '95017-0' from "LOINC" display 'Toileting hygiene - usual functional ability during assessment period [CMS Assessment]'
code "GG0130CC Toileting hygiene, most dependent": '95043-6' from "LOINC" display 'Toileting hygiene - most dependent performance during the past month [CMS Assessment]'
code "GG0130D Wash upper body, usual": '95016-2' from "LOINC" display 'Wash upper body - usual functional ability during assessment period [CMS Assessment]'
code "GG0130D Wash upper body, most dependent": '94935-4' from "LOINC" display 'Wash upper body - most dependent performance during the past month [CMS Assessment]'
code "GG0130EE Shower/bathe self, usual": '95015-4' from "LOINC" display 'Shower/bathe self - usual functional ability during assessment period [CMS Assessment]'
code "GG0130EE Shower/bathe self, most dependent": '94936-2' from "LOINC" display 'Shower/bathe self - most dependent performance during the past month [CMS Assessment]'
code "GG0130F Upper body dressing, usual": '95014-7' from "LOINC" display 'Upper body dressing - usual functional ability during assessment period [CMS Assessment]'
code "GG0130F Upper body dressing, most dependent": '94937-0' from "LOINC" display 'Upper body dressing - most dependent performance during the past month [CMS Assessment]'
code "GG0130G Lower body dressing, usual": '95013-9' from "LOINC" display 'Lower body dressing - usual functional ability during assessment period [CMS Assessment]'
code "GG0130G Lower body dressing, most dependent": '94938-8' from "LOINC" display 'Lower body dressing - most dependent performance during the past month [CMS Assessment]'
code "GG0130H Putting on/taking off footwear, usual": '95012-1' from "LOINC" display 'Putting on/taking off footwear - usual functional ability during assessment period [CMS Assessment]'
code "GG0130H Putting on/taking off footwear, most dependent": '94939-6' from "LOINC" display 'Putting on and taking off footwear - most dependent performance during the past month [CMS Assessment]'

// Bed Mobility And Transfer Activities
code "GG0170A Roll left and right, usual": '95011-3' from "LOINC" display 'Roll left and right - usual functional ability during assessment period [CMS Assessment]'
code "GG0170A Roll left and right, most dependent": '94940-4' from "LOINC" display 'Roll left and right - most dependent performance during the past month [CMS Assessment]'
code "GG0170B Sit to lying, usual": '95010-5' from "LOINC" display 'Sit to lying - usual functional ability during assessment period [CMS Assessment]'
code "GG0170B Sit to lying, most dependent": '94941-2' from "LOINC" display 'Sit to lying - most dependent performance during the past month [CMS Assessment]'
code "GG0170C Lying to sitting on side of bed, usual": '95009-7' from "LOINC" display 'Lying to sitting on side of bed - usual functional ability during assessment period [CMS Assessment]'
code "GG0170C Lying to sitting on side of bed, most dependent": '94942-0' from "LOINC" display 'Lying to sitting on side of bed - most dependent performance during the past month [CMS Assessment]'
code "GG0170D Sit to stand, usual": '95008-9' from "LOINC" display 'Sit to stand - usual functional ability during assessment period [CMS Assessment]'
code "GG0170D Sit to stand, most dependent": '94943-8' from "LOINC" display 'Sit to stand - most dependent performance during the past month [CMS Assessment]'
code "GG0170E Chair/bed-to-chair transfer, usual": '95007-1' from "LOINC" display 'Chair/bed-to-chair transfer - usual functional ability during assessment period [CMS Assessment]'
code "GG0170E Chair/bed-to-chair transfer, most dependent": '94944-6' from "LOINC" display 'Chair/bed-to-chair transfer - most dependent performance during the past month [CMS Assessment]'
code "GG0170F Toilet transfer, usual": '95006-3' from "LOINC" display 'Toilet transfer - usual functional ability during assessment period [CMS Assessment]'
code "GG0170F Toilet transfer, most dependent": '94945-3' from "LOINC" display 'Toilet transfer - most dependent performance during the past month [CMS Assessment]'
code "GG0170G Car transfer, usual": '95005-5' from "LOINC" display 'Car transfer - usual functional ability during assessment period [CMS Assessment]'
code "GG0170G Car transfer, most dependent": '94946-1' from "LOINC" display 'Car transfer - most dependent performance during the past month [CMS Assessment]'

// Walking Activities
code "GG0170I Walks 10 feet, usual": '95004-8' from "LOINC" display 'Walk 10 feet - usual functional ability during assessment period [CMS Assessment]'
code "GG0170I Walks 10 feet, most dependent": '94947-9' from "LOINC" display 'Walk 10 feet - most dependent performance during the past month [CMS Assessment]'
code "GG0170J Walks 50 feet with two turns, usual": '95003-0' from "LOINC" display 'Walk 50 feet with two turns - usual functional ability during assessment period [CMS Assessment]'
code "GG0170J Walks 50 feet with two turns, most dependent": '94948-7' from "LOINC" display 'Walk 50 feet with two turns - most dependent performance during the past month [CMS Assessment]'
code "GG0170K Walks 150 feet, usual": '95002-2' from "LOINC" display 'Walk 150 feet - usual functional ability during assessment period [CMS Assessment]'
code "GG0170K Walks 150 feet, most dependent": '94949-5' from "LOINC" display 'Walk 150 feet - most dependent performance during the past month [CMS Assessment]'
code "GG0170L Walks 10 feet on uneven surfaces, usual": '95001-4' from "LOINC" display 'Walking 10 feet on uneven surfaces - usual functional ability during assessment period [CMS Assessment]'
code "GG0170L Walks 10 feet on uneven surfaces, most dependent": '94950-3' from "LOINC" display 'Walking 10 feet on uneven surfaces - most dependent performance during the past month [CMS Assessment]'
code "GG0170M 1 step (curb), usual": '95000-6' from "LOINC" display 'Go up and down a curb/step - usual functional ability during assessment period [CMS Assessment]'
code "GG0170M 1 step (curb), most dependent": '94951-1' from "LOINC" display 'Go up and down a curb/step - most dependent performance during the past month [CMS Assessment]'
code "GG0170N 4 steps, usual": '94999-0' from "LOINC" display 'Go up and down 4 steps - usual functional ability during assessment period [CMS Assessment]'
code "GG0170N 4 steps, most dependent": '94952-9' from "LOINC" display 'Go up and down 4 steps - most dependent performance during the past month [CMS Assessment]'
code "GG0170O 12 steps, usual": '94998-2' from "LOINC" display 'Go up and down 12 steps - usual functional ability during assessment period [CMS Assessment]'
code "GG0170O 12 steps, most dependent": '94953-7' from "LOINC" display 'Go up and down 12 steps - most dependent performance during the past month [CMS Assessment]'
code "GG0170P Picking up object, usual": '94997-4' from "LOINC" display 'Picking up object - usual functional ability during assessment period [CMS Assessment]'
code "GG0170P Picking up object, most dependent": '94954-5' from "LOINC" display 'Picking up object - most dependent performance during the past month [CMS Assessment]'
code "GG0170U Walk indoors, usual": '94996-6' from "LOINC" display 'Walks indoors - usual functional ability during assessment period [CMS Assessment]'
code "GG0170U Walk indoors, most dependent": '94955-2' from "LOINC" display 'Walks indoors - most dependent performance during the past month [CMS Assessment]'
code "GG0170V Carries something in both hands, usual": '94995-8' from "LOINC" display 'Carries something in both hands - usual functional ability during assessment period [CMS Assessment]'
code "GG0170V Carries something in both hands, most dependent": '94956-0' from "LOINC" display 'Carries something in both hands - most dependent performance during the past month [CMS Assessment]'
code "GG0170W Walks for 15 minutes, usual": '94994-1' from "LOINC" display 'Walks for 15 minutes - usual functional ability during assessment period [CMS Assessment]'
code "GG0170W Walks for 15 minutes, most dependent": '94957-8' from "LOINC" display 'Walks for 15 minutes - most dependent performance during the past month [CMS Assessment]'
code "GG0170X Walks across a street, usual": '94993-3' from "LOINC" display 'Walks across a street - usual functional ability during assessment period [CMS Assessment]'
code "GG0170X Walks across a street, most dependent": '94958-6' from "LOINC" display 'Walks across a street - most dependent performance during the past month [CMS Assessment]'

// LOINC has one code for each of these, whichever chair the answer is about.
// Wheelchair Activities
code "GG0175B/G Wheel 50 feet with two turns, usual": '94992-5' from "LOINC" display 'Wheel 50 feet with two turns - usual functional ability during assessment period [CMS Assessment]'
code "GG0175B/G Wheel 50 feet with two turns, most dependent": '94959-4' from "LOINC" display 'Wheel 50 feet with two turns - most dependent performance during the past month [CMS Assessment]'
code "GG0175C/H Wheels 150 feet, usual": '94991-7' from "LOINC" display 'Wheel 150 feet - usual functional ability during assessment period [CMS Assessment]'
code "GG0175C/H Wheels 150 feet, most dependent": '94960-2' from "LOINC" display 'Wheel 150 feet - most dependent performance during the past month [CMS Assessment]'
code "GG0175D/I Wheels for 15 minutes, usual": '94990-9' from "LOINC" display 'Wheels for 15 minutes - usual functional ability during assessment period [CMS Assessment]'
code "GG0175D/I Wheels for 15 minutes, most dependent": '94961-0' from "LOINC" display 'Wheels for 15 minutes - most dependent performance during the past month [CMS Assessment]'
code "GG0175E/J Wheels across a street, usual": '94989-1' from "LOINC" display 'Wheels across a street - usual functional ability during assessment period [CMS Assessment]'
code "GG0175E/J Wheels across a street, most dependent": '94962-8' from "LOINC" display 'Wheels across a street - most dependent performance during the past month [CMS Assessment]'

// IADL Activities
code "GG0185A Makes a light cold meal, usual": '94976-8' from "LOINC" display 'Makes a light cold meal - usual functional ability during assessment period [CMS Assessment]'
code "GG0185A Makes a light cold meal, most dependent": '94963-6' from "LOINC" display 'Makes a light cold meal - most dependent performance during the past month [CMS Assessment]'
code "GG0185B Makes a light hot meal, usual": '94977-6' from "LOINC" display 'Makes a light hot meal - usual functional ability during assessment period [CMS Assessment]'
code "GG0185B Makes a light hot meal, most dependent": '94964-4' from "LOINC" display 'Makes a light hot meal - most dependent performance during the past month [CMS Assessment]'
code "GG0185C Light daily housework, usual": '94978-4' from "LOINC" display 'Light daily housework - usual functional ability during assessment period [CMS Assessment]'
code "GG0185C Light daily housework, most dependent": '94965-1' from "LOINC" display 'Light daily housework - most dependent performance during the past month [CMS Assessment]'
code "GG0185D Heavier periodic housework, usual": '94979-2' from "LOINC" display 'Heavier periodic housework - usual functional ability during assessment period [CMS Assessment]'
code "GG0185D Heavier periodic housework, most dependent": '94966-9' from "LOINC" display 'Heavier periodic housework - most dependent performance during the past month [CMS Assessment]'
code "GG0185E Light shopping, usual": '94980-0' from "LOINC" display 'Light shopping - usual functional ability during assessment period [CMS Assessment]'
code "GG0185E Light shopping, most dependent": '94967-7' from "LOINC" display 'Light shopping- most dependent performance during the past month [CMS Assessment]'
code "GG0185F Telephone-answering call, usual": '94981-8' from "LOINC" display 'Answering telephone call - usual functional ability during assessment period [CMS Assessment]'
code "GG0185F Telephone-answering call, most dependent": '94968-5' from "LOINC" display 'Answering telephone call - most dependent performance during the past month [CMS Assessment]'
code "GG0185G Telephone-placing call, usual": '94982-6' from "LOINC" display 'Placing telephone call - usual functional ability during assessment period [CMS Assessment]'
code "GG0185G Telephone-placing call, most dependent": '94969-3' from "LOINC" display 'Placing telephone call - most dependent performance during the past month [CMS Assessment]'
code "GG0185H Medication management-oral medications, usual": '94983-4' from "LOINC" display 'Medication management.oral medications - usual functional ability during assessment period [CMS Assessment]'
code "GG0185H Medication management-oral medications, most dependent": '94970-1' from "LOINC" display 'Medication management.oral medications - most dependent performance during the past month [CMS Assessment]'
code "GG0185I Medication management-inhalant/mist medications, usual": '94984-2' from "LOINC" display 'Medication management.inhalant/mist medications - usual functional ability during assessment period [CMS Assessment]'
code "GG0185I Medication management-inhalant/mist medications, most dependent": '94971-9' from "LOINC" display 'Medication management.inhalant/mist medications - most dependent performance during the past month [CMS Assessment]'
code "GG0185J Medication management-injectable medications, usual": '94985-9' from "LOINC" display 'Medication management.injectable medications - usual functional ability during assessment period [CMS Assessment]'
code "GG0185J Medication management-injectable medications, most dependent": '94972-7' from "LOINC" display 'Medication management.injectable medications - most dependent performance during the past month [CMS Assessment]'
code "GG0185K Simple financial management, usual": '94986-7' from "LOINC" display 'Simple financial management - usual functional ability during assessment period [CMS Assessment]'
code "GG0185K Simple financial management, most dependent": '94973-5' from "LOINC" display 'Simple financial management - most dependent performance during the past month [CMS Assessment]'
code "GG0185L Complex financial management, usual": '94987-5' from "LOINC" display 'Complex financial management - usual functional ability during assessment period [CMS Assessment]'
code "GG0185L Complex financial management, most dependent": '94974-3' from "LOINC" display 'Complex financial management - most dependent performance during the past month [CMS Assessment]'

// Questions that open or close a part of the form
code "GG0170HH Does the person walk": '94932-1' from "LOINC" display 'Does the patient walk during assessment period [CMS Assessment]'
code "GG0175A Uses a manual wheelchair": '95021-2' from "LOINC" display 'Manual wheelchair use during assessment period [CMS Assessment]'
code "GG0175F Uses a motorized wheelchair or scooter": '95022-0' from "LOINC" display 'Motorized wheelchair/scooter use during assessment period [CMS Assessment]'
code "Yes": 'LA33-6' from "LOINC" display 'Yes'

// Personal priorities, up to two in each area, in the words of the person
code "GG0135 Self-care priorities": '94876-0' from "LOINC" display 'Self-care priorities for the next 6 months during assessment period [CMS Assessment]'
code "GG0180 Mobility priorities": '94877-8' from "LOINC" display 'Mobility priorities for the next 6 months during assessment period [CMS Assessment]'
code "GG0190 IADL priorities": '94878-6' from "LOINC" display 'Instrumental activities of daily living priorities for the next 6 months during assessment period [CMS Assessment]'

// Answers that show a need
code "05 Setup or cleanup assistance": 'LA10073-7' from "LOINC" display 'Setup or clean-up assistance - Helper sets up or cleans up; patient completes activity. Helper assists only prior to or following the activity.'
code "04 Supervision or touching assistance": 'LA28225-3' from "LOINC" display 'Supervision or touching assistance - Helper provides verbal cues and/or touching/steadying and/or contact guard assistance as patient completes activity. Assistance may be provided throughout the activity or intermittently.'
code "03 Partial or moderate assistance": 'LA10055-4' from "LOINC" display 'Partial/moderate assistance - Helper does less than half the effort. Helper lifts, holds, or supports trunk or limbs, but provides less than half the effort.'
code "02 Substantial or maximal assistance": 'LA11759-0' from "LOINC" display 'Substantial/maximal assistance - Helper does more than half the effort. Helper lifts or holds trunk or limbs and provides more than half the effort.'
code "01 Dependent": 'LA27665-1' from "LOINC" display 'Dependent - Helper does all of the effort. Patient does none of the effort to complete the activity. Or, the assistance of 2 or more helpers is required for the patient to complete the activity.'
code "88 Not attempted, medical condition or safety": 'LA26735-3' from "LOINC" display 'Not attempted due to medical condition or safety concerns'
concept "Needs Help": { "05 Setup or cleanup assistance", "04 Supervision or touching assistance", "03 Partial or moderate assistance", "02 Substantial or maximal assistance", "01 Dependent", "88 Not attempted, medical condition or safety" }

parameter "Measurement Period" Interval<DateTime>

context Patient

// ---- Populations ----

define "Initial Population":
  "Latest Assessment" is not null
    and AgeInYearsAt(date from "Assessment Time"("Latest Assessment")) >= 18

define "Denominator":
  "Initial Population"
    and "Number Of Needs" >= 1

define "Numerator":
  "Denominator"
    and "Number Of Personal Priorities" >= Min({ "Number Of Needs", 3 })

// ---- The assessment ----

define "Completed Assessments":
  [ObservationScreeningAssessment] Assessment
    where Assessment.status in { 'final', 'amended', 'corrected' }
      and (Assessment.code ~ "FASI version 1.2"
        or Assessment.code ~ "FASI version 1.1"
        or Assessment.code ~ "FASI version 1.0")
      and "Assessment Time"(Assessment) during day of "Measurement Period"

define "Latest Assessment":
  Last("Completed Assessments" Assessment
      sort by (effective as DateTime)
  )

define function "Assessment Time"(Assessment ObservationScreeningAssessment):
  Assessment.effective as DateTime

// ---- Needs ----

define "Number Of Needs":
  "Number Of Self-Care Needs"
    + "Number Of Bed Mobility And Transfer Needs"
    + "Number Of Walking Needs"
    + "Number Of Wheelchair Needs"
    + "Number Of IADL Needs"

define "Number Of Self-Care Needs":
  Count("Self-Care Activities" Activity where "Has Need"(Activity.usual, Activity.mostDependent))

define "Number Of Bed Mobility And Transfer Needs":
  Count("Bed Mobility And Transfer Activities" Activity where "Has Need"(Activity.usual, Activity.mostDependent))

// Walking items count only when the form says that the person walks.
define "Number Of Walking Needs":
  if "Answered Yes"("GG0170HH Does the person walk")
    then Count("Walking Activities" Activity where "Has Need"(Activity.usual, Activity.mostDependent))
    else 0

define "Number Of IADL Needs":
  Count("IADL Activities" Activity where "Has Need"(Activity.usual, Activity.mostDependent))

// The form asks about each kind of chair separately, but both parts share their LOINC
// codes. A person who uses both has the same component twice, once for each chair.
define "Number Of Wheelchair Needs":
  Coalesce(
    Sum("Wheelchair Activities" Activity
        return all Min({
          "Number Of Chair Kinds Used",
          Max({ "Count Of Need Answers"(Activity.usual), "Count Of Need Answers"(Activity.mostDependent) })
        })),
    0)

define "Number Of Chair Kinds Used":
  (if "Answered Yes"("GG0175A Uses a manual wheelchair") then 1 else 0)
    + (if "Answered Yes"("GG0175F Uses a motorized wheelchair or scooter") then 1 else 0)

define function "Has Need"(usual System.Code, mostDependent System.Code):
  "Count Of Need Answers"(usual) > 0
    or "Count Of Need Answers"(mostDependent) > 0

define function "Count Of Need Answers"(item System.Code):
  Count("Latest Assessment".component Component
      where Component.code ~ item
        and (Component.value as Concept) ~ "Needs Help"
  )

define function "Answered Yes"(item System.Code):
  exists ("Latest Assessment".component Component
      where Component.code ~ item
        and (Component.value as Concept) ~ "Yes"
  )

// ---- Personal priorities ----

// One component is one priority. A box left empty is not a priority.
define "Number Of Personal Priorities":
  Count("Latest Assessment".component Component
      where (Component.code ~ "GG0135 Self-care priorities"
          or Component.code ~ "GG0180 Mobility priorities"
          or Component.code ~ "GG0190 IADL priorities")
        and Matches(Component.value as String, '[\\s\\S]*\\S[\\s\\S]*')
  )

// ---- The activities of the form ----

define "Self-Care Activities":
  { Tuple { usual: "GG0130A Eating, usual", mostDependent: "GG0130A Eating, most dependent" },
    Tuple { usual: "GG0130B Oral hygiene, usual", mostDependent: "GG0130B Oral hygiene, most dependent" },
    Tuple { usual: "GG0130CC Toileting hygiene, usual", mostDependent: "GG0130CC Toileting hygiene, most dependent" },
    Tuple { usual: "GG0130D Wash upper body, usual", mostDependent: "GG0130D Wash upper body, most dependent" },
    Tuple { usual: "GG0130EE Shower/bathe self, usual", mostDependent: "GG0130EE Shower/bathe self, most dependent" },
    Tuple { usual: "GG0130F Upper body dressing, usual", mostDependent: "GG0130F Upper body dressing, most dependent" },
    Tuple { usual: "GG0130G Lower body dressing, usual", mostDependent: "GG0130G Lower body dressing, most dependent" },
    Tuple { usual: "GG0130H Putting on/taking off footwear, usual", mostDependent: "GG0130H Putting on/taking off footwear, most dependent" } }

define "Bed Mobility And Transfer Activities":
  { Tuple { usual: "GG0170A Roll left and right, usual", mostDependent: "GG0170A Roll left and right, most dependent" },
    Tuple { usual: "GG0170B Sit to lying, usual", mostDependent: "GG0170B Sit to lying, most dependent" },
    Tuple { usual: "GG0170C Lying to sitting on side of bed, usual", mostDependent: "GG0170C Lying to sitting on side of bed, most dependent" },
    Tuple { usual: "GG0170D Sit to stand, usual", mostDependent: "GG0170D Sit to stand, most dependent" },
    Tuple { usual: "GG0170E Chair/bed-to-chair transfer, usual", mostDependent: "GG0170E Chair/bed-to-chair transfer, most dependent" },
    Tuple { usual: "GG0170F Toilet transfer, usual", mostDependent: "GG0170F Toilet transfer, most dependent" },
    Tuple { usual: "GG0170G Car transfer, usual", mostDependent: "GG0170G Car transfer, most dependent" } }

define "Walking Activities":
  { Tuple { usual: "GG0170I Walks 10 feet, usual", mostDependent: "GG0170I Walks 10 feet, most dependent" },
    Tuple { usual: "GG0170J Walks 50 feet with two turns, usual", mostDependent: "GG0170J Walks 50 feet with two turns, most dependent" },
    Tuple { usual: "GG0170K Walks 150 feet, usual", mostDependent: "GG0170K Walks 150 feet, most dependent" },
    Tuple { usual: "GG0170L Walks 10 feet on uneven surfaces, usual", mostDependent: "GG0170L Walks 10 feet on uneven surfaces, most dependent" },
    Tuple { usual: "GG0170M 1 step (curb), usual", mostDependent: "GG0170M 1 step (curb), most dependent" },
    Tuple { usual: "GG0170N 4 steps, usual", mostDependent: "GG0170N 4 steps, most dependent" },
    Tuple { usual: "GG0170O 12 steps, usual", mostDependent: "GG0170O 12 steps, most dependent" },
    Tuple { usual: "GG0170P Picking up object, usual", mostDependent: "GG0170P Picking up object, most dependent" },
    Tuple { usual: "GG0170U Walk indoors, usual", mostDependent: "GG0170U Walk indoors, most dependent" },
    Tuple { usual: "GG0170V Carries something in both hands, usual", mostDependent: "GG0170V Carries something in both hands, most dependent" },
    Tuple { usual: "GG0170W Walks for 15 minutes, usual", mostDependent: "GG0170W Walks for 15 minutes, most dependent" },
    Tuple { usual: "GG0170X Walks across a street, usual", mostDependent: "GG0170X Walks across a street, most dependent" } }

define "Wheelchair Activities":
  { Tuple { usual: "GG0175B/G Wheel 50 feet with two turns, usual", mostDependent: "GG0175B/G Wheel 50 feet with two turns, most dependent" },
    Tuple { usual: "GG0175C/H Wheels 150 feet, usual", mostDependent: "GG0175C/H Wheels 150 feet, most dependent" },
    Tuple { usual: "GG0175D/I Wheels for 15 minutes, usual", mostDependent: "GG0175D/I Wheels for 15 minutes, most dependent" },
    Tuple { usual: "GG0175E/J Wheels across a street, usual", mostDependent: "GG0175E/J Wheels across a street, most dependent" } }

define "IADL Activities":
  { Tuple { usual: "GG0185A Makes a light cold meal, usual", mostDependent: "GG0185A Makes a light cold meal, most dependent" },
    Tuple { usual: "GG0185B Makes a light hot meal, usual", mostDependent: "GG0185B Makes a light hot meal, most dependent" },
    Tuple { usual: "GG0185C Light daily housework, usual", mostDependent: "GG0185C Light daily housework, most dependent" },
    Tuple { usual: "GG0185D Heavier periodic housework, usual", mostDependent: "GG0185D Heavier periodic housework, most dependent" },
    Tuple { usual: "GG0185E Light shopping, usual", mostDependent: "GG0185E Light shopping, most dependent" },
    Tuple { usual: "GG0185F Telephone-answering call, usual", mostDependent: "GG0185F Telephone-answering call, most dependent" },
    Tuple { usual: "GG0185G Telephone-placing call, usual", mostDependent: "GG0185G Telephone-placing call, most dependent" },
    Tuple { usual: "GG0185H Medication management-oral medications, usual", mostDependent: "GG0185H Medication management-oral medications, most dependent" },
    Tuple { usual: "GG0185I Medication management-inhalant/mist medications, usual", mostDependent: "GG0185I Medication management-inhalant/mist medications, most dependent" },
    Tuple { usual: "GG0185J Medication management-injectable medications, usual", mostDependent: "GG0185J Medication management-injectable medications, most dependent" },
    Tuple { usual: "GG0185K Simple financial management, usual", mostDependent: "GG0185K Simple financial management, most dependent" },
    Tuple { usual: "GG0185L Complex financial management, usual", mostDependent: "GG0185L Complex financial management, most dependent" } }
