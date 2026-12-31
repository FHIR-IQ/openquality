library IRFDischargeMobilityScore version '0.1.0'

// Stays in an inpatient rehabilitation facility in which the patient's mobility score at
// discharge is at least the score the published regression expects for that patient.
// One Observation is one IRF-PAI record, which covers one stay from admission to
// discharge. Its components are the IRF-PAI items. The coefficients and the diagnosis
// lists at the end are copied from the files CMS publishes with the measure.

using QICore version '6.0.0'

include FHIRHelpers version '4.4.000' called FHIRHelpers

codesystem "LOINC": 'http://loinc.org'

// IRF-PAI record: one code for the whole instrument in each version
code "IRF-PAI v4.4": '113114-3' from "LOINC" display 'Inpatient Rehabilitation Facility - Patient Assessment Instrument - version 4.4 during assessment period [CMS Assessment]'
code "IRF-PAI v4.2": '103991-6' from "LOINC" display 'CMS - Inpatient Rehabilitation Facility - Patient Assessment Instrument (IRF-PAI) - version 4.2 during assessment period [CMS Assessment]'

// Sections. The admission and the discharge answer to one item have the same LOINC code, so the
// component also carries the code of its section.
code "Admission items": '93171-7' from "LOINC" display 'Quality Indicators - Admission'
code "Discharge items": '93172-5' from "LOINC" display 'Quality Indicators - Discharge'
code "Admission impairment": '85405-9' from "LOINC" display 'Impairment Group - Admission'

// Items that define the stay
code "Item 12 Admission date": '52455-3' from "LOINC" display 'Admission date'
code "Item 40 Discharge date": '52525-3' from "LOINC" display 'Discharge date'
code "A1400 Payer information": '52556-8' from "LOINC" display 'Payment sources'
code "Original Medicare": 'LA6259-1' from "LOINC" display 'Medicare (traditional fee-for-service)'
code "Medicare Advantage": 'LA27554-7' from "LOINC" display 'Medicare (managed care/Part C/Medicare Advantage)'

// How the stay ended
code "Item 41 Left against medical advice": '85411-7' from "LOINC" display 'Patient discharged against medical advice?'
code "Item 44C Discharged alive": '85415-8' from "LOINC" display 'Was the patient discharged alive?'
code "Item 44D Discharge destination": '55128-3' from "LOINC" display 'Patient\'s discharge destination/living setting'
code "Short-term general hospital": 'LA27337-7' from "LOINC" display 'Short-term General Hospital'
code "Long-term care hospital": 'LA10000-0' from "LOINC" display 'Long-Term Care Hospital (LTCH)'
code "Psychiatric facility": 'LA27347-6' from "LOINC" display 'Inpatient Psychiatric Facility'
code "Critical access hospital": 'LA30261-4' from "LOINC" display 'Critical Access Hospital (CAH)'
code "Hospice at home": 'LA27341-9' from "LOINC" display 'Hospice (home)'
code "Hospice in a facility": 'LA30259-8' from "LOINC" display 'Hospice (medical facility)'
code "Yes": 'LA33-6' from "LOINC" display 'Yes'
code "No": 'LA32-8' from "LOINC" display 'No'

// Impairment and diagnoses
code "Item 21A Impairment group": '85845-6' from "LOINC" display 'Impairment Group'
code "Item 22 Etiologic diagnosis": '52797-8' from "LOINC" display 'Etiologic Diagnosis'
code "Item 24 Comorbid conditions": '75618-9' from "LOINC" display 'Comorbid Conditions'

// Section GG items at admission and at discharge
code "GG0170A Roll left and right": '95011-3' from "LOINC" display 'Roll left and right'
code "GG0170B Sit to lying": '95010-5' from "LOINC" display 'Sit to lying'
code "GG0170C Lying to sitting": '95009-7' from "LOINC" display 'Lying to sitting on side of bed'
code "GG0170D Sit to stand": '95008-9' from "LOINC" display 'Sit to stand'
code "GG0170E Chair or bed transfer": '95007-1' from "LOINC" display 'Chair/bed-to-chair transfer'
code "GG0170F Toilet transfer": '95006-3' from "LOINC" display 'Toilet transfer'
code "GG0170G Car transfer": '95005-5' from "LOINC" display 'Car transfer'
code "GG0170I Walk 10 feet": '95004-8' from "LOINC" display 'Walk 10 feet'
code "GG0170J Walk 50 feet": '95003-0' from "LOINC" display 'Walk 50 feet with two turns'
code "GG0170K Walk 150 feet": '95002-2' from "LOINC" display 'Walk 150 feet'
code "GG0170L Walk on uneven surface": '95001-4' from "LOINC" display 'Walking 10 feet on uneven surfaces'
code "GG0170M One step": '95000-6' from "LOINC" display '1 step (curb)'
code "GG0170N 4 steps": '94999-0' from "LOINC" display '4 steps'
code "GG0170O 12 steps": '94998-2' from "LOINC" display '12 steps'
code "GG0170P Pick up object": '94997-4' from "LOINC" display 'Picking up object'
code "GG0170R Wheel 50 feet": '94992-5' from "LOINC" display 'Wheel 50 feet with two turns'
code "GG0170S Wheel 150 feet": '94991-7' from "LOINC" display 'Wheel 150 feet'

// Answers of the Section GG items, named by the two digits on the form
code "Level 6": 'LA9983-3' from "LOINC" display 'Independent'
code "Level 5": 'LA10073-7' from "LOINC" display 'Setup or clean-up assistance'
code "Level 4": 'LA28225-3' from "LOINC" display 'Supervision or touching assistance'
code "Level 3": 'LA10055-4' from "LOINC" display 'Partial/moderate assistance'
code "Level 2": 'LA11759-0' from "LOINC" display 'Substantial/maximal assistance'
code "Level 1": 'LA27665-1' from "LOINC" display 'Dependent'
code "Not attempted 07": 'LA10058-8' from "LOINC" display 'Patient refused'
code "Not attempted 09": 'LA28226-1' from "LOINC" display 'Not applicable'
code "Not attempted 10": 'LA28227-9' from "LOINC" display 'Not attempted due to environmental limitations'
code "Not attempted 88": 'LA26735-3' from "LOINC" display 'Not attempted due to medical condition or safety concerns'

// Other admission items that the expected score uses
code "GG0100B Walking indoors before": '85071-9' from "LOINC" display 'Indoor Mobility (Ambulation)'
code "Dependent before": 'LA30365-3' from "LOINC" display 'Dependent'
code "Some help before": 'LA30364-6' from "LOINC" display 'Needed some help'
code "GG0100C Stairs before": '85072-7' from "LOINC" display 'Stairs'
code "GG0100D Cognition before": '85073-5' from "LOINC" display 'Functional Cognition'
code "GG0110 Prior device use": '83234-5' from "LOINC" display 'Prior Device Use'
code "Manual wheelchair": 'LA18363-4' from "LOINC" display 'Manual wheelchair'
code "Motorized wheelchair or scooter": 'LA26730-4' from "LOINC" display 'Motorized wheelchair and/or scooter'
code "Mechanical lift": 'LA11549-5' from "LOINC" display 'Mechanical lift'
code "Walker": 'LA10117-2' from "LOINC" display 'Walker'
code "Orthotics or prosthetics": 'LA10046-3' from "LOINC" display 'Orthotics/Prosthetics'
code "BB0700 Expression": '95737-3' from "LOINC" display 'Expression of Ideas and Wants'
code "Expression 1": 'LA11713-7' from "LOINC" display 'Rarely/Never expresses self or speech is very difficult to understand'
code "Expression 2": 'LA9972-6' from "LOINC" display 'Frequently exhibits difficulty with expressing needs and ideas'
code "Expression 3": 'LA9966-8' from "LOINC" display 'Exhibits some difficulty with expressing needs and ideas'
code "BB0800 Understanding": '95740-7' from "LOINC" display 'Understanding Verbal and Non-Verbal Content'
code "Understanding 1": 'LA81-5' from "LOINC" display 'Rarely/never understands'
code "Understanding 2": 'LA10083-6' from "LOINC" display 'Sometimes understands: understands only basic conversations or simple, direct phrases. Frequently requires cues to understand'
code "Understanding 3": 'LA10113-1' from "LOINC" display 'Usually understands: understands most conversations, but misses some part/intent of message. Requires cues at times to understand'
code "C0500 BIMS score": '103704-3' from "LOINC" display 'BIMS Summary Score'
code "C0900 Recall": '95743-1' from "LOINC" display 'Memory/Recall Ability'
code "Recalled season": 'LA9962-7' from "LOINC" display 'Current season'
code "Recalled room": 'LA9998-1' from "LOINC" display 'Location of own room'
code "Recalled staff": 'LA10085-1' from "LOINC" display 'Staff names and faces'
code "Recalled place": 'LA26728-8' from "LOINC" display 'That they are in a hospital/hospital unit'
code "Recalled none": 'LA26729-6' from "LOINC" display 'None of the above were recalled'
code "H0350 Bladder continence": '95735-7' from "LOINC" display 'Bladder Continence'
code "Bladder 2": 'LA26834-4' from "LOINC" display 'Incontinent less than daily'
code "Bladder 3": 'LA9979-1' from "LOINC" display 'Incontinent daily (at least once a day)'
code "Bladder 4": 'LA9934-6' from "LOINC" display 'Always incontinent'
code "H0400 Bowel continence": '95736-5' from "LOINC" display 'Bowel Continence'
code "Bowel 1": 'LA11048-8' from "LOINC" display 'Occasionally incontinent (one episode of bowel incontinence)'
code "Bowel 2": 'LA11049-6' from "LOINC" display 'Frequently incontinent (2 or more episodes of bowel incontinence, but at least one continent bowel movement)'
code "Bowel 3": 'LA11050-4' from "LOINC" display 'Always incontinent (no episodes of continent bowel movements)'
code "J1750 History of falls": '52552-7' from "LOINC" display 'History of Falls. Has the patient had two or more falls in the past year or any fall with injury in the past year?'
code "J2000 Prior surgery": '83274-1' from "LOINC" display 'Prior Surgery'
code "K0520 Nutrition on admission": '93178-2' from "LOINC" display 'Nutritional Approaches - On Admission.'
code "Intravenous feeding": 'LA18604-1' from "LOINC" display 'Parenteral/IV feeding'
code "Feeding tube": 'LA30294-5' from "LOINC" display 'Feeding tube'
code "M0300B1 Stage 2 ulcers": '55124-2' from "LOINC" display 'Number of Stage 2 pressure ulcers'
code "M0300C1 Stage 3 ulcers": '55125-9' from "LOINC" display 'Number of Stage 3 pressure ulcers'
code "M0300D1 Stage 4 ulcers": '55126-7' from "LOINC" display 'Number of Stage 4 pressure ulcers'
code "M0300E1 Unstageable, dressing": '54893-3' from "LOINC" display 'Number of unstageable pressure ulcers/injuries due to non-removable dressing/device'
code "M0300F1 Unstageable, slough": '54946-9' from "LOINC" display 'Number of unstageable pressure ulcers due to coverage of wound bed by slough and/or eschar'
code "M0300G1 Deep tissue injuries": '54950-1' from "LOINC" display 'Number of unstageable pressure injuries presenting as deep tissue injury'
code "Item 25A Height": '103692-0' from "LOINC" display 'Height on admission (in inches)'
code "Item 26A Weight": '103693-8' from "LOINC" display 'Weight on admission (in pounds)'

parameter "Measurement Period" Interval<DateTime>

context Patient

// ---------------------------------------------------------------- Populations

define "Initial Population":
  "IRF Stays" Stay
    return all Stay.observation

define "Denominator":
  "Initial Population"

define "Denominator Exclusions":
  "IRF Stays" Stay
    where "Is Excluded"(Stay.observation, Stay.admissionDate, Stay.dischargeDate)
    return all Stay.observation

define "Numerator":
  "Scored Stays" Stay
    where Stay.dischargeScore >= Stay.expectedScore
    return all Stay.observation

// The scores behind the numerator, for each stay that is not excluded. Eight decimals, so
// that a difference in how an engine adds decimals cannot decide a tie.
define "Scored Stays":
  "Included Stays" Stay
    let usesWheelchair: "Uses Wheelchair"(Stay.observation),
      admissionScore: "Score"(Stay.observation, "Admission items", usesWheelchair),
      dischargeScore: "Score"(Stay.observation, "Discharge items", usesWheelchair)
    return all Tuple {
      observation: Stay.observation,
      admissionScore: ToDecimal(admissionScore),
      dischargeScore: ToDecimal(dischargeScore),
      expectedScore: "Expected Score"("Indicators"(Stay.observation, Stay.admissionDate), ToDecimal(admissionScore), Stay.dischargeDate)
    }

define "Included Stays":
  "IRF Stays" Stay
    where not "Is Excluded"(Stay.observation, Stay.admissionDate, Stay.dischargeDate)

// -------------------------------------------------------- 1. IRF-PAI records

define "IRF-PAI Observations":
  [ObservationScreeningAssessment: { "IRF-PAI v4.4", "IRF-PAI v4.2" }] Record
    where Record.status in { 'final', 'amended', 'corrected' }

// Records of Medicare patients discharged in the target period. Of several records with
// the same facility and admission date, the one with the latest discharge sorts first,
// then the one issued last, then the one whose id sorts last. The models in this library start with discharges of October 1, 2025.
define "Medicare Records":
  "IRF-PAI Observations" Observation
    let admissionDate: "Date Answer"(Observation, "Item 12 Admission date"),
      dischargeDate: "Date Answer"(Observation, "Item 40 Discharge date")
    where admissionDate is not null
      and dischargeDate during Interval[date from start of "Measurement Period", date from end of "Measurement Period"]
      and dischargeDate same day or after @2025-10-01
      and exists ( ("Coded Answers"(Observation, "A1400 Payer information")) Payer
          where Payer ~ "Original Medicare"
            or Payer ~ "Medicare Advantage"
      )
    return all Tuple {
      observation: Observation,
      facility: Coalesce(First(Observation.performer.reference), ''),
      admissionDate: admissionDate,
      dischargeDate: dischargeDate,
      dischargeDay: difference in days between @2000-01-01 and dischargeDate,
      issuedSecond: Coalesce(difference in seconds between @2000-01-01T00:00:00.0Z and Observation.issued, minimum Integer),
      recordId: Observation.id
    }
    // Whole numbers only. Some engines do not see two equal dates as a tie.
    sort by dischargeDay desc, issuedSecond desc, recordId desc

// ------------------------------------------------------------------ 2. Stays

define "Records Without Duplicates":
  ( "Positions"(Count("Medicare Records")) ) Position
    let record: "Medicare Records"[Position]
    where not exists ( ("Positions"(Count("Medicare Records"))) Better
        where Better < Position
          and "Medicare Records"[Better].facility = record.facility
          and "Medicare Records"[Better].admissionDate = record.admissionDate
    )
    return all record

// Two stays in one facility overlap when the later one starts before the earlier one
// ends. Neither can be trusted, so both are left out.
define "IRF Stays":
  "Records Without Duplicates" Stay
    where not exists ( "Records Without Duplicates" Other
        where Other.facility = Stay.facility
          and ( ( Other.admissionDate after Stay.admissionDate
                and Other.admissionDate before Stay.dischargeDate
            )
              or ( Other.admissionDate before Stay.admissionDate
                  and Stay.admissionDate before Other.dischargeDate
              )
          )
    )

// ------------------------------------------------------------- 3. Exclusions

define function "Is Excluded"(record ObservationScreeningAssessment, admissionDate Date, dischargeDate Date):
  "Is Incomplete"(record, admissionDate, dischargeDate)
    or "Has Excluded Condition"(record, dischargeDate)
    or Coalesce(AgeInYearsAt(admissionDate) < 18, false)
    or "Is Discharged To Hospice"(record)

define function "Is Incomplete"(record ObservationScreeningAssessment, admissionDate Date, dischargeDate Date):
  exists ( ("Coded Answers"(record, "Item 44D Discharge destination")) Destination
      where Destination ~ "Short-term general hospital"
        or Destination ~ "Long-term care hospital"
        or Destination ~ "Psychiatric facility"
        or Destination ~ "Critical access hospital"
  )
    or "Coded Answer"(record, "Item 44C Discharged alive") ~ "No"
    or "Coded Answer"(record, "Item 41 Left against medical advice") ~ "Yes"
    or difference in days between admissionDate and dischargeDate < 3

define function "Is Discharged To Hospice"(record ObservationScreeningAssessment):
  exists ( ("Coded Answers"(record, "Item 44D Discharge destination")) Destination
      where Destination ~ "Hospice at home"
        or Destination ~ "Hospice in a facility"
  )

// Coma, persistent vegetative state, complete tetraplegia, locked-in state, or severe
// anoxic brain damage, edema or compression, from the impairment group or a diagnosis.
define function "Has Excluded Condition"(record ObservationScreeningAssessment, dischargeDate Date):
  Coalesce("Impairment Group"(record) in { '0004.1221', '0004.1222', '0004.2221', '0004.2222' }, false)
    or exists ( ( flatten { "Diagnosis Codes"(record, "Item 22 Etiologic diagnosis"), "Diagnosis Codes"(record, "Item 24 Comorbid conditions") } ) DiagnosisCode
        where DiagnosisCode in "Excluded Condition Codes"
          or ( DiagnosisCode in "Excluded Condition Codes Added October 2026"
              and dischargeDate same day or after @2026-10-01
          )
    )

// ------------------------------------------------- 4. Mobility score

// Fifteen values, so from 15 to 90. For a patient who uses a wheelchair the two wheeling
// items count twice and take the place of the four walking items.
define function "Mobility Items"(usesWheelchair Boolean):
  if usesWheelchair then
    { "GG0170A Roll left and right",
      "GG0170B Sit to lying",
      "GG0170C Lying to sitting",
      "GG0170D Sit to stand",
      "GG0170E Chair or bed transfer",
      "GG0170F Toilet transfer",
      "GG0170G Car transfer",
      "GG0170R Wheel 50 feet",
      "GG0170R Wheel 50 feet",
      "GG0170S Wheel 150 feet",
      "GG0170S Wheel 150 feet",
      "GG0170M One step",
      "GG0170N 4 steps",
      "GG0170O 12 steps",
      "GG0170P Pick up object" }
  else
    { "GG0170A Roll left and right",
      "GG0170B Sit to lying",
      "GG0170C Lying to sitting",
      "GG0170D Sit to stand",
      "GG0170E Chair or bed transfer",
      "GG0170F Toilet transfer",
      "GG0170G Car transfer",
      "GG0170I Walk 10 feet",
      "GG0170J Walk 50 feet",
      "GG0170K Walk 150 feet",
      "GG0170L Walk on uneven surface",
      "GG0170M One step",
      "GG0170N 4 steps",
      "GG0170O 12 steps",
      "GG0170P Pick up object" }

// Anything but a level from 1 to 6 counts as 1.
define function "Score"(record ObservationScreeningAssessment, section Code, usesWheelchair Boolean):
  Sum(( "Mobility Items"(usesWheelchair) ) Item
      return all Coalesce("Level"("Item Answer"(record, Item, section)), 1)
  )

