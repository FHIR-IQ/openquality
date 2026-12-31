library ElderMaltreatmentScreenFollowUp version '0.1.0'

using QICore version '6.0.0'

include FHIRHelpers version '4.4.000' called FHIRHelpers
include QICoreCommon version '4.0.000' called QICoreCommon

codesystem "ActCode": 'http://terminology.hl7.org/CodeSystem/v3-ActCode'
codesystem "CPT": 'http://www.ama-assn.org/go/cpt'
codesystem "HCPCS": 'http://www.cms.gov/Medicare/Coding/HCPCSReleaseCodeSets'

// Quality data codes, each a statement about the visit it is reported with
code "Positive screen with follow-up plan reported": 'G8733' from "HCPCS"
code "Negative screen reported": 'G8734' from "HCPCS"
code "Not eligible for screen reported": 'G8535' from "HCPCS"
code "No screen reported, no reason": 'G8536' from "HCPCS"
code "Positive screen without follow-up plan reported": 'G8735' from "HCPCS"

// Telehealth
code "Encounter conducted via telehealth": 'M1437' from "HCPCS"
code "virtual": 'VR' from "ActCode"

// Qualifying encounters
code "CPT 90791": '90791' from "CPT"
code "CPT 90792": '90792' from "CPT"
code "CPT 90832": '90832' from "CPT"
code "CPT 90834": '90834' from "CPT"
code "CPT 90837": '90837' from "CPT"
code "CPT 92002": '92002' from "CPT"
code "CPT 92004": '92004' from "CPT"
code "CPT 92012": '92012' from "CPT"
code "CPT 92014": '92014' from "CPT"
code "CPT 92517": '92517' from "CPT"
code "CPT 92518": '92518' from "CPT"
code "CPT 92519": '92519' from "CPT"
code "CPT 92521": '92521' from "CPT"
code "CPT 92522": '92522' from "CPT"
code "CPT 92523": '92523' from "CPT"
code "CPT 92524": '92524' from "CPT"
code "CPT 92537": '92537' from "CPT"
code "CPT 92538": '92538' from "CPT"
code "CPT 92540": '92540' from "CPT"
code "CPT 92541": '92541' from "CPT"
code "CPT 92542": '92542' from "CPT"
code "CPT 92544": '92544' from "CPT"
code "CPT 92545": '92545' from "CPT"
code "CPT 92546": '92546' from "CPT"
code "CPT 92548": '92548' from "CPT"
code "CPT 92549": '92549' from "CPT"
code "CPT 92550": '92550' from "CPT"
code "CPT 92551": '92551' from "CPT"
code "CPT 92552": '92552' from "CPT"
code "CPT 92553": '92553' from "CPT"
code "CPT 92555": '92555' from "CPT"
code "CPT 92556": '92556' from "CPT"
code "CPT 92557": '92557' from "CPT"
code "CPT 92558": '92558' from "CPT"
code "CPT 92567": '92567' from "CPT"
code "CPT 92568": '92568' from "CPT"
code "CPT 92570": '92570' from "CPT"
code "CPT 92587": '92587' from "CPT"
code "CPT 92588": '92588' from "CPT"
code "CPT 92610": '92610' from "CPT"
code "CPT 92620": '92620' from "CPT"
code "CPT 92622": '92622' from "CPT"
code "CPT 92625": '92625' from "CPT"
code "CPT 92626": '92626' from "CPT"
code "CPT 92650": '92650' from "CPT"
code "CPT 92651": '92651' from "CPT"
code "CPT 92652": '92652' from "CPT"
code "CPT 92653": '92653' from "CPT"
code "CPT 96105": '96105' from "CPT"
code "CPT 96116": '96116' from "CPT"
code "CPT 96125": '96125' from "CPT"
code "CPT 96127": '96127' from "CPT"
code "CPT 96130": '96130' from "CPT"
code "CPT 96132": '96132' from "CPT"
code "CPT 96136": '96136' from "CPT"
code "CPT 96138": '96138' from "CPT"
code "CPT 96156": '96156' from "CPT"
code "CPT 96158": '96158' from "CPT"
code "CPT 97161": '97161' from "CPT"
code "CPT 97162": '97162' from "CPT"
code "CPT 97163": '97163' from "CPT"
code "CPT 97164": '97164' from "CPT"
code "CPT 97165": '97165' from "CPT"
code "CPT 97166": '97166' from "CPT"
code "CPT 97167": '97167' from "CPT"
code "CPT 97168": '97168' from "CPT"
code "CPT 97802": '97802' from "CPT"
code "CPT 97803": '97803' from "CPT"
code "CPT 99202": '99202' from "CPT"
code "CPT 99203": '99203' from "CPT"
code "CPT 99204": '99204' from "CPT"
code "CPT 99205": '99205' from "CPT"
code "CPT 99212": '99212' from "CPT"
code "CPT 99213": '99213' from "CPT"
code "CPT 99214": '99214' from "CPT"
code "CPT 99215": '99215' from "CPT"
code "CPT 99281": '99281' from "CPT"
code "CPT 99282": '99282' from "CPT"
code "CPT 99283": '99283' from "CPT"
code "CPT 99284": '99284' from "CPT"
code "CPT 99285": '99285' from "CPT"
code "CPT 99304": '99304' from "CPT"
code "CPT 99305": '99305' from "CPT"
code "CPT 99306": '99306' from "CPT"
code "CPT 99307": '99307' from "CPT"
code "CPT 99308": '99308' from "CPT"
code "CPT 99309": '99309' from "CPT"
code "CPT 99310": '99310' from "CPT"
code "CPT 99341": '99341' from "CPT"
code "CPT 99342": '99342' from "CPT"
code "CPT 99344": '99344' from "CPT"
code "CPT 99345": '99345' from "CPT"
code "CPT 99347": '99347' from "CPT"
code "CPT 99348": '99348' from "CPT"
code "CPT 99349": '99349' from "CPT"
code "CPT 99350": '99350' from "CPT"
code "CPT 99401": '99401' from "CPT"
code "CPT 99402": '99402' from "CPT"
code "CPT 99403": '99403' from "CPT"
code "CPT 99404": '99404' from "CPT"
code "CPT 99424": '99424' from "CPT"
code "CPT 99483": '99483' from "CPT"
code "CPT 99487": '99487' from "CPT"
code "CPT 99490": '99490' from "CPT"
code "CPT 99491": '99491' from "CPT"
code "CPT 99492": '99492' from "CPT"
code "Cervical or vaginal cancer screening, pelvic and clinical breast examination": 'G0101' from "HCPCS"
code "Prostate cancer screening, digital rectal examination": 'G0102' from "HCPCS"
code "Medical nutrition therapy reassessment, same year referral": 'G0270' from "HCPCS"
code "Behavioral health care management, monthly": 'G0323' from "HCPCS"
code "Initial preventive physical examination": 'G0402' from "HCPCS"
code "Annual wellness visit, initial": 'G0438' from "HCPCS"
code "Annual wellness visit, subsequent": 'G0439' from "HCPCS"

