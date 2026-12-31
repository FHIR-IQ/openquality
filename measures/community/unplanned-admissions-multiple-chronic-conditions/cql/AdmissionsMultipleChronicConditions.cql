library AdmissionsMultipleChronicConditions version '0.1.0'

// Computed from Medicare claims. MedicareClaims reads the stays and the enrollment, and
// PlannedReadmission holds most of the code lists that tell a planned admission.
using FHIR version '4.0.1'

include FHIRHelpers version '4.4.000' called FHIRHelpers
include MedicareClaims version '0.1.0' called Claims
include PlannedReadmission version '0.1.0' called Readmission

codesystem "CPT": 'http://www.ama-assn.org/go/cpt'
codesystem "HCPCS": 'http://www.cms.gov/Medicare/Coding/HCPCSReleaseCodeSets'
codesystem "SupportingInfoType": 'http://hl7.org/fhir/us/carin-bb/CodeSystem/C4BBSupportingInfoType'

code "Type of bill": 'typeofbill' from "SupportingInfoType"

code "CPT 96160": '96160' from "CPT"
code "CPT 96161": '96161' from "CPT"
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
code "CPT 99421": '99421' from "CPT"
code "CPT 99422": '99422' from "CPT"
code "CPT 99423": '99423' from "CPT"
code "CPT 99424": '99424' from "CPT"
code "CPT 99425": '99425' from "CPT"
code "CPT 99426": '99426' from "CPT"
code "CPT 99427": '99427' from "CPT"
code "CPT 99439": '99439' from "CPT"
code "CPT 99441": '99441' from "CPT"
code "CPT 99442": '99442' from "CPT"
code "CPT 99443": '99443' from "CPT"
code "CPT 99483": '99483' from "CPT"
code "CPT 99484": '99484' from "CPT"
code "CPT 99491": '99491' from "CPT"
code "CPT 99492": '99492' from "CPT"
code "CPT 99493": '99493' from "CPT"
code "CPT 99494": '99494' from "CPT"
code "CPT 99497": '99497' from "CPT"
code "CPT 99498": '99498' from "CPT"
code "CPT 99202": '99202' from "CPT"
code "CPT 99203": '99203' from "CPT"
code "CPT 99204": '99204' from "CPT"
code "CPT 99205": '99205' from "CPT"
code "CPT 99211": '99211' from "CPT"
code "CPT 99212": '99212' from "CPT"
code "CPT 99213": '99213' from "CPT"
code "CPT 99214": '99214' from "CPT"
code "CPT 99215": '99215' from "CPT"
code "CPT 99304": '99304' from "CPT"
code "CPT 99305": '99305' from "CPT"
code "CPT 99306": '99306' from "CPT"
code "CPT 99307": '99307' from "CPT"
code "CPT 99308": '99308' from "CPT"
code "CPT 99309": '99309' from "CPT"
code "CPT 99310": '99310' from "CPT"
code "CPT 99315": '99315' from "CPT"
code "CPT 99316": '99316' from "CPT"
code "CPT 99341": '99341' from "CPT"
code "CPT 99342": '99342' from "CPT"
code "CPT 99344": '99344' from "CPT"
code "CPT 99345": '99345' from "CPT"
code "CPT 99347": '99347' from "CPT"
code "CPT 99348": '99348' from "CPT"
code "CPT 99349": '99349' from "CPT"
code "CPT 99350": '99350' from "CPT"
code "CPT 99437": '99437' from "CPT"
code "CPT 99487": '99487' from "CPT"
code "CPT 99489": '99489' from "CPT"
code "CPT 99490": '99490' from "CPT"
code "CPT 99495": '99495' from "CPT"
code "CPT 99496": '99496' from "CPT"
code "HCPCS G0402": 'G0402' from "HCPCS"
code "HCPCS G0438": 'G0438' from "HCPCS"
code "HCPCS G0439": 'G0439' from "HCPCS"
code "HCPCS G0442": 'G0442' from "HCPCS"
code "HCPCS G0443": 'G0443' from "HCPCS"
code "HCPCS G0444": 'G0444' from "HCPCS"
code "HCPCS G0463": 'G0463' from "HCPCS"
code "HCPCS G0506": 'G0506' from "HCPCS"
code "HCPCS G0546": 'G0546' from "HCPCS"
code "HCPCS G0547": 'G0547' from "HCPCS"
code "HCPCS G0548": 'G0548' from "HCPCS"
code "HCPCS G0549": 'G0549' from "HCPCS"
code "HCPCS G0550": 'G0550' from "HCPCS"
code "HCPCS G0551": 'G0551' from "HCPCS"
code "HCPCS G0556": 'G0556' from "HCPCS"
code "HCPCS G0557": 'G0557' from "HCPCS"
code "HCPCS G0558": 'G0558' from "HCPCS"
code "HCPCS G0559": 'G0559' from "HCPCS"
code "HCPCS G2010": 'G2010' from "HCPCS"
code "HCPCS G2012": 'G2012' from "HCPCS"
code "HCPCS G2064": 'G2064' from "HCPCS"
code "HCPCS G2065": 'G2065' from "HCPCS"
code "HCPCS G2212": 'G2212' from "HCPCS"
code "HCPCS G2214": 'G2214' from "HCPCS"
code "HCPCS G2252": 'G2252' from "HCPCS"

parameter "Measurement Period" Interval<DateTime>

context Patient

// ---- Populations. The unit counted is the person. ----

define "Initial Population":
  "Was Alive At The Start"
    and "Was Aged 65 A Year Before"
    and Claims."Was Fee-For-Service Throughout"("Year Before")
    and "Number Of Chronic Conditions" >= 2

define "Measure Population":
  "Initial Population"

define "Measure Population Exclusions":
  "Initial Population"
    and not "Is Eligible"

define "Is Eligible":
  "Was Enrolled During"
    and not "Had Hospice Care Before"
    and "Had Visit"
    and "Number Of Days At Risk" > 0

define "Performance Period":
  Interval[date from start of "Measurement Period", date from end of "Measurement Period"]

define "Year Before":
  "Years Before"(1)

define function "Years Before"(yearCount Integer):
  Interval[
    start of "Performance Period" - System.Quantity { value: ToDecimal(yearCount), unit: 'years' },
    start of "Performance Period" - 1 day
  ]

// ---- The two sums. Admissions divided by days at risk, times 365.25, times 100, is the observed rate. ----

