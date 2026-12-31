library DialysisHypercalcemia version '0.1.0'

// One evaluation covers one reporting month and answers for one patient-month.
using QICore version '6.0.0'

include FHIRHelpers version '4.4.000' called FHIRHelpers

codesystem "LOINC": 'http://loinc.org'
codesystem "SNOMEDCT": 'http://snomed.info/sct'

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

concept "Hemodialysis Types": { "Hemodialysis", "Intermittent hemodialysis", "Maintenance hemodialysis", "Maintenance hemodialysis in hospital", "Maintenance hemodialysis at home", "Nocturnal home hemodialysis" }
concept "Hemodiafiltration Types": { "Hemodiafiltration", "Intermittent hemodiafiltration", "Maintenance hemodiafiltration" }
concept "Peritoneal Dialysis Types": { "Peritoneal dialysis", "Chronic peritoneal dialysis", "Continuous ambulatory peritoneal dialysis", "Continuous cycling peritoneal dialysis", "Automated peritoneal dialysis" }

// ---- Results ----

code "Date chronic dialysis began": '68358-1' from "LOINC"
code "Calcium, mass per volume": '17861-6' from "LOINC"
code "Calcium, moles per volume": '2000-8' from "LOINC"
concept "Total Uncorrected Calcium": { "Calcium, mass per volume", "Calcium, moles per volume" }

parameter "Measurement Period" Interval<DateTime>

context Patient

define "Initial Population":
  "Period Is One Calendar Month"
    and AgeInYearsAt(start of "Reporting Month") >= 18
    and exists "Dialysis Orders In Month"

define "Denominator":
  "Initial Population"

define "Denominator Exclusions":
  "On ESRD Treatment Fewer Than 91 Days"
    or "Not Assigned To The Same Facility For The Entire Month"

define "Numerator":
  exists "Calcium Results In Month"

// ---- The reporting month ----

define "Reporting Month":
  Interval[date from start of "Measurement Period", date from end of "Measurement Period"]

// The measure counts patient-months. A longer or shorter period would give a wrong
// answer without warning, so it counts nobody.
define "Period Is One Calendar Month":
  day from start of "Reporting Month" = 1
    and end of "Reporting Month" = start of "Reporting Month" + 1 month - 1 day

// ---- Dialysis prescriptions ----

// A prescription counts while it is active, or up to its end date once completed.
define "Dialysis Orders":
  [ServiceRequest] Request
    where Request.intent in { 'order', 'original-order', 'filler-order', 'instance-order' }
      and ( Request.code ~ "Hemodialysis Types"
          or Request.code ~ "Hemodiafiltration Types"
          or Request.code ~ "Peritoneal Dialysis Types" )
      and "Order Period"(Request).low is not null
      and ( Request.status = 'active'
          or ( Request.status = 'completed' and "Order Period"(Request).high is not null ) )

define "Dialysis Orders In Month":
  "Dialysis Orders" Request
    where date from "Order Period"(Request).low on or before end of "Reporting Month"
      and ( "Order Period"(Request).high is null
          or date from "Order Period"(Request).high on or after start of "Reporting Month" )

define function "Order Period"(request ServiceRequest):
  Coalesce(
    (request.occurrence as Timing).repeat.bounds as Interval<DateTime>,
    request.occurrence as Interval<DateTime>
  )

// The part of the reporting month that a prescription covers.
define function "Days In Month"(request ServiceRequest):
  Interval[
    Max({ date from "Order Period"(request).low, start of "Reporting Month" }),
    Min({ Coalesce(date from "Order Period"(request).high, end of "Reporting Month"), end of "Reporting Month" })
  ]

define function "Cover The Entire Month"(requests List<ServiceRequest>):
  exists (
    (collapse (requests Request return "Days In Month"(Request)) per day) Covered
      where Covered includes "Reporting Month"
  )

// ---- Exclusions ----

define "On ESRD Treatment Fewer Than 91 Days":
  difference in days between "First Date Of ESRD Treatment" and start of "Reporting Month" < 91

// The earliest of the recorded date and the first dialysis prescription at any facility.
define "First Date Of ESRD Treatment":
  Min(
    "Recorded Dates Chronic Dialysis Began"
      union ("Dialysis Orders" Request return date from "Order Period"(Request).low)
  )

define "Recorded Dates Chronic Dialysis Began":
  [SimpleObservation] Recorded
    where Recorded.status in { 'final', 'amended', 'corrected' }
      and Recorded.code ~ "Date chronic dialysis began"
      and Recorded.value as DateTime is not null
    return date from (Recorded.value as DateTime)

// At least one facility must have prescribed dialysis for every day of the month.
define "Not Assigned To The Same Facility For The Entire Month":
  "Died Before The Last Day Of The Month"
    or not exists (
      "Facilities In Month" Facility
        where "Cover The Entire Month"(
          "Dialysis Orders In Month" Request
            where exists (Request.performer Performer where Performer.reference = Facility)
        )
    )

define "Facilities In Month":
  distinct (
    flatten (
      "Dialysis Orders In Month" Request
        return (
          Request.performer Performer
            where Performer.reference is not null
            return Performer.reference
        )
    )
  )

// The manual excludes a patient who died before the last day of the month.
define "Died Before The Last Day Of The Month":
  Coalesce(date from (Patient.deceased as DateTime) before end of "Reporting Month", false)

// ---- Calcium ----

// Any number counts, high or low: the measure asks whether a value was reported.
define "Calcium Results In Month":
  [LaboratoryResultObservation] Result
    where Result.status in { 'final', 'amended', 'corrected' }
      and Result.code ~ "Total Uncorrected Calcium"
      and (Result.value as Quantity).value is not null
      and "Day Measured"(Result.effective) during "Reporting Month"

define function "Day Measured"(effective Choice<DateTime, Interval<DateTime>>):
  date from Coalesce(
    effective as DateTime,
    (effective as Interval<DateTime>).high,
    (effective as Interval<DateTime>).low
  )
