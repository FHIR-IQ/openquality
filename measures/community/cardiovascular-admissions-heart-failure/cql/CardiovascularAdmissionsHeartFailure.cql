library CardiovascularAdmissionsHeartFailure version '0.1.0'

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

code "CPT 96041": '96041' from "CPT"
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
code "CPT 99437": '99437' from "CPT"
code "CPT 99439": '99439' from "CPT"
code "CPT 99441": '99441' from "CPT"
code "CPT 99442": '99442' from "CPT"
code "CPT 99443": '99443' from "CPT"
code "CPT 99491": '99491' from "CPT"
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
code "CPT 99487": '99487' from "CPT"
code "CPT 99489": '99489' from "CPT"
code "CPT 99490": '99490' from "CPT"
code "CPT 99495": '99495' from "CPT"
code "CPT 99496": '99496' from "CPT"
code "HCPCS G0402": 'G0402' from "HCPCS"
code "HCPCS G0438": 'G0438' from "HCPCS"
code "HCPCS G0439": 'G0439' from "HCPCS"
code "HCPCS G0463": 'G0463' from "HCPCS"
code "HCPCS G0506": 'G0506' from "HCPCS"
code "HCPCS G0538": 'G0538' from "HCPCS"
code "HCPCS G0556": 'G0556' from "HCPCS"
code "HCPCS G0557": 'G0557' from "HCPCS"
code "HCPCS G0558": 'G0558' from "HCPCS"
code "HCPCS G2010": 'G2010' from "HCPCS"
code "HCPCS G2012": 'G2012' from "HCPCS"
code "HCPCS G2064": 'G2064' from "HCPCS"
code "HCPCS G2065": 'G2065' from "HCPCS"
code "HCPCS G2212": 'G2212' from "HCPCS"
code "HCPCS G2252": 'G2252' from "HCPCS"
code "HCPCS J1250": 'J1250' from "HCPCS"
code "HCPCS J1265": 'J1265' from "HCPCS"
code "HCPCS J2260": 'J2260' from "HCPCS"
code "HCPCS J7514": 'J7514' from "HCPCS"
code "HCPCS J9076": 'J9076' from "HCPCS"
code "CPT 93015": '93015' from "CPT"
code "CPT 93016": '93016' from "CPT"
code "CPT 93017": '93017' from "CPT"
code "CPT 93018": '93018' from "CPT"
code "CPT 93350": '93350' from "CPT"
code "CPT 93351": '93351' from "CPT"

parameter "Measurement Period" Interval<DateTime>

context Patient

// ---- Populations. The unit counted is the person. ----

define "Initial Population":
  "Was Alive At The Start"
    and "Was Aged 65 A Year Before"
    and Claims."Was Fee-For-Service Throughout"("Year Before")
    and "Has Heart Failure"

define "Measure Population":
  "Initial Population"

define "Measure Population Exclusions":
  "Initial Population"
    and not "Is Eligible"

define "Is Eligible":
  "Was Enrolled During"
    and not "Had Hospice Care Before"
    and not "Had Advanced Care Before"
    and not "Had Kidney Failure Before"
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

// Until the end of the period or death.
define "Was Enrolled During":
  Claims."Was Fee-For-Service Throughout"(
    Interval[
      start of "Performance Period",
      Max({
        start of "Performance Period",
        Min({ end of "Performance Period", Claims."Date Of Death" })
      })
    ]
  )


define "Had Hospice Care Before":
  exists (
    "Hospice Periods" Hospice
      where Hospice overlaps Interval[start of "Year Before", start of "Performance Period"]
  )

// ---- Heart failure or cardiomyopathy ----

// The principal diagnosis of one inpatient hospital claim, or any diagnosis on two claims.
define "Has Heart Failure":
  exists (
    "Diagnosis Claims" Claim
      where Claim.kind = 'inpatient'
        and exists (Claim.principal intersect "Heart Failure And Cardiomyopathy")
  )
    or Count(
      "Diagnosis Claims" Claim
        where exists (Claim.diagnoses intersect "Heart Failure And Cardiomyopathy")
        return all Claim.kind
    ) >= 2

