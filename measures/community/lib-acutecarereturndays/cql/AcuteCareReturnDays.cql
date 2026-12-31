library AcuteCareReturnDays version '0.1.0'

// Emergency visits, observation stays and days in acute care after a hospital stay, read from
// Medicare claims, as the CMS measures of excess days in acute care (EDAC) count them.
using FHIR version '4.0.1'

include FHIRHelpers version '4.4.000' called FHIRHelpers
include MedicareClaims version '0.1.0' called Claims
include PlannedReadmission version '0.1.0' called Readmission

codesystem "CPT": 'http://www.ama-assn.org/go/cpt'
codesystem "HCPCS": 'http://www.cms.gov/Medicare/Coding/HCPCSReleaseCodeSets'
codesystem "NUBC Revenue Codes": 'https://www.nubc.org/CodeSystem/RevenueCodes'
codesystem "Place Of Service": 'https://www.cms.gov/Medicare/Coding/place-of-service-codes/Place_of_Service_Code_Set'

code "HCPCS G0378": 'G0378' from "HCPCS"
code "CPT 99217": '99217' from "CPT"
code "CPT 99218": '99218' from "CPT"
code "CPT 99219": '99219' from "CPT"
code "CPT 99220": '99220' from "CPT"
code "CPT 99221": '99221' from "CPT"
code "CPT 99222": '99222' from "CPT"
code "CPT 99223": '99223' from "CPT"
code "CPT 99234": '99234' from "CPT"
code "CPT 99235": '99235' from "CPT"
code "CPT 99236": '99236' from "CPT"
code "CPT 99238": '99238' from "CPT"
code "CPT 99239": '99239' from "CPT"

code "Revenue 0024": '0024' from "NUBC Revenue Codes"
code "Revenue 0118": '0118' from "NUBC Revenue Codes"
code "Revenue 0128": '0128' from "NUBC Revenue Codes"
code "Revenue 0138": '0138' from "NUBC Revenue Codes"
code "Revenue 0148": '0148' from "NUBC Revenue Codes"
code "Revenue 0158": '0158' from "NUBC Revenue Codes"
code "Revenue 0450": '0450' from "NUBC Revenue Codes"
code "Revenue 0451": '0451' from "NUBC Revenue Codes"
code "Revenue 0452": '0452' from "NUBC Revenue Codes"
code "Revenue 0456": '0456' from "NUBC Revenue Codes"
code "Revenue 0459": '0459' from "NUBC Revenue Codes"
code "Revenue 0762": '0762' from "NUBC Revenue Codes"
code "Revenue 0981": '0981' from "NUBC Revenue Codes"

code "Place 19": '19' from "Place Of Service"
code "Place 22": '22' from "Place Of Service"

context Patient

// ==== For any measure: emergency visits and observation stays in an interval of dates ====

// Outpatient hospital claims with an emergency visit that began in the window. An emergency visit
// that ended in admission to the same hospital is on the inpatient claim, so it is not here.
define function "Emergency Visits"(window Interval<Date>):
  Claims."Outpatient Institutional Claims" Claim
    where exists (("Emergency Visit Periods"(Claim)) Visited where start of Visited in window)

// The same, without the visits that went on to an observation stay on the same claim.
define function "Treat-And-Release Emergency Visits"(window Interval<Date>):
  ("Emergency Visits"(window)) Claim
    where not exists "Observation Periods"(Claim)

// Outpatient hospital claims with an observation stay that began in the window.
define function "Observation Stays"(window Interval<Date>):
  Claims."Outpatient Institutional Claims" Claim
    where exists (("Observation Periods"(Claim)) Observed where start of Observed in window)

// The emergency visits on one claim, from the dates of its lines. Lines on dates that follow each
// other are one visit that went on past midnight.
define function "Emergency Visit Periods"(claim FHIR.ExplanationOfBenefit):
  collapse (
    claim.item Line
      where "Is Emergency Line"(Line)
        and "Line Date"(claim, Line) is not null
      return Interval["Line Date"(claim, Line), "Line Date"(claim, Line)]
  )

