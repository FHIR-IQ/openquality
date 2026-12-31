library HomeHealthImprovementBathing version '0.1.0'

// Home health quality episodes in which the patient got better at bathing between the
// start or resumption of care and discharge. One Observation is one OASIS record; its
// components are the OASIS items.
//
// Sections 1 and 2 build the quality episodes and hold nothing about this measure.
// Section 3 is the measure. Each episode is counted by its end of care record.
// This is the observed result. CMS adjusts the published rate for risk.

using QICore version '6.0.0'

include FHIRHelpers version '4.4.000' called FHIRHelpers

codesystem "LOINC": 'http://loinc.org'

// OASIS record. A sender can code it with the panel for the whole instrument or with the
// panel for its time point, so both are listed for every version in use since January 2017.
// Follow-up panels are left out, because no quality episode starts or ends with one.
code "OASIS-E2": '108290-8' from "LOINC" display 'Outcome and assessment information set (OASIS) form - version E2 during assessment period [CMS Assessment]'
code "OASIS-E2 Start of care": '108291-6' from "LOINC" display 'Outcome and assessment information set (OASIS) form - version E2 - Start of Care during assessment period [CMS Assessment]'
code "OASIS-E2 Resumption of care": '108292-4' from "LOINC" display 'Outcome and assessment information set (OASIS) form - version E2 - Resumption of Care during assessment period [CMS Assessment]'
code "OASIS-E2 Transfer": '108294-0' from "LOINC" display 'OASIS E2 - TRN during assessment period [CMS Assessment]'
code "OASIS-E2 Death at home": '108295-7' from "LOINC" display 'Outcome and assessment information set (OASIS) form - version E2 - Death at Home during assessment period [CMS Assessment]'
code "OASIS-E2 Discharge": '108293-2' from "LOINC" display 'OASIS E2 - DC during assessment period [CMS Assessment]'
code "OASIS-E1": '106524-2' from "LOINC" display 'Outcome and assessment information set (OASIS) form - version E1 during assessment period [CMS Assessment]'
code "OASIS-E1 Start of care": '106523-4' from "LOINC" display 'Outcome and assessment information set (OASIS) form - version E1 - Start of Care during assessment period [CMS Assessment]'
code "OASIS-E1 Resumption of care": '106525-9' from "LOINC" display 'Outcome and assessment information set (OASIS) form - version E1 - Resumption of Care during assessment period [CMS Assessment]'
code "OASIS-E1 Transfer": '106527-5' from "LOINC" display 'Outcome and assessment information set (OASIS) form - version E1 - Transfer to an Inpatient Facility during assessment period [CMS Assessment]'
code "OASIS-E1 Death at home": '106526-7' from "LOINC" display 'Outcome and assessment information set (OASIS) form - version E1 - Death at Home during assessment period [CMS Assessment]'
code "OASIS-E1 Discharge": '106529-1' from "LOINC" display 'Outcome and assessment information set (OASIS) form - version E1 - Discharge from Agency during assessment period [CMS Assessment]'
code "OASIS-E": '99130-7' from "LOINC" display 'Outcome and assessment information set (OASIS) form - version E during assessment period [CMS Assessment]'
code "OASIS-E Start of care": '99131-5' from "LOINC" display 'Outcome and assessment information set (OASIS) form - version E - Start of Care during assessment period [CMS Assessment]'
code "OASIS-E Resumption of care": '99160-4' from "LOINC" display 'Outcome and assessment information set (OASIS) form - version E - Resumption of Care during assessment period [CMS Assessment]'
code "OASIS-E Transfer": '99174-5' from "LOINC" display 'Outcome and assessment information set (OASIS) form - version E - Transfer to an Inpatient Facility during assessment period [CMS Assessment]'
code "OASIS-E Death at home": '99158-8' from "LOINC" display 'Outcome and assessment information set (OASIS) form - version E - Death at Home during assessment period [CMS Assessment]'
code "OASIS-E Discharge": '99178-6' from "LOINC" display 'Outcome and assessment information set (OASIS) form - version E - Discharge from Agency during assessment period [CMS Assessment]'
code "OASIS-D1": '93055-2' from "LOINC" display 'Outcome and assessment information set (OASIS) form - version D1 during assessment period [CMS Assessment]'
code "OASIS-D": '88372-8' from "LOINC" display 'Outcome and assessment information set (OASIS) form - version D during assessment period [CMS Assessment]'
code "OASIS-D/D1 Start of care": '88373-6' from "LOINC" display 'Outcome and assessment information set (OASIS) form - version D, D1 - Start of care during assessment period [CMS Assessment]'
code "OASIS-D/D1 Resumption of care": '88368-6' from "LOINC" display 'Outcome and assessment information set (OASIS) form - version D, D1 - Resumption of care during assessment period [CMS Assessment]'
code "OASIS-D/D1 Transfer": '88367-8' from "LOINC" display 'Outcome and assessment information set (OASIS) form - version D, D1 - Transfer to inpatient facility - patient discharged or not discharged during assessment period [CMS Assessment]'
code "OASIS-D/D1 Death at home": '88370-2' from "LOINC" display 'Outcome and assessment information set (OASIS) form - version D, D1 - Discharged from agency - death at home during assessment period [CMS Assessment]'
code "OASIS-D/D1 Discharge": '88371-0' from "LOINC" display 'Outcome and assessment information set (OASIS) form - version D, D1 - Discharged from agency during assessment period [CMS Assessment]'
code "OASIS-C2": '86905-7' from "LOINC" display 'Deprecated Outcome and assessment information set (OASIS) form - version C2 [CMS Assessment]'
code "OASIS-C2 Start of care": '85907-4' from "LOINC" display 'Deprecated Outcome and assessment information set (OASIS) form - version C2 - Start of care [CMS Assessment]'
code "OASIS-C2 Resumption of care": '86189-8' from "LOINC" display 'Deprecated Outcome and assessment information set (OASIS) form - version C2 - Resumption of care [CMS Assessment]'
code "OASIS-C2 Transfer": '86259-9' from "LOINC" display 'Deprecated Outcome and assessment information set (OASIS) form - version C2 - Transfer To inpatient facility - patient discharged or not discharged [CMS Assessment]'
code "OASIS-C2 Death at home": '86261-5' from "LOINC" display 'Deprecated Outcome and assessment information set (OASIS) form - version C2 - Discharged from agency - death at home [CMS Assessment]'
code "OASIS-C2 Discharge": '86264-9' from "LOINC" display 'Deprecated Outcome and assessment information set (OASIS) form - version C2 - Discharged from agency [CMS Assessment]'

