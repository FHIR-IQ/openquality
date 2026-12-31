library NursingHomeAntipsychoticLongStay version '0.1.0'

// Long-stay nursing home residents who received an antipsychotic drug, from their target
// assessment and from Medicare and Medicaid claims.
// One Observation is one MDS 3.0 record; its components
// are the MDS items. The "Measurement Period" is the target period, one quarter.
//
// Sections 1 to 4 build the resident's stays, episode and target assessment and are
// the same as in NursingHomePhysicalRestraintsLongStay. Sections 5 to 11 are the measure.

using QICore version '6.0.0'

include FHIRHelpers version '4.4.000' called FHIRHelpers

codesystem "LOINC": 'http://loinc.org'
codesystem "ClaimType": 'http://terminology.hl7.org/CodeSystem/claim-type'
codesystem "DiagnosisType": 'http://terminology.hl7.org/CodeSystem/ex-diagnosistype'
codesystem "CoverageClass": 'http://terminology.hl7.org/CodeSystem/coverage-class'
codesystem "SOPT": 'https://nahdo.org/sopt'
codesystem "C4BBInstitutionalClaimSubType": 'http://hl7.org/fhir/us/carin-bb/CodeSystem/C4BBInstitutionalClaimSubType'
codesystem "C4BBSupportingInfoType": 'http://hl7.org/fhir/us/carin-bb/CodeSystem/C4BBSupportingInfoType'
codesystem "ICD10CM": 'http://hl7.org/fhir/sid/icd-10-cm'
codesystem "CPT": 'http://www.ama-assn.org/go/cpt'
codesystem "HCPCS": 'http://www.cms.gov/Medicare/Coding/HCPCSReleaseCodeSets'
codesystem "PlaceOfService": 'https://www.cms.gov/Medicare/Coding/place-of-service-codes/Place_of_Service_Code_Set'
codesystem "NUBCRevenueCodes": 'https://www.nubc.org/CodeSystem/RevenueCodes'

// MDS record. A sender can code it with the panel for the whole instrument or with
// the panel for the record's item set, so both are listed for every version.
// Whole instrument
code "MDS 3.0 RAI v1.20.1": '108256-9' from "LOINC" display 'Minimum Data Set (MDS) - version 3.0 - Resident Assessment Instrument (RAI) version 1.20.1 during assessment period [CMS Assessment]'
code "MDS 3.0 RAI v1.19.1": '103563-3' from "LOINC" display 'Minimum Data Set (MDS) - version 3.0 - Resident Assessment Instrument (RAI) version 1.19.1 [CMS Assessment]'
code "MDS 3.0 RAI v1.18.11": '101104-8' from "LOINC" display 'Minimum Data Set (MDS) - version 3.0 - Resident Assessment Instrument (RAI) version 1.18.11 during assessment period [CMS Assessment]'
code "MDS 3.0 RAI v1.17": '90472-2' from "LOINC" display 'Deprecated Minimum Data Set (MDS) - version 3.0 - Resident Assessment Instrument (RAI) version 1.17.1, 1.17.2 during assessment period [CMS Assessment]'
code "MDS 3.0 RAI v1.16.1": '88956-8' from "LOINC" display 'Deprecated Minimum Data Set (MDS) - version 3.0 - Resident Assessment Instrument (RAI) version 1.16.1 [CMS Assessment]'
code "MDS 3.0 RAI v1.15.1": '88278-7' from "LOINC" display 'Deprecated Minimum Data Set (MDS) - version 3.0 - Resident Assessment Instrument (RAI) version 1.15.1 [CMS Assessment]'
code "MDS 3.0 RAI v1.14.1": '86521-2' from "LOINC" display 'Deprecated Minimum Data Set (MDS) - version 3.0 - Resident Assessment and Care Screening (RAI) version 1.14.1 [CMS Assessment]'
code "MDS 3.0 earlier versions": '54580-6' from "LOINC" display 'Deprecated Minimum Data Set - version 3.0'

// Item sets of version 1.20.1
code "MDS 3.0 v1.20.1 NC": '108255-1' from "LOINC" display 'MDS v3.0 - RAI v1.20.1 - Nursing home comprehensive (NC) item set during assessment period [CMS Assessment]'
code "MDS 3.0 v1.20.1 NQ": '108258-5' from "LOINC" display 'MDS v3.0 - RAI v1.20.1- Nursing home quarterly (NQ) item set during assessment period [CMS Assessment]'
code "MDS 3.0 v1.20.1 NP": '108263-5' from "LOINC" display 'MDS v3.0 - RAI v1.20.1 - Nursing home PPS (NP) item set during assessment period [CMS Assessment]'
code "MDS 3.0 v1.20.1 ND": '108257-7' from "LOINC" display 'MDS v3.0 - RAI v1.20.1 - Nursing home discharge (ND) item set during assessment period [CMS Assessment]'
code "MDS 3.0 v1.20.1 NT/ST": '108261-9' from "LOINC" display 'MDS v3.0 - RAI v1.20.1 - Nursing home and Swing bed tracking (NT ST) item set during assessment period [CMS Assessment]'
code "MDS 3.0 v1.20.1 NPE": '108262-7' from "LOINC" display 'MDS v3.0 - RAI v1.20.1 - Nursing home part A PPS discharge (NPE) item set during assessment period [CMS Assessment]'
code "MDS 3.0 v1.20.1 IPA": '108260-1' from "LOINC" display 'MDS v3.0 - RAI v1.20.1- Interim Payment Assessment (IPA) item set during assessment period [CMS Assessment]'

// Item sets of version 1.19.1
code "MDS 3.0 v1.19.1 NC": '103564-1' from "LOINC" display 'MDS v3.0 - RAI v1.19.1 - Nursing home comprehensive (NC) item set during assessment period [CMS Assessment]'
code "MDS 3.0 v1.19.1 NQ": '104554-1' from "LOINC" display 'MDS v3.0 - RAI v1.19.1 - Nursing home quarterly (NQ) item set during assessment period [CMS Assessment]'
code "MDS 3.0 v1.19.1 NP": '104552-5' from "LOINC" display 'MDS v3.0 - RAI v1.19.1 - Nursing home PPS (NP) item set during assessment period [CMS Assessment]'
code "MDS 3.0 v1.19.1 ND": '104606-9' from "LOINC" display 'MDS v3.0 - RAI v1.19.1 - Nursing home discharge (ND) item set during assessment period [CMS Assessment]'
code "MDS 3.0 v1.19.1 NT/ST": '105008-7' from "LOINC" display 'MDS v3.0 - RAI v1.19.1 - Nursing home and Swing bed tracking (NT ST) item set during assessment period [CMS Assessment]'
code "MDS 3.0 v1.19.1 NPE": '105201-8' from "LOINC" display 'MDS v3.0 - RAI v1.19.1 - Nursing home part A PPS discharge (NPE) item set during assessment period [CMS Assessment]'
code "MDS 3.0 v1.19.1 IPA": '104608-5' from "LOINC" display 'MDS v3.0 - RAI v1.19.1 - Interim Payment Assessment (IPA) item set during assessment period [CMS Assessment]'

// Item sets of version 1.18.11
code "MDS 3.0 v1.18.11 NC": '101105-5' from "LOINC" display 'MDS v3.0 - RAI v1.18.11 - Nursing home comprehensive (NC) item set during assessment period [CMS Assessment]'
code "MDS 3.0 v1.18.11 NQ": '101106-3' from "LOINC" display 'MDS v3.0 - RAI v1.18.11 - Nursing home quarterly (NQ) item set during assessment period [CMS Assessment]'
code "MDS 3.0 v1.18.11 NP": '101110-5' from "LOINC" display 'MDS v3.0 - RAI v1.18.11 - Nursing home PPS (NP) item set during assessment period [CMS Assessment]'
code "MDS 3.0 v1.18.11 ND": '101107-1' from "LOINC" display 'MDS v3.0 - RAI v1.18.11 - Nursing home discharge (ND) item set during assessment period [CMS Assessment]'
code "MDS 3.0 v1.18.11 NT/ST": '101108-9' from "LOINC" display 'MDS v3.0 - RAI v1.18.11 - Nursing home and Swing bed tracking (NT and ST) item set [CMS Assessment]'
code "MDS 3.0 v1.18.11 NPE": '101109-7' from "LOINC" display 'MDS v3.0 - RAI v1.18.11 - Nursing home part A PPS discharge (NPE) item set during assessment period [CMS Assessment]'
code "MDS 3.0 v1.18.11 IPA": '101111-3' from "LOINC" display 'MDS v3.0 - RAI v1.18.11 - Interim Payment Assessment (IPA) item set during assessment period [CMS Assessment]'

// Item sets of version 1.17
code "MDS 3.0 v1.17 NC": '90473-0' from "LOINC" display 'Deprecated MDS v3.0 - RAI v1.17.1, 1.17.2 - Nursing home comprehensive (NC) item set during assessment period [CMS Assessment]'
code "MDS 3.0 v1.17 NQ": '90475-5' from "LOINC" display 'Deprecated MDS v3.0 - RAI v1.17.1, 1.17.2 - Nursing home quarterly (NQ) item set during assessment period [CMS Assessment]'
code "MDS 3.0 v1.17 NP": '90474-8' from "LOINC" display 'Deprecated MDS v3.0 - RAI v1.17.1, 1.17.2 - Nursing home PPS (NP) item set during assessment period [CMS Assessment]'
code "MDS 3.0 v1.17 ND": '90477-1' from "LOINC" display 'Deprecated MDS v3.0 - RAI v1.17.1, 1.17.2 - Nursing home discharge (ND) item set during assessment period [CMS Assessment]'
code "MDS 3.0 v1.17 NT/ST": '90479-7' from "LOINC" display 'Deprecated MDS v3.0 - RAI v1.17.1, 1.17.2 - Nursing home and Swing bed tracking (NT and ST) item set during assessment period [CMS Assessment]'
code "MDS 3.0 v1.17 NPE": '90478-9' from "LOINC" display 'Deprecated MDS v3.0 - RAI v1.17.1, 1.17.2 - Nursing home part A PPS discharge (NPE) item set during assessment period [CMS Assessment]'
code "MDS 3.0 v1.17 IPA": '90480-5' from "LOINC" display 'Deprecated MDS v3.0 - RAI v1.17.1, 1.17.2 - Interim Payment Assessment (IPA) item set during assessment period [CMS Assessment]'
code "MDS 3.0 v1.17 OSA": '90481-3' from "LOINC" display 'Deprecated MDS v3.0 - RAI v1.17.1, 1.17.2 - Optional State Assessment (OSA) item set during assessment period [CMS Assessment]'

// Item sets of version 1.16.1
code "MDS 3.0 v1.16.1 NC": '88954-3' from "LOINC" display 'Deprecated MDS v3.0 - RAI v1.16.1 - Nursing home comprehensive (NC) item set [CMS Assessment]'
code "MDS 3.0 v1.16.1 NQ": '88955-0' from "LOINC" display 'Deprecated MDS v3.0 - RAI v1.16.1 - Nursing home quarterly (NQ) item set [CMS Assessment]'
code "MDS 3.0 v1.16.1 NP": '88949-3' from "LOINC" display 'Deprecated MDS v3.0 - RAI v1.16.1 - Nursing home PPS (NP) item set [CMS Assessment]'
code "MDS 3.0 v1.16.1 ND/SD": '88945-1' from "LOINC" display 'Deprecated MDS v3.0 - RAI v1.16.1 - Nursing home discharge (ND) and Swing bed discharge (SD) item set [CMS Assessment]'
code "MDS 3.0 v1.16.1 NT/ST": '88953-5' from "LOINC" display 'Deprecated MDS v3.0 - RAI v1.16.1 - Nursing home and Swing bed tracking (NT and ST) item set [CMS Assessment]'
code "MDS 3.0 v1.16.1 NPE": '88948-5' from "LOINC" display 'Deprecated MDS v3.0 - RAI v1.16.1 - Nursing home part A PPS discharge (NPE) item set [CMS Assessment]'
code "MDS 3.0 v1.16.1 NO/SO": '88951-9' from "LOINC" display 'Deprecated MDS v3.0 - RAI v1.16.1 - Nursing home and Swing bed OMRA (NO and SO) item set [CMS Assessment]'
code "MDS 3.0 v1.16.1 NOD/SOD": '88947-7' from "LOINC" display 'Deprecated MDS v3.0 - RAI v1.16.1 - Nursing home OMRA-discharge (NOD) and Swing bed OMRA-discharge (SOD) item set [CMS Assessment]'
code "MDS 3.0 v1.16.1 NS/SS": '88952-7' from "LOINC" display 'Deprecated MDS v3.0 - RAI v1.16.1 - Nursing home and Swing bed OMRA start of therapy (NS and SS) item set [CMS Assessment]'
code "MDS 3.0 v1.16.1 NSD/SSD": '88946-9' from "LOINC" display 'Deprecated MDS v3.0 - RAI v1.16.1 - Nursing home OMRA start of therapy and discharge (NSD) and Swing bed OMRA start of therapy and discharge (SSD) item set [CMS Assessment]'

// Item sets of version 1.15.1
code "MDS 3.0 v1.15.1 NC": '88282-9' from "LOINC" display 'Deprecated MDS v3.0 - RAI v1.15.1 - Nursing home comprehensive (NC) item set [CMS Assessment]'
code "MDS 3.0 v1.15.1 NQ": '88292-8' from "LOINC" display 'Deprecated MDS v3.0 - RAI v1.15.1 - Nursing home quarterly (NQ) item set [CMS Assessment]'
code "MDS 3.0 v1.15.1 NP": '88287-8' from "LOINC" display 'Deprecated MDS v3.0 - RAI v1.15.1 - Nursing home PPS (NP) item set [CMS Assessment]'
code "MDS 3.0 v1.15.1 ND/SD": '88283-7' from "LOINC" display 'Deprecated MDS v3.0 - RAI v1.15.1 - Nursing home discharge (ND) and Swing bed discharge (SD) item set [CMS Assessment]'
code "MDS 3.0 v1.15.1 NT/ST": '88281-1' from "LOINC" display 'Deprecated MDS v3.0 - RAI v1.15.1 - Nursing home and Swing bed tracking (NT and ST) item set [CMS Assessment]'
code "MDS 3.0 v1.15.1 NPE": '88286-0' from "LOINC" display 'Deprecated MDS v3.0 - RAI v1.15.1 - Nursing home part A PPS discharge (NPE) item set [CMS Assessment]'
code "MDS 3.0 v1.15.1 NO/SO": '88279-5' from "LOINC" display 'Deprecated MDS v3.0 - RAI v1.15.1 - Nursing home and Swing bed OMRA (NO and SO) item set [CMS Assessment]'
code "MDS 3.0 v1.15.1 NOD/SOD": '88285-2' from "LOINC" display 'Deprecated MDS v3.0 - RAI v1.15.1 - Nursing home OMRA-discharge (NOD) and Swing bed OMRA-discharge (SOD) item set [CMS Assessment]'
code "MDS 3.0 v1.15.1 NS/SS": '88280-3' from "LOINC" display 'Deprecated MDS v3.0 - RAI v1.15.1 - Nursing home and Swing bed OMRA start of therapy (NS and SS) item set [CMS Assessment]'
code "MDS 3.0 v1.15.1 NSD/SSD": '88284-5' from "LOINC" display 'Deprecated MDS v3.0 - RAI v1.15.1 - Nursing home OMRA start of therapy and discharge (NSD) and Swing bed OMRA start of therapy and discharge (SSD) item set [CMS Assessment]'

// Item sets of version 1.14.1
code "MDS 3.0 v1.14.1 NC": '86522-0' from "LOINC" display 'Deprecated MDS v3.0 - RAI v1.14.1 - Nursing home comprehensive (NC) item set [CMS Assessment]'
code "MDS 3.0 v1.14.1 NP/NQ": '86856-2' from "LOINC" display 'Deprecated MDS v3.0 - RAI v1.14.1 - Nursing home PPS (NP) and Nursing home quarterly (NQ) item set [CMS Assessment]'
code "MDS 3.0 v1.14.1 ND/SD": '86872-9' from "LOINC" display 'Deprecated MDS v3.0 - RAI v1.14.1 - Nursing home discharge (ND) and Swing bed discharge (SD) item set [CMS Assessment]'
code "MDS 3.0 v1.14.1 NT/ST": '86875-2' from "LOINC" display 'Deprecated MDS v3.0 - RAI v1.14.1 - Nursing home and Swing bed tracking (NT/ST) item set [CMS Assessment]'
code "MDS 3.0 v1.14.1 NPE": '86877-8' from "LOINC" display 'Deprecated MDS v3.0 - RAI v1.14.1 - Nursing home part A PPS discharge (NPE) item set [CMS Assessment]'
code "MDS 3.0 v1.14.1 NO/SO": '86870-3' from "LOINC" display 'Deprecated MDS v3.0 - RAI v1.14.1 - Nursing home and Swing bed OMRA (NO/SO) item set [CMS Assessment]'
code "MDS 3.0 v1.14.1 NOD/SOD": '86873-7' from "LOINC" display 'Deprecated MDS v3.0 - RAI v1.14.1 - Nursing home OMRA-discharge (NOD) and Swing bed OMRA-discharge (SOD) item set [CMS Assessment]'
code "MDS 3.0 v1.14.1 NS/SS": '86874-5' from "LOINC" display 'Deprecated MDS v3.0 - RAI v1.14.1 - Nursing home and Swing bed OMRA start of therapy (NS/SS) item set [CMS Assessment]'
code "MDS 3.0 v1.14.1 NSD/SSD": '86871-1' from "LOINC" display 'Deprecated MDS v3.0 - RAI v1.14.1 - Nursing home OMRA start of therapy and discharge (NSD) and Swing bed OMRA start of therapy and discharge (SSD) item set [CMS Assessment]'

// MDS items that place a record in time and say what kind it is
code "A0310A OBRA reason for assessment": '54583-0' from "LOINC" display 'Federal OBRA reason for assessment during assessment period [CMS Assessment]'
code "A0310B PPS assessment": '54584-8' from "LOINC" display 'PPS Assessment during assessment period [CMS Assessment]'
code "A0310F Entry/discharge reporting": '58108-2' from "LOINC" display 'Entry/discharge reporting during assessment period [CMS Assessment]'
code "A1600 Entry date": '50786-3' from "LOINC" display 'Date of entry'
code "A1700 Type of entry": '54590-5' from "LOINC" display 'Entry type during assessment period [CMS Assessment]'
code "A2000 Discharge date": '52525-3' from "LOINC" display 'Discharge date'
code "A2300 Assessment reference date": '54593-9' from "LOINC" display 'Assessment reference date - observation end date during assessment period [CMS Assessment]'

// A0310A answers 01 to 06
code "OBRA admission": 'LA10-4' from "LOINC" display 'Admission assessment (required by day 14)'
code "OBRA quarterly": 'LA15-3' from "LOINC" display 'Quarterly review assessment'
code "OBRA annual": 'LA12-0' from "LOINC" display 'Annual assessment'
code "OBRA significant change": 'LA13-8' from "LOINC" display 'Significant change in status assessment'
code "OBRA correction to comprehensive": 'LA10888-8' from "LOINC" display 'Significant correction to prior comprehensive assessment'
code "OBRA correction to quarterly": 'LA10889-6' from "LOINC" display 'Significant correction to prior quarterly assessment'

// A0310B answer 01
code "PPS 5-day": 'LA10894-6' from "LOINC" display '5-day scheduled assessment'

// A0310F answers 01, 10, 11, 12 and 99
code "Entry tracking record": 'LA12627-8' from "LOINC" display 'Entry tracking record'
code "Discharge, return not anticipated": 'LA12628-6' from "LOINC" display 'Discharge assessment - return not anticipated'
code "Discharge, return anticipated": 'LA12629-4' from "LOINC" display 'Discharge assessment - return anticipated'
code "Death in facility": 'LA12630-2' from "LOINC" display 'Death in facility tracking record'
code "Not an entry or discharge record": 'LA9-3' from "LOINC" display 'None of the above'

// A1700 answer 2
code "Reentry": 'LA54-2' from "LOINC" display 'Reentry'

// N0415, column 1: one component for each drug class that is checked
code "N0415 Drug classes received": '93153-5' from "LOINC" display 'Drug classes of medications taken during assessment period [CMS Assessment]'
code "Antipsychotic": 'LA30297-8' from "LOINC" display 'Antipsychotic'

// Section I: one component for each active diagnosis that is checked
code "Section I Active diagnoses": '86671-5' from "LOINC" display 'Active Diagnoses in the last 7 days'
code "I6000 Schizophrenia": 'LA27870-7' from "LOINC" display 'Schizophrenia (e.g., schizoaffective and schizophreniform disorders)'
code "I5350 Tourette syndrome": 'LA27862-4' from "LOINC" display 'Tourette\'s syndrome'
code "I5250 Huntington disease": 'LA27532-3' from "LOINC" display 'Huntington\'s disease'

// Claims and enrollment
code "Institutional claim": 'institutional' from "ClaimType" display 'Institutional'
code "Professional claim": 'professional' from "ClaimType" display 'Professional'
code "Pharmacy claim": 'pharmacy' from "ClaimType" display 'Pharmacy'
code "Outpatient claim": 'outpatient' from "C4BBInstitutionalClaimSubType"
code "Type of bill": 'typeofbill' from "C4BBSupportingInfoType"
code "Admitting diagnosis": 'admitting' from "DiagnosisType"
code "Plan class": 'plan' from "CoverageClass" display 'Plan'