define function "Days At Risk"():
  "Number Of Days At Risk"

define function "Admissions"():
  Count("Admission Dates")

// ---- The two values as groups of people ----

define "Eligible Population":
  "Initial Population"
    and "Is Eligible"

define "At Risk For 180 Days Or More":
  "Eligible Population"
    and "Number Of Days At Risk" >= 180

define "Had An Admission":
  "Eligible Population"
    and Count("Admission Dates") >= 1

define "Had Two Or More Admissions":
  "Eligible Population"
    and Count("Admission Dates") >= 2

// ---- The person ----

define "Was Alive At The Start":
  Coalesce(Claims."Date Of Death" on or after start of "Performance Period", true)

define "Was Aged 65 A Year Before":
  CalculateAgeInYearsAt(Patient.birthDate.value, start of "Year Before") >= 65

// Until the end of the period, death or the first day of hospice care.
define "Was Enrolled During":
  Claims."Was Fee-For-Service Throughout"(
    Interval[
      start of "Performance Period",
      Max({
        start of "Performance Period",
        Min({ end of "Performance Period", Claims."Date Of Death", "Hospice Entry Date" })
      })
    ]
  )


define "Had Hospice Care Before":
  exists (
    "Hospice Periods" Hospice
      where Hospice overlaps Interval[start of "Year Before", start of "Performance Period"]
  )

// ---- The nine chronic conditions: table 1 of the code workbook ----

define "Number Of Chronic Conditions":
  Count(
    ({
      "Has Acute Myocardial Infarction",
      "Has Alzheimer's Disease Or Dementia",
      "Has Atrial Fibrillation",
      "Has Chronic Kidney Disease",
      "Has Chronic Lung Disease",
      "Has Depression",
      "Has Diabetes",
      "Has Heart Failure",
      "Has Stroke Or Transient Ischemic Attack"
    }) IsPresent
      where IsPresent
      return all IsPresent
  )

define "Has Acute Myocardial Infarction":
  exists (
    "Diagnosis Claims" Claim
      where Claim.kind = 'inpatient'
        and Claim.yearsBack = 1
        and exists (Claim.firstTwo intersect "Acute Myocardial Infarction")
  )

define "Has Alzheimer's Disease Or Dementia":
  exists (
    "Diagnosis Claims" Claim
      where Claim.yearsBack <= 3
        and exists (Claim.diagnoses intersect "Alzheimer's Disease And Dementia")
  )

define "Has Atrial Fibrillation":
  "Is One Stay Or Two Visits"(
    "Diagnosis Claims" Claim
      where Claim.yearsBack = 1
        and exists (Claim.firstTwo intersect "Atrial Fibrillation")
      return all Claim.kind,
    { 'inpatient' }
  )

define "Has Chronic Kidney Disease":
  "Is One Stay Or Two Visits"(
    "Diagnosis Claims" Claim
      where Claim.yearsBack <= 2
        and exists (Claim.diagnoses intersect "Chronic Kidney Disease")
      return all Claim.kind,
    { 'inpatient', 'skilled nursing', 'home health' }
  )

// Two lists that make one condition, so a visit for each is two visits.
define "Has Chronic Lung Disease":
  "Is One Stay Or Two Visits"(
    "Diagnosis Claims" Claim
      where Claim.yearsBack = 1
        and ( exists (Claim.diagnoses intersect "Chronic Obstructive Pulmonary Disease")
          or exists (Claim.diagnoses intersect "Asthma") )
      return all Claim.kind,
    { 'inpatient', 'skilled nursing', 'home health' }
  )

define "Has Depression":
  exists (
    "Diagnosis Claims" Claim
      where Claim.yearsBack = 1
        and exists (Claim.diagnoses intersect "Depression")
  )

define "Has Diabetes":
  "Is One Stay Or Two Visits"(
    "Diagnosis Claims" Claim
      where Claim.yearsBack <= 2
        and exists (Claim.diagnoses intersect "Diabetes")
      return all Claim.kind,
    { 'inpatient' }
  )

define "Has Heart Failure":
  exists (
    "Diagnosis Claims" Claim
      where Claim.kind in { 'inpatient', 'outpatient', 'professional' }
        and Claim.yearsBack <= 2
        and exists (Claim.diagnoses intersect "Heart Failure")
  )

// A claim that also shows an injury to the head, or whose principal diagnosis is Z51.89, does not count.
define "Has Stroke Or Transient Ischemic Attack":
  "Is One Stay Or Two Visits"(
    "Diagnosis Claims" Claim
      where Claim.yearsBack = 1
        and exists (Claim.diagnoses intersect "Stroke And Transient Ischemic Attack")
        and not exists (Claim.diagnoses intersect "Head Injury")
        and not exists (Claim.principal intersect { 'Z5189' })
      return all Claim.kind,
    { 'inpatient' }
  )

// One claim of a listed kind, or two hospital outpatient or professional claims.
define function "Is One Stay Or Two Visits"(kinds List<String>, enough List<String>):
  exists (kinds Kind where Kind in enough)
    or Count(kinds Kind where Kind in { 'outpatient', 'professional' } return all Kind) >= 2

// ---- Claims that can show a condition ----

// `yearsBack` is 1 when the claim ended in the year before the period, 2 in the year before that.
define "Diagnosis Claims":
  Claims."Active Claims" Claim
    let ended: Claims."Claim End Date"(Claim)
    where ended in day of "Years Before"(3)
      and "Kind Of Claim"(Claim) != 'other'
    return all Tuple {
      kind: "Kind Of Claim"(Claim),
      yearsBack: if ended in day of "Years Before"(1) then 1 else if ended in day of "Years Before"(2) then 2 else 3,
      diagnoses: Claims."ICD-10-CM Codes"("Discharge Diagnoses"(Claim)),
      firstTwo: "First Two Diagnosis Codes"(Claim),
      principal: Claims."Principal Diagnosis Codes"(Claim)
    }

// Without the diagnosis given at admission and the patient's reason for the visit.
define function "Discharge Diagnoses"(claim FHIR.ExplanationOfBenefit):
  claim.diagnosis Diagnosis
    where not exists Diagnosis.type
      or exists (
        Diagnosis.type Type
          where not (Type ~ Claims."Admitting diagnosis")
            and not (Type ~ Claims."Patient reason for visit")
      )