// The patient did not walk 10 feet at admission or at discharge, and has a level for wheeling
// 50 or 150 feet at either time.
define function "Uses Wheelchair"(record ObservationScreeningAssessment):
  "Is Not Attempted"("Item Answer"(record, "GG0170I Walk 10 feet", "Admission items"))
    and "Is Not Attempted"("Item Answer"(record, "GG0170I Walk 10 feet", "Discharge items"))
    and ( "Level"("Item Answer"(record, "GG0170R Wheel 50 feet", "Admission items")) is not null
        or "Level"("Item Answer"(record, "GG0170R Wheel 50 feet", "Discharge items")) is not null
        or "Level"("Item Answer"(record, "GG0170S Wheel 150 feet", "Admission items")) is not null
        or "Level"("Item Answer"(record, "GG0170S Wheel 150 feet", "Discharge items")) is not null
    )

// 6 is independent and 1 is fully dependent. Null for a code that says the activity was
// not attempted, for a dash and for an item without an answer.
define function "Level"(answer Concept):
  case
    when answer ~ "Level 6" then 6
    when answer ~ "Level 5" then 5
    when answer ~ "Level 4" then 4
    when answer ~ "Level 3" then 3
    when answer ~ "Level 2" then 2
    when answer ~ "Level 1" then 1
    else null
  end

define function "Is Not Attempted"(answer Concept):
  answer ~ "Not attempted 07"
    or answer ~ "Not attempted 09"
    or answer ~ "Not attempted 10"
    or answer ~ "Not attempted 88"

// --------------------------------------------------------- 5. Expected score

// Intercept, plus each coefficient times its covariate, and at most 90.
define function "Expected Score"(indicators List<String>, admissionScore Decimal, dischargeDate Date):
  Min({ 90.0,
    Round("Weighted Sum"("Expected Score Model",
        "Expected Score Covariates"(indicators, admissionScore),
        if dischargeDate before @2026-10-01 then 0 else 1
      ), 8) })

define function "Expected Score Covariates"(indicators List<String>, admissionScore Decimal):
  flatten {
    { Tuple { name: 'Intercept', value: 1.0 },
      Tuple { name: 'Admission score', value: admissionScore },
      Tuple { name: 'Admission score squared', value: admissionScore * admissionScore } },
    indicators Indicator return all Tuple { name: Indicator, value: 1.0 },
    // Only the diagnosis groups have a coefficient under this name.
    indicators Indicator return all Tuple { name: Indicator & ' by admission score', value: admissionScore }
  }

// Each coefficient times its covariate, added up. A covariate that is not listed is 0.
define function "Weighted Sum"(model List<Tuple { covariate String, values List<Decimal> }>, covariates List<Tuple { name String, value Decimal }>, column Integer):
  Sum(model Row
      let value: First(covariates Covariate where Covariate.name = Row.covariate return all Covariate.value)
      where value is not null
      return all Row.values[column] * value
  )

// The names of the covariates that are 1 for this patient. All of them describe the
// patient at or before admission.
define function "Indicators"(record ObservationScreeningAssessment, admissionDate Date):
  flatten {
    { "Diagnosis Group"("Impairment Group"(record)) },
    "Comorbidities"("Diagnosis Codes"(record, "Item 24 Comorbid conditions"), "Diagnosis Codes"(record, "Item 22 Etiologic diagnosis"), "Impairment Group"(record)),
    "Admission Findings"(record, AgeInYearsAt(admissionDate))
  }

define function "Admission Findings"(record ObservationScreeningAssessment, age Integer):
  ( {
      Tuple { name: 'Age under 35', applies: age < 35 },
      Tuple { name: 'Age 35 to 44', applies: age between 35 and 44 },
      Tuple { name: 'Age 45 to 54', applies: age between 45 and 54 },
      Tuple { name: 'Age 55 to 64', applies: age between 55 and 64 },
      Tuple { name: 'Age 75 to 84', applies: age between 75 and 84 },
      Tuple { name: 'Age 85 to 90', applies: age between 85 and 90 },
      Tuple { name: 'Age over 90', applies: age > 90 },
      Tuple { name: 'Prior surgery', applies: "Admission Answer"(record, "J2000 Prior surgery") ~ "Yes" },
      Tuple { name: 'Walking indoors before: dependent', applies: "Admission Answer"(record, "GG0100B Walking indoors before") ~ "Dependent before" },
      Tuple { name: 'Walking indoors before: some help', applies: "Admission Answer"(record, "GG0100B Walking indoors before") ~ "Some help before" },
      Tuple { name: 'Stairs before: dependent', applies: "Admission Answer"(record, "GG0100C Stairs before") ~ "Dependent before" },
      Tuple { name: 'Stairs before: some help', applies: "Admission Answer"(record, "GG0100C Stairs before") ~ "Some help before" },
      Tuple { name: 'Cognition before: dependent', applies: "Admission Answer"(record, "GG0100D Cognition before") ~ "Dependent before" },
      Tuple { name: 'Used walker', applies: "Admits"(record, "GG0110 Prior device use", "Walker") },
      Tuple { name: 'Used wheelchair or scooter', applies: "Admits"(record, "GG0110 Prior device use", "Manual wheelchair")
        or "Admits"(record, "GG0110 Prior device use", "Motorized wheelchair or scooter") },
      Tuple { name: 'Used mechanical lift', applies: "Admits"(record, "GG0110 Prior device use", "Mechanical lift") },
      Tuple { name: 'Used orthotics or prosthetics', applies: "Admits"(record, "GG0110 Prior device use", "Orthotics or prosthetics") },
      Tuple { name: 'Stage 2 pressure ulcer', applies: "Admission Count"(record, "M0300B1 Stage 2 ulcers") >= 1 },
      Tuple { name: 'Stage 3, 4 or unstageable pressure ulcer', applies: "Admission Count"(record, "M0300C1 Stage 3 ulcers") >= 1
        or "Admission Count"(record, "M0300D1 Stage 4 ulcers") >= 1
        or "Admission Count"(record, "M0300E1 Unstageable, dressing") >= 1
        or "Admission Count"(record, "M0300F1 Unstageable, slough") >= 1
        or "Admission Count"(record, "M0300G1 Deep tissue injuries") >= 1 },
      Tuple { name: 'Cognition moderately impaired', applies: "Admission Count"(record, "C0500 BIMS score") between 8 and 12
        or "Recalled"(record) >= 2 },
      Tuple { name: 'Cognition severely impaired', applies: "Admission Count"(record, "C0500 BIMS score") <= 7
        or "Recalled"(record) = 1
        or "Admits"(record, "C0900 Recall", "Recalled none") },
      Tuple { name: 'Communication impaired', applies: "Admission Answer"(record, "BB0700 Expression") ~ "Expression 1"
        or "Admission Answer"(record, "BB0700 Expression") ~ "Expression 2"
        or "Admission Answer"(record, "BB0800 Understanding") ~ "Understanding 1"
        or "Admission Answer"(record, "BB0800 Understanding") ~ "Understanding 2" },
      Tuple { name: 'Communication mildly impaired', applies: "Admission Answer"(record, "BB0700 Expression") ~ "Expression 3"
        or "Admission Answer"(record, "BB0800 Understanding") ~ "Understanding 3" },
      Tuple { name: 'Bladder incontinent', applies: "Admission Answer"(record, "H0350 Bladder continence") ~ "Bladder 2"
        or "Admission Answer"(record, "H0350 Bladder continence") ~ "Bladder 3"
        or "Admission Answer"(record, "H0350 Bladder continence") ~ "Bladder 4" },
      Tuple { name: 'Bowel always incontinent', applies: "Admission Answer"(record, "H0400 Bowel continence") ~ "Bowel 3" },
      Tuple { name: 'Bowel sometimes incontinent', applies: "Admission Answer"(record, "H0400 Bowel continence") ~ "Bowel 1"
        or "Admission Answer"(record, "H0400 Bowel continence") ~ "Bowel 2" },
      Tuple { name: 'Falls', applies: "Admission Answer"(record, "J1750 History of falls") ~ "Yes" },
      Tuple { name: 'Tube or intravenous feeding', applies: "Admits"(record, "K0520 Nutrition on admission", "Intravenous feeding")
        or "Admits"(record, "K0520 Nutrition on admission", "Feeding tube") },
      Tuple { name: 'Low BMI', applies: "BMI"(record) between 12.0 and 19.0 }
  } ) Finding
    where Finding.applies
    return all Finding.name

// Exactly one group. A missing or unlisted impairment group counts as hip or knee
// replacement, the reference group, as the manual says.
define function "Diagnosis Group"(impairment String):
  case
    when impairment in { '0001.1', '0001.2', '0001.3', '0001.4', '0001.9' } then 'Stroke'
    when impairment in { '0002.1', '0002.9' } then 'Non-traumatic brain dysfunction'
    when impairment in { '0002.21', '0002.22', '0014.1', '0014.2' } then 'Traumatic brain dysfunction'
    when impairment in { '0004.110', '0004.111', '0004.112', '0004.120', '0004.1211', '0004.1212', '0004.130' } then 'Non-traumatic spinal cord dysfunction'
    when impairment in { '0004.210', '0004.211', '0004.212', '0004.220', '0004.2211', '0004.2212', '0004.230', '0014.3' } then 'Traumatic spinal cord dysfunction'
    when impairment in { '0003.1', '0003.2' } then 'Progressive neurological'
    when impairment in { '0003.3', '0003.4', '0003.5', '0003.8', '0003.9' } then 'Other neurological'
    when impairment in { '0008.2', '0008.3', '0008.4', '0008.11', '0008.12', '0014.9' } then 'Fractures and multiple trauma'
    when impairment in { '0005.1', '0005.2', '0005.3', '0005.4', '0005.5', '0005.6', '0005.7', '0005.9' } then 'Amputation'
    when impairment in { '0006.1', '0006.2', '0006.9', '0007.1', '0007.2', '0007.3', '0007.9', '0008.9' } then 'Other orthopedic'
    when impairment in { '0009', '0010.1', '0010.9', '0016', '0017.4', '0017.51', '0017.52' } then 'Debility and cardiorespiratory'
    when impairment in { '0011', '0012.1', '0012.9', '0013', '0015', '0017.1', '0017.2', '0017.31', '0017.32', '0017.6', '0017.7', '0017.8', '0017.9' } then 'Medically complex'
    else 'Hip or knee replacement'
  end

// A comorbidity counts unless the reason for the stay is already the same condition.
define function "Comorbidities"(comorbidCodes List<String>, etiologicCodes List<String>, impairment String):
  "Comorbidity Covariates" Comorbidity
    where exists ( Comorbidity.codes Listed where Listed in comorbidCodes )
      and not ( "Diagnosis Group"(impairment) in Comorbidity.notInGroups )
      and not Coalesce(impairment in Comorbidity.notWithImpairments, false)
      and not exists ( etiologicCodes Etiologic where Etiologic in Comorbidity.notWithEtiologies )
    return all Comorbidity.name

define "Comorbidity Covariates":
  { Tuple { name: 'HCC 6', codes: "HCC 6 Codes", notInGroups: List<String>{ }, notWithImpairments: { '0017.1' }, notWithEtiologies: List<String>{ } },
    Tuple { name: 'HCC 8', codes: "HCC 8 Codes", notInGroups: List<String>{ }, notWithImpairments: { '0017.2' }, notWithEtiologies: List<String>{ } },
    Tuple { name: 'HCC 9', codes: "HCC 9 Codes", notInGroups: List<String>{ }, notWithImpairments: { '0017.2' }, notWithEtiologies: List<String>{ } },
    Tuple { name: 'HCC 10', codes: "HCC 10 Codes", notInGroups: List<String>{ }, notWithImpairments: { '0017.2' }, notWithEtiologies: List<String>{ } },
    Tuple { name: 'HCC 18', codes: "HCC 18 Codes", notInGroups: List<String>{ }, notWithImpairments: { '0017.31', '0017.32' }, notWithEtiologies: List<String>{ } },
    Tuple { name: 'HCC 19', codes: "HCC 19 Codes", notInGroups: List<String>{ }, notWithImpairments: { '0017.31', '0017.32' }, notWithEtiologies: List<String>{ } },
    Tuple { name: 'HCC 39', codes: "HCC 39 Codes", notInGroups: List<String>{ }, notWithImpairments: { '0017.1', '0017.7' }, notWithEtiologies: List<String>{ } },
    Tuple { name: 'HCC 46', codes: "HCC 46 Codes", notInGroups: List<String>{ }, notWithImpairments: List<String>{ }, notWithEtiologies: List<String>{ } },
    Tuple { name: 'HCC 51', codes: "HCC 51 Codes", notInGroups: List<String>{ }, notWithImpairments: { '0002.1', '0002.9' }, notWithEtiologies: List<String>{ } },
    Tuple { name: 'HCC 52', codes: "HCC 52 Codes", notInGroups: List<String>{ }, notWithImpairments: { '0002.1', '0002.9' }, notWithEtiologies: List<String>{ } },
    Tuple { name: 'HCC 57', codes: "HCC 57 Codes", notInGroups: List<String>{ }, notWithImpairments: List<String>{ }, notWithEtiologies: List<String>{ } },
    Tuple { name: 'HCC 58', codes: "HCC 58 Codes", notInGroups: List<String>{ }, notWithImpairments: List<String>{ }, notWithEtiologies: List<String>{ } },
    Tuple { name: 'HCC 59', codes: "HCC 59 Codes", notInGroups: List<String>{ }, notWithImpairments: List<String>{ }, notWithEtiologies: List<String>{ } },
    Tuple { name: 'HCC 60', codes: "HCC 60 Codes", notInGroups: List<String>{ }, notWithImpairments: List<String>{ }, notWithEtiologies: List<String>{ } },
    Tuple { name: 'HCC 70', codes: "HCC 70 Codes", notInGroups: { 'Non-traumatic spinal cord dysfunction', 'Traumatic spinal cord dysfunction' }, notWithImpairments: List<String>{ }, notWithEtiologies: List<String>{ } },
    Tuple { name: 'HCC 71', codes: "HCC 71 Codes", notInGroups: { 'Non-traumatic spinal cord dysfunction', 'Traumatic spinal cord dysfunction' }, notWithImpairments: List<String>{ }, notWithEtiologies: List<String>{ } },
    Tuple { name: 'HCC 72', codes: "HCC 72 Codes", notInGroups: { 'Non-traumatic spinal cord dysfunction', 'Traumatic spinal cord dysfunction' }, notWithImpairments: List<String>{ }, notWithEtiologies: List<String>{ } },
    Tuple { name: 'HCC 73', codes: "HCC 73 Codes", notInGroups: List<String>{ }, notWithImpairments: { '0003.8', '0003.9' }, notWithEtiologies: List<String>{ } },
    Tuple { name: 'HCC 74', codes: "HCC 74 Codes", notInGroups: List<String>{ }, notWithImpairments: { '0003.5' }, notWithEtiologies: List<String>{ } },
    Tuple { name: 'HCC 76', codes: "HCC 76 Codes", notInGroups: List<String>{ }, notWithImpairments: { '0003.8' }, notWithEtiologies: List<String>{ } },
    Tuple { name: 'HCC 77', codes: "HCC 77 Codes", notInGroups: List<String>{ }, notWithImpairments: { '0003.1' }, notWithEtiologies: List<String>{ } },
    Tuple { name: 'HCC 78', codes: "HCC 78 Codes", notInGroups: List<String>{ }, notWithImpairments: { '0003.2' }, notWithEtiologies: { 'G10' } },
    Tuple { name: 'HCC 79', codes: "HCC 79 Codes", notInGroups: List<String>{ }, notWithImpairments: List<String>{ }, notWithEtiologies: List<String>{ } },
    Tuple { name: 'HCC 88', codes: "HCC 88 Codes", notInGroups: List<String>{ }, notWithImpairments: { '0009' }, notWithEtiologies: List<String>{ } },
    Tuple { name: 'HCC 99, 100, 103', codes: "HCC 99, 100, 103 Codes", notInGroups: { 'Stroke' }, notWithImpairments: List<String>{ }, notWithEtiologies: List<String>{ } },
    Tuple { name: 'HCC 106', codes: "HCC 106 Codes", notInGroups: List<String>{ }, notWithImpairments: { '0017.4' }, notWithEtiologies: List<String>{ } },
    Tuple { name: 'HCC 114', codes: "HCC 114 Codes", notInGroups: List<String>{ }, notWithImpairments: { '0017.51', '0017.52' }, notWithEtiologies: List<String>{ } },
    Tuple { name: 'HCC 115', codes: "HCC 115 Codes", notInGroups: List<String>{ }, notWithImpairments: { '0017.51', '0017.52' }, notWithEtiologies: List<String>{ } },
    Tuple { name: 'HCC 122', codes: "HCC 122 Codes", notInGroups: List<String>{ }, notWithImpairments: List<String>{ }, notWithEtiologies: List<String>{ } },
    Tuple { name: 'HCC 134, 136', codes: "HCC 134, 136 Codes", notInGroups: List<String>{ }, notWithImpairments: { '0017.9' }, notWithEtiologies: { 'N185' } },
    Tuple { name: 'HCC 135', codes: "HCC 135 Codes", notInGroups: List<String>{ }, notWithImpairments: { '0017.9' }, notWithEtiologies: List<String>{ } },
    Tuple { name: 'HCC 137', codes: "HCC 137 Codes", notInGroups: List<String>{ }, notWithImpairments: List<String>{ }, notWithEtiologies: { 'N181', 'N182', 'N183', 'N1830', 'N1831', 'N1832', 'N184', 'N189' } },
    Tuple { name: 'HCC 138', codes: "HCC 138 Codes", notInGroups: List<String>{ }, notWithImpairments: List<String>{ }, notWithEtiologies: { 'N181', 'N182', 'N183', 'N1830', 'N1831', 'N1832', 'N184', 'N189' } },
    Tuple { name: 'HCC 161', codes: "HCC 161 Codes", notInGroups: List<String>{ }, notWithImpairments: { '0017.7' }, notWithEtiologies: List<String>{ } },
    Tuple { name: 'HCC 162', codes: "HCC 162 Codes", notInGroups: List<String>{ }, notWithImpairments: { '0011' }, notWithEtiologies: List<String>{ } },
    Tuple { name: 'HCC 170', codes: "HCC 170 Codes", notInGroups: List<String>{ }, notWithImpairments: { '0008.11', '0008.12', '0008.3', '0008.51', '0008.52' }, notWithEtiologies: List<String>{ } },
    Tuple { name: 'HCC 176', codes: "HCC 176 Codes", notInGroups: { 'Hip or knee replacement' }, notWithImpairments: { '0017.8' }, notWithEtiologies: List<String>{ } },
    Tuple { name: 'HCC 186', codes: "HCC 186 Codes", notInGroups: List<String>{ }, notWithImpairments: { '0017.8', '0017.9' }, notWithEtiologies: List<String>{ } },
    Tuple { name: 'HCC 189', codes: "HCC 189 Codes", notInGroups: { 'Amputation' }, notWithImpairments: List<String>{ }, notWithEtiologies: List<String>{ } } }

