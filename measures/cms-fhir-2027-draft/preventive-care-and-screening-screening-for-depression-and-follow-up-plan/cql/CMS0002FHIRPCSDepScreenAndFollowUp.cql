library CMS0002FHIRPCSDepScreenAndFollowUp version '1.0.002'

using USQualityCore version '0.5.0'
using USCore version '6.1.0-derived'
using FHIR version '4.0.1'

include hl7.fhir.uv.cql.FHIRHelpers version '4.0.1' called FHIRHelpers
include hl7.fhir.uv.cql.FHIRCommon version '2.0.0' called FHIRCommon
include hl7.fhir.us.cql.CumulativeMedicationDuration version '2.0.0' called CMD
include hl7.fhir.us.cql.USCoreCommon version '2.0.0' called USCoreCommon
include hl7.fhir.us.cql.USCoreElements version '2.0.0' called USCoreElements
include CQMCommon version '5.2.000' called CQMCommon
include CQMConcepts version '0.5.000' called CQMConcepts
include fhir.onc."us-quality-core".USQualityCoreCommon version '0.5.0' called USQualityCoreCommon
include SupplementalDataElements version '6.1.000' called SDE
//include Status version '2.1.000' called Status


codesystem "LOINC": 'http://loinc.org'
codesystem "SNOMEDCT": 'http://snomed.info/sct'

valueset "Active Depression Management": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113762.1.4.1248.413'
valueset "Adolescent Depression Medications": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113883.3.526.3.1567'
valueset "Adult Depression Medications": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113883.3.526.3.1566'
valueset "Bipolar Disorder": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113883.3.67.1.101.1.128'
valueset "Encounter to Screen for Depression": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113883.3.600.1916'
valueset "Follow Up for Adolescent Depression": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113883.3.526.3.1569'
valueset "Follow Up for Adult Depression": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113883.3.526.3.1568'
valueset "Medical Reason": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113883.3.526.3.1007'
valueset "Physical Therapy Evaluation": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113883.3.526.3.1022'
valueset "Referral for Adolescent Depression": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113883.3.526.3.1570'
valueset "Referral for Adult Depression": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113883.3.526.3.1571'
valueset "Telephone Visits": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113883.3.464.1003.101.12.1080'

code "Adolescent depression screening assessment": '73831-0' from "LOINC" display 'Adolescent depression screening assessment'
code "Adult depression screening assessment": '73832-8' from "LOINC" display 'Adult depression screening assessment'
code "Depression screening declined (situation)": '720834000' from "SNOMEDCT" display 'Depression screening declined (situation)'
code "Depression screening negative (finding)": '428171000124102' from "SNOMEDCT" display 'Depression screening negative (finding)'
code "Depression screening positive (finding)": '428181000124104' from "SNOMEDCT" display 'Depression screening positive (finding)'

parameter "Measurement Period" Interval<DateTime>default Interval[@2028-01-01T00:00:00.000Z, @2029-01-01T00:00:00.000Z )

context Patient

define "Initial Population":
  "Patient Age 12 Years or Older at Start of Measurement Period"
    and exists ( "Qualifying Encounter During Measurement Period" )

define "Denominator":
  "Initial Population"

define "Denominator Exclusions":
  exists "History of Bipolar Diagnosis Before Qualifying Encounter"

define "Numerator":
  ( "Patient Age 12 to 16 Years at Start of Measurement Period"
      and ( exists "Most Recent Adolescent Depression Screening Positive and Follow Up Provided"
          or exists "Most Recent Adolescent Depression Screening Positive and Depression Management Active"
          or exists "Most Recent Adolescent Depression Screening Positive and Depression Medication Active"
          or "Has Most Recent Adolescent Screening Negative"
      )
  )
    or ( "Patient Age 17 Years at Start of Measurement Period"
        and ( ( exists "Most Recent Adolescent Depression Screening Positive and Follow Up Provided"
              or exists "Most Recent Adolescent Depression Screening Positive and Depression Management Active"
              or exists "Most Recent Adolescent Depression Screening Positive and Depression Medication Active"
              or "Has Most Recent Adolescent Screening Negative"
          )
            or ( exists "Most Recent Adult Depression Screening Positive and Follow Up Provided"
                or exists "Most Recent Adult Depression Screening Positive and Depression Management Active"
                or exists "Most Recent Adult Depression Screening Positive and Depression Medication Active"
                or "Has Most Recent Adult Screening Negative"
            )
        )
    )
    or ( "Patient Age 18 Years or Older at Start of Measurement Period"
        and ( exists "Most Recent Adult Depression Screening Positive and Follow Up Provided"
            or exists "Most Recent Adult Depression Screening Positive and Depression Management Active"
            or exists "Most Recent Adult Depression Screening Positive and Depression Medication Active"
            or "Has Most Recent Adult Screening Negative"
        )
    )