// Source of Payment Typology: code 2 (Medicaid) and the codes under it for people who are enrolled
code "SOPT 2": '2' from "SOPT"
code "SOPT 21": '21' from "SOPT"
code "SOPT 211": '211' from "SOPT"
code "SOPT 212": '212' from "SOPT"
code "SOPT 213": '213' from "SOPT"
code "SOPT 219": '219' from "SOPT"
code "SOPT 22": '22' from "SOPT"
code "SOPT 23": '23' from "SOPT"
code "SOPT 25": '25' from "SOPT"
code "SOPT 26": '26' from "SOPT"
code "SOPT 29": '29' from "SOPT"
code "SOPT 291": '291' from "SOPT"
code "SOPT 299": '299' from "SOPT"

// The CMS list of diagnoses that exclude
code "F20.0 Paranoid schizophrenia": 'F20.0' from "ICD10CM" display 'Paranoid schizophrenia'
code "F20.1 Disorganized schizophrenia": 'F20.1' from "ICD10CM" display 'Disorganized schizophrenia'
code "F20.2 Catatonic schizophrenia": 'F20.2' from "ICD10CM" display 'Catatonic schizophrenia'
code "F20.3 Undifferentiated schizophrenia": 'F20.3' from "ICD10CM" display 'Undifferentiated schizophrenia'
code "F20.5 Residual schizophrenia": 'F20.5' from "ICD10CM" display 'Residual schizophrenia'
code "F20.81 Schizophreniform disorder": 'F20.81' from "ICD10CM" display 'Schizophreniform disorder'
code "F20.89 Other schizophrenia": 'F20.89' from "ICD10CM" display 'Other schizophrenia'
code "F20.9 Schizophrenia, unspecified": 'F20.9' from "ICD10CM" display 'Schizophrenia, unspecified'
code "F25.0 Schizoaffective disorder, bipolar type": 'F25.0' from "ICD10CM" display 'Schizoaffective disorder, bipolar type'
code "F25.1 Schizoaffective disorder, depressive type": 'F25.1' from "ICD10CM" display 'Schizoaffective disorder, depressive type'
code "F25.8 Other schizoaffective disorders": 'F25.8' from "ICD10CM" display 'Other schizoaffective disorders'
code "F25.9 Schizoaffective disorder, unspecified": 'F25.9' from "ICD10CM" display 'Schizoaffective disorder, unspecified'
code "F95.2 Tourette disorder": 'F95.2' from "ICD10CM" display 'Tourette\'s disorder'
code "G10 Huntington disease": 'G10' from "ICD10CM" display 'Huntington\'s disease'

// The CMS list of antipsychotic drugs that a clinician gives.
code "HCPCS J0400": 'J0400' from "HCPCS"
code "HCPCS J0401": 'J0401' from "HCPCS"
code "HCPCS J0780": 'J0780' from "HCPCS"
code "HCPCS J1630": 'J1630' from "HCPCS"
code "HCPCS J1631": 'J1631' from "HCPCS"
code "HCPCS J1943": 'J1943' from "HCPCS"
code "HCPCS J1944": 'J1944' from "HCPCS"
code "HCPCS J2062": 'J2062' from "HCPCS"
code "HCPCS J2358": 'J2358' from "HCPCS"
code "HCPCS J2426": 'J2426' from "HCPCS"
code "HCPCS J2427": 'J2427' from "HCPCS"
code "HCPCS J2428": 'J2428' from "HCPCS"
code "HCPCS J2680": 'J2680' from "HCPCS"
code "HCPCS J2794": 'J2794' from "HCPCS"
code "HCPCS J2798": 'J2798' from "HCPCS"
code "HCPCS J3230": 'J3230' from "HCPCS"
code "HCPCS J3310": 'J3310' from "HCPCS"
code "HCPCS J3400": 'J3400' from "HCPCS"
code "HCPCS J3486": 'J3486' from "HCPCS"
code "HCPCS Q0161": 'Q0161' from "HCPCS"
code "HCPCS Q0164": 'Q0164' from "HCPCS"
code "HCPCS Q0175": 'Q0175' from "HCPCS"
code "HCPCS S0136": 'S0136' from "HCPCS"
code "HCPCS S0166": 'S0166' from "HCPCS"
code "HCPCS S0183": 'S0183' from "HCPCS"

// The CMS list of codes for hospice services
code "CPT 99377": '99377' from "CPT"
code "CPT 99378": '99378' from "CPT"
code "HCPCS G0051": 'G0051' from "HCPCS"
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
code "HCPCS S0271": 'S0271' from "HCPCS"
code "HCPCS S9126": 'S9126' from "HCPCS"
code "HCPCS T2042": 'T2042' from "HCPCS"
code "HCPCS T2043": 'T2043' from "HCPCS"
code "HCPCS T2044": 'T2044' from "HCPCS"
code "HCPCS T2045": 'T2045' from "HCPCS"
code "HCPCS T2046": 'T2046' from "HCPCS"
code "Revenue code 0115": '0115' from "NUBCRevenueCodes"
code "Revenue code 0125": '0125' from "NUBCRevenueCodes"
code "Revenue code 0135": '0135' from "NUBCRevenueCodes"
code "Revenue code 0145": '0145' from "NUBCRevenueCodes"
code "Revenue code 0155": '0155' from "NUBCRevenueCodes"
code "Revenue code 0235": '0235' from "NUBCRevenueCodes"
code "Revenue code 0650": '0650' from "NUBCRevenueCodes"
code "Revenue code 0651": '0651' from "NUBCRevenueCodes"
code "Revenue code 0652": '0652' from "NUBCRevenueCodes"
code "Revenue code 0655": '0655' from "NUBCRevenueCodes"
code "Revenue code 0656": '0656' from "NUBCRevenueCodes"
code "Revenue code 0657": '0657' from "NUBCRevenueCodes"
code "Revenue code 0658": '0658' from "NUBCRevenueCodes"
code "Revenue code 0689": '0689' from "NUBCRevenueCodes"
code "Place of service 34": '34' from "PlaceOfService" display 'Hospice'

parameter "Measurement Period" Interval<DateTime>

context Patient

// ---------------------------------------------------------------- Populations

define "Initial Population":
  "Is Long Stay Resident"

define "Denominator":
  "Initial Population"
    and "Target Assessment" is not null

define "Denominator Exclusions":
  "Denominator"
    and ( "Has Enrollment Gap"
        or "Has Schizophrenia"
        or "Has Tourette Syndrome"
        or "Has Huntington Disease"
        or "Has Hospice Claim" )

define "Numerator":
  "Denominator"
    and not "Denominator Exclusions"
    and "Received Antipsychotic Drug"

// ------------------------------------------------- 1. MDS records, oldest first

define "Target Period End":
  date from end of "Measurement Period"

// Swing bed item sets (SP, SD) are left out: they come from hospitals, not nursing homes.
define "MDS Record Codes":
  { "MDS 3.0 RAI v1.20.1",
    "MDS 3.0 RAI v1.19.1",
    "MDS 3.0 RAI v1.18.11",
    "MDS 3.0 RAI v1.17",
    "MDS 3.0 RAI v1.16.1",
    "MDS 3.0 RAI v1.15.1",
    "MDS 3.0 RAI v1.14.1",
    "MDS 3.0 earlier versions",
    "MDS 3.0 v1.20.1 NC",
    "MDS 3.0 v1.20.1 NQ",
    "MDS 3.0 v1.20.1 NP",
    "MDS 3.0 v1.20.1 ND",
    "MDS 3.0 v1.20.1 NT/ST",
    "MDS 3.0 v1.20.1 NPE",
    "MDS 3.0 v1.20.1 IPA",
    "MDS 3.0 v1.19.1 NC",
    "MDS 3.0 v1.19.1 NQ",
    "MDS 3.0 v1.19.1 NP",
    "MDS 3.0 v1.19.1 ND",
    "MDS 3.0 v1.19.1 NT/ST",
    "MDS 3.0 v1.19.1 NPE",
    "MDS 3.0 v1.19.1 IPA",
    "MDS 3.0 v1.18.11 NC",
    "MDS 3.0 v1.18.11 NQ",
    "MDS 3.0 v1.18.11 NP",
    "MDS 3.0 v1.18.11 ND",
    "MDS 3.0 v1.18.11 NT/ST",
    "MDS 3.0 v1.18.11 NPE",
    "MDS 3.0 v1.18.11 IPA",
    "MDS 3.0 v1.17 NC",
    "MDS 3.0 v1.17 NQ",
    "MDS 3.0 v1.17 NP",
    "MDS 3.0 v1.17 ND",
    "MDS 3.0 v1.17 NT/ST",
    "MDS 3.0 v1.17 NPE",
    "MDS 3.0 v1.17 IPA",
    "MDS 3.0 v1.17 OSA",
    "MDS 3.0 v1.16.1 NC",
    "MDS 3.0 v1.16.1 NQ",
    "MDS 3.0 v1.16.1 NP",
    "MDS 3.0 v1.16.1 ND/SD",
    "MDS 3.0 v1.16.1 NT/ST",
    "MDS 3.0 v1.16.1 NPE",
    "MDS 3.0 v1.16.1 NO/SO",
    "MDS 3.0 v1.16.1 NOD/SOD",
    "MDS 3.0 v1.16.1 NS/SS",
    "MDS 3.0 v1.16.1 NSD/SSD",
    "MDS 3.0 v1.15.1 NC",
    "MDS 3.0 v1.15.1 NQ",
    "MDS 3.0 v1.15.1 NP",
    "MDS 3.0 v1.15.1 ND/SD",
    "MDS 3.0 v1.15.1 NT/ST",
    "MDS 3.0 v1.15.1 NPE",
    "MDS 3.0 v1.15.1 NO/SO",
    "MDS 3.0 v1.15.1 NOD/SOD",
    "MDS 3.0 v1.15.1 NS/SS",
    "MDS 3.0 v1.15.1 NSD/SSD",
    "MDS 3.0 v1.14.1 NC",
    "MDS 3.0 v1.14.1 NP/NQ",
    "MDS 3.0 v1.14.1 ND/SD",
    "MDS 3.0 v1.14.1 NT/ST",
    "MDS 3.0 v1.14.1 NPE",
    "MDS 3.0 v1.14.1 NO/SO",
    "MDS 3.0 v1.14.1 NOD/SOD",
    "MDS 3.0 v1.14.1 NS/SS",
    "MDS 3.0 v1.14.1 NSD/SSD" }

define "MDS Observations":
  [ObservationScreeningAssessment: "MDS Record Codes"] Record
    where Record.status in { 'final', 'amended', 'corrected' }

// kind: which of the three record types the stay logic distinguishes.
// targetDate: entry date, discharge date or assessment reference date, by kind.
// rank: order of records that share a target date.
define "MDS Records":
  "MDS Observations" Observation
    let tracking: "Coded Answer"(Observation, "A0310F Entry/discharge reporting"),
      obra: "Coded Answer"(Observation, "A0310A OBRA reason for assessment"),
      isFiveDay: Coalesce("Coded Answer"(Observation, "A0310B PPS assessment") ~ "PPS 5-day", false),
      isOBRA: "Is Any Of"(obra, { "OBRA admission", "OBRA quarterly", "OBRA annual", "OBRA significant change", "OBRA correction to comprehensive", "OBRA correction to quarterly" }),
      kind: case
        when tracking ~ "Entry tracking record" then 'entry'
        when "Is Any Of"(tracking, { "Discharge, return not anticipated", "Discharge, return anticipated", "Death in facility" }) then 'discharge'
        when tracking ~ "Not an entry or discharge record" then 'assessment'
        else null
      end,
      entryDate: "Date Answer"(Observation, "A1600 Entry date")
    return all Tuple {
      observation: Observation,
      facility: Coalesce(First(Observation.performer.reference), ''),
      kind: kind,
      targetDate: case kind
        when 'entry' then entryDate
        when 'discharge' then "Date Answer"(Observation, "A2000 Discharge date")
        when 'assessment' then "Date Answer"(Observation, "A2300 Assessment reference date")
        else null
      end,
      entryDate: entryDate,
      isReentry: Coalesce("Coded Answer"(Observation, "A1700 Type of entry") ~ "Reentry", false),
      isReturnAnticipated: Coalesce(tracking ~ "Discharge, return anticipated", false),
      isFiveDay: isFiveDay,
      isOBRAAdmission: Coalesce(obra ~ "OBRA admission", false),
      isOBRA: isOBRA,
      hasQualifyingReason: isOBRA
        or isFiveDay
        or "Is Any Of"(tracking, { "Discharge, return not anticipated", "Discharge, return anticipated" }),
      rank: case
        when kind = 'entry' then 1
        when tracking ~ "Death in facility" then 10
        when tracking ~ "Discharge, return anticipated" then 9
        when tracking ~ "Discharge, return not anticipated" then 8
        when "Is Any Of"(obra, { "OBRA admission", "OBRA annual", "OBRA significant change", "OBRA correction to comprehensive" }) then 7
        when isOBRA then 6
        when isFiveDay then 5
        else 2
      end,
      issuedSecond: Coalesce(difference in seconds between @2000-01-01T00:00:00.0Z and Observation.issued, minimum Integer),
      recordId: Observation.id
    }

// Sorts by whole numbers. Some engines do not see two equal dates as a tie, and
// would then never reach the later keys.
define "Dated Records":
  "MDS Records" Record
    where Record.targetDate on or before "Target Period End"
    sort by (difference in days between @2000-01-01 and targetDate), rank, issuedSecond, recordId

// Stays and episodes never cross facilities.
define "Reporting Facility":
  Last("Dated Records").facility

define "Facility Records":
  "Dated Records" Record
    where Record.facility = "Reporting Facility"

// Of adjacent entry records, and of adjacent discharge records, only the last counts.
define "Data Stream":
  ( "Positions"(Count("Facility Records")) ) Position
    let record: "Facility Records"[Position],
      next: "Facility Records"[Position + 1]
    where record.kind = 'assessment'
      or next is null
      or next.kind != record.kind
    return all record

// ------------------------------------------------------------------- 2. Stays

// A stay starts at an entry record. Where that record is missing, it starts at
// the first record after a discharge, or at the first record of all.
define "Stay Starts":
  ( "Positions"(Count("Data Stream")) ) Position
    where Position = 0
      or "Data Stream"[Position].kind = 'entry'
      or "Data Stream"[Position - 1].kind = 'discharge'

define "Stay Bounds":
  "Stay Starts" Position
    let first: "Data Stream"[Position],
      previous: if Position = 0 then null else "Data Stream"[Position - 1],
      nextStart: Min("Stay Starts" Later where Later > Position),
      last: "Data Stream"[Coalesce(nextStart, Count("Data Stream")) - 1]
    return all Tuple {
      position: Position,
      previous: previous,
      entryIsReentry: first.isReentry,
      startDate: case
        when first.kind = 'entry' then first.entryDate
        when previous is null then "Tentative Entry Date"(first.targetDate, first.entryDate, "Longest Days Since Entry"(first.isFiveDay, first.isOBRAAdmission, first.isOBRA))
        else Max({
          previous.targetDate + 1 day,
          "Tentative Entry Date"(first.targetDate, first.entryDate, "Longest Days Since Entry"(first.isFiveDay, first.isOBRAAdmission, first.isOBRA))
        })
      end,
      isOngoing: nextStart is null and last.kind != 'discharge',
      endDate: if nextStart is null and last.kind != 'discharge' then "Target Period End" else last.targetDate
    }

// The day of discharge is not a day in the facility, unless it is also the day
// of entry. The last day of the target period is one for a resident still there.
define "Stays":
  "Stay Bounds" Stay
    return all Tuple {
      position: Stay.position,
      endDate: Stay.endDate,
      isAdmission: case
        when Stay.previous is null then true
        when Stay.previous.kind = 'discharge' then not (
          Stay.previous.isReturnAnticipated
            and difference in days between Stay.previous.targetDate and Stay.startDate <= 30
        )
        else not Stay.entryIsReentry
      end,
      daysInFacility: if Stay.isOngoing
        then (difference in days between Stay.startDate and Stay.endDate) + 1
        else Max({ 1, difference in days between Stay.startDate and Stay.endDate })
    }

// ---------------------------------------------------------- 3. Latest episode

define "Episode Start Position":
  Max("Stays" Stay where Stay.isAdmission return all Stay.position)

define "Episode End Date":
  Last("Stays" Stay sort by position).endDate

define "Cumulative Days In Facility":
  Sum("Stays" Stay
      where Stay.position >= "Episode Start Position"
      return all Stay.daysInFacility
  )

define "Is Long Stay Resident":
  Coalesce("Episode End Date" on or after day of date from start of "Measurement Period"
      and "Cumulative Days In Facility" >= 101, false
  )

// ------------------------------------------------------- 4. Target assessment

define "Target Assessment":
  Last(( "Positions"(Count("Data Stream")) ) Position
      let record: "Data Stream"[Position]
      where Position >= "Episode Start Position"
        and record.hasQualifyingReason
        and difference in days between record.targetDate and "Episode End Date" <= 120
      return all record
  ).observation

// ---------------------------------------------------------- 5. Prior assessment

define "Target Date":
  First("Data Stream" Record
      where Record.observation.id = "Target Assessment".id
      return all Record.targetDate
  )

// The latest qualifying record of the episode dated 46 to 165 days before the target.
define "Prior Record":
  Last(( "Positions"(Count("Data Stream")) ) Position
      let record: "Data Stream"[Position]
      where Position >= "Episode Start Position"
        and record.hasQualifyingReason
        and difference in days between record.targetDate and "Target Date" between 46 and 165
      return all record
  )

define "Prior Assessment":
  "Prior Record".observation

// ------------------------------------------------ 6. Medicare and Medicaid enrollment

define "Reporting Coverage":
  [Coverage] Plan
    where Plan.status in { 'active', 'cancelled' }

// Medicare has one Coverage for each part, named in the class "plan".
define "Medicare Parts":
  { 'Part A', 'Part B', 'Part C', 'Part D' }

define "Medicaid Payers":
  { "SOPT 2", "SOPT 21", "SOPT 211", "SOPT 212", "SOPT 213", "SOPT 219", "SOPT 22",
    "SOPT 23", "SOPT 25", "SOPT 26", "SOPT 29", "SOPT 291", "SOPT 299" }

define "Enrollment":
  flatten (
    "Reporting Coverage" Plan
      where Plan.period.low is not null
      return all ( ("Programs Of"(Plan)) Program
        return all Tuple {
          program: Program,
          dates: Interval[date from Plan.period.low, Coalesce(date from Plan.period.high, @9999-12-31)]
        }
      )
  )

define "Admission Date":
  First("Stay Bounds" Stay where Stay.position = "Episode Start Position" return all Stay.startDate)

define "Is Recently Admitted At 65 Or Older":
  Coalesce(AgeInYearsAt("Admission Date") >= 65
      and "Admission Date" on or after day of ("Target Period End" - 1 year), false
  )

// The three windows are null for a person without the date they are built on. That person has no
// target assessment, so is not in the denominator. An interval with a null end would instead run to
// the last date CQL knows, and enrollment would be checked for every month up to it.

// From the start of the target period to the end of the episode
define "Reporting Window":
  if "Episode End Date" is null then null
    else Interval[date from start of "Measurement Period", "Episode End Date"]

define "Exclusion Lookback Window":
  if "Target Date" is null then null
    else Interval["Target Date" - 1 year, "Target Date"]

define "Pre-Admission Window":
  if "Admission Date" is null then null
    else Interval[("Admission Date" - 1 day) - 1 year, "Admission Date" - 1 day]

define "Has Enrollment Gap":
  not "Is Enrolled Each Month"("Reporting Window", true)
    or not "Is Enrolled Each Month"("Exclusion Lookback Window", false)
    or ( "Is Recently Admitted At 65 Or Older"
        and not "Is Enrolled Each Month"("Pre-Admission Window", false) )

// ------------------------------------------------------------------ 7. Claims

define "Program Claims":
  [Claim] Bill
    where Bill.status = 'active'
      and Bill.use = 'claim'
      and ( "Is Paid By Medicare"(Bill) or "Is Paid By Medicaid"(Bill) )
    return all Bill

define "Pharmacy Claims":
  "Program Claims" Bill
    where Bill.type ~ "Pharmacy claim"

define "Outpatient And Professional Claims":
  "Program Claims" Bill
    where Bill.type ~ "Professional claim"
      or ( Bill.type ~ "Institutional claim" and Bill.subType ~ "Outpatient claim" )

// Care in a skilled nursing or long-term care facility is not a source of diagnoses. The
// type of bill tells it apart: 018x swing bed, 021x skilled nursing, 065x and 066x
// intermediate care.
define "Diagnosis Claims":
  "Program Claims" Bill
    where Bill.type ~ "Professional claim"
      or ( Bill.type ~ "Institutional claim"
        and "Bill Type"(Bill) is not null
        and not (Substring("Bill Type"(Bill), 0, 3) in { '018', '021', '065', '066' }) )

// ------------------------------------------------------ 8. Antipsychotic drugs

define "Antipsychotic On Assessment":
  Coalesce("Target Date" on or after day of date from start of "Measurement Period", false)
    and "Is Checked"("Target Assessment", "N0415 Drug classes received", "Antipsychotic")

define "Antipsychotic Pharmacy Claim":
  exists ( "Pharmacy Claims" Bill
      where exists ( Bill.item Line
          where "Is Antipsychotic Product"(Line.productOrService)
            and "Is Day In Facility"("Line Date"(Bill, Line))
      )
  )