// How many of the four facts in C0900 the patient recalled.
define function "Recalled"(record ObservationScreeningAssessment):
  Count(( { "Admits"(record, "C0900 Recall", "Recalled season"),
      "Admits"(record, "C0900 Recall", "Recalled room"),
      "Admits"(record, "C0900 Recall", "Recalled staff"),
      "Admits"(record, "C0900 Recall", "Recalled place") } ) Fact
      where Fact
      return all Fact
  )

// Pounds and inches, to one decimal. Null when either is missing or the height is 0.
define function "BMI"(record ObservationScreeningAssessment):
  First(({ "Measured"(record, "Item 25A Height", '[in_i]') }) Height
      where Height > 0.0
      return all Round("Measured"(record, "Item 26A Weight", '[lb_av]') * 703.0 / (Height * Height), 1)
  )

// ------------------------------------------------------------------ Functions
// A dash carries no answer, so these return null or an empty list for it, as for an item
// that is absent.

define function "Item Components"(record ObservationScreeningAssessment, item Code, section Code):
  record.component Component
    where Component.code ~ item
      and Component.code ~ section

define function "Item Answers"(record ObservationScreeningAssessment, item Code, section Code):
  ( ( "Item Components"(record, item, section) ) Component
      return all Component.value as Concept
  ) Answer
    where Answer is not null

define function "Item Answer"(record ObservationScreeningAssessment, item Code, section Code):
  First("Item Answers"(record, item, section))

define function "Admission Answer"(record ObservationScreeningAssessment, item Code):
  "Item Answer"(record, item, "Admission items")

// Whether an admission item that allows several answers has this one.
define function "Admits"(record ObservationScreeningAssessment, item Code, answer Code):
  exists ( ("Item Answers"(record, item, "Admission items")) Given
      where Given ~ answer
  )

define function "Admission Count"(record ObservationScreeningAssessment, item Code):
  First(( "Item Components"(record, item, "Admission items") ) Component
      return all Component.value as Integer
  )

define function "Impairment Group"(record ObservationScreeningAssessment):
  First(( "Item Components"(record, "Item 21A Impairment group", "Admission impairment") ) Component
      return all Component.value as String
  )

// ICD-10-CM codes without the point.
define function "Diagnosis Codes"(record ObservationScreeningAssessment, item Code):
  flatten ( ("Coded Answers"(record, item)) Diagnosis
      return all ( Diagnosis.codes Coding
          where Coding.system = 'http://hl7.org/fhir/sid/icd-10-cm'
          return all Upper(Combine(Split(Coding.code, '.'), ''))
      )
  )

define function "Measured"(record ObservationScreeningAssessment, item Code, unit String):
  First(( record.component Component
        where Component.code ~ item
        return all Component.value as Quantity
    ) Amount
      where Amount.unit = unit
      return all Amount.value
  )

define function "Coded Answers"(record ObservationScreeningAssessment, item Code):
  ( record.component Component
      where Component.code ~ item
      return all Component.value as Concept
  ) Answer
    where Answer is not null

define function "Coded Answer"(record ObservationScreeningAssessment, item Code):
  First("Coded Answers"(record, item))

define function "Date Answer"(record ObservationScreeningAssessment, item Code):
  date from First(record.component Component
      where Component.code ~ item
      return all Component.value as DateTime
  )

// 0, 1, ... size - 1
define function "Positions"(size Integer):
  if size < 1 then List<Integer>{ }
    else ( expand { Interval[0, size - 1] } ) Unit
      return all start of Unit

// ------------------------------------------------------- Published coefficients

// Table RA-7. First value: Update ID 9, discharges from October 1, 2025 to
// September 30, 2026. Second value: Update ID 10, discharges from October 1, 2026.
define "Expected Score Model":
  { Tuple { covariate: 'Intercept',                                               values: { 43.40119664, 43.4556 } },
    Tuple { covariate: 'Age under 35',                                            values: { -1.37403752, -1.431 } },
    Tuple { covariate: 'Age 35 to 44',                                            values: { -1.11196613, -0.853 } },
    Tuple { covariate: 'Age 45 to 54',                                            values: { -0.39625726, -0.4227 } },
    Tuple { covariate: 'Age 55 to 64',                                            values: { -0.38865863, -0.1524 } },
    Tuple { covariate: 'Age 75 to 84',                                            values: { -0.64989522, -0.5701 } },
    Tuple { covariate: 'Age 85 to 90',                                            values: { -1.89904547, -1.847 } },
    Tuple { covariate: 'Age over 90',                                             values: { -3.61290903, -3.6046 } },
    Tuple { covariate: 'Admission score',                                         values: { 1.65451599, 1.6993 } },
    Tuple { covariate: 'Admission score squared',                                 values: { -0.01570474, -0.0165 } },
    Tuple { covariate: 'Stroke',                                                  values: { -21.07178228, -20.882 } },
    Tuple { covariate: 'Non-traumatic brain dysfunction',                         values: { -11.27355906, -11.1002 } },
    Tuple { covariate: 'Traumatic brain dysfunction',                             values: { -6.91721893, -6.9919 } },
    Tuple { covariate: 'Non-traumatic spinal cord dysfunction',                   values: { -14.60202906, -14.097 } },
    Tuple { covariate: 'Traumatic spinal cord dysfunction',                       values: { -18.05016519, -19.6675 } },
    Tuple { covariate: 'Progressive neurological',                                values: { -12.32989947, -12.9863 } },
    Tuple { covariate: 'Other neurological',                                      values: { -10.30653193, -10.4515 } },
    Tuple { covariate: 'Fractures and multiple trauma',                           values: { -6.88481676, -6.7591 } },
    Tuple { covariate: 'Amputation',                                              values: { -16.46116789, -16.7409 } },
    Tuple { covariate: 'Other orthopedic',                                        values: { -9.84285907, -9.925 } },
    Tuple { covariate: 'Debility and cardiorespiratory',                          values: { -9.14998959, -8.8059 } },
    Tuple { covariate: 'Medically complex',                                       values: { -11.33786765, -11.3703 } },
    Tuple { covariate: 'Stroke by admission score',                               values: { 0.39574248, 0.3984 } },
    Tuple { covariate: 'Non-traumatic brain dysfunction by admission score',      values: { 0.20487461, 0.2124 } },
    Tuple { covariate: 'Traumatic brain dysfunction by admission score',          values: { 0.09861923, 0.109 } },
    Tuple { covariate: 'Non-traumatic spinal cord dysfunction by admission score', values: { 0.2524918, 0.2412 } },
    Tuple { covariate: 'Traumatic spinal cord dysfunction by admission score',    values: { 0.32012473, 0.3624 } },
    Tuple { covariate: 'Progressive neurological by admission score',             values: { 0.16913953, 0.2008 } },
    Tuple { covariate: 'Other neurological by admission score',                   values: { 0.23375528, 0.2492 } },
    Tuple { covariate: 'Fractures and multiple trauma by admission score',        values: { 0.09792459, 0.1003 } },
    Tuple { covariate: 'Amputation by admission score',                           values: { 0.10860342, 0.125 } },
    Tuple { covariate: 'Other orthopedic by admission score',                     values: { 0.15935705, 0.1715 } },
    Tuple { covariate: 'Debility and cardiorespiratory by admission score',       values: { 0.17861487, 0.1745 } },
    Tuple { covariate: 'Medically complex by admission score',                    values: { 0.18255062, 0.1826 } },
    Tuple { covariate: 'Prior surgery',                                           values: { 0.49748, 0.5351 } },
    Tuple { covariate: 'Walking indoors before: dependent',                       values: { -7.15857715, -7.098 } },
    Tuple { covariate: 'Walking indoors before: some help',                       values: { -2.93549612, -2.8991 } },
    Tuple { covariate: 'Stairs before: dependent',                                values: { -0.44589605, -0.3802 } },
    Tuple { covariate: 'Stairs before: some help',                                values: { 0.53938007, 0.665 } },
    Tuple { covariate: 'Cognition before: dependent',                             values: { -2.1236078, -1.5507 } },
    Tuple { covariate: 'Used walker',                                             values: { -0.62717146, -0.5705 } },
    Tuple { covariate: 'Used wheelchair or scooter',                              values: { -3.73333698, -3.4924 } },
    Tuple { covariate: 'Used mechanical lift',                                    values: { -2.84420935, -1.5949 } },
    Tuple { covariate: 'Used orthotics or prosthetics',                           values: { -0.39099479, -0.4386 } },
    Tuple { covariate: 'Stage 2 pressure ulcer',                                  values: { -2.19664876, -1.9399 } },
    Tuple { covariate: 'Stage 3, 4 or unstageable pressure ulcer',                values: { -3.01972417, -2.7493 } },
    Tuple { covariate: 'Cognition moderately impaired',                           values: { -1.62173025, -1.7413 } },
    Tuple { covariate: 'Cognition severely impaired',                             values: { -4.28254225, -4.5103 } },
    Tuple { covariate: 'Communication impaired',                                  values: { -1.22704343, -0.8746 } },
    Tuple { covariate: 'Communication mildly impaired',                           values: { -0.29335189, 0.01 } },
    Tuple { covariate: 'Bladder incontinent',                                     values: { -1.89029768, -1.6337 } },
    Tuple { covariate: 'Bowel always incontinent',                                values: { -5.82896396, -6.1289 } },
    Tuple { covariate: 'Bowel sometimes incontinent',                             values: { -2.76218493, -2.467 } },
    Tuple { covariate: 'Falls',                                                   values: { -0.55432482, -0.4317 } },
    Tuple { covariate: 'Tube or intravenous feeding',                             values: { -2.0613988, -2.0122 } },
    Tuple { covariate: 'Low BMI',                                                 values: { -0.69384342, -0.6476 } },
    Tuple { covariate: 'HCC 6',                                                   values: { -0.95897871, -0.7161 } },
    Tuple { covariate: 'HCC 8',                                                   values: { -2.74368416, -2.95 } },
    Tuple { covariate: 'HCC 9',                                                   values: { -1.21609414, -1.4194 } },
    Tuple { covariate: 'HCC 10',                                                  values: { -0.85044837, -0.7155 } },
    Tuple { covariate: 'HCC 18',                                                  values: { -0.26537582, -0.5419 } },
    Tuple { covariate: 'HCC 19',                                                  values: { -0.10959325, -0.1118 } },
    Tuple { covariate: 'HCC 39',                                                  values: { -2.3227166, -2.3269 } },
    Tuple { covariate: 'HCC 46',                                                  values: { -0.66408224, -0.4088 } },
    Tuple { covariate: 'HCC 51',                                                  values: { -3.28560102, -2.7018 } },
    Tuple { covariate: 'HCC 52',                                                  values: { -1.5071016, -1.4747 } },
    Tuple { covariate: 'HCC 57',                                                  values: { -0.5835218, -0.8186 } },
    Tuple { covariate: 'HCC 58',                                                  values: { -1.19297631, -4.281 } },
    Tuple { covariate: 'HCC 59',                                                  values: { -0.20960169, -0.3008 } },
    Tuple { covariate: 'HCC 60',                                                  values: { -0.4334172, -1.0294 } },
    Tuple { covariate: 'HCC 70',                                                  values: { -6.79915925, -6.6424 } },
    Tuple { covariate: 'HCC 71',                                                  values: { -6.73872703, -7.3948 } },
    Tuple { covariate: 'HCC 72',                                                  values: { -1.94816776, -2.0509 } },
    Tuple { covariate: 'HCC 73',                                                  values: { -3.52984511, -4.7928 } },
    Tuple { covariate: 'HCC 74',                                                  values: { -4.09712182, -5.0449 } },
    Tuple { covariate: 'HCC 76',                                                  values: { -4.98626398, -4.1231 } },
    Tuple { covariate: 'HCC 77',                                                  values: { -2.51278352, -1.9236 } },
    Tuple { covariate: 'HCC 78',                                                  values: { -2.38647719, -2.383 } },
    Tuple { covariate: 'HCC 79',                                                  values: { -0.69375127, -0.7772 } },
    Tuple { covariate: 'HCC 88',                                                  values: { 0.00928503, -0.4844 } },
    Tuple { covariate: 'HCC 99, 100, 103',                                        values: { -3.66792716, -4.1109 } },
    Tuple { covariate: 'HCC 106',                                                 values: { -2.71242012, -2.3222 } },
    Tuple { covariate: 'HCC 114',                                                 values: { -0.91531649, -1.2585 } },
    Tuple { covariate: 'HCC 115',                                                 values: { 0.55359979, 0.7979 } },
    Tuple { covariate: 'HCC 122',                                                 values: { -2.10186322, -2.3585 } },
    Tuple { covariate: 'HCC 134, 136',                                            values: { -2.59122408, -2.3957 } },
    Tuple { covariate: 'HCC 135',                                                 values: { -1.52495678, -1.5789 } },
    Tuple { covariate: 'HCC 137',                                                 values: { -0.55971125, -0.4382 } },
    Tuple { covariate: 'HCC 138',                                                 values: { -0.02168448, -0.0188 } },
    Tuple { covariate: 'HCC 161',                                                 values: { -1.22511672, -1.357 } },
    Tuple { covariate: 'HCC 162',                                                 values: { 0.63706188, -1.9586 } },
    Tuple { covariate: 'HCC 170',                                                 values: { -3.27127423, -4.6191 } },
    Tuple { covariate: 'HCC 176',                                                 values: { -4.5471513, -2.4176 } },
    Tuple { covariate: 'HCC 186',                                                 values: { -1.03595475, -0.6785 } },
    Tuple { covariate: 'HCC 189',                                                 values: { -2.53873913, -2.7749 } } }

// ----------------------------------------------------- Published code lists

// The lists have no decimal point. The first two are Table B-1 of the manual.

// codes: icd-10-cm
define "Excluded Condition Codes":
  { 'B150', 'B160', 'B162', 'B1711', 'B190', 'B1911', 'B1921', 'E035', 'E0801', 'E0811', 'E08641', 'E0901',
    'E0911', 'E09641', 'E1011', 'E10641', 'E1101', 'E1111', 'E11641', 'E1301', 'E1311', 'E13641', 'E15', 'G8251',
    'G8253', 'G835', 'G931', 'G935', 'G936', 'K7041', 'K7111', 'K7201', 'K7211', 'K7291', 'P915', 'R4020',
    'R402113', 'R402114', 'R402123', 'R402124', 'R402213', 'R402214', 'R402223', 'R402224', 'R402313', 'R402314', 'R402323', 'R402324',
    'R402333', 'R402334', 'R402343', 'R402344', 'R402433', 'R402434', 'R402443', 'R402444', 'R403', 'S06A1XA', 'S06A1XD', 'S06A1XS',
    'S14111A', 'S14111D', 'S14112A', 'S14112D', 'S14113A', 'S14113D', 'S14114A', 'S14114D', 'S14115A', 'S14115D', 'S14116A', 'S14116D',
    'S14117A', 'S14117D', 'S14118A', 'S14118D', 'S14119A', 'S14119D' }

// codes: icd-10-cm
define "Excluded Condition Codes Added October 2026":
  { 'R402A' }

// codes: icd-10-cm
define "HCC 6 Codes":
  { 'A072', 'A310', 'A312', 'B250', 'B251', 'B252', 'B258', 'B259', 'B371', 'B377', 'B3781', 'B440',
    'B441', 'B442', 'B447', 'B4489', 'B449', 'B450', 'B451', 'B452', 'B453', 'B457', 'B458', 'B459',
    'B460', 'B461', 'B462', 'B463', 'B464', 'B465', 'B468', 'B469', 'B484', 'B488', 'B582', 'B583',
    'B59' }

// codes: icd-10-cm
define "HCC 8 Codes":
  { 'C770', 'C771', 'C772', 'C774', 'C775', 'C778', 'C7800', 'C7801', 'C7802', 'C781', 'C782', 'C7830',
    'C7839', 'C784', 'C785', 'C786', 'C787', 'C7880', 'C7889', 'C7900', 'C7901', 'C7902', 'C7910', 'C7911',
    'C7919', 'C7931', 'C7932', 'C7940', 'C7949', 'C7951', 'C7952', 'C7960', 'C7961', 'C7962', 'C7963', 'C7970',
    'C7971', 'C7972', 'C7989', 'C799', 'C7B00', 'C7B01', 'C7B02', 'C7B03', 'C7B04', 'C7B09', 'C7B1', 'C7B8',
    'C800', 'C9100', 'C9101', 'C9102', 'C9200', 'C9201', 'C9202', 'C9240', 'C9241', 'C9242', 'C9250', 'C9251',
    'C9252', 'C9260', 'C9261', 'C9262', 'C92A0', 'C92A1', 'C92A2', 'C9300', 'C9301', 'C9302', 'C9400', 'C9401',
    'C9402', 'C9420', 'C9421', 'C9422', 'C9440', 'C9441', 'C9442', 'C9500', 'C9501', 'C9502' }

// codes: icd-10-cm
define "HCC 9 Codes":
  { 'C153', 'C154', 'C155', 'C158', 'C159', 'C160', 'C161', 'C162', 'C163', 'C164', 'C165', 'C166',
    'C168', 'C169', 'C170', 'C171', 'C172', 'C173', 'C178', 'C179', 'C220', 'C221', 'C222', 'C223',
    'C224', 'C227', 'C228', 'C229', 'C23', 'C240', 'C241', 'C248', 'C249', 'C250', 'C251', 'C252',
    'C253', 'C254', 'C257', 'C258', 'C259', 'C33', 'C3400', 'C3401', 'C3402', 'C3410', 'C3411', 'C3412',
    'C342', 'C3430', 'C3431', 'C3432', 'C3480', 'C3481', 'C3482', 'C3490', 'C3491', 'C3492', 'C384', 'C450',
    'C451', 'C452', 'C457', 'C459', 'C480', 'C481', 'C482', 'C488', 'C9000', 'C9001', 'C9002', 'C9010',
    'C9011', 'C9012', 'C9020', 'C9021', 'C9022', 'C9210', 'C9211', 'C9212', 'C9220', 'C9221', 'C9222', 'C9230',
    'C9231', 'C9232', 'C9290', 'C9291', 'C9292', 'C92Z0', 'C92Z1', 'C92Z2', 'C9310', 'C9311', 'C9312', 'C9330',
    'C9331', 'C9332', 'C9390', 'C9391', 'C9392', 'C93Z0', 'C93Z1', 'C93Z2', 'C9430', 'C9431', 'C9432', 'C9480',
    'C9481', 'C9482' }

