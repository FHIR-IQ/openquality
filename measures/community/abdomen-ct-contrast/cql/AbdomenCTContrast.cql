library AbdomenCTContrast version '0.1.0'

// Hospital outpatient claims are read as ExplanationOfBenefit, in the shape of the
// CARIN Blue Button Outpatient Institutional profile. QI-Core has no profile for that type.
using FHIR version '4.0.1'

include FHIRHelpers version '4.4.000' called FHIRHelpers

codesystem "ClaimType": 'http://terminology.hl7.org/CodeSystem/claim-type'
codesystem "DiagnosisType": 'http://terminology.hl7.org/CodeSystem/ex-diagnosistype'
codesystem "C4BBInstitutionalClaimSubType": 'http://hl7.org/fhir/us/carin-bb/CodeSystem/C4BBInstitutionalClaimSubType'
codesystem "C4BBClaimDiagnosisType": 'http://hl7.org/fhir/us/carin-bb/CodeSystem/C4BBClaimDiagnosisType'

valueset "Abdomen CT Without Contrast": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113883.3.3157.1'
valueset "Abdomen CT With Contrast": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113883.3.3157.2'
valueset "Abdomen CT Without then With Contrast": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113883.3.3157.21'
valueset "Adrenal Mass": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113883.3.3157.1017'
valueset "Diseases of the Urinary System": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113883.3.3157.1019'
valueset "Hematuria": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113883.3.3157.1020'
valueset "Infections of the Kidney": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113883.3.3157.1021'
valueset "Jaundice": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113883.3.3157.1022'
valueset "Liver Lesion (Mass or Neoplasm)": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113883.3.3157.1023'
valueset "Malignant Neoplasm of Bladder": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113883.3.3157.1024'
valueset "Malignant Neoplasm of the Pancreas": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113883.3.3157.1025'
valueset "Non-Traumatic Aortic Disease": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113883.3.3157.1026'
valueset "Pancreatic Diseases": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113883.3.3157.1027'
valueset "Unspecified Disorder of the Kidney And Ureter": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113883.3.3157.1028'

code "Institutional claim": 'institutional' from "ClaimType"
code "Outpatient claim": 'outpatient' from "C4BBInstitutionalClaimSubType"
code "Admitting diagnosis": 'admitting' from "DiagnosisType"
code "Patient reason for visit": 'patientreasonforvisit' from "C4BBClaimDiagnosisType"

parameter "Measurement Period" Interval<DateTime>

context Patient

// Each population is a list of claims.

define "Initial Population":
  "Hospital Outpatient Claims" Claim
    where exists ( "Abdomen CT Lines"(Claim) )

define "Denominator":
  "Initial Population"

define "Denominator Exclusions":
  "Denominator" Claim
    where exists (
      Claim.diagnosis Diagnosis
        where "Is Principal Or Secondary"(Diagnosis)
          and "Is Excluded Condition"(Diagnosis.diagnosis as FHIR.CodeableConcept)
    )

define "Numerator":
  "Denominator" Claim
    where exists (
      ( "Abdomen CT Lines"(Claim) ) Line
        where Line.productOrService in "Abdomen CT Without then With Contrast"
    )

// Not populations. The specification counts studies, and a claim can carry more than one.
// The second count over the first is the study-level proportion for this patient.
define "Count Of Studies In Denominator After Exclusions":
  Count(
    flatten (
      ( "Denominator" except "Denominator Exclusions" ) Claim
        return all "Abdomen CT Lines"(Claim)
    )
  )

define "Count Of Combined Studies In Numerator After Exclusions":
  Count(
    flatten (
      ( "Denominator" except "Denominator Exclusions" ) Claim
        return all ( "Abdomen CT Lines"(Claim) ) Line
          where Line.productOrService in "Abdomen CT Without then With Contrast"
    )
  )

// ---- Claims ----

define "Hospital Outpatient Claims":
  [ExplanationOfBenefit] Claim
    where Claim.status = 'active'
      and Claim.use = 'claim'
      and Claim.outcome = 'complete'
      and Claim.type ~ "Institutional claim"
      and Claim.subType ~ "Outpatient claim"

define "Measurement Period Dates":
  Interval[date from start of "Measurement Period", date from end of "Measurement Period"]

// ---- Studies ----

define function "Abdomen CT Lines"(claim FHIR.ExplanationOfBenefit):
  claim.item Line
    where ( Line.productOrService in "Abdomen CT Without Contrast"
        or Line.productOrService in "Abdomen CT With Contrast"
        or Line.productOrService in "Abdomen CT Without then With Contrast" )
      and "Study Date"(claim, Line) is not null
      and "Study Date"(claim, Line) in day of "Measurement Period Dates"

// The date on the line. A line with no date takes the first day of its claim.
define function "Study Date"(claim FHIR.ExplanationOfBenefit, line FHIR.ExplanationOfBenefit.Item):
  Coalesce(
    (line.serviced as FHIR.date).value,
    date from (line.serviced as FHIR.Period)."start".value,
    date from claim.billablePeriod."start".value
  )

// ---- Diagnoses ----

// An admitting diagnosis or a reason for visit alone is neither principal nor secondary.
// The same entry counts if it also has another type. A diagnosis with no type counts.
define function "Is Principal Or Secondary"(diagnosis FHIR.ExplanationOfBenefit.Diagnosis):
  not exists ( diagnosis.type )
    or exists (
      diagnosis.type DiagnosisType
        where not ( DiagnosisType ~ "Admitting diagnosis"
          or DiagnosisType ~ "Patient reason for visit" )
    )

define function "Is Excluded Condition"(condition FHIR.CodeableConcept):
  condition in "Adrenal Mass"
    or condition in "Diseases of the Urinary System"
    or condition in "Hematuria"
    or condition in "Infections of the Kidney"
    or condition in "Jaundice"
    or condition in "Liver Lesion (Mass or Neoplasm)"
    or condition in "Malignant Neoplasm of Bladder"
    or condition in "Malignant Neoplasm of the Pancreas"
    or condition in "Non-Traumatic Aortic Disease"
    or condition in "Pancreatic Diseases"
    or condition in "Unspecified Disorder of the Kidney And Ureter"
