library COPDMortality30Day version '0.1.0'

// Computed from Medicare claims. MedicareClaims reads the stays, the transfers, the enrollment and the
// date of death.
using FHIR version '4.0.1'

include FHIRHelpers version '4.4.000' called FHIRHelpers
include MedicareClaims version '0.1.0' called Claims

codesystem "C4BBSupportingInfoType": 'http://hl7.org/fhir/us/carin-bb/CodeSystem/C4BBSupportingInfoType'
codesystem "C4BBClaimDiagnosisType": 'http://hl7.org/fhir/us/carin-bb/CodeSystem/C4BBClaimDiagnosisType'
codesystem "DiagnosisType": 'http://terminology.hl7.org/CodeSystem/ex-diagnosistype'

code "Type of bill": 'typeofbill' from "C4BBSupportingInfoType"
code "Principal diagnosis": 'principal' from "DiagnosisType"
code "Admitting diagnosis": 'admitting' from "DiagnosisType"
code "Patient reason for visit": 'patientreasonforvisit' from "C4BBClaimDiagnosisType"

parameter "Measurement Period" Interval<DateTime>

context Patient

// ---- Populations. Each one is a list of hospital stays, one claim for each. ----

define "Initial Population":
  Claims."Acute Care Stays" Stay
    where Claims."Discharge Date"(Stay) in day of "Performance Period"
      and "Has Qualifying Diagnosis"(Stay)
      and CalculateAgeInYearsAt(Patient.birthDate.value, Claims."Admission Date"(Stay)) >= 65
      and not "Is Still A Patient"(Stay)
      and not Claims."Is Transferred In For Condition"(Stay, "Stays For This Condition")
      and "Was In Fee-For-Service Medicare"(Stay)

define "Denominator":
  "Initial Population"

define "Denominator Exclusions":
  "Initial Population" Stay
    where not (Stay in "Index Stays")

define "Numerator":
  "Index Stays" Stay
    where "Died Within 30 Days"(Stay)

define "Performance Period":
  Interval[date from start of "Measurement Period", date from end of "Measurement Period"]

// ---- Index stays ----

define "Stays Without Another Exclusion":
  "Initial Population" Stay
    where not "Has Unknown Or Inconsistent Death Date"(Stay)
      and "Has Reliable Age And Sex"(Stay)
      and not "Had Hospice Care"(Stay)
      and not Claims."Left Against Medical Advice"(Stay)

// CMS draws one stay at random for each patient and year. The first one stands for it here.
define "First Stays Of Each Year":
  "Stays Without Another Exclusion" Stay
    where not exists (
      "Stays Without Another Exclusion" Earlier
        where Earlier.id != Stay.id
          and "Year Number"(Earlier) = "Year Number"(Stay)
          and ( Claims."Admission Date"(Earlier) before Claims."Admission Date"(Stay)
            or ( Claims."Admission Date"(Earlier) = Claims."Admission Date"(Stay) and Earlier.id.value < Stay.id.value ) )
    )

// One death can fall within 30 days of a stay in one year and a stay in the next. It counts once, for the
// earlier stay.
define "Index Stays":
  "First Stays Of Each Year" Stay
    where not (
      "Died Within 30 Days"(Stay)
        and exists (
          "First Stays Of Each Year" Earlier
            where "Year Number"(Earlier) < "Year Number"(Stay)
              and "Died Within 30 Days"(Earlier)
        )
    )

// Years are counted from the first day of the measurement period, by discharge date.
define function "Year Number"(stay FHIR.ExplanationOfBenefit):
  years between start of "Performance Period" and Claims."Discharge Date"(stay)

// ---- Outcome ----

define function "Died Within 30 Days"(stay FHIR.ExplanationOfBenefit):
  Coalesce(
    (difference in days between "Start Of Stay"(stay) and Claims."Date Of Death") between 0 and 30,
    false
  )

// The first day on the claim, which includes emergency or observation care in the same hospital in the
// three days before the admission. A later part of a stay billed in parts starts after the admission, so the
// earliest day on any part is used.
define function "Start Of Stay"(stay FHIR.ExplanationOfBenefit):
  Min(
    { Claims."Admission Date"(stay) }
      union (
        Claims."Acute Care Claims" Part
          where Claims."Same Facility"(Part, stay)
            and Claims."Admission Date"(Part) = Claims."Admission Date"(stay)
          return Claims."Statement From Date"(Part)
      )
  )

// ---- Inclusion ----

define "Stays For This Condition":
  Claims."Acute Care Stays" Stay
    where "Has Qualifying Diagnosis"(Stay)

// Chronic obstructive pulmonary disease, or acute respiratory failure with an acute episode of it as a
// secondary diagnosis.
define function "Has Qualifying Diagnosis"(stay FHIR.ExplanationOfBenefit):
  exists (Claims."Principal Diagnosis Codes"(stay) intersect "Chronic Obstructive Pulmonary Disease")
    or ( exists (Claims."Principal Diagnosis Codes"(stay) intersect "Acute Respiratory Failure")
      and exists (Claims."ICD-10-CM Codes"("Secondary Diagnoses"(stay)) intersect "Acute Episode Of Chronic Obstructive Pulmonary Disease") )