// The days of observation on one claim. Hours are the units of the line, rounded up to whole days.
// Days that touch are joined, so one stay is one period. No units are read as one day.
define function "Observation Periods"(claim FHIR.ExplanationOfBenefit):
  collapse (
    claim.item Line
      where "Is Observation Line"(Line)
        and "Line Date"(claim, Line) is not null
        and Coalesce(Line.quantity.value.value, 1.0) > 0
      return Interval[
        "Line Date"(claim, Line),
        "Days Later"("Line Date"(claim, Line), Ceiling(Coalesce(Line.quantity.value.value, 1.0) / 24) - 1)
      ]
  )

// How many calendar days the periods cover. A day in two of them counts once.
define function "Number Of Days"(periods List<Interval<Date>>):
  Coalesce(
    Sum((collapse periods) Period return all (difference in days between start of Period and end of Period) + 1),
    0
  )

// ---- Claim lines ----

define function "Is Observation Line"(line FHIR.ExplanationOfBenefit.Item):
  line.productOrService ~ "HCPCS G0378"
    or line.revenue ~ "Revenue 0762"

// A line with both kinds of code is observation.
define function "Is Emergency Line"(line FHIR.ExplanationOfBenefit.Item):
  "Is One Of"(line.revenue, {
      "Revenue 0450", "Revenue 0451", "Revenue 0452", "Revenue 0456", "Revenue 0459", "Revenue 0981"
    })
    and not "Is Observation Line"(line)

define function "Line Date"(claim FHIR.ExplanationOfBenefit, line FHIR.ExplanationOfBenefit.Item):
  Coalesce(
    (line.serviced as FHIR.date).value,
    date from (line.serviced as FHIR.Period)."start".value,
    Claims."Statement From Date"(claim)
  )

define function "Is One Of"(concept FHIR.CodeableConcept, codes List<System.Code>):
  exists (codes Entry where concept ~ Entry)

define function "Days Later"(onDate Date, dayCount Integer):
  onDate + System.Quantity { value: ToDecimal(dayCount), unit: 'days' }

// ==== Days in acute care after a stay ====

// `edition` is 'condition-specific' for the AMI, heart failure and pneumonia measures, and
// 'diabetes' for the diabetes measure. They differ in three ways: which physician codes mean
// observation, whether the day of discharge from a readmission counts, and overlapping events.
define function "Days In Acute Care"(stay FHIR.ExplanationOfBenefit, edition String):
  "Number Of Days"(
    "Counted Readmission Days"(stay, edition)
      union "Counted Observation Days"(stay, edition)
      union "Counted Emergency Days"(stay, edition)
  )

// From the day of discharge, which is day 0, through day 30.
define function "Days 0 To 30"(stay FHIR.ExplanationOfBenefit):
  Interval[Claims."Discharge Date"(stay), "Days Later"(Claims."Discharge Date"(stay), 30)]

// ---- Unplanned readmissions ----

// All of them count, also one that follows a planned readmission.
define function "Unplanned Readmissions"(stay FHIR.ExplanationOfBenefit):
  (Readmission."Admissions Within 30 Days"(stay)) Next
    where not Readmission."Is Planned"(Next, 'standard')
      and not "Is Rehabilitation Stay"(Next)

define function "Is Rehabilitation Stay"(admission FHIR.ExplanationOfBenefit):
  exists (
    admission.item Line
      where "Is One Of"(Line.revenue, {
        "Revenue 0024", "Revenue 0118", "Revenue 0128", "Revenue 0138", "Revenue 0148", "Revenue 0158"
      })
  )

