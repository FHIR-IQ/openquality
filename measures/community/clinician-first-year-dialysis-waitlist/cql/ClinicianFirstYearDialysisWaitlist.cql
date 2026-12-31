library ClinicianFirstYearDialysisWaitlist version '0.1.0'

// One evaluation covers one calendar year for one patient of one practitioner group. The patient
// began dialysis in the year before, so the first year on dialysis has ended by the last day of the
// year evaluated. Rate 1 asks whether the waitlist status was documented. Rate 2 finds the observed
// events. The expected events come from a national model and are not here.
using FHIR version '4.0.1'

include FHIRHelpers version '4.4.000' called FHIRHelpers
include MedicareClaims version '0.1.0' called Claims
include NursingHomeStays version '0.1.0' called NursingHome

codesystem "LOINC": 'http://loinc.org'
codesystem "SNOMEDCT": 'http://snomed.info/sct'
codesystem "HCPCS": 'http://www.cms.gov/Medicare/Coding/HCPCSReleaseCodeSets'
codesystem "ConditionVerificationStatus": 'http://terminology.hl7.org/CodeSystem/condition-ver-status'

// ---- Quality codes published by CMS in HCPCS ----

code "Waitlist status documented for the first year": 'M1259' from "HCPCS"
code "On the waitlist before dialysis": 'M1261' from "HCPCS"
code "Transplant before dialysis": 'M1262' from "HCPCS"
code "Hospice care reported": 'M1263' from "HCPCS"
code "Skilled nursing facility reported": 'M1266' from "HCPCS"

// ---- Items of the CMS Medical Evidence Report (form CMS-2728) ----

code "Date chronic dialysis began": '68358-1' from "LOINC"
code "Primary dialysis setting": '68442-3' from "LOINC"
code "Skilled nursing facility or long term care": 'LA17838-6' from "LOINC"

// ---- Waitlist and transplant ----

code "On waiting list for renal transplant": '49201000175103' from "SNOMEDCT"
code "Confirmed": 'confirmed' from "ConditionVerificationStatus"

code "Live donor renal transplant": '175901007' from "SNOMEDCT"
code "Transplant of kidney": '70536003' from "SNOMEDCT"
code "Donor renal transplantation": '313030004' from "SNOMEDCT"
code "Cadaveric renal transplant": '175902000' from "SNOMEDCT"
code "Xenograft renal transplant": '236138007' from "SNOMEDCT"
code "Allotransplantation of kidney from beating heart cadaver": '711411006' from "SNOMEDCT"
code "Allotransplantation of kidney from non-beating heart cadaver": '711413009' from "SNOMEDCT"
code "Allotransplantation of left kidney": '765478004' from "SNOMEDCT"
code "Allotransplantation of right kidney": '765479007' from "SNOMEDCT"
code "Laparoscopic transplant of kidney using robotic assistance": '782655004' from "SNOMEDCT"
code "Transplantation of kidney and pancreas": '6471000179103' from "SNOMEDCT"

// Moving a patient's own kidney is not a transplant here.
concept "Kidney Transplants From Any Donor": {
  "Live donor renal transplant", "Transplant of kidney", "Donor renal transplantation",
  "Cadaveric renal transplant", "Xenograft renal transplant",
  "Allotransplantation of kidney from beating heart cadaver",
  "Allotransplantation of kidney from non-beating heart cadaver",
  "Allotransplantation of left kidney", "Allotransplantation of right kidney",
  "Laparoscopic transplant of kidney using robotic assistance", "Transplantation of kidney and pancreas"
}

parameter "Measurement Period" Interval<DateTime>

context Patient

// ---- Both rates ----

define "Initial Population":
  "Period Is One Calendar Year"
    and "Date Dialysis Began" in day of "Year Before"
    and CalculateAgeInYearsAt(Patient.birthDate.value, "Date Dialysis Began") < 75

define "Denominator":
  "Initial Population"

define "Denominator Exclusions":
  "Was In A Nursing Home When Dialysis Began"
    or "Had Hospice Care At The Start Or In The Last Month"
    or "Was Listed Before Dialysis Began"
    or "Was Transplanted Before Dialysis Began"

// ---- Rate 1: waitlist status documented ----

define "Waitlist Status Is Documented":
  "Was Reported Since Dialysis Began"("Waitlist status documented for the first year")

// ---- Rate 2: observed waitlist events ----

define "Has Observed Waitlist Event":
  exists (
    ("Dates Placed On The Waitlist" union "Dates Of Living Donor Transplant") EventDate
      where EventDate in day of "First Year On Dialysis"
        and not Coalesce(EventDate after Claims."Date Of Death", false)
  )

// ---- The years ----

define "Performance Year":
  Interval[date from start of "Measurement Period", date from end of "Measurement Period"]

