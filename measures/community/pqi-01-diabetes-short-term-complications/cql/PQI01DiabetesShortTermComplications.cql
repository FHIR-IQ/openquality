library PQI01DiabetesShortTermComplications version '0.1.0'

// Hospital discharges are read from inpatient claims as ExplanationOfBenefit, in the shape of the
// CARIN Blue Button Inpatient Institutional profile. QI-Core has no profile for that type.
using FHIR version '4.0.1'

include FHIRHelpers version '4.4.000' called FHIRHelpers

codesystem "ICD10CM": 'http://hl7.org/fhir/sid/icd-10-cm'
codesystem "ClaimType": 'http://terminology.hl7.org/CodeSystem/claim-type'
codesystem "DiagnosisType": 'http://terminology.hl7.org/CodeSystem/ex-diagnosistype'
codesystem "C4BBInstitutionalClaimSubType": 'http://hl7.org/fhir/us/carin-bb/CodeSystem/C4BBInstitutionalClaimSubType'
codesystem "C4BBSupportingInfoType": 'http://hl7.org/fhir/us/carin-bb/CodeSystem/C4BBSupportingInfoType'
codesystem "NUBCPointOfOrigin": 'https://www.nubc.org/CodeSystem/PointOfOrigin'
codesystem "NUBCDischargeStatus": 'https://www.nubc.org/CodeSystem/PatDischargeStatus'
codesystem "NUBCTypeOfBill": 'https://www.nubc.org/CodeSystem/TypeOfBill'
codesystem "MSDRG": 'https://www.cms.gov/Medicare/Medicare-Fee-for-Service-Payment/AcuteInpatientPPS/MS-DRG-Classifications-and-Software'

code "Institutional claim": 'institutional' from "ClaimType"
code "Inpatient claim": 'inpatient' from "C4BBInstitutionalClaimSubType"
code "Principal diagnosis": 'principal' from "DiagnosisType"
code "Admitting diagnosis": 'admitting' from "DiagnosisType"
code "Admission period": 'admissionperiod' from "C4BBSupportingInfoType"
code "Point of origin": 'pointoforigin' from "C4BBSupportingInfoType"
code "Discharge status": 'discharge-status' from "C4BBSupportingInfoType"
code "Type of bill": 'typeofbill' from "C4BBSupportingInfoType"
code "Diagnosis related group": 'drg' from "C4BBSupportingInfoType"

code "Still a patient": '30' from "NUBCDischargeStatus"

// Hospital inpatient type of bill, written with or without a leading zero. The last digit says
// what part of the stay the bill covers.
code "0111 Admit through discharge": '0111' from "NUBCTypeOfBill"
code "111 Admit through discharge": '111' from "NUBCTypeOfBill"
code "0114 Interim, last claim": '0114' from "NUBCTypeOfBill"
code "114 Interim, last claim": '114' from "NUBCTypeOfBill"
code "0112 Interim, first claim": '0112' from "NUBCTypeOfBill"
code "112 Interim, first claim": '112' from "NUBCTypeOfBill"
code "0113 Interim, continuing claim": '0113' from "NUBCTypeOfBill"
code "113 Interim, continuing claim": '113' from "NUBCTypeOfBill"
code "0118 Void of a prior claim": '0118' from "NUBCTypeOfBill"
code "118 Void of a prior claim": '118' from "NUBCTypeOfBill"
concept "Bill that ends with the discharge": {
  "0111 Admit through discharge",
  "111 Admit through discharge",
  "0114 Interim, last claim",
  "114 Interim, last claim"
}
concept "Interim bill before discharge or voided bill": {
  "0112 Interim, first claim",
  "112 Interim, first claim",
  "0113 Interim, continuing claim",
  "113 Interim, continuing claim",
  "0118 Void of a prior claim",
  "118 Void of a prior claim"
}

code "Ungroupable DRG": '999' from "MSDRG"