define "Denominator Exceptions":
  ( exists "Medical or Patient Reason for Not Screening Adolescent for Depression"
      and not "Has Adolescent Depression Screening"
  )
    or ( exists "Medical or Patient Reason for Not Screening Adult for Depression"
        and not "Has Adult Depression Screening"
    )

define "Adolescent Depression Medication Ordered":
  [USQualityCore.MedicationRequest: "Adolescent Depression Medications"] AdolescentMed
    where AdolescentMed.intent in { 'order', 'original-order', 'reflex-order', 'filler-order', 'instance-order' }

define "Adult Depression Medication Ordered":
  [USQualityCore.MedicationRequest: "Adult Depression Medications"] AdultMed
    where AdultMed.intent in { 'order', 'original-order', 'reflex-order', 'filler-order', 'instance-order' }

define "Active Depression Management Performed":
  [USQualityCore.Procedure: "Active Depression Management"]

define "Follow Up Intervention for Positive Adolescent Depression Screening":
  "Adolescent Depression Medication Ordered"
    union [USQualityCore.ServiceRequest: "Referral for Adolescent Depression"]
    union [USQualityCore.Procedure: "Follow Up for Adolescent Depression"]

define "Follow Up Intervention for Positive Adult Depression Screening":
  "Adult Depression Medication Ordered"
    union [USQualityCore.ServiceRequest: "Referral for Adult Depression"]
    union [USQualityCore.Procedure: "Follow Up for Adult Depression"]

define "Has Adolescent Depression Screening":
  exists ( [USQualityCore.ObservationScreeningAssessment: "Adolescent depression screening assessment"] AdolescentScreening
      with "Qualifying Encounter During Measurement Period" QualifyingEncounter
        such that AdolescentScreening.effective.toInterval ( ) 14 days or less on or before day of start of QualifyingEncounter.period
          and AdolescentScreening.value is not null
          and AdolescentScreening.status in { 'final', 'amended', 'corrected' }
  )

define "Has Adult Depression Screening":
  exists ( [USQualityCore.ObservationScreeningAssessment: "Adult depression screening assessment"] AdultScreening
      with "Qualifying Encounter During Measurement Period" QualifyingEncounter
        such that AdultScreening.effective.toInterval ( ) 14 days or less on or before day of start of QualifyingEncounter.period
          and AdultScreening.value is not null
          and AdultScreening.status in { 'final', 'amended', 'corrected' }
  )

define "Has Most Recent Adolescent Screening Negative":
  exists ( from
      "Most Recent Adolescent Depression Screening" LastAdolescentScreen,
      "Qualifying Encounter During Measurement Period" QualifyingEncounter
      where LastAdolescentScreen.value ~ "Depression screening negative (finding)"
        and LastAdolescentScreen.effective.toInterval ( ) 14 days or less on or before day of start of QualifyingEncounter.period
  )

define "Has Most Recent Adult Screening Negative":
  exists ( from
      "Most Recent Adult Depression Screening" LastAdultScreen,
      "Qualifying Encounter During Measurement Period" QualifyingEncounter
      where LastAdultScreen.value ~ "Depression screening negative (finding)"
        and LastAdultScreen.effective.toInterval ( ) 14 days or less on or before day of start of QualifyingEncounter.period
  )

define "History of Bipolar Diagnosis Before Qualifying Encounter":
  // Original:
  //   [USQualityCore.ConditionProblemsHealthConcerns: "Bipolar Disorder"]
  
  
  [FHIR.Condition: "Bipolar Disorder"] BipolarDiagnosis
    with "Qualifying Encounter During Measurement Period" QualifyingEncounter
      such that BipolarDiagnosis.prevalencePeriod ( ) starts before day of start of QualifyingEncounter.period