define "Antipsychotic Given By Clinician":
  exists ( "Outpatient And Professional Claims" Bill
      where exists ( Bill.item Line
          where "Is Billed With"(Line.productOrService, "Antipsychotic Procedures")
            and "Is Day In Facility"("Line Date"(Bill, Line))
      )
  )

define "Received Antipsychotic Drug":
  "Antipsychotic On Assessment"
    or "Antipsychotic Pharmacy Claim"
    or "Antipsychotic Given By Clinician"

// ------------------------------------------- 9. Diagnoses that explain the drug

// The assessment and a claim must both report the condition.
define "Has Schizophrenia":
  "Is Reported On Assessment"("I6000 Schizophrenia")
    and "Is Reported On Claim"("Schizophrenia Diagnoses",
      if "Is Recently Admitted At 65 Or Older" then "Pre-Admission Window" else "Exclusion Lookback Window")

define "Has Tourette Syndrome":
  "Is Reported On Assessment"("I5350 Tourette syndrome")
    and "Is Reported On Claim"({ "F95.2 Tourette disorder" }, "Exclusion Lookback Window")

define "Has Huntington Disease":
  "Is Reported On Assessment"("I5250 Huntington disease")
    and "Is Reported On Claim"({ "G10 Huntington disease" }, "Exclusion Lookback Window")

// ------------------------------------------------------------------ 10. Hospice

define "Has Hospice Claim":
  exists ( "Program Claims" Bill
      where "Claim Dates"(Bill) overlaps "Reporting Window"
        and ( ( Bill.type ~ "Institutional claim" and "Has Hospice Billing"(Bill) )
          or ( "Is Paid By Medicaid"(Bill)
            and not (Bill.type ~ "Pharmacy claim")
            and ( "Has Hospice Billing"(Bill)
              or exists ( Bill.item Line where (Line.location as Concept) ~ "Place of service 34" ) ) ) )
  )

// --------------------------------------------------------------- 11. Code lists

define "Schizophrenia Diagnoses":
  { "F20.0 Paranoid schizophrenia", "F20.1 Disorganized schizophrenia", "F20.2 Catatonic schizophrenia",
    "F20.3 Undifferentiated schizophrenia", "F20.5 Residual schizophrenia", "F20.81 Schizophreniform disorder",
    "F20.89 Other schizophrenia", "F20.9 Schizophrenia, unspecified", "F25.0 Schizoaffective disorder, bipolar type",
    "F25.1 Schizoaffective disorder, depressive type", "F25.8 Other schizoaffective disorders", "F25.9 Schizoaffective disorder, unspecified" }

define "Antipsychotic Procedures":
  { "HCPCS J0400", "HCPCS J0401", "HCPCS J0780", "HCPCS J1630", "HCPCS J1631", "HCPCS J1943",
    "HCPCS J1944", "HCPCS J2062", "HCPCS J2358", "HCPCS J2426", "HCPCS J2427", "HCPCS J2428",
    "HCPCS J2680",
    "HCPCS J2794", "HCPCS J2798", "HCPCS J3230", "HCPCS J3310", "HCPCS J3400", "HCPCS J3486",
    "HCPCS Q0161", "HCPCS Q0164", "HCPCS Q0175", "HCPCS S0136", "HCPCS S0166", "HCPCS S0183" }

define "Hospice Procedures":
  { "CPT 99377", "CPT 99378", "HCPCS G0051", "HCPCS G0182", "HCPCS G9473", "HCPCS G9474",
    "HCPCS G9475", "HCPCS G9476", "HCPCS G9477", "HCPCS G9478", "HCPCS G9479", "HCPCS Q5003",
    "HCPCS Q5004", "HCPCS Q5005", "HCPCS Q5006", "HCPCS Q5007", "HCPCS Q5008", "HCPCS Q5010",
    "HCPCS S0271", "HCPCS S9126", "HCPCS T2042", "HCPCS T2043", "HCPCS T2044", "HCPCS T2045",
    "HCPCS T2046" }

define "Hospice Revenue Codes":
  { "Revenue code 0115", "Revenue code 0125", "Revenue code 0135", "Revenue code 0145",
    "Revenue code 0155", "Revenue code 0235", "Revenue code 0650", "Revenue code 0651",
    "Revenue code 0652", "Revenue code 0655", "Revenue code 0656", "Revenue code 0657",
    "Revenue code 0658", "Revenue code 0689" }

