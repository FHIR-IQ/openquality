library RehabilitationPreventableReadmissionWithinStay version '0.1.0'

// Computed from Medicare claims. PreventableReadmission builds the stays and holds the code lists.
using FHIR version '4.0.1'

include FHIRHelpers version '4.4.000' called FHIRHelpers
include MedicareClaims version '0.1.0' called Claims
include PreventableReadmission version '0.1.0' called Preventable

parameter "Measurement Period" Interval<DateTime>

context Patient

// ---- Populations. Each one is a list of rehabilitation stays, one claim for each. ----

// Status 30 means that the patient is still there, so that stay has not ended.
define "Initial Population":
  Preventable."Rehabilitation Stays" Stay
    where Claims."Discharge Date"(Stay) in day of "Performance Period"
      and not Preventable."Has Discharge Status"(Stay, { '30' })

define "Denominator":
  "Initial Population"

define "Denominator Exclusions":
  "Initial Population" Stay
    where not (Stay in "Index Stays")

define "Numerator":
  "Index Stays" Stay
    where Preventable."Had Preventable Admission"(
      Claims."Admission Date"(Stay),
      "Days Of Stay"(Stay),
      Preventable."Preventable Within Stay"
    )

define "Performance Period":
  Interval[date from start of "Measurement Period", date from end of "Measurement Period"]

// ---- Index stays ----

define "Index Stays":
  "Initial Population" Stay
    where Preventable."Is Eligible Rehabilitation Stay"(Stay)
      and "Was Enrolled Before And During"(Stay)

define function "Was Enrolled Before And During"(stay FHIR.ExplanationOfBenefit):
  Preventable."Was In Fee-For-Service Part A Until Death"(
    Interval[Claims."Admission Date"(stay) - 365 days, Claims."Discharge Date"(stay)]
  )

// From the day of admission to the day of discharge, with both days.
define function "Days Of Stay"(stay FHIR.ExplanationOfBenefit):
  Interval[Claims."Admission Date"(stay), Claims."Discharge Date"(stay)]