// OASIS items that place a record in time, say what kind it is and who pays
code "M0030 Start of care date": '46497-4' from "LOINC" display 'Start of care date during assessment period [CMS Assessment]'
code "M0032 Resumption of care date": '46498-2' from "LOINC" display 'Resumption of care date during assessment period [CMS Assessment]'
code "M0100 Reason for assessment": '57200-8' from "LOINC" display 'Reason for assessment during assessment period [CMS Assessment]'
code "M0150 Current payment sources": '57199-2' from "LOINC" display 'Current payment sources for home care during assessment period [CMS Assessment]'
code "M0906 Discharge, transfer or death date": '46582-3' from "LOINC" display 'Discharge, transfer, death date'

// M0100 answers 01, 03, 06, 07, 08 and 09
code "Start of care": 'LA6390-4' from "LOINC" display 'Start of care - further visits planned'
code "Resumption of care": 'LA6366-4' from "LOINC" display 'Resumption of care (after inpatient stay)'
code "Transfer, not discharged": 'LA6402-7' from "LOINC" display 'Transferred to an inpatient facility - patient not discharged from agency'
code "Transfer, discharged": 'LA6401-9' from "LOINC" display 'Transferred to an inpatient facility - patient discharged from agency'
code "Death at home": 'LA6179-1' from "LOINC" display 'Death at home'
code "Discharge from agency": 'LA6184-1' from "LOINC" display 'Discharge from agency'

