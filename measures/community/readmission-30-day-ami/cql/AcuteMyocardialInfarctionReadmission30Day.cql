library AcuteMyocardialInfarctionReadmission30Day version '0.1.0'

// Computed from Medicare claims. MedicareClaims reads the stays and the enrollment, and
// PlannedReadmission holds the CMS Planned Readmission Algorithm.
using FHIR version '4.0.1'

include FHIRHelpers version '4.4.000' called FHIRHelpers
include MedicareClaims version '0.1.0' called Claims
include PlannedReadmission version '0.1.0' called Readmission

parameter "Measurement Period" Interval<DateTime>

context Patient

// ---- Populations. Each one is a list of hospital stays, one claim for each. ----

define "Initial Population":
  "AMI Stays" Stay
    where Claims."Discharge Date"(Stay) in day of "Performance Period"
      and CalculateAgeInYearsAt(Patient.birthDate.value, "First Day"(Stay)) >= 65
      and Claims."Was Discharged Alive"(Stay)
      and not Claims."Is Transferred Out"(Stay)
      and not "Continues In A Second Claim"(Stay)
      and "Was Enrolled Before And During"(Stay)

define "Denominator":
  "Initial Population"

define "Denominator Exclusions":
  "Initial Population" Stay
    where not (Stay in "Index Stays")

define "Numerator":
  "Index Stays" Stay
    where "Had Unplanned Readmission"(Stay)

define "Performance Period":
  Interval[date from start of "Measurement Period", date from end of "Measurement Period"]

// ---- Stays in an acute care hospital ----

// One claim for each stay. When a hospital bills one stay in parts, the claims share an admission
// date, and the one with the latest discharge date stands for the stay. A claim that admits and
// discharges the patient on one day is a stay of its own, so a longer claim from the same day is a
// new admission. Claims."Acute Care Stays" would join the two.
define "Hospital Stays":
  Claims."Acute Care Claims" Claim
    where not exists (
      Claims."Acute Care Claims" Other
        where Other.id != Claim.id
          and Claims."Same Facility"(Other, Claim)
          and Claims."Admission Date"(Other) = Claims."Admission Date"(Claim)
          and ( ( Claims."Discharge Date"(Other) > Claims."Discharge Date"(Claim)
              and not "Is Complete One-Day Stay"(Claim) )
            or ( Claims."Discharge Date"(Other) = Claims."Discharge Date"(Claim) and Other.id.value > Claim.id.value ) )
    )

// Discharge status 30 is still a patient, so such a claim is only the first part of a stay.
define function "Is Complete One-Day Stay"(claim FHIR.ExplanationOfBenefit):
  Claims."Admission Date"(claim) = Claims."Discharge Date"(claim)
    and not ('30' in Claims."Discharge Status Codes"(claim))

// The next stay began on the day this one ended or later. After a stay of one day, both can have the
// same admission date, and then the longer one came second.
define function "Is Later Stay"(next FHIR.ExplanationOfBenefit, stay FHIR.ExplanationOfBenefit):
  Claims."Admission Date"(next) on or after Claims."Discharge Date"(stay)
    and ( Claims."Admission Date"(next) after Claims."Admission Date"(stay)
      or Claims."Discharge Date"(next) after Claims."Discharge Date"(stay) )

// ---- Stays for an acute myocardial infarction (AMI) ----

define "AMI Stays":
  "Hospital Stays" Stay
    where exists (Claims."Principal Diagnosis Codes"(Stay) intersect "Acute Myocardial Infarction")

// Part A and Part B, or Medicare Advantage, for the 12 months before the first day. During the stay
// Part A or Medicare Advantage is enough.
define function "Was Enrolled Before And During"(stay FHIR.ExplanationOfBenefit):
  Claims."Covers"(Claims."Fee-For-Service A And B Or Medicare Advantage Periods",
      Claims."Twelve Months Before"("First Day"(stay)))
    and Claims."Covers"(Claims."Fee-For-Service Part A Or Medicare Advantage Periods",
      Interval["First Day"(stay), Claims."Discharge Date"(stay)])

// ---- Index stays ----

// A stay cannot be an index stay within 30 days of the discharge from the index stay before it.
// The 30 days run from the last stay that was kept, and end at the first day of the admission.
define "Index Stays":
  "Stays Without Another Exclusion" Stay
    where Readmission."Day Number"(Claims."Discharge Date"(Stay)) in "Index Discharge Days"

