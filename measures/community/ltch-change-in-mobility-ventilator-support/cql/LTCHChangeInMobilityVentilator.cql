library LTCHChangeInMobilityVentilator version '0.1.0'

// Change in mobility between admission and discharge in a long-term care hospital (LTCH),
// for patients admitted on a ventilator.
//
// One Observation is one record of the LTCH CARE Data Set (LCDS), and its components are
// the LCDS items. Sections 1 and 2 build the stays and hold nothing specific to this
// measure. The coefficients at the end are copied from the files CMS publishes with it.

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

// How the stay ended, on the discharge record
code "A1990 Left against medical advice": '85411-7' from "LOINC" display 'Patient Discharged Against Medical Advice?'
code "A2105 Discharge location": '55128-3' from "LOINC" display 'Discharge Location'
code "Short-term general hospital": 'LA30347-1' from "LOINC" display 'Short-Term General Hospital (acute hospital, IPPS)'
code "Another long-term care hospital": 'LA10000-0' from "LOINC" display 'Long-Term Care Hospital (LTCH)'
code "Psychiatric facility": 'LA30349-7' from "LOINC" display 'Inpatient Psychiatric Facility (psychiatric hospital or unit)'
code "Critical access hospital": 'LA30261-4' from "LOINC" display 'Critical Access Hospital (CAH)'
code "Hospice at home": 'LA30351-3' from "LOINC" display 'Hospice (home/non-institutional)'
code "Hospice in a facility": 'LA27342-7' from "LOINC" display 'Hospice (institutional facility)'
code "Yes": 'LA33-6' from "LOINC" display 'Yes'
code "No": 'LA32-8' from "LOINC" display 'No'

// Admission items
code "O0150A Invasive mechanical ventilation on admission": '87539-3' from "LOINC" display 'Invasive Mechanical Ventilation Support upon Admission to the LTCH'
code "On invasive mechanical ventilation": 'LA30353-9' from "LOINC" display 'Yes, on invasive mechanical ventilation support upon admission'
code "B0100 Comatose": '54597-0' from "LOINC" display 'Comatose'
code "I0050 Primary condition": '96095-5' from "LOINC" display 'Indicate the patient\'s primary medical condition category'
code "Condition 2": 'LA27514-1' from "LOINC" display 'Chronic respiratory condition'
code "Condition 3": 'LA27515-8' from "LOINC" display 'Acute onset and chronic respiratory conditions'
code "Condition 4": 'LA27516-6' from "LOINC" display 'Chronic cardiac condition'
code "Condition 5": 'LA16346-1' from "LOINC" display 'Other medical condition'

// Comorbidities on the admission record, one item with an answer for each box that is checked
code "Conditions": '83243-6' from "LOINC" display 'Comorbidities and Co-existing Conditions'
code "I0103 Metastatic cancer": 'LA28289-9' from "LOINC" display 'Metastatic cancer'
code "I0104 Severe cancer": 'LA28290-7' from "LOINC" display 'Severe cancer'
code "I0605 Severe left ventricular dysfunction": 'LA28298-0' from "LOINC" display 'Severe left systolic/ventricular dysfunction (known ejection fraction <= 30%)'
code "I0900 Peripheral vascular or arterial disease": 'LA18399-8' from "LOINC" display 'Peripheral vascular disease (PVD) or peripheral arterial disease (PAD)'
code "I1501 Stage 5 kidney disease": 'LA27518-2' from "LOINC" display 'Chronic kidney disease, stage 5'
code "I1502 Acute renal failure": 'LA27519-0' from "LOINC" display 'Acute renal failure'
code "I2101 Sepsis": 'LA27520-8' from "LOINC" display 'Septicemia, sepsis, systemic inflammatory response syndrome/shock'
code "I2600 Nervous system, opportunistic or bone infection": 'LA27521-6' from "LOINC" display 'Central nervous system infections, opportunistic infections, bone/joint/muscle infections/necrosis'
code "I2900 Diabetes": 'LA27539-8' from "LOINC" display 'Diabetes mellitus (DM)'
code "I4100 Lower limb amputation": 'LA27522-4' from "LOINC" display 'Major lower limb amputation'
code "I4501 Stroke": 'LA22099-8' from "LOINC" display 'Stroke'
code "I4801 Dementia": 'LA20372-1' from "LOINC" display 'Dementia'
code "I4900 Hemiplegia": 'LA27523-2' from "LOINC" display 'Hemiplegia or hemiparesis'
code "I5000 Paraplegia": 'LA25276-9' from "LOINC" display 'Paraplegia'
code "I5101 Complete tetraplegia": 'LA27528-1' from "LOINC" display 'Complete tetraplegia'
code "I5102 Incomplete tetraplegia": 'LA27529-9' from "LOINC" display 'Incomplete tetraplegia'
code "I5110 Other spinal cord disorder": 'LA27530-7' from "LOINC" display 'Other spinal cord disorder/injury'
code "I5200 Multiple sclerosis": 'LA27531-5' from "LOINC" display 'Multiple sclerosis (MS)'
code "I5250 Huntington disease": 'LA27532-3' from "LOINC" display 'Huntington\'s disease'
code "I5300 Parkinson disease": 'LA27533-1' from "LOINC" display 'Parkinson\'s disease'
code "I5450 Amyotrophic lateral sclerosis": 'LA27534-9' from "LOINC" display 'Amyotrophic lateral sclerosis'
code "I5455 Other neuromuscular disease": 'LA28291-5' from "LOINC" display 'Other progressive neuromuscular disease'
code "I5460 Locked-in state": 'LA27535-6' from "LOINC" display 'Locked-in state'
code "I5470 Severe brain damage": 'LA27536-4' from "LOINC" display 'Severe anoxic brain damage, cerebral edema, or compression of brain'
code "I5480 Other severe neurological disorder": 'LA28292-3' from "LOINC" display 'Other severe neurological injury, disease, or dysfunction'
code "I7100 Lung transplant": 'LA28293-1' from "LOINC" display 'Lung transplant'
code "I7101 Heart transplant": 'LA28294-9' from "LOINC" display 'Heart transplant'
code "I7102 Liver transplant": 'LA28295-6' from "LOINC" display 'Liver transplant'
code "I7103 Kidney transplant": 'LA28296-4' from "LOINC" display 'Kidney transplant'
code "I7104 Bone marrow transplant": 'LA28297-2' from "LOINC" display 'Bone marrow transplant'
code "O0110 Treatments on admission": '83252-7' from "LOINC" display 'Special Treatments, Procedures, and Programs - On Admission'
code "Dialysis": 'LA7216-0' from "LOINC" display 'Dialysis'
code "Hemodialysis": 'LA30288-7' from "LOINC" display 'Dialysis - Hemodialysis'
code "Peritoneal dialysis": 'LA30289-5' from "LOINC" display 'Dialysis - Peritoneal dialysis'

code "GG0100B Walking indoors before": '85071-9' from "LOINC" display 'Indoor Mobility (Ambulation)'
code "Dependent before": 'LA30365-3' from "LOINC" display 'Dependent'
code "Some help before": 'LA30364-6' from "LOINC" display 'Needed some help'
code "GG0110 Prior device use": '83234-5' from "LOINC" display 'Prior Device Use'
code "Manual wheelchair": 'LA18363-4' from "LOINC" display 'Manual wheelchair'
code "Motorized wheelchair or scooter": 'LA26730-4' from "LOINC" display 'Motorized wheelchair and/or scooter'
code "Mechanical lift": 'LA11549-5' from "LOINC" display 'Mechanical lift'
code "BB0700 Expression": '95737-3' from "LOINC" display 'Expression of Ideas and Wants'
code "Expression 1": 'LA11713-7' from "LOINC" display 'Rarely/Never expresses self or speech is very difficult to understand'
code "Expression 2": 'LA9972-6' from "LOINC" display 'Frequently exhibits difficulty with expressing needs and ideas'
code "Expression 3": 'LA9966-8' from "LOINC" display 'Exhibits some difficulty with expressing needs and ideas'
code "BB0800 Understanding": '95740-7' from "LOINC" display 'Understanding Verbal and Non-Verbal Content'
code "Understanding 1": 'LA81-5' from "LOINC" display 'Rarely/never understands'
code "Understanding 2": 'LA10083-6' from "LOINC" display 'Sometimes understands: understands only basic conversations or simple, direct phrases. Frequently requires cues to understand'
code "Understanding 3": 'LA10113-1' from "LOINC" display 'Usually understands: understands most conversations, but misses some part/intent of message. Requires cues at times to understand'
code "H0350 Bladder continence": '95735-7' from "LOINC" display 'Bladder Continence'
code "Bladder 2": 'LA26834-4' from "LOINC" display 'Incontinent less than daily'
code "Bladder 3": 'LA9979-1' from "LOINC" display 'Incontinent daily (at least once a day)'
code "Bladder 4": 'LA9934-6' from "LOINC" display 'Always incontinent'
code "Bladder 9": 'LA11693-1' from "LOINC" display 'Not applicable'
code "H0400 Bowel continence": '95736-5' from "LOINC" display 'Bowel Continence'
code "Bowel 1": 'LA11048-8' from "LOINC" display 'Occasionally incontinent (one episode of bowel incontinence)'
code "Bowel 2": 'LA11049-6' from "LOINC" display 'Frequently incontinent (2 or more episodes of bowel incontinence, but at least one continent bowel movement)'
code "Bowel 3": 'LA11050-4' from "LOINC" display 'Always incontinent (no episodes of continent bowel movements)'
code "K0520 Nutrition on admission": '93178-2' from "LOINC" display 'Nutritional Approaches - On Admission'
code "Intravenous feeding": 'LA18604-1' from "LOINC" display 'Parenteral/IV feeding'
code "Feeding tube": 'LA30294-5' from "LOINC" display 'Feeding tube'
code "M0300B1 Stage 2 ulcers": '55124-2' from "LOINC" display 'Number of Stage 2 pressure ulcers'
code "M0300C1 Stage 3 ulcers": '55125-9' from "LOINC" display 'Number of Stage 3 pressure ulcers'
code "M0300D1 Stage 4 ulcers": '55126-7' from "LOINC" display 'Number of Stage 4  pressure ulcers'
code "M0300E1 Unstageable, dressing": '54893-3' from "LOINC" display 'Number of unstageable pressure ulcers/injuries due to non-removable dressing/device'
code "M0300F1 Unstageable, slough": '54946-9' from "LOINC" display 'Number of unstageable pressure ulcers due to coverage of wound bed by slough and/or eschar'
code "M0300G1 Deep tissue injuries": '54950-1' from "LOINC" display 'Number of unstageable pressure injuries presenting as deep tissue injury'
code "K0200A Height": '103692-0' from "LOINC" display 'Height (in inches)'
code "K0200B Weight": '103693-8' from "LOINC" display 'Weight (in pounds)'

// Section GG items. The same code stands on the admission record and on the discharge record.
code "GG0130A Eating": '95019-6' from "LOINC" display 'Eating'
code "GG0130B Oral hygiene": '95018-8' from "LOINC" display 'Oral hygiene'
code "GG0130C Toileting hygiene": '95017-0' from "LOINC" display 'Toileting hygiene'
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

parameter "Measurement Period" Interval<DateTime>

context Patient

// ---------------------------------------------------------------- Populations
// Each population is a list of stays. The record that closes a stay stands for it.

define "Initial Population":
  "LTCH Stays" Stay
    return all Stay.closing

define "Measure Population":
  "Ventilator Stays" Stay
    return all Stay.closing

define "Measure Population Exclusions":
  "Ventilator Stays" Stay
    where "Is Excluded"(Stay.admission, Stay.closing, Stay.isPlanned, Stay.admissionDate, Stay.closingDate)
    return all Stay.closing

// Observed: discharge score less admission score.
define function "Change In Mobility"(closing ObservationScreeningAssessment):
  First("Scored Stays" Stay
      where Stay.closing.id = closing.id
      return all Stay.dischargeScore - Stay.admissionScore
  )

// Expected discharge score less the observed admission score.
define function "Expected Change In Mobility"(closing ObservationScreeningAssessment):
  First("Scored Stays" Stay
      where Stay.closing.id = closing.id
      return all Stay.expectedDischargeScore - Stay.admissionScore
  )

// Counts that this package adds. They are not part of the measure. They read the two
// observations, so that a test case can show whether the values are right.
define "Stays With Scores":
  "Included Stays" Stay
    return all Stay.closing

define "Stays That Reached The Expected Change":
  "Stays With Scores" Closing
    where Round("Change In Mobility"(Closing) - "Expected Change In Mobility"(Closing), 8) >= 0.0

define "Stays With A Gain In Mobility":
  "Stays With Scores" Closing
    where Round("Change In Mobility"(Closing), 8) > 0.0

// The scores behind both observations, for each stay that is not excluded.
define "Scored Stays":
  "Included Stays" Stay
    let usesWheelchair: "Uses Wheelchair"(Stay.admission, Stay.closing),
      wheelsInModel: "Uses Wheelchair In Model"(Stay.admission, Stay.closing),
      findings: "Admission Findings"(Stay.admission, AgeInYearsAt(Stay.admissionDate)),
      atAdmission: "Performance"(Stay.admission, "Skipped Items"(Stay.admission)),
      atDischarge: "Performance"(Stay.closing, "Skipped Items"(Stay.closing)),
      admissionModel: "Admission Model"(Stay.closingDate),
      dischargeModel: "Discharge Model"(Stay.closingDate),
      admissionScore: "Score With Estimates"("Mobility Items"(usesWheelchair), atAdmission, "Active Rows"(admissionModel, "Estimate Covariates"(findings, atAdmission, wheelsInModel)), "Thresholds"(admissionModel)),
      dischargeScore: "Score With Estimates"("Mobility Items"(usesWheelchair), atDischarge, "Active Rows"(dischargeModel, "Estimate Covariates"(findings, atDischarge, wheelsInModel)), "Thresholds"(dischargeModel))
    return all Tuple {
      closing: Stay.closing,
      admissionScore: admissionScore,
      dischargeScore: dischargeScore,
      expectedDischargeScore: "Expected Discharge Score"(findings, admissionScore, Stay.closingDate)
    }

define "Included Stays":
  "Ventilator Stays" Stay
    where not "Is Excluded"(Stay.admission, Stay.closing, Stay.isPlanned, Stay.admissionDate, Stay.closingDate)

define "Ventilator Stays":
  "LTCH Stays" Stay
    where "Item Answer"(Stay.admission, "O0150A Invasive mechanical ventilation on admission") ~ "On invasive mechanical ventilation"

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
      isPlanned: Closing.closingRank = 1,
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

// The models in this library start with discharges of October 1, 2025.
define "LTCH Stays":
  "Stays Without Overlap" Stay
    where Stay.closingDate same day or after date from start of "Measurement Period"
      and Stay.closingDate same day or before date from end of "Measurement Period"
      and Stay.closingDate same day or after @2025-10-01

// ------------------------------------------------------------- 3. Exclusions

define function "Is Excluded"(admission ObservationScreeningAssessment, closing ObservationScreeningAssessment, isPlanned Boolean, admissionDate Date, closingDate Date):
  "Is Incomplete"(closing, isPlanned, admissionDate, closingDate)
    or Coalesce(AgeInYearsAt(admissionDate) < 18, false)
    or "Has Excluded Condition"(admission)
    or "Is Independent At Admission"(admission)

// An unplanned discharge or a death, discharge against medical advice, less than 3 days,
// or discharge to another hospital or to hospice.
define function "Is Incomplete"(closing ObservationScreeningAssessment, isPlanned Boolean, admissionDate Date, closingDate Date):
  not isPlanned
    or "Item Answer"(closing, "A1990 Left against medical advice") ~ "Yes"
    or difference in days between admissionDate and closingDate < 3
    or exists ( ("Item Answers"(closing, "A2105 Discharge location")) Location
        where Location ~ "Short-term general hospital"
          or Location ~ "Another long-term care hospital"
          or Location ~ "Psychiatric facility"
          or Location ~ "Critical access hospital"
          or Location ~ "Hospice at home"
          or Location ~ "Hospice in a facility"
    )

// Coma, complete tetraplegia, locked-in state, severe brain damage, or a progressive
// neurological condition.
define function "Has Excluded Condition"(record ObservationScreeningAssessment):
  "Item Answer"(record, "B0100 Comatose") ~ "Yes"
    or "Admits"(record, "Conditions", "I5101 Complete tetraplegia")
    or "Admits"(record, "Conditions", "I5460 Locked-in state")
    or "Admits"(record, "Conditions", "I5470 Severe brain damage")
    or "Admits"(record, "Conditions", "I5200 Multiple sclerosis")
    or "Admits"(record, "Conditions", "I5250 Huntington disease")
    or "Admits"(record, "Conditions", "I5300 Parkinson disease")
    or "Admits"(record, "Conditions", "I5450 Amyotrophic lateral sclerosis")

