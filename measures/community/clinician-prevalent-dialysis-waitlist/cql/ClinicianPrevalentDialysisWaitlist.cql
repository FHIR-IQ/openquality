library ClinicianPrevalentDialysisWaitlist version '0.1.0'

// One evaluation covers one calendar year for one patient of one practitioner group. Rate 1 asks
// whether the waitlist status was documented. Rate 2 finds the observed events of the waitlist
// ratio. The expected events come from a national model and are not here.
using FHIR version '4.0.1'

include FHIRHelpers version '4.4.000' called FHIRHelpers
include MedicareClaims version '0.1.0' called Claims
include NursingHomeStays version '0.1.0' called NursingHome

codesystem "LOINC": 'http://loinc.org'
codesystem "SNOMEDCT": 'http://snomed.info/sct'
codesystem "HCPCS": 'http://www.cms.gov/Medicare/Coding/HCPCSReleaseCodeSets'
codesystem "CPT": 'http://www.ama-assn.org/go/cpt'
codesystem "ConditionClinicalStatus": 'http://terminology.hl7.org/CodeSystem/condition-clinical'
codesystem "ConditionVerificationStatus": 'http://terminology.hl7.org/CodeSystem/condition-ver-status'

// ---- Quality codes of the specification ----

code "Received monthly capitation payment dialysis services": 'M1491' from "HCPCS"
code "Admitted to a skilled nursing facility in the period": 'M1486' from "HCPCS"
code "In hospice in the year before or in the period": 'M1487' from "HCPCS"
code "Dementia in the year before or in the period": 'M1488' from "HCPCS"
code "Waitlist status documented": 'M1489' from "HCPCS"

// ---- Services paid by the monthly capitation payment for ESRD ----

code "CPT 90951": '90951' from "CPT"
code "CPT 90952": '90952' from "CPT"
code "CPT 90953": '90953' from "CPT"
code "CPT 90954": '90954' from "CPT"
code "CPT 90955": '90955' from "CPT"
code "CPT 90956": '90956' from "CPT"
code "CPT 90957": '90957' from "CPT"
code "CPT 90958": '90958' from "CPT"
code "CPT 90959": '90959' from "CPT"
code "CPT 90960": '90960' from "CPT"
code "CPT 90961": '90961' from "CPT"
code "CPT 90962": '90962' from "CPT"
code "CPT 90963": '90963' from "CPT"
code "CPT 90964": '90964' from "CPT"
code "CPT 90965": '90965' from "CPT"
code "CPT 90966": '90966' from "CPT"
code "CPT 90967": '90967' from "CPT"
code "CPT 90968": '90968' from "CPT"
code "CPT 90969": '90969' from "CPT"
code "CPT 90970": '90970' from "CPT"

concept "Monthly Capitation Services": {
  "CPT 90951", "CPT 90952", "CPT 90953", "CPT 90954", "CPT 90955", "CPT 90956", "CPT 90957",
  "CPT 90958", "CPT 90959", "CPT 90960", "CPT 90961", "CPT 90962", "CPT 90963", "CPT 90964",
  "CPT 90965", "CPT 90966", "CPT 90967", "CPT 90968", "CPT 90969", "CPT 90970"
}

// ---- Dialysis start, waitlist and transplant ----

code "Date chronic dialysis began": '68358-1' from "LOINC"

code "On waiting list for renal transplant": '49201000175103' from "SNOMEDCT"
code "Active": 'active' from "ConditionClinicalStatus"
code "Recurrence": 'recurrence' from "ConditionClinicalStatus"
code "Relapse": 'relapse' from "ConditionClinicalStatus"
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

// ---- Rate 1: waitlist status documented ----

define "Initial Population":
  "Period Is One Calendar Year"
    and CalculateAgeInYearsAt(Patient.birthDate.value, start of "Performance Year") < 75
    and "Received Monthly Capitation Services In The Year"

define "Denominator":
  "Initial Population"

define "Denominator Exclusions":
  "Was In A Nursing Home During The Year"
    or "Had Hospice Care In The Year Or The Year Before"
    or "Has Dementia Reported"

define "Waitlist Status Is Documented":
  "Was Reported In The Year"("Waitlist status documented")

// ---- Rate 2: observed waitlist events ----

define "Waitlist Event Exclusions":
  "Denominator Exclusions"
    or "Was Listed Or Transplanted Before Dialysis Began"

define "Has Observed Waitlist Event":
  exists (
    ("Dates Placed On The Waitlist" union "Dates Of Living Donor Transplant") EventDate
      where EventDate in day of "Performance Year"
        and "Was On Dialysis"(EventDate)
        and not "Was Already Listed"(EventDate)
        and not Coalesce(EventDate after Claims."Date Of Death", false)
  )

// ---- The year ----

define "Performance Year":
  Interval[date from start of "Measurement Period", date from end of "Measurement Period"]

// The exclusions and the model are tied to a calendar year, so another period counts nobody.
define "Period Is One Calendar Year":
  month from start of "Performance Year" = 1
    and day from start of "Performance Year" = 1
    and end of "Performance Year" = start of "Performance Year" + 1 year - 1 day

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
            ),
            isTelehealth: exists (
              ((Line.location as FHIR.CodeableConcept).coding) Place
                where Place.system.value = 'https://www.cms.gov/Medicare/Coding/place-of-service-codes/Place_of_Service_Code_Set'
                  and Place.code.value in { '02', '10' }
            )
          }
      )
  )

