library HeartFailureReadmission30Day version '0.1.0'

// Computed from Medicare claims. MedicareClaims reads the stays and the enrollment, and
// PlannedReadmission holds the outcome rule that the CMS readmission measures share.
using FHIR version '4.0.1'

include FHIRHelpers version '4.4.000' called FHIRHelpers
include MedicareClaims version '0.1.0' called Claims
include PlannedReadmission version '0.1.0' called Readmission

parameter "Measurement Period" Interval<DateTime>

context Patient

// ---- Populations. Each one is a list of hospital stays, one claim for each. ----

define "Initial Population":
  Claims."Acute Care Stays" Stay
    where Claims."Discharge Date"(Stay) in day of "Performance Period"
      and exists (Claims."Principal Diagnosis Codes"(Stay) intersect "Heart Failure")
      and CalculateAgeInYearsAt(Patient.birthDate.value, "First Admission Date"(Stay)) >= 65
      and Claims."Was Discharged Alive"(Stay)
      and not Claims."Is Transferred Out"(Stay)
      and not Readmission."Continues In A Second Claim"(Stay, "Heart Failure")
      and Claims."Was Enrolled Before And Between"("First Admission Date"(Stay), Claims."Discharge Date"(Stay))

define "Denominator":
  "Initial Population"

define "Denominator Exclusions":
  "Initial Population" Stay
    where not (Stay in "Index Stays")

define "Numerator":
  "Index Stays" Stay
    where Readmission."Had Unplanned Readmission"(Stay, "Heart Failure", 'standard')

define "Performance Period":
  Interval[date from start of "Measurement Period", date from end of "Measurement Period"]

// ---- Index stays ----

define "Index Stays":
  Readmission."Without Stays Within 30 Days Of An Index Admission"("Stays Without Another Exclusion", "Heart Failure")

define "Stays Without Another Exclusion":
  "Initial Population" Stay
    where Claims."Was Enrolled Or Died After Discharge"(Stay, 30)
      and not Claims."Left Against Medical Advice"(Stay)
      and not "Had Heart Transplant Or Assist Device"(Stay)

// When one admission was billed as two heart failure stays, the first day of the first one.
define function "First Admission Date"(stay FHIR.ExplanationOfBenefit):
  Readmission."First Admission Date"(stay, "Heart Failure")

// On any claim that ended in the 12 months before the admission, on any claim for the admission itself,
// or on a hospital stay that ended on the day of admission. That last one came before: a transfer on the
// same day, or a stay in the same hospital for another condition.
define function "Had Heart Transplant Or Assist Device"(stay FHIR.ExplanationOfBenefit):
  "Had Heart Transplant Or Assist Device Since"(stay, "First Admission Date"(stay))

define function "Had Heart Transplant Or Assist Device Since"(stay FHIR.ExplanationOfBenefit, admitted Date):
  exists (
    Claims."Active Claims" Earlier
      where Claims."Claim End Date"(Earlier) in day of Claims."Twelve Months Before"(admitted)
        and "Shows Heart Transplant Or Assist Device"(Earlier)
  )
    or exists (
      Claims."Acute Care Claims" Claim
        where ( Claims."Discharge Date"(Claim) = admitted or "Bills Part Of Admission"(Claim, stay, admitted) )
          and "Shows Heart Transplant Or Assist Device"(Claim)
    )

// The claims of an admission that the hospital billed in parts, `stay` included. A stay that began on
// the day of discharge is a new one.
define function "Bills Part Of Admission"(claim FHIR.ExplanationOfBenefit, stay FHIR.ExplanationOfBenefit, admitted Date):
  Claims."Same Facility"(claim, stay)
    and Claims."Admission Date"(claim) on or after admitted
    and not Claims."Is Later Stay"(claim, stay)

define function "Shows Heart Transplant Or Assist Device"(claim FHIR.ExplanationOfBenefit):
  exists (Claims."Procedure Codes"(claim) intersect "Heart Transplants And Assist Devices")
    or exists (Claims."Principal Diagnosis Codes"(claim) intersect "Heart Transplant Complications")
    or exists (Claims."Secondary Diagnosis Codes"(claim) intersect "Heart Transplant Complications")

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

