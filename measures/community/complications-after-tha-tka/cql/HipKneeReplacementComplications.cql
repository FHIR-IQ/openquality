library HipKneeReplacementComplications version '0.1.0'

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
    where "Discharge Date Of Admission"(Stay) in day of "Performance Period"
      and not Replacement."Is Transferred In"(Stay)
      and "Was Enrolled Before And During"(Stay)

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
    where "Was Enrolled For 90 Days Or Died"(Stay)
      and not Claims."Left Against Medical Advice"(Replacement."Last Claim Of Admission"(Stay))
      and Replacement."Replacement Count"(Stay) <= 2

// CMS draws one stay at random for each patient and year. The first one stands for it here.
define "Index Stays":
  "Stays Without Another Exclusion" Stay
    where not exists (
      "Stays Without Another Exclusion" Earlier
        where "Year Number"(Earlier) = "Year Number"(Stay)
          and Replacement."Stay Order"(Earlier) < Replacement."Stay Order"(Stay)
    )

// Years are counted from the first day of the measurement period, by discharge date.
define function "Year Number"(stay FHIR.ExplanationOfBenefit):
  years between start of "Performance Period" and "Discharge Date Of Admission"(stay)

define function "Discharge Date Of Admission"(stay FHIR.ExplanationOfBenefit):
  Claims."Discharge Date"(Replacement."Last Claim Of Admission"(stay))

// ---- Medicare enrollment ----

// Part A and Part B, or Medicare Advantage, for the 12 months before admission. During the stay Part A or Medicare
// Advantage is enough.
define function "Was Enrolled Before And During"(stay FHIR.ExplanationOfBenefit):
  Claims."Covers"(Claims."Fee-For-Service A And B Or Medicare Advantage Periods",
      Claims."Twelve Months Before"(Claims."Admission Date"(stay)))
    and Claims."Covers"(Claims."Fee-For-Service Part A Or Medicare Advantage Periods",
      Interval[Claims."Admission Date"(stay), "Discharge Date Of Admission"(stay)])

// The 90 days run from the start of the stay and not from discharge.
define function "Was Enrolled For 90 Days Or Died"(stay FHIR.ExplanationOfBenefit):
  Replacement."Died Within Days"(stay, 90)
    or Claims."Covers"(Claims."Fee-For-Service A And B Or Medicare Advantage Periods",
      Interval[Claims."Admission Date"(stay), Replacement."Start Of Stay"(stay) + 90 days])
