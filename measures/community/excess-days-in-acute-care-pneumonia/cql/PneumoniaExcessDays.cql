library PneumoniaExcessDays version '0.1.0'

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
  "Pneumonia Stays" Stay
    where Claims."Discharge Date"(Stay) in day of "Performance Period"
      and CalculateAgeInYearsAt(Patient.birthDate.value, "First Day"(Stay)) >= 65
      and Claims."Was Discharged Alive"(Stay)
      and not Claims."Is Transferred Out"(Stay)
      and not ReturnDays."Continues In A Second Claim"(Stay, "Pneumonia Stays")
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
  ReturnDays."Without Stays Within 30 Days Of An Index Stay"("Stays Without Another Exclusion", "Pneumonia Stays")

define "Stays Without Another Exclusion":
  "Initial Population" Stay
    where ReturnDays."Was Fee-For-Service Or Died After Discharge"(Stay)
      and not Claims."Left Against Medical Advice"(Stay)

define "Pneumonia Stays":
  Claims."Acute Care Stays" Stay
    where "Is Pneumonia Stay"(Stay)

// Pneumonia is the principal diagnosis, or sepsis is and pneumonia was present on admission without
// severe sepsis being present on admission.
define function "Is Pneumonia Stay"(stay FHIR.ExplanationOfBenefit):
  exists (Claims."Principal Diagnosis Codes"(stay) intersect "Pneumonia")
    or ( exists (Claims."Principal Diagnosis Codes"(stay) intersect "Sepsis")
      and exists (Claims."Secondary Diagnosis Codes Present On Admission"(stay) intersect "Pneumonia")
      and not exists (Claims."Secondary Diagnosis Codes Present On Admission"(stay) intersect "Severe Sepsis") )

// The day the admission began, also when the hospital billed it in more than one claim.
define function "First Day"(stay FHIR.ExplanationOfBenefit):
  ReturnDays."First Day"(stay, "Pneumonia Stays")

// ---- Code lists: the 2026 code specifications, tables 1 and 2, written without the decimal point ----

// Includes aspiration pneumonia (J690).
// codes: icd-10-cm
define "Pneumonia":
  {
    'A481', 'J09X1', 'J1000', 'J1001', 'J1008', 'J1100', 'J1108', 'J120', 'J121', 'J122', 'J123',
    'J1281', 'J1289', 'J129', 'J13', 'J14', 'J150', 'J151', 'J1520', 'J15211', 'J15212', 'J1529', 'J153',
    'J154', 'J155', 'J156', 'J1561', 'J1569', 'J157', 'J158', 'J159', 'J160', 'J168', 'J180', 'J181',
    'J188', 'J189', 'J690'
  }

// codes: icd-10-cm
define "Sepsis":
  {
    'A021', 'A227', 'A267', 'A327', 'A400', 'A401', 'A403', 'A408', 'A409', 'A4101', 'A4102', 'A411',
    'A412', 'A413', 'A414', 'A4150', 'A4151', 'A4152', 'A4153', 'A4154', 'A4159', 'A4181', 'A4189',
    'A419', 'A427', 'A5486', 'B377', 'T8144XA', 'T8144XD', 'T8144XS'
  }

// codes: icd-10-cm
define "Severe Sepsis":
  {
    'R6520', 'R6521', 'T8112XA', 'T8112XD', 'T8112XS'
  }