// Appendix A of the specification, for patients who are not newborns.
code "From a different hospital": '4' from "NUBCPointOfOrigin"
code "From a nursing or intermediate care facility": '5' from "NUBCPointOfOrigin"
code "From another health care facility": '6' from "NUBCPointOfOrigin"
code "From a hospice facility": 'F' from "NUBCPointOfOrigin"
concept "Transfer from another institution": {
  "From a different hospital",
  "From a nursing or intermediate care facility",
  "From another health care facility",
  "From a hospice facility"
}

// Code list ACDIASD in the specification.
code "E10.10 Type 1 diabetes mellitus with ketoacidosis without coma": 'E10.10' from "ICD10CM"
code "E10.11 Type 1 diabetes mellitus with ketoacidosis with coma": 'E10.11' from "ICD10CM"
code "E10.641 Type 1 diabetes mellitus with hypoglycemia with coma": 'E10.641' from "ICD10CM"
code "E11.00 Type 2 diabetes mellitus with hyperosmolarity without nonketotic hyperglycemic-hyperosmolar coma (NKHHC)": 'E11.00' from "ICD10CM"
code "E11.01 Type 2 diabetes mellitus with hyperosmolarity with coma": 'E11.01' from "ICD10CM"
code "E11.10 Type 2 diabetes mellitus with ketoacidosis without coma": 'E11.10' from "ICD10CM"
code "E11.11 Type 2 diabetes mellitus with ketoacidosis with coma": 'E11.11' from "ICD10CM"
code "E11.641 Type 2 diabetes mellitus with hypoglycemia with coma": 'E11.641' from "ICD10CM"
code "E13.00 Other specified diabetes mellitus with hyperosmolarity without nonketotic hyperglycemic-hyperosmolar coma (NKHHC)": 'E13.00' from "ICD10CM"
code "E13.01 Other specified diabetes mellitus with hyperosmolarity with coma": 'E13.01' from "ICD10CM"
code "E13.10 Other specified diabetes mellitus with ketoacidosis without coma": 'E13.10' from "ICD10CM"
code "E13.11 Other specified diabetes mellitus with ketoacidosis with coma": 'E13.11' from "ICD10CM"
code "E13.641 Other specified diabetes mellitus with hypoglycemia with coma": 'E13.641' from "ICD10CM"
concept "Diabetes with short-term complications": {
  "E10.10 Type 1 diabetes mellitus with ketoacidosis without coma",
  "E10.11 Type 1 diabetes mellitus with ketoacidosis with coma",
  "E10.641 Type 1 diabetes mellitus with hypoglycemia with coma",
  "E11.00 Type 2 diabetes mellitus with hyperosmolarity without nonketotic hyperglycemic-hyperosmolar coma (NKHHC)",
  "E11.01 Type 2 diabetes mellitus with hyperosmolarity with coma",
  "E11.10 Type 2 diabetes mellitus with ketoacidosis without coma",
  "E11.11 Type 2 diabetes mellitus with ketoacidosis with coma",
  "E11.641 Type 2 diabetes mellitus with hypoglycemia with coma",
  "E13.00 Other specified diabetes mellitus with hyperosmolarity without nonketotic hyperglycemic-hyperosmolar coma (NKHHC)",
  "E13.01 Other specified diabetes mellitus with hyperosmolarity with coma",
  "E13.10 Other specified diabetes mellitus with ketoacidosis without coma",
  "E13.11 Other specified diabetes mellitus with ketoacidosis with coma",
  "E13.641 Other specified diabetes mellitus with hypoglycemia with coma"
}

parameter "Measurement Period" Interval<DateTime>

context Patient

// Each population is a list of claims, one for each hospital discharge.

// The discharges this patient adds to the numerator of the area rate. The denominator is a
// count of people, or of months enrolled, that comes from outside the patient's record.
define "Initial Population":
  "Numerator" except "Numerator Exclusions"

define "Numerator":
  "Hospital Discharges" Discharge
    where AgeInYearsAt("Admission Date"(Discharge)) >= 18
      and "Has Qualifying Principal Diagnosis"(Discharge)

define "Numerator Exclusions":
  "Numerator" Discharge
    where "Is Transfer In"(Discharge)
      or "Has Ungroupable DRG"(Discharge)
      or "Sex Is Missing"

// ---- Hospital discharges ----