define function "Was Reported In The Year"(qualityCode System.Code):
  exists (
    "Claim Lines" Line
      where Line.service ~ qualityCode
        and Line.startDate in day of "Performance Year"
  )

// The measure is not open to telehealth, places of service 02 and 10.
define "Received Monthly Capitation Services In The Year":
  exists (
    "Claim Lines" Line
      where ( Line.service ~ "Received monthly capitation payment dialysis services"
          or Line.service ~ "Monthly Capitation Services" )
        and not Line.isTelehealth
        and Line.startDate in day of "Performance Year"
  )

// ---- Exclusions ----

define "Was In A Nursing Home During The Year":
  "Was Reported In The Year"("Admitted to a skilled nursing facility in the period")
    or exists (
      NursingHome."Nursing Home Stays" Stay
        where Stay.startDate on or before end of "Performance Year"
          and Stay.lastDay on or after start of "Performance Year"
    )

define "Had Hospice Care In The Year Or The Year Before":
  "Was Reported In The Year"("In hospice in the year before or in the period")
    or exists (
      NursingHome."Hospice Periods" Hospice
        where Hospice overlaps Interval[start of "Performance Year" - 1 year, end of "Performance Year"]
    )

// The specification lists no diagnosis codes for dementia, only this quality code.
define "Has Dementia Reported":
  "Was Reported In The Year"("Dementia in the year before or in the period")

// This can only be known when the date on which dialysis first began is recorded.
define "Was Listed Or Transplanted Before Dialysis Began":
  exists ("Waitlist Listings" Listing where Listing.startDate before "Recorded Date Dialysis Began")
    or exists ("Dates Of Kidney Transplant" TransplantDate where TransplantDate before "Recorded Date Dialysis Began")

// ---- Time on dialysis ----

define "Recorded Date Dialysis Began":
  Min(
    [Observation] Item
      where Item.status.value in { 'final', 'amended', 'corrected' }
        and Item.code ~ "Date chronic dialysis began"
        and (Item.value as FHIR.dateTime).value is not null
      return all date from (Item.value as FHIR.dateTime).value
  )

// Telehealth keeps a patient out of the population, but it does not mean that dialysis stopped.
define "Monthly Capitation Dates":
  "Claim Lines" Line
    where Line.service ~ "Monthly Capitation Services"
    return all Line.startDate

// The quality code says that there was dialysis at some time in its year, up to the day it was reported.
define "Dates Dialysis Was Reported":
  "Claim Lines" Line
    where Line.service ~ "Received monthly capitation payment dialysis services"
    return all Line.startDate

// Without a recorded date the first monthly service in the data stands for it, or the quality code if
// that was reported earlier. With the quality code alone, the start is unknown, and the patient is
// taken to have been on dialysis all along.
define "First Date Of Dialysis":
  Coalesce(
    "Recorded Date Dialysis Began",
    if exists "Monthly Capitation Dates"
      then Min("Monthly Capitation Dates" union "Dates Dialysis Was Reported")
      else null
  )

define function "Was On Dialysis"(onDate Date):
  Coalesce("First Date Of Dialysis" on or before onDate, true)
    and not exists (
      "Dates Of Kidney Transplant" TransplantDate
        where TransplantDate before onDate
          and not "Had Returned To Dialysis"(TransplantDate, onDate)
    )

// After a transplant, time on dialysis starts again with a monthly service that begins later. The
// quality code shows the return when the transplant was in an earlier year than the code. If it was
// reported only after onDate, it does so unless monthly services show when dialysis began again.
define function "Had Returned To Dialysis"(transplantDate Date, onDate Date):
  exists (
    "Monthly Capitation Dates" ServiceDate
      where ServiceDate after transplantDate
        and ServiceDate on or before onDate
  )
    or exists (
      "Dates Dialysis Was Reported" ReportDate
        where year from ReportDate > year from transplantDate
          and ( ReportDate on or before onDate
            or ( ReportDate in day of "Performance Year"
              and not exists ("Monthly Capitation Dates" ServiceDate where ServiceDate after transplantDate) ) )
    )

// ---- The transplant waitlist ----

// One Condition is one registration with one transplant center: onset is the date of listing and
// abatement the date of removal. A listing without a removal date lasts while the Condition is active.
define "Waitlist Listings":
  [Condition] Listing
    where Listing.code ~ "On waiting list for renal transplant"
      and ( Listing.verificationStatus is null or Listing.verificationStatus ~ "Confirmed" )
      and (Listing.onset as FHIR.dateTime).value is not null
    return all Tuple {
      startDate: date from (Listing.onset as FHIR.dateTime).value,
      endDate: date from (Listing.abatement as FHIR.dateTime).value,
      isOpen: Listing.abatement is null
        and ( Listing.clinicalStatus is null
          or Listing.clinicalStatus ~ "Active"
          or Listing.clinicalStatus ~ "Recurrence"
          or Listing.clinicalStatus ~ "Relapse" )
    }

define "Dates Placed On The Waitlist":
  "Waitlist Listings" Listing
    return all Listing.startDate

// A second registration, or a move to another center on the day of removal, is not a new placement.
define function "Was Already Listed"(onDate Date):
  exists (
    "Waitlist Listings" Listing
      where Listing.startDate before onDate
        and ( Listing.isOpen or Listing.endDate on or after onDate )
  )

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