define "Period Is One Calendar Year":
  month from start of "Performance Year" = 1
    and day from start of "Performance Year" = 1
    and end of "Performance Year" = start of "Performance Year" + 1 year - 1 day

define "Year Before":
  Interval[start of "Performance Year" - 1 year, start of "Performance Year" - 1 day]

// Day 0 is the day dialysis began, and day 365 is the last on which an event counts.
define "First Year On Dialysis":
  Interval["Date Dialysis Began", "Date Dialysis Began" + 365 days]

// The calendar month that holds the last day of the first year.
define "Last Month Of The First Year":
  Interval[
    Date(year from end of "First Year On Dialysis", month from end of "First Year On Dialysis", 1),
    Date(year from end of "First Year On Dialysis", month from end of "First Year On Dialysis", 1) + 1 month - 1 day
  ]

// The date is an item of form CMS-2728, so having it also shows that the form was filled in. A form
// sent again after a break or a transplant has a later date, so the earliest is the one that counts.
define "Date Dialysis Began":
  Min(
    [Observation] Item
      where Item.status.value in { 'final', 'amended', 'corrected' }
        and Item.code ~ "Date chronic dialysis began"
        and (Item.value as FHIR.dateTime).value is not null
      return all date from (Item.value as FHIR.dateTime).value
  )

// ---- Lines of professional claims ----

define "Claim Lines":
  flatten (
    Claims."Professional Claims" Claim
      return all (
        Claim.item Line
          return all Tuple {
            service: Line.productOrService,
            startDate: Coalesce(
              (Line.serviced as FHIR.date).value,
              date from (Line.serviced as FHIR.Period)."start".value,
              Claims."Statement From Date"(Claim)
            )
          }
      )
  )

define function "Was Reported Since Dialysis Began"(qualityCode System.Code):
  exists (
    "Claim Lines" Line
      where Line.service ~ qualityCode
        and Line.startDate on or after "Date Dialysis Began"
        and Line.startDate on or before end of "Performance Year"
  )

// ---- Exclusions ----

define "Was In A Nursing Home When Dialysis Began":
  "Was Reported Since Dialysis Began"("Skilled nursing facility reported")
    or "Form Says Dialysis In A Nursing Facility"
    or exists (
      NursingHome."Nursing Home Stays" Stay
        where Stay.startDate on or before "Date Dialysis Began"
          and Stay.lastDay on or after "Date Dialysis Began"
    )

define "Form Says Dialysis In A Nursing Facility":
  exists (
    [Observation] Item
      where Item.status.value in { 'final', 'amended', 'corrected' }
        and Item.code ~ "Primary dialysis setting"
        and (Item.value as FHIR.CodeableConcept) ~ "Skilled nursing facility or long term care"
  )

define "Had Hospice Care At The Start Or In The Last Month":
  "Was Reported Since Dialysis Began"("Hospice care reported")
    or exists (
      NursingHome."Hospice Periods" Hospice
        where Hospice overlaps Interval["Date Dialysis Began", "Date Dialysis Began"]
          or Hospice overlaps "Last Month Of The First Year"
    )

define "Was Listed Before Dialysis Began":
  "Was Reported Since Dialysis Began"("On the waitlist before dialysis")
    or exists ("Dates Placed On The Waitlist" ListingDate where ListingDate before "Date Dialysis Began")

define "Was Transplanted Before Dialysis Began":
  "Was Reported Since Dialysis Began"("Transplant before dialysis")
    or exists ("Dates Of Kidney Transplant" TransplantDate where TransplantDate before "Date Dialysis Began")

// ---- The transplant waitlist ----

// One Condition is one registration with one transplant center, and its onset is the date of listing.
// A listing that has ended since still shows that the patient was placed on the waitlist.
define "Dates Placed On The Waitlist":
  [Condition] Listing
    where Listing.code ~ "On waiting list for renal transplant"
      and ( Listing.verificationStatus is null or Listing.verificationStatus ~ "Confirmed" )
      and (Listing.onset as FHIR.dateTime).value is not null
    return all date from (Listing.onset as FHIR.dateTime).value

// ---- Transplants ----

define "Dates Of Kidney Transplant":
  [Procedure] Transplant
    where Transplant.status.value = 'completed'
      and Transplant.code ~ "Kidney Transplants From Any Donor"
    return all "Day Performed"(Transplant.performed)

define "Dates Of Living Donor Transplant":
  [Procedure] Transplant
    where Transplant.status.value = 'completed'
      and Transplant.code ~ "Live donor renal transplant"
    return all "Day Performed"(Transplant.performed)

define function "Day Performed"(performed Choice<FHIR.dateTime, FHIR.Period>):
  date from Coalesce(
    (performed as FHIR.dateTime).value,
    (performed as FHIR.Period)."start".value
  )