// codes: icd-10-cm
define "HCC 10 Codes":
  { 'C4000', 'C4001', 'C4002', 'C4010', 'C4011', 'C4012', 'C4020', 'C4021', 'C4022', 'C4030', 'C4031', 'C4032',
    'C4080', 'C4081', 'C4082', 'C4090', 'C4091', 'C4092', 'C410', 'C411', 'C412', 'C413', 'C414', 'C419',
    'C460', 'C461', 'C462', 'C463', 'C464', 'C4650', 'C4651', 'C4652', 'C467', 'C469', 'C470', 'C4710',
    'C4711', 'C4712', 'C4720', 'C4721', 'C4722', 'C473', 'C474', 'C475', 'C476', 'C478', 'C479', 'C490',
    'C4910', 'C4911', 'C4912', 'C4920', 'C4921', 'C4922', 'C493', 'C494', 'C495', 'C496', 'C498', 'C499',
    'C49A0', 'C49A1', 'C49A2', 'C49A3', 'C49A4', 'C49A5', 'C49A9', 'C561', 'C562', 'C563', 'C569', 'C5700',
    'C5701', 'C5702', 'C5710', 'C5711', 'C5712', 'C5720', 'C5721', 'C5722', 'C573', 'C574', 'C58', 'C700',
    'C701', 'C709', 'C710', 'C711', 'C712', 'C713', 'C714', 'C715', 'C716', 'C717', 'C718', 'C719',
    'C720', 'C721', 'C7220', 'C7221', 'C7222', 'C7230', 'C7231', 'C7232', 'C7240', 'C7241', 'C7242', 'C7250',
    'C7259', 'C729', 'C7400', 'C7401', 'C7402', 'C7410', 'C7411', 'C7412', 'C7490', 'C7491', 'C7492', 'C751',
    'C752', 'C753', 'C773', 'C779', 'C792', 'C7981', 'C7982', 'C8100', 'C8101', 'C8102', 'C8103', 'C8104',
    'C8105', 'C8106', 'C8107', 'C8108', 'C8109', 'C810A', 'C8110', 'C8111', 'C8112', 'C8113', 'C8114', 'C8115',
    'C8116', 'C8117', 'C8118', 'C8119', 'C811A', 'C8120', 'C8121', 'C8122', 'C8123', 'C8124', 'C8125', 'C8126',
    'C8127', 'C8128', 'C8129', 'C812A', 'C8130', 'C8131', 'C8132', 'C8133', 'C8134', 'C8135', 'C8136', 'C8137',
    'C8138', 'C8139', 'C813A', 'C8140', 'C8141', 'C8142', 'C8143', 'C8144', 'C8145', 'C8146', 'C8147', 'C8148',
    'C8149', 'C814A', 'C8170', 'C8171', 'C8172', 'C8173', 'C8174', 'C8175', 'C8176', 'C8177', 'C8178', 'C8179',
    'C817A', 'C8190', 'C8191', 'C8192', 'C8193', 'C8194', 'C8195', 'C8196', 'C8197', 'C8198', 'C8199', 'C819A',
    'C8200', 'C8201', 'C8202', 'C8203', 'C8204', 'C8205', 'C8206', 'C8207', 'C8208', 'C8209', 'C820A', 'C8210',
    'C8211', 'C8212', 'C8213', 'C8214', 'C8215', 'C8216', 'C8217', 'C8218', 'C8219', 'C821A', 'C8220', 'C8221',
    'C8222', 'C8223', 'C8224', 'C8225', 'C8226', 'C8227', 'C8228', 'C8229', 'C822A', 'C8230', 'C8231', 'C8232',
    'C8233', 'C8234', 'C8235', 'C8236', 'C8237', 'C8238', 'C8239', 'C823A', 'C8240', 'C8241', 'C8242', 'C8243',
    'C8244', 'C8245', 'C8246', 'C8247', 'C8248', 'C8249', 'C824A', 'C8250', 'C8251', 'C8252', 'C8253', 'C8254',
    'C8255', 'C8256', 'C8257', 'C8258', 'C8259', 'C825A', 'C8260', 'C8261', 'C8262', 'C8263', 'C8264', 'C8265',
    'C8266', 'C8267', 'C8268', 'C8269', 'C826A', 'C8280', 'C8281', 'C8282', 'C8283', 'C8284', 'C8285', 'C8286',
    'C8287', 'C8288', 'C8289', 'C828A', 'C8290', 'C8291', 'C8292', 'C8293', 'C8294', 'C8295', 'C8296', 'C8297',
    'C8298', 'C8299', 'C829A', 'C8300', 'C8301', 'C8302', 'C8303', 'C8304', 'C8305', 'C8306', 'C8307', 'C8308',
    'C8309', 'C830A', 'C8310', 'C8311', 'C8312', 'C8313', 'C8314', 'C8315', 'C8316', 'C8317', 'C8318', 'C8319',
    'C831A', 'C8330', 'C8331', 'C8332', 'C8333', 'C8334', 'C8335', 'C8336', 'C8337', 'C8338', 'C83390', 'C83398',
    'C833A', 'C8350', 'C8351', 'C8352', 'C8353', 'C8354', 'C8355', 'C8356', 'C8357', 'C8358', 'C8359', 'C835A',
    'C8370', 'C8371', 'C8372', 'C8373', 'C8374', 'C8375', 'C8376', 'C8377', 'C8378', 'C8379', 'C837A', 'C8380',
    'C8381', 'C8382', 'C8383', 'C8384', 'C8385', 'C8386', 'C8387', 'C8388', 'C8389', 'C838A', 'C8390', 'C8391',
    'C8392', 'C8393', 'C8394', 'C8395', 'C8396', 'C8397', 'C8398', 'C8399', 'C839A', 'C8400', 'C8401', 'C8402',
    'C8403', 'C8404', 'C8405', 'C8406', 'C8407', 'C8408', 'C8409', 'C840A', 'C8410', 'C8411', 'C8412', 'C8413',
    'C8414', 'C8415', 'C8416', 'C8417', 'C8418', 'C8419', 'C841A', 'C8440', 'C8441', 'C8442', 'C8443', 'C8444',
    'C8445', 'C8446', 'C8447', 'C8448', 'C8449', 'C844A', 'C8460', 'C8461', 'C8462', 'C8463', 'C8464', 'C8465',
    'C8466', 'C8467', 'C8468', 'C8469', 'C846A', 'C8470', 'C8471', 'C8472', 'C8473', 'C8474', 'C8475', 'C8476',
    'C8477', 'C8478', 'C8479', 'C847A', 'C847B', 'C8490', 'C8491', 'C8492', 'C8493', 'C8494', 'C8495', 'C8496',
    'C8497', 'C8498', 'C8499', 'C849A', 'C84A0', 'C84A1', 'C84A2', 'C84A3', 'C84A4', 'C84A5', 'C84A6', 'C84A7',
    'C84A8', 'C84A9', 'C84AA', 'C84Z0', 'C84Z1', 'C84Z2', 'C84Z3', 'C84Z4', 'C84Z5', 'C84Z6', 'C84Z7', 'C84Z8',
    'C84Z9', 'C84ZA', 'C8510', 'C8511', 'C8512', 'C8513', 'C8514', 'C8515', 'C8516', 'C8517', 'C8518', 'C8519',
    'C851A', 'C8520', 'C8521', 'C8522', 'C8523', 'C8524', 'C8525', 'C8526', 'C8527', 'C8528', 'C8529', 'C852A',
    'C8580', 'C8581', 'C8582', 'C8583', 'C8584', 'C8585', 'C8586', 'C8587', 'C8588', 'C8589', 'C858A', 'C8590',
    'C8591', 'C8592', 'C8593', 'C8594', 'C8595', 'C8596', 'C8597', 'C8598', 'C8599', 'C859A', 'C8600', 'C8601',
    'C8610', 'C8611', 'C8620', 'C8621', 'C8630', 'C8631', 'C8640', 'C8641', 'C8650', 'C8651', 'C8660', 'C8661',
    'C8820', 'C8821', 'C8830', 'C8831', 'C8840', 'C8841', 'C8880', 'C8881', 'C8890', 'C8891', 'C9030', 'C9031',
    'C9032', 'C9110', 'C9111', 'C9112', 'C9130', 'C9131', 'C9132', 'C9140', 'C9141', 'C9142', 'C9150', 'C9151',
    'C9152', 'C9160', 'C9161', 'C9162', 'C9190', 'C9191', 'C9192', 'C91A0', 'C91A1', 'C91A2', 'C91Z0', 'C91Z1',
    'C91Z2', 'C9510', 'C9511', 'C9512', 'C9590', 'C9591', 'C9592', 'C960', 'C9620', 'C9621', 'C9622', 'C9629',
    'C964', 'C965', 'C966', 'C969', 'C96A', 'C96Z' }

// codes: icd-10-cm
define "HCC 18 Codes":
  { 'E0821', 'E0822', 'E0829', 'E08311', 'E08319', 'E083211', 'E083212', 'E083213', 'E083219', 'E083291', 'E083292', 'E083293',
    'E083299', 'E083311', 'E083312', 'E083313', 'E083319', 'E083391', 'E083392', 'E083393', 'E083399', 'E083411', 'E083412', 'E083413',
    'E083419', 'E083491', 'E083492', 'E083493', 'E083499', 'E083511', 'E083512', 'E083513', 'E083519', 'E083521', 'E083522', 'E083523',
    'E083529', 'E083531', 'E083532', 'E083533', 'E083539', 'E083541', 'E083542', 'E083543', 'E083549', 'E083551', 'E083552', 'E083553',
    'E083559', 'E083591', 'E083592', 'E083593', 'E083599', 'E0836', 'E0837X1', 'E0837X2', 'E0837X3', 'E0837X9', 'E0839', 'E0840',
    'E0841', 'E0842', 'E0843', 'E0844', 'E0849', 'E0851', 'E0852', 'E0859', 'E08610', 'E08618', 'E08620', 'E08621',
    'E08622', 'E08628', 'E08630', 'E08638', 'E08649', 'E0865', 'E0869', 'E088', 'E0921', 'E0922', 'E0929', 'E09311',
    'E09319', 'E093211', 'E093212', 'E093213', 'E093219', 'E093291', 'E093292', 'E093293', 'E093299', 'E093311', 'E093312', 'E093313',
    'E093319', 'E093391', 'E093392', 'E093393', 'E093399', 'E093411', 'E093412', 'E093413', 'E093419', 'E093491', 'E093492', 'E093493',
    'E093499', 'E093511', 'E093512', 'E093513', 'E093519', 'E093521', 'E093522', 'E093523', 'E093529', 'E093531', 'E093532', 'E093533',
    'E093539', 'E093541', 'E093542', 'E093543', 'E093549', 'E093551', 'E093552', 'E093553', 'E093559', 'E093591', 'E093592', 'E093593',
    'E093599', 'E0936', 'E0937X1', 'E0937X2', 'E0937X3', 'E0937X9', 'E0939', 'E0940', 'E0941', 'E0942', 'E0943', 'E0944',
    'E0949', 'E0951', 'E0952', 'E0959', 'E09610', 'E09618', 'E09620', 'E09621', 'E09622', 'E09628', 'E09630', 'E09638',
    'E09649', 'E0965', 'E0969', 'E098', 'E1021', 'E1022', 'E1029', 'E10311', 'E10319', 'E103211', 'E103212', 'E103213',
    'E103219', 'E103291', 'E103292', 'E103293', 'E103299', 'E103311', 'E103312', 'E103313', 'E103319', 'E103391', 'E103392', 'E103393',
    'E103399', 'E103411', 'E103412', 'E103413', 'E103419', 'E103491', 'E103492', 'E103493', 'E103499', 'E103511', 'E103512', 'E103513',
    'E103519', 'E103521', 'E103522', 'E103523', 'E103529', 'E103531', 'E103532', 'E103533', 'E103539', 'E103541', 'E103542', 'E103543',
    'E103549', 'E103551', 'E103552', 'E103553', 'E103559', 'E103591', 'E103592', 'E103593', 'E103599', 'E1036', 'E1037X1', 'E1037X2',
    'E1037X3', 'E1037X9', 'E1039', 'E1040', 'E1041', 'E1042', 'E1043', 'E1044', 'E1049', 'E1051', 'E1052', 'E1059',
    'E10610', 'E10618', 'E10620', 'E10621', 'E10622', 'E10628', 'E10630', 'E10638', 'E10649', 'E1065', 'E1069', 'E108',
    'E1121', 'E1122', 'E1129', 'E11311', 'E11319', 'E113211', 'E113212', 'E113213', 'E113219', 'E113291', 'E113292', 'E113293',
    'E113299', 'E113311', 'E113312', 'E113313', 'E113319', 'E113391', 'E113392', 'E113393', 'E113399', 'E113411', 'E113412', 'E113413',
    'E113419', 'E113491', 'E113492', 'E113493', 'E113499', 'E113511', 'E113512', 'E113513', 'E113519', 'E113521', 'E113522', 'E113523',
    'E113529', 'E113531', 'E113532', 'E113533', 'E113539', 'E113541', 'E113542', 'E113543', 'E113549', 'E113551', 'E113552', 'E113553',
    'E113559', 'E113591', 'E113592', 'E113593', 'E113599', 'E1136', 'E1137X1', 'E1137X2', 'E1137X3', 'E1137X9', 'E1139', 'E1140',
    'E1141', 'E1142', 'E1143', 'E1144', 'E1149', 'E1151', 'E1152', 'E1159', 'E11610', 'E11618', 'E11620', 'E11621',
    'E11622', 'E11628', 'E11630', 'E11638', 'E11649', 'E1165', 'E1169', 'E118', 'E1321', 'E1322', 'E1329', 'E13311',
    'E13319', 'E133211', 'E133212', 'E133213', 'E133219', 'E133291', 'E133292', 'E133293', 'E133299', 'E133311', 'E133312', 'E133313',
    'E133319', 'E133391', 'E133392', 'E133393', 'E133399', 'E133411', 'E133412', 'E133413', 'E133419', 'E133491', 'E133492', 'E133493',
    'E133499', 'E133511', 'E133512', 'E133513', 'E133519', 'E133521', 'E133522', 'E133523', 'E133529', 'E133531', 'E133532', 'E133533',
    'E133539', 'E133541', 'E133542', 'E133543', 'E133549', 'E133551', 'E133552', 'E133553', 'E133559', 'E133591', 'E133592', 'E133593',
    'E133599', 'E1336', 'E1337X1', 'E1337X2', 'E1337X3', 'E1337X9', 'E1339', 'E1340', 'E1341', 'E1342', 'E1343', 'E1344',
    'E1349', 'E1351', 'E1352', 'E1359', 'E13610', 'E13618', 'E13620', 'E13621', 'E13622', 'E13628', 'E13630', 'E13638',
    'E13649', 'E1365', 'E1369', 'E138' }

// codes: icd-10-cm
define "HCC 19 Codes":
  { 'E089', 'E099', 'E109', 'E119', 'E139', 'Z794' }