define function "Counted Readmission Days"(stay FHIR.ExplanationOfBenefit, edition String):
  ("Unplanned Readmissions"(stay)) Next
    let entered: Claims."Admission Date"(Next),
      lastDay: Min({
        "Last Counted Day"(Next, edition),
        end of "Days 0 To 30"(stay),
        Claims."Date Of Death"
      })
    where entered on or before lastDay
    return Interval[entered, lastDay]

// The day before discharge, or the day of discharge in the diabetes measure. A stay that ends on
// the day it began is one day in both.
define function "Last Counted Day"(admission FHIR.ExplanationOfBenefit, edition String):
  if edition = 'diabetes' or Claims."Discharge Date"(admission) = Claims."Admission Date"(admission)
    then Claims."Discharge Date"(admission)
  else Claims."Discharge Date"(admission) - 1 day

// ---- Observation ----

define function "Counted Observation Days"(stay FHIR.ExplanationOfBenefit, edition String):
  ("All Observation Days"(stay, edition)) Observed
    where not ( edition = 'diabetes'
      and exists (("Counted Readmission Days"(stay, edition)) Worse where Worse overlaps Observed) )

define function "All Observation Days"(stay FHIR.ExplanationOfBenefit, edition String):
  ( flatten (
      ("Observation Stays"("Days 0 To 30"(stay))) Claim
        return ("Observation Periods"(Claim)) Observed
          where start of Observed in "Days 0 To 30"(stay)
          return Observed intersect "Days 0 To 30"(stay)
    ) )
    union "Physician Observation Days"("Days 0 To 30"(stay), edition)

// A physician claim is read only when no hospital claim for observation is there: none that began
// in the window and has claim dates within one day of the physician claim.
define function "Physician Observation Days"(window Interval<Date>, edition String):
  flatten (
    Claims."Professional Claims" Visit
      where not exists (
        ("Observation Stays"(window)) Facility
          where Claims."Statement From Date"(Visit) on or before Claims."Claim End Date"(Facility) + 1 day
            and Claims."Claim End Date"(Visit) on or after Claims."Statement From Date"(Facility) - 1 day
      )
      return Visit.item Line
        where "Is Physician Observation Line"(Visit, Line, edition)
          and "Line Date"(Visit, Line) in window
        return Interval["Line Date"(Visit, Line), "Line Date"(Visit, Line)]
  )

// The codes for observation changed on January 1, 2023. The ones since then are not for observation
// only, so CMS also asks for an outpatient hospital as the place of service. The diabetes measure
// names the old codes only, for every year.
define function "Is Physician Observation Line"(claim FHIR.ExplanationOfBenefit, line FHIR.ExplanationOfBenefit.Item, edition String):
  if edition = 'diabetes' or "Line Date"(claim, line) before @2023-01-01
    then "Is One Of"(line.productOrService, {
      "CPT 99217", "CPT 99218", "CPT 99219", "CPT 99220", "CPT 99234", "CPT 99235", "CPT 99236"
    })
  else "Is One Of"(line.productOrService, {
      "CPT 99221", "CPT 99222", "CPT 99223", "CPT 99234", "CPT 99235", "CPT 99236", "CPT 99238", "CPT 99239"
    })
    and "Is One Of"(line.location as FHIR.CodeableConcept, { "Place 19", "Place 22" })

// ---- Emergency visits ----

// One day for each visit, the day it began, whatever its length.
define function "Counted Emergency Days"(stay FHIR.ExplanationOfBenefit, edition String):
  ("All Emergency Visit Periods"("Days 0 To 30"(stay))) Visited
    where not ( edition = 'diabetes'
      and exists (
        ("Counted Readmission Days"(stay, edition) union "All Observation Days"(stay, edition)) Worse
          where Worse overlaps Visited
      ) )
    return Interval[start of Visited, start of Visited]

define function "All Emergency Visit Periods"(window Interval<Date>):
  flatten (
    ("Emergency Visits"(window)) Claim
      return ("Emergency Visit Periods"(Claim)) Visited
        where start of Visited in window
  )

// ==== Index stays ====

