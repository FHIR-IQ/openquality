library DialysisAdequacyPediatricHemodialysis version '0.1.0'

// One evaluation covers one reporting month and answers for one patient-month.
using QICore version '6.0.0'

include FHIRHelpers version '4.4.000' called FHIRHelpers

codesystem "LOINC": 'http://loinc.org'
codesystem "SNOMEDCT": 'http://snomed.info/sct'
codesystem "RoleCode": 'http://terminology.hl7.org/CodeSystem/v3-RoleCode'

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
concept "Home Hemodialysis Types": { "Maintenance hemodialysis at home", "Nocturnal home hemodialysis" }
concept "Hemodiafiltration Types": { "Hemodiafiltration", "Intermittent hemodiafiltration", "Maintenance hemodiafiltration" }
concept "Peritoneal Dialysis Types": { "Peritoneal dialysis", "Chronic peritoneal dialysis", "Continuous ambulatory peritoneal dialysis", "Continuous cycling peritoneal dialysis", "Automated peritoneal dialysis" }

// Dialysis at home or in a nursing facility is home hemodialysis in the manual.
code "Patient's residence": 'PTRES' from "RoleCode"
code "Skilled nursing facility": 'SNF' from "RoleCode"
code "Nursing or custodial care facility": 'NCCF' from "RoleCode"
concept "Home Settings": { "Patient's residence", "Skilled nursing facility", "Nursing or custodial care facility" }

// ---- Results ----

code "Date chronic dialysis began": '68358-1' from "LOINC"
code "Hemodialysis Kt/V by Daugirdas II": '70965-9' from "LOINC"
code "Hemodialysis Kt/V by urea kinetic modeling": '70966-7' from "LOINC"
concept "Hemodialysis Kt/V By Accepted Method": { "Hemodialysis Kt/V by Daugirdas II", "Hemodialysis Kt/V by urea kinetic modeling" }

parameter "Measurement Period" Interval<DateTime>

context Patient

define "Initial Population":
  "Period Is One Calendar Month"
    and AgeInYearsAt(start of "Reporting Month") < 18
    and exists "In-Center Hemodialysis Orders In Month"

define "Denominator":
  "Initial Population"

define "Denominator Exclusions":
  "Not On Three Sessions A Week"
    or "Not On In-Center Hemodialysis For The Entire Month"
    or "On Hemodiafiltration During The Month"
    or "On ESRD Treatment Fewer Than 91 Days"
    or "Not Assigned To One Facility For The Entire Month"

define "Numerator":
  "Last Kt/V In Range" >= 1.2 '1'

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

// Hemodiafiltration is a form of hemodialysis here, so that its exclusion has patients to act on.
define "In-Center Hemodialysis Orders In Month":
  "Dialysis Orders In Month" Request
    where ( Request.code ~ "Hemodialysis Types" or Request.code ~ "Hemodiafiltration Types" )
      and not "Is Given At Home"(Request)

define function "Is Given At Home"(request ServiceRequest):
  request.code ~ "Home Hemodialysis Types"
    or exists (request.locationCode Setting where Setting ~ "Home Settings")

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

// More than two and fewer than four, on every prescription in the month. An unknown
// number of sessions is excluded too.
define "Not On Three Sessions A Week":
  exists (
    "In-Center Hemodialysis Orders In Month" Request
      where not Coalesce("Sessions Per Week"(Request) > 2 and "Sessions Per Week"(Request) < 4, false)
  )

define function "Sessions Per Week"(request ServiceRequest):
  "Weekly Rate"((request.occurrence as Timing).repeat)

define function "Weekly Rate"(schedule QICore."Timing.Repeat"):
  case
    when exists schedule.dayOfWeek then ToDecimal(Count(schedule.dayOfWeek))
    when schedule.periodUnit = 'wk' then schedule.frequency / schedule.period
    when schedule.periodUnit = 'd' then schedule.frequency * 7 / schedule.period
    else null
  end

define "On Hemodiafiltration During The Month":
  exists (
    "Dialysis Orders In Month" Request
      where Request.code ~ "Hemodiafiltration Types"
  )

// Any other kind of dialysis in the month means the month was not all in-center hemodialysis.
define "Not On In-Center Hemodialysis For The Entire Month":
  not "Cover The Entire Month"("In-Center Hemodialysis Orders In Month")
    or exists ("Dialysis Orders In Month" except "In-Center Hemodialysis Orders In Month")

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

// An out-of-range value is treated as missing, so the last value in range decides.
define "Last Kt/V In Range":
  Last(
    "Kt/V Results" Result
      where Result.amount <= 5.0 '1'
        and date from Result.taken during "Reporting Month"
      return { timeOrder: "Seconds Since 2000"(Result.taken), amount: Result.amount }
      sort by timeOrder
  ).amount

// Kt/V can be stored as a laboratory result or as a plain observation.
define "Kt/V Results":
  ( [SimpleObservation] Result
      where Result.status in { 'final', 'amended', 'corrected' }
        and Result.code ~ "Hemodialysis Kt/V By Accepted Method"
      return { taken: "Time Measured"(Result.effective), amount: Result.value as Quantity }
  ) union (
    [LaboratoryResultObservation] Result
      where Result.status in { 'final', 'amended', 'corrected' }
        and Result.code ~ "Hemodialysis Kt/V By Accepted Method"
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