// National Drug Codes, 11 digits without hyphens: the CMS list for the measure, August 2026
define "Antipsychotic NDCs":
  { '00002323030', '00002323101', '00002323130', '00002323133', '00002323201', '00002323230', '00002323233',
    '00002323301', '00002323330', '00002323333', '00002323401', '00002323430', '00002323433', '00002411201',
    '00002411204', '00002411230', '00002411233', '00002411260', '00002411501', '00002411504', '00002411530',
    '00002411533', '00002411560', '00002411601', '00002411604', '00002411630', '00002411633', '00002411660',
    '00002411701', '00002411704', '00002411730', '00002411733', '00002411760', '00002441501', '00002441504',
    '00002441530', '00002441533', '00002441560', '00002442001', '00002442004', '00002442030', '00002442033',
    '00002442060', '00002445301', '00002445385', '00002445401', '00002445485', '00002445501', '00002445585',
    '00002445601', '00002445685', '00002759701', '00002763511', '00002763611', '00002763711', '00002765801',
    '00002765901', '00002766001', '00003056902', '00003056915', '00003080110', '00003082030', '00003086350',
    '00003086450', '00003087750', '00003092020', '00003095650', '00007334301', '00007334415', '00007334615',
    '00007335216', '00007336003', '00007336103', '00007336203', '00007336344', '00007336620', '00007336621',
    '00007336720', '00007336721', '00007506101', '00007506111', '00007506201', '00007507103', '00007507244',
    '00007507420', '00007507620', '00007507720', '00007507730', '00007507920', '00045025301', '00045025303',
    '00045025346', '00045025414', '00045025446', '00045025501', '00045025549', '00049005260', '00049005460',
    '00049005660', '00049005860', '00049035260', '00049035460', '00049035660', '00049035860', '00049120301',
    '00049120310', '00049392010', '00049392020', '00049392083', '00049396041', '00049396060', '00049397041',
    '00049397060', '00049398041', '00049398060', '00049399041', '00049399060', '00049571066', '00049572066',
    '00049573066', '00049574066', '00049577066', '00052011806', '00052011890', '00052011906', '00052011990',
    '00052213903', '00052213904', '00052214203', '00052214204', '00052214205', '00054006344', '00054022020',
    '00054022025', '00054022031', '00054022120', '00054022125', '00054022220', '00054022225', '00054022320',
    '00054022321', '00054022920', '00054022925', '00054022931', '00054023020', '00054023025', '00054314450',
    '00054314658', '00054386050', '00054386150', '00069011301', '00069011302', '00074188002', '00074188022',
    '00074188032', '00078000131', '00078000505', '00078000705', '00078000805', '00078012605', '00078012606',
    '00078012661', '00078012705', '00078012706', '00078012761', '00078059520', '00078059620', '00078059720',
    '00078059820', '00078059920', '00078060020', '00078060120', '00078060208', '00093022105', '00093022106',
    '00093022505', '00093022506', '00093027501', '00093027601', '00093027605', '00093206301', '00093206310',
    '00093301001', '00093301019', '00093301084', '00093301101', '00093301201', '00093301219', '00093301284',
    '00093308601', '00093308619', '00093308684', '00093308701', '00093308719', '00093308784', '00093435901',
    '00093435905', '00093435919', '00093435993', '00093436001', '00093436005', '00093436019', '00093436093',
    '00093440401', '00093440405', '00093440419', '00093440493', '00093440501', '00093440505', '00093440519',
    '00093440593', '00093510501', '00093510505', '00093510556', '00093524519', '00093524565', '00093524619',
    '00093524665', '00093524719', '00093524765', '00093524819', '00093524865', '00093537601', '00093537619',
    '00093537684', '00093537701', '00093537719', '00093537784', '00093541601', '00093541701', '00093541719',
    '00093541784', '00093541901', '00093541919', '00093541984', '00093550356', '00093550456', '00093550556',
    '00093550656', '00093550756', '00093576701', '00093576710', '00093576756', '00093576801', '00093576810',
    '00093576856', '00093576901', '00093576910', '00093576956', '00093577001', '00093577010', '00093577056',
    '00093577101', '00093577110', '00093577156', '00093616931', '00093724005', '00093724006', '00093724105',
    '00093724106', '00093724205', '00093724206', '00093724306', '00093756956', '00093758056', '00093758156',
    '00093758256', '00093758356', '00093761356', '00093777201', '00093777205', '00093777219', '00093777293',
    '00093816101', '00093816110', '00093816201', '00093816210', '00093816301', '00093816310', '00093816401',
    '00093816410', '00093816501', '00093816510', '00093816601', '00093816610', '00093960412', '00093960423',
    '00093963012', '00093964301', '00093965201', '00108490201', '00108490420', '00108490620', '00121058104',
    '00121058105', '00121058110', '00121058115', '00121065304', '00121065402', '00121065416', '00121066104',
    '00121066204', '00121067304', '00121107255', '00143919901', '00143929501', '00143929601', '00143931901',
    '00143931925', '00143950101', '00143950125', '00143950201', '00143952901', '00144044451', '00144044456',
    '00144045551', '00144054451', '00144054456', '00172366760', '00172366860', '00172366960', '00172367060',
    '00172369060', '00172369160', '00172430310', '00172430346', '00172430360', '00172435900', '00172435910',
    '00172435960', '00172435970', '00172436000', '00172436010', '00172436060', '00172436070', '00172440410',
    '00172440460', '00172440470', '00172440510', '00172440560', '00172440570', '00182605971', '00182709611',
    '00182821089', '00182821189', '00205538534', '00247029110', '00247049702', '00247049703', '00247049704',
    '00247049706', '00247049710', '00247049712', '00247049715', '00247049720', '00247079607', '00247079614',
    '00247079630', '00247079707', '00247079714', '00247079730', '00247079750', '00247079807', '00247079814',
    '00247079830', '00247079907', '00247079914', '00247079930', '00247081630', '00247082502', '00247082503',
    '00247082504', '00247082506', '00247082510', '00247082515', '00247082530', '00247130410', '00254494028',
    '00254494035', '00254494128', '00254494135', '00254494228', '00254494235', '00254494328', '00310027110',
    '00310027139', '00310027210', '00310027239', '00310027439', '00310027460', '00310027510', '00310027534',
    '00310027539', '00310027810', '00310027834', '00310027839', '00310027910', '00310027939', '00310028039',
    '00310028060', '00310028139', '00310028160', '00310028239', '00310028255', '00310028260', '00310028339',
    '00310028355', '00310028360', '00310028439', '00310028455', '00310028460', '00310828060', '00310828160',
    '00310828260', '00310828360', '00310828460', '00378004201', '00378007301', '00378021401', '00378021410',
    '00378025701', '00378025710', '00378032701', '00378032710', '00378033001', '00378033005', '00378033401',
    '00378033501', '00378035101', '00378035110', '00378044201', '00378044205', '00378057401', '00378057405',
    '00378061201', '00378061210', '00378061401', '00378061410', '00378061601', '00378061610', '00378061801',
    '00378061810', '00378082501', '00378082502', '00378086001', '00378086002', '00378086005', '00378086007',
    '00378097201', '00378097202', '00378097301', '00378097302', '00378097305', '00378100101', '00378101101',
    '00378101110', '00378200201', '00378200210', '00378240101', '00378240201', '00378240501', '00378241001',
    '00378300501', '00378300510', '00378350205', '00378350291', '00378350505', '00378350591', '00378351105',
    '00378351191', '00378351205', '00378351291', '00378351305', '00378351391', '00378351491', '00378381301',
    '00378381501', '00378381601', '00378381701', '00378397893', '00378397993', '00378398093', '00378398193',
    '00378501001', '00378501010', '00378510501', '00378511001', '00378515710', '00378515791', '00378515793',
    '00378521210', '00378521291', '00378521293', '00378533510', '00378533591', '00378533593', '00378535001',
    '00378535101', '00378535201', '00378535301', '00378545410', '00378545491', '00378545493', '00378551093',
    '00378551193', '00378551293', '00378551393', '00378552210', '00378552291', '00378552293', '00378571310',
    '00378571391', '00378571393', '00378600401', '00378600405', '00378600901', '00378600905', '00378604228',
    '00378604328', '00378604393', '00378604428', '00378604493', '00378604528', '00378604628', '00378604728',
    '00378607401', '00378607405', '00378609701', '00378609705', '00378700501', '00378701001', '00378702501',
    '00378705001', '00378735005', '00378735091', '00378735105', '00378735191', '00378735205', '00378735291',
    '00378735305', '00378735391', '00404983601', '00404987101', '00406118060', '00406118160', '00406118260',
    '00406118360', '00406118460', '00406208001', '00406208101', '00440219012', '00440728530', '00440728590',
    '00440728630', '00440728690', '00440731560', '00440731790', '00440731791', '00440757560', '00440757610',
    '00440757660', '00440757690', '00440757710', '00440757760', '00440757790', '00440757860', '00440757890',
    '00440806060', '00440806160', '00440819006', '00440819012', '00440819106', '00440856190', '00456240206',
    '00456240260', '00456240506', '00456240511', '00456240560', '00456240563', '00456241006', '00456241011',
    '00456241060', '00456241063', '00472074298', '00472145194', '00480123208', '00480134208', '00480145308',
    '00480155408', '00480973201', '00480973301', '00480973401', '00480973501', '00490009100', '00490009130',
    '00490009160', '00490009190', '00517095501', '00527139401', '00527139410', '00527139501', '00527139510',
    '00527139601', '00527139610', '00527139701', '00527139710', '00527178801', '00527178805', '00527178901',
    '00527178905', '00527179001', '00527179005', '00527179101', '00527179105', '00527296137', '00527296237',
    '00527296243', '00527296337', '00527296343', '00527296437', '00527296443', '00527296537', '00527296543',
    '00527316132', '00527316232', '00527316332', '00527316432', '00555052102', '00555052202', '00555052204',
    '00555177104', '00555177109', '00555177204', '00555177209', '00555177304', '00555177309', '00555177409',
    '00574722612', '00591036901', '00591037001', '00591037101', '00591037201', '00591252801', '00591252805',
    '00591252901', '00591252905', '00591369230', '00591369319', '00591369330', '00591369419', '00591369430',
    '00591369519', '00591369530', '00591410101', '00591410201', '00591410301', '00591410401', '00597002001',
    '00597002101', '00597002301', '00597002504', '00597002702', '00603129054', '00603280821', '00603280921',
    '00603281021', '00603281121', '00603281221', '00603506021', '00603506028', '00603506121', '00603506128',
    '00603506221', '00603506228', '00603506321', '00603509021', '00603509028', '00603509121', '00603509128',
    '00603509221', '00603509228', '00603509321', '00603568320', '00603568328', '00603568420', '00603568428',
    '00603568432', '00603568520', '00603568528', '00603568532', '00603568620', '00603568628', '00603568632',
    '00603568820', '00603568828', '00603568920', '00603568928', '00603599221', '00603599321', '00603599421',
    '00603599521', '00603942445', '00615250453', '00615250463', '00615250653', '00615250663', '00615250753',
    '00615250763', '00615259453', '00615259463', '00615259553', '00615259563', '00615259653', '00615259663',
    '00615259753', '00615259763', '00615819605', '00615819639', '00615819705', '00615819739', '00615819805',
    '00615819839', '00615824339', '00615824405', '00615824439', '00615824539', '00615824639', '00615826539',
    '00615828839', '00615835539', '00615837539', '00615847005', '00615847028', '00615847039', '00615847105',
    '00615847128', '00615847139', '00615847205', '00615847239', '00615847339', '00615847439', '00615852439',
    '00615852539', '00615854739', '00615856639', '00615856839', '00641049121', '00641049125', '00641139731',
    '00641139735', '00641139831', '00641139835', '00641613501', '00641613525', '00677082301', '00677082306',
    '00677082310', '00677082401', '00677082406', '00677082410', '00677082501', '00677082506', '00677082510',
    '00677083201', '00677083206', '00703500301', '00703701101', '00703701103', '00703701301', '00703702101',
    '00703702103', '00703702301', '00703704101', '00703704103', '00703704104', '00703704501', '00703712101',
    '00703712103', '00703712301', '00703713101', '00703713103', '00703713301', '00703717104', '00703717501',
    '00713013506', '00713013510', '00713013512', '00713035109', '00713035125', '00781103001', '00781103013',
    '00781103201', '00781103210', '00781103213', '00781103401', '00781103410', '00781103413', '00781103601',
    '00781103610', '00781103613', '00781104601', '00781104610', '00781104613', '00781104701', '00781104710',
    '00781104713', '00781104801', '00781104810', '00781104813', '00781104901', '00781104913', '00781139101',
    '00781139110', '00781139113', '00781139201', '00781139210', '00781139213', '00781139301', '00781139310',
    '00781139313', '00781139601', '00781139610', '00781139613', '00781139701', '00781139710', '00781139713',
    '00781139801', '00781143601', '00781143605', '00781143613', '00781143701', '00781143705', '00781143713',
    '00781143801', '00781143805', '00781143813', '00781143901', '00781143905', '00781143913', '00781160401',
    '00781160410', '00781161401', '00781162401', '00781162410', '00781163401', '00781163410', '00781164401',
    '00781164410', '00781166401', '00781167401', '00781171501', '00781171513', '00781171601', '00781171610',
    '00781171613', '00781171701', '00781171710', '00781171713', '00781171801', '00781171810', '00781171813',
    '00781171901', '00781171910', '00781171913', '00781216460', '00781216660', '00781216760', '00781216860',
    '00781219131', '00781219231', '00781219331', '00781219431', '00781219531', '00781222601', '00781222701',
    '00781222710', '00781222713', '00781222801', '00781222810', '00781222813', '00781222901', '00781222910',
    '00781222913', '00781315972', '00781402753', '00781402822', '00781502001', '00781502101', '00781531006',
    '00781531008', '00781531106', '00781531108', '00781531206', '00781531208', '00781531306', '00781531308',
    '00781531406', '00781531408', '00781534201', '00781534301', '00781534401', '00781534601', '00781534701',
    '00781534801', '00781591301', '00781591401', '00781591501', '00781591601', '00781591701', '00781598901',
    '00781599201', '00781802801', '00781803201', '00781803401', '00781803601', '00781804601', '00781804701',
    '00781804801', '00781804901', '00781910572', '00832030000', '00832030010', '00832030100', '00832030101',
    '00832030110', '00832030189', '00832030200', '00832030201', '00832030210', '00832030289', '00832030300',
    '00832030301', '00832030310', '00832030389', '00832030400', '00832030401', '00832030410', '00832030489',
    '00832049411', '00832049511', '00832049611', '00832049711', '00832151011', '00832152001', '00832152011',
    '00832152089', '00832153011', '00832154001', '00832154011', '00832154089', '00832155001', '00832155011',
    '00832155089', '00832156011', '00832600311', '00832600411', '00832600511', '00832600611', '00832601700',
    '00832601800', '00832601810', '00832601900', '00832601901', '00832601910', '00832601989', '00832602000',
    '00832602001', '00832602010', '00832602089', '00832602100', '00832602101', '00832602110', '00832602189',
    '00832607803', '00832607850', '00832607903', '00832607950', '00832608003', '00832608050', '00832608103',
    '00832608150', '00832608203', '00832608250', '00832608303', '00832608350', '00904183161', '00904205260',
    '00904205360', '00904205361', '00904216160', '00904216161', '00904219160', '00904219161', '00904219260',
    '00904289930', '00904556412', '00904592361', '00904592461', '00904592561', '00904597361', '00904597461',
    '00904597561', '00904597661', '00904597761', '00904597861', '00904626908', '00904626945', '00904627008',
    '00904627045', '00904627108', '00904627145', '00904627208', '00904627245', '00904627761', '00904627861',
    '00904627961', '00904628061', '00904628161', '00904628361', '00904628461', '00904628561', '00904628606',
    '00904628661', '00904628706', '00904628761', '00904635761', '00904635861', '00904635961', '00904636061',
    '00904636161', '00904636261', '00904637661', '00904637761', '00904639861', '00904641361', '00904650904',
    '00904651006', '00904651061', '00904651106', '00904651161', '00904651204', '00904651304', '00904651404',
    '00904659961', '00904660061', '00904660161', '00904663861', '00904663961', '00904664061', '00904664161',
    '00904664261', '00904664361', '00904665640', '00904666104', '00904673361', '00904678261', '00904680161',
    '00904680261', '00904680361', '00904680461', '00904680561', '00904689261', '00904689361', '00904689461',
    '00904689561', '00904689661', '00904693561', '00904693661', '00904693761', '00904708761', '00904708861',
    '00904708961', '00904711241', '00904711270', '00904712961', '00904713006', '00904713061', '00904713161',
    '00904713261', '00904713361', '00904715761', '00904715861', '00904715961', '00904716061', '00904724061',
    '00904724161', '00904724261', '00904735504', '00904735661', '00904735761', '00904735861', '00904735904',
    '00904736061', '00904736161', '00904736261', '00904736361', '00904736461', '00904736561', '00904736604',
    '00904736706', '00904736761', '00904736806', '00904736861', '00904736904', '00904737004', '00904737104',
    '00904738106', '00904738206', '00904738961', '00904739061', '00904739161', '00904740661', '00904742146',
    '00904742246', '00904742346', '00904742446', '00904742546', '00904750461', '10019004301', '10019004344',
    '10135036701', '10135036801', '10135036810', '10135058501', '10135058601', '10135058701', '10135058801',
    '10135065660', '10135065760', '10135065860', '10135065960', '10135072501', '10135072601', '10135072701',
    '10135072801', '10135075201', '10135075210', '10135075301', '10135075310', '10135075401', '10135075410',
    '10135075501', '10135075510', '10135075601', '10135075610', '10135075701', '10135075710', '10147091101',
    '10147092103', '10147092205', '10147095103', '10147095201', '10147095203', '10147095301', '10147095303',
    '10147095401', '10147095403', '10544028130', '10544028160', '10544051106', '10885000301', '10885000305',
    '12280001415', '12280001915', '12280002015', '12280002415', '12280002430', '12280002460', '12280003015',
    '12280003030', '12280004160', '12280005830', '12280005860', '12280027630', '12280027660', '12280027690',
    '12280027730', '12280027760', '12280027790', '12280028015', '12280028060', '12280028215', '12280028230',
    '12280030715', '12280030730', '12280038415', '12280038460', '12280039630', '12280041360', '12496009001',
    '12496012001', '13107011905', '13107011960', '13107012005', '13107012060', '13107012105', '13107012160',
    '13107012205', '13107012260', '13107012305', '13107012360', '13107012460', '13411012301', '13411012303',
    '13411012306', '13411012309', '13411012315', '13411012401', '13411012403', '13411012406', '13411012409',
    '13411012415', '13411012701', '13411012703', '13411012706', '13411012709', '13411012715', '13411012801',
    '13411012803', '13411012806', '13411012809', '13411012815', '13411012901', '13411012903', '13411012906',
    '13411012909', '13411012915', '13411013001', '13411013003', '13411013006', '13411013009', '13411013015',
    '13411013401', '13411013403', '13411013406', '13411013409', '13411013415', '13411013501', '13411013503',
    '13411013506', '13411013509', '13411013515', '13411013601', '13411013603', '13411013606', '13411013609',
    '13411013615', '13411013701', '13411013703', '13411013706', '13411013709', '13411013715', '13411013801',
    '13411013803', '13411013806', '13411013809', '13411013815', '13411013901', '13411013903', '13411013906',
    '13411013909', '13411013915', '13668003501', '13668003505', '13668003509', '13668003530', '13668003560',
    '13668003571', '13668003574', '13668003601', '13668003605', '13668003630', '13668003654', '13668003660',
    '13668003671', '13668003674', '13668003701', '13668003705', '13668003755', '13668003760', '13668003771',
    '13668003774', '13668003801', '13668003805', '13668003855', '13668003860', '13668003871', '13668003874',
    '13668003901', '13668003905', '13668003956', '13668003960', '13668003971', '13668003974', '13668004001',
    '13668004005', '13668004057', '13668004060', '13668004064', '13668004071', '13668004074', '13668008605',
    '13668008630', '13668008690', '13668008805', '13668008830', '13668008890', '13668008905', '13668008930',
    '13668008990', '13668009005', '13668009030', '13668009090', '13668014801', '13668014810', '13668014901',
    '13668014910', '13668015001', '13668015101', '13668015201', '13668015260', '13668015301', '13668016601',
    '13668016610', '13668016630', '13668016701', '13668016710', '13668016730', '13668016801', '13668016810',
    '13668016830', '13668016901', '13668016910', '13668016930', '13668017001', '13668017010', '13668017030',
    '13668017101', '13668017110', '13668017130', '13668021601', '13668021605', '13668021630', '13668021669',
    '13668021690', '13668021701', '13668021705', '13668021730', '13668021769', '13668021790', '13668021801',
    '13668021805', '13668021830', '13668021852', '13668021890', '13668021901', '13668021905', '13668021930',
    '13668021951', '13668021990', '13668022001', '13668022005', '13668022030', '13668022068', '13668022090',
    '13668022101', '13668022105', '13668022130', '13668022131', '13668022190', '13668046430', '13668046490',
    '13668046530', '13668046590', '13668046630', '13668046690', '13668046730', '13668046790', '13668050930',
    '13668058906', '13811067910', '13811067930', '13811068010', '13811068030', '13811068110', '13811068130',
    '13811068210', '13811068230', '13811068310', '13811068330', '13811068410', '13811068430', '13811069230',
    '13811069330', '14445010600', '14445010610', '14445010630', '14445010700', '14445010710', '14445010730',
    '14445010800', '14445010810', '14445010830', '14445010900', '14445010910', '14445010930', '14445011000',
    '14445011010', '14445011030', '14445011100', '14445011110', '14445011130', '14789070002', '14789070007',
    '16252055860', '16252055960', '16252056060', '16252056160', '16252056260', '16252056360', '16571071701',
    '16571071710', '16571071801', '16571071810', '16571071901', '16571071910', '16571072001', '16571072010',
    '16571072101', '16571072106', '16571072110', '16571072201', '16571072250', '16571080901', '16571080910',
    '16590030530', '16590032330', '16590032710', '16590032720', '16590032730', '16590032760', '16590038930',
    '16590038960', '16590039030', '16590039060', '16590051130', '16590051160', '16590051172', '16590051190',
    '16590051930', '16590051960', '16590051972', '16590051990', '16590052030', '16590052060', '16590052072',
    '16590052090', '16590052130', '16590052160', '16590052172', '16590052190', '16590052930', '16590052960',
    '16590052972', '16590052990', '16590057230', '16590057260', '16590057330', '16590057530', '16590057560',
    '16590062130', '16590062160', '16590062190', '16590064130', '16590064160', '16590064190', '16590067930',
    '16590067960', '16590067990', '16590073630', '16590074530', '16590074560', '16590074630', '16590075830',
    '16590075860', '16590078230', '16590078930', '16590081130', '16590081160', '16590081190', '16590081630',
    '16590081660', '16590081830', '16590089530', '16590089560', '16590090430', '16590093630', '16714000201',
    '16714000301', '16714000401', '16714000501', '16714004701', '16714004801', '16714004901', '16714005001',
    '16714005101', '16714014101', '16714014201', '16714014301', '16714014401', '16714014501', '16714014601',
    '16714037501', '16714037502', '16714037601', '16714037602', '16714037701', '16714037702', '16714037801',
    '16714037802', '16714037901', '16714037902', '16714038001', '16714038002', '16714045201', '16714045202',
    '16714045301', '16714045302', '16714045401', '16714045402', '16714045501', '16714045601', '16714045701',
    '16714067201', '16714067301', '16714067401', '16714067402', '16714067501', '16714067502', '16714078301',
    '16714078401', '16714078501', '16714078601', '16714078701', '16714078801', '16714083501', '16714083601',
    '16714083701', '16714083801', '16714086601', '16714086701', '16714086801', '16714086901', '16729009512',
    '16729009612', '16729009712', '16729010912', '16729013212', '16729014101', '16729014116', '16729014201',
    '16729014216', '16729014501', '16729014510', '16729014517', '16729014601', '16729014610', '16729014617',
    '16729014701', '16729014710', '16729014717', '16729014800', '16729014801', '16729014810', '16729014817',
    '16729014900', '16729014901', '16729014910', '16729014912', '16729014917', '16729015000', '16729015001',
    '16729015010', '16729015016', '16729027801', '16729027810', '16729027901', '16729027910', '16729028001',
    '16729028010', '16729028101', '16729028110', '16729028201', '16729028210', '16729028301', '16729028310',
    '16729034610', '16729034710', '16729034810', '16729034910', '16729035010', '17856010001', '17856057001',
    '17856057002', '17856067301', '17856067302', '17856067303', '17856068401', '17856068402', '17856100201',
    '17856100202', '17856100203', '18837014130', '18837014160', '18837014198', '18837014330', '18837014360',
    '18837033560', '18837034690', '18837034830', '18837034930', '18837037430', '18837037530', '18837037560',
    '18860010110', '18860010201', '18860010210', '18860010401', '18860010410', '18860010501', '18860010510',
    '18860010601', '18860010610', '18860012101', '21695000215', '21695000230', '21695000315', '21695000330',
    '21695000345', '21695000415', '21695000530', '21695006010', '21695006015', '21695006045', '21695006115',
    '21695006145', '21695006260', '21695006360', '21695007260', '21695008760', '21695008960', '21695009560',
    '21695009660', '21695011315', '21695011530', '21695011560', '21695011715', '21695011815', '21695011915',
    '21695011930', '21695012015', '21695014030', '21695014130', '21695014160', '21695014215', '21695014430',
    '21695016130', '21695041460', '21695041560', '21695045530', '21695057130', '21695057205', '21695057215',
    '21695057230', '21695065360', '23155029431', '23155029441', '23155029442', '23155031751', '23155049731',
    '23155049742', '23155052331', '23155052341', '23155079901', '23155080001', '23155080101', '23155080201',
    '23155080301', '23155080401', '23155080501', '23155080601', '23155080701', '23155088703', '23155088705',
    '23155088709', '23155088718', '23155088803', '23155088805', '23155088809', '23155088818', '23155088903',
    '23155088905', '23155088909', '23155088918', '23155089003', '23155089005', '23155089009', '23155089018',
    '23155089101', '23155089103', '23155089105', '23155089110', '23155089118', '23490612803', '23490617401',
    '23490627503', '23490650903', '23490651201', '23490651202', '23490708903', '23490709002', '23490753501',
    '23490753502', '23629005810', '23629005910', '24338040312', '24338041024', '24979013601', '24979013701',
    '24979013801', '24979013901', '25021079002', '25021079003', '25021080601', '25021082310', '25021083101',
    '25021083301', '25021083405', '25021083805', '27241000106', '27241000150', '27241000206', '27241000250',
    '27241000306', '27241000350', '27241000406', '27241000450', '27241000506', '27241000550', '27241000606',
    '27241000650', '27241005103', '27241005108', '27241005203', '27241005208', '27241005303', '27241005308',
    '27241005403', '27241005408', '27241005503', '27241005508', '27241005603', '27241005608', '27241025201',
    '27241025301', '27241025401', '27241025501', '27241027630', '27241027730', '27241027830', '27241027930',
    '27808000201', '27808022201', '27808022301', '27808022401', '27808022501', '29300014701', '29300014710',
    '29300014716', '29300014801', '29300014810', '29300014816', '29300014901', '29300014910', '29300014916',
    '29300015001', '29300015010', '29300015016', '29300015101', '29300015110', '29300015116', '29300015201',
    '29300015205', '29300015216', '29300017501', '29300017505', '29300017513', '29300017601', '29300017605',
    '29300017613', '29300017701', '29300017705', '29300017713', '29300017801', '29300017805', '29300017813',
    '29300017901', '29300017905', '29300017913', '29300018001', '29300018005', '29300018013', '29300030816',
    '29300030916', '29300031016', '29300031116', '29300031216', '31722008005', '31722008030', '31722008090',
    '31722008105', '31722008130', '31722008190', '31722008205', '31722008230', '31722008290', '31722008305',
    '31722008330', '31722008390', '31722008405', '31722008430', '31722008490', '31722030801', '31722031730',
    '31722031830', '31722031930', '31722032030', '31722036632', '31722036732', '31722038401', '31722038405',
    '31722038501', '31722038505', '31722038601', '31722038605', '31722038701', '31722038705', '31722068415',
    '31722076401', '31722076405', '31722076432', '31722076434', '31722076501', '31722076505', '31722076532',
    '31722076534', '31722076601', '31722076605', '31722076632', '31722076634', '31722076701', '31722076705',
    '31722076732', '31722076734', '31722076801', '31722076805', '31722076832', '31722076834', '31722076860',
    '31722076901', '31722076905', '31722076932', '31722076934', '31722081901', '31722081905', '31722081930',
    '31722081931', '31722081932', '31722082001', '31722082005', '31722082030', '31722082031', '31722082032',
    '31722082701', '31722082705', '31722082730', '31722082731', '31722082732', '31722082801', '31722082805',
    '31722082830', '31722082831', '31722082832', '31722082901', '31722082905', '31722082930', '31722082931',
    '31722082932', '31722083001', '31722083005', '31722083030', '31722083031', '31722083032', '31722091901',
    '31722091930', '31722092001', '31722092030', '31722092101', '31722092130', '31722092201', '31722092230',
    '31722092301', '31722092330', '31722092401', '31722092430', '33261014106', '33261014110', '33261014120',
    '33261014130', '33261014140', '33261055002', '33261055006', '33261055012', '33261055030', '33261055060',
    '33261055090', '33261084900', '33261084930', '33261084960', '33261084990', '33261085030', '33261085060',
    '33261085130', '33261085160', '33261085300', '33261085330', '33261085360', '33261085390', '33261085400',
    '33261085430', '33261085460', '33261085490', '33342006707', '33342006711', '33342006712', '33342006744',
    '33342006807', '33342006811', '33342006812', '33342006844', '33342006907', '33342006911', '33342006912',
    '33342006944', '33342007007', '33342007011', '33342007012', '33342007015', '33342007044', '33342007107',
    '33342007111', '33342007112', '33342007115', '33342007144', '33342007207', '33342007211', '33342007212',
    '33342007215', '33342007244', '33342008307', '33342008311', '33342008312', '33342008344', '33342008407',
    '33342008411', '33342008412', '33342008444', '33342008507', '33342008511', '33342008512', '33342008515',
    '33342008607', '33342008611', '33342008612', '33342008615', '33342009911', '33342009912', '33342009944',
    '33342010011', '33342010012', '33342010044', '33342010111', '33342010112', '33342010144', '33342010311',
    '33342010312', '33342010315', '33342010344', '33342010409', '33342010415', '33342010439', '33342010444',
    '33342010511', '33342010515', '33342010539', '33342012207', '33342012211', '33342012212', '33342012307',
    '33342012311', '33342012312', '33342012407', '33342012411', '33342012412', '33342012507', '33342012511',
    '33342012512', '33342012607', '33342012611', '33342012612', '33342012707', '33342012711', '33342012712',
    '33342013409', '33342013415', '33342013509', '33342013515', '33342013609', '33342013615', '33342013709',
    '33342013715', '33342014409', '33342014412', '33342014451', '33342014509', '33342014512', '33342014551',
    '33342014609', '33342014612', '33342014651', '33342014709', '33342014712', '33342014751', '33342041907',
    '33342041910', '33342042007', '33342042010', '33342042107', '33342042110', '33342042207', '33342042210',
    '33342042307', '33342042310', '33342044811', '33342044815', '33342044911', '33342044915', '33342045011',
    '33342045015', '33342045111', '33342045115', '33358029920', '33358029930', '33358030010', '33358030020',
    '33358030030', '33358030060', '33358030102', '33358030112', '33358031830', '33358031860', '33358032030',
    '33358032060', '33358037230', '33358037260', '34908063610', '34908063630', '34908063660', '34908063690',
    '34908063710', '34908063730', '34908063760', '34908063790', '34908063810', '34908063830', '34908063860',
    '34908063890', '34908063910', '34908063930', '34908063960', '34908063990', '35356008600', '35356008630',
    '35356009515', '35356009560', '35356009660', '35356009760', '35356009890', '35356010660', '35356017130',
    '35356020460', '35356026100', '35356026130', '35356027460', '35356031630', '35356031730', '35356031830',
    '35356031930', '35356032030', '35356032130', '35356032230', '35356032500', '35356032505', '35356043105',
    '35356044030', '35356044130', '35356044230', '35356045030', '35356050230', '35356056460', '35356056830',
    '35356067205', '35356067230', '35356075614', '35356075630', '35356082330', '35356099630', '35356099660',
    '35356099690', '35573043602', '35573043702', '35573043802', '35573043902', '35573044002', '35573044102',
    '35573044202', '38779018004', '38779018005', '38779018008', '38779018009', '38779046503', '38779046504',
    '39822180001', '42023012901', '42023012989', '42043040003', '42043040103', '42254016960', '42254017060',
    '42254017160', '42254017260', '42254020330', '42254020430', '42254020530', '42254020630', '42254020730',
    '42254020830', '42254020930', '42254022230', '42254037860', '42254038760', '42254040630', '42254041330',
    '42254041430', '42254042630', '42291009530', '42291009630', '42291009730', '42291009830', '42291009930',
    '42291010030', '42291013330', '42291013430', '42291013530', '42291013630', '42291013730', '42291013830',
    '42291043501', '42291043601', '42291043701', '42291043801', '42291065230', '42291065330', '42291065430',
    '42291065530', '42291065630', '42291069510', '42291069590', '42291069610', '42291069690', '42291069710',
    '42291069790', '42291069810', '42291069850', '42291069890', '42291069910', '42291069950', '42291069960',
    '42291069990', '42291070010', '42291070050', '42291070090', '42291072801', '42291072901', '42291090850',
    '42291090860', '42291090950', '42291090960', '42291091050', '42291091060', '42291091150', '42291091160',
    '42291091250', '42291091260', '42291091350', '42291091360', '42291091530', '42291091630', '42291091730',
    '42291091830', '42291097450', '42291097460', '42291097550', '42291097560', '42291097650', '42291097660',
    '42291097750', '42291097760', '42291097850', '42291097860', '42291097950', '42291097960', '42292001201',
    '42292001220', '42292001301', '42292001320', '42292001401', '42292001420', '42292001501', '42292001520',
    '42292001601', '42292001620', '42292002601', '42292002620', '42292002701', '42292002720', '42292005501',
    '42292005505', '42549067430', '42549067460', '42549067490', '42549067530', '42549067560', '42549067590',
    '42549067630', '42549067660', '42549068130', '42549074114', '42658015001', '42658015004', '42658015007',
    '42658015101', '42658015104', '42658015107', '42658015201', '42658015204', '42658015207', '42658015301',
    '42658015304', '42658015307', '42658015401', '42658015404', '42658015407', '42658015501', '42658015504',
    '42658015507', '42658015601', '42658015604', '42658015607', '42658015701', '42658015704', '42658015707',
    '42658015801', '42658015804', '42658015807', '42658015901', '42658015904', '42658015907', '42769133101',
    '42794001608', '42794001610', '42794001622', '42794001708', '42794001710', '42794001722', '42806033601',
    '42806033701', '42806033801', '43063016004', '43063016006', '43063025430', '43063025460', '43063035306',
    '43063055130', '43063074206', '43063074215', '43063090807', '43063090830', '43063090860', '43066009001',
    '43066009025', '43068010102', '43068010202', '43068010402', '43068010602', '43068010802', '43068011002',
    '43068011202', '43068011304', '43353000418', '43353000818', '43353001115', '43353001130', '43353001160',
    '43353014005', '43353014009', '43353014015', '43353014045', '43353014705', '43353014715', '43353014745',
    '43353014805', '43353014815', '43353014845', '43353015053', '43353015330', '43353015353', '43353015360',
    '43353015515', '43353015530', '43353015545', '43353015553', '43353015560', '43353016115', '43353016130',
    '43353016153', '43353018015', '43353018079', '43353040115', '43353040130', '43353040140', '43353040145',
    '43353040160', '43353040330', '43353040345', '43353040360', '43353041215', '43353041218', '43353041230',
    '43353041245', '43353041260', '43353043215', '43353043230', '43353043245', '43353043260', '43353045015',
    '43353045030', '43353045045', '43353045060', '43353046030', '43353046045', '43353046060', '43353054330',
    '43353054345', '43353054360', '43353055015', '43353055030', '43353055045', '43353055060', '43353063915',
    '43353063930', '43353072015', '43353072030', '43353072045', '43353075415', '43353075416', '43353075430',
    '43353075445', '43353075460', '43353075515', '43353075530', '43353075545', '43353075553', '43353075560',
    '43353075715', '43353075730', '43353075745', '43353076630', '43353078515', '43353078516', '43353078530',
    '43353078545', '43353078553', '43353078560', '43353078630', '43353078653', '43353078830', '43353078853',
    '43353078860', '43353081330', '43353081353', '43353081360', '43353081416', '43353081430', '43353081453',
    '43353081815', '43353081816', '43353081830', '43353081845', '43353081853', '43353081860', '43353084618',
    '43353084718', '43353084815', '43353084816', '43353084845', '43353084915', '43353084916', '43353084945',
    '43353085015', '43353085018', '43353085045', '43353085099', '43353085218', '43353095416', '43353095518',
    '43353095718', '43353095730', '43353095753', '43547001906', '43547001950', '43547002006', '43547002050',
    '43547002106', '43547002150', '43547002206', '43547002250', '43547002306', '43547002350', '43547030203',
    '43547030209', '43547030210', '43547030250', '43547030303', '43547030309', '43547030310', '43547030350',
    '43547030403', '43547030409', '43547030410', '43547030450', '43547030503', '43547030509', '43547030510',
    '43547030550', '43547030603', '43547030609', '43547030610', '43547030650', '43547030703', '43547030709',
    '43547030710', '43547030750', '43547033906', '43547033950', '43547034006', '43547034050', '43547034106',
    '43547034150', '43547034206', '43547034250', '43547034306', '43547034350', '43547034406', '43547034450',
    '43547051810', '43547051811', '43547051910', '43547051911', '43547052010', '43547052011', '43547052110',
    '43547052111', '43547052206', '43547052210', '43547052250', '43547052310', '43547052350', '43547088403',
    '43547088450', '43547088503', '43547088550', '43547088603', '43547088650', '43547088703', '43547088750',
    '43547088803', '43547088850', '43547088903', '43547088950', '43598003401', '43598003501', '43598003601',
    '43598003701', '43598006111', '43598006158', '43598014025', '43598014125', '43598016401', '43598016405',
    '43598016410', '43598016430', '43598016478', '43598016501', '43598016505', '43598016530', '43598016560',
    '43598016578', '43598016601', '43598016605', '43598016610', '43598016630', '43598016660', '43598016678',
    '43598035105', '43598035130', '43598035178', '43598035190', '43598035205', '43598035230', '43598035278',
    '43598035290', '43598035305', '43598035330', '43598035378', '43598035390', '43598035405', '43598035430',
    '43598035478', '43598035490', '43598035530', '43598055405', '43598055430', '43598055505', '43598055530',
    '43598055605', '43598055630', '43598055705', '43598055730', '43598055805', '43598055830', '43598055905',
    '43598055930', '43598073330', '43598073430', '43598084811', '43598084858', '43598096505', '43598096530',
    '43598096605', '43598096630', '43598096705', '43598096730', '43598096805', '43598096830', '43598096905',
    '43598096930', '43598097005', '43598097030', '43975034903', '43975035003', '43975035103', '43975035203',
    '46708013410', '46708013430', '46708013431', '46708013491', '46708013510', '46708013530', '46708013531',
    '46708013591', '46708013610', '46708013630', '46708013631', '46708013691', '46708013710', '46708013730',
    '46708013731', '46708013791', '46708013810', '46708013830', '46708013860', '46708013891', '46708013910',
    '46708013930', '46708013931', '46708013971', '46708019831', '46708019860', '46708019931', '46708019960',
    '46708025410', '46708025430', '46708025431', '46708025445', '46708025460', '46708025471', '46708025491',
    '46708025510', '46708025530', '46708025531', '46708025545', '46708025560', '46708025571', '46708025591',
    '46708025610', '46708025630', '46708025631', '46708025671', '46708025691', '46708025710', '46708025730',
    '46708025731', '46708025771', '46708025791', '46708025810', '46708025830', '46708025831', '46708025871',
    '46708025891', '46708025910', '46708025930', '46708025931', '46708025971', '46708025991', '46708026010',
    '46708026110', '46708049410', '46708049430', '46708049471', '46708049490', '46708049491', '46708049510',
    '46708049530', '46708049571', '46708049590', '46708049591', '46708049610', '46708049630', '46708049671',
    '46708049690', '46708049691', '46708049710', '46708049730', '46708049771', '46708049790', '46708049791',
    '46708049810', '46708049830', '46708049871', '46708049890', '46708049891', '46708054431', '46708054460',
    '46708073510', '46708073531', '46708073591', '46708073610', '46708073631', '46708073691', '46708073710',
    '46708073731', '46708073791', '46708073810', '46708073831', '46708073891', '46708073910', '46708073931',
    '46708073991', '46708078831', '46708078871', '46708078931', '46708078971', '46708079031', '46708079071',
    '46708079131', '46708079171', '46708080330', '46708080430', '46708080530', '46708080630', '47335057813',
    '47335057881', '47335057883', '47335057913', '47335057981', '47335057983', '47335063913', '47335063981',
    '47335063983', '47335068413', '47335068481', '47335068483', '47335068513', '47335068581', '47335068583',
    '47335074483', '47335074488', '47335076583', '47335076588', '47335076683', '47335076688', '47335076783',
    '47335076788', '47335090218', '47335090261', '47335090283', '47335090288', '47335090318', '47335090361',
    '47335090383', '47335090388', '47335090418', '47335090461', '47335090483', '47335090488', '47335090518',
    '47335090561', '47335090583', '47335090588', '47335090618', '47335090661', '47335090683', '47335090686',
    '47335090688', '47335090718', '47335090761', '47335090783', '47335090788', '47463010530', '47463035190',
    '47463054930', '47463055030', '47463055130', '47463055230', '47463055330', '47463075130', '47463075260',
    '47463075360', '47463075460', '47463075560', '47463075660', '48433011510', '48433011610', '48433011710',
    '48433011810', '48433011910', '48433012010', '49452199001', '49452199002', '49452199003', '49452199004',
    '49452605301', '49452605302', '49452605303', '49452605304', '49452605305', '49452605306', '49452793901',
    '49452793902', '49848001200', '49848001300', '49848001400', '49848001530', '49848001630', '49848001730',
    '49848001830', '49848001930', '49848002030', '49848002130', '49848002460', '49848002600', '49848002730',
    '49848002830', '49848002930', '49848003030', '49848003130', '49884006101', '49884006105', '49884006201',
    '49884006205', '49884006401', '49884006405', '49884007601', '49884007605', '49884008801', '49884008901',
    '49884008905', '49884021252', '49884021255', '49884025011', '49884025111', '49884025211', '49884025311',
    '49884027711', '49884031152', '49884031155', '49884031191', '49884031552', '49884031555', '49884031591',
    '49884032052', '49884032055', '49884032152', '49884032155', '49884032252', '49884032255', '49884032352',
    '49884032355', '49884034701', '49884034801', '49884040152', '49884040191', '49884040252', '49884040291',
    '49884040352', '49884040391', '49884054901', '49884055001', '49884080502', '49884080602', '49884080702',
    '49884080802', '49999055130', '49999059815', '49999059830', '49999060200', '49999060215', '49999060230',
    '49999060300', '49999060315', '49999060330', '49999060615', '49999060630', '49999062010', '49999062060',
    '49999062160', '49999063315', '49999063430', '49999063460', '49999073915', '49999073930', '49999077560',
    '49999081630', '49999081690', '49999081730', '49999081830', '49999091115', '49999095130', '50090010805',
    '50090010900', '50090011005', '50090011100', '50090173300', '50090185400', '50090224105', '50090224200',
    '50090230700', '50090257200', '50090266800', '50090267200', '50090269000', '50090269100', '50090269300',
    '50090270400', '50090278000', '50090279100', '50090280800', '50090282400', '50090282700', '50090283000',
    '50090283100', '50090283900', '50090286500', '50090288102', '50090291200', '50090291400', '50090292600',
    '50090292800', '50090293200', '50090294400', '50090296600', '50090300600', '50090302900', '50090307000',
    '50090307300', '50090308100', '50090309900', '50090310000', '50090319800', '50090330300', '50090332000',
    '50090333300', '50090333301', '50090334000', '50090334100', '50090334101', '50090334201', '50090334400',
    '50090334700', '50090334900', '50090337000', '50090337700', '50090337701', '50090339200', '50090340500',
    '50090342300', '50090345700', '50090346800', '50090374900', '50090374901', '50090382300', '50090395800',
    '50090398300', '50090402201', '50090416000', '50090436500', '50090454000', '50090454800', '50090466500',
    '50090466501', '50090486300', '50090492700', '50090493600', '50090493601', '50090542000', '50090547300',
    '50090583900', '50090583901', '50090584000', '50090588400', '50090588401', '50090596500', '50090598900',
    '50090601700', '50090602900', '50090606300', '50090611100', '50090633700', '50090640300', '50090640900',
    '50090640901', '50090643800', '50090656300', '50090656301', '50090681200', '50090681201', '50090707800',
    '50090710500', '50090712500', '50090717000', '50090747100', '50090756400', '50090756401', '50228032410',
    '50228032430', '50228032510', '50228032530', '50228032610', '50228032630', '50228032710', '50228032730',
    '50228032810', '50228032830', '50228032910', '50228032930', '50228033030', '50228033051', '50228033130',
    '50228033151', '50228038010', '50228038030', '50228038060', '50228038110', '50228038130', '50228038160',
    '50228038210', '50228038230', '50228038260', '50228038305', '50228038330', '50228038360', '50228038405',
    '50228038430', '50228038460', '50228047510', '50228047530', '50228047610', '50228047630', '50228047710',
    '50228047730', '50228047810', '50228047830', '50228047910', '50228047930', '50228048010', '50228048030',
    '50268008711', '50268008712', '50268008811', '50268008815', '50268008911', '50268008915', '50268009011',
    '50268009012', '50268009111', '50268009112', '50268009211', '50268009212', '50268016211', '50268016215',
    '50268016311', '50268016315', '50268016411', '50268016415', '50268016511', '50268016515', '50268016611',
    '50268016612', '50268036611', '50268036615', '50268036711', '50268036715', '50268036811', '50268036815',
    '50268036911', '50268036915', '50268039111', '50268039115', '50268039211', '50268039215', '50268039311',
    '50268039315', '50268060911', '50268060915', '50268061011', '50268061015', '50268061111', '50268061115',
    '50268061211', '50268061213', '50268061311', '50268061315', '50268061411', '50268061415', '50268061511',
    '50268061513', '50268061611', '50268061613', '50268061711', '50268061713', '50268061811', '50268061813',
    '50268063011', '50268063015', '50268063111', '50268063115', '50268063211', '50268063215', '50268063311',
    '50268063315', '50268063411', '50268063415', '50268063511', '50268063515', '50268068411', '50268068415',
    '50268068511', '50268068515', '50268069511', '50268069515', '50268069611', '50268069615', '50268069711',
    '50268069715', '50268069811', '50268069815', '50268069911', '50268069915', '50268081111', '50268081112',
    '50268081211', '50268081212', '50268081311', '50268081312', '50268081411', '50268081412', '50383003804',
    '50436033101', '50436997801', '50458025303', '50458025414', '50458025501', '50458030001', '50458030006',
    '50458030050', '50458030101', '50458030104', '50458030150', '50458030201', '50458030206', '50458030250',
    '50458030503', '50458030601', '50458030611', '50458030701', '50458030711', '50458030801', '50458030811',
    '50458030901', '50458030911', '50458031528', '50458031530', '50458032001', '50458032006', '50458032050',
    '50458032528', '50458033001', '50458033006', '50458033050', '50458033528', '50458035001', '50458035006',
    '50458035528', '50458039528', '50458039530', '50458055001', '50458055002', '50458055010', '50458055101',
    '50458055102', '50458055110', '50458055201', '50458055202', '50458055210', '50458055401', '50458056001',
    '50458056101', '50458056201', '50458056301', '50458056401', '50458059010', '50458059050', '50458059060',
    '50458059110', '50458059150', '50458059160', '50458059210', '50458059250', '50458059260', '50458059310',
    '50458059350', '50458059360', '50458059410', '50458059450', '50458059460', '50458059510', '50458059560',
    '50458059601', '50458060128', '50458060228', '50458060328', '50458060428', '50458060528', '50458060601',
    '50458060701', '50458060801', '50458060901', '50458061101', '50458061201', '50742063510', '50742063530',
    '50742063560', '50742063590', '50742063610', '50742063630', '50742063660', '50742063690', '50742063710',
    '50742063730', '50742063760', '50742063790', '50742063810', '50742063830', '50742063860', '50742063890',
    '50742063910', '50742063930', '50742063960', '50742063990', '51079013001', '51079013020', '51079015201',
    '51079015220', '51079015301', '51079015320', '51079015401', '51079015420', '51079015501', '51079015520',
    '51079015601', '51079015620', '51079021201', '51079021204', '51079028801', '51079028804', '51079034501',
    '51079034505', '51079034601', '51079034605', '51079034701', '51079034705', '51079035101', '51079035116',
    '51079035201', '51079035216', '51079035301', '51079035316', '51079035401', '51079035416', '51079043101',
    '51079043120', '51079046001', '51079046020', '51079046101', '51079046120', '51079046201', '51079046220',
    '51079046230', '51079046256', '51079046301', '51079046320', '51079046330', '51079046356', '51079046401',
    '51079046420', '51079046430', '51079046456', '51079046501', '51079046520', '51079046530', '51079046556',
    '51079048501', '51079048520', '51079048601', '51079048620', '51079048701', '51079048720', '51079048801',
    '51079048820', '51079051601', '51079051620', '51079051701', '51079051720', '51079051801', '51079051820',
    '51079051901', '51079051917', '51079051920', '51079054101', '51079054117', '51079054119', '51079054120',
    '51079054201', '51079054217', '51079054219', '51079054220', '51079056501', '51079056520', '51079056601',
    '51079056620', '51079056701', '51079056720', '51079057201', '51079057220', '51079057301', '51079057320',
    '51079057401', '51079057420', '51079057501', '51079057520', '51079058001', '51079058020', '51079058601',
    '51079058620', '51079058701', '51079058720', '51079058801', '51079058820', '51079058901', '51079058920',
    '51079073301', '51079073320', '51079073401', '51079073420', '51079073501', '51079073520', '51079073601',
    '51079073620', '51079073656', '51079074901', '51079074920', '51079090020', '51079090101', '51079090120',
    '51079090201', '51079090220', '51079090301', '51079090320', '51079092101', '51079092120', '51079092201',
    '51079092220', '51097000101', '51097000102', '51097000301', '51097000305', '51129462402', '51285052102',
    '51285052202', '51285052204', '51407006601', '51407006610', '51407006701', '51407006710', '51407006801',
    '51407006810', '51407006901', '51407006905', '51407007005', '51407007060', '51407007101', '51407007105',
    '51407007360', '51407007460', '51407007560', '51407007660', '51407007760', '51407008501', '51407008601',
    '51407008605', '51407026130', '51407026230', '51407026330', '51407026430', '51407027501', '51407027601',
    '51407027701', '51407027801', '51407043401', '51407043501', '51407043601', '51407043701', '51407043801',
    '51407045801', '51407045901', '51407046001', '51407046101', '51407069401', '51407069501', '51407069601',
    '51407069701', '51407079960', '51407080060', '51407080160', '51407080260', '51407080360', '51407083205',
    '51407083305', '51407083605', '51407083705', '51407083805', '51552007405', '51552007409', '51552013907',
    '51552129204', '51552129205', '51552129207', '51655022625', '51655022725', '51655022825', '51662140601',
    '51662152401', '51662156403', '51672423301', '51672423401', '51672423501', '51672423601', '51759030510',
    '51759041010', '51759052010', '51759063010', '51759074010', '51759085010', '51759096010', '51862027101',
    '51862027105', '51862027201', '51862027205', '51862027301', '51862027305', '51862027401', '51862027405',
    '51862090001', '51862090005', '51862090101', '51862090105', '51862090201', '51862090205', '51862090301',
    '51862090305', '51927213400', '51927309800', '51927348900', '51991019601', '51991019701', '51991031606',
    '51991031706', '51991031806', '51991031906', '51991032006', '51991032106', '51991035811', '51991035860',
    '51991035911', '51991035960', '51991036011', '51991036017', '51991036060', '51991036111', '51991036160',
    '51991071641', '51991092811', '51991092817', '51991092860', '51991093317', '51991093399', '52152019102',
    '52152019105', '52152019202', '52152019205', '52152019302', '52152019305', '52152019402', '52152019405',
    '52343000305', '52343000360', '52343000405', '52343000460', '52343000505', '52343000560', '52343000605',
    '52343000660', '52343000705', '52343000760', '52343000860', '52343003830', '52343003899', '52343003930',
    '52343003999', '52343004030', '52343004099', '52343004130', '52343004199', '52343004230', '52343004299',
    '52343004330', '52343004399', '52536016201', '52536016401', '52536016801', '52536017001', '52544036901',
    '52544036910', '52544037001', '52544037101', '52544037201', '52544049401', '52544049501', '52544049601',
    '52544049701', '52544070601', '52544070705', '52544070801', '52544070901', '52544070905', '52544081534',
    '52817016060', '52817016160', '52817016260', '52817016360', '52817016460', '52817060138', '52959021960',
    '52959029100', '52959035506', '52959035512', '52959039115', '52959047602', '52959047610', '52959047615',
    '52959047620', '52959047624', '52959047630', '52959047660', '52959051110', '52959051115', '52959051810',
    '52959057930', '52959060430', '52959060530', '52959091630', '52959091660', '52959094060', '52959094130',
    '52959094160', '52959106500', '53150041501', '53150041510', '53150042201', '53150042205', '53150048501',
    '53150048505', '53150048901', '53150048905', '53217008202', '53217008230', '53217008260', '53217008290',
    '53217008302', '53217008330', '53217008360', '53217008390', '53217008430', '53217008460', '53217008490',
    '53217008530', '53217008560', '53217008590', '53265024312', '53265024412', '53265024512', '53265044451',
    '53265044456', '53265054451', '53265054456', '53265064456', '53489014801', '53489014810', '53489014901',
    '53489014910', '53489015001', '53489015010', '53489050001', '53489050002', '53489050003', '53489050005',
    '53489050006', '53489050010', '53489050060', '53746008230', '53746087930', '53746088030', '53746088130',
    '53746088230', '54348011415', '54348011630', '54348012560', '54348098910', '54569035000', '54569035001',
    '54569035002', '54569035003', '54569035005', '54569035100', '54569035101', '54569035200', '54569035201',
    '54569035202', '54569035203', '54569035300', '54569035301', '54569035302', '54569035500', '54569035501',
    '54569035502', '54569035504', '54569187901', '54569208900', '54569237900', '54569288302', '54569395501',
    '54569414001', '54569472000', '54569472001', '54569472002', '54569569101', '54569569201', '54569569301',
    '54569570700', '54569638400', '54569647300', '54569647301', '54569659600', '54569659601', '54569659700',
    '54569659800', '54569659900', '54569660000', '54569660100', '54569660200', '54569669800', '54569673100',
    '54569675500', '54569676600', '54569677400', '54569677500', '54569834500', '54569885801', '54569885802',
    '54569901600', '54569902700', '54569903000', '54569903800', '54569904600', '54569904800', '54569904900',
    '54569905000', '54569905500', '54569905600', '54569907400', '54569907900', '54569908000', '54569908900',
    '54569909000', '54569909200', '54569909600', '54569911100', '54569911200', '54569911900', '54569913300',
    '54569913600', '54569914000', '54569914100', '54738055001', '54738055002', '54738055101', '54738055102',
    '54738055201', '54738055202', '54738055301', '54738055302', '54807082001', '54807082101', '54807082201',
    '54807082301', '54807082401', '54838050115', '54838050140', '54838057059', '54838057070', '54868006700',
    '54868006704', '54868006705', '54868009101', '54868009102', '54868009103', '54868012402', '54868012403',
    '54868012502', '54868012503', '54868012504', '54868026100', '54868062200', '54868062202', '54868108102',
    '54868108200', '54868108201', '54868108202', '54868108203', '54868108204', '54868108205', '54868108206',
    '54868128402', '54868135200', '54868135401', '54868148301', '54868182800', '54868182802', '54868183200',
    '54868183202', '54868183203', '54868215600', '54868215601', '54868229600', '54868229601', '54868229602',
    '54868229603', '54868230200', '54868230202', '54868230300', '54868230600', '54868232700', '54868234300',
    '54868234700', '54868235601', '54868235800', '54868246400', '54868257000', '54868257001', '54868268401',
    '54868268600', '54868268701', '54868268702', '54868288900', '54868288901', '54868311200', '54868311201',
    '54868331100', '54868345900', '54868351200', '54868351201', '54868351301', '54868351302', '54868351400',
    '54868351500', '54868392700', '54868394100', '54868413700', '54868425400', '54868425401', '54868425500',
    '54868425501', '54868425700', '54868425701', '54868425702', '54868425703', '54868425704', '54868427200',
    '54868427201', '54868454400', '54868472100', '54868472101', '54868472102', '54868472103', '54868472104',
    '54868487400', '54868496100', '54868496101', '54868496102', '54868496103', '54868496104', '54868520200',
    '54868533600', '54868548400', '54868548401', '54868548500', '54868558100', '54868558101', '54868558102',
    '54868558103', '54868560500', '54868560601', '54868580000', '54868591800', '54868591801', '54868608200',
    '54868620100', '54868620101', '54868624300', '54868631700', '55045112602', '55045112603', '55045112604',
    '55045112606', '55045112607', '55045112608', '55045114006', '55045169608', '55045203108', '55045203208',
    '55045207403', '55045207404', '55045207407', '55045240002', '55045353401', '55048010530', '55048035190',
    '55048054930', '55048055030', '55048055130', '55048055230', '55048055330', '55048075130', '55048075260',
    '55048075360', '55048075460', '55048075560', '55048075660', '55111016301', '55111016305', '55111016330',
    '55111016378', '55111016405', '55111016430', '55111016505', '55111016530', '55111016605', '55111016630',
    '55111016701', '55111016705', '55111016730', '55111016778', '55111016801', '55111016805', '55111016830',
    '55111016860', '55111016878', '55111016901', '55111016905', '55111018601', '55111018901', '55111019060',
    '55111020105', '55111020160', '55111020205', '55111020260', '55111020305', '55111020360', '55111020405',
    '55111020460', '55111020505', '55111020560', '55111020660', '55111020781', '55111020881', '55111020981',
    '55111024901', '55111024905', '55111025601', '55111025605', '55111025630', '55111025660', '55111025678',
    '55111025681', '55111025690', '55111025701', '55111025705', '55111025730', '55111025760', '55111025778',
    '55111025781', '55111025790', '55111025801', '55111025805', '55111025830', '55111025860', '55111025878',
    '55111025881', '55111025890', '55111025901', '55111025905', '55111025930', '55111025960', '55111025978',
    '55111025981', '55111025990', '55111026279', '55111026281', '55111026379', '55111026381', '55111026479',
    '55111026481', '55111026579', '55111026581', '55111047081', '55111047181', '55111057930', '55111060601',
    '55150026705', '55150030801', '55150030810', '55150031801', '55150031825', '55150031901', '55150031925',
    '55150036001', '55150036025', '55154018000', '55154263400', '55154335900', '55154337900', '55154338000',
    '55154356600', '55154356800', '55154359304', '55154359307', '55154359404', '55154359407', '55154359504',
    '55154359507', '55154505900', '55154688100', '55154688900', '55154707605', '55154735004', '55154735007',
    '55154735104', '55154735107', '55154735204', '55154735207', '55154737504', '55154737507', '55154737604',
    '55154737607', '55154788100', '55154789400', '55154809200', '55154955305', '55289003304', '55289003310',
    '55289003397', '55289011397', '55289011902', '55289011906', '55289015797', '55289018517', '55289018730',
    '55289021330', '55289022404', '55289022406', '55289022410', '55289022412', '55289022415', '55289022420',
    '55289022497', '55289025130', '55289044730', '55289046330', '55289046530', '55289049130', '55289049930',
    '55289051930', '55289056630', '55289056810', '55289056812', '55289056820', '55289056830', '55289087230',
    '55390007701', '55390007710', '55390014701', '55390014710', '55390041201', '55390041205', '55390041301',
    '55390041305', '55390042201', '55390042205', '55390042301', '55390042305', '55390044701', '55390044710',
    '55390046505', '55700001714', '55700001730', '55700001760', '55700001790', '55700005330', '55700005414',
    '55700005514', '55700005560', '55700006330', '55700008260', '55700008430', '55700008490', '55700008514',
    '55700008530', '55700008590', '55700010160', '55700010730', '55700010814', '55700010830', '55700013714',
    '55700014430', '55700015630', '55700015660', '55700039230', '55700039930', '55700057130', '55700066530',
    '55700074330', '55700080930', '55700083330', '55700086230', '55700089760', '55700090330', '55700090390',
    '55700092730', '55700094130', '55700094190', '55887022012', '55887027230', '55887027260', '55887027290',
    '55887039530', '55887039560', '55887039590', '55887061912', '55887061930', '57664021188', '57664024188',
    '57664034513', '57664034588', '57664034713', '57664034788', '57844051011', '57844051055', '57866018901',
    '57866104201', '57866387801', '57866387901', '57866388001', '57866388002', '57866388101', '57866413201',
    '57866413202', '57866413203', '57866413301', '57866413302', '57866413303', '57866440501', '57866440502',
    '57866440503', '57866440504', '57866440601', '57866440602', '57866440603', '57866440604', '57866440701',
    '57866440702', '57866440703', '57866440704', '57866440801', '57866440802', '57866440803', '57866440804',
    '57866443701', '57866443702', '57866443703', '57866443801', '57866443802', '57866443803', '57866443901',
    '57866443902', '57866443903', '57866464203', '57866464301', '57866464401', '57866629801', '57866629901',
    '57866629902', '57866629903', '58016002900', '58016002930', '58016002960', '58016002990', '58016004600',
    '58016004630', '58016004660', '58016004690', '58016004900', '58016004930', '58016004960', '58016004990',
    '58016005000', '58016005030', '58016005060', '58016005090', '58016005400', '58016005430', '58016005460',
    '58016005490', '58016007300', '58016007330', '58016007360', '58016007390', '58016007800', '58016007830',
    '58016007860', '58016007890', '58016032600', '58016032612', '58016032620', '58016032630', '58016032660',
    '58016032690', '58016068400', '58016070600', '58016070602', '58016070603', '58016070630', '58016070660',
    '58016070690', '58016650601', '58016869101', '58151013781', '58657070001', '58657070101', '58657070201',
    '58657070301', '58657070310', '58657070401', '58657070501', '58657090001', '58657090101', '58657090201',
    '58657090301', '58657090401', '58657090501', '58657090503', '58864003815', '58864003830', '58864022215',
    '58864064442', '58864070201', '58864070215', '58864070430', '58864073142', '58864073830', '58864073860',
    '58864076815', '58864080240', '58864082215', '58864082230', '58864083115', '58864083930', '58864084230',
    '58864086615', '58864088830', '58864089630', '58864095830', '58864095930', '58864096030', '58864096130',
    '58864096230', '58864096430', '58864096815', '59148000613', '59148000635', '59148000713', '59148000735',
    '59148000813', '59148000835', '59148000913', '59148000935', '59148001013', '59148001035', '59148001113',
    '59148001135', '59148001215', '59148001315', '59148001665', '59148001870', '59148001871', '59148001970',
    '59148001971', '59148002961', '59148002972', '59148002985', '59148003061', '59148003072', '59148003085',
    '59148003161', '59148003172', '59148003185', '59148003261', '59148003272', '59148003285', '59148003361',
    '59148003372', '59148003385', '59148003461', '59148003472', '59148003485', '59148003513', '59148003607',
    '59148003613', '59148003707', '59148003713', '59148003807', '59148003813', '59148003907', '59148003913',
    '59148004007', '59148004013', '59148004207', '59148004414', '59148004580', '59148007280', '59148010280',
    '59148011480', '59148011492', '59148064023', '59148064123', '59417040171', '59417040271', '59417040471',
    '59651011055', '59651026001', '59651026101', '59651026148', '59651026201', '59651026248', '59651026301',
    '59651026348', '59651026401', '59651026448', '59651056701', '59651056801', '59651056899', '59651056901',
    '59651056999', '59651057001', '59651057099', '59651057101', '59651057199', '59651068601', '59651068701',
    '59651068801', '59651068805', '59651068901', '59651068905', '59651078901', '59651078999', '59651079001',
    '59651079099', '59651079101', '59651079199', '59651079201', '59651079299', '59651079301', '59651079399',
    '59651079401', '59651079499', '59746001022', '59746001032', '59746002022', '59746002032', '59746003022',
    '59746004022', '59746005022', '59746011306', '59746011310', '59746011506', '59746011510', '59746022105',
    '59746022160', '59746022205', '59746022260', '59746022305', '59746022360', '59746022405', '59746022460',
    '59746022505', '59746022560', '59746022605', '59746022660', '59746030612', '59746030632', '59746030712',
    '59746030732', '59746030812', '59746030832', '59746030912', '59746030932', '59762010501', '59762010601',
    '59762010701', '59762010801', '59762010901', '59762011001', '59762100601', '59762100801', '59762101201',
    '59762101401', '59762109101', '59762109106', '59762200101', '59762200201', '59762200301', '59762200401',
    '59762200402', '59762201201', '59762201206', '59762288801', '59762288806', '60219167301', '60219167307',
    '60219167401', '60219167407', '60219167501', '60219167507', '60219167601', '60219167607', '60219167801',
    '60219167901', '60219168001', '60219168101', '60219203801', '60219203901', '60346027104', '60346027112',
    '60346027115', '60346043410', '60346049302', '60346049303', '60346049306', '60346049312', '60346058612',
    '60346058644', '60346081930', '60346082030', '60346082130', '60346082230', '60346083430', '60346083530',
    '60346083830', '60346083930', '60346084130', '60346084230', '60346084330', '60346086010', '60346086015',
    '60346086025', '60346086030', '60346095012', '60346098030', '60429004230', '60429004290', '60429004330',
    '60429004390', '60429008760', '60429008860', '60429008890', '60429008960', '60429009060', '60429015360',
    '60429015460', '60429016202', '60429019218', '60429019230', '60429019260', '60429019290', '60429019318',
    '60429019330', '60429019360', '60429019390', '60429019430', '60429037101', '60429037110', '60429037201',
    '60429037210', '60429037301', '60429037401', '60429037560', '60429037601', '60429037630', '60429041301',
    '60429041310', '60429041401', '60429041410', '60429041501', '60429041510', '60429041601', '60429041610',
    '60429041701', '60429041710', '60429041801', '60429041810', '60429044630', '60429044730', '60429044830',
    '60429044930', '60429045030', '60429045130', '60429062010', '60429062030', '60429062101', '60429062110',
    '60429062130', '60429062210', '60429062230', '60429062310', '60429062330', '60429062410', '60429062430',
    '60429062510', '60429062530', '60429076560', '60429076660', '60429076760', '60429076860', '60429098901',
    '60429099001', '60429099005', '60505038001', '60505040405', '60505066402', '60505070201', '60505070301',
    '60505072703', '60505252806', '60505252906', '60505253006', '60505253106', '60505258400', '60505258405',
    '60505258406', '60505258500', '60505258505', '60505258506', '60505258600', '60505258605', '60505258606',
    '60505258700', '60505258705', '60505258706', '60505258800', '60505258805', '60505258806', '60505258900',
    '60505258906', '60505267303', '60505267308', '60505267403', '60505267408', '60505267503', '60505267508',
    '60505267603', '60505267608', '60505267703', '60505267708', '60505307503', '60505307508', '60505311000',
    '60505311003', '60505311008', '60505311100', '60505311103', '60505311108', '60505311200', '60505311203',
    '60505311208', '60505311300', '60505311303', '60505311308', '60505311400', '60505311403', '60505311408',
    '60505313001', '60505313008', '60505313201', '60505313208', '60505313301', '60505313308', '60505313501',
    '60505313508', '60505313706', '60505313901', '60505314000', '60505314003', '60505314008', '60505327500',
    '60505327503', '60505327508', '60505327600', '60505327603', '60505327608', '60505327700', '60505327703',
    '60505327708', '60505327800', '60505327803', '60505327808', '60505476801', '60505476901', '60505477001',
    '60505477101', '60505602002', '60505602102', '60687015711', '60687015721', '60687015794', '60687016101',
    '60687016111', '60687016801', '60687016811', '60687016865', '60687017901', '60687017911', '60687017965',
    '60687018611', '60687018621', '60687019111', '60687019121', '60687019194', '60687020211', '60687020221',
    '60687020294', '60687020811', '60687020821', '60687021311', '60687021321', '60687021394', '60687021911',
    '60687021921', '60687032701', '60687032711', '60687033801', '60687033811', '60687034901', '60687034911',
    '60687036001', '60687036011', '60687037101', '60687037111', '60687038201', '60687038211', '60687039301',
    '60687039311', '60687040401', '60687040411', '60687041501', '60687041511', '60687041901', '60687041911',
    '60687042601', '60687042611', '60687043001', '60687043011', '60687043065', '60687044101', '60687044111',
    '60687045201', '60687045211', '60687045901', '60687045911', '60687046301', '60687046311', '60687047001',
    '60687047011', '60687054801', '60687054811', '60687074711', '60687074721', '60687074901', '60687074911',
    '60687075811', '60687075821', '60687076101', '60687076111', '60687076911', '60687076994', '60687078011',
    '60687078021', '60687079917', '60760069130', '60760076230', '60760076330', '60760076430', '60760086630',
    '61269063030', '61269063130', '61269063230', '61269063330', '61269063430', '61269063530', '61269064020',
    '61269065035', '61269065135', '61269065235', '61269065335', '61269066020', '61269066120', '61269066220',
    '61874011507', '61874011511', '61874011517', '61874011520', '61874011530', '61874013007', '61874013011',
    '61874013020', '61874013030', '61874014507', '61874014530', '61874016007', '61874016030', '61874017008',
    '61919008430', '61919008460', '61919013330', '61919051930', '61919053230', '61919057260', '61919065330',
    '61919090830', '61919091160', '62135041590', '62135041690', '62135041890', '62135041990', '62135042090',
    '62135042190', '62135042290', '62135042390', '62135042490', '62135049260', '62135049360', '62135060060',
    '62135060160', '62135060260', '62135060360', '62135060460', '62135060560', '62135079990', '62135090451',
    '62135092943', '62135093490', '62135093690', '62135093890', '62135093990', '62135099160', '62135099260',
    '62135099360', '62135099460', '62269027524', '62269027624', '62269027824', '62332009710', '62332009730',
    '62332009731', '62332009771', '62332009791', '62332009810', '62332009830', '62332009831', '62332009871',
    '62332009891', '62332009910', '62332009930', '62332009931', '62332009971', '62332009991', '62332010010',
    '62332010030', '62332010031', '62332010071', '62332010091', '62332010110', '62332010130', '62332010131',
    '62332010171', '62332010191', '62332010210', '62332010230', '62332010231', '62332010271', '62332010291',
    '62332010330', '62332010430', '62332019831', '62332019860', '62332019931', '62332019960', '62332049410',
    '62332049430', '62332049471', '62332049490', '62332049491', '62332049510', '62332049530', '62332049571',
    '62332049590', '62332049591', '62332049610', '62332049630', '62332049671', '62332049690', '62332049691',
    '62332049710', '62332049730', '62332049771', '62332049790', '62332049791', '62332049810', '62332049830',
    '62332049871', '62332049890', '62332049891', '62332054410', '62332054431', '62332054460', '62332073510',
    '62332073531', '62332073591', '62332073610', '62332073631', '62332073691', '62332073710', '62332073731',
    '62332073791', '62332073810', '62332073831', '62332073891', '62332073910', '62332073931', '62332073991',
    '62332078831', '62332078871', '62332078931', '62332078971', '62332079031', '62332079071', '62332079131',
    '62332079171', '62332080330', '62332080430', '62332080530', '62332080630', '62559098130', '62584033001',
    '62584033011', '62584033101', '62584033111', '62584072433', '62584072533', '62584072633', '62584072733',
    '62584081701', '62584081711', '62584082001', '62584082011', '62584089801', '62584089811', '62584089901',
    '62584089911', '62584090201', '62584090211', '62584090301', '62584090311', '62682702701', '62682703101',
    '62682704601', '62682705903', '62682706003', '62756055118', '62756055183', '62756055188', '62756055218',
    '62756055283', '62756055288', '62756055318', '62756055383', '62756055388', '62756055418', '62756055483',
    '62756055488', '62756055518', '62756055583', '62756055588', '62756055618', '62756055683', '62756055688',
    '62756075164', '62756075464', '62756075564', '62756075764', '62991112201', '62991112202', '62991112203',
    '62991142501', '63090010030', '63090017060', '63090034030', '63187016830', '63187016860', '63187021930',
    '63187021960', '63187021990', '63187026430', '63187026930', '63187026960', '63187026990', '63187034006',
    '63187034030', '63187034060', '63187034090', '63187036430', '63187036460', '63187036490', '63187041860',
    '63187042930', '63187043130', '63187043160', '63187043190', '63187043930', '63187043960', '63187043990',
    '63187044830', '63187044860', '63187044890', '63187045203', '63187045230', '63187045330', '63187057830',
    '63187057860', '63187057890', '63187064230', '63187064260', '63187064290', '63187084203', '63187084403',
    '63187084430', '63187084460', '63187084490', '63187087730', '63187096530', '63187096560', '63187096590',
    '63304008301', '63304008310', '63304011401', '63304011410', '63304012201', '63304012210', '63304014301',
    '63304014310', '63304018501', '63304018510', '63304058901', '63304059001', '63304064305', '63304064317',
    '63304064330', '63304064369', '63304064405', '63304064417', '63304064430', '63304064469', '63304094905',
    '63304094917', '63304094930', '63304095005', '63304095017', '63304095030', '63304095105', '63304095117',
    '63304095130', '63323027205', '63323027255', '63323028110', '63323046901', '63323046905', '63323046951',
    '63323047101', '63323047105', '63323047141', '63323047151', '63323047155', '63323047400', '63323047401',
    '63323047410', '63323047491', '63370019825', '63370019835', '63370019845', '63402030204', '63402030210',
    '63402030230', '63402030250', '63402030290', '63402030401', '63402030404', '63402030410', '63402030430',
    '63402030450', '63402030490', '63402030601', '63402030604', '63402030610', '63402030630', '63402030650',
    '63402030690', '63402030801', '63402030804', '63402030810', '63402030830', '63402030850', '63402030890',
    '63402031204', '63402031210', '63402031230', '63402031250', '63402031290', '63481007270', '63481007370',
    '63481007470', '63481007670', '63481007770', '63481046004', '63629133501', '63629133502', '63629133503',
    '63629133504', '63629133505', '63629184101', '63629184102', '63629184103', '63629184104', '63629223701',
    '63629224801', '63629224901', '63629225001', '63629225101', '63629225201', '63629225301', '63629228301',
    '63629228401', '63629232601', '63629235901', '63629236001', '63629236101', '63629236201', '63629247801',
    '63629247901', '63629248001', '63629248101', '63629248201', '63629329101', '63629329102', '63629330201',
    '63629330202', '63629331901', '63629331902', '63629331903', '63629333101', '63629333102', '63629333103',
    '63629333104', '63629335501', '63629335502', '63629337801', '63629337802', '63629337803', '63629337804',
    '63629337805', '63629337901', '63629337902', '63629337903', '63629337904', '63629338001', '63629338002',
    '63629338003', '63629338004', '63629338601', '63629338602', '63629338604', '63629338701', '63629338702',
    '63629338703', '63629338704', '63629363301', '63629363302', '63629462001', '63629477601', '63629477602',
    '63629477603', '63629477604', '63629477605', '63629477606', '63629484101', '63629484102', '63629484103',
    '63629484104', '63629484105', '63629493902', '63629493903', '63629493904', '63629496401', '63629496402',
    '63629496403', '63629496404', '63629496405', '63629594401', '63629691601', '63629691602', '63629691603',
    '63629691604', '63629699901', '63629700301', '63629700302', '63629700303', '63629700304', '63629701701',
    '63629710801', '63629710802', '63629710803', '63629710804', '63629710805', '63629710806', '63629711601',
    '63629711602', '63629711603', '63629711604', '63629711605', '63629777401', '63629815001', '63629815002',
    '63629844401', '63629871401', '63629871701', '63629871801', '63629871901', '63629927001', '63629927101',
    '63629927201', '63629927301', '63629927401', '63629927501', '63739000532', '63739006933', '63739007010',
    '63739007410', '63739007833', '63739012001', '63739012002', '63739012003', '63739012010', '63739012015',
    '63739012101', '63739012102', '63739012103', '63739012110', '63739012115', '63739012201', '63739012202',
    '63739012203', '63739012210', '63739012215', '63739012301', '63739012302', '63739012303', '63739012310',
    '63739012315', '63739041310', '63739050832', '63739054610', '63739054710', '63739066510', '63739066632',
    '63739067710', '63739069010', '63739098832', '63874049001', '63874049006', '63874049008', '63874049010',
    '63874049012', '63874049015', '63874049020', '63874049028', '63874049030', '63874049060', '63874049301',
    '63874049312', '63874049314', '63874049315', '63874049320', '63874049328', '63874049330', '63874049390',
    '63874049401', '63874049410', '63874049412', '63874049414', '63874049415', '63874049420', '63874049421',
    '63874049424', '63874049428', '63874049430', '63874049440', '63874049445', '63874049460', '63874052506',
    '63874052510', '63874052512', '63874052515', '63874052520', '63874052530', '63874064601', '63874064612',
    '63874064614', '63874064615', '63874064620', '63874064628', '63874064630', '63874064660', '63874065610',
    '63874065614', '63874065615', '63874065620', '63874065630', '63874065660', '63874069601', '63874069610',
    '63874069612', '63874069614', '63874069615', '63874069620', '63874069621', '63874069624', '63874069628',
    '63874069630', '63874069640', '63874069660', '63874083010', '63874083014', '63874083060', '63874100401',
    '63874100606', '63874100701', '63874100706', '63874100806', '64181004600', '64376040340', '64380017202',
    '64380017302', '64380017402', '64380017502', '64597010110', '64597010210', '64597010410', '64679055302',
    '64679055304', '64679055402', '64679055404', '64679055502', '64679055504', '64679055702', '64679055704',
    '64679057102', '64679057104', '64679057202', '64679057204', '64679069201', '64679099102', '64679099104',
    '64679099202', '64679099204', '64679099302', '64679099304', '64679099402', '64679099404', '64720022810',
    '64720022910', '64720023010', '64850089001', '64850089101', '64850089201', '64850089301', '64980029001',
    '64980029101', '64980029201', '64980029301', '65145016710', '65145016810', '65145016901', '65162008203',
    '65162008209', '65162008250', '65162028003', '65162028009', '65162028103', '65162028109', '65162028203',
    '65162028209', '65162028303', '65162028309', '65162043106', '65162067384', '65162087903', '65162087909',
    '65162087950', '65162088003', '65162088009', '65162088050', '65162088103', '65162088109', '65162088150',
    '65162088203', '65162088209', '65162088250', '65162089374', '65162089603', '65162089609', '65162089611',
    '65162089650', '65162089703', '65162089709', '65162089711', '65162089750', '65162089803', '65162089809',
    '65162089811', '65162089850', '65162089903', '65162089909', '65162089911', '65162089950', '65162090103',
    '65162090109', '65162090111', '65162090150', '65162090203', '65162090209', '65162090211', '65162090250',
    '65219012801', '65219013002', '65757040101', '65757040103', '65757040201', '65757040203', '65757040301',
    '65757040303', '65757040401', '65757040403', '65757050003', '65757065142', '65757065144', '65757065242',
    '65757065244', '65757065342', '65757065344', '65757065442', '65757065444', '65841062601', '65841062610',
    '65841062701', '65841062710', '65841062801', '65841062806', '65841066501', '65841066505', '65841066506',
    '65841066510', '65841066514', '65841066516', '65841066601', '65841066605', '65841066606', '65841066610',
    '65841066614', '65841066616', '65841066701', '65841066705', '65841066706', '65841066710', '65841066714',
    '65841066716', '65841066801', '65841066805', '65841066806', '65841066810', '65841066814', '65841066816',
    '65841066901', '65841066905', '65841066906', '65841066910', '65841066914', '65841066916', '65841067001',
    '65841067005', '65841067006', '65841067010', '65841067014', '65841067016', '65841083701', '65841083710',
    '65841083777', '65841083801', '65841083810', '65841083877', '65841083901', '65841083910', '65841083977',
    '65862011905', '65862011960', '65862012005', '65862012060', '65862012105', '65862012160', '65862012205',
    '65862012260', '65862012305', '65862012360', '65862012460', '65862016701', '65862016730', '65862048901',
    '65862048910', '65862048999', '65862049001', '65862049010', '65862049099', '65862049101', '65862049110',
    '65862049199', '65862049201', '65862049210', '65862049299', '65862049301', '65862049310', '65862049399',
    '65862049401', '65862049410', '65862049460', '65862049499', '65862049501', '65862049505', '65862049510',
    '65862056101', '65862056110', '65862056130', '65862056199', '65862056201', '65862056210', '65862056230',
    '65862056299', '65862056301', '65862056305', '65862056310', '65862056330', '65862056399', '65862056401',
    '65862056410', '65862056430', '65862056499', '65862056501', '65862056510', '65862056530', '65862056599',
    '65862056601', '65862056605', '65862056610', '65862056630', '65862056699', '65862065603', '65862065703',
    '65862065710', '65862065803', '65862065903', '65862066101', '65862066105', '65862066130', '65862066178',
    '65862066201', '65862066205', '65862066230', '65862066278', '65862066301', '65862066305', '65862066330',
    '65862066378', '65862066401', '65862066405', '65862066430', '65862066478', '65862066501', '65862066505',
    '65862066530', '65862066578', '65862066601', '65862066605', '65862066630', '65862066678', '65862070260',
    '65862070280', '65862070299', '65862070360', '65862070380', '65862070399', '65862070460', '65862070480',
    '65862070499', '65862070560', '65862070580', '65862070599', '65862084401', '65862084405', '65862084478',
    '65862084501', '65862084505', '65862084578', '65862084601', '65862084605', '65862084678', '65862084701',
    '65862084705', '65862084778', '65862087301', '65862087305', '65862087360', '65862087401', '65862087405',
    '65862087460', '65862087501', '65862087505', '65862087560', '65862087601', '65862087605', '65862087660',
    '65862087701', '65862087705', '65862087760', '65862095305', '65862095330', '65862095390', '65862095405',
    '65862095430', '65862095490', '65862095505', '65862095530', '65862095590', '65862095605', '65862095630',
    '65862095690', '65862095705', '65862095730', '65862095790', '66105012301', '66105012303', '66105012306',
    '66105012309', '66105012315', '66105012401', '66105012403', '66105012406', '66105012409', '66105012415',
    '66105012501', '66105012503', '66105012506', '66105012509', '66105012515', '66105013203', '66105013206',
    '66105013209', '66105013215', '66105013245', '66105013301', '66105013303', '66105013306', '66105013309',
    '66105013315', '66105013345', '66105014001', '66105014003', '66105014006', '66105014009', '66105014010',
    '66105014101', '66105014103', '66105014106', '66105014109', '66105014110', '66105014201', '66105014203',
    '66105014206', '66105014209', '66105014210', '66105015503', '66105015506', '66105015509', '66105015515',
    '66105015545', '66105055401', '66105055403', '66105055406', '66105055409', '66105055415', '66116022620',
    '66213011510', '66213011710', '66213020012', '66267017602', '66267027112', '66267031830', '66267084730',
    '66336015003', '66336015006', '66336015066', '66336043406', '66336043410', '66336082015', '66336082030',
    '66336082130', '66336092106', '66336092110', '66336092115', '66336092130', '66336092160', '66689073505',
    '66794024942', '66794025042', '66993004705', '66993004730', '66993004805', '66993004830', '66993004905',
    '66993004930', '66993005005', '66993005030', '66993005105', '66993005130', '66993005205', '66993005230',
    '66993005330', '66993005430', '66993005530', '66993005630', '66993046005', '66993046030', '66993046105',
    '66993046130', '66993046205', '66993046230', '66993046305', '66993046330', '66993046405', '66993046430',
    '66993046505', '66993046530', '66993046630', '66993046730', '66993046830', '66993046930', '66993068030',
    '66993068130', '66993068230', '66993068330', '66993068430', '66993068530', '66993068638', '66993068651',
    '66993068738', '66993068751', '66993068838', '66993068851', '66993068938', '66993068951', '66993080502',
    '66993081002', '66993081005', '67046003803', '67046005303', '67046100903', '67046101403', '67046103803',
    '67046108003', '67046109803', '67046110303', '67046114903', '67046119003', '67046125503', '67046126603',
    '67046139603', '67046144003', '67046147803', '67046147903', '67046148503', '67046149603', '67046149803',
    '67046153903', '67046154203', '67046154403', '67046154703', '67046154803', '67046155003', '67046156303',
    '67046156503', '67046156703', '67046158303', '67046160303', '67046201003', '67046202903', '67046203103',
    '67046205003', '67184057301', '67296146201', '67296166803', '67296191503', '67296206701', '67457035959',
    '67457038100', '67457038158', '67457038200', '67457038258', '67457040900', '67457040913', '67457041000',
    '67457041013', '67457042600', '67457042612', '67457064002', '67457064099', '67544006430', '67544006453',
    '67544006715', '67544006730', '67544006745', '67544006748', '67544006760', '67544006789', '67544015530',
    '67544015553', '67544015560', '67544016730', '67544019615', '67544019630', '67544019645', '67544019653',
    '67544019660', '67544019682', '67544019688', '67544019699', '67544021015', '67544021030', '67544021045',
    '67544021060', '67544021065', '67544021130', '67544021160', '67544024830', '67544024930', '67544028130',
    '67544028153', '67544028182', '67544028199', '67544039206', '67544075830', '67544093112', '67877017201',
    '67877017210', '67877017230', '67877017232', '67877017235', '67877017285', '67877017301', '67877017310',
    '67877017330', '67877017332', '67877017335', '67877017385', '67877017401', '67877017410', '67877017430',
    '67877017432', '67877017435', '67877017485', '67877017501', '67877017510', '67877017530', '67877017532',
    '67877017535', '67877017585', '67877017601', '67877017610', '67877017630', '67877017632', '67877017635',
    '67877017685', '67877017701', '67877017710', '67877017730', '67877017735', '67877017737', '67877017785',
    '67877024201', '67877024210', '67877024233', '67877024238', '67877024501', '67877024533', '67877024538',
    '67877024601', '67877024610', '67877024633', '67877024638', '67877024710', '67877024733', '67877024738',
    '67877024760', '67877024801', '67877024810', '67877024833', '67877024838', '67877024901', '67877024910',
    '67877024933', '67877024938', '67877025001', '67877025010', '67877025033', '67877025038', '67877043001',
    '67877043003', '67877043005', '67877043032', '67877043038', '67877043101', '67877043103', '67877043105',
    '67877043132', '67877043138', '67877043201', '67877043203', '67877043205', '67877043232', '67877043238',
    '67877043301', '67877043303', '67877043305', '67877043332', '67877043338', '67877043401', '67877043403',
    '67877043405', '67877043438', '67877043501', '67877043503', '67877043505', '67877043538', '67877063805',
    '67877063830', '67877063838', '67877063890', '67877063905', '67877063930', '67877063938', '67877063990',
    '67877064005', '67877064030', '67877064038', '67877064090', '67877064105', '67877064130', '67877064138',
    '67877064190', '67877064205', '67877064230', '67877064238', '67877064290', '68001013606', '68001013706',
    '68001013806', '68001013906', '68001018000', '68001018008', '68001018100', '68001018103', '68001018200',
    '68001018203', '68001018300', '68001018303', '68001018306', '68001018400', '68001018408', '68001018500',
    '68001018508', '68001045006', '68001045106', '68001045206', '68001045306', '68001051106', '68001051206',
    '68001051306', '68001051406', '68001051506', '68001057848', '68001057859', '68001057948', '68001057959',
    '68001058041', '68001058141', '68001058148', '68001058182', '68001058241', '68001059806', '68001059906',
    '68001060006', '68001060106', '68001060206', '68001065751', '68001065756', '68001065841', '68001065852',
    '68001065941', '68071032930', '68071032960', '68071041330', '68071042830', '68071049430', '68071060815',
    '68071079215', '68071079315', '68071079415', '68071079515', '68071080730', '68071166906', '68071341809',
    '68071356303', '68071359906', '68071367609', '68071372503', '68071384803', '68071385003', '68071387303',
    '68071390604', '68071392106', '68071393109', '68071461803', '68083013702', '68083013710', '68083013802',
    '68083013810', '68083034001', '68083047601', '68083053325', '68083053425', '68084000211', '68084000221',
    '68084000311', '68084000321', '68084000411', '68084000421', '68084010309', '68084010311', '68084010409',
    '68084010411', '68084010509', '68084010511', '68084010609', '68084010611', '68084023301', '68084023311',
    '68084023401', '68084023411', '68084024901', '68084024911', '68084025011', '68084025021', '68084027001',
    '68084027011', '68084027101', '68084027111', '68084027201', '68084027211', '68084027301', '68084027311',
    '68084027401', '68084027411', '68084027701', '68084027711', '68084042001', '68084042011', '68084042101',
    '68084042111', '68084042201', '68084042211', '68084052501', '68084052511', '68084052601', '68084052611',
    '68084052701', '68084052711', '68084052801', '68084052811', '68084052901', '68084052911', '68084053001',
    '68084053011', '68084053101', '68084053111', '68084053201', '68084053211', '68084053301', '68084053311',
    '68084053401', '68084053411', '68084053501', '68084053511', '68084058109', '68084058111', '68084058209',
    '68084058211', '68084058309', '68084058311', '68084058409', '68084058411', '68084060201', '68084060211',
    '68084060701', '68084060711', '68084072301', '68084072311', '68084074001', '68084074011', '68084083011',
    '68084083021', '68084083025', '68084083095', '68084083911', '68084083921', '68084084211', '68084084221',
    '68084084225', '68084084295', '68084084601', '68084084611', '68084084621', '68084084625', '68084084695',
    '68084095001', '68084095011', '68084095025', '68084095095', '68115029800', '68115029804', '68115029812',
    '68115029815', '68115029830', '68115029860', '68115029890', '68115029912', '68115030010', '68115030030',
    '68115046915', '68115058600', '68115067060', '68115069112', '68115069415', '68115069460', '68115070815',
    '68115070830', '68115070860', '68115071000', '68115071330', '68115075815', '68115075830', '68115075845',
    '68115075860', '68115078315', '68115078330', '68115078360', '68115079430', '68115079460', '68115080330',
    '68115080360', '68115080415', '68115080430', '68115081815', '68115081830', '68115081860', '68115082715',
    '68115082760', '68115084200', '68115085615', '68115085660', '68115088600', '68115088615', '68115091200',
    '68115091215', '68115092130', '68115092160', '68115092860', '68115093015', '68115093030', '68115093045',
    '68115093060', '68180033107', '68180033207', '68180033307', '68180033407', '68180044501', '68180044503',
    '68180044601', '68180044603', '68180044701', '68180044703', '68180044801', '68180044802', '68180044901',
    '68180044902', '68180044907', '68180045001', '68180045002', '68180052306', '68180052406', '68180052506',
    '68180052606', '68180061207', '68180061307', '68180061407', '68180061507', '68180061607', '68180067006',
    '68180067106', '68180067206', '68180067306', '68180067406', '68258707001', '68258707201', '68258707301',
    '68258707501', '68258707601', '68258707703', '68258707903', '68258709001', '68258709101', '68258709201',
    '68258709301', '68258709501', '68258709601', '68258711001', '68258711101', '68258711201', '68258711301',
    '68258712001', '68258712101', '68258712103', '68258712201', '68258713401', '68258713403', '68258713501',
    '68258713503', '68258713601', '68258713603', '68258713609', '68258713701', '68258713703', '68258713801',
    '68258713803', '68258713901', '68258713903', '68258715101', '68258715201', '68258715301', '68258715409',
    '68258798206', '68258904901', '68322000101', '68322000102', '68322000103', '68322000104', '68322000201',
    '68322000202', '68322000203', '68322000204', '68382007901', '68382007910', '68382008001', '68382008006',
    '68382008010', '68382008101', '68382008106', '68382011201', '68382011205', '68382011206', '68382011210',
    '68382011214', '68382011216', '68382011301', '68382011305', '68382011306', '68382011310', '68382011314',
    '68382011316', '68382011401', '68382011405', '68382011406', '68382011410', '68382011414', '68382011416',
    '68382011501', '68382011505', '68382011506', '68382011510', '68382011514', '68382011516', '68382011601',
    '68382011605', '68382011606', '68382011610', '68382011614', '68382011616', '68382011701', '68382011705',
    '68382011706', '68382011710', '68382011714', '68382011716', '68382015406', '68382015506', '68382015606',
    '68382040701', '68382040710', '68382040777', '68382040801', '68382040810', '68382040877', '68382040901',
    '68382040910', '68382040977', '68382059101', '68382059105', '68382059130', '68382059201', '68382059205',
    '68382059230', '68382059301', '68382059305', '68382059330', '68382059401', '68382059405', '68382059430',
    '68382085901', '68382085905', '68382085906', '68382085916', '68382085977', '68382096501', '68382096505',
    '68382096506', '68382096516', '68382096577', '68382096601', '68382096605', '68382096606', '68382096616',
    '68382096677', '68382096701', '68382096705', '68382096706', '68382096716', '68382096777', '68382096801',
    '68382096805', '68382096806', '68382096816', '68382096877', '68462033601', '68462033605', '68462033614',
    '68462033701', '68462033705', '68462033714', '68462033801', '68462033805', '68462033814', '68462086101',
    '68462086110', '68462086201', '68462086210', '68462086301', '68462086310', '68462086401', '68462086410',
    '68462086501', '68462086510', '68462088901', '68462089001', '68462091401', '68462091405', '68462091414',
    '68788401203', '68788692101', '68788692102', '68788692103', '68788692106', '68788692109', '68788700601',
    '68788700602', '68788700603', '68788700606', '68788700609', '68788706301', '68788706302', '68788706303',
    '68788706306', '68788706309', '68788707601', '68788707602', '68788707603', '68788707606', '68788707609',
    '68788716103', '68788716106', '68788716109', '68788716201', '68788716202', '68788716203', '68788716206',
    '68788716209', '68788718401', '68788718403', '68788718406', '68788718408', '68788718409', '68788718501',
    '68788718503', '68788718506', '68788718508', '68788718509', '68788718601', '68788718603', '68788718606',
    '68788718608', '68788718609', '68788719501', '68788719503', '68788719506', '68788719508', '68788719509',
    '68788721103', '68788721106', '68788721109', '68788721503', '68788721506', '68788721509', '68788741201',
    '68788741203', '68788741206', '68788741208', '68788741209', '68788762801', '68788762802', '68788762803',
    '68788762805', '68788762806', '68788764003', '68788764006', '68788764009', '68788773301', '68788773302',
    '68788773303', '68788773306', '68788773309', '68788774901', '68788774902', '68788774903', '68788774906',
    '68788774909', '68788780801', '68788780802', '68788780803', '68788780806', '68788780809', '68788781301',
    '68788781303', '68788781306', '68788781308', '68788781309', '68788795001', '68788795003', '68788795006',
    '68788795008', '68788795009', '68788796001', '68788796003', '68788796006', '68788796008', '68788796009',
    '68788806501', '68788806503', '68788806506', '68788806508', '68788806590', '68788808901', '68788808902',
    '68788808903', '68788808906', '68788808909', '68788818503', '68788818506', '68788818509', '68788834803',
    '68788834806', '68788834809', '68788839001', '68788839003', '68788839006', '68788839008', '68788839009',
    '68788844403', '68788844406', '68788844409', '68788850201', '68788850202', '68788850203', '68788850206',
    '68788850209', '68788853003', '68788853006', '68788853009', '68788872203', '68788872206', '68788872209',
    '68788874501', '68788874503', '68788874506', '68788874508', '68788874509', '68788874601', '68788874603',
    '68788874606', '68788874608', '68788874609', '68788876401', '68788876403', '68788876406', '68788876408',
    '68788876409', '68788877801', '68788877803', '68788877806', '68788877808', '68788877809', '68788882301',
    '68788882303', '68788882306', '68788882308', '68788882309', '68788885901', '68788885903', '68788885906',
    '68788885908', '68788885909', '68788948701', '68788948703', '68788948706', '68788948708', '68788948709',
    '68968017201', '68968017203', '68968017301', '68968017303', '68968017401', '68968017403', '69097093702',
    '69097093802', '69097093902', '69097094102', '69097094202', '69238105401', '69238105601', '69238105801',
    '69238106001', '69238106201', '69238167801', '69238167901', '69238168001', '69238168101', '69238210805',
    '69238210806', '69238210905', '69238210906', '69238211005', '69238211006', '69238211105', '69238211106',
    '69238211205', '69238211206', '69238211305', '69238211306', '69292058001', '69292058201', '69292058401',
    '69292058601', '69292058610', '69292058801', '69292059001', '69339018103', '69339018203', '69339018303',
    '69339018403', '69339018503', '69339018603', '69367036805', '69367036860', '69367036905', '69367036960',
    '69367037005', '69367037060', '69367037105', '69367037160', '69367037205', '69367037260', '69367037305',
    '69367037360', '69367043230', '69367043330', '69367043430', '69367043530', '69452030920', '69452031020',
    '69452033813', '69452033913', '69539005734', '69539005834', '69539005934', '69539006034', '69539024534',
    '69543038030', '69543038090', '69543038130', '69543038190', '69543038230', '69543038290', '69543038330',
    '69543038390', '69543038430', '69543038490', '69543038530', '69543038590', '69809012605', '69809012705',
    '69809013005', '69809013505', '70069003001', '70069003003', '70069003005', '70069003101', '70069003105',
    '70069038101', '70069038110', '70069038201', '70069038205', '70069038301', '70069038305', '70069038310',
    '70069038401', '70069038405', '70069086610', '70069086705', '70069086801', '70121158005', '70121158007',
    '70121262505', '70121262605', '70121262705', '70121262805', '70436009301', '70436009304', '70436009401',
    '70436009404', '70436009501', '70436009504', '70436009601', '70436009604', '70436009701', '70436009704',
    '70518001600', '70518003500', '70518011000', '70518031401', '70518034600', '70518036400', '70518036402',
    '70518041600', '70518074300', '70518074301', '70518078701', '70518092100', '70518093500', '70518097000',
    '70518097003', '70518110900', '70518112500', '70518113300', '70518118200', '70518126300', '70518126301',
    '70518126900', '70518130300', '70518142101', '70518142102', '70518142103', '70518150100', '70518150200',
    '70518156800', '70518157500', '70518158200', '70518159900', '70518160400', '70518160401', '70518160500',
    '70518160800', '70518161100', '70518161102', '70518161300', '70518163100', '70518163500', '70518168100',
    '70518176400', '70518177100', '70518179200', '70518179201', '70518183501', '70518189600', '70518210201',
    '70518211300', '70518215002', '70518216300', '70518217500', '70518228102', '70518229400', '70518229401',
    '70518233701', '70518237501', '70518250800', '70518250801', '70518251400', '70518251401', '70518251402',
    '70518251500', '70518251501', '70518253600', '70518255700', '70518256500', '70518256501', '70518256700',
    '70518256701', '70518258000', '70518258400', '70518258401', '70518258404', '70518264300', '70518268000',
    '70518268200', '70518268700', '70518273600', '70518275200', '70518276500', '70518280600', '70518280601',
    '70518280602', '70518280603', '70518282000', '70518282001', '70518282002', '70518282003', '70518282500',
    '70518282501', '70518282502', '70518282700', '70518282701', '70518286900', '70518286901', '70518286902',
    '70518289700', '70518289701', '70518289702', '70518292100', '70518292101', '70518292102', '70518295000',
    '70518295800', '70518297400', '70518297401', '70518300400', '70518300401', '70518301100', '70518301101',
    '70518302100', '70518303400', '70518308600', '70518309000', '70518309001', '70518310600', '70518310800',
    '70518317500', '70518325700', '70518328000', '70518332100', '70518334800', '70518335700', '70518335701',
    '70518338000', '70518338001', '70518339100', '70518339101', '70518342900', '70518351000', '70518354900',
    '70518356800', '70518358100', '70518358101', '70518358700', '70518360800', '70518360801', '70518360900',
    '70518360901', '70518367000', '70518367400', '70518370700', '70518374100', '70518374300', '70518374700',
    '70518374701', '70518374702', '70518376000', '70518388300', '70518388301', '70518388302', '70518393300',
    '70518399200', '70518405100', '70518411200', '70518411700', '70518411701', '70518414400', '70518424000',
    '70518424100', '70518426000', '70518426700', '70518426701', '70518426800', '70518426900', '70518427300',
    '70518428500', '70518429400', '70518429500', '70518431100', '70518442600', '70518442700', '70518443000',
    '70518443001', '70518443100', '70518443700', '70518445100', '70518447500', '70518447501', '70518448400',
    '70518449100', '70710112901', '70710112904', '70710113001', '70710113004', '70710113101', '70710113104',
    '70710113201', '70710113204', '70710113301', '70710113304', '70710146101', '70710146106', '70710146109',
    '70710146201', '70710146205', '70710146301', '70710146305', '70710146401', '70710146405', '70710148801',
    '70710148805', '70710148901', '70710148905', '70710149001', '70710149005', '70710149101', '70710149105',
    '70710166701', '70710166801', '70710184907', '70710185007', '70748027013', '70748027113', '70748027213',
    '70752011407', '70756000111', '70756000112', '70756000211', '70756000212', '70756000311', '70756000312',
    '70756000411', '70756000412', '70756023611', '70756023612', '70756024211', '70756024212', '70756061510',
    '70756061533', '70756061581', '70756061605', '70756061610', '70756061681', '70756062410', '70756062485',
    '70756062505', '70756062510', '70756062585', '70771104101', '70771104104', '70771104105', '70771104201',
    '70771104204', '70771104205', '70771104301', '70771104304', '70771104305', '70771104401', '70771104404',
    '70771104405', '70771150601', '70771150604', '70771150701', '70771150704', '70771150801', '70771150804',
    '70771150901', '70771150904', '70771151001', '70771151004', '70771158101', '70771158105', '70771158201',
    '70771158205', '70771158301', '70771158305', '70771158401', '70771158405', '70771173401', '70771173403',
    '70771173404', '70771173405', '70771173409', '70771173501', '70771173503', '70771173504', '70771173505',
    '70771173509', '70771173601', '70771173603', '70771173604', '70771173605', '70771173609', '70771173701',
    '70771173703', '70771173704', '70771173705', '70771173709', '70771173801', '70771173803', '70771173804',
    '70771173805', '70771173809', '70771177807', '70771177907', '70771185106', '70771185109', '70771185201',
    '70771185205', '70771185301', '70771185305', '70771185401', '70771185405', '70860077802', '70860077810',
    '70860077841', '70954001410', '70954001420', '70954001510', '70954001520', '70954001540', '70954001610',
    '70954001620', '70954001640', '70954001710', '70954001720', '70954001740', '70954027310', '70954027410',
    '70954027510', '70954027520', '70954027610', '70954027620', '70954068810', '70954068910', '71093013502',
    '71093013602', '71093013702', '71093013802', '71093013902', '71205002603', '71205002630', '71205002660',
    '71205002690', '71205003130', '71205003160', '71205003190', '71205039230', '71205039260', '71205039290',
    '71205040130', '71205040160', '71205040190', '71205040230', '71205040260', '71205040290', '71205048030',
    '71205048060', '71205048090', '71205048730', '71205048760', '71205048790', '71205052030', '71205052060',
    '71205052090', '71205078830', '71205078860', '71205078890', '71205082630', '71205082660', '71205082690',
    '71205083700', '71205083711', '71205083730', '71205083755', '71205083760', '71205083764', '71205083772',
    '71205083778', '71205083790', '71205083800', '71205083811', '71205083830', '71205083855', '71205083860',
    '71205083864', '71205083872', '71205083878', '71205083890', '71205083900', '71205083911', '71205083930',
    '71205083955', '71205083960', '71205083964', '71205083972', '71205083978', '71205083990', '71205084000',
    '71205084011', '71205084030', '71205084055', '71205084060', '71205084064', '71205084072', '71205084078',
    '71205084090', '71205084100', '71205084111', '71205084130', '71205084155', '71205084160', '71205084164',
    '71205084172', '71205084178', '71205084190', '71205084200', '71205084211', '71205084230', '71205084255',
    '71205084260', '71205084264', '71205084272', '71205084278', '71205084290', '71205084300', '71205084311',
    '71205084330', '71205084355', '71205084360', '71205084364', '71205084372', '71205084378', '71205084390',
    '71205084400', '71205084411', '71205084430', '71205084455', '71205084460', '71205084464', '71205084472',
    '71205084478', '71205084490', '71209007301', '71209007305', '71209007310', '71209007311', '71209007401',
    '71209007405', '71209007410', '71209007411', '71209007501', '71209007505', '71209007510', '71209007511',
    '71209007601', '71209007605', '71209007610', '71209007611', '71209007701', '71209007705', '71209007710',
    '71209007711', '71209007801', '71209007805', '71209007810', '71209007811', '71247015001', '71247015010',
    '71247015101', '71247015110', '71247015201', '71247015210', '71247015301', '71247015310', '71247015401',
    '71247015410', '71247015501', '71247015510', '71288050201', '71288050202', '71288050301', '71288050302',
    '71288050405', '71335013001', '71335013002', '71335013003', '71335013004', '71335026301', '71335026302',
    '71335026303', '71335041201', '71335041202', '71335041203', '71335043201', '71335043202', '71335043203',
    '71335043204', '71335045901', '71335045902', '71335045903', '71335048501', '71335048502', '71335048503',
    '71335048504', '71335050101', '71335050102', '71335050103', '71335053401', '71335053402', '71335053403',
    '71335053404', '71335053405', '71335058501', '71335058502', '71335060901', '71335060902', '71335062601',
    '71335062602', '71335062603', '71335062604', '71335062605', '71335071401', '71335071402', '71335071403',
    '71335071404', '71335071405', '71335072902', '71335074001', '71335074002', '71335074003', '71335077201',
    '71335077202', '71335077203', '71335077204', '71335092601', '71335092602', '71335092603', '71335092604',
    '71335092605', '71335135301', '71335135302', '71335135303', '71335135304', '71335135305', '71335136201',
    '71335136202', '71335136203', '71335136204', '71335136205', '71335136301', '71335136401', '71335136402',
    '71335136403', '71335146201', '71335146202', '71335146203', '71335146204', '71335146205', '71335146206',
    '71335151301', '71335151302', '71335151303', '71335151304', '71335151305', '71335151306', '71335151501',
    '71335151502', '71335151503', '71335151504', '71335151901', '71335151902', '71335151903', '71335151904',
    '71335151905', '71335156201', '71335156202', '71335156203', '71335156204', '71335156205', '71335168201',
    '71335168202', '71335168203', '71335168204', '71335168701', '71335168702', '71335168703', '71335170901',
    '71335170902', '71335170903', '71335170904', '71335176001', '71335176002', '71335176003', '71335176004',
    '71335183201', '71335183202', '71335183203', '71335183204', '71335183205', '71335183206', '71335189201',
    '71335189202', '71335189203', '71335189204', '71335189301', '71335189302', '71335189303', '71335189304',
    '71335189305', '71335189306', '71335190301', '71335190302', '71335190303', '71335190304', '71335193501',
    '71335193502', '71335193503', '71335193504', '71335193505', '71335193506', '71335193601', '71335193602',
    '71335193603', '71335198001', '71335198002', '71335198003', '71335198004', '71335215701', '71335215702',
    '71335215703', '71335215704', '71335215705', '71335217601', '71335217602', '71335217603', '71335217604',
    '71335217605', '71335223601', '71335223602', '71335223603', '71335223604', '71335227801', '71335227802',
    '71335227803', '71335227804', '71335233301', '71335233302', '71335233303', '71335233304', '71335233305',
    '71335233306', '71335239401', '71335239402', '71335239403', '71335239404', '71335239405', '71335242201',
    '71335242202', '71335242203', '71335242204', '71335242205', '71335242801', '71335242802', '71335242803',
    '71335242804', '71335242805', '71335242806', '71335246201', '71335246202', '71335246203', '71335246204',
    '71335246205', '71335259901', '71335259902', '71335259903', '71335259904', '71335259905', '71335262701',
    '71335262702', '71335262703', '71335264101', '71335264501', '71335264502', '71335264503', '71335266701',
    '71335267901', '71335267902', '71335267903', '71335267904', '71335267905', '71335269101', '71335269102',
    '71335269103', '71335269104', '71335269105', '71335273301', '71335288001', '71335288201', '71335289301',
    '71335291201', '71335292601', '71335292901', '71335293701', '71335962301', '71335962302', '71335962303',
    '71335962304', '71335962305', '71335962701', '71335962702', '71335962703', '71335962704', '71335962705',
    '71335966101', '71335966102', '71335966103', '71335969701', '71335969702', '71335969703', '71335969704',
    '71335976101', '71335976102', '71399150006', '71399200006', '71399300006', '71399400006', '71610004530',
    '71610012718', '71610012815', '71610012816', '71610012830', '71610012853', '71610013615', '71610013616',
    '71610013630', '71610013645', '71610013653', '71610013660', '71610014030', '71610014053', '71610014060',
    '71610014118', '71610014187', '71610014515', '71610014530', '71610014545', '71610014560', '71610022630',
    '71610022653', '71610024615', '71610024630', '71610024645', '71610024653', '71610024660', '71610025915',
    '71610025930', '71610025945', '71610026415', '71610026430', '71610026445', '71610041930', '71610053887',
    '71610070215', '71610070230', '72060011040', '72060012140', '72060014230', '72060014240', '72162116201',
    '72162116301', '72162116401', '72162168301', '72162168401', '72162168501', '72162168600', '72162168601',
    '72162168701', '72162168801', '72162203702', '72162203703', '72162210900', '72162211000', '72162220401',
    '72162220501', '72162220601', '72162220701', '72162236800', '72162236905', '72162239601', '72162239602',
    '72162239701', '72162239702', '72162239801', '72162239802', '72162239901', '72162239902', '72189034030',
    '72189034060', '72189036630', '72189036660', '72189044630', '72189045530', '72189045630', '72189046530',
    '72189046630', '72189047630', '72189047730', '72189047830', '72189048130', '72189048230', '72189048330',
    '72189050330', '72189051930', '72189052560', '72189057830', '72189058630', '72189064230', '72205006491',
    '72205006499', '72205006591', '72205006599', '72205006691', '72205006699', '72205006791', '72205006799',
    '72205006891', '72205006991', '72205010001', '72205010491', '72205010591', '72205010691', '72205010791',
    '72205011205', '72205011291', '72205011305', '72205011391', '72205011405', '72205011491', '72205011505',
    '72205011591', '72205020501', '72205020507', '72205020705', '72205020730', '72205020790', '72205020805',
    '72205020830', '72205020890', '72205020905', '72205020930', '72205020990', '72205021005', '72205021030',
    '72205021090', '72205021105', '72205021130', '72205021190', '72241005105', '72241005110', '72241005111',
    '72241005122', '72241005205', '72241005210', '72241005211', '72241005222', '72241005305', '72241005310',
    '72241005311', '72241005322', '72241005405', '72241005410', '72241005411', '72241005422', '72241005505',
    '72241005510', '72241005511', '72241005522', '72241005604', '72241005610', '72241005611', '72241005622',
    '72266016001', '72266016010', '72266016041', '72266016042', '72266020410', '72526010211', '72526010311',
    '72526010411', '72526020201', '72526020301', '72526020401', '72572058001', '72572058025', '72578010606',
    '72578010678', '72578010706', '72578010778', '72578019001', '72578019005', '72578019006', '72578019101',
    '72578019105', '72578019106', '72578019201', '72578019205', '72578019206', '72578019301', '72578019305',
    '72578019306', '72603015401', '72603015402', '72603015403', '72603015501', '72603015502', '72603015503',
    '72603015601', '72603015701', '72603015702', '72603015703', '72603015801', '72603015802', '72603015901',
    '72603015902', '72603015903', '72603016801', '72603016901', '72603018101', '72603023001', '72603044501',
    '72603062101', '72603062201', '72603062301', '72603062401', '72658125301', '72658125302', '72658125303',
    '72658125401', '72658125402', '72658125403', '72658125501', '72658125502', '72658125503', '72658125601',
    '72658125602', '72658125603', '72721172505', '72721175005', '72721176005', '72721177005', '72789025560',
    '72789026503', '72789026607', '72789034190', '72789046014', '72789046114', '72789046214', '72819015703',
    '72819015803', '72819015903', '72819016003', '72843057601', '72865015305', '72865015330', '72865015405',
    '72865015430', '72865015505', '72865015530', '72865015605', '72865015630', '72865015705', '72865015730',
    '72865015805', '72865015830', '72865018005', '72865018030', '72865018105', '72865018130', '72865018205',
    '72865018230', '72865018305', '72865018330', '72865018405', '72865018430', '72865018505', '72865018530',
    '72865026401', '72865026410', '72865026490', '72865026501', '72865026505', '72865026510', '72865026590',
    '72865026601', '72865026605', '72865026610', '72865026690', '72865026701', '72865026705', '72865026790',
    '72865026801', '72865026805', '72865026860', '72865026901', '72865026905', '72865026990', '72888010020',
    '72888017347', '72888017348', '72888045701', '72888045801', '73043004825', '73043004925', '75929027303',
    '76045073701', '76045073710', '76282004401', '76282004430', '76282004501', '76282004530', '76282004601',
    '76282004630', '76282004701', '76282004730', '76282004801', '76282004830', '76282004901', '76282004930',
    '76282052230', '76282052330', '76282052430', '76282052530', '76282053430', '76420051201', '76420051210',
    '76420051220', '76420051230', '76420051260', '76420051290', '76420051301', '76420051310', '76420051320',
    '76420051330', '76420051360', '76420051390', '76420051401', '76420051410', '76420051420', '76420051430',
    '76420051460', '76420051490', '76420051601', '76420051610', '76420051620', '76420051630', '76420051660',
    '76420051690', '76420051801', '76420051810', '76420051820', '76420051830', '76420051860', '76420051890',
    '76420051901', '76420051910', '76420051920', '76420051930', '76420051960', '76420051990', '76420052201',
    '76420052210', '76420052220', '76420052230', '76420052260', '76420052290', '76483010000', '76483010001',
    '76483010002', '76483010003', '76483010004', '76483010100', '76483010101', '76483010102', '76483010103',
    '76483010104', '76483010200', '76483010201', '76483010202', '76483010203', '76483010204', '76483010300',
    '76483010301', '76483010302', '76483010303', '76483010304', '80425010703', '80425014303', '80425018403',
    '80425018603', '80425041301', '80425041302', '80425041303', '82009008805', '82009008905', '82009009005',
    '82009009105', '82009009501', '82009009610', '82009009710', '82009009801', '82804002030', '82804002060',
    '82804002090', '82804002330', '82804002360', '82804002390', '82804003430', '82804003460', '82804003490',
    '82804005130', '82804005160', '82804005190', '82804006730', '82804006760', '82804006790', '82804009430',
    '82804021530', '82804023590', '82804023690', '84677000205', '84677000305', '84677000405', '84677000505',
    '84677000605', '84677000705', '90096012101', '90096012201', '90096012301', '90096012401', '90096013101',
    '90096013201', '90096013301', '90096013401', '90096013501' }

