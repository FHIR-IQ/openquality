library MedicareClaims version '0.1.0'

// Hospital stays, transfers and Medicare enrollment, read from claims in the shape of the
// CARIN Blue Button profiles. For outcome measures that CMS computes from Medicare claims.
using FHIR version '4.0.1'

include FHIRHelpers version '4.4.000' called FHIRHelpers

codesystem "ClaimType": 'http://terminology.hl7.org/CodeSystem/claim-type'
codesystem "DiagnosisType": 'http://terminology.hl7.org/CodeSystem/ex-diagnosistype'
codesystem "CoverageClass": 'http://terminology.hl7.org/CodeSystem/coverage-class'
codesystem "C4BBInstitutionalClaimSubType": 'http://hl7.org/fhir/us/carin-bb/CodeSystem/C4BBInstitutionalClaimSubType'
codesystem "C4BBClaimDiagnosisType": 'http://hl7.org/fhir/us/carin-bb/CodeSystem/C4BBClaimDiagnosisType'
codesystem "C4BBSupportingInfoType": 'http://hl7.org/fhir/us/carin-bb/CodeSystem/C4BBSupportingInfoType'
codesystem "PresentOnAdmission": 'https://www.cms.gov/Medicare/Medicare-Fee-for-Service-Payment/HospitalAcqCond/Coding'

code "Institutional claim": 'institutional' from "ClaimType"
code "Professional claim": 'professional' from "ClaimType"
code "Inpatient claim": 'inpatient' from "C4BBInstitutionalClaimSubType"
code "Outpatient claim": 'outpatient' from "C4BBInstitutionalClaimSubType"
code "Admission period": 'admissionperiod' from "C4BBSupportingInfoType"
code "Discharge status": 'discharge-status' from "C4BBSupportingInfoType"
code "Principal diagnosis": 'principal' from "DiagnosisType"
code "Plan class": 'plan' from "CoverageClass"
code "Present on admission": 'Y' from "PresentOnAdmission"
code "Admitting diagnosis": 'admitting' from "DiagnosisType"
code "Patient reason for visit": 'patientreasonforvisit' from "C4BBClaimDiagnosisType"

context Patient

// ---- Claims ----

// "return all" spares the engine from comparing every claim with every other to find duplicates.
// "Acute Care Stays" leaves it out, so a stay that was sent twice counts once.
define "Active Claims":
  [ExplanationOfBenefit] Claim
    where Claim.status = 'active'
      and Claim.use = 'claim'
    return all Claim

define "Inpatient Claims":
  "Active Claims" Claim
    where Claim.type ~ "Institutional claim"
      and Claim.subType ~ "Inpatient claim"
    return all Claim

define "Outpatient Institutional Claims":
  "Active Claims" Claim
    where Claim.type ~ "Institutional claim"
      and Claim.subType ~ "Outpatient claim"
    return all Claim

define "Professional Claims":
  "Active Claims" Claim
    where Claim.type ~ "Professional claim"
    return all Claim

// ---- Stays in a short-term acute care hospital ----

// One claim for each stay. When a hospital bills one stay in parts, the claims share an admission
// date, and the one with the latest discharge date stands for the stay. "Claims Of Stay" has them all.
// A claim that admits and discharges the patient on one day is a stay of its own, so a longer claim
// from the same day is a new admission.
define "Acute Care Stays":
  "Acute Care Claims" Claim
    where not exists (
      "Acute Care Claims" Other
        where Other.id != Claim.id
          and "Same Facility"(Other, Claim)
          and "Admission Date"(Other) = "Admission Date"(Claim)
          and ( ( "Discharge Date"(Other) > "Discharge Date"(Claim) and not "Is Complete One-Day Stay"(Claim) )
            or ( "Discharge Date"(Other) = "Discharge Date"(Claim) and Other.id.value > Claim.id.value ) )
    )

// Discharge status 30 is still a patient, so such a claim is only the first part of a stay.
define function "Is Complete One-Day Stay"(claim FHIR.ExplanationOfBenefit):
  "Admission Date"(claim) = "Discharge Date"(claim)
    and not ('30' in "Discharge Status Codes"(claim))

define "Acute Care Claims":
  "Inpatient Claims" Claim
    where "Is Short-Term Acute Care Hospital"(Claim)
      and "Admission Date"(Claim) is not null
      and "Discharge Date"(Claim) is not null
      and "Discharge Date"(Claim) on or after "Admission Date"(Claim)
      and difference in days between "Admission Date"(Claim) and "Discharge Date"(Claim) <= 365
    return all Claim

