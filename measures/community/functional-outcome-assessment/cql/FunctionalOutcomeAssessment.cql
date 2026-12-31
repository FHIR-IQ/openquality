library FunctionalOutcomeAssessment version '0.1.0'

using QICore version '6.0.0'

include FHIRHelpers version '4.4.000' called FHIRHelpers
include QICoreCommon version '4.0.000' called QICoreCommon

codesystem "CPT": 'http://www.ama-assn.org/go/cpt'
codesystem "HCPCS": 'http://www.cms.gov/Medicare/Coding/HCPCSReleaseCodeSets'

// Quality data codes, each a statement about the visit it is reported with
code "Deficits found and care plan within two days reported": 'G8539' from "HCPCS"
code "No deficits found reported": 'G8542' from "HCPCS"
code "Assessment in previous 30 days with care plan reported": 'G8942' from "HCPCS"
code "Not eligible for assessment reported": 'G8540' from "HCPCS"
code "Not eligible for care plan reported": 'G9227' from "HCPCS"
code "No assessment reported, no reason": 'G8541' from "HCPCS"
code "Deficits found without care plan reported": 'G8543' from "HCPCS"

// Qualifying encounters
code "CPT 92540": '92540' from "CPT"
code "CPT 92541": '92541' from "CPT"
code "CPT 92542": '92542' from "CPT"
code "CPT 92544": '92544' from "CPT"
code "CPT 92546": '92546' from "CPT"
code "CPT 92548": '92548' from "CPT"
code "CPT 92549": '92549' from "CPT"
code "CPT 92605": '92605' from "CPT"
code "CPT 92607": '92607' from "CPT"
code "CPT 92610": '92610' from "CPT"
code "CPT 92611": '92611' from "CPT"
code "CPT 92612": '92612' from "CPT"
code "CPT 92614": '92614' from "CPT"
code "CPT 92616": '92616' from "CPT"
code "CPT 96125": '96125' from "CPT"
code "CPT 92622": '92622' from "CPT"
code "CPT 92626": '92626' from "CPT"
code "CPT 97129": '97129' from "CPT"
code "CPT 97161": '97161' from "CPT"
code "CPT 97162": '97162' from "CPT"
code "CPT 97163": '97163' from "CPT"
code "CPT 97164": '97164' from "CPT"
code "CPT 97165": '97165' from "CPT"
code "CPT 97166": '97166' from "CPT"
code "CPT 97167": '97167' from "CPT"
code "CPT 97168": '97168' from "CPT"
code "CPT 98000": '98000' from "CPT"
code "CPT 98001": '98001' from "CPT"
code "CPT 98002": '98002' from "CPT"
code "CPT 98003": '98003' from "CPT"
code "CPT 98004": '98004' from "CPT"
code "CPT 98005": '98005' from "CPT"
code "CPT 98006": '98006' from "CPT"
code "CPT 98007": '98007' from "CPT"
code "CPT 98008": '98008' from "CPT"
code "CPT 98009": '98009' from "CPT"
code "CPT 98010": '98010' from "CPT"
code "CPT 98011": '98011' from "CPT"
code "CPT 98012": '98012' from "CPT"
code "CPT 98013": '98013' from "CPT"
code "CPT 98014": '98014' from "CPT"
code "CPT 98015": '98015' from "CPT"
code "CPT 98016": '98016' from "CPT"
code "CPT 98940": '98940' from "CPT"
code "CPT 98941": '98941' from "CPT"
code "CPT 98942": '98942' from "CPT"
code "CPT 98943": '98943' from "CPT"
code "CPT 99202": '99202' from "CPT"
code "CPT 99203": '99203' from "CPT"
code "CPT 99204": '99204' from "CPT"
code "CPT 99205": '99205' from "CPT"
code "CPT 99212": '99212' from "CPT"
code "CPT 99213": '99213' from "CPT"
code "CPT 99214": '99214' from "CPT"
code "CPT 99215": '99215' from "CPT"
code "CPT 99341": '99341' from "CPT"
code "CPT 99342": '99342' from "CPT"
code "CPT 99344": '99344' from "CPT"
code "CPT 99345": '99345' from "CPT"
code "CPT 99347": '99347' from "CPT"
code "CPT 99348": '99348' from "CPT"
code "CPT 99349": '99349' from "CPT"
code "CPT 99350": '99350' from "CPT"