define function "Is Independent At Admission"(record ObservationScreeningAssessment):
  "Item Answer"(record, "GG0170A Roll left and right") ~ "Level 6"
    and "Item Answer"(record, "GG0170C Lying to sitting") ~ "Level 6"
    and "Item Answer"(record, "GG0170D Sit to stand") ~ "Level 6"
    and "Item Answer"(record, "GG0170E Chair or bed transfer") ~ "Level 6"
    and "Item Answer"(record, "GG0170F Toilet transfer") ~ "Level 6"
    and "Item Answer"(record, "GG0170I Walk 10 feet") ~ "Level 6"
    and "Item Answer"(record, "GG0170J Walk 50 feet") ~ "Level 6"

// --------------------------------------------------------- 4. Mobility score

// Seven values, so from 7 to 42. For a patient who uses a wheelchair, wheeling 50 feet
// counts twice and takes the place of the two walking items.
define function "Mobility Items"(usesWheelchair Boolean):
  if usesWheelchair then
    { 'GG0170A', 'GG0170C', 'GG0170D', 'GG0170E', 'GG0170F', 'GG0170R', 'GG0170R' }
  else
    { 'GG0170A', 'GG0170C', 'GG0170D', 'GG0170E', 'GG0170F', 'GG0170I', 'GG0170J' }

define function "Does Not Walk"(admission ObservationScreeningAssessment, closing ObservationScreeningAssessment):
  "Is Not Attempted"("Item Answer"(admission, "GG0170I Walk 10 feet"))
    and "Is Not Attempted"("Item Answer"(closing, "GG0170I Walk 10 feet"))

// The rule that picks the items of the score reads only wheeling 50 feet.
define function "Uses Wheelchair"(admission ObservationScreeningAssessment, closing ObservationScreeningAssessment):
  "Does Not Walk"(admission, closing)
    and ( "Level"("Item Answer"(admission, "GG0170R Wheel 50 feet")) is not null
        or "Level"("Item Answer"(closing, "GG0170R Wheel 50 feet")) is not null
    )

// The covariate of the same name in the models also reads wheeling 150 feet.
define function "Uses Wheelchair In Model"(admission ObservationScreeningAssessment, closing ObservationScreeningAssessment):
  "Uses Wheelchair"(admission, closing)
    or ( "Does Not Walk"(admission, closing)
        and ( "Level"("Item Answer"(admission, "GG0170S Wheel 150 feet")) is not null
            or "Level"("Item Answer"(closing, "GG0170S Wheel 150 feet")) is not null
        )
    )

define function "Admission Model"(closingDate Date):
  if closingDate before @2026-10-01 then "Admission Estimates Before October 2026" else "Admission Estimates From October 2026"

define function "Discharge Model"(closingDate Date):
  if closingDate before @2026-10-01 then "Discharge Estimates Before October 2026" else "Discharge Estimates From October 2026"

define function "Estimate Covariates"(findings List<String>, performance List<Tuple { item String, level Integer, isSkipped Boolean }>, usesWheelchair Boolean):
  flatten {
    findings Finding return all Tuple { name: Finding, value: 1.0 },
    if usesWheelchair then { Tuple { name: 'Uses wheelchair', value: 1.0 } } else List<Tuple { name String, value Decimal }>{ },
    "Performance Covariates"(performance, usesWheelchair)
  }