// Every claim that bills part of the stay, the one that stands for it included.
define function "Claims Of Stay"(stay FHIR.ExplanationOfBenefit):
  "Acute Care Claims" Claim
    where Claim.id = stay.id
      or ( "Admission Date"(Claim) = "Admission Date"(stay)
        and "Same Facility"(Claim, stay)
        and ( "Discharge Date"(Claim) = "Discharge Date"(stay)
          or ( "Discharge Date"(Claim) < "Discharge Date"(stay) and not "Is Complete One-Day Stay"(Claim) ) ) )
    return all Claim

// The first day the hospital cared for the patient. It can be up to three days before the admission,
// when emergency or observation care is on the same claim. On a later claim of a stay that was billed
// in parts, the first day is only the start of that bill.
define function "First Day Of Care"(stay FHIR.ExplanationOfBenefit):
  Min(
    flatten {
      { "Statement From Date"(stay), "Admission Date"(stay) },
      ("Claims Of Stay"(stay)) Claim return all "Statement From Date"(Claim)
    }
  )

// A later claim need not repeat the procedures of an earlier one. A claim without procedures gives
// null, which is left out.
define function "Procedure Codes Of Stay"(stay FHIR.ExplanationOfBenefit):
  distinct flatten (
    (flatten { { stay }, "Claims Of Stay"(stay) }) Claim
      where exists "Procedure Codes"(Claim)
      return all "Procedure Codes"(Claim)
  )

// The next stay began on the day this one ended or later. After a stay of one day, both can have the
// same admission date, and then the longer one came second.
define function "Is Later Stay"(next FHIR.ExplanationOfBenefit, stay FHIR.ExplanationOfBenefit):
  "Admission Date"(next) on or after "Discharge Date"(stay)
    and ( "Admission Date"(next) after "Admission Date"(stay)
      or "Discharge Date"(next) after "Discharge Date"(stay) )

// The last four digits of the CMS certification number name the kind of facility: 0001 to 0879 is
// a short-term hospital and 1300 to 1399 is a critical access hospital. A letter in the third
// place is a psychiatric or rehabilitation unit, or swing beds, inside one. The first two characters
// are the state code, and the newer state codes begin with a letter, such as A0.
define function "Is Short-Term Acute Care Hospital"(claim FHIR.ExplanationOfBenefit):
  exists (
    ("Certification Numbers"(claim)) Number
      where Matches(Number, '^[0-9A-Z][0-9]{5}$')
        and ( ( Substring(Number, 2) >= '0001' and Substring(Number, 2) <= '0879' )
          or ( Substring(Number, 2) >= '1300' and Substring(Number, 2) <= '1399' ) )
  )

define "Organizations":
  [Organization]

// The number is on the claim itself or on the Organization the claim points to.
define function "Certification Numbers"(claim FHIR.ExplanationOfBenefit):
  ( ({ claim.provider.identifier }) Id
      where Id.system.value = 'http://terminology.hl7.org/NamingSystem/CCN'
      return Id.value.value )
    union flatten (
      "Organizations" Facility
        where EndsWith(claim.provider.reference.value, 'Organization/' + Facility.id.value)
        return Facility.identifier Id
          where Id.system.value = 'http://terminology.hl7.org/NamingSystem/CCN'
          return Id.value.value
    )

define function "Same Facility"(left FHIR.ExplanationOfBenefit, right FHIR.ExplanationOfBenefit):
  exists ( ("Certification Numbers"(left)) intersect ("Certification Numbers"(right)) )

// ---- Transfers ----

// The patient entered a different acute care hospital on the day of discharge or the day after.
// Neither the discharge status nor the diagnosis matters.
define function "Is Transferred Out"(stay FHIR.ExplanationOfBenefit):
  exists (
    "Acute Care Stays" Next
      where "Is Transfer Between"(stay, Next)
  )

// The hospital that received the patient can bill more than one stay, each from the day the one before
// it ended. With the same principal diagnosis they are all part of the transfer.
define function "Is Transferred In"(stay FHIR.ExplanationOfBenefit):
  "Is Transferred In For Condition"(stay, List<FHIR.ExplanationOfBenefit>{ })

// The same, for a measure of one condition that several codes describe. `conditionStays` holds the stays
// for that condition, and two of them belong together whatever their codes are.
define function "Is Transferred In For Condition"(stay FHIR.ExplanationOfBenefit, conditionStays List<FHIR.ExplanationOfBenefit>):
  exists (
    "Acute Care Stays" Part
      where ( Part.id = stay.id
          or ( "Is Earlier Bill"(Part, stay, conditionStays)
            and "Admission Date"(Part) on or after "First Billed Admission Date"(stay, conditionStays) ) )
        and exists ("Acute Care Stays" Previous where "Is Transfer Between"(Previous, Part))
  )