// ------------------------------------------------------------------ Functions

define function "Coded Answer"(record ObservationScreeningAssessment, item Code):
  First(record.component Component
      where Component.code ~ item
      return all Component.value as Concept
  )

// A date without a day, such as 2026-11, cannot place a record in time, so it counts as no date.
define function "Date Answer"(record ObservationScreeningAssessment, item Code):
  "Date With Day"(date from First(record.component Component
      where Component.code ~ item
      return all Component.value as DateTime
  ))

define function "Date With Day"(value Date):
  if day from value is null then null else value

define function "Is Any Of"(answer Concept, choices List<Code>):
  answer is not null
    and exists ( (choices) Allowed where answer ~ Allowed )

// 0, 1, ... size - 1
define function "Positions"(size Integer):
  if size < 1 then List<Integer>{ }
    else ( expand { Interval[0, size - 1] } ) Unit
      return all start of Unit

// Greatest number of days an entry can precede the first record of a stay whose
// entry record is missing. Null: the entry date on the record is used as it is.
define function "Longest Days Since Entry"(isFiveDay Boolean, isOBRAAdmission Boolean, isOBRA Boolean):
  case
    when isFiveDay then 7
    when isOBRAAdmission then 13
    when isOBRA then 106
    else null
  end

define function "Tentative Entry Date"(targetDate Date, entryDate Date, longest Integer):
  case
    when longest is null then Coalesce(entryDate, targetDate)
    when entryDate between targetDate - System.Quantity { value: longest, unit: 'days' } and targetDate then entryDate
    else targetDate - System.Quantity { value: longest, unit: 'days' }
  end