define "Performance Items":
  { Tuple { item: 'GG0130A', code: "GG0130A Eating" },
    Tuple { item: 'GG0130B', code: "GG0130B Oral hygiene" },
    Tuple { item: 'GG0130C', code: "GG0130C Toileting hygiene" },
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
define function "Performance"(record ObservationScreeningAssessment, skippedItems List<String>):
  "Performance Items" Item
    return all Tuple {
      item: Item.item,
      level: "Level"("Item Answer"(record, Item.code)),
      isSkipped: Item.item in skippedItems
        and not exists "Item Components"(record, Item.code)
    }

define function "Skipped Items"(record ObservationScreeningAssessment):
  flatten {
    if "Is Not Attempted"("Item Answer"(record, "GG0170F Toilet transfer")) then { 'GG0170G' } else List<String>{ },
    if "Is Not Attempted"("Item Answer"(record, "GG0170I Walk 10 feet")) then { 'GG0170J', 'GG0170K', 'GG0170L' } else List<String>{ },
    if "Is Not Attempted"("Item Answer"(record, "GG0170M One step")) then { 'GG0170N', 'GG0170O' } else List<String>{ },
    if "Is Not Attempted"("Item Answer"(record, "GG0170N 4 steps")) then { 'GG0170O' } else List<String>{ },
    if "Item Answer"(record, "GG0170Q Uses wheelchair or scooter") ~ "No" then { 'GG0170R', 'GG0170S' } else List<String>{ }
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

// ----------------------------------------------- 5. Expected discharge score

// Intercept, plus each coefficient times its covariate.
define function "Expected Discharge Score"(findings List<String>, admissionScore Decimal, closingDate Date):
  "Weighted Sum"("Expected Score Model",
    flatten {
      { Tuple { name: 'Intercept', value: 1.0 }, Tuple { name: 'Admission score', value: admissionScore } },
      findings Finding return all Tuple { name: Finding, value: 1.0 },
      // Only the primary condition categories have a coefficient under this name.
      findings Finding return all Tuple { name: Finding & ' by admission score', value: admissionScore }
    },
    if closingDate before @2026-10-01 then 0 else 1
  )

// Each coefficient times its covariate, added up. A covariate that is not listed is 0.
define function "Weighted Sum"(model List<Tuple { covariate String, values List<Decimal> }>, covariates List<Tuple { name String, value Decimal }>, column Integer):
  Sum(model Row
      let value: First(covariates Covariate where Covariate.name = Row.covariate return all Covariate.value)
      where value is not null
      return all Row.values[column] * value
  )

// The names of the covariates that are 1 for this patient, all from the admission record.
define function "Admission Findings"(record ObservationScreeningAssessment, age Integer):
  ( {
      Tuple { name: 'Age under 55', applies: age < 55 },
      Tuple { name: 'Age 55 to 64', applies: age between 55 and 64 },
      Tuple { name: 'Age 75 to 84', applies: age between 75 and 84 },
      Tuple { name: 'Age 85 or over', applies: age >= 85 },
      Tuple { name: 'Urinary catheter', applies: "Item Answer"(record, "H0350 Bladder continence") ~ "Bladder 9" },
      Tuple { name: 'Bladder incontinent', applies: "Item Answer"(record, "H0350 Bladder continence") ~ "Bladder 2"
        or "Item Answer"(record, "H0350 Bladder continence") ~ "Bladder 3"
        or "Item Answer"(record, "H0350 Bladder continence") ~ "Bladder 4" },
      Tuple { name: 'Bowel always incontinent', applies: "Item Answer"(record, "H0400 Bowel continence") ~ "Bowel 3" },
      Tuple { name: 'Communication impaired', applies: "Item Answer"(record, "BB0700 Expression") ~ "Expression 1"
        or "Item Answer"(record, "BB0700 Expression") ~ "Expression 2"
        or "Item Answer"(record, "BB0800 Understanding") ~ "Understanding 1"
        or "Item Answer"(record, "BB0800 Understanding") ~ "Understanding 2" },
      Tuple { name: 'Walking indoors before: dependent', applies: "Item Answer"(record, "GG0100B Walking indoors before") ~ "Dependent before" },
      Tuple { name: 'Walking indoors before: some help', applies: "Item Answer"(record, "GG0100B Walking indoors before") ~ "Some help before" },
      Tuple { name: 'Used wheelchair or scooter', applies: "Admits"(record, "GG0110 Prior device use", "Manual wheelchair")
        or "Admits"(record, "GG0110 Prior device use", "Motorized wheelchair or scooter") },
      Tuple { name: 'Used mechanical lift', applies: "Admits"(record, "GG0110 Prior device use", "Mechanical lift") },
      Tuple { name: 'Chronic respiratory', applies: "Item Answer"(record, "I0050 Primary condition") ~ "Condition 2" },
      Tuple { name: 'Acute and chronic respiratory', applies: "Item Answer"(record, "I0050 Primary condition") ~ "Condition 3" },
      Tuple { name: 'Chronic cardiac', applies: "Item Answer"(record, "I0050 Primary condition") ~ "Condition 4" },
      Tuple { name: 'Other condition', applies: "Item Answer"(record, "I0050 Primary condition") ~ "Condition 5" },
      Tuple { name: 'Stage 2 pressure ulcer', applies: "Item Count"(record, "M0300B1 Stage 2 ulcers") >= 1 },
      Tuple { name: 'Stage 3, 4 or unstageable pressure ulcer', applies: "Item Count"(record, "M0300C1 Stage 3 ulcers") >= 1
        or "Item Count"(record, "M0300D1 Stage 4 ulcers") >= 1
        or "Item Count"(record, "M0300E1 Unstageable, dressing") >= 1
        or "Item Count"(record, "M0300F1 Unstageable, slough") >= 1
        or "Item Count"(record, "M0300G1 Deep tissue injuries") >= 1 },
      Tuple { name: 'High BMI', applies: "BMI"(record) > 50.0 and "BMI"(record) <= 156.0 },
      Tuple { name: 'Low BMI', applies: "BMI"(record) between 12.0 and 19.0 },
      Tuple { name: 'Dialysis or stage 5 kidney disease', applies: "Admits"(record, "Conditions", "I1501 Stage 5 kidney disease")
        or "Admits"(record, "O0110 Treatments on admission", "Dialysis")
        or "Admits"(record, "O0110 Treatments on admission", "Hemodialysis")
        or "Admits"(record, "O0110 Treatments on admission", "Peritoneal dialysis") },
      Tuple { name: 'Sepsis', applies: "Admits"(record, "Conditions", "I2101 Sepsis") },
      Tuple { name: 'Diabetes', applies: "Admits"(record, "Conditions", "I2900 Diabetes") },
      Tuple { name: 'Major lower limb amputation', applies: "Admits"(record, "Conditions", "I4100 Lower limb amputation") },
      Tuple { name: 'Stroke or hemiplegia', applies: "Admits"(record, "Conditions", "I4501 Stroke")
        or "Admits"(record, "Conditions", "I4900 Hemiplegia") },
      Tuple { name: 'Dementia', applies: "Admits"(record, "Conditions", "I4801 Dementia") },
      Tuple { name: 'Paraplegia, incomplete tetraplegia or other spinal cord disorder', applies: "Admits"(record, "Conditions", "I5000 Paraplegia")
        or "Admits"(record, "Conditions", "I5102 Incomplete tetraplegia")
        or "Admits"(record, "Conditions", "I5110 Other spinal cord disorder") },
      Tuple { name: 'Other severe neurological disorder', applies: "Admits"(record, "Conditions", "I5480 Other severe neurological disorder") },
      Tuple { name: 'Bowel sometimes incontinent', applies: "Item Answer"(record, "H0400 Bowel continence") ~ "Bowel 1"
        or "Item Answer"(record, "H0400 Bowel continence") ~ "Bowel 2" },
      Tuple { name: 'Communication mildly impaired', applies: "Item Answer"(record, "BB0700 Expression") ~ "Expression 3"
        or "Item Answer"(record, "BB0800 Understanding") ~ "Understanding 3" },
      Tuple { name: 'Tube or intravenous feeding', applies: "Admits"(record, "K0520 Nutrition on admission", "Intravenous feeding")
        or "Admits"(record, "K0520 Nutrition on admission", "Feeding tube") },
      Tuple { name: 'On ventilator', applies: "Item Answer"(record, "O0150A Invasive mechanical ventilation on admission") ~ "On invasive mechanical ventilation" },
      Tuple { name: 'Peripheral vascular or arterial disease', applies: "Admits"(record, "Conditions", "I0900 Peripheral vascular or arterial disease") },
      Tuple { name: 'Metastatic cancer', applies: "Admits"(record, "Conditions", "I0103 Metastatic cancer") },
      Tuple { name: 'Severe cancer', applies: "Admits"(record, "Conditions", "I0104 Severe cancer") },
      Tuple { name: 'Severe left ventricular dysfunction', applies: "Admits"(record, "Conditions", "I0605 Severe left ventricular dysfunction") },
      Tuple { name: 'Acute renal failure', applies: "Admits"(record, "Conditions", "I1502 Acute renal failure") },
      Tuple { name: 'Central nervous system, opportunistic or bone infection', applies: "Admits"(record, "Conditions", "I2600 Nervous system, opportunistic or bone infection") },
      Tuple { name: 'Paraplegia', applies: "Admits"(record, "Conditions", "I5000 Paraplegia") },
      Tuple { name: 'Incomplete tetraplegia or other spinal cord disorder', applies: "Admits"(record, "Conditions", "I5102 Incomplete tetraplegia")
        or "Admits"(record, "Conditions", "I5110 Other spinal cord disorder") },
      Tuple { name: 'Multiple sclerosis', applies: "Admits"(record, "Conditions", "I5200 Multiple sclerosis") },
      Tuple { name: 'Huntington or Parkinson disease', applies: "Admits"(record, "Conditions", "I5250 Huntington disease")
        or "Admits"(record, "Conditions", "I5300 Parkinson disease") },
      Tuple { name: 'Amyotrophic lateral sclerosis or other neuromuscular disease', applies: "Admits"(record, "Conditions", "I5450 Amyotrophic lateral sclerosis")
        or "Admits"(record, "Conditions", "I5455 Other neuromuscular disease") },
      Tuple { name: 'Kidney transplant', applies: "Admits"(record, "Conditions", "I7103 Kidney transplant") },
      Tuple { name: 'Major organ transplant', applies: "Admits"(record, "Conditions", "I7100 Lung transplant")
        or "Admits"(record, "Conditions", "I7101 Heart transplant")
        or "Admits"(record, "Conditions", "I7102 Liver transplant")
        or "Admits"(record, "Conditions", "I7104 Bone marrow transplant") }
  } ) Finding
    where Finding.applies
    return all Finding.name

// Pounds and inches, to one decimal. Null when either is missing or the height is 0.
define function "BMI"(record ObservationScreeningAssessment):
  First(({ "Measured"(record, "K0200A Height", '[in_i]') }) Height
      where Height > 0.0
      return all Round("Measured"(record, "K0200B Weight", '[lb_av]') * 703.0 / (Height * Height), 1)
  )

// ------------------------------------------------------------------ Functions

define function "Item Components"(record ObservationScreeningAssessment, item Code):
  record.component Component
    where Component.code ~ item

define function "Item Answers"(record ObservationScreeningAssessment, item Code):
  ( ( "Item Components"(record, item) ) Component
      return all Component.value as Concept
  ) Answer
    where Answer is not null

// An LCDS dash carries no answer, so this is null for it, as for an item that is absent.
define function "Item Answer"(record ObservationScreeningAssessment, item Code):
  First("Item Answers"(record, item))

// Whether an item that allows several answers has this one.
define function "Admits"(record ObservationScreeningAssessment, item Code, answer Code):
  exists ( ("Item Answers"(record, item)) Given
      where Given ~ answer
  )

define function "Item Count"(record ObservationScreeningAssessment, item Code):
  First(( "Item Components"(record, item) ) Component
      return all Component.value as Integer
  )

define function "Measured"(record ObservationScreeningAssessment, item Code, unit String):
  First(( ( "Item Components"(record, item) ) Component
        return all Component.value as Quantity
    ) Amount
      where Amount.unit = unit
      return all Amount.value
  )

// An LCDS dash carries no answer, so these return null for it, as for an item that is absent.
define function "Coded Answer"(record ObservationScreeningAssessment, item Code):
  First(record.component Component
      where Component.code ~ item
      return all Component.value as Concept
  )

define function "Date Answer"(record ObservationScreeningAssessment, item Code):
  date from First(record.component Component
      where Component.code ~ item
      return all Component.value as DateTime
  )

// ------------------------------------------------------- Published coefficients

// Table RA-6. First value: Update ID 9, discharges from October 1, 2025 to
// September 30, 2026. Second value: Update ID 10, discharges from October 1, 2026.
define "Expected Score Model":
  { Tuple { covariate: 'Intercept',                                                       values: { 16.4258, 14.61840359 } },
    Tuple { covariate: 'Age under 55',                                                    values: { 1.98024, 1.82497456 } },
    Tuple { covariate: 'Age 55 to 64',                                                    values: { 1.30663, 1.12408465 } },
    Tuple { covariate: 'Age 75 to 84',                                                    values: { -1.15247, -1.19894929 } },
    Tuple { covariate: 'Age 85 or over',                                                  values: { -2.05475, -1.95952972 } },
    Tuple { covariate: 'Admission score',                                                 values: { 0.47532, 0.6419403 } },
    Tuple { covariate: 'Urinary catheter',                                                values: { -0.40984, -0.30575784 } },
    Tuple { covariate: 'Bladder incontinent',                                             values: { -1.39075, -0.87371575 } },
    Tuple { covariate: 'Bowel always incontinent',                                        values: { -1.5462, -1.27788129 } },
    Tuple { covariate: 'Communication impaired',                                          values: { -2.77135, -2.77140542 } },
    Tuple { covariate: 'Walking indoors before: dependent',                               values: { -2.37702, -1.75701808 } },
    Tuple { covariate: 'Walking indoors before: some help',                               values: { -0.52747, -0.19275545 } },
    Tuple { covariate: 'Used wheelchair or scooter',                                      values: { -1.12264, -1.57690788 } },
    Tuple { covariate: 'Used mechanical lift',                                            values: { -2.15332, -2.10924962 } },
    Tuple { covariate: 'Chronic respiratory',                                             values: { -5.59219, -2.72243107 } },
    Tuple { covariate: 'Acute and chronic respiratory',                                   values: { -1.87131, -1.3128781 } },
    Tuple { covariate: 'Chronic cardiac',                                                 values: { -0.55997, -3.58207455 } },
    Tuple { covariate: 'Other condition',                                                 values: { -3.6382, -2.63805583 } },
    Tuple { covariate: 'Chronic respiratory by admission score',                          values: { 0.3514, 0.0933026 } },
    Tuple { covariate: 'Acute and chronic respiratory by admission score',                values: { 0.1122, 0.0715427 } },
    Tuple { covariate: 'Chronic cardiac by admission score',                              values: { 0.1702, 0.23185751 } },
    Tuple { covariate: 'Other condition by admission score',                              values: { 0.2909, 0.19079524 } },
    Tuple { covariate: 'Stage 2 pressure ulcer',                                          values: { -1.043, -1.11307765 } },
    Tuple { covariate: 'Stage 3, 4 or unstageable pressure ulcer',                        values: { -2.06527, -1.78964602 } },
    Tuple { covariate: 'High BMI',                                                        values: { -1.18074, -1.116834 } },
    Tuple { covariate: 'Low BMI',                                                         values: { -0.32253, -0.49653619 } },
    Tuple { covariate: 'Dialysis or stage 5 kidney disease',                              values: { -0.87606, -0.8991902 } },
    Tuple { covariate: 'Sepsis',                                                          values: { -0.12612, -0.02053276 } },
    Tuple { covariate: 'Diabetes',                                                        values: { -0.57041, -0.58467486 } },
    Tuple { covariate: 'Major lower limb amputation',                                     values: { -1.96534, -1.75216493 } },
    Tuple { covariate: 'Stroke or hemiplegia',                                            values: { -2.7153, -2.45351769 } },
    Tuple { covariate: 'Dementia',                                                        values: { -1.09823, -1.3460454 } },
    Tuple { covariate: 'Paraplegia, incomplete tetraplegia or other spinal cord disorder', values: { -4.04738, -4.03859263 } },
    Tuple { covariate: 'Other severe neurological disorder',                              values: { -0.73482, -0.72930383 } } }

// The columns of the four models below.
define "Estimated Items":
  { 'GG0130A', 'GG0130B', 'GG0130C', 'GG0170A', 'GG0170C', 'GG0170D', 'GG0170E', 'GG0170F', 'GG0170I', 'GG0170J', 'GG0170R' }

// Update ID 3 of the published LTCH imputation models for admission items.
define "Admission Estimates Before October 2026":
  { Tuple { covariate: 'Threshold 1',                                                 values: { 1.29859832, 1.80071252, 2.65425525, 1.83018523, 3.75028608, 3.51888664, 4.35201543, 4.153541, 3.55154417, 4.83624108, 2.77797885 } },
    Tuple { covariate: 'Threshold 2',                                                 values: { 1.83674766, 2.40864548, 3.48205808, 2.87621561, 5.45426477, 4.80887789, 5.50188302, 5.43996481, 4.29386865, 6.14941809, 3.3610647 } },
    Tuple { covariate: 'Threshold 3',                                                 values: { 2.55736263, 3.27431679, 4.37205285, 4.22496684, 7.72161468, 6.88935378, 7.56727206, 7.60570191, 5.72905981, 8.13592225, 4.1499167 } },
    Tuple { covariate: 'Threshold 4',                                                 values: { 3.07997482, 3.89943836, 4.92905613, 5.30003269, 9.84280999, 9.19186838, 10.03860421, 9.81206487, 7.55647096, 10.79654666, 5.43875188 } },
    Tuple { covariate: 'Threshold 5',                                                 values: { 4.41700474, 5.40403837, 5.43724351, 5.5501989, 10.48377723, 9.67708154, 10.58339128, 10.42629324, 7.81774768, 11.40655696, 5.82116299 } },
    Tuple { covariate: 'Age under 55',                                                values: { 0.02695262, 0.01097721, 0.09337264, 0.06578809, 0.0381511, -0.01712872, 0.04745401, -0.02979938, 0.05224813, -0.02696314, 0.05606423 } },
    Tuple { covariate: 'Age 55 to 64',                                                values: { 0.0427434, 0.00382444, 0.04325587, 0.04718322, 0.02087651, -0.01193175, 0.01521609, -0.03231677, 0.01229727, -0.01153971, 0.03351647 } },
    Tuple { covariate: 'Age 75 to 84',                                                values: { -0.01686404, -0.02151427, 0.00351697, -0.01031205, -0.00044754, 0.03050175, 0.01737016, -0.01407353, 0.02985763, -0.00752596, -0.1225258 } },
    Tuple { covariate: 'Age 85 or over',                                              values: { -0.05838468, -0.06531102, 0.00258232, -0.04534861, 0.05023074, 0.00268862, 0.11931369, 0.05801308, -0.00785244, -0.02040204, -0.23684483 } },
    Tuple { covariate: 'Urinary catheter',                                            values: { -0.04440787, 0.06134524, -0.37439246, -0.06527807, 0.01912626, -0.01298475, 0.06062201, -0.03785249, -0.07662045, -0.04847368, -0.09559657 } },
    Tuple { covariate: 'Bladder incontinent',                                         values: { 0.00258466, 0.0161582, -0.19763013, -0.0084636, -0.03322175, -0.00716411, 0.04814318, -0.01247238, -0.03339977, 0.06854646, -0.08281156 } },
    Tuple { covariate: 'Bowel always incontinent',                                    values: { -0.05151, -0.09535139, -0.21500034, -0.09822126, -0.06342652, -0.06139431, -0.1063524, -0.10431337, -0.05255049, -0.12366392, 0.02538652 } },
    Tuple { covariate: 'Bowel sometimes incontinent',                                 values: { -0.02728266, 0.05072249, -0.08266871, 0.03141354, -0.0120527, -0.00769255, 0.03119522, -0.04489832, 0.0062936, -0.07978421, 0.06417597 } },
    Tuple { covariate: 'Communication mildly impaired',                               values: { -0.17426908, -0.07313255, 0.01236283, 0.0886383, 0.07180865, 0.04867139, 0.02200878, 0.02667469, 0.00803053, 0.0649771, 0.00031556 } },
    Tuple { covariate: 'Communication impaired',                                      values: { -0.48868322, -0.67105707, -0.13089367, -0.48246048, -0.35025898, -0.11512379, -0.16785883, -0.16848407, -0.14556674, -0.15198796, -0.22771233 } },
    Tuple { covariate: 'Walking indoors before: dependent',                           values: { -0.03706218, -0.21487971, 0.01886595, -0.19940344, -0.13046617, -0.14193331, -0.07961547, -0.11041804, -0.30097021, 0.05533807, -0.06124967 } },
    Tuple { covariate: 'Walking indoors before: some help',                           values: { -0.02192167, -0.12160162, 0.15640188, 0.02278736, -0.0102224, 0.03945955, -0.02113231, -0.0477, -0.03382014, -0.03568981, 0.09812104 } },
    Tuple { covariate: 'Used wheelchair or scooter',                                  values: { 0.06774376, 0.09434152, -0.05200631, 0.06137086, 0.07555285, -0.12046736, 0.05549761, 0.02386733, -0.00159958, -0.0225458, 0.15340286 } },
    Tuple { covariate: 'Used mechanical lift',                                        values: { -0.07823927, -0.02384816, -0.27157959, -0.3086813, -0.23049162, -0.10798283, -0.53413137, -0.10716425, -0.39594655, 0.01566056, -0.05475883 } },
    Tuple { covariate: 'Chronic respiratory',                                         values: { 0.03381669, -0.0232747, -0.08103367, -0.06814801, 0.04862877, 0.01433572, -0.02957327, 0.21298802, -0.09862973, 0.2444454, -0.06222566 } },
    Tuple { covariate: 'Acute and chronic respiratory',                               values: { 0.05397984, 0.01913611, -0.0145396, 0.00506642, -0.00550522, 0.02013372, 0.00583278, -0.01987458, -0.04790754, -0.11949434, 0.09347627 } },
    Tuple { covariate: 'Chronic cardiac',                                             values: { 0.15994294, 0.0662243, -0.00342276, 0.05439465, 0.09005265, -0.03163168, -0.04979183, 0.09150334, 0.0215202, 0.10416911, 0.09508905 } },
    Tuple { covariate: 'Other condition',                                             values: { 0.13451155, 0.10481575, -0.02509082, 0.00893337, 0.03931213, 0.035729, 0.00526956, 0.05356672, -0.04022295, 0.01218952, 0.06539085 } },
    Tuple { covariate: 'Stage 2 pressure ulcer',                                      values: { -0.00621429, -0.00618202, -0.0212983, -0.09543591, -0.0992953, -0.08760649, -0.04194404, -0.05373916, 0.00636589, -0.02458081, -0.07594478 } },
    Tuple { covariate: 'Stage 3, 4 or unstageable pressure ulcer',                    values: { 0.00894209, -0.02461107, -0.06353987, -0.11149316, -0.04067741, -0.07923765, -0.04826941, -0.03929368, -0.05515737, -0.03292601, -0.06821858 } },
    Tuple { covariate: 'High BMI',                                                    values: { 0.17860984, 0.19926522, -0.23178054, -0.19459453, -0.04264914, 0.04310971, -0.04832669, 0.07368139, 0.08776967, -0.09133893, -0.12646796 } },
    Tuple { covariate: 'Low BMI',                                                     values: { -0.0502066, -0.0748089, 0.02604819, 0.11067677, 0.03950034, 0.02750148, 0.0953573, 0.00285049, -0.06017048, 0.00556763, -0.10768425 } },
    Tuple { covariate: 'Tube or intravenous feeding',                                 values: { -0.62811186, 0.0612559, -0.03330407, -0.06545309, -0.00088205, -0.02651861, -0.08417297, 0.02504339, 0.02155266, 0.00624814, -0.10032278 } },
    Tuple { covariate: 'On ventilator',                                               values: { -0.50232965, -0.24968683, -0.15424606, -0.22116101, -0.10284594, -0.09194304, -0.15322387, -0.19038284, 0.09729829, 0.04908184, -0.00947904 } },
    Tuple { covariate: 'Peripheral vascular or arterial disease',                     values: { 0.06201829, 0.00896054, 0.00114186, 0.05178903, 0.05887926, 0.00663607, -0.02986021, -0.02611225, 0.0070491, -0.0346572, 0.0413237 } },
    Tuple { covariate: 'Metastatic cancer',                                           values: { 0.03360174, 0.00034297, 0.0211272, -0.02977347, 0.03410098, -0.00922644, 0.01354754, 0.12089978, -0.03214981, -0.17215155, -0.09419439 } },
    Tuple { covariate: 'Severe cancer',                                               values: { -0.0073702, 0.07866907, 0.04332099, 0.09344008, -0.00915613, 0.02989134, -0.0094958, -0.01386101, 0.05247356, 0.04688933, -0.02546357 } },
    Tuple { covariate: 'Severe left ventricular dysfunction',                         values: { -0.03249447, 0.04044293, 0.00514606, 0.01839108, 0.09461829, 0.01285195, 0.00267292, 0.01381128, 0.06574238, -0.0293791, -0.08055847 } },
    Tuple { covariate: 'Sepsis',                                                      values: { -0.04546581, -0.02236795, 0.02099009, -0.03266384, 0.01042379, 0.00539639, -0.00182932, -0.01113525, 0.02672928, -0.02963381, -0.08401357 } },
    Tuple { covariate: 'Dialysis or stage 5 kidney disease',                          values: { 0.00539746, 0.00422916, -0.08694676, 0.00314423, 0.03336391, -0.03766675, -0.01430598, 0.03500529, -0.10761725, -0.01350548, -0.01288599 } },
    Tuple { covariate: 'Acute renal failure',                                         values: { 0.02699975, -0.01511914, 0.00328724, -0.02087196, -0.009354, -0.03547582, 0.0006252, 0.00971262, 0.01547236, 0.1060778, 0.08996252 } },
    Tuple { covariate: 'Central nervous system, opportunistic or bone infection',     values: { -0.03260769, 0.08669532, 0.0156359, 0.00391547, 0.02201153, -0.02763995, -0.01549773, 0.01402062, 0.05911947, 0.00617211, 0.04209605 } },
    Tuple { covariate: 'Diabetes',                                                    values: { 0.01880235, -0.01673862, -0.02178489, -0.02170773, -0.01108602, -0.04865465, -0.01800677, -0.00838422, 0.0344848, -0.00118962, 0.01909889 } },
    Tuple { covariate: 'Major lower limb amputation',                                 values: { -0.06069912, 0.02976754, -0.00785264, 0.00780193, 0.07051519, -0.36955684, 0.08558394, 0.0595203, -0.18823089, 0.02414621, 0.05429153 } },
    Tuple { covariate: 'Stroke or hemiplegia',                                        values: { -0.08714654, -0.11549499, -0.04086727, -0.11206711, -0.01132258, 0.01798726, -0.0370965, -0.07558608, -0.14752336, 0.00220809, -0.08021417 } },
    Tuple { covariate: 'Dementia',                                                    values: { -0.06134852, -0.12363157, 0.00136806, -0.06939751, 0.00347463, -0.0351504, -0.02507239, 0.0419438, -0.11414741, 0.13352808, 0.12278124 } },
    Tuple { covariate: 'Paraplegia',                                                  values: { 0.07835594, 0.25777182, 0.005498, 0.11462868, 0.02239624, -0.79888101, 0.54244753, -0.01784115, -0.19557145, 0.06444956, 0.24852699 } },
    Tuple { covariate: 'Incomplete tetraplegia or other spinal cord disorder',        values: { -0.22017615, -0.13507391, -0.09276685, -0.27323515, -0.16880541, -0.24109288, -0.06021917, -0.20852104, -0.14806387, -0.05266346, 0.1230829 } },
    Tuple { covariate: 'Multiple sclerosis',                                          values: { -0.05715358, 0.04032999, -0.06067773, -0.27477544, -0.05355676, -0.25755557, -0.1553771, 0.18084287, 0.18634284, 0.16214864, -0.0106372 } },
    Tuple { covariate: 'Huntington or Parkinson disease',                             values: { -0.09470205, -0.1540669, -0.03045406, -0.16726311, -0.06251018, 0.00324924, -0.02737135, -0.07661821, -0.13695868, -0.01480145, -0.08464283 } },
    Tuple { covariate: 'Amyotrophic lateral sclerosis or other neuromuscular disease', values: { -0.15201984, 0.00844543, -0.05066618, -0.06718746, 0.02088667, 0.06374911, -0.12120327, -0.14144112, -0.07164226, -0.02935632, 0.2495147 } },
    Tuple { covariate: 'Other severe neurological disorder',                          values: { -0.03277398, -0.1478484, -0.02189972, -0.02574006, -0.03654058, -0.05394073, -0.08938784, -0.00294865, -0.05691591, -0.12821764, 0.00480753 } },
    Tuple { covariate: 'Kidney transplant',                                           values: { 0.01096018, -0.11658726, -0.01065438, 0.04052559, 0.08553724, 0.14370198, 0.07260689, -0.25346588, 0.20865151, 0.50229094, 0.11013823 } },
    Tuple { covariate: 'Major organ transplant',                                      values: { -0.23207058, 0.15425356, -0.17115239, 0.18364769, 0.12311753, -0.02733417, 0.07503844, -0.11989492, -0.0262063, 0.16448508, -0.31361948 } },
    Tuple { covariate: 'Uses wheelchair',                                             values: { 0.05498724, 0.03118677, -0.07225159, -0.08114044, 0.06084747, -0.2150678, 0.16257773, -0.11774375, 0.0, 0.0, 0.11563961 } },
    Tuple { covariate: 'GG0130A level',                                               values: { 0.0, 0.55880463, 0.0027618, 0.03594273, 0.01019379, -0.00832169, -0.01095827, -0.01198606, -0.00050697, 0.00349769, 0.0215141 } },
    Tuple { covariate: 'GG0130A not attempted',                                       values: { 0.0, 1.24662567, -0.10183103, 0.04426212, -0.01873975, -0.03460596, -0.0841349, -0.18357772, -0.0972688, -0.05464126, 0.0530798 } },
    Tuple { covariate: 'GG0130B level',                                               values: { 0.67133696, 0.0, 0.33245951, 0.1798976, 0.00535206, 0.01897139, 0.03614618, 0.04871365, 0.06140573, 0.01728505, 0.03432816 } },
    Tuple { covariate: 'GG0130B not attempted',                                       values: { 2.51368284, 0.0, 0.99204767, 0.58094881, 0.11813249, 0.18281811, 0.26742331, 0.47184457, 0.30779408, 0.17386981, 0.08628951 } },
    Tuple { covariate: 'GG0130C level',                                               values: { 0.05761395, 0.28790657, 0.0, 0.07987955, 0.00884909, 0.04994463, 0.05456852, 0.21551493, 0.01240343, 0.01049296, 0.02609888 } },
    Tuple { covariate: 'GG0130C not attempted',                                       values: { 0.10104088, 0.73986776, 0.0, 0.1573753, 0.08470801, 0.19477308, 0.33571236, 0.61819617, -0.00393506, -0.09570852, 0.08226518 } },
    Tuple { covariate: 'GG0170A level',                                               values: { 0.10213251, 0.16340942, 0.12836508, 0.0, 0.34459266, 0.05752105, 0.07884285, 0.06808717, 0.05423748, 0.01164642, 0.09794615 } },
    Tuple { covariate: 'GG0170A not attempted',                                       values: { 0.27937534, 0.51204431, 0.45263569, 0.0, 1.21730743, 0.70076751, 1.07338655, 0.86470271, -0.02727796, 0.20453919, 0.44217846 } },
    Tuple { covariate: 'GG0170B level',                                               values: { -0.03138481, 0.12095274, 0.12643811, 0.47831488, 1.13700979, 0.09891329, 0.08500095, 0.00445415, -0.01546419, 0.0608491, 0.0115538 } },
    Tuple { covariate: 'GG0170B not attempted',                                       values: { 0.12962519, 0.11787255, 0.11653578, 0.79135113, 3.13508232, 0.38366356, 0.11415956, -0.13868326, -0.14119121, 0.21773218, -0.02830213 } },
    Tuple { covariate: 'GG0170C level',                                               values: { 0.01997637, -0.09458231, 0.00167315, 0.42128241, 0.0, 0.4700513, 0.18177921, 0.06844947, -0.00393883, -0.06552435, -0.01749851 } },
    Tuple { covariate: 'GG0170C not attempted',                                       values: { -0.03733607, -0.26274387, 0.11475235, 0.62788667, 0.0, 1.54503548, -0.10017968, 0.11198717, 0.1141734, -0.06861939, 0.01288682 } },
    Tuple { covariate: 'GG0170D level',                                               values: { -0.00918439, -0.01457536, 0.02303033, -0.00097409, 0.35115312, 0.0, 0.80835889, 0.29853466, 0.23858567, 0.04535505, 0.03250713 } },
    Tuple { covariate: 'GG0170D not attempted',                                       values: { -0.05178605, -0.08839559, -0.05764164, -0.14645362, 0.4023275, 0.0, 0.79737113, 0.20900593, 0.72505044, 0.01217468, 0.01073549 } },
    Tuple { covariate: 'GG0170E level',                                               values: { 0.01147756, -0.01673867, 0.10912719, 0.01808384, 0.17603979, 0.90660314, 0.0, 1.04746734, 0.20906048, 0.07410698, 0.0803825 } },
    Tuple { covariate: 'GG0170E not attempted',                                       values: { 0.08708385, -0.02717808, 0.30725091, 0.06696556, 0.46472433, 2.20330929, 0.0, 2.46187415, 0.52522034, 0.16368258, 0.28721633 } },
    Tuple { covariate: 'GG0170F level',                                               values: { 0.01680154, -0.0161111, 0.21105966, -0.03001207, 0.02854027, 0.21869472, 0.66386948, 0.0, 0.13453351, 0.0508116, -0.04410398 } },
    Tuple { covariate: 'GG0170F not attempted',                                       values: { 0.52332889, 0.61119141, 0.68449433, 0.33998988, -0.65374631, 0.53119473, 2.37992538, 0.0, 1.49051389, 0.76485626, 0.68920253 } },
    Tuple { covariate: 'GG0170G level',                                               values: { 0.07272324, 0.06182173, 0.06752481, -0.00899108, 0.04007274, 0.09362509, 0.09736233, 0.3216233, -0.21371792, -0.05584324, -0.04515337 } },
    Tuple { covariate: 'GG0170G not attempted',                                       values: { 0.07802499, 0.09765428, 0.0462945, 0.0895235, 0.19420821, 0.31609318, 0.17709933, 0.91326463, -0.62970042, -0.15047661, -0.12393149 } },
    Tuple { covariate: 'GG0170G skipped',                                             values: { -0.40923294, -0.54862603, -0.29950632, -0.26827947, 0.98095605, 0.34711662, -0.68875981, 0.0, -1.73672309, -0.75060348, -0.90023164 } },
    Tuple { covariate: 'GG0170I level',                                               values: { 0.01958572, 0.00665969, -0.00101523, 0.02249026, -0.03906958, 0.12157194, 0.09627042, 0.07396309, 0.0, 0.86510812, 0.03543747 } },
    Tuple { covariate: 'GG0170I not attempted',                                       values: { -0.00325703, -0.40869219, -0.27620015, -0.10936823, 0.14819117, -0.42207579, -0.07347037, 0.51278067, 0.0, 0.0, -0.13322495 } },
    Tuple { covariate: 'GG0170J level',                                               values: { 0.02265215, 0.02673289, 0.00680899, 0.00223583, -0.07006877, -0.00171483, 0.03924295, 0.02499761, 0.75867889, 0.0, -0.05425336 } },
    Tuple { covariate: 'GG0170J not attempted',                                       values: { 0.06861651, 0.11806976, -0.0508079, 0.00346336, -0.23098905, 0.01760817, 0.10035206, 0.09972722, 2.44991244, 0.0, -0.14060226 } },
    Tuple { covariate: 'GG0170J skipped',                                             values: { -3.18900111, -2.09108858, -0.89883075, -1.21336086, -1.59295108, -0.78222937, -0.84924031, 0.46828484, 0.0, 0.0, 0.00890275 } },
    Tuple { covariate: 'GG0170K level',                                               values: { 0.01255964, -0.0157696, 0.04731786, 0.01335357, 0.03251468, -0.01239681, 0.00960615, 0.01016514, -0.03155609, 1.03900565, 0.01805686 } },
    Tuple { covariate: 'GG0170K not attempted',                                       values: { 0.11872609, -0.0740773, 0.11058254, 0.0366, 0.07086378, 0.01135197, 0.06126481, 0.05114592, -0.1899259, 3.73959931, 0.17924097 } },
    Tuple { covariate: 'GG0170K skipped',                                             values: { 2.75485327, 1.94239468, 0.90395943, 0.50566602, 1.56499636, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0 } },
    Tuple { covariate: 'GG0170L level',                                               values: { -0.03987267, -0.00675453, 0.01608035, -0.02663961, -0.00470095, -0.06639993, -0.07190802, -0.0626411, 0.50707689, 0.15602613, 0.05128716 } },
    Tuple { covariate: 'GG0170L not attempted',                                       values: { -0.22037785, -0.08777757, 0.14050334, -0.12577897, -0.0275201, -0.14320875, -0.11835067, -0.18903485, 1.60941509, 0.61579592, 0.0627959 } },
    Tuple { covariate: 'GG0170L skipped',                                             values: { 0.44741487, 0.61203687, 0.39626117, 0.84807333, -0.37116997, 1.32857797, 1.04918849, -0.93505055, 0.0, 0.0, 0.17115188 } },
    Tuple { covariate: 'GG0170M level',                                               values: { 0.01914541, -0.04054449, -0.00168726, 0.04790371, 0.02859197, 0.02660028, -0.01674814, -0.05669627, 0.12369152, 0.03772455, 0.06026611 } },
    Tuple { covariate: 'GG0170M not attempted',                                       values: { 0.45743542, 0.07555467, 0.81446951, 0.73643427, -0.5114606, 1.23731354, -0.57203965, -0.91477572, 1.19906289, 0.13157769, -0.21923559 } },
    Tuple { covariate: 'GG0170N level',                                               values: { -0.04985357, 0.04546993, -0.02683989, -0.05697904, -0.03947337, -0.03577479, -0.06322438, 0.01806917, 0.07815417, 0.05507287, -0.03757082 } },
    Tuple { covariate: 'GG0170N not attempted',                                       values: { -0.03067907, 0.07026783, -0.20377251, -0.14601634, 0.21031133, -0.12036255, -0.05302866, 0.26029314, -0.34465668, 0.12411805, -0.16081879 } },
    Tuple { covariate: 'GG0170N skipped',                                             values: { -0.46426838, -0.08205996, -0.84699904, -0.71542289, 0.69483382, -1.27968405, 0.53875658, 0.95951537, -1.1376532, 0.09839698, 0.13910641 } },
    Tuple { covariate: 'GG0170O level',                                               values: { 0.03887845, 0.01099729, 0.0314761, 0.01191465, 0.06942846, 0.02217405, 0.05283644, 0.01889695, -0.10689354, 0.04548633, -0.0327752 } },
    Tuple { covariate: 'GG0170O not attempted',                                       values: { 0.04507249, -0.04556218, -0.06674076, -0.01238523, 0.21745036, 0.08457176, 0.19756834, 0.15685813, -0.61019051, -0.06954289, -0.25237311 } },
    Tuple { covariate: 'GG0170P level',                                               values: { 0.05314895, 0.09381488, 0.03095607, 0.07962431, -0.0225758, 0.00861021, -0.00545515, 0.01201524, -0.03979679, -0.03254068, -0.01922585 } },
    Tuple { covariate: 'GG0170P not attempted',                                       values: { 0.21400008, 0.22342699, -0.02794131, 0.18052434, 0.092005, 0.08941581, 0.05685313, 0.1402258, -0.13475975, -0.05200146, 0.0035399 } },
    Tuple { covariate: 'GG0170R level',                                               values: { 0.00917062, -0.01646281, 0.01169594, 0.03709817, 0.00192568, 0.03454692, 0.05703735, -0.02290741, 0.04426906, -0.01151212, 0.0 } },
    Tuple { covariate: 'GG0170R not attempted',                                       values: { 0.06151713, -0.0152302, -0.03034329, 0.11929759, 0.10134627, 0.08216749, 0.15984558, -0.04848544, 0.37852474, 0.05009396, 0.0 } },
    Tuple { covariate: 'GG0170R skipped',                                             values: { 0.11907864, -0.09851292, 0.18853877, 0.09240218, 0.16707085, -0.12749038, 0.29340074, 0.03726801, 0.10321914, 0.25584221, 0.0 } },
    Tuple { covariate: 'GG0170S level',                                               values: { 0.01272891, 0.0201849, 0.03831255, -0.00657325, 0.03889379, -0.09183832, 0.09933228, 0.05533093, -0.04930784, 0.0549632, 1.01082439 } },
    Tuple { covariate: 'GG0170S not attempted',                                       values: { 0.0197642, 0.0526658, 0.12781745, -0.01866627, 0.02122824, -0.17124314, 0.1728289, 0.10536347, -0.21453352, 0.05184996, 2.97179789 } } }

// Update ID 4 of the published LTCH imputation models for admission items.
define "Admission Estimates From October 2026":
  { Tuple { covariate: 'Threshold 1',                                                 values: { 1.15209522, 1.81309405, 2.51869247, 1.81337451, 3.78031226, 3.44003045, 4.37878385, 4.03646816, 3.56478049, 4.67832722, 2.8388 } },
    Tuple { covariate: 'Threshold 2',                                                 values: { 1.70091469, 2.42764261, 3.36320402, 2.8545282, 5.45613421, 4.73414129, 5.539097, 5.2492203, 4.44074431, 6.20155868, 3.4355 } },
    Tuple { covariate: 'Threshold 3',                                                 values: { 2.41820675, 3.3091482, 4.26127975, 4.21983963, 7.69479801, 6.86135549, 7.62202491, 7.29077417, 6.01651899, 8.21929283, 4.2837 } },
    Tuple { covariate: 'Threshold 4',                                                 values: { 2.88816125, 3.86073521, 4.77934726, 5.22986968, 9.73282716, 9.07772362, 10.03604416, 9.31118106, 8.00423162, 11.14982217, 5.6769 } },
    Tuple { covariate: 'Threshold 5',                                                 values: { 4.22391038, 5.32169123, 5.24760381, 5.43851268, 10.26471856, 9.52251097, 10.55669942, 9.82893897, 8.28491784, 11.74752187, 6.0611 } },
    Tuple { covariate: 'Age under 55',                                                values: { 0.01642573, 0.03256125, 0.09139899, 0.02087189, 0.05692004, 0.03172127, 0.03069643, -0.00883084, -0.06884247, -0.00722678, 0.0383 } },
    Tuple { covariate: 'Age 55 to 64',                                                values: { 0.02608936, 0.01958506, 0.05236546, 0.04265317, 0.01600817, 0.00442347, 0.01801251, -0.0332087, -0.03801601, 0.00072983, 0.051 } },
    Tuple { covariate: 'Age 75 to 84',                                                values: { -0.05508974, -0.00006067, 0.00041488, -0.0241318, -0.03422727, 0.02996104, 0.01761798, 0.03134142, -0.01499166, -0.01165643, -0.091 } },
    Tuple { covariate: 'Age 85 or over',                                              values: { -0.04938944, -0.04122517, 0.01033711, -0.01148821, 0.03761067, 0.04105244, 0.05021916, 0.08057907, 0.04815166, -0.02380703, -0.1612 } },
    Tuple { covariate: 'Urinary catheter',                                            values: { -0.03473002, 0.04286385, -0.36322537, -0.0817412, 0.00050485, -0.05505172, -0.01380246, -0.07548453, -0.11795611, -0.07740455, -0.0426 } },
    Tuple { covariate: 'Bladder incontinent',                                         values: { 0.01145075, -0.02052886, -0.17997237, -0.01712519, -0.02299247, -0.03734723, -0.01016852, -0.01131323, -0.07857651, 0.01077859, -0.0399 } },
    Tuple { covariate: 'Bowel always incontinent',                                    values: { -0.04966533, -0.14641997, -0.19616701, -0.10218902, -0.03693603, -0.07694879, -0.07245775, -0.09287537, -0.12029072, -0.04352451, 0.0793 } },
    Tuple { covariate: 'Bowel sometimes incontinent',                                 values: { -0.02308581, 0.03278469, -0.03639772, 0.01887129, 0.05120636, 0.03883559, 0.04131209, -0.08489025, -0.05442143, -0.01127658, 0.0533 } },
    Tuple { covariate: 'Communication mildly impaired',                               values: { -0.16507975, -0.05396309, 0.03059055, 0.10188954, 0.06996913, 0.05307656, -0.00555439, 0.02963279, -0.01646955, -0.04470273, 0.0325 } },
    Tuple { covariate: 'Communication impaired',                                      values: { -0.49875614, -0.69848593, -0.13466416, -0.48450021, -0.30535395, -0.11926142, -0.14469025, -0.16915691, -0.2340357, -0.08393262, -0.3573 } },
    Tuple { covariate: 'Walking indoors before: dependent',                           values: { 0.05364647, -0.20325978, 0.00350208, -0.19881564, -0.14708644, -0.1430875, -0.06482234, -0.11738044, -0.16070314, 0.10093982, -0.2863 } },
    Tuple { covariate: 'Walking indoors before: some help',                           values: { -0.01174805, -0.06751328, 0.12393369, 0.02699484, -0.02360273, 0.02014774, -0.01592168, -0.05589946, -0.03272249, 0.06845539, 0.0405 } },
    Tuple { covariate: 'Used wheelchair or scooter',                                  values: { 0.0492458, 0.07008819, -0.04785465, 0.00893709, 0.08688862, -0.03960612, 0.06639348, 0.02787925, -0.08257045, -0.15442035, 0.1931 } },
    Tuple { covariate: 'Used mechanical lift',                                        values: { -0.15140535, 0.02239908, -0.12923918, -0.25192859, -0.20516968, -0.12225385, -0.53021382, -0.1219988, -0.07348527, -0.04635851, 0.0295 } },
    Tuple { covariate: 'Chronic respiratory',                                         values: { 0.13503541, 0.0261506, 0.00326712, -0.08603082, -0.01631915, -0.03776115, 0.19993422, -0.08778537, 0.13222386, -0.03557655, -0.2928 } },
    Tuple { covariate: 'Acute and chronic respiratory',                               values: { 0.08947273, -0.01961896, 0.03032332, 0.01280034, 0.02686258, 0.00357227, 0.02752723, 0.07555997, 0.05785909, -0.13731893, 0.3115 } },
    Tuple { covariate: 'Chronic cardiac',                                             values: { 0.11188944, 0.09918997, 0.13986392, 0.05118457, 0.11094361, -0.13122019, 0.15064079, -0.01462967, -0.04621743, 0.00762047, 0.4576 } },
    Tuple { covariate: 'Other condition',                                             values: { 0.08001263, 0.11199767, -0.00313117, 0.01054827, 0.01851814, -0.06205094, 0.01491427, 0.05091339, 0.02371697, -0.04577095, 0.2621 } },
    Tuple { covariate: 'Stage 2 pressure ulcer',                                      values: { -0.03675033, 0.01651914, 0.02464144, -0.09240149, -0.03119479, -0.02818008, -0.03187718, -0.00776914, 0.00594218, -0.00480053, 0.073 } },
    Tuple { covariate: 'Stage 3, 4 or unstageable pressure ulcer',                    values: { -0.02015896, -0.00691287, -0.10152364, -0.12576263, -0.0166775, -0.06893215, -0.02114311, -0.01859457, -0.0431776, 0.09329852, 0.0511 } },
    Tuple { covariate: 'High BMI',                                                    values: { 0.13007517, 0.22033694, -0.24599654, -0.24536924, -0.00650303, -0.01321136, -0.04088995, -0.00034047, 0.13411791, 0.04107716, -0.2043 } },
    Tuple { covariate: 'Low BMI',                                                     values: { -0.07816776, -0.06786752, 0.0132403, 0.14133469, 0.03900548, -0.01396889, 0.0427115, 0.03476534, 0.00570586, -0.09376992, -0.0279 } },
    Tuple { covariate: 'Tube or intravenous feeding',                                 values: { -0.57654727, 0.00880708, -0.00909976, -0.02007248, -0.0316958, -0.05676062, -0.04304731, -0.01035458, -0.03685065, 0.06136813, -0.1282 } },
    Tuple { covariate: 'On ventilator',                                               values: { -0.52863744, -0.26359079, -0.16279603, -0.27495984, -0.11176159, -0.15237377, -0.23504358, -0.15534767, 0.00389182, -0.180664, 0.1724 } },
    Tuple { covariate: 'Peripheral vascular or arterial disease',                     values: { 0.00787444, -0.00265993, 0.02980495, -0.02111502, 0.04686068, -0.01353338, -0.04324881, -0.03774626, -0.12880557, -0.07755809, -0.0342 } },
    Tuple { covariate: 'Metastatic cancer',                                           values: { -0.02130508, 0.03539368, 0.03658161, 0.03027274, 0.02814761, 0.04241984, 0.05893089, -0.01422588, 0.01443051, -0.0174859, -0.0212 } },
    Tuple { covariate: 'Severe cancer',                                               values: { 0.00668333, 0.05973727, 0.0298039, 0.07800725, -0.04421131, 0.07289994, -0.01236334, -0.0391948, 0.04480968, 0.03943683, -0.1817 } },
    Tuple { covariate: 'Severe left ventricular dysfunction',                         values: { 0.01095664, 0.04059642, 0.06262735, -0.00820223, 0.00363401, 0.05882792, 0.07391219, -0.1262039, -0.06203036, 0.00480332, 0.0066 } },
    Tuple { covariate: 'Sepsis',                                                      values: { 0.02351194, -0.02389243, 0.02560146, -0.06364498, -0.02325776, -0.03080702, 0.00978015, -0.05113367, 0.00060225, 0.02301776, 0.0155 } },
    Tuple { covariate: 'Dialysis or stage 5 kidney disease',                          values: { -0.02336259, -0.01291857, -0.09170884, 0.00266307, 0.0117851, -0.01335521, -0.04621142, -0.0432363, -0.01360834, 0.05893945, 0.0333 } },
    Tuple { covariate: 'Acute renal failure',                                         values: { -0.03161095, -0.02989647, -0.01319243, -0.01629617, 0.02289661, -0.02736234, -0.00889223, 0.05907025, -0.03772276, -0.01732254, 0.026 } },
    Tuple { covariate: 'Central nervous system, opportunistic or bone infection',     values: { 0.00569876, 0.05381451, 0.00436097, 0.01525699, 0.02113089, -0.02386345, -0.02619088, -0.01615492, -0.03714065, 0.05032533, -0.0836 } },
    Tuple { covariate: 'Diabetes',                                                    values: { 0.03339027, -0.00205201, -0.01708085, -0.00041463, 0.0028403, -0.03522193, -0.04377797, -0.01951054, -0.00369048, -0.03087401, -0.0173 } },
    Tuple { covariate: 'Major lower limb amputation',                                 values: { 0.02739057, 0.04984073, -0.03174679, 0.02394672, 0.09329845, -0.26651131, 0.15398362, 0.01883115, -0.15155765, 0.15821426, 0.123 } },
    Tuple { covariate: 'Stroke or hemiplegia',                                        values: { -0.17141855, -0.13118675, -0.03347777, -0.11786334, -0.05138032, -0.06421069, -0.06143744, -0.02419985, -0.16852806, -0.03398026, -0.2346 } },
    Tuple { covariate: 'Dementia',                                                    values: { -0.12220013, -0.17442813, 0.04610494, -0.05623259, 0.01737997, -0.00409979, 0.0383174, -0.02026479, 0.06127133, -0.005279, -0.0826 } },
    Tuple { covariate: 'Paraplegia',                                                  values: { 0.07684781, 0.22807166, 0.00387312, -0.00475745, 0.0020477, -0.9642254, 0.55890527, 0.01710588, -0.48766249, -0.30069447, 0.0396 } },
    Tuple { covariate: 'Incomplete tetraplegia or other spinal cord disorder',        values: { -0.25382103, -0.15532842, -0.06935703, -0.24168826, -0.16156763, -0.11534946, -0.10750991, -0.16954554, -0.13554456, 0.11449569, -0.0465 } },
    Tuple { covariate: 'Multiple sclerosis',                                          values: { -0.09940447, -0.10245475, -0.08845945, -0.16138269, -0.36126927, -0.04985648, -0.19520433, -0.22980642, 0.09453925, -0.20780414, -0.2332 } },
    Tuple { covariate: 'Huntington or Parkinson disease',                             values: { -0.09162626, -0.11971722, -0.05066595, -0.1144407, -0.11355857, -0.00514268, -0.08759974, -0.01422039, 0.10375922, -0.06519613, 0.2272 } },
    Tuple { covariate: 'Amyotrophic lateral sclerosis or other neuromuscular disease', values: { -0.06532668, 0.01900403, -0.07360142, -0.06531775, -0.00874781, -0.01120617, 0.0497933, 0.13903888, 0.15128534, -0.26247053, -0.249 } },
    Tuple { covariate: 'Other severe neurological disorder',                          values: { -0.0552452, -0.09225511, -0.04575044, -0.02968319, -0.00347809, -0.013829, -0.08330624, -0.05371037, 0.03891226, 0.00410292, 0.0721 } },
    Tuple { covariate: 'Kidney transplant',                                           values: { -0.09607689, -0.00154579, -0.01531085, 0.11343367, 0.11668751, -0.04008016, 0.07420926, 0.08540885, -0.03597362, -0.0516664, -0.9424 } },
    Tuple { covariate: 'Major organ transplant',                                      values: { -0.11013052, 0.17614966, -0.12753225, 0.11731423, 0.19190458, -0.17421245, -0.00824581, 0.13643076, 0.15635816, 0.04576797, -0.3813 } },
    Tuple { covariate: 'Uses wheelchair',                                             values: { 0.02162951, 0.00583143, -0.06267095, -0.03915541, -0.03142633, -0.23772145, 0.10798805, -0.01972772, 0.0, 0.0, 0.0 } },
    Tuple { covariate: 'GG0130A level',                                               values: { 0.0, 0.53731081, 0.01455786, 0.03275034, 0.02430152, -0.02494366, -0.00449077, 0.02009451, 0.00209065, -0.01497907, -0.0407 } },
    Tuple { covariate: 'GG0130A not attempted',                                       values: { 0.0, 1.24023241, -0.0707335, 0.04499188, 0.08414602, -0.07181989, -0.05880234, 0.0123473, -0.04552276, -0.17072553, -0.2491 } },
    Tuple { covariate: 'GG0130B level',                                               values: { 0.64737862, 0.0, 0.3131811, 0.18847707, 0.01329668, 0.0362116, 0.04110735, 0.03800891, 0.04210817, 0.02903749, 0.0697 } },
    Tuple { covariate: 'GG0130B not attempted',                                       values: { 2.26809674, 0.0, 1.00734614, 0.54759315, 0.09367543, 0.16906213, 0.16510687, 0.21378971, 0.30198073, 0.01811775, 0.2913 } },
    Tuple { covariate: 'GG0130C level',                                               values: { 0.07714495, 0.28264988, 0.0, 0.09483755, 0.00342877, 0.07782747, 0.04845841, 0.19761882, 0.06280329, 0.00102758, 0.038 } },
    Tuple { covariate: 'GG0130C not attempted',                                       values: { 0.1994641, 0.81625492, 0.0, 0.27995183, 0.1158948, 0.30189746, 0.44701636, 0.70272618, 0.26786578, -0.02853823, 0.2299 } },
    Tuple { covariate: 'GG0170A level',                                               values: { 0.10654561, 0.17720479, 0.14358149, 0.0, 0.3413578, 0.03001063, 0.0749375, 0.03965772, 0.07141009, 0.00056559, 0.0679 } },
    Tuple { covariate: 'GG0170A not attempted',                                       values: { 0.2872246, 0.53840424, 0.5170214, 0.0, 0.9391366, 0.6522086, 0.82764715, 0.3960739, 0.22192947, 0.21837589, 0.0511 } },
    Tuple { covariate: 'GG0170B level',                                               values: { -0.03555557, 0.09426443, 0.12824737, 0.48303236, 1.05422029, 0.12499489, 0.0601289, 0.01078949, -0.01176867, -0.02455557, -0.0427 } },
    Tuple { covariate: 'GG0170B not attempted',                                       values: { 0.03962577, 0.09353428, 0.12518043, 0.83614248, 2.91754453, 0.612755, 0.02765313, 0.03094731, -0.086127, -0.44217423, -0.0474 } },
    Tuple { covariate: 'GG0170C level',                                               values: { 0.05242609, -0.082234, -0.01570445, 0.40838791, 0.0, 0.46392613, 0.20347889, 0.06096148, 0.00473581, 0.01371988, 0.0472 } },
    Tuple { covariate: 'GG0170C not attempted',                                       values: { 0.08496201, -0.25462273, 0.04150753, 0.59838312, 0.0, 1.35371452, -0.05362058, 0.11487468, -0.08524991, 0.19483421, 0.1414 } },
    Tuple { covariate: 'GG0170D level',                                               values: { -0.03948404, -0.01829675, 0.07031523, -0.03255501, 0.35752262, 0.0, 0.80001409, 0.26535613, 0.24838008, 0.02758736, -0.0311 } },
    Tuple { covariate: 'GG0170D not attempted',                                       values: { -0.09487419, -0.09130161, 0.08322816, -0.20621463, 0.3686688, 0.0, 0.72901953, 0.09560898, 0.16254242, -0.16560308, -0.0521 } },
    Tuple { covariate: 'GG0170E level',                                               values: { 0.00455686, -0.00363254, 0.09233702, 0.02297417, 0.19978687, 0.90942617, 0.0, 0.99183765, 0.29332849, 0.1308953, 0.1262 } },
    Tuple { covariate: 'GG0170E not attempted',                                       values: { 0.08943768, 0.01052111, 0.30230795, 0.08725805, 0.52093585, 2.17776736, 0.0, 2.23386056, 1.02555861, 0.49057192, 0.1986 } },
    Tuple { covariate: 'GG0170F level',                                               values: { 0.02192361, -0.02601359, 0.19995688, -0.01940555, 0.02303395, 0.16935239, 0.63388218, 0.0, 0.12963375, 0.1125833, 0.0096 } },
    Tuple { covariate: 'GG0170F not attempted',                                       values: { 0.42106206, 0.08937097, 1.13337524, 0.17897833, 0.21341021, 1.07900788, 0.76554683, 0.0, 0.88987078, 0.49097242, 0.4544 } },
    Tuple { covariate: 'GG0170G level',                                               values: { 0.0375733, 0.06481403, 0.02414033, -0.0296576, 0.06217281, 0.05236061, 0.12481708, 0.29458285, -0.13009042, -0.10064483, -0.0349 } },
    Tuple { covariate: 'GG0170G not attempted',                                       values: { 0.0159031, 0.09388781, -0.05978301, 0.06518483, 0.24683361, 0.17163581, 0.37888863, 0.89768391, -0.33385324, -0.4282007, -0.0775 } },
    Tuple { covariate: 'GG0170G skipped',                                             values: { -0.33859869, -0.0497308, -0.86243125, -0.08330066, 0.16732956, -0.43223724, 1.06096053, 0.0, -0.88456188, -0.37085389, -0.5086 } },
    Tuple { covariate: 'GG0170I level',                                               values: { 0.0144886, 0.01137306, 0.03259081, 0.02991867, -0.00954827, 0.14339851, 0.07378125, 0.08202228, 0.0, 1.02350311, 0.0 } },
    Tuple { covariate: 'GG0170I not attempted',                                       values: { 0.17106776, 0.18465167, -0.4441738, 0.17825121, 0.16286043, 0.58063621, -0.03852919, 0.03906865, 0.0, 0.0, 0.0 } },
    Tuple { covariate: 'GG0170J level',                                               values: { -0.03979059, 0.02967581, -0.01051927, -0.01192518, -0.01641261, -0.01285176, 0.0649243, 0.03665791, 0.7913234, 0.0, 0.0 } },
    Tuple { covariate: 'GG0170J not attempted',                                       values: { -0.10940617, 0.22912281, -0.06807558, 0.01878093, -0.04320125, 0.00219483, 0.19822076, 0.09584106, 2.49912103, 0.0, 0.0 } },
    Tuple { covariate: 'GG0170J skipped',                                             values: { -0.11064852, 0.26382629, -3.01679196, -0.23303561, 0.64524119, -1.38692386, -0.81101796, -1.50607078, 0.0, 0.0, 0.0 } },
    Tuple { covariate: 'GG0170K level',                                               values: { 0.03544216, 0.04511253, 0.06047823, -0.01248921, 0.04534371, 0.01077597, 0.05003849, 0.01456955, -0.06964782, 0.97302715, 0.0 } },
    Tuple { covariate: 'GG0170K not attempted',                                       values: { 0.05573364, 0.12862618, 0.19094553, -0.11908686, 0.11189451, 0.06983321, 0.12404506, 0.06197199, -0.21601075, 3.35713453, 0.0 } },
    Tuple { covariate: 'GG0170K skipped',                                             values: { -0.00686183, 0.30375022, 2.36036353, 0.09212285, -0.2795461, 2.13971587, 1.13307443, 1.67636568, 0.0, 0.0, 0.0 } },
    Tuple { covariate: 'GG0170L level',                                               values: { 0.02892873, -0.00931576, -0.00948192, 0.01456021, -0.00571212, -0.00071005, -0.12400398, -0.04887015, 0.41237274, 0.16996823, 0.0 } },
    Tuple { covariate: 'GG0170L not attempted',                                       values: { 0.08769931, -0.12862535, -0.07663333, 0.10045153, 0.00553941, 0.05619469, -0.3037577, -0.08953375, 1.35513023, 0.6925928, 0.0 } },
    Tuple { covariate: 'GG0170L skipped',                                             values: { -0.02421902, -0.41957259, 1.20023889, 0.04822467, -0.44364825, -0.93543578, -0.2066458, -0.04165039, 0.0, 0.0, 0.0 } },
    Tuple { covariate: 'GG0170M level',                                               values: { -0.0315984, 0.04485507, 0.01235249, -0.00228875, -0.07294108, 0.02554191, 0.08276215, -0.03785727, 0.04771395, -0.00064743, 0.1034 } },
    Tuple { covariate: 'GG0170M not attempted',                                       values: { -5.30819609, 0.67285586, 3.02148898, 0.47500723, -0.61409828, -0.41212843, -0.10664585, -0.8190008, -0.50982555, 0.11303508, -0.8024 } },
    Tuple { covariate: 'GG0170N level',                                               values: { 0.02490094, -0.07328081, 0.01164244, -0.00489536, 0.00512194, -0.04398382, -0.12656472, 0.00580226, 0.04159109, 0.08833092, -0.1495 } },
    Tuple { covariate: 'GG0170N not attempted',                                       values: { 5.00069302, -1.19291178, -2.83861483, -0.33791249, 0.26847592, 0.51880754, 0.51756044, 0.7878465, 0.60715141, 0.58920305, 0.3029 } },
    Tuple { covariate: 'GG0170N skipped',                                             values: { 10.17890067, -1.72905811, -5.77369958, -0.82893951, 0.63240776, 1.09511073, 0.84537877, 1.49593722, 1.13843714, 0.60823348, 1.0974 } },
    Tuple { covariate: 'GG0170O level',                                               values: { 0.03455967, 0.00071108, -0.00383272, 0.00986721, 0.06376115, 0.03447061, 0.04660341, 0.02019069, -0.04848747, 0.01428239, -0.0331 } },
    Tuple { covariate: 'GG0170O not attempted',                                       values: { -0.05273254, -0.07751086, -0.23460634, 0.04108585, 0.28298996, 0.04575605, 0.1280706, 0.07828891, -0.42141641, -0.00619023, 0.0755 } },
    Tuple { covariate: 'GG0170O skipped',                                             values: { -4.82693838, 0.88605132, 2.7027719, 0.31061473, -0.07508431, -0.70554902, -0.81772505, -0.66747161, -0.85385229, -0.46075274, -0.5768 } },
    Tuple { covariate: 'GG0170P level',                                               values: { 0.05396187, 0.09007191, 0.02761824, 0.08752269, -0.0338371, -0.00412055, 0.01020913, 0.01255597, -0.02816684, -0.02144212, 0.0327 } },
    Tuple { covariate: 'GG0170P not attempted',                                       values: { 0.21621576, 0.24049068, -0.04777523, 0.17605739, 0.04215124, 0.04340494, 0.11918908, 0.0954719, -0.00508331, -0.14222233, 0.2371 } },
    Tuple { covariate: 'GG0170R level',                                               values: { -0.05969519, 0.01247451, 0.00795844, 0.0250461, 0.03901771, -0.05736314, 0.06367713, 0.02919309, 0.0, 0.0, 0.0 } },
    Tuple { covariate: 'GG0170R not attempted',                                       values: { -0.21244379, 0.10128363, -0.0381345, 0.08049347, 0.35853815, -0.16911684, 0.13958901, 0.08854027, 0.0, 0.0, 0.0 } },
    Tuple { covariate: 'GG0170R skipped',                                             values: { 0.03753583, -0.09407308, 0.12096514, 0.07736514, 0.13620144, -0.15238324, 0.30565631, 0.06883749, 0.0, 0.0, 0.0 } },
    Tuple { covariate: 'GG0170S level',                                               values: { 0.05794174, -0.01233947, 0.01460468, 0.00589985, 0.00442169, -0.01251756, 0.08984554, -0.00411008, 0.0, 0.0, 1.0675 } },
    Tuple { covariate: 'GG0170S not attempted',                                       values: { 0.18746219, -0.02769878, 0.03504314, 0.01047654, -0.21633748, 0.00591273, 0.18784161, 0.05420213, 0.0, 0.0, 3.2318 } } }

// Update ID 3 of the published LTCH imputation models for discharge items.
define "Discharge Estimates Before October 2026":
  { Tuple { covariate: 'Threshold 1',                                                 values: { 1.38932183, 2.015036, 2.79960948, 2.18832241, 3.74033296, 3.27155496, 4.67497583, 4.15148617, 4.06865219, 5.29494436, 2.93795705 } },
    Tuple { covariate: 'Threshold 2',                                                 values: { 1.90126315, 2.62655988, 3.63879787, 3.25855012, 5.51447032, 4.50929615, 5.70424166, 5.29310126, 4.86036834, 6.2659719, 3.63061535 } },
    Tuple { covariate: 'Threshold 3',                                                 values: { 2.61603678, 3.47218144, 4.50774592, 4.64586428, 7.80168687, 6.56176793, 7.75467215, 7.24033636, 6.62353719, 8.39273907, 4.65414961 } },
    Tuple { covariate: 'Threshold 4',                                                 values: { 3.14011365, 4.05176066, 5.17835251, 5.77253329, 10.08613192, 8.8091981, 10.31409028, 9.48630338, 9.305416, 11.71601766, 6.24601375 } },
    Tuple { covariate: 'Threshold 5',                                                 values: { 4.70173696, 5.72477598, 5.70272095, 6.05891396, 10.83600954, 9.41010774, 10.99238033, 10.11561256, 9.84269437, 12.64486852, 6.76280705 } },
    Tuple { covariate: 'Age under 55',                                                values: { 0.02286518, 0.03030562, 0.13356966, 0.04193885, 0.05495291, 0.01012677, 0.09471519, 0.06658887, -0.00746623, -0.0005464, 0.04959499 } },
    Tuple { covariate: 'Age 55 to 64',                                                values: { 0.01103336, 0.04060433, 0.06871046, 0.03800352, 0.03533035, 0.01466794, 0.01439172, -0.00133636, 0.00040387, -0.02363158, 0.02845091 } },
    Tuple { covariate: 'Age 75 to 84',                                                values: { -0.06624673, -0.02141357, -0.02677337, -0.00523294, -0.00630895, 0.0114259, -0.01934796, 0.04365334, -0.00403383, 0.06445992, -0.04472506 } },
    Tuple { covariate: 'Age 85 or over',                                              values: { -0.16234174, -0.10904324, -0.03663015, -0.05354334, -0.01260101, -0.01602833, 0.07195754, 0.03771309, -0.05160864, 0.07170994, 0.01352343 } },
    Tuple { covariate: 'Urinary catheter',                                            values: { -0.0266358, 0.00491359, -0.23448614, 0.03227714, -0.03826227, -0.02453704, 0.04378849, 0.0232962, -0.02030843, -0.00046405, 0.06015389 } },
    Tuple { covariate: 'Bladder incontinent',                                         values: { 0.00226786, -0.04448002, -0.18728604, 0.0095996, -0.05749643, -0.00657198, 0.03276926, -0.04171119, -0.02045397, -0.02690937, -0.00112705 } },
    Tuple { covariate: 'Bowel always incontinent',                                    values: { -0.03159532, -0.08225825, -0.1218868, 0.01171892, -0.0318307, -0.00354027, -0.00791652, -0.02301197, -0.05129071, 0.0026282, -0.03530983 } },
    Tuple { covariate: 'Bowel sometimes incontinent',                                 values: { -0.04501023, -0.05732977, -0.04515964, -0.00372959, -0.06540776, -0.03555336, -0.00875283, 0.01577964, -0.03083424, -0.00679139, -0.01120304 } },
    Tuple { covariate: 'Communication mildly impaired',                               values: { -0.10684232, -0.02620565, -0.02805858, 0.03849656, 0.03565329, 0.03388703, -0.01002588, 0.02858729, -0.00010674, 0.00058805, 0.00307875 } },
    Tuple { covariate: 'Communication impaired',                                      values: { -0.28801126, -0.37559495, -0.00403765, -0.12435609, -0.10586865, 0.01186949, -0.02020334, -0.04770467, -0.08077074, -0.01610119, -0.11330148 } },
    Tuple { covariate: 'Walking indoors before: dependent',                           values: { -0.04610055, -0.12600219, -0.0002162, -0.14219111, -0.09189212, -0.04281737, -0.08008877, -0.05351016, -0.0573442, -0.06121927, -0.04540827 } },
    Tuple { covariate: 'Walking indoors before: some help',                           values: { -0.00600762, -0.11018549, 0.03791449, 0.01959566, -0.04920455, 0.04274871, 0.00150949, -0.03615939, -0.00654539, -0.06871941, -0.08791493 } },
    Tuple { covariate: 'Used wheelchair or scooter',                                  values: { 0.01011777, 0.12159486, -0.06741097, 0.03090835, 0.05263662, -0.01139111, 0.05409517, 0.03693091, 0.03557577, 0.04449135, 0.08084129 } },
    Tuple { covariate: 'Used mechanical lift',                                        values: { -0.02452466, 0.04789535, -0.14743463, -0.21259348, -0.12584902, -0.02194269, -0.49332394, -0.17113973, -0.03285286, 0.13502794, 0.03395918 } },
    Tuple { covariate: 'Chronic respiratory',                                         values: { -0.02175635, -0.0438292, -0.0602553, -0.03084932, 0.00687874, 0.00092364, -0.04531583, -0.00627011, -0.04507397, 0.1196692, 0.0975445 } },
    Tuple { covariate: 'Acute and chronic respiratory',                               values: { 0.05932815, -0.09385612, -0.0188391, -0.00871527, -0.0287179, -0.00261419, 0.00311107, 0.00106504, 0.00339326, 0.05654845, -0.08119861 } },
    Tuple { covariate: 'Chronic cardiac',                                             values: { 0.0855549, -0.00771151, -0.12016764, -0.09695111, -0.02444775, -0.07743963, 0.0546835, 0.04020815, 0.05676836, -0.00310563, 0.140517 } },
    Tuple { covariate: 'Other condition',                                             values: { 0.06991787, 0.04147878, -0.04526468, 0.00192841, -0.00778482, -0.02971431, 0.02774936, 0.02530154, 0.01664522, 0.0604304, 0.03826623 } },
    Tuple { covariate: 'Stage 2 pressure ulcer',                                      values: { -0.01337131, -0.02244566, -0.01037815, -0.05010794, 0.01016778, -0.05333839, -0.02562836, -0.03864892, -0.01973265, -0.01142828, -0.03725352 } },
    Tuple { covariate: 'Stage 3, 4 or unstageable pressure ulcer',                    values: { 0.01819055, 0.00880626, -0.10412386, -0.05309991, -0.01350444, -0.03930418, -0.03358839, -0.07559584, -0.05305116, 0.00894353, 0.02258631 } },
    Tuple { covariate: 'High BMI',                                                    values: { 0.28519671, 0.28853055, -0.32416544, -0.10547663, 0.07556663, 0.11284345, -0.11967966, 0.00497728, 0.09436281, 0.10143615, -0.068871 } },
    Tuple { covariate: 'Low BMI',                                                     values: { -0.09743834, -0.10493319, 0.04845557, 0.04814461, 0.02244046, 0.0, 0.05469386, -0.02403574, -0.05277339, -0.01633038, -0.0262398 } },
    Tuple { covariate: 'Tube or intravenous feeding',                                 values: { -0.31904405, 0.02954503, -0.0559696, 0.02703669, 0.03028584, -0.01961804, -0.04084815, -0.00350167, -0.07373463, 0.01432801, 0.00668625 } },
    Tuple { covariate: 'On ventilator',                                               values: { -0.01163789, 0.01048099, -0.01671762, -0.01923409, -0.00361205, -0.02196087, -0.07430242, -0.04693878, 0.03491089, -0.02762687, 0.03331455 } },
    Tuple { covariate: 'Peripheral vascular or arterial disease',                     values: { 0.03882887, -0.00069052, 0.0510359, 0.02516393, 0.04154761, 0.00532881, -0.01880324, -0.01382875, -0.04720915, -0.0239208, 0.00706123 } },
    Tuple { covariate: 'Metastatic cancer',                                           values: { -0.00098677, 0.01367541, 0.01193273, -0.01209199, 0.06005335, -0.00284047, 0.09799392, 0.00294898, -0.05865632, -0.01326302, 0.05439865 } },
    Tuple { covariate: 'Severe cancer',                                               values: { -0.0537759, 0.06183258, -0.0079895, 0.0403259, -0.00137615, 0.01487961, -0.06136736, 0.00425222, 0.04370541, -0.09428522, -0.01091534 } },
    Tuple { covariate: 'Severe left ventricular dysfunction',                         values: { -0.06812722, 0.08462474, -0.02123749, 0.00668491, -0.03032303, 0.04292654, -0.02480029, 0.01897247, -0.04884494, 0.05307134, -0.03276181 } },
    Tuple { covariate: 'Sepsis',                                                      values: { 0.01009909, -0.06365261, 0.06647009, 0.01026064, -0.04023171, -0.01972278, 0.03918007, -0.0224146, -0.03015295, 0.03030971, -0.11798733 } },
    Tuple { covariate: 'Dialysis or stage 5 kidney disease',                          values: { 0.00484679, -0.02088816, -0.04408015, 0.02876994, 0.0251764, -0.06497671, -0.03245804, -0.05587443, 0.01725513, -0.01682918, 0.15388454 } },
    Tuple { covariate: 'Acute renal failure',                                         values: { 0.01620834, 0.00130357, -0.03589557, -0.00585125, 0.02808916, 0.03959748, -0.03150784, -0.01565497, -0.01064062, 0.05604812, -0.03974134 } },
    Tuple { covariate: 'Central nervous system, opportunistic or bone infection',     values: { -0.02598246, 0.10268288, 0.00228191, 0.0212412, 0.06555714, -0.00092372, -0.05105603, 0.02457776, 0.03580696, -0.04290449, 0.01874115 } },
    Tuple { covariate: 'Diabetes',                                                    values: { 0.0436743, -0.00201879, -0.03248852, -0.01622182, -0.00848345, -0.00523627, -0.04612684, 0.01913892, 0.03233167, -0.02301217, 0.00268041 } },
    Tuple { covariate: 'Major lower limb amputation',                                 values: { -0.02208943, 0.00883461, 0.05059511, 0.1388275, 0.01479326, -0.28426498, 0.24872431, 0.03518017, -0.05582599, -0.06901853, 0.05477736 } },
    Tuple { covariate: 'Stroke or hemiplegia',                                        values: { -0.11142424, -0.08069216, -0.05866418, -0.05438885, -0.01631115, 0.02909316, -0.03738176, -0.05447072, -0.12888797, -0.09461635, -0.04886221 } },
    Tuple { covariate: 'Dementia',                                                    values: { -0.09079425, -0.25563429, 0.00593733, -0.04832836, -0.05976311, -0.03449105, 0.07616301, 0.05050558, -0.01566553, -0.05382782, -0.08983973 } },
    Tuple { covariate: 'Paraplegia',                                                  values: { 0.15941208, 0.33051736, 0.22002942, 0.16725691, 0.00323985, -0.93504074, 0.75284196, 0.09030495, -0.47038813, -0.2417695, 0.18036511 } },
    Tuple { covariate: 'Incomplete tetraplegia or other spinal cord disorder',        values: { -0.18056552, -0.04349165, -0.08838361, -0.14970385, -0.1120934, -0.21236722, -0.00180609, -0.06956035, -0.21573267, -0.17749476, 0.1933894 } },
    Tuple { covariate: 'Multiple sclerosis',                                          values: { -0.17550464, 0.01103993, -0.17952029, -0.14414798, -0.17928019, -0.09475199, -0.28976793, -0.07086636, -0.04449845, -0.02832643, 0.05889398 } },
    Tuple { covariate: 'Huntington or Parkinson disease',                             values: { -0.17380538, -0.09960675, -0.03135851, -0.11587821, 0.02982409, 0.02219721, -0.03121562, 0.08025397, -0.05920086, -0.03427215, -0.02262418 } },
    Tuple { covariate: 'Amyotrophic lateral sclerosis or other neuromuscular disease', values: { -0.14742915, -0.02789363, -0.05624074, -0.06043769, -0.10263665, 0.03204077, -0.03059278, -0.05355151, 0.01197334, -0.09243405, 0.09918669 } },
    Tuple { covariate: 'Other severe neurological disorder',                          values: { -0.070613, -0.08640486, -0.03326405, -0.00991933, -0.03508172, 0.01897311, -0.08170962, -0.02052984, 0.04803827, -0.0636352, 0.08090341 } },
    Tuple { covariate: 'Kidney transplant',                                           values: { -0.02804902, -0.04381627, 0.02725477, 0.05483972, -0.11900056, 0.09584461, -0.01447507, 0.09107358, -0.11389955, 0.2405096, 0.18657622 } },
    Tuple { covariate: 'Major organ transplant',                                      values: { -0.06954357, 0.01530485, -0.15671736, 0.08108026, -0.03196048, -0.09119178, 0.01914318, -0.13127206, -0.11928682, -0.01500949, -0.25208032 } },
    Tuple { covariate: 'Uses wheelchair',                                             values: { 0.11378851, 0.08674712, 0.02544627, 0.05033395, 0.07541639, -0.20816305, 0.43603896, 0.09632111, 0.0, 0.0, 0.09945813 } },
    Tuple { covariate: 'GG0130A level',                                               values: { 0.0, 0.5885942, 0.01580414, 0.08523146, 0.01765723, -0.02594004, -0.00499326, 0.00148629, 0.00553766, -0.00442229, 0.0298473 } },
    Tuple { covariate: 'GG0130A not attempted',                                       values: { 0.0, 1.38584064, -0.14464013, 0.0809914, -0.00647046, -0.13212446, -0.07646405, 0.00254135, 0.01386775, -0.08615693, -0.00474118 } },
    Tuple { covariate: 'GG0130B level',                                               values: { 0.71311967, 0.0, 0.30220548, 0.19879553, 0.05749234, 0.02156989, 0.01100934, 0.0512854, 0.030585, 0.0034605, 0.07042035 } },
    Tuple { covariate: 'GG0130B not attempted',                                       values: { 2.75290012, 0.0, 1.00554217, 0.65525667, 0.12858894, 0.16648414, 0.16645613, 0.26246747, 0.21813205, 0.14157773, 0.43912249 } },
    Tuple { covariate: 'GG0130C level',                                               values: { 0.07007623, 0.26675224, 0.0, 0.06701948, -0.03436569, 0.0560037, 0.06544358, 0.28622775, 0.02593084, 0.02655524, 0.01910483 } },
    Tuple { covariate: 'GG0130C not attempted',                                       values: { 0.24943046, 0.65488009, 0.0, 0.16788561, -0.00326305, 0.07187477, 0.27295398, 0.9649456, 0.0421764, 0.07798528, 0.11506404 } },
    Tuple { covariate: 'GG0170A level',                                               values: { 0.13349325, 0.15485545, 0.09135054, 0.0, 0.26464981, 0.03734788, 0.05383396, 0.11808366, 0.02939408, -0.00893022, 0.11335941 } },
    Tuple { covariate: 'GG0170A not attempted',                                       values: { 0.48372802, 0.59010444, 0.56296314, 0.0, 1.2772166, 0.620025, 1.21594361, 1.22382039, 0.51199153, 0.32775042, 0.19116561 } },
    Tuple { covariate: 'GG0170B level',                                               values: { -0.03948397, 0.06370209, 0.16383542, 0.42953251, 1.32356239, 0.1120127, 0.11989924, -0.00051841, 0.00175059, 0.02060943, -0.05973553 } },
    Tuple { covariate: 'GG0170B not attempted',                                       values: { 0.05382034, -0.01131265, 0.09683004, 0.56935219, 3.44469602, 0.64883437, 0.07461098, 0.09864845, -0.06272646, -0.05281588, -0.3875016 } },
    Tuple { covariate: 'GG0170C level',                                               values: { 0.03454395, 0.00082977, -0.05300051, 0.39026433, 0.0, 0.32896449, 0.2147823, 0.03485655, -0.00493926, 0.00062344, 0.08146969 } },
    Tuple { covariate: 'GG0170C not attempted',                                       values: { 0.04400649, -0.26921631, 0.03333067, 0.47369996, 0.0, 0.95558311, -0.14915578, 0.00535191, -0.09058127, -0.14969774, 0.44041191 } },
    Tuple { covariate: 'GG0170D level',                                               values: { -0.04901536, -0.02045307, 0.04352774, 0.02092225, 0.28031913, 0.0, 0.76291546, 0.16063561, 0.27259762, 0.00662354, -0.01486298 } },
    Tuple { covariate: 'GG0170D not attempted',                                       values: { -0.10106172, -0.18292178, -0.01972583, -0.19444915, 0.19699881, 0.0, 1.07779828, 0.07225527, 0.04888559, -0.013053, -0.04031828 } },
    Tuple { covariate: 'GG0170E level',                                               values: { 0.02232717, -0.01187017, 0.11490236, 0.02258491, 0.19502111, 0.97136465, 0.0, 0.94414014, 0.38806813, 0.0855628, 0.08579487 } },
    Tuple { covariate: 'GG0170E not attempted',                                       values: { 0.10144342, -0.10435268, 0.40183888, 0.03013439, 0.40091776, 2.12615112, 0.0, 1.97561149, 1.24627702, 0.50345064, 0.07102448 } },
    Tuple { covariate: 'GG0170F level',                                               values: { 0.04184301, 0.01571999, 0.30874719, 0.05780614, 0.0, 0.13403687, 0.58752757, 0.0, 0.10006083, 0.04192671, -0.02190528 } },
    Tuple { covariate: 'GG0170F not attempted',                                       values: { 0.43906423, 0.17943272, 1.19007296, -0.20380934, 0.15100823, 0.68487371, 1.02491718, 0.0, 0.59605447, -0.07967707, 0.18434453 } },
    Tuple { covariate: 'GG0170G level',                                               values: { 0.03072246, 0.06228754, 0.05272156, 0.0434753, 0.04860617, 0.03699425, 0.07784069, 0.27814436, -0.02708372, -0.00042435, -0.00761192 } },
    Tuple { covariate: 'GG0170G not attempted',                                       values: { 0.0716458, 0.1364542, 0.0388669, 0.22456933, 0.18082662, 0.15629245, 0.19938625, 0.8742242, -0.10690395, -0.02242887, -0.01663411 } },
    Tuple { covariate: 'GG0170G skipped',                                             values: { -0.29019547, -0.00400268, -0.68026992, 0.51702993, 0.07469553, -0.20364561, 0.30903892, 0.0, -0.42267239, 0.10424048, -0.29318774 } },
    Tuple { covariate: 'GG0170I level',                                               values: { 0.00657187, 0.00461992, -0.00737737, -0.011676, -0.01828839, 0.21747735, 0.16616907, 0.09399459, 0.0, 1.17918731, 0.04062729 } },
    Tuple { covariate: 'GG0170I not attempted',                                       values: { -0.1772534, 0.07136173, 0.00458063, 0.74023614, -0.22355154, 0.62211971, 1.0502314, 0.42024759, 0.0, 0.0, 0.86589668 } },
    Tuple { covariate: 'GG0170J level',                                               values: { 0.00356901, 0.02854131, -0.01299237, -0.01274536, 0.01529457, 0.03025758, 0.05029911, 0.02643756, 0.9490309, 0.0, 0.09028138 } },
    Tuple { covariate: 'GG0170J not attempted',                                       values: { 0.01179763, 0.22972549, -0.09110511, -0.05086888, 0.10392902, 0.13377259, 0.172874, 0.04519622, 2.76737668, 0.0, 0.2477069 } },
    Tuple { covariate: 'GG0170J skipped',                                             values: { 0.2612941, 0.43151528, -0.03549308, -0.72495511, 0.33873806, -0.14611556, -0.60153887, -0.46887427, 0.0, 0.0, -0.77879333 } },
    Tuple { covariate: 'GG0170K level',                                               values: { 0.05696555, 0.04175071, 0.07649547, 0.01976418, 0.00055641, 0.01445977, 0.04267504, -0.01109439, 0.00418077, 0.9830915, -0.1286796 } },
    Tuple { covariate: 'GG0170K not attempted',                                       values: { 0.15871877, 0.11693635, 0.11753788, 0.06672863, -0.0184114, -0.01233747, 0.22130775, -0.0056348, -0.01420989, 3.4607385, -0.26100769 } },
    Tuple { covariate: 'GG0170L level',                                               values: { -0.00884535, 0.0377748, -0.01893713, 0.01283349, 0.01120241, -0.03722382, -0.02583882, -0.06069268, 0.25174579, 0.12994978, 0.01063637 } },
    Tuple { covariate: 'GG0170L not attempted',                                       values: { -0.05074076, 0.08988491, -0.05510337, 0.08435434, 0.02548363, -0.12092718, -0.04757817, -0.13074103, 0.87884493, 0.46692251, 0.10045099 } },
    Tuple { covariate: 'GG0170M level',                                               values: { 0.01441039, -0.00657245, 0.00575196, -0.01555417, 0.03406826, 0.00848299, -0.01554154, 0.00138823, 0.07252217, 0.10315155, -0.04485732 } },
    Tuple { covariate: 'GG0170M not attempted',                                       values: { 0.39020577, 0.03144209, 0.27564762, 0.19942705, 0.50510872, -0.02550664, 0.8868417, 0.10525093, 0.97879147, 1.46699521, -0.55698243 } },
    Tuple { covariate: 'GG0170N level',                                               values: { -0.00314832, -0.00551237, 0.029396, 0.03809695, 0.00485809, 0.02672819, 0.00286965, -0.05052076, -0.03785813, 0.0100874, 0.06671509 } },
    Tuple { covariate: 'GG0170N not attempted',                                       values: { -0.14388414, -0.12086456, -0.08033499, 0.11531958, -0.02332121, 0.15992931, -0.18510876, 0.03524623, -0.47924966, -0.56486362, -0.05627135 } },
    Tuple { covariate: 'GG0170N skipped',                                             values: { -0.48815185, -0.19874198, -0.21843071, -0.15745955, -0.41920978, 0.20857125, -1.10465364, 0.02788614, -1.19864315, -1.5863926, 0.3265454 } },
    Tuple { covariate: 'GG0170O level',                                               values: { -0.02912059, -0.00670608, 0.01079134, -0.03240569, -0.00325383, 0.03610111, -0.034503, 0.08797315, -0.05707082, -0.12348986, -0.05020782 } },
    Tuple { covariate: 'GG0170O not attempted',                                       values: { -0.11033911, -0.19218485, -0.15519068, -0.12429913, -0.08896679, 0.08321557, -0.22564681, 0.31967438, -0.35120675, -0.49553452, -0.2724467 } },
    Tuple { covariate: 'GG0170P level',                                               values: { 0.06586405, 0.02175717, 0.07122796, 0.06598201, -0.0448555, -0.00318209, 0.00102881, 0.06079046, 0.00944922, -0.00847392, 0.00509969 } },
    Tuple { covariate: 'GG0170P not attempted',                                       values: { 0.21650678, 0.03448239, 0.11658661, 0.10783015, -0.09890134, 0.02825902, 0.0751919, 0.21251921, 0.06258611, 0.00858432, 0.04528318 } },
    Tuple { covariate: 'GG0170R level',                                               values: { 0.01398105, 0.0180049, 0.00558604, 0.09009115, 0.07293666, -0.05186326, 0.05170776, -0.02326871, 0.03483308, 0.08208609, 0.0 } },
    Tuple { covariate: 'GG0170R not attempted',                                       values: { 0.13169066, 0.06464758, 0.17476872, 0.30366154, 0.29425115, -0.13919742, 0.13560916, -0.04861298, 0.19413543, 0.177318, 0.0 } },
    Tuple { covariate: 'GG0170R skipped',                                             values: { 0.05124875, -0.01561118, 0.13030373, 0.10680653, 0.18770363, -0.2500837, 0.42891238, -0.0015011, 0.09482157, 0.13915368, 0.0 } },
    Tuple { covariate: 'GG0170S level',                                               values: { 0.00138463, -0.00670368, 0.01865116, -0.05155894, -0.01820535, -0.04698436, 0.10021076, 0.01626572, -0.04092366, -0.07039726, 1.11525608 } },
    Tuple { covariate: 'GG0170S not attempted',                                       values: { -0.0310612, 0.01761186, -0.02223403, -0.13486652, -0.0583571, -0.12857956, 0.32845403, 0.0897729, -0.07318437, -0.07911289, 3.57854297 } } }

// Update ID 4 of the published LTCH imputation models for discharge items.
define "Discharge Estimates From October 2026":
  { Tuple { covariate: 'Threshold 1',                                                 values: { 1.30836388, 2.15702906, 3.05721542, 2.15515995, 3.96808863, 3.57730431, 5.01332228, 4.10675187, 4.61347697, 6.05318885, 3.24508272 } },
    Tuple { covariate: 'Threshold 2',                                                 values: { 1.84471883, 2.76638696, 3.91705003, 3.25742073, 5.82625804, 4.932384, 6.02854683, 5.18839918, 5.37585681, 6.99612454, 3.9988163 } },
    Tuple { covariate: 'Threshold 3',                                                 values: { 2.51160487, 3.58718462, 4.76483451, 4.61708748, 8.2196673, 7.15790451, 8.07638771, 7.04687541, 7.27899362, 9.30040311, 5.1486183 } },
    Tuple { covariate: 'Threshold 4',                                                 values: { 3.07300231, 4.19288024, 5.44894603, 5.7931191, 10.79221613, 9.6725556, 10.92665577, 9.33679817, 10.37956693, 13.02689314, 6.8520735 } },
    Tuple { covariate: 'Threshold 5',                                                 values: { 4.77636856, 5.91132373, 5.95710712, 6.07252397, 11.56570349, 10.27414096, 11.56893254, 9.87206741, 10.91958054, 13.89610752, 7.34065284 } },
    Tuple { covariate: 'Age under 55',                                                values: { 0.04375754, 0.01105251, 0.13056673, 0.05136564, 0.03613897, 0.01673979, 0.10973467, 0.08358291, -0.04251604, -0.01637856, 0.06603642 } },
    Tuple { covariate: 'Age 55 to 64',                                                values: { 0.02282646, 0.02660248, 0.07454746, 0.0340457, 0.01204471, -0.01379465, 0.02514433, 0.01795068, -0.01289788, 0.00302563, -0.02868451 } },
    Tuple { covariate: 'Age 75 to 84',                                                values: { -0.08484206, 0.01844888, -0.04123499, -0.04189476, -0.00282282, -0.01772734, 0.01154922, 0.05297291, 0.03744379, 0.0015568, -0.0391008 } },
    Tuple { covariate: 'Age 85 or over',                                              values: { -0.1460415, -0.09471686, 0.03676476, -0.06619623, -0.01233028, 0.01621038, 0.06206495, 0.08078461, 0.04011555, -0.00545161, -0.1338774 } },
    Tuple { covariate: 'Urinary catheter',                                            values: { -0.0057427, -0.00708239, -0.22541938, 0.00743248, -0.03047764, -0.03954377, 0.03236027, -0.02058642, -0.02895397, -0.03620927, 0.07476394 } },
    Tuple { covariate: 'Bladder incontinent',                                         values: { -0.01268013, -0.05895048, -0.15179827, 0.00756925, -0.00447151, -0.01167048, -0.00301137, -0.04860097, -0.04043437, -0.0212104, -0.03069371 } },
    Tuple { covariate: 'Bowel always incontinent',                                    values: { -0.01232745, -0.09326261, -0.0780208, 0.00259529, -0.06836634, -0.01624847, 0.04200663, 0.01116752, -0.0408842, -0.02917836, -0.00494914 } },
    Tuple { covariate: 'Bowel sometimes incontinent',                                 values: { 0.00877392, -0.09518601, 0.01843728, -0.00915665, -0.09858922, -0.05146898, 0.0532079, 0.01193786, -0.06711954, -0.01746901, 0.047629 } },
    Tuple { covariate: 'Communication mildly impaired',                               values: { -0.09702488, -0.01517735, -0.02146902, 0.06938442, 0.00997478, 0.02093296, -0.01954141, 0.00129569, -0.01905903, -0.04251722, -0.00523561 } },
    Tuple { covariate: 'Communication impaired',                                      values: { -0.30386115, -0.38800089, 0.0220735, -0.09646103, -0.12154387, 0.01686155, -0.02048415, -0.06484289, -0.10021199, 0.03072233, -0.08533678 } },
    Tuple { covariate: 'Walking indoors before: dependent',                           values: { 0.02210076, -0.13327413, 0.01691825, -0.10698392, -0.05253595, -0.00655865, -0.06988636, -0.09081571, -0.03372553, 0.00969755, -0.07208017 } },
    Tuple { covariate: 'Walking indoors before: some help',                           values: { -0.00770751, -0.09854903, 0.02629564, 0.01254909, -0.02063137, 0.05089346, 0.03852634, -0.04453909, 0.01299511, -0.02071675, -0.01934289 } },
    Tuple { covariate: 'Used wheelchair or scooter',                                  values: { 0.01329602, 0.11972093, -0.03942969, 0.00383342, 0.00888297, 0.02341463, 0.00959099, 0.06098462, 0.02353996, -0.00404922, 0.0527538 } },
    Tuple { covariate: 'Used mechanical lift',                                        values: { -0.07017806, 0.06133359, -0.15284994, -0.16173526, -0.09714096, -0.1053619, -0.37567833, -0.25506015, 0.05761191, -0.01538797, 0.09748081 } },
    Tuple { covariate: 'Chronic respiratory',                                         values: { -0.08355922, -0.05693497, -0.088416, -0.12114639, -0.10371731, 0.03254153, -0.03203932, 0.0651327, -0.05682221, 0.12469295, -0.20457283 } },
    Tuple { covariate: 'Acute and chronic respiratory',                               values: { 0.01307272, -0.0247934, 0.01309761, 0.01573064, -0.01785506, 0.0067271, 0.00071919, -0.00081696, 0.05209052, 0.00140572, 0.06236683 } },
    Tuple { covariate: 'Chronic cardiac',                                             values: { 0.03413133, -0.05262529, -0.13939115, -0.01473394, 0.08212502, -0.03224339, 0.08473991, -0.09948136, -0.06145232, -0.02722325, 0.36327376 } },
    Tuple { covariate: 'Other condition',                                             values: { 0.01662936, 0.03843152, -0.00737485, 0.00174252, -0.0369064, -0.0077682, 0.02104639, 0.02660317, 0.06103017, 0.03070317, 0.1171734 } },
    Tuple { covariate: 'Stage 2 pressure ulcer',                                      values: { -0.02429535, 0.00296573, -0.05040453, -0.00601472, 0.00962962, -0.07060909, -0.01718632, -0.06048724, 0.02048038, -0.01835459, 0.02887783 } },
    Tuple { covariate: 'Stage 3, 4 or unstageable pressure ulcer',                    values: { 0.0310195, 0.02111142, -0.15192735, -0.03865515, 0.02137096, -0.06957048, -0.05436563, -0.06810465, -0.05209351, -0.02298364, 0.07473942 } },
    Tuple { covariate: 'High BMI',                                                    values: { 0.27770424, 0.32352439, -0.34102708, -0.13350538, 0.12943477, 0.05990264, -0.11889216, 0.07357657, 0.2122732, 0.02642332, 0.00963379 } },
    Tuple { covariate: 'Low BMI',                                                     values: { -0.11856614, -0.08422681, 0.02533272, 0.07786129, -0.04468755, -0.01006847, 0.07184372, 0.01267139, -0.07916729, -0.01818868, -0.09295356 } },
    Tuple { covariate: 'Tube or intravenous feeding',                                 values: { -0.32219161, 0.04624654, -0.04536582, 0.07090577, 0.04857422, 0.00144199, -0.08714598, -0.01018699, -0.01904116, -0.03419315, -0.06109275 } },
    Tuple { covariate: 'On ventilator',                                               values: { -0.04209129, -0.03584939, -0.06275862, -0.07526044, 0.01312153, 0.02163094, -0.05937782, -0.0480533, -0.00233432, 0.00432984, 0.03708082 } },
    Tuple { covariate: 'Peripheral vascular or arterial disease',                     values: { 0.05041182, -0.02058855, 0.06034208, 0.03404169, 0.02517074, -0.03163485, -0.04329326, 0.00101699, 0.01702202, -0.06732461, -0.01611873 } },
    Tuple { covariate: 'Metastatic cancer',                                           values: { 0.02064703, -0.02653901, 0.02174059, 0.00171647, -0.03981807, 0.09951537, 0.05011641, 0.01119842, 0.02843632, -0.00789557, 0.02830745 } },
    Tuple { covariate: 'Severe cancer',                                               values: { -0.08674698, 0.07923222, -0.01180776, 0.037236, -0.02122811, -0.04080876, -0.01528201, -0.01501966, 0.03608606, 0.02592794, 0.04005594 } },
    Tuple { covariate: 'Severe left ventricular dysfunction',                         values: { -0.00960199, 0.00996381, -0.00137009, -0.04634517, 0.00115172, 0.04242739, -0.06356546, 0.00762746, 0.05450423, 0.08198562, -0.09035631 } },
    Tuple { covariate: 'Sepsis',                                                      values: { 0.00869043, -0.05473838, 0.04354657, 0.00117378, -0.00580848, -0.01070966, 0.02584428, 0.00642324, 0.01673815, 0.02859922, 0.03147067 } },
    Tuple { covariate: 'Dialysis or stage 5 kidney disease',                          values: { 0.00905576, -0.00525153, -0.03827517, -0.0040847, -0.01094116, -0.04930365, -0.01720433, -0.02078247, -0.0344089, 0.02965414, 0.01742767 } },
    Tuple { covariate: 'Acute renal failure',                                         values: { 0.01909392, -0.02510542, -0.02605365, 0.00957271, 0.0251357, -0.01052774, -0.00364246, 0.01374604, 0.03013279, 0.00887636, -0.10318621 } },
    Tuple { covariate: 'Central nervous system, opportunistic or bone infection',     values: { -0.01603876, 0.07754454, -0.03285921, 0.01238604, 0.06366876, 0.04163965, -0.06013824, -0.0029173, 0.04019837, -0.01871044, -0.03030241 } },
    Tuple { covariate: 'Diabetes',                                                    values: { 0.05221678, -0.00756707, -0.03037939, 0.00864989, -0.0001027, -0.0117733, -0.03613741, 0.00769214, 0.00575017, 0.02606849, -0.00315315 } },
    Tuple { covariate: 'Major lower limb amputation',                                 values: { 0.04583275, 0.03323722, -0.04155333, 0.15761436, 0.04970119, -0.32874355, 0.29935248, -0.03377353, -0.20641223, -0.00240109, 0.08349522 } },
    Tuple { covariate: 'Stroke or hemiplegia',                                        values: { -0.1746802, -0.09318375, 0.02746255, -0.09395421, -0.02117874, -0.00948746, -0.01481903, -0.04583224, -0.14960698, -0.12357103, -0.06179341 } },
    Tuple { covariate: 'Dementia',                                                    values: { -0.14545079, -0.19987713, 0.02154168, -0.04299963, -0.02617965, -0.02908264, 0.0342771, 0.0441694, 0.03511496, -0.09850426, 0.07409997 } },
    Tuple { covariate: 'Paraplegia',                                                  values: { 0.12015393, 0.32906128, 0.21191755, 0.08664649, 0.02551969, -1.17143045, 0.86959462, 0.02785249, -0.96518591, -0.33575872, 0.03622141 } },
    Tuple { covariate: 'Incomplete tetraplegia or other spinal cord disorder',        values: { -0.20292386, -0.07267195, -0.12582049, -0.14645226, -0.14469764, -0.13806461, 0.03210386, -0.0328889, -0.21977563, -0.06549752, 0.14516784 } },
    Tuple { covariate: 'Multiple sclerosis',                                          values: { -0.02906623, -0.004603, -0.15057002, -0.17582251, -0.18410983, -0.33332472, -0.1586412, -0.1797438, 0.1282927, -0.10089105, 0.10640816 } },
    Tuple { covariate: 'Huntington or Parkinson disease',                             values: { -0.09128359, -0.18071722, -0.05417915, -0.09206068, -0.01549453, 0.04344723, 0.03649407, 0.0592128, -0.05740989, 0.15716524, -0.07112028 } },
    Tuple { covariate: 'Amyotrophic lateral sclerosis or other neuromuscular disease', values: { -0.20127567, 0.00846407, -0.02230853, -0.03808546, -0.07858153, 0.01724932, -0.03180799, -0.04336361, -0.10281788, 0.12807606, 0.10988343 } },
    Tuple { covariate: 'Other severe neurological disorder',                          values: { -0.09531044, -0.06431137, -0.06504855, -0.01582553, 0.02737901, 0.00728669, -0.07213587, -0.02429079, 0.09567412, -0.09675875, -0.02349765 } },
    Tuple { covariate: 'Kidney transplant',                                           values: { -0.0272679, -0.00453706, -0.14900814, 0.0948267, 0.04818836, 0.03511832, -0.11085435, -0.03905289, 0.14286623, -0.201544, 0.02353969 } },
    Tuple { covariate: 'Major organ transplant',                                      values: { -0.07226321, 0.04577152, -0.145943, 0.02101456, -0.04204326, -0.16857549, 0.12337102, 0.08132142, -0.05994715, -0.01665968, 0.04487575 } },
    Tuple { covariate: 'Uses wheelchair',                                             values: { 0.1297343, 0.08912715, 0.09567685, 0.08558926, 0.05041368, -0.19728059, 0.49024972, 0.09451433, 0.0, 0.0, 0.0 } },
    Tuple { covariate: 'GG0130A level',                                               values: { 0.0, 0.57907739, 0.00942213, 0.07956088, 0.01549281, -0.01476343, -0.00226932, 0.01620298, 0.01422269, 0.020322, 0.01071453 } },
    Tuple { covariate: 'GG0130A not attempted',                                       values: { 0.0, 1.35266157, -0.11855297, 0.07979547, -0.02451994, -0.08938525, -0.07142619, 0.04626831, 0.0181301, 0.05578156, -0.10732171 } },
    Tuple { covariate: 'GG0130B level',                                               values: { 0.71735856, 0.0, 0.32155333, 0.22359902, 0.0651661, 0.01724249, -0.01354645, 0.04377482, 0.0301761, 0.0064104, 0.10662141 } },
    Tuple { covariate: 'GG0130B not attempted',                                       values: { 2.37272027, 0.0, 1.30869974, 0.68712404, 0.37149815, 0.06464869, -0.05923107, 0.25771365, 0.07896804, 0.3287874, 0.50303715 } },
    Tuple { covariate: 'GG0130C level',                                               values: { 0.06743914, 0.28014494, 0.0, 0.07320328, -0.04843902, 0.04115742, 0.08611106, 0.34233523, 0.04282872, 0.01706546, -0.01257766 } },
    Tuple { covariate: 'GG0130C not attempted',                                       values: { 0.06261212, 0.73920606, 0.0, 0.2705572, -0.09664866, 0.13874117, 0.31675824, 0.97832617, 0.14728303, -0.17162811, 0.05749126 } },
    Tuple { covariate: 'GG0170A level',                                               values: { 0.14943245, 0.18607224, 0.08899085, 0.0, 0.25965793, 0.03863816, 0.05281616, 0.16014048, 0.02561047, 0.01999732, 0.04769941 } },
    Tuple { covariate: 'GG0170A not attempted',                                       values: { 0.43245135, 0.49793145, 0.47645063, 0.0, 0.95331412, 0.61018127, 1.0661735, 1.19827658, 0.53107171, 0.37681168, 0.29595335 } },
    Tuple { covariate: 'GG0170B level',                                               values: { -0.04746477, 0.02851073, 0.17829196, 0.40603215, 1.46621874, 0.19218004, 0.13356079, -0.03501609, 0.0063959, 0.01442584, 0.0364545 } },
    Tuple { covariate: 'GG0170B not attempted',                                       values: { 0.04125642, -0.0957828, 0.1565577, 0.63111343, 3.38647822, 0.96043487, -0.00809992, 0.02446196, -0.02337647, 0.52133856, -0.06002284 } },
    Tuple { covariate: 'GG0170C level',                                               values: { 0.04489765, 0.02339773, -0.07258756, 0.38193192, 0.0, 0.28259842, 0.26034994, 0.03604689, 0.01722649, 0.0152521, 0.06199914 } },
    Tuple { covariate: 'GG0170C not attempted',                                       values: { 0.12135473, -0.23632514, 0.00553685, 0.35014555, 0.0, 0.7335039, 0.13379559, 0.273598, -0.29347562, -0.31164517, 0.13518396 } },
    Tuple { covariate: 'GG0170D level',                                               values: { -0.04440181, -0.02870155, 0.00974646, 0.0022569, 0.19759873, 0.0, 0.8058, 0.14160326, 0.32188114, 0.0114852, -0.05347108 } },
    Tuple { covariate: 'GG0170D not attempted',                                       values: { -0.12382868, -0.18809832, -0.06507356, -0.30593156, 0.02859878, 0.0, 1.13144377, -0.01747089, 0.43684465, -0.21027861, -0.11152763 } },
    Tuple { covariate: 'GG0170E level',                                               values: { 0.02308672, -0.05136227, 0.13193397, 0.02164539, 0.21614946, 1.02622402, 0.0, 0.81540521, 0.47886141, 0.10491672, 0.11876042 } },
    Tuple { covariate: 'GG0170E not attempted',                                       values: { 0.06937569, -0.14075472, 0.44269882, 0.08863712, 0.32621475, 2.09407715, 0.0, 1.54987718, 1.44757853, 0.48447779, 0.05857758 } },
    Tuple { covariate: 'GG0170F level',                                               values: { 0.05315174, 0.01848063, 0.37084032, 0.0988176, 0.00276631, 0.12215085, 0.51128115, 0.0, 0.06848565, 0.05885887, -0.01230597 } },
    Tuple { covariate: 'GG0170F not attempted',                                       values: { -0.11940001, 0.27641566, 1.78835506, 0.42606902, 0.04741536, 0.32169935, 0.63104728, 0.0, 0.73996355, -0.26702943, 0.03480301 } },
    Tuple { covariate: 'GG0170G level',                                               values: { 0.00905715, 0.06071375, 0.06334251, 0.05111562, 0.03734353, 0.01030152, 0.06762668, 0.28594632, 0.06317022, 0.00474384, -0.01802838 } },
    Tuple { covariate: 'GG0170G not attempted',                                       values: { 0.00848479, 0.12984823, 0.07904111, 0.17827795, 0.15773584, 0.05754162, 0.20238021, 0.8769321, 0.22711974, -0.01516168, -0.05507772 } },
    Tuple { covariate: 'GG0170G skipped',                                             values: { 0.25204525, -0.15096813, -1.02576854, -0.07035205, 0.16738966, 0.01191557, 0.48674325, 0.0, -0.37070326, 0.44943218, -0.13012419 } },
    Tuple { covariate: 'GG0170I level',                                               values: { -0.01002648, 0.02392427, -0.00456135, -0.02942939, 0.00536185, 0.25790707, 0.21264292, 0.03151872, 0.0, 1.35644128, 0.0 } },
    Tuple { covariate: 'GG0170I not attempted',                                       values: { -0.40252402, 0.26339196, -0.66982165, 0.19077858, -0.11954891, 0.4462669, 0.87755143, 0.64006952, 0.0, 0.0, 0.0 } },
    Tuple { covariate: 'GG0170J level',                                               values: { 0.03933769, 0.03333143, -0.0142175, -0.00683388, 0.01165753, 0.03871764, 0.04234537, 0.02905914, 1.0013693, 0.0, 0.0 } },
    Tuple { covariate: 'GG0170J not attempted',                                       values: { 0.15141502, 0.25028228, -0.10843183, -0.05756771, 0.06191455, 0.14932493, 0.16788901, 0.05294617, 2.88605643, 0.0, 0.0 } },
    Tuple { covariate: 'GG0170J skipped',                                             values: { 0.42826532, 0.28554299, 0.69864015, -0.23362895, 0.51161114, 0.19759577, -0.16492694, -0.81640587, 0.0, 0.0, 0.0 } },
    Tuple { covariate: 'GG0170K level',                                               values: { 0.01245677, 0.05591256, 0.06509916, 0.01234115, 0.06205247, 0.02480313, 0.05477031, 0.01942182, 0.03801104, 0.8945657, 0.0 } },
    Tuple { covariate: 'GG0170K not attempted',                                       values: { 0.00180726, 0.25171913, 0.13731076, 0.04378774, 0.25390542, 0.01426859, 0.24990114, 0.03635581, 0.1309917, 3.0565689, 0.0 } },
    Tuple { covariate: 'GG0170L level',                                               values: { 0.0063832, 0.0044508, -0.0087846, 0.01381715, 0.01508803, -0.00550492, 0.0207667, -0.03183038, 0.08035149, 0.17153896, 0.0 } },
    Tuple { covariate: 'GG0170L not attempted',                                       values: { -0.01158428, -0.07953974, 0.02706205, 0.1075584, 0.00518489, -0.07779449, 0.13022004, -0.04770831, 0.23080732, 0.69452798, 0.0 } },
    Tuple { covariate: 'GG0170M level',                                               values: { 0.04861291, -0.02283324, 0.03162424, 0.05517418, -0.00161273, 0.01511971, 0.01363315, 0.00627943, 0.16179864, 0.03145742, 0.05903626 } },
    Tuple { covariate: 'GG0170M not attempted',                                       values: { 0.38948186, -0.11160278, 0.36575108, 0.19667536, 0.45044345, 0.17938473, 0.5322731, -0.01760116, 1.44855949, 0.60066424, 0.14412742 } },
    Tuple { covariate: 'GG0170N level',                                               values: { -0.03277356, 0.07145434, -0.04147594, -0.07771395, -0.03456849, 0.04983924, -0.01860531, -0.04095902, -0.10242226, 0.12595273, 0.00368275 } },
    Tuple { covariate: 'GG0170N not attempted',                                       values: { -0.19142084, 0.10440412, -0.23812801, 0.01605321, -0.01008974, 0.34983769, -0.22717539, 0.0935819, -0.60470779, -0.18823781, 0.03608474 } },
    Tuple { covariate: 'GG0170N skipped',                                             values: { -0.40272837, 0.11133694, -0.48339817, -0.00842221, -0.49757081, 0.15555253, -0.64845031, 0.17173618, -1.59221551, -0.59418455, -0.10965864 } },
    Tuple { covariate: 'GG0170O level',                                               values: { -0.00325464, -0.04060185, 0.026363, 0.05608467, 0.04036232, 0.03977615, -0.00773953, 0.05001855, -0.07251274, -0.14711016, -0.07183059 } },
    Tuple { covariate: 'GG0170O not attempted',                                       values: { -0.07171054, -0.23181991, -0.07093561, 0.22718548, 0.06658771, 0.09800502, -0.10846698, 0.14164654, -0.36093681, -0.57647344, -0.17174217 } },
    Tuple { covariate: 'GG0170P level',                                               values: { 0.04921008, 0.02711604, 0.09240289, 0.03718626, -0.00599261, 0.02758192, -0.01079917, 0.10399296, 0.02036169, 0.00312099, 0.00758221 } },
    Tuple { covariate: 'GG0170P not attempted',                                       values: { 0.16565454, -0.01911876, 0.16594001, 0.00217842, -0.06423726, 0.07352213, 0.01619533, 0.30686753, 0.11926242, 0.04749773, 0.12787794 } },
    Tuple { covariate: 'GG0170R level',                                               values: { 0.00857845, 0.0468869, -0.03481916, 0.0095418, 0.0082279, -0.05527327, 0.05420845, -0.01976162, 0.0, 0.0, 0.0 } },
    Tuple { covariate: 'GG0170R not attempted',                                       values: { 0.02601694, 0.26365592, 0.04425106, 0.01002518, -0.04432457, -0.24700741, 0.25110824, 0.03846177, 0.0, 0.0, 0.0 } },
    Tuple { covariate: 'GG0170R skipped',                                             values: { 0.06357556, 0.10585822, 0.06240328, 0.06844378, 0.23138985, -0.20583844, 0.36172986, 0.07957553, 0.0, 0.0, 0.0 } },
    Tuple { covariate: 'GG0170S level',                                               values: { 0.00302174, -0.00554419, 0.04387137, 0.0189731, 0.04827797, -0.04171758, 0.0780961, 0.03291698, 0.0, 0.0, 1.21756129 } },
    Tuple { covariate: 'GG0170S not attempted',                                       values: { 0.0939324, -0.03899388, 0.06724531, 0.07134092, 0.27549546, -0.00280391, 0.16317371, 0.14347851, 0.0, 0.0, 3.87711804 } } }