parameter "Measurement Period" Interval<DateTime>

context Patient

define "Initial Population":
  exists "Eligible Encounters"

define "Denominator":
  "Initial Population"

define "Denominator Exceptions":
  "Is Reported Not Eligible for Screen"
    and not "Numerator"

define "Numerator":
  "Has Positive Screen With Follow-Up Plan"
    or "Has Negative Screen"

define "Has Positive Screen With Follow-Up Plan":
  exists ( "Eligible Encounters" Visit
      with [Procedure: "Positive screen with follow-up plan reported"] Report
        such that Report.isReportedFor ( Visit )
  )

define "Has Negative Screen":
  exists ( "Eligible Encounters" Visit
      with [Procedure: "Negative screen reported"] Report
        such that Report.isReportedFor ( Visit )
  )

// The patient declined and can decide for themselves, or the visit was urgent.
define "Is Reported Not Eligible for Screen":
  exists ( "Eligible Encounters" Visit
      with [Procedure: "Not eligible for screen reported"] Report
        such that Report.isReportedFor ( Visit )
  )

define "Is Reported Not Met":
  exists ( "Eligible Encounters" Visit
      with ( [Procedure: "No screen reported, no reason"]
        union [Procedure: "Positive screen without follow-up plan reported"] ) Report
        such that Report.isReportedFor ( Visit )
  )