// codes: icd-10-cm
define "HCC 39 Codes":
  { 'A0104', 'A0105', 'A0223', 'A0224', 'A3983', 'A3984', 'A5055', 'A5440', 'A5441', 'A5442', 'A5443', 'A5449',
    'A666', 'A6923', 'B0682', 'B2685', 'B4282', 'M0000', 'M00011', 'M00012', 'M00019', 'M00021', 'M00022', 'M00029',
    'M00031', 'M00032', 'M00039', 'M00041', 'M00042', 'M00049', 'M00051', 'M00052', 'M00059', 'M00061', 'M00062', 'M00069',
    'M00071', 'M00072', 'M00079', 'M0008', 'M0009', 'M0010', 'M00111', 'M00112', 'M00119', 'M00121', 'M00122', 'M00129',
    'M00131', 'M00132', 'M00139', 'M00141', 'M00142', 'M00149', 'M00151', 'M00152', 'M00159', 'M00161', 'M00162', 'M00169',
    'M00171', 'M00172', 'M00179', 'M0018', 'M0019', 'M0020', 'M00211', 'M00212', 'M00219', 'M00221', 'M00222', 'M00229',
    'M00231', 'M00232', 'M00239', 'M00241', 'M00242', 'M00249', 'M00251', 'M00252', 'M00259', 'M00261', 'M00262', 'M00269',
    'M00271', 'M00272', 'M00279', 'M0028', 'M0029', 'M0080', 'M00811', 'M00812', 'M00819', 'M00821', 'M00822', 'M00829',
    'M00831', 'M00832', 'M00839', 'M00841', 'M00842', 'M00849', 'M00851', 'M00852', 'M00859', 'M00861', 'M00862', 'M00869',
    'M00871', 'M00872', 'M00879', 'M0088', 'M0089', 'M009', 'M01X0', 'M01X11', 'M01X12', 'M01X19', 'M01X21', 'M01X22',
    'M01X29', 'M01X31', 'M01X32', 'M01X39', 'M01X41', 'M01X42', 'M01X49', 'M01X51', 'M01X52', 'M01X59', 'M01X61', 'M01X62',
    'M01X69', 'M01X71', 'M01X72', 'M01X79', 'M01X8', 'M01X9', 'M0210', 'M02111', 'M02112', 'M02119', 'M02121', 'M02122',
    'M02129', 'M02131', 'M02132', 'M02139', 'M02141', 'M02142', 'M02149', 'M02151', 'M02152', 'M02159', 'M02161', 'M02162',
    'M02169', 'M02171', 'M02172', 'M02179', 'M0218', 'M0219', 'M0280', 'M02811', 'M02812', 'M02819', 'M02821', 'M02822',
    'M02829', 'M02831', 'M02832', 'M02839', 'M02841', 'M02842', 'M02849', 'M02851', 'M02852', 'M02859', 'M02861', 'M02862',
    'M02869', 'M02871', 'M02872', 'M02879', 'M0288', 'M0289', 'M029', 'M4620', 'M4621', 'M4622', 'M4623', 'M4624',
    'M4625', 'M4626', 'M4627', 'M4628', 'M4630', 'M4631', 'M4632', 'M4633', 'M4634', 'M4635', 'M4636', 'M4637',
    'M4638', 'M4639', 'M726', 'M8600', 'M86011', 'M86012', 'M86019', 'M86021', 'M86022', 'M86029', 'M86031', 'M86032',
    'M86039', 'M86041', 'M86042', 'M86049', 'M86051', 'M86052', 'M86059', 'M86061', 'M86062', 'M86069', 'M86071', 'M86072',
    'M86079', 'M8608', 'M8609', 'M8610', 'M86111', 'M86112', 'M86119', 'M86121', 'M86122', 'M86129', 'M86131', 'M86132',
    'M86139', 'M86141', 'M86142', 'M86149', 'M86151', 'M86152', 'M86159', 'M86161', 'M86162', 'M86169', 'M86171', 'M86172',
    'M86179', 'M8618', 'M8619', 'M8620', 'M86211', 'M86212', 'M86219', 'M86221', 'M86222', 'M86229', 'M86231', 'M86232',
    'M86239', 'M86241', 'M86242', 'M86249', 'M86251', 'M86252', 'M86259', 'M86261', 'M86262', 'M86269', 'M86271', 'M86272',
    'M86279', 'M8628', 'M8629', 'M8630', 'M86311', 'M86312', 'M86319', 'M86321', 'M86322', 'M86329', 'M86331', 'M86332',
    'M86339', 'M86341', 'M86342', 'M86349', 'M86351', 'M86352', 'M86359', 'M86361', 'M86362', 'M86369', 'M86371', 'M86372',
    'M86379', 'M8638', 'M8639', 'M8640', 'M86411', 'M86412', 'M86419', 'M86421', 'M86422', 'M86429', 'M86431', 'M86432',
    'M86439', 'M86441', 'M86442', 'M86449', 'M86451', 'M86452', 'M86459', 'M86461', 'M86462', 'M86469', 'M86471', 'M86472',
    'M86479', 'M8648', 'M8649', 'M8650', 'M86511', 'M86512', 'M86519', 'M86521', 'M86522', 'M86529', 'M86531', 'M86532',
    'M86539', 'M86541', 'M86542', 'M86549', 'M86551', 'M86552', 'M86559', 'M86561', 'M86562', 'M86569', 'M86571', 'M86572',
    'M86579', 'M8658', 'M8659', 'M8660', 'M86611', 'M86612', 'M86619', 'M86621', 'M86622', 'M86629', 'M86631', 'M86632',
    'M86639', 'M86641', 'M86642', 'M86649', 'M86651', 'M86652', 'M86659', 'M86661', 'M86662', 'M86669', 'M86671', 'M86672',
    'M86679', 'M8668', 'M8669', 'M868X0', 'M868X1', 'M868X2', 'M868X3', 'M868X4', 'M868X5', 'M868X6', 'M868X7', 'M868X8',
    'M868X9', 'M869', 'M8700', 'M87011', 'M87012', 'M87019', 'M87021', 'M87022', 'M87029', 'M87031', 'M87032', 'M87033',
    'M87034', 'M87035', 'M87036', 'M87037', 'M87038', 'M87039', 'M87041', 'M87042', 'M87043', 'M87044', 'M87045', 'M87046',
    'M87050', 'M87051', 'M87052', 'M87059', 'M87061', 'M87062', 'M87063', 'M87064', 'M87065', 'M87066', 'M87071', 'M87072',
    'M87073', 'M87074', 'M87075', 'M87076', 'M87077', 'M87078', 'M87079', 'M8708', 'M8709', 'M8710', 'M87111', 'M87112',
    'M87119', 'M87121', 'M87122', 'M87129', 'M87131', 'M87132', 'M87133', 'M87134', 'M87135', 'M87136', 'M87137', 'M87138',
    'M87139', 'M87141', 'M87142', 'M87143', 'M87144', 'M87145', 'M87146', 'M87150', 'M87151', 'M87152', 'M87159', 'M87161',
    'M87162', 'M87163', 'M87164', 'M87165', 'M87166', 'M87171', 'M87172', 'M87173', 'M87174', 'M87175', 'M87176', 'M87177',
    'M87178', 'M87179', 'M87180', 'M87188', 'M8719', 'M8720', 'M87211', 'M87212', 'M87219', 'M87221', 'M87222', 'M87229',
    'M87231', 'M87232', 'M87233', 'M87234', 'M87235', 'M87236', 'M87237', 'M87238', 'M87239', 'M87241', 'M87242', 'M87243',
    'M87244', 'M87245', 'M87246', 'M87250', 'M87251', 'M87252', 'M87256', 'M87261', 'M87262', 'M87263', 'M87264', 'M87265',
    'M87266', 'M87271', 'M87272', 'M87273', 'M87274', 'M87275', 'M87276', 'M87277', 'M87278', 'M87279', 'M8728', 'M8729',
    'M8730', 'M87311', 'M87312', 'M87319', 'M87321', 'M87322', 'M87329', 'M87331', 'M87332', 'M87333', 'M87334', 'M87335',
    'M87336', 'M87337', 'M87338', 'M87339', 'M87341', 'M87342', 'M87343', 'M87344', 'M87345', 'M87346', 'M87350', 'M87351',
    'M87352', 'M87353', 'M87361', 'M87362', 'M87363', 'M87364', 'M87365', 'M87366', 'M87371', 'M87372', 'M87373', 'M87374',
    'M87375', 'M87376', 'M87377', 'M87378', 'M87379', 'M8738', 'M8739', 'M8780', 'M87811', 'M87812', 'M87819', 'M87821',
    'M87822', 'M87829', 'M87831', 'M87832', 'M87833', 'M87834', 'M87835', 'M87836', 'M87837', 'M87838', 'M87839', 'M87841',
    'M87842', 'M87843', 'M87844', 'M87845', 'M87849', 'M87850', 'M87851', 'M87852', 'M87859', 'M87861', 'M87862', 'M87863',
    'M87864', 'M87865', 'M87869', 'M87871', 'M87872', 'M87873', 'M87874', 'M87875', 'M87876', 'M87877', 'M87878', 'M87879',
    'M8788', 'M8789', 'M879', 'M8960', 'M89611', 'M89612', 'M89619', 'M89621', 'M89622', 'M89629', 'M89631', 'M89632',
    'M89639', 'M89641', 'M89642', 'M89649', 'M89651', 'M89652', 'M89659', 'M89661', 'M89662', 'M89669', 'M89671', 'M89672',
    'M89679', 'M8968', 'M8969', 'M9050', 'M90511', 'M90512', 'M90519', 'M90521', 'M90522', 'M90529', 'M90531', 'M90532',
    'M90539', 'M90541', 'M90542', 'M90549', 'M90551', 'M90552', 'M90559', 'M90561', 'M90562', 'M90569', 'M90571', 'M90572',
    'M90579', 'M9058', 'M9059', 'N7682' }

// codes: icd-10-cm
define "HCC 46 Codes":
  { 'D460', 'D461', 'D4620', 'D4621', 'D4622', 'D464', 'D469', 'D46A', 'D46B', 'D46C', 'D46Z', 'D474',
    'D5700', 'D5701', 'D5702', 'D5703', 'D5704', 'D5709', 'D571', 'D5720', 'D57211', 'D57212', 'D57213', 'D57214',
    'D57218', 'D57219', 'D5740', 'D57411', 'D57412', 'D57413', 'D57414', 'D57418', 'D57419', 'D5742', 'D57431', 'D57432',
    'D57433', 'D57434', 'D57438', 'D57439', 'D5744', 'D57451', 'D57452', 'D57453', 'D57454', 'D57458', 'D57459', 'D5780',
    'D57811', 'D57812', 'D57813', 'D57814', 'D57818', 'D57819', 'D590', 'D5910', 'D5911', 'D5912', 'D5913', 'D5919',
    'D592', 'D5930', 'D5931', 'D5932', 'D5939', 'D594', 'D595', 'D596', 'D598', 'D599', 'D600', 'D601',
    'D608', 'D609', 'D6101', 'D6102', 'D6103', 'D6109', 'D611', 'D612', 'D613', 'D6182', 'D6189', 'D619',
    'D66', 'D67', 'D7581', 'H36811', 'H36812', 'H36813', 'H36819', 'H36821', 'H36822', 'H36823', 'H36829' }

// codes: icd-10-cm
define "HCC 51 Codes":
  { 'F01511', 'F01518', 'F0152', 'F0153', 'F0154', 'F01A11', 'F01A18', 'F01A2', 'F01A3', 'F01A4', 'F01B11', 'F01B18',
    'F01B2', 'F01B3', 'F01B4', 'F01C11', 'F01C18', 'F01C2', 'F01C3', 'F01C4', 'F02811', 'F02818', 'F0282', 'F0283',
    'F0284', 'F02A11', 'F02A18', 'F02A2', 'F02A3', 'F02A4', 'F02B11', 'F02B18', 'F02B2', 'F02B3', 'F02B4', 'F02C11',
    'F02C18', 'F02C2', 'F02C3', 'F02C4', 'F03911', 'F03918', 'F0392', 'F0393', 'F0394', 'F03A11', 'F03A18', 'F03A2',
    'F03A3', 'F03A4', 'F03B11', 'F03B18', 'F03B2', 'F03B3', 'F03B4', 'F03C11', 'F03C18', 'F03C2', 'F03C3', 'F03C4',
    'G910', 'G911', 'G912', 'G913', 'G914', 'G918', 'G919' }

// codes: icd-10-cm
define "HCC 52 Codes":
  { 'A8100', 'A8101', 'A8109', 'A811', 'A812', 'A8181', 'A8182', 'A8183', 'A8189', 'A819', 'E7500', 'E7501',
    'E7502', 'E7509', 'E7510', 'E7511', 'E7519', 'E7523', 'E7525', 'E7526', 'E7527', 'E7528', 'E7529', 'E754',
    'F0150', 'F01A0', 'F01B0', 'F01C0', 'F0280', 'F02A0', 'F02B0', 'F02C0', 'F0390', 'F03A0', 'F03B0', 'F03C0',
    'F04', 'G132', 'G138', 'G300', 'G301', 'G308', 'G309', 'G3101', 'G3109', 'G311', 'G312', 'G3180',
    'G3181', 'G3182', 'G3183', 'G3185', 'G3186', 'G3187', 'G3189', 'G319', 'G90B', 'G9342', 'G9343', 'G9344',
    'G937', 'I673' }

// codes: icd-10-cm
define "HCC 57 Codes":
  { 'F200', 'F201', 'F202', 'F203', 'F205', 'F2081', 'F2089', 'F209', 'F250', 'F251', 'F258', 'F259' }

// codes: icd-10-cm
define "HCC 58 Codes":
  { 'F23', 'F28', 'F29', 'F531' }

// codes: icd-10-cm
define "HCC 59 Codes":
  { 'F22', 'F24', 'F3010', 'F3011', 'F3012', 'F3013', 'F302', 'F303', 'F304', 'F308', 'F309', 'F310',
    'F3110', 'F3111', 'F3112', 'F3113', 'F312', 'F3130', 'F3131', 'F3132', 'F314', 'F315', 'F3160', 'F3161',
    'F3162', 'F3163', 'F3164', 'F3170', 'F3171', 'F3172', 'F3173', 'F3174', 'F3175', 'F3176', 'F3177', 'F3178',
    'F3181', 'F3189', 'F319', 'F320', 'F321', 'F322', 'F323', 'F324', 'F325', 'F330', 'F331', 'F332',
    'F333', 'F3340', 'F3341', 'F3342', 'F338', 'F339', 'F3481', 'F3489', 'F349', 'F39', 'R4588', 'T1491XA',
    'T1491XD', 'T1491XS', 'T360X2A', 'T360X2S', 'T361X2A', 'T361X2S', 'T362X2A', 'T362X2S', 'T363X2A', 'T363X2S', 'T364X2A', 'T364X2S',
    'T365X2A', 'T365X2S', 'T366X2A', 'T366X2S', 'T367X2A', 'T367X2S', 'T368X2A', 'T368X2S', 'T3692XA', 'T3692XS', 'T36AX2A', 'T36AX2S',
    'T370X2A', 'T370X2S', 'T371X2A', 'T371X2S', 'T372X2A', 'T372X2S', 'T373X2A', 'T373X2S', 'T374X2A', 'T374X2S', 'T375X2A', 'T375X2S',
    'T378X2A', 'T378X2S', 'T3792XA', 'T3792XS', 'T380X2A', 'T380X2S', 'T381X2A', 'T381X2S', 'T382X2A', 'T382X2S', 'T383X2A', 'T383X2S',
    'T384X2A', 'T384X2S', 'T385X2A', 'T385X2S', 'T386X2A', 'T386X2S', 'T387X2A', 'T387X2S', 'T38802A', 'T38802S', 'T38812A', 'T38812S',
    'T38892A', 'T38892S', 'T38902A', 'T38902S', 'T38992A', 'T38992S', 'T39012A', 'T39012S', 'T39092A', 'T39092S', 'T391X2A', 'T391X2S',
    'T392X2A', 'T392X2S', 'T39312A', 'T39312S', 'T39392A', 'T39392S', 'T394X2A', 'T394X2S', 'T398X2A', 'T398X2S', 'T3992XA', 'T3992XS',
    'T400X2A', 'T400X2S', 'T401X2A', 'T401X2S', 'T402X2A', 'T402X2S', 'T403X2A', 'T403X2S', 'T40412A', 'T40412S', 'T40422A', 'T40422S',
    'T40492A', 'T40492S', 'T405X2A', 'T405X2S', 'T40602A', 'T40602S', 'T40692A', 'T40692S', 'T40712A', 'T40712S', 'T40722A', 'T40722S',
    'T408X2A', 'T408X2S', 'T40902A', 'T40902S', 'T40992A', 'T40992S', 'T410X2A', 'T410X2S', 'T411X2A', 'T411X2S', 'T41202A', 'T41202S',
    'T41292A', 'T41292S', 'T413X2A', 'T413X2S', 'T4142XA', 'T4142XS', 'T415X2A', 'T415X2S', 'T420X2A', 'T420X2S', 'T421X2A', 'T421X2S',
    'T422X2A', 'T422X2S', 'T423X2A', 'T423X2S', 'T424X2A', 'T424X2S', 'T425X2A', 'T425X2S', 'T426X2A', 'T426X2S', 'T4272XA', 'T4272XS',
    'T428X2A', 'T428X2S', 'T43012A', 'T43012S', 'T43022A', 'T43022S', 'T431X2A', 'T431X2S', 'T43202A', 'T43202S', 'T43212A', 'T43212S',
    'T43222A', 'T43222S', 'T43292A', 'T43292S', 'T433X2A', 'T433X2S', 'T434X2A', 'T434X2S', 'T43502A', 'T43502S', 'T43592A', 'T43592S',
    'T43602A', 'T43602S', 'T43612A', 'T43612S', 'T43622A', 'T43622S', 'T43632A', 'T43632S', 'T43642A', 'T43642S', 'T43652A', 'T43652S',
    'T43692A', 'T43692S', 'T438X2A', 'T438X2S', 'T4392XA', 'T4392XS', 'T440X2A', 'T440X2S', 'T441X2A', 'T441X2S', 'T442X2A', 'T442X2S',
    'T443X2A', 'T443X2S', 'T444X2A', 'T444X2S', 'T445X2A', 'T445X2S', 'T446X2A', 'T446X2S', 'T447X2A', 'T447X2S', 'T448X2A', 'T448X2S',
    'T44902A', 'T44902S', 'T44992A', 'T44992S', 'T450X2A', 'T450X2S', 'T451X2A', 'T451X2S', 'T452X2A', 'T452X2S', 'T453X2A', 'T453X2S',
    'T454X2A', 'T454X2S', 'T45512A', 'T45512S', 'T45522A', 'T45522S', 'T45602A', 'T45602S', 'T45612A', 'T45612S', 'T45622A', 'T45622S',
    'T45692A', 'T45692S', 'T457X2A', 'T457X2S', 'T458X2A', 'T458X2S', 'T4592XA', 'T4592XS', 'T45AX2A', 'T45AX2S', 'T460X2A', 'T460X2S',
    'T461X2A', 'T461X2S', 'T462X2A', 'T462X2S', 'T463X2A', 'T463X2S', 'T464X2A', 'T464X2S', 'T465X2A', 'T465X2S', 'T466X2A', 'T466X2S',
    'T467X2A', 'T467X2S', 'T468X2A', 'T468X2S', 'T46902A', 'T46902S', 'T46992A', 'T46992S', 'T470X2A', 'T470X2S', 'T471X2A', 'T471X2S',
    'T472X2A', 'T472X2S', 'T473X2A', 'T473X2S', 'T474X2A', 'T474X2S', 'T475X2A', 'T475X2S', 'T476X2A', 'T476X2S', 'T477X2A', 'T477X2S',
    'T478X2A', 'T478X2S', 'T4792XA', 'T4792XS', 'T480X2A', 'T480X2S', 'T481X2A', 'T481X2S', 'T48202A', 'T48202S', 'T48292A', 'T48292S',
    'T483X2A', 'T483X2S', 'T484X2A', 'T484X2S', 'T485X2A', 'T485X2S', 'T486X2A', 'T486X2S', 'T48902A', 'T48902S', 'T48992A', 'T48992S',
    'T490X2A', 'T490X2S', 'T491X2A', 'T491X2S', 'T492X2A', 'T492X2S', 'T493X2A', 'T493X2S', 'T494X2A', 'T494X2S', 'T495X2A', 'T495X2S',
    'T496X2A', 'T496X2S', 'T497X2A', 'T497X2S', 'T498X2A', 'T498X2S', 'T4992XA', 'T4992XS', 'T500X2A', 'T500X2S', 'T501X2A', 'T501X2S',
    'T502X2A', 'T502X2S', 'T503X2A', 'T503X2S', 'T504X2A', 'T504X2S', 'T505X2A', 'T505X2S', 'T506X2A', 'T506X2S', 'T507X2A', 'T507X2S',
    'T508X2A', 'T508X2S', 'T50902A', 'T50902S', 'T50912A', 'T50912S', 'T50992A', 'T50992S', 'T50A12A', 'T50A12S', 'T50A22A', 'T50A22S',
    'T50A92A', 'T50A92S', 'T50B12A', 'T50B12S', 'T50B92A', 'T50B92S', 'T50Z12A', 'T50Z12S', 'T50Z92A', 'T50Z92S', 'T510X2A', 'T510X2S',
    'T511X2A', 'T511X2S', 'T512X2A', 'T512X2S', 'T513X2A', 'T513X2S', 'T518X2A', 'T518X2S', 'T5192XA', 'T5192XS', 'T520X2A', 'T520X2S',
    'T521X2A', 'T521X2S', 'T522X2A', 'T522X2S', 'T523X2A', 'T523X2S', 'T524X2A', 'T524X2S', 'T528X2A', 'T528X2S', 'T5292XA', 'T5292XS',
    'T530X2A', 'T530X2S', 'T531X2A', 'T531X2S', 'T532X2A', 'T532X2S', 'T533X2A', 'T533X2S', 'T534X2A', 'T534X2S', 'T535X2A', 'T535X2S',
    'T536X2A', 'T536X2S', 'T537X2A', 'T537X2S', 'T5392XA', 'T5392XS', 'T540X2A', 'T540X2S', 'T541X2A', 'T541X2S', 'T542X2A', 'T542X2S',
    'T543X2A', 'T543X2S', 'T5492XA', 'T5492XS', 'T550X2A', 'T550X2S', 'T551X2A', 'T551X2S', 'T560X2A', 'T560X2S', 'T561X2A', 'T561X2S',
    'T562X2A', 'T562X2S', 'T563X2A', 'T563X2S', 'T564X2A', 'T564X2S', 'T565X2A', 'T565X2S', 'T566X2A', 'T566X2S', 'T567X2A', 'T567X2S',
    'T56812A', 'T56812S', 'T56822A', 'T56822S', 'T56892A', 'T56892S', 'T5692XA', 'T5692XS', 'T570X2A', 'T570X2S', 'T571X2A', 'T571X2S',
    'T572X2A', 'T572X2S', 'T573X2A', 'T573X2S', 'T578X2A', 'T578X2S', 'T5792XA', 'T5792XS', 'T5802XA', 'T5802XS', 'T5812XA', 'T5812XS',
    'T582X2A', 'T582X2S', 'T588X2A', 'T588X2S', 'T5892XA', 'T5892XS', 'T590X2A', 'T590X2S', 'T591X2A', 'T591X2S', 'T592X2A', 'T592X2S',
    'T593X2A', 'T593X2S', 'T594X2A', 'T594X2S', 'T595X2A', 'T595X2S', 'T596X2A', 'T596X2S', 'T597X2A', 'T597X2S', 'T59812A', 'T59812S',
    'T59892A', 'T59892S', 'T5992XA', 'T5992XS', 'T600X2A', 'T600X2S', 'T601X2A', 'T601X2S', 'T602X2A', 'T602X2S', 'T603X2A', 'T603X2S',
    'T604X2A', 'T604X2S', 'T608X2A', 'T608X2S', 'T6092XA', 'T6092XS', 'T6102XA', 'T6102XS', 'T6112XA', 'T6112XS', 'T61772A', 'T61772S',
    'T61782A', 'T61782S', 'T618X2A', 'T618X2S', 'T6192XA', 'T6192XS', 'T620X2A', 'T620X2S', 'T621X2A', 'T621X2S', 'T622X2A', 'T622X2S',
    'T628X2A', 'T628X2S', 'T6292XA', 'T6292XS', 'T63002A', 'T63002S', 'T63012A', 'T63012S', 'T63022A', 'T63022S', 'T63032A', 'T63032S',
    'T63042A', 'T63042S', 'T63062A', 'T63062S', 'T63072A', 'T63072S', 'T63082A', 'T63082S', 'T63092A', 'T63092S', 'T63112A', 'T63112S',
    'T63122A', 'T63122S', 'T63192A', 'T63192S', 'T632X2A', 'T632X2S', 'T63302A', 'T63302S', 'T63312A', 'T63312S', 'T63322A', 'T63322S',
    'T63332A', 'T63332S', 'T63392A', 'T63392S', 'T63412A', 'T63412S', 'T63422A', 'T63422S', 'T63432A', 'T63432S', 'T63442A', 'T63442S',
    'T63452A', 'T63452S', 'T63462A', 'T63462S', 'T63482A', 'T63482S', 'T63512A', 'T63512S', 'T63592A', 'T63592S', 'T63612A', 'T63612S',
    'T63622A', 'T63622S', 'T63632A', 'T63632S', 'T63692A', 'T63692S', 'T63712A', 'T63712S', 'T63792A', 'T63792S', 'T63812A', 'T63812S',
    'T63822A', 'T63822S', 'T63832A', 'T63832S', 'T63892A', 'T63892S', 'T6392XA', 'T6392XS', 'T6402XA', 'T6402XS', 'T6482XA', 'T6482XS',
    'T650X2A', 'T650X2S', 'T651X2A', 'T651X2S', 'T65212A', 'T65212S', 'T65222A', 'T65222S', 'T65292A', 'T65292S', 'T653X2A', 'T653X2S',
    'T654X2A', 'T654X2S', 'T655X2A', 'T655X2S', 'T656X2A', 'T656X2S', 'T65812A', 'T65812S', 'T65822A', 'T65822S', 'T65832A', 'T65832S',
    'T65842A', 'T65842S', 'T65892A', 'T65892S', 'T6592XA', 'T6592XS', 'T71112A', 'T71112S', 'T71122A', 'T71122S', 'T71132A', 'T71132S',
    'T71152A', 'T71152S', 'T71162A', 'T71162S', 'T71192A', 'T71192S', 'T71222A', 'T71222S', 'T71232A', 'T71232S', 'X710XXA', 'X710XXD',
    'X710XXS', 'X711XXA', 'X711XXD', 'X711XXS', 'X712XXA', 'X712XXD', 'X712XXS', 'X713XXA', 'X713XXD', 'X713XXS', 'X718XXA', 'X718XXD',
    'X718XXS', 'X719XXA', 'X719XXD', 'X719XXS', 'X72XXXA', 'X72XXXD', 'X72XXXS', 'X730XXA', 'X730XXD', 'X730XXS', 'X731XXA', 'X731XXD',
    'X731XXS', 'X732XXA', 'X732XXD', 'X732XXS', 'X738XXA', 'X738XXD', 'X738XXS', 'X739XXA', 'X739XXD', 'X739XXS', 'X7401XA', 'X7401XD',
    'X7401XS', 'X7402XA', 'X7402XD', 'X7402XS', 'X7409XA', 'X7409XD', 'X7409XS', 'X748XXA', 'X748XXD', 'X748XXS', 'X749XXA', 'X749XXD',
    'X749XXS', 'X75XXXA', 'X75XXXD', 'X75XXXS', 'X76XXXA', 'X76XXXD', 'X76XXXS', 'X770XXA', 'X770XXD', 'X770XXS', 'X771XXA', 'X771XXD',
    'X771XXS', 'X772XXA', 'X772XXD', 'X772XXS', 'X773XXA', 'X773XXD', 'X773XXS', 'X778XXA', 'X778XXD', 'X778XXS', 'X779XXA', 'X779XXD',
    'X779XXS', 'X780XXA', 'X780XXD', 'X780XXS', 'X781XXA', 'X781XXD', 'X781XXS', 'X782XXA', 'X782XXD', 'X782XXS', 'X788XXA', 'X788XXD',
    'X788XXS', 'X789XXA', 'X789XXD', 'X789XXS', 'X79XXXA', 'X79XXXD', 'X79XXXS', 'X80XXXA', 'X80XXXD', 'X80XXXS', 'X810XXA', 'X810XXD',
    'X810XXS', 'X811XXA', 'X811XXD', 'X811XXS', 'X818XXA', 'X818XXD', 'X818XXS', 'X820XXA', 'X820XXD', 'X820XXS', 'X821XXA', 'X821XXD',
    'X821XXS', 'X822XXA', 'X822XXD', 'X822XXS', 'X828XXA', 'X828XXD', 'X828XXS', 'X830XXA', 'X830XXD', 'X830XXS', 'X831XXA', 'X831XXD',
    'X831XXS', 'X832XXA', 'X832XXD', 'X832XXS', 'X838XXA', 'X838XXD', 'X838XXS' }