// Hospital inpatient, hospital outpatient and professional claims that ended in the two years before.
define "Diagnosis Claims":
  Claims."Active Claims" Claim
    let ended: Claims."Claim End Date"(Claim)
    where ended in day of "Years Before"(2)
      and "Kind Of Claim"(Claim) in { 'inpatient', 'outpatient', 'professional' }
    return all Tuple {
      kind: "Kind Of Claim"(Claim),
      isYearBefore: ended in day of "Year Before",
      principal: Claims."Principal Diagnosis Codes"(Claim),
      diagnoses: flatten { Claims."Principal Diagnosis Codes"(Claim), Claims."Secondary Diagnosis Codes"(Claim) }
    }

// ---- Advanced heart failure care and kidney failure ----

define "Had Kidney Failure Before":
  exists (
    "Diagnosis Claims" Claim
      where Claim.isYearBefore
        and exists (Claim.diagnoses intersect "Kidney Failure")
  )

define "Had Advanced Care Before":
  exists (
    "Diagnosis Claims" Claim
      where Claim.isYearBefore
        and exists (Claim.diagnoses intersect "Heart Transplant Or Assist Device Diagnoses")
  )
    or exists (("Procedure Dates"("Transplants And Assist Devices")) OnDate where OnDate in day of "Year Before")
    or exists (("Inotrope Dates"("Inotropes")) OnDate where OnDate in day of "Year Before")

// The first day in the period of a transplant, an assist device or home inotropic therapy. Table 5 has
// fewer codes than table 2.
define "Advanced Care Date":
  Min(
    (flatten {
      "Procedure Dates"("Transplants And Assist Devices That End Time At Risk"),
      "Inotrope Dates"("Inotropes That End Time At Risk")
    }) OnDate
      where OnDate in day of "Performance Period"
  )

// The date of the procedure or, when the claim does not give one, of the admission.
define function "Procedure Dates"(codes List<String>):
  flatten (
    "Hospital Inpatient Claims" Claim
      where exists Claim.procedure
      return all (
        Claim.procedure Performed
          where exists (
            ((Performed.procedure as FHIR.CodeableConcept).coding) Coding
              where Coding.system.value = 'http://www.cms.gov/Medicare/Coding/ICD10'
                and Claims."Without Point"(Coding.code.value) in codes
          )
          return all Coalesce(date from Performed.date.value, Claims."Admission Date"(Claim))
      )
  )

define "Hospital Inpatient Claims":
  Claims."Inpatient Claims" Claim
    where "Kind Of Claim"(Claim) = 'inpatient'
    return all Claim

// J1250 does not count on a day with a cardiac stress test, where it is the drug for the test.
define function "Inotrope Dates"(codes List<String>):
  "Inotrope And Stress Test Lines" Line
    where ( Line.isHospital or exists (Line.places intersect { '11', '12', '22' }) )
      and exists (
        (Line.drugs) Drug
          where Drug in codes
            and ( Drug != 'J1250' or not exists (
              "Inotrope And Stress Test Lines" Test
                where Test.isStressTest
                  and Test.onDate = Line.onDate
                  and ( Test.isHospital or exists (Test.places intersect { '11', '22' }) )
            ) )
      )
    return all Line.onDate

define "Inotrope And Stress Test Lines":
  flatten (
    Claims."Active Claims" Claim
      let kind: "Kind Of Claim"(Claim)
      where kind in { 'outpatient', 'professional' }
        and exists Claim.item
      return all (
        Claim.item Line
          let drugs: "Line Codes"(Line, 'http://www.cms.gov/Medicare/Coding/HCPCSReleaseCodeSets') intersect "Inotropes",
            tests: "Line Codes"(Line, 'http://www.ama-assn.org/go/cpt') intersect "Stress Test CPT Codes"
          where exists drugs or exists tests
          return all Tuple {
            onDate: "Line Date"(Claim, Line),
            isHospital: kind = 'outpatient',
            places: "Place Of Service Codes"(Line),
            drugs: drugs,
            isStressTest: exists tests
          }
      )
  )

// ---- Time at risk ----

// Days at risk run from the start of the period. The day of death is the last one. The day that hospice
// care, or advanced heart failure care, began is the first one that is out, and nothing after it comes back in.
define "Time Followed":
  if "Last Day Followed" before start of "Performance Period" then null
    else Interval[start of "Performance Period", "Last Day Followed"]

