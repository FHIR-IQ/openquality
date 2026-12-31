library IschemicStrokeMortality30Day version '0.1.0'

// Computed from Medicare claims. MedicareClaims reads the stays, the transfers, the enrollment and the
// date of death.
using FHIR version '4.0.1'

include FHIRHelpers version '4.4.000' called FHIRHelpers
include MedicareClaims version '0.1.0' called Claims

codesystem "C4BBSupportingInfoType": 'http://hl7.org/fhir/us/carin-bb/CodeSystem/C4BBSupportingInfoType'

code "Type of bill": 'typeofbill' from "C4BBSupportingInfoType"

parameter "Measurement Period" Interval<DateTime>

context Patient

// ---- Populations. Each one is a list of hospital stays, one claim for each. ----

define "Initial Population":
  Claims."Acute Care Stays" Stay
    where Claims."Discharge Date"(Stay) in day of "Performance Period"
      and "Has Qualifying Diagnosis"(Stay)
      and CalculateAgeInYearsAt(Patient.birthDate.value, Claims."Admission Date"(Stay)) >= 65
      and not "Is Still A Patient"(Stay)
      and not Claims."Is Transferred In"(Stay)
      and "Was Enrolled In Medicare"(Stay)

define "Denominator":
  "Initial Population"

define "Denominator Exclusions":
  "Initial Population" Stay
    where not (Stay in "Index Stays")

define "Numerator":
  "Index Stays" Stay
    where "Died Within 30 Days"(Stay)

define "Performance Period":
  Interval[date from start of "Measurement Period", date from end of "Measurement Period"]

// ---- Index stays ----

define "Stays Without Another Exclusion":
  "Initial Population" Stay
    where not "Has Unknown Or Inconsistent Death Date"(Stay)
      and "Has Reliable Age And Sex"(Stay)
      and not "Had Hospice Care"(Stay)
      and not Claims."Left Against Medical Advice"(Stay)

// CMS draws one stay at random for each patient and year. The first one stands for it here.
define "First Stays Of Each Year":
  "Stays Without Another Exclusion" Stay
    where not exists (
      "Stays Without Another Exclusion" Earlier
        where Earlier.id != Stay.id
          and "Year Number"(Earlier) = "Year Number"(Stay)
          and ( Claims."Admission Date"(Earlier) before Claims."Admission Date"(Stay)
            or ( Claims."Admission Date"(Earlier) = Claims."Admission Date"(Stay) and Earlier.id.value < Stay.id.value ) )
    )

// One death can fall within 30 days of a stay in one year and a stay in the next. It counts once, for the
// earlier stay.
define "Index Stays":
  "First Stays Of Each Year" Stay
    where not (
      "Died Within 30 Days"(Stay)
        and exists (
          "First Stays Of Each Year" Earlier
            where "Year Number"(Earlier) < "Year Number"(Stay)
              and "Died Within 30 Days"(Earlier)
        )
    )

// Years are counted from the first day of the measurement period, by discharge date.
define function "Year Number"(stay FHIR.ExplanationOfBenefit):
  years between start of "Performance Period" and Claims."Discharge Date"(stay)

// ---- Outcome ----

define function "Died Within 30 Days"(stay FHIR.ExplanationOfBenefit):
  Coalesce(
    (difference in days between "Start Of Stay"(stay) and Claims."Date Of Death") between 0 and 30,
    false
  )

// The first day on the claim, which includes emergency or observation care in the same hospital in the
// three days before the admission. A later part of a stay billed in parts starts after the admission, so the
// earliest day on any part is used.
define function "Start Of Stay"(stay FHIR.ExplanationOfBenefit):
  Min(
    { Claims."Admission Date"(stay) }
      union (("Parts Of Stay"(stay)) Part return Claims."Statement From Date"(Part))
  )

// Every claim of the stay. There is more than one when the hospital bills it in parts.
define function "Parts Of Stay"(stay FHIR.ExplanationOfBenefit):
  Claims."Acute Care Claims" Part
    where Claims."Same Facility"(Part, stay)
      and Claims."Admission Date"(Part) = Claims."Admission Date"(stay)

// ---- Inclusion ----

define function "Has Qualifying Diagnosis"(stay FHIR.ExplanationOfBenefit):
  exists (Claims."Principal Diagnosis Codes"(stay) intersect "Ischemic Stroke")

define function "Is Still A Patient"(stay FHIR.ExplanationOfBenefit):
  '30' in Claims."Discharge Status Codes"(stay)

