library HeartFailureExcessDays version '0.1.0'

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
  "Heart Failure Stays" Stay
    where Claims."Discharge Date"(Stay) in day of "Performance Period"
      and CalculateAgeInYearsAt(Patient.birthDate.value, "First Day"(Stay)) >= 65
      and Claims."Was Discharged Alive"(Stay)
      and not Claims."Is Transferred Out"(Stay)
      and not ReturnDays."Continues In A Second Claim"(Stay, "Heart Failure Stays")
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
  ReturnDays."Without Stays Within 30 Days Of An Index Stay"("Stays Without Another Exclusion", "Heart Failure Stays")

define "Stays Without Another Exclusion":
  "Initial Population" Stay
    where ReturnDays."Was Fee-For-Service Or Died After Discharge"(Stay)
      and not Claims."Left Against Medical Advice"(Stay)
      and not "Had Heart Transplant Or Assist Device"(Stay)

define "Heart Failure Stays":
  Claims."Acute Care Stays" Stay
    where exists (Claims."Principal Diagnosis Codes"(Stay) intersect "Heart Failure")

// The day the admission began, also when the hospital billed it in more than one claim.
define function "First Day"(stay FHIR.ExplanationOfBenefit):
  ReturnDays."First Day"(stay, "Heart Failure Stays")

// On the index stay, a transplant complication counts only as a secondary diagnosis.
define function "Had Heart Transplant Or Assist Device"(stay FHIR.ExplanationOfBenefit):
  exists (Claims."Procedure Codes"(stay) intersect "Heart Transplants And Assist Devices")
    or exists (Claims."Secondary Diagnosis Codes"(stay) intersect "Heart Transplant Complications")
    or exists (
      Claims."Active Claims" Earlier
        where Earlier.id != stay.id
          and ( Claims."Claim End Date"(Earlier) in day of Claims."Twelve Months Before"("First Day"(stay))
            or "Is Part Of The Admission"(Earlier, stay)
            or "Ended On The First Day"(Earlier, stay) )
          and ( exists (Claims."Procedure Codes"(Earlier) intersect "Heart Transplants And Assist Devices")
            or exists (Claims."Principal Diagnosis Codes"(Earlier) intersect "Heart Transplant Complications")
            or exists (Claims."Secondary Diagnosis Codes"(Earlier) intersect "Heart Transplant Complications") )
    )

// Another claim for the same admission, when the hospital billed it in more than one.
define function "Is Part Of The Admission"(other FHIR.ExplanationOfBenefit, stay FHIR.ExplanationOfBenefit):
  other in Claims."Acute Care Claims"
    and Claims."Same Facility"(other, stay)
    and Claims."Admission Date"(other) on or after "First Day"(stay)
    and Claims."Discharge Date"(other) on or before Claims."Discharge Date"(stay)

// A hospital stay that ended on the day this admission began, such as one that ended in a transfer
// on the same day. The 12 months before admission end the day before, so they do not cover it.
define function "Ended On The First Day"(earlier FHIR.ExplanationOfBenefit, stay FHIR.ExplanationOfBenefit):
  earlier in Claims."Acute Care Claims"
    and Claims."Discharge Date"(earlier) = "First Day"(stay)

// ---- Code lists: the 2026 code specifications, tables 1 and 2, written without the decimal point ----

// codes: icd-10-cm
define "Heart Failure":
  {
    'I110', 'I130', 'I132', 'I501', 'I5020', 'I5021', 'I5022', 'I5023', 'I5030', 'I5031', 'I5032',
    'I5033', 'I5040', 'I5041', 'I5042', 'I5043', 'I50810', 'I50811', 'I50812', 'I50813', 'I50814',
    'I5082', 'I5083', 'I5084', 'I5089', 'I509'
  }

// codes: icd-10-cm
define "Heart Transplant Complications":
  {
    'T8620', 'T8621', 'T8622', 'T8623', 'T86290', 'T86298', 'T8630', 'T8631', 'T8632', 'T8633', 'T8639'
  }

// codes: icd-10-pcs
define "Heart Transplants And Assist Devices":
  {
    '02HA0QZ', '02HA0RJ', '02HA0RS', '02HA0RZ', '02HA3QZ', '02HA3RJ', '02HA3RS', '02HA3RZ', '02HA4QZ',
    '02HA4RJ', '02HA4RS', '02HA4RZ', '02HW3RZ', '02YA0Z0', '02YA0Z1', '02YA0Z2', 'X2HL0F9', 'X2HM0F9',
    'X2HX0F9'
  }