// Goes back bill by bill, from the latest to the earliest, for as long as each one ended on the day the
// next one began. Of two that ended on one day, the shorter came last.
define function "First Billed Admission Date"(stay FHIR.ExplanationOfBenefit, conditionStays List<FHIR.ExplanationOfBenefit>):
  ( "Acute Care Stays" Earlier
      where "Is Earlier Bill"(Earlier, stay, conditionStays)
      return all Tuple {
        entered: "Admission Date"(Earlier),
        left: "Discharge Date"(Earlier),
        position: (difference in days between @1900-01-01 and "Discharge Date"(Earlier)) * 1000
          - (difference in days between "Admission Date"(Earlier) and "Discharge Date"(Earlier))
      }
      sort by position desc
  ) Part
    aggregate Start starting ("Admission Date"(stay)):
      if Part.left = Start then Part.entered else Start

define function "Is Earlier Bill"(earlier FHIR.ExplanationOfBenefit, stay FHIR.ExplanationOfBenefit, conditionStays List<FHIR.ExplanationOfBenefit>):
  earlier.id != stay.id
    and "Same Facility"(earlier, stay)
    and "Is Later Stay"(stay, earlier)
    and ( exists ("Principal Diagnosis Codes"(earlier) intersect "Principal Diagnosis Codes"(stay))
      or ( exists (conditionStays Listed where Listed.id = earlier.id)
        and exists (conditionStays Listed where Listed.id = stay.id) ) )

define function "Is Transfer Between"(earlier FHIR.ExplanationOfBenefit, later FHIR.ExplanationOfBenefit):
  not "Same Facility"(earlier, later)
    and difference in days between "Discharge Date"(earlier) and "Admission Date"(later) between 0 and 1
    // Two hospitals on one single day would otherwise each be a transfer to the other.
    and ( "Admission Date"(later) > "Admission Date"(earlier)
      or "Discharge Date"(later) > "Discharge Date"(earlier)
      or later.id.value > earlier.id.value )

// ---- Reading a claim ----

define function "Statement From Date"(claim FHIR.ExplanationOfBenefit):
  date from claim.billablePeriod."start".value

define function "Claim End Date"(claim FHIR.ExplanationOfBenefit):
  date from Coalesce(claim.billablePeriod."end".value, claim.billablePeriod."start".value)

define function "Admission Date"(claim FHIR.ExplanationOfBenefit):
  date from Coalesce("Admission Period"(claim)."start".value, claim.billablePeriod."start".value)

define function "Discharge Date"(claim FHIR.ExplanationOfBenefit):
  date from Coalesce("Admission Period"(claim)."end".value, claim.billablePeriod."end".value)

define function "Admission Period"(claim FHIR.ExplanationOfBenefit):
  First(claim.supportingInfo Info where Info.category ~ "Admission period").timing as FHIR.Period

// Two characters, such as '01' for home and '20' for died.
define function "Discharge Status Codes"(claim FHIR.ExplanationOfBenefit):
  flatten (
    claim.supportingInfo Info
      where Info.category ~ "Discharge status"
      return Info.code.coding Coding
        where Coding.system.value = 'https://www.nubc.org/CodeSystem/PatDischargeStatus'
        return Coding.code.value
  )

// 30 is still a patient, so that claim does not end the stay.
define function "Was Discharged Alive"(claim FHIR.ExplanationOfBenefit):
  exists "Discharge Status Codes"(claim)
    and not exists (("Discharge Status Codes"(claim)) Status where Status in { '20', '30', '40', '41', '42' })

define function "Left Against Medical Advice"(claim FHIR.ExplanationOfBenefit):
  '07' in "Discharge Status Codes"(claim)

// ICD-10-CM codes without the decimal point, because claims are written both ways.
define function "Principal Diagnosis Codes"(claim FHIR.ExplanationOfBenefit):
  "ICD-10-CM Codes"(
    claim.diagnosis Diagnosis
      where exists (Diagnosis.type Type where Type ~ "Principal diagnosis")
  )

// The diagnosis given at admission and the patient's reason for the visit are separate entries on a
// claim. They are not discharge diagnoses, so they do not count here unless they have another type too.
define function "Secondary Diagnoses"(claim FHIR.ExplanationOfBenefit):
  claim.diagnosis Diagnosis
    where not exists (Diagnosis.type Type where Type ~ "Principal diagnosis")
      and ( not exists Diagnosis.type
        or exists (
          Diagnosis.type Type
            where not (Type ~ "Admitting diagnosis")
              and not (Type ~ "Patient reason for visit")
        ) )

define function "Secondary Diagnosis Codes"(claim FHIR.ExplanationOfBenefit):
  "ICD-10-CM Codes"("Secondary Diagnoses"(claim))