// The principal diagnosis is the first. The others follow in the order of their sequence numbers.
define function "First Two Diagnosis Codes"(claim FHIR.ExplanationOfBenefit):
  Claims."ICD-10-CM Codes"(
    ("Discharge Diagnoses"(claim)) Diagnosis
      where Count(
          ("Discharge Diagnoses"(claim)) Other
            where "Diagnosis Position"(Other) < "Diagnosis Position"(Diagnosis)
            return all Other
        ) < 2
  )

define function "Diagnosis Position"(diagnosis FHIR.ExplanationOfBenefit.Diagnosis):
  if exists (diagnosis.type Type where Type ~ Claims."Principal diagnosis") then 0 else diagnosis.sequence.value

// ---- Time at risk ----

// Days at risk run from the start of the period. The day of death is the last one. The day that hospice
// care began is the first one that is out, and nothing after it comes back in.
define "Time Followed":
  if "Last Day Followed" before start of "Performance Period" then null
    else Interval[start of "Performance Period", "Last Day Followed"]

define "Last Day Followed":
  Min({
    end of "Performance Period",
    Claims."Date Of Death",
    "Hospice Entry Date" - 1 day
  })

define "Hospice Entry Date":
  Min(
    "Hospice Periods" Hospice
      where Hospice overlaps "Performance Period"
      return all start of Hospice
  )

define "Number Of Days At Risk":
  "Number Of Days"({ "Time Followed" }) - "Number Of Days"("Time Not At Risk")

// A stay takes away its first day, its last day, every day between them and the 10 days after it.
define "Time Not At Risk":
  "Care Claims" Care
    where "With 10 Days After"(Care) overlaps "Time Followed"
    return all "With 10 Days After"(Care) intersect "Time Followed"

define function "With 10 Days After"(care FHIR.ExplanationOfBenefit):
  Interval[Claims."Admission Date"(care), Claims."Discharge Date"(care) + 10 days]

// Medicare pays for an inpatient stay in a hospital of any kind, a skilled nursing facility or a
// rehabilitation facility. A long stay is billed in parts, and each part is here.
define "Care Claims":
  Claims."Inpatient Claims" Claim
    where Claims."Discharge Date"(Claim) on or after Claims."Admission Date"(Claim)
    return all Claim

// A day in two of the periods counts once.
define function "Number Of Days"(periods List<Interval<Date>>):
  Coalesce(
    Sum((collapse periods) Period return all (difference in days between start of Period and end of Period) + 1),
    0
  )

// ---- Admissions that count ----

// Two hospitals on one day are one admission, so each date counts once.
define "Admission Dates":
  distinct (
    Claims."Acute Care Stays" Stay
      where Claims."Admission Date"(Stay) in day of "Time Followed"
        and not "Came From Care"(Stay)
        and not "Is Planned"(Stay)
        and not "Has Principal Diagnosis In"(Stay, "Complications, Accidents And COVID-19")
      return all Claims."Admission Date"(Stay)
  )

// Admitted from another stay, or in the 10 days after one. Of two stays that began on one day, the one
// that ended first came first. An earlier bill for the same stay is not another stay.
define function "Came From Care"(stay FHIR.ExplanationOfBenefit):
  exists (
    "Care Claims" Earlier
      where Claims."Admission Date"(stay) in day of "With 10 Days After"(Earlier)
        and ( Claims."Admission Date"(Earlier) before Claims."Admission Date"(stay)
          or ( Claims."Discharge Date"(Earlier) before Claims."Discharge Date"(stay)
            and ( not Claims."Same Facility"(Earlier, stay) or Claims."Is Complete One-Day Stay"(Earlier) ) ) )
  )

// The CMS planned admission algorithm. The shared lists are of a later edition than the one this
// measure uses, and the two short lists take out what the later one added.
define function "Is Planned"(admission FHIR.ExplanationOfBenefit):
  exists ((Claims."Procedure Codes Of Stay"(admission)) Entry
      where Readmission."Is Listed"(Entry, Readmission."Always Planned Procedures"))
    or exists ((Claims."Principal Diagnosis Codes"(admission)) Entry
      where Readmission."Is Listed"(Entry, Readmission."Always Planned Diagnoses"))
    or ( exists ((Claims."Procedure Codes Of Stay"(admission)) Entry where "Is Potentially Planned"(Entry))
      and not exists ((Claims."Principal Diagnosis Codes"(admission)) Entry where "Is Acute"(Entry)) )

define function "Is Potentially Planned"(procedureCode String):
  Readmission."Is Listed"(procedureCode, Readmission."Potentially Planned Procedures")
    and not Readmission."Is Listed"(procedureCode, "Not Potentially Planned In This Edition")

define function "Is Acute"(diagnosisCode String):
  Readmission."Is Listed"(diagnosisCode, Readmission."Acute Diagnoses")
    and not (diagnosisCode in "Not Acute In This Edition")

define function "Has Principal Diagnosis In"(stay FHIR.ExplanationOfBenefit, listed String):
  exists ((Claims."Principal Diagnosis Codes"(stay)) Entry where Readmission."Is Listed"(Entry, listed))

// ---- Kinds of claim ----

// Skilled nursing and home health claims have their own certification numbers. The ones left are
// from hospitals and other facilities that bill as hospitals do.
define function "Kind Of Claim"(claim FHIR.ExplanationOfBenefit):
  case
    when claim.type ~ Claims."Professional claim" then 'professional'
    when not (claim.type ~ Claims."Institutional claim") or "Is Hospice Claim"(claim) then 'other'
    when claim.subType ~ Claims."Inpatient claim" then
      if "Has Facility Number"(claim, "Skilled Nursing Facility") then 'skilled nursing' else 'inpatient'
    when claim.subType ~ Claims."Outpatient claim" then
      if "Has Facility Number"(claim, "Home Health Agency") then 'home health' else 'outpatient'
    else 'other'
  end

define "Hospice Periods":
  Claims."Active Claims" Claim
    where "Is Hospice Claim"(Claim)
      and Claims."Claim End Date"(Claim) on or after Claims."Statement From Date"(Claim)
    return all Interval[Claims."Statement From Date"(Claim), Claims."Claim End Date"(Claim)]

// The type of bill begins with 081 or 082 on a hospice claim, and the first 0 is often left out.
define function "Is Hospice Claim"(claim FHIR.ExplanationOfBenefit):
  claim.type ~ Claims."Institutional claim"
    and ( "Has Facility Number"(claim, "Hospice")
      or exists (
        claim.supportingInfo Info
          where Info.category ~ "Type of bill"
            and exists (
              Info.code.coding Coding
                where Coding.system.value = 'https://www.nubc.org/CodeSystem/TypeOfBill'
                  and Matches(Coding.code.value, '^0?8[12][0-9A-Z]?$')
            )
      ) )