// Part A and Part B, or a Medicare Advantage plan (Part C), on each day of the 12 months before admission.
// During the stay Part A or a plan is enough. The patient may move between the two. Enrollment ends with a
// death in the hospital. Claims."Was Enrolled Before And During" has the same rule without that last part.
define function "Was Enrolled In Medicare"(stay FHIR.ExplanationOfBenefit):
  Claims."Covers"(
      Claims."Fee-For-Service A And B Or Medicare Advantage Periods",
      Claims."Twelve Months Before"(Claims."Admission Date"(stay)))
    and Claims."Covers"(
      Claims."Fee-For-Service Part A Or Medicare Advantage Periods",
      Interval[Claims."Admission Date"(stay), "Last Day Alive In Hospital"(stay)])

define function "Last Day Alive In Hospital"(stay FHIR.ExplanationOfBenefit):
  if Claims."Date Of Death" between Claims."Admission Date"(stay) and Claims."Discharge Date"(stay)
    then Claims."Date Of Death"
    else Claims."Discharge Date"(stay)

// ---- Exclusions ----

// Dead with no known day, dead before the admission, or dead before a discharge alive.
define function "Has Unknown Or Inconsistent Death Date"(stay FHIR.ExplanationOfBenefit):
  "Died On An Unknown Day"
    or Coalesce(Claims."Date Of Death" before Claims."Admission Date"(stay), false)
    or ( Coalesce(Claims."Date Of Death" before Claims."Discharge Date"(stay), false)
      and not "Died In Hospital"(stay) )

define "Died On An Unknown Day":
  ( Coalesce((Patient.deceased as FHIR.boolean).value, false) and Claims."Date Of Death" is null )
    or ( Claims."Date Of Death" is not null and day from Claims."Date Of Death" is null )

define function "Died In Hospital"(stay FHIR.ExplanationOfBenefit):
  exists ((Claims."Discharge Status Codes"(stay)) Status where Status in { '20', '40', '41', '42' })

define function "Has Reliable Age And Sex"(stay FHIR.ExplanationOfBenefit):
  CalculateAgeInYearsAt(Patient.birthDate.value, Claims."Admission Date"(stay)) <= 115
    and Coalesce(Patient.gender.value in { 'male', 'female' }, false)

// Any day of hospice care in the 12 months before the stay or on its first day.
define function "Had Hospice Care"(stay FHIR.ExplanationOfBenefit):
  exists (
    "Hospice Claims" Hospice
      where Coalesce(Claims."Statement From Date"(Hospice), Claims."Claim End Date"(Hospice)) on or before "Start Of Stay"(stay)
        and Claims."Claim End Date"(Hospice) on or after "Start Of Stay"(stay) - 1 year
  )

// The first digits of the type of bill are 081 or 082 on a hospice claim.
define "Hospice Claims":
  Claims."Active Claims" Claim
    where exists (
      Claim.supportingInfo Info
        where Info.category ~ "Type of bill"
          and exists (
            Info.code.coding Coding
              where Coding.system.value = 'https://www.nubc.org/CodeSystem/TypeOfBill'
                and Matches(Coding.code.value, '0?8[12][0-9A-Z]')
          )
    )

// ---- Code lists: the 2026 code specifications, table 1, written without the decimal point ----

// codes: icd-10-cm
define "Ischemic Stroke":
  {
    'G460', 'G461', 'G462', 'G463', 'G464', 'G465', 'G466', 'G467', 'I6300', 'I63011', 'I63012',
    'I63013', 'I63019', 'I6302', 'I63031', 'I63032', 'I63033', 'I63039', 'I6309', 'I6310', 'I63111',
    'I63112', 'I63113', 'I63119', 'I6312', 'I63131', 'I63132', 'I63133', 'I63139', 'I6319', 'I6320',
    'I63211', 'I63212', 'I63213', 'I63219', 'I6322', 'I63231', 'I63232', 'I63233', 'I63239',
    'I6329', 'I6330', 'I63311', 'I63312', 'I63313', 'I63319', 'I63321', 'I63322', 'I63323',
    'I63329', 'I63331', 'I63332', 'I63333', 'I63339', 'I63341', 'I63342', 'I63343', 'I63349',
    'I6339', 'I6340', 'I63411', 'I63412', 'I63413', 'I63419', 'I63421', 'I63422', 'I63423',
    'I63429', 'I63431', 'I63432', 'I63433', 'I63439', 'I63441', 'I63442', 'I63443', 'I63449',
    'I6349', 'I6350', 'I63511', 'I63512', 'I63513', 'I63519', 'I63521', 'I63522', 'I63523',
    'I63529', 'I63531', 'I63532', 'I63533', 'I63539', 'I63541', 'I63542', 'I63543', 'I63549',
    'I6359', 'I636', 'I6381', 'I6389', 'I639', 'I6781', 'I6782', 'I6789'
  }