define "Index Discharge Days":
  ( "Stays Without Another Exclusion" Stay
      return all Tuple {
        entered: Readmission."Day Number"("First Day"(Stay)),
        left: Readmission."Day Number"(Claims."Discharge Date"(Stay))
      }
      sort by left
  ) Next
    aggregate Kept starting (List<Integer>{ }):
      if not exists Kept or Next.entered - Max(Kept) > 30 then Kept union { Next.left } else Kept

define "Stays Without Another Exclusion":
  "Initial Population" Stay
    where Claims."Was Enrolled Or Died After Discharge"(Stay, 30)
      and not Claims."Left Against Medical Advice"(Stay)
      and not "Was Discharged On The Day Of Admission"(Stay)

define function "Was Discharged On The Day Of Admission"(stay FHIR.ExplanationOfBenefit):
  "First Day"(stay) = Claims."Discharge Date"(stay)

// ---- Outcome ----

// Only the first admission after discharge counts. If it was planned, a later one does not count.
define function "Had Unplanned Readmission"(stay FHIR.ExplanationOfBenefit):
  exists (
    ({ "First Admission Within 30 Days"(stay) }) Next
      where Next is not null
        and not Readmission."Is Planned"(Next, 'standard')
        and not "Is Same Admission"(stay, Next)
  )

define function "First Admission Within 30 Days"(stay FHIR.ExplanationOfBenefit):
  First(
    ("Admissions Within 30 Days"(stay)) Next
      where "Admission Order"(stay, Next) = Min(("Admissions Within 30 Days"(stay)) Each return "Admission Order"(stay, Each))
      sort by id.value
  )

// By the first day on the claim, then by the discharge date.
define function "Admission Order"(stay FHIR.ExplanationOfBenefit, next FHIR.ExplanationOfBenefit):
  Readmission."Days To Admission"(stay, next) * 1000
    + (difference in days between Claims."Discharge Date"(stay) and Claims."Discharge Date"(next))

define function "Admissions Within 30 Days"(stay FHIR.ExplanationOfBenefit):
  "Hospital Stays" Next
    where Next.id != stay.id
      and "Is Later Stay"(Next, stay)
      and Readmission."Days To Admission"(stay, Next) <= 30
      and not Readmission."Is Move To Rehabilitation"(stay, Next)
      and not Readmission."Is Move To Psychiatric Care"(stay, Next)

// The next claim starts on the day of discharge, in the same hospital, for AMI. It is not a readmission.
define function "Is Same Admission"(stay FHIR.ExplanationOfBenefit, next FHIR.ExplanationOfBenefit):
  Readmission."Days To Admission"(stay, next) = 0
    and Claims."Same Facility"(stay, next)
    and exists (Claims."Principal Diagnosis Codes"(next) intersect "Acute Myocardial Infarction")

// ---- One admission billed in two claims ----

// The same hospital billed a second AMI stay from the day the first one ended. CMS counts the two
// as one admission. The last claim stands for it, and "First Day" gives the day it began.
define function "Continues In A Second Claim"(stay FHIR.ExplanationOfBenefit):
  exists (
    "AMI Stays" Next
      where Next.id != stay.id
        and Claims."Same Facility"(Next, stay)
        and Claims."Admission Date"(Next) = Claims."Discharge Date"(stay)
  )

// Goes back claim by claim, from the latest to the earliest, for as long as each one ended on the
// day the next one began.
define function "First Day"(stay FHIR.ExplanationOfBenefit):
  ( "AMI Stays" Earlier
      where Earlier.id != stay.id
        and Claims."Same Facility"(Earlier, stay)
        and Claims."Discharge Date"(Earlier) on or before Claims."Admission Date"(stay)
      return all Tuple {
        entered: Claims."Admission Date"(Earlier),
        left: Claims."Discharge Date"(Earlier),
        position: Readmission."Day Number"(Claims."Discharge Date"(Earlier)) * 10000
          - (difference in days between Claims."Admission Date"(Earlier) and Claims."Discharge Date"(Earlier))
      }
      sort by position desc
  ) Part
    aggregate Start starting (Claims."Admission Date"(stay)):
      if Part.left = Start then Part.entered else Start

// ---- Code lists: the 2026 code specifications, table 1, written without the decimal point ----

// codes: icd-10-cm
define "Acute Myocardial Infarction":
  {
    'I2101', 'I2102', 'I2109', 'I2111', 'I2119', 'I2121', 'I2129', 'I213', 'I214', 'I21B'
  }
