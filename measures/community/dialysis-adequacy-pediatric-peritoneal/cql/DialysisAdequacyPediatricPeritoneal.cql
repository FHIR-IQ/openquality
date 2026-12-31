library DialysisAdequacyPediatricPeritoneal version '0.1.0'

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
code "Peritoneal dialysis Kt/V": '70960-0' from "LOINC"
code "Peritoneal dialysis Kt/V, Hume volume": '70963-4' from "LOINC"
code "Peritoneal dialysis Kt/V, Watson volume": '70964-2' from "LOINC"
code "Peritoneal dialysis Kt/V, volume from body weight": '71341-2' from "LOINC"
concept "Total Kt/V": { "Peritoneal dialysis Kt/V", "Peritoneal dialysis Kt/V, Hume volume", "Peritoneal dialysis Kt/V, Watson volume", "Peritoneal dialysis Kt/V, volume from body weight" }

parameter "Measurement Period" Interval<DateTime>

context Patient

define "Initial Population":
  "Period Is One Calendar Month"
    and AgeInYearsAt(start of "Reporting Month") < 18
    and exists "Peritoneal Dialysis Orders In Month"

define "Denominator":
  "Initial Population"

define "Denominator Exclusions":
  "Not On Peritoneal Dialysis For The Entire Month"
    or "On ESRD Treatment Fewer Than 91 Days"
    or "Not Assigned To One Facility For The Entire Month"

define "Numerator":
  "Last Kt/V In Range" >= 1.8 '1'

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

define "Peritoneal Dialysis Orders In Month":
  "Dialysis Orders In Month" Request
    where Request.code ~ "Peritoneal Dialysis Types"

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

// Any other kind of dialysis in the month means the month was not all peritoneal dialysis.
define "Not On Peritoneal Dialysis For The Entire Month":
  not "Cover The Entire Month"("Peritoneal Dialysis Orders In Month")
    or exists ("Dialysis Orders In Month" except "Peritoneal Dialysis Orders In Month")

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

// One facility must be named on every dialysis prescription in the month, and those
// prescriptions must leave no day uncovered.
define "Not Assigned To One Facility For The Entire Month":
  "Died By The End Of The Month"
    or not "Cover The Entire Month"("Dialysis Orders In Month")
    or not exists (
      "Facilities In Month" Facility
        where not exists (
          "Dialysis Orders In Month" Request
            where not exists (Request.performer Performer where Performer.reference = Facility)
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

// Compared by month, so a date of death that names only the month is enough.
define "Died By The End Of The Month":
  Coalesce(date from (Patient.deceased as DateTime) same month or before end of "Reporting Month", false)

// ---- Kt/V ----

// The reporting month and the five months before it.
define "Study Period":
  Interval[start of "Reporting Month" - 5 months, end of "Reporting Month"]

// An out-of-range value is treated as missing, so the last value in range decides.
define "Last Kt/V In Range":
  Last(
    "Kt/V Results" Result
      where Result.amount <= 8.5 '1'
        and date from Result.taken during "Study Period"
      return { timeOrder: "Seconds Since 2000"(Result.taken), amount: Result.amount }
      sort by timeOrder
  ).amount

// Kt/V can be stored as a laboratory result or as a plain observation.
define "Kt/V Results":
  ( [SimpleObservation] Result
      where Result.status in { 'final', 'amended', 'corrected' }
        and Result.code ~ "Total Kt/V"
      return { taken: "Time Measured"(Result.effective), amount: Result.value as Quantity }
  ) union (
    [LaboratoryResultObservation] Result
      where Result.status in { 'final', 'amended', 'corrected' }
        and Result.code ~ "Total Kt/V"
      return { taken: "Time Measured"(Result.effective), amount: Result.value as Quantity }
  )

define function "Time Measured"(effective Choice<DateTime, Interval<DateTime>>):
  Coalesce(
    effective as DateTime,
    (effective as Interval<DateTime>).high,
    (effective as Interval<DateTime>).low
  )

// One whole number to sort by, so that results with different time zone offsets fall in
// the right order. A result with a date and no time counts as the start of that day.
define function "Seconds Since 2000"(taken DateTime):
  difference in seconds between @2000-01-01T00:00:00.000Z and DateTime(
    year from taken, month from taken, day from taken,
    Coalesce(hour from taken, 0), Coalesce(minute from taken, 0), Coalesce(second from taken, 0), 0,
    timezoneoffset from taken
  )