define function "Has Facility Number"(claim FHIR.ExplanationOfBenefit, pattern String):
  exists ((Claims."Certification Numbers"(claim)) Number where Matches(Number, pattern))

// The first two characters of a CMS certification number are the state, and the four after them name
// the kind of facility. 5000 to 6499 is skilled nursing. U, W and Z are swing beds in a hospital.
define "Skilled Nursing Facility":
  '^[0-9A-Z][0-9](5[0-9]{3}|6[0-4][0-9]{2}|[UWZ][0-9]{3})$'

// 3100 to 3199, 7000 to 8499 and 9000 to 9799.
define "Home Health Agency":
  '^[0-9A-Z][0-9](31[0-9]{2}|7[0-9]{3}|8[0-4][0-9]{2}|9[0-7][0-9]{2})$'

// 1500 to 1799.
define "Hospice":
  '^[0-9A-Z][0-9]1[5-7][0-9]{2}$'

// ---- Claim lines ----

// A visit code on a professional claim. The nursing facility codes do not count at place of service
// 31, which is a skilled nursing facility.
define "Had Visit":
  exists (
    Claims."Professional Claims" Claim
      where exists (
        Claim.item Line
          where "Line Date"(Claim, Line) in day of "Performance Period"
            and ( exists ("Line Codes"(Line, 'http://www.ama-assn.org/go/cpt') intersect "Visit CPT Codes")
              or exists ("Line Codes"(Line, 'http://www.cms.gov/Medicare/Coding/HCPCSReleaseCodeSets') intersect "Visit HCPCS Codes") )
            and not ( exists ("Line Codes"(Line, 'http://www.ama-assn.org/go/cpt') intersect "Nursing Facility CPT Codes")
              and exists ("Place Of Service Codes"(Line) intersect { '31' }) )
      )
  )

define function "Line Codes"(line FHIR.ExplanationOfBenefit.Item, codeSystem String):
  line.productOrService.coding Coding
    where Coding.system.value = codeSystem
    return Coding.code.value

define function "Line Date"(claim FHIR.ExplanationOfBenefit, line FHIR.ExplanationOfBenefit.Item):
  Coalesce(
    (line.serviced as FHIR.date).value,
    date from (line.serviced as FHIR.Period)."start".value,
    Claims."Statement From Date"(claim)
  )

define function "Place Of Service Codes"(line FHIR.ExplanationOfBenefit.Item):
  ((line.location as FHIR.CodeableConcept).coding) Coding
    where Coding.system.value = 'https://www.cms.gov/Medicare/Coding/place-of-service-codes/Place_of_Service_Code_Set'
    return Coding.code.value

// ---- Code lists ----

// A list read with "Is Listed" in PlannedReadmission holds the shortest beginnings of codes that select
// exactly the published codes, with a space on both sides of each. Every other list has the codes as
// published, without the decimal point.

// Table 2 of the code workbook, by principal diagnosis. The CMS 2026 map expands the clinical categories.
define "Complications, Accidents And COVID-19":
  ' D6481 D6951 D78 D8981 E36 E7143 E8771 E883 E89 G97 H59 H952 H953 H954 H955 H958 I2570 I2571 I2572 I2573 I2576 
 I2579 I25810 I25812 I703 I704 I705 I706 I707 I952 I953 I9581 I97 J95 K1232 K56 K6811 K910 K911 K912 K913 K916 
 K917 K918 K94 K95 L76 M960 M966 M968 M96A M97 N98 N99 R5082 R5083 R5084 S20213D S20213S S20214D S20214S S20223D 
 S20223S S20224D S20224S S20303D S20303S S20304D S20304S S20313D S20313S S20314D S20314S S20323D S20323S S20324D 
 S20324S S20343D S20343S S20344D S20344S S20353D S20353S S20354D S20354S S20363D S20363S S20364D S20364S S20373D 
 S20373S S20374D S20374S S343XXA T8 U071 V000 V00112 V00118 V00121S V00122 V00128 V00132 V00138 V00142 V00148 
 V00152 V00158 V00182 V00188 V00212 V00218 V00222 V00228 V00282 V00288 V00312 V00318 V00322 V00328 V00382 V00388 
 V00812 V00818 V00822 V00828 V00832 V00838 V00842 V00848 V00892 V00898 V01 V02 V03 V04 V05 V06 V09 V1 V2 V3 V4 V5 
 V6 V7 V8 V9 W16011 W16021 W16031 W16111 W16121 W16131 W16211 W16221 W16311 W16321 W16331 W1641 W16511 W16521 
 W16531 W16611 W16621 W16711 W16721 W16811 W16821 W16831 W1691 W180 W184 W2 W3 W4 W5 W6 W7 W8 W9 X0 X1 X3 X5 X9 
 Y00 Y02 Y03 Y04 Y07 Y08 Y09 Y2 Y31 Y32 Y33 Y35 Y36 Y37 Y38 Y6 Y7 Y8 Y9 Z08 Z09 Z180 Z42 Z438 Z439 Z452 Z4582 
 Z4589 Z459 Z47 Z48 Z515 Z518 Z51A Z790 Z791 Z792 Z793 Z794 Z795 Z796 Z7981 Z7982 Z7983 Z7984 Z7985 Z79891 Z79899 
 Z87821 Z9283 Z9284 '

// What the 2026 edition of the planned readmission lists has and tables PAA3 and PAA4 do not.
// Read with Is Listed from the planned readmission library, like the lists there.
define "Not Potentially Planned In This Edition":
  ' X2KA X2U9 XNSA XNSB XNSC XNSD XNSE XNSF '

// codes: icd-10-cm
define "Not Acute In This Edition":
  {
    'T45AX1A', 'T45AX2A', 'T45AX3A', 'T45AX4A', 'T45AX6A', 'T81320A', 'T81321A', 'T81328A', 'T81329A'
  }

// codes: icd-10-cm
define "Acute Myocardial Infarction":
  {
    'I2101', 'I2102', 'I2109', 'I2111', 'I2119', 'I2121', 'I2129', 'I213', 'I214', 'I219', 'I21A9', 'I21B', 'I220',
    'I221', 'I222', 'I228', 'I229'
  }