// M0150 answers 1 to 4
code "Medicare fee-for-service": 'LA6259-1' from "LOINC" display 'Medicare (traditional fee-for-service)'
code "Medicare managed care": 'LA12092-5' from "LOINC" display 'Medicare (HMO/managed care/Advantage plan)'
code "Medicaid fee-for-service": 'LA6257-5' from "LOINC" display 'Medicaid (traditional fee-for-service)'
code "Medicaid managed care": 'LA6256-7' from "LOINC" display 'Medicaid (HMO/managed care)'

// Item of this measure and its answers, numbered from 6 (worst) down to 0
code "M1830 Bathing": '57243-8' from "LOINC" display 'Bathing - functional ability during assessment period [CMS Assessment]'
code "Bathed totally by another person": 'LA12270-7' from "LOINC" display 'Unable to participate effectively in bathing and is bathed totally by another person.'
code "Bathes with help at sink, chair or bed": 'LA12269-9' from "LOINC" display 'Unable to use the shower or tub, but able to participate in bathing self in bed, at the sink, in bedside chair, or on commode, with the assistance or supervision of another person.'
code "Bathes self at sink, chair or commode": 'LA12268-1' from "LOINC" display 'Unable to use the shower or tub, but able to bathe self independently with or without the use of devices at the sink, in chair, or on commode.'
code "Bathes with another person throughout": 'LA12267-3' from "LOINC" display 'Able to participate in bathing self in shower or tub, but requires presence of another person throughout the bath for assistance or supervision.'
code "Bathes with intermittent help": 'LA12266-5' from "LOINC" display 'Able to bathe in shower or tub with the intermittent assistance of another person: (a) for intermittent supervision or encouragement or reminders, OR (b) to get in and out of the shower or tub, OR (c) for washing difficult to reach areas.'
code "Bathes independently with devices": 'LA12265-7' from "LOINC" display 'With the use of devices, is able to bathe self in shower or tub independently, including getting in and out of the tub/shower.'
code "Bathes independently": 'LA12264-0' from "LOINC" display 'Able to bathe self in shower or tub independently, including getting in and out of tub/shower.'

// Items of the exclusions
code "M1700 Cognitive functioning": '46589-8' from "LOINC" display 'Cognitive functioning during assessment period [CMS Assessment]'
code "M1710 When confused": '58104-1' from "LOINC" display 'When confused within the last 14 days [CMS Assessment]'
code "M1720 When anxious": '86495-9' from "LOINC" display 'When anxious within the last 14 days [CMS Assessment]'
code "M2420 Discharge disposition": '55128-3' from "LOINC" display 'Discharge disposition'
// M1700 answer 4, and answer NA of M1710 and M1720
code "Cognition totally dependent": 'LA6399-5' from "LOINC" display 'Totally dependent due to disturbances such as constant disorientation, coma, persistent vegetative state, or delirium.'
code "Patient nonresponsive": 'LA6335-9' from "LOINC" display 'Patient nonresponsive'
// M2420 answer 3
code "Non-institutional hospice": 'LA12376-2' from "LOINC" display 'Patient transferred to a non-institutional hospice'

parameter "Measurement Period" Interval<DateTime>

context Patient

// ---------------------------------------------------------------- Populations

define "Initial Population":
  "Reported Episodes" Episode
    return all Episode.endRecord

define "Denominator":
  "Episodes Ending In Discharge" Episode
    return all Episode.endRecord

define "Denominator Exclusions":
  "Episodes Ending In Discharge" Episode
    where Episode.isExcluded
    return all Episode.endRecord

define "Numerator":
  "Episodes Ending In Discharge" Episode
    where Episode.isImproved
      and not Episode.isExcluded
    return all Episode.endRecord

// -------------------------------------------- 1. OASIS records, oldest first