parameter "Measurement Period" Interval<DateTime>

context Patient

define "Initial Population":
  "Encounters at Age 18 or Older in Measurement Period"

define "Denominator":
  "Initial Population"

define "Denominator Exceptions":
  "Denominator" Visit
    where Visit.hasNotEligibleReported ( )
      and not Visit.hasPerformanceMetReported ( )

define "Numerator":
  "Denominator" Visit
    where Visit.hasPerformanceMetReported ( )

// Not a population. A denominator visit missing from this list does not meet the
// specification's "data completeness" test.
define "Visits With Performance Reported":
  "Denominator" Visit
    where Visit.hasPerformanceMetReported ( )
      or Visit.hasNotEligibleReported ( )
      or Visit.hasPerformanceNotMetReported ( )

define "Encounters at Age 18 or Older in Measurement Period":
  [Encounter] Visit
    where Visit.hasQualifyingCode ( )
      and Visit.status = 'finished'
      and start of Visit.period during day of "Measurement Period"
      and AgeInYearsAt(date from start of Visit.period) >= 18

define "Qualifying Encounter Codes":
  { "CPT 92540",
    "CPT 92541",
    "CPT 92542",
    "CPT 92544",
    "CPT 92546",
    "CPT 92548",
    "CPT 92549",
    "CPT 92605",
    "CPT 92607",
    "CPT 92610",
    "CPT 92611",
    "CPT 92612",
    "CPT 92614",
    "CPT 92616",
    "CPT 96125",
    "CPT 92622",
    "CPT 92626",
    "CPT 97129",
    "CPT 97161",
    "CPT 97162",
    "CPT 97163",
    "CPT 97164",
    "CPT 97165",
    "CPT 97166",
    "CPT 97167",
    "CPT 97168",
    "CPT 98000",
    "CPT 98001",
    "CPT 98002",
    "CPT 98003",
    "CPT 98004",
    "CPT 98005",
    "CPT 98006",
    "CPT 98007",
    "CPT 98008",
    "CPT 98009",
    "CPT 98010",
    "CPT 98011",
    "CPT 98012",
    "CPT 98013",
    "CPT 98014",
    "CPT 98015",
    "CPT 98016",
    "CPT 98940",
    "CPT 98941",
    "CPT 98942",
    "CPT 98943",
    "CPT 99202",
    "CPT 99203",
    "CPT 99204",
    "CPT 99205",
    "CPT 99212",
    "CPT 99213",
    "CPT 99214",
    "CPT 99215",
    "CPT 99341",
    "CPT 99342",
    "CPT 99344",
    "CPT 99345",
    "CPT 99347",
    "CPT 99348",
    "CPT 99349",
    "CPT 99350" }

define "Performance Met Reports":
  [Procedure: "Deficits found and care plan within two days reported"]
    union [Procedure: "No deficits found reported"]
    union [Procedure: "Assessment in previous 30 days with care plan reported"]

define "Not Eligible Reports":
  [Procedure: "Not eligible for assessment reported"]
    union [Procedure: "Not eligible for care plan reported"]

define "Performance Not Met Reports":
  [Procedure: "No assessment reported, no reason"]
    union [Procedure: "Deficits found without care plan reported"]

define fluent function hasPerformanceMetReported(Visit Encounter):
  exists ( "Performance Met Reports" Report
      where Report.isReportedFor ( Visit )
  )

define fluent function hasNotEligibleReported(Visit Encounter):
  exists ( "Not Eligible Reports" Report
      where Report.isReportedFor ( Visit )
  )

define fluent function hasPerformanceNotMetReported(Visit Encounter):
  exists ( "Performance Not Met Reports" Report
      where Report.isReportedFor ( Visit )
  )

define fluent function hasQualifyingCode(Visit Encounter):
  exists ( Visit.type VisitType
      where exists ( "Qualifying Encounter Codes" QualifyingCode
          where VisitType ~ QualifyingCode
      )
  )

// A quality data code that names a visit in its encounter element belongs to that visit,
// whatever the code's own date. A code that names no visit belongs to every visit that
// starts on the code's date.
define fluent function isReportedFor(Report Procedure, Visit Encounter):
  Report.status = 'completed'
    and ( Report.encounter.references ( Visit.id )
        or ( Report.encounter.reference is null
            and Report.performed is not null
            and date from start of Report.performed.toInterval ( ) same day as date from start of Visit.period
        )
    )
