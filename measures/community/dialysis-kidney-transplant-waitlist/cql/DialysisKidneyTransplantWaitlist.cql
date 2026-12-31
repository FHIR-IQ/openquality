library DialysisKidneyTransplantWaitlist version '0.1.0'

// One evaluation covers one reporting month and answers for one patient-month. Everything the
// measure asks is asked about the last day of that month, except the nursing home and hospice care.
using FHIR version '4.0.1'

include FHIRHelpers version '4.4.000' called FHIRHelpers
include MedicareClaims version '0.1.0' called Claims
include NursingHomeStays version '0.1.0' called NursingHome

codesystem "LOINC": 'http://loinc.org'
codesystem "SNOMEDCT": 'http://snomed.info/sct'
codesystem "ConditionClinicalStatus": 'http://terminology.hl7.org/CodeSystem/condition-clinical'
codesystem "ConditionVerificationStatus": 'http://terminology.hl7.org/CodeSystem/condition-ver-status'

// ---- Dialysis type on the prescription ----

code "Hemodialysis": '302497006' from "SNOMEDCT"
code "Intermittent hemodialysis": '233575001' from "SNOMEDCT"
code "Maintenance hemodialysis": '708931003' from "SNOMEDCT"
code "Maintenance hemodialysis in hospital": '34897002' from "SNOMEDCT"
code "Maintenance hemodialysis at home": '67970008' from "SNOMEDCT"
code "Nocturnal home hemodialysis": '1231768001' from "SNOMEDCT"
code "Hemodiafiltration": '233586004' from "SNOMEDCT"
code "Intermittent hemodiafiltration": '233587008' from "SNOMEDCT"
code "Maintenance hemodiafiltration": '708930002' from "SNOMEDCT"
code "Peritoneal dialysis": '71192002' from "SNOMEDCT"
code "Chronic peritoneal dialysis": '225230008' from "SNOMEDCT"
code "Continuous ambulatory peritoneal dialysis": '238318009' from "SNOMEDCT"
code "Continuous cycling peritoneal dialysis": '238319001' from "SNOMEDCT"
code "Automated peritoneal dialysis": '428648006' from "SNOMEDCT"

concept "Dialysis Types": {
  "Hemodialysis", "Intermittent hemodialysis", "Maintenance hemodialysis", "Maintenance hemodialysis in hospital",
  "Maintenance hemodialysis at home", "Nocturnal home hemodialysis",
  "Hemodiafiltration", "Intermittent hemodiafiltration", "Maintenance hemodiafiltration",
  "Peritoneal dialysis", "Chronic peritoneal dialysis", "Continuous ambulatory peritoneal dialysis",
  "Continuous cycling peritoneal dialysis", "Automated peritoneal dialysis"
}

// ---- Items of the CMS Medical Evidence Report (form CMS-2728) ----

code "Date chronic dialysis began": '68358-1' from "LOINC"
code "Primary dialysis setting": '68442-3' from "LOINC"
code "Skilled nursing facility or long term care": 'LA17838-6' from "LOINC"

// ---- The transplant waitlist ----

code "On waiting list for renal transplant": '49201000175103' from "SNOMEDCT"
code "Active": 'active' from "ConditionClinicalStatus"
code "Recurrence": 'recurrence' from "ConditionClinicalStatus"
code "Relapse": 'relapse' from "ConditionClinicalStatus"
code "Confirmed": 'confirmed' from "ConditionVerificationStatus"

parameter "Measurement Period" Interval<DateTime>

context Patient

define "Initial Population":
  "Period Is One Calendar Month"
    and CalculateAgeInYearsAt(Patient.birthDate.value, "Last Day Of The Month") < 75
    and "Was Assigned To A Facility On The Last Day"

define "Denominator":
  "Initial Population"

define "Denominator Exclusions":
  "Was In A Nursing Home During The Month"
    or "Had Hospice Care During The Month"
    or "Was In A Nursing Home When Dialysis Began Or Before"

// An end date counts as a day on the waitlist, just as the end date of a prescription counts as a
// day with the facility. A transplant on the last day then does not turn the month into a failure.
define "Numerator":
  exists (
    "Waitlist Listings" Listing
      where Listing.startDate on or before "Last Day Of The Month"
        and ( Listing.isOpen or Listing.endDate on or after "Last Day Of The Month" )
  )

// ---- The reporting month ----

define "Reporting Month":
  Interval[date from start of "Measurement Period", date from end of "Measurement Period"]

define "Last Day Of The Month":
  end of "Reporting Month"

// The measure counts patient-months. A longer or shorter period would give a wrong
// answer without warning, so it counts nobody.
define "Period Is One Calendar Month":
  day from start of "Reporting Month" = 1
    and end of "Reporting Month" = start of "Reporting Month" + 1 month - 1 day

// ---- Assignment to a facility ----

// A prescription stands for a treatment record. It counts while it is active, or up to its end date
// once completed.
define "Dialysis Orders":
  [ServiceRequest] Request
    let treatment: Coalesce(
        (Request.occurrence as FHIR.Timing).repeat.bounds as FHIR.Period,
        Request.occurrence as FHIR.Period
      )
    where Request.intent.value in { 'order', 'original-order', 'filler-order', 'instance-order' }
      and Request.code ~ "Dialysis Types"
      and treatment."start".value is not null
      and ( Request.status.value = 'active'
        or ( Request.status.value = 'completed' and treatment."end".value is not null ) )
    return all Tuple {
      startDate: date from treatment."start".value,
      endDate: date from treatment."end".value,
      namesFacility: exists (Request.performer Performer where Performer.reference.value is not null)
    }

define "Was Assigned To A Facility On The Last Day":
  exists (
    "Dialysis Orders" Treatment
      where Treatment.namesFacility
        and Treatment.startDate on or before "Last Day Of The Month"
        and ( Treatment.endDate is null or Treatment.endDate on or after "Last Day Of The Month" )
  )
    and not Coalesce(Claims."Date Of Death" before "Last Day Of The Month", false)

// ---- Exclusions ----

define "Was In A Nursing Home During The Month":
  exists (
    NursingHome."Nursing Home Stays" Stay
      where Stay.startDate on or before "Last Day Of The Month"
        and Stay.lastDay on or after start of "Reporting Month"
  )

define "Had Hospice Care During The Month":
  exists (NursingHome."Hospice Periods" Hospice where Hospice overlaps "Reporting Month")

// The form says so in its item on the dialysis setting. Its other item asks about a nursing home now
// or in the last 10 years and has no published code, so the nursing home's own records answer it.
define "Was In A Nursing Home When Dialysis Began Or Before":
  exists (
    [Observation] Item
      where Item.status.value in { 'final', 'amended', 'corrected' }
        and Item.code ~ "Primary dialysis setting"
        and (Item.value as FHIR.CodeableConcept) ~ "Skilled nursing facility or long term care"
  )
    or exists (
      NursingHome."Nursing Home Stays" Stay
        where Stay.startDate on or before "First Date Of Dialysis"
          and Stay.lastDay on or after "First Date Of Dialysis" - 10 years
    )

// The earliest of the recorded date and the first dialysis prescription at any facility.
define "First Date Of Dialysis":
  Min(
    "Recorded Dates Chronic Dialysis Began"
      union ("Dialysis Orders" Treatment return all Treatment.startDate)
  )

define "Recorded Dates Chronic Dialysis Began":
  [Observation] Item
    where Item.status.value in { 'final', 'amended', 'corrected' }
      and Item.code ~ "Date chronic dialysis began"
      and (Item.value as FHIR.dateTime).value is not null
    return all date from (Item.value as FHIR.dateTime).value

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