// codes: icd-10-cm
define "HCC 60 Codes":
  { 'F21', 'F440', 'F441', 'F4481', 'F481', 'F600', 'F601', 'F602', 'F603', 'F604', 'F605', 'F606',
    'F607', 'F6081', 'F6089', 'F609' }

// codes: icd-10-cm
define "HCC 70 Codes":
  { 'G8250', 'G8251', 'G8252', 'G8253', 'G8254', 'R532', 'S14111A', 'S14111D', 'S14111S', 'S14112A', 'S14112D', 'S14112S',
    'S14113A', 'S14113D', 'S14113S', 'S14114A', 'S14114D', 'S14114S', 'S14115A', 'S14115D', 'S14115S', 'S14116A', 'S14116D', 'S14116S',
    'S14117A', 'S14117D', 'S14117S', 'S14118A', 'S14118D', 'S14118S', 'S14119A', 'S14119D', 'S14119S' }

// codes: icd-10-cm
define "HCC 71 Codes":
  { 'G8220', 'G8221', 'G8222', 'S24111A', 'S24111D', 'S24111S', 'S24112A', 'S24112D', 'S24112S', 'S24113A', 'S24113D', 'S24113S',
    'S24114A', 'S24114D', 'S24114S', 'S24119A', 'S24119D', 'S24119S' }

// codes: icd-10-cm
define "HCC 72 Codes":
  { 'B0082', 'B0112', 'B0224', 'G041', 'G0482', 'G0489', 'G0491', 'G054', 'G110', 'G1110', 'G1111', 'G1119',
    'G112', 'G113', 'G114', 'G115', 'G116', 'G118', 'G119', 'G120', 'G121', 'G128', 'G129', 'G320',
    'G3281', 'G373', 'G374', 'G834', 'G901', 'G950', 'G9511', 'G9519', 'G9520', 'G9529', 'G9581', 'G9589',
    'G959', 'G992', 'Q000', 'Q001', 'Q002', 'Q010', 'Q011', 'Q012', 'Q018', 'Q019', 'Q02', 'Q030',
    'Q031', 'Q038', 'Q039', 'Q040', 'Q041', 'Q042', 'Q043', 'Q044', 'Q045', 'Q046', 'Q048', 'Q049',
    'Q050', 'Q051', 'Q052', 'Q053', 'Q054', 'Q055', 'Q056', 'Q057', 'Q058', 'Q059', 'Q060', 'Q061',
    'Q062', 'Q063', 'Q064', 'Q068', 'Q069', 'Q0700', 'Q0701', 'Q0702', 'Q0703', 'Q078', 'Q079', 'S140XXA',
    'S140XXD', 'S140XXS', 'S14101A', 'S14101D', 'S14101S', 'S14102A', 'S14102D', 'S14102S', 'S14103A', 'S14103D', 'S14103S', 'S14104A',
    'S14104D', 'S14104S', 'S14105A', 'S14105D', 'S14105S', 'S14106A', 'S14106D', 'S14106S', 'S14107A', 'S14107D', 'S14107S', 'S14108A',
    'S14108D', 'S14108S', 'S14109A', 'S14109D', 'S14109S', 'S14121A', 'S14121D', 'S14121S', 'S14122A', 'S14122D', 'S14122S', 'S14123A',
    'S14123D', 'S14123S', 'S14124A', 'S14124D', 'S14124S', 'S14125A', 'S14125D', 'S14125S', 'S14126A', 'S14126D', 'S14126S', 'S14127A',
    'S14127D', 'S14127S', 'S14128A', 'S14128D', 'S14128S', 'S14129A', 'S14129D', 'S14129S', 'S14131A', 'S14131D', 'S14131S', 'S14132A',
    'S14132D', 'S14132S', 'S14133A', 'S14133D', 'S14133S', 'S14134A', 'S14134D', 'S14134S', 'S14135A', 'S14135D', 'S14135S', 'S14136A',
    'S14136D', 'S14136S', 'S14137A', 'S14137D', 'S14137S', 'S14138A', 'S14138D', 'S14138S', 'S14139A', 'S14139D', 'S14139S', 'S14141A',
    'S14141D', 'S14141S', 'S14142A', 'S14142D', 'S14142S', 'S14143A', 'S14143D', 'S14143S', 'S14144A', 'S14144D', 'S14144S', 'S14145A',
    'S14145D', 'S14145S', 'S14146A', 'S14146D', 'S14146S', 'S14147A', 'S14147D', 'S14147S', 'S14148A', 'S14148D', 'S14148S', 'S14149A',
    'S14149D', 'S14149S', 'S14151A', 'S14151D', 'S14151S', 'S14152A', 'S14152D', 'S14152S', 'S14153A', 'S14153D', 'S14153S', 'S14154A',
    'S14154D', 'S14154S', 'S14155A', 'S14155D', 'S14155S', 'S14156A', 'S14156D', 'S14156S', 'S14157A', 'S14157D', 'S14157S', 'S14158A',
    'S14158D', 'S14158S', 'S14159A', 'S14159D', 'S14159S', 'S240XXA', 'S240XXD', 'S240XXS', 'S24101A', 'S24101D', 'S24101S', 'S24102A',
    'S24102D', 'S24102S', 'S24103A', 'S24103D', 'S24103S', 'S24104A', 'S24104D', 'S24104S', 'S24109A', 'S24109D', 'S24109S', 'S24131A',
    'S24131D', 'S24131S', 'S24132A', 'S24132D', 'S24132S', 'S24133A', 'S24133D', 'S24133S', 'S24134A', 'S24134D', 'S24134S', 'S24139A',
    'S24139D', 'S24139S', 'S24141A', 'S24141D', 'S24141S', 'S24142A', 'S24142D', 'S24142S', 'S24143A', 'S24143D', 'S24143S', 'S24144A',
    'S24144D', 'S24144S', 'S24149A', 'S24149D', 'S24149S', 'S24151A', 'S24151D', 'S24151S', 'S24152A', 'S24152D', 'S24152S', 'S24153A',
    'S24153D', 'S24153S', 'S24154A', 'S24154D', 'S24154S', 'S24159A', 'S24159D', 'S24159S', 'S3401XA', 'S3401XD', 'S3401XS', 'S3402XA',
    'S3402XD', 'S3402XS', 'S34101A', 'S34101D', 'S34101S', 'S34102A', 'S34102D', 'S34102S', 'S34103A', 'S34103D', 'S34103S', 'S34104A',
    'S34104D', 'S34104S', 'S34105A', 'S34105D', 'S34105S', 'S34109A', 'S34109D', 'S34109S', 'S34111A', 'S34111D', 'S34111S', 'S34112A',
    'S34112D', 'S34112S', 'S34113A', 'S34113D', 'S34113S', 'S34114A', 'S34114D', 'S34114S', 'S34115A', 'S34115D', 'S34115S', 'S34119A',
    'S34119D', 'S34119S', 'S34121A', 'S34121D', 'S34121S', 'S34122A', 'S34122D', 'S34122S', 'S34123A', 'S34123D', 'S34123S', 'S34124A',
    'S34124D', 'S34124S', 'S34125A', 'S34125D', 'S34125S', 'S34129A', 'S34129D', 'S34129S', 'S34131A', 'S34131D', 'S34131S', 'S34132A',
    'S34132D', 'S34132S', 'S34139A', 'S34139D', 'S34139S', 'S343XXA' }

// codes: icd-10-cm
define "HCC 73 Codes":
  { 'G1220', 'G1221', 'G1222', 'G1223', 'G1224', 'G1225', 'G1229' }

// codes: icd-10-cm
define "HCC 74 Codes":
  { 'G800', 'G801', 'G802', 'G803', 'G804', 'G808', 'G809' }

// codes: icd-10-cm
define "HCC 76 Codes":
  { 'G7100', 'G7101', 'G7102', 'G71031', 'G71032', 'G71033', 'G710340', 'G710341', 'G710342', 'G710349', 'G71035', 'G71036',
    'G71038', 'G71039', 'G7109', 'G7111', 'G7120', 'G7121', 'G71220', 'G71228', 'G7129' }

// codes: icd-10-cm
define "HCC 77 Codes":
  { 'G35', 'G35A', 'G35B0', 'G35B1', 'G35B2', 'G35C0', 'G35C1', 'G35C2', 'G35D', 'G360', 'G361', 'G368',
    'G369', 'G370', 'G371', 'G372', 'G375', 'G3781', 'G3789', 'G379' }

// codes: icd-10-cm
define "HCC 78 Codes":
  { 'G10', 'G20A1', 'G20A2', 'G20B1', 'G20B2', 'G20C', 'G2111', 'G2119', 'G212', 'G213', 'G214', 'G218',
    'G219', 'G230', 'G231', 'G232', 'G233', 'G238', 'G239', 'G903' }

// codes: icd-10-cm
define "HCC 79 Codes":
  { 'G40001', 'G40009', 'G40011', 'G40019', 'G40101', 'G40109', 'G40111', 'G40119', 'G40201', 'G40209', 'G40211', 'G40219',
    'G40301', 'G40309', 'G40311', 'G40319', 'G40401', 'G40409', 'G40411', 'G40419', 'G4042', 'G40501', 'G40509', 'G40801',
    'G40802', 'G40803', 'G40804', 'G40811', 'G40812', 'G40813', 'G40814', 'G40821', 'G40822', 'G40823', 'G40824', 'G40833',
    'G40834', 'G40841', 'G40842', 'G40843', 'G40844', 'G4089', 'G40901', 'G40909', 'G40911', 'G40919', 'G40A01', 'G40A09',
    'G40A11', 'G40A19', 'G40B01', 'G40B09', 'G40B11', 'G40B19', 'G40C01', 'G40C09', 'G40C11', 'G40C19', 'G9345', 'R5600',
    'R5601', 'R561', 'R569' }

// codes: icd-10-cm
define "HCC 88 Codes":
  { 'I201', 'I202', 'I2081', 'I2089', 'I209', 'I25111', 'I25112', 'I25118', 'I25119', 'I25701', 'I25702', 'I25708',
    'I25709', 'I25711', 'I25712', 'I25718', 'I25719', 'I25721', 'I25722', 'I25728', 'I25729', 'I25731', 'I25732', 'I25738',
    'I25739', 'I25751', 'I25752', 'I25758', 'I25759', 'I25761', 'I25762', 'I25768', 'I25769', 'I25791', 'I25792', 'I25798',
    'I25799' }

// codes: icd-10-cm
define "HCC 99, 100, 103 Codes":
  { 'G8100', 'G8101', 'G8102', 'G8103', 'G8104', 'G8110', 'G8111', 'G8112', 'G8113', 'G8114', 'G8190', 'G8191',
    'G8192', 'G8193', 'G8194', 'I6000', 'I6001', 'I6002', 'I6010', 'I6011', 'I6012', 'I602', 'I6030', 'I6031',
    'I6032', 'I604', 'I6050', 'I6051', 'I6052', 'I606', 'I607', 'I608', 'I609', 'I610', 'I611', 'I612',
    'I613', 'I614', 'I615', 'I616', 'I618', 'I619', 'I6200', 'I6201', 'I6202', 'I6203', 'I621', 'I629',
    'I6300', 'I63011', 'I63012', 'I63013', 'I63019', 'I6302', 'I63031', 'I63032', 'I63033', 'I63039', 'I6309', 'I6310',
    'I63111', 'I63112', 'I63113', 'I63119', 'I6312', 'I63131', 'I63132', 'I63133', 'I63139', 'I6319', 'I6320', 'I63211',
    'I63212', 'I63213', 'I63219', 'I6322', 'I63231', 'I63232', 'I63233', 'I63239', 'I6329', 'I6330', 'I63311', 'I63312',
    'I63313', 'I63319', 'I63321', 'I63322', 'I63323', 'I63329', 'I63331', 'I63332', 'I63333', 'I63339', 'I63341', 'I63342',
    'I63343', 'I63349', 'I6339', 'I6340', 'I63411', 'I63412', 'I63413', 'I63419', 'I63421', 'I63422', 'I63423', 'I63429',
    'I63431', 'I63432', 'I63433', 'I63439', 'I63441', 'I63442', 'I63443', 'I63449', 'I6349', 'I6350', 'I63511', 'I63512',
    'I63513', 'I63519', 'I63521', 'I63522', 'I63523', 'I63529', 'I63531', 'I63532', 'I63533', 'I63539', 'I63541', 'I63542',
    'I63543', 'I63549', 'I6359', 'I636', 'I6381', 'I6389', 'I639', 'I69051', 'I69052', 'I69053', 'I69054', 'I69059',
    'I69151', 'I69152', 'I69153', 'I69154', 'I69159', 'I69251', 'I69252', 'I69253', 'I69254', 'I69259', 'I69351', 'I69352',
    'I69353', 'I69354', 'I69359', 'I69851', 'I69852', 'I69853', 'I69854', 'I69859', 'I69951', 'I69952', 'I69953', 'I69954',
    'I69959', 'I97810', 'I97811', 'I97820', 'I97821', 'P91821', 'P91822', 'P91823', 'P91829' }

