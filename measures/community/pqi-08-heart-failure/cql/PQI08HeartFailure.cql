library PQI08HeartFailure version '0.1.0'

// Hospital discharges are read from inpatient claims as ExplanationOfBenefit, in the shape of the
// CARIN Blue Button Inpatient Institutional profile. QI-Core has no profile for that type.
using FHIR version '4.0.1'

include FHIRHelpers version '4.4.000' called FHIRHelpers

codesystem "ICD10CM": 'http://hl7.org/fhir/sid/icd-10-cm'
codesystem "ICD10PCS": 'http://www.cms.gov/Medicare/Coding/ICD10'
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

// Code list MRTCHFD in the specification.
code "I09.81 Rheumatic heart failure": 'I09.81' from "ICD10CM"
code "I11.0 Hypertensive heart disease with heart failure": 'I11.0' from "ICD10CM"
code "I13.0 Hypertensive heart and chronic kidney disease with heart failure and stage 1 through stage 4 chronic kidney disease, or unspecified chronic kidney disease": 'I13.0' from "ICD10CM"
code "I13.2 Hypertensive heart and chronic kidney disease with heart failure and with stage 5 chronic kidney disease, or end stage renal disease": 'I13.2' from "ICD10CM"
code "I50.1 Left ventricular failure, unspecified": 'I50.1' from "ICD10CM"
code "I50.20 Unspecified systolic (congestive) heart failure": 'I50.20' from "ICD10CM"
code "I50.21 Acute systolic (congestive) heart failure": 'I50.21' from "ICD10CM"
code "I50.22 Chronic systolic (congestive) heart failure": 'I50.22' from "ICD10CM"
code "I50.23 Acute on chronic systolic (congestive) heart failure": 'I50.23' from "ICD10CM"
code "I50.30 Unspecified diastolic (congestive) heart failure": 'I50.30' from "ICD10CM"
code "I50.31 Acute diastolic (congestive) heart failure": 'I50.31' from "ICD10CM"
code "I50.32 Chronic diastolic (congestive) heart failure": 'I50.32' from "ICD10CM"
code "I50.33 Acute on chronic diastolic (congestive) heart failure": 'I50.33' from "ICD10CM"
code "I50.40 Unspecified combined systolic (congestive) and diastolic (congestive) heart failure": 'I50.40' from "ICD10CM"
code "I50.41 Acute combined systolic (congestive) and diastolic (congestive) heart failure": 'I50.41' from "ICD10CM"
code "I50.42 Chronic combined systolic (congestive) and diastolic (congestive) heart failure": 'I50.42' from "ICD10CM"
code "I50.43 Acute on chronic combined systolic (congestive) and diastolic (congestive) heart failure": 'I50.43' from "ICD10CM"
code "I50.810 Right heart failure, unspecified": 'I50.810' from "ICD10CM"
code "I50.811 Acute right heart failure": 'I50.811' from "ICD10CM"
code "I50.812 Chronic right heart failure": 'I50.812' from "ICD10CM"
code "I50.813 Acute on chronic right heart failure": 'I50.813' from "ICD10CM"
code "I50.814 Right heart failure due to left heart failure": 'I50.814' from "ICD10CM"
code "I50.82 Biventricular heart failure": 'I50.82' from "ICD10CM"
code "I50.83 High output heart failure": 'I50.83' from "ICD10CM"
code "I50.84 End stage heart failure": 'I50.84' from "ICD10CM"
code "I50.89 Other heart failure": 'I50.89' from "ICD10CM"
code "I50.9 Heart failure, unspecified": 'I50.9' from "ICD10CM"
concept "Heart failure": {
  "I09.81 Rheumatic heart failure",
  "I11.0 Hypertensive heart disease with heart failure",
  "I13.0 Hypertensive heart and chronic kidney disease with heart failure and stage 1 through stage 4 chronic kidney disease, or unspecified chronic kidney disease",
  "I13.2 Hypertensive heart and chronic kidney disease with heart failure and with stage 5 chronic kidney disease, or end stage renal disease",
  "I50.1 Left ventricular failure, unspecified",
  "I50.20 Unspecified systolic (congestive) heart failure",
  "I50.21 Acute systolic (congestive) heart failure",
  "I50.22 Chronic systolic (congestive) heart failure",
  "I50.23 Acute on chronic systolic (congestive) heart failure",
  "I50.30 Unspecified diastolic (congestive) heart failure",
  "I50.31 Acute diastolic (congestive) heart failure",
  "I50.32 Chronic diastolic (congestive) heart failure",
  "I50.33 Acute on chronic diastolic (congestive) heart failure",
  "I50.40 Unspecified combined systolic (congestive) and diastolic (congestive) heart failure",
  "I50.41 Acute combined systolic (congestive) and diastolic (congestive) heart failure",
  "I50.42 Chronic combined systolic (congestive) and diastolic (congestive) heart failure",
  "I50.43 Acute on chronic combined systolic (congestive) and diastolic (congestive) heart failure",
  "I50.810 Right heart failure, unspecified",
  "I50.811 Acute right heart failure",
  "I50.812 Chronic right heart failure",
  "I50.813 Acute on chronic right heart failure",
  "I50.814 Right heart failure due to left heart failure",
  "I50.82 Biventricular heart failure",
  "I50.83 High output heart failure",
  "I50.84 End stage heart failure",
  "I50.89 Other heart failure",
  "I50.9 Heart failure, unspecified"
}

