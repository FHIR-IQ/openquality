library AcuteMyocardialInfarctionExcessDays version '0.1.0'

// Computed from Medicare claims. MedicareClaims reads the stays and the enrollment, and
// AcuteCareReturnDays holds the outcome that the CMS measures of excess days in acute care share.
using FHIR version '4.0.1'

include FHIRHelpers version '4.4.000' called FHIRHelpers
include MedicareClaims version '0.1.0' called Claims
include AcuteCareReturnDays version '0.1.0' called ReturnDays

parameter "Measurement Period" Interval<DateTime>

context Patient

// ---- Populations. Each one is a list of hospital stays, one claim for each. ----

define "Initial Population":
  "AMI Stays" Stay
    where Claims."Discharge Date"(Stay) in day of "Performance Period"
      and CalculateAgeInYearsAt(Patient.birthDate.value, "First Day"(Stay)) >= 65
      and Claims."Was Discharged Alive"(Stay)
      and not Claims."Is Transferred Out"(Stay)
      and not ReturnDays."Continues In A Second Claim"(Stay, "AMI Stays")
      and ReturnDays."Was Fee-For-Service Before And During"(Stay, "First Day"(Stay))

define "Measure Population":
  "Initial Population"

define "Measure Population Exclusions":
  "Initial Population" Stay
    where not (Stay in "Index Stays")

// Whole days from the day of discharge (day 0) through day 30.
define function "Days In Acute Care"(stay FHIR.ExplanationOfBenefit):
  ReturnDays."Days In Acute Care"(stay, 'condition-specific')

define "Performance Period":
  Interval[date from start of "Measurement Period", date from end of "Measurement Period"]

// ---- The outcome as counts of stays ----

define "Stays With Any Day In Acute Care":
  "Index Stays" Stay
    where "Days In Acute Care"(Stay) >= 1

define "Stays With Seven Or More Days In Acute Care":
  "Index Stays" Stay
    where "Days In Acute Care"(Stay) >= 7

define "Stays With An Emergency Visit":
  "Index Stays" Stay
    where exists ReturnDays."Counted Emergency Days"(Stay, 'condition-specific')

define "Stays With An Observation Stay":
  "Index Stays" Stay
    where exists ReturnDays."Counted Observation Days"(Stay, 'condition-specific')

define "Stays With An Unplanned Readmission":
  "Index Stays" Stay
    where exists ReturnDays."Counted Readmission Days"(Stay, 'condition-specific')

// ---- Index stays ----

define "Index Stays":
  ReturnDays."Without Stays Within 30 Days Of An Index Stay"("Stays Without Another Exclusion", "AMI Stays")

define "Stays Without Another Exclusion":
  "Initial Population" Stay
    where ReturnDays."Was Fee-For-Service Or Died After Discharge"(Stay)
      and not Claims."Left Against Medical Advice"(Stay)
      and not "Was Discharged On The Day Of Admission"(Stay)

define function "Was Discharged On The Day Of Admission"(stay FHIR.ExplanationOfBenefit):
  "First Day"(stay) = Claims."Discharge Date"(stay)

// AMI is acute myocardial infarction.
define "AMI Stays":
  Claims."Acute Care Stays" Stay
    where exists (Claims."Principal Diagnosis Codes"(Stay) intersect "Acute Myocardial Infarction")

// The day the admission began, also when the hospital billed it in more than one claim.
define function "First Day"(stay FHIR.ExplanationOfBenefit):
  ReturnDays."First Day"(stay, "AMI Stays")

// ---- Code lists: the 2026 code specifications, table 1, written without the decimal point ----

// codes: icd-10-cm
define "Acute Myocardial Infarction":
  {
    'I2101', 'I2102', 'I2109', 'I2111', 'I2119', 'I2121', 'I2129', 'I213', 'I214', 'I21B'
  }
