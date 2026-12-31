library ClinicianMonthlyDialysisWaitlist version '0.1.0'

// One evaluation covers one calendar month and answers for one patient-month. Rate 1 asks whether the
// patient was on the kidney transplant waitlist on the last day. Rate 2 asks whether the patient was
// there in active status. The national model that adjusts both rates is not here.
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

// ---- Quality codes published by CMS in HCPCS ----

code "Active on the waitlist on the last day": 'M1268' from "HCPCS"
code "Monthly capitation dialysis services on the last day": 'M1269' from "HCPCS"
code "Dementia reported": 'M1271' from "HCPCS"
code "On the waitlist on the last day": 'M1272' from "HCPCS"
code "Skilled nursing facility within a year of starting dialysis": 'M1273' from "HCPCS"
code "Skilled nursing facility in the month": 'M1274' from "HCPCS"
code "Hospice care reported": 'M1275' from "HCPCS"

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

// ---- Items of the CMS Medical Evidence Report (form CMS-2728) ----

code "Date chronic dialysis began": '68358-1' from "LOINC"
code "Primary dialysis setting": '68442-3' from "LOINC"
code "Skilled nursing facility or long term care": 'LA17838-6' from "LOINC"

// ---- Waitlist and transplant ----

code "On waiting list for renal transplant": '49201000175103' from "SNOMEDCT"
code "Active": 'active' from "ConditionClinicalStatus"
code "Recurrence": 'recurrence' from "ConditionClinicalStatus"
code "Relapse": 'relapse' from "ConditionClinicalStatus"
code "Confirmed": 'confirmed' from "ConditionVerificationStatus"

// The status of a registration on a given day is an Observation with one of these values.
code "Status active": '55561003' from "SNOMEDCT"
code "Status inactive": '73425007' from "SNOMEDCT"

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
  "Period Is One Calendar Month"
    and CalculateAgeInYearsAt(Patient.birthDate.value, "Last Day Of The Month") < 75
    and "Receives Capitated Dialysis Care On The Last Day"

define "Denominator":
  "Initial Population"

define "Denominator Exclusions":
  "Was In A Nursing Home During The Month"
    or "Was In A Nursing Home In The Year Before Dialysis"
    or "Had Hospice Care This Year Up To The Month"
    or "Has Dementia Reported"

// ---- Rate 1: on the waitlist ----

// A patient reported as active on the waitlist is on the waitlist.
define "Is On The Waitlist":
  "Was Reported In The Month"("On the waitlist on the last day")
    or "Was Reported In The Month"("Active on the waitlist on the last day")
    or exists "Listings On The Last Day"

// ---- Rate 2: on the waitlist in active status ----

// The latest status of a registration holds. One registration in active status is enough.
define "Is Active On The Waitlist":
  "Was Reported In The Month"("Active on the waitlist on the last day")
    or exists (
      "Listings On The Last Day" Listing
        let statuses: "Waitlist Status Records" Record
            where Record.recordDate on or after Listing.startDate
              and Record.recordDate on or before "Last Day Of The Month"
              and ( not exists Record.registrations
                or exists (Record.registrations Named where EndsWith(Named, 'Condition/' + Listing.id)) )
            return all Record
        where exists (
          statuses Current
            where Current.isActive
              and Current.recordDate = Max(statuses Each return all Each.recordDate)
        )
    )

// ---- The reporting month ----

define "Reporting Month":
  Interval[date from start of "Measurement Period", date from end of "Measurement Period"]

define "Last Day Of The Month":
  end of "Reporting Month"

// The measure counts patient-months, so a longer or shorter period counts nobody.
define "Period Is One Calendar Month":
  day from start of "Reporting Month" = 1
    and end of "Reporting Month" = start of "Reporting Month" + 1 month - 1 day

define "Year Up To The Month":
  Interval[Date(year from "Last Day Of The Month", 1, 1), "Last Day Of The Month"]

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

define function "Was Reported In The Month"(qualityCode System.Code):
  exists (
    "Claim Lines" Line
      where Line.service ~ qualityCode
        and Line.startDate in day of "Reporting Month"
  )

// ---- Dialysis care on the last day ----

// The measure is not open to telehealth, places of service 02 and 10.
define "In Person Lines In The Month":
  "Claim Lines" Line
    where not Line.isTelehealth
      and Line.startDate in day of "Reporting Month"
    return all Line

