library NursingHomeEmergencyVisitsLongStay version '0.1.0'

// Computed from MDS 3.0 records and Medicare claims. NursingHomeStays builds the nursing home stays
// and holds the rules that the four CMS claims-based nursing home measures share.
using FHIR version '4.0.1'

include FHIRHelpers version '4.4.000' called FHIRHelpers
include NursingHomeStays version '0.1.0' called Stays

parameter "Measurement Period" Interval<DateTime>

context Patient

// ---- Populations. Each one is a list of nursing home stays, one MDS record for each. ----

define "Initial Population":
  (Stays."Long Stays"("Performance Period")) Stay
    return Stay.record

define "Measure Population":
  "Initial Population"

define "Measure Population Exclusions":
  "Initial Population" Record
    where not (Record in "Eligible Records")

define "Performance Period":
  Interval[date from start of "Measurement Period", date from end of "Measurement Period"]

// ---- The two sums. The rate is 1,000 times the second divided by the first. ----

define function "Long-Stay Days"(record FHIR.Observation):
  Sum("Eligible Stays" Stay
      where Stay.record.id.value = record.id.value
      return all Stay.longStayDays
  )

define function "Emergency Visits"(record FHIR.Observation):
  Sum("Eligible Stays" Stay
      where Stay.record.id.value = record.id.value
      return all Stay.eventCount
  )

// ---- The two values as counts of stays ----

define "Eligible Records":
  "Eligible Stays" Stay
    return Stay.record

define "Stays With 30 Or More Long-Stay Days":
  "Eligible Stays" Stay
    where Stay.longStayDays >= 30
    return Stay.record

define "Stays With An Emergency Visit":
  "Eligible Stays" Stay
    where Stay.eventCount >= 1
    return Stay.record

define "Stays With Two Or More Emergency Visits":
  "Eligible Stays" Stay
    where Stay.eventCount >= 2
    return Stay.record

// ---- Stays that no exclusion removes, with their days and events ----

define "Eligible Stays":
  (Stays."Eligible Long Stays"("Performance Period")) Stay
    return all Tuple {
      record: Stay.record,
      longStayDays: Stays."Long-Stay Days"(Stay.longStay),
      eventCount: Count(Stays."Emergency Visit Dates" EventDate where EventDate in day of Stay.atRisk return all EventDate)
    }