// codes: icd-10-cm
define "Alzheimer's Disease And Dementia":
  {
    'F0150', 'F0151', 'F01511', 'F01518', 'F0280', 'F0281', 'F02811', 'F02818', 'F0390', 'F0391', 'F03911', 'F03918',
    'F04', 'F05', 'F061', 'F068', 'G138', 'G300', 'G301', 'G308', 'G309', 'G3101', 'G3109', 'G311', 'G312', 'G3180',
    'G3186', 'G3187', 'G94', 'R4181', 'R4185', 'R54'
  }

// codes: icd-10-cm
define "Atrial Fibrillation":
  {
    'I480', 'I481', 'I4811', 'I4819', 'I482', 'I4820', 'I4821', 'I4891'
  }

// codes: icd-10-cm
define "Chronic Kidney Disease":
  {
    'A1811', 'A5275', 'B520', 'C641', 'C642', 'C649', 'C689', 'D3000', 'D3001', 'D3002', 'D4100', 'D4101', 'D4102',
    'D4110', 'D4111', 'D4112', 'D4120', 'D4121', 'D4122', 'D593', 'D5930', 'D5931', 'D5932', 'D5939', 'E0821',
    'E0822', 'E0829', 'E0921', 'E0922', 'E0929', 'E1021', 'E1022', 'E1029', 'E1121', 'E1122', 'E1129', 'E1321',
    'E1322', 'E1329', 'I120', 'I129', 'I130', 'I1310', 'I1311', 'I132', 'I701', 'I722', 'K767', 'M1030', 'M10311',
    'M10312', 'M10319', 'M10321', 'M10322', 'M10329', 'M10331', 'M10332', 'M10339', 'M10341', 'M10342', 'M10349',
    'M10351', 'M10352', 'M10359', 'M10361', 'M10362', 'M10369', 'M10371', 'M10372', 'M10379', 'M1038', 'M1039',
    'M3214', 'M3215', 'M3504', 'M350A', 'N000', 'N001', 'N002', 'N003', 'N004', 'N005', 'N006', 'N007', 'N008',
    'N009', 'N00A', 'N00B1', 'N00B2', 'N010', 'N011', 'N012', 'N013', 'N014', 'N015', 'N016', 'N017', 'N018', 'N019',
    'N01A', 'N020', 'N021', 'N022', 'N023', 'N024', 'N025', 'N026', 'N027', 'N028', 'N029', 'N02A', 'N02B1', 'N02B2',
    'N02B3', 'N02B4', 'N02B5', 'N02B6', 'N02B9', 'N030', 'N031', 'N032', 'N033', 'N034', 'N035', 'N036', 'N037',
    'N038', 'N039', 'N03A', 'N040', 'N041', 'N042', 'N0420', 'N0421', 'N0422', 'N0429', 'N043', 'N044', 'N045',
    'N046', 'N047', 'N048', 'N049', 'N04A', 'N04B1', 'N04B2', 'N050', 'N051', 'N052', 'N053', 'N054', 'N055', 'N056',
    'N057', 'N058', 'N059', 'N05A', 'N060', 'N061', 'N062', 'N0620', 'N0621', 'N0622', 'N0629', 'N063', 'N064',
    'N065', 'N066', 'N067', 'N068', 'N069', 'N06A', 'N070', 'N071', 'N072', 'N073', 'N074', 'N075', 'N076', 'N077',
    'N078', 'N079', 'N07A', 'N07B', 'N08', 'N131', 'N132', 'N1330', 'N1339', 'N140', 'N141', 'N1411', 'N1419',
    'N142', 'N143', 'N144', 'N150', 'N158', 'N159', 'N16', 'N170', 'N171', 'N172', 'N178', 'N179', 'N181', 'N182',
    'N183', 'N1830', 'N1831', 'N1832', 'N184', 'N185', 'N186', 'N189', 'N19', 'N250', 'N251', 'N2581', 'N2589',
    'N259', 'N261', 'N269', 'Q6102', 'Q6111', 'Q6119', 'Q612', 'Q613', 'Q614', 'Q615', 'Q618', 'Q620', 'Q6210',
    'Q6211', 'Q6212', 'Q622', 'Q6231', 'Q6232', 'Q6239', 'R944'
  }

// codes: icd-10-cm
define "Chronic Obstructive Pulmonary Disease":
  {
    'J40', 'J410', 'J411', 'J418', 'J42', 'J430', 'J431', 'J432', 'J438', 'J439', 'J440', 'J441', 'J4481', 'J4489',
    'J449', 'J470', 'J471', 'J479'
  }

// codes: icd-10-cm
define "Asthma":
  {
    'J4520', 'J4521', 'J4522', 'J4530', 'J4531', 'J4532', 'J4540', 'J4541', 'J4542', 'J4550', 'J4551', 'J4552',
    'J45901', 'J45902', 'J45909', 'J45990', 'J45991', 'J45998'
  }

// codes: icd-10-cm
define "Depression":
  {
    'F3130', 'F3131', 'F3132', 'F314', 'F315', 'F3160', 'F3161', 'F3162', 'F3163', 'F3164', 'F3175', 'F3176',
    'F3177', 'F3178', 'F3181', 'F320', 'F321', 'F322', 'F323', 'F324', 'F325', 'F329', 'F32A', 'F330', 'F331',
    'F332', 'F333', 'F3340', 'F3341', 'F3342', 'F338', 'F339', 'F341', 'F4321', 'F4323'
  }

