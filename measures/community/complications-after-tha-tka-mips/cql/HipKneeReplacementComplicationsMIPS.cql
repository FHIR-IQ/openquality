library HipKneeReplacementComplicationsMIPS version '0.1.0'

// Computed from Medicare claims. HipKneeReplacement finds the operations and the complications, and MedicareClaims
// reads the claims and the enrollment.
using FHIR version '4.0.1'

include FHIRHelpers version '4.4.000' called FHIRHelpers
include MedicareClaims version '0.1.0' called Claims
include HipKneeReplacement version '0.1.0' called Replacement

parameter "Measurement Period" Interval<DateTime>

context Patient

// ---- Populations. Each one is a list of hospital stays, one claim for each. ----

define "Initial Population":
  Replacement."Elective Replacement Stays" Stay
    where Claims."Admission Date"(Stay) in day of "Performance Period"
      and "Was In Fee-For-Service Before And During"(Stay)

define "Denominator":
  "Initial Population"

define "Denominator Exclusions":
  "Initial Population" Stay
    where not (Stay in "Index Stays")

define "Numerator":
  "Index Stays" Stay
    where Replacement."Had Complication"(Stay, "Index Stays")

define "Performance Period":
  Interval[date from start of "Measurement Period", date from end of "Measurement Period"]

// ---- Index stays ----

define "Stays Without Another Exclusion":
  "Initial Population" Stay
    where "Had Part A For 90 Days After Discharge Or Died"(Stay)
      and not Replacement."Is Transferred In"(Stay)
      and not Claims."Left Against Medical Advice"(Replacement."Last Claim Of Admission"(Stay))
      and Replacement."Replacement Count"(Stay) <= 2

// The first stay of each year. The 2018 draft methodology and the hospital measure draw one stay at random for each
// patient and year. The 2026 form does not mention it.
define "Index Stays":
  "Stays Without Another Exclusion" Stay
    where not exists (
      "Stays Without Another Exclusion" Earlier
        where "Year Number"(Earlier) = "Year Number"(Stay)
          and Replacement."Stay Order"(Earlier) < Replacement."Stay Order"(Stay)
    )

// Years are counted from the first day of the measurement period, by admission date.
define function "Year Number"(stay FHIR.ExplanationOfBenefit):
  years between start of "Performance Period" and Claims."Admission Date"(stay)

define function "Discharge Date Of Admission"(stay FHIR.ExplanationOfBenefit):
  Claims."Discharge Date"(Replacement."Last Claim Of Admission"(stay))

// ---- Enrollment in fee-for-service Medicare ----

// Part A and Part B for the 12 months before admission, and Part A during the stay.
define function "Was In Fee-For-Service Before And During"(stay FHIR.ExplanationOfBenefit):
  "Was In Fee-For-Service"(Claims."Fee-For-Service A And B Periods",
      Claims."Twelve Months Before"(Claims."Admission Date"(stay)))
    and "Was In Fee-For-Service"(Claims."Enrolled Periods"('Part A'),
      Interval[Claims."Admission Date"(stay), "Discharge Date Of Admission"(stay)])

define function "Had Part A For 90 Days After Discharge Or Died"(stay FHIR.ExplanationOfBenefit):
  Replacement."Died During Stay"(stay)
    or Replacement."Died Within Days"(stay, 90)
    or "Was In Fee-For-Service"(Claims."Enrolled Periods"('Part A'),
      Interval["Discharge Date Of Admission"(stay), "Discharge Date Of Admission"(stay) + 90 days])

// A person in Medicare Advantage (Part C) still has Part A and Part B, so those alone do not show fee-for-service.
define function "Was In Fee-For-Service"(periods List<Interval<Date>>, window Interval<Date>):
  Claims."Covers"(periods, window)
    and not exists (
      (Claims."Enrolled Periods"('Part C')) Advantage
        where Advantage overlaps window
    )