define "OASIS Record Codes":
  { "OASIS-E2",
    "OASIS-E2 Start of care",
    "OASIS-E2 Resumption of care",
    "OASIS-E2 Transfer",
    "OASIS-E2 Death at home",
    "OASIS-E2 Discharge",
    "OASIS-E1",
    "OASIS-E1 Start of care",
    "OASIS-E1 Resumption of care",
    "OASIS-E1 Transfer",
    "OASIS-E1 Death at home",
    "OASIS-E1 Discharge",
    "OASIS-E",
    "OASIS-E Start of care",
    "OASIS-E Resumption of care",
    "OASIS-E Transfer",
    "OASIS-E Death at home",
    "OASIS-E Discharge",
    "OASIS-D1",
    "OASIS-D",
    "OASIS-D/D1 Start of care",
    "OASIS-D/D1 Resumption of care",
    "OASIS-D/D1 Transfer",
    "OASIS-D/D1 Death at home",
    "OASIS-D/D1 Discharge",
    "OASIS-C2",
    "OASIS-C2 Start of care",
    "OASIS-C2 Resumption of care",
    "OASIS-C2 Transfer",
    "OASIS-C2 Death at home",
    "OASIS-C2 Discharge" }

define "OASIS Observations":
  [ObservationScreeningAssessment: "OASIS Record Codes"] Record
    where Record.status in { 'final', 'amended', 'corrected' }

// reason: the number of the M0100 answer. Follow-up records (04, 05) get none and drop out.
// effectiveDate: M0030, M0032 or M0906, depending on the reason.
define "Dated OASIS Records":
  "OASIS Observations" Observation
    let answer: "Coded Answer"(Observation, "M0100 Reason for assessment"),
      startOfCare: "Date Answer"(Observation, "M0030 Start of care date"),
      reason: case
        when answer ~ "Start of care" then 1
        when answer ~ "Resumption of care" then 3
        when answer ~ "Transfer, not discharged" then 6
        when answer ~ "Transfer, discharged" then 7
        when answer ~ "Death at home" then 8
        when answer ~ "Discharge from agency" then 9
        else null
      end,
      effectiveDate: case
        when reason = 1 then startOfCare
        when reason = 3 then "Date Answer"(Observation, "M0032 Resumption of care date")
        when reason >= 6 then "Date Answer"(Observation, "M0906 Discharge, transfer or death date")
        else null
      end
    where startOfCare is not null
      and effectiveDate is not null
    return all Tuple {
      observation: Observation,
      agency: "Agency"(Observation),
      startOfCare: startOfCare,
      reason: reason,
      effectiveDate: effectiveDate,
      hasPayer: exists "Coded Answers"(Observation, "M0150 Current payment sources"),
      isMedicareOrMedicaid: exists ( ("Coded Answers"(Observation, "M0150 Current payment sources")) Payer
          where "Is Any Of"(Payer, { "Medicare fee-for-service", "Medicare managed care", "Medicaid fee-for-service", "Medicaid managed care" })
      ),
      issuedSecond: Coalesce(difference in seconds between @2000-01-01T00:00:00.0Z and Observation.issued, minimum Integer),
      recordId: Observation.id
    }
    // Whole numbers only. Some engines do not see two equal dates as a tie.
    sort by (difference in days between @2000-01-01 and effectiveDate), reason, issuedSecond, recordId

// Of several records for the same agency, start of care date, reason and effective date,
// only the one issued last is kept.
define "OASIS Records":
  ( "Positions"(Count("Dated OASIS Records")) ) Position
    let current: "Dated OASIS Records"[Position]
    where not exists ( ("Positions"(Count("Dated OASIS Records"))) Later
        where Later > Position
          and "Dated OASIS Records"[Later].agency = current.agency
          and "Dated OASIS Records"[Later].startOfCare = current.startOfCare
          and "Dated OASIS Records"[Later].reason = current.reason
          and "Dated OASIS Records"[Later].effectiveDate = current.effectiveDate
    )
    return all current

// ------------------------------------------------------- 2. Quality episodes

