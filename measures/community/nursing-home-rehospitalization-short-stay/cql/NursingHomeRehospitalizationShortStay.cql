library NursingHomeRehospitalizationShortStay version '0.1.0'

// Computed from MDS 3.0 records and Medicare claims. NursingHomeStays builds the nursing home stays
// and holds the rules that the four CMS claims-based nursing home measures share.
using FHIR version '4.0.1'

include FHIRHelpers version '4.4.000' called FHIRHelpers
include NursingHomeStays version '0.1.0' called Stays

parameter "Measurement Period" Interval<DateTime>

context Patient

// ---- Populations. Each one is a list of nursing home stays, one MDS record for each. ----

define "Initial Population":
  (Stays."Stays Entered From A Hospital"("Performance Period")) Stay
    return Stay.record

define "Denominator":
  "Initial Population"

define "Denominator Exclusions":
  "Initial Population" Record
    where not (Record in "Eligible Records")

define "Numerator":
  "Eligible Stays" Stay
    where Stays."Had Unplanned Hospitalization Within 30 Days"(Stay.startDate)
    return Stay.record

define "Performance Period":
  Interval[date from start of "Measurement Period", date from end of "Measurement Period"]

// Stays that no exclusion removes.
define "Eligible Stays":
  Stays."Eligible Stays Entered From A Hospital"("Performance Period")

define "Eligible Records":
  "Eligible Stays" Stay
    return Stay.record