// The quality code speaks of the last day itself. A monthly service speaks of the month, so it does
// not count when the patient had a kidney transplant after it and before the last day.
define "Receives Capitated Dialysis Care On The Last Day":
  ( exists ("In Person Lines In The Month" Line
      where Line.service ~ "Monthly capitation dialysis services on the last day")
    or exists (
      "In Person Lines In The Month" Line
        where Line.service ~ "Monthly Capitation Services"
          and not exists (
            "Dates Of Kidney Transplant" TransplantDate
              where TransplantDate on or after Line.startDate
                and TransplantDate before "Last Day Of The Month"
          )
    )
  )
    and not Coalesce(Claims."Date Of Death" before "Last Day Of The Month", false)

// ---- Exclusions ----

define "Was In A Nursing Home During The Month":
  "Was Reported In The Month"("Skilled nursing facility in the month")
    or exists (
      NursingHome."Nursing Home Stays" Stay
        where Stay.startDate on or before "Last Day Of The Month"
          and Stay.lastDay on or after start of "Reporting Month"
    )

// What the form says about the start of dialysis does not change, so the date of the report is not read.
define "Was In A Nursing Home In The Year Before Dialysis":
  exists ("Claim Lines" Line where Line.service ~ "Skilled nursing facility within a year of starting dialysis")
    or "Form Says Dialysis In A Nursing Facility"
    or exists (
      NursingHome."Nursing Home Stays" Stay
        where Stay.startDate on or before "Date Dialysis Began"
          and Stay.lastDay on or after "Date Dialysis Began" - 1 year
    )

define "Form Says Dialysis In A Nursing Facility":
  exists (
    [Observation] Item
      where Item.status.value in { 'final', 'amended', 'corrected' }
        and Item.code ~ "Primary dialysis setting"
        and (Item.value as FHIR.CodeableConcept) ~ "Skilled nursing facility or long term care"
  )

define "Date Dialysis Began":
  Min(
    [Observation] Item
      where Item.status.value in { 'final', 'amended', 'corrected' }
        and Item.code ~ "Date chronic dialysis began"
        and (Item.value as FHIR.dateTime).value is not null
      return all date from (Item.value as FHIR.dateTime).value
  )

// Hospice care in an earlier month of the same calendar year excludes this month too.
define "Had Hospice Care This Year Up To The Month":
  exists (
    "Claim Lines" Line
      where Line.service ~ "Hospice care reported"
        and Line.startDate in day of "Year Up To The Month"
  )
    or exists (NursingHome."Hospice Periods" Hospice where Hospice overlaps "Year Up To The Month")

define "Has Dementia Reported":
  exists (
    "Claim Lines" Line
      where Line.service ~ "Dementia reported"
        and Line.startDate on or before "Last Day Of The Month"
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
      id: Listing.id.value,
      startDate: date from (Listing.onset as FHIR.dateTime).value,
      endDate: date from (Listing.abatement as FHIR.dateTime).value,
      isOpen: Listing.abatement is null
        and ( Listing.clinicalStatus is null
          or Listing.clinicalStatus ~ "Active"
          or Listing.clinicalStatus ~ "Recurrence"
          or Listing.clinicalStatus ~ "Relapse" )
    }

// The day of removal still counts as a day on the waitlist.
define "Listings On The Last Day":
  "Waitlist Listings" Listing
    where Listing.startDate on or before "Last Day Of The Month"
      and ( Listing.isOpen or Listing.endDate on or after "Last Day Of The Month" )
    return all Listing

// One Observation says from which day a registration was active or inactive. Its focus names the
// registration. Without a focus it speaks for all of the patient's registrations.
define "Waitlist Status Records":
  [Observation] Item
    where Item.status.value in { 'final', 'amended', 'corrected' }
      and Item.code ~ "On waiting list for renal transplant"
      and ( (Item.value as FHIR.CodeableConcept) ~ "Status active"
        or (Item.value as FHIR.CodeableConcept) ~ "Status inactive" )
      and (Item.effective as FHIR.dateTime).value is not null
    return all Tuple {
      recordDate: date from (Item.effective as FHIR.dateTime).value,
      isActive: (Item.value as FHIR.CodeableConcept) ~ "Status active",
      registrations: Item.focus Registration return all Registration.reference.value
    }

// ---- Transplants ----

define "Dates Of Kidney Transplant":
  [Procedure] Transplant
    where Transplant.status.value = 'completed'
      and Transplant.code ~ "Kidney Transplants From Any Donor"
    return all "Day Performed"(Transplant.performed)

define function "Day Performed"(performed Choice<FHIR.dateTime, FHIR.Period>):
  date from Coalesce(
    (performed as FHIR.dateTime).value,
    (performed as FHIR.Period)."start".value
  )