// Code list ACSCARP, Appendix B of the specification.
code "PCS 0210083": '0210083' from "ICD10PCS"
code "PCS 0210088": '0210088' from "ICD10PCS"
code "PCS 0210089": '0210089' from "ICD10PCS"
code "PCS 021008C": '021008C' from "ICD10PCS"
code "PCS 021008F": '021008F' from "ICD10PCS"
code "PCS 021008W": '021008W' from "ICD10PCS"
code "PCS 0210093": '0210093' from "ICD10PCS"
code "PCS 0210098": '0210098' from "ICD10PCS"
code "PCS 0210099": '0210099' from "ICD10PCS"
code "PCS 021009C": '021009C' from "ICD10PCS"
code "PCS 021009F": '021009F' from "ICD10PCS"
code "PCS 021009W": '021009W' from "ICD10PCS"
code "PCS 02100A3": '02100A3' from "ICD10PCS"
code "PCS 02100A8": '02100A8' from "ICD10PCS"
code "PCS 02100A9": '02100A9' from "ICD10PCS"
code "PCS 02100AC": '02100AC' from "ICD10PCS"
code "PCS 02100AF": '02100AF' from "ICD10PCS"
code "PCS 02100AW": '02100AW' from "ICD10PCS"
code "PCS 02100J3": '02100J3' from "ICD10PCS"
code "PCS 02100J8": '02100J8' from "ICD10PCS"
code "PCS 02100J9": '02100J9' from "ICD10PCS"
code "PCS 02100JC": '02100JC' from "ICD10PCS"
code "PCS 02100JF": '02100JF' from "ICD10PCS"
code "PCS 02100JW": '02100JW' from "ICD10PCS"
code "PCS 02100K3": '02100K3' from "ICD10PCS"
code "PCS 02100K8": '02100K8' from "ICD10PCS"
code "PCS 02100K9": '02100K9' from "ICD10PCS"
code "PCS 02100KC": '02100KC' from "ICD10PCS"
code "PCS 02100KF": '02100KF' from "ICD10PCS"
code "PCS 02100KW": '02100KW' from "ICD10PCS"
code "PCS 02100Z3": '02100Z3' from "ICD10PCS"
code "PCS 02100Z8": '02100Z8' from "ICD10PCS"
code "PCS 02100Z9": '02100Z9' from "ICD10PCS"
code "PCS 02100ZC": '02100ZC' from "ICD10PCS"
code "PCS 02100ZF": '02100ZF' from "ICD10PCS"
code "PCS 0210344": '0210344' from "ICD10PCS"
code "PCS 02103D4": '02103D4' from "ICD10PCS"
code "PCS 0210444": '0210444' from "ICD10PCS"
code "PCS 0210483": '0210483' from "ICD10PCS"
code "PCS 0210488": '0210488' from "ICD10PCS"
code "PCS 0210489": '0210489' from "ICD10PCS"
code "PCS 021048C": '021048C' from "ICD10PCS"
code "PCS 021048F": '021048F' from "ICD10PCS"
code "PCS 021048W": '021048W' from "ICD10PCS"
code "PCS 0210493": '0210493' from "ICD10PCS"
code "PCS 0210498": '0210498' from "ICD10PCS"
code "PCS 0210499": '0210499' from "ICD10PCS"
code "PCS 021049C": '021049C' from "ICD10PCS"
code "PCS 021049F": '021049F' from "ICD10PCS"
code "PCS 021049W": '021049W' from "ICD10PCS"
code "PCS 02104A3": '02104A3' from "ICD10PCS"
code "PCS 02104A8": '02104A8' from "ICD10PCS"
code "PCS 02104A9": '02104A9' from "ICD10PCS"
code "PCS 02104AC": '02104AC' from "ICD10PCS"
code "PCS 02104AF": '02104AF' from "ICD10PCS"
code "PCS 02104AW": '02104AW' from "ICD10PCS"
code "PCS 02104D4": '02104D4' from "ICD10PCS"
code "PCS 02104J3": '02104J3' from "ICD10PCS"
code "PCS 02104J8": '02104J8' from "ICD10PCS"
code "PCS 02104J9": '02104J9' from "ICD10PCS"
code "PCS 02104JC": '02104JC' from "ICD10PCS"
code "PCS 02104JF": '02104JF' from "ICD10PCS"
code "PCS 02104JW": '02104JW' from "ICD10PCS"
code "PCS 02104K3": '02104K3' from "ICD10PCS"
code "PCS 02104K8": '02104K8' from "ICD10PCS"
code "PCS 02104K9": '02104K9' from "ICD10PCS"
code "PCS 02104KC": '02104KC' from "ICD10PCS"
code "PCS 02104KF": '02104KF' from "ICD10PCS"
code "PCS 02104KW": '02104KW' from "ICD10PCS"
code "PCS 02104Z3": '02104Z3' from "ICD10PCS"
code "PCS 02104Z8": '02104Z8' from "ICD10PCS"
code "PCS 02104Z9": '02104Z9' from "ICD10PCS"
code "PCS 02104ZC": '02104ZC' from "ICD10PCS"
code "PCS 02104ZF": '02104ZF' from "ICD10PCS"
code "PCS 0211083": '0211083' from "ICD10PCS"
code "PCS 0211088": '0211088' from "ICD10PCS"
code "PCS 0211089": '0211089' from "ICD10PCS"
code "PCS 021108C": '021108C' from "ICD10PCS"
code "PCS 021108F": '021108F' from "ICD10PCS"
code "PCS 021108W": '021108W' from "ICD10PCS"
code "PCS 0211093": '0211093' from "ICD10PCS"
code "PCS 0211098": '0211098' from "ICD10PCS"
code "PCS 0211099": '0211099' from "ICD10PCS"
code "PCS 021109C": '021109C' from "ICD10PCS"
code "PCS 021109F": '021109F' from "ICD10PCS"
code "PCS 021109W": '021109W' from "ICD10PCS"
code "PCS 02110A3": '02110A3' from "ICD10PCS"
code "PCS 02110A8": '02110A8' from "ICD10PCS"
code "PCS 02110A9": '02110A9' from "ICD10PCS"
code "PCS 02110AC": '02110AC' from "ICD10PCS"
code "PCS 02110AF": '02110AF' from "ICD10PCS"
code "PCS 02110AW": '02110AW' from "ICD10PCS"
code "PCS 02110J3": '02110J3' from "ICD10PCS"
code "PCS 02110J8": '02110J8' from "ICD10PCS"
code "PCS 02110J9": '02110J9' from "ICD10PCS"
code "PCS 02110JC": '02110JC' from "ICD10PCS"
code "PCS 02110JF": '02110JF' from "ICD10PCS"
code "PCS 02110JW": '02110JW' from "ICD10PCS"
code "PCS 02110K3": '02110K3' from "ICD10PCS"
code "PCS 02110K8": '02110K8' from "ICD10PCS"
code "PCS 02110K9": '02110K9' from "ICD10PCS"
code "PCS 02110KC": '02110KC' from "ICD10PCS"
code "PCS 02110KF": '02110KF' from "ICD10PCS"
code "PCS 02110KW": '02110KW' from "ICD10PCS"
code "PCS 02110Z3": '02110Z3' from "ICD10PCS"
code "PCS 02110Z8": '02110Z8' from "ICD10PCS"
code "PCS 02110Z9": '02110Z9' from "ICD10PCS"
code "PCS 02110ZC": '02110ZC' from "ICD10PCS"
code "PCS 02110ZF": '02110ZF' from "ICD10PCS"
code "PCS 0211344": '0211344' from "ICD10PCS"
code "PCS 02113D4": '02113D4' from "ICD10PCS"
code "PCS 0211444": '0211444' from "ICD10PCS"
code "PCS 0211483": '0211483' from "ICD10PCS"
code "PCS 0211488": '0211488' from "ICD10PCS"
code "PCS 0211489": '0211489' from "ICD10PCS"
code "PCS 021148C": '021148C' from "ICD10PCS"
code "PCS 021148F": '021148F' from "ICD10PCS"
code "PCS 021148W": '021148W' from "ICD10PCS"
code "PCS 0211493": '0211493' from "ICD10PCS"
code "PCS 0211498": '0211498' from "ICD10PCS"
code "PCS 0211499": '0211499' from "ICD10PCS"
code "PCS 021149C": '021149C' from "ICD10PCS"
code "PCS 021149F": '021149F' from "ICD10PCS"
code "PCS 021149W": '021149W' from "ICD10PCS"
code "PCS 02114A3": '02114A3' from "ICD10PCS"
code "PCS 02114A8": '02114A8' from "ICD10PCS"
code "PCS 02114A9": '02114A9' from "ICD10PCS"
code "PCS 02114AC": '02114AC' from "ICD10PCS"
code "PCS 02114AF": '02114AF' from "ICD10PCS"
code "PCS 02114AW": '02114AW' from "ICD10PCS"
code "PCS 02114D4": '02114D4' from "ICD10PCS"
code "PCS 02114J3": '02114J3' from "ICD10PCS"
code "PCS 02114J8": '02114J8' from "ICD10PCS"
code "PCS 02114J9": '02114J9' from "ICD10PCS"
code "PCS 02114JC": '02114JC' from "ICD10PCS"
code "PCS 02114JF": '02114JF' from "ICD10PCS"
code "PCS 02114JW": '02114JW' from "ICD10PCS"
code "PCS 02114K3": '02114K3' from "ICD10PCS"
code "PCS 02114K8": '02114K8' from "ICD10PCS"
code "PCS 02114K9": '02114K9' from "ICD10PCS"
code "PCS 02114KC": '02114KC' from "ICD10PCS"
code "PCS 02114KF": '02114KF' from "ICD10PCS"
code "PCS 02114KW": '02114KW' from "ICD10PCS"
code "PCS 02114Z3": '02114Z3' from "ICD10PCS"
code "PCS 02114Z8": '02114Z8' from "ICD10PCS"
code "PCS 02114Z9": '02114Z9' from "ICD10PCS"
code "PCS 02114ZC": '02114ZC' from "ICD10PCS"
code "PCS 02114ZF": '02114ZF' from "ICD10PCS"
code "PCS 0212083": '0212083' from "ICD10PCS"
code "PCS 0212088": '0212088' from "ICD10PCS"
code "PCS 0212089": '0212089' from "ICD10PCS"
code "PCS 021208C": '021208C' from "ICD10PCS"
code "PCS 021208F": '021208F' from "ICD10PCS"
code "PCS 021208W": '021208W' from "ICD10PCS"
code "PCS 0212093": '0212093' from "ICD10PCS"
code "PCS 0212098": '0212098' from "ICD10PCS"
code "PCS 0212099": '0212099' from "ICD10PCS"
code "PCS 021209C": '021209C' from "ICD10PCS"
code "PCS 021209F": '021209F' from "ICD10PCS"
code "PCS 021209W": '021209W' from "ICD10PCS"
code "PCS 02120A3": '02120A3' from "ICD10PCS"
code "PCS 02120A8": '02120A8' from "ICD10PCS"
code "PCS 02120A9": '02120A9' from "ICD10PCS"
code "PCS 02120AC": '02120AC' from "ICD10PCS"
code "PCS 02120AF": '02120AF' from "ICD10PCS"
code "PCS 02120AW": '02120AW' from "ICD10PCS"
code "PCS 02120J3": '02120J3' from "ICD10PCS"
code "PCS 02120J8": '02120J8' from "ICD10PCS"
code "PCS 02120J9": '02120J9' from "ICD10PCS"
code "PCS 02120JC": '02120JC' from "ICD10PCS"
code "PCS 02120JF": '02120JF' from "ICD10PCS"
code "PCS 02120JW": '02120JW' from "ICD10PCS"
code "PCS 02120K3": '02120K3' from "ICD10PCS"
code "PCS 02120K8": '02120K8' from "ICD10PCS"
code "PCS 02120K9": '02120K9' from "ICD10PCS"
code "PCS 02120KC": '02120KC' from "ICD10PCS"
code "PCS 02120KF": '02120KF' from "ICD10PCS"
code "PCS 02120KW": '02120KW' from "ICD10PCS"
code "PCS 02120Z3": '02120Z3' from "ICD10PCS"
code "PCS 02120Z8": '02120Z8' from "ICD10PCS"
code "PCS 02120Z9": '02120Z9' from "ICD10PCS"
code "PCS 02120ZC": '02120ZC' from "ICD10PCS"
code "PCS 02120ZF": '02120ZF' from "ICD10PCS"
code "PCS 0212344": '0212344' from "ICD10PCS"
code "PCS 02123D4": '02123D4' from "ICD10PCS"
code "PCS 0212444": '0212444' from "ICD10PCS"
code "PCS 0212483": '0212483' from "ICD10PCS"
code "PCS 0212488": '0212488' from "ICD10PCS"
code "PCS 0212489": '0212489' from "ICD10PCS"
code "PCS 021248C": '021248C' from "ICD10PCS"
code "PCS 021248F": '021248F' from "ICD10PCS"
code "PCS 021248W": '021248W' from "ICD10PCS"
code "PCS 0212493": '0212493' from "ICD10PCS"
code "PCS 0212498": '0212498' from "ICD10PCS"
code "PCS 0212499": '0212499' from "ICD10PCS"
code "PCS 021249C": '021249C' from "ICD10PCS"
code "PCS 021249F": '021249F' from "ICD10PCS"
code "PCS 021249W": '021249W' from "ICD10PCS"
code "PCS 02124A3": '02124A3' from "ICD10PCS"
code "PCS 02124A8": '02124A8' from "ICD10PCS"
code "PCS 02124A9": '02124A9' from "ICD10PCS"
code "PCS 02124AC": '02124AC' from "ICD10PCS"
code "PCS 02124AF": '02124AF' from "ICD10PCS"
code "PCS 02124AW": '02124AW' from "ICD10PCS"
code "PCS 02124D4": '02124D4' from "ICD10PCS"
code "PCS 02124J3": '02124J3' from "ICD10PCS"
code "PCS 02124J8": '02124J8' from "ICD10PCS"
code "PCS 02124J9": '02124J9' from "ICD10PCS"
code "PCS 02124JC": '02124JC' from "ICD10PCS"
code "PCS 02124JF": '02124JF' from "ICD10PCS"
code "PCS 02124JW": '02124JW' from "ICD10PCS"
code "PCS 02124K3": '02124K3' from "ICD10PCS"
code "PCS 02124K8": '02124K8' from "ICD10PCS"
code "PCS 02124K9": '02124K9' from "ICD10PCS"
code "PCS 02124KC": '02124KC' from "ICD10PCS"
code "PCS 02124KF": '02124KF' from "ICD10PCS"
code "PCS 02124KW": '02124KW' from "ICD10PCS"
code "PCS 02124Z3": '02124Z3' from "ICD10PCS"
code "PCS 02124Z8": '02124Z8' from "ICD10PCS"
code "PCS 02124Z9": '02124Z9' from "ICD10PCS"
code "PCS 02124ZC": '02124ZC' from "ICD10PCS"
code "PCS 02124ZF": '02124ZF' from "ICD10PCS"
code "PCS 0213083": '0213083' from "ICD10PCS"
code "PCS 0213088": '0213088' from "ICD10PCS"
code "PCS 0213089": '0213089' from "ICD10PCS"
code "PCS 021308C": '021308C' from "ICD10PCS"
code "PCS 021308F": '021308F' from "ICD10PCS"
code "PCS 021308W": '021308W' from "ICD10PCS"
code "PCS 0213093": '0213093' from "ICD10PCS"
code "PCS 0213098": '0213098' from "ICD10PCS"
code "PCS 0213099": '0213099' from "ICD10PCS"
code "PCS 021309C": '021309C' from "ICD10PCS"
code "PCS 021309F": '021309F' from "ICD10PCS"
code "PCS 021309W": '021309W' from "ICD10PCS"
code "PCS 02130A3": '02130A3' from "ICD10PCS"
code "PCS 02130A8": '02130A8' from "ICD10PCS"
code "PCS 02130A9": '02130A9' from "ICD10PCS"
code "PCS 02130AC": '02130AC' from "ICD10PCS"
code "PCS 02130AF": '02130AF' from "ICD10PCS"
code "PCS 02130AW": '02130AW' from "ICD10PCS"
code "PCS 02130J3": '02130J3' from "ICD10PCS"
code "PCS 02130J8": '02130J8' from "ICD10PCS"
code "PCS 02130J9": '02130J9' from "ICD10PCS"
code "PCS 02130JC": '02130JC' from "ICD10PCS"
code "PCS 02130JF": '02130JF' from "ICD10PCS"
code "PCS 02130JW": '02130JW' from "ICD10PCS"
code "PCS 02130K3": '02130K3' from "ICD10PCS"
code "PCS 02130K8": '02130K8' from "ICD10PCS"
code "PCS 02130K9": '02130K9' from "ICD10PCS"
code "PCS 02130KC": '02130KC' from "ICD10PCS"
code "PCS 02130KF": '02130KF' from "ICD10PCS"
code "PCS 02130KW": '02130KW' from "ICD10PCS"
code "PCS 02130Z3": '02130Z3' from "ICD10PCS"
code "PCS 02130Z8": '02130Z8' from "ICD10PCS"
code "PCS 02130Z9": '02130Z9' from "ICD10PCS"
code "PCS 02130ZC": '02130ZC' from "ICD10PCS"
code "PCS 02130ZF": '02130ZF' from "ICD10PCS"
code "PCS 0213344": '0213344' from "ICD10PCS"
code "PCS 02133D4": '02133D4' from "ICD10PCS"
code "PCS 0213444": '0213444' from "ICD10PCS"
code "PCS 0213483": '0213483' from "ICD10PCS"
code "PCS 0213488": '0213488' from "ICD10PCS"
code "PCS 0213489": '0213489' from "ICD10PCS"
code "PCS 021348C": '021348C' from "ICD10PCS"
code "PCS 021348F": '021348F' from "ICD10PCS"
code "PCS 021348W": '021348W' from "ICD10PCS"
code "PCS 0213493": '0213493' from "ICD10PCS"
code "PCS 0213498": '0213498' from "ICD10PCS"
code "PCS 0213499": '0213499' from "ICD10PCS"
code "PCS 021349C": '021349C' from "ICD10PCS"
code "PCS 021349F": '021349F' from "ICD10PCS"
code "PCS 021349W": '021349W' from "ICD10PCS"
code "PCS 02134A3": '02134A3' from "ICD10PCS"
code "PCS 02134A8": '02134A8' from "ICD10PCS"
code "PCS 02134A9": '02134A9' from "ICD10PCS"
code "PCS 02134AC": '02134AC' from "ICD10PCS"
code "PCS 02134AF": '02134AF' from "ICD10PCS"
code "PCS 02134AW": '02134AW' from "ICD10PCS"
code "PCS 02134D4": '02134D4' from "ICD10PCS"
code "PCS 02134J3": '02134J3' from "ICD10PCS"
code "PCS 02134J8": '02134J8' from "ICD10PCS"
code "PCS 02134J9": '02134J9' from "ICD10PCS"
code "PCS 02134JC": '02134JC' from "ICD10PCS"
code "PCS 02134JF": '02134JF' from "ICD10PCS"
code "PCS 02134JW": '02134JW' from "ICD10PCS"
code "PCS 02134K3": '02134K3' from "ICD10PCS"
code "PCS 02134K8": '02134K8' from "ICD10PCS"
code "PCS 02134K9": '02134K9' from "ICD10PCS"
code "PCS 02134KC": '02134KC' from "ICD10PCS"
code "PCS 02134KF": '02134KF' from "ICD10PCS"
code "PCS 02134KW": '02134KW' from "ICD10PCS"
code "PCS 02134Z3": '02134Z3' from "ICD10PCS"
code "PCS 02134Z8": '02134Z8' from "ICD10PCS"
code "PCS 02134Z9": '02134Z9' from "ICD10PCS"
code "PCS 02134ZC": '02134ZC' from "ICD10PCS"
code "PCS 02134ZF": '02134ZF' from "ICD10PCS"
code "PCS 021608P": '021608P' from "ICD10PCS"
code "PCS 021608Q": '021608Q' from "ICD10PCS"
code "PCS 021608R": '021608R' from "ICD10PCS"
code "PCS 021609P": '021609P' from "ICD10PCS"
code "PCS 021609Q": '021609Q' from "ICD10PCS"
code "PCS 021609R": '021609R' from "ICD10PCS"
code "PCS 02160AP": '02160AP' from "ICD10PCS"
code "PCS 02160AQ": '02160AQ' from "ICD10PCS"
code "PCS 02160AR": '02160AR' from "ICD10PCS"
code "PCS 02160JP": '02160JP' from "ICD10PCS"
code "PCS 02160JQ": '02160JQ' from "ICD10PCS"
code "PCS 02160JR": '02160JR' from "ICD10PCS"
code "PCS 02160KP": '02160KP' from "ICD10PCS"
code "PCS 02160KQ": '02160KQ' from "ICD10PCS"
code "PCS 02160KR": '02160KR' from "ICD10PCS"
code "PCS 02160Z7": '02160Z7' from "ICD10PCS"
code "PCS 02160ZP": '02160ZP' from "ICD10PCS"
code "PCS 02160ZQ": '02160ZQ' from "ICD10PCS"
code "PCS 02160ZR": '02160ZR' from "ICD10PCS"
code "PCS 02163Z7": '02163Z7' from "ICD10PCS"
code "PCS 021648P": '021648P' from "ICD10PCS"
code "PCS 021648Q": '021648Q' from "ICD10PCS"
code "PCS 021648R": '021648R' from "ICD10PCS"
code "PCS 021649P": '021649P' from "ICD10PCS"
code "PCS 021649Q": '021649Q' from "ICD10PCS"
code "PCS 021649R": '021649R' from "ICD10PCS"
code "PCS 02164AP": '02164AP' from "ICD10PCS"
code "PCS 02164AQ": '02164AQ' from "ICD10PCS"
code "PCS 02164AR": '02164AR' from "ICD10PCS"
code "PCS 02164JP": '02164JP' from "ICD10PCS"
code "PCS 02164JQ": '02164JQ' from "ICD10PCS"
code "PCS 02164JR": '02164JR' from "ICD10PCS"
code "PCS 02164KP": '02164KP' from "ICD10PCS"
code "PCS 02164KQ": '02164KQ' from "ICD10PCS"
code "PCS 02164KR": '02164KR' from "ICD10PCS"
code "PCS 02164Z7": '02164Z7' from "ICD10PCS"
code "PCS 02164ZP": '02164ZP' from "ICD10PCS"
code "PCS 02164ZQ": '02164ZQ' from "ICD10PCS"
code "PCS 02164ZR": '02164ZR' from "ICD10PCS"
code "PCS 021708P": '021708P' from "ICD10PCS"
code "PCS 021708Q": '021708Q' from "ICD10PCS"
code "PCS 021708R": '021708R' from "ICD10PCS"
code "PCS 021708S": '021708S' from "ICD10PCS"
code "PCS 021708T": '021708T' from "ICD10PCS"
code "PCS 021708U": '021708U' from "ICD10PCS"
code "PCS 021709P": '021709P' from "ICD10PCS"
code "PCS 021709Q": '021709Q' from "ICD10PCS"
code "PCS 021709R": '021709R' from "ICD10PCS"
code "PCS 021709S": '021709S' from "ICD10PCS"
code "PCS 021709T": '021709T' from "ICD10PCS"
code "PCS 021709U": '021709U' from "ICD10PCS"
code "PCS 02170AP": '02170AP' from "ICD10PCS"
code "PCS 02170AQ": '02170AQ' from "ICD10PCS"
code "PCS 02170AR": '02170AR' from "ICD10PCS"
code "PCS 02170AS": '02170AS' from "ICD10PCS"
code "PCS 02170AT": '02170AT' from "ICD10PCS"
code "PCS 02170AU": '02170AU' from "ICD10PCS"
code "PCS 02170JP": '02170JP' from "ICD10PCS"
code "PCS 02170JQ": '02170JQ' from "ICD10PCS"
code "PCS 02170JR": '02170JR' from "ICD10PCS"
code "PCS 02170JS": '02170JS' from "ICD10PCS"
code "PCS 02170JT": '02170JT' from "ICD10PCS"
code "PCS 02170JU": '02170JU' from "ICD10PCS"
code "PCS 02170KP": '02170KP' from "ICD10PCS"
code "PCS 02170KQ": '02170KQ' from "ICD10PCS"
code "PCS 02170KR": '02170KR' from "ICD10PCS"
code "PCS 02170KS": '02170KS' from "ICD10PCS"
code "PCS 02170KT": '02170KT' from "ICD10PCS"
code "PCS 02170KU": '02170KU' from "ICD10PCS"
code "PCS 02170ZP": '02170ZP' from "ICD10PCS"
code "PCS 02170ZQ": '02170ZQ' from "ICD10PCS"
code "PCS 02170ZR": '02170ZR' from "ICD10PCS"
code "PCS 02170ZS": '02170ZS' from "ICD10PCS"
code "PCS 02170ZT": '02170ZT' from "ICD10PCS"
code "PCS 02170ZU": '02170ZU' from "ICD10PCS"
code "PCS 02173J6": '02173J6' from "ICD10PCS"
code "PCS 021748P": '021748P' from "ICD10PCS"
code "PCS 021748Q": '021748Q' from "ICD10PCS"
code "PCS 021748R": '021748R' from "ICD10PCS"
code "PCS 021748S": '021748S' from "ICD10PCS"
code "PCS 021748T": '021748T' from "ICD10PCS"
code "PCS 021748U": '021748U' from "ICD10PCS"
code "PCS 021749P": '021749P' from "ICD10PCS"
code "PCS 021749Q": '021749Q' from "ICD10PCS"
code "PCS 021749R": '021749R' from "ICD10PCS"
code "PCS 021749S": '021749S' from "ICD10PCS"
code "PCS 021749T": '021749T' from "ICD10PCS"
code "PCS 021749U": '021749U' from "ICD10PCS"
code "PCS 02174AP": '02174AP' from "ICD10PCS"
code "PCS 02174AQ": '02174AQ' from "ICD10PCS"
code "PCS 02174AR": '02174AR' from "ICD10PCS"
code "PCS 02174AS": '02174AS' from "ICD10PCS"
code "PCS 02174AT": '02174AT' from "ICD10PCS"
code "PCS 02174AU": '02174AU' from "ICD10PCS"
code "PCS 02174JP": '02174JP' from "ICD10PCS"
code "PCS 02174JQ": '02174JQ' from "ICD10PCS"
code "PCS 02174JR": '02174JR' from "ICD10PCS"
code "PCS 02174JS": '02174JS' from "ICD10PCS"
code "PCS 02174JT": '02174JT' from "ICD10PCS"
code "PCS 02174JU": '02174JU' from "ICD10PCS"
code "PCS 02174KP": '02174KP' from "ICD10PCS"
code "PCS 02174KQ": '02174KQ' from "ICD10PCS"
code "PCS 02174KR": '02174KR' from "ICD10PCS"
code "PCS 02174KS": '02174KS' from "ICD10PCS"
code "PCS 02174KT": '02174KT' from "ICD10PCS"
code "PCS 02174KU": '02174KU' from "ICD10PCS"
code "PCS 02174ZP": '02174ZP' from "ICD10PCS"
code "PCS 02174ZQ": '02174ZQ' from "ICD10PCS"
code "PCS 02174ZR": '02174ZR' from "ICD10PCS"
code "PCS 02174ZS": '02174ZS' from "ICD10PCS"
code "PCS 02174ZT": '02174ZT' from "ICD10PCS"
code "PCS 02174ZU": '02174ZU' from "ICD10PCS"
code "PCS 021K08P": '021K08P' from "ICD10PCS"
code "PCS 021K08Q": '021K08Q' from "ICD10PCS"
code "PCS 021K08R": '021K08R' from "ICD10PCS"
code "PCS 021K09P": '021K09P' from "ICD10PCS"
code "PCS 021K09Q": '021K09Q' from "ICD10PCS"
code "PCS 021K09R": '021K09R' from "ICD10PCS"
code "PCS 021K0AP": '021K0AP' from "ICD10PCS"
code "PCS 021K0AQ": '021K0AQ' from "ICD10PCS"
code "PCS 021K0AR": '021K0AR' from "ICD10PCS"
code "PCS 021K0JP": '021K0JP' from "ICD10PCS"
code "PCS 021K0JQ": '021K0JQ' from "ICD10PCS"
code "PCS 021K0JR": '021K0JR' from "ICD10PCS"
code "PCS 021K0KP": '021K0KP' from "ICD10PCS"
code "PCS 021K0KQ": '021K0KQ' from "ICD10PCS"
code "PCS 021K0KR": '021K0KR' from "ICD10PCS"
code "PCS 021K0Z5": '021K0Z5' from "ICD10PCS"
code "PCS 021K0Z8": '021K0Z8' from "ICD10PCS"
code "PCS 021K0Z9": '021K0Z9' from "ICD10PCS"
code "PCS 021K0ZC": '021K0ZC' from "ICD10PCS"
code "PCS 021K0ZF": '021K0ZF' from "ICD10PCS"
code "PCS 021K0ZP": '021K0ZP' from "ICD10PCS"
code "PCS 021K0ZQ": '021K0ZQ' from "ICD10PCS"
code "PCS 021K0ZR": '021K0ZR' from "ICD10PCS"
code "PCS 021K0ZW": '021K0ZW' from "ICD10PCS"
code "PCS 021K48P": '021K48P' from "ICD10PCS"
code "PCS 021K48Q": '021K48Q' from "ICD10PCS"
code "PCS 021K48R": '021K48R' from "ICD10PCS"
code "PCS 021K49P": '021K49P' from "ICD10PCS"
code "PCS 021K49Q": '021K49Q' from "ICD10PCS"
code "PCS 021K49R": '021K49R' from "ICD10PCS"
code "PCS 021K4AP": '021K4AP' from "ICD10PCS"
code "PCS 021K4AQ": '021K4AQ' from "ICD10PCS"
code "PCS 021K4AR": '021K4AR' from "ICD10PCS"
code "PCS 021K4JP": '021K4JP' from "ICD10PCS"
code "PCS 021K4JQ": '021K4JQ' from "ICD10PCS"
code "PCS 021K4JR": '021K4JR' from "ICD10PCS"
code "PCS 021K4KP": '021K4KP' from "ICD10PCS"
code "PCS 021K4KQ": '021K4KQ' from "ICD10PCS"
code "PCS 021K4KR": '021K4KR' from "ICD10PCS"
code "PCS 021K4Z5": '021K4Z5' from "ICD10PCS"
code "PCS 021K4Z8": '021K4Z8' from "ICD10PCS"
code "PCS 021K4Z9": '021K4Z9' from "ICD10PCS"
code "PCS 021K4ZC": '021K4ZC' from "ICD10PCS"
code "PCS 021K4ZF": '021K4ZF' from "ICD10PCS"
code "PCS 021K4ZP": '021K4ZP' from "ICD10PCS"
code "PCS 021K4ZQ": '021K4ZQ' from "ICD10PCS"
code "PCS 021K4ZR": '021K4ZR' from "ICD10PCS"
code "PCS 021K4ZW": '021K4ZW' from "ICD10PCS"
code "PCS 021L08P": '021L08P' from "ICD10PCS"
code "PCS 021L08Q": '021L08Q' from "ICD10PCS"
code "PCS 021L08R": '021L08R' from "ICD10PCS"
code "PCS 021L09P": '021L09P' from "ICD10PCS"
code "PCS 021L09Q": '021L09Q' from "ICD10PCS"
code "PCS 021L09R": '021L09R' from "ICD10PCS"
code "PCS 021L0AP": '021L0AP' from "ICD10PCS"
code "PCS 021L0AQ": '021L0AQ' from "ICD10PCS"
code "PCS 021L0AR": '021L0AR' from "ICD10PCS"
code "PCS 021L0JP": '021L0JP' from "ICD10PCS"
code "PCS 021L0JQ": '021L0JQ' from "ICD10PCS"
code "PCS 021L0JR": '021L0JR' from "ICD10PCS"
code "PCS 021L0KP": '021L0KP' from "ICD10PCS"
code "PCS 021L0KQ": '021L0KQ' from "ICD10PCS"
code "PCS 021L0KR": '021L0KR' from "ICD10PCS"
code "PCS 021L0Z5": '021L0Z5' from "ICD10PCS"
code "PCS 021L0Z8": '021L0Z8' from "ICD10PCS"
code "PCS 021L0Z9": '021L0Z9' from "ICD10PCS"
code "PCS 021L0ZC": '021L0ZC' from "ICD10PCS"
code "PCS 021L0ZF": '021L0ZF' from "ICD10PCS"
code "PCS 021L0ZP": '021L0ZP' from "ICD10PCS"
code "PCS 021L0ZQ": '021L0ZQ' from "ICD10PCS"
code "PCS 021L0ZR": '021L0ZR' from "ICD10PCS"
code "PCS 021L0ZW": '021L0ZW' from "ICD10PCS"
code "PCS 021L48P": '021L48P' from "ICD10PCS"
code "PCS 021L48Q": '021L48Q' from "ICD10PCS"
code "PCS 021L48R": '021L48R' from "ICD10PCS"
code "PCS 021L49P": '021L49P' from "ICD10PCS"
code "PCS 021L49Q": '021L49Q' from "ICD10PCS"
code "PCS 021L49R": '021L49R' from "ICD10PCS"
code "PCS 021L4AP": '021L4AP' from "ICD10PCS"
code "PCS 021L4AQ": '021L4AQ' from "ICD10PCS"
code "PCS 021L4AR": '021L4AR' from "ICD10PCS"
code "PCS 021L4JP": '021L4JP' from "ICD10PCS"
code "PCS 021L4JQ": '021L4JQ' from "ICD10PCS"
code "PCS 021L4JR": '021L4JR' from "ICD10PCS"
code "PCS 021L4KP": '021L4KP' from "ICD10PCS"
code "PCS 021L4KQ": '021L4KQ' from "ICD10PCS"
code "PCS 021L4KR": '021L4KR' from "ICD10PCS"
code "PCS 021L4Z5": '021L4Z5' from "ICD10PCS"
code "PCS 021L4Z8": '021L4Z8' from "ICD10PCS"
code "PCS 021L4Z9": '021L4Z9' from "ICD10PCS"
code "PCS 021L4ZC": '021L4ZC' from "ICD10PCS"
code "PCS 021L4ZF": '021L4ZF' from "ICD10PCS"
code "PCS 021L4ZP": '021L4ZP' from "ICD10PCS"
code "PCS 021L4ZQ": '021L4ZQ' from "ICD10PCS"
code "PCS 021L4ZR": '021L4ZR' from "ICD10PCS"
code "PCS 021L4ZW": '021L4ZW' from "ICD10PCS"
code "PCS 024F07J": '024F07J' from "ICD10PCS"
code "PCS 024F08J": '024F08J' from "ICD10PCS"
code "PCS 024F0JJ": '024F0JJ' from "ICD10PCS"
code "PCS 024F0KJ": '024F0KJ' from "ICD10PCS"
code "PCS 024G072": '024G072' from "ICD10PCS"
code "PCS 024G082": '024G082' from "ICD10PCS"
code "PCS 024G0J2": '024G0J2' from "ICD10PCS"
code "PCS 024G0K2": '024G0K2' from "ICD10PCS"
code "PCS 024J072": '024J072' from "ICD10PCS"
code "PCS 024J082": '024J082' from "ICD10PCS"
code "PCS 024J0J2": '024J0J2' from "ICD10PCS"
code "PCS 024J0K2": '024J0K2' from "ICD10PCS"
code "PCS 02540ZZ": '02540ZZ' from "ICD10PCS"
code "PCS 02543ZZ": '02543ZZ' from "ICD10PCS"
code "PCS 02544ZZ": '02544ZZ' from "ICD10PCS"
code "PCS 02550ZZ": '02550ZZ' from "ICD10PCS"
code "PCS 02553ZZ": '02553ZZ' from "ICD10PCS"
code "PCS 02554ZZ": '02554ZZ' from "ICD10PCS"
code "PCS 02560ZZ": '02560ZZ' from "ICD10PCS"
code "PCS 02563ZZ": '02563ZZ' from "ICD10PCS"
code "PCS 02564ZZ": '02564ZZ' from "ICD10PCS"
code "PCS 02570ZK": '02570ZK' from "ICD10PCS"
code "PCS 02570ZZ": '02570ZZ' from "ICD10PCS"
code "PCS 02573ZK": '02573ZK' from "ICD10PCS"
code "PCS 02573ZZ": '02573ZZ' from "ICD10PCS"
code "PCS 02574ZK": '02574ZK' from "ICD10PCS"
code "PCS 02574ZZ": '02574ZZ' from "ICD10PCS"
code "PCS 02580ZZ": '02580ZZ' from "ICD10PCS"
code "PCS 02583ZF": '02583ZF' from "ICD10PCS"
code "PCS 02583ZZ": '02583ZZ' from "ICD10PCS"
code "PCS 02584ZZ": '02584ZZ' from "ICD10PCS"
code "PCS 02590ZZ": '02590ZZ' from "ICD10PCS"
code "PCS 02593ZZ": '02593ZZ' from "ICD10PCS"
code "PCS 02594ZZ": '02594ZZ' from "ICD10PCS"
code "PCS 025D0ZZ": '025D0ZZ' from "ICD10PCS"
code "PCS 025D3ZZ": '025D3ZZ' from "ICD10PCS"
code "PCS 025D4ZZ": '025D4ZZ' from "ICD10PCS"
code "PCS 025F0ZZ": '025F0ZZ' from "ICD10PCS"
code "PCS 025F3ZZ": '025F3ZZ' from "ICD10PCS"
code "PCS 025F4ZZ": '025F4ZZ' from "ICD10PCS"
code "PCS 025G0ZZ": '025G0ZZ' from "ICD10PCS"
code "PCS 025G3ZZ": '025G3ZZ' from "ICD10PCS"
code "PCS 025G4ZZ": '025G4ZZ' from "ICD10PCS"
code "PCS 025H0ZZ": '025H0ZZ' from "ICD10PCS"
code "PCS 025H3ZZ": '025H3ZZ' from "ICD10PCS"
code "PCS 025H4ZZ": '025H4ZZ' from "ICD10PCS"
code "PCS 025J0ZZ": '025J0ZZ' from "ICD10PCS"
code "PCS 025J3ZZ": '025J3ZZ' from "ICD10PCS"
code "PCS 025J4ZZ": '025J4ZZ' from "ICD10PCS"
code "PCS 025K0ZZ": '025K0ZZ' from "ICD10PCS"
code "PCS 025K3ZZ": '025K3ZZ' from "ICD10PCS"
code "PCS 025K4ZZ": '025K4ZZ' from "ICD10PCS"
code "PCS 025L0ZZ": '025L0ZZ' from "ICD10PCS"
code "PCS 025L3ZZ": '025L3ZZ' from "ICD10PCS"
code "PCS 025L4ZZ": '025L4ZZ' from "ICD10PCS"
code "PCS 025M0ZZ": '025M0ZZ' from "ICD10PCS"
code "PCS 025M3ZZ": '025M3ZZ' from "ICD10PCS"
code "PCS 025M4ZZ": '025M4ZZ' from "ICD10PCS"
code "PCS 025N0ZZ": '025N0ZZ' from "ICD10PCS"
code "PCS 025N3ZZ": '025N3ZZ' from "ICD10PCS"
code "PCS 025N4ZZ": '025N4ZZ' from "ICD10PCS"
code "PCS 0270046": '0270046' from "ICD10PCS"
code "PCS 027004Z": '027004Z' from "ICD10PCS"
code "PCS 0270056": '0270056' from "ICD10PCS"
code "PCS 027005Z": '027005Z' from "ICD10PCS"
code "PCS 0270066": '0270066' from "ICD10PCS"
code "PCS 027006Z": '027006Z' from "ICD10PCS"
code "PCS 0270076": '0270076' from "ICD10PCS"
code "PCS 027007Z": '027007Z' from "ICD10PCS"
code "PCS 02700D6": '02700D6' from "ICD10PCS"
code "PCS 02700DZ": '02700DZ' from "ICD10PCS"
code "PCS 02700E6": '02700E6' from "ICD10PCS"
code "PCS 02700EZ": '02700EZ' from "ICD10PCS"
code "PCS 02700F6": '02700F6' from "ICD10PCS"
code "PCS 02700FZ": '02700FZ' from "ICD10PCS"
code "PCS 02700G6": '02700G6' from "ICD10PCS"
code "PCS 02700GZ": '02700GZ' from "ICD10PCS"
code "PCS 02700T6": '02700T6' from "ICD10PCS"
code "PCS 02700TZ": '02700TZ' from "ICD10PCS"
code "PCS 02700Z6": '02700Z6' from "ICD10PCS"
code "PCS 02700ZZ": '02700ZZ' from "ICD10PCS"
code "PCS 0270346": '0270346' from "ICD10PCS"
code "PCS 027034Z": '027034Z' from "ICD10PCS"
code "PCS 0270356": '0270356' from "ICD10PCS"
code "PCS 027035Z": '027035Z' from "ICD10PCS"
code "PCS 0270366": '0270366' from "ICD10PCS"
code "PCS 027036Z": '027036Z' from "ICD10PCS"
code "PCS 0270376": '0270376' from "ICD10PCS"
code "PCS 027037Z": '027037Z' from "ICD10PCS"
code "PCS 02703D6": '02703D6' from "ICD10PCS"
code "PCS 02703DZ": '02703DZ' from "ICD10PCS"
code "PCS 02703E6": '02703E6' from "ICD10PCS"
code "PCS 02703EZ": '02703EZ' from "ICD10PCS"
code "PCS 02703F6": '02703F6' from "ICD10PCS"
code "PCS 02703FZ": '02703FZ' from "ICD10PCS"
code "PCS 02703G6": '02703G6' from "ICD10PCS"
code "PCS 02703GZ": '02703GZ' from "ICD10PCS"
code "PCS 02703T6": '02703T6' from "ICD10PCS"
code "PCS 02703TZ": '02703TZ' from "ICD10PCS"
code "PCS 02703Z6": '02703Z6' from "ICD10PCS"
code "PCS 02703ZZ": '02703ZZ' from "ICD10PCS"
code "PCS 0270446": '0270446' from "ICD10PCS"
code "PCS 027044Z": '027044Z' from "ICD10PCS"
code "PCS 0270456": '0270456' from "ICD10PCS"
code "PCS 027045Z": '027045Z' from "ICD10PCS"
code "PCS 0270466": '0270466' from "ICD10PCS"
code "PCS 027046Z": '027046Z' from "ICD10PCS"
code "PCS 0270476": '0270476' from "ICD10PCS"
code "PCS 027047Z": '027047Z' from "ICD10PCS"
code "PCS 02704D6": '02704D6' from "ICD10PCS"
code "PCS 02704DZ": '02704DZ' from "ICD10PCS"
code "PCS 02704E6": '02704E6' from "ICD10PCS"
code "PCS 02704EZ": '02704EZ' from "ICD10PCS"
code "PCS 02704F6": '02704F6' from "ICD10PCS"
code "PCS 02704FZ": '02704FZ' from "ICD10PCS"
code "PCS 02704G6": '02704G6' from "ICD10PCS"
code "PCS 02704GZ": '02704GZ' from "ICD10PCS"
code "PCS 02704T6": '02704T6' from "ICD10PCS"
code "PCS 02704TZ": '02704TZ' from "ICD10PCS"
code "PCS 02704Z6": '02704Z6' from "ICD10PCS"
code "PCS 02704ZZ": '02704ZZ' from "ICD10PCS"
code "PCS 0271046": '0271046' from "ICD10PCS"
code "PCS 027104Z": '027104Z' from "ICD10PCS"
code "PCS 0271056": '0271056' from "ICD10PCS"
code "PCS 027105Z": '027105Z' from "ICD10PCS"
code "PCS 0271066": '0271066' from "ICD10PCS"
code "PCS 027106Z": '027106Z' from "ICD10PCS"
code "PCS 0271076": '0271076' from "ICD10PCS"
code "PCS 027107Z": '027107Z' from "ICD10PCS"
code "PCS 02710D6": '02710D6' from "ICD10PCS"
code "PCS 02710DZ": '02710DZ' from "ICD10PCS"
code "PCS 02710E6": '02710E6' from "ICD10PCS"
code "PCS 02710EZ": '02710EZ' from "ICD10PCS"
code "PCS 02710F6": '02710F6' from "ICD10PCS"
code "PCS 02710FZ": '02710FZ' from "ICD10PCS"
code "PCS 02710G6": '02710G6' from "ICD10PCS"
code "PCS 02710GZ": '02710GZ' from "ICD10PCS"
code "PCS 02710T6": '02710T6' from "ICD10PCS"
code "PCS 02710TZ": '02710TZ' from "ICD10PCS"
code "PCS 02710Z6": '02710Z6' from "ICD10PCS"
code "PCS 02710ZZ": '02710ZZ' from "ICD10PCS"
code "PCS 0271346": '0271346' from "ICD10PCS"
code "PCS 027134Z": '027134Z' from "ICD10PCS"
code "PCS 0271356": '0271356' from "ICD10PCS"
code "PCS 027135Z": '027135Z' from "ICD10PCS"
code "PCS 0271366": '0271366' from "ICD10PCS"
code "PCS 027136Z": '027136Z' from "ICD10PCS"
code "PCS 0271376": '0271376' from "ICD10PCS"
code "PCS 027137Z": '027137Z' from "ICD10PCS"
code "PCS 02713D6": '02713D6' from "ICD10PCS"
code "PCS 02713DZ": '02713DZ' from "ICD10PCS"
code "PCS 02713E6": '02713E6' from "ICD10PCS"
code "PCS 02713EZ": '02713EZ' from "ICD10PCS"
code "PCS 02713F6": '02713F6' from "ICD10PCS"
code "PCS 02713FZ": '02713FZ' from "ICD10PCS"
code "PCS 02713G6": '02713G6' from "ICD10PCS"
code "PCS 02713GZ": '02713GZ' from "ICD10PCS"
code "PCS 02713T6": '02713T6' from "ICD10PCS"
code "PCS 02713TZ": '02713TZ' from "ICD10PCS"
code "PCS 02713Z6": '02713Z6' from "ICD10PCS"
code "PCS 02713ZZ": '02713ZZ' from "ICD10PCS"
code "PCS 0271446": '0271446' from "ICD10PCS"
code "PCS 027144Z": '027144Z' from "ICD10PCS"
code "PCS 0271456": '0271456' from "ICD10PCS"
code "PCS 027145Z": '027145Z' from "ICD10PCS"
code "PCS 0271466": '0271466' from "ICD10PCS"
code "PCS 027146Z": '027146Z' from "ICD10PCS"
code "PCS 0271476": '0271476' from "ICD10PCS"
code "PCS 027147Z": '027147Z' from "ICD10PCS"
code "PCS 02714D6": '02714D6' from "ICD10PCS"
code "PCS 02714DZ": '02714DZ' from "ICD10PCS"
code "PCS 02714E6": '02714E6' from "ICD10PCS"
code "PCS 02714EZ": '02714EZ' from "ICD10PCS"
code "PCS 02714F6": '02714F6' from "ICD10PCS"
code "PCS 02714FZ": '02714FZ' from "ICD10PCS"
code "PCS 02714G6": '02714G6' from "ICD10PCS"
code "PCS 02714GZ": '02714GZ' from "ICD10PCS"
code "PCS 02714T6": '02714T6' from "ICD10PCS"
code "PCS 02714TZ": '02714TZ' from "ICD10PCS"
code "PCS 02714Z6": '02714Z6' from "ICD10PCS"
code "PCS 02714ZZ": '02714ZZ' from "ICD10PCS"
code "PCS 0272046": '0272046' from "ICD10PCS"
code "PCS 027204Z": '027204Z' from "ICD10PCS"
code "PCS 0272056": '0272056' from "ICD10PCS"
code "PCS 027205Z": '027205Z' from "ICD10PCS"
code "PCS 0272066": '0272066' from "ICD10PCS"
code "PCS 027206Z": '027206Z' from "ICD10PCS"
code "PCS 0272076": '0272076' from "ICD10PCS"
code "PCS 027207Z": '027207Z' from "ICD10PCS"
code "PCS 02720D6": '02720D6' from "ICD10PCS"
code "PCS 02720DZ": '02720DZ' from "ICD10PCS"
code "PCS 02720E6": '02720E6' from "ICD10PCS"
code "PCS 02720EZ": '02720EZ' from "ICD10PCS"
code "PCS 02720F6": '02720F6' from "ICD10PCS"
code "PCS 02720FZ": '02720FZ' from "ICD10PCS"
code "PCS 02720G6": '02720G6' from "ICD10PCS"
code "PCS 02720GZ": '02720GZ' from "ICD10PCS"
code "PCS 02720T6": '02720T6' from "ICD10PCS"
code "PCS 02720TZ": '02720TZ' from "ICD10PCS"
code "PCS 02720Z6": '02720Z6' from "ICD10PCS"
code "PCS 02720ZZ": '02720ZZ' from "ICD10PCS"
code "PCS 0272346": '0272346' from "ICD10PCS"
code "PCS 027234Z": '027234Z' from "ICD10PCS"
code "PCS 0272356": '0272356' from "ICD10PCS"
code "PCS 027235Z": '027235Z' from "ICD10PCS"
code "PCS 0272366": '0272366' from "ICD10PCS"
code "PCS 027236Z": '027236Z' from "ICD10PCS"
code "PCS 0272376": '0272376' from "ICD10PCS"
code "PCS 027237Z": '027237Z' from "ICD10PCS"
code "PCS 02723D6": '02723D6' from "ICD10PCS"
code "PCS 02723DZ": '02723DZ' from "ICD10PCS"
code "PCS 02723E6": '02723E6' from "ICD10PCS"
code "PCS 02723EZ": '02723EZ' from "ICD10PCS"
code "PCS 02723F6": '02723F6' from "ICD10PCS"
code "PCS 02723FZ": '02723FZ' from "ICD10PCS"
code "PCS 02723G6": '02723G6' from "ICD10PCS"
code "PCS 02723GZ": '02723GZ' from "ICD10PCS"
code "PCS 02723T6": '02723T6' from "ICD10PCS"
code "PCS 02723TZ": '02723TZ' from "ICD10PCS"
code "PCS 02723Z6": '02723Z6' from "ICD10PCS"
code "PCS 02723ZZ": '02723ZZ' from "ICD10PCS"
code "PCS 0272446": '0272446' from "ICD10PCS"
code "PCS 027244Z": '027244Z' from "ICD10PCS"
code "PCS 0272456": '0272456' from "ICD10PCS"
code "PCS 027245Z": '027245Z' from "ICD10PCS"
code "PCS 0272466": '0272466' from "ICD10PCS"
code "PCS 027246Z": '027246Z' from "ICD10PCS"
code "PCS 0272476": '0272476' from "ICD10PCS"
code "PCS 027247Z": '027247Z' from "ICD10PCS"
code "PCS 02724D6": '02724D6' from "ICD10PCS"
code "PCS 02724DZ": '02724DZ' from "ICD10PCS"
code "PCS 02724E6": '02724E6' from "ICD10PCS"
code "PCS 02724EZ": '02724EZ' from "ICD10PCS"
code "PCS 02724F6": '02724F6' from "ICD10PCS"
code "PCS 02724FZ": '02724FZ' from "ICD10PCS"
code "PCS 02724G6": '02724G6' from "ICD10PCS"
code "PCS 02724GZ": '02724GZ' from "ICD10PCS"
code "PCS 02724T6": '02724T6' from "ICD10PCS"
code "PCS 02724TZ": '02724TZ' from "ICD10PCS"
code "PCS 02724Z6": '02724Z6' from "ICD10PCS"
code "PCS 02724ZZ": '02724ZZ' from "ICD10PCS"
code "PCS 0273046": '0273046' from "ICD10PCS"
code "PCS 027304Z": '027304Z' from "ICD10PCS"
code "PCS 0273056": '0273056' from "ICD10PCS"
code "PCS 027305Z": '027305Z' from "ICD10PCS"
code "PCS 0273066": '0273066' from "ICD10PCS"
code "PCS 027306Z": '027306Z' from "ICD10PCS"
code "PCS 0273076": '0273076' from "ICD10PCS"
code "PCS 027307Z": '027307Z' from "ICD10PCS"
code "PCS 02730D6": '02730D6' from "ICD10PCS"
code "PCS 02730DZ": '02730DZ' from "ICD10PCS"
code "PCS 02730E6": '02730E6' from "ICD10PCS"
code "PCS 02730EZ": '02730EZ' from "ICD10PCS"
code "PCS 02730F6": '02730F6' from "ICD10PCS"
code "PCS 02730FZ": '02730FZ' from "ICD10PCS"
code "PCS 02730G6": '02730G6' from "ICD10PCS"
code "PCS 02730GZ": '02730GZ' from "ICD10PCS"
code "PCS 02730T6": '02730T6' from "ICD10PCS"
code "PCS 02730TZ": '02730TZ' from "ICD10PCS"
code "PCS 02730Z6": '02730Z6' from "ICD10PCS"
code "PCS 02730ZZ": '02730ZZ' from "ICD10PCS"
code "PCS 0273346": '0273346' from "ICD10PCS"
code "PCS 027334Z": '027334Z' from "ICD10PCS"
code "PCS 0273356": '0273356' from "ICD10PCS"
code "PCS 027335Z": '027335Z' from "ICD10PCS"
code "PCS 0273366": '0273366' from "ICD10PCS"
code "PCS 027336Z": '027336Z' from "ICD10PCS"
code "PCS 0273376": '0273376' from "ICD10PCS"
code "PCS 027337Z": '027337Z' from "ICD10PCS"
code "PCS 02733D6": '02733D6' from "ICD10PCS"
code "PCS 02733DZ": '02733DZ' from "ICD10PCS"
code "PCS 02733E6": '02733E6' from "ICD10PCS"
code "PCS 02733EZ": '02733EZ' from "ICD10PCS"
code "PCS 02733F6": '02733F6' from "ICD10PCS"
code "PCS 02733FZ": '02733FZ' from "ICD10PCS"
code "PCS 02733G6": '02733G6' from "ICD10PCS"
code "PCS 02733GZ": '02733GZ' from "ICD10PCS"
code "PCS 02733T6": '02733T6' from "ICD10PCS"
code "PCS 02733TZ": '02733TZ' from "ICD10PCS"
code "PCS 02733Z6": '02733Z6' from "ICD10PCS"
code "PCS 02733ZZ": '02733ZZ' from "ICD10PCS"
code "PCS 0273446": '0273446' from "ICD10PCS"
code "PCS 027344Z": '027344Z' from "ICD10PCS"
code "PCS 0273456": '0273456' from "ICD10PCS"
code "PCS 027345Z": '027345Z' from "ICD10PCS"
code "PCS 0273466": '0273466' from "ICD10PCS"
code "PCS 027346Z": '027346Z' from "ICD10PCS"
code "PCS 0273476": '0273476' from "ICD10PCS"
code "PCS 027347Z": '027347Z' from "ICD10PCS"
code "PCS 02734D6": '02734D6' from "ICD10PCS"
code "PCS 02734DZ": '02734DZ' from "ICD10PCS"
code "PCS 02734E6": '02734E6' from "ICD10PCS"
code "PCS 02734EZ": '02734EZ' from "ICD10PCS"
code "PCS 02734F6": '02734F6' from "ICD10PCS"
code "PCS 02734FZ": '02734FZ' from "ICD10PCS"
code "PCS 02734G6": '02734G6' from "ICD10PCS"
code "PCS 02734GZ": '02734GZ' from "ICD10PCS"
code "PCS 02734T6": '02734T6' from "ICD10PCS"
code "PCS 02734TZ": '02734TZ' from "ICD10PCS"
code "PCS 02734Z6": '02734Z6' from "ICD10PCS"
code "PCS 02734ZZ": '02734ZZ' from "ICD10PCS"
code "PCS 027F04Z": '027F04Z' from "ICD10PCS"
code "PCS 027F0DZ": '027F0DZ' from "ICD10PCS"
code "PCS 027F0ZZ": '027F0ZZ' from "ICD10PCS"
code "PCS 027F34Z": '027F34Z' from "ICD10PCS"
code "PCS 027F3DZ": '027F3DZ' from "ICD10PCS"
code "PCS 027F3ZZ": '027F3ZZ' from "ICD10PCS"
code "PCS 027F44Z": '027F44Z' from "ICD10PCS"
code "PCS 027F4DZ": '027F4DZ' from "ICD10PCS"
code "PCS 027F4ZZ": '027F4ZZ' from "ICD10PCS"
code "PCS 027G04Z": '027G04Z' from "ICD10PCS"
code "PCS 027G0DZ": '027G0DZ' from "ICD10PCS"
code "PCS 027G0ZZ": '027G0ZZ' from "ICD10PCS"
code "PCS 027G34Z": '027G34Z' from "ICD10PCS"
code "PCS 027G3DZ": '027G3DZ' from "ICD10PCS"
code "PCS 027G3ZZ": '027G3ZZ' from "ICD10PCS"
code "PCS 027G44Z": '027G44Z' from "ICD10PCS"
code "PCS 027G4DZ": '027G4DZ' from "ICD10PCS"
code "PCS 027G4ZZ": '027G4ZZ' from "ICD10PCS"
code "PCS 027H04Z": '027H04Z' from "ICD10PCS"
code "PCS 027H0DZ": '027H0DZ' from "ICD10PCS"
code "PCS 027H0ZZ": '027H0ZZ' from "ICD10PCS"
code "PCS 027H34Z": '027H34Z' from "ICD10PCS"
code "PCS 027H3DZ": '027H3DZ' from "ICD10PCS"
code "PCS 027H3ZZ": '027H3ZZ' from "ICD10PCS"
code "PCS 027H44Z": '027H44Z' from "ICD10PCS"
code "PCS 027H4DZ": '027H4DZ' from "ICD10PCS"
code "PCS 027H4ZZ": '027H4ZZ' from "ICD10PCS"
code "PCS 027J04Z": '027J04Z' from "ICD10PCS"
code "PCS 027J0DZ": '027J0DZ' from "ICD10PCS"
code "PCS 027J0ZZ": '027J0ZZ' from "ICD10PCS"
code "PCS 027J34Z": '027J34Z' from "ICD10PCS"
code "PCS 027J3DZ": '027J3DZ' from "ICD10PCS"
code "PCS 027J3ZZ": '027J3ZZ' from "ICD10PCS"
code "PCS 027J44Z": '027J44Z' from "ICD10PCS"
code "PCS 027J4DZ": '027J4DZ' from "ICD10PCS"
code "PCS 027J4ZZ": '027J4ZZ' from "ICD10PCS"
code "PCS 027K04Z": '027K04Z' from "ICD10PCS"
code "PCS 027K0DZ": '027K0DZ' from "ICD10PCS"
code "PCS 027K0ZZ": '027K0ZZ' from "ICD10PCS"
code "PCS 027K34Z": '027K34Z' from "ICD10PCS"
code "PCS 027K3DZ": '027K3DZ' from "ICD10PCS"
code "PCS 027K3ZZ": '027K3ZZ' from "ICD10PCS"
code "PCS 027K44Z": '027K44Z' from "ICD10PCS"
code "PCS 027K4DZ": '027K4DZ' from "ICD10PCS"
code "PCS 027K4ZZ": '027K4ZZ' from "ICD10PCS"
code "PCS 027L04Z": '027L04Z' from "ICD10PCS"
code "PCS 027L0DZ": '027L0DZ' from "ICD10PCS"
code "PCS 027L0ZZ": '027L0ZZ' from "ICD10PCS"
code "PCS 027L34Z": '027L34Z' from "ICD10PCS"
code "PCS 027L3DZ": '027L3DZ' from "ICD10PCS"
code "PCS 027L3ZZ": '027L3ZZ' from "ICD10PCS"
code "PCS 027L44Z": '027L44Z' from "ICD10PCS"
code "PCS 027L4DZ": '027L4DZ' from "ICD10PCS"
code "PCS 027L4ZZ": '027L4ZZ' from "ICD10PCS"
code "PCS 027P04Z": '027P04Z' from "ICD10PCS"
code "PCS 027P0DZ": '027P0DZ' from "ICD10PCS"
code "PCS 027P0ZZ": '027P0ZZ' from "ICD10PCS"
code "PCS 027P34Z": '027P34Z' from "ICD10PCS"
code "PCS 027P3DZ": '027P3DZ' from "ICD10PCS"
code "PCS 027P3ZZ": '027P3ZZ' from "ICD10PCS"
code "PCS 027P44Z": '027P44Z' from "ICD10PCS"
code "PCS 027P4DZ": '027P4DZ' from "ICD10PCS"
code "PCS 027P4ZZ": '027P4ZZ' from "ICD10PCS"
code "PCS 027Q04Z": '027Q04Z' from "ICD10PCS"
code "PCS 027Q0DZ": '027Q0DZ' from "ICD10PCS"
code "PCS 027Q0ZZ": '027Q0ZZ' from "ICD10PCS"
code "PCS 027Q34Z": '027Q34Z' from "ICD10PCS"
code "PCS 027Q3DZ": '027Q3DZ' from "ICD10PCS"
code "PCS 027Q3ZZ": '027Q3ZZ' from "ICD10PCS"
code "PCS 027Q44Z": '027Q44Z' from "ICD10PCS"
code "PCS 027Q4DZ": '027Q4DZ' from "ICD10PCS"
code "PCS 027Q4ZZ": '027Q4ZZ' from "ICD10PCS"
code "PCS 027R04Z": '027R04Z' from "ICD10PCS"
code "PCS 027R0DZ": '027R0DZ' from "ICD10PCS"
code "PCS 027R0ZZ": '027R0ZZ' from "ICD10PCS"
code "PCS 027R34Z": '027R34Z' from "ICD10PCS"
code "PCS 027R3DZ": '027R3DZ' from "ICD10PCS"
code "PCS 027R3ZZ": '027R3ZZ' from "ICD10PCS"
code "PCS 027R44Z": '027R44Z' from "ICD10PCS"
code "PCS 027R4DZ": '027R4DZ' from "ICD10PCS"
code "PCS 027R4ZZ": '027R4ZZ' from "ICD10PCS"
code "PCS 02880ZZ": '02880ZZ' from "ICD10PCS"
code "PCS 02883ZZ": '02883ZZ' from "ICD10PCS"
code "PCS 02884ZZ": '02884ZZ' from "ICD10PCS"
code "PCS 02890ZZ": '02890ZZ' from "ICD10PCS"
code "PCS 02893ZZ": '02893ZZ' from "ICD10PCS"
code "PCS 02894ZZ": '02894ZZ' from "ICD10PCS"
code "PCS 028D0ZZ": '028D0ZZ' from "ICD10PCS"
code "PCS 028D3ZZ": '028D3ZZ' from "ICD10PCS"
code "PCS 028D4ZZ": '028D4ZZ' from "ICD10PCS"
code "PCS 02B40ZZ": '02B40ZZ' from "ICD10PCS"
code "PCS 02B43ZZ": '02B43ZZ' from "ICD10PCS"
code "PCS 02B44ZZ": '02B44ZZ' from "ICD10PCS"
code "PCS 02B50ZZ": '02B50ZZ' from "ICD10PCS"
code "PCS 02B53ZZ": '02B53ZZ' from "ICD10PCS"
code "PCS 02B54ZZ": '02B54ZZ' from "ICD10PCS"
code "PCS 02B60ZZ": '02B60ZZ' from "ICD10PCS"
code "PCS 02B63ZZ": '02B63ZZ' from "ICD10PCS"
code "PCS 02B64ZZ": '02B64ZZ' from "ICD10PCS"
code "PCS 02B70ZK": '02B70ZK' from "ICD10PCS"
code "PCS 02B70ZZ": '02B70ZZ' from "ICD10PCS"
code "PCS 02B73ZK": '02B73ZK' from "ICD10PCS"
code "PCS 02B73ZZ": '02B73ZZ' from "ICD10PCS"
code "PCS 02B74ZK": '02B74ZK' from "ICD10PCS"
code "PCS 02B74ZZ": '02B74ZZ' from "ICD10PCS"
code "PCS 02B80ZZ": '02B80ZZ' from "ICD10PCS"
code "PCS 02B83ZZ": '02B83ZZ' from "ICD10PCS"
code "PCS 02B84ZZ": '02B84ZZ' from "ICD10PCS"
code "PCS 02B90ZZ": '02B90ZZ' from "ICD10PCS"
code "PCS 02B93ZZ": '02B93ZZ' from "ICD10PCS"
code "PCS 02B94ZZ": '02B94ZZ' from "ICD10PCS"
code "PCS 02BD0ZZ": '02BD0ZZ' from "ICD10PCS"
code "PCS 02BD3ZZ": '02BD3ZZ' from "ICD10PCS"
code "PCS 02BD4ZZ": '02BD4ZZ' from "ICD10PCS"
code "PCS 02BF0ZZ": '02BF0ZZ' from "ICD10PCS"
code "PCS 02BF3ZZ": '02BF3ZZ' from "ICD10PCS"
code "PCS 02BF4ZZ": '02BF4ZZ' from "ICD10PCS"
code "PCS 02BG0ZZ": '02BG0ZZ' from "ICD10PCS"
code "PCS 02BG3ZZ": '02BG3ZZ' from "ICD10PCS"
code "PCS 02BG4ZZ": '02BG4ZZ' from "ICD10PCS"
code "PCS 02BH0ZZ": '02BH0ZZ' from "ICD10PCS"
code "PCS 02BH3ZZ": '02BH3ZZ' from "ICD10PCS"
code "PCS 02BH4ZZ": '02BH4ZZ' from "ICD10PCS"
code "PCS 02BJ0ZZ": '02BJ0ZZ' from "ICD10PCS"
code "PCS 02BJ3ZZ": '02BJ3ZZ' from "ICD10PCS"
code "PCS 02BJ4ZZ": '02BJ4ZZ' from "ICD10PCS"
code "PCS 02BK0ZZ": '02BK0ZZ' from "ICD10PCS"
code "PCS 02BK3ZZ": '02BK3ZZ' from "ICD10PCS"
code "PCS 02BK4ZZ": '02BK4ZZ' from "ICD10PCS"
code "PCS 02BL0ZZ": '02BL0ZZ' from "ICD10PCS"
code "PCS 02BL3ZZ": '02BL3ZZ' from "ICD10PCS"
code "PCS 02BL4ZZ": '02BL4ZZ' from "ICD10PCS"
code "PCS 02BM0ZZ": '02BM0ZZ' from "ICD10PCS"
code "PCS 02BM3ZZ": '02BM3ZZ' from "ICD10PCS"
code "PCS 02BM4ZZ": '02BM4ZZ' from "ICD10PCS"
code "PCS 02BN0ZZ": '02BN0ZZ' from "ICD10PCS"
code "PCS 02BN3ZZ": '02BN3ZZ' from "ICD10PCS"
code "PCS 02BN4ZZ": '02BN4ZZ' from "ICD10PCS"
code "PCS 02C00Z6": '02C00Z6' from "ICD10PCS"
code "PCS 02C00ZZ": '02C00ZZ' from "ICD10PCS"
code "PCS 02C03Z6": '02C03Z6' from "ICD10PCS"
code "PCS 02C03Z7": '02C03Z7' from "ICD10PCS"
code "PCS 02C03ZZ": '02C03ZZ' from "ICD10PCS"
code "PCS 02C04Z6": '02C04Z6' from "ICD10PCS"
code "PCS 02C04ZZ": '02C04ZZ' from "ICD10PCS"
code "PCS 02C10Z6": '02C10Z6' from "ICD10PCS"
code "PCS 02C10ZZ": '02C10ZZ' from "ICD10PCS"
code "PCS 02C13Z6": '02C13Z6' from "ICD10PCS"
code "PCS 02C13Z7": '02C13Z7' from "ICD10PCS"
code "PCS 02C13ZZ": '02C13ZZ' from "ICD10PCS"
code "PCS 02C14Z6": '02C14Z6' from "ICD10PCS"
code "PCS 02C14ZZ": '02C14ZZ' from "ICD10PCS"
code "PCS 02C20Z6": '02C20Z6' from "ICD10PCS"
code "PCS 02C20ZZ": '02C20ZZ' from "ICD10PCS"
code "PCS 02C23Z6": '02C23Z6' from "ICD10PCS"
code "PCS 02C23Z7": '02C23Z7' from "ICD10PCS"
code "PCS 02C23ZZ": '02C23ZZ' from "ICD10PCS"
code "PCS 02C24Z6": '02C24Z6' from "ICD10PCS"
code "PCS 02C24ZZ": '02C24ZZ' from "ICD10PCS"
code "PCS 02C30Z6": '02C30Z6' from "ICD10PCS"
code "PCS 02C30ZZ": '02C30ZZ' from "ICD10PCS"
code "PCS 02C33Z6": '02C33Z6' from "ICD10PCS"
code "PCS 02C33Z7": '02C33Z7' from "ICD10PCS"
code "PCS 02C33ZZ": '02C33ZZ' from "ICD10PCS"
code "PCS 02C34Z6": '02C34Z6' from "ICD10PCS"
code "PCS 02C34ZZ": '02C34ZZ' from "ICD10PCS"
code "PCS 02C40ZZ": '02C40ZZ' from "ICD10PCS"
code "PCS 02C43ZZ": '02C43ZZ' from "ICD10PCS"
code "PCS 02C44ZZ": '02C44ZZ' from "ICD10PCS"
code "PCS 02C50ZZ": '02C50ZZ' from "ICD10PCS"
code "PCS 02C53ZZ": '02C53ZZ' from "ICD10PCS"
code "PCS 02C54ZZ": '02C54ZZ' from "ICD10PCS"
code "PCS 02C60ZZ": '02C60ZZ' from "ICD10PCS"
code "PCS 02C63ZZ": '02C63ZZ' from "ICD10PCS"
code "PCS 02C64ZZ": '02C64ZZ' from "ICD10PCS"
code "PCS 02C70ZZ": '02C70ZZ' from "ICD10PCS"
code "PCS 02C73ZZ": '02C73ZZ' from "ICD10PCS"
code "PCS 02C74ZZ": '02C74ZZ' from "ICD10PCS"
code "PCS 02C80ZZ": '02C80ZZ' from "ICD10PCS"
code "PCS 02C83ZZ": '02C83ZZ' from "ICD10PCS"
code "PCS 02C84ZZ": '02C84ZZ' from "ICD10PCS"
code "PCS 02C90ZZ": '02C90ZZ' from "ICD10PCS"
code "PCS 02C93ZZ": '02C93ZZ' from "ICD10PCS"
code "PCS 02C94ZZ": '02C94ZZ' from "ICD10PCS"
code "PCS 02CD0ZZ": '02CD0ZZ' from "ICD10PCS"
code "PCS 02CD3ZZ": '02CD3ZZ' from "ICD10PCS"
code "PCS 02CD4ZZ": '02CD4ZZ' from "ICD10PCS"
code "PCS 02CF0ZZ": '02CF0ZZ' from "ICD10PCS"
code "PCS 02CF3ZZ": '02CF3ZZ' from "ICD10PCS"
code "PCS 02CF4ZZ": '02CF4ZZ' from "ICD10PCS"
code "PCS 02CG0ZZ": '02CG0ZZ' from "ICD10PCS"
code "PCS 02CG3ZZ": '02CG3ZZ' from "ICD10PCS"
code "PCS 02CG4ZZ": '02CG4ZZ' from "ICD10PCS"
code "PCS 02CH0ZZ": '02CH0ZZ' from "ICD10PCS"
code "PCS 02CH3ZZ": '02CH3ZZ' from "ICD10PCS"
code "PCS 02CH4ZZ": '02CH4ZZ' from "ICD10PCS"
code "PCS 02CJ0ZZ": '02CJ0ZZ' from "ICD10PCS"
code "PCS 02CJ3ZZ": '02CJ3ZZ' from "ICD10PCS"
code "PCS 02CJ4ZZ": '02CJ4ZZ' from "ICD10PCS"
code "PCS 02CK0ZZ": '02CK0ZZ' from "ICD10PCS"
code "PCS 02CK3ZZ": '02CK3ZZ' from "ICD10PCS"
code "PCS 02CK4ZZ": '02CK4ZZ' from "ICD10PCS"
code "PCS 02CL0ZZ": '02CL0ZZ' from "ICD10PCS"
code "PCS 02CL3ZZ": '02CL3ZZ' from "ICD10PCS"
code "PCS 02CL4ZZ": '02CL4ZZ' from "ICD10PCS"
code "PCS 02CM0ZZ": '02CM0ZZ' from "ICD10PCS"
code "PCS 02CM3ZZ": '02CM3ZZ' from "ICD10PCS"
code "PCS 02CM4ZZ": '02CM4ZZ' from "ICD10PCS"
code "PCS 02CN0ZZ": '02CN0ZZ' from "ICD10PCS"
code "PCS 02CN3ZZ": '02CN3ZZ' from "ICD10PCS"
code "PCS 02CN4ZZ": '02CN4ZZ' from "ICD10PCS"
code "PCS 02CP0ZZ": '02CP0ZZ' from "ICD10PCS"
code "PCS 02CP3ZZ": '02CP3ZZ' from "ICD10PCS"
code "PCS 02CP4ZZ": '02CP4ZZ' from "ICD10PCS"
code "PCS 02CQ0ZZ": '02CQ0ZZ' from "ICD10PCS"
code "PCS 02CQ3ZZ": '02CQ3ZZ' from "ICD10PCS"
code "PCS 02CQ4ZZ": '02CQ4ZZ' from "ICD10PCS"
code "PCS 02CR0ZZ": '02CR0ZZ' from "ICD10PCS"
code "PCS 02CR3ZZ": '02CR3ZZ' from "ICD10PCS"
code "PCS 02CR4ZZ": '02CR4ZZ' from "ICD10PCS"
code "PCS 02F03ZZ": '02F03ZZ' from "ICD10PCS"
code "PCS 02F13ZZ": '02F13ZZ' from "ICD10PCS"
code "PCS 02F23ZZ": '02F23ZZ' from "ICD10PCS"
code "PCS 02F33ZZ": '02F33ZZ' from "ICD10PCS"
code "PCS 02FN0ZZ": '02FN0ZZ' from "ICD10PCS"
code "PCS 02FN3ZZ": '02FN3ZZ' from "ICD10PCS"
code "PCS 02FN4ZZ": '02FN4ZZ' from "ICD10PCS"
code "PCS 02FNXZZ": '02FNXZZ' from "ICD10PCS"
code "PCS 02FP3Z0": '02FP3Z0' from "ICD10PCS"
code "PCS 02FP3ZZ": '02FP3ZZ' from "ICD10PCS"
code "PCS 02FQ3Z0": '02FQ3Z0' from "ICD10PCS"
code "PCS 02FQ3ZZ": '02FQ3ZZ' from "ICD10PCS"
code "PCS 02FR3Z0": '02FR3Z0' from "ICD10PCS"
code "PCS 02FR3ZZ": '02FR3ZZ' from "ICD10PCS"
code "PCS 02H00DZ": '02H00DZ' from "ICD10PCS"
code "PCS 02H00YZ": '02H00YZ' from "ICD10PCS"
code "PCS 02H03DZ": '02H03DZ' from "ICD10PCS"
code "PCS 02H03YZ": '02H03YZ' from "ICD10PCS"
code "PCS 02H04DZ": '02H04DZ' from "ICD10PCS"
code "PCS 02H04YZ": '02H04YZ' from "ICD10PCS"
code "PCS 02H10DZ": '02H10DZ' from "ICD10PCS"
code "PCS 02H10YZ": '02H10YZ' from "ICD10PCS"
code "PCS 02H13DZ": '02H13DZ' from "ICD10PCS"
code "PCS 02H13YZ": '02H13YZ' from "ICD10PCS"
code "PCS 02H14DZ": '02H14DZ' from "ICD10PCS"
code "PCS 02H14YZ": '02H14YZ' from "ICD10PCS"
code "PCS 02H20DZ": '02H20DZ' from "ICD10PCS"
code "PCS 02H20YZ": '02H20YZ' from "ICD10PCS"
code "PCS 02H23DZ": '02H23DZ' from "ICD10PCS"
code "PCS 02H23YZ": '02H23YZ' from "ICD10PCS"
code "PCS 02H24DZ": '02H24DZ' from "ICD10PCS"
code "PCS 02H24YZ": '02H24YZ' from "ICD10PCS"
code "PCS 02H30DZ": '02H30DZ' from "ICD10PCS"
code "PCS 02H30YZ": '02H30YZ' from "ICD10PCS"
code "PCS 02H33DZ": '02H33DZ' from "ICD10PCS"
code "PCS 02H33YZ": '02H33YZ' from "ICD10PCS"
code "PCS 02H34DZ": '02H34DZ' from "ICD10PCS"
code "PCS 02H34YZ": '02H34YZ' from "ICD10PCS"
code "PCS 02H40JZ": '02H40JZ' from "ICD10PCS"
code "PCS 02H40KZ": '02H40KZ' from "ICD10PCS"
code "PCS 02H40MZ": '02H40MZ' from "ICD10PCS"
code "PCS 02H40NZ": '02H40NZ' from "ICD10PCS"
code "PCS 02H43JZ": '02H43JZ' from "ICD10PCS"
code "PCS 02H43KZ": '02H43KZ' from "ICD10PCS"
code "PCS 02H43MZ": '02H43MZ' from "ICD10PCS"
code "PCS 02H43NZ": '02H43NZ' from "ICD10PCS"
code "PCS 02H44JZ": '02H44JZ' from "ICD10PCS"
code "PCS 02H44KZ": '02H44KZ' from "ICD10PCS"
code "PCS 02H44MZ": '02H44MZ' from "ICD10PCS"
code "PCS 02H44NZ": '02H44NZ' from "ICD10PCS"
code "PCS 02H60JZ": '02H60JZ' from "ICD10PCS"
code "PCS 02H60KZ": '02H60KZ' from "ICD10PCS"
code "PCS 02H60MZ": '02H60MZ' from "ICD10PCS"
code "PCS 02H60NZ": '02H60NZ' from "ICD10PCS"
code "PCS 02H63JZ": '02H63JZ' from "ICD10PCS"
code "PCS 02H63KZ": '02H63KZ' from "ICD10PCS"
code "PCS 02H63MZ": '02H63MZ' from "ICD10PCS"
code "PCS 02H63NZ": '02H63NZ' from "ICD10PCS"
code "PCS 02H64JZ": '02H64JZ' from "ICD10PCS"
code "PCS 02H64KZ": '02H64KZ' from "ICD10PCS"
code "PCS 02H64MZ": '02H64MZ' from "ICD10PCS"
code "PCS 02H64NZ": '02H64NZ' from "ICD10PCS"
code "PCS 02H70JZ": '02H70JZ' from "ICD10PCS"
code "PCS 02H70KZ": '02H70KZ' from "ICD10PCS"
code "PCS 02H70MZ": '02H70MZ' from "ICD10PCS"
code "PCS 02H70NZ": '02H70NZ' from "ICD10PCS"
code "PCS 02H73JZ": '02H73JZ' from "ICD10PCS"
code "PCS 02H73KZ": '02H73KZ' from "ICD10PCS"
code "PCS 02H73MZ": '02H73MZ' from "ICD10PCS"
code "PCS 02H73NZ": '02H73NZ' from "ICD10PCS"
code "PCS 02H74JZ": '02H74JZ' from "ICD10PCS"
code "PCS 02H74KZ": '02H74KZ' from "ICD10PCS"
code "PCS 02H74MZ": '02H74MZ' from "ICD10PCS"
code "PCS 02H74NZ": '02H74NZ' from "ICD10PCS"
code "PCS 02HA0QZ": '02HA0QZ' from "ICD10PCS"
code "PCS 02HA0RJ": '02HA0RJ' from "ICD10PCS"
code "PCS 02HA0RS": '02HA0RS' from "ICD10PCS"
code "PCS 02HA0RZ": '02HA0RZ' from "ICD10PCS"
code "PCS 02HA3QZ": '02HA3QZ' from "ICD10PCS"
code "PCS 02HA3RJ": '02HA3RJ' from "ICD10PCS"
code "PCS 02HA3RS": '02HA3RS' from "ICD10PCS"
code "PCS 02HA3RZ": '02HA3RZ' from "ICD10PCS"
code "PCS 02HA4QZ": '02HA4QZ' from "ICD10PCS"
code "PCS 02HA4RJ": '02HA4RJ' from "ICD10PCS"
code "PCS 02HA4RS": '02HA4RS' from "ICD10PCS"
code "PCS 02HA4RZ": '02HA4RZ' from "ICD10PCS"
code "PCS 02HK0JZ": '02HK0JZ' from "ICD10PCS"
code "PCS 02HK0KZ": '02HK0KZ' from "ICD10PCS"
code "PCS 02HK0MZ": '02HK0MZ' from "ICD10PCS"
code "PCS 02HK0NZ": '02HK0NZ' from "ICD10PCS"
code "PCS 02HK3JZ": '02HK3JZ' from "ICD10PCS"
code "PCS 02HK3KZ": '02HK3KZ' from "ICD10PCS"
code "PCS 02HK3MZ": '02HK3MZ' from "ICD10PCS"
code "PCS 02HK3NZ": '02HK3NZ' from "ICD10PCS"
code "PCS 02HK4JZ": '02HK4JZ' from "ICD10PCS"
code "PCS 02HK4KZ": '02HK4KZ' from "ICD10PCS"
code "PCS 02HK4MZ": '02HK4MZ' from "ICD10PCS"
code "PCS 02HK4NZ": '02HK4NZ' from "ICD10PCS"
code "PCS 02HL0JZ": '02HL0JZ' from "ICD10PCS"
code "PCS 02HL0KZ": '02HL0KZ' from "ICD10PCS"
code "PCS 02HL0MZ": '02HL0MZ' from "ICD10PCS"
code "PCS 02HL0NZ": '02HL0NZ' from "ICD10PCS"
code "PCS 02HL3JZ": '02HL3JZ' from "ICD10PCS"
code "PCS 02HL3KZ": '02HL3KZ' from "ICD10PCS"
code "PCS 02HL3MZ": '02HL3MZ' from "ICD10PCS"
code "PCS 02HL3NZ": '02HL3NZ' from "ICD10PCS"
code "PCS 02HL4JZ": '02HL4JZ' from "ICD10PCS"
code "PCS 02HL4KZ": '02HL4KZ' from "ICD10PCS"
code "PCS 02HL4MZ": '02HL4MZ' from "ICD10PCS"
code "PCS 02HL4NZ": '02HL4NZ' from "ICD10PCS"
code "PCS 02HN0JZ": '02HN0JZ' from "ICD10PCS"
code "PCS 02HN0KZ": '02HN0KZ' from "ICD10PCS"
code "PCS 02HN0MZ": '02HN0MZ' from "ICD10PCS"
code "PCS 02HN3JZ": '02HN3JZ' from "ICD10PCS"
code "PCS 02HN3KZ": '02HN3KZ' from "ICD10PCS"
code "PCS 02HN3MZ": '02HN3MZ' from "ICD10PCS"
code "PCS 02HN4JZ": '02HN4JZ' from "ICD10PCS"
code "PCS 02HN4KZ": '02HN4KZ' from "ICD10PCS"
code "PCS 02HN4MZ": '02HN4MZ' from "ICD10PCS"
code "PCS 02HW3RZ": '02HW3RZ' from "ICD10PCS"
code "PCS 02L70CK": '02L70CK' from "ICD10PCS"
code "PCS 02L70DK": '02L70DK' from "ICD10PCS"
code "PCS 02L70ZK": '02L70ZK' from "ICD10PCS"
code "PCS 02L73CK": '02L73CK' from "ICD10PCS"
code "PCS 02L73DK": '02L73DK' from "ICD10PCS"
code "PCS 02L73ZK": '02L73ZK' from "ICD10PCS"
code "PCS 02L74CK": '02L74CK' from "ICD10PCS"
code "PCS 02L74DK": '02L74DK' from "ICD10PCS"
code "PCS 02L74ZK": '02L74ZK' from "ICD10PCS"
code "PCS 02N00ZZ": '02N00ZZ' from "ICD10PCS"
code "PCS 02N03ZZ": '02N03ZZ' from "ICD10PCS"
code "PCS 02N04ZZ": '02N04ZZ' from "ICD10PCS"
code "PCS 02N10ZZ": '02N10ZZ' from "ICD10PCS"
code "PCS 02N13ZZ": '02N13ZZ' from "ICD10PCS"
code "PCS 02N14ZZ": '02N14ZZ' from "ICD10PCS"
code "PCS 02N20ZZ": '02N20ZZ' from "ICD10PCS"
code "PCS 02N23ZZ": '02N23ZZ' from "ICD10PCS"
code "PCS 02N24ZZ": '02N24ZZ' from "ICD10PCS"
code "PCS 02N30ZZ": '02N30ZZ' from "ICD10PCS"
code "PCS 02N33ZZ": '02N33ZZ' from "ICD10PCS"
code "PCS 02N34ZZ": '02N34ZZ' from "ICD10PCS"
code "PCS 02N40ZZ": '02N40ZZ' from "ICD10PCS"
code "PCS 02N43ZZ": '02N43ZZ' from "ICD10PCS"
code "PCS 02N44ZZ": '02N44ZZ' from "ICD10PCS"
code "PCS 02N50ZZ": '02N50ZZ' from "ICD10PCS"
code "PCS 02N53ZZ": '02N53ZZ' from "ICD10PCS"
code "PCS 02N54ZZ": '02N54ZZ' from "ICD10PCS"
code "PCS 02N60ZZ": '02N60ZZ' from "ICD10PCS"
code "PCS 02N63ZZ": '02N63ZZ' from "ICD10PCS"
code "PCS 02N64ZZ": '02N64ZZ' from "ICD10PCS"
code "PCS 02N70ZZ": '02N70ZZ' from "ICD10PCS"
code "PCS 02N73ZZ": '02N73ZZ' from "ICD10PCS"
code "PCS 02N74ZZ": '02N74ZZ' from "ICD10PCS"
code "PCS 02N80ZZ": '02N80ZZ' from "ICD10PCS"
code "PCS 02N83ZZ": '02N83ZZ' from "ICD10PCS"
code "PCS 02N84ZZ": '02N84ZZ' from "ICD10PCS"
code "PCS 02N90ZZ": '02N90ZZ' from "ICD10PCS"
code "PCS 02N93ZZ": '02N93ZZ' from "ICD10PCS"
code "PCS 02N94ZZ": '02N94ZZ' from "ICD10PCS"
code "PCS 02ND0ZZ": '02ND0ZZ' from "ICD10PCS"
code "PCS 02ND3ZZ": '02ND3ZZ' from "ICD10PCS"
code "PCS 02ND4ZZ": '02ND4ZZ' from "ICD10PCS"
code "PCS 02NF0ZZ": '02NF0ZZ' from "ICD10PCS"
code "PCS 02NF3ZZ": '02NF3ZZ' from "ICD10PCS"
code "PCS 02NF4ZZ": '02NF4ZZ' from "ICD10PCS"
code "PCS 02NG0ZZ": '02NG0ZZ' from "ICD10PCS"
code "PCS 02NG3ZZ": '02NG3ZZ' from "ICD10PCS"
code "PCS 02NG4ZZ": '02NG4ZZ' from "ICD10PCS"
code "PCS 02NH0ZZ": '02NH0ZZ' from "ICD10PCS"
code "PCS 02NH3ZZ": '02NH3ZZ' from "ICD10PCS"
code "PCS 02NH4ZZ": '02NH4ZZ' from "ICD10PCS"
code "PCS 02NJ0ZZ": '02NJ0ZZ' from "ICD10PCS"
code "PCS 02NJ3ZZ": '02NJ3ZZ' from "ICD10PCS"
code "PCS 02NJ4ZZ": '02NJ4ZZ' from "ICD10PCS"
code "PCS 02NK0ZZ": '02NK0ZZ' from "ICD10PCS"
code "PCS 02NK3ZZ": '02NK3ZZ' from "ICD10PCS"
code "PCS 02NK4ZZ": '02NK4ZZ' from "ICD10PCS"
code "PCS 02NL0ZZ": '02NL0ZZ' from "ICD10PCS"
code "PCS 02NL3ZZ": '02NL3ZZ' from "ICD10PCS"
code "PCS 02NL4ZZ": '02NL4ZZ' from "ICD10PCS"
code "PCS 02NM0ZZ": '02NM0ZZ' from "ICD10PCS"
code "PCS 02NM3ZZ": '02NM3ZZ' from "ICD10PCS"
code "PCS 02NM4ZZ": '02NM4ZZ' from "ICD10PCS"
code "PCS 02NN0ZZ": '02NN0ZZ' from "ICD10PCS"
code "PCS 02NN3ZZ": '02NN3ZZ' from "ICD10PCS"
code "PCS 02NN4ZZ": '02NN4ZZ' from "ICD10PCS"
code "PCS 02NP0ZZ": '02NP0ZZ' from "ICD10PCS"
code "PCS 02NP3ZZ": '02NP3ZZ' from "ICD10PCS"
code "PCS 02NP4ZZ": '02NP4ZZ' from "ICD10PCS"
code "PCS 02NQ0ZZ": '02NQ0ZZ' from "ICD10PCS"
code "PCS 02NQ3ZZ": '02NQ3ZZ' from "ICD10PCS"
code "PCS 02NQ4ZZ": '02NQ4ZZ' from "ICD10PCS"
code "PCS 02NR0ZZ": '02NR0ZZ' from "ICD10PCS"
code "PCS 02NR3ZZ": '02NR3ZZ' from "ICD10PCS"
code "PCS 02NR4ZZ": '02NR4ZZ' from "ICD10PCS"
code "PCS 02PA0MZ": '02PA0MZ' from "ICD10PCS"
code "PCS 02PA0NZ": '02PA0NZ' from "ICD10PCS"
code "PCS 02PA0QZ": '02PA0QZ' from "ICD10PCS"
code "PCS 02PA0RS": '02PA0RS' from "ICD10PCS"
code "PCS 02PA0RZ": '02PA0RZ' from "ICD10PCS"
code "PCS 02PA3MZ": '02PA3MZ' from "ICD10PCS"
code "PCS 02PA3NZ": '02PA3NZ' from "ICD10PCS"
code "PCS 02PA3QZ": '02PA3QZ' from "ICD10PCS"
code "PCS 02PA3RS": '02PA3RS' from "ICD10PCS"
code "PCS 02PA3RZ": '02PA3RZ' from "ICD10PCS"
code "PCS 02PA4MZ": '02PA4MZ' from "ICD10PCS"
code "PCS 02PA4NZ": '02PA4NZ' from "ICD10PCS"
code "PCS 02PA4QZ": '02PA4QZ' from "ICD10PCS"
code "PCS 02PA4RS": '02PA4RS' from "ICD10PCS"
code "PCS 02PA4RZ": '02PA4RZ' from "ICD10PCS"
code "PCS 02PAXMZ": '02PAXMZ' from "ICD10PCS"
code "PCS 02PW3RZ": '02PW3RZ' from "ICD10PCS"
code "PCS 02Q00ZZ": '02Q00ZZ' from "ICD10PCS"
code "PCS 02Q03ZZ": '02Q03ZZ' from "ICD10PCS"
code "PCS 02Q04ZZ": '02Q04ZZ' from "ICD10PCS"
code "PCS 02Q10ZZ": '02Q10ZZ' from "ICD10PCS"
code "PCS 02Q13ZZ": '02Q13ZZ' from "ICD10PCS"
code "PCS 02Q14ZZ": '02Q14ZZ' from "ICD10PCS"
code "PCS 02Q20ZZ": '02Q20ZZ' from "ICD10PCS"
code "PCS 02Q23ZZ": '02Q23ZZ' from "ICD10PCS"
code "PCS 02Q24ZZ": '02Q24ZZ' from "ICD10PCS"
code "PCS 02Q30ZZ": '02Q30ZZ' from "ICD10PCS"
code "PCS 02Q33ZZ": '02Q33ZZ' from "ICD10PCS"
code "PCS 02Q34ZZ": '02Q34ZZ' from "ICD10PCS"
code "PCS 02Q40ZZ": '02Q40ZZ' from "ICD10PCS"
code "PCS 02Q43ZZ": '02Q43ZZ' from "ICD10PCS"
code "PCS 02Q44ZZ": '02Q44ZZ' from "ICD10PCS"
code "PCS 02Q50ZZ": '02Q50ZZ' from "ICD10PCS"
code "PCS 02Q53ZZ": '02Q53ZZ' from "ICD10PCS"
code "PCS 02Q54ZZ": '02Q54ZZ' from "ICD10PCS"
code "PCS 02Q60ZZ": '02Q60ZZ' from "ICD10PCS"
code "PCS 02Q63ZZ": '02Q63ZZ' from "ICD10PCS"
code "PCS 02Q64ZZ": '02Q64ZZ' from "ICD10PCS"
code "PCS 02Q70ZZ": '02Q70ZZ' from "ICD10PCS"
code "PCS 02Q73ZZ": '02Q73ZZ' from "ICD10PCS"
code "PCS 02Q74ZZ": '02Q74ZZ' from "ICD10PCS"
code "PCS 02Q80ZZ": '02Q80ZZ' from "ICD10PCS"
code "PCS 02Q83ZZ": '02Q83ZZ' from "ICD10PCS"
code "PCS 02Q84ZZ": '02Q84ZZ' from "ICD10PCS"
code "PCS 02Q90ZZ": '02Q90ZZ' from "ICD10PCS"
code "PCS 02Q93ZZ": '02Q93ZZ' from "ICD10PCS"
code "PCS 02Q94ZZ": '02Q94ZZ' from "ICD10PCS"
code "PCS 02QA0ZZ": '02QA0ZZ' from "ICD10PCS"
code "PCS 02QA3ZZ": '02QA3ZZ' from "ICD10PCS"
code "PCS 02QA4ZZ": '02QA4ZZ' from "ICD10PCS"
code "PCS 02QB0ZZ": '02QB0ZZ' from "ICD10PCS"
code "PCS 02QB3ZZ": '02QB3ZZ' from "ICD10PCS"
code "PCS 02QB4ZZ": '02QB4ZZ' from "ICD10PCS"
code "PCS 02QC0ZZ": '02QC0ZZ' from "ICD10PCS"
code "PCS 02QC3ZZ": '02QC3ZZ' from "ICD10PCS"
code "PCS 02QC4ZZ": '02QC4ZZ' from "ICD10PCS"
code "PCS 02QD0ZZ": '02QD0ZZ' from "ICD10PCS"
code "PCS 02QD3ZZ": '02QD3ZZ' from "ICD10PCS"
code "PCS 02QD4ZZ": '02QD4ZZ' from "ICD10PCS"
code "PCS 02QF0ZJ": '02QF0ZJ' from "ICD10PCS"
code "PCS 02QF0ZZ": '02QF0ZZ' from "ICD10PCS"
code "PCS 02QF3ZJ": '02QF3ZJ' from "ICD10PCS"
code "PCS 02QF3ZZ": '02QF3ZZ' from "ICD10PCS"
code "PCS 02QF4ZJ": '02QF4ZJ' from "ICD10PCS"
code "PCS 02QF4ZZ": '02QF4ZZ' from "ICD10PCS"
code "PCS 02QG0ZE": '02QG0ZE' from "ICD10PCS"
code "PCS 02QG0ZZ": '02QG0ZZ' from "ICD10PCS"
code "PCS 02QG3ZE": '02QG3ZE' from "ICD10PCS"
code "PCS 02QG3ZZ": '02QG3ZZ' from "ICD10PCS"
code "PCS 02QG4ZE": '02QG4ZE' from "ICD10PCS"
code "PCS 02QG4ZZ": '02QG4ZZ' from "ICD10PCS"
code "PCS 02QH0ZZ": '02QH0ZZ' from "ICD10PCS"
code "PCS 02QH3ZZ": '02QH3ZZ' from "ICD10PCS"
code "PCS 02QH4ZZ": '02QH4ZZ' from "ICD10PCS"
code "PCS 02QJ0ZG": '02QJ0ZG' from "ICD10PCS"
code "PCS 02QJ0ZZ": '02QJ0ZZ' from "ICD10PCS"
code "PCS 02QJ3ZG": '02QJ3ZG' from "ICD10PCS"
code "PCS 02QJ3ZZ": '02QJ3ZZ' from "ICD10PCS"
code "PCS 02QJ4ZG": '02QJ4ZG' from "ICD10PCS"
code "PCS 02QJ4ZZ": '02QJ4ZZ' from "ICD10PCS"
code "PCS 02QK0ZZ": '02QK0ZZ' from "ICD10PCS"
code "PCS 02QK3ZZ": '02QK3ZZ' from "ICD10PCS"
code "PCS 02QK4ZZ": '02QK4ZZ' from "ICD10PCS"
code "PCS 02QL0ZZ": '02QL0ZZ' from "ICD10PCS"
code "PCS 02QL3ZZ": '02QL3ZZ' from "ICD10PCS"
code "PCS 02QL4ZZ": '02QL4ZZ' from "ICD10PCS"
code "PCS 02QM0ZZ": '02QM0ZZ' from "ICD10PCS"
code "PCS 02QM3ZZ": '02QM3ZZ' from "ICD10PCS"
code "PCS 02QM4ZZ": '02QM4ZZ' from "ICD10PCS"
code "PCS 02QN0ZZ": '02QN0ZZ' from "ICD10PCS"
code "PCS 02QN3ZZ": '02QN3ZZ' from "ICD10PCS"
code "PCS 02QN4ZZ": '02QN4ZZ' from "ICD10PCS"
code "PCS 02R507Z": '02R507Z' from "ICD10PCS"
code "PCS 02R508Z": '02R508Z' from "ICD10PCS"
code "PCS 02R50JZ": '02R50JZ' from "ICD10PCS"
code "PCS 02R50KZ": '02R50KZ' from "ICD10PCS"
code "PCS 02R547Z": '02R547Z' from "ICD10PCS"
code "PCS 02R548Z": '02R548Z' from "ICD10PCS"
code "PCS 02R54JZ": '02R54JZ' from "ICD10PCS"
code "PCS 02R54KZ": '02R54KZ' from "ICD10PCS"
code "PCS 02R607Z": '02R607Z' from "ICD10PCS"
code "PCS 02R608Z": '02R608Z' from "ICD10PCS"
code "PCS 02R60JZ": '02R60JZ' from "ICD10PCS"
code "PCS 02R60KZ": '02R60KZ' from "ICD10PCS"
code "PCS 02R647Z": '02R647Z' from "ICD10PCS"
code "PCS 02R648Z": '02R648Z' from "ICD10PCS"
code "PCS 02R64JZ": '02R64JZ' from "ICD10PCS"
code "PCS 02R64KZ": '02R64KZ' from "ICD10PCS"
code "PCS 02R707Z": '02R707Z' from "ICD10PCS"
code "PCS 02R708Z": '02R708Z' from "ICD10PCS"
code "PCS 02R70JZ": '02R70JZ' from "ICD10PCS"
code "PCS 02R70KZ": '02R70KZ' from "ICD10PCS"
code "PCS 02R747Z": '02R747Z' from "ICD10PCS"
code "PCS 02R748Z": '02R748Z' from "ICD10PCS"
code "PCS 02R74JZ": '02R74JZ' from "ICD10PCS"
code "PCS 02R74KZ": '02R74KZ' from "ICD10PCS"
code "PCS 02R907Z": '02R907Z' from "ICD10PCS"
code "PCS 02R908Z": '02R908Z' from "ICD10PCS"
code "PCS 02R90JZ": '02R90JZ' from "ICD10PCS"
code "PCS 02R90KZ": '02R90KZ' from "ICD10PCS"
code "PCS 02R947Z": '02R947Z' from "ICD10PCS"
code "PCS 02R948Z": '02R948Z' from "ICD10PCS"
code "PCS 02R94JZ": '02R94JZ' from "ICD10PCS"
code "PCS 02R94KZ": '02R94KZ' from "ICD10PCS"
code "PCS 02RA0LZ": '02RA0LZ' from "ICD10PCS"
code "PCS 02RA0MZ": '02RA0MZ' from "ICD10PCS"
code "PCS 02RD07Z": '02RD07Z' from "ICD10PCS"
code "PCS 02RD08Z": '02RD08Z' from "ICD10PCS"
code "PCS 02RD0JZ": '02RD0JZ' from "ICD10PCS"
code "PCS 02RD0KZ": '02RD0KZ' from "ICD10PCS"
code "PCS 02RD47Z": '02RD47Z' from "ICD10PCS"
code "PCS 02RD48Z": '02RD48Z' from "ICD10PCS"
code "PCS 02RD4JZ": '02RD4JZ' from "ICD10PCS"
code "PCS 02RD4KZ": '02RD4KZ' from "ICD10PCS"
code "PCS 02RF07Z": '02RF07Z' from "ICD10PCS"
code "PCS 02RF08N": '02RF08N' from "ICD10PCS"
code "PCS 02RF08Z": '02RF08Z' from "ICD10PCS"
code "PCS 02RF0JZ": '02RF0JZ' from "ICD10PCS"
code "PCS 02RF0KZ": '02RF0KZ' from "ICD10PCS"
code "PCS 02RF37H": '02RF37H' from "ICD10PCS"
code "PCS 02RF37Z": '02RF37Z' from "ICD10PCS"
code "PCS 02RF38H": '02RF38H' from "ICD10PCS"
code "PCS 02RF38N": '02RF38N' from "ICD10PCS"
code "PCS 02RF38Z": '02RF38Z' from "ICD10PCS"
code "PCS 02RF3JH": '02RF3JH' from "ICD10PCS"
code "PCS 02RF3JZ": '02RF3JZ' from "ICD10PCS"
code "PCS 02RF3KH": '02RF3KH' from "ICD10PCS"
code "PCS 02RF3KZ": '02RF3KZ' from "ICD10PCS"
code "PCS 02RF47Z": '02RF47Z' from "ICD10PCS"
code "PCS 02RF48N": '02RF48N' from "ICD10PCS"
code "PCS 02RF48Z": '02RF48Z' from "ICD10PCS"
code "PCS 02RF4JZ": '02RF4JZ' from "ICD10PCS"
code "PCS 02RF4KZ": '02RF4KZ' from "ICD10PCS"
code "PCS 02RG07Z": '02RG07Z' from "ICD10PCS"
code "PCS 02RG08Z": '02RG08Z' from "ICD10PCS"
code "PCS 02RG0JZ": '02RG0JZ' from "ICD10PCS"
code "PCS 02RG0KZ": '02RG0KZ' from "ICD10PCS"
code "PCS 02RG37H": '02RG37H' from "ICD10PCS"
code "PCS 02RG37Z": '02RG37Z' from "ICD10PCS"
code "PCS 02RG38H": '02RG38H' from "ICD10PCS"
code "PCS 02RG38Z": '02RG38Z' from "ICD10PCS"
code "PCS 02RG3JH": '02RG3JH' from "ICD10PCS"
code "PCS 02RG3JZ": '02RG3JZ' from "ICD10PCS"
code "PCS 02RG3KH": '02RG3KH' from "ICD10PCS"
code "PCS 02RG3KZ": '02RG3KZ' from "ICD10PCS"
code "PCS 02RG47Z": '02RG47Z' from "ICD10PCS"
code "PCS 02RG48Z": '02RG48Z' from "ICD10PCS"
code "PCS 02RG4JZ": '02RG4JZ' from "ICD10PCS"
code "PCS 02RG4KZ": '02RG4KZ' from "ICD10PCS"
code "PCS 02RH07Z": '02RH07Z' from "ICD10PCS"
code "PCS 02RH08Z": '02RH08Z' from "ICD10PCS"
code "PCS 02RH0JZ": '02RH0JZ' from "ICD10PCS"
code "PCS 02RH0KZ": '02RH0KZ' from "ICD10PCS"
code "PCS 02RH37H": '02RH37H' from "ICD10PCS"
code "PCS 02RH37Z": '02RH37Z' from "ICD10PCS"
code "PCS 02RH38H": '02RH38H' from "ICD10PCS"
code "PCS 02RH38L": '02RH38L' from "ICD10PCS"
code "PCS 02RH38M": '02RH38M' from "ICD10PCS"
code "PCS 02RH38Z": '02RH38Z' from "ICD10PCS"
code "PCS 02RH3JH": '02RH3JH' from "ICD10PCS"
code "PCS 02RH3JZ": '02RH3JZ' from "ICD10PCS"
code "PCS 02RH3KH": '02RH3KH' from "ICD10PCS"
code "PCS 02RH3KZ": '02RH3KZ' from "ICD10PCS"
code "PCS 02RH47Z": '02RH47Z' from "ICD10PCS"
code "PCS 02RH48Z": '02RH48Z' from "ICD10PCS"
code "PCS 02RH4JZ": '02RH4JZ' from "ICD10PCS"
code "PCS 02RH4KZ": '02RH4KZ' from "ICD10PCS"
code "PCS 02RJ07Z": '02RJ07Z' from "ICD10PCS"
code "PCS 02RJ08Z": '02RJ08Z' from "ICD10PCS"
code "PCS 02RJ0JZ": '02RJ0JZ' from "ICD10PCS"
code "PCS 02RJ0KZ": '02RJ0KZ' from "ICD10PCS"
code "PCS 02RJ37H": '02RJ37H' from "ICD10PCS"
code "PCS 02RJ37Z": '02RJ37Z' from "ICD10PCS"
code "PCS 02RJ38H": '02RJ38H' from "ICD10PCS"
code "PCS 02RJ38Z": '02RJ38Z' from "ICD10PCS"
code "PCS 02RJ3JH": '02RJ3JH' from "ICD10PCS"
code "PCS 02RJ3JZ": '02RJ3JZ' from "ICD10PCS"
code "PCS 02RJ3KH": '02RJ3KH' from "ICD10PCS"
code "PCS 02RJ3KZ": '02RJ3KZ' from "ICD10PCS"
code "PCS 02RJ47Z": '02RJ47Z' from "ICD10PCS"
code "PCS 02RJ48Z": '02RJ48Z' from "ICD10PCS"
code "PCS 02RJ4JZ": '02RJ4JZ' from "ICD10PCS"
code "PCS 02RJ4KZ": '02RJ4KZ' from "ICD10PCS"
code "PCS 02RK07Z": '02RK07Z' from "ICD10PCS"
code "PCS 02RK08Z": '02RK08Z' from "ICD10PCS"
code "PCS 02RK0JZ": '02RK0JZ' from "ICD10PCS"
code "PCS 02RK0KZ": '02RK0KZ' from "ICD10PCS"
code "PCS 02RK47Z": '02RK47Z' from "ICD10PCS"
code "PCS 02RK48Z": '02RK48Z' from "ICD10PCS"
code "PCS 02RK4JZ": '02RK4JZ' from "ICD10PCS"
code "PCS 02RK4KZ": '02RK4KZ' from "ICD10PCS"
code "PCS 02RL07Z": '02RL07Z' from "ICD10PCS"
code "PCS 02RL08Z": '02RL08Z' from "ICD10PCS"
code "PCS 02RL0JZ": '02RL0JZ' from "ICD10PCS"
code "PCS 02RL0KZ": '02RL0KZ' from "ICD10PCS"
code "PCS 02RL47Z": '02RL47Z' from "ICD10PCS"
code "PCS 02RL48Z": '02RL48Z' from "ICD10PCS"
code "PCS 02RL4JZ": '02RL4JZ' from "ICD10PCS"
code "PCS 02RL4KZ": '02RL4KZ' from "ICD10PCS"
code "PCS 02RM07Z": '02RM07Z' from "ICD10PCS"
code "PCS 02RM08Z": '02RM08Z' from "ICD10PCS"
code "PCS 02RM0JZ": '02RM0JZ' from "ICD10PCS"
code "PCS 02RM0KZ": '02RM0KZ' from "ICD10PCS"
code "PCS 02RM47Z": '02RM47Z' from "ICD10PCS"
code "PCS 02RM48Z": '02RM48Z' from "ICD10PCS"
code "PCS 02RM4JZ": '02RM4JZ' from "ICD10PCS"
code "PCS 02RM4KZ": '02RM4KZ' from "ICD10PCS"
code "PCS 02RN07Z": '02RN07Z' from "ICD10PCS"
code "PCS 02RN08Z": '02RN08Z' from "ICD10PCS"
code "PCS 02RN0JZ": '02RN0JZ' from "ICD10PCS"
code "PCS 02RN0KZ": '02RN0KZ' from "ICD10PCS"
code "PCS 02RN47Z": '02RN47Z' from "ICD10PCS"
code "PCS 02RN48Z": '02RN48Z' from "ICD10PCS"
code "PCS 02RN4JZ": '02RN4JZ' from "ICD10PCS"
code "PCS 02RN4KZ": '02RN4KZ' from "ICD10PCS"
code "PCS 02S00ZZ": '02S00ZZ' from "ICD10PCS"
code "PCS 02S10ZZ": '02S10ZZ' from "ICD10PCS"
code "PCS 02T50ZZ": '02T50ZZ' from "ICD10PCS"
code "PCS 02T53ZZ": '02T53ZZ' from "ICD10PCS"
code "PCS 02T54ZZ": '02T54ZZ' from "ICD10PCS"
code "PCS 02T80ZZ": '02T80ZZ' from "ICD10PCS"
code "PCS 02T83ZZ": '02T83ZZ' from "ICD10PCS"
code "PCS 02T84ZZ": '02T84ZZ' from "ICD10PCS"
code "PCS 02T90ZZ": '02T90ZZ' from "ICD10PCS"
code "PCS 02T93ZZ": '02T93ZZ' from "ICD10PCS"
code "PCS 02T94ZZ": '02T94ZZ' from "ICD10PCS"
code "PCS 02TD0ZZ": '02TD0ZZ' from "ICD10PCS"
code "PCS 02TD3ZZ": '02TD3ZZ' from "ICD10PCS"
code "PCS 02TD4ZZ": '02TD4ZZ' from "ICD10PCS"
code "PCS 02TH0ZZ": '02TH0ZZ' from "ICD10PCS"
code "PCS 02TH3ZZ": '02TH3ZZ' from "ICD10PCS"
code "PCS 02TH4ZZ": '02TH4ZZ' from "ICD10PCS"
code "PCS 02TM0ZZ": '02TM0ZZ' from "ICD10PCS"
code "PCS 02TM3ZZ": '02TM3ZZ' from "ICD10PCS"
code "PCS 02TM4ZZ": '02TM4ZZ' from "ICD10PCS"
code "PCS 02TN0ZZ": '02TN0ZZ' from "ICD10PCS"
code "PCS 02TN3ZZ": '02TN3ZZ' from "ICD10PCS"
code "PCS 02TN4ZZ": '02TN4ZZ' from "ICD10PCS"
code "PCS 02U007Z": '02U007Z' from "ICD10PCS"
code "PCS 02U008Z": '02U008Z' from "ICD10PCS"
code "PCS 02U00JZ": '02U00JZ' from "ICD10PCS"
code "PCS 02U00KZ": '02U00KZ' from "ICD10PCS"
code "PCS 02U037Z": '02U037Z' from "ICD10PCS"
code "PCS 02U038Z": '02U038Z' from "ICD10PCS"
code "PCS 02U03JZ": '02U03JZ' from "ICD10PCS"
code "PCS 02U03KZ": '02U03KZ' from "ICD10PCS"
code "PCS 02U047Z": '02U047Z' from "ICD10PCS"
code "PCS 02U048Z": '02U048Z' from "ICD10PCS"
code "PCS 02U04JZ": '02U04JZ' from "ICD10PCS"
code "PCS 02U04KZ": '02U04KZ' from "ICD10PCS"
code "PCS 02U107Z": '02U107Z' from "ICD10PCS"
code "PCS 02U108Z": '02U108Z' from "ICD10PCS"
code "PCS 02U10JZ": '02U10JZ' from "ICD10PCS"
code "PCS 02U10KZ": '02U10KZ' from "ICD10PCS"
code "PCS 02U137Z": '02U137Z' from "ICD10PCS"
code "PCS 02U138Z": '02U138Z' from "ICD10PCS"
code "PCS 02U13JZ": '02U13JZ' from "ICD10PCS"
code "PCS 02U13KZ": '02U13KZ' from "ICD10PCS"
code "PCS 02U147Z": '02U147Z' from "ICD10PCS"
code "PCS 02U148Z": '02U148Z' from "ICD10PCS"
code "PCS 02U14JZ": '02U14JZ' from "ICD10PCS"
code "PCS 02U14KZ": '02U14KZ' from "ICD10PCS"
code "PCS 02U207Z": '02U207Z' from "ICD10PCS"
code "PCS 02U208Z": '02U208Z' from "ICD10PCS"
code "PCS 02U20JZ": '02U20JZ' from "ICD10PCS"
code "PCS 02U20KZ": '02U20KZ' from "ICD10PCS"
code "PCS 02U237Z": '02U237Z' from "ICD10PCS"
code "PCS 02U238Z": '02U238Z' from "ICD10PCS"
code "PCS 02U23JZ": '02U23JZ' from "ICD10PCS"
code "PCS 02U23KZ": '02U23KZ' from "ICD10PCS"
code "PCS 02U247Z": '02U247Z' from "ICD10PCS"
code "PCS 02U248Z": '02U248Z' from "ICD10PCS"
code "PCS 02U24JZ": '02U24JZ' from "ICD10PCS"
code "PCS 02U24KZ": '02U24KZ' from "ICD10PCS"
code "PCS 02U307Z": '02U307Z' from "ICD10PCS"
code "PCS 02U308Z": '02U308Z' from "ICD10PCS"
code "PCS 02U30JZ": '02U30JZ' from "ICD10PCS"
code "PCS 02U30KZ": '02U30KZ' from "ICD10PCS"
code "PCS 02U337Z": '02U337Z' from "ICD10PCS"
code "PCS 02U338Z": '02U338Z' from "ICD10PCS"
code "PCS 02U33JZ": '02U33JZ' from "ICD10PCS"
code "PCS 02U33KZ": '02U33KZ' from "ICD10PCS"
code "PCS 02U347Z": '02U347Z' from "ICD10PCS"
code "PCS 02U348Z": '02U348Z' from "ICD10PCS"
code "PCS 02U34JZ": '02U34JZ' from "ICD10PCS"
code "PCS 02U34KZ": '02U34KZ' from "ICD10PCS"
code "PCS 02U507Z": '02U507Z' from "ICD10PCS"
code "PCS 02U508Z": '02U508Z' from "ICD10PCS"
code "PCS 02U50JZ": '02U50JZ' from "ICD10PCS"
code "PCS 02U50KZ": '02U50KZ' from "ICD10PCS"
code "PCS 02U537Z": '02U537Z' from "ICD10PCS"
code "PCS 02U538Z": '02U538Z' from "ICD10PCS"
code "PCS 02U53JZ": '02U53JZ' from "ICD10PCS"
code "PCS 02U53KZ": '02U53KZ' from "ICD10PCS"
code "PCS 02U547Z": '02U547Z' from "ICD10PCS"
code "PCS 02U548Z": '02U548Z' from "ICD10PCS"
code "PCS 02U54JZ": '02U54JZ' from "ICD10PCS"
code "PCS 02U54KZ": '02U54KZ' from "ICD10PCS"
code "PCS 02U607Z": '02U607Z' from "ICD10PCS"
code "PCS 02U608Z": '02U608Z' from "ICD10PCS"
code "PCS 02U60JZ": '02U60JZ' from "ICD10PCS"
code "PCS 02U60KZ": '02U60KZ' from "ICD10PCS"
code "PCS 02U637Z": '02U637Z' from "ICD10PCS"
code "PCS 02U638Z": '02U638Z' from "ICD10PCS"
code "PCS 02U63JZ": '02U63JZ' from "ICD10PCS"
code "PCS 02U63KZ": '02U63KZ' from "ICD10PCS"
code "PCS 02U647Z": '02U647Z' from "ICD10PCS"
code "PCS 02U648Z": '02U648Z' from "ICD10PCS"
code "PCS 02U64JZ": '02U64JZ' from "ICD10PCS"
code "PCS 02U64KZ": '02U64KZ' from "ICD10PCS"
code "PCS 02U707Z": '02U707Z' from "ICD10PCS"
code "PCS 02U708Z": '02U708Z' from "ICD10PCS"
code "PCS 02U70JZ": '02U70JZ' from "ICD10PCS"
code "PCS 02U70KZ": '02U70KZ' from "ICD10PCS"
code "PCS 02U737Z": '02U737Z' from "ICD10PCS"
code "PCS 02U738Z": '02U738Z' from "ICD10PCS"
code "PCS 02U73JZ": '02U73JZ' from "ICD10PCS"
code "PCS 02U73KZ": '02U73KZ' from "ICD10PCS"
code "PCS 02U747Z": '02U747Z' from "ICD10PCS"
code "PCS 02U748Z": '02U748Z' from "ICD10PCS"
code "PCS 02U74JZ": '02U74JZ' from "ICD10PCS"
code "PCS 02U74KZ": '02U74KZ' from "ICD10PCS"
code "PCS 02U907Z": '02U907Z' from "ICD10PCS"
code "PCS 02U908Z": '02U908Z' from "ICD10PCS"
code "PCS 02U90JZ": '02U90JZ' from "ICD10PCS"
code "PCS 02U90KZ": '02U90KZ' from "ICD10PCS"
code "PCS 02U937Z": '02U937Z' from "ICD10PCS"
code "PCS 02U938Z": '02U938Z' from "ICD10PCS"
code "PCS 02U93JZ": '02U93JZ' from "ICD10PCS"
code "PCS 02U93KZ": '02U93KZ' from "ICD10PCS"
code "PCS 02U947Z": '02U947Z' from "ICD10PCS"
code "PCS 02U948Z": '02U948Z' from "ICD10PCS"
code "PCS 02U94JZ": '02U94JZ' from "ICD10PCS"
code "PCS 02U94KZ": '02U94KZ' from "ICD10PCS"
code "PCS 02UA07Z": '02UA07Z' from "ICD10PCS"
code "PCS 02UA08Z": '02UA08Z' from "ICD10PCS"
code "PCS 02UA0JZ": '02UA0JZ' from "ICD10PCS"
code "PCS 02UA0KZ": '02UA0KZ' from "ICD10PCS"
code "PCS 02UA37Z": '02UA37Z' from "ICD10PCS"
code "PCS 02UA38Z": '02UA38Z' from "ICD10PCS"
code "PCS 02UA3JZ": '02UA3JZ' from "ICD10PCS"
code "PCS 02UA3KZ": '02UA3KZ' from "ICD10PCS"
code "PCS 02UA47Z": '02UA47Z' from "ICD10PCS"
code "PCS 02UA48Z": '02UA48Z' from "ICD10PCS"
code "PCS 02UA4JZ": '02UA4JZ' from "ICD10PCS"
code "PCS 02UA4KZ": '02UA4KZ' from "ICD10PCS"
code "PCS 02UD07Z": '02UD07Z' from "ICD10PCS"
code "PCS 02UD08Z": '02UD08Z' from "ICD10PCS"
code "PCS 02UD0JZ": '02UD0JZ' from "ICD10PCS"
code "PCS 02UD0KZ": '02UD0KZ' from "ICD10PCS"
code "PCS 02UD37Z": '02UD37Z' from "ICD10PCS"
code "PCS 02UD38Z": '02UD38Z' from "ICD10PCS"
code "PCS 02UD3JZ": '02UD3JZ' from "ICD10PCS"
code "PCS 02UD3KZ": '02UD3KZ' from "ICD10PCS"
code "PCS 02UD47Z": '02UD47Z' from "ICD10PCS"
code "PCS 02UD48Z": '02UD48Z' from "ICD10PCS"
code "PCS 02UD4JZ": '02UD4JZ' from "ICD10PCS"
code "PCS 02UD4KZ": '02UD4KZ' from "ICD10PCS"
code "PCS 02UF07J": '02UF07J' from "ICD10PCS"
code "PCS 02UF07Z": '02UF07Z' from "ICD10PCS"
code "PCS 02UF08J": '02UF08J' from "ICD10PCS"
code "PCS 02UF08Z": '02UF08Z' from "ICD10PCS"
code "PCS 02UF0JJ": '02UF0JJ' from "ICD10PCS"
code "PCS 02UF0JZ": '02UF0JZ' from "ICD10PCS"
code "PCS 02UF0KJ": '02UF0KJ' from "ICD10PCS"
code "PCS 02UF0KZ": '02UF0KZ' from "ICD10PCS"
code "PCS 02UF37J": '02UF37J' from "ICD10PCS"
code "PCS 02UF37Z": '02UF37Z' from "ICD10PCS"
code "PCS 02UF38J": '02UF38J' from "ICD10PCS"
code "PCS 02UF38Z": '02UF38Z' from "ICD10PCS"
code "PCS 02UF3JJ": '02UF3JJ' from "ICD10PCS"
code "PCS 02UF3JZ": '02UF3JZ' from "ICD10PCS"
code "PCS 02UF3KJ": '02UF3KJ' from "ICD10PCS"
code "PCS 02UF3KZ": '02UF3KZ' from "ICD10PCS"
code "PCS 02UF47J": '02UF47J' from "ICD10PCS"
code "PCS 02UF47Z": '02UF47Z' from "ICD10PCS"
code "PCS 02UF48J": '02UF48J' from "ICD10PCS"
code "PCS 02UF48Z": '02UF48Z' from "ICD10PCS"
code "PCS 02UF4JJ": '02UF4JJ' from "ICD10PCS"
code "PCS 02UF4JZ": '02UF4JZ' from "ICD10PCS"
code "PCS 02UF4KJ": '02UF4KJ' from "ICD10PCS"
code "PCS 02UF4KZ": '02UF4KZ' from "ICD10PCS"
code "PCS 02UG07E": '02UG07E' from "ICD10PCS"
code "PCS 02UG07Z": '02UG07Z' from "ICD10PCS"
code "PCS 02UG08E": '02UG08E' from "ICD10PCS"
code "PCS 02UG08Z": '02UG08Z' from "ICD10PCS"
code "PCS 02UG0JE": '02UG0JE' from "ICD10PCS"
code "PCS 02UG0JZ": '02UG0JZ' from "ICD10PCS"
code "PCS 02UG0KE": '02UG0KE' from "ICD10PCS"
code "PCS 02UG0KZ": '02UG0KZ' from "ICD10PCS"
code "PCS 02UG37E": '02UG37E' from "ICD10PCS"
code "PCS 02UG37Z": '02UG37Z' from "ICD10PCS"
code "PCS 02UG38E": '02UG38E' from "ICD10PCS"
code "PCS 02UG38Z": '02UG38Z' from "ICD10PCS"
code "PCS 02UG3JE": '02UG3JE' from "ICD10PCS"
code "PCS 02UG3JH": '02UG3JH' from "ICD10PCS"
code "PCS 02UG3JZ": '02UG3JZ' from "ICD10PCS"
code "PCS 02UG3KE": '02UG3KE' from "ICD10PCS"
code "PCS 02UG3KZ": '02UG3KZ' from "ICD10PCS"
code "PCS 02UG47E": '02UG47E' from "ICD10PCS"
code "PCS 02UG47Z": '02UG47Z' from "ICD10PCS"
code "PCS 02UG48E": '02UG48E' from "ICD10PCS"
code "PCS 02UG48Z": '02UG48Z' from "ICD10PCS"
code "PCS 02UG4JE": '02UG4JE' from "ICD10PCS"
code "PCS 02UG4JZ": '02UG4JZ' from "ICD10PCS"
code "PCS 02UG4KE": '02UG4KE' from "ICD10PCS"
code "PCS 02UG4KZ": '02UG4KZ' from "ICD10PCS"
code "PCS 02UH07Z": '02UH07Z' from "ICD10PCS"
code "PCS 02UH08Z": '02UH08Z' from "ICD10PCS"
code "PCS 02UH0JZ": '02UH0JZ' from "ICD10PCS"
code "PCS 02UH0KZ": '02UH0KZ' from "ICD10PCS"
code "PCS 02UH37Z": '02UH37Z' from "ICD10PCS"
code "PCS 02UH38Z": '02UH38Z' from "ICD10PCS"
code "PCS 02UH3JZ": '02UH3JZ' from "ICD10PCS"
code "PCS 02UH3KZ": '02UH3KZ' from "ICD10PCS"
code "PCS 02UH47Z": '02UH47Z' from "ICD10PCS"
code "PCS 02UH48Z": '02UH48Z' from "ICD10PCS"
code "PCS 02UH4JZ": '02UH4JZ' from "ICD10PCS"
code "PCS 02UH4KZ": '02UH4KZ' from "ICD10PCS"
code "PCS 02UJ07G": '02UJ07G' from "ICD10PCS"
code "PCS 02UJ07Z": '02UJ07Z' from "ICD10PCS"
code "PCS 02UJ08G": '02UJ08G' from "ICD10PCS"
code "PCS 02UJ08Z": '02UJ08Z' from "ICD10PCS"
code "PCS 02UJ0JG": '02UJ0JG' from "ICD10PCS"
code "PCS 02UJ0JZ": '02UJ0JZ' from "ICD10PCS"
code "PCS 02UJ0KG": '02UJ0KG' from "ICD10PCS"
code "PCS 02UJ0KZ": '02UJ0KZ' from "ICD10PCS"
code "PCS 02UJ37G": '02UJ37G' from "ICD10PCS"
code "PCS 02UJ37Z": '02UJ37Z' from "ICD10PCS"
code "PCS 02UJ38G": '02UJ38G' from "ICD10PCS"
code "PCS 02UJ38Z": '02UJ38Z' from "ICD10PCS"
code "PCS 02UJ3JG": '02UJ3JG' from "ICD10PCS"
code "PCS 02UJ3JZ": '02UJ3JZ' from "ICD10PCS"
code "PCS 02UJ3KG": '02UJ3KG' from "ICD10PCS"
code "PCS 02UJ3KZ": '02UJ3KZ' from "ICD10PCS"
code "PCS 02UJ47G": '02UJ47G' from "ICD10PCS"
code "PCS 02UJ47Z": '02UJ47Z' from "ICD10PCS"
code "PCS 02UJ48G": '02UJ48G' from "ICD10PCS"
code "PCS 02UJ48Z": '02UJ48Z' from "ICD10PCS"
code "PCS 02UJ4JG": '02UJ4JG' from "ICD10PCS"
code "PCS 02UJ4JZ": '02UJ4JZ' from "ICD10PCS"
code "PCS 02UJ4KG": '02UJ4KG' from "ICD10PCS"
code "PCS 02UJ4KZ": '02UJ4KZ' from "ICD10PCS"
code "PCS 02UK07Z": '02UK07Z' from "ICD10PCS"
code "PCS 02UK08Z": '02UK08Z' from "ICD10PCS"
code "PCS 02UK0JZ": '02UK0JZ' from "ICD10PCS"
code "PCS 02UK0KZ": '02UK0KZ' from "ICD10PCS"
code "PCS 02UK37Z": '02UK37Z' from "ICD10PCS"
code "PCS 02UK38Z": '02UK38Z' from "ICD10PCS"
code "PCS 02UK3JZ": '02UK3JZ' from "ICD10PCS"
code "PCS 02UK3KZ": '02UK3KZ' from "ICD10PCS"
code "PCS 02UK47Z": '02UK47Z' from "ICD10PCS"
code "PCS 02UK48Z": '02UK48Z' from "ICD10PCS"
code "PCS 02UK4JZ": '02UK4JZ' from "ICD10PCS"
code "PCS 02UK4KZ": '02UK4KZ' from "ICD10PCS"
code "PCS 02UL07Z": '02UL07Z' from "ICD10PCS"
code "PCS 02UL08Z": '02UL08Z' from "ICD10PCS"
code "PCS 02UL0JZ": '02UL0JZ' from "ICD10PCS"
code "PCS 02UL0KZ": '02UL0KZ' from "ICD10PCS"
code "PCS 02UL37Z": '02UL37Z' from "ICD10PCS"
code "PCS 02UL38Z": '02UL38Z' from "ICD10PCS"
code "PCS 02UL3JZ": '02UL3JZ' from "ICD10PCS"
code "PCS 02UL3KZ": '02UL3KZ' from "ICD10PCS"
code "PCS 02UL47Z": '02UL47Z' from "ICD10PCS"
code "PCS 02UL48Z": '02UL48Z' from "ICD10PCS"
code "PCS 02UL4JZ": '02UL4JZ' from "ICD10PCS"
code "PCS 02UL4KZ": '02UL4KZ' from "ICD10PCS"
code "PCS 02UM07Z": '02UM07Z' from "ICD10PCS"
code "PCS 02UM08Z": '02UM08Z' from "ICD10PCS"
code "PCS 02UM0JZ": '02UM0JZ' from "ICD10PCS"
code "PCS 02UM0KZ": '02UM0KZ' from "ICD10PCS"
code "PCS 02UM37Z": '02UM37Z' from "ICD10PCS"
code "PCS 02UM38Z": '02UM38Z' from "ICD10PCS"
code "PCS 02UM3JZ": '02UM3JZ' from "ICD10PCS"
code "PCS 02UM3KZ": '02UM3KZ' from "ICD10PCS"
code "PCS 02UM47Z": '02UM47Z' from "ICD10PCS"
code "PCS 02UM48Z": '02UM48Z' from "ICD10PCS"
code "PCS 02UM4JZ": '02UM4JZ' from "ICD10PCS"
code "PCS 02UM4KZ": '02UM4KZ' from "ICD10PCS"
code "PCS 02UN07Z": '02UN07Z' from "ICD10PCS"
code "PCS 02UN08Z": '02UN08Z' from "ICD10PCS"
code "PCS 02UN0JZ": '02UN0JZ' from "ICD10PCS"
code "PCS 02UN0KZ": '02UN0KZ' from "ICD10PCS"
code "PCS 02UN37Z": '02UN37Z' from "ICD10PCS"
code "PCS 02UN38Z": '02UN38Z' from "ICD10PCS"
code "PCS 02UN3JZ": '02UN3JZ' from "ICD10PCS"
code "PCS 02UN3KZ": '02UN3KZ' from "ICD10PCS"
code "PCS 02UN47Z": '02UN47Z' from "ICD10PCS"
code "PCS 02UN48Z": '02UN48Z' from "ICD10PCS"
code "PCS 02UN4JZ": '02UN4JZ' from "ICD10PCS"
code "PCS 02UN4KZ": '02UN4KZ' from "ICD10PCS"
code "PCS 02VA0CZ": '02VA0CZ' from "ICD10PCS"
code "PCS 02VA0ZZ": '02VA0ZZ' from "ICD10PCS"
code "PCS 02VA3CZ": '02VA3CZ' from "ICD10PCS"
code "PCS 02VA3ZZ": '02VA3ZZ' from "ICD10PCS"
code "PCS 02VA4CZ": '02VA4CZ' from "ICD10PCS"
code "PCS 02VA4ZZ": '02VA4ZZ' from "ICD10PCS"
code "PCS 02VG0ZZ": '02VG0ZZ' from "ICD10PCS"
code "PCS 02VG3ZZ": '02VG3ZZ' from "ICD10PCS"
code "PCS 02VG4ZZ": '02VG4ZZ' from "ICD10PCS"
code "PCS 02VL0CZ": '02VL0CZ' from "ICD10PCS"
code "PCS 02VL0DZ": '02VL0DZ' from "ICD10PCS"
code "PCS 02VL0ZZ": '02VL0ZZ' from "ICD10PCS"
code "PCS 02VL3CZ": '02VL3CZ' from "ICD10PCS"
code "PCS 02VL3DZ": '02VL3DZ' from "ICD10PCS"
code "PCS 02VL3ZZ": '02VL3ZZ' from "ICD10PCS"
code "PCS 02VL4CZ": '02VL4CZ' from "ICD10PCS"
code "PCS 02VL4DZ": '02VL4DZ' from "ICD10PCS"
code "PCS 02VL4ZZ": '02VL4ZZ' from "ICD10PCS"
code "PCS 02W50JZ": '02W50JZ' from "ICD10PCS"
code "PCS 02W54JZ": '02W54JZ' from "ICD10PCS"
code "PCS 02WA07Z": '02WA07Z' from "ICD10PCS"
code "PCS 02WA08Z": '02WA08Z' from "ICD10PCS"
code "PCS 02WA0CZ": '02WA0CZ' from "ICD10PCS"
code "PCS 02WA0JZ": '02WA0JZ' from "ICD10PCS"
code "PCS 02WA0KZ": '02WA0KZ' from "ICD10PCS"
code "PCS 02WA0MZ": '02WA0MZ' from "ICD10PCS"
code "PCS 02WA0NZ": '02WA0NZ' from "ICD10PCS"
code "PCS 02WA0QZ": '02WA0QZ' from "ICD10PCS"
code "PCS 02WA0RS": '02WA0RS' from "ICD10PCS"
code "PCS 02WA0RZ": '02WA0RZ' from "ICD10PCS"
code "PCS 02WA37Z": '02WA37Z' from "ICD10PCS"
code "PCS 02WA38Z": '02WA38Z' from "ICD10PCS"
code "PCS 02WA3CZ": '02WA3CZ' from "ICD10PCS"
code "PCS 02WA3JZ": '02WA3JZ' from "ICD10PCS"
code "PCS 02WA3KZ": '02WA3KZ' from "ICD10PCS"
code "PCS 02WA3MZ": '02WA3MZ' from "ICD10PCS"
code "PCS 02WA3NZ": '02WA3NZ' from "ICD10PCS"
code "PCS 02WA3QZ": '02WA3QZ' from "ICD10PCS"
code "PCS 02WA3RS": '02WA3RS' from "ICD10PCS"
code "PCS 02WA3RZ": '02WA3RZ' from "ICD10PCS"
code "PCS 02WA47Z": '02WA47Z' from "ICD10PCS"
code "PCS 02WA48Z": '02WA48Z' from "ICD10PCS"
code "PCS 02WA4CZ": '02WA4CZ' from "ICD10PCS"
code "PCS 02WA4JZ": '02WA4JZ' from "ICD10PCS"
code "PCS 02WA4KZ": '02WA4KZ' from "ICD10PCS"
code "PCS 02WA4MZ": '02WA4MZ' from "ICD10PCS"
code "PCS 02WA4NZ": '02WA4NZ' from "ICD10PCS"
code "PCS 02WA4QZ": '02WA4QZ' from "ICD10PCS"
code "PCS 02WA4RS": '02WA4RS' from "ICD10PCS"
code "PCS 02WA4RZ": '02WA4RZ' from "ICD10PCS"
code "PCS 02WAX7Z": '02WAX7Z' from "ICD10PCS"
code "PCS 02WAX8Z": '02WAX8Z' from "ICD10PCS"
code "PCS 02WAXCZ": '02WAXCZ' from "ICD10PCS"
code "PCS 02WAXJZ": '02WAXJZ' from "ICD10PCS"
code "PCS 02WAXKZ": '02WAXKZ' from "ICD10PCS"
code "PCS 02WAXMZ": '02WAXMZ' from "ICD10PCS"
code "PCS 02WAXNZ": '02WAXNZ' from "ICD10PCS"
code "PCS 02WAXQZ": '02WAXQZ' from "ICD10PCS"
code "PCS 02WAXRS": '02WAXRS' from "ICD10PCS"
code "PCS 02WAXRZ": '02WAXRZ' from "ICD10PCS"
code "PCS 02WF07Z": '02WF07Z' from "ICD10PCS"
code "PCS 02WF08Z": '02WF08Z' from "ICD10PCS"
code "PCS 02WF0JZ": '02WF0JZ' from "ICD10PCS"
code "PCS 02WF0KZ": '02WF0KZ' from "ICD10PCS"
code "PCS 02WF37Z": '02WF37Z' from "ICD10PCS"
code "PCS 02WF38Z": '02WF38Z' from "ICD10PCS"
code "PCS 02WF3JZ": '02WF3JZ' from "ICD10PCS"
code "PCS 02WF3KZ": '02WF3KZ' from "ICD10PCS"
code "PCS 02WF47Z": '02WF47Z' from "ICD10PCS"
code "PCS 02WF48Z": '02WF48Z' from "ICD10PCS"
code "PCS 02WF4JZ": '02WF4JZ' from "ICD10PCS"
code "PCS 02WF4KZ": '02WF4KZ' from "ICD10PCS"
code "PCS 02WG07Z": '02WG07Z' from "ICD10PCS"
code "PCS 02WG08Z": '02WG08Z' from "ICD10PCS"
code "PCS 02WG0JZ": '02WG0JZ' from "ICD10PCS"
code "PCS 02WG0KZ": '02WG0KZ' from "ICD10PCS"
code "PCS 02WG37Z": '02WG37Z' from "ICD10PCS"
code "PCS 02WG38Z": '02WG38Z' from "ICD10PCS"
code "PCS 02WG3JZ": '02WG3JZ' from "ICD10PCS"
code "PCS 02WG3KZ": '02WG3KZ' from "ICD10PCS"
code "PCS 02WG47Z": '02WG47Z' from "ICD10PCS"
code "PCS 02WG48Z": '02WG48Z' from "ICD10PCS"
code "PCS 02WG4JZ": '02WG4JZ' from "ICD10PCS"
code "PCS 02WG4KZ": '02WG4KZ' from "ICD10PCS"
code "PCS 02WH07Z": '02WH07Z' from "ICD10PCS"
code "PCS 02WH08Z": '02WH08Z' from "ICD10PCS"
code "PCS 02WH0JZ": '02WH0JZ' from "ICD10PCS"
code "PCS 02WH0KZ": '02WH0KZ' from "ICD10PCS"
code "PCS 02WH37Z": '02WH37Z' from "ICD10PCS"
code "PCS 02WH38Z": '02WH38Z' from "ICD10PCS"
code "PCS 02WH3JZ": '02WH3JZ' from "ICD10PCS"
code "PCS 02WH3KZ": '02WH3KZ' from "ICD10PCS"
code "PCS 02WH47Z": '02WH47Z' from "ICD10PCS"
code "PCS 02WH48Z": '02WH48Z' from "ICD10PCS"
code "PCS 02WH4JZ": '02WH4JZ' from "ICD10PCS"
code "PCS 02WH4KZ": '02WH4KZ' from "ICD10PCS"
code "PCS 02WJ07Z": '02WJ07Z' from "ICD10PCS"
code "PCS 02WJ08Z": '02WJ08Z' from "ICD10PCS"
code "PCS 02WJ0JZ": '02WJ0JZ' from "ICD10PCS"
code "PCS 02WJ0KZ": '02WJ0KZ' from "ICD10PCS"
code "PCS 02WJ37Z": '02WJ37Z' from "ICD10PCS"
code "PCS 02WJ38Z": '02WJ38Z' from "ICD10PCS"
code "PCS 02WJ3JZ": '02WJ3JZ' from "ICD10PCS"
code "PCS 02WJ3KZ": '02WJ3KZ' from "ICD10PCS"
code "PCS 02WJ47Z": '02WJ47Z' from "ICD10PCS"
code "PCS 02WJ48Z": '02WJ48Z' from "ICD10PCS"
code "PCS 02WJ4JZ": '02WJ4JZ' from "ICD10PCS"
code "PCS 02WJ4KZ": '02WJ4KZ' from "ICD10PCS"
code "PCS 02WM0JZ": '02WM0JZ' from "ICD10PCS"
code "PCS 02WM4JZ": '02WM4JZ' from "ICD10PCS"
code "PCS 02WW3RZ": '02WW3RZ' from "ICD10PCS"
code "PCS 02YA0Z0": '02YA0Z0' from "ICD10PCS"
code "PCS 02YA0Z1": '02YA0Z1' from "ICD10PCS"
code "PCS 02YA0Z2": '02YA0Z2' from "ICD10PCS"
code "PCS 0JH600Z": '0JH600Z' from "ICD10PCS"
code "PCS 0JH604Z": '0JH604Z' from "ICD10PCS"
code "PCS 0JH605Z": '0JH605Z' from "ICD10PCS"
code "PCS 0JH606Z": '0JH606Z' from "ICD10PCS"
code "PCS 0JH607Z": '0JH607Z' from "ICD10PCS"
code "PCS 0JH608Z": '0JH608Z' from "ICD10PCS"
code "PCS 0JH609Z": '0JH609Z' from "ICD10PCS"
code "PCS 0JH60AZ": '0JH60AZ' from "ICD10PCS"
code "PCS 0JH60FZ": '0JH60FZ' from "ICD10PCS"
code "PCS 0JH60PZ": '0JH60PZ' from "ICD10PCS"
code "PCS 0JH630Z": '0JH630Z' from "ICD10PCS"
code "PCS 0JH634Z": '0JH634Z' from "ICD10PCS"
code "PCS 0JH635Z": '0JH635Z' from "ICD10PCS"
code "PCS 0JH636Z": '0JH636Z' from "ICD10PCS"
code "PCS 0JH637Z": '0JH637Z' from "ICD10PCS"
code "PCS 0JH638Z": '0JH638Z' from "ICD10PCS"
code "PCS 0JH639Z": '0JH639Z' from "ICD10PCS"
code "PCS 0JH63AZ": '0JH63AZ' from "ICD10PCS"
code "PCS 0JH63FZ": '0JH63FZ' from "ICD10PCS"
code "PCS 0JH63PZ": '0JH63PZ' from "ICD10PCS"
code "PCS 0JH800Z": '0JH800Z' from "ICD10PCS"
code "PCS 0JH804Z": '0JH804Z' from "ICD10PCS"
code "PCS 0JH805Z": '0JH805Z' from "ICD10PCS"
code "PCS 0JH806Z": '0JH806Z' from "ICD10PCS"
code "PCS 0JH807Z": '0JH807Z' from "ICD10PCS"
code "PCS 0JH808Z": '0JH808Z' from "ICD10PCS"
code "PCS 0JH809Z": '0JH809Z' from "ICD10PCS"
code "PCS 0JH80AZ": '0JH80AZ' from "ICD10PCS"
code "PCS 0JH80PZ": '0JH80PZ' from "ICD10PCS"
code "PCS 0JH830Z": '0JH830Z' from "ICD10PCS"
code "PCS 0JH834Z": '0JH834Z' from "ICD10PCS"
code "PCS 0JH835Z": '0JH835Z' from "ICD10PCS"
code "PCS 0JH836Z": '0JH836Z' from "ICD10PCS"
code "PCS 0JH837Z": '0JH837Z' from "ICD10PCS"
code "PCS 0JH838Z": '0JH838Z' from "ICD10PCS"
code "PCS 0JH839Z": '0JH839Z' from "ICD10PCS"
code "PCS 0JH83AZ": '0JH83AZ' from "ICD10PCS"
code "PCS 0JH83PZ": '0JH83PZ' from "ICD10PCS"
code "PCS 0JPT0FZ": '0JPT0FZ' from "ICD10PCS"
code "PCS 0JPT0PZ": '0JPT0PZ' from "ICD10PCS"
code "PCS 0JPT3FZ": '0JPT3FZ' from "ICD10PCS"
code "PCS 0JPT3PZ": '0JPT3PZ' from "ICD10PCS"
code "PCS 0JWT0FZ": '0JWT0FZ' from "ICD10PCS"
code "PCS 0JWT0PZ": '0JWT0PZ' from "ICD10PCS"
code "PCS 0JWT3FZ": '0JWT3FZ' from "ICD10PCS"
code "PCS 0JWT3PZ": '0JWT3PZ' from "ICD10PCS"
code "PCS 0JWTXFZ": '0JWTXFZ' from "ICD10PCS"
code "PCS 0JWTXPZ": '0JWTXPZ' from "ICD10PCS"
code "PCS 0W2DX0Z": '0W2DX0Z' from "ICD10PCS"
code "PCS 0W3D0ZZ": '0W3D0ZZ' from "ICD10PCS"
code "PCS 0W3D3ZZ": '0W3D3ZZ' from "ICD10PCS"
code "PCS 0W3D4ZZ": '0W3D4ZZ' from "ICD10PCS"
code "PCS 0W9D00Z": '0W9D00Z' from "ICD10PCS"
code "PCS 0W9D0ZX": '0W9D0ZX' from "ICD10PCS"
code "PCS 0W9D0ZZ": '0W9D0ZZ' from "ICD10PCS"
code "PCS 0W9D30Z": '0W9D30Z' from "ICD10PCS"
code "PCS 0W9D3ZX": '0W9D3ZX' from "ICD10PCS"
code "PCS 0W9D3ZZ": '0W9D3ZZ' from "ICD10PCS"
code "PCS 0W9D40Z": '0W9D40Z' from "ICD10PCS"
code "PCS 0W9D4ZX": '0W9D4ZX' from "ICD10PCS"
code "PCS 0W9D4ZZ": '0W9D4ZZ' from "ICD10PCS"
code "PCS 0WCD0ZZ": '0WCD0ZZ' from "ICD10PCS"
code "PCS 0WCD3ZZ": '0WCD3ZZ' from "ICD10PCS"
code "PCS 0WCD4ZZ": '0WCD4ZZ' from "ICD10PCS"
code "PCS 0WCDXZZ": '0WCDXZZ' from "ICD10PCS"
code "PCS 0WFD0ZZ": '0WFD0ZZ' from "ICD10PCS"
code "PCS 0WFD3ZZ": '0WFD3ZZ' from "ICD10PCS"
code "PCS 0WFD4ZZ": '0WFD4ZZ' from "ICD10PCS"
code "PCS 0WFDXZZ": '0WFDXZZ' from "ICD10PCS"
code "PCS 0WPD00Z": '0WPD00Z' from "ICD10PCS"
code "PCS 0WPD30Z": '0WPD30Z' from "ICD10PCS"
code "PCS 0WPD40Z": '0WPD40Z' from "ICD10PCS"
code "PCS 0WPDX0Z": '0WPDX0Z' from "ICD10PCS"
code "PCS 0WWD00Z": '0WWD00Z' from "ICD10PCS"
code "PCS 0WWD30Z": '0WWD30Z' from "ICD10PCS"
code "PCS 0WWD40Z": '0WWD40Z' from "ICD10PCS"
code "PCS 0WWDX0Z": '0WWDX0Z' from "ICD10PCS"
code "PCS 3E07016": '3E07016' from "ICD10PCS"
code "PCS 3E07017": '3E07017' from "ICD10PCS"
code "PCS 3E070GC": '3E070GC' from "ICD10PCS"
code "PCS 3E070KZ": '3E070KZ' from "ICD10PCS"
code "PCS 3E070PZ": '3E070PZ' from "ICD10PCS"
code "PCS 3E07316": '3E07316' from "ICD10PCS"
code "PCS 3E07317": '3E07317' from "ICD10PCS"
code "PCS 3E073GC": '3E073GC' from "ICD10PCS"
code "PCS 3E073KZ": '3E073KZ' from "ICD10PCS"
code "PCS 3E073PZ": '3E073PZ' from "ICD10PCS"
code "PCS 3E074GC": '3E074GC' from "ICD10PCS"
code "PCS 5A02110": '5A02110' from "ICD10PCS"
code "PCS 5A02115": '5A02115' from "ICD10PCS"
code "PCS 5A02116": '5A02116' from "ICD10PCS"
code "PCS 5A0211D": '5A0211D' from "ICD10PCS"
code "PCS 5A02210": '5A02210' from "ICD10PCS"
code "PCS 5A02215": '5A02215' from "ICD10PCS"
code "PCS 5A02216": '5A02216' from "ICD10PCS"
code "PCS 5A0221D": '5A0221D' from "ICD10PCS"
code "PCS D228DZZ": 'D228DZZ' from "ICD10PCS"
code "PCS X27339B": 'X27339B' from "ICD10PCS"
code "PCS X27439B": 'X27439B' from "ICD10PCS"
code "PCS X28F3VA": 'X28F3VA' from "ICD10PCS"
code "PCS X28F3WB": 'X28F3WB' from "ICD10PCS"
code "PCS X2C0361": 'X2C0361' from "ICD10PCS"
code "PCS X2C1361": 'X2C1361' from "ICD10PCS"
code "PCS X2C2361": 'X2C2361' from "ICD10PCS"
code "PCS X2C3361": 'X2C3361' from "ICD10PCS"
code "PCS X2H63V9": 'X2H63V9' from "ICD10PCS"
code "PCS X2HK3V9": 'X2HK3V9' from "ICD10PCS"
code "PCS X2HN37B": 'X2HN37B' from "ICD10PCS"
code "PCS X2KA30A": 'X2KA30A' from "ICD10PCS"
code "PCS X2RF032": 'X2RF032' from "ICD10PCS"
code "PCS X2RF332": 'X2RF332' from "ICD10PCS"
code "PCS X2RF432": 'X2RF432' from "ICD10PCS"
code "PCS X2RJ3RA": 'X2RJ3RA' from "ICD10PCS"
code "PCS X2U93YA": 'X2U93YA' from "ICD10PCS"
code "PCS X2V73Q7": 'X2V73Q7' from "ICD10PCS"
code "PCS XHH80HB": 'XHH80HB' from "ICD10PCS"
code "PCS XW0J3HA": 'XW0J3HA' from "ICD10PCS"
code "PCS XW0J3JA": 'XW0J3JA' from "ICD10PCS"
code "PCS XW0J3KA": 'XW0J3KA' from "ICD10PCS"
code "PCS XW0J3LA": 'XW0J3LA' from "ICD10PCS"
code "PCS XW0K3HA": 'XW0K3HA' from "ICD10PCS"
code "PCS XW0K3JA": 'XW0K3JA' from "ICD10PCS"
code "PCS XW0K3KA": 'XW0K3KA' from "ICD10PCS"
code "PCS XW0K3LA": 'XW0K3LA' from "ICD10PCS"
code "PCS XW0L3HA": 'XW0L3HA' from "ICD10PCS"
code "PCS XW0L3JA": 'XW0L3JA' from "ICD10PCS"
code "PCS XW0L3KA": 'XW0L3KA' from "ICD10PCS"
code "PCS XW0L3LA": 'XW0L3LA' from "ICD10PCS"
code "PCS XW0M3HA": 'XW0M3HA' from "ICD10PCS"
code "PCS XW0M3JA": 'XW0M3JA' from "ICD10PCS"
code "PCS XW0M3KA": 'XW0M3KA' from "ICD10PCS"
code "PCS XW0M3LA": 'XW0M3LA' from "ICD10PCS"
concept "Cardiac procedure": {
  "PCS 0210083",
  "PCS 0210088",
  "PCS 0210089",
  "PCS 021008C",
  "PCS 021008F",
  "PCS 021008W",
  "PCS 0210093",
  "PCS 0210098",
  "PCS 0210099",
  "PCS 021009C",
  "PCS 021009F",
  "PCS 021009W",
  "PCS 02100A3",
  "PCS 02100A8",
  "PCS 02100A9",
  "PCS 02100AC",
  "PCS 02100AF",
  "PCS 02100AW",
  "PCS 02100J3",
  "PCS 02100J8",
  "PCS 02100J9",
  "PCS 02100JC",
  "PCS 02100JF",
  "PCS 02100JW",
  "PCS 02100K3",
  "PCS 02100K8",
  "PCS 02100K9",
  "PCS 02100KC",
  "PCS 02100KF",
  "PCS 02100KW",
  "PCS 02100Z3",
  "PCS 02100Z8",
  "PCS 02100Z9",
  "PCS 02100ZC",
  "PCS 02100ZF",
  "PCS 0210344",
  "PCS 02103D4",
  "PCS 0210444",
  "PCS 0210483",
  "PCS 0210488",
  "PCS 0210489",
  "PCS 021048C",
  "PCS 021048F",
  "PCS 021048W",
  "PCS 0210493",
  "PCS 0210498",
  "PCS 0210499",
  "PCS 021049C",
  "PCS 021049F",
  "PCS 021049W",
  "PCS 02104A3",
  "PCS 02104A8",
  "PCS 02104A9",
  "PCS 02104AC",
  "PCS 02104AF",
  "PCS 02104AW",
  "PCS 02104D4",
  "PCS 02104J3",
  "PCS 02104J8",
  "PCS 02104J9",
  "PCS 02104JC",
  "PCS 02104JF",
  "PCS 02104JW",
  "PCS 02104K3",
  "PCS 02104K8",
  "PCS 02104K9",
  "PCS 02104KC",
  "PCS 02104KF",
  "PCS 02104KW",
  "PCS 02104Z3",
  "PCS 02104Z8",
  "PCS 02104Z9",
  "PCS 02104ZC",
  "PCS 02104ZF",
  "PCS 0211083",
  "PCS 0211088",
  "PCS 0211089",
  "PCS 021108C",
  "PCS 021108F",
  "PCS 021108W",
  "PCS 0211093",
  "PCS 0211098",
  "PCS 0211099",
  "PCS 021109C",
  "PCS 021109F",
  "PCS 021109W",
  "PCS 02110A3",
  "PCS 02110A8",
  "PCS 02110A9",
  "PCS 02110AC",
  "PCS 02110AF",
  "PCS 02110AW",
  "PCS 02110J3",
  "PCS 02110J8",
  "PCS 02110J9",
  "PCS 02110JC",
  "PCS 02110JF",
  "PCS 02110JW",
  "PCS 02110K3",
  "PCS 02110K8",
  "PCS 02110K9",
  "PCS 02110KC",
  "PCS 02110KF",
  "PCS 02110KW",
  "PCS 02110Z3",
  "PCS 02110Z8",
  "PCS 02110Z9",
  "PCS 02110ZC",
  "PCS 02110ZF",
  "PCS 0211344",
  "PCS 02113D4",
  "PCS 0211444",
  "PCS 0211483",
  "PCS 0211488",
  "PCS 0211489",
  "PCS 021148C",
  "PCS 021148F",
  "PCS 021148W",
  "PCS 0211493",
  "PCS 0211498",
  "PCS 0211499",
  "PCS 021149C",
  "PCS 021149F",
  "PCS 021149W",
  "PCS 02114A3",
  "PCS 02114A8",
  "PCS 02114A9",
  "PCS 02114AC",
  "PCS 02114AF",
  "PCS 02114AW",
  "PCS 02114D4",
  "PCS 02114J3",
  "PCS 02114J8",
  "PCS 02114J9",
  "PCS 02114JC",
  "PCS 02114JF",
  "PCS 02114JW",
  "PCS 02114K3",
  "PCS 02114K8",
  "PCS 02114K9",
  "PCS 02114KC",
  "PCS 02114KF",
  "PCS 02114KW",
  "PCS 02114Z3",
  "PCS 02114Z8",
  "PCS 02114Z9",
  "PCS 02114ZC",
  "PCS 02114ZF",
  "PCS 0212083",
  "PCS 0212088",
  "PCS 0212089",
  "PCS 021208C",
  "PCS 021208F",
  "PCS 021208W",
  "PCS 0212093",
  "PCS 0212098",
  "PCS 0212099",
  "PCS 021209C",
  "PCS 021209F",
  "PCS 021209W",
  "PCS 02120A3",
  "PCS 02120A8",
  "PCS 02120A9",
  "PCS 02120AC",
  "PCS 02120AF",
  "PCS 02120AW",
  "PCS 02120J3",
  "PCS 02120J8",
  "PCS 02120J9",
  "PCS 02120JC",
  "PCS 02120JF",
  "PCS 02120JW",
  "PCS 02120K3",
  "PCS 02120K8",
  "PCS 02120K9",
  "PCS 02120KC",
  "PCS 02120KF",
  "PCS 02120KW",
  "PCS 02120Z3",
  "PCS 02120Z8",
  "PCS 02120Z9",
  "PCS 02120ZC",
  "PCS 02120ZF",
  "PCS 0212344",
  "PCS 02123D4",
  "PCS 0212444",
  "PCS 0212483",
  "PCS 0212488",
  "PCS 0212489",
  "PCS 021248C",
  "PCS 021248F",
  "PCS 021248W",
  "PCS 0212493",
  "PCS 0212498",
  "PCS 0212499",
  "PCS 021249C",
  "PCS 021249F",
  "PCS 021249W",
  "PCS 02124A3",
  "PCS 02124A8",
  "PCS 02124A9",
  "PCS 02124AC",
  "PCS 02124AF",
  "PCS 02124AW",
  "PCS 02124D4",
  "PCS 02124J3",
  "PCS 02124J8",
  "PCS 02124J9",
  "PCS 02124JC",
  "PCS 02124JF",
  "PCS 02124JW",
  "PCS 02124K3",
  "PCS 02124K8",
  "PCS 02124K9",
  "PCS 02124KC",
  "PCS 02124KF",
  "PCS 02124KW",
  "PCS 02124Z3",
  "PCS 02124Z8",
  "PCS 02124Z9",
  "PCS 02124ZC",
  "PCS 02124ZF",
  "PCS 0213083",
  "PCS 0213088",
  "PCS 0213089",
  "PCS 021308C",
  "PCS 021308F",
  "PCS 021308W",
  "PCS 0213093",
  "PCS 0213098",
  "PCS 0213099",
  "PCS 021309C",
  "PCS 021309F",
  "PCS 021309W",
  "PCS 02130A3",
  "PCS 02130A8",
  "PCS 02130A9",
  "PCS 02130AC",
  "PCS 02130AF",
  "PCS 02130AW",
  "PCS 02130J3",
  "PCS 02130J8",
  "PCS 02130J9",
  "PCS 02130JC",
  "PCS 02130JF",
  "PCS 02130JW",
  "PCS 02130K3",
  "PCS 02130K8",
  "PCS 02130K9",
  "PCS 02130KC",
  "PCS 02130KF",
  "PCS 02130KW",
  "PCS 02130Z3",
  "PCS 02130Z8",
  "PCS 02130Z9",
  "PCS 02130ZC",
  "PCS 02130ZF",
  "PCS 0213344",
  "PCS 02133D4",
  "PCS 0213444",
  "PCS 0213483",
  "PCS 0213488",
  "PCS 0213489",
  "PCS 021348C",
  "PCS 021348F",
  "PCS 021348W",
  "PCS 0213493",
  "PCS 0213498",
  "PCS 0213499",
  "PCS 021349C",
  "PCS 021349F",
  "PCS 021349W",
  "PCS 02134A3",
  "PCS 02134A8",
  "PCS 02134A9",
  "PCS 02134AC",
  "PCS 02134AF",
  "PCS 02134AW",
  "PCS 02134D4",
  "PCS 02134J3",
  "PCS 02134J8",
  "PCS 02134J9",
  "PCS 02134JC",
  "PCS 02134JF",
  "PCS 02134JW",
  "PCS 02134K3",
  "PCS 02134K8",
  "PCS 02134K9",
  "PCS 02134KC",
  "PCS 02134KF",
  "PCS 02134KW",
  "PCS 02134Z3",
  "PCS 02134Z8",
  "PCS 02134Z9",
  "PCS 02134ZC",
  "PCS 02134ZF",
  "PCS 021608P",
  "PCS 021608Q",
  "PCS 021608R",
  "PCS 021609P",
  "PCS 021609Q",
  "PCS 021609R",
  "PCS 02160AP",
  "PCS 02160AQ",
  "PCS 02160AR",
  "PCS 02160JP",
  "PCS 02160JQ",
  "PCS 02160JR",
  "PCS 02160KP",
  "PCS 02160KQ",
  "PCS 02160KR",
  "PCS 02160Z7",
  "PCS 02160ZP",
  "PCS 02160ZQ",
  "PCS 02160ZR",
  "PCS 02163Z7",
  "PCS 021648P",
  "PCS 021648Q",
  "PCS 021648R",
  "PCS 021649P",
  "PCS 021649Q",
  "PCS 021649R",
  "PCS 02164AP",
  "PCS 02164AQ",
  "PCS 02164AR",
  "PCS 02164JP",
  "PCS 02164JQ",
  "PCS 02164JR",
  "PCS 02164KP",
  "PCS 02164KQ",
  "PCS 02164KR",
  "PCS 02164Z7",
  "PCS 02164ZP",
  "PCS 02164ZQ",
  "PCS 02164ZR",
  "PCS 021708P",
  "PCS 021708Q",
  "PCS 021708R",
  "PCS 021708S",
  "PCS 021708T",
  "PCS 021708U",
  "PCS 021709P",
  "PCS 021709Q",
  "PCS 021709R",
  "PCS 021709S",
  "PCS 021709T",
  "PCS 021709U",
  "PCS 02170AP",
  "PCS 02170AQ",
  "PCS 02170AR",
  "PCS 02170AS",
  "PCS 02170AT",
  "PCS 02170AU",
  "PCS 02170JP",
  "PCS 02170JQ",
  "PCS 02170JR",
  "PCS 02170JS",
  "PCS 02170JT",
  "PCS 02170JU",
  "PCS 02170KP",
  "PCS 02170KQ",
  "PCS 02170KR",
  "PCS 02170KS",
  "PCS 02170KT",
  "PCS 02170KU",
  "PCS 02170ZP",
  "PCS 02170ZQ",
  "PCS 02170ZR",
  "PCS 02170ZS",
  "PCS 02170ZT",
  "PCS 02170ZU",
  "PCS 02173J6",
  "PCS 021748P",
  "PCS 021748Q",
  "PCS 021748R",
  "PCS 021748S",
  "PCS 021748T",
  "PCS 021748U",
  "PCS 021749P",
  "PCS 021749Q",
  "PCS 021749R",
  "PCS 021749S",
  "PCS 021749T",
  "PCS 021749U",
  "PCS 02174AP",
  "PCS 02174AQ",
  "PCS 02174AR",
  "PCS 02174AS",
  "PCS 02174AT",
  "PCS 02174AU",
  "PCS 02174JP",
  "PCS 02174JQ",
  "PCS 02174JR",
  "PCS 02174JS",
  "PCS 02174JT",
  "PCS 02174JU",
  "PCS 02174KP",
  "PCS 02174KQ",
  "PCS 02174KR",
  "PCS 02174KS",
  "PCS 02174KT",
  "PCS 02174KU",
  "PCS 02174ZP",
  "PCS 02174ZQ",
  "PCS 02174ZR",
  "PCS 02174ZS",
  "PCS 02174ZT",
  "PCS 02174ZU",
  "PCS 021K08P",
  "PCS 021K08Q",
  "PCS 021K08R",
  "PCS 021K09P",
  "PCS 021K09Q",
  "PCS 021K09R",
  "PCS 021K0AP",
  "PCS 021K0AQ",
  "PCS 021K0AR",
  "PCS 021K0JP",
  "PCS 021K0JQ",
  "PCS 021K0JR",
  "PCS 021K0KP",
  "PCS 021K0KQ",
  "PCS 021K0KR",
  "PCS 021K0Z5",
  "PCS 021K0Z8",
  "PCS 021K0Z9",
  "PCS 021K0ZC",
  "PCS 021K0ZF",
  "PCS 021K0ZP",
  "PCS 021K0ZQ",
  "PCS 021K0ZR",
  "PCS 021K0ZW",
  "PCS 021K48P",
  "PCS 021K48Q",
  "PCS 021K48R",
  "PCS 021K49P",
  "PCS 021K49Q",
  "PCS 021K49R",
  "PCS 021K4AP",
  "PCS 021K4AQ",
  "PCS 021K4AR",
  "PCS 021K4JP",
  "PCS 021K4JQ",
  "PCS 021K4JR",
  "PCS 021K4KP",
  "PCS 021K4KQ",
  "PCS 021K4KR",
  "PCS 021K4Z5",
  "PCS 021K4Z8",
  "PCS 021K4Z9",
  "PCS 021K4ZC",
  "PCS 021K4ZF",
  "PCS 021K4ZP",
  "PCS 021K4ZQ",
  "PCS 021K4ZR",
  "PCS 021K4ZW",
  "PCS 021L08P",
  "PCS 021L08Q",
  "PCS 021L08R",
  "PCS 021L09P",
  "PCS 021L09Q",
  "PCS 021L09R",
  "PCS 021L0AP",
  "PCS 021L0AQ",
  "PCS 021L0AR",
  "PCS 021L0JP",
  "PCS 021L0JQ",
  "PCS 021L0JR",
  "PCS 021L0KP",
  "PCS 021L0KQ",
  "PCS 021L0KR",
  "PCS 021L0Z5",
  "PCS 021L0Z8",
  "PCS 021L0Z9",
  "PCS 021L0ZC",
  "PCS 021L0ZF",
  "PCS 021L0ZP",
  "PCS 021L0ZQ",
  "PCS 021L0ZR",
  "PCS 021L0ZW",
  "PCS 021L48P",
  "PCS 021L48Q",
  "PCS 021L48R",
  "PCS 021L49P",
  "PCS 021L49Q",
  "PCS 021L49R",
  "PCS 021L4AP",
  "PCS 021L4AQ",
  "PCS 021L4AR",
  "PCS 021L4JP",
  "PCS 021L4JQ",
  "PCS 021L4JR",
  "PCS 021L4KP",
  "PCS 021L4KQ",
  "PCS 021L4KR",
  "PCS 021L4Z5",
  "PCS 021L4Z8",
  "PCS 021L4Z9",
  "PCS 021L4ZC",
  "PCS 021L4ZF",
  "PCS 021L4ZP",
  "PCS 021L4ZQ",
  "PCS 021L4ZR",
  "PCS 021L4ZW",
  "PCS 024F07J",
  "PCS 024F08J",
  "PCS 024F0JJ",
  "PCS 024F0KJ",
  "PCS 024G072",
  "PCS 024G082",
  "PCS 024G0J2",
  "PCS 024G0K2",
  "PCS 024J072",
  "PCS 024J082",
  "PCS 024J0J2",
  "PCS 024J0K2",
  "PCS 02540ZZ",
  "PCS 02543ZZ",
  "PCS 02544ZZ",
  "PCS 02550ZZ",
  "PCS 02553ZZ",
  "PCS 02554ZZ",
  "PCS 02560ZZ",
  "PCS 02563ZZ",
  "PCS 02564ZZ",
  "PCS 02570ZK",
  "PCS 02570ZZ",
  "PCS 02573ZK",
  "PCS 02573ZZ",
  "PCS 02574ZK",
  "PCS 02574ZZ",
  "PCS 02580ZZ",
  "PCS 02583ZF",
  "PCS 02583ZZ",
  "PCS 02584ZZ",
  "PCS 02590ZZ",
  "PCS 02593ZZ",
  "PCS 02594ZZ",
  "PCS 025D0ZZ",
  "PCS 025D3ZZ",
  "PCS 025D4ZZ",
  "PCS 025F0ZZ",
  "PCS 025F3ZZ",
  "PCS 025F4ZZ",
  "PCS 025G0ZZ",
  "PCS 025G3ZZ",
  "PCS 025G4ZZ",
  "PCS 025H0ZZ",
  "PCS 025H3ZZ",
  "PCS 025H4ZZ",
  "PCS 025J0ZZ",
  "PCS 025J3ZZ",
  "PCS 025J4ZZ",
  "PCS 025K0ZZ",
  "PCS 025K3ZZ",
  "PCS 025K4ZZ",
  "PCS 025L0ZZ",
  "PCS 025L3ZZ",
  "PCS 025L4ZZ",
  "PCS 025M0ZZ",
  "PCS 025M3ZZ",
  "PCS 025M4ZZ",
  "PCS 025N0ZZ",
  "PCS 025N3ZZ",
  "PCS 025N4ZZ",
  "PCS 0270046",
  "PCS 027004Z",
  "PCS 0270056",
  "PCS 027005Z",
  "PCS 0270066",
  "PCS 027006Z",
  "PCS 0270076",
  "PCS 027007Z",
  "PCS 02700D6",
  "PCS 02700DZ",
  "PCS 02700E6",
  "PCS 02700EZ",
  "PCS 02700F6",
  "PCS 02700FZ",
  "PCS 02700G6",
  "PCS 02700GZ",
  "PCS 02700T6",
  "PCS 02700TZ",
  "PCS 02700Z6",
  "PCS 02700ZZ",
  "PCS 0270346",
  "PCS 027034Z",
  "PCS 0270356",
  "PCS 027035Z",
  "PCS 0270366",
  "PCS 027036Z",
  "PCS 0270376",
  "PCS 027037Z",
  "PCS 02703D6",
  "PCS 02703DZ",
  "PCS 02703E6",
  "PCS 02703EZ",
  "PCS 02703F6",
  "PCS 02703FZ",
  "PCS 02703G6",
  "PCS 02703GZ",
  "PCS 02703T6",
  "PCS 02703TZ",
  "PCS 02703Z6",
  "PCS 02703ZZ",
  "PCS 0270446",
  "PCS 027044Z",
  "PCS 0270456",
  "PCS 027045Z",
  "PCS 0270466",
  "PCS 027046Z",
  "PCS 0270476",
  "PCS 027047Z",
  "PCS 02704D6",
  "PCS 02704DZ",
  "PCS 02704E6",
  "PCS 02704EZ",
  "PCS 02704F6",
  "PCS 02704FZ",
  "PCS 02704G6",
  "PCS 02704GZ",
  "PCS 02704T6",
  "PCS 02704TZ",
  "PCS 02704Z6",
  "PCS 02704ZZ",
  "PCS 0271046",
  "PCS 027104Z",
  "PCS 0271056",
  "PCS 027105Z",
  "PCS 0271066",
  "PCS 027106Z",
  "PCS 0271076",
  "PCS 027107Z",
  "PCS 02710D6",
  "PCS 02710DZ",
  "PCS 02710E6",
  "PCS 02710EZ",
  "PCS 02710F6",
  "PCS 02710FZ",
  "PCS 02710G6",
  "PCS 02710GZ",
  "PCS 02710T6",
  "PCS 02710TZ",
  "PCS 02710Z6",
  "PCS 02710ZZ",
  "PCS 0271346",
  "PCS 027134Z",
  "PCS 0271356",
  "PCS 027135Z",
  "PCS 0271366",
  "PCS 027136Z",
  "PCS 0271376",
  "PCS 027137Z",
  "PCS 02713D6",
  "PCS 02713DZ",
  "PCS 02713E6",
  "PCS 02713EZ",
  "PCS 02713F6",
  "PCS 02713FZ",
  "PCS 02713G6",
  "PCS 02713GZ",
  "PCS 02713T6",
  "PCS 02713TZ",
  "PCS 02713Z6",
  "PCS 02713ZZ",
  "PCS 0271446",
  "PCS 027144Z",
  "PCS 0271456",
  "PCS 027145Z",
  "PCS 0271466",
  "PCS 027146Z",
  "PCS 0271476",
  "PCS 027147Z",
  "PCS 02714D6",
  "PCS 02714DZ",
  "PCS 02714E6",
  "PCS 02714EZ",
  "PCS 02714F6",
  "PCS 02714FZ",
  "PCS 02714G6",
  "PCS 02714GZ",
  "PCS 02714T6",
  "PCS 02714TZ",
  "PCS 02714Z6",
  "PCS 02714ZZ",
  "PCS 0272046",
  "PCS 027204Z",
  "PCS 0272056",
  "PCS 027205Z",
  "PCS 0272066",
  "PCS 027206Z",
  "PCS 0272076",
  "PCS 027207Z",
  "PCS 02720D6",
  "PCS 02720DZ",
  "PCS 02720E6",
  "PCS 02720EZ",
  "PCS 02720F6",
  "PCS 02720FZ",
  "PCS 02720G6",
  "PCS 02720GZ",
  "PCS 02720T6",
  "PCS 02720TZ",
  "PCS 02720Z6",
  "PCS 02720ZZ",
  "PCS 0272346",
  "PCS 027234Z",
  "PCS 0272356",
  "PCS 027235Z",
  "PCS 0272366",
  "PCS 027236Z",
  "PCS 0272376",
  "PCS 027237Z",
  "PCS 02723D6",
  "PCS 02723DZ",
  "PCS 02723E6",
  "PCS 02723EZ",
  "PCS 02723F6",
  "PCS 02723FZ",
  "PCS 02723G6",
  "PCS 02723GZ",
  "PCS 02723T6",
  "PCS 02723TZ",
  "PCS 02723Z6",
  "PCS 02723ZZ",
  "PCS 0272446",
  "PCS 027244Z",
  "PCS 0272456",
  "PCS 027245Z",
  "PCS 0272466",
  "PCS 027246Z",
  "PCS 0272476",
  "PCS 027247Z",
  "PCS 02724D6",
  "PCS 02724DZ",
  "PCS 02724E6",
  "PCS 02724EZ",
  "PCS 02724F6",
  "PCS 02724FZ",
  "PCS 02724G6",
  "PCS 02724GZ",
  "PCS 02724T6",
  "PCS 02724TZ",
  "PCS 02724Z6",
  "PCS 02724ZZ",
  "PCS 0273046",
  "PCS 027304Z",
  "PCS 0273056",
  "PCS 027305Z",
  "PCS 0273066",
  "PCS 027306Z",
  "PCS 0273076",
  "PCS 027307Z",
  "PCS 02730D6",
  "PCS 02730DZ",
  "PCS 02730E6",
  "PCS 02730EZ",
  "PCS 02730F6",
  "PCS 02730FZ",
  "PCS 02730G6",
  "PCS 02730GZ",
  "PCS 02730T6",
  "PCS 02730TZ",
  "PCS 02730Z6",
  "PCS 02730ZZ",
  "PCS 0273346",
  "PCS 027334Z",
  "PCS 0273356",
  "PCS 027335Z",
  "PCS 0273366",
  "PCS 027336Z",
  "PCS 0273376",
  "PCS 027337Z",
  "PCS 02733D6",
  "PCS 02733DZ",
  "PCS 02733E6",
  "PCS 02733EZ",
  "PCS 02733F6",
  "PCS 02733FZ",
  "PCS 02733G6",
  "PCS 02733GZ",
  "PCS 02733T6",
  "PCS 02733TZ",
  "PCS 02733Z6",
  "PCS 02733ZZ",
  "PCS 0273446",
  "PCS 027344Z",
  "PCS 0273456",
  "PCS 027345Z",
  "PCS 0273466",
  "PCS 027346Z",
  "PCS 0273476",
  "PCS 027347Z",
  "PCS 02734D6",
  "PCS 02734DZ",
  "PCS 02734E6",
  "PCS 02734EZ",
  "PCS 02734F6",
  "PCS 02734FZ",
  "PCS 02734G6",
  "PCS 02734GZ",
  "PCS 02734T6",
  "PCS 02734TZ",
  "PCS 02734Z6",
  "PCS 02734ZZ",
  "PCS 027F04Z",
  "PCS 027F0DZ",
  "PCS 027F0ZZ",
  "PCS 027F34Z",
  "PCS 027F3DZ",
  "PCS 027F3ZZ",
  "PCS 027F44Z",
  "PCS 027F4DZ",
  "PCS 027F4ZZ",
  "PCS 027G04Z",
  "PCS 027G0DZ",
  "PCS 027G0ZZ",
  "PCS 027G34Z",
  "PCS 027G3DZ",
  "PCS 027G3ZZ",
  "PCS 027G44Z",
  "PCS 027G4DZ",
  "PCS 027G4ZZ",
  "PCS 027H04Z",
  "PCS 027H0DZ",
  "PCS 027H0ZZ",
  "PCS 027H34Z",
  "PCS 027H3DZ",
  "PCS 027H3ZZ",
  "PCS 027H44Z",
  "PCS 027H4DZ",
  "PCS 027H4ZZ",
  "PCS 027J04Z",
  "PCS 027J0DZ",
  "PCS 027J0ZZ",
  "PCS 027J34Z",
  "PCS 027J3DZ",
  "PCS 027J3ZZ",
  "PCS 027J44Z",
  "PCS 027J4DZ",
  "PCS 027J4ZZ",
  "PCS 027K04Z",
  "PCS 027K0DZ",
  "PCS 027K0ZZ",
  "PCS 027K34Z",
  "PCS 027K3DZ",
  "PCS 027K3ZZ",
  "PCS 027K44Z",
  "PCS 027K4DZ",
  "PCS 027K4ZZ",
  "PCS 027L04Z",
  "PCS 027L0DZ",
  "PCS 027L0ZZ",
  "PCS 027L34Z",
  "PCS 027L3DZ",
  "PCS 027L3ZZ",
  "PCS 027L44Z",
  "PCS 027L4DZ",
  "PCS 027L4ZZ",
  "PCS 027P04Z",
  "PCS 027P0DZ",
  "PCS 027P0ZZ",
  "PCS 027P34Z",
  "PCS 027P3DZ",
  "PCS 027P3ZZ",
  "PCS 027P44Z",
  "PCS 027P4DZ",
  "PCS 027P4ZZ",
  "PCS 027Q04Z",
  "PCS 027Q0DZ",
  "PCS 027Q0ZZ",
  "PCS 027Q34Z",
  "PCS 027Q3DZ",
  "PCS 027Q3ZZ",
  "PCS 027Q44Z",
  "PCS 027Q4DZ",
  "PCS 027Q4ZZ",
  "PCS 027R04Z",
  "PCS 027R0DZ",
  "PCS 027R0ZZ",
  "PCS 027R34Z",
  "PCS 027R3DZ",
  "PCS 027R3ZZ",
  "PCS 027R44Z",
  "PCS 027R4DZ",
  "PCS 027R4ZZ",
  "PCS 02880ZZ",
  "PCS 02883ZZ",
  "PCS 02884ZZ",
  "PCS 02890ZZ",
  "PCS 02893ZZ",
  "PCS 02894ZZ",
  "PCS 028D0ZZ",
  "PCS 028D3ZZ",
  "PCS 028D4ZZ",
  "PCS 02B40ZZ",
  "PCS 02B43ZZ",
  "PCS 02B44ZZ",
  "PCS 02B50ZZ",
  "PCS 02B53ZZ",
  "PCS 02B54ZZ",
  "PCS 02B60ZZ",
  "PCS 02B63ZZ",
  "PCS 02B64ZZ",
  "PCS 02B70ZK",
  "PCS 02B70ZZ",
  "PCS 02B73ZK",
  "PCS 02B73ZZ",
  "PCS 02B74ZK",
  "PCS 02B74ZZ",
  "PCS 02B80ZZ",
  "PCS 02B83ZZ",
  "PCS 02B84ZZ",
  "PCS 02B90ZZ",
  "PCS 02B93ZZ",
  "PCS 02B94ZZ",
  "PCS 02BD0ZZ",
  "PCS 02BD3ZZ",
  "PCS 02BD4ZZ",
  "PCS 02BF0ZZ",
  "PCS 02BF3ZZ",
  "PCS 02BF4ZZ",
  "PCS 02BG0ZZ",
  "PCS 02BG3ZZ",
  "PCS 02BG4ZZ",
  "PCS 02BH0ZZ",
  "PCS 02BH3ZZ",
  "PCS 02BH4ZZ",
  "PCS 02BJ0ZZ",
  "PCS 02BJ3ZZ",
  "PCS 02BJ4ZZ",
  "PCS 02BK0ZZ",
  "PCS 02BK3ZZ",
  "PCS 02BK4ZZ",
  "PCS 02BL0ZZ",
  "PCS 02BL3ZZ",
  "PCS 02BL4ZZ",
  "PCS 02BM0ZZ",
  "PCS 02BM3ZZ",
  "PCS 02BM4ZZ",
  "PCS 02BN0ZZ",
  "PCS 02BN3ZZ",
  "PCS 02BN4ZZ",
  "PCS 02C00Z6",
  "PCS 02C00ZZ",
  "PCS 02C03Z6",
  "PCS 02C03Z7",
  "PCS 02C03ZZ",
  "PCS 02C04Z6",
  "PCS 02C04ZZ",
  "PCS 02C10Z6",
  "PCS 02C10ZZ",
  "PCS 02C13Z6",
  "PCS 02C13Z7",
  "PCS 02C13ZZ",
  "PCS 02C14Z6",
  "PCS 02C14ZZ",
  "PCS 02C20Z6",
  "PCS 02C20ZZ",
  "PCS 02C23Z6",
  "PCS 02C23Z7",
  "PCS 02C23ZZ",
  "PCS 02C24Z6",
  "PCS 02C24ZZ",
  "PCS 02C30Z6",
  "PCS 02C30ZZ",
  "PCS 02C33Z6",
  "PCS 02C33Z7",
  "PCS 02C33ZZ",
  "PCS 02C34Z6",
  "PCS 02C34ZZ",
  "PCS 02C40ZZ",
  "PCS 02C43ZZ",
  "PCS 02C44ZZ",
  "PCS 02C50ZZ",
  "PCS 02C53ZZ",
  "PCS 02C54ZZ",
  "PCS 02C60ZZ",
  "PCS 02C63ZZ",
  "PCS 02C64ZZ",
  "PCS 02C70ZZ",
  "PCS 02C73ZZ",
  "PCS 02C74ZZ",
  "PCS 02C80ZZ",
  "PCS 02C83ZZ",
  "PCS 02C84ZZ",
  "PCS 02C90ZZ",
  "PCS 02C93ZZ",
  "PCS 02C94ZZ",
  "PCS 02CD0ZZ",
  "PCS 02CD3ZZ",
  "PCS 02CD4ZZ",
  "PCS 02CF0ZZ",
  "PCS 02CF3ZZ",
  "PCS 02CF4ZZ",
  "PCS 02CG0ZZ",
  "PCS 02CG3ZZ",
  "PCS 02CG4ZZ",
  "PCS 02CH0ZZ",
  "PCS 02CH3ZZ",
  "PCS 02CH4ZZ",
  "PCS 02CJ0ZZ",
  "PCS 02CJ3ZZ",
  "PCS 02CJ4ZZ",
  "PCS 02CK0ZZ",
  "PCS 02CK3ZZ",
  "PCS 02CK4ZZ",
  "PCS 02CL0ZZ",
  "PCS 02CL3ZZ",
  "PCS 02CL4ZZ",
  "PCS 02CM0ZZ",
  "PCS 02CM3ZZ",
  "PCS 02CM4ZZ",
  "PCS 02CN0ZZ",
  "PCS 02CN3ZZ",
  "PCS 02CN4ZZ",
  "PCS 02CP0ZZ",
  "PCS 02CP3ZZ",
  "PCS 02CP4ZZ",
  "PCS 02CQ0ZZ",
  "PCS 02CQ3ZZ",
  "PCS 02CQ4ZZ",
  "PCS 02CR0ZZ",
  "PCS 02CR3ZZ",
  "PCS 02CR4ZZ",
  "PCS 02F03ZZ",
  "PCS 02F13ZZ",
  "PCS 02F23ZZ",
  "PCS 02F33ZZ",
  "PCS 02FN0ZZ",
  "PCS 02FN3ZZ",
  "PCS 02FN4ZZ",
  "PCS 02FNXZZ",
  "PCS 02FP3Z0",
  "PCS 02FP3ZZ",
  "PCS 02FQ3Z0",
  "PCS 02FQ3ZZ",
  "PCS 02FR3Z0",
  "PCS 02FR3ZZ",
  "PCS 02H00DZ",
  "PCS 02H00YZ",
  "PCS 02H03DZ",
  "PCS 02H03YZ",
  "PCS 02H04DZ",
  "PCS 02H04YZ",
  "PCS 02H10DZ",
  "PCS 02H10YZ",
  "PCS 02H13DZ",
  "PCS 02H13YZ",
  "PCS 02H14DZ",
  "PCS 02H14YZ",
  "PCS 02H20DZ",
  "PCS 02H20YZ",
  "PCS 02H23DZ",
  "PCS 02H23YZ",
  "PCS 02H24DZ",
  "PCS 02H24YZ",
  "PCS 02H30DZ",
  "PCS 02H30YZ",
  "PCS 02H33DZ",
  "PCS 02H33YZ",
  "PCS 02H34DZ",
  "PCS 02H34YZ",
  "PCS 02H40JZ",
  "PCS 02H40KZ",
  "PCS 02H40MZ",
  "PCS 02H40NZ",
  "PCS 02H43JZ",
  "PCS 02H43KZ",
  "PCS 02H43MZ",
  "PCS 02H43NZ",
  "PCS 02H44JZ",
  "PCS 02H44KZ",
  "PCS 02H44MZ",
  "PCS 02H44NZ",
  "PCS 02H60JZ",
  "PCS 02H60KZ",
  "PCS 02H60MZ",
  "PCS 02H60NZ",
  "PCS 02H63JZ",
  "PCS 02H63KZ",
  "PCS 02H63MZ",
  "PCS 02H63NZ",
  "PCS 02H64JZ",
  "PCS 02H64KZ",
  "PCS 02H64MZ",
  "PCS 02H64NZ",
  "PCS 02H70JZ",
  "PCS 02H70KZ",
  "PCS 02H70MZ",
  "PCS 02H70NZ",
  "PCS 02H73JZ",
  "PCS 02H73KZ",
  "PCS 02H73MZ",
  "PCS 02H73NZ",
  "PCS 02H74JZ",
  "PCS 02H74KZ",
  "PCS 02H74MZ",
  "PCS 02H74NZ",
  "PCS 02HA0QZ",
  "PCS 02HA0RJ",
  "PCS 02HA0RS",
  "PCS 02HA0RZ",
  "PCS 02HA3QZ",
  "PCS 02HA3RJ",
  "PCS 02HA3RS",
  "PCS 02HA3RZ",
  "PCS 02HA4QZ",
  "PCS 02HA4RJ",
  "PCS 02HA4RS",
  "PCS 02HA4RZ",
  "PCS 02HK0JZ",
  "PCS 02HK0KZ",
  "PCS 02HK0MZ",
  "PCS 02HK0NZ",
  "PCS 02HK3JZ",
  "PCS 02HK3KZ",
  "PCS 02HK3MZ",
  "PCS 02HK3NZ",
  "PCS 02HK4JZ",
  "PCS 02HK4KZ",
  "PCS 02HK4MZ",
  "PCS 02HK4NZ",
  "PCS 02HL0JZ",
  "PCS 02HL0KZ",
  "PCS 02HL0MZ",
  "PCS 02HL0NZ",
  "PCS 02HL3JZ",
  "PCS 02HL3KZ",
  "PCS 02HL3MZ",
  "PCS 02HL3NZ",
  "PCS 02HL4JZ",
  "PCS 02HL4KZ",
  "PCS 02HL4MZ",
  "PCS 02HL4NZ",
  "PCS 02HN0JZ",
  "PCS 02HN0KZ",
  "PCS 02HN0MZ",
  "PCS 02HN3JZ",
  "PCS 02HN3KZ",
  "PCS 02HN3MZ",
  "PCS 02HN4JZ",
  "PCS 02HN4KZ",
  "PCS 02HN4MZ",
  "PCS 02HW3RZ",
  "PCS 02L70CK",
  "PCS 02L70DK",
  "PCS 02L70ZK",
  "PCS 02L73CK",
  "PCS 02L73DK",
  "PCS 02L73ZK",
  "PCS 02L74CK",
  "PCS 02L74DK",
  "PCS 02L74ZK",
  "PCS 02N00ZZ",
  "PCS 02N03ZZ",
  "PCS 02N04ZZ",
  "PCS 02N10ZZ",
  "PCS 02N13ZZ",
  "PCS 02N14ZZ",
  "PCS 02N20ZZ",
  "PCS 02N23ZZ",
  "PCS 02N24ZZ",
  "PCS 02N30ZZ",
  "PCS 02N33ZZ",
  "PCS 02N34ZZ",
  "PCS 02N40ZZ",
  "PCS 02N43ZZ",
  "PCS 02N44ZZ",
  "PCS 02N50ZZ",
  "PCS 02N53ZZ",
  "PCS 02N54ZZ",
  "PCS 02N60ZZ",
  "PCS 02N63ZZ",
  "PCS 02N64ZZ",
  "PCS 02N70ZZ",
  "PCS 02N73ZZ",
  "PCS 02N74ZZ",
  "PCS 02N80ZZ",
  "PCS 02N83ZZ",
  "PCS 02N84ZZ",
  "PCS 02N90ZZ",
  "PCS 02N93ZZ",
  "PCS 02N94ZZ",
  "PCS 02ND0ZZ",
  "PCS 02ND3ZZ",
  "PCS 02ND4ZZ",
  "PCS 02NF0ZZ",
  "PCS 02NF3ZZ",
  "PCS 02NF4ZZ",
  "PCS 02NG0ZZ",
  "PCS 02NG3ZZ",
  "PCS 02NG4ZZ",
  "PCS 02NH0ZZ",
  "PCS 02NH3ZZ",
  "PCS 02NH4ZZ",
  "PCS 02NJ0ZZ",
  "PCS 02NJ3ZZ",
  "PCS 02NJ4ZZ",
  "PCS 02NK0ZZ",
  "PCS 02NK3ZZ",
  "PCS 02NK4ZZ",
  "PCS 02NL0ZZ",
  "PCS 02NL3ZZ",
  "PCS 02NL4ZZ",
  "PCS 02NM0ZZ",
  "PCS 02NM3ZZ",
  "PCS 02NM4ZZ",
  "PCS 02NN0ZZ",
  "PCS 02NN3ZZ",
  "PCS 02NN4ZZ",
  "PCS 02NP0ZZ",
  "PCS 02NP3ZZ",
  "PCS 02NP4ZZ",
  "PCS 02NQ0ZZ",
  "PCS 02NQ3ZZ",
  "PCS 02NQ4ZZ",
  "PCS 02NR0ZZ",
  "PCS 02NR3ZZ",
  "PCS 02NR4ZZ",
  "PCS 02PA0MZ",
  "PCS 02PA0NZ",
  "PCS 02PA0QZ",
  "PCS 02PA0RS",
  "PCS 02PA0RZ",
  "PCS 02PA3MZ",
  "PCS 02PA3NZ",
  "PCS 02PA3QZ",
  "PCS 02PA3RS",
  "PCS 02PA3RZ",
  "PCS 02PA4MZ",
  "PCS 02PA4NZ",
  "PCS 02PA4QZ",
  "PCS 02PA4RS",
  "PCS 02PA4RZ",
  "PCS 02PAXMZ",
  "PCS 02PW3RZ",
  "PCS 02Q00ZZ",
  "PCS 02Q03ZZ",
  "PCS 02Q04ZZ",
  "PCS 02Q10ZZ",
  "PCS 02Q13ZZ",
  "PCS 02Q14ZZ",
  "PCS 02Q20ZZ",
  "PCS 02Q23ZZ",
  "PCS 02Q24ZZ",
  "PCS 02Q30ZZ",
  "PCS 02Q33ZZ",
  "PCS 02Q34ZZ",
  "PCS 02Q40ZZ",
  "PCS 02Q43ZZ",
  "PCS 02Q44ZZ",
  "PCS 02Q50ZZ",
  "PCS 02Q53ZZ",
  "PCS 02Q54ZZ",
  "PCS 02Q60ZZ",
  "PCS 02Q63ZZ",
  "PCS 02Q64ZZ",
  "PCS 02Q70ZZ",
  "PCS 02Q73ZZ",
  "PCS 02Q74ZZ",
  "PCS 02Q80ZZ",
  "PCS 02Q83ZZ",
  "PCS 02Q84ZZ",
  "PCS 02Q90ZZ",
  "PCS 02Q93ZZ",
  "PCS 02Q94ZZ",
  "PCS 02QA0ZZ",
  "PCS 02QA3ZZ",
  "PCS 02QA4ZZ",
  "PCS 02QB0ZZ",
  "PCS 02QB3ZZ",
  "PCS 02QB4ZZ",
  "PCS 02QC0ZZ",
  "PCS 02QC3ZZ",
  "PCS 02QC4ZZ",
  "PCS 02QD0ZZ",
  "PCS 02QD3ZZ",
  "PCS 02QD4ZZ",
  "PCS 02QF0ZJ",
  "PCS 02QF0ZZ",
  "PCS 02QF3ZJ",
  "PCS 02QF3ZZ",
  "PCS 02QF4ZJ",
  "PCS 02QF4ZZ",
  "PCS 02QG0ZE",
  "PCS 02QG0ZZ",
  "PCS 02QG3ZE",
  "PCS 02QG3ZZ",
  "PCS 02QG4ZE",
  "PCS 02QG4ZZ",
  "PCS 02QH0ZZ",
  "PCS 02QH3ZZ",
  "PCS 02QH4ZZ",
  "PCS 02QJ0ZG",
  "PCS 02QJ0ZZ",
  "PCS 02QJ3ZG",
  "PCS 02QJ3ZZ",
  "PCS 02QJ4ZG",
  "PCS 02QJ4ZZ",
  "PCS 02QK0ZZ",
  "PCS 02QK3ZZ",
  "PCS 02QK4ZZ",
  "PCS 02QL0ZZ",
  "PCS 02QL3ZZ",
  "PCS 02QL4ZZ",
  "PCS 02QM0ZZ",
  "PCS 02QM3ZZ",
  "PCS 02QM4ZZ",
  "PCS 02QN0ZZ",
  "PCS 02QN3ZZ",
  "PCS 02QN4ZZ",
  "PCS 02R507Z",
  "PCS 02R508Z",
  "PCS 02R50JZ",
  "PCS 02R50KZ",
  "PCS 02R547Z",
  "PCS 02R548Z",
  "PCS 02R54JZ",
  "PCS 02R54KZ",
  "PCS 02R607Z",
  "PCS 02R608Z",
  "PCS 02R60JZ",
  "PCS 02R60KZ",
  "PCS 02R647Z",
  "PCS 02R648Z",
  "PCS 02R64JZ",
  "PCS 02R64KZ",
  "PCS 02R707Z",
  "PCS 02R708Z",
  "PCS 02R70JZ",
  "PCS 02R70KZ",
  "PCS 02R747Z",
  "PCS 02R748Z",
  "PCS 02R74JZ",
  "PCS 02R74KZ",
  "PCS 02R907Z",
  "PCS 02R908Z",
  "PCS 02R90JZ",
  "PCS 02R90KZ",
  "PCS 02R947Z",
  "PCS 02R948Z",
  "PCS 02R94JZ",
  "PCS 02R94KZ",
  "PCS 02RA0LZ",
  "PCS 02RA0MZ",
  "PCS 02RD07Z",
  "PCS 02RD08Z",
  "PCS 02RD0JZ",
  "PCS 02RD0KZ",
  "PCS 02RD47Z",
  "PCS 02RD48Z",
  "PCS 02RD4JZ",
  "PCS 02RD4KZ",
  "PCS 02RF07Z",
  "PCS 02RF08N",
  "PCS 02RF08Z",
  "PCS 02RF0JZ",
  "PCS 02RF0KZ",
  "PCS 02RF37H",
  "PCS 02RF37Z",
  "PCS 02RF38H",
  "PCS 02RF38N",
  "PCS 02RF38Z",
  "PCS 02RF3JH",
  "PCS 02RF3JZ",
  "PCS 02RF3KH",
  "PCS 02RF3KZ",
  "PCS 02RF47Z",
  "PCS 02RF48N",
  "PCS 02RF48Z",
  "PCS 02RF4JZ",
  "PCS 02RF4KZ",
  "PCS 02RG07Z",
  "PCS 02RG08Z",
  "PCS 02RG0JZ",
  "PCS 02RG0KZ",
  "PCS 02RG37H",
  "PCS 02RG37Z",
  "PCS 02RG38H",
  "PCS 02RG38Z",
  "PCS 02RG3JH",
  "PCS 02RG3JZ",
  "PCS 02RG3KH",
  "PCS 02RG3KZ",
  "PCS 02RG47Z",
  "PCS 02RG48Z",
  "PCS 02RG4JZ",
  "PCS 02RG4KZ",
  "PCS 02RH07Z",
  "PCS 02RH08Z",
  "PCS 02RH0JZ",
  "PCS 02RH0KZ",
  "PCS 02RH37H",
  "PCS 02RH37Z",
  "PCS 02RH38H",
  "PCS 02RH38L",
  "PCS 02RH38M",
  "PCS 02RH38Z",
  "PCS 02RH3JH",
  "PCS 02RH3JZ",
  "PCS 02RH3KH",
  "PCS 02RH3KZ",
  "PCS 02RH47Z",
  "PCS 02RH48Z",
  "PCS 02RH4JZ",
  "PCS 02RH4KZ",
  "PCS 02RJ07Z",
  "PCS 02RJ08Z",
  "PCS 02RJ0JZ",
  "PCS 02RJ0KZ",
  "PCS 02RJ37H",
  "PCS 02RJ37Z",
  "PCS 02RJ38H",
  "PCS 02RJ38Z",
  "PCS 02RJ3JH",
  "PCS 02RJ3JZ",
  "PCS 02RJ3KH",
  "PCS 02RJ3KZ",
  "PCS 02RJ47Z",
  "PCS 02RJ48Z",
  "PCS 02RJ4JZ",
  "PCS 02RJ4KZ",
  "PCS 02RK07Z",
  "PCS 02RK08Z",
  "PCS 02RK0JZ",
  "PCS 02RK0KZ",
  "PCS 02RK47Z",
  "PCS 02RK48Z",
  "PCS 02RK4JZ",
  "PCS 02RK4KZ",
  "PCS 02RL07Z",
  "PCS 02RL08Z",
  "PCS 02RL0JZ",
  "PCS 02RL0KZ",
  "PCS 02RL47Z",
  "PCS 02RL48Z",
  "PCS 02RL4JZ",
  "PCS 02RL4KZ",
  "PCS 02RM07Z",
  "PCS 02RM08Z",
  "PCS 02RM0JZ",
  "PCS 02RM0KZ",
  "PCS 02RM47Z",
  "PCS 02RM48Z",
  "PCS 02RM4JZ",
  "PCS 02RM4KZ",
  "PCS 02RN07Z",
  "PCS 02RN08Z",
  "PCS 02RN0JZ",
  "PCS 02RN0KZ",
  "PCS 02RN47Z",
  "PCS 02RN48Z",
  "PCS 02RN4JZ",
  "PCS 02RN4KZ",
  "PCS 02S00ZZ",
  "PCS 02S10ZZ",
  "PCS 02T50ZZ",
  "PCS 02T53ZZ",
  "PCS 02T54ZZ",
  "PCS 02T80ZZ",
  "PCS 02T83ZZ",
  "PCS 02T84ZZ",
  "PCS 02T90ZZ",
  "PCS 02T93ZZ",
  "PCS 02T94ZZ",
  "PCS 02TD0ZZ",
  "PCS 02TD3ZZ",
  "PCS 02TD4ZZ",
  "PCS 02TH0ZZ",
  "PCS 02TH3ZZ",
  "PCS 02TH4ZZ",
  "PCS 02TM0ZZ",
  "PCS 02TM3ZZ",
  "PCS 02TM4ZZ",
  "PCS 02TN0ZZ",
  "PCS 02TN3ZZ",
  "PCS 02TN4ZZ",
  "PCS 02U007Z",
  "PCS 02U008Z",
  "PCS 02U00JZ",
  "PCS 02U00KZ",
  "PCS 02U037Z",
  "PCS 02U038Z",
  "PCS 02U03JZ",
  "PCS 02U03KZ",
  "PCS 02U047Z",
  "PCS 02U048Z",
  "PCS 02U04JZ",
  "PCS 02U04KZ",
  "PCS 02U107Z",
  "PCS 02U108Z",
  "PCS 02U10JZ",
  "PCS 02U10KZ",
  "PCS 02U137Z",
  "PCS 02U138Z",
  "PCS 02U13JZ",
  "PCS 02U13KZ",
  "PCS 02U147Z",
  "PCS 02U148Z",
  "PCS 02U14JZ",
  "PCS 02U14KZ",
  "PCS 02U207Z",
  "PCS 02U208Z",
  "PCS 02U20JZ",
  "PCS 02U20KZ",
  "PCS 02U237Z",
  "PCS 02U238Z",
  "PCS 02U23JZ",
  "PCS 02U23KZ",
  "PCS 02U247Z",
  "PCS 02U248Z",
  "PCS 02U24JZ",
  "PCS 02U24KZ",
  "PCS 02U307Z",
  "PCS 02U308Z",
  "PCS 02U30JZ",
  "PCS 02U30KZ",
  "PCS 02U337Z",
  "PCS 02U338Z",
  "PCS 02U33JZ",
  "PCS 02U33KZ",
  "PCS 02U347Z",
  "PCS 02U348Z",
  "PCS 02U34JZ",
  "PCS 02U34KZ",
  "PCS 02U507Z",
  "PCS 02U508Z",
  "PCS 02U50JZ",
  "PCS 02U50KZ",
  "PCS 02U537Z",
  "PCS 02U538Z",
  "PCS 02U53JZ",
  "PCS 02U53KZ",
  "PCS 02U547Z",
  "PCS 02U548Z",
  "PCS 02U54JZ",
  "PCS 02U54KZ",
  "PCS 02U607Z",
  "PCS 02U608Z",
  "PCS 02U60JZ",
  "PCS 02U60KZ",
  "PCS 02U637Z",
  "PCS 02U638Z",
  "PCS 02U63JZ",
  "PCS 02U63KZ",
  "PCS 02U647Z",
  "PCS 02U648Z",
  "PCS 02U64JZ",
  "PCS 02U64KZ",
  "PCS 02U707Z",
  "PCS 02U708Z",
  "PCS 02U70JZ",
  "PCS 02U70KZ",
  "PCS 02U737Z",
  "PCS 02U738Z",
  "PCS 02U73JZ",
  "PCS 02U73KZ",
  "PCS 02U747Z",
  "PCS 02U748Z",
  "PCS 02U74JZ",
  "PCS 02U74KZ",
  "PCS 02U907Z",
  "PCS 02U908Z",
  "PCS 02U90JZ",
  "PCS 02U90KZ",
  "PCS 02U937Z",
  "PCS 02U938Z",
  "PCS 02U93JZ",
  "PCS 02U93KZ",
  "PCS 02U947Z",
  "PCS 02U948Z",
  "PCS 02U94JZ",
  "PCS 02U94KZ",
  "PCS 02UA07Z",
  "PCS 02UA08Z",
  "PCS 02UA0JZ",
  "PCS 02UA0KZ",
  "PCS 02UA37Z",
  "PCS 02UA38Z",
  "PCS 02UA3JZ",
  "PCS 02UA3KZ",
  "PCS 02UA47Z",
  "PCS 02UA48Z",
  "PCS 02UA4JZ",
  "PCS 02UA4KZ",
  "PCS 02UD07Z",
  "PCS 02UD08Z",
  "PCS 02UD0JZ",
  "PCS 02UD0KZ",
  "PCS 02UD37Z",
  "PCS 02UD38Z",
  "PCS 02UD3JZ",
  "PCS 02UD3KZ",
  "PCS 02UD47Z",
  "PCS 02UD48Z",
  "PCS 02UD4JZ",
  "PCS 02UD4KZ",
  "PCS 02UF07J",
  "PCS 02UF07Z",
  "PCS 02UF08J",
  "PCS 02UF08Z",
  "PCS 02UF0JJ",
  "PCS 02UF0JZ",
  "PCS 02UF0KJ",
  "PCS 02UF0KZ",
  "PCS 02UF37J",
  "PCS 02UF37Z",
  "PCS 02UF38J",
  "PCS 02UF38Z",
  "PCS 02UF3JJ",
  "PCS 02UF3JZ",
  "PCS 02UF3KJ",
  "PCS 02UF3KZ",
  "PCS 02UF47J",
  "PCS 02UF47Z",
  "PCS 02UF48J",
  "PCS 02UF48Z",
  "PCS 02UF4JJ",
  "PCS 02UF4JZ",
  "PCS 02UF4KJ",
  "PCS 02UF4KZ",
  "PCS 02UG07E",
  "PCS 02UG07Z",
  "PCS 02UG08E",
  "PCS 02UG08Z",
  "PCS 02UG0JE",
  "PCS 02UG0JZ",
  "PCS 02UG0KE",
  "PCS 02UG0KZ",
  "PCS 02UG37E",
  "PCS 02UG37Z",
  "PCS 02UG38E",
  "PCS 02UG38Z",
  "PCS 02UG3JE",
  "PCS 02UG3JH",
  "PCS 02UG3JZ",
  "PCS 02UG3KE",
  "PCS 02UG3KZ",
  "PCS 02UG47E",
  "PCS 02UG47Z",
  "PCS 02UG48E",
  "PCS 02UG48Z",
  "PCS 02UG4JE",
  "PCS 02UG4JZ",
  "PCS 02UG4KE",
  "PCS 02UG4KZ",
  "PCS 02UH07Z",
  "PCS 02UH08Z",
  "PCS 02UH0JZ",
  "PCS 02UH0KZ",
  "PCS 02UH37Z",
  "PCS 02UH38Z",
  "PCS 02UH3JZ",
  "PCS 02UH3KZ",
  "PCS 02UH47Z",
  "PCS 02UH48Z",
  "PCS 02UH4JZ",
  "PCS 02UH4KZ",
  "PCS 02UJ07G",
  "PCS 02UJ07Z",
  "PCS 02UJ08G",
  "PCS 02UJ08Z",
  "PCS 02UJ0JG",
  "PCS 02UJ0JZ",
  "PCS 02UJ0KG",
  "PCS 02UJ0KZ",
  "PCS 02UJ37G",
  "PCS 02UJ37Z",
  "PCS 02UJ38G",
  "PCS 02UJ38Z",
  "PCS 02UJ3JG",
  "PCS 02UJ3JZ",
  "PCS 02UJ3KG",
  "PCS 02UJ3KZ",
  "PCS 02UJ47G",
  "PCS 02UJ47Z",
  "PCS 02UJ48G",
  "PCS 02UJ48Z",
  "PCS 02UJ4JG",
  "PCS 02UJ4JZ",
  "PCS 02UJ4KG",
  "PCS 02UJ4KZ",
  "PCS 02UK07Z",
  "PCS 02UK08Z",
  "PCS 02UK0JZ",
  "PCS 02UK0KZ",
  "PCS 02UK37Z",
  "PCS 02UK38Z",
  "PCS 02UK3JZ",
  "PCS 02UK3KZ",
  "PCS 02UK47Z",
  "PCS 02UK48Z",
  "PCS 02UK4JZ",
  "PCS 02UK4KZ",
  "PCS 02UL07Z",
  "PCS 02UL08Z",
  "PCS 02UL0JZ",
  "PCS 02UL0KZ",
  "PCS 02UL37Z",
  "PCS 02UL38Z",
  "PCS 02UL3JZ",
  "PCS 02UL3KZ",
  "PCS 02UL47Z",
  "PCS 02UL48Z",
  "PCS 02UL4JZ",
  "PCS 02UL4KZ",
  "PCS 02UM07Z",
  "PCS 02UM08Z",
  "PCS 02UM0JZ",
  "PCS 02UM0KZ",
  "PCS 02UM37Z",
  "PCS 02UM38Z",
  "PCS 02UM3JZ",
  "PCS 02UM3KZ",
  "PCS 02UM47Z",
  "PCS 02UM48Z",
  "PCS 02UM4JZ",
  "PCS 02UM4KZ",
  "PCS 02UN07Z",
  "PCS 02UN08Z",
  "PCS 02UN0JZ",
  "PCS 02UN0KZ",
  "PCS 02UN37Z",
  "PCS 02UN38Z",
  "PCS 02UN3JZ",
  "PCS 02UN3KZ",
  "PCS 02UN47Z",
  "PCS 02UN48Z",
  "PCS 02UN4JZ",
  "PCS 02UN4KZ",
  "PCS 02VA0CZ",
  "PCS 02VA0ZZ",
  "PCS 02VA3CZ",
  "PCS 02VA3ZZ",
  "PCS 02VA4CZ",
  "PCS 02VA4ZZ",
  "PCS 02VG0ZZ",
  "PCS 02VG3ZZ",
  "PCS 02VG4ZZ",
  "PCS 02VL0CZ",
  "PCS 02VL0DZ",
  "PCS 02VL0ZZ",
  "PCS 02VL3CZ",
  "PCS 02VL3DZ",
  "PCS 02VL3ZZ",
  "PCS 02VL4CZ",
  "PCS 02VL4DZ",
  "PCS 02VL4ZZ",
  "PCS 02W50JZ",
  "PCS 02W54JZ",
  "PCS 02WA07Z",
  "PCS 02WA08Z",
  "PCS 02WA0CZ",
  "PCS 02WA0JZ",
  "PCS 02WA0KZ",
  "PCS 02WA0MZ",
  "PCS 02WA0NZ",
  "PCS 02WA0QZ",
  "PCS 02WA0RS",
  "PCS 02WA0RZ",
  "PCS 02WA37Z",
  "PCS 02WA38Z",
  "PCS 02WA3CZ",
  "PCS 02WA3JZ",
  "PCS 02WA3KZ",
  "PCS 02WA3MZ",
  "PCS 02WA3NZ",
  "PCS 02WA3QZ",
  "PCS 02WA3RS",
  "PCS 02WA3RZ",
  "PCS 02WA47Z",
  "PCS 02WA48Z",
  "PCS 02WA4CZ",
  "PCS 02WA4JZ",
  "PCS 02WA4KZ",
  "PCS 02WA4MZ",
  "PCS 02WA4NZ",
  "PCS 02WA4QZ",
  "PCS 02WA4RS",
  "PCS 02WA4RZ",
  "PCS 02WAX7Z",
  "PCS 02WAX8Z",
  "PCS 02WAXCZ",
  "PCS 02WAXJZ",
  "PCS 02WAXKZ",
  "PCS 02WAXMZ",
  "PCS 02WAXNZ",
  "PCS 02WAXQZ",
  "PCS 02WAXRS",
  "PCS 02WAXRZ",
  "PCS 02WF07Z",
  "PCS 02WF08Z",
  "PCS 02WF0JZ",
  "PCS 02WF0KZ",
  "PCS 02WF37Z",
  "PCS 02WF38Z",
  "PCS 02WF3JZ",
  "PCS 02WF3KZ",
  "PCS 02WF47Z",
  "PCS 02WF48Z",
  "PCS 02WF4JZ",
  "PCS 02WF4KZ",
  "PCS 02WG07Z",
  "PCS 02WG08Z",
  "PCS 02WG0JZ",
  "PCS 02WG0KZ",
  "PCS 02WG37Z",
  "PCS 02WG38Z",
  "PCS 02WG3JZ",
  "PCS 02WG3KZ",
  "PCS 02WG47Z",
  "PCS 02WG48Z",
  "PCS 02WG4JZ",
  "PCS 02WG4KZ",
  "PCS 02WH07Z",
  "PCS 02WH08Z",
  "PCS 02WH0JZ",
  "PCS 02WH0KZ",
  "PCS 02WH37Z",
  "PCS 02WH38Z",
  "PCS 02WH3JZ",
  "PCS 02WH3KZ",
  "PCS 02WH47Z",
  "PCS 02WH48Z",
  "PCS 02WH4JZ",
  "PCS 02WH4KZ",
  "PCS 02WJ07Z",
  "PCS 02WJ08Z",
  "PCS 02WJ0JZ",
  "PCS 02WJ0KZ",
  "PCS 02WJ37Z",
  "PCS 02WJ38Z",
  "PCS 02WJ3JZ",
  "PCS 02WJ3KZ",
  "PCS 02WJ47Z",
  "PCS 02WJ48Z",
  "PCS 02WJ4JZ",
  "PCS 02WJ4KZ",
  "PCS 02WM0JZ",
  "PCS 02WM4JZ",
  "PCS 02WW3RZ",
  "PCS 02YA0Z0",
  "PCS 02YA0Z1",
  "PCS 02YA0Z2",
  "PCS 0JH600Z",
  "PCS 0JH604Z",
  "PCS 0JH605Z",
  "PCS 0JH606Z",
  "PCS 0JH607Z",
  "PCS 0JH608Z",
  "PCS 0JH609Z",
  "PCS 0JH60AZ",
  "PCS 0JH60FZ",
  "PCS 0JH60PZ",
  "PCS 0JH630Z",
  "PCS 0JH634Z",
  "PCS 0JH635Z",
  "PCS 0JH636Z",
  "PCS 0JH637Z",
  "PCS 0JH638Z",
  "PCS 0JH639Z",
  "PCS 0JH63AZ",
  "PCS 0JH63FZ",
  "PCS 0JH63PZ",
  "PCS 0JH800Z",
  "PCS 0JH804Z",
  "PCS 0JH805Z",
  "PCS 0JH806Z",
  "PCS 0JH807Z",
  "PCS 0JH808Z",
  "PCS 0JH809Z",
  "PCS 0JH80AZ",
  "PCS 0JH80PZ",
  "PCS 0JH830Z",
  "PCS 0JH834Z",
  "PCS 0JH835Z",
  "PCS 0JH836Z",
  "PCS 0JH837Z",
  "PCS 0JH838Z",
  "PCS 0JH839Z",
  "PCS 0JH83AZ",
  "PCS 0JH83PZ",
  "PCS 0JPT0FZ",
  "PCS 0JPT0PZ",
  "PCS 0JPT3FZ",
  "PCS 0JPT3PZ",
  "PCS 0JWT0FZ",
  "PCS 0JWT0PZ",
  "PCS 0JWT3FZ",
  "PCS 0JWT3PZ",
  "PCS 0JWTXFZ",
  "PCS 0JWTXPZ",
  "PCS 0W2DX0Z",
  "PCS 0W3D0ZZ",
  "PCS 0W3D3ZZ",
  "PCS 0W3D4ZZ",
  "PCS 0W9D00Z",
  "PCS 0W9D0ZX",
  "PCS 0W9D0ZZ",
  "PCS 0W9D30Z",
  "PCS 0W9D3ZX",
  "PCS 0W9D3ZZ",
  "PCS 0W9D40Z",
  "PCS 0W9D4ZX",
  "PCS 0W9D4ZZ",
  "PCS 0WCD0ZZ",
  "PCS 0WCD3ZZ",
  "PCS 0WCD4ZZ",
  "PCS 0WCDXZZ",
  "PCS 0WFD0ZZ",
  "PCS 0WFD3ZZ",
  "PCS 0WFD4ZZ",
  "PCS 0WFDXZZ",
  "PCS 0WPD00Z",
  "PCS 0WPD30Z",
  "PCS 0WPD40Z",
  "PCS 0WPDX0Z",
  "PCS 0WWD00Z",
  "PCS 0WWD30Z",
  "PCS 0WWD40Z",
  "PCS 0WWDX0Z",
  "PCS 3E07016",
  "PCS 3E07017",
  "PCS 3E070GC",
  "PCS 3E070KZ",
  "PCS 3E070PZ",
  "PCS 3E07316",
  "PCS 3E07317",
  "PCS 3E073GC",
  "PCS 3E073KZ",
  "PCS 3E073PZ",
  "PCS 3E074GC",
  "PCS 5A02110",
  "PCS 5A02115",
  "PCS 5A02116",
  "PCS 5A0211D",
  "PCS 5A02210",
  "PCS 5A02215",
  "PCS 5A02216",
  "PCS 5A0221D",
  "PCS D228DZZ",
  "PCS X27339B",
  "PCS X27439B",
  "PCS X28F3VA",
  "PCS X28F3WB",
  "PCS X2C0361",
  "PCS X2C1361",
  "PCS X2C2361",
  "PCS X2C3361",
  "PCS X2H63V9",
  "PCS X2HK3V9",
  "PCS X2HN37B",
  "PCS X2KA30A",
  "PCS X2RF032",
  "PCS X2RF332",
  "PCS X2RF432",
  "PCS X2RJ3RA",
  "PCS X2U93YA",
  "PCS X2V73Q7",
  "PCS XHH80HB",
  "PCS XW0J3HA",
  "PCS XW0J3JA",
  "PCS XW0J3KA",
  "PCS XW0J3LA",
  "PCS XW0K3HA",
  "PCS XW0K3JA",
  "PCS XW0K3KA",
  "PCS XW0K3LA",
  "PCS XW0L3HA",
  "PCS XW0L3JA",
  "PCS XW0L3KA",
  "PCS XW0L3LA",
  "PCS XW0M3HA",
  "PCS XW0M3JA",
  "PCS XW0M3KA",
  "PCS XW0M3LA"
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
      or "Has Excluded Procedure"(Discharge)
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
        and (Diagnosis.diagnosis as FHIR.CodeableConcept) ~ "Heart failure"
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

define function "Has Excluded Procedure"(claim FHIR.ExplanationOfBenefit):
  exists (
    claim.procedure Procedure
      where (Procedure.procedure as FHIR.CodeableConcept) ~ "Cardiac procedure"
  )