// A quality episode is a start or resumption of care whose next record, for the same
// agency and start of care date, is a transfer, death or discharge. A start with
// another start after it, and an end with no start before it, belong to no episode.
define "Quality Episodes":
  ( "Positions"(Count("OASIS Records")) ) Position
    let first: "OASIS Records"[Position],
      nextPosition: Min(("Positions"(Count("OASIS Records"))) Later
          where Later > Position
            and "OASIS Records"[Later].agency = first.agency
            and "OASIS Records"[Later].startOfCare = first.startOfCare
      ),
      last: "OASIS Records"[nextPosition],
      startOfCareRecord: Last("OASIS Records" Record
          where Record.agency = first.agency
            and Record.startOfCare = first.startOfCare
            and Record.reason = 1
            and Record.hasPayer
      )
    where first.reason in { 1, 3 }
      and last.reason in { 6, 7, 8, 9 }
    return all Tuple {
      startRecord: first.observation,
      startDate: first.effectiveDate,
      endRecord: last.observation,
      endDate: last.effectiveDate,
      endReason: last.reason,
      // M0150 is asked at the start of care only
      isMedicareOrMedicaid: case
        when first.hasPayer then first.isMedicareOrMedicaid
        when startOfCareRecord is not null then startOfCareRecord.isMedicareOrMedicaid
        else last.isMedicareOrMedicaid
      end
    }

define "Reporting Period":
  Interval[date from start of "Measurement Period", date from end of "Measurement Period"]

define "Reported Episodes":
  "Quality Episodes" Episode
    where Episode.endDate during "Reporting Period"
      and Episode.startDate on or after @2017-01-01
      and Episode.isMedicareOrMedicaid
      and AgeInYearsAt(Episode.startDate) >= 18

// -------------------------------------------- 3. Change from start to discharge

// startRecord is the start of care record, or the resumption record when care resumed.
define "Episodes Ending In Discharge":
  ( "Reported Episodes" Reported
      let startLevel: "Level"("Coded Answer"(Reported.startRecord, "M1830 Bathing")),
        endLevel: "Level"("Coded Answer"(Reported.endRecord, "M1830 Bathing"))
      where Reported.endReason = 9
      return all Tuple {
        endRecord: Reported.endRecord,
        isImproved: Coalesce(endLevel < startLevel, false),
        isBestAtStart: Coalesce(startLevel = 0, false),
        isNonresponsive: "Is Any Of"("Coded Answer"(Reported.startRecord, "M1700 Cognitive functioning"), { "Cognition totally dependent" })
          or "Is Any Of"("Coded Answer"(Reported.startRecord, "M1710 When confused"), { "Patient nonresponsive" })
          or "Is Any Of"("Coded Answer"(Reported.startRecord, "M1720 When anxious"), { "Patient nonresponsive" }),
        isToHospice: "Is Any Of"("Coded Answer"(Reported.endRecord, "M2420 Discharge disposition"), { "Non-institutional hospice" })
      }
  ) Episode
    return all Tuple {
      endRecord: Episode.endRecord,
      isImproved: Episode.isImproved,
      isExcluded: Episode.isBestAtStart
        or Episode.isNonresponsive
        or Episode.isToHospice
    }

// The number of the M1830 answer. A higher number is a worse level.
define function "Level"(answer Concept):
  case
    when answer ~ "Bathes independently" then 0
    when answer ~ "Bathes independently with devices" then 1
    when answer ~ "Bathes with intermittent help" then 2
    when answer ~ "Bathes with another person throughout" then 3
    when answer ~ "Bathes self at sink, chair or commode" then 4
    when answer ~ "Bathes with help at sink, chair or bed" then 5
    when answer ~ "Bathed totally by another person" then 6
    else null
  end

// ------------------------------------------------------------------ Functions

// The first performer that is an organization. The clinician who did the assessment can be
// a performer too and says nothing about the agency. Empty if no organization is named.
define function "Agency"(record ObservationScreeningAssessment):
  Coalesce(
    First(record.performer Performer
        where Performer.type = 'Organization'
          or PositionOf('Organization/', Performer.reference) >= 0
        return all Coalesce(Performer.reference, Performer.identifier.value)
    ),
    ''
  )

define function "Coded Answers"(record ObservationScreeningAssessment, item Code):
  ( record.component Component
      where Component.code ~ item
      return all Component.value as Concept
  ) Answer
    where Answer is not null

define function "Coded Answer"(record ObservationScreeningAssessment, item Code):
  First("Coded Answers"(record, item))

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