// codes: icd-10-cm
define "HCC 106 Codes":
  { 'A480', 'E0852', 'E0952', 'E1052', 'E1152', 'E1352', 'I70231', 'I70232', 'I70233', 'I70234', 'I70235', 'I70238',
    'I70239', 'I70241', 'I70242', 'I70243', 'I70244', 'I70245', 'I70248', 'I70249', 'I7025', 'I70261', 'I70262', 'I70263',
    'I70268', 'I70269', 'I70331', 'I70332', 'I70333', 'I70334', 'I70335', 'I70338', 'I70339', 'I70341', 'I70342', 'I70343',
    'I70344', 'I70345', 'I70348', 'I70349', 'I7035', 'I70361', 'I70362', 'I70363', 'I70368', 'I70369', 'I70431', 'I70432',
    'I70433', 'I70434', 'I70435', 'I70438', 'I70439', 'I70441', 'I70442', 'I70443', 'I70444', 'I70445', 'I70448', 'I70449',
    'I7045', 'I70461', 'I70462', 'I70463', 'I70468', 'I70469', 'I70531', 'I70532', 'I70533', 'I70534', 'I70535', 'I70538',
    'I70539', 'I70541', 'I70542', 'I70543', 'I70544', 'I70545', 'I70548', 'I70549', 'I7055', 'I70561', 'I70562', 'I70563',
    'I70568', 'I70569', 'I70631', 'I70632', 'I70633', 'I70634', 'I70635', 'I70638', 'I70639', 'I70641', 'I70642', 'I70643',
    'I70644', 'I70645', 'I70648', 'I70649', 'I7065', 'I70661', 'I70662', 'I70663', 'I70668', 'I70669', 'I70731', 'I70732',
    'I70733', 'I70734', 'I70735', 'I70738', 'I70739', 'I70741', 'I70742', 'I70743', 'I70744', 'I70745', 'I70748', 'I70749',
    'I7075', 'I70761', 'I70762', 'I70763', 'I70768', 'I70769', 'I7301', 'I96' }

// codes: icd-10-cm
define "HCC 114 Codes":
  { 'A481', 'J150', 'J151', 'J1520', 'J15211', 'J15212', 'J1529', 'J155', 'J1561', 'J1569', 'J158', 'J690',
    'J691', 'J698', 'J95851' }

// codes: icd-10-cm
define "HCC 115 Codes":
  { 'A0103', 'A0222', 'A065', 'A202', 'A212', 'A221', 'A420', 'A430', 'A5484', 'B380', 'B381', 'B382',
    'B390', 'B391', 'B392', 'B400', 'B401', 'B402', 'B410', 'B664', 'B671', 'J13', 'J14', 'J153',
    'J154', 'J181', 'J850', 'J851', 'J852', 'J853', 'J860', 'J869' }

// codes: icd-10-cm
define "HCC 122 Codes":
  { 'E083511', 'E083512', 'E083513', 'E083519', 'E083521', 'E083522', 'E083523', 'E083529', 'E083531', 'E083532', 'E083533', 'E083539',
    'E083541', 'E083542', 'E083543', 'E083549', 'E083551', 'E083552', 'E083553', 'E083559', 'E083591', 'E083592', 'E083593', 'E083599',
    'E093511', 'E093512', 'E093513', 'E093519', 'E093521', 'E093522', 'E093523', 'E093529', 'E093531', 'E093532', 'E093533', 'E093539',
    'E093541', 'E093542', 'E093543', 'E093549', 'E093551', 'E093552', 'E093553', 'E093559', 'E093591', 'E093592', 'E093593', 'E093599',
    'E103511', 'E103512', 'E103513', 'E103519', 'E103521', 'E103522', 'E103523', 'E103529', 'E103531', 'E103532', 'E103533', 'E103539',
    'E103541', 'E103542', 'E103543', 'E103549', 'E103551', 'E103552', 'E103553', 'E103559', 'E103591', 'E103592', 'E103593', 'E103599',
    'E113511', 'E113512', 'E113513', 'E113519', 'E113521', 'E113522', 'E113523', 'E113529', 'E113531', 'E113532', 'E113533', 'E113539',
    'E113541', 'E113542', 'E113543', 'E113549', 'E113551', 'E113552', 'E113553', 'E113559', 'E113591', 'E113592', 'E113593', 'E113599',
    'E133511', 'E133512', 'E133513', 'E133519', 'E133521', 'E133522', 'E133523', 'E133529', 'E133531', 'E133532', 'E133533', 'E133539',
    'E133541', 'E133542', 'E133543', 'E133549', 'E133551', 'E133552', 'E133553', 'E133559', 'E133591', 'E133592', 'E133593', 'E133599',
    'H36821', 'H36822', 'H36823', 'H36829', 'H4310', 'H4311', 'H4312', 'H4313' }

// codes: icd-10-cm
define "HCC 134, 136 Codes":
  { 'I120', 'I1311', 'I132', 'N185', 'N186', 'T81502A', 'T81502D', 'T81502S', 'T81512A', 'T81512D', 'T81512S', 'T81522A',
    'T81522D', 'T81522S', 'T81532A', 'T81532D', 'T81532S', 'T81592A', 'T81592D', 'T81592S', 'T8241XA', 'T8241XD', 'T8241XS', 'T8242XA',
    'T8242XD', 'T8242XS', 'T8243XA', 'T8243XD', 'T8243XS', 'T8249XA', 'T8249XD', 'T8249XS', 'T85611A', 'T85611D', 'T85611S', 'T85621A',
    'T85621D', 'T85621S', 'T85631A', 'T85631D', 'T85631S', 'T85691A', 'T85691D', 'T85691S', 'T8571XA', 'T8571XD', 'T8571XS', 'Y622',
    'Z4901', 'Z4902', 'Z4931', 'Z4932', 'Z91151', 'Z91158', 'Z91A51', 'Z91A58', 'Z992' }

// codes: icd-10-cm
define "HCC 135 Codes":
  { 'N170', 'N171', 'N172', 'N178', 'N179' }

// codes: icd-10-cm
define "HCC 137 Codes":
  { 'N184' }

// codes: icd-10-cm
define "HCC 138 Codes":
  { 'N1830', 'N1831', 'N1832' }

// codes: icd-10-cm
define "HCC 161 Codes":
  { 'E08621', 'E08622', 'E09621', 'E09622', 'E10621', 'E10622', 'E11621', 'E11622', 'E13621', 'E13622', 'I70231', 'I70232',
    'I70233', 'I70234', 'I70235', 'I70238', 'I70239', 'I70241', 'I70242', 'I70243', 'I70244', 'I70245', 'I70248', 'I70249',
    'I7025', 'I70331', 'I70332', 'I70333', 'I70334', 'I70335', 'I70338', 'I70339', 'I70341', 'I70342', 'I70343', 'I70344',
    'I70345', 'I70348', 'I70349', 'I7035', 'I70431', 'I70432', 'I70433', 'I70434', 'I70435', 'I70438', 'I70439', 'I70441',
    'I70442', 'I70443', 'I70444', 'I70445', 'I70448', 'I70449', 'I7045', 'I70531', 'I70532', 'I70533', 'I70534', 'I70535',
    'I70538', 'I70539', 'I70541', 'I70542', 'I70543', 'I70544', 'I70545', 'I70548', 'I70549', 'I7055', 'I70631', 'I70632',
    'I70633', 'I70634', 'I70635', 'I70638', 'I70639', 'I70641', 'I70642', 'I70643', 'I70644', 'I70645', 'I70648', 'I70649',
    'I7065', 'I70731', 'I70732', 'I70733', 'I70734', 'I70735', 'I70738', 'I70739', 'I70741', 'I70742', 'I70743', 'I70744',
    'I70745', 'I70748', 'I70749', 'I7075', 'L97101', 'L97102', 'L97103', 'L97104', 'L97105', 'L97106', 'L97108', 'L97109',
    'L97111', 'L97112', 'L97113', 'L97114', 'L97115', 'L97116', 'L97118', 'L97119', 'L97121', 'L97122', 'L97123', 'L97124',
    'L97125', 'L97126', 'L97128', 'L97129', 'L97201', 'L97202', 'L97203', 'L97204', 'L97205', 'L97206', 'L97208', 'L97209',
    'L97211', 'L97212', 'L97213', 'L97214', 'L97215', 'L97216', 'L97218', 'L97219', 'L97221', 'L97222', 'L97223', 'L97224',
    'L97225', 'L97226', 'L97228', 'L97229', 'L97301', 'L97302', 'L97303', 'L97304', 'L97305', 'L97306', 'L97308', 'L97309',
    'L97311', 'L97312', 'L97313', 'L97314', 'L97315', 'L97316', 'L97318', 'L97319', 'L97321', 'L97322', 'L97323', 'L97324',
    'L97325', 'L97326', 'L97328', 'L97329', 'L97401', 'L97402', 'L97403', 'L97404', 'L97405', 'L97406', 'L97408', 'L97409',
    'L97411', 'L97412', 'L97413', 'L97414', 'L97415', 'L97416', 'L97418', 'L97419', 'L97421', 'L97422', 'L97423', 'L97424',
    'L97425', 'L97426', 'L97428', 'L97429', 'L97501', 'L97502', 'L97503', 'L97504', 'L97505', 'L97506', 'L97508', 'L97509',
    'L97511', 'L97512', 'L97513', 'L97514', 'L97515', 'L97516', 'L97518', 'L97519', 'L97521', 'L97522', 'L97523', 'L97524',
    'L97525', 'L97526', 'L97528', 'L97529', 'L97801', 'L97802', 'L97803', 'L97804', 'L97805', 'L97806', 'L97808', 'L97809',
    'L97811', 'L97812', 'L97813', 'L97814', 'L97815', 'L97816', 'L97818', 'L97819', 'L97821', 'L97822', 'L97823', 'L97824',
    'L97825', 'L97826', 'L97828', 'L97829', 'L97901', 'L97902', 'L97903', 'L97904', 'L97905', 'L97906', 'L97908', 'L97909',
    'L97911', 'L97912', 'L97913', 'L97914', 'L97915', 'L97916', 'L97918', 'L97919', 'L97921', 'L97922', 'L97923', 'L97924',
    'L97925', 'L97926', 'L97928', 'L97929', 'L98411', 'L98412', 'L98413', 'L98414', 'L98415', 'L98416', 'L98418', 'L98419',
    'L98421', 'L98422', 'L98423', 'L98424', 'L98425', 'L98426', 'L98428', 'L98429', 'L98431', 'L98432', 'L98433', 'L98434',
    'L98435', 'L98436', 'L98438', 'L98439', 'L98441', 'L98442', 'L98443', 'L98444', 'L98445', 'L98446', 'L98448', 'L98449',
    'L98451', 'L98452', 'L98453', 'L98454', 'L98455', 'L98456', 'L98458', 'L98459', 'L98461', 'L98462', 'L98463', 'L98464',
    'L98465', 'L98466', 'L98468', 'L98469', 'L98471', 'L98472', 'L98473', 'L98474', 'L98475', 'L98476', 'L98478', 'L98479',
    'L98491', 'L98492', 'L98493', 'L98494', 'L98495', 'L98496', 'L98498', 'L98499', 'L98A111', 'L98A112', 'L98A113', 'L98A114',
    'L98A115', 'L98A116', 'L98A118', 'L98A119', 'L98A121', 'L98A122', 'L98A123', 'L98A124', 'L98A125', 'L98A126', 'L98A128', 'L98A129',
    'L98A191', 'L98A192', 'L98A193', 'L98A194', 'L98A195', 'L98A196', 'L98A198', 'L98A199', 'L98A211', 'L98A212', 'L98A213', 'L98A214',
    'L98A215', 'L98A216', 'L98A218', 'L98A219', 'L98A221', 'L98A222', 'L98A223', 'L98A224', 'L98A225', 'L98A226', 'L98A228', 'L98A229',
    'L98A291', 'L98A292', 'L98A293', 'L98A294', 'L98A295', 'L98A296', 'L98A298', 'L98A299', 'L98A311', 'L98A312', 'L98A313', 'L98A314',
    'L98A315', 'L98A316', 'L98A318', 'L98A319', 'L98A321', 'L98A322', 'L98A323', 'L98A324', 'L98A325', 'L98A326', 'L98A328', 'L98A329',
    'L98A391', 'L98A392', 'L98A393', 'L98A394', 'L98A395', 'L98A396', 'L98A398', 'L98A399' }

// codes: icd-10-cm
define "HCC 162 Codes":
  { 'L1230', 'L1231', 'L1235', 'L511', 'L512', 'L513', 'T3111', 'T3121', 'T3122', 'T3131', 'T3132', 'T3133',
    'T3141', 'T3142', 'T3143', 'T3144', 'T3151', 'T3152', 'T3153', 'T3154', 'T3155', 'T3161', 'T3162', 'T3163',
    'T3164', 'T3165', 'T3166', 'T3171', 'T3172', 'T3173', 'T3174', 'T3175', 'T3176', 'T3177', 'T3181', 'T3182',
    'T3183', 'T3184', 'T3185', 'T3186', 'T3187', 'T3188', 'T3191', 'T3192', 'T3193', 'T3194', 'T3195', 'T3196',
    'T3197', 'T3198', 'T3199', 'T3211', 'T3221', 'T3222', 'T3231', 'T3232', 'T3233', 'T3241', 'T3242', 'T3243',
    'T3244', 'T3251', 'T3252', 'T3253', 'T3254', 'T3255', 'T3261', 'T3262', 'T3263', 'T3264', 'T3265', 'T3266',
    'T3271', 'T3272', 'T3273', 'T3274', 'T3275', 'T3276', 'T3277', 'T3281', 'T3282', 'T3283', 'T3284', 'T3285',
    'T3286', 'T3287', 'T3288', 'T3291', 'T3292', 'T3293', 'T3294', 'T3295', 'T3296', 'T3297', 'T3298', 'T3299' }