// codes: icd-10-cm
define "Diabetes":
  {
    'E1010', 'E1011', 'E1021', 'E1022', 'E1029', 'E10311', 'E10319', 'E10321', 'E103211', 'E103212', 'E103213',
    'E103219', 'E10329', 'E103291', 'E103292', 'E103293', 'E103299', 'E10331', 'E103311', 'E103312', 'E103313',
    'E103319', 'E10339', 'E103391', 'E103392', 'E103393', 'E103399', 'E10341', 'E103411', 'E103412', 'E103413',
    'E103419', 'E10349', 'E103491', 'E103492', 'E103493', 'E103499', 'E10351', 'E103511', 'E103512', 'E103513',
    'E103519', 'E103521', 'E103522', 'E103523', 'E103529', 'E103531', 'E103532', 'E103533', 'E103539', 'E103541',
    'E103542', 'E103543', 'E103549', 'E103551', 'E103552', 'E103553', 'E103559', 'E10359', 'E103591', 'E103592',
    'E103593', 'E103599', 'E1036', 'E1037X1', 'E1037X2', 'E1037X3', 'E1037X9', 'E1039', 'E1040', 'E1041', 'E1042',
    'E1043', 'E1044', 'E1049', 'E1051', 'E1052', 'E1059', 'E10610', 'E10618', 'E10620', 'E10621', 'E10622', 'E10628',
    'E10630', 'E10638', 'E10641', 'E10649', 'E1065', 'E1069', 'E108', 'E109', 'E11A', 'E1100', 'E1101', 'E1121',
    'E1122', 'E1129', 'E11311', 'E11319', 'E11321', 'E113211', 'E113212', 'E113213', 'E113219', 'E11329', 'E113291',
    'E113292', 'E113293', 'E113299', 'E11331', 'E113311', 'E113312', 'E113313', 'E113319', 'E11339', 'E113391',
    'E113392', 'E113393', 'E113399', 'E11341', 'E113411', 'E113412', 'E113413', 'E113419', 'E11349', 'E113491',
    'E113492', 'E113493', 'E113499', 'E11351', 'E113511', 'E113512', 'E113513', 'E113519', 'E113521', 'E113522',
    'E113523', 'E113529', 'E113531', 'E113532', 'E113533', 'E113539', 'E113541', 'E113542', 'E113543', 'E113549',
    'E113551', 'E113552', 'E113553', 'E113559', 'E11359', 'E113591', 'E113592', 'E113593', 'E113599', 'E1136',
    'E1137X1', 'E1137X2', 'E1137X3', 'E1137X9', 'E1139', 'E1140', 'E1141', 'E1142', 'E1143', 'E1144', 'E1149',
    'E1151', 'E1152', 'E1159', 'E11610', 'E11618', 'E11620', 'E11621', 'E11622', 'E11628', 'E11630', 'E11638',
    'E11641', 'E11649', 'E1165', 'E1169', 'E118', 'E119', 'E1300', 'E1301', 'E1310', 'E1311', 'E1321', 'E1322',
    'E1329', 'E13311', 'E13319', 'E13321', 'E133211', 'E133212', 'E133213', 'E133219', 'E13329', 'E133291',
    'E133292', 'E133293', 'E133299', 'E13331', 'E133311', 'E133312', 'E133313', 'E133319', 'E13339', 'E133391',
    'E133392', 'E133393', 'E133399', 'E13341', 'E133411', 'E133412', 'E133413', 'E133419', 'E13349', 'E133491',
    'E133492', 'E133493', 'E133499', 'E13351', 'E133511', 'E133512', 'E133513', 'E133519', 'E133521', 'E133522',
    'E133523', 'E133529', 'E133531', 'E133532', 'E133533', 'E133539', 'E133541', 'E133542', 'E133543', 'E133549',
    'E133551', 'E133552', 'E133553', 'E133559', 'E13359', 'E133591', 'E133592', 'E133593', 'E133599', 'E1336',
    'E1337X1', 'E1337X2', 'E1337X3', 'E1337X9', 'E1339', 'E1340', 'E1341', 'E1342', 'E1343', 'E1344', 'E1349',
    'E1351', 'E1352', 'E1359', 'E13610', 'E13618', 'E13620', 'E13621', 'E13622', 'E13628', 'E13630', 'E13638',
    'E13641', 'E13649', 'E1365', 'E1369', 'E138', 'E139'
  }

// codes: icd-10-cm
define "Heart Failure":
  {
    'I0981', 'I110', 'I130', 'I132', 'I501', 'I5020', 'I5021', 'I5022', 'I5023', 'I5030', 'I5031', 'I5032', 'I5033',
    'I5040', 'I5041', 'I5042', 'I5043', 'I50810', 'I50811', 'I50812', 'I50813', 'I50814', 'I5082', 'I5083', 'I5084',
    'I5089', 'I509'
  }

