library FollowUpAfterPsychiatricHospitalization version '0.1.0'

// Medicare claims are read as ExplanationOfBenefit, in the shape of the CARIN Blue Button
// profiles. QI-Core has no profile for that type.
using FHIR version '4.0.1'

include FHIRHelpers version '4.4.000' called FHIRHelpers

codesystem "ClaimType": 'http://terminology.hl7.org/CodeSystem/claim-type'
codesystem "DiagnosisType": 'http://terminology.hl7.org/CodeSystem/ex-diagnosistype'
codesystem "CoverageClass": 'http://terminology.hl7.org/CodeSystem/coverage-class'
codesystem "C4BBInstitutionalClaimSubType": 'http://hl7.org/fhir/us/carin-bb/CodeSystem/C4BBInstitutionalClaimSubType'
codesystem "C4BBSupportingInfoType": 'http://hl7.org/fhir/us/carin-bb/CodeSystem/C4BBSupportingInfoType'
codesystem "NUBCDischargeStatus": 'https://www.nubc.org/CodeSystem/PatDischargeStatus'
codesystem "ICD10CM": 'http://hl7.org/fhir/sid/icd-10-cm'
codesystem "CPT": 'http://www.ama-assn.org/go/cpt'
codesystem "HCPCS": 'http://www.cms.gov/Medicare/Coding/HCPCSReleaseCodeSets'
// CARIN Blue Button writes the same HCPCS code system with https.
codesystem "HCPCSCARIN": 'https://www.cms.gov/Medicare/Coding/HCPCSReleaseCodeSets'
codesystem "PlaceOfService": 'https://www.cms.gov/Medicare/Coding/place-of-service-codes/Place_of_Service_Code_Set'
codesystem "NUBCRevenueCodes": 'https://www.nubc.org/CodeSystem/RevenueCodes'

code "Institutional claim": 'institutional' from "ClaimType"
code "Professional claim": 'professional' from "ClaimType"
code "Inpatient claim": 'inpatient' from "C4BBInstitutionalClaimSubType"
code "Outpatient claim": 'outpatient' from "C4BBInstitutionalClaimSubType"
code "Admission period": 'admissionperiod' from "C4BBSupportingInfoType"
code "Discharge status": 'discharge-status' from "C4BBSupportingInfoType"
code "Principal diagnosis": 'principal' from "DiagnosisType"
code "Plan class": 'plan' from "CoverageClass"
code "Type of bill": 'typeofbill' from "C4BBSupportingInfoType"

// Mental illness: the "Diagnosis Codes" tab of the CMS codebook.
code "F01.50 Vascular dementia without behavioral disturbance": 'F01.50' from "ICD10CM"
code "F01.51 Vascular dementia with behavioral disturbance": 'F01.51' from "ICD10CM"
code "F01.511 Vascular dementia, unspecified severity, with agitation": 'F01.511' from "ICD10CM"
code "F01.518 Vascular dementia, unspecified severity, with other behavioral disturbance": 'F01.518' from "ICD10CM"
code "F01.52 Vascular dementia, unspecified severity, with psychotic disturbance": 'F01.52' from "ICD10CM"
code "F01.53 Vascular dementia, unspecified severity, with mood disturbance": 'F01.53' from "ICD10CM"
code "F01.54 Vascular dementia, unspecified severity, with anxiety": 'F01.54' from "ICD10CM"
code "F01.A0 Vascular dementia, mild, without behavioral disturbance, psychotic disturbance, mood disturbance, and anxiety": 'F01.A0' from "ICD10CM"
code "F01.A11 Vascular dementia, mild, with agitation": 'F01.A11' from "ICD10CM"
code "F01.A18 Vascular dementia, mild, with other behavioral disturbance": 'F01.A18' from "ICD10CM"
code "F01.A2 Vascular dementia, mild, with psychotic disturbance": 'F01.A2' from "ICD10CM"
code "F01.A3 Vascular dementia, mild, with mood disturbance": 'F01.A3' from "ICD10CM"
code "F01.A4 Vascular dementia, mild, with anxiety": 'F01.A4' from "ICD10CM"
code "F01.B0 Vascular dementia, moderate, without behavioral disturbance, psychotic disturbance, mood disturbance, and anxiety": 'F01.B0' from "ICD10CM"
code "F01.B11 Vascular dementia, moderate, with agitation": 'F01.B11' from "ICD10CM"
code "F01.B18 Vascular dementia, moderate, with other behavioral disturbance": 'F01.B18' from "ICD10CM"
code "F01.B2 Vascular dementia, moderate, with psychotic disturbance": 'F01.B2' from "ICD10CM"
code "F01.B3 Vascular dementia, moderate, with mood disturbance": 'F01.B3' from "ICD10CM"
code "F01.B4 Vascular dementia, moderate, with anxiety": 'F01.B4' from "ICD10CM"
code "F01.C0 Vascular dementia, severe, without behavioral disturbance, psychotic disturbance, mood disturbance, and anxiety": 'F01.C0' from "ICD10CM"
code "F01.C11 Vascular dementia, severe, with agitation": 'F01.C11' from "ICD10CM"
code "F01.C18 Vascular dementia, severe, with other behavioral disturbance": 'F01.C18' from "ICD10CM"
code "F01.C2 Vascular dementia, severe, with psychotic disturbance": 'F01.C2' from "ICD10CM"
code "F01.C3 Vascular dementia, severe, with mood disturbance": 'F01.C3' from "ICD10CM"
code "F01.C4 Vascular dementia, severe, with anxiety": 'F01.C4' from "ICD10CM"
code "F02.80 Dementia in other diseases classified elsewhere without behavioral disturbance": 'F02.80' from "ICD10CM"
code "F02.81 Dementia in other diseases classified elsewhere with behavioral disturbance": 'F02.81' from "ICD10CM"
code "F02.811 Dementia in other diseases classified elsewhere, unspecified severity, with agitation": 'F02.811' from "ICD10CM"
code "F02.818 Dementia in other diseases classified elsewhere, unspecified severity, with other behavioral disturbance": 'F02.818' from "ICD10CM"
code "F02.82 Dementia in other diseases classified elsewhere, unspecified severity, with psychotic disturbance": 'F02.82' from "ICD10CM"
code "F02.83 Dementia in other diseases classified elsewhere, unspecified severity, with mood disturbance": 'F02.83' from "ICD10CM"
code "F02.84 Dementia in other diseases classified elsewhere, unspecified severity, with anxiety": 'F02.84' from "ICD10CM"
code "F02.A0 Dementia in other diseases classified elsewhere, mild, without behavioral disturbance, psychotic disturbance, mood disturbance, and anxiety": 'F02.A0' from "ICD10CM"
code "F02.A11 Dementia in other diseases classified elsewhere, mild, with agitation": 'F02.A11' from "ICD10CM"
code "F02.A18 Dementia in other diseases classified elsewhere, mild, with other behavioral disturbance": 'F02.A18' from "ICD10CM"
code "F02.A2 Dementia in other diseases classified elsewhere, mild, with psychotic disturbance": 'F02.A2' from "ICD10CM"
code "F02.A3 Dementia in other diseases classified elsewhere, mild, with mood disturbance": 'F02.A3' from "ICD10CM"
code "F02.A4 Dementia in other diseases classified elsewhere, mild, with anxiety": 'F02.A4' from "ICD10CM"
code "F02.B0 Dementia in other diseases classified elsewhere, moderate, without behavioral disturbance, psychotic disturbance, mood disturbance, and anxiety": 'F02.B0' from "ICD10CM"
code "F02.B11 Dementia in other diseases classified elsewhere, moderate, with agitation": 'F02.B11' from "ICD10CM"
code "F02.B18 Dementia in other diseases classified elsewhere, moderate, with other behavioral disturbance": 'F02.B18' from "ICD10CM"
code "F02.B2 Dementia in other diseases classified elsewhere, moderate, with psychotic disturbance": 'F02.B2' from "ICD10CM"
code "F02.B3 Dementia in other diseases classified elsewhere, moderate, with mood disturbance": 'F02.B3' from "ICD10CM"
code "F02.B4 Dementia in other diseases classified elsewhere, moderate, with anxiety": 'F02.B4' from "ICD10CM"
code "F02.C0 Dementia in other diseases classified elsewhere, severe, without behavioral disturbance, psychotic disturbance, mood disturbance, and anxiety": 'F02.C0' from "ICD10CM"
code "F02.C11 Dementia in other diseases classified elsewhere, severe, with agitation": 'F02.C11' from "ICD10CM"
code "F02.C18 Dementia in other diseases classified elsewhere, severe, with other behavioral disturbance": 'F02.C18' from "ICD10CM"
code "F02.C2 Dementia in other diseases classified elsewhere, severe, with psychotic disturbance": 'F02.C2' from "ICD10CM"
code "F02.C3 Dementia in other diseases classified elsewhere, severe, with mood disturbance": 'F02.C3' from "ICD10CM"
code "F02.C4 Dementia in other diseases classified elsewhere, severe, with anxiety": 'F02.C4' from "ICD10CM"
code "F03.90 Unspecified dementia without behavioral disturbance": 'F03.90' from "ICD10CM"
code "F03.91 Unspecified dementia with behavioral disturbance": 'F03.91' from "ICD10CM"
code "F03.911 Unspecified dementia, unspecified severity, with agitation": 'F03.911' from "ICD10CM"
code "F03.918 Unspecified dementia, unspecified severity, with other behavioral disturbance": 'F03.918' from "ICD10CM"
code "F03.92 Unspecified dementia, unspecified severity, with psychotic disturbance": 'F03.92' from "ICD10CM"
code "F03.93 Unspecified dementia, unspecified severity, with mood disturbance": 'F03.93' from "ICD10CM"
code "F03.94 Unspecified dementia, unspecified severity, with anxiety": 'F03.94' from "ICD10CM"
code "F03.A0 Unspecified dementia, mild, without behavioral disturbance, psychotic disturbance, mood disturbance, and anxiety": 'F03.A0' from "ICD10CM"
code "F03.A11 Unspecified dementia, mild, with agitation": 'F03.A11' from "ICD10CM"
code "F03.A18 Unspecified dementia, mild, with other behavioral disturbance": 'F03.A18' from "ICD10CM"
code "F03.A2 Unspecified dementia, mild, with psychotic disturbance": 'F03.A2' from "ICD10CM"
code "F03.A3 Unspecified dementia, mild, with mood disturbance": 'F03.A3' from "ICD10CM"
code "F03.A4 Unspecified dementia, mild, with anxiety": 'F03.A4' from "ICD10CM"
code "F03.B0 Unspecified dementia, moderate, without behavioral disturbance, psychotic disturbance, mood disturbance, and anxiety": 'F03.B0' from "ICD10CM"
code "F03.B11 Unspecified dementia, moderate, with agitation": 'F03.B11' from "ICD10CM"
code "F03.B18 Unspecified dementia, moderate, with other behavioral disturbance": 'F03.B18' from "ICD10CM"
code "F03.B2 Unspecified dementia, moderate, with psychotic disturbance": 'F03.B2' from "ICD10CM"
code "F03.B3 Unspecified dementia, moderate, with mood disturbance": 'F03.B3' from "ICD10CM"
code "F03.B4 Unspecified dementia, moderate, with anxiety": 'F03.B4' from "ICD10CM"
code "F03.C0 Unspecified dementia, severe, without behavioral disturbance, psychotic disturbance, mood disturbance, and anxiety": 'F03.C0' from "ICD10CM"
code "F03.C11 Unspecified dementia, severe, with agitation": 'F03.C11' from "ICD10CM"
code "F03.C18 Unspecified dementia, severe, with other behavioral disturbance": 'F03.C18' from "ICD10CM"
code "F03.C2 Unspecified dementia, severe, with psychotic disturbance": 'F03.C2' from "ICD10CM"
code "F03.C3 Unspecified dementia, severe, with mood disturbance": 'F03.C3' from "ICD10CM"
code "F03.C4 Unspecified dementia, severe, with anxiety": 'F03.C4' from "ICD10CM"
code "F04 Amnestic disorder due to known physiological condition": 'F04' from "ICD10CM"
code "F05 Delirium due to known physiological condition": 'F05' from "ICD10CM"
code "F06.0 Psychotic disorder with hallucinations due to known physiological condition": 'F06.0' from "ICD10CM"
code "F06.1 Catatonic disorder due to known physiological condition": 'F06.1' from "ICD10CM"
code "F06.2 Psychotic disorder with delusions due to known physiological condition": 'F06.2' from "ICD10CM"
code "F06.30 Mood disorder due to known physiological condition, unspecified": 'F06.30' from "ICD10CM"
code "F06.31 Mood disorder due to known physiological condition with depressive features": 'F06.31' from "ICD10CM"
code "F06.32 Mood disorder due to known physiological condition with major depressive-like episode": 'F06.32' from "ICD10CM"
code "F06.33 Mood disorder due to known physiological condition with manic features": 'F06.33' from "ICD10CM"
code "F06.34 Mood disorder due to known physiological condition with mixed features": 'F06.34' from "ICD10CM"
code "F06.4 Anxiety disorder due to known physiological condition": 'F06.4' from "ICD10CM"
code "F06.8 Other specified mental disorders due to known physiological condition": 'F06.8' from "ICD10CM"
code "F20.0 Paranoid schizophrenia": 'F20.0' from "ICD10CM"
code "F20.1 Disorganized schizophrenia": 'F20.1' from "ICD10CM"
code "F20.2 Catatonic schizophrenia": 'F20.2' from "ICD10CM"
code "F20.3 Undifferentiated schizophrenia": 'F20.3' from "ICD10CM"
code "F20.5 Residual schizophrenia": 'F20.5' from "ICD10CM"
code "F20.81 Schizophreniform disorder": 'F20.81' from "ICD10CM"
code "F20.89 Other schizophrenia": 'F20.89' from "ICD10CM"
code "F20.9 Schizophrenia, unspecified": 'F20.9' from "ICD10CM"
code "F21 Schizotypal disorder": 'F21' from "ICD10CM"
code "F22 Delusional disorders": 'F22' from "ICD10CM"
code "F23 Brief psychotic disorder": 'F23' from "ICD10CM"
code "F24 Shared psychotic disorder": 'F24' from "ICD10CM"
code "F25.0 Schizoaffective disorder, bipolar type": 'F25.0' from "ICD10CM"
code "F25.1 Schizoaffective disorder, depressive type": 'F25.1' from "ICD10CM"
code "F25.8 Other schizoaffective disorders": 'F25.8' from "ICD10CM"
code "F25.9 Schizoaffective disorder, unspecified": 'F25.9' from "ICD10CM"
code "F28 Other psychotic disorder not due to a substance or known physiological condition": 'F28' from "ICD10CM"
code "F29 Unspecified psychosis not due to a substance or known physiological condition": 'F29' from "ICD10CM"
code "F30.10 Manic episode without psychotic symptoms, unspecified": 'F30.10' from "ICD10CM"
code "F30.11 Manic episode without psychotic symptoms, mild": 'F30.11' from "ICD10CM"
code "F30.12 Manic episode without psychotic symptoms, moderate": 'F30.12' from "ICD10CM"
code "F30.13 Manic episode, severe, without psychotic symptoms": 'F30.13' from "ICD10CM"
code "F30.2 Manic episode, severe with psychotic symptoms": 'F30.2' from "ICD10CM"
code "F30.3 Manic episode in partial remission": 'F30.3' from "ICD10CM"
code "F30.4 Manic episode in full remission": 'F30.4' from "ICD10CM"
code "F30.8 Other manic episodes": 'F30.8' from "ICD10CM"
code "F30.9 Manic episode, unspecified": 'F30.9' from "ICD10CM"
code "F31.0 Bipolar disorder, current episode hypomanic": 'F31.0' from "ICD10CM"
code "F31.10 Bipolar disorder, current episode manic without psychotic features, unspecified": 'F31.10' from "ICD10CM"
code "F31.11 Bipolar disorder, current episode manic without psychotic features, mild": 'F31.11' from "ICD10CM"
code "F31.12 Bipolar disorder, current episode manic without psychotic features, moderate": 'F31.12' from "ICD10CM"
code "F31.13 Bipolar disorder, current episode manic without psychotic features, severe": 'F31.13' from "ICD10CM"
code "F31.2 Bipolar disorder, current episode manic severe with psychotic features": 'F31.2' from "ICD10CM"
code "F31.30 Bipolar disorder, current episode depressed, mild or moderate severity, unspecified": 'F31.30' from "ICD10CM"
code "F31.31 Bipolar disorder, current episode depressed, mild": 'F31.31' from "ICD10CM"
code "F31.32 Bipolar disorder, current episode depressed, moderate": 'F31.32' from "ICD10CM"
code "F31.4 Bipolar disorder, current episode depressed, severe, without psychotic features": 'F31.4' from "ICD10CM"
code "F31.5 Bipolar disorder, current episode depressed, severe, with psychotic features": 'F31.5' from "ICD10CM"
code "F31.60 Bipolar disorder, current episode mixed, unspecified": 'F31.60' from "ICD10CM"
code "F31.61 Bipolar disorder, current episode mixed, mild": 'F31.61' from "ICD10CM"
code "F31.62 Bipolar disorder, current episode mixed, moderate": 'F31.62' from "ICD10CM"
code "F31.63 Bipolar disorder, current episode mixed, severe, without psychotic features": 'F31.63' from "ICD10CM"
code "F31.64 Bipolar disorder, current episode mixed, severe, with psychotic features": 'F31.64' from "ICD10CM"
code "F31.70 Bipolar disorder, currently in remission, most recent episode unspecified": 'F31.70' from "ICD10CM"
code "F31.71 Bipolar disorder, in partial remission, most recent episode hypomanic": 'F31.71' from "ICD10CM"
code "F31.72 Bipolar disorder, in full remission, most recent episode hypomanic": 'F31.72' from "ICD10CM"
code "F31.73 Bipolar disorder, in partial remission, most recent episode manic": 'F31.73' from "ICD10CM"
code "F31.74 Bipolar disorder, in full remission, most recent episode manic": 'F31.74' from "ICD10CM"
code "F31.75 Bipolar disorder, in partial remission, most recent episode depressed": 'F31.75' from "ICD10CM"
code "F31.76 Bipolar disorder, in full remission, most recent episode depressed": 'F31.76' from "ICD10CM"
code "F31.77 Bipolar disorder, in partial remission, most recent episode mixed": 'F31.77' from "ICD10CM"
code "F31.78 Bipolar disorder, in full remission, most recent episode mixed": 'F31.78' from "ICD10CM"
code "F31.81 Bipolar II disorder": 'F31.81' from "ICD10CM"
code "F31.89 Other bipolar disorder": 'F31.89' from "ICD10CM"
code "F31.9 Bipolar disorder, unspecified": 'F31.9' from "ICD10CM"
code "F32.0 Major depressive disorder, single episode, mild": 'F32.0' from "ICD10CM"
code "F32.1 Major depressive disorder, single episode, moderate": 'F32.1' from "ICD10CM"
code "F32.2 Major depressive disorder, single episode, severe without psychotic features": 'F32.2' from "ICD10CM"
code "F32.3 Major depressive disorder, single episode, severe with psychotic features": 'F32.3' from "ICD10CM"
code "F32.4 Major depressive disorder, single episode, in partial remission": 'F32.4' from "ICD10CM"
code "F32.5 Major depressive disorder, single episode, in full remission": 'F32.5' from "ICD10CM"
code "F32.81 Premenstrual dysphoric disorder": 'F32.81' from "ICD10CM"
code "F32.89 Other specified depressive episodes": 'F32.89' from "ICD10CM"
code "F32.9 Major depressive disorder, single episode, unspecified": 'F32.9' from "ICD10CM"
code "F32.A Depression, unspecified": 'F32.A' from "ICD10CM"
code "F33.0 Major depressive disorder, recurrent, mild": 'F33.0' from "ICD10CM"
code "F33.1 Major depressive disorder, recurrent, moderate": 'F33.1' from "ICD10CM"
code "F33.2 Major depressive disorder, recurrent severe without psychotic features": 'F33.2' from "ICD10CM"
code "F33.3 Major depressive disorder, recurrent, severe with psychotic symptoms": 'F33.3' from "ICD10CM"
code "F33.40 Major depressive disorder, recurrent, in remission, unspecified": 'F33.40' from "ICD10CM"
code "F33.41 Major depressive disorder, recurrent, in partial remission": 'F33.41' from "ICD10CM"
code "F33.42 Major depressive disorder, recurrent, in full remission": 'F33.42' from "ICD10CM"
code "F33.8 Other recurrent depressive disorders": 'F33.8' from "ICD10CM"
code "F33.9 Major depressive disorder, recurrent, unspecified": 'F33.9' from "ICD10CM"
code "F34.0 Cyclothymic disorder": 'F34.0' from "ICD10CM"
code "F34.1 Dysthymic disorder": 'F34.1' from "ICD10CM"
code "F34.81 Disruptive mood dysregulation disorder": 'F34.81' from "ICD10CM"
code "F34.89 Other specified persistent mood disorders": 'F34.89' from "ICD10CM"
code "F34.9 Persistent mood [affective] disorder, unspecified": 'F34.9' from "ICD10CM"
code "F39 Unspecified mood [affective] disorder": 'F39' from "ICD10CM"
code "F40.00 Agoraphobia, unspecified": 'F40.00' from "ICD10CM"
code "F40.01 Agoraphobia with panic disorder": 'F40.01' from "ICD10CM"
code "F40.02 Agoraphobia without panic disorder": 'F40.02' from "ICD10CM"
code "F40.10 Social phobia, unspecified": 'F40.10' from "ICD10CM"
code "F40.11 Social phobia, generalized": 'F40.11' from "ICD10CM"
code "F41.0 Panic disorder [episodic paroxysmal anxiety]": 'F41.0' from "ICD10CM"
code "F41.1 Generalized anxiety disorder": 'F41.1' from "ICD10CM"
code "F41.3 Other mixed anxiety disorders": 'F41.3' from "ICD10CM"
code "F41.8 Other specified anxiety disorders": 'F41.8' from "ICD10CM"
code "F41.9 Anxiety disorder, unspecified": 'F41.9' from "ICD10CM"
code "F42.2 Mixed obsessional thoughts and acts": 'F42.2' from "ICD10CM"
code "F42.3 Hoarding disorder": 'F42.3' from "ICD10CM"
code "F42.4 Excoriation (skin-picking) disorder": 'F42.4' from "ICD10CM"
code "F42.8 Other obsessive-compulsive disorder": 'F42.8' from "ICD10CM"
code "F42.9 Obsessive-compulsive disorder, unspecified": 'F42.9' from "ICD10CM"
code "F43.0 Acute stress reaction": 'F43.0' from "ICD10CM"
code "F43.10 Post-traumatic stress disorder, unspecified": 'F43.10' from "ICD10CM"
code "F43.11 Post-traumatic stress disorder, acute": 'F43.11' from "ICD10CM"
code "F43.12 Post-traumatic stress disorder, chronic": 'F43.12' from "ICD10CM"
code "F43.20 Adjustment disorder, unspecified": 'F43.20' from "ICD10CM"
code "F43.21 Adjustment disorder with depressed mood": 'F43.21' from "ICD10CM"
code "F43.22 Adjustment disorder with anxiety": 'F43.22' from "ICD10CM"
code "F43.23 Adjustment disorder with mixed anxiety and depressed mood": 'F43.23' from "ICD10CM"
code "F43.24 Adjustment disorder with disturbance of conduct": 'F43.24' from "ICD10CM"
code "F43.25 Adjustment disorder with mixed disturbance of emotions and conduct": 'F43.25' from "ICD10CM"
code "F43.29 Adjustment disorder with other symptoms": 'F43.29' from "ICD10CM"
code "F43.8 Other reactions to severe stress": 'F43.8' from "ICD10CM"
code "F43.81 Prolonged grief disorder": 'F43.81' from "ICD10CM"
code "F43.89 Other reactions to severe stress": 'F43.89' from "ICD10CM"
code "F43.9 Reaction to severe stress, unspecified": 'F43.9' from "ICD10CM"
code "F44.0 Dissociative amnesia": 'F44.0' from "ICD10CM"
code "F44.1 Dissociative fugue": 'F44.1' from "ICD10CM"
code "F44.2 Dissociative stupor": 'F44.2' from "ICD10CM"
code "F44.4 Conversion disorder with motor symptom or deficit": 'F44.4' from "ICD10CM"
code "F44.5 Conversion disorder with seizures or convulsions": 'F44.5' from "ICD10CM"
code "F44.6 Conversion disorder with sensory symptom or deficit": 'F44.6' from "ICD10CM"
code "F44.7 Conversion disorder with mixed symptom presentation": 'F44.7' from "ICD10CM"
code "F44.81 Dissociative identity disorder": 'F44.81' from "ICD10CM"
code "F44.89 Other dissociative and conversion disorders": 'F44.89' from "ICD10CM"
code "F44.9 Dissociative and conversion disorder, unspecified": 'F44.9' from "ICD10CM"
code "F45.0 Somatization disorder": 'F45.0' from "ICD10CM"
code "F45.1 Undifferentiated somatoform disorder": 'F45.1' from "ICD10CM"
code "F45.20 Hypochondriacal disorder, unspecified": 'F45.20' from "ICD10CM"
code "F45.21 Hypochondriasis": 'F45.21' from "ICD10CM"
code "F45.22 Body dysmorphic disorder": 'F45.22' from "ICD10CM"
code "F45.29 Other hypochondriacal disorders": 'F45.29' from "ICD10CM"
code "F45.41 Pain disorder exclusively related to psychological factors": 'F45.41' from "ICD10CM"
code "F45.42 Pain disorder with related psychological factors": 'F45.42' from "ICD10CM"
code "F45.8 Other somatoform disorders": 'F45.8' from "ICD10CM"
code "F45.9 Somatoform disorder, unspecified": 'F45.9' from "ICD10CM"
code "F48.1 Depersonalization-derealization syndrome": 'F48.1' from "ICD10CM"
code "F48.2 Pseudobulbar affect": 'F48.2' from "ICD10CM"
code "F50.00 Anorexia nervosa, unspecified": 'F50.00' from "ICD10CM"
code "F50.01 Anorexia nervosa, restricting type": 'F50.01' from "ICD10CM"
code "F50.010 Anorexia nervosa, restricting type, mild": 'F50.010' from "ICD10CM"
code "F50.011 Anorexia nervosa, restricting type, moderate": 'F50.011' from "ICD10CM"
code "F50.012 Anorexia nervosa, restricting type, severe": 'F50.012' from "ICD10CM"
code "F50.013 Anorexia nervosa, restricting type, extreme": 'F50.013' from "ICD10CM"
code "F50.014 Anorexia nervosa, restricting type, in remission": 'F50.014' from "ICD10CM"
code "F50.019 Anorexia nervosa, restricting type, unspecified": 'F50.019' from "ICD10CM"
code "F50.02 Anorexia nervosa, binge eating/purging type": 'F50.02' from "ICD10CM"
code "F50.020 Anorexia nervosa, binge eating/purging type, mild": 'F50.020' from "ICD10CM"
code "F50.021 Anorexia nervosa, binge eating/purging type, moderate": 'F50.021' from "ICD10CM"
code "F50.022 Anorexia nervosa, binge eating/purging type, severe": 'F50.022' from "ICD10CM"
code "F50.023 Anorexia nervosa, binge eating/purging type, extreme": 'F50.023' from "ICD10CM"
code "F50.024 Anorexia nervosa, binge eating/purging type, in remission": 'F50.024' from "ICD10CM"
code "F50.029 Anorexia nervosa, binge eating/purging type, unspecified": 'F50.029' from "ICD10CM"
code "F50.2 Bulimia nervosa": 'F50.2' from "ICD10CM"
code "F50.20 Bulimia nervosa, unspecified": 'F50.20' from "ICD10CM"
code "F50.21 Bulimia nervosa, mild": 'F50.21' from "ICD10CM"
code "F50.22 Bulimia nervosa, moderate": 'F50.22' from "ICD10CM"
code "F50.23 Bulimia nervosa, severe": 'F50.23' from "ICD10CM"
code "F50.24 Bulimia nervosa, extreme": 'F50.24' from "ICD10CM"
code "F50.25 Bulimia nervosa, in remission": 'F50.25' from "ICD10CM"
code "F50.81 Binge eating disorder": 'F50.81' from "ICD10CM"
code "F50.810 Binge eating disorder, mild": 'F50.810' from "ICD10CM"
code "F50.811 Binge eating disorder, moderate": 'F50.811' from "ICD10CM"
code "F50.812 Binge eating disorder, severe": 'F50.812' from "ICD10CM"
code "F50.813 Binge eating disorder, extreme": 'F50.813' from "ICD10CM"
code "F50.814 Binge eating disorder, in remission": 'F50.814' from "ICD10CM"
code "F50.819 Binge eating disorder, unspecified": 'F50.819' from "ICD10CM"
code "F50.82 Avoidant/restrictive food intake disorder": 'F50.82' from "ICD10CM"
code "F50.83 Pica in adults": 'F50.83' from "ICD10CM"
code "F50.84 Rumination disorder in adults": 'F50.84' from "ICD10CM"
code "F50.89 Other specified eating disorder": 'F50.89' from "ICD10CM"
code "F50.9 Eating disorder, unspecified": 'F50.9' from "ICD10CM"
code "F53 Puerperal psychosis": 'F53' from "ICD10CM"
code "F53.0 Postpartum depression": 'F53.0' from "ICD10CM"
code "F53.1 Puerperal psychosis": 'F53.1' from "ICD10CM"
code "F60.0 Paranoid personality disorder": 'F60.0' from "ICD10CM"
code "F60.1 Schizoid personality disorder": 'F60.1' from "ICD10CM"
code "F60.2 Antisocial personality disorder": 'F60.2' from "ICD10CM"
code "F60.3 Borderline personality disorder": 'F60.3' from "ICD10CM"
code "F60.4 Histrionic personality disorder": 'F60.4' from "ICD10CM"
code "F60.5 Obsessive-compulsive personality disorder": 'F60.5' from "ICD10CM"
code "F60.6 Avoidant personality disorder": 'F60.6' from "ICD10CM"
code "F60.7 Dependent personality disorder": 'F60.7' from "ICD10CM"
code "F60.81 Narcissistic personality disorder": 'F60.81' from "ICD10CM"
code "F60.89 Other specific personality disorders": 'F60.89' from "ICD10CM"
code "F60.9 Personality disorder, unspecified": 'F60.9' from "ICD10CM"
code "F63.0 Pathological gambling": 'F63.0' from "ICD10CM"
code "F63.1 Pyromania": 'F63.1' from "ICD10CM"
code "F63.2 Kleptomania": 'F63.2' from "ICD10CM"
code "F63.3 Trichotillomania": 'F63.3' from "ICD10CM"
code "F63.81 Intermittent explosive disorder": 'F63.81' from "ICD10CM"
code "F63.89 Other impulse disorders": 'F63.89' from "ICD10CM"
code "F63.9 Impulse disorder, unspecified": 'F63.9' from "ICD10CM"
code "F68.10 Factitious disorder, unspecified": 'F68.10' from "ICD10CM"
code "F68.11 Factitious disorder with predominantly psychological signs and symptoms": 'F68.11' from "ICD10CM"
code "F68.12 Factitious disorder with predominantly physical signs and symptoms": 'F68.12' from "ICD10CM"
code "F68.13 Factitious disorder with combined psychological and physical signs and symptoms": 'F68.13' from "ICD10CM"
code "F68.8 Other specified disorders of adult personality and behavior": 'F68.8' from "ICD10CM"
code "F68.A Factitious disorder imposed on another": 'F68.A' from "ICD10CM"
code "F84.0 Autistic disorder": 'F84.0' from "ICD10CM"
code "F84.2 Rett's syndrome": 'F84.2' from "ICD10CM"
code "F84.3 Other childhood disintegrative disorder": 'F84.3' from "ICD10CM"
code "F84.5 Asperger's syndrome": 'F84.5' from "ICD10CM"
code "F84.8 Other pervasive developmental disorders": 'F84.8' from "ICD10CM"
code "F84.9 Pervasive developmental disorder, unspecified": 'F84.9' from "ICD10CM"
code "F90.0 Attention-deficit hyperactivity disorder, predominantly inattentive type": 'F90.0' from "ICD10CM"
code "F90.1 Attention-deficit hyperactivity disorder, predominantly hyperactive type": 'F90.1' from "ICD10CM"
code "F90.2 Attention-deficit hyperactivity disorder, combined type": 'F90.2' from "ICD10CM"
code "F90.8 Attention-deficit hyperactivity disorder, other type": 'F90.8' from "ICD10CM"
code "F90.9 Attention-deficit hyperactivity disorder, unspecified type": 'F90.9' from "ICD10CM"
code "F91.0 Conduct disorder confined to family context": 'F91.0' from "ICD10CM"
code "F91.1 Conduct disorder, childhood-onset type": 'F91.1' from "ICD10CM"
code "F91.2 Conduct disorder, adolescent-onset type": 'F91.2' from "ICD10CM"
code "F91.3 Oppositional defiant disorder": 'F91.3' from "ICD10CM"
code "F91.8 Other conduct disorders": 'F91.8' from "ICD10CM"
code "F91.9 Conduct disorder, unspecified": 'F91.9' from "ICD10CM"
code "F93.0 Separation anxiety disorder of childhood": 'F93.0' from "ICD10CM"
code "F93.8 Other childhood emotional disorders": 'F93.8' from "ICD10CM"
code "F93.9 Childhood emotional disorder, unspecified": 'F93.9' from "ICD10CM"
code "F94.0 Selective mutism": 'F94.0' from "ICD10CM"
code "F94.1 Reactive attachment disorder of childhood": 'F94.1' from "ICD10CM"
code "F94.2 Disinhibited attachment disorder of childhood": 'F94.2' from "ICD10CM"
code "F94.8 Other childhood disorders of social functioning": 'F94.8' from "ICD10CM"
code "F94.9 Childhood disorder of social functioning, unspecified": 'F94.9' from "ICD10CM"
code "F95.0 Transient tic disorder": 'F95.0' from "ICD10CM"
code "F95.1 Chronic motor or vocal tic disorder": 'F95.1' from "ICD10CM"
code "F95.2 Tourette's disorder": 'F95.2' from "ICD10CM"
code "F95.8 Other tic disorders": 'F95.8' from "ICD10CM"
code "F95.9 Tic disorder, unspecified": 'F95.9' from "ICD10CM"
code "G30.0 Alzheimer's disease with early onset": 'G30.0' from "ICD10CM"
code "G30.1 Alzheimer's disease with late onset": 'G30.1' from "ICD10CM"
code "G30.8 Other Alzheimer's disease": 'G30.8' from "ICD10CM"
code "G30.9 Alzheimer's disease, unspecified": 'G30.9' from "ICD10CM"
code "G31.01 Pick's disease": 'G31.01' from "ICD10CM"
code "G31.09 Other frontotemporal dementia": 'G31.09' from "ICD10CM"
code "G31.1 Senile degeneration of brain, not elsewhere classified": 'G31.1' from "ICD10CM"
code "G31.83 Dementia with Lewy bodies": 'G31.83' from "ICD10CM"

// Substance use disorder: the "Diagnosis Codes" tab of the CMS codebook.
code "F10.10 Alcohol abuse, uncomplicated": 'F10.10' from "ICD10CM"
code "F10.120 Alcohol abuse with intoxication, uncomplicated": 'F10.120' from "ICD10CM"
code "F10.121 Alcohol abuse with intoxication delirium": 'F10.121' from "ICD10CM"
code "F10.129 Alcohol abuse with intoxication, unspecified": 'F10.129' from "ICD10CM"
code "F10.130 Alcohol abuse with withdrawal, uncomplicated": 'F10.130' from "ICD10CM"
code "F10.131 Alcohol abuse with withdrawal delirium": 'F10.131' from "ICD10CM"
code "F10.132 Alcohol abuse with withdrawal with perceptual disturbance": 'F10.132' from "ICD10CM"
code "F10.139 Alcohol abuse with withdrawal, unspecified": 'F10.139' from "ICD10CM"
code "F10.14 Alcohol abuse with alcohol-induced mood disorder": 'F10.14' from "ICD10CM"
code "F10.150 Alcohol abuse with alcohol-induced psychotic disorder with delusions": 'F10.150' from "ICD10CM"
code "F10.151 Alcohol abuse with alcohol-induced psychotic disorder with hallucinations": 'F10.151' from "ICD10CM"
code "F10.159 Alcohol abuse with alcohol-induced psychotic disorder, unspecified": 'F10.159' from "ICD10CM"
code "F10.180 Alcohol abuse with alcohol-induced anxiety disorder": 'F10.180' from "ICD10CM"
code "F10.181 Alcohol abuse with alcohol-induced sexual dysfunction": 'F10.181' from "ICD10CM"
code "F10.182 Alcohol abuse with alcohol-induced sleep disorder": 'F10.182' from "ICD10CM"
code "F10.188 Alcohol abuse with other alcohol-induced disorder": 'F10.188' from "ICD10CM"
code "F10.19 Alcohol abuse with unspecified alcohol-induced disorder": 'F10.19' from "ICD10CM"
code "F10.20 Alcohol dependence, uncomplicated": 'F10.20' from "ICD10CM"
code "F10.220 Alcohol dependence with intoxication, uncomplicated": 'F10.220' from "ICD10CM"
code "F10.221 Alcohol dependence with intoxication delirium": 'F10.221' from "ICD10CM"
code "F10.229 Alcohol dependence with intoxication, unspecified": 'F10.229' from "ICD10CM"
code "F10.230 Alcohol dependence with withdrawal, uncomplicated": 'F10.230' from "ICD10CM"
code "F10.231 Alcohol dependence with withdrawal delirium": 'F10.231' from "ICD10CM"
code "F10.232 Alcohol dependence with withdrawal with perceptual disturbance": 'F10.232' from "ICD10CM"
code "F10.239 Alcohol dependence with withdrawal, unspecified": 'F10.239' from "ICD10CM"
code "F10.24 Alcohol dependence with alcohol-induced mood disorder": 'F10.24' from "ICD10CM"
code "F10.250 Alcohol dependence with alcohol-induced psychotic disorder with delusions": 'F10.250' from "ICD10CM"
code "F10.251 Alcohol dependence with alcohol-induced psychotic disorder with hallucinations": 'F10.251' from "ICD10CM"
code "F10.259 Alcohol dependence with alcohol-induced psychotic disorder, unspecified": 'F10.259' from "ICD10CM"
code "F10.26 Alcohol dependence with alcohol-induced persisting amnestic disorder": 'F10.26' from "ICD10CM"
code "F10.27 Alcohol dependence with alcohol-induced persisting dementia": 'F10.27' from "ICD10CM"
code "F10.280 Alcohol dependence with alcohol-induced anxiety disorder": 'F10.280' from "ICD10CM"
code "F10.281 Alcohol dependence with alcohol-induced sexual dysfunction": 'F10.281' from "ICD10CM"
code "F10.282 Alcohol dependence with alcohol-induced sleep disorder": 'F10.282' from "ICD10CM"
code "F10.288 Alcohol dependence with other alcohol-induced disorder": 'F10.288' from "ICD10CM"
code "F10.29 Alcohol dependence with unspecified alcohol-induced disorder": 'F10.29' from "ICD10CM"
code "F11.10 Opioid abuse, uncomplicated": 'F11.10' from "ICD10CM"
code "F11.120 Opioid abuse with intoxication, uncomplicated": 'F11.120' from "ICD10CM"
code "F11.121 Opioid abuse with intoxication delirium": 'F11.121' from "ICD10CM"
code "F11.122 Opioid abuse with intoxication with perceptual disturbance": 'F11.122' from "ICD10CM"
code "F11.129 Opioid abuse with intoxication, unspecified": 'F11.129' from "ICD10CM"
code "F11.14 Opioid abuse with opioid-induced mood disorder": 'F11.14' from "ICD10CM"
code "F11.150 Opioid abuse with opioid-induced psychotic disorder with delusions": 'F11.150' from "ICD10CM"
code "F11.151 Opioid abuse with opioid-induced psychotic disorder with hallucinations": 'F11.151' from "ICD10CM"
code "F11.159 Opioid abuse with opioid-induced psychotic disorder, unspecified": 'F11.159' from "ICD10CM"
code "F11.181 Opioid abuse with opioid-induced sexual dysfunction": 'F11.181' from "ICD10CM"
code "F11.182 Opioid abuse with opioid-induced sleep disorder": 'F11.182' from "ICD10CM"
code "F11.188 Opioid abuse with other opioid-induced disorder": 'F11.188' from "ICD10CM"
code "F11.19 Opioid abuse with unspecified opioid-induced disorder": 'F11.19' from "ICD10CM"
code "F11.20 Opioid dependence, uncomplicated": 'F11.20' from "ICD10CM"
code "F11.220 Opioid dependence with intoxication, uncomplicated": 'F11.220' from "ICD10CM"
code "F11.221 Opioid dependence with intoxication delirium": 'F11.221' from "ICD10CM"
code "F11.222 Opioid dependence with intoxication with perceptual disturbance": 'F11.222' from "ICD10CM"
code "F11.229 Opioid dependence with intoxication, unspecified": 'F11.229' from "ICD10CM"
code "F11.23 Opioid dependence with withdrawal": 'F11.23' from "ICD10CM"
code "F11.24 Opioid dependence with opioid-induced mood disorder": 'F11.24' from "ICD10CM"
code "F11.250 Opioid dependence with opioid-induced psychotic disorder with delusions": 'F11.250' from "ICD10CM"
code "F11.251 Opioid dependence with opioid-induced psychotic disorder with hallucinations": 'F11.251' from "ICD10CM"
code "F11.259 Opioid dependence with opioid-induced psychotic disorder, unspecified": 'F11.259' from "ICD10CM"
code "F11.281 Opioid dependence with opioid-induced sexual dysfunction": 'F11.281' from "ICD10CM"
code "F11.282 Opioid dependence with opioid-induced sleep disorder": 'F11.282' from "ICD10CM"
code "F11.288 Opioid dependence with other opioid-induced disorder": 'F11.288' from "ICD10CM"
code "F11.29 Opioid dependence with unspecified opioid-induced disorder": 'F11.29' from "ICD10CM"
code "F12.10 Cannabis abuse, uncomplicated": 'F12.10' from "ICD10CM"
code "F12.120 Cannabis abuse with intoxication, uncomplicated": 'F12.120' from "ICD10CM"
code "F12.121 Cannabis abuse with intoxication delirium": 'F12.121' from "ICD10CM"
code "F12.122 Cannabis abuse with intoxication with perceptual disturbance": 'F12.122' from "ICD10CM"
code "F12.129 Cannabis abuse with intoxication, unspecified": 'F12.129' from "ICD10CM"
code "F12.150 Cannabis abuse with psychotic disorder with delusions": 'F12.150' from "ICD10CM"
code "F12.151 Cannabis abuse with psychotic disorder with hallucinations": 'F12.151' from "ICD10CM"
code "F12.159 Cannabis abuse with psychotic disorder, unspecified": 'F12.159' from "ICD10CM"
code "F12.180 Cannabis abuse with cannabis-induced anxiety disorder": 'F12.180' from "ICD10CM"
code "F12.188 Cannabis abuse with other cannabis-induced disorder": 'F12.188' from "ICD10CM"
code "F12.19 Cannabis abuse with unspecified cannabis-induced disorder": 'F12.19' from "ICD10CM"
code "F12.20 Cannabis dependence, uncomplicated": 'F12.20' from "ICD10CM"
code "F12.220 Cannabis dependence with intoxication, uncomplicated": 'F12.220' from "ICD10CM"
code "F12.221 Cannabis dependence with intoxication delirium": 'F12.221' from "ICD10CM"
code "F12.222 Cannabis dependence with intoxication with perceptual disturbance": 'F12.222' from "ICD10CM"
code "F12.229 Cannabis dependence with intoxication, unspecified": 'F12.229' from "ICD10CM"
code "F12.23 Cannabis dependence with withdrawal": 'F12.23' from "ICD10CM"
code "F12.250 Cannabis dependence with psychotic disorder with delusions": 'F12.250' from "ICD10CM"
code "F12.251 Cannabis dependence with psychotic disorder with hallucinations": 'F12.251' from "ICD10CM"
code "F12.259 Cannabis dependence with psychotic disorder, unspecified": 'F12.259' from "ICD10CM"
code "F12.280 Cannabis dependence with cannabis-induced anxiety disorder": 'F12.280' from "ICD10CM"
code "F12.288 Cannabis dependence with other cannabis-induced disorder": 'F12.288' from "ICD10CM"
code "F12.29 Cannabis dependence with unspecified cannabis-induced disorder": 'F12.29' from "ICD10CM"
code "F12.93 Cannabis use, unspecified with withdrawal": 'F12.93' from "ICD10CM"
code "F13.10 Sedative, hypnotic or anxiolytic abuse, uncomplicated": 'F13.10' from "ICD10CM"
code "F13.120 Sedative, hypnotic or anxiolytic abuse with intoxication, uncomplicated": 'F13.120' from "ICD10CM"
code "F13.121 Sedative, hypnotic or anxiolytic abuse with intoxication delirium": 'F13.121' from "ICD10CM"
code "F13.129 Sedative, hypnotic or anxiolytic abuse with intoxication, unspecified": 'F13.129' from "ICD10CM"
code "F13.14 Sedative, hypnotic or anxiolytic abuse with sedative, hypnotic or anxiolytic-induced mood disorder": 'F13.14' from "ICD10CM"
code "F13.150 Sedative, hypnotic or anxiolytic abuse with sedative, hypnotic or anxiolytic-induced psychotic disorder with delusions": 'F13.150' from "ICD10CM"
code "F13.151 Sedative, hypnotic or anxiolytic abuse with sedative, hypnotic or anxiolytic-induced psychotic disorder with hallucinations": 'F13.151' from "ICD10CM"
code "F13.159 Sedative, hypnotic or anxiolytic abuse with sedative, hypnotic or anxiolytic-induced psychotic disorder, unspecified": 'F13.159' from "ICD10CM"
code "F13.180 Sedative, hypnotic or anxiolytic abuse with sedative, hypnotic or anxiolytic-induced anxiety disorder": 'F13.180' from "ICD10CM"
code "F13.181 Sedative, hypnotic or anxiolytic abuse with sedative, hypnotic or anxiolytic-induced sexual dysfunction": 'F13.181' from "ICD10CM"
code "F13.182 Sedative, hypnotic or anxiolytic abuse with sedative, hypnotic or anxiolytic-induced sleep disorder": 'F13.182' from "ICD10CM"
code "F13.188 Sedative, hypnotic or anxiolytic abuse with other sedative, hypnotic or anxiolytic-induced disorder": 'F13.188' from "ICD10CM"
code "F13.19 Sedative, hypnotic or anxiolytic abuse with unspecified sedative, hypnotic or anxiolytic-induced disorder": 'F13.19' from "ICD10CM"
code "F13.20 Sedative, hypnotic or anxiolytic dependence, uncomplicated": 'F13.20' from "ICD10CM"
code "F13.220 Sedative, hypnotic or anxiolytic dependence with intoxication, uncomplicated": 'F13.220' from "ICD10CM"
code "F13.221 Sedative, hypnotic or anxiolytic dependence with intoxication delirium": 'F13.221' from "ICD10CM"
code "F13.229 Sedative, hypnotic or anxiolytic dependence with intoxication, unspecified": 'F13.229' from "ICD10CM"
code "F13.230 Sedative, hypnotic or anxiolytic dependence with withdrawal, uncomplicated": 'F13.230' from "ICD10CM"
code "F13.231 Sedative, hypnotic or anxiolytic dependence with withdrawal delirium": 'F13.231' from "ICD10CM"
code "F13.232 Sedative, hypnotic or anxiolytic dependence with withdrawal with perceptual disturbance": 'F13.232' from "ICD10CM"
code "F13.239 Sedative, hypnotic or anxiolytic dependence with withdrawal, unspecified": 'F13.239' from "ICD10CM"
code "F13.24 Sedative, hypnotic or anxiolytic dependence with sedative, hypnotic or anxiolytic-induced mood disorder": 'F13.24' from "ICD10CM"
code "F13.250 Sedative, hypnotic or anxiolytic dependence with sedative, hypnotic or anxiolytic-induced psychotic disorder with delusions": 'F13.250' from "ICD10CM"
code "F13.251 Sedative, hypnotic or anxiolytic dependence with sedative, hypnotic or anxiolytic-induced psychotic disorder with hallucinations": 'F13.251' from "ICD10CM"
code "F13.259 Sedative, hypnotic or anxiolytic dependence with sedative, hypnotic or anxiolytic-induced psychotic disorder, unspecified": 'F13.259' from "ICD10CM"
code "F13.26 Sedative, hypnotic or anxiolytic dependence with sedative, hypnotic or anxiolytic-induced persisting amnestic disorder": 'F13.26' from "ICD10CM"
code "F13.27 Sedative, hypnotic or anxiolytic dependence with sedative, hypnotic or anxiolytic-induced persisting dementia": 'F13.27' from "ICD10CM"
code "F13.280 Sedative, hypnotic or anxiolytic dependence with sedative, hypnotic or anxiolytic-induced anxiety disorder": 'F13.280' from "ICD10CM"
code "F13.281 Sedative, hypnotic or anxiolytic dependence with sedative, hypnotic or anxiolytic-induced sexual dysfunction": 'F13.281' from "ICD10CM"
code "F13.282 Sedative, hypnotic or anxiolytic dependence with sedative, hypnotic or anxiolytic-induced sleep disorder": 'F13.282' from "ICD10CM"
code "F13.288 Sedative, hypnotic or anxiolytic dependence with other sedative, hypnotic or anxiolytic-induced disorder": 'F13.288' from "ICD10CM"
code "F13.29 Sedative, hypnotic or anxiolytic dependence with unspecified sedative, hypnotic or anxiolytic-induced disorder": 'F13.29' from "ICD10CM"
code "F14.10 Cocaine abuse, uncomplicated": 'F14.10' from "ICD10CM"
code "F14.120 Cocaine abuse with intoxication, uncomplicated": 'F14.120' from "ICD10CM"
code "F14.121 Cocaine abuse with intoxication with delirium": 'F14.121' from "ICD10CM"
code "F14.122 Cocaine abuse with intoxication with perceptual disturbance": 'F14.122' from "ICD10CM"
code "F14.129 Cocaine abuse with intoxication, unspecified": 'F14.129' from "ICD10CM"
code "F14.13 Cocaine abuse, unspecified with withdrawal": 'F14.13' from "ICD10CM"
code "F14.14 Cocaine abuse with cocaine-induced mood disorder": 'F14.14' from "ICD10CM"
code "F14.150 Cocaine abuse with cocaine-induced psychotic disorder with delusions": 'F14.150' from "ICD10CM"
code "F14.151 Cocaine abuse with cocaine-induced psychotic disorder with hallucinations": 'F14.151' from "ICD10CM"
code "F14.159 Cocaine abuse with cocaine-induced psychotic disorder, unspecified": 'F14.159' from "ICD10CM"
code "F14.180 Cocaine abuse with cocaine-induced anxiety disorder": 'F14.180' from "ICD10CM"
code "F14.181 Cocaine abuse with cocaine-induced sexual dysfunction": 'F14.181' from "ICD10CM"
code "F14.182 Cocaine abuse with cocaine-induced sleep disorder": 'F14.182' from "ICD10CM"
code "F14.188 Cocaine abuse with other cocaine-induced disorder": 'F14.188' from "ICD10CM"
code "F14.19 Cocaine abuse with unspecified cocaine-induced disorder": 'F14.19' from "ICD10CM"
code "F14.20 Cocaine dependence, uncomplicated": 'F14.20' from "ICD10CM"
code "F14.220 Cocaine dependence with intoxication, uncomplicated": 'F14.220' from "ICD10CM"
code "F14.221 Cocaine dependence with intoxication delirium": 'F14.221' from "ICD10CM"
code "F14.222 Cocaine dependence with intoxication with perceptual disturbance": 'F14.222' from "ICD10CM"
code "F14.229 Cocaine dependence with intoxication, unspecified": 'F14.229' from "ICD10CM"
code "F14.23 Cocaine dependence with withdrawal": 'F14.23' from "ICD10CM"
code "F14.24 Cocaine dependence with cocaine-induced mood disorder": 'F14.24' from "ICD10CM"
code "F14.250 Cocaine dependence with cocaine-induced psychotic disorder with delusions": 'F14.250' from "ICD10CM"
code "F14.251 Cocaine dependence with cocaine-induced psychotic disorder with hallucinations": 'F14.251' from "ICD10CM"
code "F14.259 Cocaine dependence with cocaine-induced psychotic disorder, unspecified": 'F14.259' from "ICD10CM"
code "F14.280 Cocaine dependence with cocaine-induced anxiety disorder": 'F14.280' from "ICD10CM"
code "F14.281 Cocaine dependence with cocaine-induced sexual dysfunction": 'F14.281' from "ICD10CM"
code "F14.282 Cocaine dependence with cocaine-induced sleep disorder": 'F14.282' from "ICD10CM"
code "F14.288 Cocaine dependence with other cocaine-induced disorder": 'F14.288' from "ICD10CM"
code "F14.29 Cocaine dependence with unspecified cocaine-induced disorder": 'F14.29' from "ICD10CM"
code "F15.10 Other stimulant abuse, uncomplicated": 'F15.10' from "ICD10CM"
code "F15.120 Other stimulant abuse with intoxication, uncomplicated": 'F15.120' from "ICD10CM"
code "F15.121 Other stimulant abuse with intoxication delirium": 'F15.121' from "ICD10CM"
code "F15.122 Other stimulant abuse with intoxication with perceptual disturbance": 'F15.122' from "ICD10CM"
code "F15.129 Other stimulant abuse with intoxication, unspecified": 'F15.129' from "ICD10CM"
code "F15.13 Other stimulant abuse with withdrawal": 'F15.13' from "ICD10CM"
code "F15.14 Other stimulant abuse with stimulant-induced mood disorder": 'F15.14' from "ICD10CM"
code "F15.150 Other stimulant abuse with stimulant-induced psychotic disorder with delusions": 'F15.150' from "ICD10CM"
code "F15.151 Other stimulant abuse with stimulant-induced psychotic disorder with hallucinations": 'F15.151' from "ICD10CM"
code "F15.159 Other stimulant abuse with stimulant-induced psychotic disorder, unspecified": 'F15.159' from "ICD10CM"
code "F15.180 Other stimulant abuse with stimulant-induced anxiety disorder": 'F15.180' from "ICD10CM"
code "F15.181 Other stimulant abuse with stimulant-induced sexual dysfunction": 'F15.181' from "ICD10CM"
code "F15.182 Other stimulant abuse with stimulant-induced sleep disorder": 'F15.182' from "ICD10CM"
code "F15.188 Other stimulant abuse with other stimulant-induced disorder": 'F15.188' from "ICD10CM"
code "F15.19 Other stimulant abuse with unspecified stimulant-induced disorder": 'F15.19' from "ICD10CM"
code "F15.20 Other stimulant dependence, uncomplicated": 'F15.20' from "ICD10CM"
code "F15.220 Other stimulant dependence with intoxication, uncomplicated": 'F15.220' from "ICD10CM"
code "F15.221 Other stimulant dependence with intoxication delirium": 'F15.221' from "ICD10CM"
code "F15.222 Other stimulant dependence with intoxication with perceptual disturbance": 'F15.222' from "ICD10CM"
code "F15.229 Other stimulant dependence with intoxication, unspecified": 'F15.229' from "ICD10CM"
code "F15.23 Other stimulant dependence with withdrawal": 'F15.23' from "ICD10CM"
code "F15.24 Other stimulant dependence with stimulant-induced mood disorder": 'F15.24' from "ICD10CM"
code "F15.250 Other stimulant dependence with stimulant-induced psychotic disorder with delusions": 'F15.250' from "ICD10CM"
code "F15.251 Other stimulant dependence with stimulant-induced psychotic disorder with hallucinations": 'F15.251' from "ICD10CM"
code "F15.259 Other stimulant dependence with stimulant-induced psychotic disorder, unspecified": 'F15.259' from "ICD10CM"
code "F15.280 Other stimulant dependence with stimulant-induced anxiety disorder": 'F15.280' from "ICD10CM"
code "F15.281 Other stimulant dependence with stimulant-induced sexual dysfunction": 'F15.281' from "ICD10CM"
code "F15.282 Other stimulant dependence with stimulant-induced sleep disorder": 'F15.282' from "ICD10CM"
code "F15.288 Other stimulant dependence with other stimulant-induced disorder": 'F15.288' from "ICD10CM"
code "F15.29 Other stimulant dependence with unspecified stimulant-induced disorder": 'F15.29' from "ICD10CM"
code "F16.10 Hallucinogen abuse, uncomplicated": 'F16.10' from "ICD10CM"
code "F16.120 Hallucinogen abuse with intoxication, uncomplicated": 'F16.120' from "ICD10CM"
code "F16.121 Hallucinogen abuse with intoxication with delirium": 'F16.121' from "ICD10CM"
code "F16.122 Hallucinogen abuse with intoxication with perceptual disturbance": 'F16.122' from "ICD10CM"
code "F16.129 Hallucinogen abuse with intoxication, unspecified": 'F16.129' from "ICD10CM"
code "F16.14 Hallucinogen abuse with hallucinogen-induced mood disorder": 'F16.14' from "ICD10CM"
code "F16.150 Hallucinogen abuse with hallucinogen-induced psychotic disorder with delusions": 'F16.150' from "ICD10CM"
code "F16.151 Hallucinogen abuse with hallucinogen-induced psychotic disorder with hallucinations": 'F16.151' from "ICD10CM"
code "F16.159 Hallucinogen abuse with hallucinogen-induced psychotic disorder, unspecified": 'F16.159' from "ICD10CM"
code "F16.180 Hallucinogen abuse with hallucinogen-induced anxiety disorder": 'F16.180' from "ICD10CM"
code "F16.183 Hallucinogen abuse with hallucinogen persisting perception disorder (flashbacks)": 'F16.183' from "ICD10CM"
code "F16.188 Hallucinogen abuse with other hallucinogen-induced disorder": 'F16.188' from "ICD10CM"
code "F16.19 Hallucinogen abuse with unspecified hallucinogen-induced disorder": 'F16.19' from "ICD10CM"
code "F16.20 Hallucinogen dependence, uncomplicated": 'F16.20' from "ICD10CM"
code "F16.220 Hallucinogen dependence with intoxication, uncomplicated": 'F16.220' from "ICD10CM"
code "F16.221 Hallucinogen dependence with intoxication with delirium": 'F16.221' from "ICD10CM"
code "F16.229 Hallucinogen dependence with intoxication, unspecified": 'F16.229' from "ICD10CM"
code "F16.24 Hallucinogen dependence with hallucinogen-induced mood disorder": 'F16.24' from "ICD10CM"
code "F16.250 Hallucinogen dependence with hallucinogen-induced psychotic disorder with delusions": 'F16.250' from "ICD10CM"
code "F16.251 Hallucinogen dependence with hallucinogen-induced psychotic disorder with hallucinations": 'F16.251' from "ICD10CM"
code "F16.259 Hallucinogen dependence with hallucinogen-induced psychotic disorder, unspecified": 'F16.259' from "ICD10CM"
code "F16.280 Hallucinogen dependence with hallucinogen-induced anxiety disorder": 'F16.280' from "ICD10CM"
code "F16.283 Hallucinogen dependence with hallucinogen persisting perception disorder (flashbacks)": 'F16.283' from "ICD10CM"
code "F16.288 Hallucinogen dependence with other hallucinogen-induced disorder": 'F16.288' from "ICD10CM"
code "F16.29 Hallucinogen dependence with unspecified hallucinogen-induced disorder": 'F16.29' from "ICD10CM"
code "F18.10 Inhalant abuse, uncomplicated": 'F18.10' from "ICD10CM"
code "F18.120 Inhalant abuse with intoxication, uncomplicated": 'F18.120' from "ICD10CM"
code "F18.121 Inhalant abuse with intoxication delirium": 'F18.121' from "ICD10CM"
code "F18.129 Inhalant abuse with intoxication, unspecified": 'F18.129' from "ICD10CM"
code "F18.14 Inhalant abuse with inhalant-induced mood disorder": 'F18.14' from "ICD10CM"
code "F18.150 Inhalant abuse with inhalant-induced psychotic disorder with delusions": 'F18.150' from "ICD10CM"
code "F18.151 Inhalant abuse with inhalant-induced psychotic disorder with hallucinations": 'F18.151' from "ICD10CM"
code "F18.159 Inhalant abuse with inhalant-induced psychotic disorder, unspecified": 'F18.159' from "ICD10CM"
code "F18.17 Inhalant abuse with inhalant-induced dementia": 'F18.17' from "ICD10CM"
code "F18.180 Inhalant abuse with inhalant-induced anxiety disorder": 'F18.180' from "ICD10CM"
code "F18.188 Inhalant abuse with other inhalant-induced disorder": 'F18.188' from "ICD10CM"
code "F18.19 Inhalant abuse with unspecified inhalant-induced disorder": 'F18.19' from "ICD10CM"
code "F18.20 Inhalant dependence, uncomplicated": 'F18.20' from "ICD10CM"
code "F18.220 Inhalant dependence with intoxication, uncomplicated": 'F18.220' from "ICD10CM"
code "F18.221 Inhalant dependence with intoxication delirium": 'F18.221' from "ICD10CM"
code "F18.229 Inhalant dependence with intoxication, unspecified": 'F18.229' from "ICD10CM"
code "F18.24 Inhalant dependence with inhalant-induced mood disorder": 'F18.24' from "ICD10CM"
code "F18.250 Inhalant dependence with inhalant-induced psychotic disorder with delusions": 'F18.250' from "ICD10CM"
code "F18.251 Inhalant dependence with inhalant-induced psychotic disorder with hallucinations": 'F18.251' from "ICD10CM"
code "F18.259 Inhalant dependence with inhalant-induced psychotic disorder, unspecified": 'F18.259' from "ICD10CM"
code "F18.27 Inhalant dependence with inhalant-induced dementia": 'F18.27' from "ICD10CM"
code "F18.280 Inhalant dependence with inhalant-induced anxiety disorder": 'F18.280' from "ICD10CM"
code "F18.288 Inhalant dependence with other inhalant-induced disorder": 'F18.288' from "ICD10CM"
code "F18.29 Inhalant dependence with unspecified inhalant-induced disorder": 'F18.29' from "ICD10CM"
code "F19.10 Other psychoactive substance abuse, uncomplicated": 'F19.10' from "ICD10CM"
code "F19.120 Other psychoactive substance abuse with intoxication, uncomplicated": 'F19.120' from "ICD10CM"
code "F19.121 Other psychoactive substance abuse with intoxication delirium": 'F19.121' from "ICD10CM"
code "F19.122 Other psychoactive substance abuse with intoxication with perceptual disturbances": 'F19.122' from "ICD10CM"
code "F19.129 Other psychoactive substance abuse with intoxication, unspecified": 'F19.129' from "ICD10CM"
code "F19.14 Other psychoactive substance abuse with psychoactive substance-induced mood disorder": 'F19.14' from "ICD10CM"
code "F19.150 Other psychoactive substance abuse with psychoactive substance-induced psychotic disorder with delusions": 'F19.150' from "ICD10CM"
code "F19.151 Other psychoactive substance abuse with psychoactive substance-induced psychotic disorder with hallucinations": 'F19.151' from "ICD10CM"
code "F19.159 Other psychoactive substance abuse with psychoactive substance-induced psychotic disorder, unspecified": 'F19.159' from "ICD10CM"
code "F19.16 Other psychoactive substance abuse with psychoactive substance-induced persisting amnestic disorder": 'F19.16' from "ICD10CM"
code "F19.17 Other psychoactive substance abuse with psychoactive substance-induced persisting dementia": 'F19.17' from "ICD10CM"
code "F19.180 Other psychoactive substance abuse with psychoactive substance-induced anxiety disorder": 'F19.180' from "ICD10CM"
code "F19.181 Other psychoactive substance abuse with psychoactive substance-induced sexual dysfunction": 'F19.181' from "ICD10CM"
code "F19.182 Other psychoactive substance abuse with psychoactive substance-induced sleep disorder": 'F19.182' from "ICD10CM"
code "F19.188 Other psychoactive substance abuse with other psychoactive substance-induced disorder": 'F19.188' from "ICD10CM"
code "F19.19 Other psychoactive substance abuse with unspecified psychoactive substance-induced disorder": 'F19.19' from "ICD10CM"
code "F19.20 Other psychoactive substance dependence, uncomplicated": 'F19.20' from "ICD10CM"
code "F19.220 Other psychoactive substance dependence with intoxication, uncomplicated": 'F19.220' from "ICD10CM"
code "F19.221 Other psychoactive substance dependence with intoxication delirium": 'F19.221' from "ICD10CM"
code "F19.222 Other psychoactive substance dependence with intoxication with perceptual disturbance": 'F19.222' from "ICD10CM"
code "F19.229 Other psychoactive substance dependence with intoxication, unspecified": 'F19.229' from "ICD10CM"
code "F19.230 Other psychoactive substance dependence with withdrawal, uncomplicated": 'F19.230' from "ICD10CM"
code "F19.231 Other psychoactive substance dependence with withdrawal delirium": 'F19.231' from "ICD10CM"
code "F19.232 Other psychoactive substance dependence with withdrawal with perceptual disturbance": 'F19.232' from "ICD10CM"
code "F19.239 Other psychoactive substance dependence with withdrawal, unspecified": 'F19.239' from "ICD10CM"
code "F19.24 Other psychoactive substance dependence with psychoactive substance-induced mood disorder": 'F19.24' from "ICD10CM"
code "F19.250 Other psychoactive substance dependence with psychoactive substance-induced psychotic disorder with delusions": 'F19.250' from "ICD10CM"
code "F19.251 Other psychoactive substance dependence with psychoactive substance-induced psychotic disorder with hallucinations": 'F19.251' from "ICD10CM"
code "F19.259 Other psychoactive substance dependence with psychoactive substance-induced psychotic disorder, unspecified": 'F19.259' from "ICD10CM"
code "F19.26 Other psychoactive substance dependence with psychoactive substance-induced persisting amnestic disorder": 'F19.26' from "ICD10CM"
code "F19.27 Other psychoactive substance dependence with psychoactive substance-induced persisting dementia": 'F19.27' from "ICD10CM"
code "F19.280 Other psychoactive substance dependence with psychoactive substance-induced anxiety disorder": 'F19.280' from "ICD10CM"
code "F19.281 Other psychoactive substance dependence with psychoactive substance-induced sexual dysfunction": 'F19.281' from "ICD10CM"
code "F19.282 Other psychoactive substance dependence with psychoactive substance-induced sleep disorder": 'F19.282' from "ICD10CM"
code "F19.288 Other psychoactive substance dependence with other psychoactive substance-induced disorder": 'F19.288' from "ICD10CM"
code "F19.29 Other psychoactive substance dependence with unspecified psychoactive substance-induced disorder": 'F19.29' from "ICD10CM"

// Intentional self-harm: the "Diagnosis Codes" tab of the CMS codebook.
code "T14.91XA Suicide attempt, initial encounter": 'T14.91XA' from "ICD10CM"
code "T14.91XD Suicide attempt, subsequent encounter": 'T14.91XD' from "ICD10CM"
code "T14.91XS Suicide attempt, sequela": 'T14.91XS' from "ICD10CM"
code "T36.0X2A Poisoning by penicillins, intentional self-harm, initial encounter": 'T36.0X2A' from "ICD10CM"
code "T36.0X2D Poisoning by penicillins, intentional self-harm, subsequent encounter": 'T36.0X2D' from "ICD10CM"
code "T36.0X2S Poisoning by penicillins, intentional self-harm, sequela": 'T36.0X2S' from "ICD10CM"
code "T36.1X2A Poisoning by cephalosporins and other beta-lactam antibiotics, intentional self-harm, initial encounter": 'T36.1X2A' from "ICD10CM"
code "T36.1X2D Poisoning by cephalosporins and other beta-lactam antibiotics, intentional self-harm, subsequent encounter": 'T36.1X2D' from "ICD10CM"
code "T36.1X2S Poisoning by cephalosporins and other beta-lactam antibiotics, intentional self-harm, sequela": 'T36.1X2S' from "ICD10CM"
code "T36.2X2A Poisoning by chloramphenicol group, intentional self-harm, initial encounter": 'T36.2X2A' from "ICD10CM"
code "T36.2X2D Poisoning by chloramphenicol group, intentional self-harm, subsequent encounter": 'T36.2X2D' from "ICD10CM"
code "T36.2X2S Poisoning by chloramphenicol group, intentional self-harm, sequela": 'T36.2X2S' from "ICD10CM"
code "T36.3X2A Poisoning by macrolides, intentional self-harm, initial encounter": 'T36.3X2A' from "ICD10CM"
code "T36.3X2D Poisoning by macrolides, intentional self-harm, subsequent encounter": 'T36.3X2D' from "ICD10CM"
code "T36.3X2S Poisoning by macrolides, intentional self-harm, sequela": 'T36.3X2S' from "ICD10CM"
code "T36.4X2A Poisoning by tetracyclines, intentional self-harm, initial encounter": 'T36.4X2A' from "ICD10CM"
code "T36.4X2D Poisoning by tetracyclines, intentional self-harm, subsequent encounter": 'T36.4X2D' from "ICD10CM"
code "T36.4X2S Poisoning by tetracyclines, intentional self-harm, sequela": 'T36.4X2S' from "ICD10CM"
code "T36.5X2A Poisoning by aminoglycosides, intentional self-harm, initial encounter": 'T36.5X2A' from "ICD10CM"
code "T36.5X2D Poisoning by aminoglycosides, intentional self-harm, subsequent encounter": 'T36.5X2D' from "ICD10CM"
code "T36.5X2S Poisoning by aminoglycosides, intentional self-harm, sequela": 'T36.5X2S' from "ICD10CM"
code "T36.6X2A Poisoning by rifampicins, intentional self-harm, initial encounter": 'T36.6X2A' from "ICD10CM"
code "T36.6X2D Poisoning by rifampicins, intentional self-harm, subsequent encounter": 'T36.6X2D' from "ICD10CM"
code "T36.6X2S Poisoning by rifampicins, intentional self-harm, sequela": 'T36.6X2S' from "ICD10CM"
code "T36.7X2A Poisoning by antifungal antibiotics, systemically used, intentional self-harm, initial encounter": 'T36.7X2A' from "ICD10CM"
code "T36.7X2D Poisoning by antifungal antibiotics, systemically used, intentional self-harm, subsequent encounter": 'T36.7X2D' from "ICD10CM"
code "T36.7X2S Poisoning by antifungal antibiotics, systemically used, intentional self-harm, sequela": 'T36.7X2S' from "ICD10CM"
code "T36.8X2A Poisoning by other systemic antibiotics, intentional self-harm, initial encounter": 'T36.8X2A' from "ICD10CM"
code "T36.8X2D Poisoning by other systemic antibiotics, intentional self-harm, subsequent encounter": 'T36.8X2D' from "ICD10CM"
code "T36.8X2S Poisoning by other systemic antibiotics, intentional self-harm, sequela": 'T36.8X2S' from "ICD10CM"
code "T36.92XA Poisoning by unspecified systemic antibiotic, intentional self-harm, initial encounter": 'T36.92XA' from "ICD10CM"
code "T36.92XD Poisoning by unspecified systemic antibiotic, intentional self-harm, subsequent encounter": 'T36.92XD' from "ICD10CM"
code "T36.92XS Poisoning by unspecified systemic antibiotic, intentional self-harm, sequela": 'T36.92XS' from "ICD10CM"
code "T37.0X2A Poisoning by sulfonamides, intentional self-harm, initial encounter": 'T37.0X2A' from "ICD10CM"
code "T37.0X2D Poisoning by sulfonamides, intentional self-harm, subsequent encounter": 'T37.0X2D' from "ICD10CM"
code "T37.0X2S Poisoning by sulfonamides, intentional self-harm, sequela": 'T37.0X2S' from "ICD10CM"
code "T37.1X2A Poisoning by antimycobacterial drugs, intentional self-harm, initial encounter": 'T37.1X2A' from "ICD10CM"
code "T37.1X2D Poisoning by antimycobacterial drugs, intentional self-harm, subsequent encounter": 'T37.1X2D' from "ICD10CM"
code "T37.1X2S Poisoning by antimycobacterial drugs, intentional self-harm, sequela": 'T37.1X2S' from "ICD10CM"
code "T37.2X2A Poisoning by antimalarials and drugs acting on other blood protozoa, intentional self-harm, initial encounter": 'T37.2X2A' from "ICD10CM"
code "T37.2X2D Poisoning by antimalarials and drugs acting on other blood protozoa, intentional self-harm, subsequent encounter": 'T37.2X2D' from "ICD10CM"
code "T37.2X2S Poisoning by antimalarials and drugs acting on other blood protozoa, intentional self-harm, sequela": 'T37.2X2S' from "ICD10CM"
code "T37.3X2A Poisoning by other antiprotozoal drugs, intentional self-harm, initial encounter": 'T37.3X2A' from "ICD10CM"
code "T37.3X2D Poisoning by other antiprotozoal drugs, intentional self-harm, subsequent encounter": 'T37.3X2D' from "ICD10CM"
code "T37.3X2S Poisoning by other antiprotozoal drugs, intentional self-harm, sequela": 'T37.3X2S' from "ICD10CM"
code "T37.4X2A Poisoning by anthelminthics, intentional self-harm, initial encounter": 'T37.4X2A' from "ICD10CM"
code "T37.4X2D Poisoning by anthelminthics, intentional self-harm, subsequent encounter": 'T37.4X2D' from "ICD10CM"
code "T37.4X2S Poisoning by anthelminthics, intentional self-harm, sequela": 'T37.4X2S' from "ICD10CM"
code "T37.5X2A Poisoning by antiviral drugs, intentional self-harm, initial encounter": 'T37.5X2A' from "ICD10CM"
code "T37.5X2D Poisoning by antiviral drugs, intentional self-harm, subsequent encounter": 'T37.5X2D' from "ICD10CM"
code "T37.5X2S Poisoning by antiviral drugs, intentional self-harm, sequela": 'T37.5X2S' from "ICD10CM"
code "T37.8X2A Poisoning by other specified systemic anti-infectives and antiparasitics, intentional self-harm, initial encounter": 'T37.8X2A' from "ICD10CM"
code "T37.8X2D Poisoning by other specified systemic anti-infectives and antiparasitics, intentional self-harm, subsequent encounter": 'T37.8X2D' from "ICD10CM"
code "T37.8X2S Poisoning by other specified systemic anti-infectives and antiparasitics, intentional self-harm, sequela": 'T37.8X2S' from "ICD10CM"
code "T37.92XA Poisoning by unspecified systemic anti-infective and antiparasitics, intentional self-harm, initial encounter": 'T37.92XA' from "ICD10CM"
code "T37.92XD Poisoning by unspecified systemic anti-infective and antiparasitics, intentional self-harm, subsequent encounter": 'T37.92XD' from "ICD10CM"
code "T37.92XS Poisoning by unspecified systemic anti-infective and antiparasitics, intentional self-harm, sequela": 'T37.92XS' from "ICD10CM"
code "T38.0X2A Poisoning by glucocorticoids and synthetic analogues, intentional self-harm, initial encounter": 'T38.0X2A' from "ICD10CM"
code "T38.0X2D Poisoning by glucocorticoids and synthetic analogues, intentional self-harm, subsequent encounter": 'T38.0X2D' from "ICD10CM"
code "T38.0X2S Poisoning by glucocorticoids and synthetic analogues, intentional self-harm, sequela": 'T38.0X2S' from "ICD10CM"
code "T38.1X2A Poisoning by thyroid hormones and substitutes, intentional self-harm, initial encounter": 'T38.1X2A' from "ICD10CM"
code "T38.1X2D Poisoning by thyroid hormones and substitutes, intentional self-harm, subsequent encounter": 'T38.1X2D' from "ICD10CM"
code "T38.1X2S Poisoning by thyroid hormones and substitutes, intentional self-harm, sequela": 'T38.1X2S' from "ICD10CM"
code "T38.2X2A Poisoning by antithyroid drugs, intentional self-harm, initial encounter": 'T38.2X2A' from "ICD10CM"
code "T38.2X2D Poisoning by antithyroid drugs, intentional self-harm, subsequent encounter": 'T38.2X2D' from "ICD10CM"
code "T38.2X2S Poisoning by antithyroid drugs, intentional self-harm, sequela": 'T38.2X2S' from "ICD10CM"
code "T38.3X2A Poisoning by insulin and oral hypoglycemic [antidiabetic] drugs, intentional self-harm, initial encounter": 'T38.3X2A' from "ICD10CM"
code "T38.3X2D Poisoning by insulin and oral hypoglycemic [antidiabetic] drugs, intentional self-harm, subsequent encounter": 'T38.3X2D' from "ICD10CM"
code "T38.3X2S Poisoning by insulin and oral hypoglycemic [antidiabetic] drugs, intentional self-harm, sequela": 'T38.3X2S' from "ICD10CM"
code "T38.4X2A Poisoning by oral contraceptives, intentional self-harm, initial encounter": 'T38.4X2A' from "ICD10CM"
code "T38.4X2D Poisoning by oral contraceptives, intentional self-harm, subsequent encounter": 'T38.4X2D' from "ICD10CM"
code "T38.4X2S Poisoning by oral contraceptives, intentional self-harm, sequela": 'T38.4X2S' from "ICD10CM"
code "T38.5X2A Poisoning by other estrogens and progestogens, intentional self-harm, initial encounter": 'T38.5X2A' from "ICD10CM"
code "T38.5X2D Poisoning by other estrogens and progestogens, intentional self-harm, subsequent encounter": 'T38.5X2D' from "ICD10CM"
code "T38.5X2S Poisoning by other estrogens and progestogens, intentional self-harm, sequela": 'T38.5X2S' from "ICD10CM"
code "T38.6X2A Poisoning by antigonadotrophins, antiestrogens, antiandrogens, not elsewhere classified, intentional self-harm, initial encounter": 'T38.6X2A' from "ICD10CM"
code "T38.6X2D Poisoning by antigonadotrophins, antiestrogens, antiandrogens, not elsewhere classified, intentional self-harm, subsequent encounter": 'T38.6X2D' from "ICD10CM"
code "T38.6X2S Poisoning by antigonadotrophins, antiestrogens, antiandrogens, not elsewhere classified, intentional self-harm, sequela": 'T38.6X2S' from "ICD10CM"
code "T38.7X2A Poisoning by androgens and anabolic congeners, intentional self-harm, initial encounter": 'T38.7X2A' from "ICD10CM"
code "T38.7X2D Poisoning by androgens and anabolic congeners, intentional self-harm, subsequent encounter": 'T38.7X2D' from "ICD10CM"
code "T38.7X2S Poisoning by androgens and anabolic congeners, intentional self-harm, sequela": 'T38.7X2S' from "ICD10CM"
code "T38.802A Poisoning by unspecified hormones and synthetic substitutes, intentional self-harm, initial encounter": 'T38.802A' from "ICD10CM"
code "T38.802D Poisoning by unspecified hormones and synthetic substitutes, intentional self-harm, subsequent encounter": 'T38.802D' from "ICD10CM"
code "T38.802S Poisoning by unspecified hormones and synthetic substitutes, intentional self-harm, sequela": 'T38.802S' from "ICD10CM"
code "T38.812A Poisoning by anterior pituitary [adenohypophyseal] hormones, intentional self-harm, initial encounter": 'T38.812A' from "ICD10CM"
code "T38.812D Poisoning by anterior pituitary [adenohypophyseal] hormones, intentional self-harm, subsequent encounter": 'T38.812D' from "ICD10CM"
code "T38.812S Poisoning by anterior pituitary [adenohypophyseal] hormones, intentional self-harm, sequela": 'T38.812S' from "ICD10CM"
code "T38.892A Poisoning by other hormones and synthetic substitutes, intentional self-harm, initial encounter": 'T38.892A' from "ICD10CM"
code "T38.892D Poisoning by other hormones and synthetic substitutes, intentional self-harm, subsequent encounter": 'T38.892D' from "ICD10CM"
code "T38.892S Poisoning by other hormones and synthetic substitutes, intentional self-harm, sequela": 'T38.892S' from "ICD10CM"
code "T38.902A Poisoning by unspecified hormone antagonists, intentional self-harm, initial encounter": 'T38.902A' from "ICD10CM"
code "T38.902D Poisoning by unspecified hormone antagonists, intentional self-harm, subsequent encounter": 'T38.902D' from "ICD10CM"
code "T38.902S Poisoning by unspecified hormone antagonists, intentional self-harm, sequela": 'T38.902S' from "ICD10CM"
code "T38.992A Poisoning by other hormone antagonists, intentional self-harm, initial encounter": 'T38.992A' from "ICD10CM"
code "T38.992D Poisoning by other hormone antagonists, intentional self-harm, subsequent encounter": 'T38.992D' from "ICD10CM"
code "T38.992S Poisoning by other hormone antagonists, intentional self-harm, sequela": 'T38.992S' from "ICD10CM"
code "T39.012A Poisoning by aspirin, intentional self-harm, initial encounter": 'T39.012A' from "ICD10CM"
code "T39.012D Poisoning by aspirin, intentional self-harm, subsequent encounter": 'T39.012D' from "ICD10CM"
code "T39.012S Poisoning by aspirin, intentional self-harm, sequela": 'T39.012S' from "ICD10CM"
code "T39.092A Poisoning by salicylates, intentional self-harm, initial encounter": 'T39.092A' from "ICD10CM"
code "T39.092D Poisoning by salicylates, intentional self-harm, subsequent encounter": 'T39.092D' from "ICD10CM"
code "T39.092S Poisoning by salicylates, intentional self-harm, sequela": 'T39.092S' from "ICD10CM"
code "T39.1X2A Poisoning by 4-Aminophenol derivatives, intentional self-harm, initial encounter": 'T39.1X2A' from "ICD10CM"
code "T39.1X2D Poisoning by 4-Aminophenol derivatives, intentional self-harm, subsequent encounter": 'T39.1X2D' from "ICD10CM"
code "T39.1X2S Poisoning by 4-Aminophenol derivatives, intentional self-harm, sequela": 'T39.1X2S' from "ICD10CM"
code "T39.2X2A Poisoning by pyrazolone derivatives, intentional self-harm, initial encounter": 'T39.2X2A' from "ICD10CM"
code "T39.2X2D Poisoning by pyrazolone derivatives, intentional self-harm, subsequent encounter": 'T39.2X2D' from "ICD10CM"
code "T39.2X2S Poisoning by pyrazolone derivatives, intentional self-harm, sequela": 'T39.2X2S' from "ICD10CM"
code "T39.312A Poisoning by propionic acid derivatives, intentional self-harm, initial encounter": 'T39.312A' from "ICD10CM"
code "T39.312D Poisoning by propionic acid derivatives, intentional self-harm, subsequent encounter": 'T39.312D' from "ICD10CM"
code "T39.312S Poisoning by propionic acid derivatives, intentional self-harm, sequela": 'T39.312S' from "ICD10CM"
code "T39.392A Poisoning by other nonsteroidal anti-inflammatory drugs [NSAID], intentional self-harm, initial encounter": 'T39.392A' from "ICD10CM"
code "T39.392D Poisoning by other nonsteroidal anti-inflammatory drugs [NSAID], intentional self-harm, subsequent encounter": 'T39.392D' from "ICD10CM"
code "T39.392S Poisoning by other nonsteroidal anti-inflammatory drugs [NSAID], intentional self-harm, sequela": 'T39.392S' from "ICD10CM"
code "T39.4X2A Poisoning by antirheumatics, not elsewhere classified, intentional self-harm, initial encounter": 'T39.4X2A' from "ICD10CM"
code "T39.4X2D Poisoning by antirheumatics, not elsewhere classified, intentional self-harm, subsequent encounter": 'T39.4X2D' from "ICD10CM"
code "T39.4X2S Poisoning by antirheumatics, not elsewhere classified, intentional self-harm, sequela": 'T39.4X2S' from "ICD10CM"
code "T39.8X2A Poisoning by other nonopioid analgesics and antipyretics, not elsewhere classified, intentional self-harm, initial encounter": 'T39.8X2A' from "ICD10CM"
code "T39.8X2D Poisoning by other nonopioid analgesics and antipyretics, not elsewhere classified, intentional self-harm, subsequent encounter": 'T39.8X2D' from "ICD10CM"
code "T39.8X2S Poisoning by other nonopioid analgesics and antipyretics, not elsewhere classified, intentional self-harm, sequela": 'T39.8X2S' from "ICD10CM"
code "T39.92XA Poisoning by unspecified nonopioid analgesic, antipyretic and antirheumatic, intentional self-harm, initial encounter": 'T39.92XA' from "ICD10CM"
code "T39.92XD Poisoning by unspecified nonopioid analgesic, antipyretic and antirheumatic, intentional self-harm, subsequent encounter": 'T39.92XD' from "ICD10CM"
code "T39.92XS Poisoning by unspecified nonopioid analgesic, antipyretic and antirheumatic, intentional self-harm, sequela": 'T39.92XS' from "ICD10CM"
code "T40.0X2A Poisoning by opium, intentional self-harm, initial encounter": 'T40.0X2A' from "ICD10CM"
code "T40.0X2D Poisoning by opium, intentional self-harm, subsequent encounter": 'T40.0X2D' from "ICD10CM"
code "T40.0X2S Poisoning by opium, intentional self-harm, sequela": 'T40.0X2S' from "ICD10CM"
code "T40.1X2A Poisoning by heroin, intentional self-harm, initial encounter": 'T40.1X2A' from "ICD10CM"
code "T40.1X2D Poisoning by heroin, intentional self-harm, subsequent encounter": 'T40.1X2D' from "ICD10CM"
code "T40.1X2S Poisoning by heroin, intentional self-harm, sequela": 'T40.1X2S' from "ICD10CM"
code "T40.2X2A Poisoning by other opioids, intentional self-harm, initial encounter": 'T40.2X2A' from "ICD10CM"
code "T40.2X2D Poisoning by other opioids, intentional self-harm, subsequent encounter": 'T40.2X2D' from "ICD10CM"
code "T40.2X2S Poisoning by other opioids, intentional self-harm, sequela": 'T40.2X2S' from "ICD10CM"
code "T40.3X2A Poisoning by methadone, intentional self-harm, initial encounter": 'T40.3X2A' from "ICD10CM"
code "T40.3X2D Poisoning by methadone, intentional self-harm, subsequent encounter": 'T40.3X2D' from "ICD10CM"
code "T40.3X2S Poisoning by methadone, intentional self-harm, sequela": 'T40.3X2S' from "ICD10CM"
code "T40.412A Poisoning by fentanyl or fentanyl analogs, intentional self-harm, initial encounter": 'T40.412A' from "ICD10CM"
code "T40.412D Poisoning by fentanyl or fentanyl analogs, intentional self-harm, subsequent encounter": 'T40.412D' from "ICD10CM"
code "T40.412S Poisoning by fentanyl or fentanyl analogs, intentional self-harm, sequela": 'T40.412S' from "ICD10CM"
code "T40.422A Poisoning by tramadol, intentional self-harm, initial encounter": 'T40.422A' from "ICD10CM"
code "T40.422D Poisoning by tramadol, intentional self-harm, subsequent encounter": 'T40.422D' from "ICD10CM"
code "T40.422S Poisoning by tramadol, intentional self-harm, sequela": 'T40.422S' from "ICD10CM"
code "T40.492A Poisoning by other synthetic narcotics, intentional self-harm, initial encounter": 'T40.492A' from "ICD10CM"
code "T40.492D Poisoning by other synthetic narcotics, intentional self-harm, subsequent encounter": 'T40.492D' from "ICD10CM"
code "T40.492S Poisoning by other synthetic narcotics, intentional self-harm, sequela": 'T40.492S' from "ICD10CM"
code "T40.5X2A Poisoning by cocaine, intentional self-harm, initial encounter": 'T40.5X2A' from "ICD10CM"
code "T40.5X2D Poisoning by cocaine, intentional self-harm, subsequent encounter": 'T40.5X2D' from "ICD10CM"
code "T40.5X2S Poisoning by cocaine, intentional self-harm, sequela": 'T40.5X2S' from "ICD10CM"
code "T40.602A Poisoning by unspecified narcotics, intentional self-harm, initial encounter": 'T40.602A' from "ICD10CM"
code "T40.602D Poisoning by unspecified narcotics, intentional self-harm, subsequent encounter": 'T40.602D' from "ICD10CM"
code "T40.602S Poisoning by unspecified narcotics, intentional self-harm, sequela": 'T40.602S' from "ICD10CM"
code "T40.692A Poisoning by other narcotics, intentional self-harm, initial encounter": 'T40.692A' from "ICD10CM"
code "T40.692D Poisoning by other narcotics, intentional self-harm, subsequent encounter": 'T40.692D' from "ICD10CM"
code "T40.692S Poisoning by other narcotics, intentional self-harm, sequela": 'T40.692S' from "ICD10CM"
code "T40.712A Poisoning by cannabis, intentional self-harm, initial encounter": 'T40.712A' from "ICD10CM"
code "T40.712D Poisoning by cannabis, intentional self-harm, subsequent encounter": 'T40.712D' from "ICD10CM"
code "T40.712S Poisoning by cannabis, intentional self-harm, sequela": 'T40.712S' from "ICD10CM"
code "T40.722A Poisoning by synthetic cannabinoids, intentional self-harm, initial encounter": 'T40.722A' from "ICD10CM"
code "T40.722D Poisoning by synthetic cannabinoids, intentional self-harm, subsequent encounter": 'T40.722D' from "ICD10CM"
code "T40.722S Poisoning by synthetic cannabinoids, intentional self-harm, sequela": 'T40.722S' from "ICD10CM"
code "T40.8X2A Poisoning by lysergide [LSD], intentional self-harm, initial encounter": 'T40.8X2A' from "ICD10CM"
code "T40.8X2D Poisoning by lysergide [LSD], intentional self-harm, subsequent encounter": 'T40.8X2D' from "ICD10CM"
code "T40.8X2S Poisoning by lysergide [LSD], intentional self-harm, sequela": 'T40.8X2S' from "ICD10CM"
code "T40.902A Poisoning by unspecified psychodysleptics [hallucinogens], intentional self-harm, initial encounter": 'T40.902A' from "ICD10CM"
code "T40.902D Poisoning by unspecified psychodysleptics [hallucinogens], intentional self-harm, subsequent encounter": 'T40.902D' from "ICD10CM"
code "T40.902S Poisoning by unspecified psychodysleptics [hallucinogens], intentional self-harm, sequela": 'T40.902S' from "ICD10CM"
code "T40.992A Poisoning by other psychodysleptics [hallucinogens], intentional self-harm, initial encounter": 'T40.992A' from "ICD10CM"
code "T40.992D Poisoning by other psychodysleptics [hallucinogens], intentional self-harm, subsequent encounter": 'T40.992D' from "ICD10CM"
code "T40.992S Poisoning by other psychodysleptics [hallucinogens], intentional self-harm, sequela": 'T40.992S' from "ICD10CM"
code "T41.0X2A Poisoning by inhaled anesthetics, intentional self-harm, initial encounter": 'T41.0X2A' from "ICD10CM"
code "T41.0X2D Poisoning by inhaled anesthetics, intentional self-harm, subsequent encounter": 'T41.0X2D' from "ICD10CM"
code "T41.0X2S Poisoning by inhaled anesthetics, intentional self-harm, sequela": 'T41.0X2S' from "ICD10CM"
code "T41.1X2A Poisoning by intravenous anesthetics, intentional self-harm, initial encounter": 'T41.1X2A' from "ICD10CM"
code "T41.1X2D Poisoning by intravenous anesthetics, intentional self-harm, subsequent encounter": 'T41.1X2D' from "ICD10CM"
code "T41.1X2S Poisoning by intravenous anesthetics, intentional self-harm, sequela": 'T41.1X2S' from "ICD10CM"
code "T41.202A Poisoning by unspecified general anesthetics, intentional self-harm, initial encounter": 'T41.202A' from "ICD10CM"
code "T41.202D Poisoning by unspecified general anesthetics, intentional self-harm, subsequent encounter": 'T41.202D' from "ICD10CM"
code "T41.202S Poisoning by unspecified general anesthetics, intentional self-harm, sequela": 'T41.202S' from "ICD10CM"
code "T41.292A Poisoning by other general anesthetics, intentional self-harm, initial encounter": 'T41.292A' from "ICD10CM"
code "T41.292D Poisoning by other general anesthetics, intentional self-harm, subsequent encounter": 'T41.292D' from "ICD10CM"
code "T41.292S Poisoning by other general anesthetics, intentional self-harm, sequela": 'T41.292S' from "ICD10CM"
code "T41.3X2A Poisoning by local anesthetics, intentional self-harm, initial encounter": 'T41.3X2A' from "ICD10CM"
code "T41.3X2D Poisoning by local anesthetics, intentional self-harm, subsequent encounter": 'T41.3X2D' from "ICD10CM"
code "T41.3X2S Poisoning by local anesthetics, intentional self-harm, sequela": 'T41.3X2S' from "ICD10CM"
code "T41.42XA Poisoning by unspecified anesthetic, intentional self-harm, initial encounter": 'T41.42XA' from "ICD10CM"
code "T41.42XD Poisoning by unspecified anesthetic, intentional self-harm, subsequent encounter": 'T41.42XD' from "ICD10CM"
code "T41.42XS Poisoning by unspecified anesthetic, intentional self-harm, sequela": 'T41.42XS' from "ICD10CM"
code "T41.5X2A Poisoning by therapeutic gases, intentional self-harm, initial encounter": 'T41.5X2A' from "ICD10CM"
code "T41.5X2D Poisoning by therapeutic gases, intentional self-harm, subsequent encounter": 'T41.5X2D' from "ICD10CM"
code "T41.5X2S Poisoning by therapeutic gases, intentional self-harm, sequela": 'T41.5X2S' from "ICD10CM"
code "T42.0X2A Poisoning by hydantoin derivatives, intentional self-harm, initial encounter": 'T42.0X2A' from "ICD10CM"
code "T42.0X2D Poisoning by hydantoin derivatives, intentional self-harm, subsequent encounter": 'T42.0X2D' from "ICD10CM"
code "T42.0X2S Poisoning by hydantoin derivatives, intentional self-harm, sequela": 'T42.0X2S' from "ICD10CM"
code "T42.1X2A Poisoning by iminostilbenes, intentional self-harm, initial encounter": 'T42.1X2A' from "ICD10CM"
code "T42.1X2D Poisoning by iminostilbenes, intentional self-harm, subsequent encounter": 'T42.1X2D' from "ICD10CM"
code "T42.1X2S Poisoning by iminostilbenes, intentional self-harm, sequela": 'T42.1X2S' from "ICD10CM"
code "T42.2X2A Poisoning by succinimides and oxazolidinediones, intentional self-harm, initial encounter": 'T42.2X2A' from "ICD10CM"
code "T42.2X2D Poisoning by succinimides and oxazolidinediones, intentional self-harm, subsequent encounter": 'T42.2X2D' from "ICD10CM"
code "T42.2X2S Poisoning by succinimides and oxazolidinediones, intentional self-harm, sequela": 'T42.2X2S' from "ICD10CM"
code "T42.3X2A Poisoning by barbiturates, intentional self-harm, initial encounter": 'T42.3X2A' from "ICD10CM"
code "T42.3X2D Poisoning by barbiturates, intentional self-harm, subsequent encounter": 'T42.3X2D' from "ICD10CM"
code "T42.3X2S Poisoning by barbiturates, intentional self-harm, sequela": 'T42.3X2S' from "ICD10CM"
code "T42.4X2A Poisoning by benzodiazepines, intentional self-harm, initial encounter": 'T42.4X2A' from "ICD10CM"
code "T42.4X2D Poisoning by benzodiazepines, intentional self-harm, subsequent encounter": 'T42.4X2D' from "ICD10CM"
code "T42.4X2S Poisoning by benzodiazepines, intentional self-harm, sequela": 'T42.4X2S' from "ICD10CM"
code "T42.5X2A Poisoning by mixed antiepileptics, intentional self-harm, initial encounter": 'T42.5X2A' from "ICD10CM"
code "T42.5X2D Poisoning by mixed antiepileptics, intentional self-harm, subsequent encounter": 'T42.5X2D' from "ICD10CM"
code "T42.5X2S Poisoning by mixed antiepileptics, intentional self-harm, sequela": 'T42.5X2S' from "ICD10CM"
code "T42.6X2A Poisoning by other antiepileptic and sedative-hypnotic drugs, intentional self-harm, initial encounter": 'T42.6X2A' from "ICD10CM"
code "T42.6X2D Poisoning by other antiepileptic and sedative-hypnotic drugs, intentional self-harm, subsequent encounter": 'T42.6X2D' from "ICD10CM"
code "T42.6X2S Poisoning by other antiepileptic and sedative-hypnotic drugs, intentional self-harm, sequela": 'T42.6X2S' from "ICD10CM"
code "T42.72XA Poisoning by unspecified antiepileptic and sedative-hypnotic drugs, intentional self-harm, initial encounter": 'T42.72XA' from "ICD10CM"
code "T42.72XD Poisoning by unspecified antiepileptic and sedative-hypnotic drugs, intentional self-harm, subsequent encounter": 'T42.72XD' from "ICD10CM"
code "T42.72XS Poisoning by unspecified antiepileptic and sedative-hypnotic drugs, intentional self-harm, sequela": 'T42.72XS' from "ICD10CM"
code "T42.8X2A Poisoning by antiparkinsonism drugs and other central muscle-tone depressants, intentional self-harm, initial encounter": 'T42.8X2A' from "ICD10CM"
code "T42.8X2D Poisoning by antiparkinsonism drugs and other central muscle-tone depressants, intentional self-harm, subsequent encounter": 'T42.8X2D' from "ICD10CM"
code "T42.8X2S Poisoning by antiparkinsonism drugs and other central muscle-tone depressants, intentional self-harm, sequela": 'T42.8X2S' from "ICD10CM"
code "T43.012A Poisoning by tricyclic antidepressants, intentional self-harm, initial encounter": 'T43.012A' from "ICD10CM"
code "T43.012D Poisoning by tricyclic antidepressants, intentional self-harm, subsequent encounter": 'T43.012D' from "ICD10CM"
code "T43.012S Poisoning by tricyclic antidepressants, intentional self-harm, sequela": 'T43.012S' from "ICD10CM"
code "T43.022A Poisoning by tetracyclic antidepressants, intentional self-harm, initial encounter": 'T43.022A' from "ICD10CM"
code "T43.022D Poisoning by tetracyclic antidepressants, intentional self-harm, subsequent encounter": 'T43.022D' from "ICD10CM"
code "T43.022S Poisoning by tetracyclic antidepressants, intentional self-harm, sequela": 'T43.022S' from "ICD10CM"
code "T43.1X2A Poisoning by monoamine-oxidase-inhibitor antidepressants, intentional self-harm, initial encounter": 'T43.1X2A' from "ICD10CM"
code "T43.1X2D Poisoning by monoamine-oxidase-inhibitor antidepressants, intentional self-harm, subsequent encounter": 'T43.1X2D' from "ICD10CM"
code "T43.1X2S Poisoning by monoamine-oxidase-inhibitor antidepressants, intentional self-harm, sequela": 'T43.1X2S' from "ICD10CM"
code "T43.202A Poisoning by unspecified antidepressants, intentional self-harm, initial encounter": 'T43.202A' from "ICD10CM"
code "T43.202D Poisoning by unspecified antidepressants, intentional self-harm, subsequent encounter": 'T43.202D' from "ICD10CM"
code "T43.202S Poisoning by unspecified antidepressants, intentional self-harm, sequela": 'T43.202S' from "ICD10CM"
code "T43.212A Poisoning by selective serotonin and norepinephrine reuptake inhibitors, intentional self-harm, initial encounter": 'T43.212A' from "ICD10CM"
code "T43.212D Poisoning by selective serotonin and norepinephrine reuptake inhibitors, intentional self-harm, subsequent encounter": 'T43.212D' from "ICD10CM"
code "T43.212S Poisoning by selective serotonin and norepinephrine reuptake inhibitors, intentional self-harm, sequela": 'T43.212S' from "ICD10CM"
code "T43.222A Poisoning by selective serotonin reuptake inhibitors, intentional self-harm, initial encounter": 'T43.222A' from "ICD10CM"
code "T43.222D Poisoning by selective serotonin reuptake inhibitors, intentional self-harm, subsequent encounter": 'T43.222D' from "ICD10CM"
code "T43.222S Poisoning by selective serotonin reuptake inhibitors, intentional self-harm, sequela": 'T43.222S' from "ICD10CM"
code "T43.292A Poisoning by other antidepressants, intentional self-harm, initial encounter": 'T43.292A' from "ICD10CM"
code "T43.292D Poisoning by other antidepressants, intentional self-harm, subsequent encounter": 'T43.292D' from "ICD10CM"
code "T43.292S Poisoning by other antidepressants, intentional self-harm, sequela": 'T43.292S' from "ICD10CM"
code "T43.3X2A Poisoning by phenothiazine antipsychotics and neuroleptics, intentional self-harm, initial encounter": 'T43.3X2A' from "ICD10CM"
code "T43.3X2D Poisoning by phenothiazine antipsychotics and neuroleptics, intentional self-harm, subsequent encounter": 'T43.3X2D' from "ICD10CM"
code "T43.3X2S Poisoning by phenothiazine antipsychotics and neuroleptics, intentional self-harm, sequela": 'T43.3X2S' from "ICD10CM"
code "T43.4X2A Poisoning by butyrophenone and thiothixene neuroleptics, intentional self-harm, initial encounter": 'T43.4X2A' from "ICD10CM"
code "T43.4X2D Poisoning by butyrophenone and thiothixene neuroleptics, intentional self-harm, subsequent encounter": 'T43.4X2D' from "ICD10CM"
code "T43.4X2S Poisoning by butyrophenone and thiothixene neuroleptics, intentional self-harm, sequela": 'T43.4X2S' from "ICD10CM"
code "T43.502A Poisoning by unspecified antipsychotics and neuroleptics, intentional self-harm, initial encounter": 'T43.502A' from "ICD10CM"
code "T43.502D Poisoning by unspecified antipsychotics and neuroleptics, intentional self-harm, subsequent encounter": 'T43.502D' from "ICD10CM"
code "T43.502S Poisoning by unspecified antipsychotics and neuroleptics, intentional self-harm, sequela": 'T43.502S' from "ICD10CM"
code "T43.592A Poisoning by other antipsychotics and neuroleptics, intentional self-harm, initial encounter": 'T43.592A' from "ICD10CM"
code "T43.592D Poisoning by other antipsychotics and neuroleptics, intentional self-harm, subsequent encounter": 'T43.592D' from "ICD10CM"
code "T43.592S Poisoning by other antipsychotics and neuroleptics, intentional self-harm, sequela": 'T43.592S' from "ICD10CM"
code "T43.602A Poisoning by unspecified psychostimulants, intentional self-harm, initial encounter": 'T43.602A' from "ICD10CM"
code "T43.602D Poisoning by unspecified psychostimulants, intentional self-harm, subsequent encounter": 'T43.602D' from "ICD10CM"
code "T43.602S Poisoning by unspecified psychostimulants, intentional self-harm, sequela": 'T43.602S' from "ICD10CM"
code "T43.612A Poisoning by caffeine, intentional self-harm, initial encounter": 'T43.612A' from "ICD10CM"
code "T43.612D Poisoning by caffeine, intentional self-harm, subsequent encounter": 'T43.612D' from "ICD10CM"
code "T43.612S Poisoning by caffeine, intentional self-harm, sequela": 'T43.612S' from "ICD10CM"
code "T43.622A Poisoning by amphetamines, intentional self-harm, initial encounter": 'T43.622A' from "ICD10CM"
code "T43.622D Poisoning by amphetamines, intentional self-harm, subsequent encounter": 'T43.622D' from "ICD10CM"
code "T43.622S Poisoning by amphetamines, intentional self-harm, sequela": 'T43.622S' from "ICD10CM"
code "T43.632A Poisoning by methylphenidate, intentional self-harm, initial encounter": 'T43.632A' from "ICD10CM"
code "T43.632D Poisoning by methylphenidate, intentional self-harm, subsequent encounter": 'T43.632D' from "ICD10CM"
code "T43.632S Poisoning by methylphenidate, intentional self-harm, sequela": 'T43.632S' from "ICD10CM"
code "T43.642A Poisoning by ecstasy, intentional self-harm, initial encounter": 'T43.642A' from "ICD10CM"
code "T43.642D Poisoning by ecstasy, intentional self-harm, subsequent encounter": 'T43.642D' from "ICD10CM"
code "T43.642S Poisoning by ecstasy, intentional self-harm, sequela": 'T43.642S' from "ICD10CM"
code "T43.652A Poisoning by methamphetamines intentional self-harm, initial encounter": 'T43.652A' from "ICD10CM"
code "T43.692A Poisoning by other psychostimulants, intentional self-harm, initial encounter": 'T43.692A' from "ICD10CM"
code "T43.692D Poisoning by other psychostimulants, intentional self-harm, subsequent encounter": 'T43.692D' from "ICD10CM"
code "T43.692S Poisoning by other psychostimulants, intentional self-harm, sequela": 'T43.692S' from "ICD10CM"
code "T43.8X2A Poisoning by other psychotropic drugs, intentional self-harm, initial encounter": 'T43.8X2A' from "ICD10CM"
code "T43.8X2D Poisoning by other psychotropic drugs, intentional self-harm, subsequent encounter": 'T43.8X2D' from "ICD10CM"
code "T43.8X2S Poisoning by other psychotropic drugs, intentional self-harm, sequela": 'T43.8X2S' from "ICD10CM"
code "T43.92XA Poisoning by unspecified psychotropic drug, intentional self-harm, initial encounter": 'T43.92XA' from "ICD10CM"
code "T43.92XD Poisoning by unspecified psychotropic drug, intentional self-harm, subsequent encounter": 'T43.92XD' from "ICD10CM"
code "T43.92XS Poisoning by unspecified psychotropic drug, intentional self-harm, sequela": 'T43.92XS' from "ICD10CM"
code "T44.0X2A Poisoning by anticholinesterase agents, intentional self-harm, initial encounter": 'T44.0X2A' from "ICD10CM"
code "T44.0X2D Poisoning by anticholinesterase agents, intentional self-harm, subsequent encounter": 'T44.0X2D' from "ICD10CM"
code "T44.0X2S Poisoning by anticholinesterase agents, intentional self-harm, sequela": 'T44.0X2S' from "ICD10CM"
code "T44.1X2A Poisoning by other parasympathomimetics [cholinergics], intentional self-harm, initial encounter": 'T44.1X2A' from "ICD10CM"
code "T44.1X2D Poisoning by other parasympathomimetics [cholinergics], intentional self-harm, subsequent encounter": 'T44.1X2D' from "ICD10CM"
code "T44.1X2S Poisoning by other parasympathomimetics [cholinergics], intentional self-harm, sequela": 'T44.1X2S' from "ICD10CM"
code "T44.2X2A Poisoning by ganglionic blocking drugs, intentional self-harm, initial encounter": 'T44.2X2A' from "ICD10CM"
code "T44.2X2D Poisoning by ganglionic blocking drugs, intentional self-harm, subsequent encounter": 'T44.2X2D' from "ICD10CM"
code "T44.2X2S Poisoning by ganglionic blocking drugs, intentional self-harm, sequela": 'T44.2X2S' from "ICD10CM"
code "T44.3X2A Poisoning by other parasympatholytics [anticholinergics and antimuscarinics] and spasmolytics, intentional self-harm, initial encounter": 'T44.3X2A' from "ICD10CM"
code "T44.3X2D Poisoning by other parasympatholytics [anticholinergics and antimuscarinics] and spasmolytics, intentional self-harm, subsequent encounter": 'T44.3X2D' from "ICD10CM"
code "T44.3X2S Poisoning by other parasympatholytics [anticholinergics and antimuscarinics] and spasmolytics, intentional self-harm, sequela": 'T44.3X2S' from "ICD10CM"
code "T44.4X2A Poisoning by predominantly alpha-adrenoreceptor agonists, intentional self-harm, initial encounter": 'T44.4X2A' from "ICD10CM"
code "T44.4X2D Poisoning by predominantly alpha-adrenoreceptor agonists, intentional self-harm, subsequent encounter": 'T44.4X2D' from "ICD10CM"
code "T44.4X2S Poisoning by predominantly alpha-adrenoreceptor agonists, intentional self-harm, sequela": 'T44.4X2S' from "ICD10CM"
code "T44.5X2A Poisoning by predominantly beta-adrenoreceptor agonists, intentional self-harm, initial encounter": 'T44.5X2A' from "ICD10CM"
code "T44.5X2D Poisoning by predominantly beta-adrenoreceptor agonists, intentional self-harm, subsequent encounter": 'T44.5X2D' from "ICD10CM"
code "T44.5X2S Poisoning by predominantly beta-adrenoreceptor agonists, intentional self-harm, sequela": 'T44.5X2S' from "ICD10CM"
code "T44.6X2A Poisoning by alpha-adrenoreceptor antagonists, intentional self-harm, initial encounter": 'T44.6X2A' from "ICD10CM"
code "T44.6X2D Poisoning by alpha-adrenoreceptor antagonists, intentional self-harm, subsequent encounter": 'T44.6X2D' from "ICD10CM"
code "T44.6X2S Poisoning by alpha-adrenoreceptor antagonists, intentional self-harm, sequela": 'T44.6X2S' from "ICD10CM"
code "T44.7X2A Poisoning by beta-adrenoreceptor antagonists, intentional self-harm, initial encounter": 'T44.7X2A' from "ICD10CM"
code "T44.7X2D Poisoning by beta-adrenoreceptor antagonists, intentional self-harm, subsequent encounter": 'T44.7X2D' from "ICD10CM"
code "T44.7X2S Poisoning by beta-adrenoreceptor antagonists, intentional self-harm, sequela": 'T44.7X2S' from "ICD10CM"
code "T44.8X2A Poisoning by centrally-acting and adrenergic-neuron-blocking agents, intentional self-harm, initial encounter": 'T44.8X2A' from "ICD10CM"
code "T44.8X2D Poisoning by centrally-acting and adrenergic-neuron-blocking agents, intentional self-harm, subsequent encounter": 'T44.8X2D' from "ICD10CM"
code "T44.8X2S Poisoning by centrally-acting and adrenergic-neuron-blocking agents, intentional self-harm, sequela": 'T44.8X2S' from "ICD10CM"
code "T44.902A Poisoning by unspecified drugs primarily affecting the autonomic nervous system, intentional self-harm, initial encounter": 'T44.902A' from "ICD10CM"
code "T44.902D Poisoning by unspecified drugs primarily affecting the autonomic nervous system, intentional self-harm, subsequent encounter": 'T44.902D' from "ICD10CM"
code "T44.902S Poisoning by unspecified drugs primarily affecting the autonomic nervous system, intentional self-harm, sequela": 'T44.902S' from "ICD10CM"
code "T44.992A Poisoning by other drug primarily affecting the autonomic nervous system, intentional self-harm, initial encounter": 'T44.992A' from "ICD10CM"
code "T44.992D Poisoning by other drug primarily affecting the autonomic nervous system, intentional self-harm, subsequent encounter": 'T44.992D' from "ICD10CM"
code "T44.992S Poisoning by other drug primarily affecting the autonomic nervous system, intentional self-harm, sequela": 'T44.992S' from "ICD10CM"
code "T45.0X2A Poisoning by antiallergic and antiemetic drugs, intentional self-harm, initial encounter": 'T45.0X2A' from "ICD10CM"
code "T45.0X2D Poisoning by antiallergic and antiemetic drugs, intentional self-harm, subsequent encounter": 'T45.0X2D' from "ICD10CM"
code "T45.0X2S Poisoning by antiallergic and antiemetic drugs, intentional self-harm, sequela": 'T45.0X2S' from "ICD10CM"
code "T45.1X2A Poisoning by antineoplastic and immunosuppressive drugs, intentional self-harm, initial encounter": 'T45.1X2A' from "ICD10CM"
code "T45.1X2D Poisoning by antineoplastic and immunosuppressive drugs, intentional self-harm, subsequent encounter": 'T45.1X2D' from "ICD10CM"
code "T45.1X2S Poisoning by antineoplastic and immunosuppressive drugs, intentional self-harm, sequela": 'T45.1X2S' from "ICD10CM"
code "T45.2X2A Poisoning by vitamins, intentional self-harm, initial encounter": 'T45.2X2A' from "ICD10CM"
code "T45.2X2D Poisoning by vitamins, intentional self-harm, subsequent encounter": 'T45.2X2D' from "ICD10CM"
code "T45.2X2S Poisoning by vitamins, intentional self-harm, sequela": 'T45.2X2S' from "ICD10CM"
code "T45.3X2A Poisoning by enzymes, intentional self-harm, initial encounter": 'T45.3X2A' from "ICD10CM"
code "T45.3X2D Poisoning by enzymes, intentional self-harm, subsequent encounter": 'T45.3X2D' from "ICD10CM"
code "T45.3X2S Poisoning by enzymes, intentional self-harm, sequela": 'T45.3X2S' from "ICD10CM"
code "T45.4X2A Poisoning by iron and its compounds, intentional self-harm, initial encounter": 'T45.4X2A' from "ICD10CM"
code "T45.4X2D Poisoning by iron and its compounds, intentional self-harm, subsequent encounter": 'T45.4X2D' from "ICD10CM"
code "T45.4X2S Poisoning by iron and its compounds, intentional self-harm, sequela": 'T45.4X2S' from "ICD10CM"
code "T45.512A Poisoning by anticoagulants, intentional self-harm, initial encounter": 'T45.512A' from "ICD10CM"
code "T45.512D Poisoning by anticoagulants, intentional self-harm, subsequent encounter": 'T45.512D' from "ICD10CM"
code "T45.512S Poisoning by anticoagulants, intentional self-harm, sequela": 'T45.512S' from "ICD10CM"
code "T45.522A Poisoning by antithrombotic drugs, intentional self-harm, initial encounter": 'T45.522A' from "ICD10CM"
code "T45.522D Poisoning by antithrombotic drugs, intentional self-harm, subsequent encounter": 'T45.522D' from "ICD10CM"
code "T45.522S Poisoning by antithrombotic drugs, intentional self-harm, sequela": 'T45.522S' from "ICD10CM"
code "T45.602A Poisoning by unspecified fibrinolysis-affecting drugs, intentional self-harm, initial encounter": 'T45.602A' from "ICD10CM"
code "T45.602D Poisoning by unspecified fibrinolysis-affecting drugs, intentional self-harm, subsequent encounter": 'T45.602D' from "ICD10CM"
code "T45.602S Poisoning by unspecified fibrinolysis-affecting drugs, intentional self-harm, sequela": 'T45.602S' from "ICD10CM"
code "T45.612A Poisoning by thrombolytic drug, intentional self-harm, initial encounter": 'T45.612A' from "ICD10CM"
code "T45.612D Poisoning by thrombolytic drug, intentional self-harm, subsequent encounter": 'T45.612D' from "ICD10CM"
code "T45.612S Poisoning by thrombolytic drug, intentional self-harm, sequela": 'T45.612S' from "ICD10CM"
code "T45.622A Poisoning by hemostatic drug, intentional self-harm, initial encounter": 'T45.622A' from "ICD10CM"
code "T45.622D Poisoning by hemostatic drug, intentional self-harm, subsequent encounter": 'T45.622D' from "ICD10CM"
code "T45.622S Poisoning by hemostatic drug, intentional self-harm, sequela": 'T45.622S' from "ICD10CM"
code "T45.692A Poisoning by other fibrinolysis-affecting drugs, intentional self-harm, initial encounter": 'T45.692A' from "ICD10CM"
code "T45.692D Poisoning by other fibrinolysis-affecting drugs, intentional self-harm, subsequent encounter": 'T45.692D' from "ICD10CM"
code "T45.692S Poisoning by other fibrinolysis-affecting drugs, intentional self-harm, sequela": 'T45.692S' from "ICD10CM"
code "T45.7X2A Poisoning by anticoagulant antagonists, vitamin K and other coagulants, intentional self-harm, initial encounter": 'T45.7X2A' from "ICD10CM"
code "T45.7X2D Poisoning by anticoagulant antagonists, vitamin K and other coagulants, intentional self-harm, subsequent encounter": 'T45.7X2D' from "ICD10CM"
code "T45.7X2S Poisoning by anticoagulant antagonists, vitamin K and other coagulants, intentional self-harm, sequela": 'T45.7X2S' from "ICD10CM"
code "T45.8X2A Poisoning by other primarily systemic and hematological agents, intentional self-harm, initial encounter": 'T45.8X2A' from "ICD10CM"
code "T45.8X2D Poisoning by other primarily systemic and hematological agents, intentional self-harm, subsequent encounter": 'T45.8X2D' from "ICD10CM"
code "T45.8X2S Poisoning by other primarily systemic and hematological agents, intentional self-harm, sequela": 'T45.8X2S' from "ICD10CM"
code "T45.92XA Poisoning by unspecified primarily systemic and hematological agent, intentional self-harm, initial encounter": 'T45.92XA' from "ICD10CM"
code "T45.92XD Poisoning by unspecified primarily systemic and hematological agent, intentional self-harm, subsequent encounter": 'T45.92XD' from "ICD10CM"
code "T45.92XS Poisoning by unspecified primarily systemic and hematological agent, intentional self-harm, sequela": 'T45.92XS' from "ICD10CM"
code "T45.AX2A Poisoning by immune checkpoint inhibitors and immunostimulant drugs, intentional self-harm, initial encounter": 'T45.AX2A' from "ICD10CM"
code "T45.AX2D Poisoning by immune checkpoint inhibitors and immunostimulant drugs, intentional self-harm, subsequent encounter": 'T45.AX2D' from "ICD10CM"
code "T45.AX2S Poisoning by immune checkpoint inhibitors and immunostimulant drugs, intentional self-harm, sequela": 'T45.AX2S' from "ICD10CM"
code "T46.0X2A Poisoning by cardiac-stimulant glycosides and drugs of similar action, intentional self-harm, initial encounter": 'T46.0X2A' from "ICD10CM"
code "T46.0X2D Poisoning by cardiac-stimulant glycosides and drugs of similar action, intentional self-harm, subsequent encounter": 'T46.0X2D' from "ICD10CM"
code "T46.0X2S Poisoning by cardiac-stimulant glycosides and drugs of similar action, intentional self-harm, sequela": 'T46.0X2S' from "ICD10CM"
code "T46.1X2A Poisoning by calcium-channel blockers, intentional self-harm, initial encounter": 'T46.1X2A' from "ICD10CM"
code "T46.1X2D Poisoning by calcium-channel blockers, intentional self-harm, subsequent encounter": 'T46.1X2D' from "ICD10CM"
code "T46.1X2S Poisoning by calcium-channel blockers, intentional self-harm, sequela": 'T46.1X2S' from "ICD10CM"
code "T46.2X2A Poisoning by other antidysrhythmic drugs, intentional self-harm, initial encounter": 'T46.2X2A' from "ICD10CM"
code "T46.2X2D Poisoning by other antidysrhythmic drugs, intentional self-harm, subsequent encounter": 'T46.2X2D' from "ICD10CM"
code "T46.2X2S Poisoning by other antidysrhythmic drugs, intentional self-harm, sequela": 'T46.2X2S' from "ICD10CM"
code "T46.3X2A Poisoning by coronary vasodilators, intentional self-harm, initial encounter": 'T46.3X2A' from "ICD10CM"
code "T46.3X2D Poisoning by coronary vasodilators, intentional self-harm, subsequent encounter": 'T46.3X2D' from "ICD10CM"
code "T46.3X2S Poisoning by coronary vasodilators, intentional self-harm, sequela": 'T46.3X2S' from "ICD10CM"
code "T46.4X2A Poisoning by angiotensin-converting-enzyme inhibitors, intentional self-harm, initial encounter": 'T46.4X2A' from "ICD10CM"
code "T46.4X2D Poisoning by angiotensin-converting-enzyme inhibitors, intentional self-harm, subsequent encounter": 'T46.4X2D' from "ICD10CM"
code "T46.4X2S Poisoning by angiotensin-converting-enzyme inhibitors, intentional self-harm, sequela": 'T46.4X2S' from "ICD10CM"
code "T46.5X2A Poisoning by other antihypertensive drugs, intentional self-harm, initial encounter": 'T46.5X2A' from "ICD10CM"
code "T46.5X2D Poisoning by other antihypertensive drugs, intentional self-harm, subsequent encounter": 'T46.5X2D' from "ICD10CM"
code "T46.5X2S Poisoning by other antihypertensive drugs, intentional self-harm, sequela": 'T46.5X2S' from "ICD10CM"
code "T46.6X2A Poisoning by antihyperlipidemic and antiarteriosclerotic drugs, intentional self-harm, initial encounter": 'T46.6X2A' from "ICD10CM"
code "T46.6X2D Poisoning by antihyperlipidemic and antiarteriosclerotic drugs, intentional self-harm, subsequent encounter": 'T46.6X2D' from "ICD10CM"
code "T46.6X2S Poisoning by antihyperlipidemic and antiarteriosclerotic drugs, intentional self-harm, sequela": 'T46.6X2S' from "ICD10CM"
code "T46.7X2A Poisoning by peripheral vasodilators, intentional self-harm, initial encounter": 'T46.7X2A' from "ICD10CM"
code "T46.7X2D Poisoning by peripheral vasodilators, intentional self-harm, subsequent encounter": 'T46.7X2D' from "ICD10CM"
code "T46.7X2S Poisoning by peripheral vasodilators, intentional self-harm, sequela": 'T46.7X2S' from "ICD10CM"
code "T46.8X2A Poisoning by antivaricose drugs, including sclerosing agents, intentional self-harm, initial encounter": 'T46.8X2A' from "ICD10CM"
code "T46.8X2D Poisoning by antivaricose drugs, including sclerosing agents, intentional self-harm, subsequent encounter": 'T46.8X2D' from "ICD10CM"
code "T46.8X2S Poisoning by antivaricose drugs, including sclerosing agents, intentional self-harm, sequela": 'T46.8X2S' from "ICD10CM"
code "T46.902A Poisoning by unspecified agents primarily affecting the cardiovascular system, intentional self-harm, initial encounter": 'T46.902A' from "ICD10CM"
code "T46.902D Poisoning by unspecified agents primarily affecting the cardiovascular system, intentional self-harm, subsequent encounter": 'T46.902D' from "ICD10CM"
code "T46.902S Poisoning by unspecified agents primarily affecting the cardiovascular system, intentional self-harm, sequela": 'T46.902S' from "ICD10CM"
code "T46.992A Poisoning by other agents primarily affecting the cardiovascular system, intentional self-harm, initial encounter": 'T46.992A' from "ICD10CM"
code "T46.992D Poisoning by other agents primarily affecting the cardiovascular system, intentional self-harm, subsequent encounter": 'T46.992D' from "ICD10CM"
code "T46.992S Poisoning by other agents primarily affecting the cardiovascular system, intentional self-harm, sequela": 'T46.992S' from "ICD10CM"
code "T47.0X2A Poisoning by histamine H2-receptor blockers, intentional self-harm, initial encounter": 'T47.0X2A' from "ICD10CM"
code "T47.0X2D Poisoning by histamine H2-receptor blockers, intentional self-harm, subsequent encounter": 'T47.0X2D' from "ICD10CM"
code "T47.0X2S Poisoning by histamine H2-receptor blockers, intentional self-harm, sequela": 'T47.0X2S' from "ICD10CM"
code "T47.1X2A Poisoning by other antacids and anti-gastric-secretion drugs, intentional self-harm, initial encounter": 'T47.1X2A' from "ICD10CM"
code "T47.1X2D Poisoning by other antacids and anti-gastric-secretion drugs, intentional self-harm, subsequent encounter": 'T47.1X2D' from "ICD10CM"
code "T47.1X2S Poisoning by other antacids and anti-gastric-secretion drugs, intentional self-harm, sequela": 'T47.1X2S' from "ICD10CM"
code "T47.2X2A Poisoning by stimulant laxatives, intentional self-harm, initial encounter": 'T47.2X2A' from "ICD10CM"
code "T47.2X2D Poisoning by stimulant laxatives, intentional self-harm, subsequent encounter": 'T47.2X2D' from "ICD10CM"
code "T47.2X2S Poisoning by stimulant laxatives, intentional self-harm, sequela": 'T47.2X2S' from "ICD10CM"
code "T47.3X2A Poisoning by saline and osmotic laxatives, intentional self-harm, initial encounter": 'T47.3X2A' from "ICD10CM"
code "T47.3X2D Poisoning by saline and osmotic laxatives, intentional self-harm, subsequent encounter": 'T47.3X2D' from "ICD10CM"
code "T47.3X2S Poisoning by saline and osmotic laxatives, intentional self-harm, sequela": 'T47.3X2S' from "ICD10CM"
code "T47.4X2A Poisoning by other laxatives, intentional self-harm, initial encounter": 'T47.4X2A' from "ICD10CM"
code "T47.4X2D Poisoning by other laxatives, intentional self-harm, subsequent encounter": 'T47.4X2D' from "ICD10CM"
code "T47.4X2S Poisoning by other laxatives, intentional self-harm, sequela": 'T47.4X2S' from "ICD10CM"
code "T47.5X2A Poisoning by digestants, intentional self-harm, initial encounter": 'T47.5X2A' from "ICD10CM"
code "T47.5X2D Poisoning by digestants, intentional self-harm, subsequent encounter": 'T47.5X2D' from "ICD10CM"
code "T47.5X2S Poisoning by digestants, intentional self-harm, sequela": 'T47.5X2S' from "ICD10CM"
code "T47.6X2A Poisoning by antidiarrheal drugs, intentional self-harm, initial encounter": 'T47.6X2A' from "ICD10CM"
code "T47.6X2D Poisoning by antidiarrheal drugs, intentional self-harm, subsequent encounter": 'T47.6X2D' from "ICD10CM"
code "T47.6X2S Poisoning by antidiarrheal drugs, intentional self-harm, sequela": 'T47.6X2S' from "ICD10CM"
code "T47.7X2A Poisoning by emetics, intentional self-harm, initial encounter": 'T47.7X2A' from "ICD10CM"
code "T47.7X2D Poisoning by emetics, intentional self-harm, subsequent encounter": 'T47.7X2D' from "ICD10CM"
code "T47.7X2S Poisoning by emetics, intentional self-harm, sequela": 'T47.7X2S' from "ICD10CM"
code "T47.8X2A Poisoning by other agents primarily affecting gastrointestinal system, intentional self-harm, initial encounter": 'T47.8X2A' from "ICD10CM"
code "T47.8X2D Poisoning by other agents primarily affecting gastrointestinal system, intentional self-harm, subsequent encounter": 'T47.8X2D' from "ICD10CM"
code "T47.8X2S Poisoning by other agents primarily affecting gastrointestinal system, intentional self-harm, sequela": 'T47.8X2S' from "ICD10CM"
code "T47.92XA Poisoning by unspecified agents primarily affecting the gastrointestinal system, intentional self-harm, initial encounter": 'T47.92XA' from "ICD10CM"
code "T47.92XD Poisoning by unspecified agents primarily affecting the gastrointestinal system, intentional self-harm, subsequent encounter": 'T47.92XD' from "ICD10CM"
code "T47.92XS Poisoning by unspecified agents primarily affecting the gastrointestinal system, intentional self-harm, sequela": 'T47.92XS' from "ICD10CM"
code "T48.0X2A Poisoning by oxytocic drugs, intentional self-harm, initial encounter": 'T48.0X2A' from "ICD10CM"
code "T48.0X2D Poisoning by oxytocic drugs, intentional self-harm, subsequent encounter": 'T48.0X2D' from "ICD10CM"
code "T48.0X2S Poisoning by oxytocic drugs, intentional self-harm, sequela": 'T48.0X2S' from "ICD10CM"
code "T48.1X2A Poisoning by skeletal muscle relaxants [neuromuscular blocking agents], intentional self-harm, initial encounter": 'T48.1X2A' from "ICD10CM"
code "T48.1X2D Poisoning by skeletal muscle relaxants [neuromuscular blocking agents], intentional self-harm, subsequent encounter": 'T48.1X2D' from "ICD10CM"
code "T48.1X2S Poisoning by skeletal muscle relaxants [neuromuscular blocking agents], intentional self-harm, sequela": 'T48.1X2S' from "ICD10CM"
code "T48.202A Poisoning by unspecified drugs acting on muscles, intentional self-harm, initial encounter": 'T48.202A' from "ICD10CM"
code "T48.202D Poisoning by unspecified drugs acting on muscles, intentional self-harm, subsequent encounter": 'T48.202D' from "ICD10CM"
code "T48.202S Poisoning by unspecified drugs acting on muscles, intentional self-harm, sequela": 'T48.202S' from "ICD10CM"
code "T48.292A Poisoning by other drugs acting on muscles, intentional self-harm, initial encounter": 'T48.292A' from "ICD10CM"
code "T48.292D Poisoning by other drugs acting on muscles, intentional self-harm, subsequent encounter": 'T48.292D' from "ICD10CM"
code "T48.292S Poisoning by other drugs acting on muscles, intentional self-harm, sequela": 'T48.292S' from "ICD10CM"
code "T48.3X2A Poisoning by antitussives, intentional self-harm, initial encounter": 'T48.3X2A' from "ICD10CM"
code "T48.3X2D Poisoning by antitussives, intentional self-harm, subsequent encounter": 'T48.3X2D' from "ICD10CM"
code "T48.3X2S Poisoning by antitussives, intentional self-harm, sequela": 'T48.3X2S' from "ICD10CM"
code "T48.4X2A Poisoning by expectorants, intentional self-harm, initial encounter": 'T48.4X2A' from "ICD10CM"
code "T48.4X2D Poisoning by expectorants, intentional self-harm, subsequent encounter": 'T48.4X2D' from "ICD10CM"
code "T48.4X2S Poisoning by expectorants, intentional self-harm, sequela": 'T48.4X2S' from "ICD10CM"
code "T48.5X2A Poisoning by other anti-common-cold drugs, intentional self-harm, initial encounter": 'T48.5X2A' from "ICD10CM"
code "T48.5X2D Poisoning by other anti-common-cold drugs, intentional self-harm, subsequent encounter": 'T48.5X2D' from "ICD10CM"
code "T48.5X2S Poisoning by other anti-common-cold drugs, intentional self-harm, sequela": 'T48.5X2S' from "ICD10CM"
code "T48.6X2A Poisoning by antiasthmatics, intentional self-harm, initial encounter": 'T48.6X2A' from "ICD10CM"
code "T48.6X2D Poisoning by antiasthmatics, intentional self-harm, subsequent encounter": 'T48.6X2D' from "ICD10CM"
code "T48.6X2S Poisoning by antiasthmatics, intentional self-harm, sequela": 'T48.6X2S' from "ICD10CM"
code "T48.902A Poisoning by unspecified agents primarily acting on the respiratory system, intentional self-harm, initial encounter": 'T48.902A' from "ICD10CM"
code "T48.902D Poisoning by unspecified agents primarily acting on the respiratory system, intentional self-harm, subsequent encounter": 'T48.902D' from "ICD10CM"
code "T48.902S Poisoning by unspecified agents primarily acting on the respiratory system, intentional self-harm, sequela": 'T48.902S' from "ICD10CM"
code "T48.992A Poisoning by other agents primarily acting on the respiratory system, intentional self-harm, initial encounter": 'T48.992A' from "ICD10CM"
code "T48.992D Poisoning by other agents primarily acting on the respiratory system, intentional self-harm, subsequent encounter": 'T48.992D' from "ICD10CM"
code "T48.992S Poisoning by other agents primarily acting on the respiratory system, intentional self-harm, sequela": 'T48.992S' from "ICD10CM"
code "T49.0X2A Poisoning by local antifungal, anti-infective and anti-inflammatory drugs, intentional self-harm, initial encounter": 'T49.0X2A' from "ICD10CM"
code "T49.0X2D Poisoning by local antifungal, anti-infective and anti-inflammatory drugs, intentional self-harm, subsequent encounter": 'T49.0X2D' from "ICD10CM"
code "T49.0X2S Poisoning by local antifungal, anti-infective and anti-inflammatory drugs, intentional self-harm, sequela": 'T49.0X2S' from "ICD10CM"
code "T49.1X2A Poisoning by antipruritics, intentional self-harm, initial encounter": 'T49.1X2A' from "ICD10CM"
code "T49.1X2D Poisoning by antipruritics, intentional self-harm, subsequent encounter": 'T49.1X2D' from "ICD10CM"
code "T49.1X2S Poisoning by antipruritics, intentional self-harm, sequela": 'T49.1X2S' from "ICD10CM"
code "T49.2X2A Poisoning by local astringents and local detergents, intentional self-harm, initial encounter": 'T49.2X2A' from "ICD10CM"
code "T49.2X2D Poisoning by local astringents and local detergents, intentional self-harm, subsequent encounter": 'T49.2X2D' from "ICD10CM"
code "T49.2X2S Poisoning by local astringents and local detergents, intentional self-harm, sequela": 'T49.2X2S' from "ICD10CM"
code "T49.3X2A Poisoning by emollients, demulcents and protectants, intentional self-harm, initial encounter": 'T49.3X2A' from "ICD10CM"
code "T49.3X2D Poisoning by emollients, demulcents and protectants, intentional self-harm, subsequent encounter": 'T49.3X2D' from "ICD10CM"
code "T49.3X2S Poisoning by emollients, demulcents and protectants, intentional self-harm, sequela": 'T49.3X2S' from "ICD10CM"
code "T49.4X2A Poisoning by keratolytics, keratoplastics, and other hair treatment drugs and preparations, intentional self-harm, initial encounter": 'T49.4X2A' from "ICD10CM"
code "T49.4X2D Poisoning by keratolytics, keratoplastics, and other hair treatment drugs and preparations, intentional self-harm, subsequent encounter": 'T49.4X2D' from "ICD10CM"
code "T49.4X2S Poisoning by keratolytics, keratoplastics, and other hair treatment drugs and preparations, intentional self-harm, sequela": 'T49.4X2S' from "ICD10CM"
code "T49.5X2A Poisoning by ophthalmological drugs and preparations, intentional self-harm, initial encounter": 'T49.5X2A' from "ICD10CM"
code "T49.5X2D Poisoning by ophthalmological drugs and preparations, intentional self-harm, subsequent encounter": 'T49.5X2D' from "ICD10CM"
code "T49.5X2S Poisoning by ophthalmological drugs and preparations, intentional self-harm, sequela": 'T49.5X2S' from "ICD10CM"
code "T49.6X2A Poisoning by otorhinolaryngological drugs and preparations, intentional self-harm, initial encounter": 'T49.6X2A' from "ICD10CM"
code "T49.6X2D Poisoning by otorhinolaryngological drugs and preparations, intentional self-harm, subsequent encounter": 'T49.6X2D' from "ICD10CM"
code "T49.6X2S Poisoning by otorhinolaryngological drugs and preparations, intentional self-harm, sequela": 'T49.6X2S' from "ICD10CM"
code "T49.7X2A Poisoning by dental drugs, topically applied, intentional self-harm, initial encounter": 'T49.7X2A' from "ICD10CM"
code "T49.7X2D Poisoning by dental drugs, topically applied, intentional self-harm, subsequent encounter": 'T49.7X2D' from "ICD10CM"
code "T49.7X2S Poisoning by dental drugs, topically applied, intentional self-harm, sequela": 'T49.7X2S' from "ICD10CM"
code "T49.8X2A Poisoning by other topical agents, intentional self-harm, initial encounter": 'T49.8X2A' from "ICD10CM"
code "T49.8X2D Poisoning by other topical agents, intentional self-harm, subsequent encounter": 'T49.8X2D' from "ICD10CM"
code "T49.8X2S Poisoning by other topical agents, intentional self-harm, sequela": 'T49.8X2S' from "ICD10CM"
code "T49.92XA Poisoning by unspecified topical agent, intentional self-harm, initial encounter": 'T49.92XA' from "ICD10CM"
code "T49.92XD Poisoning by unspecified topical agent, intentional self-harm, subsequent encounter": 'T49.92XD' from "ICD10CM"
code "T49.92XS Poisoning by unspecified topical agent, intentional self-harm, sequela": 'T49.92XS' from "ICD10CM"
code "T50.0X2A Poisoning by mineralocorticoids and their antagonists, intentional self-harm, initial encounter": 'T50.0X2A' from "ICD10CM"
code "T50.0X2D Poisoning by mineralocorticoids and their antagonists, intentional self-harm, subsequent encounter": 'T50.0X2D' from "ICD10CM"
code "T50.0X2S Poisoning by mineralocorticoids and their antagonists, intentional self-harm, sequela": 'T50.0X2S' from "ICD10CM"
code "T50.1X2A Poisoning by loop [high-ceiling] diuretics, intentional self-harm, initial encounter": 'T50.1X2A' from "ICD10CM"
code "T50.1X2D Poisoning by loop [high-ceiling] diuretics, intentional self-harm, subsequent encounter": 'T50.1X2D' from "ICD10CM"
code "T50.1X2S Poisoning by loop [high-ceiling] diuretics, intentional self-harm, sequela": 'T50.1X2S' from "ICD10CM"
code "T50.2X2A Poisoning by carbonic-anhydrase inhibitors, benzothiadiazides and other diuretics, intentional self-harm, initial encounter": 'T50.2X2A' from "ICD10CM"
code "T50.2X2D Poisoning by carbonic-anhydrase inhibitors, benzothiadiazides and other diuretics, intentional self-harm, subsequent encounter": 'T50.2X2D' from "ICD10CM"
code "T50.2X2S Poisoning by carbonic-anhydrase inhibitors, benzothiadiazides and other diuretics, intentional self-harm, sequela": 'T50.2X2S' from "ICD10CM"
code "T50.3X2A Poisoning by electrolytic, caloric and water-balance agents, intentional self-harm, initial encounter": 'T50.3X2A' from "ICD10CM"
code "T50.3X2D Poisoning by electrolytic, caloric and water-balance agents, intentional self-harm, subsequent encounter": 'T50.3X2D' from "ICD10CM"
code "T50.3X2S Poisoning by electrolytic, caloric and water-balance agents, intentional self-harm, sequela": 'T50.3X2S' from "ICD10CM"
code "T50.4X2A Poisoning by drugs affecting uric acid metabolism, intentional self-harm, initial encounter": 'T50.4X2A' from "ICD10CM"
code "T50.4X2D Poisoning by drugs affecting uric acid metabolism, intentional self-harm, subsequent encounter": 'T50.4X2D' from "ICD10CM"
code "T50.4X2S Poisoning by drugs affecting uric acid metabolism, intentional self-harm, sequela": 'T50.4X2S' from "ICD10CM"
code "T50.5X2A Poisoning by appetite depressants, intentional self-harm, initial encounter": 'T50.5X2A' from "ICD10CM"
code "T50.5X2D Poisoning by appetite depressants, intentional self-harm, subsequent encounter": 'T50.5X2D' from "ICD10CM"
code "T50.5X2S Poisoning by appetite depressants, intentional self-harm, sequela": 'T50.5X2S' from "ICD10CM"
code "T50.6X2A Poisoning by antidotes and chelating agents, intentional self-harm, initial encounter": 'T50.6X2A' from "ICD10CM"
code "T50.6X2D Poisoning by antidotes and chelating agents, intentional self-harm, subsequent encounter": 'T50.6X2D' from "ICD10CM"
code "T50.6X2S Poisoning by antidotes and chelating agents, intentional self-harm, sequela": 'T50.6X2S' from "ICD10CM"
code "T50.7X2A Poisoning by analeptics and opioid receptor antagonists, intentional self-harm, initial encounter": 'T50.7X2A' from "ICD10CM"
code "T50.7X2D Poisoning by analeptics and opioid receptor antagonists, intentional self-harm, subsequent encounter": 'T50.7X2D' from "ICD10CM"
code "T50.7X2S Poisoning by analeptics and opioid receptor antagonists, intentional self-harm, sequela": 'T50.7X2S' from "ICD10CM"
code "T50.8X2A Poisoning by diagnostic agents, intentional self-harm, initial encounter": 'T50.8X2A' from "ICD10CM"
code "T50.8X2D Poisoning by diagnostic agents, intentional self-harm, subsequent encounter": 'T50.8X2D' from "ICD10CM"
code "T50.8X2S Poisoning by diagnostic agents, intentional self-harm, sequela": 'T50.8X2S' from "ICD10CM"
code "T50.902A Poisoning by unspecified drugs, medicaments and biological substances, intentional self-harm, initial encounter": 'T50.902A' from "ICD10CM"
code "T50.902D Poisoning by unspecified drugs, medicaments and biological substances, intentional self-harm, subsequent encounter": 'T50.902D' from "ICD10CM"
code "T50.902S Poisoning by unspecified drugs, medicaments and biological substances, intentional self-harm, sequela": 'T50.902S' from "ICD10CM"
code "T50.912A Poisoning by multiple unspecified drugs, medicaments and biological substances, intentional self-harm, initial encounter": 'T50.912A' from "ICD10CM"
code "T50.912D Poisoning by multiple unspecified drugs, medicaments and biological substances, intentional self-harm, subsequent encounter": 'T50.912D' from "ICD10CM"
code "T50.912S Poisoning by multiple unspecified drugs, medicaments and biological substances, intentional self-harm, sequela": 'T50.912S' from "ICD10CM"
code "T50.992A Poisoning by other drugs, medicaments and biological substances, intentional self-harm, initial encounter": 'T50.992A' from "ICD10CM"
code "T50.992D Poisoning by other drugs, medicaments and biological substances, intentional self-harm, subsequent encounter": 'T50.992D' from "ICD10CM"
code "T50.992S Poisoning by other drugs, medicaments and biological substances, intentional self-harm, sequela": 'T50.992S' from "ICD10CM"
code "T50.A12A Poisoning by pertussis vaccine, including combinations with a pertussis component, intentional self-harm, initial encounter": 'T50.A12A' from "ICD10CM"
code "T50.A12D Poisoning by pertussis vaccine, including combinations with a pertussis component, intentional self-harm, subsequent encounter": 'T50.A12D' from "ICD10CM"
code "T50.A12S Poisoning by pertussis vaccine, including combinations with a pertussis component, intentional self-harm, sequela": 'T50.A12S' from "ICD10CM"
code "T50.A22A Poisoning by mixed bacterial vaccines without a pertussis component, intentional self-harm, initial encounter": 'T50.A22A' from "ICD10CM"
code "T50.A22D Poisoning by mixed bacterial vaccines without a pertussis component, intentional self-harm, subsequent encounter": 'T50.A22D' from "ICD10CM"
code "T50.A22S Poisoning by mixed bacterial vaccines without a pertussis component, intentional self-harm, sequela": 'T50.A22S' from "ICD10CM"
code "T50.A92A Poisoning by other bacterial vaccines, intentional self-harm, initial encounter": 'T50.A92A' from "ICD10CM"
code "T50.A92D Poisoning by other bacterial vaccines, intentional self-harm, subsequent encounter": 'T50.A92D' from "ICD10CM"
code "T50.A92S Poisoning by other bacterial vaccines, intentional self-harm, sequela": 'T50.A92S' from "ICD10CM"
code "T50.B12A Poisoning by smallpox vaccines, intentional self-harm, initial encounter": 'T50.B12A' from "ICD10CM"
code "T50.B12D Poisoning by smallpox vaccines, intentional self-harm, subsequent encounter": 'T50.B12D' from "ICD10CM"
code "T50.B12S Poisoning by smallpox vaccines, intentional self-harm, sequela": 'T50.B12S' from "ICD10CM"
code "T50.B92A Poisoning by other viral vaccines, intentional self-harm, initial encounter": 'T50.B92A' from "ICD10CM"
code "T50.B92D Poisoning by other viral vaccines, intentional self-harm, subsequent encounter": 'T50.B92D' from "ICD10CM"
code "T50.B92S Poisoning by other viral vaccines, intentional self-harm, sequela": 'T50.B92S' from "ICD10CM"
code "T50.Z12A Poisoning by immunoglobulin, intentional self-harm, initial encounter": 'T50.Z12A' from "ICD10CM"
code "T50.Z12D Poisoning by immunoglobulin, intentional self-harm, subsequent encounter": 'T50.Z12D' from "ICD10CM"
code "T50.Z12S Poisoning by immunoglobulin, intentional self-harm, sequela": 'T50.Z12S' from "ICD10CM"
code "T50.Z92A Poisoning by other vaccines and biological substances, intentional self-harm, initial encounter": 'T50.Z92A' from "ICD10CM"
code "T50.Z92D Poisoning by other vaccines and biological substances, intentional self-harm, subsequent encounter": 'T50.Z92D' from "ICD10CM"
code "T50.Z92S Poisoning by other vaccines and biological substances, intentional self-harm, sequela": 'T50.Z92S' from "ICD10CM"
code "T51.0X2A Toxic effect of ethanol, intentional self-harm, initial encounter": 'T51.0X2A' from "ICD10CM"
code "T51.0X2D Toxic effect of ethanol, intentional self-harm, subsequent encounter": 'T51.0X2D' from "ICD10CM"
code "T51.0X2S Toxic effect of ethanol, intentional self-harm, sequela": 'T51.0X2S' from "ICD10CM"
code "T51.1X2A Toxic effect of methanol, intentional self-harm, initial encounter": 'T51.1X2A' from "ICD10CM"
code "T51.1X2D Toxic effect of methanol, intentional self-harm, subsequent encounter": 'T51.1X2D' from "ICD10CM"
code "T51.1X2S Toxic effect of methanol, intentional self-harm, sequela": 'T51.1X2S' from "ICD10CM"
code "T51.2X2A Toxic effect of 2-Propanol, intentional self-harm, initial encounter": 'T51.2X2A' from "ICD10CM"
code "T51.2X2D Toxic effect of 2-Propanol, intentional self-harm, subsequent encounter": 'T51.2X2D' from "ICD10CM"
code "T51.2X2S Toxic effect of 2-Propanol, intentional self-harm, sequela": 'T51.2X2S' from "ICD10CM"
code "T51.3X2A Toxic effect of fusel oil, intentional self-harm, initial encounter": 'T51.3X2A' from "ICD10CM"
code "T51.3X2D Toxic effect of fusel oil, intentional self-harm, subsequent encounter": 'T51.3X2D' from "ICD10CM"
code "T51.3X2S Toxic effect of fusel oil, intentional self-harm, sequela": 'T51.3X2S' from "ICD10CM"
code "T51.8X2A Toxic effect of other alcohols, intentional self-harm, initial encounter": 'T51.8X2A' from "ICD10CM"
code "T51.8X2D Toxic effect of other alcohols, intentional self-harm, subsequent encounter": 'T51.8X2D' from "ICD10CM"
code "T51.8X2S Toxic effect of other alcohols, intentional self-harm, sequela": 'T51.8X2S' from "ICD10CM"
code "T51.92XA Toxic effect of unspecified alcohol, intentional self-harm, initial encounter": 'T51.92XA' from "ICD10CM"
code "T51.92XD Toxic effect of unspecified alcohol, intentional self-harm, subsequent encounter": 'T51.92XD' from "ICD10CM"
code "T51.92XS Toxic effect of unspecified alcohol, intentional self-harm, sequela": 'T51.92XS' from "ICD10CM"
code "T52.0X2A Toxic effect of petroleum products, intentional self-harm, initial encounter": 'T52.0X2A' from "ICD10CM"
code "T52.0X2D Toxic effect of petroleum products, intentional self-harm, subsequent encounter": 'T52.0X2D' from "ICD10CM"
code "T52.0X2S Toxic effect of petroleum products, intentional self-harm, sequela": 'T52.0X2S' from "ICD10CM"
code "T52.1X2A Toxic effect of benzene, intentional self-harm, initial encounter": 'T52.1X2A' from "ICD10CM"
code "T52.1X2D Toxic effect of benzene, intentional self-harm, subsequent encounter": 'T52.1X2D' from "ICD10CM"
code "T52.1X2S Toxic effect of benzene, intentional self-harm, sequela": 'T52.1X2S' from "ICD10CM"
code "T52.2X2A Toxic effect of homologues of benzene, intentional self-harm, initial encounter": 'T52.2X2A' from "ICD10CM"
code "T52.2X2D Toxic effect of homologues of benzene, intentional self-harm, subsequent encounter": 'T52.2X2D' from "ICD10CM"
code "T52.2X2S Toxic effect of homologues of benzene, intentional self-harm, sequela": 'T52.2X2S' from "ICD10CM"
code "T52.3X2A Toxic effect of glycols, intentional self-harm, initial encounter": 'T52.3X2A' from "ICD10CM"
code "T52.3X2D Toxic effect of glycols, intentional self-harm, subsequent encounter": 'T52.3X2D' from "ICD10CM"
code "T52.3X2S Toxic effect of glycols, intentional self-harm, sequela": 'T52.3X2S' from "ICD10CM"
code "T52.4X2A Toxic effect of ketones, intentional self-harm, initial encounter": 'T52.4X2A' from "ICD10CM"
code "T52.4X2D Toxic effect of ketones, intentional self-harm, subsequent encounter": 'T52.4X2D' from "ICD10CM"
code "T52.4X2S Toxic effect of ketones, intentional self-harm, sequela": 'T52.4X2S' from "ICD10CM"
code "T52.8X2A Toxic effect of other organic solvents, intentional self-harm, initial encounter": 'T52.8X2A' from "ICD10CM"
code "T52.8X2D Toxic effect of other organic solvents, intentional self-harm, subsequent encounter": 'T52.8X2D' from "ICD10CM"
code "T52.8X2S Toxic effect of other organic solvents, intentional self-harm, sequela": 'T52.8X2S' from "ICD10CM"
code "T52.92XA Toxic effect of unspecified organic solvent, intentional self-harm, initial encounter": 'T52.92XA' from "ICD10CM"
code "T52.92XD Toxic effect of unspecified organic solvent, intentional self-harm, subsequent encounter": 'T52.92XD' from "ICD10CM"
code "T52.92XS Toxic effect of unspecified organic solvent, intentional self-harm, sequela": 'T52.92XS' from "ICD10CM"
code "T53.0X2A Toxic effect of carbon tetrachloride, intentional self-harm, initial encounter": 'T53.0X2A' from "ICD10CM"
code "T53.0X2D Toxic effect of carbon tetrachloride, intentional self-harm, subsequent encounter": 'T53.0X2D' from "ICD10CM"
code "T53.0X2S Toxic effect of carbon tetrachloride, intentional self-harm, sequela": 'T53.0X2S' from "ICD10CM"
code "T53.1X2A Toxic effect of chloroform, intentional self-harm, initial encounter": 'T53.1X2A' from "ICD10CM"
code "T53.1X2D Toxic effect of chloroform, intentional self-harm, subsequent encounter": 'T53.1X2D' from "ICD10CM"
code "T53.1X2S Toxic effect of chloroform, intentional self-harm, sequela": 'T53.1X2S' from "ICD10CM"
code "T53.2X2A Toxic effect of trichloroethylene, intentional self-harm, initial encounter": 'T53.2X2A' from "ICD10CM"
code "T53.2X2D Toxic effect of trichloroethylene, intentional self-harm, subsequent encounter": 'T53.2X2D' from "ICD10CM"
code "T53.2X2S Toxic effect of trichloroethylene, intentional self-harm, sequela": 'T53.2X2S' from "ICD10CM"
code "T53.3X2A Toxic effect of tetrachloroethylene, intentional self-harm, initial encounter": 'T53.3X2A' from "ICD10CM"
code "T53.3X2D Toxic effect of tetrachloroethylene, intentional self-harm, subsequent encounter": 'T53.3X2D' from "ICD10CM"
code "T53.3X2S Toxic effect of tetrachloroethylene, intentional self-harm, sequela": 'T53.3X2S' from "ICD10CM"
code "T53.4X2A Toxic effect of dichloromethane, intentional self-harm, initial encounter": 'T53.4X2A' from "ICD10CM"
code "T53.4X2D Toxic effect of dichloromethane, intentional self-harm, subsequent encounter": 'T53.4X2D' from "ICD10CM"
code "T53.4X2S Toxic effect of dichloromethane, intentional self-harm, sequela": 'T53.4X2S' from "ICD10CM"
code "T53.5X2A Toxic effect of chlorofluorocarbons, intentional self-harm, initial encounter": 'T53.5X2A' from "ICD10CM"
code "T53.5X2D Toxic effect of chlorofluorocarbons, intentional self-harm, subsequent encounter": 'T53.5X2D' from "ICD10CM"
code "T53.5X2S Toxic effect of chlorofluorocarbons, intentional self-harm, sequela": 'T53.5X2S' from "ICD10CM"
code "T53.6X2A Toxic effect of other halogen derivatives of aliphatic hydrocarbons, intentional self-harm, initial encounter": 'T53.6X2A' from "ICD10CM"
code "T53.6X2D Toxic effect of other halogen derivatives of aliphatic hydrocarbons, intentional self-harm, subsequent encounter": 'T53.6X2D' from "ICD10CM"
code "T53.6X2S Toxic effect of other halogen derivatives of aliphatic hydrocarbons, intentional self-harm, sequela": 'T53.6X2S' from "ICD10CM"
code "T53.7X2A Toxic effect of other halogen derivatives of aromatic hydrocarbons, intentional self-harm, initial encounter": 'T53.7X2A' from "ICD10CM"
code "T53.7X2D Toxic effect of other halogen derivatives of aromatic hydrocarbons, intentional self-harm, subsequent encounter": 'T53.7X2D' from "ICD10CM"
code "T53.7X2S Toxic effect of other halogen derivatives of aromatic hydrocarbons, intentional self-harm, sequela": 'T53.7X2S' from "ICD10CM"
code "T53.92XA Toxic effect of unspecified halogen derivatives of aliphatic and aromatic hydrocarbons, intentional self-harm, initial encounter": 'T53.92XA' from "ICD10CM"
code "T53.92XD Toxic effect of unspecified halogen derivatives of aliphatic and aromatic hydrocarbons, intentional self-harm, subsequent encounter": 'T53.92XD' from "ICD10CM"
code "T53.92XS Toxic effect of unspecified halogen derivatives of aliphatic and aromatic hydrocarbons, intentional self-harm, sequela": 'T53.92XS' from "ICD10CM"
code "T54.0X2A Toxic effect of phenol and phenol homologues, intentional self-harm, initial encounter": 'T54.0X2A' from "ICD10CM"
code "T54.0X2D Toxic effect of phenol and phenol homologues, intentional self-harm, subsequent encounter": 'T54.0X2D' from "ICD10CM"
code "T54.0X2S Toxic effect of phenol and phenol homologues, intentional self-harm, sequela": 'T54.0X2S' from "ICD10CM"
code "T54.1X2A Toxic effect of other corrosive organic compounds, intentional self-harm, initial encounter": 'T54.1X2A' from "ICD10CM"
code "T54.1X2D Toxic effect of other corrosive organic compounds, intentional self-harm, subsequent encounter": 'T54.1X2D' from "ICD10CM"
code "T54.1X2S Toxic effect of other corrosive organic compounds, intentional self-harm, sequela": 'T54.1X2S' from "ICD10CM"
code "T54.2X2A Toxic effect of corrosive acids and acid-like substances, intentional self-harm, initial encounter": 'T54.2X2A' from "ICD10CM"
code "T54.2X2D Toxic effect of corrosive acids and acid-like substances, intentional self-harm, subsequent encounter": 'T54.2X2D' from "ICD10CM"
code "T54.2X2S Toxic effect of corrosive acids and acid-like substances, intentional self-harm, sequela": 'T54.2X2S' from "ICD10CM"
code "T54.3X2A Toxic effect of corrosive alkalis and alkali-like substances, intentional self-harm, initial encounter": 'T54.3X2A' from "ICD10CM"
code "T54.3X2D Toxic effect of corrosive alkalis and alkali-like substances, intentional self-harm, subsequent encounter": 'T54.3X2D' from "ICD10CM"
code "T54.3X2S Toxic effect of corrosive alkalis and alkali-like substances, intentional self-harm, sequela": 'T54.3X2S' from "ICD10CM"
code "T54.92XA Toxic effect of unspecified corrosive substance, intentional self-harm, initial encounter": 'T54.92XA' from "ICD10CM"
code "T54.92XD Toxic effect of unspecified corrosive substance, intentional self-harm, subsequent encounter": 'T54.92XD' from "ICD10CM"
code "T54.92XS Toxic effect of unspecified corrosive substance, intentional self-harm, sequela": 'T54.92XS' from "ICD10CM"
code "T55.0X2A Toxic effect of soaps, intentional self-harm, initial encounter": 'T55.0X2A' from "ICD10CM"
code "T55.0X2D Toxic effect of soaps, intentional self-harm, subsequent encounter": 'T55.0X2D' from "ICD10CM"
code "T55.0X2S Toxic effect of soaps, intentional self-harm, sequela": 'T55.0X2S' from "ICD10CM"
code "T55.1X2A Toxic effect of detergents, intentional self-harm, initial encounter": 'T55.1X2A' from "ICD10CM"
code "T55.1X2D Toxic effect of detergents, intentional self-harm, subsequent encounter": 'T55.1X2D' from "ICD10CM"
code "T55.1X2S Toxic effect of detergents, intentional self-harm, sequela": 'T55.1X2S' from "ICD10CM"
code "T56.0X2A Toxic effect of lead and its compounds, intentional self-harm, initial encounter": 'T56.0X2A' from "ICD10CM"
code "T56.0X2D Toxic effect of lead and its compounds, intentional self-harm, subsequent encounter": 'T56.0X2D' from "ICD10CM"
code "T56.0X2S Toxic effect of lead and its compounds, intentional self-harm, sequela": 'T56.0X2S' from "ICD10CM"
code "T56.1X2A Toxic effect of mercury and its compounds, intentional self-harm, initial encounter": 'T56.1X2A' from "ICD10CM"
code "T56.1X2D Toxic effect of mercury and its compounds, intentional self-harm, subsequent encounter": 'T56.1X2D' from "ICD10CM"
code "T56.1X2S Toxic effect of mercury and its compounds, intentional self-harm, sequela": 'T56.1X2S' from "ICD10CM"
code "T56.2X2A Toxic effect of chromium and its compounds, intentional self-harm, initial encounter": 'T56.2X2A' from "ICD10CM"
code "T56.2X2D Toxic effect of chromium and its compounds, intentional self-harm, subsequent encounter": 'T56.2X2D' from "ICD10CM"
code "T56.2X2S Toxic effect of chromium and its compounds, intentional self-harm, sequela": 'T56.2X2S' from "ICD10CM"
code "T56.3X2A Toxic effect of cadmium and its compounds, intentional self-harm, initial encounter": 'T56.3X2A' from "ICD10CM"
code "T56.3X2D Toxic effect of cadmium and its compounds, intentional self-harm, subsequent encounter": 'T56.3X2D' from "ICD10CM"
code "T56.3X2S Toxic effect of cadmium and its compounds, intentional self-harm, sequela": 'T56.3X2S' from "ICD10CM"
code "T56.4X2A Toxic effect of copper and its compounds, intentional self-harm, initial encounter": 'T56.4X2A' from "ICD10CM"
code "T56.4X2D Toxic effect of copper and its compounds, intentional self-harm, subsequent encounter": 'T56.4X2D' from "ICD10CM"
code "T56.4X2S Toxic effect of copper and its compounds, intentional self-harm, sequela": 'T56.4X2S' from "ICD10CM"
code "T56.5X2A Toxic effect of zinc and its compounds, intentional self-harm, initial encounter": 'T56.5X2A' from "ICD10CM"
code "T56.5X2D Toxic effect of zinc and its compounds, intentional self-harm, subsequent encounter": 'T56.5X2D' from "ICD10CM"
code "T56.5X2S Toxic effect of zinc and its compounds, intentional self-harm, sequela": 'T56.5X2S' from "ICD10CM"
code "T56.6X2A Toxic effect of tin and its compounds, intentional self-harm, initial encounter": 'T56.6X2A' from "ICD10CM"
code "T56.6X2D Toxic effect of tin and its compounds, intentional self-harm, subsequent encounter": 'T56.6X2D' from "ICD10CM"
code "T56.6X2S Toxic effect of tin and its compounds, intentional self-harm, sequela": 'T56.6X2S' from "ICD10CM"
code "T56.7X2A Toxic effect of beryllium and its compounds, intentional self-harm, initial encounter": 'T56.7X2A' from "ICD10CM"
code "T56.7X2D Toxic effect of beryllium and its compounds, intentional self-harm, subsequent encounter": 'T56.7X2D' from "ICD10CM"
code "T56.7X2S Toxic effect of beryllium and its compounds, intentional self-harm, sequela": 'T56.7X2S' from "ICD10CM"
code "T56.812A Toxic effect of thallium, intentional self-harm, initial encounter": 'T56.812A' from "ICD10CM"
code "T56.812D Toxic effect of thallium, intentional self-harm, subsequent encounter": 'T56.812D' from "ICD10CM"
code "T56.812S Toxic effect of thallium, intentional self-harm, sequela": 'T56.812S' from "ICD10CM"
code "T56.822A Toxic effect of gadolinium, intentional self-harm, initial encounter": 'T56.822A' from "ICD10CM"
code "T56.822D Toxic effect of gadolinium, intentional self-harm, subsequent encounter": 'T56.822D' from "ICD10CM"
code "T56.822S Toxic effect of gadolinium, intentional self-harm, sequela": 'T56.822S' from "ICD10CM"
code "T56.892A Toxic effect of other metals, intentional self-harm, initial encounter": 'T56.892A' from "ICD10CM"
code "T56.892D Toxic effect of other metals, intentional self-harm, subsequent encounter": 'T56.892D' from "ICD10CM"
code "T56.892S Toxic effect of other metals, intentional self-harm, sequela": 'T56.892S' from "ICD10CM"
code "T56.92XA Toxic effect of unspecified metal, intentional self-harm, initial encounter": 'T56.92XA' from "ICD10CM"
code "T56.92XD Toxic effect of unspecified metal, intentional self-harm, subsequent encounter": 'T56.92XD' from "ICD10CM"
code "T56.92XS Toxic effect of unspecified metal, intentional self-harm, sequela": 'T56.92XS' from "ICD10CM"
code "T57.0X2A Toxic effect of arsenic and its compounds, intentional self-harm, initial encounter": 'T57.0X2A' from "ICD10CM"
code "T57.0X2D Toxic effect of arsenic and its compounds, intentional self-harm, subsequent encounter": 'T57.0X2D' from "ICD10CM"
code "T57.0X2S Toxic effect of arsenic and its compounds, intentional self-harm, sequela": 'T57.0X2S' from "ICD10CM"
code "T57.1X2A Toxic effect of phosphorus and its compounds, intentional self-harm, initial encounter": 'T57.1X2A' from "ICD10CM"
code "T57.1X2D Toxic effect of phosphorus and its compounds, intentional self-harm, subsequent encounter": 'T57.1X2D' from "ICD10CM"
code "T57.1X2S Toxic effect of phosphorus and its compounds, intentional self-harm, sequela": 'T57.1X2S' from "ICD10CM"
code "T57.2X2A Toxic effect of manganese and its compounds, intentional self-harm, initial encounter": 'T57.2X2A' from "ICD10CM"
code "T57.2X2D Toxic effect of manganese and its compounds, intentional self-harm, subsequent encounter": 'T57.2X2D' from "ICD10CM"
code "T57.2X2S Toxic effect of manganese and its compounds, intentional self-harm, sequela": 'T57.2X2S' from "ICD10CM"
code "T57.3X2A Toxic effect of hydrogen cyanide, intentional self-harm, initial encounter": 'T57.3X2A' from "ICD10CM"
code "T57.3X2D Toxic effect of hydrogen cyanide, intentional self-harm, subsequent encounter": 'T57.3X2D' from "ICD10CM"
code "T57.3X2S Toxic effect of hydrogen cyanide, intentional self-harm, sequela": 'T57.3X2S' from "ICD10CM"
code "T57.8X2A Toxic effect of other specified inorganic substances, intentional self-harm, initial encounter": 'T57.8X2A' from "ICD10CM"
code "T57.8X2D Toxic effect of other specified inorganic substances, intentional self-harm, subsequent encounter": 'T57.8X2D' from "ICD10CM"
code "T57.8X2S Toxic effect of other specified inorganic substances, intentional self-harm, sequela": 'T57.8X2S' from "ICD10CM"
code "T57.92XA Toxic effect of unspecified inorganic substance, intentional self-harm, initial encounter": 'T57.92XA' from "ICD10CM"
code "T57.92XD Toxic effect of unspecified inorganic substance, intentional self-harm, subsequent encounter": 'T57.92XD' from "ICD10CM"
code "T57.92XS Toxic effect of unspecified inorganic substance, intentional self-harm, sequela": 'T57.92XS' from "ICD10CM"
code "T58.02XA Toxic effect of carbon monoxide from motor vehicle exhaust, intentional self-harm, initial encounter": 'T58.02XA' from "ICD10CM"
code "T58.02XD Toxic effect of carbon monoxide from motor vehicle exhaust, intentional self-harm, subsequent encounter": 'T58.02XD' from "ICD10CM"
code "T58.02XS Toxic effect of carbon monoxide from motor vehicle exhaust, intentional self-harm, sequela": 'T58.02XS' from "ICD10CM"
code "T58.12XA Toxic effect of carbon monoxide from utility gas, intentional self-harm, initial encounter": 'T58.12XA' from "ICD10CM"
code "T58.12XD Toxic effect of carbon monoxide from utility gas, intentional self-harm, subsequent encounter": 'T58.12XD' from "ICD10CM"
code "T58.12XS Toxic effect of carbon monoxide from utility gas, intentional self-harm, sequela": 'T58.12XS' from "ICD10CM"
code "T58.2X2A Toxic effect of carbon monoxide from incomplete combustion of other domestic fuels, intentional self-harm, initial encounter": 'T58.2X2A' from "ICD10CM"
code "T58.2X2D Toxic effect of carbon monoxide from incomplete combustion of other domestic fuels, intentional self-harm, subsequent encounter": 'T58.2X2D' from "ICD10CM"
code "T58.2X2S Toxic effect of carbon monoxide from incomplete combustion of other domestic fuels, intentional self-harm, sequela": 'T58.2X2S' from "ICD10CM"
code "T58.8X2A Toxic effect of carbon monoxide from other source, intentional self-harm, initial encounter": 'T58.8X2A' from "ICD10CM"
code "T58.8X2D Toxic effect of carbon monoxide from other source, intentional self-harm, subsequent encounter": 'T58.8X2D' from "ICD10CM"
code "T58.8X2S Toxic effect of carbon monoxide from other source, intentional self-harm, sequela": 'T58.8X2S' from "ICD10CM"
code "T58.92XA Toxic effect of carbon monoxide from unspecified source, intentional self-harm, initial encounter": 'T58.92XA' from "ICD10CM"
code "T58.92XD Toxic effect of carbon monoxide from unspecified source, intentional self-harm, subsequent encounter": 'T58.92XD' from "ICD10CM"
code "T58.92XS Toxic effect of carbon monoxide from unspecified source, intentional self-harm, sequela": 'T58.92XS' from "ICD10CM"
code "T59.0X2A Toxic effect of nitrogen oxides, intentional self-harm, initial encounter": 'T59.0X2A' from "ICD10CM"
code "T59.0X2D Toxic effect of nitrogen oxides, intentional self-harm, subsequent encounter": 'T59.0X2D' from "ICD10CM"
code "T59.0X2S Toxic effect of nitrogen oxides, intentional self-harm, sequela": 'T59.0X2S' from "ICD10CM"
code "T59.1X2A Toxic effect of sulfur dioxide, intentional self-harm, initial encounter": 'T59.1X2A' from "ICD10CM"
code "T59.1X2D Toxic effect of sulfur dioxide, intentional self-harm, subsequent encounter": 'T59.1X2D' from "ICD10CM"
code "T59.1X2S Toxic effect of sulfur dioxide, intentional self-harm, sequela": 'T59.1X2S' from "ICD10CM"
code "T59.2X2A Toxic effect of formaldehyde, intentional self-harm, initial encounter": 'T59.2X2A' from "ICD10CM"
code "T59.2X2D Toxic effect of formaldehyde, intentional self-harm, subsequent encounter": 'T59.2X2D' from "ICD10CM"
code "T59.2X2S Toxic effect of formaldehyde, intentional self-harm, sequela": 'T59.2X2S' from "ICD10CM"
code "T59.3X2A Toxic effect of lacrimogenic gas, intentional self-harm, initial encounter": 'T59.3X2A' from "ICD10CM"
code "T59.3X2D Toxic effect of lacrimogenic gas, intentional self-harm, subsequent encounter": 'T59.3X2D' from "ICD10CM"
code "T59.3X2S Toxic effect of lacrimogenic gas, intentional self-harm, sequela": 'T59.3X2S' from "ICD10CM"
code "T59.4X2A Toxic effect of chlorine gas, intentional self-harm, initial encounter": 'T59.4X2A' from "ICD10CM"
code "T59.4X2D Toxic effect of chlorine gas, intentional self-harm, subsequent encounter": 'T59.4X2D' from "ICD10CM"
code "T59.4X2S Toxic effect of chlorine gas, intentional self-harm, sequela": 'T59.4X2S' from "ICD10CM"
code "T59.5X2A Toxic effect of fluorine gas and hydrogen fluoride, intentional self-harm, initial encounter": 'T59.5X2A' from "ICD10CM"
code "T59.5X2D Toxic effect of fluorine gas and hydrogen fluoride, intentional self-harm, subsequent encounter": 'T59.5X2D' from "ICD10CM"
code "T59.5X2S Toxic effect of fluorine gas and hydrogen fluoride, intentional self-harm, sequela": 'T59.5X2S' from "ICD10CM"
code "T59.6X2A Toxic effect of hydrogen sulfide, intentional self-harm, initial encounter": 'T59.6X2A' from "ICD10CM"
code "T59.6X2D Toxic effect of hydrogen sulfide, intentional self-harm, subsequent encounter": 'T59.6X2D' from "ICD10CM"
code "T59.6X2S Toxic effect of hydrogen sulfide, intentional self-harm, sequela": 'T59.6X2S' from "ICD10CM"
code "T59.7X2A Toxic effect of carbon dioxide, intentional self-harm, initial encounter": 'T59.7X2A' from "ICD10CM"
code "T59.7X2D Toxic effect of carbon dioxide, intentional self-harm, subsequent encounter": 'T59.7X2D' from "ICD10CM"
code "T59.7X2S Toxic effect of carbon dioxide, intentional self-harm, sequela": 'T59.7X2S' from "ICD10CM"
code "T59.812A Toxic effect of smoke, intentional self-harm, initial encounter": 'T59.812A' from "ICD10CM"
code "T59.812D Toxic effect of smoke, intentional self-harm, subsequent encounter": 'T59.812D' from "ICD10CM"
code "T59.812S Toxic effect of smoke, intentional self-harm, sequela": 'T59.812S' from "ICD10CM"
code "T59.892A Toxic effect of other specified gases, fumes and vapors, intentional self-harm, initial encounter": 'T59.892A' from "ICD10CM"
code "T59.892D Toxic effect of other specified gases, fumes and vapors, intentional self-harm, subsequent encounter": 'T59.892D' from "ICD10CM"
code "T59.892S Toxic effect of other specified gases, fumes and vapors, intentional self-harm, sequela": 'T59.892S' from "ICD10CM"
code "T59.92XA Toxic effect of unspecified gases, fumes and vapors, intentional self-harm, initial encounter": 'T59.92XA' from "ICD10CM"
code "T59.92XD Toxic effect of unspecified gases, fumes and vapors, intentional self-harm, subsequent encounter": 'T59.92XD' from "ICD10CM"
code "T59.92XS Toxic effect of unspecified gases, fumes and vapors, intentional self-harm, sequela": 'T59.92XS' from "ICD10CM"
code "T60.0X2A Toxic effect of organophosphate and carbamate insecticides, intentional self-harm, initial encounter": 'T60.0X2A' from "ICD10CM"
code "T60.0X2D Toxic effect of organophosphate and carbamate insecticides, intentional self-harm, subsequent encounter": 'T60.0X2D' from "ICD10CM"
code "T60.0X2S Toxic effect of organophosphate and carbamate insecticides, intentional self-harm, sequela": 'T60.0X2S' from "ICD10CM"
code "T60.1X2A Toxic effect of halogenated insecticides, intentional self-harm, initial encounter": 'T60.1X2A' from "ICD10CM"
code "T60.1X2D Toxic effect of halogenated insecticides, intentional self-harm, subsequent encounter": 'T60.1X2D' from "ICD10CM"
code "T60.1X2S Toxic effect of halogenated insecticides, intentional self-harm, sequela": 'T60.1X2S' from "ICD10CM"
code "T60.2X2A Toxic effect of other insecticides, intentional self-harm, initial encounter": 'T60.2X2A' from "ICD10CM"
code "T60.2X2D Toxic effect of other insecticides, intentional self-harm, subsequent encounter": 'T60.2X2D' from "ICD10CM"
code "T60.2X2S Toxic effect of other insecticides, intentional self-harm, sequela": 'T60.2X2S' from "ICD10CM"
code "T60.3X2A Toxic effect of herbicides and fungicides, intentional self-harm, initial encounter": 'T60.3X2A' from "ICD10CM"
code "T60.3X2D Toxic effect of herbicides and fungicides, intentional self-harm, subsequent encounter": 'T60.3X2D' from "ICD10CM"
code "T60.3X2S Toxic effect of herbicides and fungicides, intentional self-harm, sequela": 'T60.3X2S' from "ICD10CM"
code "T60.4X2A Toxic effect of rodenticides, intentional self-harm, initial encounter": 'T60.4X2A' from "ICD10CM"
code "T60.4X2D Toxic effect of rodenticides, intentional self-harm, subsequent encounter": 'T60.4X2D' from "ICD10CM"
code "T60.4X2S Toxic effect of rodenticides, intentional self-harm, sequela": 'T60.4X2S' from "ICD10CM"
code "T60.8X2A Toxic effect of other pesticides, intentional self-harm, initial encounter": 'T60.8X2A' from "ICD10CM"
code "T60.8X2D Toxic effect of other pesticides, intentional self-harm, subsequent encounter": 'T60.8X2D' from "ICD10CM"
code "T60.8X2S Toxic effect of other pesticides, intentional self-harm, sequela": 'T60.8X2S' from "ICD10CM"
code "T60.92XA Toxic effect of unspecified pesticide, intentional self-harm, initial encounter": 'T60.92XA' from "ICD10CM"
code "T60.92XD Toxic effect of unspecified pesticide, intentional self-harm, subsequent encounter": 'T60.92XD' from "ICD10CM"
code "T60.92XS Toxic effect of unspecified pesticide, intentional self-harm, sequela": 'T60.92XS' from "ICD10CM"
code "T61.02XA Ciguatera fish poisoning, intentional self-harm, initial encounter": 'T61.02XA' from "ICD10CM"
code "T61.02XD Ciguatera fish poisoning, intentional self-harm, subsequent encounter": 'T61.02XD' from "ICD10CM"
code "T61.02XS Ciguatera fish poisoning, intentional self-harm, sequela": 'T61.02XS' from "ICD10CM"
code "T61.12XA Scombroid fish poisoning, intentional self-harm, initial encounter": 'T61.12XA' from "ICD10CM"
code "T61.12XD Scombroid fish poisoning, intentional self-harm, subsequent encounter": 'T61.12XD' from "ICD10CM"
code "T61.12XS Scombroid fish poisoning, intentional self-harm, sequela": 'T61.12XS' from "ICD10CM"
code "T61.772A Other fish poisoning, intentional self-harm, initial encounter": 'T61.772A' from "ICD10CM"
code "T61.772D Other fish poisoning, intentional self-harm, subsequent encounter": 'T61.772D' from "ICD10CM"
code "T61.772S Other fish poisoning, intentional self-harm, sequela": 'T61.772S' from "ICD10CM"
code "T61.782A Other shellfish poisoning, intentional self-harm, initial encounter": 'T61.782A' from "ICD10CM"
code "T61.782D Other shellfish poisoning, intentional self-harm, subsequent encounter": 'T61.782D' from "ICD10CM"
code "T61.782S Other shellfish poisoning, intentional self-harm, sequela": 'T61.782S' from "ICD10CM"
code "T61.8X2A Toxic effect of other seafood, intentional self-harm, initial encounter": 'T61.8X2A' from "ICD10CM"
code "T61.8X2D Toxic effect of other seafood, intentional self-harm, subsequent encounter": 'T61.8X2D' from "ICD10CM"
code "T61.8X2S Toxic effect of other seafood, intentional self-harm, sequela": 'T61.8X2S' from "ICD10CM"
code "T61.92XA Toxic effect of unspecified seafood, intentional self-harm, initial encounter": 'T61.92XA' from "ICD10CM"
code "T61.92XD Toxic effect of unspecified seafood, intentional self-harm, subsequent encounter": 'T61.92XD' from "ICD10CM"
code "T61.92XS Toxic effect of unspecified seafood, intentional self-harm, sequela": 'T61.92XS' from "ICD10CM"
code "T62.0X2A Toxic effect of ingested mushrooms, intentional self-harm, initial encounter": 'T62.0X2A' from "ICD10CM"
code "T62.0X2D Toxic effect of ingested mushrooms, intentional self-harm, subsequent encounter": 'T62.0X2D' from "ICD10CM"
code "T62.0X2S Toxic effect of ingested mushrooms, intentional self-harm, sequela": 'T62.0X2S' from "ICD10CM"
code "T62.1X2A Toxic effect of ingested berries, intentional self-harm, initial encounter": 'T62.1X2A' from "ICD10CM"
code "T62.1X2D Toxic effect of ingested berries, intentional self-harm, subsequent encounter": 'T62.1X2D' from "ICD10CM"
code "T62.1X2S Toxic effect of ingested berries, intentional self-harm, sequela": 'T62.1X2S' from "ICD10CM"
code "T62.2X2A Toxic effect of other ingested (parts of) plant(s), intentional self-harm, initial encounter": 'T62.2X2A' from "ICD10CM"
code "T62.2X2D Toxic effect of other ingested (parts of) plant(s), intentional self-harm, subsequent encounter": 'T62.2X2D' from "ICD10CM"
code "T62.2X2S Toxic effect of other ingested (parts of) plant(s), intentional self-harm, sequela": 'T62.2X2S' from "ICD10CM"
code "T62.8X2A Toxic effect of other specified noxious substances eaten as food, intentional self-harm, initial encounter": 'T62.8X2A' from "ICD10CM"
code "T62.8X2D Toxic effect of other specified noxious substances eaten as food, intentional self-harm, subsequent encounter": 'T62.8X2D' from "ICD10CM"
code "T62.8X2S Toxic effect of other specified noxious substances eaten as food, intentional self-harm, sequela": 'T62.8X2S' from "ICD10CM"
code "T62.92XA Toxic effect of unspecified noxious substance eaten as food, intentional self-harm, initial encounter": 'T62.92XA' from "ICD10CM"
code "T62.92XD Toxic effect of unspecified noxious substance eaten as food, intentional self-harm, subsequent encounter": 'T62.92XD' from "ICD10CM"
code "T62.92XS Toxic effect of unspecified noxious substance eaten as food, intentional self-harm, sequela": 'T62.92XS' from "ICD10CM"
code "T63.002A Toxic effect of unspecified snake venom, intentional self-harm, initial encounter": 'T63.002A' from "ICD10CM"
code "T63.002D Toxic effect of unspecified snake venom, intentional self-harm, subsequent encounter": 'T63.002D' from "ICD10CM"
code "T63.002S Toxic effect of unspecified snake venom, intentional self-harm, sequela": 'T63.002S' from "ICD10CM"
code "T63.012A Toxic effect of rattlesnake venom, intentional self-harm, initial encounter": 'T63.012A' from "ICD10CM"
code "T63.012D Toxic effect of rattlesnake venom, intentional self-harm, subsequent encounter": 'T63.012D' from "ICD10CM"
code "T63.012S Toxic effect of rattlesnake venom, intentional self-harm, sequela": 'T63.012S' from "ICD10CM"
code "T63.022A Toxic effect of coral snake venom, intentional self-harm, initial encounter": 'T63.022A' from "ICD10CM"
code "T63.022D Toxic effect of coral snake venom, intentional self-harm, subsequent encounter": 'T63.022D' from "ICD10CM"
code "T63.022S Toxic effect of coral snake venom, intentional self-harm, sequela": 'T63.022S' from "ICD10CM"
code "T63.032A Toxic effect of taipan venom, intentional self-harm, initial encounter": 'T63.032A' from "ICD10CM"
code "T63.032D Toxic effect of taipan venom, intentional self-harm, subsequent encounter": 'T63.032D' from "ICD10CM"
code "T63.032S Toxic effect of taipan venom, intentional self-harm, sequela": 'T63.032S' from "ICD10CM"
code "T63.042A Toxic effect of cobra venom, intentional self-harm, initial encounter": 'T63.042A' from "ICD10CM"
code "T63.042D Toxic effect of cobra venom, intentional self-harm, subsequent encounter": 'T63.042D' from "ICD10CM"
code "T63.042S Toxic effect of cobra venom, intentional self-harm, sequela": 'T63.042S' from "ICD10CM"
code "T63.062A Toxic effect of venom of other North and South American snake, intentional self-harm, initial encounter": 'T63.062A' from "ICD10CM"
code "T63.062D Toxic effect of venom of other North and South American snake, intentional self-harm, subsequent encounter": 'T63.062D' from "ICD10CM"
code "T63.062S Toxic effect of venom of other North and South American snake, intentional self-harm, sequela": 'T63.062S' from "ICD10CM"
code "T63.072A Toxic effect of venom of other Australian snake, intentional self-harm, initial encounter": 'T63.072A' from "ICD10CM"
code "T63.072D Toxic effect of venom of other Australian snake, intentional self-harm, subsequent encounter": 'T63.072D' from "ICD10CM"
code "T63.072S Toxic effect of venom of other Australian snake, intentional self-harm, sequela": 'T63.072S' from "ICD10CM"
code "T63.082A Toxic effect of venom of other African and Asian snake, intentional self-harm, initial encounter": 'T63.082A' from "ICD10CM"
code "T63.082D Toxic effect of venom of other African and Asian snake, intentional self-harm, subsequent encounter": 'T63.082D' from "ICD10CM"
code "T63.082S Toxic effect of venom of other African and Asian snake, intentional self-harm, sequela": 'T63.082S' from "ICD10CM"
code "T63.092A Toxic effect of venom of other snake, intentional self-harm, initial encounter": 'T63.092A' from "ICD10CM"
code "T63.092D Toxic effect of venom of other snake, intentional self-harm, subsequent encounter": 'T63.092D' from "ICD10CM"
code "T63.092S Toxic effect of venom of other snake, intentional self-harm, sequela": 'T63.092S' from "ICD10CM"
code "T63.112A Toxic effect of venom of gila monster, intentional self-harm, initial encounter": 'T63.112A' from "ICD10CM"
code "T63.112D Toxic effect of venom of gila monster, intentional self-harm, subsequent encounter": 'T63.112D' from "ICD10CM"
code "T63.112S Toxic effect of venom of gila monster, intentional self-harm, sequela": 'T63.112S' from "ICD10CM"
code "T63.122A Toxic effect of venom of other venomous lizard, intentional self-harm, initial encounter": 'T63.122A' from "ICD10CM"
code "T63.122D Toxic effect of venom of other venomous lizard, intentional self-harm, subsequent encounter": 'T63.122D' from "ICD10CM"
code "T63.122S Toxic effect of venom of other venomous lizard, intentional self-harm, sequela": 'T63.122S' from "ICD10CM"
code "T63.192A Toxic effect of venom of other reptiles, intentional self-harm, initial encounter": 'T63.192A' from "ICD10CM"
code "T63.192D Toxic effect of venom of other reptiles, intentional self-harm, subsequent encounter": 'T63.192D' from "ICD10CM"
code "T63.192S Toxic effect of venom of other reptiles, intentional self-harm, sequela": 'T63.192S' from "ICD10CM"
code "T63.2X2A Toxic effect of venom of scorpion, intentional self-harm, initial encounter": 'T63.2X2A' from "ICD10CM"
code "T63.2X2D Toxic effect of venom of scorpion, intentional self-harm, subsequent encounter": 'T63.2X2D' from "ICD10CM"
code "T63.2X2S Toxic effect of venom of scorpion, intentional self-harm, sequela": 'T63.2X2S' from "ICD10CM"
code "T63.302A Toxic effect of unspecified spider venom, intentional self-harm, initial encounter": 'T63.302A' from "ICD10CM"
code "T63.302D Toxic effect of unspecified spider venom, intentional self-harm, subsequent encounter": 'T63.302D' from "ICD10CM"
code "T63.302S Toxic effect of unspecified spider venom, intentional self-harm, sequela": 'T63.302S' from "ICD10CM"
code "T63.312A Toxic effect of venom of black widow spider, intentional self-harm, initial encounter": 'T63.312A' from "ICD10CM"
code "T63.312D Toxic effect of venom of black widow spider, intentional self-harm, subsequent encounter": 'T63.312D' from "ICD10CM"
code "T63.312S Toxic effect of venom of black widow spider, intentional self-harm, sequela": 'T63.312S' from "ICD10CM"
code "T63.322A Toxic effect of venom of tarantula, intentional self-harm, initial encounter": 'T63.322A' from "ICD10CM"
code "T63.322D Toxic effect of venom of tarantula, intentional self-harm, subsequent encounter": 'T63.322D' from "ICD10CM"
code "T63.322S Toxic effect of venom of tarantula, intentional self-harm, sequela": 'T63.322S' from "ICD10CM"
code "T63.332A Toxic effect of venom of brown recluse spider, intentional self-harm, initial encounter": 'T63.332A' from "ICD10CM"
code "T63.332D Toxic effect of venom of brown recluse spider, intentional self-harm, subsequent encounter": 'T63.332D' from "ICD10CM"
code "T63.332S Toxic effect of venom of brown recluse spider, intentional self-harm, sequela": 'T63.332S' from "ICD10CM"
code "T63.392A Toxic effect of venom of other spider, intentional self-harm, initial encounter": 'T63.392A' from "ICD10CM"
code "T63.392D Toxic effect of venom of other spider, intentional self-harm, subsequent encounter": 'T63.392D' from "ICD10CM"
code "T63.392S Toxic effect of venom of other spider, intentional self-harm, sequela": 'T63.392S' from "ICD10CM"
code "T63.412A Toxic effect of venom of centipedes and venomous millipedes, intentional self-harm, initial encounter": 'T63.412A' from "ICD10CM"
code "T63.412D Toxic effect of venom of centipedes and venomous millipedes, intentional self-harm, subsequent encounter": 'T63.412D' from "ICD10CM"
code "T63.412S Toxic effect of venom of centipedes and venomous millipedes, intentional self-harm, sequela": 'T63.412S' from "ICD10CM"
code "T63.422A Toxic effect of venom of ants, intentional self-harm, initial encounter": 'T63.422A' from "ICD10CM"
code "T63.422D Toxic effect of venom of ants, intentional self-harm, subsequent encounter": 'T63.422D' from "ICD10CM"
code "T63.422S Toxic effect of venom of ants, intentional self-harm, sequela": 'T63.422S' from "ICD10CM"
code "T63.432A Toxic effect of venom of caterpillars, intentional self-harm, initial encounter": 'T63.432A' from "ICD10CM"
code "T63.432D Toxic effect of venom of caterpillars, intentional self-harm, subsequent encounter": 'T63.432D' from "ICD10CM"
code "T63.432S Toxic effect of venom of caterpillars, intentional self-harm, sequela": 'T63.432S' from "ICD10CM"
code "T63.442A Toxic effect of venom of bees, intentional self-harm, initial encounter": 'T63.442A' from "ICD10CM"
code "T63.442D Toxic effect of venom of bees, intentional self-harm, subsequent encounter": 'T63.442D' from "ICD10CM"
code "T63.442S Toxic effect of venom of bees, intentional self-harm, sequela": 'T63.442S' from "ICD10CM"
code "T63.452A Toxic effect of venom of hornets, intentional self-harm, initial encounter": 'T63.452A' from "ICD10CM"
code "T63.452D Toxic effect of venom of hornets, intentional self-harm, subsequent encounter": 'T63.452D' from "ICD10CM"
code "T63.452S Toxic effect of venom of hornets, intentional self-harm, sequela": 'T63.452S' from "ICD10CM"
code "T63.462A Toxic effect of venom of wasps, intentional self-harm, initial encounter": 'T63.462A' from "ICD10CM"
code "T63.462D Toxic effect of venom of wasps, intentional self-harm, subsequent encounter": 'T63.462D' from "ICD10CM"
code "T63.462S Toxic effect of venom of wasps, intentional self-harm, sequela": 'T63.462S' from "ICD10CM"
code "T63.482A Toxic effect of venom of other arthropod, intentional self-harm, initial encounter": 'T63.482A' from "ICD10CM"
code "T63.482D Toxic effect of venom of other arthropod, intentional self-harm, subsequent encounter": 'T63.482D' from "ICD10CM"
code "T63.482S Toxic effect of venom of other arthropod, intentional self-harm, sequela": 'T63.482S' from "ICD10CM"
code "T63.512A Toxic effect of contact with stingray, intentional self-harm, initial encounter": 'T63.512A' from "ICD10CM"
code "T63.512D Toxic effect of contact with stingray, intentional self-harm, subsequent encounter": 'T63.512D' from "ICD10CM"
code "T63.512S Toxic effect of contact with stingray, intentional self-harm, sequela": 'T63.512S' from "ICD10CM"
code "T63.592A Toxic effect of contact with other venomous fish, intentional self-harm, initial encounter": 'T63.592A' from "ICD10CM"
code "T63.592D Toxic effect of contact with other venomous fish, intentional self-harm, subsequent encounter": 'T63.592D' from "ICD10CM"
code "T63.592S Toxic effect of contact with other venomous fish, intentional self-harm, sequela": 'T63.592S' from "ICD10CM"
code "T63.612A Toxic effect of contact with Portugese Man-o-war, intentional self-harm, initial encounter": 'T63.612A' from "ICD10CM"
code "T63.612D Toxic effect of contact with Portugese Man-o-war, intentional self-harm, subsequent encounter": 'T63.612D' from "ICD10CM"
code "T63.612S Toxic effect of contact with Portugese Man-o-war, intentional self-harm, sequela": 'T63.612S' from "ICD10CM"
code "T63.622A Toxic effect of contact with other jellyfish, intentional self-harm, initial encounter": 'T63.622A' from "ICD10CM"
code "T63.622D Toxic effect of contact with other jellyfish, intentional self-harm, subsequent encounter": 'T63.622D' from "ICD10CM"
code "T63.622S Toxic effect of contact with other jellyfish, intentional self-harm, sequela": 'T63.622S' from "ICD10CM"
code "T63.632A Toxic effect of contact with sea anemone, intentional self-harm, initial encounter": 'T63.632A' from "ICD10CM"
code "T63.632D Toxic effect of contact with sea anemone, intentional self-harm, subsequent encounter": 'T63.632D' from "ICD10CM"
code "T63.632S Toxic effect of contact with sea anemone, intentional self-harm, sequela": 'T63.632S' from "ICD10CM"
code "T63.692A Toxic effect of contact with other venomous marine animals, intentional self-harm, initial encounter": 'T63.692A' from "ICD10CM"
code "T63.692D Toxic effect of contact with other venomous marine animals, intentional self-harm, subsequent encounter": 'T63.692D' from "ICD10CM"
code "T63.692S Toxic effect of contact with other venomous marine animals, intentional self-harm, sequela": 'T63.692S' from "ICD10CM"
code "T63.712A Toxic effect of contact with venomous marine plant, intentional self-harm, initial encounter": 'T63.712A' from "ICD10CM"
code "T63.712D Toxic effect of contact with venomous marine plant, intentional self-harm, subsequent encounter": 'T63.712D' from "ICD10CM"
code "T63.712S Toxic effect of contact with venomous marine plant, intentional self-harm, sequela": 'T63.712S' from "ICD10CM"
code "T63.792A Toxic effect of contact with other venomous plant, intentional self-harm, initial encounter": 'T63.792A' from "ICD10CM"
code "T63.792D Toxic effect of contact with other venomous plant, intentional self-harm, subsequent encounter": 'T63.792D' from "ICD10CM"
code "T63.792S Toxic effect of contact with other venomous plant, intentional self-harm, sequela": 'T63.792S' from "ICD10CM"
code "T63.812A Toxic effect of contact with venomous frog, intentional self-harm, initial encounter": 'T63.812A' from "ICD10CM"
code "T63.812D Toxic effect of contact with venomous frog, intentional self-harm, subsequent encounter": 'T63.812D' from "ICD10CM"
code "T63.812S Toxic effect of contact with venomous frog, intentional self-harm, sequela": 'T63.812S' from "ICD10CM"
code "T63.822A Toxic effect of contact with venomous toad, intentional self-harm, initial encounter": 'T63.822A' from "ICD10CM"
code "T63.822D Toxic effect of contact with venomous toad, intentional self-harm, subsequent encounter": 'T63.822D' from "ICD10CM"
code "T63.822S Toxic effect of contact with venomous toad, intentional self-harm, sequela": 'T63.822S' from "ICD10CM"
code "T63.832A Toxic effect of contact with other venomous amphibian, intentional self-harm, initial encounter": 'T63.832A' from "ICD10CM"
code "T63.832D Toxic effect of contact with other venomous amphibian, intentional self-harm, subsequent encounter": 'T63.832D' from "ICD10CM"
code "T63.832S Toxic effect of contact with other venomous amphibian, intentional self-harm, sequela": 'T63.832S' from "ICD10CM"
code "T63.892A Toxic effect of contact with other venomous animals, intentional self-harm, initial encounter": 'T63.892A' from "ICD10CM"
code "T63.892D Toxic effect of contact with other venomous animals, intentional self-harm, subsequent encounter": 'T63.892D' from "ICD10CM"
code "T63.892S Toxic effect of contact with other venomous animals, intentional self-harm, sequela": 'T63.892S' from "ICD10CM"
code "T63.92XA Toxic effect of contact with unspecified venomous animal, intentional self-harm, initial encounter": 'T63.92XA' from "ICD10CM"
code "T63.92XD Toxic effect of contact with unspecified venomous animal, intentional self-harm, subsequent encounter": 'T63.92XD' from "ICD10CM"
code "T63.92XS Toxic effect of contact with unspecified venomous animal, intentional self-harm, sequela": 'T63.92XS' from "ICD10CM"
code "T64.02XA Toxic effect of aflatoxin, intentional self-harm, initial encounter": 'T64.02XA' from "ICD10CM"
code "T64.02XD Toxic effect of aflatoxin, intentional self-harm, subsequent encounter": 'T64.02XD' from "ICD10CM"
code "T64.02XS Toxic effect of aflatoxin, intentional self-harm, sequela": 'T64.02XS' from "ICD10CM"
code "T64.82XA Toxic effect of other mycotoxin food contaminants, intentional self-harm, initial encounter": 'T64.82XA' from "ICD10CM"
code "T64.82XD Toxic effect of other mycotoxin food contaminants, intentional self-harm, subsequent encounter": 'T64.82XD' from "ICD10CM"
code "T64.82XS Toxic effect of other mycotoxin food contaminants, intentional self-harm, sequela": 'T64.82XS' from "ICD10CM"
code "T65.0X2A Toxic effect of cyanides, intentional self-harm, initial encounter": 'T65.0X2A' from "ICD10CM"
code "T65.0X2D Toxic effect of cyanides, intentional self-harm, subsequent encounter": 'T65.0X2D' from "ICD10CM"
code "T65.0X2S Toxic effect of cyanides, intentional self-harm, sequela": 'T65.0X2S' from "ICD10CM"
code "T65.1X2A Toxic effect of strychnine and its salts, intentional self-harm, initial encounter": 'T65.1X2A' from "ICD10CM"
code "T65.1X2D Toxic effect of strychnine and its salts, intentional self-harm, subsequent encounter": 'T65.1X2D' from "ICD10CM"
code "T65.1X2S Toxic effect of strychnine and its salts, intentional self-harm, sequela": 'T65.1X2S' from "ICD10CM"
code "T65.212A Toxic effect of chewing tobacco, intentional self-harm, initial encounter": 'T65.212A' from "ICD10CM"
code "T65.212D Toxic effect of chewing tobacco, intentional self-harm, subsequent encounter": 'T65.212D' from "ICD10CM"
code "T65.212S Toxic effect of chewing tobacco, intentional self-harm, sequela": 'T65.212S' from "ICD10CM"
code "T65.222A Toxic effect of tobacco cigarettes, intentional self-harm, initial encounter": 'T65.222A' from "ICD10CM"
code "T65.222D Toxic effect of tobacco cigarettes, intentional self-harm, subsequent encounter": 'T65.222D' from "ICD10CM"
code "T65.222S Toxic effect of tobacco cigarettes, intentional self-harm, sequela": 'T65.222S' from "ICD10CM"
code "T65.292A Toxic effect of other tobacco and nicotine, intentional self-harm, initial encounter": 'T65.292A' from "ICD10CM"
code "T65.292D Toxic effect of other tobacco and nicotine, intentional self-harm, subsequent encounter": 'T65.292D' from "ICD10CM"
code "T65.292S Toxic effect of other tobacco and nicotine, intentional self-harm, sequela": 'T65.292S' from "ICD10CM"
code "T65.3X2A Toxic effect of nitroderivatives and aminoderivatives of benzene and its homologues, intentional self-harm, initial encounter": 'T65.3X2A' from "ICD10CM"
code "T65.3X2D Toxic effect of nitroderivatives and aminoderivatives of benzene and its homologues, intentional self-harm, subsequent encounter": 'T65.3X2D' from "ICD10CM"
code "T65.3X2S Toxic effect of nitroderivatives and aminoderivatives of benzene and its homologues, intentional self-harm, sequela": 'T65.3X2S' from "ICD10CM"
code "T65.4X2A Toxic effect of carbon disulfide, intentional self-harm, initial encounter": 'T65.4X2A' from "ICD10CM"
code "T65.4X2D Toxic effect of carbon disulfide, intentional self-harm, subsequent encounter": 'T65.4X2D' from "ICD10CM"
code "T65.4X2S Toxic effect of carbon disulfide, intentional self-harm, sequela": 'T65.4X2S' from "ICD10CM"
code "T65.5X2A Toxic effect of nitroglycerin and other nitric acids and esters, intentional self-harm, initial encounter": 'T65.5X2A' from "ICD10CM"
code "T65.5X2D Toxic effect of nitroglycerin and other nitric acids and esters, intentional self-harm, subsequent encounter": 'T65.5X2D' from "ICD10CM"
code "T65.5X2S Toxic effect of nitroglycerin and other nitric acids and esters, intentional self-harm, sequela": 'T65.5X2S' from "ICD10CM"
code "T65.6X2A Toxic effect of paints and dyes, not elsewhere classified, intentional self-harm, initial encounter": 'T65.6X2A' from "ICD10CM"
code "T65.6X2D Toxic effect of paints and dyes, not elsewhere classified, intentional self-harm, subsequent encounter": 'T65.6X2D' from "ICD10CM"
code "T65.6X2S Toxic effect of paints and dyes, not elsewhere classified, intentional self-harm, sequela": 'T65.6X2S' from "ICD10CM"
code "T65.812A Toxic effect of latex, intentional self-harm, initial encounter": 'T65.812A' from "ICD10CM"
code "T65.812D Toxic effect of latex, intentional self-harm, subsequent encounter": 'T65.812D' from "ICD10CM"
code "T65.812S Toxic effect of latex, intentional self-harm, sequela": 'T65.812S' from "ICD10CM"
code "T65.822A Toxic effect of harmful algae and algae toxins, intentional self-harm, initial encounter": 'T65.822A' from "ICD10CM"
code "T65.822D Toxic effect of harmful algae and algae toxins, intentional self-harm, subsequent encounter": 'T65.822D' from "ICD10CM"
code "T65.822S Toxic effect of harmful algae and algae toxins, intentional self-harm, sequela": 'T65.822S' from "ICD10CM"
code "T65.832A Toxic effect of fiberglass, intentional self-harm, initial encounter": 'T65.832A' from "ICD10CM"
code "T65.832D Toxic effect of fiberglass, intentional self-harm, subsequent encounter": 'T65.832D' from "ICD10CM"
code "T65.832S Toxic effect of fiberglass, intentional self-harm, sequela": 'T65.832S' from "ICD10CM"
code "T65.892A Toxic effect of other specified substances, intentional self-harm, initial encounter": 'T65.892A' from "ICD10CM"
code "T65.892D Toxic effect of other specified substances, intentional self-harm, subsequent encounter": 'T65.892D' from "ICD10CM"
code "T65.892S Toxic effect of other specified substances, intentional self-harm, sequela": 'T65.892S' from "ICD10CM"
code "T65.92XA Toxic effect of unspecified substance, intentional self-harm, initial encounter": 'T65.92XA' from "ICD10CM"
code "T65.92XD Toxic effect of unspecified substance, intentional self-harm, subsequent encounter": 'T65.92XD' from "ICD10CM"
code "T65.92XS Toxic effect of unspecified substance, intentional self-harm, sequela": 'T65.92XS' from "ICD10CM"
code "T71.112A Asphyxiation due to smothering under pillow, intentional self-harm, initial encounter": 'T71.112A' from "ICD10CM"
code "T71.112D Asphyxiation due to smothering under pillow, intentional self-harm, subsequent encounter": 'T71.112D' from "ICD10CM"
code "T71.112S Asphyxiation due to smothering under pillow, intentional self-harm, sequela": 'T71.112S' from "ICD10CM"
code "T71.122A Asphyxiation due to plastic bag, intentional self-harm, initial encounter": 'T71.122A' from "ICD10CM"
code "T71.122D Asphyxiation due to plastic bag, intentional self-harm, subsequent encounter": 'T71.122D' from "ICD10CM"
code "T71.122S Asphyxiation due to plastic bag, intentional self-harm, sequela": 'T71.122S' from "ICD10CM"
code "T71.132A Asphyxiation due to being trapped in bed linens, intentional self-harm, initial encounter": 'T71.132A' from "ICD10CM"
code "T71.132D Asphyxiation due to being trapped in bed linens, intentional self-harm, subsequent encounter": 'T71.132D' from "ICD10CM"
code "T71.132S Asphyxiation due to being trapped in bed linens, intentional self-harm, sequela": 'T71.132S' from "ICD10CM"
code "T71.152A Asphyxiation due to smothering in furniture, intentional self-harm, initial encounter": 'T71.152A' from "ICD10CM"
code "T71.152D Asphyxiation due to smothering in furniture, intentional self-harm, subsequent encounter": 'T71.152D' from "ICD10CM"
code "T71.152S Asphyxiation due to smothering in furniture, intentional self-harm, sequela": 'T71.152S' from "ICD10CM"
code "T71.162A Asphyxiation due to hanging, intentional self-harm, initial encounter": 'T71.162A' from "ICD10CM"
code "T71.162D Asphyxiation due to hanging, intentional self-harm, subsequent encounter": 'T71.162D' from "ICD10CM"
code "T71.162S Asphyxiation due to hanging, intentional self-harm, sequela": 'T71.162S' from "ICD10CM"
code "T71.192A Asphyxiation due to mechanical threat to breathing due to other causes, intentional self-harm, initial encounter": 'T71.192A' from "ICD10CM"
code "T71.192D Asphyxiation due to mechanical threat to breathing due to other causes, intentional self-harm, subsequent encounter": 'T71.192D' from "ICD10CM"
code "T71.192S Asphyxiation due to mechanical threat to breathing due to other causes, intentional self-harm, sequela": 'T71.192S' from "ICD10CM"
code "T71.222A Asphyxiation due to being trapped in a car trunk, intentional self-harm, initial encounter": 'T71.222A' from "ICD10CM"
code "T71.222D Asphyxiation due to being trapped in a car trunk, intentional self-harm, subsequent encounter": 'T71.222D' from "ICD10CM"
code "T71.222S Asphyxiation due to being trapped in a car trunk, intentional self-harm, sequela": 'T71.222S' from "ICD10CM"
code "T71.232A Asphyxiation due to being trapped in a (discarded) refrigerator, intentional self-harm, initial encounter": 'T71.232A' from "ICD10CM"
code "T71.232D Asphyxiation due to being trapped in a (discarded) refrigerator, intentional self-harm, subsequent encounter": 'T71.232D' from "ICD10CM"
code "T71.232S Asphyxiation due to being trapped in a (discarded) refrigerator, intentional self-harm, sequela": 'T71.232S' from "ICD10CM"

// CPT is a registered trademark of the American Medical Association.
code "CPT 90791": '90791' from "CPT"
code "CPT 90792": '90792' from "CPT"
code "CPT 90832": '90832' from "CPT"
code "CPT 90833": '90833' from "CPT"
code "CPT 90834": '90834' from "CPT"
code "CPT 90836": '90836' from "CPT"
code "CPT 90837": '90837' from "CPT"
code "CPT 90838": '90838' from "CPT"
code "CPT 90839": '90839' from "CPT"
code "CPT 90840": '90840' from "CPT"
code "CPT 90845": '90845' from "CPT"
code "CPT 90847": '90847' from "CPT"
code "CPT 90849": '90849' from "CPT"
code "CPT 90853": '90853' from "CPT"
code "CPT 90863": '90863' from "CPT"
code "CPT 90867": '90867' from "CPT"
code "CPT 90868": '90868' from "CPT"
code "CPT 90869": '90869' from "CPT"
code "CPT 90870": '90870' from "CPT"
code "CPT 90875": '90875' from "CPT"
code "CPT 90876": '90876' from "CPT"
code "CPT 98960": '98960' from "CPT"
code "CPT 98961": '98961' from "CPT"
code "CPT 98962": '98962' from "CPT"
code "CPT 98966": '98966' from "CPT"
code "CPT 98967": '98967' from "CPT"
code "CPT 98968": '98968' from "CPT"
code "CPT 99202": '99202' from "CPT"
code "CPT 99203": '99203' from "CPT"
code "CPT 99204": '99204' from "CPT"
code "CPT 99205": '99205' from "CPT"
code "CPT 99211": '99211' from "CPT"
code "CPT 99212": '99212' from "CPT"
code "CPT 99213": '99213' from "CPT"
code "CPT 99214": '99214' from "CPT"
code "CPT 99215": '99215' from "CPT"
code "CPT 99221": '99221' from "CPT"
code "CPT 99222": '99222' from "CPT"
code "CPT 99223": '99223' from "CPT"
code "CPT 99231": '99231' from "CPT"
code "CPT 99232": '99232' from "CPT"
code "CPT 99233": '99233' from "CPT"
code "CPT 99238": '99238' from "CPT"
code "CPT 99239": '99239' from "CPT"
code "CPT 99242": '99242' from "CPT"
code "CPT 99243": '99243' from "CPT"
code "CPT 99244": '99244' from "CPT"
code "CPT 99245": '99245' from "CPT"
code "CPT 99252": '99252' from "CPT"
code "CPT 99253": '99253' from "CPT"
code "CPT 99254": '99254' from "CPT"
code "CPT 99255": '99255' from "CPT"
code "CPT 99281": '99281' from "CPT"
code "CPT 99282": '99282' from "CPT"
code "CPT 99283": '99283' from "CPT"
code "CPT 99284": '99284' from "CPT"
code "CPT 99285": '99285' from "CPT"
code "CPT 99341": '99341' from "CPT"
code "CPT 99342": '99342' from "CPT"
code "CPT 99344": '99344' from "CPT"
code "CPT 99345": '99345' from "CPT"
code "CPT 99347": '99347' from "CPT"
code "CPT 99348": '99348' from "CPT"
code "CPT 99349": '99349' from "CPT"
code "CPT 99350": '99350' from "CPT"
code "CPT 99366": '99366' from "CPT"
code "CPT 99377": '99377' from "CPT"
code "CPT 99378": '99378' from "CPT"
code "CPT 99381": '99381' from "CPT"
code "CPT 99382": '99382' from "CPT"
code "CPT 99383": '99383' from "CPT"
code "CPT 99384": '99384' from "CPT"
code "CPT 99385": '99385' from "CPT"
code "CPT 99386": '99386' from "CPT"
code "CPT 99387": '99387' from "CPT"
code "CPT 99391": '99391' from "CPT"
code "CPT 99392": '99392' from "CPT"
code "CPT 99393": '99393' from "CPT"
code "CPT 99394": '99394' from "CPT"
code "CPT 99395": '99395' from "CPT"
code "CPT 99396": '99396' from "CPT"
code "CPT 99397": '99397' from "CPT"
code "CPT 99401": '99401' from "CPT"
code "CPT 99402": '99402' from "CPT"
code "CPT 99403": '99403' from "CPT"
code "CPT 99404": '99404' from "CPT"
code "CPT 99408": '99408' from "CPT"
code "CPT 99409": '99409' from "CPT"
code "CPT 99411": '99411' from "CPT"
code "CPT 99412": '99412' from "CPT"
code "CPT 99441": '99441' from "CPT"
code "CPT 99442": '99442' from "CPT"
code "CPT 99443": '99443' from "CPT"
code "CPT 99487": '99487' from "CPT"
code "CPT 99490": '99490' from "CPT"
code "CPT 99492": '99492' from "CPT"
code "CPT 99493": '99493' from "CPT"
code "CPT 99495": '99495' from "CPT"
code "CPT 99496": '99496' from "CPT"
code "CPT 99510": '99510' from "CPT"

code "HCPCS G0155": 'G0155' from "HCPCS"
code "HCPCS G0177": 'G0177' from "HCPCS"
code "HCPCS G0396": 'G0396' from "HCPCS"
code "HCPCS G0397": 'G0397' from "HCPCS"
code "HCPCS G0409": 'G0409' from "HCPCS"
code "HCPCS G0410": 'G0410' from "HCPCS"
code "HCPCS G0411": 'G0411' from "HCPCS"
code "HCPCS G0443": 'G0443' from "HCPCS"
code "HCPCS G0463": 'G0463' from "HCPCS"
code "HCPCS G0466": 'G0466' from "HCPCS"
code "HCPCS G0467": 'G0467' from "HCPCS"
code "HCPCS G0469": 'G0469' from "HCPCS"
code "HCPCS G0470": 'G0470' from "HCPCS"
code "HCPCS G0511": 'G0511' from "HCPCS"
code "HCPCS G0512": 'G0512' from "HCPCS"
code "HCPCS H0001": 'H0001' from "HCPCS"
code "HCPCS H0002": 'H0002' from "HCPCS"
code "HCPCS H0004": 'H0004' from "HCPCS"
code "HCPCS H0005": 'H0005' from "HCPCS"
code "HCPCS H0007": 'H0007' from "HCPCS"
code "HCPCS H0016": 'H0016' from "HCPCS"
code "HCPCS H0022": 'H0022' from "HCPCS"
code "HCPCS H0031": 'H0031' from "HCPCS"
code "HCPCS H0034": 'H0034' from "HCPCS"
code "HCPCS H0035": 'H0035' from "HCPCS"
code "HCPCS H0036": 'H0036' from "HCPCS"
code "HCPCS H0037": 'H0037' from "HCPCS"
code "HCPCS H0039": 'H0039' from "HCPCS"
code "HCPCS H0040": 'H0040' from "HCPCS"
code "HCPCS H0046": 'H0046' from "HCPCS"
code "HCPCS H0047": 'H0047' from "HCPCS"
code "HCPCS H0050": 'H0050' from "HCPCS"
code "HCPCS H2000": 'H2000' from "HCPCS"
code "HCPCS H2001": 'H2001' from "HCPCS"
code "HCPCS H2010": 'H2010' from "HCPCS"
code "HCPCS H2011": 'H2011' from "HCPCS"
code "HCPCS H2012": 'H2012' from "HCPCS"
code "HCPCS H2013": 'H2013' from "HCPCS"
code "HCPCS H2014": 'H2014' from "HCPCS"
code "HCPCS H2015": 'H2015' from "HCPCS"
code "HCPCS H2016": 'H2016' from "HCPCS"
code "HCPCS H2017": 'H2017' from "HCPCS"
code "HCPCS H2018": 'H2018' from "HCPCS"
code "HCPCS H2019": 'H2019' from "HCPCS"
code "HCPCS H2020": 'H2020' from "HCPCS"
code "HCPCS H2036": 'H2036' from "HCPCS"
code "HCPCS S0201": 'S0201' from "HCPCS"
code "HCPCS S0220": 'S0220' from "HCPCS"
code "HCPCS S0221": 'S0221' from "HCPCS"
code "HCPCS S9475": 'S9475' from "HCPCS"
code "HCPCS S9480": 'S9480' from "HCPCS"
code "HCPCS S9484": 'S9484' from "HCPCS"
code "HCPCS S9485": 'S9485' from "HCPCS"
code "HCPCS T1006": 'T1006' from "HCPCS"
code "HCPCS T1007": 'T1007' from "HCPCS"
code "HCPCS T1012": 'T1012' from "HCPCS"
code "HCPCS T1015": 'T1015' from "HCPCS"
code "HCPCS T1040": 'T1040' from "HCPCS"
code "HCPCS T1041": 'T1041' from "HCPCS"
code "HCPCS G0182": 'G0182' from "HCPCS"
code "HCPCS G9473": 'G9473' from "HCPCS"
code "HCPCS G9474": 'G9474' from "HCPCS"
code "HCPCS G9475": 'G9475' from "HCPCS"
code "HCPCS G9476": 'G9476' from "HCPCS"
code "HCPCS G9477": 'G9477' from "HCPCS"
code "HCPCS G9478": 'G9478' from "HCPCS"
code "HCPCS G9479": 'G9479' from "HCPCS"
code "HCPCS Q5003": 'Q5003' from "HCPCS"
code "HCPCS Q5004": 'Q5004' from "HCPCS"
code "HCPCS Q5005": 'Q5005' from "HCPCS"
code "HCPCS Q5006": 'Q5006' from "HCPCS"
code "HCPCS Q5007": 'Q5007' from "HCPCS"
code "HCPCS Q5008": 'Q5008' from "HCPCS"
code "HCPCS Q5010": 'Q5010' from "HCPCS"
code "HCPCS S9126": 'S9126' from "HCPCS"
code "HCPCS T2042": 'T2042' from "HCPCS"
code "HCPCS T2043": 'T2043' from "HCPCS"
code "HCPCS T2044": 'T2044' from "HCPCS"
code "HCPCS T2045": 'T2045' from "HCPCS"
code "HCPCS T2046": 'T2046' from "HCPCS"
code "HCPCS G0155 (CARIN)": 'G0155' from "HCPCSCARIN"
code "HCPCS G0177 (CARIN)": 'G0177' from "HCPCSCARIN"
code "HCPCS G0396 (CARIN)": 'G0396' from "HCPCSCARIN"
code "HCPCS G0397 (CARIN)": 'G0397' from "HCPCSCARIN"
code "HCPCS G0409 (CARIN)": 'G0409' from "HCPCSCARIN"
code "HCPCS G0410 (CARIN)": 'G0410' from "HCPCSCARIN"
code "HCPCS G0411 (CARIN)": 'G0411' from "HCPCSCARIN"
code "HCPCS G0443 (CARIN)": 'G0443' from "HCPCSCARIN"
code "HCPCS G0463 (CARIN)": 'G0463' from "HCPCSCARIN"
code "HCPCS G0466 (CARIN)": 'G0466' from "HCPCSCARIN"
code "HCPCS G0467 (CARIN)": 'G0467' from "HCPCSCARIN"
code "HCPCS G0469 (CARIN)": 'G0469' from "HCPCSCARIN"
code "HCPCS G0470 (CARIN)": 'G0470' from "HCPCSCARIN"
code "HCPCS G0511 (CARIN)": 'G0511' from "HCPCSCARIN"
code "HCPCS G0512 (CARIN)": 'G0512' from "HCPCSCARIN"
code "HCPCS H0001 (CARIN)": 'H0001' from "HCPCSCARIN"
code "HCPCS H0002 (CARIN)": 'H0002' from "HCPCSCARIN"
code "HCPCS H0004 (CARIN)": 'H0004' from "HCPCSCARIN"
code "HCPCS H0005 (CARIN)": 'H0005' from "HCPCSCARIN"
code "HCPCS H0007 (CARIN)": 'H0007' from "HCPCSCARIN"
code "HCPCS H0016 (CARIN)": 'H0016' from "HCPCSCARIN"
code "HCPCS H0022 (CARIN)": 'H0022' from "HCPCSCARIN"
code "HCPCS H0031 (CARIN)": 'H0031' from "HCPCSCARIN"
code "HCPCS H0034 (CARIN)": 'H0034' from "HCPCSCARIN"
code "HCPCS H0035 (CARIN)": 'H0035' from "HCPCSCARIN"
code "HCPCS H0036 (CARIN)": 'H0036' from "HCPCSCARIN"
code "HCPCS H0037 (CARIN)": 'H0037' from "HCPCSCARIN"
code "HCPCS H0039 (CARIN)": 'H0039' from "HCPCSCARIN"
code "HCPCS H0040 (CARIN)": 'H0040' from "HCPCSCARIN"
code "HCPCS H0046 (CARIN)": 'H0046' from "HCPCSCARIN"
code "HCPCS H0047 (CARIN)": 'H0047' from "HCPCSCARIN"
code "HCPCS H0050 (CARIN)": 'H0050' from "HCPCSCARIN"
code "HCPCS H2000 (CARIN)": 'H2000' from "HCPCSCARIN"
code "HCPCS H2001 (CARIN)": 'H2001' from "HCPCSCARIN"
code "HCPCS H2010 (CARIN)": 'H2010' from "HCPCSCARIN"
code "HCPCS H2011 (CARIN)": 'H2011' from "HCPCSCARIN"
code "HCPCS H2012 (CARIN)": 'H2012' from "HCPCSCARIN"
code "HCPCS H2013 (CARIN)": 'H2013' from "HCPCSCARIN"
code "HCPCS H2014 (CARIN)": 'H2014' from "HCPCSCARIN"
code "HCPCS H2015 (CARIN)": 'H2015' from "HCPCSCARIN"
code "HCPCS H2016 (CARIN)": 'H2016' from "HCPCSCARIN"
code "HCPCS H2017 (CARIN)": 'H2017' from "HCPCSCARIN"
code "HCPCS H2018 (CARIN)": 'H2018' from "HCPCSCARIN"
code "HCPCS H2019 (CARIN)": 'H2019' from "HCPCSCARIN"
code "HCPCS H2020 (CARIN)": 'H2020' from "HCPCSCARIN"
code "HCPCS H2036 (CARIN)": 'H2036' from "HCPCSCARIN"
code "HCPCS S0201 (CARIN)": 'S0201' from "HCPCSCARIN"
code "HCPCS S0220 (CARIN)": 'S0220' from "HCPCSCARIN"
code "HCPCS S0221 (CARIN)": 'S0221' from "HCPCSCARIN"
code "HCPCS S9475 (CARIN)": 'S9475' from "HCPCSCARIN"
code "HCPCS S9480 (CARIN)": 'S9480' from "HCPCSCARIN"
code "HCPCS S9484 (CARIN)": 'S9484' from "HCPCSCARIN"
code "HCPCS S9485 (CARIN)": 'S9485' from "HCPCSCARIN"
code "HCPCS T1006 (CARIN)": 'T1006' from "HCPCSCARIN"
code "HCPCS T1007 (CARIN)": 'T1007' from "HCPCSCARIN"
code "HCPCS T1012 (CARIN)": 'T1012' from "HCPCSCARIN"
code "HCPCS T1015 (CARIN)": 'T1015' from "HCPCSCARIN"
code "HCPCS T1040 (CARIN)": 'T1040' from "HCPCSCARIN"
code "HCPCS T1041 (CARIN)": 'T1041' from "HCPCSCARIN"
code "HCPCS G0182 (CARIN)": 'G0182' from "HCPCSCARIN"
code "HCPCS G9473 (CARIN)": 'G9473' from "HCPCSCARIN"
code "HCPCS G9474 (CARIN)": 'G9474' from "HCPCSCARIN"
code "HCPCS G9475 (CARIN)": 'G9475' from "HCPCSCARIN"
code "HCPCS G9476 (CARIN)": 'G9476' from "HCPCSCARIN"
code "HCPCS G9477 (CARIN)": 'G9477' from "HCPCSCARIN"
code "HCPCS G9478 (CARIN)": 'G9478' from "HCPCSCARIN"
code "HCPCS G9479 (CARIN)": 'G9479' from "HCPCSCARIN"
code "HCPCS Q5003 (CARIN)": 'Q5003' from "HCPCSCARIN"
code "HCPCS Q5004 (CARIN)": 'Q5004' from "HCPCSCARIN"
code "HCPCS Q5005 (CARIN)": 'Q5005' from "HCPCSCARIN"
code "HCPCS Q5006 (CARIN)": 'Q5006' from "HCPCSCARIN"
code "HCPCS Q5007 (CARIN)": 'Q5007' from "HCPCSCARIN"
code "HCPCS Q5008 (CARIN)": 'Q5008' from "HCPCSCARIN"
code "HCPCS Q5010 (CARIN)": 'Q5010' from "HCPCSCARIN"
code "HCPCS S9126 (CARIN)": 'S9126' from "HCPCSCARIN"
code "HCPCS T2042 (CARIN)": 'T2042' from "HCPCSCARIN"
code "HCPCS T2043 (CARIN)": 'T2043' from "HCPCSCARIN"
code "HCPCS T2044 (CARIN)": 'T2044' from "HCPCSCARIN"
code "HCPCS T2045 (CARIN)": 'T2045' from "HCPCSCARIN"
code "HCPCS T2046 (CARIN)": 'T2046' from "HCPCSCARIN"

code "Place of service 02": '02' from "PlaceOfService"
code "Place of service 03": '03' from "PlaceOfService"
code "Place of service 05": '05' from "PlaceOfService"
code "Place of service 07": '07' from "PlaceOfService"
code "Place of service 09": '09' from "PlaceOfService"
code "Place of service 10": '10' from "PlaceOfService"
code "Place of service 11": '11' from "PlaceOfService"
code "Place of service 12": '12' from "PlaceOfService"
code "Place of service 13": '13' from "PlaceOfService"
code "Place of service 14": '14' from "PlaceOfService"
code "Place of service 15": '15' from "PlaceOfService"
code "Place of service 16": '16' from "PlaceOfService"
code "Place of service 17": '17' from "PlaceOfService"
code "Place of service 18": '18' from "PlaceOfService"
code "Place of service 19": '19' from "PlaceOfService"
code "Place of service 20": '20' from "PlaceOfService"
code "Place of service 22": '22' from "PlaceOfService"
code "Place of service 23": '23' from "PlaceOfService"
code "Place of service 24": '24' from "PlaceOfService"
code "Place of service 33": '33' from "PlaceOfService"
code "Place of service 49": '49' from "PlaceOfService"
code "Place of service 50": '50' from "PlaceOfService"
code "Place of service 52": '52' from "PlaceOfService"
code "Place of service 53": '53' from "PlaceOfService"
code "Place of service 57": '57' from "PlaceOfService"
code "Place of service 71": '71' from "PlaceOfService"
code "Place of service 72": '72' from "PlaceOfService"

// Revenue codes are owned by the National Uniform Billing Committee; only the numbers are here.
code "Revenue code 0100": '0100' from "NUBCRevenueCodes"
code "Revenue code 0101": '0101' from "NUBCRevenueCodes"
code "Revenue code 0110": '0110' from "NUBCRevenueCodes"
code "Revenue code 0111": '0111' from "NUBCRevenueCodes"
code "Revenue code 0112": '0112' from "NUBCRevenueCodes"
code "Revenue code 0113": '0113' from "NUBCRevenueCodes"
code "Revenue code 0114": '0114' from "NUBCRevenueCodes"
code "Revenue code 0115": '0115' from "NUBCRevenueCodes"
code "Revenue code 0116": '0116' from "NUBCRevenueCodes"
code "Revenue code 0117": '0117' from "NUBCRevenueCodes"
code "Revenue code 0118": '0118' from "NUBCRevenueCodes"
code "Revenue code 0119": '0119' from "NUBCRevenueCodes"
code "Revenue code 0120": '0120' from "NUBCRevenueCodes"
code "Revenue code 0121": '0121' from "NUBCRevenueCodes"
code "Revenue code 0122": '0122' from "NUBCRevenueCodes"
code "Revenue code 0123": '0123' from "NUBCRevenueCodes"
code "Revenue code 0124": '0124' from "NUBCRevenueCodes"
code "Revenue code 0125": '0125' from "NUBCRevenueCodes"
code "Revenue code 0126": '0126' from "NUBCRevenueCodes"
code "Revenue code 0127": '0127' from "NUBCRevenueCodes"
code "Revenue code 0128": '0128' from "NUBCRevenueCodes"
code "Revenue code 0129": '0129' from "NUBCRevenueCodes"
code "Revenue code 0130": '0130' from "NUBCRevenueCodes"
code "Revenue code 0131": '0131' from "NUBCRevenueCodes"
code "Revenue code 0132": '0132' from "NUBCRevenueCodes"
code "Revenue code 0133": '0133' from "NUBCRevenueCodes"
code "Revenue code 0134": '0134' from "NUBCRevenueCodes"
code "Revenue code 0135": '0135' from "NUBCRevenueCodes"
code "Revenue code 0136": '0136' from "NUBCRevenueCodes"
code "Revenue code 0137": '0137' from "NUBCRevenueCodes"
code "Revenue code 0138": '0138' from "NUBCRevenueCodes"
code "Revenue code 0139": '0139' from "NUBCRevenueCodes"
code "Revenue code 0140": '0140' from "NUBCRevenueCodes"
code "Revenue code 0141": '0141' from "NUBCRevenueCodes"
code "Revenue code 0142": '0142' from "NUBCRevenueCodes"
code "Revenue code 0143": '0143' from "NUBCRevenueCodes"
code "Revenue code 0144": '0144' from "NUBCRevenueCodes"
code "Revenue code 0145": '0145' from "NUBCRevenueCodes"
code "Revenue code 0146": '0146' from "NUBCRevenueCodes"
code "Revenue code 0147": '0147' from "NUBCRevenueCodes"
code "Revenue code 0148": '0148' from "NUBCRevenueCodes"
code "Revenue code 0149": '0149' from "NUBCRevenueCodes"
code "Revenue code 0150": '0150' from "NUBCRevenueCodes"
code "Revenue code 0151": '0151' from "NUBCRevenueCodes"
code "Revenue code 0152": '0152' from "NUBCRevenueCodes"
code "Revenue code 0153": '0153' from "NUBCRevenueCodes"
code "Revenue code 0154": '0154' from "NUBCRevenueCodes"
code "Revenue code 0155": '0155' from "NUBCRevenueCodes"
code "Revenue code 0156": '0156' from "NUBCRevenueCodes"
code "Revenue code 0157": '0157' from "NUBCRevenueCodes"
code "Revenue code 0158": '0158' from "NUBCRevenueCodes"
code "Revenue code 0159": '0159' from "NUBCRevenueCodes"
code "Revenue code 0160": '0160' from "NUBCRevenueCodes"
code "Revenue code 0164": '0164' from "NUBCRevenueCodes"
code "Revenue code 0167": '0167' from "NUBCRevenueCodes"
code "Revenue code 0169": '0169' from "NUBCRevenueCodes"
code "Revenue code 0170": '0170' from "NUBCRevenueCodes"
code "Revenue code 0171": '0171' from "NUBCRevenueCodes"
code "Revenue code 0172": '0172' from "NUBCRevenueCodes"
code "Revenue code 0173": '0173' from "NUBCRevenueCodes"
code "Revenue code 0174": '0174' from "NUBCRevenueCodes"
code "Revenue code 0179": '0179' from "NUBCRevenueCodes"
code "Revenue code 0190": '0190' from "NUBCRevenueCodes"
code "Revenue code 0191": '0191' from "NUBCRevenueCodes"
code "Revenue code 0192": '0192' from "NUBCRevenueCodes"
code "Revenue code 0193": '0193' from "NUBCRevenueCodes"
code "Revenue code 0194": '0194' from "NUBCRevenueCodes"
code "Revenue code 0199": '0199' from "NUBCRevenueCodes"
code "Revenue code 0200": '0200' from "NUBCRevenueCodes"
code "Revenue code 0201": '0201' from "NUBCRevenueCodes"
code "Revenue code 0202": '0202' from "NUBCRevenueCodes"
code "Revenue code 0203": '0203' from "NUBCRevenueCodes"
code "Revenue code 0204": '0204' from "NUBCRevenueCodes"
code "Revenue code 0206": '0206' from "NUBCRevenueCodes"
code "Revenue code 0207": '0207' from "NUBCRevenueCodes"
code "Revenue code 0208": '0208' from "NUBCRevenueCodes"
code "Revenue code 0209": '0209' from "NUBCRevenueCodes"
code "Revenue code 0210": '0210' from "NUBCRevenueCodes"
code "Revenue code 0211": '0211' from "NUBCRevenueCodes"
code "Revenue code 0212": '0212' from "NUBCRevenueCodes"
code "Revenue code 0213": '0213' from "NUBCRevenueCodes"
code "Revenue code 0214": '0214' from "NUBCRevenueCodes"
code "Revenue code 0219": '0219' from "NUBCRevenueCodes"
code "Revenue code 0235": '0235' from "NUBCRevenueCodes"
code "Revenue code 0450": '0450' from "NUBCRevenueCodes"
code "Revenue code 0451": '0451' from "NUBCRevenueCodes"
code "Revenue code 0452": '0452' from "NUBCRevenueCodes"
code "Revenue code 0456": '0456' from "NUBCRevenueCodes"
code "Revenue code 0459": '0459' from "NUBCRevenueCodes"
code "Revenue code 0510": '0510' from "NUBCRevenueCodes"
code "Revenue code 0513": '0513' from "NUBCRevenueCodes"
code "Revenue code 0515": '0515' from "NUBCRevenueCodes"
code "Revenue code 0516": '0516' from "NUBCRevenueCodes"
code "Revenue code 0517": '0517' from "NUBCRevenueCodes"
code "Revenue code 0519": '0519' from "NUBCRevenueCodes"
code "Revenue code 0520": '0520' from "NUBCRevenueCodes"
code "Revenue code 0521": '0521' from "NUBCRevenueCodes"
code "Revenue code 0522": '0522' from "NUBCRevenueCodes"
code "Revenue code 0523": '0523' from "NUBCRevenueCodes"
code "Revenue code 0526": '0526' from "NUBCRevenueCodes"
code "Revenue code 0527": '0527' from "NUBCRevenueCodes"
code "Revenue code 0528": '0528' from "NUBCRevenueCodes"
code "Revenue code 0529": '0529' from "NUBCRevenueCodes"
code "Revenue code 0650": '0650' from "NUBCRevenueCodes"
code "Revenue code 0651": '0651' from "NUBCRevenueCodes"
code "Revenue code 0652": '0652' from "NUBCRevenueCodes"
code "Revenue code 0655": '0655' from "NUBCRevenueCodes"
code "Revenue code 0656": '0656' from "NUBCRevenueCodes"
code "Revenue code 0657": '0657' from "NUBCRevenueCodes"
code "Revenue code 0658": '0658' from "NUBCRevenueCodes"
code "Revenue code 0659": '0659' from "NUBCRevenueCodes"
code "Revenue code 0900": '0900' from "NUBCRevenueCodes"
code "Revenue code 0901": '0901' from "NUBCRevenueCodes"
code "Revenue code 0902": '0902' from "NUBCRevenueCodes"
code "Revenue code 0903": '0903' from "NUBCRevenueCodes"
code "Revenue code 0904": '0904' from "NUBCRevenueCodes"
code "Revenue code 0905": '0905' from "NUBCRevenueCodes"
code "Revenue code 0906": '0906' from "NUBCRevenueCodes"
code "Revenue code 0907": '0907' from "NUBCRevenueCodes"
code "Revenue code 0911": '0911' from "NUBCRevenueCodes"
code "Revenue code 0912": '0912' from "NUBCRevenueCodes"
code "Revenue code 0913": '0913' from "NUBCRevenueCodes"
code "Revenue code 0914": '0914' from "NUBCRevenueCodes"
code "Revenue code 0915": '0915' from "NUBCRevenueCodes"
code "Revenue code 0916": '0916' from "NUBCRevenueCodes"
code "Revenue code 0917": '0917' from "NUBCRevenueCodes"
code "Revenue code 0919": '0919' from "NUBCRevenueCodes"
code "Revenue code 0944": '0944' from "NUBCRevenueCodes"
code "Revenue code 0945": '0945' from "NUBCRevenueCodes"
code "Revenue code 0981": '0981' from "NUBCRevenueCodes"
code "Revenue code 0982": '0982' from "NUBCRevenueCodes"
code "Revenue code 0983": '0983' from "NUBCRevenueCodes"
code "Revenue code 1000": '1000' from "NUBCRevenueCodes"
code "Revenue code 1001": '1001' from "NUBCRevenueCodes"
code "Revenue code 1002": '1002' from "NUBCRevenueCodes"

concept "Mental illness": {
  "F01.50 Vascular dementia without behavioral disturbance", "F01.51 Vascular dementia with behavioral disturbance",
  "F01.511 Vascular dementia, unspecified severity, with agitation",
  "F01.518 Vascular dementia, unspecified severity, with other behavioral disturbance",
  "F01.52 Vascular dementia, unspecified severity, with psychotic disturbance",
  "F01.53 Vascular dementia, unspecified severity, with mood disturbance",
  "F01.54 Vascular dementia, unspecified severity, with anxiety",
  "F01.A0 Vascular dementia, mild, without behavioral disturbance, psychotic disturbance, mood disturbance, and anxiety",
  "F01.A11 Vascular dementia, mild, with agitation",
  "F01.A18 Vascular dementia, mild, with other behavioral disturbance",
  "F01.A2 Vascular dementia, mild, with psychotic disturbance",
  "F01.A3 Vascular dementia, mild, with mood disturbance", "F01.A4 Vascular dementia, mild, with anxiety",
  "F01.B0 Vascular dementia, moderate, without behavioral disturbance, psychotic disturbance, mood disturbance, and anxiety",
  "F01.B11 Vascular dementia, moderate, with agitation",
  "F01.B18 Vascular dementia, moderate, with other behavioral disturbance",
  "F01.B2 Vascular dementia, moderate, with psychotic disturbance",
  "F01.B3 Vascular dementia, moderate, with mood disturbance", "F01.B4 Vascular dementia, moderate, with anxiety",
  "F01.C0 Vascular dementia, severe, without behavioral disturbance, psychotic disturbance, mood disturbance, and anxiety",
  "F01.C11 Vascular dementia, severe, with agitation",
  "F01.C18 Vascular dementia, severe, with other behavioral disturbance",
  "F01.C2 Vascular dementia, severe, with psychotic disturbance",
  "F01.C3 Vascular dementia, severe, with mood disturbance", "F01.C4 Vascular dementia, severe, with anxiety",
  "F02.80 Dementia in other diseases classified elsewhere without behavioral disturbance",
  "F02.81 Dementia in other diseases classified elsewhere with behavioral disturbance",
  "F02.811 Dementia in other diseases classified elsewhere, unspecified severity, with agitation",
  "F02.818 Dementia in other diseases classified elsewhere, unspecified severity, with other behavioral disturbance",
  "F02.82 Dementia in other diseases classified elsewhere, unspecified severity, with psychotic disturbance",
  "F02.83 Dementia in other diseases classified elsewhere, unspecified severity, with mood disturbance",
  "F02.84 Dementia in other diseases classified elsewhere, unspecified severity, with anxiety",
  "F02.A0 Dementia in other diseases classified elsewhere, mild, without behavioral disturbance, psychotic disturbance, mood disturbance, and anxiety",
  "F02.A11 Dementia in other diseases classified elsewhere, mild, with agitation",
  "F02.A18 Dementia in other diseases classified elsewhere, mild, with other behavioral disturbance",
  "F02.A2 Dementia in other diseases classified elsewhere, mild, with psychotic disturbance",
  "F02.A3 Dementia in other diseases classified elsewhere, mild, with mood disturbance",
  "F02.A4 Dementia in other diseases classified elsewhere, mild, with anxiety",
  "F02.B0 Dementia in other diseases classified elsewhere, moderate, without behavioral disturbance, psychotic disturbance, mood disturbance, and anxiety",
  "F02.B11 Dementia in other diseases classified elsewhere, moderate, with agitation",
  "F02.B18 Dementia in other diseases classified elsewhere, moderate, with other behavioral disturbance",
  "F02.B2 Dementia in other diseases classified elsewhere, moderate, with psychotic disturbance",
  "F02.B3 Dementia in other diseases classified elsewhere, moderate, with mood disturbance",
  "F02.B4 Dementia in other diseases classified elsewhere, moderate, with anxiety",
  "F02.C0 Dementia in other diseases classified elsewhere, severe, without behavioral disturbance, psychotic disturbance, mood disturbance, and anxiety",
  "F02.C11 Dementia in other diseases classified elsewhere, severe, with agitation",
  "F02.C18 Dementia in other diseases classified elsewhere, severe, with other behavioral disturbance",
  "F02.C2 Dementia in other diseases classified elsewhere, severe, with psychotic disturbance",
  "F02.C3 Dementia in other diseases classified elsewhere, severe, with mood disturbance",
  "F02.C4 Dementia in other diseases classified elsewhere, severe, with anxiety",
  "F03.90 Unspecified dementia without behavioral disturbance",
  "F03.91 Unspecified dementia with behavioral disturbance",
  "F03.911 Unspecified dementia, unspecified severity, with agitation",
  "F03.918 Unspecified dementia, unspecified severity, with other behavioral disturbance",
  "F03.92 Unspecified dementia, unspecified severity, with psychotic disturbance",
  "F03.93 Unspecified dementia, unspecified severity, with mood disturbance",
  "F03.94 Unspecified dementia, unspecified severity, with anxiety",
  "F03.A0 Unspecified dementia, mild, without behavioral disturbance, psychotic disturbance, mood disturbance, and anxiety",
  "F03.A11 Unspecified dementia, mild, with agitation",
  "F03.A18 Unspecified dementia, mild, with other behavioral disturbance",
  "F03.A2 Unspecified dementia, mild, with psychotic disturbance",
  "F03.A3 Unspecified dementia, mild, with mood disturbance", "F03.A4 Unspecified dementia, mild, with anxiety",
  "F03.B0 Unspecified dementia, moderate, without behavioral disturbance, psychotic disturbance, mood disturbance, and anxiety",
  "F03.B11 Unspecified dementia, moderate, with agitation",
  "F03.B18 Unspecified dementia, moderate, with other behavioral disturbance",
  "F03.B2 Unspecified dementia, moderate, with psychotic disturbance",
  "F03.B3 Unspecified dementia, moderate, with mood disturbance",
  "F03.B4 Unspecified dementia, moderate, with anxiety",
  "F03.C0 Unspecified dementia, severe, without behavioral disturbance, psychotic disturbance, mood disturbance, and anxiety",
  "F03.C11 Unspecified dementia, severe, with agitation",
  "F03.C18 Unspecified dementia, severe, with other behavioral disturbance",
  "F03.C2 Unspecified dementia, severe, with psychotic disturbance",
  "F03.C3 Unspecified dementia, severe, with mood disturbance", "F03.C4 Unspecified dementia, severe, with anxiety",
  "F04 Amnestic disorder due to known physiological condition", "F05 Delirium due to known physiological condition",
  "F06.0 Psychotic disorder with hallucinations due to known physiological condition",
  "F06.1 Catatonic disorder due to known physiological condition",
  "F06.2 Psychotic disorder with delusions due to known physiological condition",
  "F06.30 Mood disorder due to known physiological condition, unspecified",
  "F06.31 Mood disorder due to known physiological condition with depressive features",
  "F06.32 Mood disorder due to known physiological condition with major depressive-like episode",
  "F06.33 Mood disorder due to known physiological condition with manic features",
  "F06.34 Mood disorder due to known physiological condition with mixed features",
  "F06.4 Anxiety disorder due to known physiological condition",
  "F06.8 Other specified mental disorders due to known physiological condition", "F20.0 Paranoid schizophrenia",
  "F20.1 Disorganized schizophrenia", "F20.2 Catatonic schizophrenia", "F20.3 Undifferentiated schizophrenia",
  "F20.5 Residual schizophrenia", "F20.81 Schizophreniform disorder", "F20.89 Other schizophrenia",
  "F20.9 Schizophrenia, unspecified", "F21 Schizotypal disorder", "F22 Delusional disorders",
  "F23 Brief psychotic disorder", "F24 Shared psychotic disorder", "F25.0 Schizoaffective disorder, bipolar type",
  "F25.1 Schizoaffective disorder, depressive type", "F25.8 Other schizoaffective disorders",
  "F25.9 Schizoaffective disorder, unspecified",
  "F28 Other psychotic disorder not due to a substance or known physiological condition",
  "F29 Unspecified psychosis not due to a substance or known physiological condition",
  "F30.10 Manic episode without psychotic symptoms, unspecified",
  "F30.11 Manic episode without psychotic symptoms, mild",
  "F30.12 Manic episode without psychotic symptoms, moderate",
  "F30.13 Manic episode, severe, without psychotic symptoms", "F30.2 Manic episode, severe with psychotic symptoms",
  "F30.3 Manic episode in partial remission", "F30.4 Manic episode in full remission", "F30.8 Other manic episodes",
  "F30.9 Manic episode, unspecified", "F31.0 Bipolar disorder, current episode hypomanic",
  "F31.10 Bipolar disorder, current episode manic without psychotic features, unspecified",
  "F31.11 Bipolar disorder, current episode manic without psychotic features, mild",
  "F31.12 Bipolar disorder, current episode manic without psychotic features, moderate",
  "F31.13 Bipolar disorder, current episode manic without psychotic features, severe",
  "F31.2 Bipolar disorder, current episode manic severe with psychotic features",
  "F31.30 Bipolar disorder, current episode depressed, mild or moderate severity, unspecified",
  "F31.31 Bipolar disorder, current episode depressed, mild",
  "F31.32 Bipolar disorder, current episode depressed, moderate",
  "F31.4 Bipolar disorder, current episode depressed, severe, without psychotic features",
  "F31.5 Bipolar disorder, current episode depressed, severe, with psychotic features",
  "F31.60 Bipolar disorder, current episode mixed, unspecified",
  "F31.61 Bipolar disorder, current episode mixed, mild", "F31.62 Bipolar disorder, current episode mixed, moderate",
  "F31.63 Bipolar disorder, current episode mixed, severe, without psychotic features",
  "F31.64 Bipolar disorder, current episode mixed, severe, with psychotic features",
  "F31.70 Bipolar disorder, currently in remission, most recent episode unspecified",
  "F31.71 Bipolar disorder, in partial remission, most recent episode hypomanic",
  "F31.72 Bipolar disorder, in full remission, most recent episode hypomanic",
  "F31.73 Bipolar disorder, in partial remission, most recent episode manic",
  "F31.74 Bipolar disorder, in full remission, most recent episode manic",
  "F31.75 Bipolar disorder, in partial remission, most recent episode depressed",
  "F31.76 Bipolar disorder, in full remission, most recent episode depressed",
  "F31.77 Bipolar disorder, in partial remission, most recent episode mixed",
  "F31.78 Bipolar disorder, in full remission, most recent episode mixed", "F31.81 Bipolar II disorder",
  "F31.89 Other bipolar disorder", "F31.9 Bipolar disorder, unspecified",
  "F32.0 Major depressive disorder, single episode, mild",
  "F32.1 Major depressive disorder, single episode, moderate",
  "F32.2 Major depressive disorder, single episode, severe without psychotic features",
  "F32.3 Major depressive disorder, single episode, severe with psychotic features",
  "F32.4 Major depressive disorder, single episode, in partial remission",
  "F32.5 Major depressive disorder, single episode, in full remission", "F32.81 Premenstrual dysphoric disorder",
  "F32.89 Other specified depressive episodes", "F32.9 Major depressive disorder, single episode, unspecified",
  "F32.A Depression, unspecified", "F33.0 Major depressive disorder, recurrent, mild",
  "F33.1 Major depressive disorder, recurrent, moderate",
  "F33.2 Major depressive disorder, recurrent severe without psychotic features",
  "F33.3 Major depressive disorder, recurrent, severe with psychotic symptoms",
  "F33.40 Major depressive disorder, recurrent, in remission, unspecified",
  "F33.41 Major depressive disorder, recurrent, in partial remission",
  "F33.42 Major depressive disorder, recurrent, in full remission", "F33.8 Other recurrent depressive disorders",
  "F33.9 Major depressive disorder, recurrent, unspecified", "F34.0 Cyclothymic disorder",
  "F34.1 Dysthymic disorder", "F34.81 Disruptive mood dysregulation disorder",
  "F34.89 Other specified persistent mood disorders", "F34.9 Persistent mood [affective] disorder, unspecified",
  "F39 Unspecified mood [affective] disorder", "F40.00 Agoraphobia, unspecified",
  "F40.01 Agoraphobia with panic disorder", "F40.02 Agoraphobia without panic disorder",
  "F40.10 Social phobia, unspecified", "F40.11 Social phobia, generalized",
  "F41.0 Panic disorder [episodic paroxysmal anxiety]", "F41.1 Generalized anxiety disorder",
  "F41.3 Other mixed anxiety disorders", "F41.8 Other specified anxiety disorders",
  "F41.9 Anxiety disorder, unspecified", "F42.2 Mixed obsessional thoughts and acts", "F42.3 Hoarding disorder",
  "F42.4 Excoriation (skin-picking) disorder", "F42.8 Other obsessive-compulsive disorder",
  "F42.9 Obsessive-compulsive disorder, unspecified", "F43.0 Acute stress reaction",
  "F43.10 Post-traumatic stress disorder, unspecified", "F43.11 Post-traumatic stress disorder, acute",
  "F43.12 Post-traumatic stress disorder, chronic", "F43.20 Adjustment disorder, unspecified",
  "F43.21 Adjustment disorder with depressed mood", "F43.22 Adjustment disorder with anxiety",
  "F43.23 Adjustment disorder with mixed anxiety and depressed mood",
  "F43.24 Adjustment disorder with disturbance of conduct",
  "F43.25 Adjustment disorder with mixed disturbance of emotions and conduct",
  "F43.29 Adjustment disorder with other symptoms", "F43.8 Other reactions to severe stress",
  "F43.81 Prolonged grief disorder", "F43.89 Other reactions to severe stress",
  "F43.9 Reaction to severe stress, unspecified", "F44.0 Dissociative amnesia", "F44.1 Dissociative fugue",
  "F44.2 Dissociative stupor", "F44.4 Conversion disorder with motor symptom or deficit",
  "F44.5 Conversion disorder with seizures or convulsions",
  "F44.6 Conversion disorder with sensory symptom or deficit",
  "F44.7 Conversion disorder with mixed symptom presentation", "F44.81 Dissociative identity disorder",
  "F44.89 Other dissociative and conversion disorders", "F44.9 Dissociative and conversion disorder, unspecified",
  "F45.0 Somatization disorder", "F45.1 Undifferentiated somatoform disorder",
  "F45.20 Hypochondriacal disorder, unspecified", "F45.21 Hypochondriasis", "F45.22 Body dysmorphic disorder",
  "F45.29 Other hypochondriacal disorders", "F45.41 Pain disorder exclusively related to psychological factors",
  "F45.42 Pain disorder with related psychological factors", "F45.8 Other somatoform disorders",
  "F45.9 Somatoform disorder, unspecified", "F48.1 Depersonalization-derealization syndrome",
  "F48.2 Pseudobulbar affect", "F50.00 Anorexia nervosa, unspecified", "F50.01 Anorexia nervosa, restricting type",
  "F50.010 Anorexia nervosa, restricting type, mild", "F50.011 Anorexia nervosa, restricting type, moderate",
  "F50.012 Anorexia nervosa, restricting type, severe", "F50.013 Anorexia nervosa, restricting type, extreme",
  "F50.014 Anorexia nervosa, restricting type, in remission",
  "F50.019 Anorexia nervosa, restricting type, unspecified", "F50.02 Anorexia nervosa, binge eating/purging type",
  "F50.020 Anorexia nervosa, binge eating/purging type, mild",
  "F50.021 Anorexia nervosa, binge eating/purging type, moderate",
  "F50.022 Anorexia nervosa, binge eating/purging type, severe",
  "F50.023 Anorexia nervosa, binge eating/purging type, extreme",
  "F50.024 Anorexia nervosa, binge eating/purging type, in remission",
  "F50.029 Anorexia nervosa, binge eating/purging type, unspecified", "F50.2 Bulimia nervosa",
  "F50.20 Bulimia nervosa, unspecified", "F50.21 Bulimia nervosa, mild", "F50.22 Bulimia nervosa, moderate",
  "F50.23 Bulimia nervosa, severe", "F50.24 Bulimia nervosa, extreme", "F50.25 Bulimia nervosa, in remission",
  "F50.81 Binge eating disorder", "F50.810 Binge eating disorder, mild", "F50.811 Binge eating disorder, moderate",
  "F50.812 Binge eating disorder, severe", "F50.813 Binge eating disorder, extreme",
  "F50.814 Binge eating disorder, in remission", "F50.819 Binge eating disorder, unspecified",
  "F50.82 Avoidant/restrictive food intake disorder", "F50.83 Pica in adults",
  "F50.84 Rumination disorder in adults", "F50.89 Other specified eating disorder",
  "F50.9 Eating disorder, unspecified", "F53 Puerperal psychosis", "F53.0 Postpartum depression",
  "F53.1 Puerperal psychosis", "F60.0 Paranoid personality disorder", "F60.1 Schizoid personality disorder",
  "F60.2 Antisocial personality disorder", "F60.3 Borderline personality disorder",
  "F60.4 Histrionic personality disorder", "F60.5 Obsessive-compulsive personality disorder",
  "F60.6 Avoidant personality disorder", "F60.7 Dependent personality disorder",
  "F60.81 Narcissistic personality disorder", "F60.89 Other specific personality disorders",
  "F60.9 Personality disorder, unspecified", "F63.0 Pathological gambling", "F63.1 Pyromania", "F63.2 Kleptomania",
  "F63.3 Trichotillomania", "F63.81 Intermittent explosive disorder", "F63.89 Other impulse disorders",
  "F63.9 Impulse disorder, unspecified", "F68.10 Factitious disorder, unspecified",
  "F68.11 Factitious disorder with predominantly psychological signs and symptoms",
  "F68.12 Factitious disorder with predominantly physical signs and symptoms",
  "F68.13 Factitious disorder with combined psychological and physical signs and symptoms",
  "F68.8 Other specified disorders of adult personality and behavior",
  "F68.A Factitious disorder imposed on another", "F84.0 Autistic disorder", "F84.2 Rett's syndrome",
  "F84.3 Other childhood disintegrative disorder", "F84.5 Asperger's syndrome",
  "F84.8 Other pervasive developmental disorders", "F84.9 Pervasive developmental disorder, unspecified",
  "F90.0 Attention-deficit hyperactivity disorder, predominantly inattentive type",
  "F90.1 Attention-deficit hyperactivity disorder, predominantly hyperactive type",
  "F90.2 Attention-deficit hyperactivity disorder, combined type",
  "F90.8 Attention-deficit hyperactivity disorder, other type",
  "F90.9 Attention-deficit hyperactivity disorder, unspecified type",
  "F91.0 Conduct disorder confined to family context", "F91.1 Conduct disorder, childhood-onset type",
  "F91.2 Conduct disorder, adolescent-onset type", "F91.3 Oppositional defiant disorder",
  "F91.8 Other conduct disorders", "F91.9 Conduct disorder, unspecified",
  "F93.0 Separation anxiety disorder of childhood", "F93.8 Other childhood emotional disorders",
  "F93.9 Childhood emotional disorder, unspecified", "F94.0 Selective mutism",
  "F94.1 Reactive attachment disorder of childhood", "F94.2 Disinhibited attachment disorder of childhood",
  "F94.8 Other childhood disorders of social functioning",
  "F94.9 Childhood disorder of social functioning, unspecified", "F95.0 Transient tic disorder",
  "F95.1 Chronic motor or vocal tic disorder", "F95.2 Tourette's disorder", "F95.8 Other tic disorders",
  "F95.9 Tic disorder, unspecified", "G30.0 Alzheimer's disease with early onset",
  "G30.1 Alzheimer's disease with late onset", "G30.8 Other Alzheimer's disease",
  "G30.9 Alzheimer's disease, unspecified", "G31.01 Pick's disease", "G31.09 Other frontotemporal dementia",
  "G31.1 Senile degeneration of brain, not elsewhere classified", "G31.83 Dementia with Lewy bodies"
}

concept "Substance use disorder": {
  "F10.10 Alcohol abuse, uncomplicated", "F10.120 Alcohol abuse with intoxication, uncomplicated",
  "F10.121 Alcohol abuse with intoxication delirium", "F10.129 Alcohol abuse with intoxication, unspecified",
  "F10.130 Alcohol abuse with withdrawal, uncomplicated", "F10.131 Alcohol abuse with withdrawal delirium",
  "F10.132 Alcohol abuse with withdrawal with perceptual disturbance",
  "F10.139 Alcohol abuse with withdrawal, unspecified", "F10.14 Alcohol abuse with alcohol-induced mood disorder",
  "F10.150 Alcohol abuse with alcohol-induced psychotic disorder with delusions",
  "F10.151 Alcohol abuse with alcohol-induced psychotic disorder with hallucinations",
  "F10.159 Alcohol abuse with alcohol-induced psychotic disorder, unspecified",
  "F10.180 Alcohol abuse with alcohol-induced anxiety disorder",
  "F10.181 Alcohol abuse with alcohol-induced sexual dysfunction",
  "F10.182 Alcohol abuse with alcohol-induced sleep disorder",
  "F10.188 Alcohol abuse with other alcohol-induced disorder",
  "F10.19 Alcohol abuse with unspecified alcohol-induced disorder", "F10.20 Alcohol dependence, uncomplicated",
  "F10.220 Alcohol dependence with intoxication, uncomplicated",
  "F10.221 Alcohol dependence with intoxication delirium",
  "F10.229 Alcohol dependence with intoxication, unspecified",
  "F10.230 Alcohol dependence with withdrawal, uncomplicated", "F10.231 Alcohol dependence with withdrawal delirium",
  "F10.232 Alcohol dependence with withdrawal with perceptual disturbance",
  "F10.239 Alcohol dependence with withdrawal, unspecified",
  "F10.24 Alcohol dependence with alcohol-induced mood disorder",
  "F10.250 Alcohol dependence with alcohol-induced psychotic disorder with delusions",
  "F10.251 Alcohol dependence with alcohol-induced psychotic disorder with hallucinations",
  "F10.259 Alcohol dependence with alcohol-induced psychotic disorder, unspecified",
  "F10.26 Alcohol dependence with alcohol-induced persisting amnestic disorder",
  "F10.27 Alcohol dependence with alcohol-induced persisting dementia",
  "F10.280 Alcohol dependence with alcohol-induced anxiety disorder",
  "F10.281 Alcohol dependence with alcohol-induced sexual dysfunction",
  "F10.282 Alcohol dependence with alcohol-induced sleep disorder",
  "F10.288 Alcohol dependence with other alcohol-induced disorder",
  "F10.29 Alcohol dependence with unspecified alcohol-induced disorder", "F11.10 Opioid abuse, uncomplicated",
  "F11.120 Opioid abuse with intoxication, uncomplicated", "F11.121 Opioid abuse with intoxication delirium",
  "F11.122 Opioid abuse with intoxication with perceptual disturbance",
  "F11.129 Opioid abuse with intoxication, unspecified", "F11.14 Opioid abuse with opioid-induced mood disorder",
  "F11.150 Opioid abuse with opioid-induced psychotic disorder with delusions",
  "F11.151 Opioid abuse with opioid-induced psychotic disorder with hallucinations",
  "F11.159 Opioid abuse with opioid-induced psychotic disorder, unspecified",
  "F11.181 Opioid abuse with opioid-induced sexual dysfunction",
  "F11.182 Opioid abuse with opioid-induced sleep disorder",
  "F11.188 Opioid abuse with other opioid-induced disorder",
  "F11.19 Opioid abuse with unspecified opioid-induced disorder", "F11.20 Opioid dependence, uncomplicated",
  "F11.220 Opioid dependence with intoxication, uncomplicated",
  "F11.221 Opioid dependence with intoxication delirium",
  "F11.222 Opioid dependence with intoxication with perceptual disturbance",
  "F11.229 Opioid dependence with intoxication, unspecified", "F11.23 Opioid dependence with withdrawal",
  "F11.24 Opioid dependence with opioid-induced mood disorder",
  "F11.250 Opioid dependence with opioid-induced psychotic disorder with delusions",
  "F11.251 Opioid dependence with opioid-induced psychotic disorder with hallucinations",
  "F11.259 Opioid dependence with opioid-induced psychotic disorder, unspecified",
  "F11.281 Opioid dependence with opioid-induced sexual dysfunction",
  "F11.282 Opioid dependence with opioid-induced sleep disorder",
  "F11.288 Opioid dependence with other opioid-induced disorder",
  "F11.29 Opioid dependence with unspecified opioid-induced disorder", "F12.10 Cannabis abuse, uncomplicated",
  "F12.120 Cannabis abuse with intoxication, uncomplicated", "F12.121 Cannabis abuse with intoxication delirium",
  "F12.122 Cannabis abuse with intoxication with perceptual disturbance",
  "F12.129 Cannabis abuse with intoxication, unspecified",
  "F12.150 Cannabis abuse with psychotic disorder with delusions",
  "F12.151 Cannabis abuse with psychotic disorder with hallucinations",
  "F12.159 Cannabis abuse with psychotic disorder, unspecified",
  "F12.180 Cannabis abuse with cannabis-induced anxiety disorder",
  "F12.188 Cannabis abuse with other cannabis-induced disorder",
  "F12.19 Cannabis abuse with unspecified cannabis-induced disorder", "F12.20 Cannabis dependence, uncomplicated",
  "F12.220 Cannabis dependence with intoxication, uncomplicated",
  "F12.221 Cannabis dependence with intoxication delirium",
  "F12.222 Cannabis dependence with intoxication with perceptual disturbance",
  "F12.229 Cannabis dependence with intoxication, unspecified", "F12.23 Cannabis dependence with withdrawal",
  "F12.250 Cannabis dependence with psychotic disorder with delusions",
  "F12.251 Cannabis dependence with psychotic disorder with hallucinations",
  "F12.259 Cannabis dependence with psychotic disorder, unspecified",
  "F12.280 Cannabis dependence with cannabis-induced anxiety disorder",
  "F12.288 Cannabis dependence with other cannabis-induced disorder",
  "F12.29 Cannabis dependence with unspecified cannabis-induced disorder",
  "F12.93 Cannabis use, unspecified with withdrawal", "F13.10 Sedative, hypnotic or anxiolytic abuse, uncomplicated",
  "F13.120 Sedative, hypnotic or anxiolytic abuse with intoxication, uncomplicated",
  "F13.121 Sedative, hypnotic or anxiolytic abuse with intoxication delirium",
  "F13.129 Sedative, hypnotic or anxiolytic abuse with intoxication, unspecified",
  "F13.14 Sedative, hypnotic or anxiolytic abuse with sedative, hypnotic or anxiolytic-induced mood disorder",
  "F13.150 Sedative, hypnotic or anxiolytic abuse with sedative, hypnotic or anxiolytic-induced psychotic disorder with delusions",
  "F13.151 Sedative, hypnotic or anxiolytic abuse with sedative, hypnotic or anxiolytic-induced psychotic disorder with hallucinations",
  "F13.159 Sedative, hypnotic or anxiolytic abuse with sedative, hypnotic or anxiolytic-induced psychotic disorder, unspecified",
  "F13.180 Sedative, hypnotic or anxiolytic abuse with sedative, hypnotic or anxiolytic-induced anxiety disorder",
  "F13.181 Sedative, hypnotic or anxiolytic abuse with sedative, hypnotic or anxiolytic-induced sexual dysfunction",
  "F13.182 Sedative, hypnotic or anxiolytic abuse with sedative, hypnotic or anxiolytic-induced sleep disorder",
  "F13.188 Sedative, hypnotic or anxiolytic abuse with other sedative, hypnotic or anxiolytic-induced disorder",
  "F13.19 Sedative, hypnotic or anxiolytic abuse with unspecified sedative, hypnotic or anxiolytic-induced disorder",
  "F13.20 Sedative, hypnotic or anxiolytic dependence, uncomplicated",
  "F13.220 Sedative, hypnotic or anxiolytic dependence with intoxication, uncomplicated",
  "F13.221 Sedative, hypnotic or anxiolytic dependence with intoxication delirium",
  "F13.229 Sedative, hypnotic or anxiolytic dependence with intoxication, unspecified",
  "F13.230 Sedative, hypnotic or anxiolytic dependence with withdrawal, uncomplicated",
  "F13.231 Sedative, hypnotic or anxiolytic dependence with withdrawal delirium",
  "F13.232 Sedative, hypnotic or anxiolytic dependence with withdrawal with perceptual disturbance",
  "F13.239 Sedative, hypnotic or anxiolytic dependence with withdrawal, unspecified",
  "F13.24 Sedative, hypnotic or anxiolytic dependence with sedative, hypnotic or anxiolytic-induced mood disorder",
  "F13.250 Sedative, hypnotic or anxiolytic dependence with sedative, hypnotic or anxiolytic-induced psychotic disorder with delusions",
  "F13.251 Sedative, hypnotic or anxiolytic dependence with sedative, hypnotic or anxiolytic-induced psychotic disorder with hallucinations",
  "F13.259 Sedative, hypnotic or anxiolytic dependence with sedative, hypnotic or anxiolytic-induced psychotic disorder, unspecified",
  "F13.26 Sedative, hypnotic or anxiolytic dependence with sedative, hypnotic or anxiolytic-induced persisting amnestic disorder",
  "F13.27 Sedative, hypnotic or anxiolytic dependence with sedative, hypnotic or anxiolytic-induced persisting dementia",
  "F13.280 Sedative, hypnotic or anxiolytic dependence with sedative, hypnotic or anxiolytic-induced anxiety disorder",
  "F13.281 Sedative, hypnotic or anxiolytic dependence with sedative, hypnotic or anxiolytic-induced sexual dysfunction",
  "F13.282 Sedative, hypnotic or anxiolytic dependence with sedative, hypnotic or anxiolytic-induced sleep disorder",
  "F13.288 Sedative, hypnotic or anxiolytic dependence with other sedative, hypnotic or anxiolytic-induced disorder",
  "F13.29 Sedative, hypnotic or anxiolytic dependence with unspecified sedative, hypnotic or anxiolytic-induced disorder",
  "F14.10 Cocaine abuse, uncomplicated", "F14.120 Cocaine abuse with intoxication, uncomplicated",
  "F14.121 Cocaine abuse with intoxication with delirium",
  "F14.122 Cocaine abuse with intoxication with perceptual disturbance",
  "F14.129 Cocaine abuse with intoxication, unspecified", "F14.13 Cocaine abuse, unspecified with withdrawal",
  "F14.14 Cocaine abuse with cocaine-induced mood disorder",
  "F14.150 Cocaine abuse with cocaine-induced psychotic disorder with delusions",
  "F14.151 Cocaine abuse with cocaine-induced psychotic disorder with hallucinations",
  "F14.159 Cocaine abuse with cocaine-induced psychotic disorder, unspecified",
  "F14.180 Cocaine abuse with cocaine-induced anxiety disorder",
  "F14.181 Cocaine abuse with cocaine-induced sexual dysfunction",
  "F14.182 Cocaine abuse with cocaine-induced sleep disorder",
  "F14.188 Cocaine abuse with other cocaine-induced disorder",
  "F14.19 Cocaine abuse with unspecified cocaine-induced disorder", "F14.20 Cocaine dependence, uncomplicated",
  "F14.220 Cocaine dependence with intoxication, uncomplicated",
  "F14.221 Cocaine dependence with intoxication delirium",
  "F14.222 Cocaine dependence with intoxication with perceptual disturbance",
  "F14.229 Cocaine dependence with intoxication, unspecified", "F14.23 Cocaine dependence with withdrawal",
  "F14.24 Cocaine dependence with cocaine-induced mood disorder",
  "F14.250 Cocaine dependence with cocaine-induced psychotic disorder with delusions",
  "F14.251 Cocaine dependence with cocaine-induced psychotic disorder with hallucinations",
  "F14.259 Cocaine dependence with cocaine-induced psychotic disorder, unspecified",
  "F14.280 Cocaine dependence with cocaine-induced anxiety disorder",
  "F14.281 Cocaine dependence with cocaine-induced sexual dysfunction",
  "F14.282 Cocaine dependence with cocaine-induced sleep disorder",
  "F14.288 Cocaine dependence with other cocaine-induced disorder",
  "F14.29 Cocaine dependence with unspecified cocaine-induced disorder",
  "F15.10 Other stimulant abuse, uncomplicated", "F15.120 Other stimulant abuse with intoxication, uncomplicated",
  "F15.121 Other stimulant abuse with intoxication delirium",
  "F15.122 Other stimulant abuse with intoxication with perceptual disturbance",
  "F15.129 Other stimulant abuse with intoxication, unspecified", "F15.13 Other stimulant abuse with withdrawal",
  "F15.14 Other stimulant abuse with stimulant-induced mood disorder",
  "F15.150 Other stimulant abuse with stimulant-induced psychotic disorder with delusions",
  "F15.151 Other stimulant abuse with stimulant-induced psychotic disorder with hallucinations",
  "F15.159 Other stimulant abuse with stimulant-induced psychotic disorder, unspecified",
  "F15.180 Other stimulant abuse with stimulant-induced anxiety disorder",
  "F15.181 Other stimulant abuse with stimulant-induced sexual dysfunction",
  "F15.182 Other stimulant abuse with stimulant-induced sleep disorder",
  "F15.188 Other stimulant abuse with other stimulant-induced disorder",
  "F15.19 Other stimulant abuse with unspecified stimulant-induced disorder",
  "F15.20 Other stimulant dependence, uncomplicated",
  "F15.220 Other stimulant dependence with intoxication, uncomplicated",
  "F15.221 Other stimulant dependence with intoxication delirium",
  "F15.222 Other stimulant dependence with intoxication with perceptual disturbance",
  "F15.229 Other stimulant dependence with intoxication, unspecified",
  "F15.23 Other stimulant dependence with withdrawal",
  "F15.24 Other stimulant dependence with stimulant-induced mood disorder",
  "F15.250 Other stimulant dependence with stimulant-induced psychotic disorder with delusions",
  "F15.251 Other stimulant dependence with stimulant-induced psychotic disorder with hallucinations",
  "F15.259 Other stimulant dependence with stimulant-induced psychotic disorder, unspecified",
  "F15.280 Other stimulant dependence with stimulant-induced anxiety disorder",
  "F15.281 Other stimulant dependence with stimulant-induced sexual dysfunction",
  "F15.282 Other stimulant dependence with stimulant-induced sleep disorder",
  "F15.288 Other stimulant dependence with other stimulant-induced disorder",
  "F15.29 Other stimulant dependence with unspecified stimulant-induced disorder",
  "F16.10 Hallucinogen abuse, uncomplicated", "F16.120 Hallucinogen abuse with intoxication, uncomplicated",
  "F16.121 Hallucinogen abuse with intoxication with delirium",
  "F16.122 Hallucinogen abuse with intoxication with perceptual disturbance",
  "F16.129 Hallucinogen abuse with intoxication, unspecified",
  "F16.14 Hallucinogen abuse with hallucinogen-induced mood disorder",
  "F16.150 Hallucinogen abuse with hallucinogen-induced psychotic disorder with delusions",
  "F16.151 Hallucinogen abuse with hallucinogen-induced psychotic disorder with hallucinations",
  "F16.159 Hallucinogen abuse with hallucinogen-induced psychotic disorder, unspecified",
  "F16.180 Hallucinogen abuse with hallucinogen-induced anxiety disorder",
  "F16.183 Hallucinogen abuse with hallucinogen persisting perception disorder (flashbacks)",
  "F16.188 Hallucinogen abuse with other hallucinogen-induced disorder",
  "F16.19 Hallucinogen abuse with unspecified hallucinogen-induced disorder",
  "F16.20 Hallucinogen dependence, uncomplicated",
  "F16.220 Hallucinogen dependence with intoxication, uncomplicated",
  "F16.221 Hallucinogen dependence with intoxication with delirium",
  "F16.229 Hallucinogen dependence with intoxication, unspecified",
  "F16.24 Hallucinogen dependence with hallucinogen-induced mood disorder",
  "F16.250 Hallucinogen dependence with hallucinogen-induced psychotic disorder with delusions",
  "F16.251 Hallucinogen dependence with hallucinogen-induced psychotic disorder with hallucinations",
  "F16.259 Hallucinogen dependence with hallucinogen-induced psychotic disorder, unspecified",
  "F16.280 Hallucinogen dependence with hallucinogen-induced anxiety disorder",
  "F16.283 Hallucinogen dependence with hallucinogen persisting perception disorder (flashbacks)",
  "F16.288 Hallucinogen dependence with other hallucinogen-induced disorder",
  "F16.29 Hallucinogen dependence with unspecified hallucinogen-induced disorder",
  "F18.10 Inhalant abuse, uncomplicated", "F18.120 Inhalant abuse with intoxication, uncomplicated",
  "F18.121 Inhalant abuse with intoxication delirium", "F18.129 Inhalant abuse with intoxication, unspecified",
  "F18.14 Inhalant abuse with inhalant-induced mood disorder",
  "F18.150 Inhalant abuse with inhalant-induced psychotic disorder with delusions",
  "F18.151 Inhalant abuse with inhalant-induced psychotic disorder with hallucinations",
  "F18.159 Inhalant abuse with inhalant-induced psychotic disorder, unspecified",
  "F18.17 Inhalant abuse with inhalant-induced dementia",
  "F18.180 Inhalant abuse with inhalant-induced anxiety disorder",
  "F18.188 Inhalant abuse with other inhalant-induced disorder",
  "F18.19 Inhalant abuse with unspecified inhalant-induced disorder", "F18.20 Inhalant dependence, uncomplicated",
  "F18.220 Inhalant dependence with intoxication, uncomplicated",
  "F18.221 Inhalant dependence with intoxication delirium",
  "F18.229 Inhalant dependence with intoxication, unspecified",
  "F18.24 Inhalant dependence with inhalant-induced mood disorder",
  "F18.250 Inhalant dependence with inhalant-induced psychotic disorder with delusions",
  "F18.251 Inhalant dependence with inhalant-induced psychotic disorder with hallucinations",
  "F18.259 Inhalant dependence with inhalant-induced psychotic disorder, unspecified",
  "F18.27 Inhalant dependence with inhalant-induced dementia",
  "F18.280 Inhalant dependence with inhalant-induced anxiety disorder",
  "F18.288 Inhalant dependence with other inhalant-induced disorder",
  "F18.29 Inhalant dependence with unspecified inhalant-induced disorder",
  "F19.10 Other psychoactive substance abuse, uncomplicated",
  "F19.120 Other psychoactive substance abuse with intoxication, uncomplicated",
  "F19.121 Other psychoactive substance abuse with intoxication delirium",
  "F19.122 Other psychoactive substance abuse with intoxication with perceptual disturbances",
  "F19.129 Other psychoactive substance abuse with intoxication, unspecified",
  "F19.14 Other psychoactive substance abuse with psychoactive substance-induced mood disorder",
  "F19.150 Other psychoactive substance abuse with psychoactive substance-induced psychotic disorder with delusions",
  "F19.151 Other psychoactive substance abuse with psychoactive substance-induced psychotic disorder with hallucinations",
  "F19.159 Other psychoactive substance abuse with psychoactive substance-induced psychotic disorder, unspecified",
  "F19.16 Other psychoactive substance abuse with psychoactive substance-induced persisting amnestic disorder",
  "F19.17 Other psychoactive substance abuse with psychoactive substance-induced persisting dementia",
  "F19.180 Other psychoactive substance abuse with psychoactive substance-induced anxiety disorder",
  "F19.181 Other psychoactive substance abuse with psychoactive substance-induced sexual dysfunction",
  "F19.182 Other psychoactive substance abuse with psychoactive substance-induced sleep disorder",
  "F19.188 Other psychoactive substance abuse with other psychoactive substance-induced disorder",
  "F19.19 Other psychoactive substance abuse with unspecified psychoactive substance-induced disorder",
  "F19.20 Other psychoactive substance dependence, uncomplicated",
  "F19.220 Other psychoactive substance dependence with intoxication, uncomplicated",
  "F19.221 Other psychoactive substance dependence with intoxication delirium",
  "F19.222 Other psychoactive substance dependence with intoxication with perceptual disturbance",
  "F19.229 Other psychoactive substance dependence with intoxication, unspecified",
  "F19.230 Other psychoactive substance dependence with withdrawal, uncomplicated",
  "F19.231 Other psychoactive substance dependence with withdrawal delirium",
  "F19.232 Other psychoactive substance dependence with withdrawal with perceptual disturbance",
  "F19.239 Other psychoactive substance dependence with withdrawal, unspecified",
  "F19.24 Other psychoactive substance dependence with psychoactive substance-induced mood disorder",
  "F19.250 Other psychoactive substance dependence with psychoactive substance-induced psychotic disorder with delusions",
  "F19.251 Other psychoactive substance dependence with psychoactive substance-induced psychotic disorder with hallucinations",
  "F19.259 Other psychoactive substance dependence with psychoactive substance-induced psychotic disorder, unspecified",
  "F19.26 Other psychoactive substance dependence with psychoactive substance-induced persisting amnestic disorder",
  "F19.27 Other psychoactive substance dependence with psychoactive substance-induced persisting dementia",
  "F19.280 Other psychoactive substance dependence with psychoactive substance-induced anxiety disorder",
  "F19.281 Other psychoactive substance dependence with psychoactive substance-induced sexual dysfunction",
  "F19.282 Other psychoactive substance dependence with psychoactive substance-induced sleep disorder",
  "F19.288 Other psychoactive substance dependence with other psychoactive substance-induced disorder",
  "F19.29 Other psychoactive substance dependence with unspecified psychoactive substance-induced disorder"
}

concept "Intentional self-harm": {
  "T14.91XA Suicide attempt, initial encounter", "T14.91XD Suicide attempt, subsequent encounter",
  "T14.91XS Suicide attempt, sequela", "T36.0X2A Poisoning by penicillins, intentional self-harm, initial encounter",
  "T36.0X2D Poisoning by penicillins, intentional self-harm, subsequent encounter",
  "T36.0X2S Poisoning by penicillins, intentional self-harm, sequela",
  "T36.1X2A Poisoning by cephalosporins and other beta-lactam antibiotics, intentional self-harm, initial encounter",
  "T36.1X2D Poisoning by cephalosporins and other beta-lactam antibiotics, intentional self-harm, subsequent encounter",
  "T36.1X2S Poisoning by cephalosporins and other beta-lactam antibiotics, intentional self-harm, sequela",
  "T36.2X2A Poisoning by chloramphenicol group, intentional self-harm, initial encounter",
  "T36.2X2D Poisoning by chloramphenicol group, intentional self-harm, subsequent encounter",
  "T36.2X2S Poisoning by chloramphenicol group, intentional self-harm, sequela",
  "T36.3X2A Poisoning by macrolides, intentional self-harm, initial encounter",
  "T36.3X2D Poisoning by macrolides, intentional self-harm, subsequent encounter",
  "T36.3X2S Poisoning by macrolides, intentional self-harm, sequela",
  "T36.4X2A Poisoning by tetracyclines, intentional self-harm, initial encounter",
  "T36.4X2D Poisoning by tetracyclines, intentional self-harm, subsequent encounter",
  "T36.4X2S Poisoning by tetracyclines, intentional self-harm, sequela",
  "T36.5X2A Poisoning by aminoglycosides, intentional self-harm, initial encounter",
  "T36.5X2D Poisoning by aminoglycosides, intentional self-harm, subsequent encounter",
  "T36.5X2S Poisoning by aminoglycosides, intentional self-harm, sequela",
  "T36.6X2A Poisoning by rifampicins, intentional self-harm, initial encounter",
  "T36.6X2D Poisoning by rifampicins, intentional self-harm, subsequent encounter",
  "T36.6X2S Poisoning by rifampicins, intentional self-harm, sequela",
  "T36.7X2A Poisoning by antifungal antibiotics, systemically used, intentional self-harm, initial encounter",
  "T36.7X2D Poisoning by antifungal antibiotics, systemically used, intentional self-harm, subsequent encounter",
  "T36.7X2S Poisoning by antifungal antibiotics, systemically used, intentional self-harm, sequela",
  "T36.8X2A Poisoning by other systemic antibiotics, intentional self-harm, initial encounter",
  "T36.8X2D Poisoning by other systemic antibiotics, intentional self-harm, subsequent encounter",
  "T36.8X2S Poisoning by other systemic antibiotics, intentional self-harm, sequela",
  "T36.92XA Poisoning by unspecified systemic antibiotic, intentional self-harm, initial encounter",
  "T36.92XD Poisoning by unspecified systemic antibiotic, intentional self-harm, subsequent encounter",
  "T36.92XS Poisoning by unspecified systemic antibiotic, intentional self-harm, sequela",
  "T37.0X2A Poisoning by sulfonamides, intentional self-harm, initial encounter",
  "T37.0X2D Poisoning by sulfonamides, intentional self-harm, subsequent encounter",
  "T37.0X2S Poisoning by sulfonamides, intentional self-harm, sequela",
  "T37.1X2A Poisoning by antimycobacterial drugs, intentional self-harm, initial encounter",
  "T37.1X2D Poisoning by antimycobacterial drugs, intentional self-harm, subsequent encounter",
  "T37.1X2S Poisoning by antimycobacterial drugs, intentional self-harm, sequela",
  "T37.2X2A Poisoning by antimalarials and drugs acting on other blood protozoa, intentional self-harm, initial encounter",
  "T37.2X2D Poisoning by antimalarials and drugs acting on other blood protozoa, intentional self-harm, subsequent encounter",
  "T37.2X2S Poisoning by antimalarials and drugs acting on other blood protozoa, intentional self-harm, sequela",
  "T37.3X2A Poisoning by other antiprotozoal drugs, intentional self-harm, initial encounter",
  "T37.3X2D Poisoning by other antiprotozoal drugs, intentional self-harm, subsequent encounter",
  "T37.3X2S Poisoning by other antiprotozoal drugs, intentional self-harm, sequela",
  "T37.4X2A Poisoning by anthelminthics, intentional self-harm, initial encounter",
  "T37.4X2D Poisoning by anthelminthics, intentional self-harm, subsequent encounter",
  "T37.4X2S Poisoning by anthelminthics, intentional self-harm, sequela",
  "T37.5X2A Poisoning by antiviral drugs, intentional self-harm, initial encounter",
  "T37.5X2D Poisoning by antiviral drugs, intentional self-harm, subsequent encounter",
  "T37.5X2S Poisoning by antiviral drugs, intentional self-harm, sequela",
  "T37.8X2A Poisoning by other specified systemic anti-infectives and antiparasitics, intentional self-harm, initial encounter",
  "T37.8X2D Poisoning by other specified systemic anti-infectives and antiparasitics, intentional self-harm, subsequent encounter",
  "T37.8X2S Poisoning by other specified systemic anti-infectives and antiparasitics, intentional self-harm, sequela",
  "T37.92XA Poisoning by unspecified systemic anti-infective and antiparasitics, intentional self-harm, initial encounter",
  "T37.92XD Poisoning by unspecified systemic anti-infective and antiparasitics, intentional self-harm, subsequent encounter",
  "T37.92XS Poisoning by unspecified systemic anti-infective and antiparasitics, intentional self-harm, sequela",
  "T38.0X2A Poisoning by glucocorticoids and synthetic analogues, intentional self-harm, initial encounter",
  "T38.0X2D Poisoning by glucocorticoids and synthetic analogues, intentional self-harm, subsequent encounter",
  "T38.0X2S Poisoning by glucocorticoids and synthetic analogues, intentional self-harm, sequela",
  "T38.1X2A Poisoning by thyroid hormones and substitutes, intentional self-harm, initial encounter",
  "T38.1X2D Poisoning by thyroid hormones and substitutes, intentional self-harm, subsequent encounter",
  "T38.1X2S Poisoning by thyroid hormones and substitutes, intentional self-harm, sequela",
  "T38.2X2A Poisoning by antithyroid drugs, intentional self-harm, initial encounter",
  "T38.2X2D Poisoning by antithyroid drugs, intentional self-harm, subsequent encounter",
  "T38.2X2S Poisoning by antithyroid drugs, intentional self-harm, sequela",
  "T38.3X2A Poisoning by insulin and oral hypoglycemic [antidiabetic] drugs, intentional self-harm, initial encounter",
  "T38.3X2D Poisoning by insulin and oral hypoglycemic [antidiabetic] drugs, intentional self-harm, subsequent encounter",
  "T38.3X2S Poisoning by insulin and oral hypoglycemic [antidiabetic] drugs, intentional self-harm, sequela",
  "T38.4X2A Poisoning by oral contraceptives, intentional self-harm, initial encounter",
  "T38.4X2D Poisoning by oral contraceptives, intentional self-harm, subsequent encounter",
  "T38.4X2S Poisoning by oral contraceptives, intentional self-harm, sequela",
  "T38.5X2A Poisoning by other estrogens and progestogens, intentional self-harm, initial encounter",
  "T38.5X2D Poisoning by other estrogens and progestogens, intentional self-harm, subsequent encounter",
  "T38.5X2S Poisoning by other estrogens and progestogens, intentional self-harm, sequela",
  "T38.6X2A Poisoning by antigonadotrophins, antiestrogens, antiandrogens, not elsewhere classified, intentional self-harm, initial encounter",
  "T38.6X2D Poisoning by antigonadotrophins, antiestrogens, antiandrogens, not elsewhere classified, intentional self-harm, subsequent encounter",
  "T38.6X2S Poisoning by antigonadotrophins, antiestrogens, antiandrogens, not elsewhere classified, intentional self-harm, sequela",
  "T38.7X2A Poisoning by androgens and anabolic congeners, intentional self-harm, initial encounter",
  "T38.7X2D Poisoning by androgens and anabolic congeners, intentional self-harm, subsequent encounter",
  "T38.7X2S Poisoning by androgens and anabolic congeners, intentional self-harm, sequela",
  "T38.802A Poisoning by unspecified hormones and synthetic substitutes, intentional self-harm, initial encounter",
  "T38.802D Poisoning by unspecified hormones and synthetic substitutes, intentional self-harm, subsequent encounter",
  "T38.802S Poisoning by unspecified hormones and synthetic substitutes, intentional self-harm, sequela",
  "T38.812A Poisoning by anterior pituitary [adenohypophyseal] hormones, intentional self-harm, initial encounter",
  "T38.812D Poisoning by anterior pituitary [adenohypophyseal] hormones, intentional self-harm, subsequent encounter",
  "T38.812S Poisoning by anterior pituitary [adenohypophyseal] hormones, intentional self-harm, sequela",
  "T38.892A Poisoning by other hormones and synthetic substitutes, intentional self-harm, initial encounter",
  "T38.892D Poisoning by other hormones and synthetic substitutes, intentional self-harm, subsequent encounter",
  "T38.892S Poisoning by other hormones and synthetic substitutes, intentional self-harm, sequela",
  "T38.902A Poisoning by unspecified hormone antagonists, intentional self-harm, initial encounter",
  "T38.902D Poisoning by unspecified hormone antagonists, intentional self-harm, subsequent encounter",
  "T38.902S Poisoning by unspecified hormone antagonists, intentional self-harm, sequela",
  "T38.992A Poisoning by other hormone antagonists, intentional self-harm, initial encounter",
  "T38.992D Poisoning by other hormone antagonists, intentional self-harm, subsequent encounter",
  "T38.992S Poisoning by other hormone antagonists, intentional self-harm, sequela",
  "T39.012A Poisoning by aspirin, intentional self-harm, initial encounter",
  "T39.012D Poisoning by aspirin, intentional self-harm, subsequent encounter",
  "T39.012S Poisoning by aspirin, intentional self-harm, sequela",
  "T39.092A Poisoning by salicylates, intentional self-harm, initial encounter",
  "T39.092D Poisoning by salicylates, intentional self-harm, subsequent encounter",
  "T39.092S Poisoning by salicylates, intentional self-harm, sequela",
  "T39.1X2A Poisoning by 4-Aminophenol derivatives, intentional self-harm, initial encounter",
  "T39.1X2D Poisoning by 4-Aminophenol derivatives, intentional self-harm, subsequent encounter",
  "T39.1X2S Poisoning by 4-Aminophenol derivatives, intentional self-harm, sequela",
  "T39.2X2A Poisoning by pyrazolone derivatives, intentional self-harm, initial encounter",
  "T39.2X2D Poisoning by pyrazolone derivatives, intentional self-harm, subsequent encounter",
  "T39.2X2S Poisoning by pyrazolone derivatives, intentional self-harm, sequela",
  "T39.312A Poisoning by propionic acid derivatives, intentional self-harm, initial encounter",
  "T39.312D Poisoning by propionic acid derivatives, intentional self-harm, subsequent encounter",
  "T39.312S Poisoning by propionic acid derivatives, intentional self-harm, sequela",
  "T39.392A Poisoning by other nonsteroidal anti-inflammatory drugs [NSAID], intentional self-harm, initial encounter",
  "T39.392D Poisoning by other nonsteroidal anti-inflammatory drugs [NSAID], intentional self-harm, subsequent encounter",
  "T39.392S Poisoning by other nonsteroidal anti-inflammatory drugs [NSAID], intentional self-harm, sequela",
  "T39.4X2A Poisoning by antirheumatics, not elsewhere classified, intentional self-harm, initial encounter",
  "T39.4X2D Poisoning by antirheumatics, not elsewhere classified, intentional self-harm, subsequent encounter",
  "T39.4X2S Poisoning by antirheumatics, not elsewhere classified, intentional self-harm, sequela",
  "T39.8X2A Poisoning by other nonopioid analgesics and antipyretics, not elsewhere classified, intentional self-harm, initial encounter",
  "T39.8X2D Poisoning by other nonopioid analgesics and antipyretics, not elsewhere classified, intentional self-harm, subsequent encounter",
  "T39.8X2S Poisoning by other nonopioid analgesics and antipyretics, not elsewhere classified, intentional self-harm, sequela",
  "T39.92XA Poisoning by unspecified nonopioid analgesic, antipyretic and antirheumatic, intentional self-harm, initial encounter",
  "T39.92XD Poisoning by unspecified nonopioid analgesic, antipyretic and antirheumatic, intentional self-harm, subsequent encounter",
  "T39.92XS Poisoning by unspecified nonopioid analgesic, antipyretic and antirheumatic, intentional self-harm, sequela",
  "T40.0X2A Poisoning by opium, intentional self-harm, initial encounter",
  "T40.0X2D Poisoning by opium, intentional self-harm, subsequent encounter",
  "T40.0X2S Poisoning by opium, intentional self-harm, sequela",
  "T40.1X2A Poisoning by heroin, intentional self-harm, initial encounter",
  "T40.1X2D Poisoning by heroin, intentional self-harm, subsequent encounter",
  "T40.1X2S Poisoning by heroin, intentional self-harm, sequela",
  "T40.2X2A Poisoning by other opioids, intentional self-harm, initial encounter",
  "T40.2X2D Poisoning by other opioids, intentional self-harm, subsequent encounter",
  "T40.2X2S Poisoning by other opioids, intentional self-harm, sequela",
  "T40.3X2A Poisoning by methadone, intentional self-harm, initial encounter",
  "T40.3X2D Poisoning by methadone, intentional self-harm, subsequent encounter",
  "T40.3X2S Poisoning by methadone, intentional self-harm, sequela",
  "T40.412A Poisoning by fentanyl or fentanyl analogs, intentional self-harm, initial encounter",
  "T40.412D Poisoning by fentanyl or fentanyl analogs, intentional self-harm, subsequent encounter",
  "T40.412S Poisoning by fentanyl or fentanyl analogs, intentional self-harm, sequela",
  "T40.422A Poisoning by tramadol, intentional self-harm, initial encounter",
  "T40.422D Poisoning by tramadol, intentional self-harm, subsequent encounter",
  "T40.422S Poisoning by tramadol, intentional self-harm, sequela",
  "T40.492A Poisoning by other synthetic narcotics, intentional self-harm, initial encounter",
  "T40.492D Poisoning by other synthetic narcotics, intentional self-harm, subsequent encounter",
  "T40.492S Poisoning by other synthetic narcotics, intentional self-harm, sequela",
  "T40.5X2A Poisoning by cocaine, intentional self-harm, initial encounter",
  "T40.5X2D Poisoning by cocaine, intentional self-harm, subsequent encounter",
  "T40.5X2S Poisoning by cocaine, intentional self-harm, sequela",
  "T40.602A Poisoning by unspecified narcotics, intentional self-harm, initial encounter",
  "T40.602D Poisoning by unspecified narcotics, intentional self-harm, subsequent encounter",
  "T40.602S Poisoning by unspecified narcotics, intentional self-harm, sequela",
  "T40.692A Poisoning by other narcotics, intentional self-harm, initial encounter",
  "T40.692D Poisoning by other narcotics, intentional self-harm, subsequent encounter",
  "T40.692S Poisoning by other narcotics, intentional self-harm, sequela",
  "T40.712A Poisoning by cannabis, intentional self-harm, initial encounter",
  "T40.712D Poisoning by cannabis, intentional self-harm, subsequent encounter",
  "T40.712S Poisoning by cannabis, intentional self-harm, sequela",
  "T40.722A Poisoning by synthetic cannabinoids, intentional self-harm, initial encounter",
  "T40.722D Poisoning by synthetic cannabinoids, intentional self-harm, subsequent encounter",
  "T40.722S Poisoning by synthetic cannabinoids, intentional self-harm, sequela",
  "T40.8X2A Poisoning by lysergide [LSD], intentional self-harm, initial encounter",
  "T40.8X2D Poisoning by lysergide [LSD], intentional self-harm, subsequent encounter",
  "T40.8X2S Poisoning by lysergide [LSD], intentional self-harm, sequela",
  "T40.902A Poisoning by unspecified psychodysleptics [hallucinogens], intentional self-harm, initial encounter",
  "T40.902D Poisoning by unspecified psychodysleptics [hallucinogens], intentional self-harm, subsequent encounter",
  "T40.902S Poisoning by unspecified psychodysleptics [hallucinogens], intentional self-harm, sequela",
  "T40.992A Poisoning by other psychodysleptics [hallucinogens], intentional self-harm, initial encounter",
  "T40.992D Poisoning by other psychodysleptics [hallucinogens], intentional self-harm, subsequent encounter",
  "T40.992S Poisoning by other psychodysleptics [hallucinogens], intentional self-harm, sequela",
  "T41.0X2A Poisoning by inhaled anesthetics, intentional self-harm, initial encounter",
  "T41.0X2D Poisoning by inhaled anesthetics, intentional self-harm, subsequent encounter",
  "T41.0X2S Poisoning by inhaled anesthetics, intentional self-harm, sequela",
  "T41.1X2A Poisoning by intravenous anesthetics, intentional self-harm, initial encounter",
  "T41.1X2D Poisoning by intravenous anesthetics, intentional self-harm, subsequent encounter",
  "T41.1X2S Poisoning by intravenous anesthetics, intentional self-harm, sequela",
  "T41.202A Poisoning by unspecified general anesthetics, intentional self-harm, initial encounter",
  "T41.202D Poisoning by unspecified general anesthetics, intentional self-harm, subsequent encounter",
  "T41.202S Poisoning by unspecified general anesthetics, intentional self-harm, sequela",
  "T41.292A Poisoning by other general anesthetics, intentional self-harm, initial encounter",
  "T41.292D Poisoning by other general anesthetics, intentional self-harm, subsequent encounter",
  "T41.292S Poisoning by other general anesthetics, intentional self-harm, sequela",
  "T41.3X2A Poisoning by local anesthetics, intentional self-harm, initial encounter",
  "T41.3X2D Poisoning by local anesthetics, intentional self-harm, subsequent encounter",
  "T41.3X2S Poisoning by local anesthetics, intentional self-harm, sequela",
  "T41.42XA Poisoning by unspecified anesthetic, intentional self-harm, initial encounter",
  "T41.42XD Poisoning by unspecified anesthetic, intentional self-harm, subsequent encounter",
  "T41.42XS Poisoning by unspecified anesthetic, intentional self-harm, sequela",
  "T41.5X2A Poisoning by therapeutic gases, intentional self-harm, initial encounter",
  "T41.5X2D Poisoning by therapeutic gases, intentional self-harm, subsequent encounter",
  "T41.5X2S Poisoning by therapeutic gases, intentional self-harm, sequela",
  "T42.0X2A Poisoning by hydantoin derivatives, intentional self-harm, initial encounter",
  "T42.0X2D Poisoning by hydantoin derivatives, intentional self-harm, subsequent encounter",
  "T42.0X2S Poisoning by hydantoin derivatives, intentional self-harm, sequela",
  "T42.1X2A Poisoning by iminostilbenes, intentional self-harm, initial encounter",
  "T42.1X2D Poisoning by iminostilbenes, intentional self-harm, subsequent encounter",
  "T42.1X2S Poisoning by iminostilbenes, intentional self-harm, sequela",
  "T42.2X2A Poisoning by succinimides and oxazolidinediones, intentional self-harm, initial encounter",
  "T42.2X2D Poisoning by succinimides and oxazolidinediones, intentional self-harm, subsequent encounter",
  "T42.2X2S Poisoning by succinimides and oxazolidinediones, intentional self-harm, sequela",
  "T42.3X2A Poisoning by barbiturates, intentional self-harm, initial encounter",
  "T42.3X2D Poisoning by barbiturates, intentional self-harm, subsequent encounter",
  "T42.3X2S Poisoning by barbiturates, intentional self-harm, sequela",
  "T42.4X2A Poisoning by benzodiazepines, intentional self-harm, initial encounter",
  "T42.4X2D Poisoning by benzodiazepines, intentional self-harm, subsequent encounter",
  "T42.4X2S Poisoning by benzodiazepines, intentional self-harm, sequela",
  "T42.5X2A Poisoning by mixed antiepileptics, intentional self-harm, initial encounter",
  "T42.5X2D Poisoning by mixed antiepileptics, intentional self-harm, subsequent encounter",
  "T42.5X2S Poisoning by mixed antiepileptics, intentional self-harm, sequela",
  "T42.6X2A Poisoning by other antiepileptic and sedative-hypnotic drugs, intentional self-harm, initial encounter",
  "T42.6X2D Poisoning by other antiepileptic and sedative-hypnotic drugs, intentional self-harm, subsequent encounter",
  "T42.6X2S Poisoning by other antiepileptic and sedative-hypnotic drugs, intentional self-harm, sequela",
  "T42.72XA Poisoning by unspecified antiepileptic and sedative-hypnotic drugs, intentional self-harm, initial encounter",
  "T42.72XD Poisoning by unspecified antiepileptic and sedative-hypnotic drugs, intentional self-harm, subsequent encounter",
  "T42.72XS Poisoning by unspecified antiepileptic and sedative-hypnotic drugs, intentional self-harm, sequela",
  "T42.8X2A Poisoning by antiparkinsonism drugs and other central muscle-tone depressants, intentional self-harm, initial encounter",
  "T42.8X2D Poisoning by antiparkinsonism drugs and other central muscle-tone depressants, intentional self-harm, subsequent encounter",
  "T42.8X2S Poisoning by antiparkinsonism drugs and other central muscle-tone depressants, intentional self-harm, sequela",
  "T43.012A Poisoning by tricyclic antidepressants, intentional self-harm, initial encounter",
  "T43.012D Poisoning by tricyclic antidepressants, intentional self-harm, subsequent encounter",
  "T43.012S Poisoning by tricyclic antidepressants, intentional self-harm, sequela",
  "T43.022A Poisoning by tetracyclic antidepressants, intentional self-harm, initial encounter",
  "T43.022D Poisoning by tetracyclic antidepressants, intentional self-harm, subsequent encounter",
  "T43.022S Poisoning by tetracyclic antidepressants, intentional self-harm, sequela",
  "T43.1X2A Poisoning by monoamine-oxidase-inhibitor antidepressants, intentional self-harm, initial encounter",
  "T43.1X2D Poisoning by monoamine-oxidase-inhibitor antidepressants, intentional self-harm, subsequent encounter",
  "T43.1X2S Poisoning by monoamine-oxidase-inhibitor antidepressants, intentional self-harm, sequela",
  "T43.202A Poisoning by unspecified antidepressants, intentional self-harm, initial encounter",
  "T43.202D Poisoning by unspecified antidepressants, intentional self-harm, subsequent encounter",
  "T43.202S Poisoning by unspecified antidepressants, intentional self-harm, sequela",
  "T43.212A Poisoning by selective serotonin and norepinephrine reuptake inhibitors, intentional self-harm, initial encounter",
  "T43.212D Poisoning by selective serotonin and norepinephrine reuptake inhibitors, intentional self-harm, subsequent encounter",
  "T43.212S Poisoning by selective serotonin and norepinephrine reuptake inhibitors, intentional self-harm, sequela",
  "T43.222A Poisoning by selective serotonin reuptake inhibitors, intentional self-harm, initial encounter",
  "T43.222D Poisoning by selective serotonin reuptake inhibitors, intentional self-harm, subsequent encounter",
  "T43.222S Poisoning by selective serotonin reuptake inhibitors, intentional self-harm, sequela",
  "T43.292A Poisoning by other antidepressants, intentional self-harm, initial encounter",
  "T43.292D Poisoning by other antidepressants, intentional self-harm, subsequent encounter",
  "T43.292S Poisoning by other antidepressants, intentional self-harm, sequela",
  "T43.3X2A Poisoning by phenothiazine antipsychotics and neuroleptics, intentional self-harm, initial encounter",
  "T43.3X2D Poisoning by phenothiazine antipsychotics and neuroleptics, intentional self-harm, subsequent encounter",
  "T43.3X2S Poisoning by phenothiazine antipsychotics and neuroleptics, intentional self-harm, sequela",
  "T43.4X2A Poisoning by butyrophenone and thiothixene neuroleptics, intentional self-harm, initial encounter",
  "T43.4X2D Poisoning by butyrophenone and thiothixene neuroleptics, intentional self-harm, subsequent encounter",
  "T43.4X2S Poisoning by butyrophenone and thiothixene neuroleptics, intentional self-harm, sequela",
  "T43.502A Poisoning by unspecified antipsychotics and neuroleptics, intentional self-harm, initial encounter",
  "T43.502D Poisoning by unspecified antipsychotics and neuroleptics, intentional self-harm, subsequent encounter",
  "T43.502S Poisoning by unspecified antipsychotics and neuroleptics, intentional self-harm, sequela",
  "T43.592A Poisoning by other antipsychotics and neuroleptics, intentional self-harm, initial encounter",
  "T43.592D Poisoning by other antipsychotics and neuroleptics, intentional self-harm, subsequent encounter",
  "T43.592S Poisoning by other antipsychotics and neuroleptics, intentional self-harm, sequela",
  "T43.602A Poisoning by unspecified psychostimulants, intentional self-harm, initial encounter",
  "T43.602D Poisoning by unspecified psychostimulants, intentional self-harm, subsequent encounter",
  "T43.602S Poisoning by unspecified psychostimulants, intentional self-harm, sequela",
  "T43.612A Poisoning by caffeine, intentional self-harm, initial encounter",
  "T43.612D Poisoning by caffeine, intentional self-harm, subsequent encounter",
  "T43.612S Poisoning by caffeine, intentional self-harm, sequela",
  "T43.622A Poisoning by amphetamines, intentional self-harm, initial encounter",
  "T43.622D Poisoning by amphetamines, intentional self-harm, subsequent encounter",
  "T43.622S Poisoning by amphetamines, intentional self-harm, sequela",
  "T43.632A Poisoning by methylphenidate, intentional self-harm, initial encounter",
  "T43.632D Poisoning by methylphenidate, intentional self-harm, subsequent encounter",
  "T43.632S Poisoning by methylphenidate, intentional self-harm, sequela",
  "T43.642A Poisoning by ecstasy, intentional self-harm, initial encounter",
  "T43.642D Poisoning by ecstasy, intentional self-harm, subsequent encounter",
  "T43.642S Poisoning by ecstasy, intentional self-harm, sequela",
  "T43.652A Poisoning by methamphetamines intentional self-harm, initial encounter",
  "T43.692A Poisoning by other psychostimulants, intentional self-harm, initial encounter",
  "T43.692D Poisoning by other psychostimulants, intentional self-harm, subsequent encounter",
  "T43.692S Poisoning by other psychostimulants, intentional self-harm, sequela",
  "T43.8X2A Poisoning by other psychotropic drugs, intentional self-harm, initial encounter",
  "T43.8X2D Poisoning by other psychotropic drugs, intentional self-harm, subsequent encounter",
  "T43.8X2S Poisoning by other psychotropic drugs, intentional self-harm, sequela",
  "T43.92XA Poisoning by unspecified psychotropic drug, intentional self-harm, initial encounter",
  "T43.92XD Poisoning by unspecified psychotropic drug, intentional self-harm, subsequent encounter",
  "T43.92XS Poisoning by unspecified psychotropic drug, intentional self-harm, sequela",
  "T44.0X2A Poisoning by anticholinesterase agents, intentional self-harm, initial encounter",
  "T44.0X2D Poisoning by anticholinesterase agents, intentional self-harm, subsequent encounter",
  "T44.0X2S Poisoning by anticholinesterase agents, intentional self-harm, sequela",
  "T44.1X2A Poisoning by other parasympathomimetics [cholinergics], intentional self-harm, initial encounter",
  "T44.1X2D Poisoning by other parasympathomimetics [cholinergics], intentional self-harm, subsequent encounter",
  "T44.1X2S Poisoning by other parasympathomimetics [cholinergics], intentional self-harm, sequela",
  "T44.2X2A Poisoning by ganglionic blocking drugs, intentional self-harm, initial encounter",
  "T44.2X2D Poisoning by ganglionic blocking drugs, intentional self-harm, subsequent encounter",
  "T44.2X2S Poisoning by ganglionic blocking drugs, intentional self-harm, sequela",
  "T44.3X2A Poisoning by other parasympatholytics [anticholinergics and antimuscarinics] and spasmolytics, intentional self-harm, initial encounter",
  "T44.3X2D Poisoning by other parasympatholytics [anticholinergics and antimuscarinics] and spasmolytics, intentional self-harm, subsequent encounter",
  "T44.3X2S Poisoning by other parasympatholytics [anticholinergics and antimuscarinics] and spasmolytics, intentional self-harm, sequela",
  "T44.4X2A Poisoning by predominantly alpha-adrenoreceptor agonists, intentional self-harm, initial encounter",
  "T44.4X2D Poisoning by predominantly alpha-adrenoreceptor agonists, intentional self-harm, subsequent encounter",
  "T44.4X2S Poisoning by predominantly alpha-adrenoreceptor agonists, intentional self-harm, sequela",
  "T44.5X2A Poisoning by predominantly beta-adrenoreceptor agonists, intentional self-harm, initial encounter",
  "T44.5X2D Poisoning by predominantly beta-adrenoreceptor agonists, intentional self-harm, subsequent encounter",
  "T44.5X2S Poisoning by predominantly beta-adrenoreceptor agonists, intentional self-harm, sequela",
  "T44.6X2A Poisoning by alpha-adrenoreceptor antagonists, intentional self-harm, initial encounter",
  "T44.6X2D Poisoning by alpha-adrenoreceptor antagonists, intentional self-harm, subsequent encounter",
  "T44.6X2S Poisoning by alpha-adrenoreceptor antagonists, intentional self-harm, sequela",
  "T44.7X2A Poisoning by beta-adrenoreceptor antagonists, intentional self-harm, initial encounter",
  "T44.7X2D Poisoning by beta-adrenoreceptor antagonists, intentional self-harm, subsequent encounter",
  "T44.7X2S Poisoning by beta-adrenoreceptor antagonists, intentional self-harm, sequela",
  "T44.8X2A Poisoning by centrally-acting and adrenergic-neuron-blocking agents, intentional self-harm, initial encounter",
  "T44.8X2D Poisoning by centrally-acting and adrenergic-neuron-blocking agents, intentional self-harm, subsequent encounter",
  "T44.8X2S Poisoning by centrally-acting and adrenergic-neuron-blocking agents, intentional self-harm, sequela",
  "T44.902A Poisoning by unspecified drugs primarily affecting the autonomic nervous system, intentional self-harm, initial encounter",
  "T44.902D Poisoning by unspecified drugs primarily affecting the autonomic nervous system, intentional self-harm, subsequent encounter",
  "T44.902S Poisoning by unspecified drugs primarily affecting the autonomic nervous system, intentional self-harm, sequela",
  "T44.992A Poisoning by other drug primarily affecting the autonomic nervous system, intentional self-harm, initial encounter",
  "T44.992D Poisoning by other drug primarily affecting the autonomic nervous system, intentional self-harm, subsequent encounter",
  "T44.992S Poisoning by other drug primarily affecting the autonomic nervous system, intentional self-harm, sequela",
  "T45.0X2A Poisoning by antiallergic and antiemetic drugs, intentional self-harm, initial encounter",
  "T45.0X2D Poisoning by antiallergic and antiemetic drugs, intentional self-harm, subsequent encounter",
  "T45.0X2S Poisoning by antiallergic and antiemetic drugs, intentional self-harm, sequela",
  "T45.1X2A Poisoning by antineoplastic and immunosuppressive drugs, intentional self-harm, initial encounter",
  "T45.1X2D Poisoning by antineoplastic and immunosuppressive drugs, intentional self-harm, subsequent encounter",
  "T45.1X2S Poisoning by antineoplastic and immunosuppressive drugs, intentional self-harm, sequela",
  "T45.2X2A Poisoning by vitamins, intentional self-harm, initial encounter",
  "T45.2X2D Poisoning by vitamins, intentional self-harm, subsequent encounter",
  "T45.2X2S Poisoning by vitamins, intentional self-harm, sequela",
  "T45.3X2A Poisoning by enzymes, intentional self-harm, initial encounter",
  "T45.3X2D Poisoning by enzymes, intentional self-harm, subsequent encounter",
  "T45.3X2S Poisoning by enzymes, intentional self-harm, sequela",
  "T45.4X2A Poisoning by iron and its compounds, intentional self-harm, initial encounter",
  "T45.4X2D Poisoning by iron and its compounds, intentional self-harm, subsequent encounter",
  "T45.4X2S Poisoning by iron and its compounds, intentional self-harm, sequela",
  "T45.512A Poisoning by anticoagulants, intentional self-harm, initial encounter",
  "T45.512D Poisoning by anticoagulants, intentional self-harm, subsequent encounter",
  "T45.512S Poisoning by anticoagulants, intentional self-harm, sequela",
  "T45.522A Poisoning by antithrombotic drugs, intentional self-harm, initial encounter",
  "T45.522D Poisoning by antithrombotic drugs, intentional self-harm, subsequent encounter",
  "T45.522S Poisoning by antithrombotic drugs, intentional self-harm, sequela",
  "T45.602A Poisoning by unspecified fibrinolysis-affecting drugs, intentional self-harm, initial encounter",
  "T45.602D Poisoning by unspecified fibrinolysis-affecting drugs, intentional self-harm, subsequent encounter",
  "T45.602S Poisoning by unspecified fibrinolysis-affecting drugs, intentional self-harm, sequela",
  "T45.612A Poisoning by thrombolytic drug, intentional self-harm, initial encounter",
  "T45.612D Poisoning by thrombolytic drug, intentional self-harm, subsequent encounter",
  "T45.612S Poisoning by thrombolytic drug, intentional self-harm, sequela",
  "T45.622A Poisoning by hemostatic drug, intentional self-harm, initial encounter",
  "T45.622D Poisoning by hemostatic drug, intentional self-harm, subsequent encounter",
  "T45.622S Poisoning by hemostatic drug, intentional self-harm, sequela",
  "T45.692A Poisoning by other fibrinolysis-affecting drugs, intentional self-harm, initial encounter",
  "T45.692D Poisoning by other fibrinolysis-affecting drugs, intentional self-harm, subsequent encounter",
  "T45.692S Poisoning by other fibrinolysis-affecting drugs, intentional self-harm, sequela",
  "T45.7X2A Poisoning by anticoagulant antagonists, vitamin K and other coagulants, intentional self-harm, initial encounter",
  "T45.7X2D Poisoning by anticoagulant antagonists, vitamin K and other coagulants, intentional self-harm, subsequent encounter",
  "T45.7X2S Poisoning by anticoagulant antagonists, vitamin K and other coagulants, intentional self-harm, sequela",
  "T45.8X2A Poisoning by other primarily systemic and hematological agents, intentional self-harm, initial encounter",
  "T45.8X2D Poisoning by other primarily systemic and hematological agents, intentional self-harm, subsequent encounter",
  "T45.8X2S Poisoning by other primarily systemic and hematological agents, intentional self-harm, sequela",
  "T45.92XA Poisoning by unspecified primarily systemic and hematological agent, intentional self-harm, initial encounter",
  "T45.92XD Poisoning by unspecified primarily systemic and hematological agent, intentional self-harm, subsequent encounter",
  "T45.92XS Poisoning by unspecified primarily systemic and hematological agent, intentional self-harm, sequela",
  "T45.AX2A Poisoning by immune checkpoint inhibitors and immunostimulant drugs, intentional self-harm, initial encounter",
  "T45.AX2D Poisoning by immune checkpoint inhibitors and immunostimulant drugs, intentional self-harm, subsequent encounter",
  "T45.AX2S Poisoning by immune checkpoint inhibitors and immunostimulant drugs, intentional self-harm, sequela",
  "T46.0X2A Poisoning by cardiac-stimulant glycosides and drugs of similar action, intentional self-harm, initial encounter",
  "T46.0X2D Poisoning by cardiac-stimulant glycosides and drugs of similar action, intentional self-harm, subsequent encounter",
  "T46.0X2S Poisoning by cardiac-stimulant glycosides and drugs of similar action, intentional self-harm, sequela",
  "T46.1X2A Poisoning by calcium-channel blockers, intentional self-harm, initial encounter",
  "T46.1X2D Poisoning by calcium-channel blockers, intentional self-harm, subsequent encounter",
  "T46.1X2S Poisoning by calcium-channel blockers, intentional self-harm, sequela",
  "T46.2X2A Poisoning by other antidysrhythmic drugs, intentional self-harm, initial encounter",
  "T46.2X2D Poisoning by other antidysrhythmic drugs, intentional self-harm, subsequent encounter",
  "T46.2X2S Poisoning by other antidysrhythmic drugs, intentional self-harm, sequela",
  "T46.3X2A Poisoning by coronary vasodilators, intentional self-harm, initial encounter",
  "T46.3X2D Poisoning by coronary vasodilators, intentional self-harm, subsequent encounter",
  "T46.3X2S Poisoning by coronary vasodilators, intentional self-harm, sequela",
  "T46.4X2A Poisoning by angiotensin-converting-enzyme inhibitors, intentional self-harm, initial encounter",
  "T46.4X2D Poisoning by angiotensin-converting-enzyme inhibitors, intentional self-harm, subsequent encounter",
  "T46.4X2S Poisoning by angiotensin-converting-enzyme inhibitors, intentional self-harm, sequela",
  "T46.5X2A Poisoning by other antihypertensive drugs, intentional self-harm, initial encounter",
  "T46.5X2D Poisoning by other antihypertensive drugs, intentional self-harm, subsequent encounter",
  "T46.5X2S Poisoning by other antihypertensive drugs, intentional self-harm, sequela",
  "T46.6X2A Poisoning by antihyperlipidemic and antiarteriosclerotic drugs, intentional self-harm, initial encounter",
  "T46.6X2D Poisoning by antihyperlipidemic and antiarteriosclerotic drugs, intentional self-harm, subsequent encounter",
  "T46.6X2S Poisoning by antihyperlipidemic and antiarteriosclerotic drugs, intentional self-harm, sequela",
  "T46.7X2A Poisoning by peripheral vasodilators, intentional self-harm, initial encounter",
  "T46.7X2D Poisoning by peripheral vasodilators, intentional self-harm, subsequent encounter",
  "T46.7X2S Poisoning by peripheral vasodilators, intentional self-harm, sequela",
  "T46.8X2A Poisoning by antivaricose drugs, including sclerosing agents, intentional self-harm, initial encounter",
  "T46.8X2D Poisoning by antivaricose drugs, including sclerosing agents, intentional self-harm, subsequent encounter",
  "T46.8X2S Poisoning by antivaricose drugs, including sclerosing agents, intentional self-harm, sequela",
  "T46.902A Poisoning by unspecified agents primarily affecting the cardiovascular system, intentional self-harm, initial encounter",
  "T46.902D Poisoning by unspecified agents primarily affecting the cardiovascular system, intentional self-harm, subsequent encounter",
  "T46.902S Poisoning by unspecified agents primarily affecting the cardiovascular system, intentional self-harm, sequela",
  "T46.992A Poisoning by other agents primarily affecting the cardiovascular system, intentional self-harm, initial encounter",
  "T46.992D Poisoning by other agents primarily affecting the cardiovascular system, intentional self-harm, subsequent encounter",
  "T46.992S Poisoning by other agents primarily affecting the cardiovascular system, intentional self-harm, sequela",
  "T47.0X2A Poisoning by histamine H2-receptor blockers, intentional self-harm, initial encounter",
  "T47.0X2D Poisoning by histamine H2-receptor blockers, intentional self-harm, subsequent encounter",
  "T47.0X2S Poisoning by histamine H2-receptor blockers, intentional self-harm, sequela",
  "T47.1X2A Poisoning by other antacids and anti-gastric-secretion drugs, intentional self-harm, initial encounter",
  "T47.1X2D Poisoning by other antacids and anti-gastric-secretion drugs, intentional self-harm, subsequent encounter",
  "T47.1X2S Poisoning by other antacids and anti-gastric-secretion drugs, intentional self-harm, sequela",
  "T47.2X2A Poisoning by stimulant laxatives, intentional self-harm, initial encounter",
  "T47.2X2D Poisoning by stimulant laxatives, intentional self-harm, subsequent encounter",
  "T47.2X2S Poisoning by stimulant laxatives, intentional self-harm, sequela",
  "T47.3X2A Poisoning by saline and osmotic laxatives, intentional self-harm, initial encounter",
  "T47.3X2D Poisoning by saline and osmotic laxatives, intentional self-harm, subsequent encounter",
  "T47.3X2S Poisoning by saline and osmotic laxatives, intentional self-harm, sequela",
  "T47.4X2A Poisoning by other laxatives, intentional self-harm, initial encounter",
  "T47.4X2D Poisoning by other laxatives, intentional self-harm, subsequent encounter",
  "T47.4X2S Poisoning by other laxatives, intentional self-harm, sequela",
  "T47.5X2A Poisoning by digestants, intentional self-harm, initial encounter",
  "T47.5X2D Poisoning by digestants, intentional self-harm, subsequent encounter",
  "T47.5X2S Poisoning by digestants, intentional self-harm, sequela",
  "T47.6X2A Poisoning by antidiarrheal drugs, intentional self-harm, initial encounter",
  "T47.6X2D Poisoning by antidiarrheal drugs, intentional self-harm, subsequent encounter",
  "T47.6X2S Poisoning by antidiarrheal drugs, intentional self-harm, sequela",
  "T47.7X2A Poisoning by emetics, intentional self-harm, initial encounter",
  "T47.7X2D Poisoning by emetics, intentional self-harm, subsequent encounter",
  "T47.7X2S Poisoning by emetics, intentional self-harm, sequela",
  "T47.8X2A Poisoning by other agents primarily affecting gastrointestinal system, intentional self-harm, initial encounter",
  "T47.8X2D Poisoning by other agents primarily affecting gastrointestinal system, intentional self-harm, subsequent encounter",
  "T47.8X2S Poisoning by other agents primarily affecting gastrointestinal system, intentional self-harm, sequela",
  "T47.92XA Poisoning by unspecified agents primarily affecting the gastrointestinal system, intentional self-harm, initial encounter",
  "T47.92XD Poisoning by unspecified agents primarily affecting the gastrointestinal system, intentional self-harm, subsequent encounter",
  "T47.92XS Poisoning by unspecified agents primarily affecting the gastrointestinal system, intentional self-harm, sequela",
  "T48.0X2A Poisoning by oxytocic drugs, intentional self-harm, initial encounter",
  "T48.0X2D Poisoning by oxytocic drugs, intentional self-harm, subsequent encounter",
  "T48.0X2S Poisoning by oxytocic drugs, intentional self-harm, sequela",
  "T48.1X2A Poisoning by skeletal muscle relaxants [neuromuscular blocking agents], intentional self-harm, initial encounter",
  "T48.1X2D Poisoning by skeletal muscle relaxants [neuromuscular blocking agents], intentional self-harm, subsequent encounter",
  "T48.1X2S Poisoning by skeletal muscle relaxants [neuromuscular blocking agents], intentional self-harm, sequela",
  "T48.202A Poisoning by unspecified drugs acting on muscles, intentional self-harm, initial encounter",
  "T48.202D Poisoning by unspecified drugs acting on muscles, intentional self-harm, subsequent encounter",
  "T48.202S Poisoning by unspecified drugs acting on muscles, intentional self-harm, sequela",
  "T48.292A Poisoning by other drugs acting on muscles, intentional self-harm, initial encounter",
  "T48.292D Poisoning by other drugs acting on muscles, intentional self-harm, subsequent encounter",
  "T48.292S Poisoning by other drugs acting on muscles, intentional self-harm, sequela",
  "T48.3X2A Poisoning by antitussives, intentional self-harm, initial encounter",
  "T48.3X2D Poisoning by antitussives, intentional self-harm, subsequent encounter",
  "T48.3X2S Poisoning by antitussives, intentional self-harm, sequela",
  "T48.4X2A Poisoning by expectorants, intentional self-harm, initial encounter",
  "T48.4X2D Poisoning by expectorants, intentional self-harm, subsequent encounter",
  "T48.4X2S Poisoning by expectorants, intentional self-harm, sequela",
  "T48.5X2A Poisoning by other anti-common-cold drugs, intentional self-harm, initial encounter",
  "T48.5X2D Poisoning by other anti-common-cold drugs, intentional self-harm, subsequent encounter",
  "T48.5X2S Poisoning by other anti-common-cold drugs, intentional self-harm, sequela",
  "T48.6X2A Poisoning by antiasthmatics, intentional self-harm, initial encounter",
  "T48.6X2D Poisoning by antiasthmatics, intentional self-harm, subsequent encounter",
  "T48.6X2S Poisoning by antiasthmatics, intentional self-harm, sequela",
  "T48.902A Poisoning by unspecified agents primarily acting on the respiratory system, intentional self-harm, initial encounter",
  "T48.902D Poisoning by unspecified agents primarily acting on the respiratory system, intentional self-harm, subsequent encounter",
  "T48.902S Poisoning by unspecified agents primarily acting on the respiratory system, intentional self-harm, sequela",
  "T48.992A Poisoning by other agents primarily acting on the respiratory system, intentional self-harm, initial encounter",
  "T48.992D Poisoning by other agents primarily acting on the respiratory system, intentional self-harm, subsequent encounter",
  "T48.992S Poisoning by other agents primarily acting on the respiratory system, intentional self-harm, sequela",
  "T49.0X2A Poisoning by local antifungal, anti-infective and anti-inflammatory drugs, intentional self-harm, initial encounter",
  "T49.0X2D Poisoning by local antifungal, anti-infective and anti-inflammatory drugs, intentional self-harm, subsequent encounter",
  "T49.0X2S Poisoning by local antifungal, anti-infective and anti-inflammatory drugs, intentional self-harm, sequela",
  "T49.1X2A Poisoning by antipruritics, intentional self-harm, initial encounter",
  "T49.1X2D Poisoning by antipruritics, intentional self-harm, subsequent encounter",
  "T49.1X2S Poisoning by antipruritics, intentional self-harm, sequela",
  "T49.2X2A Poisoning by local astringents and local detergents, intentional self-harm, initial encounter",
  "T49.2X2D Poisoning by local astringents and local detergents, intentional self-harm, subsequent encounter",
  "T49.2X2S Poisoning by local astringents and local detergents, intentional self-harm, sequela",
  "T49.3X2A Poisoning by emollients, demulcents and protectants, intentional self-harm, initial encounter",
  "T49.3X2D Poisoning by emollients, demulcents and protectants, intentional self-harm, subsequent encounter",
  "T49.3X2S Poisoning by emollients, demulcents and protectants, intentional self-harm, sequela",
  "T49.4X2A Poisoning by keratolytics, keratoplastics, and other hair treatment drugs and preparations, intentional self-harm, initial encounter",
  "T49.4X2D Poisoning by keratolytics, keratoplastics, and other hair treatment drugs and preparations, intentional self-harm, subsequent encounter",
  "T49.4X2S Poisoning by keratolytics, keratoplastics, and other hair treatment drugs and preparations, intentional self-harm, sequela",
  "T49.5X2A Poisoning by ophthalmological drugs and preparations, intentional self-harm, initial encounter",
  "T49.5X2D Poisoning by ophthalmological drugs and preparations, intentional self-harm, subsequent encounter",
  "T49.5X2S Poisoning by ophthalmological drugs and preparations, intentional self-harm, sequela",
  "T49.6X2A Poisoning by otorhinolaryngological drugs and preparations, intentional self-harm, initial encounter",
  "T49.6X2D Poisoning by otorhinolaryngological drugs and preparations, intentional self-harm, subsequent encounter",
  "T49.6X2S Poisoning by otorhinolaryngological drugs and preparations, intentional self-harm, sequela",
  "T49.7X2A Poisoning by dental drugs, topically applied, intentional self-harm, initial encounter",
  "T49.7X2D Poisoning by dental drugs, topically applied, intentional self-harm, subsequent encounter",
  "T49.7X2S Poisoning by dental drugs, topically applied, intentional self-harm, sequela",
  "T49.8X2A Poisoning by other topical agents, intentional self-harm, initial encounter",
  "T49.8X2D Poisoning by other topical agents, intentional self-harm, subsequent encounter",
  "T49.8X2S Poisoning by other topical agents, intentional self-harm, sequela",
  "T49.92XA Poisoning by unspecified topical agent, intentional self-harm, initial encounter",
  "T49.92XD Poisoning by unspecified topical agent, intentional self-harm, subsequent encounter",
  "T49.92XS Poisoning by unspecified topical agent, intentional self-harm, sequela",
  "T50.0X2A Poisoning by mineralocorticoids and their antagonists, intentional self-harm, initial encounter",
  "T50.0X2D Poisoning by mineralocorticoids and their antagonists, intentional self-harm, subsequent encounter",
  "T50.0X2S Poisoning by mineralocorticoids and their antagonists, intentional self-harm, sequela",
  "T50.1X2A Poisoning by loop [high-ceiling] diuretics, intentional self-harm, initial encounter",
  "T50.1X2D Poisoning by loop [high-ceiling] diuretics, intentional self-harm, subsequent encounter",
  "T50.1X2S Poisoning by loop [high-ceiling] diuretics, intentional self-harm, sequela",
  "T50.2X2A Poisoning by carbonic-anhydrase inhibitors, benzothiadiazides and other diuretics, intentional self-harm, initial encounter",
  "T50.2X2D Poisoning by carbonic-anhydrase inhibitors, benzothiadiazides and other diuretics, intentional self-harm, subsequent encounter",
  "T50.2X2S Poisoning by carbonic-anhydrase inhibitors, benzothiadiazides and other diuretics, intentional self-harm, sequela",
  "T50.3X2A Poisoning by electrolytic, caloric and water-balance agents, intentional self-harm, initial encounter",
  "T50.3X2D Poisoning by electrolytic, caloric and water-balance agents, intentional self-harm, subsequent encounter",
  "T50.3X2S Poisoning by electrolytic, caloric and water-balance agents, intentional self-harm, sequela",
  "T50.4X2A Poisoning by drugs affecting uric acid metabolism, intentional self-harm, initial encounter",
  "T50.4X2D Poisoning by drugs affecting uric acid metabolism, intentional self-harm, subsequent encounter",
  "T50.4X2S Poisoning by drugs affecting uric acid metabolism, intentional self-harm, sequela",
  "T50.5X2A Poisoning by appetite depressants, intentional self-harm, initial encounter",
  "T50.5X2D Poisoning by appetite depressants, intentional self-harm, subsequent encounter",
  "T50.5X2S Poisoning by appetite depressants, intentional self-harm, sequela",
  "T50.6X2A Poisoning by antidotes and chelating agents, intentional self-harm, initial encounter",
  "T50.6X2D Poisoning by antidotes and chelating agents, intentional self-harm, subsequent encounter",
  "T50.6X2S Poisoning by antidotes and chelating agents, intentional self-harm, sequela",
  "T50.7X2A Poisoning by analeptics and opioid receptor antagonists, intentional self-harm, initial encounter",
  "T50.7X2D Poisoning by analeptics and opioid receptor antagonists, intentional self-harm, subsequent encounter",
  "T50.7X2S Poisoning by analeptics and opioid receptor antagonists, intentional self-harm, sequela",
  "T50.8X2A Poisoning by diagnostic agents, intentional self-harm, initial encounter",
  "T50.8X2D Poisoning by diagnostic agents, intentional self-harm, subsequent encounter",
  "T50.8X2S Poisoning by diagnostic agents, intentional self-harm, sequela",
  "T50.902A Poisoning by unspecified drugs, medicaments and biological substances, intentional self-harm, initial encounter",
  "T50.902D Poisoning by unspecified drugs, medicaments and biological substances, intentional self-harm, subsequent encounter",
  "T50.902S Poisoning by unspecified drugs, medicaments and biological substances, intentional self-harm, sequela",
  "T50.912A Poisoning by multiple unspecified drugs, medicaments and biological substances, intentional self-harm, initial encounter",
  "T50.912D Poisoning by multiple unspecified drugs, medicaments and biological substances, intentional self-harm, subsequent encounter",
  "T50.912S Poisoning by multiple unspecified drugs, medicaments and biological substances, intentional self-harm, sequela",
  "T50.992A Poisoning by other drugs, medicaments and biological substances, intentional self-harm, initial encounter",
  "T50.992D Poisoning by other drugs, medicaments and biological substances, intentional self-harm, subsequent encounter",
  "T50.992S Poisoning by other drugs, medicaments and biological substances, intentional self-harm, sequela",
  "T50.A12A Poisoning by pertussis vaccine, including combinations with a pertussis component, intentional self-harm, initial encounter",
  "T50.A12D Poisoning by pertussis vaccine, including combinations with a pertussis component, intentional self-harm, subsequent encounter",
  "T50.A12S Poisoning by pertussis vaccine, including combinations with a pertussis component, intentional self-harm, sequela",
  "T50.A22A Poisoning by mixed bacterial vaccines without a pertussis component, intentional self-harm, initial encounter",
  "T50.A22D Poisoning by mixed bacterial vaccines without a pertussis component, intentional self-harm, subsequent encounter",
  "T50.A22S Poisoning by mixed bacterial vaccines without a pertussis component, intentional self-harm, sequela",
  "T50.A92A Poisoning by other bacterial vaccines, intentional self-harm, initial encounter",
  "T50.A92D Poisoning by other bacterial vaccines, intentional self-harm, subsequent encounter",
  "T50.A92S Poisoning by other bacterial vaccines, intentional self-harm, sequela",
  "T50.B12A Poisoning by smallpox vaccines, intentional self-harm, initial encounter",
  "T50.B12D Poisoning by smallpox vaccines, intentional self-harm, subsequent encounter",
  "T50.B12S Poisoning by smallpox vaccines, intentional self-harm, sequela",
  "T50.B92A Poisoning by other viral vaccines, intentional self-harm, initial encounter",
  "T50.B92D Poisoning by other viral vaccines, intentional self-harm, subsequent encounter",
  "T50.B92S Poisoning by other viral vaccines, intentional self-harm, sequela",
  "T50.Z12A Poisoning by immunoglobulin, intentional self-harm, initial encounter",
  "T50.Z12D Poisoning by immunoglobulin, intentional self-harm, subsequent encounter",
  "T50.Z12S Poisoning by immunoglobulin, intentional self-harm, sequela",
  "T50.Z92A Poisoning by other vaccines and biological substances, intentional self-harm, initial encounter",
  "T50.Z92D Poisoning by other vaccines and biological substances, intentional self-harm, subsequent encounter",
  "T50.Z92S Poisoning by other vaccines and biological substances, intentional self-harm, sequela",
  "T51.0X2A Toxic effect of ethanol, intentional self-harm, initial encounter",
  "T51.0X2D Toxic effect of ethanol, intentional self-harm, subsequent encounter",
  "T51.0X2S Toxic effect of ethanol, intentional self-harm, sequela",
  "T51.1X2A Toxic effect of methanol, intentional self-harm, initial encounter",
  "T51.1X2D Toxic effect of methanol, intentional self-harm, subsequent encounter",
  "T51.1X2S Toxic effect of methanol, intentional self-harm, sequela",
  "T51.2X2A Toxic effect of 2-Propanol, intentional self-harm, initial encounter",
  "T51.2X2D Toxic effect of 2-Propanol, intentional self-harm, subsequent encounter",
  "T51.2X2S Toxic effect of 2-Propanol, intentional self-harm, sequela",
  "T51.3X2A Toxic effect of fusel oil, intentional self-harm, initial encounter",
  "T51.3X2D Toxic effect of fusel oil, intentional self-harm, subsequent encounter",
  "T51.3X2S Toxic effect of fusel oil, intentional self-harm, sequela",
  "T51.8X2A Toxic effect of other alcohols, intentional self-harm, initial encounter",
  "T51.8X2D Toxic effect of other alcohols, intentional self-harm, subsequent encounter",
  "T51.8X2S Toxic effect of other alcohols, intentional self-harm, sequela",
  "T51.92XA Toxic effect of unspecified alcohol, intentional self-harm, initial encounter",
  "T51.92XD Toxic effect of unspecified alcohol, intentional self-harm, subsequent encounter",
  "T51.92XS Toxic effect of unspecified alcohol, intentional self-harm, sequela",
  "T52.0X2A Toxic effect of petroleum products, intentional self-harm, initial encounter",
  "T52.0X2D Toxic effect of petroleum products, intentional self-harm, subsequent encounter",
  "T52.0X2S Toxic effect of petroleum products, intentional self-harm, sequela",
  "T52.1X2A Toxic effect of benzene, intentional self-harm, initial encounter",
  "T52.1X2D Toxic effect of benzene, intentional self-harm, subsequent encounter",
  "T52.1X2S Toxic effect of benzene, intentional self-harm, sequela",
  "T52.2X2A Toxic effect of homologues of benzene, intentional self-harm, initial encounter",
  "T52.2X2D Toxic effect of homologues of benzene, intentional self-harm, subsequent encounter",
  "T52.2X2S Toxic effect of homologues of benzene, intentional self-harm, sequela",
  "T52.3X2A Toxic effect of glycols, intentional self-harm, initial encounter",
  "T52.3X2D Toxic effect of glycols, intentional self-harm, subsequent encounter",
  "T52.3X2S Toxic effect of glycols, intentional self-harm, sequela",
  "T52.4X2A Toxic effect of ketones, intentional self-harm, initial encounter",
  "T52.4X2D Toxic effect of ketones, intentional self-harm, subsequent encounter",
  "T52.4X2S Toxic effect of ketones, intentional self-harm, sequela",
  "T52.8X2A Toxic effect of other organic solvents, intentional self-harm, initial encounter",
  "T52.8X2D Toxic effect of other organic solvents, intentional self-harm, subsequent encounter",
  "T52.8X2S Toxic effect of other organic solvents, intentional self-harm, sequela",
  "T52.92XA Toxic effect of unspecified organic solvent, intentional self-harm, initial encounter",
  "T52.92XD Toxic effect of unspecified organic solvent, intentional self-harm, subsequent encounter",
  "T52.92XS Toxic effect of unspecified organic solvent, intentional self-harm, sequela",
  "T53.0X2A Toxic effect of carbon tetrachloride, intentional self-harm, initial encounter",
  "T53.0X2D Toxic effect of carbon tetrachloride, intentional self-harm, subsequent encounter",
  "T53.0X2S Toxic effect of carbon tetrachloride, intentional self-harm, sequela",
  "T53.1X2A Toxic effect of chloroform, intentional self-harm, initial encounter",
  "T53.1X2D Toxic effect of chloroform, intentional self-harm, subsequent encounter",
  "T53.1X2S Toxic effect of chloroform, intentional self-harm, sequela",
  "T53.2X2A Toxic effect of trichloroethylene, intentional self-harm, initial encounter",
  "T53.2X2D Toxic effect of trichloroethylene, intentional self-harm, subsequent encounter",
  "T53.2X2S Toxic effect of trichloroethylene, intentional self-harm, sequela",
  "T53.3X2A Toxic effect of tetrachloroethylene, intentional self-harm, initial encounter",
  "T53.3X2D Toxic effect of tetrachloroethylene, intentional self-harm, subsequent encounter",
  "T53.3X2S Toxic effect of tetrachloroethylene, intentional self-harm, sequela",
  "T53.4X2A Toxic effect of dichloromethane, intentional self-harm, initial encounter",
  "T53.4X2D Toxic effect of dichloromethane, intentional self-harm, subsequent encounter",
  "T53.4X2S Toxic effect of dichloromethane, intentional self-harm, sequela",
  "T53.5X2A Toxic effect of chlorofluorocarbons, intentional self-harm, initial encounter",
  "T53.5X2D Toxic effect of chlorofluorocarbons, intentional self-harm, subsequent encounter",
  "T53.5X2S Toxic effect of chlorofluorocarbons, intentional self-harm, sequela",
  "T53.6X2A Toxic effect of other halogen derivatives of aliphatic hydrocarbons, intentional self-harm, initial encounter",
  "T53.6X2D Toxic effect of other halogen derivatives of aliphatic hydrocarbons, intentional self-harm, subsequent encounter",
  "T53.6X2S Toxic effect of other halogen derivatives of aliphatic hydrocarbons, intentional self-harm, sequela",
  "T53.7X2A Toxic effect of other halogen derivatives of aromatic hydrocarbons, intentional self-harm, initial encounter",
  "T53.7X2D Toxic effect of other halogen derivatives of aromatic hydrocarbons, intentional self-harm, subsequent encounter",
  "T53.7X2S Toxic effect of other halogen derivatives of aromatic hydrocarbons, intentional self-harm, sequela",
  "T53.92XA Toxic effect of unspecified halogen derivatives of aliphatic and aromatic hydrocarbons, intentional self-harm, initial encounter",
  "T53.92XD Toxic effect of unspecified halogen derivatives of aliphatic and aromatic hydrocarbons, intentional self-harm, subsequent encounter",
  "T53.92XS Toxic effect of unspecified halogen derivatives of aliphatic and aromatic hydrocarbons, intentional self-harm, sequela",
  "T54.0X2A Toxic effect of phenol and phenol homologues, intentional self-harm, initial encounter",
  "T54.0X2D Toxic effect of phenol and phenol homologues, intentional self-harm, subsequent encounter",
  "T54.0X2S Toxic effect of phenol and phenol homologues, intentional self-harm, sequela",
  "T54.1X2A Toxic effect of other corrosive organic compounds, intentional self-harm, initial encounter",
  "T54.1X2D Toxic effect of other corrosive organic compounds, intentional self-harm, subsequent encounter",
  "T54.1X2S Toxic effect of other corrosive organic compounds, intentional self-harm, sequela",
  "T54.2X2A Toxic effect of corrosive acids and acid-like substances, intentional self-harm, initial encounter",
  "T54.2X2D Toxic effect of corrosive acids and acid-like substances, intentional self-harm, subsequent encounter",
  "T54.2X2S Toxic effect of corrosive acids and acid-like substances, intentional self-harm, sequela",
  "T54.3X2A Toxic effect of corrosive alkalis and alkali-like substances, intentional self-harm, initial encounter",
  "T54.3X2D Toxic effect of corrosive alkalis and alkali-like substances, intentional self-harm, subsequent encounter",
  "T54.3X2S Toxic effect of corrosive alkalis and alkali-like substances, intentional self-harm, sequela",
  "T54.92XA Toxic effect of unspecified corrosive substance, intentional self-harm, initial encounter",
  "T54.92XD Toxic effect of unspecified corrosive substance, intentional self-harm, subsequent encounter",
  "T54.92XS Toxic effect of unspecified corrosive substance, intentional self-harm, sequela",
  "T55.0X2A Toxic effect of soaps, intentional self-harm, initial encounter",
  "T55.0X2D Toxic effect of soaps, intentional self-harm, subsequent encounter",
  "T55.0X2S Toxic effect of soaps, intentional self-harm, sequela",
  "T55.1X2A Toxic effect of detergents, intentional self-harm, initial encounter",
  "T55.1X2D Toxic effect of detergents, intentional self-harm, subsequent encounter",
  "T55.1X2S Toxic effect of detergents, intentional self-harm, sequela",
  "T56.0X2A Toxic effect of lead and its compounds, intentional self-harm, initial encounter",
  "T56.0X2D Toxic effect of lead and its compounds, intentional self-harm, subsequent encounter",
  "T56.0X2S Toxic effect of lead and its compounds, intentional self-harm, sequela",
  "T56.1X2A Toxic effect of mercury and its compounds, intentional self-harm, initial encounter",
  "T56.1X2D Toxic effect of mercury and its compounds, intentional self-harm, subsequent encounter",
  "T56.1X2S Toxic effect of mercury and its compounds, intentional self-harm, sequela",
  "T56.2X2A Toxic effect of chromium and its compounds, intentional self-harm, initial encounter",
  "T56.2X2D Toxic effect of chromium and its compounds, intentional self-harm, subsequent encounter",
  "T56.2X2S Toxic effect of chromium and its compounds, intentional self-harm, sequela",
  "T56.3X2A Toxic effect of cadmium and its compounds, intentional self-harm, initial encounter",
  "T56.3X2D Toxic effect of cadmium and its compounds, intentional self-harm, subsequent encounter",
  "T56.3X2S Toxic effect of cadmium and its compounds, intentional self-harm, sequela",
  "T56.4X2A Toxic effect of copper and its compounds, intentional self-harm, initial encounter",
  "T56.4X2D Toxic effect of copper and its compounds, intentional self-harm, subsequent encounter",
  "T56.4X2S Toxic effect of copper and its compounds, intentional self-harm, sequela",
  "T56.5X2A Toxic effect of zinc and its compounds, intentional self-harm, initial encounter",
  "T56.5X2D Toxic effect of zinc and its compounds, intentional self-harm, subsequent encounter",
  "T56.5X2S Toxic effect of zinc and its compounds, intentional self-harm, sequela",
  "T56.6X2A Toxic effect of tin and its compounds, intentional self-harm, initial encounter",
  "T56.6X2D Toxic effect of tin and its compounds, intentional self-harm, subsequent encounter",
  "T56.6X2S Toxic effect of tin and its compounds, intentional self-harm, sequela",
  "T56.7X2A Toxic effect of beryllium and its compounds, intentional self-harm, initial encounter",
  "T56.7X2D Toxic effect of beryllium and its compounds, intentional self-harm, subsequent encounter",
  "T56.7X2S Toxic effect of beryllium and its compounds, intentional self-harm, sequela",
  "T56.812A Toxic effect of thallium, intentional self-harm, initial encounter",
  "T56.812D Toxic effect of thallium, intentional self-harm, subsequent encounter",
  "T56.812S Toxic effect of thallium, intentional self-harm, sequela",
  "T56.822A Toxic effect of gadolinium, intentional self-harm, initial encounter",
  "T56.822D Toxic effect of gadolinium, intentional self-harm, subsequent encounter",
  "T56.822S Toxic effect of gadolinium, intentional self-harm, sequela",
  "T56.892A Toxic effect of other metals, intentional self-harm, initial encounter",
  "T56.892D Toxic effect of other metals, intentional self-harm, subsequent encounter",
  "T56.892S Toxic effect of other metals, intentional self-harm, sequela",
  "T56.92XA Toxic effect of unspecified metal, intentional self-harm, initial encounter",
  "T56.92XD Toxic effect of unspecified metal, intentional self-harm, subsequent encounter",
  "T56.92XS Toxic effect of unspecified metal, intentional self-harm, sequela",
  "T57.0X2A Toxic effect of arsenic and its compounds, intentional self-harm, initial encounter",
  "T57.0X2D Toxic effect of arsenic and its compounds, intentional self-harm, subsequent encounter",
  "T57.0X2S Toxic effect of arsenic and its compounds, intentional self-harm, sequela",
  "T57.1X2A Toxic effect of phosphorus and its compounds, intentional self-harm, initial encounter",
  "T57.1X2D Toxic effect of phosphorus and its compounds, intentional self-harm, subsequent encounter",
  "T57.1X2S Toxic effect of phosphorus and its compounds, intentional self-harm, sequela",
  "T57.2X2A Toxic effect of manganese and its compounds, intentional self-harm, initial encounter",
  "T57.2X2D Toxic effect of manganese and its compounds, intentional self-harm, subsequent encounter",
  "T57.2X2S Toxic effect of manganese and its compounds, intentional self-harm, sequela",
  "T57.3X2A Toxic effect of hydrogen cyanide, intentional self-harm, initial encounter",
  "T57.3X2D Toxic effect of hydrogen cyanide, intentional self-harm, subsequent encounter",
  "T57.3X2S Toxic effect of hydrogen cyanide, intentional self-harm, sequela",
  "T57.8X2A Toxic effect of other specified inorganic substances, intentional self-harm, initial encounter",
  "T57.8X2D Toxic effect of other specified inorganic substances, intentional self-harm, subsequent encounter",
  "T57.8X2S Toxic effect of other specified inorganic substances, intentional self-harm, sequela",
  "T57.92XA Toxic effect of unspecified inorganic substance, intentional self-harm, initial encounter",
  "T57.92XD Toxic effect of unspecified inorganic substance, intentional self-harm, subsequent encounter",
  "T57.92XS Toxic effect of unspecified inorganic substance, intentional self-harm, sequela",
  "T58.02XA Toxic effect of carbon monoxide from motor vehicle exhaust, intentional self-harm, initial encounter",
  "T58.02XD Toxic effect of carbon monoxide from motor vehicle exhaust, intentional self-harm, subsequent encounter",
  "T58.02XS Toxic effect of carbon monoxide from motor vehicle exhaust, intentional self-harm, sequela",
  "T58.12XA Toxic effect of carbon monoxide from utility gas, intentional self-harm, initial encounter",
  "T58.12XD Toxic effect of carbon monoxide from utility gas, intentional self-harm, subsequent encounter",
  "T58.12XS Toxic effect of carbon monoxide from utility gas, intentional self-harm, sequela",
  "T58.2X2A Toxic effect of carbon monoxide from incomplete combustion of other domestic fuels, intentional self-harm, initial encounter",
  "T58.2X2D Toxic effect of carbon monoxide from incomplete combustion of other domestic fuels, intentional self-harm, subsequent encounter",
  "T58.2X2S Toxic effect of carbon monoxide from incomplete combustion of other domestic fuels, intentional self-harm, sequela",
  "T58.8X2A Toxic effect of carbon monoxide from other source, intentional self-harm, initial encounter",
  "T58.8X2D Toxic effect of carbon monoxide from other source, intentional self-harm, subsequent encounter",
  "T58.8X2S Toxic effect of carbon monoxide from other source, intentional self-harm, sequela",
  "T58.92XA Toxic effect of carbon monoxide from unspecified source, intentional self-harm, initial encounter",
  "T58.92XD Toxic effect of carbon monoxide from unspecified source, intentional self-harm, subsequent encounter",
  "T58.92XS Toxic effect of carbon monoxide from unspecified source, intentional self-harm, sequela",
  "T59.0X2A Toxic effect of nitrogen oxides, intentional self-harm, initial encounter",
  "T59.0X2D Toxic effect of nitrogen oxides, intentional self-harm, subsequent encounter",
  "T59.0X2S Toxic effect of nitrogen oxides, intentional self-harm, sequela",
  "T59.1X2A Toxic effect of sulfur dioxide, intentional self-harm, initial encounter",
  "T59.1X2D Toxic effect of sulfur dioxide, intentional self-harm, subsequent encounter",
  "T59.1X2S Toxic effect of sulfur dioxide, intentional self-harm, sequela",
  "T59.2X2A Toxic effect of formaldehyde, intentional self-harm, initial encounter",
  "T59.2X2D Toxic effect of formaldehyde, intentional self-harm, subsequent encounter",
  "T59.2X2S Toxic effect of formaldehyde, intentional self-harm, sequela",
  "T59.3X2A Toxic effect of lacrimogenic gas, intentional self-harm, initial encounter",
  "T59.3X2D Toxic effect of lacrimogenic gas, intentional self-harm, subsequent encounter",
  "T59.3X2S Toxic effect of lacrimogenic gas, intentional self-harm, sequela",
  "T59.4X2A Toxic effect of chlorine gas, intentional self-harm, initial encounter",
  "T59.4X2D Toxic effect of chlorine gas, intentional self-harm, subsequent encounter",
  "T59.4X2S Toxic effect of chlorine gas, intentional self-harm, sequela",
  "T59.5X2A Toxic effect of fluorine gas and hydrogen fluoride, intentional self-harm, initial encounter",
  "T59.5X2D Toxic effect of fluorine gas and hydrogen fluoride, intentional self-harm, subsequent encounter",
  "T59.5X2S Toxic effect of fluorine gas and hydrogen fluoride, intentional self-harm, sequela",
  "T59.6X2A Toxic effect of hydrogen sulfide, intentional self-harm, initial encounter",
  "T59.6X2D Toxic effect of hydrogen sulfide, intentional self-harm, subsequent encounter",
  "T59.6X2S Toxic effect of hydrogen sulfide, intentional self-harm, sequela",
  "T59.7X2A Toxic effect of carbon dioxide, intentional self-harm, initial encounter",
  "T59.7X2D Toxic effect of carbon dioxide, intentional self-harm, subsequent encounter",
  "T59.7X2S Toxic effect of carbon dioxide, intentional self-harm, sequela",
  "T59.812A Toxic effect of smoke, intentional self-harm, initial encounter",
  "T59.812D Toxic effect of smoke, intentional self-harm, subsequent encounter",
  "T59.812S Toxic effect of smoke, intentional self-harm, sequela",
  "T59.892A Toxic effect of other specified gases, fumes and vapors, intentional self-harm, initial encounter",
  "T59.892D Toxic effect of other specified gases, fumes and vapors, intentional self-harm, subsequent encounter",
  "T59.892S Toxic effect of other specified gases, fumes and vapors, intentional self-harm, sequela",
  "T59.92XA Toxic effect of unspecified gases, fumes and vapors, intentional self-harm, initial encounter",
  "T59.92XD Toxic effect of unspecified gases, fumes and vapors, intentional self-harm, subsequent encounter",
  "T59.92XS Toxic effect of unspecified gases, fumes and vapors, intentional self-harm, sequela",
  "T60.0X2A Toxic effect of organophosphate and carbamate insecticides, intentional self-harm, initial encounter",
  "T60.0X2D Toxic effect of organophosphate and carbamate insecticides, intentional self-harm, subsequent encounter",
  "T60.0X2S Toxic effect of organophosphate and carbamate insecticides, intentional self-harm, sequela",
  "T60.1X2A Toxic effect of halogenated insecticides, intentional self-harm, initial encounter",
  "T60.1X2D Toxic effect of halogenated insecticides, intentional self-harm, subsequent encounter",
  "T60.1X2S Toxic effect of halogenated insecticides, intentional self-harm, sequela",
  "T60.2X2A Toxic effect of other insecticides, intentional self-harm, initial encounter",
  "T60.2X2D Toxic effect of other insecticides, intentional self-harm, subsequent encounter",
  "T60.2X2S Toxic effect of other insecticides, intentional self-harm, sequela",
  "T60.3X2A Toxic effect of herbicides and fungicides, intentional self-harm, initial encounter",
  "T60.3X2D Toxic effect of herbicides and fungicides, intentional self-harm, subsequent encounter",
  "T60.3X2S Toxic effect of herbicides and fungicides, intentional self-harm, sequela",
  "T60.4X2A Toxic effect of rodenticides, intentional self-harm, initial encounter",
  "T60.4X2D Toxic effect of rodenticides, intentional self-harm, subsequent encounter",
  "T60.4X2S Toxic effect of rodenticides, intentional self-harm, sequela",
  "T60.8X2A Toxic effect of other pesticides, intentional self-harm, initial encounter",
  "T60.8X2D Toxic effect of other pesticides, intentional self-harm, subsequent encounter",
  "T60.8X2S Toxic effect of other pesticides, intentional self-harm, sequela",
  "T60.92XA Toxic effect of unspecified pesticide, intentional self-harm, initial encounter",
  "T60.92XD Toxic effect of unspecified pesticide, intentional self-harm, subsequent encounter",
  "T60.92XS Toxic effect of unspecified pesticide, intentional self-harm, sequela",
  "T61.02XA Ciguatera fish poisoning, intentional self-harm, initial encounter",
  "T61.02XD Ciguatera fish poisoning, intentional self-harm, subsequent encounter",
  "T61.02XS Ciguatera fish poisoning, intentional self-harm, sequela",
  "T61.12XA Scombroid fish poisoning, intentional self-harm, initial encounter",
  "T61.12XD Scombroid fish poisoning, intentional self-harm, subsequent encounter",
  "T61.12XS Scombroid fish poisoning, intentional self-harm, sequela",
  "T61.772A Other fish poisoning, intentional self-harm, initial encounter",
  "T61.772D Other fish poisoning, intentional self-harm, subsequent encounter",
  "T61.772S Other fish poisoning, intentional self-harm, sequela",
  "T61.782A Other shellfish poisoning, intentional self-harm, initial encounter",
  "T61.782D Other shellfish poisoning, intentional self-harm, subsequent encounter",
  "T61.782S Other shellfish poisoning, intentional self-harm, sequela",
  "T61.8X2A Toxic effect of other seafood, intentional self-harm, initial encounter",
  "T61.8X2D Toxic effect of other seafood, intentional self-harm, subsequent encounter",
  "T61.8X2S Toxic effect of other seafood, intentional self-harm, sequela",
  "T61.92XA Toxic effect of unspecified seafood, intentional self-harm, initial encounter",
  "T61.92XD Toxic effect of unspecified seafood, intentional self-harm, subsequent encounter",
  "T61.92XS Toxic effect of unspecified seafood, intentional self-harm, sequela",
  "T62.0X2A Toxic effect of ingested mushrooms, intentional self-harm, initial encounter",
  "T62.0X2D Toxic effect of ingested mushrooms, intentional self-harm, subsequent encounter",
  "T62.0X2S Toxic effect of ingested mushrooms, intentional self-harm, sequela",
  "T62.1X2A Toxic effect of ingested berries, intentional self-harm, initial encounter",
  "T62.1X2D Toxic effect of ingested berries, intentional self-harm, subsequent encounter",
  "T62.1X2S Toxic effect of ingested berries, intentional self-harm, sequela",
  "T62.2X2A Toxic effect of other ingested (parts of) plant(s), intentional self-harm, initial encounter",
  "T62.2X2D Toxic effect of other ingested (parts of) plant(s), intentional self-harm, subsequent encounter",
  "T62.2X2S Toxic effect of other ingested (parts of) plant(s), intentional self-harm, sequela",
  "T62.8X2A Toxic effect of other specified noxious substances eaten as food, intentional self-harm, initial encounter",
  "T62.8X2D Toxic effect of other specified noxious substances eaten as food, intentional self-harm, subsequent encounter",
  "T62.8X2S Toxic effect of other specified noxious substances eaten as food, intentional self-harm, sequela",
  "T62.92XA Toxic effect of unspecified noxious substance eaten as food, intentional self-harm, initial encounter",
  "T62.92XD Toxic effect of unspecified noxious substance eaten as food, intentional self-harm, subsequent encounter",
  "T62.92XS Toxic effect of unspecified noxious substance eaten as food, intentional self-harm, sequela",
  "T63.002A Toxic effect of unspecified snake venom, intentional self-harm, initial encounter",
  "T63.002D Toxic effect of unspecified snake venom, intentional self-harm, subsequent encounter",
  "T63.002S Toxic effect of unspecified snake venom, intentional self-harm, sequela",
  "T63.012A Toxic effect of rattlesnake venom, intentional self-harm, initial encounter",
  "T63.012D Toxic effect of rattlesnake venom, intentional self-harm, subsequent encounter",
  "T63.012S Toxic effect of rattlesnake venom, intentional self-harm, sequela",
  "T63.022A Toxic effect of coral snake venom, intentional self-harm, initial encounter",
  "T63.022D Toxic effect of coral snake venom, intentional self-harm, subsequent encounter",
  "T63.022S Toxic effect of coral snake venom, intentional self-harm, sequela",
  "T63.032A Toxic effect of taipan venom, intentional self-harm, initial encounter",
  "T63.032D Toxic effect of taipan venom, intentional self-harm, subsequent encounter",
  "T63.032S Toxic effect of taipan venom, intentional self-harm, sequela",
  "T63.042A Toxic effect of cobra venom, intentional self-harm, initial encounter",
  "T63.042D Toxic effect of cobra venom, intentional self-harm, subsequent encounter",
  "T63.042S Toxic effect of cobra venom, intentional self-harm, sequela",
  "T63.062A Toxic effect of venom of other North and South American snake, intentional self-harm, initial encounter",
  "T63.062D Toxic effect of venom of other North and South American snake, intentional self-harm, subsequent encounter",
  "T63.062S Toxic effect of venom of other North and South American snake, intentional self-harm, sequela",
  "T63.072A Toxic effect of venom of other Australian snake, intentional self-harm, initial encounter",
  "T63.072D Toxic effect of venom of other Australian snake, intentional self-harm, subsequent encounter",
  "T63.072S Toxic effect of venom of other Australian snake, intentional self-harm, sequela",
  "T63.082A Toxic effect of venom of other African and Asian snake, intentional self-harm, initial encounter",
  "T63.082D Toxic effect of venom of other African and Asian snake, intentional self-harm, subsequent encounter",
  "T63.082S Toxic effect of venom of other African and Asian snake, intentional self-harm, sequela",
  "T63.092A Toxic effect of venom of other snake, intentional self-harm, initial encounter",
  "T63.092D Toxic effect of venom of other snake, intentional self-harm, subsequent encounter",
  "T63.092S Toxic effect of venom of other snake, intentional self-harm, sequela",
  "T63.112A Toxic effect of venom of gila monster, intentional self-harm, initial encounter",
  "T63.112D Toxic effect of venom of gila monster, intentional self-harm, subsequent encounter",
  "T63.112S Toxic effect of venom of gila monster, intentional self-harm, sequela",
  "T63.122A Toxic effect of venom of other venomous lizard, intentional self-harm, initial encounter",
  "T63.122D Toxic effect of venom of other venomous lizard, intentional self-harm, subsequent encounter",
  "T63.122S Toxic effect of venom of other venomous lizard, intentional self-harm, sequela",
  "T63.192A Toxic effect of venom of other reptiles, intentional self-harm, initial encounter",
  "T63.192D Toxic effect of venom of other reptiles, intentional self-harm, subsequent encounter",
  "T63.192S Toxic effect of venom of other reptiles, intentional self-harm, sequela",
  "T63.2X2A Toxic effect of venom of scorpion, intentional self-harm, initial encounter",
  "T63.2X2D Toxic effect of venom of scorpion, intentional self-harm, subsequent encounter",
  "T63.2X2S Toxic effect of venom of scorpion, intentional self-harm, sequela",
  "T63.302A Toxic effect of unspecified spider venom, intentional self-harm, initial encounter",
  "T63.302D Toxic effect of unspecified spider venom, intentional self-harm, subsequent encounter",
  "T63.302S Toxic effect of unspecified spider venom, intentional self-harm, sequela",
  "T63.312A Toxic effect of venom of black widow spider, intentional self-harm, initial encounter",
  "T63.312D Toxic effect of venom of black widow spider, intentional self-harm, subsequent encounter",
  "T63.312S Toxic effect of venom of black widow spider, intentional self-harm, sequela",
  "T63.322A Toxic effect of venom of tarantula, intentional self-harm, initial encounter",
  "T63.322D Toxic effect of venom of tarantula, intentional self-harm, subsequent encounter",
  "T63.322S Toxic effect of venom of tarantula, intentional self-harm, sequela",
  "T63.332A Toxic effect of venom of brown recluse spider, intentional self-harm, initial encounter",
  "T63.332D Toxic effect of venom of brown recluse spider, intentional self-harm, subsequent encounter",
  "T63.332S Toxic effect of venom of brown recluse spider, intentional self-harm, sequela",
  "T63.392A Toxic effect of venom of other spider, intentional self-harm, initial encounter",
  "T63.392D Toxic effect of venom of other spider, intentional self-harm, subsequent encounter",
  "T63.392S Toxic effect of venom of other spider, intentional self-harm, sequela",
  "T63.412A Toxic effect of venom of centipedes and venomous millipedes, intentional self-harm, initial encounter",
  "T63.412D Toxic effect of venom of centipedes and venomous millipedes, intentional self-harm, subsequent encounter",
  "T63.412S Toxic effect of venom of centipedes and venomous millipedes, intentional self-harm, sequela",
  "T63.422A Toxic effect of venom of ants, intentional self-harm, initial encounter",
  "T63.422D Toxic effect of venom of ants, intentional self-harm, subsequent encounter",
  "T63.422S Toxic effect of venom of ants, intentional self-harm, sequela",
  "T63.432A Toxic effect of venom of caterpillars, intentional self-harm, initial encounter",
  "T63.432D Toxic effect of venom of caterpillars, intentional self-harm, subsequent encounter",
  "T63.432S Toxic effect of venom of caterpillars, intentional self-harm, sequela",
  "T63.442A Toxic effect of venom of bees, intentional self-harm, initial encounter",
  "T63.442D Toxic effect of venom of bees, intentional self-harm, subsequent encounter",
  "T63.442S Toxic effect of venom of bees, intentional self-harm, sequela",
  "T63.452A Toxic effect of venom of hornets, intentional self-harm, initial encounter",
  "T63.452D Toxic effect of venom of hornets, intentional self-harm, subsequent encounter",
  "T63.452S Toxic effect of venom of hornets, intentional self-harm, sequela",
  "T63.462A Toxic effect of venom of wasps, intentional self-harm, initial encounter",
  "T63.462D Toxic effect of venom of wasps, intentional self-harm, subsequent encounter",
  "T63.462S Toxic effect of venom of wasps, intentional self-harm, sequela",
  "T63.482A Toxic effect of venom of other arthropod, intentional self-harm, initial encounter",
  "T63.482D Toxic effect of venom of other arthropod, intentional self-harm, subsequent encounter",
  "T63.482S Toxic effect of venom of other arthropod, intentional self-harm, sequela",
  "T63.512A Toxic effect of contact with stingray, intentional self-harm, initial encounter",
  "T63.512D Toxic effect of contact with stingray, intentional self-harm, subsequent encounter",
  "T63.512S Toxic effect of contact with stingray, intentional self-harm, sequela",
  "T63.592A Toxic effect of contact with other venomous fish, intentional self-harm, initial encounter",
  "T63.592D Toxic effect of contact with other venomous fish, intentional self-harm, subsequent encounter",
  "T63.592S Toxic effect of contact with other venomous fish, intentional self-harm, sequela",
  "T63.612A Toxic effect of contact with Portugese Man-o-war, intentional self-harm, initial encounter",
  "T63.612D Toxic effect of contact with Portugese Man-o-war, intentional self-harm, subsequent encounter",
  "T63.612S Toxic effect of contact with Portugese Man-o-war, intentional self-harm, sequela",
  "T63.622A Toxic effect of contact with other jellyfish, intentional self-harm, initial encounter",
  "T63.622D Toxic effect of contact with other jellyfish, intentional self-harm, subsequent encounter",
  "T63.622S Toxic effect of contact with other jellyfish, intentional self-harm, sequela",
  "T63.632A Toxic effect of contact with sea anemone, intentional self-harm, initial encounter",
  "T63.632D Toxic effect of contact with sea anemone, intentional self-harm, subsequent encounter",
  "T63.632S Toxic effect of contact with sea anemone, intentional self-harm, sequela",
  "T63.692A Toxic effect of contact with other venomous marine animals, intentional self-harm, initial encounter",
  "T63.692D Toxic effect of contact with other venomous marine animals, intentional self-harm, subsequent encounter",
  "T63.692S Toxic effect of contact with other venomous marine animals, intentional self-harm, sequela",
  "T63.712A Toxic effect of contact with venomous marine plant, intentional self-harm, initial encounter",
  "T63.712D Toxic effect of contact with venomous marine plant, intentional self-harm, subsequent encounter",
  "T63.712S Toxic effect of contact with venomous marine plant, intentional self-harm, sequela",
  "T63.792A Toxic effect of contact with other venomous plant, intentional self-harm, initial encounter",
  "T63.792D Toxic effect of contact with other venomous plant, intentional self-harm, subsequent encounter",
  "T63.792S Toxic effect of contact with other venomous plant, intentional self-harm, sequela",
  "T63.812A Toxic effect of contact with venomous frog, intentional self-harm, initial encounter",
  "T63.812D Toxic effect of contact with venomous frog, intentional self-harm, subsequent encounter",
  "T63.812S Toxic effect of contact with venomous frog, intentional self-harm, sequela",
  "T63.822A Toxic effect of contact with venomous toad, intentional self-harm, initial encounter",
  "T63.822D Toxic effect of contact with venomous toad, intentional self-harm, subsequent encounter",
  "T63.822S Toxic effect of contact with venomous toad, intentional self-harm, sequela",
  "T63.832A Toxic effect of contact with other venomous amphibian, intentional self-harm, initial encounter",
  "T63.832D Toxic effect of contact with other venomous amphibian, intentional self-harm, subsequent encounter",
  "T63.832S Toxic effect of contact with other venomous amphibian, intentional self-harm, sequela",
  "T63.892A Toxic effect of contact with other venomous animals, intentional self-harm, initial encounter",
  "T63.892D Toxic effect of contact with other venomous animals, intentional self-harm, subsequent encounter",
  "T63.892S Toxic effect of contact with other venomous animals, intentional self-harm, sequela",
  "T63.92XA Toxic effect of contact with unspecified venomous animal, intentional self-harm, initial encounter",
  "T63.92XD Toxic effect of contact with unspecified venomous animal, intentional self-harm, subsequent encounter",
  "T63.92XS Toxic effect of contact with unspecified venomous animal, intentional self-harm, sequela",
  "T64.02XA Toxic effect of aflatoxin, intentional self-harm, initial encounter",
  "T64.02XD Toxic effect of aflatoxin, intentional self-harm, subsequent encounter",
  "T64.02XS Toxic effect of aflatoxin, intentional self-harm, sequela",
  "T64.82XA Toxic effect of other mycotoxin food contaminants, intentional self-harm, initial encounter",
  "T64.82XD Toxic effect of other mycotoxin food contaminants, intentional self-harm, subsequent encounter",
  "T64.82XS Toxic effect of other mycotoxin food contaminants, intentional self-harm, sequela",
  "T65.0X2A Toxic effect of cyanides, intentional self-harm, initial encounter",
  "T65.0X2D Toxic effect of cyanides, intentional self-harm, subsequent encounter",
  "T65.0X2S Toxic effect of cyanides, intentional self-harm, sequela",
  "T65.1X2A Toxic effect of strychnine and its salts, intentional self-harm, initial encounter",
  "T65.1X2D Toxic effect of strychnine and its salts, intentional self-harm, subsequent encounter",
  "T65.1X2S Toxic effect of strychnine and its salts, intentional self-harm, sequela",
  "T65.212A Toxic effect of chewing tobacco, intentional self-harm, initial encounter",
  "T65.212D Toxic effect of chewing tobacco, intentional self-harm, subsequent encounter",
  "T65.212S Toxic effect of chewing tobacco, intentional self-harm, sequela",
  "T65.222A Toxic effect of tobacco cigarettes, intentional self-harm, initial encounter",
  "T65.222D Toxic effect of tobacco cigarettes, intentional self-harm, subsequent encounter",
  "T65.222S Toxic effect of tobacco cigarettes, intentional self-harm, sequela",
  "T65.292A Toxic effect of other tobacco and nicotine, intentional self-harm, initial encounter",
  "T65.292D Toxic effect of other tobacco and nicotine, intentional self-harm, subsequent encounter",
  "T65.292S Toxic effect of other tobacco and nicotine, intentional self-harm, sequela",
  "T65.3X2A Toxic effect of nitroderivatives and aminoderivatives of benzene and its homologues, intentional self-harm, initial encounter",
  "T65.3X2D Toxic effect of nitroderivatives and aminoderivatives of benzene and its homologues, intentional self-harm, subsequent encounter",
  "T65.3X2S Toxic effect of nitroderivatives and aminoderivatives of benzene and its homologues, intentional self-harm, sequela",
  "T65.4X2A Toxic effect of carbon disulfide, intentional self-harm, initial encounter",
  "T65.4X2D Toxic effect of carbon disulfide, intentional self-harm, subsequent encounter",
  "T65.4X2S Toxic effect of carbon disulfide, intentional self-harm, sequela",
  "T65.5X2A Toxic effect of nitroglycerin and other nitric acids and esters, intentional self-harm, initial encounter",
  "T65.5X2D Toxic effect of nitroglycerin and other nitric acids and esters, intentional self-harm, subsequent encounter",
  "T65.5X2S Toxic effect of nitroglycerin and other nitric acids and esters, intentional self-harm, sequela",
  "T65.6X2A Toxic effect of paints and dyes, not elsewhere classified, intentional self-harm, initial encounter",
  "T65.6X2D Toxic effect of paints and dyes, not elsewhere classified, intentional self-harm, subsequent encounter",
  "T65.6X2S Toxic effect of paints and dyes, not elsewhere classified, intentional self-harm, sequela",
  "T65.812A Toxic effect of latex, intentional self-harm, initial encounter",
  "T65.812D Toxic effect of latex, intentional self-harm, subsequent encounter",
  "T65.812S Toxic effect of latex, intentional self-harm, sequela",
  "T65.822A Toxic effect of harmful algae and algae toxins, intentional self-harm, initial encounter",
  "T65.822D Toxic effect of harmful algae and algae toxins, intentional self-harm, subsequent encounter",
  "T65.822S Toxic effect of harmful algae and algae toxins, intentional self-harm, sequela",
  "T65.832A Toxic effect of fiberglass, intentional self-harm, initial encounter",
  "T65.832D Toxic effect of fiberglass, intentional self-harm, subsequent encounter",
  "T65.832S Toxic effect of fiberglass, intentional self-harm, sequela",
  "T65.892A Toxic effect of other specified substances, intentional self-harm, initial encounter",
  "T65.892D Toxic effect of other specified substances, intentional self-harm, subsequent encounter",
  "T65.892S Toxic effect of other specified substances, intentional self-harm, sequela",
  "T65.92XA Toxic effect of unspecified substance, intentional self-harm, initial encounter",
  "T65.92XD Toxic effect of unspecified substance, intentional self-harm, subsequent encounter",
  "T65.92XS Toxic effect of unspecified substance, intentional self-harm, sequela",
  "T71.112A Asphyxiation due to smothering under pillow, intentional self-harm, initial encounter",
  "T71.112D Asphyxiation due to smothering under pillow, intentional self-harm, subsequent encounter",
  "T71.112S Asphyxiation due to smothering under pillow, intentional self-harm, sequela",
  "T71.122A Asphyxiation due to plastic bag, intentional self-harm, initial encounter",
  "T71.122D Asphyxiation due to plastic bag, intentional self-harm, subsequent encounter",
  "T71.122S Asphyxiation due to plastic bag, intentional self-harm, sequela",
  "T71.132A Asphyxiation due to being trapped in bed linens, intentional self-harm, initial encounter",
  "T71.132D Asphyxiation due to being trapped in bed linens, intentional self-harm, subsequent encounter",
  "T71.132S Asphyxiation due to being trapped in bed linens, intentional self-harm, sequela",
  "T71.152A Asphyxiation due to smothering in furniture, intentional self-harm, initial encounter",
  "T71.152D Asphyxiation due to smothering in furniture, intentional self-harm, subsequent encounter",
  "T71.152S Asphyxiation due to smothering in furniture, intentional self-harm, sequela",
  "T71.162A Asphyxiation due to hanging, intentional self-harm, initial encounter",
  "T71.162D Asphyxiation due to hanging, intentional self-harm, subsequent encounter",
  "T71.162S Asphyxiation due to hanging, intentional self-harm, sequela",
  "T71.192A Asphyxiation due to mechanical threat to breathing due to other causes, intentional self-harm, initial encounter",
  "T71.192D Asphyxiation due to mechanical threat to breathing due to other causes, intentional self-harm, subsequent encounter",
  "T71.192S Asphyxiation due to mechanical threat to breathing due to other causes, intentional self-harm, sequela",
  "T71.222A Asphyxiation due to being trapped in a car trunk, intentional self-harm, initial encounter",
  "T71.222D Asphyxiation due to being trapped in a car trunk, intentional self-harm, subsequent encounter",
  "T71.222S Asphyxiation due to being trapped in a car trunk, intentional self-harm, sequela",
  "T71.232A Asphyxiation due to being trapped in a (discarded) refrigerator, intentional self-harm, initial encounter",
  "T71.232D Asphyxiation due to being trapped in a (discarded) refrigerator, intentional self-harm, subsequent encounter",
  "T71.232S Asphyxiation due to being trapped in a (discarded) refrigerator, intentional self-harm, sequela"
}

// The names below follow the columns of the "Numerator Codes" tab.

concept "Visit CPT in any setting": {
  "CPT 90832", "CPT 90833", "CPT 90834", "CPT 90836", "CPT 90837", "CPT 90838", "CPT 90839", "CPT 90840",
  "CPT 90867", "CPT 90868", "CPT 90869", "CPT 98960", "CPT 98961", "CPT 98962", "CPT 98966", "CPT 98967",
  "CPT 98968", "CPT 99202", "CPT 99203", "CPT 99204", "CPT 99205", "CPT 99211", "CPT 99212", "CPT 99213",
  "CPT 99214", "CPT 99215", "CPT 99242", "CPT 99243", "CPT 99244", "CPT 99245", "CPT 99341", "CPT 99342",
  "CPT 99344", "CPT 99345", "CPT 99347", "CPT 99348", "CPT 99349", "CPT 99350", "CPT 99366", "CPT 99383",
  "CPT 99384", "CPT 99385", "CPT 99386", "CPT 99387", "CPT 99391", "CPT 99392", "CPT 99393", "CPT 99394",
  "CPT 99395", "CPT 99396", "CPT 99397", "CPT 99401", "CPT 99402", "CPT 99403", "CPT 99404", "CPT 99408",
  "CPT 99409", "CPT 99411", "CPT 99412", "CPT 99441", "CPT 99442", "CPT 99443", "CPT 99487", "CPT 99490",
  "CPT 99492", "CPT 99493", "CPT 99495", "CPT 99496", "CPT 99510"
}

concept "Visit HCPCS in any setting": {
  "HCPCS G0155", "HCPCS G0177", "HCPCS G0396", "HCPCS G0397", "HCPCS G0409", "HCPCS G0410", "HCPCS G0411",
  "HCPCS G0443", "HCPCS G0463", "HCPCS G0466", "HCPCS G0467", "HCPCS G0469", "HCPCS G0470", "HCPCS G0511",
  "HCPCS G0512", "HCPCS H0001", "HCPCS H0002", "HCPCS H0004", "HCPCS H0005", "HCPCS H0007", "HCPCS H0016",
  "HCPCS H0022", "HCPCS H0031", "HCPCS H0034", "HCPCS H0035", "HCPCS H0036", "HCPCS H0037", "HCPCS H0039",
  "HCPCS H0040", "HCPCS H0046", "HCPCS H0047", "HCPCS H0050", "HCPCS H2000", "HCPCS H2001", "HCPCS H2010",
  "HCPCS H2011", "HCPCS H2012", "HCPCS H2013", "HCPCS H2014", "HCPCS H2015", "HCPCS H2016", "HCPCS H2017",
  "HCPCS H2018", "HCPCS H2019", "HCPCS H2020", "HCPCS H2036", "HCPCS S0201", "HCPCS S0220", "HCPCS S0221",
  "HCPCS S9475", "HCPCS S9480", "HCPCS S9484", "HCPCS S9485", "HCPCS T1006", "HCPCS T1007", "HCPCS T1012",
  "HCPCS T1015", "HCPCS T1040", "HCPCS T1041", "HCPCS G0155 (CARIN)", "HCPCS G0177 (CARIN)", "HCPCS G0396 (CARIN)",
  "HCPCS G0397 (CARIN)", "HCPCS G0409 (CARIN)", "HCPCS G0410 (CARIN)", "HCPCS G0411 (CARIN)", "HCPCS G0443 (CARIN)",
  "HCPCS G0463 (CARIN)", "HCPCS G0466 (CARIN)", "HCPCS G0467 (CARIN)", "HCPCS G0469 (CARIN)", "HCPCS G0470 (CARIN)",
  "HCPCS G0511 (CARIN)", "HCPCS G0512 (CARIN)", "HCPCS H0001 (CARIN)", "HCPCS H0002 (CARIN)", "HCPCS H0004 (CARIN)",
  "HCPCS H0005 (CARIN)", "HCPCS H0007 (CARIN)", "HCPCS H0016 (CARIN)", "HCPCS H0022 (CARIN)", "HCPCS H0031 (CARIN)",
  "HCPCS H0034 (CARIN)", "HCPCS H0035 (CARIN)", "HCPCS H0036 (CARIN)", "HCPCS H0037 (CARIN)", "HCPCS H0039 (CARIN)",
  "HCPCS H0040 (CARIN)", "HCPCS H0046 (CARIN)", "HCPCS H0047 (CARIN)", "HCPCS H0050 (CARIN)", "HCPCS H2000 (CARIN)",
  "HCPCS H2001 (CARIN)", "HCPCS H2010 (CARIN)", "HCPCS H2011 (CARIN)", "HCPCS H2012 (CARIN)", "HCPCS H2013 (CARIN)",
  "HCPCS H2014 (CARIN)", "HCPCS H2015 (CARIN)", "HCPCS H2016 (CARIN)", "HCPCS H2017 (CARIN)", "HCPCS H2018 (CARIN)",
  "HCPCS H2019 (CARIN)", "HCPCS H2020 (CARIN)", "HCPCS H2036 (CARIN)", "HCPCS S0201 (CARIN)", "HCPCS S0220 (CARIN)",
  "HCPCS S0221 (CARIN)", "HCPCS S9475 (CARIN)", "HCPCS S9480 (CARIN)", "HCPCS S9484 (CARIN)", "HCPCS S9485 (CARIN)",
  "HCPCS T1006 (CARIN)", "HCPCS T1007 (CARIN)", "HCPCS T1012 (CARIN)", "HCPCS T1015 (CARIN)", "HCPCS T1040 (CARIN)",
  "HCPCS T1041 (CARIN)"
}

concept "Visit CPT for place of service list 1": {
  "CPT 90791", "CPT 90792", "CPT 90845", "CPT 90847", "CPT 90849", "CPT 90853", "CPT 90863", "CPT 90870",
  "CPT 90875", "CPT 90876", "CPT 99381", "CPT 99382", "CPT 99383", "CPT 99384", "CPT 99385", "CPT 99386", "CPT 99387"
}

concept "Place of service list 1": {
  "Place of service 02", "Place of service 03", "Place of service 05", "Place of service 07", "Place of service 09",
  "Place of service 10", "Place of service 11", "Place of service 12", "Place of service 13", "Place of service 14",
  "Place of service 15", "Place of service 16", "Place of service 17", "Place of service 18", "Place of service 19",
  "Place of service 20", "Place of service 22", "Place of service 24", "Place of service 33", "Place of service 49",
  "Place of service 50", "Place of service 52", "Place of service 53", "Place of service 71", "Place of service 72"
}

concept "Visit CPT for place of service list 2": {
  "CPT 90791", "CPT 90792", "CPT 90832", "CPT 90833", "CPT 90834", "CPT 90836", "CPT 90837", "CPT 90838",
  "CPT 90839", "CPT 90840", "CPT 90845", "CPT 90847", "CPT 90849", "CPT 90853", "CPT 90875", "CPT 90876"
}

concept "Place of service list 2": {
  "Place of service 02", "Place of service 03", "Place of service 05", "Place of service 07", "Place of service 09",
  "Place of service 10", "Place of service 11", "Place of service 12", "Place of service 13", "Place of service 14",
  "Place of service 15", "Place of service 16", "Place of service 17", "Place of service 18", "Place of service 19",
  "Place of service 20", "Place of service 22", "Place of service 33", "Place of service 49", "Place of service 50",
  "Place of service 52", "Place of service 53", "Place of service 57", "Place of service 71", "Place of service 72"
}

concept "Visit CPT for place of service list 3": {
  "CPT 99221", "CPT 99222", "CPT 99223", "CPT 99231", "CPT 99232", "CPT 99233", "CPT 99238", "CPT 99239",
  "CPT 99252", "CPT 99253", "CPT 99254", "CPT 99255"
}

concept "Place of service list 3": {
  "Place of service 02", "Place of service 52", "Place of service 53"
}

concept "Visit CPT for outpatient facility bills": {
  "CPT 90791", "CPT 90792", "CPT 90845", "CPT 90847", "CPT 90849", "CPT 90853", "CPT 90863", "CPT 90870",
  "CPT 90875", "CPT 90876", "CPT 99221", "CPT 99222", "CPT 99223", "CPT 99231", "CPT 99232", "CPT 99233",
  "CPT 99238", "CPT 99239", "CPT 99252", "CPT 99253", "CPT 99254", "CPT 99255", "CPT 99381", "CPT 99382",
  "CPT 99383", "CPT 99384", "CPT 99385", "CPT 99386", "CPT 99387"
}

concept "Visit revenue": {
  "Revenue code 0510", "Revenue code 0513", "Revenue code 0515", "Revenue code 0516", "Revenue code 0517",
  "Revenue code 0519", "Revenue code 0520", "Revenue code 0521", "Revenue code 0522", "Revenue code 0523",
  "Revenue code 0526", "Revenue code 0527", "Revenue code 0528", "Revenue code 0529", "Revenue code 0900",
  "Revenue code 0901", "Revenue code 0902", "Revenue code 0903", "Revenue code 0904", "Revenue code 0905",
  "Revenue code 0906", "Revenue code 0907", "Revenue code 0911", "Revenue code 0912", "Revenue code 0913",
  "Revenue code 0914", "Revenue code 0915", "Revenue code 0916", "Revenue code 0917", "Revenue code 0919",
  "Revenue code 0944", "Revenue code 0945", "Revenue code 0982", "Revenue code 0983"
}

concept "Emergency CPT": {
  "CPT 99281", "CPT 99282", "CPT 99283", "CPT 99284", "CPT 99285"
}

concept "Emergency revenue": {
  "Revenue code 0450", "Revenue code 0451", "Revenue code 0452", "Revenue code 0456", "Revenue code 0459",
  "Revenue code 0981"
}

concept "Room and board revenue": {
  "Revenue code 0100", "Revenue code 0101", "Revenue code 0110", "Revenue code 0111", "Revenue code 0112",
  "Revenue code 0113", "Revenue code 0114", "Revenue code 0116", "Revenue code 0117", "Revenue code 0118",
  "Revenue code 0119", "Revenue code 0120", "Revenue code 0121", "Revenue code 0122", "Revenue code 0123",
  "Revenue code 0124", "Revenue code 0126", "Revenue code 0127", "Revenue code 0128", "Revenue code 0129",
  "Revenue code 0130", "Revenue code 0131", "Revenue code 0132", "Revenue code 0133", "Revenue code 0134",
  "Revenue code 0136", "Revenue code 0137", "Revenue code 0138", "Revenue code 0139", "Revenue code 0140",
  "Revenue code 0141", "Revenue code 0142", "Revenue code 0143", "Revenue code 0144", "Revenue code 0146",
  "Revenue code 0147", "Revenue code 0148", "Revenue code 0149", "Revenue code 0150", "Revenue code 0151",
  "Revenue code 0152", "Revenue code 0153", "Revenue code 0154", "Revenue code 0156", "Revenue code 0157",
  "Revenue code 0158", "Revenue code 0159", "Revenue code 0160", "Revenue code 0164", "Revenue code 0167",
  "Revenue code 0169", "Revenue code 0170", "Revenue code 0171", "Revenue code 0172", "Revenue code 0173",
  "Revenue code 0174", "Revenue code 0179", "Revenue code 0190", "Revenue code 0191", "Revenue code 0192",
  "Revenue code 0193", "Revenue code 0194", "Revenue code 0199", "Revenue code 0200", "Revenue code 0201",
  "Revenue code 0202", "Revenue code 0203", "Revenue code 0204", "Revenue code 0206", "Revenue code 0207",
  "Revenue code 0208", "Revenue code 0209", "Revenue code 0210", "Revenue code 0211", "Revenue code 0212",
  "Revenue code 0213", "Revenue code 0214", "Revenue code 0219", "Revenue code 1000", "Revenue code 1001",
  "Revenue code 1002"
}

concept "Hospice CPT": {
  "CPT 99377", "CPT 99378"
}

concept "Hospice HCPCS": {
  "HCPCS G0182", "HCPCS G9473", "HCPCS G9474", "HCPCS G9475", "HCPCS G9476", "HCPCS G9477", "HCPCS G9478",
  "HCPCS G9479", "HCPCS Q5003", "HCPCS Q5004", "HCPCS Q5005", "HCPCS Q5006", "HCPCS Q5007", "HCPCS Q5008",
  "HCPCS Q5010", "HCPCS S9126", "HCPCS T2042", "HCPCS T2043", "HCPCS T2044", "HCPCS T2045", "HCPCS T2046",
  "HCPCS G0182 (CARIN)", "HCPCS G9473 (CARIN)", "HCPCS G9474 (CARIN)", "HCPCS G9475 (CARIN)", "HCPCS G9476 (CARIN)",
  "HCPCS G9477 (CARIN)", "HCPCS G9478 (CARIN)", "HCPCS G9479 (CARIN)", "HCPCS Q5003 (CARIN)", "HCPCS Q5004 (CARIN)",
  "HCPCS Q5005 (CARIN)", "HCPCS Q5006 (CARIN)", "HCPCS Q5007 (CARIN)", "HCPCS Q5008 (CARIN)", "HCPCS Q5010 (CARIN)",
  "HCPCS S9126 (CARIN)", "HCPCS T2042 (CARIN)", "HCPCS T2043 (CARIN)", "HCPCS T2044 (CARIN)", "HCPCS T2045 (CARIN)",
  "HCPCS T2046 (CARIN)"
}

concept "Hospice revenue": {
  "Revenue code 0115", "Revenue code 0125", "Revenue code 0135", "Revenue code 0145", "Revenue code 0155",
  "Revenue code 0235", "Revenue code 0650", "Revenue code 0651", "Revenue code 0652", "Revenue code 0655",
  "Revenue code 0656", "Revenue code 0657", "Revenue code 0658", "Revenue code 0659"
}

parameter "Measurement Period" Interval<DateTime>

context Patient

// ---- Populations. Each one is a list of discharges, one claim for each. ----

define "Initial Population":
  "Inpatient Claims" Stay
    where "Is Inpatient Psychiatric Facility"(Stay)
      and "Discharge Date"(Stay) in day of "Performance Period"
      and "Has Qualifying Diagnosis"("Principal Diagnosis"(Stay))
      and "Was Discharged Alive"(Stay)
      and "Age On"("Discharge Date"(Stay)) >= 6
      and difference in days between "Admission Date"(Stay) and "Discharge Date"(Stay) < 180
      and "Had Fee-For-Service Medicare"(Stay)

define "Denominator":
  "Initial Population"

define "Denominator Exclusions":
  "Initial Population" Stay
    where "Was Admitted Or Transferred"(Stay)
      or "Left Against Medical Advice"(Stay)
      or "Died During Follow-Up"(Stay)
      or "Used Hospice"

define "Numerator Within 7 Days":
  "Initial Population" Stay
    where "Had Follow-Up Within"(Stay, 7)

define "Numerator Within 30 Days":
  "Initial Population" Stay
    where "Had Follow-Up Within"(Stay, 30)

define "Performance Period":
  Interval[date from start of "Measurement Period", date from end of "Measurement Period"]

// ---- The discharge ----

// 20 is died. 30 is still a patient, so that claim is not a discharge.
define function "Was Discharged Alive"(stay FHIR.ExplanationOfBenefit):
  exists "Discharge Status Codes"(stay)
    and not exists (("Discharge Status Codes"(stay)) Status where Status in { '20', '30' })

define function "Age On"(onDate Date):
  CalculateAgeInYearsAt(Patient.birthDate.value, onDate)

// The month of discharge and the month after it.
define function "Enrollment Months"(stay FHIR.ExplanationOfBenefit):
  Interval[
    Date(year from "Discharge Date"(stay), month from "Discharge Date"(stay), 1),
    Date(year from "Discharge Date"(stay), month from "Discharge Date"(stay), 1) + 2 months - 1 day
  ]

define function "Had Fee-For-Service Medicare"(stay FHIR.ExplanationOfBenefit):
  "Enrolled Throughout"('Part A', "Enrollment Months"(stay))
    and "Enrolled Throughout"('Part B', "Enrollment Months"(stay))
    and not "In A Health Plan"("Enrollment Months"(stay))

define function "Has Qualifying Diagnosis"(diagnosis FHIR.CodeableConcept):
  diagnosis ~ "Mental illness"
    or diagnosis ~ "Substance use disorder"
    or diagnosis ~ "Intentional self-harm"

// ---- Exclusions ----

// Day 0 is the day of discharge.
define function "Is Within Days After Discharge"(onDate Date, stay FHIR.ExplanationOfBenefit, maxDays Integer):
  difference in days between "Discharge Date"(stay) and onDate between 0 and maxDays

define function "Was Admitted Or Transferred"(stay FHIR.ExplanationOfBenefit):
  exists (
    "Active Claims" Next
      where Next.id != stay.id
        and exists (Next.item Line where Line.revenue ~ "Room and board revenue")
        and "Is Within Days After Discharge"("Admission Date"(Next), stay, 30)
  )

define function "Left Against Medical Advice"(stay FHIR.ExplanationOfBenefit):
  exists (("Discharge Status Codes"(stay)) Status where Status = '07')

define function "Died During Follow-Up"(stay FHIR.ExplanationOfBenefit):
  "Is Within Days After Discharge"(date from (Patient.deceased as FHIR.dateTime).value, stay, 30)

// A claim with an end and no start is taken to have begun earlier. A claim with neither is left out,
// because nothing shows that it falls in the period, and an interval with two null ends would cover all time.
define "Claims In The Performance Period":
  "Active Claims" Claim
    where ( Claim.billablePeriod."start".value is not null
        or Claim.billablePeriod."end".value is not null )
      and Interval[date from Claim.billablePeriod."start".value,
        Coalesce(date from Claim.billablePeriod."end".value, date from Claim.billablePeriod."start".value)]
        overlaps "Performance Period"
    return all Claim

define "Used Hospice":
  exists (
    "Claims In The Performance Period" Claim
      where "Bill Type"(Claim) in "Hospice Bill Types"
        or exists (
          Claim.item Line
            where Line.productOrService ~ "Hospice CPT"
              or Line.productOrService ~ "Hospice HCPCS"
              or Line.revenue ~ "Hospice revenue"
        )
  )

// ---- Follow-up visits ----

define "Follow-Up Claims":
  "Outpatient And Professional Claims" Claim
    where exists (
        Claim.diagnosis Diagnosis
          where "Has Qualifying Diagnosis"(Diagnosis.diagnosis as FHIR.CodeableConcept)
      )
      and not "Is Emergency"(Claim)
    return all Claim

define function "Had Follow-Up Within"(stay FHIR.ExplanationOfBenefit, maxDays Integer):
  exists (
    "Follow-Up Claims" Claim
      where exists (
        Claim.item Line
          where "Is Outpatient Visit"(Claim, Line)
            and "Is Within Days After Discharge"("Line Date"(Claim, Line), stay, maxDays)
      )
  )

// One emergency room code anywhere removes the whole claim.
define function "Is Emergency"(claim FHIR.ExplanationOfBenefit):
  exists (
    claim.item Line
      where Line.productOrService ~ "Emergency CPT"
        or Line.revenue ~ "Emergency revenue"
        or "Place Of Service"(Line) ~ "Place of service 23"
  )

define function "Is Outpatient Visit"(claim FHIR.ExplanationOfBenefit, line FHIR.ExplanationOfBenefit.Item):
  line.productOrService ~ "Visit CPT in any setting"
    or line.productOrService ~ "Visit HCPCS in any setting"
    or ( claim.type ~ "Professional claim" and "Is Visit At Listed Place"(line) )
    or ( claim.type ~ "Institutional claim"
      and ( line.revenue ~ "Visit revenue"
        or ( line.productOrService ~ "Visit CPT for outpatient facility bills" and "Is Outpatient Facility Bill"(claim) ) ) )

define function "Is Visit At Listed Place"(line FHIR.ExplanationOfBenefit.Item):
  ( line.productOrService ~ "Visit CPT for place of service list 1" and "Place Of Service"(line) ~ "Place of service list 1" )
    or ( line.productOrService ~ "Visit CPT for place of service list 2" and "Place Of Service"(line) ~ "Place of service list 2" )
    or ( line.productOrService ~ "Visit CPT for place of service list 3" and "Place Of Service"(line) ~ "Place of service list 3" )

define function "Place Of Service"(line FHIR.ExplanationOfBenefit.Item):
  line.location as FHIR.CodeableConcept

// The second character of a type of bill is the kind of facility and the third is the kind of service.
define function "Is Outpatient Facility Bill"(claim FHIR.ExplanationOfBenefit):
  ( Substring("Bill Type"(claim), 1, 1) in { '1', '2', '3', '4', '6', '9' }
      and Substring("Bill Type"(claim), 2, 1) in { '2', '3' } )
    or Substring("Bill Type"(claim), 1, 1) in { '7', '8' }

define function "Bill Type"(claim FHIR.ExplanationOfBenefit):
  First(
    flatten (
      claim.supportingInfo Info
        where Info.category ~ "Type of bill"
        return Info.code.coding Coding
          where Coding.system.value = 'https://www.nubc.org/CodeSystem/TypeOfBill'
          return Coding.code.value
    )
  )

// The "Hospice Codes" tab of the CMS codebook, type of bill rows.
define "Hospice Bill Types":
  {
    '0810', '0811', '0812', '0813', '0814', '0815', '0817', '0818', '0819', '081A', '081B', '081C', '081D',
    '081E', '081F', '081G', '081H', '081I', '081J', '081K', '081M', '081O', '081X', '081Y', '081Z', '0820',
    '0821', '0822', '0823', '0824', '0825', '0827', '0828', '0829', '082A', '082B', '082C', '082D', '082E',
    '082F', '082G', '082H', '082I', '082J', '082K', '082M', '082O', '082X', '082Y', '082Z'
  }

// ---- Reading a claim ----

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

define "Outpatient And Professional Claims":
  "Active Claims" Claim
    where Claim.type ~ "Professional claim"
      or ( Claim.type ~ "Institutional claim" and Claim.subType ~ "Outpatient claim" )
    return all Claim

// CMS names a psychiatric hospital by the last four digits of its certification number,
// and a psychiatric unit by the letter in the third place.
define function "Is Inpatient Psychiatric Facility"(claim FHIR.ExplanationOfBenefit):
  exists (
    ("Certification Numbers"(claim)) Number
      where Length(Number) = 6
        and ( ( Substring(Number, 2) >= '4000' and Substring(Number, 2) <= '4499' )
          or Substring(Number, 2, 1) in { 'S', 'M' } )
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

define function "Principal Diagnosis"(claim FHIR.ExplanationOfBenefit):
  First(
    claim.diagnosis Diagnosis
      where exists (Diagnosis.type Type where Type ~ "Principal diagnosis")
      return Diagnosis.diagnosis as FHIR.CodeableConcept
  )

define function "Discharge Status Codes"(claim FHIR.ExplanationOfBenefit):
  flatten (
    claim.supportingInfo Info
      where Info.category ~ "Discharge status"
      return Info.code.coding Coding
        where Coding.system.value = 'https://www.nubc.org/CodeSystem/PatDischargeStatus'
        return Coding.code.value
  )

define function "Admission Period"(claim FHIR.ExplanationOfBenefit):
  FHIRHelpers.ToInterval(
    First(claim.supportingInfo Info where Info.category ~ "Admission period").timing as FHIR.Period
  )

define function "Admission Date"(claim FHIR.ExplanationOfBenefit):
  date from Coalesce(start of "Admission Period"(claim), claim.billablePeriod.start.value)

define function "Discharge Date"(claim FHIR.ExplanationOfBenefit):
  date from Coalesce(
    (First(claim.supportingInfo Info where Info.category ~ "Admission period").timing as FHIR.Period)."end".value,
    claim.billablePeriod."end".value
  )

define function "Line Date"(claim FHIR.ExplanationOfBenefit, line FHIR.ExplanationOfBenefit.Item):
  Coalesce(
    (line.serviced as FHIR.date).value,
    date from (line.serviced as FHIR.Period)."start".value,
    date from claim.billablePeriod."start".value
  )

// ---- Medicare enrollment ----

define "Reporting Coverage":
  [Coverage] Plan
    where Plan.status in { 'active', 'cancelled' }
      and Plan.period."start" is not null
    return all Plan

// Blue Button writes one Coverage per part of Medicare and names the part in the plan class.
// A part that has ended is 'cancelled' and still shows what the patient had.
define function "Enrolled Periods"(part String):
  collapse (
    "Reporting Coverage" Plan
      where exists (Plan.class Class where Class.type ~ "Plan class" and Class.value.value = part)
      return all Interval[
        date from Plan.period."start".value,
        Coalesce(date from Plan.period."end".value, @9999-12-31)
      ]
  )

define function "Enrolled Throughout"(part String, window Interval<Date>):
  exists (("Enrolled Periods"(part)) Enrolled where Enrolled includes window)

// Part C is a Medicare health plan, so its claims are not in the fee-for-service files.
define function "In A Health Plan"(window Interval<Date>):
  exists (("Enrolled Periods"('Part C')) Enrolled where Enrolled overlaps window)
