library RehabilitationPreventableReadmissionPostDischarge version '0.1.0'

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
      "31 Days After"(Stay),
      Preventable."Preventable After Discharge"
    )

define "Performance Period":
  Interval[date from start of "Measurement Period", date from end of "Measurement Period"]

// ---- Index stays ----

define "Index Stays":
  "Initial Population" Stay
    where Preventable."Is Eligible Rehabilitation Stay"(Stay)
      and not Preventable."Has Discharge Status"(Stay, "Died Statuses")
      and not Preventable."Has Discharge Status"(Stay, "Hospital Statuses")
      and "Was Enrolled Before And After"(Stay)

define "Died Statuses":
  { '20', '40', '41', '42' }

// Short-term, critical access, cancer or children's, long-term care and psychiatric hospitals, in
// pairs. The second of each pair is the same place with a planned readmission to a hospital.
define "Hospital Statuses":
  { '02', '82', '66', '94', '05', '85', '63', '91', '65', '93' }

define function "Was Enrolled Before And After"(stay FHIR.ExplanationOfBenefit):
  Preventable."Was In Fee-For-Service Part A Until Death"(
    Interval[Claims."Admission Date"(stay) - 365 days, end of "31 Days After"(stay)]
  )

// The day of discharge is day 0.
define function "31 Days After"(stay FHIR.ExplanationOfBenefit):
  Interval[Claims."Discharge Date"(stay), Claims."Discharge Date"(stay) + 31 days]