// codes: icd-10-cm
define "Stroke And Transient Ischemic Attack":
  {
    'G450', 'G451', 'G452', 'G458', 'G459', 'G460', 'G461', 'G462', 'G463', 'G464', 'G465', 'G466', 'G467', 'G468',
    'G9731', 'G9732', 'I6000', 'I6001', 'I6002', 'I6010', 'I6011', 'I6012', 'I6030', 'I6031', 'I6032', 'I604',
    'I6050', 'I6051', 'I6052', 'I606', 'I607', 'I608', 'I609', 'I610', 'I611', 'I612', 'I613', 'I614', 'I615',
    'I616', 'I618', 'I619', 'I6300', 'I63011', 'I63012', 'I63013', 'I63019', 'I6302', 'I63031', 'I63032', 'I63033',
    'I63039', 'I6309', 'I6310', 'I63111', 'I63112', 'I63113', 'I63119', 'I6312', 'I63131', 'I63132', 'I63133',
    'I63139', 'I6319', 'I6320', 'I63211', 'I63212', 'I63213', 'I63219', 'I6322', 'I63231', 'I63232', 'I63233',
    'I63239', 'I6329', 'I6330', 'I63311', 'I63312', 'I63313', 'I63319', 'I63321', 'I63322', 'I63323', 'I63329',
    'I63331', 'I63332', 'I63333', 'I63339', 'I63341', 'I63342', 'I63343', 'I63349', 'I6339', 'I6340', 'I63411',
    'I63412', 'I63413', 'I63419', 'I63421', 'I63422', 'I63423', 'I63429', 'I63431', 'I63432', 'I63433', 'I63439',
    'I63441', 'I63442', 'I63443', 'I63449', 'I6349', 'I6350', 'I63511', 'I63512', 'I63513', 'I63519', 'I63521',
    'I63522', 'I63523', 'I63529', 'I63531', 'I63532', 'I63533', 'I63539', 'I63541', 'I63542', 'I63543', 'I63549',
    'I6359', 'I636', 'I638', 'I6381', 'I6389', 'I639', 'I6601', 'I6602', 'I6603', 'I6609', 'I6611', 'I6612', 'I6613',
    'I6619', 'I6621', 'I6622', 'I6623', 'I6629', 'I663', 'I668', 'I669', 'I67841', 'I67848', 'I6785', 'I67850',
    'I67858', 'I6789', 'I6900', 'I6901', 'I69010', 'I69011', 'I69012', 'I69013', 'I69014', 'I69015', 'I69018',
    'I69019', 'I69020', 'I69021', 'I69022', 'I69023', 'I69028', 'I69031', 'I69032', 'I69033', 'I69034', 'I69039',
    'I69041', 'I69042', 'I69043', 'I69044', 'I69049', 'I69051', 'I69052', 'I69053', 'I69054', 'I69059', 'I69061',
    'I69062', 'I69063', 'I69064', 'I69065', 'I69069', 'I69090', 'I69091', 'I69092', 'I69093', 'I69098', 'I6910',
    'I6911', 'I69110', 'I69111', 'I69112', 'I69113', 'I69114', 'I69115', 'I69118', 'I69119', 'I69120', 'I69121',
    'I69122', 'I69123', 'I69128', 'I69131', 'I69132', 'I69133', 'I69134', 'I69139', 'I69141', 'I69142', 'I69143',
    'I69144', 'I69149', 'I69151', 'I69152', 'I69153', 'I69154', 'I69159', 'I69161', 'I69162', 'I69163', 'I69164',
    'I69165', 'I69169', 'I69190', 'I69191', 'I69192', 'I69193', 'I69198', 'I6920', 'I6921', 'I69210', 'I69211',
    'I69212', 'I69213', 'I69214', 'I69215', 'I69218', 'I69219', 'I69220', 'I69221', 'I69222', 'I69223', 'I69228',
    'I69231', 'I69232', 'I69233', 'I69234', 'I69239', 'I69241', 'I69242', 'I69243', 'I69244', 'I69249', 'I69251',
    'I69252', 'I69253', 'I69254', 'I69259', 'I69261', 'I69262', 'I69263', 'I69264', 'I69265', 'I69269', 'I69290',
    'I69291', 'I69292', 'I69293', 'I69298', 'I6930', 'I6931', 'I69310', 'I69311', 'I69312', 'I69313', 'I69314',
    'I69315', 'I69318', 'I69319', 'I69320', 'I69321', 'I69322', 'I69323', 'I69328', 'I69331', 'I69332', 'I69333',
    'I69334', 'I69339', 'I69341', 'I69342', 'I69343', 'I69344', 'I69349', 'I69351', 'I69352', 'I69353', 'I69354',
    'I69359', 'I69361', 'I69362', 'I69363', 'I69364', 'I69365', 'I69369', 'I69390', 'I69391', 'I69392', 'I69393',
    'I69398', 'I6980', 'I6981', 'I69810', 'I69811', 'I69812', 'I69813', 'I69814', 'I69815', 'I69818', 'I69819',
    'I69820', 'I69821', 'I69822', 'I69823', 'I69828', 'I69831', 'I69832', 'I69833', 'I69834', 'I69839', 'I69841',
    'I69842', 'I69843', 'I69844', 'I69849', 'I69851', 'I69852', 'I69853', 'I69854', 'I69859', 'I69861', 'I69862',
    'I69863', 'I69864', 'I69865', 'I69869', 'I69890', 'I69891', 'I69892', 'I69893', 'I69898', 'I6990', 'I6991',
    'I69910', 'I69911', 'I69912', 'I69913', 'I69914', 'I69915', 'I69918', 'I69919', 'I69920', 'I69921', 'I69922',
    'I69923', 'I69928', 'I69931', 'I69932', 'I69933', 'I69934', 'I69939', 'I69941', 'I69942', 'I69943', 'I69944',
    'I69949', 'I69951', 'I69952', 'I69953', 'I69954', 'I69959', 'I69961', 'I69962', 'I69963', 'I69964', 'I69965',
    'I69969', 'I69990', 'I69991', 'I69992', 'I69993', 'I69998', 'I97810', 'I97811', 'I97820', 'I97821'
  }