// Every diagnosis on the claim but the principal one. The diagnosis given at admission and the reason for a
// visit are separate entries, and alone they are not secondary diagnoses.
define function "Secondary Diagnoses"(claim FHIR.ExplanationOfBenefit):
  claim.diagnosis Diagnosis
    where not exists (Diagnosis.type Type where Type ~ "Principal diagnosis")
      and ( not exists Diagnosis.type
        or exists (
          Diagnosis.type Type
            where not (Type ~ "Admitting diagnosis")
              and not (Type ~ "Patient reason for visit")
        ) )

define function "Is Still A Patient"(stay FHIR.ExplanationOfBenefit):
  '30' in Claims."Discharge Status Codes"(stay)

// Part A and Part B for the 12 months before admission and Part A during the stay, with no day in a
// Medicare Advantage plan (Part C). Enrollment ends with a death in the hospital.
define function "Was In Fee-For-Service Medicare"(stay FHIR.ExplanationOfBenefit):
  Claims."Covers"(Claims."Fee-For-Service A And B Periods", Claims."Twelve Months Before"(Claims."Admission Date"(stay)))
    and Claims."Covers"(Claims."Enrolled Periods"('Part A'), Interval[Claims."Admission Date"(stay), "Last Day Alive In Hospital"(stay)])
    and not exists (
      (Claims."Enrolled Periods"('Part C')) PartC
        where PartC overlaps Interval[Claims."Admission Date"(stay) - 1 year, "Last Day Alive In Hospital"(stay)]
    )

define function "Last Day Alive In Hospital"(stay FHIR.ExplanationOfBenefit):
  if Claims."Date Of Death" between Claims."Admission Date"(stay) and Claims."Discharge Date"(stay)
    then Claims."Date Of Death"
    else Claims."Discharge Date"(stay)

// ---- Exclusions ----

// Dead with no known day, dead before the admission, or dead before a discharge alive.
define function "Has Unknown Or Inconsistent Death Date"(stay FHIR.ExplanationOfBenefit):
  "Died On An Unknown Day"
    or Coalesce(Claims."Date Of Death" before Claims."Admission Date"(stay), false)
    or ( Coalesce(Claims."Date Of Death" before Claims."Discharge Date"(stay), false)
      and not "Died In Hospital"(stay) )

define "Died On An Unknown Day":
  ( Coalesce((Patient.deceased as FHIR.boolean).value, false) and Claims."Date Of Death" is null )
    or ( Claims."Date Of Death" is not null and day from Claims."Date Of Death" is null )

define function "Died In Hospital"(stay FHIR.ExplanationOfBenefit):
  exists ((Claims."Discharge Status Codes"(stay)) Status where Status in { '20', '40', '41', '42' })

define function "Has Reliable Age And Sex"(stay FHIR.ExplanationOfBenefit):
  CalculateAgeInYearsAt(Patient.birthDate.value, Claims."Admission Date"(stay)) <= 115
    and Coalesce(Patient.gender.value in { 'male', 'female' }, false)

// Any day of hospice care in the 12 months before the stay or on its first day.
define function "Had Hospice Care"(stay FHIR.ExplanationOfBenefit):
  exists (
    "Hospice Claims" Hospice
      where Coalesce(Claims."Statement From Date"(Hospice), Claims."Claim End Date"(Hospice)) on or before "Start Of Stay"(stay)
        and Claims."Claim End Date"(Hospice) on or after "Start Of Stay"(stay) - 1 year
  )

// The first digits of the type of bill are 081 or 082 on a hospice claim.
define "Hospice Claims":
  Claims."Active Claims" Claim
    where exists (
      Claim.supportingInfo Info
        where Info.category ~ "Type of bill"
          and exists (
            Info.code.coding Coding
              where Coding.system.value = 'https://www.nubc.org/CodeSystem/TypeOfBill'
                and Matches(Coding.code.value, '0?8[12][0-9A-Z]')
          )
    )

// ---- Code lists: the 2026 code specifications, table 1, written without the decimal point ----

// codes: icd-10-cm
define "Chronic Obstructive Pulmonary Disease":
  {
    'J410', 'J411', 'J418', 'J42', 'J430', 'J431', 'J432', 'J438', 'J439', 'J440', 'J441', 'J449'
  }

// codes: icd-10-cm
define "Acute Respiratory Failure":
  {
    'J9600', 'J9601', 'J9602', 'J9620', 'J9621', 'J9622', 'J9690', 'J9691', 'J9692', 'R0603', 'R092'
  }

// codes: icd-10-cm
define "Acute Episode Of Chronic Obstructive Pulmonary Disease":
  {
    'J440', 'J441'
  }