// Not a population. False in a denominator patient means the specification's
// "data completeness" test is not met for that patient.
define "Has Performance Reported":
  "Numerator"
    or "Is Reported Not Eligible for Screen"
    or "Is Reported Not Met"

define "Eligible Encounters":
  "Encounters at Age 60 or Older in Measurement Period" Visit
    where not Visit.isTelehealth ( )

define "Encounters at Age 60 or Older in Measurement Period":
  [Encounter] Visit
    where Visit.hasQualifyingCode ( )
      and Visit.status = 'finished'
      and start of Visit.period during day of "Measurement Period"
      and AgeInYearsAt(date from start of Visit.period) >= 60

define "Qualifying Encounter Codes":
  { "CPT 90791",
    "CPT 90792",
    "CPT 90832",
    "CPT 90834",
    "CPT 90837",
    "CPT 92002",
    "CPT 92004",
    "CPT 92012",
    "CPT 92014",
    "CPT 92517",
    "CPT 92518",
    "CPT 92519",
    "CPT 92521",
    "CPT 92522",
    "CPT 92523",
    "CPT 92524",
    "CPT 92537",
    "CPT 92538",
    "CPT 92540",
    "CPT 92541",
    "CPT 92542",
    "CPT 92544",
    "CPT 92545",
    "CPT 92546",
    "CPT 92548",
    "CPT 92549",
    "CPT 92550",
    "CPT 92551",
    "CPT 92552",
    "CPT 92553",
    "CPT 92555",
    "CPT 92556",
    "CPT 92557",
    "CPT 92558",
    "CPT 92567",
    "CPT 92568",
    "CPT 92570",
    "CPT 92587",
    "CPT 92588",
    "CPT 92610",
    "CPT 92620",
    "CPT 92622",
    "CPT 92625",
    "CPT 92626",
    "CPT 92650",
    "CPT 92651",
    "CPT 92652",
    "CPT 92653",
    "CPT 96105",
    "CPT 96116",
    "CPT 96125",
    "CPT 96127",
    "CPT 96130",
    "CPT 96132",
    "CPT 96136",
    "CPT 96138",
    "CPT 96156",
    "CPT 96158",
    "CPT 97161",
    "CPT 97162",
    "CPT 97163",
    "CPT 97164",
    "CPT 97165",
    "CPT 97166",
    "CPT 97167",
    "CPT 97168",
    "CPT 97802",
    "CPT 97803",
    "CPT 99202",
    "CPT 99203",
    "CPT 99204",
    "CPT 99205",
    "CPT 99212",
    "CPT 99213",
    "CPT 99214",
    "CPT 99215",
    "CPT 99281",
    "CPT 99282",
    "CPT 99283",
    "CPT 99284",
    "CPT 99285",
    "CPT 99304",
    "CPT 99305",
    "CPT 99306",
    "CPT 99307",
    "CPT 99308",
    "CPT 99309",
    "CPT 99310",
    "CPT 99341",
    "CPT 99342",
    "CPT 99344",
    "CPT 99345",
    "CPT 99347",
    "CPT 99348",
    "CPT 99349",
    "CPT 99350",
    "CPT 99401",
    "CPT 99402",
    "CPT 99403",
    "CPT 99404",
    "CPT 99424",
    "CPT 99483",
    "CPT 99487",
    "CPT 99490",
    "CPT 99491",
    "CPT 99492",
    "Cervical or vaginal cancer screening, pelvic and clinical breast examination",
    "Prostate cancer screening, digital rectal examination",
    "Medical nutrition therapy reassessment, same year referral",
    "Behavioral health care management, monthly",
    "Initial preventive physical examination",
    "Annual wellness visit, initial",
    "Annual wellness visit, subsequent" }

define fluent function isTelehealth(Visit Encounter):
  exists ( [Procedure: "Encounter conducted via telehealth"] Report
      where Report.isReportedFor ( Visit )
  )
    or Coalesce(Visit.class ~ "virtual", false)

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