// A check-all-that-apply item has one component for each box that is checked.
define function "Is Checked"(record ObservationScreeningAssessment, item Code, box Code):
  exists ( record.component Component
      where Component.code ~ item
        and (Component.value as Concept) ~ box
  )

define function "Is Reported On Assessment"(box Code):
  "Is Checked"("Target Assessment", "Section I Active diagnoses", box)
    or "Is Checked"("Prior Assessment", "Section I Active diagnoses", box)

// ---- Enrollment ----

define function "Programs Of"(plan Coverage):
  ( plan."class" Class
      where Class.type ~ "Plan class" and Class.value in "Medicare Parts"
      return all Class.value )
    union ( if "Is Any Of"(plan.type, "Medicaid Payers") then { 'Medicaid' } else List<String>{ } )

define function "Is Enrolled Each Month"(window Interval<Date>, needsDrugPlan Boolean):
  window is not null
    and not exists ( ("Months Of"(window)) MonthDates
      where not ( "Has Medicare"(MonthDates, needsDrugPlan) or "Has Medicaid Only"(MonthDates) )
    )

// Whole calendar months, from the month of the first day to the month of the last
define function "Months Of"(window Interval<Date>):
  if window is null then List<Interval<Date>>{ }
    else ( "Positions"((difference in months between start of window and end of window) + 1) ) Position
      let first: Date(year from start of window, month from start of window, 1) + System.Quantity { value: Position, unit: 'months' }
      return all Interval[first, first + 1 month - 1 day]