define "Last Day Followed":
  Min({
    end of "Performance Period",
    Claims."Date Of Death",
    "Hospice Entry Date" - 1 day,
    "Advanced Care Date" - 1 day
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

// Two hospitals on one day are one admission, so each date counts once. A stay in which a transplant or
// an assist device of table 5 was done does not count, whichever day of the stay it was done on.
define "Admission Dates":
  distinct (
    Claims."Acute Care Stays" Stay
      where Claims."Admission Date"(Stay) in day of "Time Followed"
        and not "Came From Care"(Stay)
        and not "Is Planned"(Stay)
        and not exists (Claims."Procedure Codes Of Stay"(Stay) intersect "Transplants And Assist Devices That End Time At Risk")
        and "Has Principal Diagnosis In"(Stay, "Cardiovascular Diagnoses")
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

// The CMS planned admission algorithm. The shared lists are of a later edition than the one this measure
// uses, and a short list takes out the procedures that the later one added. It also added nine acute
// diagnoses, but none of them is a cardiovascular diagnosis, so they make no difference here.
define function "Is Planned"(admission FHIR.ExplanationOfBenefit):
  exists ((Claims."Procedure Codes Of Stay"(admission)) Entry
      where Readmission."Is Listed"(Entry, Readmission."Always Planned Procedures"))
    or exists ((Claims."Principal Diagnosis Codes"(admission)) Entry
      where Readmission."Is Listed"(Entry, Readmission."Always Planned Diagnoses"))
    or ( exists ((Claims."Procedure Codes Of Stay"(admission)) Entry where "Is Potentially Planned"(Entry))
      and not exists ((Claims."Principal Diagnosis Codes"(admission)) Entry
        where Readmission."Is Listed"(Entry, Readmission."Acute Diagnoses")) )

define function "Is Potentially Planned"(procedureCode String):
  Readmission."Is Listed"(procedureCode, Readmission."Potentially Planned Procedures")
    and not Readmission."Is Listed"(procedureCode, "Not Potentially Planned In This Edition")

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

// Tables 3 and 4 of the code workbook, by principal diagnosis. The CMS 2026 map expands the clinical categories.
define "Cardiovascular Diagnoses":
  ' A3681 A381 A395 B2682 B332 B376 B5881 E86 E870 E871 E872 E873 E874 E875 E876 E8770 E8779 E878 G436 G45 I01 I020 
 I05 I06 I07 I08 I09 I10 I11 I12 I13 I15 I16 I20 I21 I22 I23 I24 I251 I252 I253 I254 I255 I256 I2570 I2571 I2572 
 I2573 I2576 I2579 I25810 I2582 I2583 I2584 I2585 I2589 I259 I2720 I2721 I2722 I2729 I272= I2781 I3 I40 I41 I420 
 I421 I422 I423 I424 I425 I427 I428 I429 I43 I44 I45 I46 I47 I48 I49 I5 I60 I61 I62 I63 I65 I66 I670 I674 I703 
 I704 I705 I706 I707 I71 I72 I74 I75 I777 I7781 I790 I950 I951 I9589 I959 J1082 J80 J81 J90 J918 J96 K550 K551 
 K558 K559 N17 N19 R00 R01 R060 R0682 R071 R072 R0782 R0789 R079 R092 R55 R570 T820 T821 T822 T823 T82518 T82519 
 T82528 T82529 T82538 T82539 T82598 T82599 T826 T827 T828 T829 Z450 Z950 Z951 Z952 Z953 Z954 Z955 Z95810 Z9861 '

// What the 2026 edition of the planned readmission lists has and table PAA3 does not.
// Read with Is Listed from the planned readmission library, like the lists there.
define "Not Potentially Planned In This Edition":
  ' X2KA X2U9 XNSA XNSB XNSC XNSD XNSE XNSF '

// Tables 1, 2 and 5 of the code workbook.
// codes: icd-10-cm
define "Heart Failure And Cardiomyopathy":
  {
    'I0981', 'I110', 'I130', 'I132', 'I255', 'I420', 'I421', 'I422', 'I425', 'I426', 'I427', 'I428', 'I429', 'I43',
    'I501', 'I5020', 'I5021', 'I5022', 'I5023', 'I5030', 'I5031', 'I5032', 'I5033', 'I5040', 'I5041', 'I5042',
    'I5043', 'I50810', 'I50811', 'I50812', 'I50813', 'I50814', 'I5082', 'I5083', 'I5084', 'I5089', 'I509'
  }

// codes: icd-10-cm
define "Kidney Failure":
  {
    'I120', 'I1311', 'I132', 'N185', 'N186', 'R880', 'Z4901', 'Z4902', 'Z4931', 'Z4932', 'Z9115', 'Z91151', 'Z91158',
    'Z992'
  }

// codes: icd-10-cm
define "Heart Transplant Or Assist Device Diagnoses":
  {
    'T862', 'T8620', 'T8621', 'T8622', 'T8623', 'T8629', 'T86290', 'T86298', 'T863', 'T8630', 'T8631', 'T8632',
    'T8633', 'T8639', 'Z941', 'Z943', 'Z95811'
  }

// codes: icd-10-pcs
define "Transplants And Assist Devices":
  {
    '02HA0QZ', '02HA0RJ', '02HA0RS', '02HA0RZ', '02HA3QZ', '02HA3RJ', '02HA3RS', '02HA3RZ', '02HA4QZ', '02HA4RJ',
    '02HA4RS', '02HA4RZ', '02HW3RZ', '02YA0Z0', '02YA0Z1', '02YA0Z2'
  }

// codes: icd-10-pcs
define "Transplants And Assist Devices That End Time At Risk":
  {
    '02HA0QZ', '02HA0RS', '02HA0RZ', '02HA3QZ', '02HA3RS', '02HA3RZ', '02HA4QZ', '02HA4RS', '02HA4RZ', '02HW3RZ',
    '02YA0Z0', '02YA0Z1', '02YA0Z2'
  }

define "Inotropes":
  ({
    "HCPCS J1250", "HCPCS J1265", "HCPCS J2260", "HCPCS J7514", "HCPCS J9076"
  }) Entry
    return Entry.code

define "Inotropes That End Time At Risk":
  ({
    "HCPCS J1250", "HCPCS J1265", "HCPCS J2260", "HCPCS J7514"
  }) Entry
    return Entry.code

define "Stress Test CPT Codes":
  ({
    "CPT 93015", "CPT 93016", "CPT 93017", "CPT 93018", "CPT 93350", "CPT 93351"
  }) Entry
    return Entry.code

// Visit codes: table 6 of the code workbook.
define "Visit CPT Codes":
  ({
    "CPT 96041", "CPT 96160", "CPT 96161", "CPT 98000", "CPT 98001", "CPT 98002", "CPT 98003", "CPT 98004",
    "CPT 98005", "CPT 98006", "CPT 98007", "CPT 98008", "CPT 98009", "CPT 98010", "CPT 98011", "CPT 98012",
    "CPT 98013", "CPT 98014", "CPT 98015", "CPT 98016", "CPT 99421", "CPT 99422", "CPT 99423", "CPT 99424",
    "CPT 99425", "CPT 99426", "CPT 99427", "CPT 99437", "CPT 99439", "CPT 99441", "CPT 99442", "CPT 99443",
    "CPT 99491", "CPT 99497", "CPT 99498", "CPT 99202", "CPT 99203", "CPT 99204", "CPT 99205", "CPT 99211",
    "CPT 99212", "CPT 99213", "CPT 99214", "CPT 99215", "CPT 99304", "CPT 99305", "CPT 99306", "CPT 99307",
    "CPT 99308", "CPT 99309", "CPT 99310", "CPT 99315", "CPT 99316", "CPT 99341", "CPT 99342", "CPT 99344",
    "CPT 99345", "CPT 99347", "CPT 99348", "CPT 99349", "CPT 99350", "CPT 99487", "CPT 99489", "CPT 99490",
    "CPT 99495", "CPT 99496"
  }) Entry
    return Entry.code

define "Visit HCPCS Codes":
  ({
    "HCPCS G0402", "HCPCS G0438", "HCPCS G0439", "HCPCS G0463", "HCPCS G0506", "HCPCS G0538", "HCPCS G0556",
    "HCPCS G0557", "HCPCS G0558", "HCPCS G2010", "HCPCS G2012", "HCPCS G2064", "HCPCS G2065", "HCPCS G2212",
    "HCPCS G2252"
  }) Entry
    return Entry.code

define "Nursing Facility CPT Codes":
  ({
    "CPT 99304", "CPT 99305", "CPT 99306", "CPT 99307", "CPT 99308", "CPT 99309", "CPT 99310", "CPT 99315",
    "CPT 99316"
  }) Entry
    return Entry.code