// `conditionStays` are the acute care stays for the condition a measure is about.

// The same hospital billed a second stay for the condition from the day the first one ended. CMS
// counts the two as one admission. The last claim stands for it, and "First Day" gives the day it began.
define function "Continues In A Second Claim"(stay FHIR.ExplanationOfBenefit, conditionStays List<FHIR.ExplanationOfBenefit>):
  exists (
    conditionStays Next
      where Next.id != stay.id
        and Claims."Same Facility"(Next, stay)
        and Claims."Admission Date"(Next) = Claims."Discharge Date"(stay)
        and Claims."Admission Date"(Next) after Claims."Admission Date"(stay)
  )

// Goes back claim by claim, from the latest to the earliest, for as long as each one ended on the
// day the next one began.
define function "First Day"(stay FHIR.ExplanationOfBenefit, conditionStays List<FHIR.ExplanationOfBenefit>):
  ( conditionStays Earlier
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

// A stay cannot be an index stay within 30 days of the discharge from the index stay before it.
// The 30 days run from the last stay that was kept, and end at the first day of the admission.
define function "Without Stays Within 30 Days Of An Index Stay"(stays List<FHIR.ExplanationOfBenefit>, conditionStays List<FHIR.ExplanationOfBenefit>):
  stays Stay
    where Readmission."Day Number"(Claims."Discharge Date"(Stay)) in "Index Discharge Days"(stays, conditionStays)

define function "Index Discharge Days"(stays List<FHIR.ExplanationOfBenefit>, conditionStays List<FHIR.ExplanationOfBenefit>):
  ( stays Stay
      return all Tuple {
        entered: Readmission."Day Number"("First Day"(Stay, conditionStays)),
        left: Readmission."Day Number"(Claims."Discharge Date"(Stay))
      }
      sort by left
  ) Next
    aggregate Kept starting (List<Integer>{ }):
      if not exists Kept or Next.entered - Max(Kept) > 30 then Kept union { Next.left } else Kept

// ==== Enrollment ====

// Part A and Part B, or Medicare Advantage, for the 12 months before the first day. During the stay
// Part A or Medicare Advantage is enough.
define function "Was Enrolled Before And During"(stay FHIR.ExplanationOfBenefit, firstDay Date):
  Claims."Covers"(Claims."Fee-For-Service A And B Or Medicare Advantage Periods", Claims."Twelve Months Before"(firstDay))
    and Claims."Covers"(Claims."Fee-For-Service Part A Or Medicare Advantage Periods",
      Interval[firstDay, Claims."Discharge Date"(stay)])

// The same without Medicare Advantage. A member of a Medicare Advantage plan keeps Part A and Part B,
// so a day in Part C is not a fee-for-service day.
define function "Was Fee-For-Service Before And During"(stay FHIR.ExplanationOfBenefit, firstDay Date):
  Claims."Covers"(Claims."Fee-For-Service A And B Periods", Claims."Twelve Months Before"(firstDay))
    and Claims."Covers"(Claims."Enrolled Periods"('Part A'), Interval[firstDay, Claims."Discharge Date"(stay)])
    and not "Has Medicare Advantage In"(Interval[firstDay - 1 year, Claims."Discharge Date"(stay)])

// Fee-for-service through day 30, or died 1 to 30 days after discharge.
define function "Was Fee-For-Service Or Died After Discharge"(stay FHIR.ExplanationOfBenefit):
  Coalesce(
      (difference in days between Claims."Discharge Date"(stay) and Claims."Date Of Death") between 1 and 30,
      false
    )
    or ( Claims."Covers"(Claims."Fee-For-Service A And B Periods", "Days 0 To 30"(stay))
      and not "Has Medicare Advantage In"("Days 0 To 30"(stay)) )

define function "Has Medicare Advantage In"(window Interval<Date>):
  exists ((Claims."Enrolled Periods"('Part C')) Period where Period overlaps window)