// Any day in the month counts.
define function "Is Enrolled In"(program String, monthDates Interval<Date>):
  exists ( "Enrollment" Period
      where Period.program = program
        and Period.dates overlaps monthDates
  )

define function "Has Medicare"(monthDates Interval<Date>, needsDrugPlan Boolean):
  ( ( "Is Enrolled In"('Part A', monthDates) and "Is Enrolled In"('Part B', monthDates) )
      or "Is Enrolled In"('Part C', monthDates) )
    and ( not needsDrugPlan or "Is Enrolled In"('Part D', monthDates) )

define function "Has Medicaid Only"(monthDates Interval<Date>):
  "Is Enrolled In"('Medicaid', monthDates)
    and not exists ( ("Medicare Parts") Part where "Is Enrolled In"(Part, monthDates) )

// ---- Claims ----

define function "Payer Programs"(bill Claim):
  flatten (
    bill.insurance Insurance
      return all flatten (
        "Reporting Coverage" Plan
          where EndsWith(Insurance.coverage.reference, 'Coverage/' + Plan.id)
          return all "Programs Of"(Plan)
      )
  )

define function "Is Paid By Medicaid"(bill Claim):
  'Medicaid' in "Payer Programs"(bill)

define function "Is Paid By Medicare"(bill Claim):
  exists ( ("Payer Programs"(bill)) Program where Program in "Medicare Parts" )