// codes: icd-10-cm
define "HCC 170 Codes":
  { 'M80051A', 'M80052A', 'M80059A', 'M80851A', 'M80852A', 'M80859A', 'M84451A', 'M84452A', 'M84453A', 'M84459A', 'M84551A', 'M84552A',
    'M84553A', 'M84559A', 'M84651A', 'M84652A', 'M84653A', 'M84659A', 'M84754A', 'M84755A', 'M84756A', 'M84757A', 'M84758A', 'M84759A',
    'M9701XA', 'M9702XA', 'S32301A', 'S32301B', 'S32302A', 'S32302B', 'S32309A', 'S32309B', 'S32311A', 'S32311B', 'S32312A', 'S32312B',
    'S32313A', 'S32313B', 'S32314A', 'S32314B', 'S32315A', 'S32315B', 'S32316A', 'S32316B', 'S32391A', 'S32391B', 'S32392A', 'S32392B',
    'S32399A', 'S32399B', 'S32401A', 'S32401B', 'S32402A', 'S32402B', 'S32409A', 'S32409B', 'S32411A', 'S32411B', 'S32412A', 'S32412B',
    'S32413A', 'S32413B', 'S32414A', 'S32414B', 'S32415A', 'S32415B', 'S32416A', 'S32416B', 'S32421A', 'S32421B', 'S32422A', 'S32422B',
    'S32423A', 'S32423B', 'S32424A', 'S32424B', 'S32425A', 'S32425B', 'S32426A', 'S32426B', 'S32431A', 'S32431B', 'S32432A', 'S32432B',
    'S32433A', 'S32433B', 'S32434A', 'S32434B', 'S32435A', 'S32435B', 'S32436A', 'S32436B', 'S32441A', 'S32441B', 'S32442A', 'S32442B',
    'S32443A', 'S32443B', 'S32444A', 'S32444B', 'S32445A', 'S32445B', 'S32446A', 'S32446B', 'S32451A', 'S32451B', 'S32452A', 'S32452B',
    'S32453A', 'S32453B', 'S32454A', 'S32454B', 'S32455A', 'S32455B', 'S32456A', 'S32456B', 'S32461A', 'S32461B', 'S32462A', 'S32462B',
    'S32463A', 'S32463B', 'S32464A', 'S32464B', 'S32465A', 'S32465B', 'S32466A', 'S32466B', 'S32471A', 'S32471B', 'S32472A', 'S32472B',
    'S32473A', 'S32473B', 'S32474A', 'S32474B', 'S32475A', 'S32475B', 'S32476A', 'S32476B', 'S32481A', 'S32481B', 'S32482A', 'S32482B',
    'S32483A', 'S32483B', 'S32484A', 'S32484B', 'S32485A', 'S32485B', 'S32486A', 'S32486B', 'S32491A', 'S32491B', 'S32492A', 'S32492B',
    'S32499A', 'S32499B', 'S32501A', 'S32501B', 'S32502A', 'S32502B', 'S32509A', 'S32509B', 'S32511A', 'S32511B', 'S32512A', 'S32512B',
    'S32519A', 'S32519B', 'S32591A', 'S32591B', 'S32592A', 'S32592B', 'S32599A', 'S32599B', 'S32601A', 'S32601B', 'S32602A', 'S32602B',
    'S32609A', 'S32609B', 'S32611A', 'S32611B', 'S32612A', 'S32612B', 'S32613A', 'S32613B', 'S32614A', 'S32614B', 'S32615A', 'S32615B',
    'S32616A', 'S32616B', 'S32691A', 'S32691B', 'S32692A', 'S32692B', 'S32699A', 'S32699B', 'S32810A', 'S32810B', 'S32811A', 'S32811B',
    'S3282XA', 'S3282XB', 'S3289XA', 'S3289XB', 'S329XXA', 'S329XXB', 'S72001A', 'S72001B', 'S72001C', 'S72002A', 'S72002B', 'S72002C',
    'S72009A', 'S72009B', 'S72009C', 'S72011A', 'S72011B', 'S72011C', 'S72012A', 'S72012B', 'S72012C', 'S72019A', 'S72019B', 'S72019C',
    'S72021A', 'S72021B', 'S72021C', 'S72022A', 'S72022B', 'S72022C', 'S72023A', 'S72023B', 'S72023C', 'S72024A', 'S72024B', 'S72024C',
    'S72025A', 'S72025B', 'S72025C', 'S72026A', 'S72026B', 'S72026C', 'S72031A', 'S72031B', 'S72031C', 'S72032A', 'S72032B', 'S72032C',
    'S72033A', 'S72033B', 'S72033C', 'S72034A', 'S72034B', 'S72034C', 'S72035A', 'S72035B', 'S72035C', 'S72036A', 'S72036B', 'S72036C',
    'S72041A', 'S72041B', 'S72041C', 'S72042A', 'S72042B', 'S72042C', 'S72043A', 'S72043B', 'S72043C', 'S72044A', 'S72044B', 'S72044C',
    'S72045A', 'S72045B', 'S72045C', 'S72046A', 'S72046B', 'S72046C', 'S72051A', 'S72051B', 'S72051C', 'S72052A', 'S72052B', 'S72052C',
    'S72059A', 'S72059B', 'S72059C', 'S72061A', 'S72061B', 'S72061C', 'S72062A', 'S72062B', 'S72062C', 'S72063A', 'S72063B', 'S72063C',
    'S72064A', 'S72064B', 'S72064C', 'S72065A', 'S72065B', 'S72065C', 'S72066A', 'S72066B', 'S72066C', 'S72091A', 'S72091B', 'S72091C',
    'S72092A', 'S72092B', 'S72092C', 'S72099A', 'S72099B', 'S72099C', 'S72101A', 'S72101B', 'S72101C', 'S72102A', 'S72102B', 'S72102C',
    'S72109A', 'S72109B', 'S72109C', 'S72111A', 'S72111B', 'S72111C', 'S72112A', 'S72112B', 'S72112C', 'S72113A', 'S72113B', 'S72113C',
    'S72114A', 'S72114B', 'S72114C', 'S72115A', 'S72115B', 'S72115C', 'S72116A', 'S72116B', 'S72116C', 'S72121A', 'S72121B', 'S72121C',
    'S72122A', 'S72122B', 'S72122C', 'S72123A', 'S72123B', 'S72123C', 'S72124A', 'S72124B', 'S72124C', 'S72125A', 'S72125B', 'S72125C',
    'S72126A', 'S72126B', 'S72126C', 'S72131A', 'S72131B', 'S72131C', 'S72132A', 'S72132B', 'S72132C', 'S72133A', 'S72133B', 'S72133C',
    'S72134A', 'S72134B', 'S72134C', 'S72135A', 'S72135B', 'S72135C', 'S72136A', 'S72136B', 'S72136C', 'S72141A', 'S72141B', 'S72141C',
    'S72142A', 'S72142B', 'S72142C', 'S72143A', 'S72143B', 'S72143C', 'S72144A', 'S72144B', 'S72144C', 'S72145A', 'S72145B', 'S72145C',
    'S72146A', 'S72146B', 'S72146C', 'S7221XA', 'S7221XB', 'S7221XC', 'S7222XA', 'S7222XB', 'S7222XC', 'S7223XA', 'S7223XB', 'S7223XC',
    'S7224XA', 'S7224XB', 'S7224XC', 'S7225XA', 'S7225XB', 'S7225XC', 'S7226XA', 'S7226XB', 'S7226XC', 'S72301A', 'S72301B', 'S72301C',
    'S72302A', 'S72302B', 'S72302C', 'S72309A', 'S72309B', 'S72309C', 'S72321A', 'S72321B', 'S72321C', 'S72322A', 'S72322B', 'S72322C',
    'S72323A', 'S72323B', 'S72323C', 'S72324A', 'S72324B', 'S72324C', 'S72325A', 'S72325B', 'S72325C', 'S72326A', 'S72326B', 'S72326C',
    'S72331A', 'S72331B', 'S72331C', 'S72332A', 'S72332B', 'S72332C', 'S72333A', 'S72333B', 'S72333C', 'S72334A', 'S72334B', 'S72334C',
    'S72335A', 'S72335B', 'S72335C', 'S72336A', 'S72336B', 'S72336C', 'S72341A', 'S72341B', 'S72341C', 'S72342A', 'S72342B', 'S72342C',
    'S72343A', 'S72343B', 'S72343C', 'S72344A', 'S72344B', 'S72344C', 'S72345A', 'S72345B', 'S72345C', 'S72346A', 'S72346B', 'S72346C',
    'S72351A', 'S72351B', 'S72351C', 'S72352A', 'S72352B', 'S72352C', 'S72353A', 'S72353B', 'S72353C', 'S72354A', 'S72354B', 'S72354C',
    'S72355A', 'S72355B', 'S72355C', 'S72356A', 'S72356B', 'S72356C', 'S72361A', 'S72361B', 'S72361C', 'S72362A', 'S72362B', 'S72362C',
    'S72363A', 'S72363B', 'S72363C', 'S72364A', 'S72364B', 'S72364C', 'S72365A', 'S72365B', 'S72365C', 'S72366A', 'S72366B', 'S72366C',
    'S72391A', 'S72391B', 'S72391C', 'S72392A', 'S72392B', 'S72392C', 'S72399A', 'S72399B', 'S72399C', 'S72401A', 'S72401B', 'S72401C',
    'S72402A', 'S72402B', 'S72402C', 'S72409A', 'S72409B', 'S72409C', 'S72411A', 'S72411B', 'S72411C', 'S72412A', 'S72412B', 'S72412C',
    'S72413A', 'S72413B', 'S72413C', 'S72414A', 'S72414B', 'S72414C', 'S72415A', 'S72415B', 'S72415C', 'S72416A', 'S72416B', 'S72416C',
    'S72421A', 'S72421B', 'S72421C', 'S72422A', 'S72422B', 'S72422C', 'S72423A', 'S72423B', 'S72423C', 'S72424A', 'S72424B', 'S72424C',
    'S72425A', 'S72425B', 'S72425C', 'S72426A', 'S72426B', 'S72426C', 'S72431A', 'S72431B', 'S72431C', 'S72432A', 'S72432B', 'S72432C',
    'S72433A', 'S72433B', 'S72433C', 'S72434A', 'S72434B', 'S72434C', 'S72435A', 'S72435B', 'S72435C', 'S72436A', 'S72436B', 'S72436C',
    'S72441A', 'S72441B', 'S72441C', 'S72442A', 'S72442B', 'S72442C', 'S72443A', 'S72443B', 'S72443C', 'S72444A', 'S72444B', 'S72444C',
    'S72445A', 'S72445B', 'S72445C', 'S72446A', 'S72446B', 'S72446C', 'S72451A', 'S72451B', 'S72451C', 'S72452A', 'S72452B', 'S72452C',
    'S72453A', 'S72453B', 'S72453C', 'S72454A', 'S72454B', 'S72454C', 'S72455A', 'S72455B', 'S72455C', 'S72456A', 'S72456B', 'S72456C',
    'S72461A', 'S72461B', 'S72461C', 'S72462A', 'S72462B', 'S72462C', 'S72463A', 'S72463B', 'S72463C', 'S72464A', 'S72464B', 'S72464C',
    'S72465A', 'S72465B', 'S72465C', 'S72466A', 'S72466B', 'S72466C', 'S72471A', 'S72472A', 'S72479A', 'S72491A', 'S72491B', 'S72491C',
    'S72492A', 'S72492B', 'S72492C', 'S72499A', 'S72499B', 'S72499C', 'S728X1A', 'S728X1B', 'S728X1C', 'S728X2A', 'S728X2B', 'S728X2C',
    'S728X9A', 'S728X9B', 'S728X9C', 'S7290XA', 'S7290XB', 'S7290XC', 'S7291XA', 'S7291XB', 'S7291XC', 'S7292XA', 'S7292XB', 'S7292XC',
    'S73001A', 'S73002A', 'S73003A', 'S73004A', 'S73005A', 'S73006A', 'S73011A', 'S73012A', 'S73013A', 'S73014A', 'S73015A', 'S73016A',
    'S73021A', 'S73022A', 'S73023A', 'S73024A', 'S73025A', 'S73026A', 'S73031A', 'S73032A', 'S73033A', 'S73034A', 'S73035A', 'S73036A',
    'S73041A', 'S73042A', 'S73043A', 'S73044A', 'S73045A', 'S73046A', 'S79001A', 'S79002A', 'S79009A', 'S79011A', 'S79012A', 'S79019A',
    'S79091A', 'S79092A', 'S79099A', 'S79101A', 'S79102A', 'S79109A', 'S79111A', 'S79112A', 'S79119A', 'S79121A', 'S79122A', 'S79129A',
    'S79131A', 'S79132A', 'S79139A', 'S79141A', 'S79142A', 'S79149A', 'S79191A', 'S79192A', 'S79199A' }

// codes: icd-10-cm
define "HCC 176 Codes":
  { 'M96621', 'M96622', 'M96629', 'M96631', 'M96632', 'M96639', 'M9665', 'M96661', 'M96662', 'M96669', 'M96671', 'M96672',
    'M96679', 'M9669', 'N99510', 'N99511', 'N99512', 'N99518', 'N99520', 'N99521', 'N99522', 'N99523', 'N99524', 'N99528',
    'N99530', 'N99531', 'N99532', 'N99533', 'N99534', 'N99538', 'T82310A', 'T82311A', 'T82312A', 'T82318A', 'T82319A', 'T82320A',
    'T82321A', 'T82322A', 'T82328A', 'T82329A', 'T82330A', 'T82331A', 'T82332A', 'T82338A', 'T82339A', 'T82390A', 'T82391A', 'T82392A',
    'T82398A', 'T82399A', 'T82510A', 'T82511A', 'T82513A', 'T82514A', 'T82515A', 'T82518A', 'T82520A', 'T82521A', 'T82523A', 'T82524A',
    'T82525A', 'T82528A', 'T82530A', 'T82531A', 'T82533A', 'T82534A', 'T82535A', 'T82538A', 'T82590A', 'T82591A', 'T82593A', 'T82594A',
    'T82595A', 'T82598A', 'T826XXA', 'T827XXA', 'T82818A', 'T82828A', 'T82838A', 'T82848A', 'T82856A', 'T82858A', 'T82868A', 'T82898A',
    'T83010A', 'T83011A', 'T83012A', 'T83018A', 'T83020A', 'T83021A', 'T83022A', 'T83028A', 'T83030A', 'T83031A', 'T83032A', 'T83038A',
    'T83090A', 'T83091A', 'T83092A', 'T83098A', 'T83110A', 'T83111A', 'T83112A', 'T83113A', 'T83118A', 'T83120A', 'T83121A', 'T83122A',
    'T83123A', 'T83128A', 'T83190A', 'T83191A', 'T83192A', 'T83193A', 'T83198A', 'T8321XA', 'T8322XA', 'T8323XA', 'T8324XA', 'T8325XA',
    'T8329XA', 'T83410A', 'T83411A', 'T83418A', 'T83420A', 'T83421A', 'T83428A', 'T83490A', 'T83491A', 'T83498A', 'T83510A', 'T83511A',
    'T83512A', 'T83518A', 'T83590A', 'T83591A', 'T83592A', 'T83593A', 'T83598A', 'T8361XA', 'T8362XA', 'T8369XA', 'T83711A', 'T83712A',
    'T83713A', 'T83714A', 'T83718A', 'T83719A', 'T83721A', 'T83722A', 'T83723A', 'T83724A', 'T83728A', 'T83729A', 'T8379XA', 'T8381XA',
    'T8382XA', 'T8383XA', 'T8384XA', 'T8385XA', 'T8386XA', 'T8389XA', 'T839XXA', 'T84010A', 'T84011A', 'T84012A', 'T84013A', 'T84018A',
    'T84019A', 'T84020A', 'T84021A', 'T84022A', 'T84023A', 'T84028A', 'T84029A', 'T84030A', 'T84031A', 'T84032A', 'T84033A', 'T84038A',
    'T84039A', 'T84050A', 'T84051A', 'T84052A', 'T84053A', 'T84058A', 'T84059A', 'T84060A', 'T84061A', 'T84062A', 'T84063A', 'T84068A',
    'T84069A', 'T84090A', 'T84091A', 'T84092A', 'T84093A', 'T84098A', 'T84099A', 'T84110A', 'T84111A', 'T84112A', 'T84113A', 'T84114A',
    'T84115A', 'T84116A', 'T84117A', 'T84119A', 'T84120A', 'T84121A', 'T84122A', 'T84123A', 'T84124A', 'T84125A', 'T84126A', 'T84127A',
    'T84129A', 'T84190A', 'T84191A', 'T84192A', 'T84193A', 'T84194A', 'T84195A', 'T84196A', 'T84197A', 'T84199A', 'T84210A', 'T84213A',
    'T84216A', 'T84218A', 'T84220A', 'T84223A', 'T84226A', 'T84228A', 'T84290A', 'T84293A', 'T84296A', 'T84298A', 'T84310A', 'T84318A',
    'T84320A', 'T84328A', 'T84390A', 'T84398A', 'T84410A', 'T84418A', 'T84420A', 'T84428A', 'T84490A', 'T84498A', 'T8450XA', 'T8451XA',
    'T8452XA', 'T8453XA', 'T8454XA', 'T8459XA', 'T8460XA', 'T84610A', 'T84611A', 'T84612A', 'T84613A', 'T84614A', 'T84615A', 'T84619A',
    'T84620A', 'T84621A', 'T84622A', 'T84623A', 'T84624A', 'T84625A', 'T84629A', 'T8463XA', 'T8469XA', 'T847XXA', 'T8481XA', 'T8482XA',
    'T8483XA', 'T8484XA', 'T8485XA', 'T8486XA', 'T8489XA', 'T849XXA', 'T8501XA', 'T8502XA', 'T8503XA', 'T8509XA', 'T85110A', 'T85111A',
    'T85112A', 'T85113A', 'T85118A', 'T85120A', 'T85121A', 'T85122A', 'T85123A', 'T85128A', 'T85190A', 'T85191A', 'T85192A', 'T85193A',
    'T85199A', 'T85615A', 'T85625A', 'T85635A', 'T85695A', 'T8572XA', 'T85730A', 'T85731A', 'T85732A', 'T85733A', 'T85734A', 'T85735A',
    'T85738A', 'T8579XA', 'T85810A', 'T85820A', 'T85830A', 'T85840A', 'T85850A', 'T85860A', 'T85890A', 'T868421', 'T868422', 'T868423',
    'T868429' }

// codes: icd-10-cm
define "HCC 186 Codes":
  { 'J4A0', 'J4A8', 'J4A9', 'M3111', 'T8600', 'T8601', 'T8602', 'T8603', 'T8609', 'T8620', 'T8621', 'T8622',
    'T8623', 'T86290', 'T86298', 'T8630', 'T8631', 'T8632', 'T8633', 'T8639', 'T8640', 'T8641', 'T8642', 'T8643',
    'T8649', 'T865', 'T86810', 'T86811', 'T86812', 'T86818', 'T86819', 'T86850', 'T86851', 'T86852', 'T86858', 'T86859',
    'Z4821', 'Z4823', 'Z4824', 'Z48280', 'Z48290', 'Z941', 'Z942', 'Z943', 'Z944', 'Z9481', 'Z9482', 'Z9483',
    'Z9484', 'Z95811', 'Z95812' }

// codes: icd-10-cm
define "HCC 189 Codes":
  { 'G546', 'G547', 'S48011S', 'S48012S', 'S48019S', 'S48021S', 'S48022S', 'S48029S', 'S48111S', 'S48112S', 'S48119S', 'S48121S',
    'S48122S', 'S48129S', 'S48911S', 'S48912S', 'S48919S', 'S48921S', 'S48922S', 'S48929S', 'S58011S', 'S58012S', 'S58019S', 'S58021S',
    'S58022S', 'S58029S', 'S58111S', 'S58112S', 'S58119S', 'S58121S', 'S58122S', 'S58129S', 'S58911S', 'S58912S', 'S58919S', 'S58921S',
    'S58922S', 'S58929S', 'S68011S', 'S68012S', 'S68019S', 'S68021S', 'S68022S', 'S68029S', 'S68110S', 'S68111S', 'S68112S', 'S68113S',
    'S68114S', 'S68115S', 'S68116S', 'S68117S', 'S68118S', 'S68119S', 'S68120S', 'S68121S', 'S68122S', 'S68123S', 'S68124S', 'S68125S',
    'S68126S', 'S68127S', 'S68128S', 'S68129S', 'S68411S', 'S68412S', 'S68419S', 'S68421S', 'S68422S', 'S68429S', 'S68511S', 'S68512S',
    'S68519S', 'S68521S', 'S68522S', 'S68529S', 'S68610S', 'S68611S', 'S68612S', 'S68613S', 'S68614S', 'S68615S', 'S68616S', 'S68617S',
    'S68618S', 'S68619S', 'S68620S', 'S68621S', 'S68622S', 'S68623S', 'S68624S', 'S68625S', 'S68626S', 'S68627S', 'S68628S', 'S68629S',
    'S68711S', 'S68712S', 'S68719S', 'S68721S', 'S68722S', 'S68729S', 'S78011D', 'S78011S', 'S78012D', 'S78012S', 'S78019D', 'S78019S',
    'S78021D', 'S78021S', 'S78022D', 'S78022S', 'S78029D', 'S78029S', 'S78111D', 'S78111S', 'S78112D', 'S78112S', 'S78119D', 'S78119S',
    'S78121D', 'S78121S', 'S78122D', 'S78122S', 'S78129D', 'S78129S', 'S78911D', 'S78911S', 'S78912D', 'S78912S', 'S78919D', 'S78919S',
    'S78921D', 'S78921S', 'S78922D', 'S78922S', 'S78929D', 'S78929S', 'S88011D', 'S88011S', 'S88012D', 'S88012S', 'S88019D', 'S88019S',
    'S88021D', 'S88021S', 'S88022D', 'S88022S', 'S88029D', 'S88029S', 'S88111D', 'S88111S', 'S88112D', 'S88112S', 'S88119D', 'S88119S',
    'S88121D', 'S88121S', 'S88122D', 'S88122S', 'S88129D', 'S88129S', 'S88911D', 'S88911S', 'S88912D', 'S88912S', 'S88919D', 'S88919S',
    'S88921D', 'S88921S', 'S88922D', 'S88922S', 'S88929D', 'S88929S', 'S98011D', 'S98011S', 'S98012D', 'S98012S', 'S98019D', 'S98019S',
    'S98021D', 'S98021S', 'S98022D', 'S98022S', 'S98029D', 'S98029S', 'S98111D', 'S98111S', 'S98112D', 'S98112S', 'S98119D', 'S98119S',
    'S98121D', 'S98121S', 'S98122D', 'S98122S', 'S98129D', 'S98129S', 'S98131D', 'S98131S', 'S98132D', 'S98132S', 'S98139D', 'S98139S',
    'S98141D', 'S98141S', 'S98142D', 'S98142S', 'S98149D', 'S98149S', 'S98211D', 'S98211S', 'S98212D', 'S98212S', 'S98219D', 'S98219S',
    'S98221D', 'S98221S', 'S98222D', 'S98222S', 'S98229D', 'S98229S', 'S98311D', 'S98311S', 'S98312D', 'S98312S', 'S98319D', 'S98319S',
    'S98321D', 'S98321S', 'S98322D', 'S98322S', 'S98329D', 'S98329S', 'S98911D', 'S98911S', 'S98912D', 'S98912S', 'S98919D', 'S98919S',
    'S98921D', 'S98921S', 'S98922D', 'S98922S', 'S98929D', 'S98929S', 'T8730', 'T8731', 'T8732', 'T8733', 'T8734', 'T8740',
    'T8741', 'T8742', 'T8743', 'T8744', 'T8750', 'T8751', 'T8752', 'T8753', 'T8754', 'T8781', 'T8789', 'T879',
    'Z44101', 'Z44102', 'Z44109', 'Z44111', 'Z44112', 'Z44119', 'Z44121', 'Z44122', 'Z44129', 'Z89411', 'Z89412', 'Z89419',
    'Z89421', 'Z89422', 'Z89429', 'Z89431', 'Z89432', 'Z89439', 'Z89441', 'Z89442', 'Z89449', 'Z89511', 'Z89512', 'Z89519',
    'Z89611', 'Z89612', 'Z89619' }