// The note in table 1 on stroke, without 25 codes that the CMS map does not hold.
// codes: icd-10-cm
define "Head Injury":
  {
    'S0190XA', 'S020XXA', 'S020XXB', 'S02101A', 'S02101B', 'S02102A', 'S02102B', 'S02109A', 'S02109B', 'S02110A',
    'S02110B', 'S02111A', 'S02111B', 'S02112A', 'S02112B', 'S02113A', 'S02113B', 'S02118A', 'S02118B', 'S02119A',
    'S02119B', 'S0211GA', 'S0211GB', 'S0211HA', 'S0211HB', 'S0219XA', 'S0219XB', 'S022XXA', 'S022XXB', 'S0230XA',
    'S0230XB', 'S0231XA', 'S0231XB', 'S0232XA', 'S0232XB', 'S02400A', 'S02400B', 'S02401A', 'S02401B', 'S02402A',
    'S02402B', 'S0240AA', 'S0240AB', 'S0240BA', 'S0240BB', 'S0240CA', 'S0240CB', 'S0240DA', 'S0240DB', 'S0240EA',
    'S0240EB', 'S0240FA', 'S0240FB', 'S02411A', 'S02411B', 'S02412A', 'S02412B', 'S02413A', 'S02413B', 'S0242XA',
    'S0242XB', 'S02600A', 'S02600B', 'S02601A', 'S02601B', 'S02602A', 'S02602B', 'S02609A', 'S02609B', 'S02610A',
    'S02610B', 'S02611A', 'S02611B', 'S02612A', 'S02612B', 'S02620A', 'S02620B', 'S02621A', 'S02621B', 'S02622A',
    'S02622B', 'S02630A', 'S02630B', 'S02631A', 'S02631B', 'S02632A', 'S02632B', 'S02640A', 'S02640B', 'S02641A',
    'S02641B', 'S02642A', 'S02642B', 'S02650A', 'S02650B', 'S02651A', 'S02651B', 'S02652A', 'S02652B', 'S0266XA',
    'S0266XB', 'S02670A', 'S02670B', 'S02671A', 'S02671B', 'S02672A', 'S02672B', 'S0269XA', 'S0269XB', 'S0280XA',
    'S0280XB', 'S0281XA', 'S0281XB', 'S0282XA', 'S0282XB', 'S0291XA', 'S0291XB', 'S0292XA', 'S0292XB', 'S060X0A',
    'S060X1A', 'S060X9A', 'S060XAA', 'S061X0A', 'S061X1A', 'S061X2A', 'S061X3A', 'S061X4A', 'S061X5A', 'S061X6A',
    'S061X7A', 'S061X8A', 'S061X9A', 'S061XAA', 'S062X0A', 'S062X1A', 'S062X2A', 'S062X3A', 'S062X4A', 'S062X5A',
    'S062X6A', 'S062X7A', 'S062X8A', 'S062X9A', 'S062XAA', 'S06300A', 'S06301A', 'S06302A', 'S06303A', 'S06304A',
    'S06305A', 'S06306A', 'S06307A', 'S06308A', 'S06309A', 'S0630AA', 'S06310A', 'S06311A', 'S06312A', 'S06313A',
    'S06314A', 'S06315A', 'S06316A', 'S06317A', 'S06318A', 'S06319A', 'S0631AA', 'S06320A', 'S06321A', 'S06322A',
    'S06323A', 'S06324A', 'S06325A', 'S06326A', 'S06327A', 'S06328A', 'S06329A', 'S0632AA', 'S06330A', 'S06331A',
    'S06332A', 'S06333A', 'S06334A', 'S06335A', 'S06336A', 'S06337A', 'S06338A', 'S06339A', 'S0633AA', 'S06340A',
    'S06341A', 'S06342A', 'S06343A', 'S06344A', 'S06345A', 'S06346A', 'S06347A', 'S06348A', 'S06349A', 'S0634AA',
    'S06350A', 'S06351A', 'S06352A', 'S06353A', 'S06354A', 'S06355A', 'S06356A', 'S06357A', 'S06358A', 'S06359A',
    'S0635AA', 'S06360A', 'S06361A', 'S06362A', 'S06363A', 'S06364A', 'S06365A', 'S06366A', 'S06367A', 'S06368A',
    'S06369A', 'S0636AA', 'S06370A', 'S06371A', 'S06372A', 'S06373A', 'S06374A', 'S06375A', 'S06376A', 'S06377A',
    'S06378A', 'S06379A', 'S0637AA', 'S06380A', 'S06381A', 'S06382A', 'S06383A', 'S06384A', 'S06385A', 'S06386A',
    'S06387A', 'S06388A', 'S06389A', 'S0638AA', 'S064X0A', 'S064X1A', 'S064X2A', 'S064X3A', 'S064X4A', 'S064X5A',
    'S064X6A', 'S064X7A', 'S064X8A', 'S064X9A', 'S064XAA', 'S065X0A', 'S065X1A', 'S065X2A', 'S065X3A', 'S065X4A',
    'S065X5A', 'S065X6A', 'S065X7A', 'S065X8A', 'S065X9A', 'S065XAA', 'S066X0A', 'S066X1A', 'S066X2A', 'S066X3A',
    'S066X4A', 'S066X5A', 'S066X6A', 'S066X7A', 'S066X8A', 'S066X9A', 'S066XAA', 'S06810A', 'S06811A', 'S06812A',
    'S06813A', 'S06814A', 'S06815A', 'S06816A', 'S06817A', 'S06818A', 'S06819A', 'S0681AA', 'S06820A', 'S06821A',
    'S06822A', 'S06823A', 'S06824A', 'S06825A', 'S06826A', 'S06827A', 'S06828A', 'S06829A', 'S0682AA', 'S06890A',
    'S06891A', 'S06892A', 'S06893A', 'S06894A', 'S06895A', 'S06896A', 'S06897A', 'S06898A', 'S06899A', 'S0689AA',
    'S068A0A', 'S068A1A', 'S068A2A', 'S068A3A', 'S068A4A', 'S068A5A', 'S068A6A', 'S068A7A', 'S068A8A', 'S068A9A',
    'S068AAA', 'S069X0A', 'S069X1A', 'S069X2A', 'S069X3A', 'S069X4A', 'S069X5A', 'S069X6A', 'S069X7A', 'S069X8A',
    'S069X9A', 'S069XAA', 'S06A', 'S06A0', 'S06A0XA', 'S06A0XD', 'S06A0XS', 'S06A1', 'S06A1XA', 'S06A1XD', 'S06A1XS'
  }

// Visit codes: table 7 of the code workbook.
define "Visit CPT Codes":
  ({
    "CPT 96160", "CPT 96161", "CPT 98000", "CPT 98001", "CPT 98002", "CPT 98003", "CPT 98004", "CPT 98005",
    "CPT 98006", "CPT 98007", "CPT 98008", "CPT 98009", "CPT 98010", "CPT 98011", "CPT 98012", "CPT 98013",
    "CPT 98014", "CPT 98015", "CPT 98016", "CPT 99421", "CPT 99422", "CPT 99423", "CPT 99424", "CPT 99425",
    "CPT 99426", "CPT 99427", "CPT 99439", "CPT 99441", "CPT 99442", "CPT 99443", "CPT 99483", "CPT 99484",
    "CPT 99491", "CPT 99492", "CPT 99493", "CPT 99494", "CPT 99497", "CPT 99498", "CPT 99202", "CPT 99203",
    "CPT 99204", "CPT 99205", "CPT 99211", "CPT 99212", "CPT 99213", "CPT 99214", "CPT 99215", "CPT 99304",
    "CPT 99305", "CPT 99306", "CPT 99307", "CPT 99308", "CPT 99309", "CPT 99310", "CPT 99315", "CPT 99316",
    "CPT 99341", "CPT 99342", "CPT 99344", "CPT 99345", "CPT 99347", "CPT 99348", "CPT 99349", "CPT 99350",
    "CPT 99437", "CPT 99487", "CPT 99489", "CPT 99490", "CPT 99495", "CPT 99496"
  }) Entry
    return Entry.code

define "Visit HCPCS Codes":
  ({
    "HCPCS G0402", "HCPCS G0438", "HCPCS G0439", "HCPCS G0442", "HCPCS G0443", "HCPCS G0444", "HCPCS G0463",
    "HCPCS G0506", "HCPCS G0546", "HCPCS G0547", "HCPCS G0548", "HCPCS G0549", "HCPCS G0550", "HCPCS G0551",
    "HCPCS G0556", "HCPCS G0557", "HCPCS G0558", "HCPCS G0559", "HCPCS G2010", "HCPCS G2012", "HCPCS G2064",
    "HCPCS G2065", "HCPCS G2212", "HCPCS G2214", "HCPCS G2252"
  }) Entry
    return Entry.code

define "Nursing Facility CPT Codes":
  ({
    "CPT 99304", "CPT 99305", "CPT 99306", "CPT 99307", "CPT 99308", "CPT 99309", "CPT 99310", "CPT 99315",
    "CPT 99316"
  }) Entry
    return Entry.code