// Blue Button data writes the HCPCS address with https.
define function "Is Billed With"(billed Concept, choices List<Code>):
  exists ( billed.codes Billed
      where exists ( (choices) Allowed
          where Allowed.code = Billed.code
            and ( Allowed.system = Billed.system
              or ( Allowed.system = 'http://www.cms.gov/Medicare/Coding/HCPCSReleaseCodeSets'
                and Billed.system = 'https://www.cms.gov/Medicare/Coding/HCPCSReleaseCodeSets' ) )
      )
  )

define function "Is Antipsychotic Product"(product Concept):
  exists ( product.codes Product
      where Product.system = 'http://hl7.org/fhir/sid/ndc'
        and Product.code in "Antipsychotic NDCs"
  )

// Fill date or first day of service. A line without a date takes the first day of the claim, and so
// does a line whose period has an end and no start.
define function "Line Date"(bill Claim, line QICore.Claim.Item):
  case
    when line.serviced is Date then line.serviced as Date
    when line.serviced is Interval<DateTime> then Coalesce(date from (line.serviced as Interval<DateTime>).low, date from bill.billablePeriod.low)
    else date from bill.billablePeriod.low
  end

define function "Is Day In Facility"(serviceDate Date):
  exists ( "Stay Bounds" Stay
      where Stay.position >= "Episode Start Position"
        and serviceDate in day of Interval[Stay.startDate, Stay.endDate]
        and serviceDate in day of "Reporting Window"
  )

define function "Claim Dates"(bill Claim):
  Interval[date from Coalesce(bill.billablePeriod.low, bill.billablePeriod.high), date from Coalesce(bill.billablePeriod.high, bill.billablePeriod.low)]

define function "Bill Type"(bill Claim):
  First(flatten (
    bill.supportingInfo Info
      where Info.category ~ "Type of bill"
      return all Info.code.codes BillCode
        where BillCode.system = 'https://www.nubc.org/CodeSystem/TypeOfBill'
        return all BillCode.code
  ))

define function "Is Reported On Claim"(diagnoses List<Code>, window Interval<Date>):
  exists ( "Diagnosis Claims" Bill
      where date from Bill.billablePeriod.high in day of window
        and exists ( Bill.diagnosis Listed
            where "Is Billed With"(Listed.diagnosis as Concept, diagnoses)
              and not Coalesce("Is Any Of"(First(Listed.type), { "Admitting diagnosis" }), false)
        )
  )

// 081x is hospice outside a hospital and 082x is hospice in a hospital.
define function "Has Hospice Billing"(bill Claim):
  Coalesce(Substring("Bill Type"(bill), 0, 3) in { '081', '082' }, false)
    or exists ( bill.item Line
        where "Is Billed With"(Line.productOrService, "Hospice Procedures")
          or "Is Billed With"(Line.revenue, "Hospice Revenue Codes")
    )