define "Adolescent Depression Screening Rejected":
  [USQualityCore.ServiceRequest: code ~ "Adolescent depression screening assessment"] AdolescentScreen
    with [USQualityCore.TaskRejected] AdolescentScreeningRejected
      such that AdolescentScreeningRejected.focus.references ( AdolescentScreen )
        and AdolescentScreeningRejected.code ~ USQualityCoreCommon."Fulfill"
        and ( AdolescentScreeningRejected.statusReason ~ "Depression screening declined (situation)"
            or AdolescentScreeningRejected.statusReason in "Medical Reason"
        )

define "Medical or Patient Reason for Not Screening Adolescent for Depression":
  "Adolescent Depression Screening Rejected" NoAdolescentScreen
    with "Qualifying Encounter During Measurement Period" QualifyingEncounter
      such that NoAdolescentScreen.authoredOn during day of QualifyingEncounter.period

define "Adult Depression Screening Rejected":
  [USQualityCore.ServiceRequest: code ~ "Adult depression screening assessment"] AdultScreen
    with [USQualityCore.TaskRejected] AdultScreeningRejected
      such that AdultScreeningRejected.focus.references ( AdultScreen )
        and AdultScreeningRejected.code ~ USQualityCoreCommon."Fulfill"
        and ( AdultScreeningRejected.statusReason ~ "Depression screening declined (situation)"
            or AdultScreeningRejected.statusReason in "Medical Reason"
        )

define "Medical or Patient Reason for Not Screening Adult for Depression":
  "Adult Depression Screening Rejected" NoAdultScreen
    with "Qualifying Encounter During Measurement Period" QualifyingEncounter
      such that NoAdultScreen.authoredOn during day of QualifyingEncounter.period

define "Most Recent Adolescent Depression Screening":
  Last([USQualityCore.ObservationScreeningAssessment: "Adolescent depression screening assessment"] AdolescentDepressionScreening
      with "Qualifying Encounter During Measurement Period" QualifyingEncounter
        such that AdolescentDepressionScreening.effective.toInterval() 14 days or less on or before day of start of QualifyingEncounter.period
          and AdolescentDepressionScreening.value is not null
          and AdolescentDepressionScreening.status in { 'final', 'amended', 'corrected' }
      sort by start of effective.toInterval()
  )

define "Most Recent Adult Depression Screening":
  Last([USQualityCore.ObservationScreeningAssessment: "Adult depression screening assessment"] AdultDepressionScreening
      with "Qualifying Encounter During Measurement Period" QualifyingEncounter
        such that AdultDepressionScreening.effective.toInterval() 14 days or less on or before day of start of QualifyingEncounter.period
          and AdultDepressionScreening.value is not null
          and AdultDepressionScreening.status in { 'final', 'amended', 'corrected' }
      sort by start of effective.toInterval()
  )

define "Most Recent Adolescent Depression Screening Positive and Follow Up Provided":
  from
    "Most Recent Adolescent Depression Screening" LastAdolescentScreen,
    "Qualifying Encounter During Measurement Period" QualifyingEncounter,
    "Follow Up Intervention for Positive Adolescent Depression Screening" FollowUpPositiveAdolescentScreen
    let ScreenInterval: LastAdolescentScreen.effective.toInterval ( ),
    FollowUpDateTime: Coalesce(start of FollowUpPositiveAdolescentScreen.performed.toInterval(), FollowUpPositiveAdolescentScreen.authoredOn)
    where LastAdolescentScreen.value ~ "Depression screening positive (finding)"
      and ScreenInterval 14 days or less on or before day of start of QualifyingEncounter.period
      and FollowUpDateTime in day of Interval[end of ScreenInterval, end of QualifyingEncounter.period + 2 days]
      and FollowUpDateTime during day of "Measurement Period"

define "Most Recent Adolescent Depression Screening Positive and Depression Management Active":
  from
    "Most Recent Adolescent Depression Screening" LastAdolescentScreen,
    "Qualifying Encounter During Measurement Period" QualifyingEncounter,
    "Active Depression Management Performed" ActiveAdolescentManagement
    let ScreenInterval: LastAdolescentScreen.effective.toInterval ( ),
    ManagementDateTime: start of ActiveAdolescentManagement.performed.toInterval ( )
    where LastAdolescentScreen.value ~ "Depression screening positive (finding)"
      and ScreenInterval 14 days or less on or before day of start of QualifyingEncounter.period
      and ManagementDateTime on or after end of ScreenInterval
      and ManagementDateTime on or before day of end of QualifyingEncounter.period + 2 days
      and ManagementDateTime during day of "Measurement Period"

