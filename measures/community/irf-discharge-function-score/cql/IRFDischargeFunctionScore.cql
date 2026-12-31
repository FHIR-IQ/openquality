library IRFDischargeFunctionScore version '0.1.0'

// Stays in an inpatient rehabilitation facility in which the patient's function score at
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
code "GG0130A Eating": '95019-6' from "LOINC" display 'Eating'
code "GG0130B Oral hygiene": '95018-8' from "LOINC" display 'Oral hygiene'
code "GG0130C Toileting hygiene": '95017-0' from "LOINC" display 'Toileting hygiene'
code "GG0130E Shower or bathe": '95015-4' from "LOINC" display 'Shower/bathe self'
code "GG0130F Upper body dressing": '95014-7' from "LOINC" display 'Upper body dressing'
code "GG0130G Lower body dressing": '95013-9' from "LOINC" display 'Lower body dressing'
code "GG0130H Footwear": '95012-1' from "LOINC" display 'Putting on/taking off footwear'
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
code "GG0170Q Uses wheelchair or scooter": '95738-1' from "LOINC" display 'Does the patient use a wheelchair and/or scooter?'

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
code "GG0100A Self-care before": '85070-1' from "LOINC" display 'Self-Care'
code "Dependent before": 'LA30365-3' from "LOINC" display 'Dependent'
code "Some help before": 'LA30364-6' from "LOINC" display 'Needed some help'
code "GG0100B Walking indoors before": '85071-9' from "LOINC" display 'Indoor Mobility (Ambulation)'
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
code "Bladder 9": 'LA11693-1' from "LOINC" display 'Not applicable'
code "H0400 Bowel continence": '95736-5' from "LOINC" display 'Bowel Continence'
code "Bowel 1": 'LA11048-8' from "LOINC" display 'Occasionally incontinent (one episode of bowel incontinence)'
code "Bowel 2": 'LA11049-6' from "LOINC" display 'Frequently incontinent (2 or more episodes of bowel incontinence, but at least one continent bowel movement)'
code "Bowel 3": 'LA11050-4' from "LOINC" display 'Always incontinent (no episodes of continent bowel movements)'
code "J1750 History of falls": '52552-7' from "LOINC" display 'History of Falls. Has the patient had two or more falls in the past year or any fall with injury in the past year?'
code "J2000 Prior surgery": '83274-1' from "LOINC" display 'Prior Surgery'
code "K0520 Nutrition on admission": '93178-2' from "LOINC" display 'Nutritional Approaches - On Admission.'
code "Intravenous feeding": 'LA18604-1' from "LOINC" display 'Parenteral/IV feeding'
code "Feeding tube": 'LA30294-5' from "LOINC" display 'Feeding tube'
code "Altered diet": 'LA18606-6' from "LOINC" display 'Mechanically altered diet'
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
      indicators: "Indicators"(Stay.observation, Stay.admissionDate),
      atAdmission: "Performance"(Stay.observation, "Admission items", "Skipped Items"(Stay.observation, "Admission items")),
      atDischarge: "Performance"(Stay.observation, "Discharge items", "Skipped Items"(Stay.observation, "Discharge items")),
      admissionModel: "Admission Model"(Stay.dischargeDate),
      dischargeModel: "Discharge Model"(Stay.dischargeDate),
      admissionScore: "Score With Estimates"("Function Items"(usesWheelchair), atAdmission, "Active Rows"(admissionModel, "Estimate Covariates"(indicators, atAdmission, usesWheelchair)), "Thresholds"(admissionModel)),
      dischargeScore: "Score With Estimates"("Function Items"(usesWheelchair), atDischarge, "Active Rows"(dischargeModel, "Estimate Covariates"(indicators, atDischarge, usesWheelchair)), "Thresholds"(dischargeModel))
    return all Tuple {
      observation: Stay.observation,
      admissionScore: admissionScore,
      dischargeScore: Round(dischargeScore, 8),
      expectedScore: "Expected Score"(indicators, admissionScore, Stay.dischargeDate)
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

// ------------------------------------------------- 4. Function score

// Ten values, so from 10 to 60. For a patient who uses a wheelchair, wheeling 50 feet
// counts twice and takes the place of the two walking items.
define function "Function Items"(usesWheelchair Boolean):
  if usesWheelchair then
    { 'GG0130A', 'GG0130B', 'GG0130C', 'GG0170A', 'GG0170C', 'GG0170D', 'GG0170E', 'GG0170F', 'GG0170R', 'GG0170R' }
  else
    { 'GG0130A', 'GG0130B', 'GG0130C', 'GG0170A', 'GG0170C', 'GG0170D', 'GG0170E', 'GG0170F', 'GG0170I', 'GG0170J' }

define function "Admission Model"(dischargeDate Date):
  if dischargeDate before @2026-10-01 then "Admission Estimates Before October 2026" else "Admission Estimates From October 2026"

define function "Discharge Model"(dischargeDate Date):
  if dischargeDate before @2026-10-01 then "Discharge Estimates Before October 2026" else "Discharge Estimates From October 2026"

define function "Estimate Covariates"(indicators List<String>, performance List<Tuple { item String, level Integer, isSkipped Boolean }>, usesWheelchair Boolean):
  flatten {
    indicators Indicator return all Tuple { name: Indicator, value: 1.0 },
    if usesWheelchair then { Tuple { name: 'Uses wheelchair', value: 1.0 } } else List<Tuple { name String, value Decimal }>{ },
    "Performance Covariates"(performance, usesWheelchair)
  }

define "Performance Items":
  { Tuple { item: 'GG0130A', code: "GG0130A Eating" },
    Tuple { item: 'GG0130B', code: "GG0130B Oral hygiene" },
    Tuple { item: 'GG0130C', code: "GG0130C Toileting hygiene" },
    Tuple { item: 'GG0130E', code: "GG0130E Shower or bathe" },
    Tuple { item: 'GG0130F', code: "GG0130F Upper body dressing" },
    Tuple { item: 'GG0130G', code: "GG0130G Lower body dressing" },
    Tuple { item: 'GG0130H', code: "GG0130H Footwear" },
    Tuple { item: 'GG0170A', code: "GG0170A Roll left and right" },
    Tuple { item: 'GG0170B', code: "GG0170B Sit to lying" },
    Tuple { item: 'GG0170C', code: "GG0170C Lying to sitting" },
    Tuple { item: 'GG0170D', code: "GG0170D Sit to stand" },
    Tuple { item: 'GG0170E', code: "GG0170E Chair or bed transfer" },
    Tuple { item: 'GG0170F', code: "GG0170F Toilet transfer" },
    Tuple { item: 'GG0170G', code: "GG0170G Car transfer" },
    Tuple { item: 'GG0170I', code: "GG0170I Walk 10 feet" },
    Tuple { item: 'GG0170J', code: "GG0170J Walk 50 feet" },
    Tuple { item: 'GG0170K', code: "GG0170K Walk 150 feet" },
    Tuple { item: 'GG0170L', code: "GG0170L Walk on uneven surface" },
    Tuple { item: 'GG0170M', code: "GG0170M One step" },
    Tuple { item: 'GG0170N', code: "GG0170N 4 steps" },
    Tuple { item: 'GG0170O', code: "GG0170O 12 steps" },
    Tuple { item: 'GG0170P', code: "GG0170P Pick up object" },
    Tuple { item: 'GG0170R', code: "GG0170R Wheel 50 feet" },
    Tuple { item: 'GG0170S', code: "GG0170S Wheel 150 feet" } }

// One row per Section GG item, for one point in time. isSkipped means that the form leaves
// the item out because of the answer to an earlier one. Any other item without a level is
// treated as not attempted, which includes a dash and a missing item.
define function "Performance"(record ObservationScreeningAssessment, section Code, skippedItems List<String>):
  "Performance Items" Item
    return all Tuple {
      item: Item.item,
      level: "Level"("Item Answer"(record, Item.code, section)),
      isSkipped: Item.item in skippedItems
        and not exists "Item Components"(record, Item.code, section)
    }

define function "Skipped Items"(record ObservationScreeningAssessment, section Code):
  flatten {
    if "Is Not Attempted"("Item Answer"(record, "GG0170I Walk 10 feet", section)) then { 'GG0170J', 'GG0170K', 'GG0170L' } else List<String>{ },
    if "Is Not Attempted"("Item Answer"(record, "GG0170M One step", section)) then { 'GG0170N', 'GG0170O' } else List<String>{ },
    if "Is Not Attempted"("Item Answer"(record, "GG0170N 4 steps", section)) then { 'GG0170O' } else List<String>{ },
    if "Item Answer"(record, "GG0170Q Uses wheelchair or scooter", section) ~ "No" then { 'GG0170R', 'GG0170S' } else List<String>{ }
  }

// Walking items count only for a patient who does not use a wheelchair in the sense of the
// measure, and wheeling items only for one who does.
define function "Performance Covariates"(performance List<Tuple { item String, level Integer, isSkipped Boolean }>, usesWheelchair Boolean):
  performance Item
    where not (usesWheelchair and Item.item in { 'GG0170I', 'GG0170J', 'GG0170K', 'GG0170L' })
      and (usesWheelchair or not (Item.item in { 'GG0170R', 'GG0170S' }))
    return all Tuple {
      name: Item.item & (
        case
          when Item.level is not null then ' level'
          when Item.isSkipped then ' skipped'
          else ' not attempted'
        end
      ),
      value: ToDecimal(Coalesce(Item.level, 1))
    }

// The rows of a model that apply to this patient, each with the value of its covariate.
define function "Active Rows"(model List<Tuple { covariate String, values List<Decimal> }>, covariates List<Tuple { name String, value Decimal }>):
  model Row
    let value: First(covariates Covariate where Covariate.name = Row.covariate return all Covariate.value)
    where value is not null
    return all Tuple { coefficients: Row.values, value: value }

define function "Thresholds"(model List<Tuple { covariate String, values List<Decimal> }>):
  model Row
    where StartsWith(Row.covariate, 'Threshold')
    return all Row

// The sum of the levels of the listed items. An item without a level is estimated.
define function "Score With Estimates"(items List<String>, performance List<Tuple { item String, level Integer, isSkipped Boolean }>, activeRows List<Tuple { coefficients List<Decimal>, value Decimal }>, thresholds List<Tuple { covariate String, values List<Decimal> }>):
  Sum(items ItemName
      let known: First(performance Item where Item.item = ItemName return all Item.level)
      return all if known is not null then ToDecimal(known)
        else "Estimated Level"(activeRows, thresholds, IndexOf("Estimated Items", ItemName))
  )

// Ordered probit. The chance of a level above k is the chance that a standard normal value
// exceeds threshold k less z, and the mean level is 1 plus those five chances. That equals
// the sum of each level times its own chance, which is how the manual writes it.
define function "Estimated Level"(activeRows List<Tuple { coefficients List<Decimal>, value Decimal }>, thresholds List<Tuple { covariate String, values List<Decimal> }>, column Integer):
  First(({ Sum(activeRows Row return all Row.coefficients[column] * Row.value) }) Z
      return all 1.0 + Sum(thresholds Threshold return all "Chance Above"(Threshold.values[column] - Z))
  )

// Chance that a standard normal value exceeds x. Polynomial approximation 26.2.17 of
// Abramowitz and Stegun, whose error is below 0.000000075.
define function "Chance Above"(x Decimal):
  if x < 0.0 then 1.0 - "Upper Tail"(-x) else "Upper Tail"(x)

define function "Upper Tail"(x Decimal):
  if x > 6.0 then 0.0
    else First(({ 1.0 / (1.0 + 0.2316419 * x) }) T
      return all 0.39894228 * Exp(-(x * x) / 2.0)
        * T * (0.31938153 + T * (-0.35656378 + T * (1.78147794 + T * (-1.82125598 + T * 1.33027443))))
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

// Intercept, plus each coefficient times its covariate, and at most 60.
define function "Expected Score"(indicators List<String>, admissionScore Decimal, dischargeDate Date):
  Min({ 60.0,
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
      Tuple { name: 'Self-care before: dependent', applies: "Admission Answer"(record, "GG0100A Self-care before") ~ "Dependent before" },
      Tuple { name: 'Self-care before: some help', applies: "Admission Answer"(record, "GG0100A Self-care before") ~ "Some help before" },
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
      Tuple { name: 'Urinary catheter', applies: "Admission Answer"(record, "H0350 Bladder continence") ~ "Bladder 9" },
      Tuple { name: 'Bowel always incontinent', applies: "Admission Answer"(record, "H0400 Bowel continence") ~ "Bowel 3" },
      Tuple { name: 'Bowel sometimes incontinent', applies: "Admission Answer"(record, "H0400 Bowel continence") ~ "Bowel 1"
        or "Admission Answer"(record, "H0400 Bowel continence") ~ "Bowel 2" },
      Tuple { name: 'Falls', applies: "Admission Answer"(record, "J1750 History of falls") ~ "Yes" },
      Tuple { name: 'Altered diet', applies: "Admits"(record, "K0520 Nutrition on admission", "Altered diet") },
      Tuple { name: 'Tube or intravenous feeding', applies: "Admits"(record, "K0520 Nutrition on admission", "Intravenous feeding")
        or "Admits"(record, "K0520 Nutrition on admission", "Feeding tube") },
      Tuple { name: 'High BMI', applies: "BMI"(record) > 50.0 and "BMI"(record) <= 156.0 },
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
  { Tuple { name: 'HCC 2', codes: "HCC 2 Codes", notInGroups: List<String>{ }, notWithImpairments: { '0017.1' }, notWithEtiologies: List<String>{ } },
    Tuple { name: 'HCC 6', codes: "HCC 6 Codes", notInGroups: List<String>{ }, notWithImpairments: { '0017.1' }, notWithEtiologies: List<String>{ } },
    Tuple { name: 'HCC 8', codes: "HCC 8 Codes", notInGroups: List<String>{ }, notWithImpairments: { '0017.2' }, notWithEtiologies: List<String>{ } },
    Tuple { name: 'HCC 9', codes: "HCC 9 Codes", notInGroups: List<String>{ }, notWithImpairments: { '0017.2' }, notWithEtiologies: List<String>{ } },
    Tuple { name: 'HCC 10', codes: "HCC 10 Codes", notInGroups: List<String>{ }, notWithImpairments: { '0017.2' }, notWithEtiologies: List<String>{ } },
    Tuple { name: 'HCC 18', codes: "HCC 18 Codes", notInGroups: List<String>{ }, notWithImpairments: { '0017.31', '0017.32' }, notWithEtiologies: List<String>{ } },
    Tuple { name: 'HCC 19', codes: "HCC 19 Codes", notInGroups: List<String>{ }, notWithImpairments: { '0017.31', '0017.32' }, notWithEtiologies: List<String>{ } },
    Tuple { name: 'HCC 23', codes: "HCC 23 Codes", notInGroups: List<String>{ }, notWithImpairments: List<String>{ }, notWithEtiologies: List<String>{ } },
    Tuple { name: 'HCC 33', codes: "HCC 33 Codes", notInGroups: List<String>{ }, notWithImpairments: List<String>{ }, notWithEtiologies: List<String>{ } },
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
    Tuple { name: 'HCC 167', codes: "HCC 167 Codes", notInGroups: { 'Traumatic brain dysfunction' }, notWithImpairments: List<String>{ }, notWithEtiologies: List<String>{ } },
    Tuple { name: 'HCC 170', codes: "HCC 170 Codes", notInGroups: List<String>{ }, notWithImpairments: { '0008.11', '0008.12', '0008.3', '0008.51', '0008.52' }, notWithEtiologies: List<String>{ } },
    Tuple { name: 'HCC 173', codes: "HCC 173 Codes", notInGroups: { 'Amputation' }, notWithImpairments: List<String>{ }, notWithEtiologies: List<String>{ } },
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

// Table RA-8. First value: Update ID 3, discharges from October 1, 2025 to
// September 30, 2026. Second value: Update ID 4, discharges from October 1, 2026.
define "Expected Score Model":
  { Tuple { covariate: 'Intercept',                                               values: { 31.38956524, 33.6554 } },
    Tuple { covariate: 'Age under 35',                                            values: { -0.20191676, -0.0374 } },
    Tuple { covariate: 'Age 35 to 44',                                            values: { 0.1025527, 0.1054 } },
    Tuple { covariate: 'Age 45 to 54',                                            values: { 0.29145572, 0.2318 } },
    Tuple { covariate: 'Age 55 to 64',                                            values: { 0.14375062, 0.1648 } },
    Tuple { covariate: 'Age 75 to 84',                                            values: { -0.38722258, -0.4056 } },
    Tuple { covariate: 'Age 85 to 90',                                            values: { -0.9636804, -0.9981 } },
    Tuple { covariate: 'Age over 90',                                             values: { -1.6531409, -1.8246 } },
    Tuple { covariate: 'Admission score',                                         values: { 1.22617812, 1.3509 } },
    Tuple { covariate: 'Admission score squared',                                 values: { -0.01691391, -0.0176 } },
    Tuple { covariate: 'Stroke',                                                  values: { -13.72988982, -15.0872 } },
    Tuple { covariate: 'Non-traumatic brain dysfunction',                         values: { -7.65639827, -8.4315 } },
    Tuple { covariate: 'Traumatic brain dysfunction',                             values: { -4.76610815, -5.4484 } },
    Tuple { covariate: 'Non-traumatic spinal cord dysfunction',                   values: { -8.97793747, -10.4382 } },
    Tuple { covariate: 'Traumatic spinal cord dysfunction',                       values: { -11.10888804, -14.1193 } },
    Tuple { covariate: 'Progressive neurological',                                values: { -8.3517228, -9.7067 } },
    Tuple { covariate: 'Other neurological',                                      values: { -6.47545778, -7.2515 } },
    Tuple { covariate: 'Fractures and multiple trauma',                           values: { -3.83296656, -4.0223 } },
    Tuple { covariate: 'Amputation',                                              values: { -7.23950209, -9.9 } },
    Tuple { covariate: 'Other orthopedic',                                        values: { -5.14881625, -5.99 } },
    Tuple { covariate: 'Debility and cardiorespiratory',                          values: { -5.66209766, -6.023 } },
    Tuple { covariate: 'Medically complex',                                       values: { -6.00020544, -7.1565 } },
    Tuple { covariate: 'Stroke by admission score',                               values: { 0.36791552, 0.3749 } },
    Tuple { covariate: 'Non-traumatic brain dysfunction by admission score',      values: { 0.20393652, 0.215 } },
    Tuple { covariate: 'Traumatic brain dysfunction by admission score',          values: { 0.10990393, 0.1198 } },
    Tuple { covariate: 'Non-traumatic spinal cord dysfunction by admission score', values: { 0.22797636, 0.2461 } },
    Tuple { covariate: 'Traumatic spinal cord dysfunction by admission score',    values: { 0.31651887, 0.3644 } },
    Tuple { covariate: 'Progressive neurological by admission score',             values: { 0.19348252, 0.2173 } },
    Tuple { covariate: 'Other neurological by admission score',                   values: { 0.19902684, 0.2114 } },
    Tuple { covariate: 'Fractures and multiple trauma by admission score',        values: { 0.09434202, 0.0917 } },
    Tuple { covariate: 'Amputation by admission score',                           values: { 0.15515274, 0.2099 } },
    Tuple { covariate: 'Other orthopedic by admission score',                     values: { 0.12872879, 0.1441 } },
    Tuple { covariate: 'Debility and cardiorespiratory by admission score',       values: { 0.16415905, 0.1629 } },
    Tuple { covariate: 'Medically complex by admission score',                    values: { 0.14837168, 0.1683 } },
    Tuple { covariate: 'Prior surgery',                                           values: { 0.11984627, 0.1637 } },
    Tuple { covariate: 'Self-care before: dependent',                             values: { -3.71223841, -4.6401 } },
    Tuple { covariate: 'Self-care before: some help',                             values: { -1.54827169, -1.5475 } },
    Tuple { covariate: 'Walking indoors before: dependent',                       values: { -1.94598725, -2.4548 } },
    Tuple { covariate: 'Walking indoors before: some help',                       values: { -0.78753132, -0.8773 } },
    Tuple { covariate: 'Stairs before: dependent',                                values: { 0.24849167, 0.3861 } },
    Tuple { covariate: 'Stairs before: some help',                                values: { 0.44179595, 0.5097 } },
    Tuple { covariate: 'Cognition before: dependent',                             values: { -0.73574995, -0.3561 } },
    Tuple { covariate: 'Used walker',                                             values: { 0.06952023, 0.1434 } },
    Tuple { covariate: 'Used wheelchair or scooter',                              values: { -0.77175502, -0.8504 } },
    Tuple { covariate: 'Used mechanical lift',                                    values: { -0.94449137, -0.6086 } },
    Tuple { covariate: 'Used orthotics or prosthetics',                           values: { 0.03755493, -0.0793 } },
    Tuple { covariate: 'Stage 2 pressure ulcer',                                  values: { -0.88426317, -0.9548 } },
    Tuple { covariate: 'Stage 3, 4 or unstageable pressure ulcer',                values: { -1.29882242, -1.4431 } },
    Tuple { covariate: 'Cognition moderately impaired',                           values: { -0.91753927, -1.0887 } },
    Tuple { covariate: 'Cognition severely impaired',                             values: { -2.32388952, -2.7719 } },
    Tuple { covariate: 'Communication impaired',                                  values: { -0.51872084, -0.346 } },
    Tuple { covariate: 'Communication mildly impaired',                           values: { -0.14731641, -0.0359 } },
    Tuple { covariate: 'Bladder incontinent',                                     values: { -1.20592272, -1.1691 } },
    Tuple { covariate: 'Urinary catheter',                                        values: { -1.39107534, -1.6014 } },
    Tuple { covariate: 'Bowel always incontinent',                                values: { -2.61551976, -3.178 } },
    Tuple { covariate: 'Bowel sometimes incontinent',                             values: { -1.21208739, -1.1214 } },
    Tuple { covariate: 'Falls',                                                   values: { -0.24329211, -0.2019 } },
    Tuple { covariate: 'Altered diet',                                            values: { -0.77040351, -0.8788 } },
    Tuple { covariate: 'Tube or intravenous feeding',                             values: { -0.61332222, -1.2805 } },
    Tuple { covariate: 'High BMI',                                                values: { -0.80922719, -0.5183 } },
    Tuple { covariate: 'Low BMI',                                                 values: { -0.39921854, -0.3848 } },
    Tuple { covariate: 'HCC 2',                                                   values: { 0.27557822, -0.0016 } },
    Tuple { covariate: 'HCC 6',                                                   values: { -0.11611697, -0.2205 } },
    Tuple { covariate: 'HCC 8',                                                   values: { -1.23787048, -1.4869 } },
    Tuple { covariate: 'HCC 9',                                                   values: { -0.47581178, -0.7092 } },
    Tuple { covariate: 'HCC 10',                                                  values: { -0.38459246, -0.414 } },
    Tuple { covariate: 'HCC 18',                                                  values: { -0.09825345, -0.2548 } },
    Tuple { covariate: 'HCC 19',                                                  values: { -0.03690532, -0.0495 } },
    Tuple { covariate: 'HCC 23',                                                  values: { -0.37607629, -0.2662 } },
    Tuple { covariate: 'HCC 33',                                                  values: { -0.50091303, -0.6875 } },
    Tuple { covariate: 'HCC 39',                                                  values: { -0.85960496, -0.9251 } },
    Tuple { covariate: 'HCC 46',                                                  values: { -0.35908473, -0.0707 } },
    Tuple { covariate: 'HCC 51',                                                  values: { -1.85226415, -1.7716 } },
    Tuple { covariate: 'HCC 52',                                                  values: { -0.87593814, -0.9788 } },
    Tuple { covariate: 'HCC 57',                                                  values: { -0.14453124, -0.3718 } },
    Tuple { covariate: 'HCC 58',                                                  values: { -0.65156709, -2.3529 } },
    Tuple { covariate: 'HCC 59',                                                  values: { -0.00429828, -0.1028 } },
    Tuple { covariate: 'HCC 60',                                                  values: { -0.60483513, -0.6583 } },
    Tuple { covariate: 'HCC 70',                                                  values: { -2.95402659, -3.6954 } },
    Tuple { covariate: 'HCC 71',                                                  values: { -1.52564421, -2.6952 } },
    Tuple { covariate: 'HCC 72',                                                  values: { -0.67938874, -0.9207 } },
    Tuple { covariate: 'HCC 73',                                                  values: { -1.2031167, -2.9791 } },
    Tuple { covariate: 'HCC 74',                                                  values: { -1.98515914, -2.5007 } },
    Tuple { covariate: 'HCC 76',                                                  values: { -2.30869954, -2.0403 } },
    Tuple { covariate: 'HCC 77',                                                  values: { -0.87527832, -0.7397 } },
    Tuple { covariate: 'HCC 78',                                                  values: { -1.43851102, -1.5523 } },
    Tuple { covariate: 'HCC 79',                                                  values: { -0.35382429, -0.4475 } },
    Tuple { covariate: 'HCC 88',                                                  values: { -0.22421909, -0.3403 } },
    Tuple { covariate: 'HCC 99, 100, 103',                                        values: { -1.81550443, -2.2606 } },
    Tuple { covariate: 'HCC 106',                                                 values: { -1.38410319, -1.2019 } },
    Tuple { covariate: 'HCC 114',                                                 values: { -0.34429729, -0.6629 } },
    Tuple { covariate: 'HCC 115',                                                 values: { 0.19977085, 0.3038 } },
    Tuple { covariate: 'HCC 122',                                                 values: { -1.24605062, -1.5669 } },
    Tuple { covariate: 'HCC 134, 136',                                            values: { -1.07143136, -1.1618 } },
    Tuple { covariate: 'HCC 135',                                                 values: { -0.72189901, -0.8145 } },
    Tuple { covariate: 'HCC 137',                                                 values: { -0.18982729, -0.0561 } },
    Tuple { covariate: 'HCC 138',                                                 values: { 0.05536619, 0.0922 } },
    Tuple { covariate: 'HCC 161',                                                 values: { -0.29463281, -0.5201 } },
    Tuple { covariate: 'HCC 162',                                                 values: { -0.16628238, -0.3195 } },
    Tuple { covariate: 'HCC 167',                                                 values: { -0.67050186, -0.464 } },
    Tuple { covariate: 'HCC 170',                                                 values: { -0.96180762, -1.851 } },
    Tuple { covariate: 'HCC 173',                                                 values: { 0.13744053, -1.2846 } },
    Tuple { covariate: 'HCC 176',                                                 values: { -1.51484769, -0.8523 } },
    Tuple { covariate: 'HCC 186',                                                 values: { -0.54382062, -0.4569 } },
    Tuple { covariate: 'HCC 189',                                                 values: { -0.01759394, -0.3906 } } }

// The columns of the four models below.
define "Estimated Items":
  { 'GG0130A', 'GG0130B', 'GG0130C', 'GG0170A', 'GG0170C', 'GG0170D', 'GG0170E', 'GG0170F', 'GG0170I', 'GG0170J', 'GG0170R' }

// Update ID 3 of the published IRF imputation models for admission items.
define "Admission Estimates Before October 2026":
  { Tuple { covariate: 'Threshold 1',                             values: { -1.92577828, 2.15331517, 2.35822817, 2.36606835, 0.67798754, 2.56709483, 5.2831155, 2.50776521, 2.64339572, 3.43291617, 1.47810585 } },
    Tuple { covariate: 'Threshold 2',                             values: { -1.38864014, 2.73380635, 3.43683729, 3.2856496, 1.92693706, 3.7498652, 6.56856754, 3.54682704, 3.06885106, 3.76404855, 2.23688512 } },
    Tuple { covariate: 'Threshold 3',                             values: { -0.86066148, 3.45805951, 4.85619612, 4.62951066, 3.87833258, 6.7365449, 8.62673474, 5.50976149, 4.82619546, 5.0928143, 3.3101419 } },
    Tuple { covariate: 'Threshold 4',                             values: { 0.03275337, 4.68206963, 6.47026551, 6.25839593, 5.9809354, 9.20954397, 11.24515757, 8.07550974, 7.87727402, 9.16027167, 5.61681893 } },
    Tuple { covariate: 'Threshold 5',                             values: { 1.71014123, 6.32483318, 6.83025589, 6.47333806, 6.41446203, 9.79072086, 11.65033185, 8.36591643, 7.87845584, 9.5392019, 5.88935707 } },
    Tuple { covariate: 'Age under 35',                            values: { 1.00065375, -0.15293932, 0.41347645, -0.1923721, -0.9393951, 0.46612023, -0.06899403, -0.18128239, -1.02114448, -0.13981188, -0.82189295 } },
    Tuple { covariate: 'Age 35 to 44',                            values: { 0.77141099, -0.22569972, 0.19326645, 0.18635933, -0.2519503, -0.22084204, 0.09405081, -0.37505916, 0.35493611, 0.16244642, 0.06275017 } },
    Tuple { covariate: 'Age 45 to 54',                            values: { -0.47714173, 0.24099874, 0.06522435, -0.42270806, -0.18300778, -0.0280175, -0.12534183, -0.43323003, -0.11910153, 0.09207518, 0.23120753 } },
    Tuple { covariate: 'Age 55 to 64',                            values: { 0.12500486, -0.00910399, -0.02347377, -0.18173046, 0.11956047, -0.19680904, -0.02802639, -0.24709084, -0.29997541, -0.05135304, -0.11880054 } },
    Tuple { covariate: 'Age 75 to 84',                            values: { -0.00969436, 0.07887664, -0.00024802, -0.02784798, 0.10533919, -0.03949935, -0.08351934, -0.10411326, -0.01926512, 0.02068812, -0.03410387 } },
    Tuple { covariate: 'Age 85 to 90',                            values: { 0.0086635, 0.04264688, 0.04589153, -0.00865157, 0.22019352, -0.16286483, -0.03352618, -0.17014219, -0.04152847, 0.00426263, -0.02180041 } },
    Tuple { covariate: 'Age over 90',                             values: { 0.04055293, -0.06387463, -0.12847867, -0.15198333, 0.04015199, -0.13191406, -0.03733941, 0.03660689, 0.12201604, 0.03140392, -0.12351873 } },
    Tuple { covariate: 'Stroke',                                  values: { -1.5897615, 0.41080186, -0.46494307, -0.46605587, -0.22221497, -0.67760808, 0.27592541, -0.77311174, -0.40886353, -0.73673964, -0.360282 } },
    Tuple { covariate: 'Non-traumatic brain dysfunction',         values: { -1.57215203, 0.4574234, -0.63950971, -0.54041096, -0.42862428, -0.60792366, 0.38594398, -0.8868836, -0.10711684, -0.654752, -0.25365259 } },
    Tuple { covariate: 'Traumatic brain dysfunction',             values: { -1.69942822, 0.44445683, -0.31508694, -0.99363061, -0.13929171, -0.7180612, 0.37951611, -0.96326574, -0.41586219, -0.68425507, -0.39458102 } },
    Tuple { covariate: 'Non-traumatic spinal cord dysfunction',   values: { -1.39071424, 0.63388065, -0.41399978, -0.51047974, -0.23959601, -0.38472672, 0.47149209, -0.77069727, -0.02372382, -0.69811109, -0.34039469 } },
    Tuple { covariate: 'Traumatic spinal cord dysfunction',       values: { -1.89828461, 0.57531873, -0.73345417, -0.94096975, -0.1876863, 0.24841242, 0.57409346, -0.27157036, -0.93994506, -0.95912092, -0.39248542 } },
    Tuple { covariate: 'Progressive neurological',                values: { -1.62877084, 0.41678817, -0.70012989, -0.51882861, -0.25832374, -0.73081785, 0.31323678, -1.04220413, -0.38936101, -0.47352038, -0.33606773 } },
    Tuple { covariate: 'Other neurological',                      values: { -1.44773145, 0.64526197, -0.52870603, -0.70548438, -0.11728225, -0.57535922, 0.37857415, -0.70431329, -0.1132594, -0.58097721, -0.19876706 } },
    Tuple { covariate: 'Fractures and multiple trauma',           values: { -1.44240814, 0.59872992, -0.30234825, -0.85720853, -0.09343483, -0.36580475, 0.41784541, -0.79850015, -0.26458411, -0.42651972, -0.1785185 } },
    Tuple { covariate: 'Amputation',                              values: { -1.25355559, 0.26723083, -0.59593233, -0.28930836, 0.16593323, -0.84699576, 0.65417726, -0.69764255, -0.97254204, -0.0585618, -0.03336828 } },
    Tuple { covariate: 'Other orthopedic',                        values: { -1.55030985, 0.52794635, -0.37675809, -0.95329438, -0.06110115, -0.49810891, 0.35673249, -0.83020545, 0.01462635, -0.60521016, -0.2591769 } },
    Tuple { covariate: 'Debility and cardiorespiratory',          values: { -1.31332189, 0.5609434, -0.47133614, -0.77518616, -0.40086252, -0.56348071, 0.35914, -0.64106749, -0.15946735, -0.58084822, -0.24892812 } },
    Tuple { covariate: 'Medically complex',                       values: { -1.71696004, 0.68019876, -0.61995164, -0.70675995, 0.02117685, -0.68487422, 0.54352012, -0.77343192, -0.30178371, -0.25185451, -0.53643476 } },
    Tuple { covariate: 'Prior surgery',                           values: { 0.00627567, -0.01483945, -0.06216092, -0.11502137, -0.0000374, -0.13279971, 0.13389804, -0.07275068, -0.06286148, -0.01529021, -0.03763106 } },
    Tuple { covariate: 'Self-care before: dependent',             values: { 0.10621728, 0.02528527, -0.0470238, 0.33173138, 0.26781805, -0.01590529, -0.24330803, 0.83740212, -0.14287719, 0.45357301, -0.05624278 } },
    Tuple { covariate: 'Self-care before: some help',             values: { -0.05690383, -0.04048359, -0.08014542, -0.00123741, 0.00049527, 0.05441232, 0.03204524, 0.296925, -0.17574961, -0.03012972, -0.0242343 } },
    Tuple { covariate: 'Walking indoors before: dependent',       values: { -0.1927836, 0.0897915, -0.0256444, -0.50699612, -0.26352261, 0.33110126, -0.00051709, -0.56649108, 0.26039097, -1.61809427, 0.18175298 } },
    Tuple { covariate: 'Walking indoors before: some help',       values: { 0.03536183, 0.03163448, -0.0689249, -0.14765586, 0.09593751, 0.00330589, -0.01932776, -0.16647963, 0.02990158, 0.01657714, -0.09297805 } },
    Tuple { covariate: 'Stairs before: dependent',                values: { -0.29620751, 0.14436622, 0.05983421, 0.09789784, 0.10045874, -0.20798112, -0.00161916, -0.03724271, -0.04658013, -0.38445749, 0.66742716 } },
    Tuple { covariate: 'Stairs before: some help',                values: { -0.08174535, 0.05541101, 0.05461333, -0.28175209, -0.01967759, -0.01362596, 0.05053288, 0.08814637, 0.22994862, -0.02818511, 0.12547657 } },
    Tuple { covariate: 'Cognition before: dependent',             values: { -0.17058925, -0.01686889, -0.02538853, 0.02082327, 0.0086845, -0.03019641, 0.01380337, 0.03481088, -0.00724093, 0.4131069, 0.13204218 } },
    Tuple { covariate: 'Used walker',                             values: { 0.02071647, 0.07474079, 0.04322391, 0.15513547, 0.15936167, 0.00291557, 0.07821553, -0.07837248, -0.00894161, 0.08979481, 0.05135061 } },
    Tuple { covariate: 'Used wheelchair or scooter',              values: { -0.17275575, 0.0404182, -0.0306855, 0.14746729, -0.01371352, 0.02411216, 0.00567954, 0.08188303, 0.04066949, 0.07229858, 0.12371409 } },
    Tuple { covariate: 'Used mechanical lift',                    values: { 0.37066059, 0.08753635, -0.13020802, -0.42287355, -0.29194242, -0.04836221, -0.1949604, -0.12984763, -0.24575505, -0.53673109, -0.10643697 } },
    Tuple { covariate: 'Used orthotics or prosthetics',           values: { -0.01622489, -0.23615071, 0.00077752, 0.29719408, 0.30498374, -0.08157511, -0.04024179, 0.11226404, -0.18560125, -0.46109158, 0.10083626 } },
    Tuple { covariate: 'Stage 2 pressure ulcer',                  values: { -0.04518121, -0.1010067, -0.0002988, -0.23473687, 0.02908534, -0.13066211, -0.00722819, 0.0145404, -0.01695935, -0.01924138, -0.39561557 } },
    Tuple { covariate: 'Stage 3, 4 or unstageable pressure ulcer', values: { 0.17630188, 0.03859171, -0.08235379, -0.02312622, -0.13579442, 0.24614287, 0.02349371, 0.16437941, -0.11392304, -0.05002996, -0.01472234 } },
    Tuple { covariate: 'Cognition moderately impaired',           values: { -0.13291954, -0.12250647, -0.08505929, -0.21699634, 0.157706, 0.06321355, -0.05029003, 0.0346117, -0.06015584, -0.02566677, -0.03593736 } },
    Tuple { covariate: 'Cognition severely impaired',             values: { -0.13422845, -0.33788581, -0.03341213, -0.19073462, -0.09703624, 0.11716416, 0.04292156, 0.06810877, -0.2587402, -0.04205428, -0.17056775 } },
    Tuple { covariate: 'Communication impaired',                  values: { -0.1995775, 0.04845356, -0.19646227, 0.08199851, -0.12322687, 0.15315771, 0.05009751, 0.08853608, 0.23088449, -0.01526153, -0.0216209 } },
    Tuple { covariate: 'Communication mildly impaired',           values: { -0.16081645, 0.0798524, 0.04567892, 0.05781666, -0.05497553, 0.05530385, -0.00603715, 0.06067654, 0.07404456, -0.02286053, 0.03320606 } },
    Tuple { covariate: 'Bladder incontinent',                     values: { 0.04894508, -0.03174318, -0.28552694, -0.07081988, 0.12376462, -0.01853845, 0.13074802, 0.14679839, 0.04417096, 0.00036757, -0.04792192 } },
    Tuple { covariate: 'Urinary catheter',                        values: { -0.03113952, 0.05658393, -0.12527967, 0.15219173, 0.17193107, -0.08308381, -0.02936669, 0.11881908, 0.01341975, 0.00148066, -0.04276128 } },
    Tuple { covariate: 'Bowel always incontinent',                values: { 0.02354254, -0.21132881, -0.06808191, 0.00916328, 0.00922339, -0.00437899, 0.00767185, -0.28723357, -0.45798095, -0.09125549, 0.05358881 } },
    Tuple { covariate: 'Bowel sometimes incontinent',             values: { 0.03059978, 0.04598519, -0.07052146, -0.07088285, -0.0574753, 0.07902977, 0.01230809, -0.09266128, 0.08043212, -0.01004387, 0.03619209 } },
    Tuple { covariate: 'Falls',                                   values: { 0.08428595, -0.0566859, -0.00723569, 0.07034733, -0.07469851, 0.03766393, 0.02037293, 0.12112273, 0.01119808, -0.00620339, 0.00859723 } },
    Tuple { covariate: 'Altered diet',                            values: { -0.10918055, -0.04885626, -0.05777857, -0.10172853, 0.04145745, 0.12258498, 0.13143721, 0.00529984, -0.14814023, -0.03593377, 0.01642727 } },
    Tuple { covariate: 'Tube or intravenous feeding',             values: { -0.97274819, 0.10109456, 0.25374121, -0.94065035, -0.35789259, 0.58900653, -0.20770361, -0.53571284, -0.2740716, -0.01298768, -0.22076699 } },
    Tuple { covariate: 'High BMI',                                values: { 0.05416429, 0.15307506, -0.28432845, -0.07446161, 0.09025976, -0.01259543, -0.13345455, 0.01345618, 0.05240436, 0.80966069, -0.11730583 } },
    Tuple { covariate: 'Low BMI',                                 values: { -0.23559155, 0.03779364, 0.09325521, 0.12613179, 0.0812182, 0.09063299, 0.04145976, 0.32912722, 0.18654198, 0.0126365, 0.11713586 } },
    Tuple { covariate: 'HCC 2',                                   values: { -0.05744853, -0.02368399, -0.0235956, -0.18127676, -0.16896855, -0.063834, -0.02874052, -0.11373932, -0.05546792, 0.12557835, 0.02376506 } },
    Tuple { covariate: 'HCC 6',                                   values: { -0.09285304, -0.02320949, 0.04923413, 0.19160269, 0.0099312, -0.02377633, -0.10339108, 0.47903856, -0.00188548, -0.64166756, -0.06943906 } },
    Tuple { covariate: 'HCC 8',                                   values: { 0.11998718, 0.01038222, 0.0729844, -0.04274302, -0.03268677, 0.03850605, -0.04646984, -0.06558801, -0.09658842, -0.1566379, 0.06512261 } },
    Tuple { covariate: 'HCC 9',                                   values: { -0.0038895, 0.02500298, 0.02303821, 0.07884271, -0.04327085, 0.02637881, -0.031462, 0.08952559, -0.19161806, -0.23864955, 0.02032001 } },
    Tuple { covariate: 'HCC 10',                                  values: { -0.06303756, -0.05545813, 0.11198873, -0.05500367, 0.01882173, 0.00077738, -0.03881394, -0.15564861, 0.00451537, -0.27934189, 0.12927038 } },
    Tuple { covariate: 'HCC 18',                                  values: { 0.14328204, -0.07001902, -0.05890245, -0.0924646, -0.05546105, 0.00853353, 0.01755855, -0.03026761, 0.00994984, -0.05222746, -0.00351757 } },
    Tuple { covariate: 'HCC 19',                                  values: { -0.08278566, 0.0060461, 0.1094581, -0.11999373, 0.05074943, 0.0342458, -0.02802995, 0.07029201, 0.20902894, -0.0016756, 0.02624097 } },
    Tuple { covariate: 'HCC 23',                                  values: { -0.0161091, -0.14009955, 0.07623056, 0.02162969, 0.17365766, -0.01029097, -0.06885144, -0.16048227, -0.50646105, -0.13778484, -0.02008722 } },
    Tuple { covariate: 'HCC 33',                                  values: { 0.05026406, 0.01292455, -0.08889882, 0.06668606, -0.09567124, -0.03663922, -0.01619681, 0.04967818, 0.09908102, 0.042784, 0.03477991 } },
    Tuple { covariate: 'HCC 39',                                  values: { 0.09164969, -0.09447943, 0.01336682, 0.03336078, 0.15466083, -0.02907929, -0.04123899, 0.03878826, -0.05417882, 0.57063945, -0.04250272 } },
    Tuple { covariate: 'HCC 46',                                  values: { -0.0116771, 0.00795287, -0.01031932, 0.30637943, 0.0710683, 0.17754061, -0.0198136, 0.24063308, 0.00116945, -0.13215639, 0.15759611 } },
    Tuple { covariate: 'HCC 51',                                  values: { -0.15614458, 0.13377767, 0.05347807, 0.1590087, 0.04375523, 0.02974484, -0.01255038, 0.01820067, -0.14859501, -0.2632369, -0.11102336 } },
    Tuple { covariate: 'HCC 52',                                  values: { 0.15357777, 0.00734733, -0.00193662, 0.18392365, 0.02894932, 0.01753224, -0.03800189, 0.21319768, 0.04756722, 0.05764374, -0.02855021 } },
    Tuple { covariate: 'HCC 57',                                  values: { 0.18417504, -0.21787183, 0.01541455, -0.09330982, -0.15572371, -0.22340063, 0.07768505, -0.2301353, -0.10258539, -0.04048018, 0.05545844 } },
    Tuple { covariate: 'HCC 58',                                  values: { 3.82796262, 1.66724749, 0.65826474, 1.0306936, -0.18821675, -2.14755704, -1.07348971, -1.1862137, -2.15728631, -1.71807977, 0.00483349 } },
    Tuple { covariate: 'HCC 59',                                  values: { -0.06990013, -0.12661195, 0.14955121, -0.21807559, 0.09832571, -0.09907349, -0.01210062, -0.20792568, -0.06652584, -0.0513967, 0.07352617 } },
    Tuple { covariate: 'HCC 60',                                  values: { 1.03419024, 0.26207443, -1.10840772, 2.53935602, -1.80538635, -1.0217556, -0.26962878, -0.64729049, -0.95371694, 2.36709688, 1.00759943 } },
    Tuple { covariate: 'HCC 70',                                  values: { -0.44211285, -0.18832596, -0.41802619, 0.54456356, -0.18895417, -0.27568849, 0.07431827, -0.08461227, -0.21613346, 0.54802043, -0.46890175 } },
    Tuple { covariate: 'HCC 71',                                  values: { -1.5152396, -0.20472883, 0.08072093, -0.0665758, -0.08389976, 0.10954966, 0.50221495, 0.11704658, 0.12517783, 0.86824381, 0.32828858 } },
    Tuple { covariate: 'HCC 72',                                  values: { 0.51007866, 0.00275749, -0.02145548, -0.01393953, 0.15309398, -0.01730858, -0.04522634, -0.06783584, -0.35483365, -0.56309251, 0.10588257 } },
    Tuple { covariate: 'HCC 73',                                  values: { -3.33981005, 0.28947707, -3.82177889, 2.07344809, 8.00558872, -0.90024372, -1.51033302, 4.08531422, -2.82663667, -3.36533333, 0.05973715 } },
    Tuple { covariate: 'HCC 74',                                  values: { 2.62485668, 0.37811872, -0.83343779, 0.05066235, 1.32719071, -1.01943662, 0.61450692, 0.60899559, -1.59936254, -0.21570638, 0.86318503 } },
    Tuple { covariate: 'HCC 76',                                  values: { -0.00187985, 3.84727262, -0.51763595, 0.36075221, -0.50224385, -0.39543245, 0.15739766, 1.4391641, 1.02521675, 3.22410335, -0.17340129 } },
    Tuple { covariate: 'HCC 77',                                  values: { 0.36159385, -0.03818297, 0.07306168, 0.09210783, -0.1728052, -0.18040234, -0.00202684, -0.31572686, 0.2254688, 0.3584469, 0.01777573 } },
    Tuple { covariate: 'HCC 78',                                  values: { -0.30572743, -0.16311694, -0.16538351, -0.1137993, -0.09054326, 0.10757199, 0.02556509, -0.02123439, 0.24034836, 0.06688905, 0.03158377 } },
    Tuple { covariate: 'HCC 79',                                  values: { 0.00170075, -0.04480093, -0.07372976, 0.12863373, 0.18175126, 0.04596287, -0.00421773, 0.04673388, 0.16493479, 0.00440061, -0.1311661 } },
    Tuple { covariate: 'HCC 88',                                  values: { 0.01361444, 0.02625263, -0.12077628, 1.48897499, 0.20813962, 0.3609104, -0.02703969, 0.44066643, 0.02513097, 0.36375199, 0.26755944 } },
    Tuple { covariate: 'HCC 99, 100, 103',                        values: { -0.07695166, -0.12471605, -0.07360625, 0.26246821, 0.01496338, -0.04133894, -0.05557086, 0.02091951, -0.30704004, -0.06345997, -0.11067415 } },
    Tuple { covariate: 'HCC 106',                                 values: { -1.06790017, -0.03106246, 0.31031044, 1.21751218, 0.27611024, -0.02755229, -0.21546179, 0.00528594, 1.17096967, 0.01213473, -0.49424364 } },
    Tuple { covariate: 'HCC 114',                                 values: { -0.03939467, 0.01642663, -0.00087099, -0.15525411, -0.10922398, 0.05753037, -0.02559784, -0.05184477, -0.04103106, -0.13662931, 0.00972664 } },
    Tuple { covariate: 'HCC 115',                                 values: { 0.03019012, 0.14633757, 0.19861321, 0.89783413, 0.38409134, -0.15495596, -0.0738346, 0.10334464, -0.14576402, 0.06072468, -0.48706661 } },
    Tuple { covariate: 'HCC 122',                                 values: { 4.69319933, -0.27862121, 0.45791964, 1.22305078, -1.43586501, 1.23871061, 0.45033671, 1.83116604, 0.6781741, -0.15577454, 0.81298327 } },
    Tuple { covariate: 'HCC 134, 136',                            values: { -0.21609021, 0.18715459, -0.0042954, -0.17439173, 0.08876453, -0.11497212, 0.12223832, -0.13771045, -0.02776138, 0.33386551, -0.09260427 } },
    Tuple { covariate: 'HCC 135',                                 values: { -0.02189465, -0.12375954, 0.00089459, -0.02588722, 0.01988762, 0.07695652, 0.03941477, 0.06262933, -0.02454175, -0.11508652, -0.00548426 } },
    Tuple { covariate: 'HCC 137',                                 values: { 0.07490723, -0.01028675, -0.08177159, -0.03433718, -0.11036277, -0.01588172, -0.04569157, 0.06031765, 0.13063953, 0.8162938, 0.03843439 } },
    Tuple { covariate: 'HCC 138',                                 values: { -0.06109194, 0.02349498, 0.08592053, 0.19109854, 0.10185178, 0.09005338, 0.03135496, 0.00437303, -0.01239789, 0.0701922, 0.00848531 } },
    Tuple { covariate: 'HCC 161',                                 values: { -0.04622383, 0.1665015, 0.01428107, -0.28034754, -0.28328627, -0.03967421, -0.04545719, -0.21875777, -0.00485891, -0.04068035, 0.12471005 } },
    Tuple { covariate: 'HCC 162',                                 values: { 18.15379123, -6.60693795, -7.14991884, -5.99762572, -1.23383349, -2.00660375, -0.18418064, -6.60277745, -2.74491439, 3.87612715, -5.68966316 } },
    Tuple { covariate: 'HCC 167',                                 values: { -0.00811798, -0.11821153, 0.04798244, 1.62432682, 0.1502874, -0.22040886, -0.0901251, 0.11184993, 0.03745835, 0.05117049, 0.08744007 } },
    Tuple { covariate: 'HCC 170',                                 values: { -1.83394409, -0.1549559, 0.60724111, -0.76712734, -0.77728767, -0.63437, -0.44663659, -0.06320282, 0.4435063, -0.05882103, 0.2033337 } },
    Tuple { covariate: 'HCC 173',                                 values: { 1.00141583, 0.35866245, 0.36442884, 1.87915172, -2.14930648, 1.4269299, 0.40673736, 0.55708644, 0.07611748, 2.16837824, 0.57976564 } },
    Tuple { covariate: 'HCC 176',                                 values: { -2.98211469, 16.05526992, -1.17633564, -3.43760478, 5.20907419, 0.02350452, 0.47364957, -1.81981983, -1.16605148, 2.85243643, 1.63027983 } },
    Tuple { covariate: 'HCC 186',                                 values: { -0.10061095, -0.16442261, -0.08619821, 0.31270725, -0.02200843, -0.03422408, 0.10290164, -0.10076924, -0.12728678, -0.08574086, -0.25025389 } },
    Tuple { covariate: 'HCC 189',                                 values: { -0.12679527, -0.15900026, 0.00986654, 0.5721488, 0.52068182, 0.00234601, 0.23567241, 0.38809727, 0.16240946, -0.52901559, 0.04807418 } },
    Tuple { covariate: 'Uses wheelchair',                         values: { 0.10887661, 0.17130673, 0.01182526, -0.09527348, 0.07076662, -0.13111776, -0.00778849, -0.14276388, 0.0, 0.0, 0.0 } },
    Tuple { covariate: 'GG0130A level',                           values: { 0.0, 0.48226167, 0.06620838, 0.08000144, 0.05493997, 0.03702859, 0.11188022, 0.05968501, -0.03306636, -0.03107803, 0.04037981 } },
    Tuple { covariate: 'GG0130A not attempted',                   values: { 0.0, 1.61641509, -0.2984155, 1.07938573, 0.30854447, -0.87674637, 0.26167234, 0.59852761, -0.20252774, -0.37943758, 0.49585278 } },
    Tuple { covariate: 'GG0130B level',                           values: { 0.26871709, 0.0, 0.04738, 0.07051668, 0.15815694, 0.06770188, 0.11401109, 0.12121726, -0.00247435, 0.02719366, 0.04348175 } },
    Tuple { covariate: 'GG0130B not attempted',                   values: { 1.62783438, 0.0, 0.1461203, 0.32646816, 0.45553324, 0.00767242, 0.2596198, 0.41080278, 0.11320652, 0.23747374, 0.07337353 } },
    Tuple { covariate: 'GG0130C level',                           values: { 0.05889398, -0.00080556, 0.0, -0.01763944, -0.0467359, 0.01283268, -0.09970936, 0.23288688, 0.02002546, 0.03098101, -0.0165504 } },
    Tuple { covariate: 'GG0130C not attempted',                   values: { 0.35150328, 0.18330066, 0.0, 0.38002733, 0.25880138, 0.24506444, 0.18892426, 2.23192588, -0.00316447, 0.17235282, 0.18369468 } },
    Tuple { covariate: 'GG0130E level',                           values: { -0.03417146, 0.16363456, 0.18032114, 0.04372417, -0.05172953, 0.03278831, 0.01864495, 0.12342214, 0.07336972, -0.00028586, 0.05994224 } },
    Tuple { covariate: 'GG0130E not attempted',                   values: { -0.25669818, 0.45450458, 0.56762515, 0.17216534, -0.26728889, 0.09146253, 0.10119085, 0.21345473, 0.33559186, 0.02730313, 0.18417246 } },
    Tuple { covariate: 'GG0130F level',                           values: { 0.06335945, 0.15234177, 0.02175994, 0.01661413, -0.07627444, -0.03521541, 0.0305635, 0.00033854, 0.00581977, 0.00046845, 0.02992172 } },
    Tuple { covariate: 'GG0130F not attempted',                   values: { 0.29107434, 0.78351058, -0.02346799, 0.00275674, 0.20980694, -0.01952744, -0.01930678, 0.19192681, 0.13965603, 0.16732968, 0.14011838 } },
    Tuple { covariate: 'GG0130G level',                           values: { 0.0089772, 0.01848168, 0.38835611, 0.01921626, -0.07429222, 0.01546614, 0.00477592, 0.07155941, 0.02317153, 0.0373751, -0.01585026 } },
    Tuple { covariate: 'GG0130G not attempted',                   values: { 0.24012837, 0.1969598, 0.92674814, 0.16136673, 0.06296613, 0.0727206, 0.04670379, 0.03797159, 0.26440365, 0.03777793, -0.04129239 } },
    Tuple { covariate: 'GG0130H level',                           values: { 0.06304973, -0.05156629, 0.02373488, -0.00850544, -0.05673812, 0.03254624, -0.07282202, -0.05290634, -0.0340778, -0.02633995, -0.00700612 } },
    Tuple { covariate: 'GG0130H not attempted',                   values: { -0.30205509, -0.14989753, 0.27743477, 0.20773194, 0.14609436, -0.11549393, 0.12062136, 0.20713927, 0.14118196, -0.57363719, 0.19436806 } },
    Tuple { covariate: 'GG0170A level',                           values: { 0.10193573, 0.01237649, 0.01649473, 0.0, 0.00662058, 0.10147847, 0.03418703, -0.01446268, -0.03988115, 0.08596956, 0.04067266 } },
    Tuple { covariate: 'GG0170A not attempted',                   values: { 0.16699404, 0.01435356, 0.12267288, 0.0, 0.17123467, 0.45264299, 0.0562912, 0.11514536, -0.09517926, 0.48244685, 0.08397831 } },
    Tuple { covariate: 'GG0170B level',                           values: { 0.20030886, 0.05000847, 0.11371948, 0.84310016, 0.98210789, 0.12591759, 0.11578905, -0.02483364, -0.02115783, -0.06675977, 0.02601673 } },
    Tuple { covariate: 'GG0170B not attempted',                   values: { 1.51384215, 0.07822681, -0.09354837, 1.40901615, 6.10189884, 0.31833195, 0.36488974, 0.43648429, 0.09337553, -0.50346985, -0.20841616 } },
    Tuple { covariate: 'GG0170C level',                           values: { -0.07133872, -0.07569639, -0.08907761, 0.03339109, 0.0, 0.1942563, 0.11897622, 0.01876375, -0.00990841, -0.03928995, -0.02598537 } },
    Tuple { covariate: 'GG0170C not attempted',                   values: { -1.41288095, -0.20943208, 0.06599947, 0.1019024, 0.0, 0.43542731, 0.50865068, -0.20621835, -0.64591125, -0.46220786, -0.16033559 } },
    Tuple { covariate: 'GG0170D level',                           values: { 0.0139874, -0.11422212, 0.03956032, 0.02630637, 0.09444517, 0.0, 1.36757627, 0.12107746, 0.22755759, 0.10296677, -0.0650541 } },
    Tuple { covariate: 'GG0170D not attempted',                   values: { 0.03534735, -0.13808583, 0.04402062, 0.298274, 0.11937239, 0.0, 3.02751289, -0.28483228, -1.51662805, 0.1894639, -0.28128082 } },
    Tuple { covariate: 'GG0170E level',                           values: { 0.0848796, 0.10004432, 0.04303739, -0.02928976, -0.06473624, 1.21561104, 0.0, 0.56307368, 0.06078039, 0.26544668, 0.09786646 } },
    Tuple { covariate: 'GG0170E not attempted',                   values: { 0.42848418, 0.05688794, 0.27463244, -0.53446666, -0.27902788, 3.16747178, 0.0, 1.89446061, 1.95657504, 0.64174334, 0.37812062 } },
    Tuple { covariate: 'GG0170F level',                           values: { -0.00695228, 0.02706713, 0.45419433, 0.00675652, 0.02622412, 0.19983989, 0.36487648, 0.0, 0.05540577, 0.06837537, -0.01079153 } },
    Tuple { covariate: 'GG0170F not attempted',                   values: { -0.12871974, 0.0813681, 0.80932953, 0.03561944, 0.03777059, 0.42471983, 0.88030257, 0.0, -0.01366976, 0.19720131, -0.07652126 } },
    Tuple { covariate: 'GG0170G level',                           values: { -0.1729242, 0.00934853, 0.03972597, 0.23590833, 0.13967341, 0.05309823, 0.18574981, 0.08965308, 0.26676259, 0.20765955, 0.00224643 } },
    Tuple { covariate: 'GG0170G not attempted',                   values: { -0.55540471, 0.00140814, 0.02795026, 0.74454048, 0.38315295, -0.01025001, 0.40422967, 0.09403219, 0.67839558, 0.74032665, -0.0798266 } },
    Tuple { covariate: 'GG0170I level',                           values: { -0.03793947, -0.01716486, 0.00710756, 0.06059569, 0.03550377, 0.05476611, 0.17211859, -0.0134435, 0.0, 0.0, 0.0 } },
    Tuple { covariate: 'GG0170I not attempted',                   values: { 0.45739481, -0.67645638, 0.60755293, -0.66434927, -1.26920624, 0.41614704, 0.00242113, -0.51893059, 0.0, 0.0, 0.0 } },
    Tuple { covariate: 'GG0170J level',                           values: { -0.03873345, 0.00420736, -0.00739152, 0.11916672, 0.22130115, -0.07679165, -0.10283602, 0.04082203, 0.89524164, 0.0, 0.0 } },
    Tuple { covariate: 'GG0170J not attempted',                   values: { -0.12496434, 0.05219785, -0.11692703, 0.44238067, 0.70071953, -0.10673929, -0.16929933, 0.14194239, 2.24326729, 0.0, 0.0 } },
    Tuple { covariate: 'GG0170J skipped',                         values: { -0.05304633, 0.77711998, -0.97373693, 0.01908458, 0.64427156, 0.13530385, 1.09223737, 0.27402637, 0.0, 0.0, 0.0 } },
    Tuple { covariate: 'GG0170K level',                           values: { 0.18261714, 0.01887885, -0.05324197, -0.45096607, -0.65871819, 0.07041498, 0.18626642, -0.11275092, -0.25688436, 0.0, 0.0 } },
    Tuple { covariate: 'GG0170K not attempted',                   values: { 0.62957213, 0.06107774, -0.18515967, -1.61159271, -2.46142287, 0.2671284, 0.92916611, -0.45382408, -0.67593649, 0.0, 0.0 } },
    Tuple { covariate: 'GG0170L level',                           values: { -0.00674691, 0.00389133, 0.00985024, 0.08393364, 0.47830186, -0.0436492, 0.01091917, 0.08348025, 0.40160178, 0.90382249, 0.0 } },
    Tuple { covariate: 'GG0170L not attempted',                   values: { -0.07025285, 0.02904996, -0.00753019, 0.32212195, 1.35289156, 0.17942296, 0.15863515, 0.16929127, 1.01301228, 2.65521525, 0.0 } },
    Tuple { covariate: 'GG0170M level',                           values: { -0.16536904, 0.021865, 0.14118497, -0.10786635, 0.00259383, 0.10000812, -0.00742779, 0.01080555, 0.10073761, 0.2759746, -0.04011063 } },
    Tuple { covariate: 'GG0170M not attempted',                   values: { -4.64109854, -3.29320442, 0.42455485, 0.16901483, -2.96972221, 1.7328338, 0.69119325, 1.71202971, 0.49515406, 1.36132783, 0.0 } },
    Tuple { covariate: 'GG0170N level',                           values: { 0.07347394, -0.00007705, -0.04657745, -0.12388633, -0.06736718, -0.31279263, -0.02010742, -0.00624071, -0.04017678, 0.10001201, 0.10122717 } },
    Tuple { covariate: 'GG0170N not attempted',                   values: { -0.11468628, 0.69878471, 0.29488535, -0.76168534, -2.2821173, -0.09977641, -0.37320781, 0.2724835, 0.0, 0.0, 0.0 } },
    Tuple { covariate: 'GG0170N skipped',                         values: { 4.10695355, 4.06318606, 0.1963011, -1.37566824, 0.5204419, -1.32536427, -0.83236387, -1.66170672, -0.30875432, -0.64592071, -0.11052538 } },
    Tuple { covariate: 'GG0170O level',                           values: { -0.04601618, 0.06747125, 0.11078217, 0.58144826, 0.03600478, -0.05496932, -0.4754173, 0.33203677, -0.23461114, -0.158726, -0.23557662 } },
    Tuple { covariate: 'GG0170O not attempted',                   values: { -0.24023975, 0.27375257, 0.39470212, 2.06957024, -0.11279586, -0.36173165, -1.53660195, 1.11424557, -0.68605396, -0.53827781, -0.59979542 } },
    Tuple { covariate: 'GG0170O skipped',                         values: { 0.0, 0.0, 0.0, 0.0, 0.0, -1.20468596, 0.0, 0.0, 0.0, 0.0, 0.0 } },
    Tuple { covariate: 'GG0170P level',                           values: { -0.03618267, 0.03059702, -0.01996568, 0.00250923, -0.02480396, -0.06490136, -0.02428492, 0.05669908, 0.08303588, 0.01213871, 0.05184016 } },
    Tuple { covariate: 'GG0170P not attempted',                   values: { -0.0326854, 0.08517913, -0.10307041, -0.00637112, -0.2044678, -0.03156747, 0.01279646, 0.10290185, 0.15659658, -0.02907089, 0.08822853 } },
    Tuple { covariate: 'GG0170R level',                           values: { -0.05259038, 0.02974657, -0.00583025, -0.00774819, -0.0834492, -0.04359887, 0.05909133, 0.02749771, 0.0, 0.0, 0.0 } },
    Tuple { covariate: 'GG0170R not attempted',                   values: { -0.16456372, 0.20557504, -0.03282296, 0.10505327, -0.32974198, -0.25378642, 0.018816, 0.08595152, 0.0, 0.0, 0.0 } },
    Tuple { covariate: 'GG0170R skipped',                         values: { 0.01451688, -0.10768022, -0.0146211, 0.12856834, -0.1865515, -0.03846813, 0.16992182, 0.09462423, 0.0, 0.0, 0.0 } },
    Tuple { covariate: 'GG0170S level',                           values: { 0.08074912, 0.00020156, 0.02085909, 0.04031106, -0.03538349, 0.14358212, -0.01204105, 0.00395783, 0.0, 0.0, 1.05751198 } },
    Tuple { covariate: 'GG0170S not attempted',                   values: { 0.16637341, -0.10961606, 0.05645983, 0.21633308, 0.02617211, 0.31960515, -0.02541774, 0.09576262, 0.0, 0.0, 3.01917966 } } }

// Update ID 4 of the published IRF imputation models for admission items.
define "Admission Estimates From October 2026":
  { Tuple { covariate: 'Threshold 1',                             values: { 0.0504, 1.6514, 2.6016, 2.1694, 3.66, 4.0193, 5.2129, 3.488, 5.026, 6.7971, 2.5228 } },
    Tuple { covariate: 'Threshold 2',                             values: { 0.6809, 2.282, 3.8443, 3.738, 5.7382, 5.7777, 6.7053, 4.8684, 5.309, 7.0868, 3.347 } },
    Tuple { covariate: 'Threshold 3',                             values: { 1.5965, 3.3389, 5.4334, 5.6474, 8.0328, 8.5678, 9.6681, 7.2788, 7.4115, 9.4468, 4.5353 } },
    Tuple { covariate: 'Threshold 4',                             values: { 2.8169, 4.7414, 7.2404, 7.7131, 10.7082, 11.7861, 12.4742, 10.2081, 11.4715, 13.2522, 7.3398 } },
    Tuple { covariate: 'Threshold 5',                             values: { 4.4751, 6.3679, 7.549, 7.8395, 11.0341, 11.9729, 12.9, 10.4905, 11.6129, 13.3774, 7.4951 } },
    Tuple { covariate: 'Age under 35',                            values: { -0.0513, -0.0164, -0.0101, 0.1432, 0.3365, -0.2537, 0.1058, -0.0164, -0.1441, -1.3649, 0.0001 } },
    Tuple { covariate: 'Age 35 to 44',                            values: { -0.0486, 0.0534, -0.0013, 0.1142, 0.2174, -0.0494, 0.0819, 0.0593, -0.1279, 0.1237, 0.0199 } },
    Tuple { covariate: 'Age 45 to 54',                            values: { -0.0113, 0.0327, 0.012, 0.0522, 0.1193, -0.0736, 0.0376, -0.013, -0.0585, -0.124, 0.0231 } },
    Tuple { covariate: 'Age 55 to 64',                            values: { -0.0027, 0.0005, 0.027, 0.0282, -0.0043, 0.0561, -0.0014, 0.0842, -0.0247, 0.1004, 0.0387 } },
    Tuple { covariate: 'Age 75 to 84',                            values: { -0.0057, -0.002, -0.006, -0.018, -0.0024, 0.0226, 0.0349, 0.0203, 0.0247, 0.0783, 0.0031 } },
    Tuple { covariate: 'Age 85 to 90',                            values: { -0.0295, -0.0298, -0.0118, -0.018, 0.021, 0.0243, 0.0104, 0.024, 0.0218, 0.0228, -0.0142 } },
    Tuple { covariate: 'Age over 90',                             values: { -0.0597, -0.0375, -0.0318, -0.0001, 0.06, 0.0078, -0.0077, 0.0353, 0.0305, -0.0355, -0.0393 } },
    Tuple { covariate: 'Stroke',                                  values: { -0.2668, -0.1286, -0.2455, 0.2548, 0.0455, 0.1151, -0.004, -0.0153, -0.4156, -0.1522, -0.2268 } },
    Tuple { covariate: 'Non-traumatic brain dysfunction',         values: { -0.1929, -0.0766, -0.2162, 0.2677, 0.0721, 0.1423, 0.017, 0.0457, -0.2727, -0.288, -0.1426 } },
    Tuple { covariate: 'Traumatic brain dysfunction',             values: { -0.1871, -0.1022, -0.2091, 0.2097, -0.0076, 0.0675, 0.057, 0.0206, -0.3137, 0.0279, -0.1723 } },
    Tuple { covariate: 'Non-traumatic spinal cord dysfunction',   values: { -0.0733, 0.0107, -0.2594, 0.2604, 0.0491, 0.0432, 0.1028, 0.0444, -0.3151, -0.0726, -0.1168 } },
    Tuple { covariate: 'Traumatic spinal cord dysfunction',       values: { -0.4636, -0.1236, -0.3306, 0.2339, -0.1209, 0.0742, 0.0248, 0.0839, -0.3135, -0.5088, -0.1609 } },
    Tuple { covariate: 'Progressive neurological',                values: { -0.2483, -0.0547, -0.2467, 0.2126, 0.0014, -0.0168, 0.0047, 0.0421, -0.2497, -0.2383, -0.1066 } },
    Tuple { covariate: 'Other neurological',                      values: { -0.0986, 0.0518, -0.1915, 0.2166, -0.0257, 0.0017, 0.0614, 0.0972, -0.181, -0.2096, -0.0439 } },
    Tuple { covariate: 'Fractures and multiple trauma',           values: { 0.0466, 0.0067, -0.1658, -0.0865, -0.039, 0.0682, 0.0629, -0.0369, -0.1131, 0.0667, -0.0318 } },
    Tuple { covariate: 'Amputation',                              values: { 0.0498, -0.0588, -0.3102, 0.4268, 0.1735, -0.4028, 0.1217, -0.0736, -0.492, 0.1368, 0.0789 } },
    Tuple { covariate: 'Other orthopedic',                        values: { -0.0068, 0.0466, -0.1968, 0.1274, 0.0655, 0.0456, 0.0516, 0.0918, -0.1515, -0.1509, -0.0709 } },
    Tuple { covariate: 'Debility and cardiorespiratory',          values: { -0.0675, -0.0211, -0.2235, 0.2488, -0.0176, 0.0424, 0.1109, 0.0587, -0.2021, -0.0593, -0.0969 } },
    Tuple { covariate: 'Medically complex',                       values: { -0.0801, -0.0099, -0.2185, 0.2799, 0.1755, 0.021, 0.0299, 0.0591, -0.1485, 0.3229, -0.0865 } },
    Tuple { covariate: 'Prior surgery',                           values: { 0.0601, 0.0066, -0.0266, -0.0218, 0.0701, 0.0323, 0.0111, -0.0138, 0.0162, 0.0367, -0.0362 } },
    Tuple { covariate: 'Self-care before: dependent',             values: { -0.0941, -0.0617, -0.11, -0.1507, 0.0474, -0.0561, -0.0016, -0.024, 0.0739, -0.9259, -0.0541 } },
    Tuple { covariate: 'Self-care before: some help',             values: { -0.0048, 0.0368, -0.0722, -0.0198, -0.0597, 0.03, -0.0211, 0.0274, 0.0236, -0.0399, -0.0111 } },
    Tuple { covariate: 'Walking indoors before: dependent',       values: { -0.0012, -0.0049, 0.0334, -0.0009, -0.0973, 0.0008, -0.0634, -0.0761, -0.2755, 1.8726, -0.0193 } },
    Tuple { covariate: 'Walking indoors before: some help',       values: { -0.0405, 0.0088, 0.0072, -0.0088, 0.1177, -0.0699, -0.0545, -0.0146, -0.0458, 0.0222, -0.0024 } },
    Tuple { covariate: 'Stairs before: dependent',                values: { -0.0507, 0.0103, 0.009, -0.0065, -0.0225, 0.0834, 0.0819, -0.0169, -0.0037, -0.0127, 0.0449 } },
    Tuple { covariate: 'Stairs before: some help',                values: { -0.0285, 0.0094, 0.004, -0.0234, -0.0654, 0.0037, -0.0095, 0.0053, 0.0002, 0.0434, -0.0031 } },
    Tuple { covariate: 'Cognition before: dependent',             values: { -0.0364, -0.0837, -0.0496, 0.0474, 0.011, 0.0344, -0.1276, 0.06, 0.0334, -0.2096, -0.0687 } },
    Tuple { covariate: 'Used walker',                             values: { -0.002, 0.0441, -0.0213, -0.0292, -0.0438, -0.04, -0.0188, 0.0017, 0.1297, 0.0066, 0.041 } },
    Tuple { covariate: 'Used wheelchair or scooter',              values: { -0.0112, 0.0802, -0.012, -0.0218, 0.0138, -0.0043, 0.0397, -0.0093, 0.0226, 0.1413, 0.1453 } },
    Tuple { covariate: 'Used mechanical lift',                    values: { 0.1222, 0.015, -0.1043, -0.0572, 0.0417, -0.0088, -0.0924, -0.0252, -0.0339, -0.2922, -0.021 } },
    Tuple { covariate: 'Used orthotics or prosthetics',           values: { 0.0539, 0.011, -0.0496, 0.0174, -0.0369, -0.1185, 0.0262, 0.0358, -0.0841, 0.1242, -0.0192 } },
    Tuple { covariate: 'Stage 2 pressure ulcer',                  values: { -0.0003, -0.0086, -0.0636, -0.0211, -0.1747, -0.0283, 0.0428, -0.0053, 0.04, -0.065, 0.0298 } },
    Tuple { covariate: 'Stage 3, 4 or unstageable pressure ulcer', values: { -0.0026, 0.0451, -0.0807, 0.0095, 0.0024, 0.0053, -0.0672, -0.0181, -0.0317, -0.0074, 0.0129 } },
    Tuple { covariate: 'Cognition moderately impaired',           values: { -0.0672, -0.0402, -0.0094, -0.0069, 0.0088, 0.0031, 0.0282, -0.0009, -0.0241, 0.0399, -0.034 } },
    Tuple { covariate: 'Cognition severely impaired',             values: { -0.2344, -0.1602, -0.0273, -0.039, 0.04, 0.0473, 0.1119, 0.0446, -0.0009, 0.059, -0.1093 } },
    Tuple { covariate: 'Communication impaired',                  values: { -0.2134, -0.1099, -0.1273, -0.0779, -0.0255, -0.0138, 0.0167, 0.0517, -0.0103, -0.0479, -0.054 } },
    Tuple { covariate: 'Communication mildly impaired',           values: { -0.0867, 0.0195, -0.041, -0.0265, -0.0634, -0.0063, 0.0171, 0.0195, -0.0148, 0.0306, 0.0153 } },
    Tuple { covariate: 'Bladder incontinent',                     values: { -0.0092, 0.0112, -0.3131, -0.0349, 0.0175, -0.0124, -0.0064, 0.008, -0.0036, 0.1096, -0.0101 } },
    Tuple { covariate: 'Urinary catheter',                        values: { 0.0089, 0.0116, -0.3936, -0.0396, -0.0553, 0.0472, -0.0476, 0.0128, -0.0254, 0.1196, 0.0237 } },
    Tuple { covariate: 'Bowel always incontinent',                values: { -0.0632, -0.0243, -0.3386, -0.0723, -0.052, -0.1088, -0.0134, -0.0199, -0.0336, 0.0492, -0.0468 } },
    Tuple { covariate: 'Bowel sometimes incontinent',             values: { -0.0356, 0.019, -0.2283, 0.0322, -0.0001, 0.0205, -0.0163, 0.0313, 0.0107, 0.1549, -0.002 } },
    Tuple { covariate: 'Falls',                                   values: { 0.005, 0.0177, 0.002, 0.0021, 0.0109, -0.0135, 0.0301, 0.0056, -0.0013, 0.04, 0.022 } },
    Tuple { covariate: 'Altered diet',                            values: { -0.2953, 0.0038, -0.0437, 0.0102, -0.0301, 0.0123, 0.0465, -0.0015, -0.0232, -0.0098, -0.03 } },
    Tuple { covariate: 'Tube or intravenous feeding',             values: { -0.4647, -0.0279, -0.0936, -0.0039, 0.0146, 0.0535, 0.0072, 0.0236, -0.0265, 0.2681, -0.0482 } },
    Tuple { covariate: 'High BMI',                                values: { 0.2188, 0.1534, -0.2593, -0.196, -0.0328, 0.1599, -0.0252, 0.2096, 0.1597, 0.0966, -0.0707 } },
    Tuple { covariate: 'Low BMI',                                 values: { -0.1269, -0.0233, 0.0228, 0.0733, 0.1031, -0.0186, 0.025, 0.0449, 0.011, 0.1069, -0.0388 } },
    Tuple { covariate: 'HCC 2',                                   values: { -0.0008, 0.0291, -0.0369, -0.0102, -0.0403, -0.0454, -0.1775, -0.0514, 0.0249, -0.0873, 0.0402 } },
    Tuple { covariate: 'HCC 6',                                   values: { -0.0957, 0.0278, -0.0344, 0.0328, 0.0544, -0.0401, 0.0013, 0.0106, -0.0008, 0.0383, -0.013 } },
    Tuple { covariate: 'HCC 8',                                   values: { 0.0254, -0.0083, -0.0164, 0.0568, -0.04, -0.064, 0.0276, -0.0358, -0.0037, 0.13, -0.0235 } },
    Tuple { covariate: 'HCC 9',                                   values: { 0.0029, -0.0094, -0.0003, 0.0167, 0.0479, 0.0331, 0.2682, 0.0043, -0.027, 0.1549, 0.0438 } },
    Tuple { covariate: 'HCC 10',                                  values: { -0.0134, 0.0102, -0.0249, -0.0019, 0.0074, 0.0034, -0.0781, -0.0269, -0.0207, 0.135, -0.0277 } },
    Tuple { covariate: 'HCC 18',                                  values: { -0.0043, -0.0241, -0.0036, 0.0167, -0.0808, 0.0156, -0.0235, -0.0107, -0.0017, -0.0263, 0.015 } },
    Tuple { covariate: 'HCC 19',                                  values: { 0.0103, 0.0441, -0.0229, -0.0177, 0.0363, 0.0264, -0.0048, 0.0181, 0.0173, 0.0404, 0.0036 } },
    Tuple { covariate: 'HCC 23',                                  values: { -0.0166, -0.0163, -0.012, 0.0123, -0.096, 0.0636, 0.0812, -0.0513, -0.0012, 0.0579, -0.0418 } },
    Tuple { covariate: 'HCC 33',                                  values: { 0.0398, 0.0367, -0.0893, 0.0036, -0.0272, -0.0202, 0.0307, 0.0205, 0.0107, 0.0518, -0.0119 } },
    Tuple { covariate: 'HCC 39',                                  values: { 0.0158, 0.0576, -0.0227, 0.0529, -0.0335, -0.0019, -0.0186, -0.0766, 0.0081, 0.4892, -0.0031 } },
    Tuple { covariate: 'HCC 46',                                  values: { 0.0234, -0.0353, -0.0356, 0.0175, -0.2844, -0.0366, 0.0365, -0.0006, -0.0214, 0.0414, -0.0393 } },
    Tuple { covariate: 'HCC 51',                                  values: { -0.0777, -0.0798, 0.0174, 0.0425, 0.0544, 0.0545, -0.039, -0.0051, -0.0153, -0.0685, -0.0569 } },
    Tuple { covariate: 'HCC 52',                                  values: { -0.044, -0.0087, 0.0164, -0.0109, -0.0628, -0.0097, -0.0099, 0.064, -0.0122, 0.0979, -0.004 } },
    Tuple { covariate: 'HCC 57',                                  values: { -0.0589, -0.0582, 0.0152, 0.0093, 0.2203, 0.0723, -0.0125, 0.1345, -0.0178, 0.0845, 0.0111 } },
    Tuple { covariate: 'HCC 58',                                  values: { -0.0945, -0.1105, -0.0097, 0.0149, 0.7113, 0.1541, -0.0182, 0.1226, 0.0556, -0.0069, -0.1733 } },
    Tuple { covariate: 'HCC 59',                                  values: { 0.0001, -0.024, -0.0035, 0.0177, 0.2373, -0.018, 0.0102, -0.0344, -0.0043, -0.0566, -0.0086 } },
    Tuple { covariate: 'HCC 60',                                  values: { 0.055, 0.0753, 0.0399, 0.0766, 0.8411, -0.0048, 0.0167, -0.1273, 0.0782, -0.0379, -0.0507 } },
    Tuple { covariate: 'HCC 70',                                  values: { -0.1745, -0.1845, -0.0418, -0.0248, 0.0603, -0.038, 0.0392, -0.1816, -0.1654, -0.1524, -0.0206 } },
    Tuple { covariate: 'HCC 71',                                  values: { 0.1235, 0.082, 0.0131, 0.0622, -0.0045, -0.1978, 0.144, -0.213, -0.0415, 0.3426, 0.1565 } },
    Tuple { covariate: 'HCC 72',                                  values: { -0.0356, 0.0253, -0.0331, 0.0324, -0.1375, -0.0495, -0.2102, 0.1304, -0.0742, 0.0782, -0.0175 } },
    Tuple { covariate: 'HCC 73',                                  values: { -0.2446, -0.0461, -0.0883, 0.0509, 2.685, 0.5158, -0.4479, -0.3069, -0.1234, -0.5102, 0.0363 } },
    Tuple { covariate: 'HCC 74',                                  values: { -0.0789, -0.0744, -0.1344, 0.0069, -1.0777, 0.5375, -0.0452, 0.032, -0.0529, -0.4241, 0.0002 } },
    Tuple { covariate: 'HCC 76',                                  values: { -0.0676, -0.0916, 0.0496, 0.0898, 0.6151, 0.8288, -0.1484, -0.43, 0.0511, 0.615, 0.0196 } },
    Tuple { covariate: 'HCC 77',                                  values: { 0.0268, -0.0254, -0.0047, -0.0002, -0.0331, 0.0198, -0.1137, 0.052, -0.0694, 0.2764, 0.0424 } },
    Tuple { covariate: 'HCC 78',                                  values: { -0.1103, -0.0527, -0.0664, -0.0189, -0.1652, 0.2692, 0.1571, -0.0135, -0.0449, -0.2023, -0.0441 } },
    Tuple { covariate: 'HCC 79',                                  values: { -0.0451, -0.0322, 0.0009, 0.0047, -0.057, -0.1633, -0.0293, 0.0346, -0.0145, 0.059, -0.0102 } },
    Tuple { covariate: 'HCC 88',                                  values: { -0.0382, 0.0321, 0.0217, 0.0057, -0.1729, -0.2257, -0.0089, 0.1639, 0.0668, 0.1832, 0.0626 } },
    Tuple { covariate: 'HCC 99, 100, 103',                        values: { -0.0555, -0.0395, -0.0083, -0.0193, 0.0469, -0.0269, 0.0677, -0.0414, -0.0843, -0.2367, -0.0502 } },
    Tuple { covariate: 'HCC 106',                                 values: { -0.0602, -0.0424, -0.0244, 0.0309, -0.1114, -0.0626, -0.005, 0.053, -0.0215, 0.479, -0.0313 } },
    Tuple { covariate: 'HCC 114',                                 values: { -0.0535, -0.023, -0.0169, 0.0281, -0.0206, -0.0487, 0.0627, -0.0238, 0.0315, -0.0102, 0.013 } },
    Tuple { covariate: 'HCC 115',                                 values: { -0.0358, 0.0596, -0.0078, -0.0434, -0.4219, -0.0063, 0.0476, 0.0319, 0.0224, 0.1101, -0.0478 } },
    Tuple { covariate: 'HCC 122',                                 values: { 0.0696, -0.0973, -0.0276, 0.1792, 2.0757, -0.0987, 0.0105, 0.1626, -0.0762, 0.2098, -0.1332 } },
    Tuple { covariate: 'HCC 134, 136',                            values: { -0.0309, 0.0323, -0.0648, 0.038, 0.2454, -0.0996, 0.0622, -0.0553, 0.0116, -0.1402, 0.0389 } },
    Tuple { covariate: 'HCC 135',                                 values: { -0.026, -0.0417, -0.0177, 0.0244, -0.0191, 0.0051, -0.0156, -0.032, -0.0056, -0.1302, -0.0131 } },
    Tuple { covariate: 'HCC 137',                                 values: { 0.0204, 0.0241, -0.0052, -0.0055, -0.0226, -0.0689, 0.0589, -0.026, 0.016, 0.0282, 0.0198 } },
    Tuple { covariate: 'HCC 138',                                 values: { 0.0344, -0.0147, -0.014, 0.0008, 0.008, -0.0167, 0.0046, -0.0014, -0.0042, 0.0543, 0.0135 } },
    Tuple { covariate: 'HCC 161',                                 values: { 0.0279, 0.0367, -0.0046, -0.015, 0.121, 0.0631, -0.0063, -0.0847, 0.0701, 0.4801, 0.0115 } },
    Tuple { covariate: 'HCC 162',                                 values: { -0.0244, -0.0751, -0.0994, -0.089, -3.5122, 1.3186, -0.1538, -0.4535, 0.1098, -0.0604, -0.0863 } },
    Tuple { covariate: 'HCC 167',                                 values: { -0.1041, -0.0242, 0.0401, 0.0423, -0.1131, 0.2135, -0.0032, -0.119, -0.0339, 0.8111, -0.0422 } },
    Tuple { covariate: 'HCC 170',                                 values: { 0.0889, -0.108, 0.0579, -0.094, 0.0012, -0.2462, 0.1408, -0.2303, 0.0854, -0.0309, -0.019 } },
    Tuple { covariate: 'HCC 173',                                 values: { 0.0455, 0.0642, 0.0164, -0.1014, -2.3849, -0.4793, 0.0572, -0.0298, -0.0131, -1.7344, -0.0917 } },
    Tuple { covariate: 'HCC 176',                                 values: { 0.0542, -0.0365, 0.0084, -0.0146, 0.0474, -0.0355, -0.1575, -0.1211, 0.0512, 0.02, 0.0139 } },
    Tuple { covariate: 'HCC 186',                                 values: { 0.0098, 0.0032, -0.0302, 0.0731, -0.0102, 0.0154, 0.0165, -0.0224, -0.0664, 0.1482, -0.022 } },
    Tuple { covariate: 'HCC 189',                                 values: { -0.0223, 0.0255, -0.0178, 0.0944, 0.07, -0.1246, -0.0356, -0.053, -0.0789, 0.5769, 0.1615 } },
    Tuple { covariate: 'Uses wheelchair',                         values: { 0.0654, 0.0309, -0.1328, -0.0877, 0.0285, -0.1861, 0.006, -0.197, 0.0, 0.0, 0.0 } },
    Tuple { covariate: 'GG0130A level',                           values: { 0.0, 0.5791, 0.0558, 0.0691, 0.0266, 0.0079, 0.0013, 0.0116, 0.0039, 0.0423, 0.0235 } },
    Tuple { covariate: 'GG0130A not attempted',                   values: { 0.0, 1.6073, 0.1586, 0.2291, 0.0639, 0.0666, -0.0657, -0.0201, -0.0791, 0.3686, 0.0469 } },
    Tuple { covariate: 'GG0130B level',                           values: { 0.5511, 0.0, 0.0251, 0.0263, -0.0076, 0.0257, 0.0286, 0.0601, 0.0178, 0.008, 0.0448 } },
    Tuple { covariate: 'GG0130B not attempted',                   values: { 2.2439, 0.0, 0.0316, 0.1195, 0.0279, 0.0888, 0.1293, 0.1244, 0.0943, 0.1612, 0.1958 } },
    Tuple { covariate: 'GG0130C level',                           values: { 0.0556, 0.0172, 0.0, 0.0369, 0.0438, 0.0243, 0.049, 0.4506, 0.0324, 0.0401, 0.0016 } },
    Tuple { covariate: 'GG0130C not attempted',                   values: { 0.1453, 0.0147, 0.0, 0.2429, 0.2936, 0.16, 0.1425, 1.2454, 0.0767, 0.0534, 0.0107 } },
    Tuple { covariate: 'GG0130E level',                           values: { 0.039, 0.1979, 0.2382, 0.0373, 0.0275, -0.0119, -0.0031, 0.1733, 0.0233, 0.0344, 0.0275 } },
    Tuple { covariate: 'GG0130E not attempted',                   values: { -0.0172, 0.447, 0.6779, 0.1461, 0.1047, -0.0857, 0.1003, 0.4601, 0.1335, 0.1252, 0.059 } },
    Tuple { covariate: 'GG0130F level',                           values: { 0.1878, 0.1727, 0.0481, 0.0618, 0.0594, 0.003, 0.0229, 0.0181, 0.0198, 0.0194, 0.0539 } },
    Tuple { covariate: 'GG0130F not attempted',                   values: { 0.5436, 0.6228, 0.0444, 0.1849, 0.2594, 0.0181, -0.1282, 0.1965, 0.0784, -0.2373, 0.1221 } },
    Tuple { covariate: 'GG0130G level',                           values: { -0.0274, -0.0153, 0.4703, 0.0253, 0.0754, 0.0569, 0.0501, 0.1608, 0.0292, 0.0212, -0.0164 } },
    Tuple { covariate: 'GG0130G not attempted',                   values: { -0.0883, 0.0072, 1.1394, 0.07, 0.2489, 0.16, 0.0555, 0.3616, 0.1123, -0.108, -0.0311 } },
    Tuple { covariate: 'GG0130H level',                           values: { 0.0194, -0.025, 0.0539, 0.0278, 0.0085, 0.004, -0.0344, -0.0115, -0.0262, -0.0432, -0.0095 } },
    Tuple { covariate: 'GG0130H not attempted',                   values: { -0.0195, -0.0125, 0.1856, 0.0991, -0.098, -0.0946, 0.1003, -0.0416, 0.0383, 0.0014, -0.0001 } },
    Tuple { covariate: 'GG0170A level',                           values: { 0.0765, 0.0269, 0.0411, 0.0, 0.3385, 0.0225, 0.0104, 0.0116, 0.0195, 0.0386, 0.0459 } },
    Tuple { covariate: 'GG0170A not attempted',                   values: { 0.3035, 0.0038, 0.1236, 0.0, 0.8153, 0.1226, 0.2555, 0.0975, 0.0423, -0.2083, 0.116 } },
    Tuple { covariate: 'GG0170B level',                           values: { 0.0211, -0.0108, 0.0307, 0.6821, 1.2417, 0.1898, 0.1095, 0.0198, 0.003, -0.0445, 0.0321 } },
    Tuple { covariate: 'GG0170B not attempted',                   values: { 0.046, -0.0231, 0.0337, 1.532, 4.2275, 0.5006, 0.3531, 0.0533, -0.0179, -0.1724, 0.0272 } },
    Tuple { covariate: 'GG0170C level',                           values: { 0.0353, -0.0106, 0.0258, 0.5429, 0.0, 0.2253, 0.2337, 0.0414, -0.0121, 0.0026, 0.0046 } },
    Tuple { covariate: 'GG0170C not attempted',                   values: { 0.0566, -0.0707, 0.1108, 0.9458, 0.0, 0.7108, 0.3238, 0.0932, -0.0138, -0.2233, 0.0086 } },
    Tuple { covariate: 'GG0170D level',                           values: { 0.0007, 0.001, 0.0479, 0.0459, 0.2296, 0.0, 1.2331, 0.2922, 0.1754, 0.0351, -0.012 } },
    Tuple { covariate: 'GG0170D not attempted',                   values: { -0.0327, 0.0131, 0.012, -0.0316, 0.2194, 0.0, 2.1673, 0.3919, 0.3402, 0.5968, -0.0714 } },
    Tuple { covariate: 'GG0170E level',                           values: { 0.0194, 0.0095, 0.0075, 0.0408, 0.1712, 1.3928, 0.0, 0.7111, 0.3463, 0.0358, 0.0217 } },
    Tuple { covariate: 'GG0170E not attempted',                   values: { 0.0292, -0.0682, 0.0991, 0.1405, 0.2883, 3.2033, 0.0, 1.6872, 0.9645, -0.1696, -0.0117 } },
    Tuple { covariate: 'GG0170F level',                           values: { 0.0067, 0.0694, 0.5275, 0.0077, 0.0357, 0.2074, 0.4877, 0.0, 0.0562, 0.0236, -0.0095 } },
    Tuple { covariate: 'GG0170F not attempted',                   values: { 0.0126, 0.2041, 0.9365, -0.0176, -0.0338, 0.3243, 0.8935, 0.0, 0.0029, -0.0029, -0.0235 } },
    Tuple { covariate: 'GG0170G level',                           values: { -0.0075, -0.0018, -0.0151, 0.0052, 0.0185, 0.0872, 0.194, 0.0303, 0.1607, 0.1382, 0.0044 } },
    Tuple { covariate: 'GG0170G not attempted',                   values: { -0.0856, -0.0169, -0.0473, 0.0194, 0.1061, 0.1785, 0.4876, 0.1011, 0.528, 0.4538, -0.0947 } },
    Tuple { covariate: 'GG0170I level',                           values: { -0.0016, 0.0076, 0.0361, 0.0051, -0.0024, 0.0671, 0.0939, 0.0322, 0.0, 1.162, 0.0 } },
    Tuple { covariate: 'GG0170I not attempted',                   values: { -0.5915, 0.3114, 0.064, -0.0189, -2.7436, -0.0309, -4.7842, 0.3349, 0.0, 0.0, 0.0 } },
    Tuple { covariate: 'GG0170J level',                           values: { 0.0044, 0.0092, 0.0036, 0.0233, 0.0089, 0.0411, 0.1253, -0.0009, 1.1714, 0.0, 0.0 } },
    Tuple { covariate: 'GG0170J not attempted',                   values: { 0.0548, 0.0657, -0.0482, 0.0166, -0.0283, 0.1329, 0.3093, -0.0464, 2.8842, 0.0, 0.0 } },
    Tuple { covariate: 'GG0170J skipped',                         values: { 0.6779, -0.1204, -0.1255, -0.0383, 2.8153, 0.1044, 5.1008, -0.4013, 0.0, 0.0, 0.0 } },
    Tuple { covariate: 'GG0170K level',                           values: { 0.0069, 0.0, -0.0011, 0.0074, -0.0068, 0.0379, -0.0174, 0.024, -0.1143, 0.7231, 0.0 } },
    Tuple { covariate: 'GG0170K not attempted',                   values: { 0.0399, 0.0265, -0.0351, 0.0108, 0.011, 0.1197, -0.0252, 0.0568, -0.4438, 2.1383, 0.0 } },
    Tuple { covariate: 'GG0170L level',                           values: { 0.0118, 0.0073, -0.0005, -0.026, 0.0076, -0.0757, 0.0082, -0.0077, 0.5441, 0.5178, 0.0 } },
    Tuple { covariate: 'GG0170L not attempted',                   values: { -0.0267, 0.0452, -0.0044, -0.0293, 0.096, -0.1951, -0.0218, -0.0131, 1.4157, 1.6866, 0.0 } },
    Tuple { covariate: 'GG0170M level',                           values: { -0.0158, 0.0675, 0.0069, 0.0122, -0.0527, 0.0084, 0.0941, 0.0332, 0.1703, 0.0814, 0.0373 } },
    Tuple { covariate: 'GG0170M not attempted',                   values: { -0.1793, 0.7357, 1.0699, -1.0067, 0.8022, 0.1101, 1.8716, 0.0811, 2.6608, 0.0003, 0.4534 } },
    Tuple { covariate: 'GG0170N level',                           values: { 0.0166, -0.0236, 0.0078, -0.0052, -0.0093, 0.0936, -0.0273, -0.0043, -0.039, 0.1076, 0.0403 } },
    Tuple { covariate: 'GG0170N not attempted',                   values: { 0.3579, -0.7452, -0.7814, 1.3605, 0.0948, 0.4912, 1.7123, 0.4222, -0.0471, -0.0846, -0.2927 } },
    Tuple { covariate: 'GG0170N skipped',                         values: { 0.5068, -1.2614, -1.8596, 2.3822, -0.9416, 0.3788, -0.0144, 0.4071, -2.2832, 0.1772, -0.693 } },
    Tuple { covariate: 'GG0170O level',                           values: { -0.0298, 0.0037, 0.0098, -0.0117, -0.0118, -0.0025, -0.0361, 0.0134, -0.2476, -0.153, -0.1071 } },
    Tuple { covariate: 'GG0170O not attempted',                   values: { -0.0662, 0.0617, 0.0245, -0.035, 0.0611, -0.0012, 0.0157, 0.0687, -0.7598, -0.4806, -0.1533 } },
    Tuple { covariate: 'GG0170O skipped',                         values: { -0.3885, 0.7827, 0.8296, -1.4522, -0.0142, -0.236, -1.6524, -0.3805, -0.7123, -0.1109, 0.3121 } },
    Tuple { covariate: 'GG0170P level',                           values: { -0.0084, -0.0011, 0.0029, 0.034, 0.0057, 0.0333, 0.0037, 0.0053, 0.0636, -0.0078, 0.0472 } },
    Tuple { covariate: 'GG0170P not attempted',                   values: { -0.0286, -0.0126, -0.0126, 0.0923, 0.1548, 0.1259, -0.0128, 0.009, 0.0829, -0.081, 0.0521 } },
    Tuple { covariate: 'GG0170R level',                           values: { 0.0058, 0.0467, 0.0087, 0.0359, 0.013, -0.0197, -0.0078, 0.0003, 0.0, 0.0, 0.0 } },
    Tuple { covariate: 'GG0170R not attempted',                   values: { 0.0402, 0.1052, -0.007, 0.0289, -0.0862, 0.0316, 0.0399, 0.0206, 0.0, 0.0, 0.0 } },
    Tuple { covariate: 'GG0170R skipped',                         values: { 0.0606, -0.1231, 0.1079, 0.1496, 0.0131, -0.0635, 0.1387, -0.0695, 0.0, 0.0, 0.0 } },
    Tuple { covariate: 'GG0170S level',                           values: { 0.0055, -0.0227, 0.0082, 0.0068, 0.0044, 0.002, 0.0275, -0.0174, 0.0, 0.0, 1.3288 } },
    Tuple { covariate: 'GG0170S not attempted',                   values: { -0.0671, -0.1094, 0.0394, 0.0745, 0.0254, -0.0832, 0.1098, -0.0885, 0.0, 0.0, 3.4445 } } }

// Update ID 3 of the published IRF imputation models for discharge items.
define "Discharge Estimates Before October 2026":
  { Tuple { covariate: 'Threshold 1',                             values: { 1.10227628, 2.98449197, 3.22145988, 2.58863526, 4.05481451, 3.51248942, 3.9841459, 0.81481062, 4.38414454, 4.27416099, 3.32521456 } },
    Tuple { covariate: 'Threshold 2',                             values: { 1.66430662, 3.53151127, 4.11276461, 3.3348407, 4.82584459, 4.18591243, 5.22745441, 1.45564894, 4.91465597, 4.82880893, 3.93083155 } },
    Tuple { covariate: 'Threshold 3',                             values: { 2.13916664, 4.11630278, 5.0702571, 4.35604763, 5.97082154, 5.30309884, 6.96421406, 2.40644662, 5.47768477, 5.40220283, 4.84009686 } },
    Tuple { covariate: 'Threshold 4',                             values: { 2.90302937, 5.13663807, 6.2937627, 5.59815909, 7.39024284, 7.88626222, 10.15163901, 4.2705761, 7.05744051, 7.52357248, 6.57348504 } },
    Tuple { covariate: 'Threshold 5',                             values: { 4.2576502, 6.17055239, 6.63163851, 5.85676145, 7.71948385, 8.24148103, 10.53348415, 4.6190063, 7.37986392, 7.72740945, 6.85288978 } },
    Tuple { covariate: 'Age under 35',                            values: { -0.78244809, -0.14876484, 0.1208706, 0.6234412, 0.31336774, 0.40579074, 1.42455831, -0.57206356, 0.69983396, -0.40237575, -0.0002407 } },
    Tuple { covariate: 'Age 35 to 44',                            values: { -0.0981139, 0.1117773, 0.05591868, -0.04845326, 0.22127524, 0.11111601, 0.32125474, 0.66486564, -0.24194901, -0.33903835, 0.15077037 } },
    Tuple { covariate: 'Age 45 to 54',                            values: { -0.05272444, 0.02515069, 0.01300978, 0.03089205, 0.40810339, -0.01074931, 0.26418958, -0.14702207, 1.05227582, -0.03348853, 0.12204318 } },
    Tuple { covariate: 'Age 55 to 64',                            values: { 0.06654634, -0.01285598, -0.0024411, -0.0863255, -0.14305883, -0.0296984, 0.10234764, 0.05702274, -0.03940163, -0.11792911, -0.0761109 } },
    Tuple { covariate: 'Age 75 to 84',                            values: { -0.06911938, -0.03302653, -0.00772082, -0.02237666, 0.12225699, -0.02853502, -0.02612906, -0.09685532, 0.04668092, -0.02308899, -0.07023177 } },
    Tuple { covariate: 'Age 85 to 90',                            values: { -0.18700376, -0.11782253, -0.02401177, -0.04750053, 0.33083389, 0.00581792, -0.05920856, -0.1136312, 0.08778764, 0.11891004, -0.10809771 } },
    Tuple { covariate: 'Age over 90',                             values: { -0.12396787, 0.1361804, 0.03294739, -0.12456808, -0.18032607, -0.0373922, -0.08746157, 0.05950704, 0.08411591, 0.03363833, -0.24363386 } },
    Tuple { covariate: 'Stroke',                                  values: { -0.27101819, -0.19193251, -0.15321685, 0.1431663, 0.18428762, -1.10497609, -2.0673503, -1.65109145, 0.35127871, -0.22786276, 0.23221796 } },
    Tuple { covariate: 'Non-traumatic brain dysfunction',         values: { 0.00767299, -0.25372264, -0.14141134, 0.16384331, 0.19212219, -1.26533048, -2.10830708, -1.5634975, 0.52075768, -0.46012074, 0.25339113 } },
    Tuple { covariate: 'Traumatic brain dysfunction',             values: { -0.13910184, -0.25895477, -0.14967107, 0.01439874, 0.10111873, -1.27843234, -2.05527181, -1.81879934, 0.44722365, -0.40714921, 0.17030083 } },
    Tuple { covariate: 'Non-traumatic spinal cord dysfunction',   values: { -0.13330333, -0.08158982, -0.29512505, 0.08966658, 0.18525444, -1.28173401, -1.89651112, -1.59423259, 0.5889938, -0.31782081, 0.20829354 } },
    Tuple { covariate: 'Traumatic spinal cord dysfunction',       values: { -0.35558026, -0.06326153, -0.26820471, 0.24567618, -0.08805301, -1.50389969, -2.14109893, -1.99768349, 0.85824752, -0.52369707, 0.47260958 } },
    Tuple { covariate: 'Progressive neurological',                values: { -0.30225911, -0.14799618, -0.17531345, -0.03589295, 0.1213769, -1.29213031, -2.17845375, -1.31279253, 0.09216027, -0.38714814, 0.19793023 } },
    Tuple { covariate: 'Other neurological',                      values: { -0.02543272, -0.11565457, -0.14837531, 0.0897287, 0.03766831, -1.29424934, -2.02343522, -1.56432001, 0.89154454, -0.37162208, 0.31584669 } },
    Tuple { covariate: 'Fractures and multiple trauma',           values: { -0.13047973, -0.14680653, -0.08438224, 0.01148167, 0.09432226, -1.00092764, -1.93313872, -1.55457423, 0.78593831, -0.30808478, 0.32414551 } },
    Tuple { covariate: 'Amputation',                              values: { -0.33804341, -0.1375458, -0.24417508, 0.3896946, 0.34659321, -1.7916996, -1.62726269, -1.48191068, 0.07183924, -0.75104664, 0.44811912 } },
    Tuple { covariate: 'Other orthopedic',                        values: { -0.07225209, -0.03630561, -0.13487217, 0.18514533, 0.19779893, -1.2696985, -1.94104502, -1.50798999, 0.5447873, -0.41291927, 0.29844563 } },
    Tuple { covariate: 'Debility and cardiorespiratory',          values: { -0.00823485, -0.1037416, -0.17167964, 0.12706577, 0.03511125, -1.15776743, -1.97563607, -1.55251917, 0.61479608, -0.29775484, 0.28155132 } },
    Tuple { covariate: 'Medically complex',                       values: { 0.13539453, -0.11441015, -0.14684581, 0.07982889, -0.07638145, -1.35017816, -2.14859994, -1.91826535, -0.2559978, -0.33561779, 0.82490489 } },
    Tuple { covariate: 'Prior surgery',                           values: { 0.07476756, 0.0302166, -0.02999377, -0.04085, 0.08559432, -0.04347069, -0.02184635, -0.094516, -0.31261982, -0.0158336, -0.02049833 } },
    Tuple { covariate: 'Self-care before: dependent',             values: { -0.01568427, -0.02685741, -0.02433537, -0.05150154, 0.12616471, 0.16029761, -0.0860778, -0.25237302, 0.93656874, -0.0348763, -0.20557638 } },
    Tuple { covariate: 'Self-care before: some help',             values: { -0.12739373, -0.04264662, -0.04977978, 0.0061453, -0.11254354, -0.0145178, 0.05270385, 0.08694943, -0.3159446, 0.05837082, 0.0271101 } },
    Tuple { covariate: 'Walking indoors before: dependent',       values: { 0.0680839, -0.04491497, 0.06468067, 0.07109447, -0.09196436, 0.02164188, -0.11039683, 0.03761429, -1.49032377, -0.17478845, 0.27361554 } },
    Tuple { covariate: 'Walking indoors before: some help',       values: { -0.03587111, -0.04558612, 0.02004354, -0.06245518, 0.23676486, 0.03947807, -0.04863829, 0.07907481, -0.07687703, -0.04357574, 0.06372712 } },
    Tuple { covariate: 'Stairs before: dependent',                values: { 0.0354437, 0.06412862, 0.09620123, 0.04708199, 0.03521112, 0.03402354, -0.00230206, 0.01764554, -0.145696, 0.0209444, -0.35409607 } },
    Tuple { covariate: 'Stairs before: some help',                values: { 0.08111072, 0.03816474, 0.02472458, 0.0488164, -0.11605176, 0.03339246, -0.00984636, -0.10488539, 0.00121361, 0.07892368, -0.07104894 } },
    Tuple { covariate: 'Cognition before: dependent',             values: { -0.00122024, -0.00203952, 0.05675443, 0.11101247, 0.18505034, 0.06449791, -0.05894311, -0.04228948, 0.89404754, 0.03864328, -0.02507879 } },
    Tuple { covariate: 'Used walker',                             values: { 0.04155393, 0.08854547, 0.0141053, 0.04382332, 0.02159885, -0.04499988, -0.06369504, -0.1017463, 0.16673538, 0.10772477, 0.09760827 } },
    Tuple { covariate: 'Used wheelchair or scooter',              values: { 0.0217641, 0.24969951, 0.01261443, 0.02553248, -0.06622147, 0.07903778, 0.02013691, 0.02365966, -0.12039007, -0.1739335, 0.14485623 } },
    Tuple { covariate: 'Used mechanical lift',                    values: { 0.1656965, 0.07160726, 0.02653113, -0.21439141, -0.02783924, 0.0077355, -0.06051853, -0.20957036, -0.67306267, 0.01895576, 0.32026573 } },
    Tuple { covariate: 'Used orthotics or prosthetics',           values: { 0.12076281, 0.03736977, 0.0068911, -0.06845914, 0.1430761, -0.17958563, 0.05493298, 0.00077781, 1.03080678, 0.01466111, 0.09823903 } },
    Tuple { covariate: 'Stage 2 pressure ulcer',                  values: { 0.08646937, 0.10737981, 0.00447563, 0.01929851, 0.06235403, 0.00915059, 0.02773974, 0.13809887, 0.01576208, -0.04068443, 0.07419515 } },
    Tuple { covariate: 'Stage 3, 4 or unstageable pressure ulcer', values: { -0.03940317, -0.07127315, -0.02580619, -0.10125333, -0.1856573, 0.03620557, -0.01265979, 0.1026904, 0.03165003, -0.04359054, 0.01904296 } },
    Tuple { covariate: 'Cognition moderately impaired',           values: { -0.03707388, -0.10804163, -0.01085138, 0.07846584, -0.12479063, -0.00313155, -0.01439943, -0.00748603, -0.22021023, -0.07755053, -0.08687937 } },
    Tuple { covariate: 'Cognition severely impaired',             values: { -0.0735701, -0.24796796, -0.01093996, 0.04519154, -0.09306534, 0.02887303, 0.04373831, 0.04023892, -0.34361997, 0.01494917, -0.18237485 } },
    Tuple { covariate: 'Communication impaired',                  values: { -0.20899376, -0.02874638, 0.02897535, 0.03820165, -0.075015, 0.00725256, 0.05980493, 0.1018064, 0.06828083, -0.28089173, 0.02880973 } },
    Tuple { covariate: 'Communication mildly impaired',           values: { -0.08200629, -0.02323327, 0.07174633, -0.02244226, -0.02191061, 0.10518808, -0.01960061, 0.00431661, -0.0259028, -0.16136404, 0.01354683 } },
    Tuple { covariate: 'Bladder incontinent',                     values: { -0.09977216, 0.0888875, -0.14745302, -0.03489904, 0.0765213, -0.00410698, 0.03414911, -0.00163674, -0.02767159, 0.06805224, 0.04914533 } },
    Tuple { covariate: 'Urinary catheter',                        values: { -0.05866507, 0.13045835, -0.26358729, -0.11026872, 0.18743081, 0.0007862, 0.04139716, -0.05144879, -0.22628394, 0.17831133, 0.09432674 } },
    Tuple { covariate: 'Bowel always incontinent',                values: { 0.10079927, 0.1183001, -0.16453495, 0.02955097, 0.00159829, 0.04389502, -0.00172447, 0.16632948, -0.22003693, 0.12346411, 0.03376185 } },
    Tuple { covariate: 'Bowel sometimes incontinent',             values: { 0.02876607, 0.0071753, -0.08178014, -0.06700968, -0.07741473, 0.00844512, 0.03707655, 0.05437789, 0.04523532, -0.03401319, -0.00119139 } },
    Tuple { covariate: 'Falls',                                   values: { 0.03169636, 0.02517396, 0.02286429, 0.02873844, 0.01644404, -0.05781646, 0.04226229, 0.02073228, 0.10693585, -0.18043481, 0.02897503 } },
    Tuple { covariate: 'Altered diet',                            values: { -0.31476856, -0.05321631, -0.02884402, -0.04802179, -0.0420698, -0.00078157, 0.01856592, 0.00869154, -0.02133391, -0.01967977, -0.00130825 } },
    Tuple { covariate: 'Tube or intravenous feeding',             values: { -0.53753533, 0.03260328, 0.02345509, 0.07811388, 0.09276287, -0.15927231, 0.05021314, -0.66808799, 0.43115942, 0.07832159, 0.03143196 } },
    Tuple { covariate: 'High BMI',                                values: { 0.14581463, -0.29997311, -0.36205198, -0.0105263, 0.18280838, 0.22701867, 0.05595656, -0.02136902, 0.29140536, 0.13149184, -0.02811133 } },
    Tuple { covariate: 'Low BMI',                                 values: { 0.02063053, -0.16345783, 0.0906878, 0.00210903, 0.04465762, -0.00004025, 0.02323726, -0.26570101, -0.06171781, -0.13224397, -0.03364521 } },
    Tuple { covariate: 'HCC 2',                                   values: { -0.10092117, 0.01161212, -0.03453077, -0.01667386, 0.03523984, 0.00959961, 0.00947578, -0.03397486, 1.13210703, -0.0226965, 0.47960823 } },
    Tuple { covariate: 'HCC 6',                                   values: { 0.03297147, 0.18615492, 0.06097462, -0.08533929, -0.25283105, 0.05681734, 0.33253134, -0.06876771, -0.08319627, 0.02053321, -0.15927202 } },
    Tuple { covariate: 'HCC 8',                                   values: { -0.11260172, 0.00230229, -0.05268935, 0.04692269, -0.14310425, -0.02526282, 0.02944617, 0.11026899, 0.02887838, -0.00990681, -0.26706288 } },
    Tuple { covariate: 'HCC 9',                                   values: { -0.07007771, -0.06772169, 0.02328454, 0.0580992, -0.06702951, -0.01178136, 0.02968969, 0.09692771, 0.14691751, -0.05534898, 0.08084181 } },
    Tuple { covariate: 'HCC 10',                                  values: { -0.00126208, 0.07260646, -0.01303276, 0.01414337, -0.11205545, -0.01849068, 0.00996792, -0.0028995, -0.22587265, -0.02247529, 0.03672839 } },
    Tuple { covariate: 'HCC 18',                                  values: { -0.01983968, 0.06507345, -0.03072655, 0.01799693, -0.02622118, -0.05868987, 0.04145128, -0.01748121, 0.17138251, -0.07060483, -0.01290097 } },
    Tuple { covariate: 'HCC 19',                                  values: { 0.01834021, -0.04925528, -0.01909015, 0.0857384, 0.07727591, -0.05491201, 0.05072285, 0.0077024, 0.08361736, 0.03392137, -0.00470957 } },
    Tuple { covariate: 'HCC 23',                                  values: { 0.03497958, -0.01841723, -0.06817972, 0.05732274, 0.25279508, -0.02845285, 0.04216275, -0.19134437, 0.10047705, -0.00320118, 0.2062614 } },
    Tuple { covariate: 'HCC 33',                                  values: { 0.01703853, 0.01885307, -0.10205718, 0.05172703, 0.08060206, 0.00125305, 0.0409735, 0.01567721, -0.05298905, -0.01168881, 0.2509874 } },
    Tuple { covariate: 'HCC 39',                                  values: { 0.1759456, 0.07534636, 0.01965105, 0.00292364, -0.23107927, -0.00269026, 0.0650685, -0.0316877, 0.81453479, -0.04911944, -0.30061659 } },
    Tuple { covariate: 'HCC 46',                                  values: { 0.34272433, 0.18463651, 0.02629258, 0.07508573, -0.01207106, 0.04396399, 0.09721805, 0.06477683, 0.26127268, 0.10042093, 0.69459836 } },
    Tuple { covariate: 'HCC 51',                                  values: { -0.21855298, 0.20136986, 0.01059895, -0.00911745, 0.09829508, -0.00882669, -0.01365655, -0.08393097, -0.11099571, 0.00637078, 0.11380524 } },
    Tuple { covariate: 'HCC 52',                                  values: { -0.00799358, -0.07249631, -0.00199776, 0.00460697, 0.12917338, 0.02214089, -0.03113664, -0.01317741, 0.25800353, -0.05133326, 0.04560427 } },
    Tuple { covariate: 'HCC 57',                                  values: { 0.03387579, -0.16128861, 0.01554229, 0.13451519, -0.02130384, -0.0196222, 0.08117308, 0.23241725, 0.0340512, -0.01525087, -0.11423014 } },
    Tuple { covariate: 'HCC 58',                                  values: { 0.00792798, 0.14362425, -0.0985374, -0.04336888, -0.81658513, -1.63591374, 1.70225845, 0.16275371, 1.13752435, 0.59261147, 0.00441057 } },
    Tuple { covariate: 'HCC 59',                                  values: { -0.01896561, -0.08767502, 0.08144513, 0.19352783, 0.169882, -0.01158609, -0.02048179, -0.0656606, 0.09772185, 0.2930671, -0.06371036 } },
    Tuple { covariate: 'HCC 60',                                  values: { -0.16802649, 1.11490144, -0.19379018, -0.02207993, -1.97933508, 2.16685738, -3.20384409, 0.10301089, 0.38737735, -0.08607263, -0.02425879 } },
    Tuple { covariate: 'HCC 70',                                  values: { -0.42613206, -0.34042489, -0.01551235, -0.01074972, -0.71866872, -0.12540785, -0.3914008, -0.58549927, 0.13779115, -0.07886604, -0.49323352 } },
    Tuple { covariate: 'HCC 71',                                  values: { -0.99694748, 0.24789219, 0.04505908, 0.02751217, -0.11593877, -0.21956346, 0.43906901, 0.08662443, 4.09105198, -0.15089024, 0.12281614 } },
    Tuple { covariate: 'HCC 72',                                  values: { 0.23153649, 0.01226545, -0.08981947, -0.00137358, 0.04557832, -0.00954406, 0.12770841, -0.0667635, -0.51131011, -0.03275967, 0.49545866 } },
    Tuple { covariate: 'HCC 73',                                  values: { -1.44292467, -2.01698549, -1.83667661, 0.10231777, -1.85058031, -0.65419606, 0.95045512, -0.19806276, 3.14867687, 1.36529611, -0.714399 } },
    Tuple { covariate: 'HCC 74',                                  values: { -0.3872543, -0.04266912, -0.139817, -0.081927, 0.02649888, -2.14591924, -0.37609967, 0.06544957, -0.04811197, -0.05784781, -0.70319423 } },
    Tuple { covariate: 'HCC 76',                                  values: { 0.21180345, 0.3064944, -0.99746024, -0.18162436, -0.00296374, 2.42113881, -1.68669557, 1.29465885, -1.03440838, 0.58225533, 3.05806231 } },
    Tuple { covariate: 'HCC 77',                                  values: { 0.00825932, 0.07184983, -0.05865954, -0.0207024, 0.21829388, -0.01329565, -0.00941532, -0.21715749, -0.10408497, -0.12205884, 0.16658213 } },
    Tuple { covariate: 'HCC 78',                                  values: { -0.28258786, -0.16454125, -0.05519899, -0.04389877, 0.03128309, -0.01480966, -0.07933048, -0.24299574, -0.1654656, 0.15130943, -0.25867155 } },
    Tuple { covariate: 'HCC 79',                                  values: { -0.05716042, -0.16573473, 0.03523102, -0.00520731, 0.17382992, 0.01003056, -0.03906734, 0.14127636, -0.07613097, 0.16634361, -0.21456122 } },
    Tuple { covariate: 'HCC 88',                                  values: { -0.53722404, -0.19384232, -0.04191871, 0.02848843, -0.06822971, 0.21176698, 0.19423658, 0.03190742, 0.93400935, 0.04950336, 0.25867509 } },
    Tuple { covariate: 'HCC 99, 100, 103',                        values: { -0.21217804, 0.06941524, -0.02162251, -0.06741685, 0.10451201, 0.02263643, -0.06363904, -0.30334893, 0.07812556, 0.38198533, 0.06229488 } },
    Tuple { covariate: 'HCC 106',                                 values: { 0.02163422, -0.12570784, -0.04903107, 0.22503158, 0.48822176, 0.33268808, 0.21739012, -0.08885633, -0.50384312, -0.04209173, -0.40069546 } },
    Tuple { covariate: 'HCC 114',                                 values: { -0.19914036, -0.06772994, 0.00546154, -0.12961434, 0.01103894, -0.05138205, -0.02607643, 0.01448643, 0.039067, 0.02517239, 0.05650186 } },
    Tuple { covariate: 'HCC 115',                                 values: { -0.67419235, -0.08184615, 0.01086876, -0.04706518, 0.25988895, 0.08247392, 0.13269819, 0.01015199, -0.21015396, -0.01850728, 0.19506128 } },
    Tuple { covariate: 'HCC 122',                                 values: { -0.40537234, -0.87530699, 0.00920565, -0.09518785, -0.39529134, -2.00460025, -0.88498138, -0.40926687, 0.18889678, 0.16512106, -0.44659707 } },
    Tuple { covariate: 'HCC 134, 136',                            values: { -0.03207367, -0.00684906, -0.1191829, 0.15816408, -0.1649061, -0.05971349, -0.0084595, -0.04812261, -0.14143204, -0.01270366, 0.15248313 } },
    Tuple { covariate: 'HCC 135',                                 values: { 0.05749478, 0.042779, -0.04091673, 0.04131437, 0.01851184, 0.05944463, 0.02189163, -0.03636735, 0.02454478, -0.06887592, -0.06377431 } },
    Tuple { covariate: 'HCC 137',                                 values: { -0.13773986, 0.03430312, -0.02417025, -0.00505581, 0.24388357, -0.01662748, 0.01301763, -0.02974833, 0.63826125, -0.00152868, 0.58852098 } },
    Tuple { covariate: 'HCC 138',                                 values: { -0.02419314, -0.09184363, -0.01423686, -0.00585415, 0.03543953, -0.00771136, 0.02469021, 0.00092414, -0.19170645, 0.00287019, 0.09360737 } },
    Tuple { covariate: 'HCC 161',                                 values: { -0.11368848, 0.0560095, -0.00610475, -0.08557625, 0.04641124, -0.06048572, 0.0903862, -0.14559688, 0.09771057, 0.02398106, -0.21217262 } },
    Tuple { covariate: 'HCC 162',                                 values: { -0.47954536, -0.55234194, 0.69797237, 1.0968749, -1.23417193, -3.39191032, -3.39502197, 4.36730474, 21.14508012, -5.04045023, 6.52963052 } },
    Tuple { covariate: 'HCC 167',                                 values: { 0.00468558, -0.14755783, -0.00298349, 0.03483516, 0.07454551, 0.01108131, 0.10367925, 0.25242834, 0.1373017, 0.07518317, 0.55249953 } },
    Tuple { covariate: 'HCC 170',                                 values: { -1.14651447, -0.37647116, -0.04370548, 0.11362806, 0.03108387, 0.22672531, -0.60734245, -0.11189481, -0.21455462, 0.02376751, -1.16317729 } },
    Tuple { covariate: 'HCC 173',                                 values: { -0.0427419, 0.00862704, -1.04704858, 1.82336879, -1.17479479, -3.14242748, 0.13401992, 3.26318663, -2.12870821, -0.47079557, 1.31436974 } },
    Tuple { covariate: 'HCC 176',                                 values: { -2.7025989, -1.90660497, -2.52038427, -2.11947489, -2.46567267, -7.06676739, 0.80893017, 0.41829536, 1.06745296, 0.6293922, 3.50625695 } },
    Tuple { covariate: 'HCC 186',                                 values: { -0.02486453, -0.02276306, -0.03261646, 0.09907463, -0.10781521, 0.07590151, 0.00627664, 0.03459935, 0.47535003, 0.01989862, 0.04633249 } },
    Tuple { covariate: 'HCC 189',                                 values: { 0.03937376, -0.15791861, 0.00084389, -0.09060162, 0.13449694, -0.10873803, 0.14213651, -0.13148979, 0.66906492, -0.13691688, -0.43663949 } },
    Tuple { covariate: 'Uses wheelchair',                         values: { -0.00195514, 0.16279868, 0.06214802, 0.16845212, 0.70794184, -0.31157977, 0.29420431, 0.21739335, 0.0, 0.0, 0.0 } },
    Tuple { covariate: 'GG0130A level',                           values: { 0.0, 0.54264851, 0.07877854, 0.02386555, -0.02373325, 0.02048809, 0.06899884, 0.25262762, -0.22537078, 0.02490026, 0.00566814 } },
    Tuple { covariate: 'GG0130A not attempted',                   values: { 0.0, 2.17968325, 0.36833693, -0.00894375, -0.33286936, 0.47002879, -0.10737831, 2.27588596, -1.89002528, 0.02173224, -0.22456874 } },
    Tuple { covariate: 'GG0130B level',                           values: { 0.52377342, 0.0, 0.06789469, 0.04369179, 0.0654807, 0.08903947, 0.08620442, 0.03002972, 0.02992196, 0.07559254, 0.10883614 } },
    Tuple { covariate: 'GG0130B not attempted',                   values: { 2.13659863, 0.0, 0.17637038, 0.63571039, 0.68677532, 2.72771493, 0.94420379, -1.02212518, 0.45095092, -0.14303614, 1.29787638 } },
    Tuple { covariate: 'GG0130C level',                           values: { 0.10116213, 0.09993287, 0.0, -0.01505621, 0.01191916, 0.01050844, -0.01250451, 0.17765511, -0.0651506, -0.06851496, 0.00552693 } },
    Tuple { covariate: 'GG0130C not attempted',                   values: { -0.37985357, 0.68103205, 0.0, -0.81976409, -0.51180126, -3.78573468, -0.45401166, 0.82430414, -0.41770521, 0.17764722, -0.21067165 } },
    Tuple { covariate: 'GG0130E level',                           values: { 0.07484662, 0.15682309, 0.2898706, 0.03715729, 0.0518915, 0.02137541, 0.08476124, 0.19586047, 0.06715246, 0.02722874, 0.03029773 } },
    Tuple { covariate: 'GG0130E not attempted',                   values: { -0.31423411, 0.32207896, 1.13771342, -0.09527945, 0.53411533, 0.10542907, 0.94019072, 0.91238212, 0.88671118, 0.36216233, -0.00405089 } },
    Tuple { covariate: 'GG0130F level',                           values: { 0.17402719, 0.21237312, 0.00883556, 0.0422112, 0.02416057, -0.07529879, 0.02471867, -0.07058014, 0.04583134, 0.03954477, 0.0231782 } },
    Tuple { covariate: 'GG0130F not attempted',                   values: { 0.52356647, 0.14369921, -0.99865389, 0.24971334, 0.32505517, -2.71252779, -3.21614955, -0.89111894, 6.85148928, -2.01180124, -0.42129601 } },
    Tuple { covariate: 'GG0130G level',                           values: { 0.0363355, 0.10340882, 0.34866978, 0.00188374, 0.01937711, 0.05538341, 0.07090379, 0.18671214, -0.03803463, 0.06185733, -0.03244248 } },
    Tuple { covariate: 'GG0130G not attempted',                   values: { 1.04463157, 0.81764793, 2.22264843, -0.21187261, -0.33716953, 0.50259699, 0.06913564, 1.00535447, -4.77383834, 2.34538658, -0.93711247 } },
    Tuple { covariate: 'GG0130H level',                           values: { 0.06786421, 0.04818403, -0.01123959, 0.01461721, 0.0161012, 0.02386499, -0.00151074, -0.11205304, -0.01104757, 0.01256339, 0.00042328 } },
    Tuple { covariate: 'GG0130H not attempted',                   values: { 1.0680147, -0.05521825, 0.21320027, 0.0799627, 0.19859596, 1.26280775, 1.21747311, 1.55147035, -0.56295466, -0.33797557, 0.31210841 } },
    Tuple { covariate: 'GG0170A level',                           values: { 0.00830172, -0.05251647, -0.0060003, 0.0, 0.21586282, 0.0129132, -0.02744932, -0.01626462, 0.04262305, -0.08454101, 0.0343383 } },
    Tuple { covariate: 'GG0170A not attempted',                   values: { -0.03766372, -0.38063796, 0.01861084, 0.0, 0.67971727, -0.39936649, -0.52392837, -0.21073773, 0.68114436, 0.24884407, -0.01226403 } },
    Tuple { covariate: 'GG0170B level',                           values: { -0.04811614, -0.00811283, -0.02524678, 0.4519874, 0.8492928, 0.11283978, 0.12511457, -0.02898127, -0.0293307, -0.05464, 0.01338097 } },
    Tuple { covariate: 'GG0170B not attempted',                   values: { 0.11317136, -0.53887471, -0.44139687, 1.50810819, 2.77090846, -0.84622291, 0.93744096, -1.81902649, -1.26882259, 1.53149851, 2.654937 } },
    Tuple { covariate: 'GG0170C level',                           values: { 0.02204288, -0.037283, 0.00958196, 0.46286322, 0.0, 0.13843709, 0.18727904, -0.03023013, -0.13088223, 0.01362371, 0.00867062 } },
    Tuple { covariate: 'GG0170C not attempted',                   values: { 0.03839702, 0.31096278, 0.65241117, 1.16792144, 0.0, 1.50229233, -0.40803219, 1.27938873, -0.1947767, -1.48865338, -2.22315456 } },
    Tuple { covariate: 'GG0170D level',                           values: { -0.00249228, 0.05618786, 0.06386121, 0.01853597, 0.15679011, 0.0, 0.78080686, 0.06088931, 0.17329025, 0.05664326, 0.0440997 } },
    Tuple { covariate: 'GG0170D not attempted',                   values: { 0.00080994, 0.43560775, 0.11566338, -0.00998989, 0.27893588, 0.0, 1.74747904, -0.3792116, 13.31070026, 1.1939267, 0.26252599 } },
    Tuple { covariate: 'GG0170E level',                           values: { 0.01050475, -0.01617797, -0.02741836, 0.01169857, 0.0410012, 0.86421177, 0.0, 0.4091233, 0.23229847, 0.3820546, 0.06585859 } },
    Tuple { covariate: 'GG0170E not attempted',                   values: { -0.75204759, -0.1246393, -0.16065313, -0.45687614, -1.15251395, 4.25875278, 0.0, 2.01348615, 0.85361654, 3.35186211, 0.08568154 } },
    Tuple { covariate: 'GG0170F level',                           values: { 0.02863496, 0.09147367, 0.50104167, -0.00485266, -0.00821346, 0.09625309, 0.48181905, 0.0, 0.11783566, 0.08534698, -0.01162208 } },
    Tuple { covariate: 'GG0170F not attempted',                   values: { 0.25607196, -0.03870916, 1.04342655, 0.38087649, 0.15790318, 0.35004399, 0.67268662, 0.0, 0.36800406, -0.18329256, -0.01544226 } },
    Tuple { covariate: 'GG0170G level',                           values: { 0.01185217, 0.00983732, 0.04082826, 0.03442763, 0.05449856, 0.06720269, 0.31953927, 0.02135272, 0.2545444, 0.10842559, -0.05582589 } },
    Tuple { covariate: 'GG0170G not attempted',                   values: { 0.0454037, -0.00702934, 0.09782097, 0.07953559, 0.20948992, 0.27609084, 0.72480412, 0.07852804, 1.06446802, 0.20831046, -0.31168424 } },
    Tuple { covariate: 'GG0170I level',                           values: { 0.03313502, 0.01315887, -0.00964828, 0.05317636, 0.03209688, 0.1914837, 0.15116731, 0.07052541, 0.0, 0.0, 0.0 } },
    Tuple { covariate: 'GG0170I not attempted',                   values: { -0.25320895, 1.41963422, -1.18104823, 1.25841243, -0.08950769, 0.60529041, -0.3092889, 16.03212984, 0.0, 0.0, 0.0 } },
    Tuple { covariate: 'GG0170J level',                           values: { -0.0641749, -0.05137581, -0.00360681, -0.01550972, -0.12882331, 0.12994321, 0.15941896, -0.0663636, 0.0, 0.0, 0.0 } },
    Tuple { covariate: 'GG0170J not attempted',                   values: { -0.14103945, -0.06262202, -0.05401255, 0.01299908, -0.51540153, 0.6715014, 0.83069103, -0.46907871, 0.0, 0.0, 0.0 } },
    Tuple { covariate: 'GG0170J skipped',                         values: { 0.90152146, -0.81189911, 1.30113945, -0.98442657, -0.26253323, 1.22364282, 1.59357178, -16.18311057, 0.0, 0.0, 0.0 } },
    Tuple { covariate: 'GG0170K level',                           values: { 0.0857684, 0.07883847, 0.01144888, 0.05364353, 0.06335001, 0.02092577, -0.04037691, 0.1343275, 0.67856932, 0.0, 0.0 } },
    Tuple { covariate: 'GG0170K not attempted',                   values: { 0.41647775, 0.42928072, 0.06152312, 0.24995525, 0.30095708, 0.19174809, -0.00730971, 0.4738127, 2.74015705, 0.0, 0.0 } },
    Tuple { covariate: 'GG0170L level',                           values: { 0.03307208, 0.06115117, 0.02454114, -0.0213552, 0.04049619, 0.07228123, -0.03908366, -0.00173527, 0.32041169, 0.46077267, 0.0 } },
    Tuple { covariate: 'GG0170L not attempted',                   values: { 0.08678592, 0.16477552, 0.09530172, -0.13472467, 0.22300795, 0.43158409, 0.04905495, 0.05446462, 1.11932992, 1.47665572, 0.0 } },
    Tuple { covariate: 'GG0170M level',                           values: { -0.02000932, -0.02518754, 0.01245237, 0.02157234, 0.02652793, -0.00853972, -0.11622586, 0.03121746, 0.18335764, 0.1584953, 0.06589589 } },
    Tuple { covariate: 'GG0170M not attempted',                   values: { -1.17938624, 4.19441163, -2.01733551, 6.81705703, 5.59489611, -5.21725382, -5.39170124, 9.34609622, 10.29899013, 2.11542847, 0.0 } },
    Tuple { covariate: 'GG0170N level',                           values: { -0.02308311, 0.01357092, -0.00718875, -0.02416362, 0.00229853, -0.00467769, -0.13184292, 0.12459627, 0.010134, 0.1674393, 0.04231887 } },
    Tuple { covariate: 'GG0170N not attempted',                   values: { 1.97289389, 3.59821138, -1.51959821, 4.37220552, 3.99051216, 1.23951952, 1.0032634, 10.31276791, 0.0, 0.0, 0.0 } },
    Tuple { covariate: 'GG0170N skipped',                         values: { 3.08068213, -0.62863569, 0.55722679, -2.35193428, -1.43477451, 6.35798228, 6.22428456, 1.05650456, -9.61475935, -1.66163938, 0.33122241 } },
    Tuple { covariate: 'GG0170O level',                           values: { -0.01634905, 0.02777831, 0.0401639, 0.05032271, 0.04932176, 0.15189711, 0.19037914, -0.05845136, -0.15314262, 0.20896132, -0.06291343 } },
    Tuple { covariate: 'GG0170O not attempted',                   values: { -0.14976155, 0.12308542, 0.10805839, 0.02190748, 0.16584903, 0.57249364, 1.15955059, -0.47177165, -0.73595019, 0.52632196, -0.10130647 } },
    Tuple { covariate: 'GG0170O skipped',                         values: { 0.0, 0.0, 0.0, 0.0, 0.0, -0.70903647, 0.0, 0.0, 0.0, 0.0, 0.0 } },
    Tuple { covariate: 'GG0170P level',                           values: { 0.04398695, 0.08597016, 0.01141329, 0.02945319, 0.00013717, 0.12783783, -0.02444451, -0.08419113, -0.04155051, -0.0849643, 0.02068309 } },
    Tuple { covariate: 'GG0170P not attempted',                   values: { 0.09746566, 0.22269607, -0.00049562, 0.09274466, -0.00564945, 0.33952954, 0.08145308, 0.30566171, -0.46781531, 0.24278772, -0.01869006 } },
    Tuple { covariate: 'GG0170R level',                           values: { 0.02111371, 0.02897044, 0.01627058, 0.11714255, -0.01018281, -0.01901866, 0.04130752, -0.00278796, 0.0, 0.0, 0.0 } },
    Tuple { covariate: 'GG0170R not attempted',                   values: { 0.31804498, -0.0746923, 0.03909904, 0.45641237, 0.1243637, 0.29994972, 0.23412277, -0.32104911, 0.0, 0.0, 0.0 } },
    Tuple { covariate: 'GG0170R skipped',                         values: { 0.02923159, -0.09264782, -0.01164601, 0.20619325, 0.10145243, -0.22204093, 0.37439582, 0.26702293, 0.0, 0.0, 0.0 } },
    Tuple { covariate: 'GG0170S level',                           values: { -0.0041108, 0.01818336, 0.00782516, -0.05486023, 0.02471921, -0.05684249, -0.03030159, -0.05349112, 0.0, 0.0, 1.10054597 } },
    Tuple { covariate: 'GG0170S not attempted',                   values: { -0.09054846, -0.20347032, -0.03938993, -0.1488884, 0.11695108, -0.37586596, -0.12453927, 0.54411086, 0.0, 0.0, 3.63284937 } } }

// Update ID 4 of the published IRF imputation models for discharge items.
define "Discharge Estimates From October 2026":
  { Tuple { covariate: 'Threshold 1',                             values: { 1.1399, 2.9111, 3.1761, 2.1389, 2.7835, 3.131, 5.1457, 2.6912, 5.96, 4.3431, 2.9402 } },
    Tuple { covariate: 'Threshold 2',                             values: { 1.7999, 3.7373, 4.3594, 3.6653, 4.73, 4.2805, 6.1405, 3.5619, 6.2343, 4.4555, 3.5697 } },
    Tuple { covariate: 'Threshold 3',                             values: { 2.525, 4.7303, 5.6072, 5.3213, 6.9562, 6.1857, 8.1254, 5.2114, 7.8722, 5.4486, 4.6209 } },
    Tuple { covariate: 'Threshold 4',                             values: { 3.7354, 6.1613, 6.9627, 6.7581, 8.9376, 8.7134, 11.3192, 7.9691, 11.7742, 9.4719, 6.3935 } },
    Tuple { covariate: 'Threshold 5',                             values: { 5.2041, 7.2258, 7.223, 6.8928, 9.1344, 8.9366, 11.6509, 8.2105, 11.9815, 9.6067, 6.5773 } },
    Tuple { covariate: 'Age under 35',                            values: { -0.1265, -0.0851, 0.0276, 0.131, 0.1461, -0.176, 0.3412, 0.1255, -0.2649, -0.0444, -0.0332 } },
    Tuple { covariate: 'Age 35 to 44',                            values: { -0.0502, -0.1326, 0.0324, 0.0727, 0.0546, -0.1147, 0.2508, 0.0347, -0.1391, 0.4064, 0.0067 } },
    Tuple { covariate: 'Age 45 to 54',                            values: { -0.029, -0.0679, 0.0149, 0.0256, 0.0818, -0.0747, 0.1603, 0.0676, -0.0974, 0.4801, -0.0246 } },
    Tuple { covariate: 'Age 55 to 64',                            values: { -0.0374, -0.0382, 0.0143, 0.0056, 0.0186, -0.0264, 0.0805, 0.0252, -0.0446, -0.0591, 0.0203 } },
    Tuple { covariate: 'Age 75 to 84',                            values: { -0.0102, 0.0015, -0.0124, -0.013, 0.0156, -0.0072, -0.0396, -0.0304, 0.0153, -0.0817, -0.0012 } },
    Tuple { covariate: 'Age 85 to 90',                            values: { -0.0623, -0.0141, 0.0124, -0.0107, 0.0194, -0.0254, -0.0449, -0.0437, 0.0294, -0.0145, -0.0172 } },
    Tuple { covariate: 'Age over 90',                             values: { -0.1418, -0.0132, 0.0121, 0.025, 0.0559, -0.0246, -0.0489, -0.0283, 0.0643, -0.4033, -0.0297 } },
    Tuple { covariate: 'Stroke',                                  values: { -0.4478, -0.1282, -0.137, 0.2609, -0.0173, 0.0431, -0.187, -0.1624, -0.2346, 0.6486, -0.1225 } },
    Tuple { covariate: 'Non-traumatic brain dysfunction',         values: { -0.2825, -0.1651, -0.1166, 0.2924, -0.0103, -0.006, -0.1434, -0.1348, -0.1004, 0.8638, -0.0831 } },
    Tuple { covariate: 'Traumatic brain dysfunction',             values: { -0.2874, -0.1671, -0.0963, 0.292, -0.0422, -0.0423, -0.1097, -0.1108, -0.1179, 0.9026, -0.1134 } },
    Tuple { covariate: 'Non-traumatic spinal cord dysfunction',   values: { -0.2662, 0.0666, -0.2872, 0.3967, -0.0954, -0.1963, 0.0475, -0.0916, -0.255, 0.9437, -0.0137 } },
    Tuple { covariate: 'Traumatic spinal cord dysfunction',       values: { -0.5139, -0.0234, -0.2652, 0.4061, -0.2713, -0.1814, 0.1075, -0.0564, -0.2049, 0.8726, 0.0206 } },
    Tuple { covariate: 'Progressive neurological',                values: { -0.4227, -0.0315, -0.1564, 0.1933, -0.0313, -0.074, -0.1529, -0.108, -0.099, 1.0276, -0.0096 } },
    Tuple { covariate: 'Other neurological',                      values: { -0.1861, 0.0198, -0.1432, 0.3449, -0.048, -0.076, -0.092, -0.1257, -0.0722, 0.7365, 0.0651 } },
    Tuple { covariate: 'Fractures and multiple trauma',           values: { -0.168, -0.0508, -0.0398, 0.0219, -0.0006, 0.0451, -0.0256, -0.0518, -0.0234, 0.818, -0.008 } },
    Tuple { covariate: 'Amputation',                              values: { -0.144, -0.1877, -0.2259, 0.4095, -0.005, -0.6748, 0.4262, 0.0386, -0.1915, 0.1345, 0.0842 } },
    Tuple { covariate: 'Other orthopedic',                        values: { -0.1662, 0.0632, -0.1034, 0.16, -0.0228, -0.0361, -0.011, -0.0146, 0.0074, 1.1052, -0.0066 } },
    Tuple { covariate: 'Debility and cardiorespiratory',          values: { -0.2166, -0.0771, -0.1381, 0.2886, -0.0616, -0.0429, -0.0822, -0.0528, -0.0591, 0.9058, 0.0184 } },
    Tuple { covariate: 'Medically complex',                       values: { -0.2278, -0.093, -0.1071, 0.3031, 0.0503, -0.0348, -0.0725, -0.008, -0.0325, 0.3396, -0.0315 } },
    Tuple { covariate: 'Prior surgery',                           values: { 0.0263, 0.0001, -0.0166, -0.0009, -0.0125, -0.0124, 0.0078, 0.0064, 0.0219, -0.0171, -0.0412 } },
    Tuple { covariate: 'Self-care before: dependent',             values: { -0.0319, -0.0322, 0.0067, -0.055, -0.1141, 0.0111, -0.1794, -0.0133, 0.1432, 0.1697, 0.0325 } },
    Tuple { covariate: 'Self-care before: some help',             values: { -0.0758, 0.0429, -0.0435, 0.017, -0.0241, -0.0076, 0.0117, 0.0267, 0.0549, -0.0564, 0.0342 } },
    Tuple { covariate: 'Walking indoors before: dependent',       values: { 0.0749, 0.0514, -0.0091, -0.0092, 0.0151, -0.1024, -0.004, -0.0853, -0.1865, 0.8575, 0.0175 } },
    Tuple { covariate: 'Walking indoors before: some help',       values: { -0.0008, 0.0227, -0.0095, 0.0099, -0.0079, 0.003, -0.0335, -0.0031, -0.0263, 0.0897, -0.0186 } },
    Tuple { covariate: 'Stairs before: dependent',                values: { 0.008, 0.0712, 0.0376, 0.0214, -0.0033, -0.0209, 0.0246, -0.0353, 0.0296, -0.3754, 0.0302 } },
    Tuple { covariate: 'Stairs before: some help',                values: { -0.0274, 0.0244, 0.0046, 0.0052, 0.0006, 0.0077, -0.0043, -0.0228, 0.0213, -0.1083, 0.0071 } },
    Tuple { covariate: 'Cognition before: dependent',             values: { -0.0534, -0.0415, 0.0011, 0.0091, -0.0156, 0.0652, -0.0288, 0.0446, 0.0056, -0.4235, -0.0517 } },
    Tuple { covariate: 'Used walker',                             values: { 0.047, 0.0602, -0.0045, 0.0045, 0.0184, 0.0045, -0.037, -0.0269, 0.0563, 0.0292, 0.0578 } },
    Tuple { covariate: 'Used wheelchair or scooter',              values: { 0.0412, 0.1045, 0.0086, -0.0041, 0.0008, -0.0091, 0.0705, 0.0013, -0.0256, -0.0547, 0.1318 } },
    Tuple { covariate: 'Used mechanical lift',                    values: { 0.05, 0.1264, 0.0171, -0.0149, -0.0243, -0.0359, -0.1279, -0.1134, 0.0907, -0.0443, 0.0483 } },
    Tuple { covariate: 'Used orthotics or prosthetics',           values: { 0.0173, 0.082, 0.0228, -0.0313, 0.0211, -0.1106, 0.079, 0.0246, -0.0668, 0.4031, -0.0201 } },
    Tuple { covariate: 'Stage 2 pressure ulcer',                  values: { 0.026, 0.0484, -0.0334, -0.0251, 0.0016, -0.0545, -0.0105, -0.0276, 0.0223, 0.015, 0.0222 } },
    Tuple { covariate: 'Stage 3, 4 or unstageable pressure ulcer', values: { 0.0147, 0.0843, -0.0324, 0.0195, 0.0162, -0.036, -0.0375, -0.0399, 0.0148, 0.1016, 0.0355 } },
    Tuple { covariate: 'Cognition moderately impaired',           values: { -0.0439, -0.1044, 0.008, 0.0109, -0.013, 0.0204, -0.0534, -0.0441, -0.0149, -0.0342, -0.068 } },
    Tuple { covariate: 'Cognition severely impaired',             values: { -0.1444, -0.2868, 0.0058, -0.0117, 0.0053, 0.0327, -0.0262, 0.0014, -0.0128, -0.1287, -0.1047 } },
    Tuple { covariate: 'Communication impaired',                  values: { -0.1712, -0.0842, 0.0123, -0.0029, -0.0199, 0.0585, -0.0357, -0.0051, 0.0127, -0.1054, -0.0112 } },
    Tuple { covariate: 'Communication mildly impaired',           values: { -0.0683, 0.0101, 0.0239, 0.022, -0.0105, 0.0289, -0.0468, -0.0545, -0.0311, -0.0815, 0.0117 } },
    Tuple { covariate: 'Bladder incontinent',                     values: { -0.0301, 0.0535, -0.1717, 0.0162, -0.026, 0.0007, -0.0272, -0.04, 0.0116, -0.1077, 0.0324 } },
    Tuple { covariate: 'Urinary catheter',                        values: { 0.0139, 0.0882, -0.2736, 0.0237, -0.0326, -0.0099, -0.0171, 0.0006, -0.0318, -0.0925, 0.0444 } },
    Tuple { covariate: 'Bowel always incontinent',                values: { 0.0036, 0.0836, -0.2321, 0.0344, -0.0312, -0.0252, -0.0196, -0.0312, 0.0009, 0.1074, 0.0193 } },
    Tuple { covariate: 'Bowel sometimes incontinent',             values: { -0.0214, 0.0473, -0.0975, 0.0151, -0.0032, -0.0302, 0.0043, -0.009, 0.0057, -0.0448, 0.0125 } },
    Tuple { covariate: 'Falls',                                   values: { 0.006, 0.0063, 0.0187, 0.0001, -0.0066, 0.0061, -0.0432, -0.0273, -0.0036, -0.0628, 0.012 } },
    Tuple { covariate: 'Altered diet',                            values: { -0.2956, 0.0264, -0.0198, -0.0033, -0.0213, 0.0108, -0.025, -0.0017, -0.0315, -0.0049, 0.0038 } },
    Tuple { covariate: 'Tube or intravenous feeding',             values: { -0.62, 0.1097, -0.0027, 0.0043, -0.0191, -0.01, -0.0147, -0.0255, -0.0388, 0.8027, 0.0205 } },
    Tuple { covariate: 'High BMI',                                values: { 0.3757, 0.1832, -0.3707, -0.1091, 0.098, 0.2083, 0.0804, 0.2367, 0.3684, 0.0536, 0.0945 } },
    Tuple { covariate: 'Low BMI',                                 values: { -0.1363, -0.081, 0.0417, 0.0881, 0.0346, -0.0027, -0.0263, -0.0211, -0.0421, -0.0062, -0.0506 } },
    Tuple { covariate: 'HCC 2',                                   values: { 0.0163, 0.008, -0.0213, 0.0293, -0.0033, 0.0274, -0.0054, -0.0009, 0.0294, -0.1513, 0.0048 } },
    Tuple { covariate: 'HCC 6',                                   values: { -0.0593, 0.029, 0.0284, 0.058, 0.0606, -0.0816, 0.039, -0.0558, -0.0303, -0.0322, 0.0101 } },
    Tuple { covariate: 'HCC 8',                                   values: { 0.0081, -0.0049, -0.0228, 0.0586, -0.0222, -0.0442, -0.0105, -0.0456, 0.004, -0.0767, 0.0267 } },
    Tuple { covariate: 'HCC 9',                                   values: { 0.0084, 0.001, 0.0073, 0.022, 0.0055, -0.0139, -0.0222, -0.0282, -0.008, 0.4266, -0.0087 } },
    Tuple { covariate: 'HCC 10',                                  values: { -0.0036, 0.0412, -0.0204, 0.0183, 0.0203, -0.0488, 0.0002, -0.0189, 0.0203, 0.0658, -0.0235 } },
    Tuple { covariate: 'HCC 18',                                  values: { 0.01, 0.0008, -0.0445, 0.0204, -0.0873, 0.0037, -0.017, 0.0018, -0.0034, 0.0913, 0.0078 } },
    Tuple { covariate: 'HCC 19',                                  values: { 0.0131, -0.0034, -0.0276, 0.0061, -0.0705, 0.008, 0.0112, 0.0016, 0.0022, -0.0589, 0.0084 } },
    Tuple { covariate: 'HCC 23',                                  values: { -0.029, -0.0224, -0.0079, 0.0183, 0.0267, -0.0326, 0.012, 0.0014, 0.0107, 0.0487, -0.0052 } },
    Tuple { covariate: 'HCC 33',                                  values: { 0.0776, 0.0266, -0.0902, 0.0032, -0.0314, 0.0052, -0.0023, -0.019, 0.0296, 0.0164, 0.0529 } },
    Tuple { covariate: 'HCC 39',                                  values: { 0.1106, -0.0069, 0.0236, 0.0739, 0.0457, -0.0175, -0.0014, -0.0407, 0.0234, 0.0589, 0.0024 } },
    Tuple { covariate: 'HCC 46',                                  values: { 0.0575, -0.0037, 0.0163, 0.0087, 0.032, -0.013, 0.015, -0.0025, 0.022, 0.2075, 0.0226 } },
    Tuple { covariate: 'HCC 51',                                  values: { -0.0684, -0.1007, -0.0012, -0.0123, 0.0176, 0.0107, -0.0252, -0.0243, -0.0198, -0.5212, -0.0764 } },
    Tuple { covariate: 'HCC 52',                                  values: { -0.0187, -0.0983, 0.009, 0.0067, -0.0143, -0.0006, -0.0278, -0.0157, -0.0243, 0.1318, -0.0448 } },
    Tuple { covariate: 'HCC 57',                                  values: { -0.0505, -0.1429, -0.001, 0.0244, 0.0189, 0.0611, -0.0839, 0.0418, -0.0513, -0.0792, -0.0142 } },
    Tuple { covariate: 'HCC 58',                                  values: { -0.1271, 0.0514, -0.0187, -0.0572, -0.0618, -0.0249, 0.0335, 0.1195, -0.1117, -0.292, -0.1255 } },
    Tuple { covariate: 'HCC 59',                                  values: { 0.0031, -0.0308, 0.0112, -0.0008, 0.013, 0.0424, -0.0418, 0.0055, -0.0126, -0.1808, -0.0187 } },
    Tuple { covariate: 'HCC 60',                                  values: { 0.1535, 0.074, 0.0839, -0.0538, 0.0028, -0.058, 0.1088, -0.0372, 0.0576, -0.5616, 0.0167 } },
    Tuple { covariate: 'HCC 70',                                  values: { -0.2393, -0.0128, -0.0592, -0.0659, -0.1186, -0.1711, 0.0259, 0.0015, -0.0264, -0.0151, 0.0691 } },
    Tuple { covariate: 'HCC 71',                                  values: { 0.1348, 0.0721, -0.0235, 0.0792, 0.009, -0.3854, 0.513, -0.0439, -0.2889, -0.0315, 0.0413 } },
    Tuple { covariate: 'HCC 72',                                  values: { -0.0826, 0.0405, -0.059, 0.0432, -0.0237, 0.0049, 0.0938, 0.0083, -0.0552, -0.0688, -0.0055 } },
    Tuple { covariate: 'HCC 73',                                  values: { -0.2822, -0.0038, -0.0243, 0.1487, -0.009, -0.0005, 0.0129, -0.0187, 0.0067, -1.5894, 0.0402 } },
    Tuple { covariate: 'HCC 74',                                  values: { -0.1609, -0.1099, -0.0658, 0.0039, -0.1054, 0.0826, -0.1512, 0.0599, 0.0001, 0.4318, 0.0399 } },
    Tuple { covariate: 'HCC 76',                                  values: { -0.0467, -0.1638, -0.0119, -0.0174, -0.0751, -0.3822, 0.1639, 0.0662, 0.0688, -1.3871, -0.1345 } },
    Tuple { covariate: 'HCC 77',                                  values: { -0.0424, 0.0183, 0.0005, -0.0464, -0.0017, 0.0213, -0.0014, -0.0306, -0.0339, 0.5716, -0.0003 } },
    Tuple { covariate: 'HCC 78',                                  values: { -0.1593, 0.0001, -0.0469, -0.0273, -0.0234, 0.0094, -0.0637, 0.0006, 0.0051, 0.258, -0.0279 } },
    Tuple { covariate: 'HCC 79',                                  values: { -0.0231, -0.0429, 0.0091, -0.0115, 0.0129, 0.0367, -0.039, -0.0027, -0.0353, -0.3415, -0.0292 } },
    Tuple { covariate: 'HCC 88',                                  values: { -0.0209, -0.0622, 0.0119, -0.0186, -0.0329, 0.0284, 0.0103, 0.0152, -0.0433, -0.1761, -0.0584 } },
    Tuple { covariate: 'HCC 99, 100, 103',                        values: { -0.1565, 0.0198, -0.0061, -0.0276, -0.0262, 0.0506, -0.0673, -0.0452, -0.0794, -0.0353, -0.0547 } },
    Tuple { covariate: 'HCC 106',                                 values: { -0.0539, -0.046, -0.028, 0.0919, -0.0187, -0.0251, -0.0276, -0.0396, 0.072, -0.1727, 0.02 } },
    Tuple { covariate: 'HCC 114',                                 values: { -0.1336, -0.0129, -0.0094, -0.007, 0.0094, -0.003, -0.0252, 0.0072, 0.0155, 0.2576, -0.0054 } },
    Tuple { covariate: 'HCC 115',                                 values: { 0.0079, -0.0652, -0.0397, 0.0591, 0.0252, -0.0244, -0.0416, -0.028, 0.0122, -0.0396, 0.03 } },
    Tuple { covariate: 'HCC 122',                                 values: { -0.181, -0.2096, -0.0668, -0.0385, 0.1311, 0.0251, -0.0954, 0.0253, -0.0881, -1.1863, -0.1632 } },
    Tuple { covariate: 'HCC 134, 136',                            values: { -0.0094, 0.0281, -0.1046, 0.089, -0.0412, -0.1319, -0.0033, -0.0705, 0.0476, -0.1348, 0.0748 } },
    Tuple { covariate: 'HCC 135',                                 values: { -0.0089, -0.0183, -0.0408, 0.0012, 0.0028, -0.0099, 0.0044, 0.0157, -0.0025, -0.3824, -0.0152 } },
    Tuple { covariate: 'HCC 137',                                 values: { -0.0018, -0.0041, 0.0035, 0.0041, 0.0517, -0.0228, 0.0207, 0.0124, 0.0144, -0.3902, 0.0568 } },
    Tuple { covariate: 'HCC 138',                                 values: { 0.0221, -0.0173, -0.004, -0.0078, 0.0163, 0.0086, -0.0079, 0.0007, 0.0192, -0.1115, 0.041 } },
    Tuple { covariate: 'HCC 161',                                 values: { 0.0124, 0.0544, -0.0107, -0.0274, 0.0595, -0.0327, 0.0302, 0.0019, 0.0477, -0.0493, 0.0619 } },
    Tuple { covariate: 'HCC 162',                                 values: { -0.0368, 0.0798, 0.1094, 0.091, 0.2527, -0.0994, 0.3057, 0.2127, -0.148, 0.0336, 0.1146 } },
    Tuple { covariate: 'HCC 167',                                 values: { -0.057, -0.0347, 0.0152, 0.054, -0.0296, 0.0843, -0.0667, -0.025, -0.0101, -0.013, -0.0376 } },
    Tuple { covariate: 'HCC 170',                                 values: { -0.0446, -0.054, 0.0282, -0.1782, 0.1157, -0.0184, -0.0079, -0.0517, 0.0987, -0.1625, -0.0346 } },
    Tuple { covariate: 'HCC 173',                                 values: { 0.1311, -0.1718, -0.009, -0.0319, 0.0221, 0.1475, -0.0581, -0.0394, -0.1008, -0.1539, -0.1514 } },
    Tuple { covariate: 'HCC 176',                                 values: { 0.0493, -0.0137, -0.0139, 0.0077, 0.0047, -0.036, 0.031, -0.0007, 0.0703, 0.1225, -0.0083 } },
    Tuple { covariate: 'HCC 186',                                 values: { 0.0199, 0.046, -0.0433, 0.035, -0.0205, -0.0989, -0.0503, -0.0657, 0.044, -0.1286, -0.0481 } },
    Tuple { covariate: 'HCC 189',                                 values: { 0.0156, -0.0603, -0.0211, 0.0464, 0.022, -0.2431, 0.2202, 0.031, -0.0437, 0.8005, 0.0977 } },
    Tuple { covariate: 'Uses wheelchair',                         values: { 0.082, 0.1461, 0.019, 0.0585, 0.0383, -0.3335, 0.3695, -0.138, 0.0, 0.0, 0.0 } },
    Tuple { covariate: 'GG0130A level',                           values: { 0.0, 0.6926, 0.0883, 0.0595, 0.0152, -0.0126, 0.0078, -0.0186, 0.0153, -0.2213, 0.0285 } },
    Tuple { covariate: 'GG0130A not attempted',                   values: { 0.0, 2.561, 0.3516, 0.2368, 0.0363, -0.024, -0.0168, -0.088, 0.0131, -2.1006, 0.0702 } },
    Tuple { covariate: 'GG0130B level',                           values: { 0.6785, 0.0, 0.0778, 0.0383, 0.0036, -0.0023, -0.0101, 0.0437, 0.003, -0.1163, 0.0598 } },
    Tuple { covariate: 'GG0130B not attempted',                   values: { 3.184, 0.0, 0.3315, 0.1741, 0.096, 0.1165, 0.01, 0.25, 0.0532, 0.7335, 0.2838 } },
    Tuple { covariate: 'GG0130C level',                           values: { 0.0899, 0.0896, 0.0, 0.0108, 0.0116, 0.0563, -0.0234, 0.3834, 0.02, 0.0202, 0.0094 } },
    Tuple { covariate: 'GG0130C not attempted',                   values: { 0.136, 0.1082, 0.0, -0.1343, 0.074, 0.3241, 0.3811, 1.2845, 0.0229, -4.1407, -0.0923 } },
    Tuple { covariate: 'GG0130E level',                           values: { 0.1075, 0.1874, 0.3058, 0.0299, 0.0319, -0.0037, 0.0391, 0.1759, -0.0073, 0.1053, 0.0284 } },
    Tuple { covariate: 'GG0130E not attempted',                   values: { 0.3038, 0.4834, 1.1147, 0.1309, 0.1322, 0.0643, 0.1995, 0.6182, 0.0791, 2.9755, 0.0677 } },
    Tuple { covariate: 'GG0130F level',                           values: { 0.186, 0.2388, 0.0522, 0.0734, 0.0635, -0.0381, 0.0352, 0.0091, 0.0285, 0.0151, 0.0368 } },
    Tuple { covariate: 'GG0130F not attempted',                   values: { 0.5037, 0.8366, 0.0634, 0.2586, 0.1617, -0.0631, -0.0228, 0.1461, 0.0333, -1.5311, 0.0922 } },
    Tuple { covariate: 'GG0130G level',                           values: { 0.0171, 0.0986, 0.3553, 0.0034, 0.0234, 0.045, 0.0503, 0.2487, 0.01, 0.0412, -0.0111 } },
    Tuple { covariate: 'GG0130G not attempted',                   values: { 0.2114, 0.2141, 1.2605, 0.153, 0.2295, 0.419, 0.1725, 0.7459, 0.276, 0.6092, -0.1214 } },
    Tuple { covariate: 'GG0130H level',                           values: { 0.0456, 0.05, 0.0436, 0.0173, 0.0203, 0.0028, -0.0273, 0.014, -0.013, 0.0038, -0.0045 } },
    Tuple { covariate: 'GG0130H not attempted',                   values: { 0.1043, 0.0082, 0.1705, 0.1231, -0.0789, -0.4954, 0.4268, 0.1341, 0.0053, 1.8963, -0.0622 } },
    Tuple { covariate: 'GG0170A level',                           values: { 0.0271, -0.0083, 0.0121, 0.0, 0.352, 0.0066, 0.0566, -0.0084, 0.0237, -0.0212, 0.0519 } },
    Tuple { covariate: 'GG0170A not attempted',                   values: { 0.0112, -0.0025, 0.0478, 0.0, 1.5254, 0.0912, 0.4289, 0.1352, 0.1919, 0.192, 0.2393 } },
    Tuple { covariate: 'GG0170B level',                           values: { -0.0197, -0.0377, 0.0129, 0.5033, 1.0051, 0.062, 0.0632, 0.0209, -0.0196, -0.0187, -0.0116 } },
    Tuple { covariate: 'GG0170B not attempted',                   values: { -0.0003, -0.2033, 0.0961, 1.0458, 3.6403, 0.3434, 0.2882, 0.2019, -0.0805, 0.0721, -0.0555 } },
    Tuple { covariate: 'GG0170C level',                           values: { 0.0086, -0.0046, 0.0112, 0.5374, 0.0, 0.1325, 0.1638, 0.0025, 0.0045, -0.0411, 0.0191 } },
    Tuple { covariate: 'GG0170C not attempted',                   values: { 0.0488, -0.0341, 0.0101, 1.0616, 0.0, 0.598, 0.2042, 0.0092, 0.1592, -0.3328, 0.0538 } },
    Tuple { covariate: 'GG0170D level',                           values: { -0.0078, -0.004, 0.0557, 0.036, 0.1264, 0.0, 0.7481, 0.1131, 0.3129, 0.0774, -0.0011 } },
    Tuple { covariate: 'GG0170D not attempted',                   values: { 0.0255, -0.0038, 0.1617, 0.115, 0.0765, 0.0, 1.6664, -0.0039, 0.3376, -4.078, 0.0023 } },
    Tuple { covariate: 'GG0170E level',                           values: { 0.0127, 0.0054, -0.0403, 0.0744, 0.2147, 0.9181, 0.0, 0.4942, 0.2936, 0.0828, 0.0636 } },
    Tuple { covariate: 'GG0170E not attempted',                   values: { -0.014, 0.0226, -0.1892, 0.1305, 0.3882, 2.5935, 0.0, 1.2612, 1.2212, -1.5131, -0.1557 } },
    Tuple { covariate: 'GG0170F level',                           values: { 0.0179, 0.1177, 0.4549, -0.0324, 0.0103, 0.1525, 0.4478, 0.0, 0.0771, 0.0525, -0.0142 } },
    Tuple { covariate: 'GG0170F not attempted',                   values: { 0.1058, 0.1781, 0.9537, -0.0437, -0.0827, 0.1338, 0.5123, 0.0, 0.1014, 1.1928, 0.002 } },
    Tuple { covariate: 'GG0170G level',                           values: { -0.0007, 0.0075, 0.0298, 0.0435, 0.0312, 0.1066, 0.36, 0.0724, 0.0895, -0.006, 0.007 } },
    Tuple { covariate: 'GG0170G not attempted',                   values: { 0.0351, -0.0201, 0.0435, 0.0471, 0.0433, 0.357, 0.7386, 0.097, 0.3158, -0.1932, -0.0236 } },
    Tuple { covariate: 'GG0170I level',                           values: { 0.0057, -0.0005, 0.0143, 0.0018, -0.0404, 0.2481, 0.1617, 0.0088, 0.0, 0.9298, 0.0 } },
    Tuple { covariate: 'GG0170I not attempted',                   values: { -0.0187, 0.4713, 0.211, -0.1468, -0.1516, 0.8419, 0.485, 0.2257, 0.0, 0.0, 0.0 } },
    Tuple { covariate: 'GG0170J level',                           values: { 0.0111, 0.0145, 0.0055, -0.0211, -0.0216, 0.0303, 0.1671, 0.0203, 1.117, 0.0, 0.0 } },
    Tuple { covariate: 'GG0170J not attempted',                   values: { 0.1253, 0.2138, -0.0562, -0.0413, -0.0834, 0.1308, 0.6035, -0.0579, 3.0595, 0.0, 0.0 } },
    Tuple { covariate: 'GG0170J skipped',                         values: { 0.3255, 0.2216, -0.1901, 0.21, 0.0232, -0.1352, 0.9172, -0.22, 0.0, 0.0, 0.0 } },
    Tuple { covariate: 'GG0170K level',                           values: { 0.003, 0.0, 0.0203, 0.0204, 0.0072, 0.0053, 0.0691, 0.0439, 0.0229, 0.8651, 0.0 } },
    Tuple { covariate: 'GG0170K not attempted',                   values: { 0.0531, 0.2364, 0.0026, 0.0927, 0.035, 0.0444, 0.3102, 0.1493, 0.0509, 3.0158, 0.0 } },
    Tuple { covariate: 'GG0170L level',                           values: { 0.0232, 0.0586, 0.0138, 0.0123, 0.015, 0.0026, 0.0276, 0.0041, 0.4047, 0.2837, 0.0 } },
    Tuple { covariate: 'GG0170L not attempted',                   values: { 0.0814, 0.2074, 0.0483, 0.0143, 0.0682, 0.0615, 0.2533, 0.0353, 1.1158, 0.807, 0.0 } },
    Tuple { covariate: 'GG0170M level',                           values: { 0.0172, -0.0232, 0.01, 0.0126, -0.0114, 0.0688, -0.0157, 0.0194, 0.151, -0.0408, 0.0138 } },
    Tuple { covariate: 'GG0170M not attempted',                   values: { 0.1042, 0.8169, 0.1911, -0.4336, 0.5046, 0.8433, -0.6683, -0.4966, 0.2413, -1.3558, -2.3036 } },
    Tuple { covariate: 'GG0170N level',                           values: { -0.0041, -0.01, 0.0088, -0.012, 0.0161, 0.0118, 0.0271, 0.005, -0.0205, 0.1396, 0.0338 } },
    Tuple { covariate: 'GG0170N not attempted',                   values: { 0.2184, -1.0228, 0.0502, 0.4118, -0.1284, -0.5885, 1.2203, 0.6178, 0.158, -0.7768, 2.0106 } },
    Tuple { covariate: 'GG0170N skipped',                         values: { 0.1919, -1.858, -0.1383, 0.8708, -0.6705, -1.295, 1.8838, 1.1281, 0.2329, 0.1641, 4.3909 } },
    Tuple { covariate: 'GG0170O level',                           values: { 0.0229, 0.0416, 0.0339, 0.0621, 0.0538, 0.0194, -0.0205, 0.0498, -0.1189, -0.153, -0.0892 } },
    Tuple { covariate: 'GG0170O not attempted',                   values: { 0.0879, 0.1839, 0.0949, 0.1798, 0.1521, 0.0246, -0.0418, 0.2176, -0.4068, -0.6632, -0.1341 } },
    Tuple { covariate: 'GG0170O skipped',                         values: { -0.1208, 1.2111, 0.064, -0.2836, 0.3576, 0.6382, -1.1035, -0.3719, -0.5382, 0.6182, -1.9311 } },
    Tuple { covariate: 'GG0170P level',                           values: { 0.0311, 0.0658, 0.0092, 0.0248, 0.005, 0.1535, 0.0254, -0.0115, 0.1407, -0.015, 0.0421 } },
    Tuple { covariate: 'GG0170P not attempted',                   values: { 0.0313, 0.1627, -0.011, 0.026, 0.0084, 0.2816, 0.1738, -0.077, 0.3127, -0.3152, 0.0871 } },
    Tuple { covariate: 'GG0170R level',                           values: { 0.0265, 0.0499, 0.0053, 0.0609, 0.0117, -0.0064, 0.0177, -0.0049, 0.0, 0.0, 0.0 } },
    Tuple { covariate: 'GG0170R not attempted',                   values: { 0.0845, 0.1709, 0.0405, 0.2432, -0.0063, -0.0139, 0.0346, -0.0065, 0.0, 0.0, 0.0 } },
    Tuple { covariate: 'GG0170R skipped',                         values: { 0.1026, -0.0824, 0.0383, 0.1947, 0.141, -0.132, 0.2281, 0.0013, 0.0, 0.0, 0.0 } },
    Tuple { covariate: 'GG0170S level',                           values: { 0.0044, -0.0096, -0.0061, -0.007, 0.0222, -0.0272, 0.0308, -0.0132, 0.0, 0.0, 1.1715 } },
    Tuple { covariate: 'GG0170S not attempted',                   values: { -0.0267, -0.194, -0.0116, -0.0894, 0.1296, -0.1036, 0.0491, 0.0448, 0.0, 0.0, 3.7261 } } }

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
define "HCC 2 Codes":
  { 'A021', 'A207', 'A227', 'A267', 'A327', 'A392', 'A393', 'A394', 'A400', 'A401', 'A403', 'A408',
    'A409', 'A4101', 'A4102', 'A411', 'A412', 'A413', 'A414', 'A4150', 'A4151', 'A4152', 'A4153', 'A4154',
    'A4159', 'A4181', 'A4189', 'A419', 'A427', 'A483', 'A5486', 'B007', 'B377', 'M3581', 'P0270', 'P360',
    'P3610', 'P3619', 'P362', 'P3630', 'P3639', 'P364', 'P365', 'P368', 'P369', 'R571', 'R578', 'R6510',
    'R6511', 'R6520', 'R6521', 'T8112XA', 'T8144XA' }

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
define "HCC 23 Codes":
  { 'A391', 'C8800', 'C8801', 'D841', 'D891', 'E035', 'E15', 'E200', 'E20810', 'E20811', 'E20812', 'E20818',
    'E20819', 'E2089', 'E209', 'E210', 'E211', 'E212', 'E213', 'E214', 'E215', 'E220', 'E221', 'E222',
    'E228', 'E229', 'E230', 'E231', 'E232', 'E233', 'E236', 'E237', 'E240', 'E241', 'E242', 'E243',
    'E244', 'E248', 'E249', 'E250', 'E258', 'E259', 'E2601', 'E2602', 'E2609', 'E261', 'E2681', 'E2689',
    'E269', 'E270', 'E271', 'E272', 'E273', 'E2740', 'E2749', 'E275', 'E278', 'E279', 'E310', 'E311',
    'E3120', 'E3121', 'E3122', 'E3123', 'E318', 'E319', 'E320', 'E321', 'E328', 'E329', 'E344', 'E700',
    'E701', 'E7020', 'E7021', 'E7029', 'E7030', 'E70310', 'E70311', 'E70318', 'E70319', 'E70320', 'E70321', 'E70328',
    'E70329', 'E70330', 'E70331', 'E70338', 'E70339', 'E7039', 'E7040', 'E7041', 'E7049', 'E705', 'E7081', 'E7089',
    'E709', 'E710', 'E71110', 'E71111', 'E71118', 'E71120', 'E71121', 'E71128', 'E7119', 'E712', 'E71310', 'E71311',
    'E71312', 'E71313', 'E71314', 'E71318', 'E7132', 'E7139', 'E7140', 'E7141', 'E7142', 'E7143', 'E71440', 'E71448',
    'E7150', 'E71510', 'E71511', 'E71518', 'E71520', 'E71521', 'E71522', 'E71528', 'E71529', 'E7153', 'E71540', 'E71541',
    'E71542', 'E71548', 'E7200', 'E7201', 'E7202', 'E7203', 'E7204', 'E7209', 'E7210', 'E7211', 'E7212', 'E7219',
    'E7220', 'E7221', 'E7222', 'E7223', 'E7229', 'E723', 'E724', 'E7250', 'E7251', 'E7252', 'E7253', 'E72530',
    'E72538', 'E72539', 'E7259', 'E7281', 'E7289', 'E729', 'E7400', 'E7401', 'E7402', 'E7403', 'E7404', 'E7405',
    'E7409', 'E7420', 'E7421', 'E7429', 'E744', 'E74810', 'E74818', 'E74819', 'E74820', 'E74829', 'E7489', 'E749',
    'E7521', 'E7522', 'E75240', 'E75241', 'E75242', 'E75243', 'E75244', 'E75248', 'E75249', 'E753', 'E7601', 'E7602',
    'E7603', 'E761', 'E76210', 'E76211', 'E76219', 'E7622', 'E7629', 'E763', 'E768', 'E769', 'E770', 'E771',
    'E778', 'E779', 'E791', 'E792', 'E7981', 'E7982', 'E7989', 'E799', 'E800', 'E801', 'E8020', 'E8021',
    'E8029', 'E803', 'E83110', 'E83820', 'E83821', 'E83822', 'E83823', 'E83824', 'E83825', 'E850', 'E851', 'E852',
    'E853', 'E854', 'E8581', 'E8582', 'E8589', 'E859', 'E8801', 'E8840', 'E8841', 'E8842', 'E8843', 'E8849',
    'E8889', 'E892', 'E893', 'E896', 'H49811', 'H49812', 'H49813', 'H49819', 'N251', 'N2581' }

// codes: icd-10-cm
define "HCC 33 Codes":
  { 'A5485', 'K251', 'K252', 'K255', 'K256', 'K261', 'K262', 'K265', 'K266', 'K271', 'K272', 'K275',
    'K276', 'K281', 'K282', 'K285', 'K286', 'K50012', 'K50112', 'K50812', 'K50912', 'K51012', 'K51212', 'K51312',
    'K51412', 'K51512', 'K51812', 'K51912', 'K560', 'K561', 'K562', 'K563', 'K5641', 'K5649', 'K5650', 'K5651',
    'K5652', 'K56600', 'K56601', 'K56609', 'K56690', 'K56691', 'K56699', 'K567', 'K5931', 'K631', 'K650', 'K651',
    'K652', 'K653', 'K654', 'K658', 'K659', 'K67', 'K6812', 'K6819' }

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
define "HCC 167 Codes":
  { 'S020XXA', 'S020XXB', 'S020XXS', 'S02101A', 'S02101B', 'S02101S', 'S02102A', 'S02102B', 'S02102S', 'S02109A', 'S02109B', 'S02109S',
    'S02110A', 'S02110B', 'S02110S', 'S02111A', 'S02111B', 'S02111S', 'S02112A', 'S02112B', 'S02112S', 'S02113A', 'S02113B', 'S02113S',
    'S02118A', 'S02118B', 'S02118S', 'S02119A', 'S02119B', 'S02119S', 'S0211AA', 'S0211AB', 'S0211AS', 'S0211BA', 'S0211BB', 'S0211BS',
    'S0211CA', 'S0211CB', 'S0211CS', 'S0211DA', 'S0211DB', 'S0211DS', 'S0211EA', 'S0211EB', 'S0211ES', 'S0211FA', 'S0211FB', 'S0211FS',
    'S0211GA', 'S0211GB', 'S0211GS', 'S0211HA', 'S0211HB', 'S0211HS', 'S02121A', 'S02121B', 'S02121S', 'S02122A', 'S02122B', 'S02122S',
    'S02129A', 'S02129B', 'S02129S', 'S0219XA', 'S0219XB', 'S0219XS', 'S0230XA', 'S0230XB', 'S0230XS', 'S0231XA', 'S0231XB', 'S0231XS',
    'S0232XA', 'S0232XB', 'S0232XS', 'S02400A', 'S02400B', 'S02400S', 'S02401A', 'S02401B', 'S02401S', 'S02402A', 'S02402B', 'S02402S',
    'S0240AA', 'S0240AB', 'S0240AS', 'S0240BA', 'S0240BB', 'S0240BS', 'S0240CA', 'S0240CB', 'S0240CS', 'S0240DA', 'S0240DB', 'S0240DS',
    'S0240EA', 'S0240EB', 'S0240ES', 'S0240FA', 'S0240FB', 'S0240FS', 'S02411A', 'S02411B', 'S02411S', 'S02412A', 'S02412B', 'S02412S',
    'S02413A', 'S02413B', 'S02413S', 'S0242XA', 'S0242XB', 'S0242XS', 'S02600A', 'S02600B', 'S02600S', 'S02601A', 'S02601B', 'S02601S',
    'S02602A', 'S02602B', 'S02602S', 'S02609A', 'S02609B', 'S02609S', 'S02610A', 'S02610B', 'S02610S', 'S02611A', 'S02611B', 'S02611S',
    'S02612A', 'S02612B', 'S02612S', 'S02620A', 'S02620B', 'S02620S', 'S02621A', 'S02621B', 'S02621S', 'S02622A', 'S02622B', 'S02622S',
    'S02630A', 'S02630B', 'S02630S', 'S02631A', 'S02631B', 'S02631S', 'S02632A', 'S02632B', 'S02632S', 'S02640A', 'S02640B', 'S02640S',
    'S02641A', 'S02641B', 'S02641S', 'S02642A', 'S02642B', 'S02642S', 'S02650A', 'S02650B', 'S02650S', 'S02651A', 'S02651B', 'S02651S',
    'S02652A', 'S02652B', 'S02652S', 'S0266XA', 'S0266XB', 'S0266XS', 'S02670A', 'S02670B', 'S02670S', 'S02671A', 'S02671B', 'S02671S',
    'S02672A', 'S02672B', 'S02672S', 'S0269XA', 'S0269XB', 'S0269XS', 'S0280XA', 'S0280XB', 'S0280XS', 'S0281XA', 'S0281XB', 'S0281XS',
    'S0282XA', 'S0282XB', 'S0282XS', 'S02831A', 'S02831B', 'S02831S', 'S02832A', 'S02832B', 'S02832S', 'S02839A', 'S02839B', 'S02839S',
    'S02841A', 'S02841B', 'S02841S', 'S02842A', 'S02842B', 'S02842S', 'S02849A', 'S02849B', 'S02849S', 'S0285XA', 'S0285XB', 'S0285XS',
    'S0291XA', 'S0291XB', 'S0291XS', 'S0292XA', 'S0292XB', 'S0292XS', 'S060X0S', 'S060X1S', 'S060X9S', 'S060XAS', 'S061X0A', 'S061X0S',
    'S061X1A', 'S061X1S', 'S061X2A', 'S061X2S', 'S061X3S', 'S061X4S', 'S061X5S', 'S061X6S', 'S061X9A', 'S061X9S', 'S061XAA', 'S061XAS',
    'S062X0A', 'S062X0S', 'S062X1A', 'S062X1S', 'S062X2A', 'S062X2S', 'S062X3S', 'S062X4S', 'S062X5S', 'S062X6S', 'S062X9A', 'S062X9S',
    'S062XAA', 'S062XAS', 'S06300A', 'S06300S', 'S06301A', 'S06301S', 'S06302A', 'S06302S', 'S06303S', 'S06304S', 'S06305S', 'S06306S',
    'S06309A', 'S06309S', 'S0630AA', 'S0630AS', 'S06310A', 'S06310S', 'S06311A', 'S06311S', 'S06312A', 'S06312S', 'S06313S', 'S06314S',
    'S06315S', 'S06316S', 'S06319A', 'S06319S', 'S0631AA', 'S0631AS', 'S06320A', 'S06320S', 'S06321A', 'S06321S', 'S06322A', 'S06322S',
    'S06323S', 'S06324S', 'S06325S', 'S06326S', 'S06329A', 'S06329S', 'S0632AA', 'S0632AS', 'S06330A', 'S06330S', 'S06331A', 'S06331S',
    'S06332A', 'S06332S', 'S06333S', 'S06334S', 'S06335S', 'S06336S', 'S06339A', 'S06339S', 'S0633AA', 'S0633AS', 'S06340A', 'S06340S',
    'S06341A', 'S06341S', 'S06342A', 'S06342S', 'S06343S', 'S06344S', 'S06345S', 'S06346S', 'S06349A', 'S06349S', 'S0634AA', 'S0634AS',
    'S06350A', 'S06350S', 'S06351A', 'S06351S', 'S06352A', 'S06352S', 'S06353S', 'S06354S', 'S06355S', 'S06356S', 'S06359A', 'S06359S',
    'S0635AA', 'S0635AS', 'S06360A', 'S06360S', 'S06361A', 'S06361S', 'S06362A', 'S06362S', 'S06363S', 'S06364S', 'S06365S', 'S06366S',
    'S06369A', 'S06369S', 'S0636AA', 'S0636AS', 'S06370A', 'S06370S', 'S06371A', 'S06371S', 'S06372A', 'S06372S', 'S06373S', 'S06374S',
    'S06375S', 'S06376S', 'S06379A', 'S06379S', 'S0637AA', 'S0637AS', 'S06380A', 'S06380S', 'S06381A', 'S06381S', 'S06382A', 'S06382S',
    'S06383S', 'S06384S', 'S06385S', 'S06386S', 'S06389A', 'S06389S', 'S0638AA', 'S0638AS', 'S064X0A', 'S064X0S', 'S064X1A', 'S064X1S',
    'S064X2A', 'S064X2S', 'S064X3S', 'S064X4S', 'S064X5S', 'S064X6S', 'S064X9A', 'S064X9S', 'S064XAA', 'S064XAS', 'S065X0A', 'S065X0S',
    'S065X1A', 'S065X1S', 'S065X2A', 'S065X2S', 'S065X3S', 'S065X4S', 'S065X5S', 'S065X6S', 'S065X9A', 'S065X9S', 'S065XAA', 'S065XAS',
    'S066X0A', 'S066X0S', 'S066X1A', 'S066X1S', 'S066X2A', 'S066X2S', 'S066X3S', 'S066X4S', 'S066X5S', 'S066X6S', 'S066X9A', 'S066X9S',
    'S066XAA', 'S066XAS', 'S06810A', 'S06810S', 'S06811A', 'S06811S', 'S06812A', 'S06812S', 'S06813S', 'S06814S', 'S06815S', 'S06816S',
    'S06819A', 'S06819S', 'S0681AA', 'S0681AS', 'S06820A', 'S06820S', 'S06821A', 'S06821S', 'S06822A', 'S06822S', 'S06823S', 'S06824S',
    'S06825S', 'S06826S', 'S06829A', 'S06829S', 'S0682AA', 'S0682AS', 'S06890A', 'S06890S', 'S06891A', 'S06891S', 'S06892A', 'S06892S',
    'S06893S', 'S06894S', 'S06895S', 'S06896S', 'S06899A', 'S06899S', 'S0689AA', 'S0689AS', 'S068A0A', 'S068A0S', 'S068A1A', 'S068A1S',
    'S068A2A', 'S068A2S', 'S068A3S', 'S068A4S', 'S068A5S', 'S068A6S', 'S068A9A', 'S068A9S', 'S068AAA', 'S068AAS', 'S069X0A', 'S069X0S',
    'S069X1A', 'S069X1S', 'S069X2A', 'S069X2S', 'S069X3S', 'S069X4S', 'S069X5S', 'S069X6S', 'S069X9A', 'S069X9S', 'S069XAA', 'S069XAS',
    'S06A0XA', 'S06A0XS', 'S06A1XA', 'S06A1XS' }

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
define "HCC 173 Codes":
  { 'S48011A', 'S48012A', 'S48019A', 'S48021A', 'S48022A', 'S48029A', 'S48111A', 'S48112A', 'S48119A', 'S48121A', 'S48122A', 'S48129A',
    'S48911A', 'S48912A', 'S48919A', 'S48921A', 'S48922A', 'S48929A', 'S58011A', 'S58012A', 'S58019A', 'S58021A', 'S58022A', 'S58029A',
    'S58111A', 'S58112A', 'S58119A', 'S58121A', 'S58122A', 'S58129A', 'S58911A', 'S58912A', 'S58919A', 'S58921A', 'S58922A', 'S58929A',
    'S68411A', 'S68412A', 'S68419A', 'S68421A', 'S68422A', 'S68429A', 'S68711A', 'S68712A', 'S68719A', 'S68721A', 'S68722A', 'S68729A',
    'S78011A', 'S78012A', 'S78019A', 'S78021A', 'S78022A', 'S78029A', 'S78111A', 'S78112A', 'S78119A', 'S78121A', 'S78122A', 'S78129A',
    'S78911A', 'S78912A', 'S78919A', 'S78921A', 'S78922A', 'S78929A', 'S88011A', 'S88012A', 'S88019A', 'S88021A', 'S88022A', 'S88029A',
    'S88111A', 'S88112A', 'S88119A', 'S88121A', 'S88122A', 'S88129A', 'S88911A', 'S88912A', 'S88919A', 'S88921A', 'S88922A', 'S88929A',
    'S98011A', 'S98012A', 'S98019A', 'S98021A', 'S98022A', 'S98029A', 'S98111A', 'S98112A', 'S98119A', 'S98121A', 'S98122A', 'S98129A',
    'S98131A', 'S98132A', 'S98139A', 'S98141A', 'S98142A', 'S98149A', 'S98211A', 'S98212A', 'S98219A', 'S98221A', 'S98222A', 'S98229A',
    'S98311A', 'S98312A', 'S98319A', 'S98321A', 'S98322A', 'S98329A', 'S98911A', 'S98912A', 'S98919A', 'S98921A', 'S98922A', 'S98929A',
    'T790XXA', 'T791XXA', 'T792XXA', 'T794XXA', 'T795XXA', 'T796XXA', 'T797XXA', 'T798XXA', 'T799XXA', 'T79A0XA', 'T79A11A', 'T79A12A',
    'T79A19A', 'T79A21A', 'T79A22A', 'T79A29A', 'T79A3XA', 'T79A9XA', 'T870X1', 'T870X2', 'T870X9', 'T871X1', 'T871X2', 'T871X9',
    'T872' }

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