define "Hospital Discharges":
  [ExplanationOfBenefit] Claim
    where Claim.status = 'active'
      and Claim.use = 'claim'
      and Claim.outcome = 'complete'
      and Claim.type ~ "Institutional claim"
      and Claim.subType ~ "Inpatient claim"
      and "Is Hospital Bill Or Unstated"(Claim)
      and not "Is Interim Or Voided Bill"(Claim)
      and not exists (Claim.supportingInfo Info where Info.category ~ "Discharge status" and Info.code ~ "Still a patient")
      and "Discharge Date"(Claim) in day of "Measurement Period Dates"

define "Measurement Period Dates":
  Interval[date from start of "Measurement Period", date from end of "Measurement Period"]

define function "Admission Date"(claim FHIR.ExplanationOfBenefit):
  date from Coalesce(
    First(claim.supportingInfo Info where Info.category ~ "Admission period" return (Info.timing as FHIR.Period)."start".value),
    claim.billablePeriod."start".value
  )

// The end of the admission period is the discharge date. An admission period with no end means no
// discharge yet, unless the claim says in another way that the patient left. Only then, or when the
// claim has no admission period at all, does the end of the billing period stand in for it.
define function "Discharge Date"(claim FHIR.ExplanationOfBenefit):
  date from Coalesce(
    First(claim.supportingInfo Info where Info.category ~ "Admission period" return (Info.timing as FHIR.Period)."end".value),
    if "Has Admission Period"(claim) and not "States A Discharge"(claim) then null
      else claim.billablePeriod."end".value
  )

define function "Has Admission Period"(claim FHIR.ExplanationOfBenefit):
  exists (claim.supportingInfo Info where Info.category ~ "Admission period")

// A discharge status other than 30, or a bill that by its type runs through the discharge.
define function "States A Discharge"(claim FHIR.ExplanationOfBenefit):
  exists (
    claim.supportingInfo Info
      where ( Info.category ~ "Discharge status"
              and exists (Info.code.coding Coding
                where Coding.system.value = 'https://www.nubc.org/CodeSystem/PatDischargeStatus'
                  and Coding.code.value != '30') )
        or ( Info.category ~ "Type of bill" and Info.code ~ "Bill that ends with the discharge" )
  )

define function "Is Interim Or Voided Bill"(claim FHIR.ExplanationOfBenefit):
  exists (
    claim.supportingInfo Info
      where Info.category ~ "Type of bill"
        and Info.code ~ "Interim bill before discharge or voided bill"
  )

// Skilled nursing claims are also inpatient institutional claims. Hospital inpatient bills are
// type 11x, written with or without a leading zero. "Is Interim Or Voided Bill" tests the last digit.
define function "Is Hospital Bill Or Unstated"(claim FHIR.ExplanationOfBenefit):
  not exists (
    claim.supportingInfo Info
      where Info.category ~ "Type of bill"
        and exists (
          Info.code.coding Coding
            where Coding.system.value = 'https://www.nubc.org/CodeSystem/TypeOfBill'
              and not StartsWith(Coding.code.value, '011')
              and not StartsWith(Coding.code.value, '11')
        )
  )

// ---- Numerator ----

define function "Has Qualifying Principal Diagnosis"(claim FHIR.ExplanationOfBenefit):
  exists (
    claim.diagnosis Diagnosis
      where exists (Diagnosis.type Type where Type ~ "Principal diagnosis")
        and (Diagnosis.diagnosis as FHIR.CodeableConcept) ~ "Diabetes with short-term complications"
  )

// ---- Numerator exclusions ----

define function "Is Transfer In"(claim FHIR.ExplanationOfBenefit):
  exists (
    claim.supportingInfo Info
      where Info.category ~ "Point of origin"
        and Info.code ~ "Transfer from another institution"
  )

define function "Has Ungroupable DRG"(claim FHIR.ExplanationOfBenefit):
  exists (
    claim.supportingInfo Info
      where Info.category ~ "Diagnosis related group"
        and Info.code ~ "Ungroupable DRG"
  )

define "Sex Is Missing":
  Patient.gender is null
    or not (Patient.gender.value in { 'male', 'female' })