define "Most Recent Adolescent Depression Screening Positive and Depression Medication Active":
  from
    "Adolescent Depression Medication Ordered" ActiveAdolescentMedications,
    "Most Recent Adolescent Depression Screening" LastAdolescentScreen,
    "Qualifying Encounter During Measurement Period" QualifyingEncounter
    where LastAdolescentScreen.effective.toInterval ( ) 14 days or less on or before day of start of QualifyingEncounter.period
      and LastAdolescentScreen.value ~ "Depression screening positive (finding)"
      and ActiveAdolescentMedications.medicationRequestPeriod ( ) overlaps after day of QualifyingEncounter.period

define "Most Recent Adult Depression Screening Positive and Follow Up Provided":
  from
    "Most Recent Adult Depression Screening" LastAdultScreen,
    "Qualifying Encounter During Measurement Period" QualifyingEncounter,
    "Follow Up Intervention for Positive Adult Depression Screening" FollowUpPositiveAdultScreen
    let ScreenInterval: LastAdultScreen.effective.toInterval ( ),
    FollowUpDateTime: Coalesce(start of FollowUpPositiveAdultScreen.performed.toInterval(), FollowUpPositiveAdultScreen.authoredOn)
    where LastAdultScreen.value ~ "Depression screening positive (finding)"
      and ScreenInterval 14 days or less on or before day of start of QualifyingEncounter.period
      and FollowUpDateTime in day of Interval[end of ScreenInterval, end of QualifyingEncounter.period + 2 days]
      and FollowUpDateTime during day of "Measurement Period"

define "Most Recent Adult Depression Screening Positive and Depression Management Active":
  from
    "Most Recent Adult Depression Screening" LastAdultScreen,
    "Qualifying Encounter During Measurement Period" QualifyingEncounter,
    "Active Depression Management Performed" ActiveAdultManagement
    let ScreenInterval: LastAdultScreen.effective.toInterval ( ),
    ManagementDateTime: start of ActiveAdultManagement.performed.toInterval ( )
    where LastAdultScreen.value ~ "Depression screening positive (finding)"
      and ScreenInterval 14 days or less on or before day of start of QualifyingEncounter.period
      and ManagementDateTime on or after end of ScreenInterval
      and ManagementDateTime on or before day of end of QualifyingEncounter.period + 2 days
      and ManagementDateTime during day of "Measurement Period"

define "Most Recent Adult Depression Screening Positive and Depression Medication Active":
  from
    "Adult Depression Medication Ordered" ActiveAdultMedications,
    "Most Recent Adult Depression Screening" LastAdultScreen,
    "Qualifying Encounter During Measurement Period" QualifyingEncounter
    where LastAdultScreen.effective.toInterval ( ) 14 days or less on or before day of start of QualifyingEncounter.period
      and LastAdultScreen.value ~ "Depression screening positive (finding)"
      and ActiveAdultMedications.medicationRequestPeriod ( ) overlaps after day of QualifyingEncounter.period

define "Patient Age 12 to 16 Years at Start of Measurement Period":
  AgeInYearsAt(date from start of "Measurement Period") in Interval[12, 16]

define "Patient Age 12 Years or Older at Start of Measurement Period":
  AgeInYearsAt(date from start of "Measurement Period") >= 12

define "Patient Age 17 Years at Start of Measurement Period":
  AgeInYearsAt(date from start of "Measurement Period") = 17

define "Patient Age 18 Years or Older at Start of Measurement Period":
  AgeInYearsAt(date from start of "Measurement Period") >= 18

define "Qualifying Encounter During Measurement Period":
  ( [USQualityCore.Encounter: "Encounter to Screen for Depression"]
    union [USQualityCore.Encounter: "Physical Therapy Evaluation"]
    union [USQualityCore.Encounter: "Telephone Visits"] ) QualifyingEncounter
    where QualifyingEncounter.period during day of "Measurement Period"
      and QualifyingEncounter.status = 'finished'

define "SDE Ethnicity":
  SDE."SDE Ethnicity"

define "SDE Payer":
  SDE."SDE Payer"

define "SDE Race":
  SDE."SDE Race"

define "SDE Sex":
  SDE."SDE Sex"