define function "Secondary Diagnosis Codes Present On Admission"(claim FHIR.ExplanationOfBenefit):
  "ICD-10-CM Codes"(
    ("Secondary Diagnoses"(claim)) Diagnosis
      where Diagnosis.onAdmission ~ "Present on admission"
  )

define function "ICD-10-CM Codes"(diagnoses List<FHIR.ExplanationOfBenefit.Diagnosis>):
  distinct flatten (
    diagnoses Diagnosis
      return ((Diagnosis.diagnosis as FHIR.CodeableConcept).coding) Coding
        where Coding.system.value = 'http://hl7.org/fhir/sid/icd-10-cm'
        return "Without Point"(Coding.code.value)
  )

define function "Procedure Codes"(claim FHIR.ExplanationOfBenefit):
  distinct flatten (
    claim.procedure Performed
      return ((Performed.procedure as FHIR.CodeableConcept).coding) Coding
        where Coding.system.value = 'http://www.cms.gov/Medicare/Coding/ICD10'
        return "Without Point"(Coding.code.value)
  )

define function "Without Point"(value String):
  Upper(Combine(Split(value, '.'), ''))

// ---- Death ----

define "Date Of Death":
  Coalesce(
    date from (Patient.deceased as FHIR.dateTime).value,
    Max(
      "Inpatient Claims" Claim
        where exists (("Discharge Status Codes"(Claim)) Status where Status in { '20', '40', '41', '42' })
        return "Discharge Date"(Claim)
    )
  )

// ---- Medicare enrollment ----

define "Coverages":
  [Coverage]

// Blue Button writes one Coverage per part of Medicare and names the part in the plan class.
// A part that has ended is 'cancelled' and still shows what the patient had.
define function "Enrolled Periods"(part String):
  collapse (
    "Coverages" Plan
      where Plan.status in { 'active', 'cancelled' }
        and exists (Plan.class Class where Class.type ~ "Plan class" and Class.value.value = part)
        and Plan.period."start" is not null
      return all Interval[
        date from Plan.period."start".value,
        Coalesce(date from Plan.period."end".value, @9999-12-31)
      ]
  )

// Part C is a Medicare Advantage plan. A patient can move between it and fee-for-service.
define "Fee-For-Service A And B Or Medicare Advantage Periods":
  collapse (
    ( flatten (
        ("Enrolled Periods"('Part A')) PartA
          return ("Enrolled Periods"('Part B')) PartB
            where PartB overlaps PartA
            return PartA intersect PartB
      ) )
      union "Enrolled Periods"('Part C')
  )

define "Fee-For-Service Part A Or Medicare Advantage Periods":
  collapse ( "Enrolled Periods"('Part A') union "Enrolled Periods"('Part C') )

define "Fee-For-Service A And B Periods":
  collapse (
    flatten (
      ("Enrolled Periods"('Part A')) PartA
        return ("Enrolled Periods"('Part B')) PartB
          where PartB overlaps PartA
          return PartA intersect PartB
    )
  )

// Someone in a Medicare Advantage plan keeps Part A and Part B, so those two alone do not show
// fee-for-service coverage.
define function "Was Fee-For-Service Throughout"(window Interval<Date>):
  "Covers"("Fee-For-Service A And B Periods", window)
    and not exists (("Enrolled Periods"('Part C')) PartC where PartC overlaps window)

define function "Covers"(periods List<Interval<Date>>, window Interval<Date>):
  exists (periods Period where Period includes window)

define function "Twelve Months Before"(onDate Date):
  Interval[onDate - 1 year, onDate - 1 day]

// ---- Enrollment around a stay ----

// Part A and Part B, or Medicare Advantage, for the 12 months before admission. During the stay
// Part A or Medicare Advantage is enough.
define function "Was Enrolled Before And During"(stay FHIR.ExplanationOfBenefit):
  "Was Enrolled Before And Between"("Admission Date"(stay), "Discharge Date"(stay))

// The same for an admission that was billed as two stays: from the first admission date to the last
// discharge date.
define function "Was Enrolled Before And Between"(admitted Date, discharged Date):
  "Covers"("Fee-For-Service A And B Or Medicare Advantage Periods", "Twelve Months Before"(admitted))
    and "Covers"("Fee-For-Service Part A Or Medicare Advantage Periods", Interval[admitted, discharged])

// Enrolled for this many days after discharge, or died in that time.
define function "Was Enrolled Or Died After Discharge"(stay FHIR.ExplanationOfBenefit, followUpDays Integer):
  Coalesce(
      (difference in days between "Discharge Date"(stay) and "Date Of Death") between 1 and followUpDays,
      false
    )
    or "Covers"("Fee-For-Service A And B Or Medicare Advantage Periods",
      Interval["Discharge Date"(stay), "Discharge Date"(stay) + System.Quantity { value: ToDecimal(followUpDays), unit: 'days' }])
