library MedianTimeEDArrivalToDeparture version '0.1.0'

using QICore version '6.0.0'

include FHIRHelpers version '4.4.000' called FHIRHelpers
include QICoreCommon version '4.0.000' called QICoreCommon
include CQMCommon version '4.1.000' called CQMCommon

codesystem "CPT": 'http://www.ama-assn.org/go/cpt'
codesystem "ActCode": 'http://terminology.hl7.org/CodeSystem/v3-ActCode'
codesystem "PatientDischargeStatus": 'https://www.nubc.org/CodeSystem/PatDischargeStatus'
codesystem "DiagnosisType": 'http://terminology.hl7.org/CodeSystem/ex-diagnosistype'
codesystem "ICD10CM": 'http://hl7.org/fhir/sid/icd-10-cm'

valueset "Emergency Department Location": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113762.1.4.1046.284'
valueset "Observation Services": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113762.1.4.1111.143'

code "CPT 99281": '99281' from "CPT"
code "CPT 99282": '99282' from "CPT"
code "CPT 99283": '99283' from "CPT"
code "CPT 99284": '99284' from "CPT"
code "CPT 99285": '99285' from "CPT"
code "CPT 99291": '99291' from "CPT"

code "Inpatient encounter": 'IMP' from "ActCode"
code "Inpatient acute": 'ACUTE' from "ActCode"
code "Inpatient non-acute": 'NONAC' from "ActCode"

// Discharge status codes. From 81 on, each repeats an earlier code for a patient
// with a planned inpatient readmission.
code "Home": '01' from "PatientDischargeStatus"
code "Home, readmission planned": '81' from "PatientDischargeStatus"
code "Home health care": '06' from "PatientDischargeStatus"
code "Home health care, readmission planned": '86' from "PatientDischargeStatus"
code "Court or law enforcement": '21' from "PatientDischargeStatus"
code "Court or law enforcement, readmission planned": '87' from "PatientDischargeStatus"
code "Hospice at home": '50' from "PatientDischargeStatus"
code "Hospice in a facility": '51' from "PatientDischargeStatus"
code "General hospital": '02' from "PatientDischargeStatus"
code "General hospital, readmission planned": '82' from "PatientDischargeStatus"
code "Federal health care facility": '43' from "PatientDischargeStatus"
code "Federal health care facility, readmission planned": '88' from "PatientDischargeStatus"
code "Critical access hospital": '66' from "PatientDischargeStatus"
code "Critical access hospital, readmission planned": '94' from "PatientDischargeStatus"
code "Cancer or children's hospital": '05' from "PatientDischargeStatus"
code "Cancer or children's hospital, readmission planned": '85' from "PatientDischargeStatus"
code "Skilled nursing facility": '03' from "PatientDischargeStatus"
code "Skilled nursing facility, readmission planned": '83' from "PatientDischargeStatus"
code "Intermediate or custodial care facility": '04' from "PatientDischargeStatus"
code "Intermediate or custodial care facility, readmission planned": '84' from "PatientDischargeStatus"
code "Swing bed": '61' from "PatientDischargeStatus"
code "Swing bed, readmission planned": '89' from "PatientDischargeStatus"
code "Inpatient rehabilitation facility": '62' from "PatientDischargeStatus"
code "Inpatient rehabilitation facility, readmission planned": '90' from "PatientDischargeStatus"
code "Long-term care hospital": '63' from "PatientDischargeStatus"
code "Long-term care hospital, readmission planned": '91' from "PatientDischargeStatus"
code "Medicaid nursing facility": '64' from "PatientDischargeStatus"
code "Medicaid nursing facility, readmission planned": '92' from "PatientDischargeStatus"
code "Psychiatric hospital or unit": '65' from "PatientDischargeStatus"
code "Psychiatric hospital or unit, readmission planned": '93' from "PatientDischargeStatus"
code "Disaster alternative care site": '69' from "PatientDischargeStatus"
code "Other health care institution": '70' from "PatientDischargeStatus"
code "Other health care institution, readmission planned": '95' from "PatientDischargeStatus"

code "Principal diagnosis": 'principal' from "DiagnosisType"

// The 1,979 diagnosis codes of OP Table 7.01, mental disorders, in the order of the table.
code "ICD-10-CM F01.50": 'F01.50' from "ICD10CM"
code "ICD-10-CM F01.511": 'F01.511' from "ICD10CM"
code "ICD-10-CM F01.518": 'F01.518' from "ICD10CM"
code "ICD-10-CM F01.52": 'F01.52' from "ICD10CM"
code "ICD-10-CM F01.53": 'F01.53' from "ICD10CM"
code "ICD-10-CM F01.54": 'F01.54' from "ICD10CM"
code "ICD-10-CM F01.A0": 'F01.A0' from "ICD10CM"
code "ICD-10-CM F01.A11": 'F01.A11' from "ICD10CM"
code "ICD-10-CM F01.A18": 'F01.A18' from "ICD10CM"
code "ICD-10-CM F01.A2": 'F01.A2' from "ICD10CM"
code "ICD-10-CM F01.A3": 'F01.A3' from "ICD10CM"
code "ICD-10-CM F01.A4": 'F01.A4' from "ICD10CM"
code "ICD-10-CM F01.B0": 'F01.B0' from "ICD10CM"
code "ICD-10-CM F01.B11": 'F01.B11' from "ICD10CM"
code "ICD-10-CM F01.B18": 'F01.B18' from "ICD10CM"
code "ICD-10-CM F01.B2": 'F01.B2' from "ICD10CM"
code "ICD-10-CM F01.B3": 'F01.B3' from "ICD10CM"
code "ICD-10-CM F01.B4": 'F01.B4' from "ICD10CM"
code "ICD-10-CM F01.C0": 'F01.C0' from "ICD10CM"
code "ICD-10-CM F01.C11": 'F01.C11' from "ICD10CM"
code "ICD-10-CM F01.C18": 'F01.C18' from "ICD10CM"
code "ICD-10-CM F01.C2": 'F01.C2' from "ICD10CM"
code "ICD-10-CM F01.C3": 'F01.C3' from "ICD10CM"
code "ICD-10-CM F01.C4": 'F01.C4' from "ICD10CM"
code "ICD-10-CM F02.80": 'F02.80' from "ICD10CM"
code "ICD-10-CM F02.811": 'F02.811' from "ICD10CM"
code "ICD-10-CM F02.818": 'F02.818' from "ICD10CM"
code "ICD-10-CM F02.82": 'F02.82' from "ICD10CM"
code "ICD-10-CM F02.83": 'F02.83' from "ICD10CM"
code "ICD-10-CM F02.84": 'F02.84' from "ICD10CM"
code "ICD-10-CM F02.A0": 'F02.A0' from "ICD10CM"
code "ICD-10-CM F02.A11": 'F02.A11' from "ICD10CM"
code "ICD-10-CM F02.A18": 'F02.A18' from "ICD10CM"
code "ICD-10-CM F02.A2": 'F02.A2' from "ICD10CM"
code "ICD-10-CM F02.A3": 'F02.A3' from "ICD10CM"
code "ICD-10-CM F02.A4": 'F02.A4' from "ICD10CM"
code "ICD-10-CM F02.B0": 'F02.B0' from "ICD10CM"
code "ICD-10-CM F02.B11": 'F02.B11' from "ICD10CM"
code "ICD-10-CM F02.B18": 'F02.B18' from "ICD10CM"
code "ICD-10-CM F02.B2": 'F02.B2' from "ICD10CM"
code "ICD-10-CM F02.B3": 'F02.B3' from "ICD10CM"
code "ICD-10-CM F02.B4": 'F02.B4' from "ICD10CM"
code "ICD-10-CM F02.C0": 'F02.C0' from "ICD10CM"
code "ICD-10-CM F02.C11": 'F02.C11' from "ICD10CM"
code "ICD-10-CM F02.C18": 'F02.C18' from "ICD10CM"
code "ICD-10-CM F02.C2": 'F02.C2' from "ICD10CM"
code "ICD-10-CM F02.C3": 'F02.C3' from "ICD10CM"
code "ICD-10-CM F02.C4": 'F02.C4' from "ICD10CM"
code "ICD-10-CM F03.90": 'F03.90' from "ICD10CM"
code "ICD-10-CM F03.911": 'F03.911' from "ICD10CM"
code "ICD-10-CM F03.918": 'F03.918' from "ICD10CM"
code "ICD-10-CM F03.92": 'F03.92' from "ICD10CM"
code "ICD-10-CM F03.93": 'F03.93' from "ICD10CM"
code "ICD-10-CM F03.94": 'F03.94' from "ICD10CM"
code "ICD-10-CM F03.A0": 'F03.A0' from "ICD10CM"
code "ICD-10-CM F03.A11": 'F03.A11' from "ICD10CM"
code "ICD-10-CM F03.A18": 'F03.A18' from "ICD10CM"
code "ICD-10-CM F03.A2": 'F03.A2' from "ICD10CM"
code "ICD-10-CM F03.A3": 'F03.A3' from "ICD10CM"
code "ICD-10-CM F03.A4": 'F03.A4' from "ICD10CM"
code "ICD-10-CM F03.B0": 'F03.B0' from "ICD10CM"
code "ICD-10-CM F03.B11": 'F03.B11' from "ICD10CM"
code "ICD-10-CM F03.B18": 'F03.B18' from "ICD10CM"
code "ICD-10-CM F03.B2": 'F03.B2' from "ICD10CM"
code "ICD-10-CM F03.B3": 'F03.B3' from "ICD10CM"
code "ICD-10-CM F03.B4": 'F03.B4' from "ICD10CM"
code "ICD-10-CM F03.C0": 'F03.C0' from "ICD10CM"
code "ICD-10-CM F03.C11": 'F03.C11' from "ICD10CM"
code "ICD-10-CM F03.C18": 'F03.C18' from "ICD10CM"
code "ICD-10-CM F03.C2": 'F03.C2' from "ICD10CM"
code "ICD-10-CM F03.C3": 'F03.C3' from "ICD10CM"
code "ICD-10-CM F03.C4": 'F03.C4' from "ICD10CM"
code "ICD-10-CM F04": 'F04' from "ICD10CM"
code "ICD-10-CM F05": 'F05' from "ICD10CM"
code "ICD-10-CM F06.0": 'F06.0' from "ICD10CM"
code "ICD-10-CM F06.1": 'F06.1' from "ICD10CM"
code "ICD-10-CM F06.2": 'F06.2' from "ICD10CM"
code "ICD-10-CM F06.30": 'F06.30' from "ICD10CM"
code "ICD-10-CM F06.31": 'F06.31' from "ICD10CM"
code "ICD-10-CM F06.32": 'F06.32' from "ICD10CM"
code "ICD-10-CM F06.33": 'F06.33' from "ICD10CM"
code "ICD-10-CM F06.34": 'F06.34' from "ICD10CM"
code "ICD-10-CM F06.4": 'F06.4' from "ICD10CM"
code "ICD-10-CM F06.70": 'F06.70' from "ICD10CM"
code "ICD-10-CM F06.71": 'F06.71' from "ICD10CM"
code "ICD-10-CM F06.8": 'F06.8' from "ICD10CM"
code "ICD-10-CM F07.0": 'F07.0' from "ICD10CM"
code "ICD-10-CM F07.81": 'F07.81' from "ICD10CM"
code "ICD-10-CM F07.89": 'F07.89' from "ICD10CM"
code "ICD-10-CM F07.9": 'F07.9' from "ICD10CM"
code "ICD-10-CM F09": 'F09' from "ICD10CM"
code "ICD-10-CM F10.10": 'F10.10' from "ICD10CM"
code "ICD-10-CM F10.11": 'F10.11' from "ICD10CM"
code "ICD-10-CM F10.120": 'F10.120' from "ICD10CM"
code "ICD-10-CM F10.121": 'F10.121' from "ICD10CM"
code "ICD-10-CM F10.129": 'F10.129' from "ICD10CM"
code "ICD-10-CM F10.130": 'F10.130' from "ICD10CM"
code "ICD-10-CM F10.131": 'F10.131' from "ICD10CM"
code "ICD-10-CM F10.132": 'F10.132' from "ICD10CM"
code "ICD-10-CM F10.139": 'F10.139' from "ICD10CM"
code "ICD-10-CM F10.930": 'F10.930' from "ICD10CM"
code "ICD-10-CM F10.931": 'F10.931' from "ICD10CM"
code "ICD-10-CM F10.932": 'F10.932' from "ICD10CM"
code "ICD-10-CM F10.939": 'F10.939' from "ICD10CM"
code "ICD-10-CM F10.14": 'F10.14' from "ICD10CM"
code "ICD-10-CM F10.150": 'F10.150' from "ICD10CM"
code "ICD-10-CM F10.151": 'F10.151' from "ICD10CM"
code "ICD-10-CM F10.159": 'F10.159' from "ICD10CM"
code "ICD-10-CM F10.180": 'F10.180' from "ICD10CM"
code "ICD-10-CM F10.181": 'F10.181' from "ICD10CM"
code "ICD-10-CM F10.182": 'F10.182' from "ICD10CM"
code "ICD-10-CM F10.188": 'F10.188' from "ICD10CM"
code "ICD-10-CM F10.19": 'F10.19' from "ICD10CM"
code "ICD-10-CM F10.20": 'F10.20' from "ICD10CM"
code "ICD-10-CM F10.21": 'F10.21' from "ICD10CM"
code "ICD-10-CM F10.220": 'F10.220' from "ICD10CM"
code "ICD-10-CM F10.221": 'F10.221' from "ICD10CM"
code "ICD-10-CM F10.229": 'F10.229' from "ICD10CM"
code "ICD-10-CM F10.230": 'F10.230' from "ICD10CM"
code "ICD-10-CM F10.231": 'F10.231' from "ICD10CM"
code "ICD-10-CM F10.232": 'F10.232' from "ICD10CM"
code "ICD-10-CM F10.239": 'F10.239' from "ICD10CM"
code "ICD-10-CM F10.24": 'F10.24' from "ICD10CM"
code "ICD-10-CM F10.250": 'F10.250' from "ICD10CM"
code "ICD-10-CM F10.251": 'F10.251' from "ICD10CM"
code "ICD-10-CM F10.259": 'F10.259' from "ICD10CM"
code "ICD-10-CM F10.26": 'F10.26' from "ICD10CM"
code "ICD-10-CM F10.27": 'F10.27' from "ICD10CM"
code "ICD-10-CM F10.280": 'F10.280' from "ICD10CM"
code "ICD-10-CM F10.281": 'F10.281' from "ICD10CM"
code "ICD-10-CM F10.282": 'F10.282' from "ICD10CM"
code "ICD-10-CM F10.288": 'F10.288' from "ICD10CM"
code "ICD-10-CM F10.29": 'F10.29' from "ICD10CM"
code "ICD-10-CM F10.90": 'F10.90' from "ICD10CM"
code "ICD-10-CM F10.91": 'F10.91' from "ICD10CM"
code "ICD-10-CM F10.920": 'F10.920' from "ICD10CM"
code "ICD-10-CM F10.921": 'F10.921' from "ICD10CM"
code "ICD-10-CM F10.929": 'F10.929' from "ICD10CM"
code "ICD-10-CM F10.94": 'F10.94' from "ICD10CM"
code "ICD-10-CM F10.950": 'F10.950' from "ICD10CM"
code "ICD-10-CM F10.951": 'F10.951' from "ICD10CM"
code "ICD-10-CM F10.959": 'F10.959' from "ICD10CM"
code "ICD-10-CM F10.96": 'F10.96' from "ICD10CM"
code "ICD-10-CM F10.97": 'F10.97' from "ICD10CM"
code "ICD-10-CM F10.980": 'F10.980' from "ICD10CM"
code "ICD-10-CM F10.981": 'F10.981' from "ICD10CM"
code "ICD-10-CM F10.982": 'F10.982' from "ICD10CM"
code "ICD-10-CM F10.988": 'F10.988' from "ICD10CM"
code "ICD-10-CM F10.99": 'F10.99' from "ICD10CM"
code "ICD-10-CM F11.10": 'F11.10' from "ICD10CM"
code "ICD-10-CM F11.11": 'F11.11' from "ICD10CM"
code "ICD-10-CM F11.120": 'F11.120' from "ICD10CM"
code "ICD-10-CM F11.121": 'F11.121' from "ICD10CM"
code "ICD-10-CM F11.122": 'F11.122' from "ICD10CM"
code "ICD-10-CM F11.129": 'F11.129' from "ICD10CM"
code "ICD-10-CM F11.13": 'F11.13' from "ICD10CM"
code "ICD-10-CM F11.14": 'F11.14' from "ICD10CM"
code "ICD-10-CM F11.150": 'F11.150' from "ICD10CM"
code "ICD-10-CM F11.151": 'F11.151' from "ICD10CM"
code "ICD-10-CM F11.159": 'F11.159' from "ICD10CM"
code "ICD-10-CM F11.181": 'F11.181' from "ICD10CM"
code "ICD-10-CM F11.182": 'F11.182' from "ICD10CM"
code "ICD-10-CM F11.188": 'F11.188' from "ICD10CM"
code "ICD-10-CM F11.19": 'F11.19' from "ICD10CM"
code "ICD-10-CM F11.20": 'F11.20' from "ICD10CM"
code "ICD-10-CM F11.21": 'F11.21' from "ICD10CM"
code "ICD-10-CM F11.220": 'F11.220' from "ICD10CM"
code "ICD-10-CM F11.221": 'F11.221' from "ICD10CM"
code "ICD-10-CM F11.222": 'F11.222' from "ICD10CM"
code "ICD-10-CM F11.229": 'F11.229' from "ICD10CM"
code "ICD-10-CM F11.23": 'F11.23' from "ICD10CM"
code "ICD-10-CM F11.24": 'F11.24' from "ICD10CM"
code "ICD-10-CM F11.250": 'F11.250' from "ICD10CM"
code "ICD-10-CM F11.251": 'F11.251' from "ICD10CM"
code "ICD-10-CM F11.259": 'F11.259' from "ICD10CM"
code "ICD-10-CM F11.281": 'F11.281' from "ICD10CM"
code "ICD-10-CM F11.282": 'F11.282' from "ICD10CM"
code "ICD-10-CM F11.288": 'F11.288' from "ICD10CM"
code "ICD-10-CM F11.29": 'F11.29' from "ICD10CM"
code "ICD-10-CM F11.90": 'F11.90' from "ICD10CM"
code "ICD-10-CM F11.91": 'F11.91' from "ICD10CM"
code "ICD-10-CM F11.920": 'F11.920' from "ICD10CM"
code "ICD-10-CM F11.921": 'F11.921' from "ICD10CM"
code "ICD-10-CM F11.922": 'F11.922' from "ICD10CM"
code "ICD-10-CM F11.929": 'F11.929' from "ICD10CM"
code "ICD-10-CM F11.93": 'F11.93' from "ICD10CM"
code "ICD-10-CM F11.94": 'F11.94' from "ICD10CM"
code "ICD-10-CM F11.950": 'F11.950' from "ICD10CM"
code "ICD-10-CM F11.951": 'F11.951' from "ICD10CM"
code "ICD-10-CM F11.959": 'F11.959' from "ICD10CM"
code "ICD-10-CM F11.981": 'F11.981' from "ICD10CM"
code "ICD-10-CM F11.982": 'F11.982' from "ICD10CM"
code "ICD-10-CM F11.988": 'F11.988' from "ICD10CM"
code "ICD-10-CM F11.99": 'F11.99' from "ICD10CM"
code "ICD-10-CM F12.10": 'F12.10' from "ICD10CM"
code "ICD-10-CM F12.11": 'F12.11' from "ICD10CM"
code "ICD-10-CM F12.120": 'F12.120' from "ICD10CM"
code "ICD-10-CM F12.121": 'F12.121' from "ICD10CM"
code "ICD-10-CM F12.122": 'F12.122' from "ICD10CM"
code "ICD-10-CM F12.13": 'F12.13' from "ICD10CM"
code "ICD-10-CM F12.129": 'F12.129' from "ICD10CM"
code "ICD-10-CM F12.150": 'F12.150' from "ICD10CM"
code "ICD-10-CM F12.151": 'F12.151' from "ICD10CM"
code "ICD-10-CM F12.159": 'F12.159' from "ICD10CM"
code "ICD-10-CM F12.180": 'F12.180' from "ICD10CM"
code "ICD-10-CM F12.188": 'F12.188' from "ICD10CM"
code "ICD-10-CM F12.19": 'F12.19' from "ICD10CM"
code "ICD-10-CM F12.20": 'F12.20' from "ICD10CM"
code "ICD-10-CM F12.21": 'F12.21' from "ICD10CM"
code "ICD-10-CM F12.220": 'F12.220' from "ICD10CM"
code "ICD-10-CM F12.221": 'F12.221' from "ICD10CM"
code "ICD-10-CM F12.222": 'F12.222' from "ICD10CM"
code "ICD-10-CM F12.229": 'F12.229' from "ICD10CM"
code "ICD-10-CM F12.23": 'F12.23' from "ICD10CM"
code "ICD-10-CM F12.250": 'F12.250' from "ICD10CM"
code "ICD-10-CM F12.251": 'F12.251' from "ICD10CM"
code "ICD-10-CM F12.259": 'F12.259' from "ICD10CM"
code "ICD-10-CM F12.280": 'F12.280' from "ICD10CM"
code "ICD-10-CM F12.288": 'F12.288' from "ICD10CM"
code "ICD-10-CM F12.29": 'F12.29' from "ICD10CM"
code "ICD-10-CM F12.90": 'F12.90' from "ICD10CM"
code "ICD-10-CM F12.91": 'F12.91' from "ICD10CM"
code "ICD-10-CM F12.920": 'F12.920' from "ICD10CM"
code "ICD-10-CM F12.921": 'F12.921' from "ICD10CM"
code "ICD-10-CM F12.922": 'F12.922' from "ICD10CM"
code "ICD-10-CM F12.929": 'F12.929' from "ICD10CM"
code "ICD-10-CM F12.93": 'F12.93' from "ICD10CM"
code "ICD-10-CM F12.950": 'F12.950' from "ICD10CM"
code "ICD-10-CM F12.951": 'F12.951' from "ICD10CM"
code "ICD-10-CM F12.959": 'F12.959' from "ICD10CM"
code "ICD-10-CM F12.980": 'F12.980' from "ICD10CM"
code "ICD-10-CM F12.988": 'F12.988' from "ICD10CM"
code "ICD-10-CM F12.99": 'F12.99' from "ICD10CM"
code "ICD-10-CM F13.10": 'F13.10' from "ICD10CM"
code "ICD-10-CM F13.11": 'F13.11' from "ICD10CM"
code "ICD-10-CM F13.120": 'F13.120' from "ICD10CM"
code "ICD-10-CM F13.121": 'F13.121' from "ICD10CM"
code "ICD-10-CM F13.129": 'F13.129' from "ICD10CM"
code "ICD-10-CM F13.130": 'F13.130' from "ICD10CM"
code "ICD-10-CM F13.131": 'F13.131' from "ICD10CM"
code "ICD-10-CM F13.132": 'F13.132' from "ICD10CM"
code "ICD-10-CM F13.139": 'F13.139' from "ICD10CM"
code "ICD-10-CM F13.14": 'F13.14' from "ICD10CM"
code "ICD-10-CM F13.150": 'F13.150' from "ICD10CM"
code "ICD-10-CM F13.151": 'F13.151' from "ICD10CM"
code "ICD-10-CM F13.159": 'F13.159' from "ICD10CM"
code "ICD-10-CM F13.180": 'F13.180' from "ICD10CM"
code "ICD-10-CM F13.181": 'F13.181' from "ICD10CM"
code "ICD-10-CM F13.182": 'F13.182' from "ICD10CM"
code "ICD-10-CM F13.188": 'F13.188' from "ICD10CM"
code "ICD-10-CM F13.19": 'F13.19' from "ICD10CM"
code "ICD-10-CM F13.20": 'F13.20' from "ICD10CM"
code "ICD-10-CM F13.21": 'F13.21' from "ICD10CM"
code "ICD-10-CM F13.220": 'F13.220' from "ICD10CM"
code "ICD-10-CM F13.221": 'F13.221' from "ICD10CM"
code "ICD-10-CM F13.229": 'F13.229' from "ICD10CM"
code "ICD-10-CM F13.230": 'F13.230' from "ICD10CM"
code "ICD-10-CM F13.231": 'F13.231' from "ICD10CM"
code "ICD-10-CM F13.232": 'F13.232' from "ICD10CM"
code "ICD-10-CM F13.239": 'F13.239' from "ICD10CM"
code "ICD-10-CM F13.24": 'F13.24' from "ICD10CM"
code "ICD-10-CM F13.250": 'F13.250' from "ICD10CM"
code "ICD-10-CM F13.251": 'F13.251' from "ICD10CM"
code "ICD-10-CM F13.259": 'F13.259' from "ICD10CM"
code "ICD-10-CM F13.26": 'F13.26' from "ICD10CM"
code "ICD-10-CM F13.27": 'F13.27' from "ICD10CM"
code "ICD-10-CM F13.280": 'F13.280' from "ICD10CM"
code "ICD-10-CM F13.281": 'F13.281' from "ICD10CM"
code "ICD-10-CM F13.282": 'F13.282' from "ICD10CM"
code "ICD-10-CM F13.288": 'F13.288' from "ICD10CM"
code "ICD-10-CM F13.29": 'F13.29' from "ICD10CM"
code "ICD-10-CM F13.90": 'F13.90' from "ICD10CM"
code "ICD-10-CM F13.91": 'F13.91' from "ICD10CM"
code "ICD-10-CM F13.920": 'F13.920' from "ICD10CM"
code "ICD-10-CM F13.921": 'F13.921' from "ICD10CM"
code "ICD-10-CM F13.929": 'F13.929' from "ICD10CM"
code "ICD-10-CM F13.930": 'F13.930' from "ICD10CM"
code "ICD-10-CM F13.931": 'F13.931' from "ICD10CM"
code "ICD-10-CM F13.932": 'F13.932' from "ICD10CM"
code "ICD-10-CM F13.939": 'F13.939' from "ICD10CM"
code "ICD-10-CM F13.94": 'F13.94' from "ICD10CM"
code "ICD-10-CM F13.950": 'F13.950' from "ICD10CM"
code "ICD-10-CM F13.951": 'F13.951' from "ICD10CM"
code "ICD-10-CM F13.959": 'F13.959' from "ICD10CM"
code "ICD-10-CM F13.96": 'F13.96' from "ICD10CM"
code "ICD-10-CM F13.97": 'F13.97' from "ICD10CM"
code "ICD-10-CM F13.980": 'F13.980' from "ICD10CM"
code "ICD-10-CM F13.981": 'F13.981' from "ICD10CM"
code "ICD-10-CM F13.982": 'F13.982' from "ICD10CM"
code "ICD-10-CM F13.988": 'F13.988' from "ICD10CM"
code "ICD-10-CM F13.99": 'F13.99' from "ICD10CM"
code "ICD-10-CM F14.10": 'F14.10' from "ICD10CM"
code "ICD-10-CM F14.11": 'F14.11' from "ICD10CM"
code "ICD-10-CM F14.120": 'F14.120' from "ICD10CM"
code "ICD-10-CM F14.121": 'F14.121' from "ICD10CM"
code "ICD-10-CM F14.122": 'F14.122' from "ICD10CM"
code "ICD-10-CM F14.129": 'F14.129' from "ICD10CM"
code "ICD-10-CM F14.13": 'F14.13' from "ICD10CM"
code "ICD-10-CM F14.14": 'F14.14' from "ICD10CM"
code "ICD-10-CM F14.150": 'F14.150' from "ICD10CM"
code "ICD-10-CM F14.151": 'F14.151' from "ICD10CM"
code "ICD-10-CM F14.159": 'F14.159' from "ICD10CM"
code "ICD-10-CM F14.180": 'F14.180' from "ICD10CM"
code "ICD-10-CM F14.181": 'F14.181' from "ICD10CM"
code "ICD-10-CM F14.182": 'F14.182' from "ICD10CM"
code "ICD-10-CM F14.188": 'F14.188' from "ICD10CM"
code "ICD-10-CM F14.19": 'F14.19' from "ICD10CM"
code "ICD-10-CM F14.20": 'F14.20' from "ICD10CM"
code "ICD-10-CM F14.21": 'F14.21' from "ICD10CM"
code "ICD-10-CM F14.220": 'F14.220' from "ICD10CM"
code "ICD-10-CM F14.221": 'F14.221' from "ICD10CM"
code "ICD-10-CM F14.222": 'F14.222' from "ICD10CM"
code "ICD-10-CM F14.229": 'F14.229' from "ICD10CM"
code "ICD-10-CM F14.23": 'F14.23' from "ICD10CM"
code "ICD-10-CM F14.24": 'F14.24' from "ICD10CM"
code "ICD-10-CM F14.250": 'F14.250' from "ICD10CM"
code "ICD-10-CM F14.251": 'F14.251' from "ICD10CM"
code "ICD-10-CM F14.259": 'F14.259' from "ICD10CM"
code "ICD-10-CM F14.280": 'F14.280' from "ICD10CM"
code "ICD-10-CM F14.281": 'F14.281' from "ICD10CM"
code "ICD-10-CM F14.282": 'F14.282' from "ICD10CM"
code "ICD-10-CM F14.288": 'F14.288' from "ICD10CM"
code "ICD-10-CM F14.29": 'F14.29' from "ICD10CM"
code "ICD-10-CM F14.90": 'F14.90' from "ICD10CM"
code "ICD-10-CM F14.91": 'F14.91' from "ICD10CM"
code "ICD-10-CM F14.920": 'F14.920' from "ICD10CM"
code "ICD-10-CM F14.921": 'F14.921' from "ICD10CM"
code "ICD-10-CM F14.922": 'F14.922' from "ICD10CM"
code "ICD-10-CM F14.929": 'F14.929' from "ICD10CM"
code "ICD-10-CM F14.94": 'F14.94' from "ICD10CM"
code "ICD-10-CM F14.950": 'F14.950' from "ICD10CM"
code "ICD-10-CM F14.951": 'F14.951' from "ICD10CM"
code "ICD-10-CM F14.959": 'F14.959' from "ICD10CM"
code "ICD-10-CM F14.980": 'F14.980' from "ICD10CM"
code "ICD-10-CM F14.981": 'F14.981' from "ICD10CM"
code "ICD-10-CM F14.982": 'F14.982' from "ICD10CM"
code "ICD-10-CM F14.988": 'F14.988' from "ICD10CM"
code "ICD-10-CM F14.93": 'F14.93' from "ICD10CM"
code "ICD-10-CM F14.99": 'F14.99' from "ICD10CM"
code "ICD-10-CM F15.10": 'F15.10' from "ICD10CM"
code "ICD-10-CM F15.11": 'F15.11' from "ICD10CM"
code "ICD-10-CM F15.13": 'F15.13' from "ICD10CM"
code "ICD-10-CM F15.120": 'F15.120' from "ICD10CM"
code "ICD-10-CM F15.121": 'F15.121' from "ICD10CM"
code "ICD-10-CM F15.122": 'F15.122' from "ICD10CM"
code "ICD-10-CM F15.129": 'F15.129' from "ICD10CM"
code "ICD-10-CM F15.14": 'F15.14' from "ICD10CM"
code "ICD-10-CM F15.150": 'F15.150' from "ICD10CM"
code "ICD-10-CM F15.151": 'F15.151' from "ICD10CM"
code "ICD-10-CM F15.159": 'F15.159' from "ICD10CM"
code "ICD-10-CM F15.180": 'F15.180' from "ICD10CM"
code "ICD-10-CM F15.181": 'F15.181' from "ICD10CM"
code "ICD-10-CM F15.182": 'F15.182' from "ICD10CM"
code "ICD-10-CM F15.188": 'F15.188' from "ICD10CM"
code "ICD-10-CM F15.19": 'F15.19' from "ICD10CM"
code "ICD-10-CM F15.20": 'F15.20' from "ICD10CM"
code "ICD-10-CM F15.21": 'F15.21' from "ICD10CM"
code "ICD-10-CM F15.220": 'F15.220' from "ICD10CM"
code "ICD-10-CM F15.221": 'F15.221' from "ICD10CM"
code "ICD-10-CM F15.222": 'F15.222' from "ICD10CM"
code "ICD-10-CM F15.229": 'F15.229' from "ICD10CM"
code "ICD-10-CM F15.23": 'F15.23' from "ICD10CM"
code "ICD-10-CM F15.24": 'F15.24' from "ICD10CM"
code "ICD-10-CM F15.250": 'F15.250' from "ICD10CM"
code "ICD-10-CM F15.251": 'F15.251' from "ICD10CM"
code "ICD-10-CM F15.259": 'F15.259' from "ICD10CM"
code "ICD-10-CM F15.280": 'F15.280' from "ICD10CM"
code "ICD-10-CM F15.281": 'F15.281' from "ICD10CM"
code "ICD-10-CM F15.282": 'F15.282' from "ICD10CM"
code "ICD-10-CM F15.288": 'F15.288' from "ICD10CM"
code "ICD-10-CM F15.29": 'F15.29' from "ICD10CM"
code "ICD-10-CM F15.90": 'F15.90' from "ICD10CM"
code "ICD-10-CM F15.91": 'F15.91' from "ICD10CM"
code "ICD-10-CM F15.920": 'F15.920' from "ICD10CM"
code "ICD-10-CM F15.921": 'F15.921' from "ICD10CM"
code "ICD-10-CM F15.922": 'F15.922' from "ICD10CM"
code "ICD-10-CM F15.929": 'F15.929' from "ICD10CM"
code "ICD-10-CM F15.93": 'F15.93' from "ICD10CM"
code "ICD-10-CM F15.94": 'F15.94' from "ICD10CM"
code "ICD-10-CM F15.950": 'F15.950' from "ICD10CM"
code "ICD-10-CM F15.951": 'F15.951' from "ICD10CM"
code "ICD-10-CM F15.959": 'F15.959' from "ICD10CM"
code "ICD-10-CM F15.980": 'F15.980' from "ICD10CM"
code "ICD-10-CM F15.981": 'F15.981' from "ICD10CM"
code "ICD-10-CM F15.982": 'F15.982' from "ICD10CM"
code "ICD-10-CM F15.988": 'F15.988' from "ICD10CM"
code "ICD-10-CM F15.99": 'F15.99' from "ICD10CM"
code "ICD-10-CM F16.10": 'F16.10' from "ICD10CM"
code "ICD-10-CM F16.11": 'F16.11' from "ICD10CM"
code "ICD-10-CM F16.120": 'F16.120' from "ICD10CM"
code "ICD-10-CM F16.121": 'F16.121' from "ICD10CM"
code "ICD-10-CM F16.122": 'F16.122' from "ICD10CM"
code "ICD-10-CM F16.129": 'F16.129' from "ICD10CM"
code "ICD-10-CM F16.14": 'F16.14' from "ICD10CM"
code "ICD-10-CM F16.150": 'F16.150' from "ICD10CM"
code "ICD-10-CM F16.151": 'F16.151' from "ICD10CM"
code "ICD-10-CM F16.159": 'F16.159' from "ICD10CM"
code "ICD-10-CM F16.180": 'F16.180' from "ICD10CM"
code "ICD-10-CM F16.183": 'F16.183' from "ICD10CM"
code "ICD-10-CM F16.188": 'F16.188' from "ICD10CM"
code "ICD-10-CM F16.19": 'F16.19' from "ICD10CM"
code "ICD-10-CM F16.20": 'F16.20' from "ICD10CM"
code "ICD-10-CM F16.21": 'F16.21' from "ICD10CM"
code "ICD-10-CM F16.220": 'F16.220' from "ICD10CM"
code "ICD-10-CM F16.221": 'F16.221' from "ICD10CM"
code "ICD-10-CM F16.229": 'F16.229' from "ICD10CM"
code "ICD-10-CM F16.24": 'F16.24' from "ICD10CM"
code "ICD-10-CM F16.250": 'F16.250' from "ICD10CM"
code "ICD-10-CM F16.251": 'F16.251' from "ICD10CM"
code "ICD-10-CM F16.259": 'F16.259' from "ICD10CM"
code "ICD-10-CM F16.280": 'F16.280' from "ICD10CM"
code "ICD-10-CM F16.283": 'F16.283' from "ICD10CM"
code "ICD-10-CM F16.288": 'F16.288' from "ICD10CM"
code "ICD-10-CM F16.29": 'F16.29' from "ICD10CM"
code "ICD-10-CM F16.90": 'F16.90' from "ICD10CM"
code "ICD-10-CM F16.91": 'F16.91' from "ICD10CM"
code "ICD-10-CM F16.920": 'F16.920' from "ICD10CM"
code "ICD-10-CM F16.921": 'F16.921' from "ICD10CM"
code "ICD-10-CM F16.929": 'F16.929' from "ICD10CM"
code "ICD-10-CM F16.94": 'F16.94' from "ICD10CM"
code "ICD-10-CM F16.950": 'F16.950' from "ICD10CM"
code "ICD-10-CM F16.951": 'F16.951' from "ICD10CM"
code "ICD-10-CM F16.959": 'F16.959' from "ICD10CM"
code "ICD-10-CM F16.980": 'F16.980' from "ICD10CM"
code "ICD-10-CM F16.983": 'F16.983' from "ICD10CM"
code "ICD-10-CM F16.988": 'F16.988' from "ICD10CM"
code "ICD-10-CM F16.99": 'F16.99' from "ICD10CM"
code "ICD-10-CM F18.10": 'F18.10' from "ICD10CM"
code "ICD-10-CM F18.11": 'F18.11' from "ICD10CM"
code "ICD-10-CM F18.120": 'F18.120' from "ICD10CM"
code "ICD-10-CM F18.121": 'F18.121' from "ICD10CM"
code "ICD-10-CM F18.129": 'F18.129' from "ICD10CM"
code "ICD-10-CM F18.14": 'F18.14' from "ICD10CM"
code "ICD-10-CM F18.150": 'F18.150' from "ICD10CM"
code "ICD-10-CM F18.151": 'F18.151' from "ICD10CM"
code "ICD-10-CM F18.159": 'F18.159' from "ICD10CM"
code "ICD-10-CM F18.17": 'F18.17' from "ICD10CM"
code "ICD-10-CM F18.180": 'F18.180' from "ICD10CM"
code "ICD-10-CM F18.188": 'F18.188' from "ICD10CM"
code "ICD-10-CM F18.19": 'F18.19' from "ICD10CM"
code "ICD-10-CM F18.20": 'F18.20' from "ICD10CM"
code "ICD-10-CM F18.21": 'F18.21' from "ICD10CM"
code "ICD-10-CM F18.220": 'F18.220' from "ICD10CM"
code "ICD-10-CM F18.221": 'F18.221' from "ICD10CM"
code "ICD-10-CM F18.229": 'F18.229' from "ICD10CM"
code "ICD-10-CM F18.24": 'F18.24' from "ICD10CM"
code "ICD-10-CM F18.250": 'F18.250' from "ICD10CM"
code "ICD-10-CM F18.251": 'F18.251' from "ICD10CM"
code "ICD-10-CM F18.259": 'F18.259' from "ICD10CM"
code "ICD-10-CM F18.27": 'F18.27' from "ICD10CM"
code "ICD-10-CM F18.280": 'F18.280' from "ICD10CM"
code "ICD-10-CM F18.288": 'F18.288' from "ICD10CM"
code "ICD-10-CM F18.29": 'F18.29' from "ICD10CM"
code "ICD-10-CM F18.90": 'F18.90' from "ICD10CM"
code "ICD-10-CM F18.91": 'F18.91' from "ICD10CM"
code "ICD-10-CM F18.920": 'F18.920' from "ICD10CM"
code "ICD-10-CM F18.921": 'F18.921' from "ICD10CM"
code "ICD-10-CM F18.929": 'F18.929' from "ICD10CM"
code "ICD-10-CM F18.94": 'F18.94' from "ICD10CM"
code "ICD-10-CM F18.950": 'F18.950' from "ICD10CM"
code "ICD-10-CM F18.951": 'F18.951' from "ICD10CM"
code "ICD-10-CM F18.959": 'F18.959' from "ICD10CM"
code "ICD-10-CM F18.97": 'F18.97' from "ICD10CM"
code "ICD-10-CM F18.980": 'F18.980' from "ICD10CM"
code "ICD-10-CM F18.988": 'F18.988' from "ICD10CM"
code "ICD-10-CM F18.99": 'F18.99' from "ICD10CM"
code "ICD-10-CM F19.10": 'F19.10' from "ICD10CM"
code "ICD-10-CM F19.11": 'F19.11' from "ICD10CM"
code "ICD-10-CM F19.120": 'F19.120' from "ICD10CM"
code "ICD-10-CM F19.121": 'F19.121' from "ICD10CM"
code "ICD-10-CM F19.122": 'F19.122' from "ICD10CM"
code "ICD-10-CM F19.129": 'F19.129' from "ICD10CM"
code "ICD-10-CM F19.130": 'F19.130' from "ICD10CM"
code "ICD-10-CM F19.131": 'F19.131' from "ICD10CM"
code "ICD-10-CM F19.132": 'F19.132' from "ICD10CM"
code "ICD-10-CM F19.139": 'F19.139' from "ICD10CM"
code "ICD-10-CM F19.14": 'F19.14' from "ICD10CM"
code "ICD-10-CM F19.150": 'F19.150' from "ICD10CM"
code "ICD-10-CM F19.151": 'F19.151' from "ICD10CM"
code "ICD-10-CM F19.159": 'F19.159' from "ICD10CM"
code "ICD-10-CM F19.16": 'F19.16' from "ICD10CM"
code "ICD-10-CM F19.17": 'F19.17' from "ICD10CM"
code "ICD-10-CM F19.180": 'F19.180' from "ICD10CM"
code "ICD-10-CM F19.181": 'F19.181' from "ICD10CM"
code "ICD-10-CM F19.182": 'F19.182' from "ICD10CM"
code "ICD-10-CM F19.188": 'F19.188' from "ICD10CM"
code "ICD-10-CM F19.19": 'F19.19' from "ICD10CM"
code "ICD-10-CM F19.20": 'F19.20' from "ICD10CM"
code "ICD-10-CM F19.21": 'F19.21' from "ICD10CM"
code "ICD-10-CM F19.220": 'F19.220' from "ICD10CM"
code "ICD-10-CM F19.221": 'F19.221' from "ICD10CM"
code "ICD-10-CM F19.222": 'F19.222' from "ICD10CM"
code "ICD-10-CM F19.229": 'F19.229' from "ICD10CM"
code "ICD-10-CM F19.230": 'F19.230' from "ICD10CM"
code "ICD-10-CM F19.231": 'F19.231' from "ICD10CM"
code "ICD-10-CM F19.232": 'F19.232' from "ICD10CM"
code "ICD-10-CM F19.239": 'F19.239' from "ICD10CM"
code "ICD-10-CM F19.24": 'F19.24' from "ICD10CM"
code "ICD-10-CM F19.250": 'F19.250' from "ICD10CM"
code "ICD-10-CM F19.251": 'F19.251' from "ICD10CM"
code "ICD-10-CM F19.259": 'F19.259' from "ICD10CM"
code "ICD-10-CM F19.26": 'F19.26' from "ICD10CM"
code "ICD-10-CM F19.27": 'F19.27' from "ICD10CM"
code "ICD-10-CM F19.280": 'F19.280' from "ICD10CM"
code "ICD-10-CM F19.281": 'F19.281' from "ICD10CM"
code "ICD-10-CM F19.282": 'F19.282' from "ICD10CM"
code "ICD-10-CM F19.288": 'F19.288' from "ICD10CM"
code "ICD-10-CM F19.29": 'F19.29' from "ICD10CM"
code "ICD-10-CM F19.90": 'F19.90' from "ICD10CM"
code "ICD-10-CM F19.91": 'F19.91' from "ICD10CM"
code "ICD-10-CM F19.920": 'F19.920' from "ICD10CM"
code "ICD-10-CM F19.921": 'F19.921' from "ICD10CM"
code "ICD-10-CM F19.922": 'F19.922' from "ICD10CM"
code "ICD-10-CM F19.929": 'F19.929' from "ICD10CM"
code "ICD-10-CM F19.930": 'F19.930' from "ICD10CM"
code "ICD-10-CM F19.931": 'F19.931' from "ICD10CM"
code "ICD-10-CM F19.932": 'F19.932' from "ICD10CM"
code "ICD-10-CM F19.939": 'F19.939' from "ICD10CM"
code "ICD-10-CM F19.94": 'F19.94' from "ICD10CM"
code "ICD-10-CM F19.950": 'F19.950' from "ICD10CM"
code "ICD-10-CM F19.951": 'F19.951' from "ICD10CM"
code "ICD-10-CM F19.959": 'F19.959' from "ICD10CM"
code "ICD-10-CM F19.96": 'F19.96' from "ICD10CM"
code "ICD-10-CM F19.97": 'F19.97' from "ICD10CM"
code "ICD-10-CM F19.980": 'F19.980' from "ICD10CM"
code "ICD-10-CM F19.981": 'F19.981' from "ICD10CM"
code "ICD-10-CM F19.982": 'F19.982' from "ICD10CM"
code "ICD-10-CM F19.988": 'F19.988' from "ICD10CM"
code "ICD-10-CM F19.99": 'F19.99' from "ICD10CM"
code "ICD-10-CM F20.0": 'F20.0' from "ICD10CM"
code "ICD-10-CM F20.1": 'F20.1' from "ICD10CM"
code "ICD-10-CM F20.2": 'F20.2' from "ICD10CM"
code "ICD-10-CM F20.3": 'F20.3' from "ICD10CM"
code "ICD-10-CM F20.5": 'F20.5' from "ICD10CM"
code "ICD-10-CM F20.81": 'F20.81' from "ICD10CM"
code "ICD-10-CM F20.89": 'F20.89' from "ICD10CM"
code "ICD-10-CM F20.9": 'F20.9' from "ICD10CM"
code "ICD-10-CM F21": 'F21' from "ICD10CM"
code "ICD-10-CM F22": 'F22' from "ICD10CM"
code "ICD-10-CM F23": 'F23' from "ICD10CM"
code "ICD-10-CM F24": 'F24' from "ICD10CM"
code "ICD-10-CM F25.0": 'F25.0' from "ICD10CM"
code "ICD-10-CM F25.1": 'F25.1' from "ICD10CM"
code "ICD-10-CM F25.8": 'F25.8' from "ICD10CM"
code "ICD-10-CM F25.9": 'F25.9' from "ICD10CM"
code "ICD-10-CM F28": 'F28' from "ICD10CM"
code "ICD-10-CM F29": 'F29' from "ICD10CM"
code "ICD-10-CM F30.10": 'F30.10' from "ICD10CM"
code "ICD-10-CM F30.11": 'F30.11' from "ICD10CM"
code "ICD-10-CM F30.12": 'F30.12' from "ICD10CM"
code "ICD-10-CM F30.13": 'F30.13' from "ICD10CM"
code "ICD-10-CM F30.2": 'F30.2' from "ICD10CM"
code "ICD-10-CM F30.3": 'F30.3' from "ICD10CM"
code "ICD-10-CM F30.4": 'F30.4' from "ICD10CM"
code "ICD-10-CM F30.8": 'F30.8' from "ICD10CM"
code "ICD-10-CM F30.9": 'F30.9' from "ICD10CM"
code "ICD-10-CM F31.0": 'F31.0' from "ICD10CM"
code "ICD-10-CM F31.10": 'F31.10' from "ICD10CM"
code "ICD-10-CM F31.11": 'F31.11' from "ICD10CM"
code "ICD-10-CM F31.12": 'F31.12' from "ICD10CM"
code "ICD-10-CM F31.13": 'F31.13' from "ICD10CM"
code "ICD-10-CM F31.2": 'F31.2' from "ICD10CM"
code "ICD-10-CM F31.30": 'F31.30' from "ICD10CM"
code "ICD-10-CM F31.31": 'F31.31' from "ICD10CM"
code "ICD-10-CM F31.32": 'F31.32' from "ICD10CM"
code "ICD-10-CM F31.4": 'F31.4' from "ICD10CM"
code "ICD-10-CM F31.5": 'F31.5' from "ICD10CM"
code "ICD-10-CM F31.60": 'F31.60' from "ICD10CM"
code "ICD-10-CM F31.61": 'F31.61' from "ICD10CM"
code "ICD-10-CM F31.62": 'F31.62' from "ICD10CM"
code "ICD-10-CM F31.63": 'F31.63' from "ICD10CM"
code "ICD-10-CM F31.64": 'F31.64' from "ICD10CM"
code "ICD-10-CM F31.70": 'F31.70' from "ICD10CM"
code "ICD-10-CM F31.71": 'F31.71' from "ICD10CM"
code "ICD-10-CM F31.72": 'F31.72' from "ICD10CM"
code "ICD-10-CM F31.73": 'F31.73' from "ICD10CM"
code "ICD-10-CM F31.74": 'F31.74' from "ICD10CM"
code "ICD-10-CM F31.75": 'F31.75' from "ICD10CM"
code "ICD-10-CM F31.76": 'F31.76' from "ICD10CM"
code "ICD-10-CM F31.77": 'F31.77' from "ICD10CM"
code "ICD-10-CM F31.78": 'F31.78' from "ICD10CM"
code "ICD-10-CM F31.81": 'F31.81' from "ICD10CM"
code "ICD-10-CM F31.89": 'F31.89' from "ICD10CM"
code "ICD-10-CM F31.9": 'F31.9' from "ICD10CM"
code "ICD-10-CM F32.A": 'F32.A' from "ICD10CM"
code "ICD-10-CM F32.0": 'F32.0' from "ICD10CM"
code "ICD-10-CM F32.1": 'F32.1' from "ICD10CM"
code "ICD-10-CM F32.2": 'F32.2' from "ICD10CM"
code "ICD-10-CM F32.3": 'F32.3' from "ICD10CM"
code "ICD-10-CM F32.4": 'F32.4' from "ICD10CM"
code "ICD-10-CM F32.5": 'F32.5' from "ICD10CM"
code "ICD-10-CM F32.81": 'F32.81' from "ICD10CM"
code "ICD-10-CM F32.89": 'F32.89' from "ICD10CM"
code "ICD-10-CM F32.9": 'F32.9' from "ICD10CM"
code "ICD-10-CM F33.0": 'F33.0' from "ICD10CM"
code "ICD-10-CM F33.1": 'F33.1' from "ICD10CM"
code "ICD-10-CM F33.2": 'F33.2' from "ICD10CM"
code "ICD-10-CM F33.3": 'F33.3' from "ICD10CM"
code "ICD-10-CM F33.40": 'F33.40' from "ICD10CM"
code "ICD-10-CM F33.41": 'F33.41' from "ICD10CM"
code "ICD-10-CM F33.42": 'F33.42' from "ICD10CM"
code "ICD-10-CM F33.8": 'F33.8' from "ICD10CM"
code "ICD-10-CM F33.9": 'F33.9' from "ICD10CM"
code "ICD-10-CM F34.0": 'F34.0' from "ICD10CM"
code "ICD-10-CM F34.1": 'F34.1' from "ICD10CM"
code "ICD-10-CM F34.81": 'F34.81' from "ICD10CM"
code "ICD-10-CM F34.89": 'F34.89' from "ICD10CM"
code "ICD-10-CM F34.9": 'F34.9' from "ICD10CM"
code "ICD-10-CM F39": 'F39' from "ICD10CM"
code "ICD-10-CM F40.00": 'F40.00' from "ICD10CM"
code "ICD-10-CM F40.01": 'F40.01' from "ICD10CM"
code "ICD-10-CM F40.02": 'F40.02' from "ICD10CM"
code "ICD-10-CM F40.10": 'F40.10' from "ICD10CM"
code "ICD-10-CM F40.11": 'F40.11' from "ICD10CM"
code "ICD-10-CM F40.210": 'F40.210' from "ICD10CM"
code "ICD-10-CM F40.218": 'F40.218' from "ICD10CM"
code "ICD-10-CM F40.220": 'F40.220' from "ICD10CM"
code "ICD-10-CM F40.228": 'F40.228' from "ICD10CM"
code "ICD-10-CM F40.230": 'F40.230' from "ICD10CM"
code "ICD-10-CM F40.231": 'F40.231' from "ICD10CM"
code "ICD-10-CM F40.232": 'F40.232' from "ICD10CM"
code "ICD-10-CM F40.233": 'F40.233' from "ICD10CM"
code "ICD-10-CM F40.240": 'F40.240' from "ICD10CM"
code "ICD-10-CM F40.241": 'F40.241' from "ICD10CM"
code "ICD-10-CM F40.242": 'F40.242' from "ICD10CM"
code "ICD-10-CM F40.243": 'F40.243' from "ICD10CM"
code "ICD-10-CM F40.248": 'F40.248' from "ICD10CM"
code "ICD-10-CM F40.290": 'F40.290' from "ICD10CM"
code "ICD-10-CM F40.291": 'F40.291' from "ICD10CM"
code "ICD-10-CM F40.298": 'F40.298' from "ICD10CM"
code "ICD-10-CM F40.8": 'F40.8' from "ICD10CM"
code "ICD-10-CM F40.9": 'F40.9' from "ICD10CM"
code "ICD-10-CM F41.0": 'F41.0' from "ICD10CM"
code "ICD-10-CM F41.1": 'F41.1' from "ICD10CM"
code "ICD-10-CM F41.3": 'F41.3' from "ICD10CM"
code "ICD-10-CM F41.8": 'F41.8' from "ICD10CM"
code "ICD-10-CM F41.9": 'F41.9' from "ICD10CM"
code "ICD-10-CM F42.2": 'F42.2' from "ICD10CM"
code "ICD-10-CM F42.3": 'F42.3' from "ICD10CM"
code "ICD-10-CM F42.4": 'F42.4' from "ICD10CM"
code "ICD-10-CM F42.8": 'F42.8' from "ICD10CM"
code "ICD-10-CM F42.9": 'F42.9' from "ICD10CM"
code "ICD-10-CM F43.0": 'F43.0' from "ICD10CM"
code "ICD-10-CM F43.10": 'F43.10' from "ICD10CM"
code "ICD-10-CM F43.11": 'F43.11' from "ICD10CM"
code "ICD-10-CM F43.12": 'F43.12' from "ICD10CM"
code "ICD-10-CM F43.20": 'F43.20' from "ICD10CM"
code "ICD-10-CM F43.21": 'F43.21' from "ICD10CM"
code "ICD-10-CM F43.22": 'F43.22' from "ICD10CM"
code "ICD-10-CM F43.23": 'F43.23' from "ICD10CM"
code "ICD-10-CM F43.24": 'F43.24' from "ICD10CM"
code "ICD-10-CM F43.25": 'F43.25' from "ICD10CM"
code "ICD-10-CM F43.29": 'F43.29' from "ICD10CM"
code "ICD-10-CM F43.81": 'F43.81' from "ICD10CM"
code "ICD-10-CM F43.89": 'F43.89' from "ICD10CM"
code "ICD-10-CM F43.9": 'F43.9' from "ICD10CM"
code "ICD-10-CM F44.0": 'F44.0' from "ICD10CM"
code "ICD-10-CM F44.1": 'F44.1' from "ICD10CM"
code "ICD-10-CM F44.2": 'F44.2' from "ICD10CM"
code "ICD-10-CM F44.4": 'F44.4' from "ICD10CM"
code "ICD-10-CM F44.5": 'F44.5' from "ICD10CM"
code "ICD-10-CM F44.6": 'F44.6' from "ICD10CM"
code "ICD-10-CM F44.7": 'F44.7' from "ICD10CM"
code "ICD-10-CM F44.81": 'F44.81' from "ICD10CM"
code "ICD-10-CM F44.89": 'F44.89' from "ICD10CM"
code "ICD-10-CM F44.9": 'F44.9' from "ICD10CM"
code "ICD-10-CM F45.0": 'F45.0' from "ICD10CM"
code "ICD-10-CM F45.1": 'F45.1' from "ICD10CM"
code "ICD-10-CM F45.20": 'F45.20' from "ICD10CM"
code "ICD-10-CM F45.21": 'F45.21' from "ICD10CM"
code "ICD-10-CM F45.22": 'F45.22' from "ICD10CM"
code "ICD-10-CM F45.29": 'F45.29' from "ICD10CM"
code "ICD-10-CM F45.41": 'F45.41' from "ICD10CM"
code "ICD-10-CM F45.42": 'F45.42' from "ICD10CM"
code "ICD-10-CM F45.8": 'F45.8' from "ICD10CM"
code "ICD-10-CM F45.9": 'F45.9' from "ICD10CM"
code "ICD-10-CM F48.1": 'F48.1' from "ICD10CM"
code "ICD-10-CM F48.2": 'F48.2' from "ICD10CM"
code "ICD-10-CM F48.8": 'F48.8' from "ICD10CM"
code "ICD-10-CM F48.9": 'F48.9' from "ICD10CM"
code "ICD-10-CM F50.00": 'F50.00' from "ICD10CM"
code "ICD-10-CM F50.010": 'F50.010' from "ICD10CM"
code "ICD-10-CM F50.011": 'F50.011' from "ICD10CM"
code "ICD-10-CM F50.012": 'F50.012' from "ICD10CM"
code "ICD-10-CM F50.013": 'F50.013' from "ICD10CM"
code "ICD-10-CM F50.014": 'F50.014' from "ICD10CM"
code "ICD-10-CM F50.019": 'F50.019' from "ICD10CM"
code "ICD-10-CM F50.020": 'F50.020' from "ICD10CM"
code "ICD-10-CM F50.021": 'F50.021' from "ICD10CM"
code "ICD-10-CM F50.022": 'F50.022' from "ICD10CM"
code "ICD-10-CM F50.023": 'F50.023' from "ICD10CM"
code "ICD-10-CM F50.024": 'F50.024' from "ICD10CM"
code "ICD-10-CM F50.029": 'F50.029' from "ICD10CM"
code "ICD-10-CM F50.20": 'F50.20' from "ICD10CM"
code "ICD-10-CM F50.21": 'F50.21' from "ICD10CM"
code "ICD-10-CM F50.22": 'F50.22' from "ICD10CM"
code "ICD-10-CM F50.23": 'F50.23' from "ICD10CM"
code "ICD-10-CM F50.24": 'F50.24' from "ICD10CM"
code "ICD-10-CM F50.25": 'F50.25' from "ICD10CM"
code "ICD-10-CM F50.810": 'F50.810' from "ICD10CM"
code "ICD-10-CM F50.811": 'F50.811' from "ICD10CM"
code "ICD-10-CM F50.812": 'F50.812' from "ICD10CM"
code "ICD-10-CM F50.813": 'F50.813' from "ICD10CM"
code "ICD-10-CM F50.814": 'F50.814' from "ICD10CM"
code "ICD-10-CM F50.819": 'F50.819' from "ICD10CM"
code "ICD-10-CM F50.82": 'F50.82' from "ICD10CM"
code "ICD-10-CM F50.83": 'F50.83' from "ICD10CM"
code "ICD-10-CM F50.84": 'F50.84' from "ICD10CM"
code "ICD-10-CM F50.89": 'F50.89' from "ICD10CM"
code "ICD-10-CM F50.9": 'F50.9' from "ICD10CM"
code "ICD-10-CM F51.01": 'F51.01' from "ICD10CM"
code "ICD-10-CM F51.02": 'F51.02' from "ICD10CM"
code "ICD-10-CM F51.03": 'F51.03' from "ICD10CM"
code "ICD-10-CM F51.04": 'F51.04' from "ICD10CM"
code "ICD-10-CM F51.05": 'F51.05' from "ICD10CM"
code "ICD-10-CM F51.09": 'F51.09' from "ICD10CM"
code "ICD-10-CM F51.11": 'F51.11' from "ICD10CM"
code "ICD-10-CM F51.12": 'F51.12' from "ICD10CM"
code "ICD-10-CM F51.13": 'F51.13' from "ICD10CM"
code "ICD-10-CM F51.19": 'F51.19' from "ICD10CM"
code "ICD-10-CM F51.3": 'F51.3' from "ICD10CM"
code "ICD-10-CM F51.4": 'F51.4' from "ICD10CM"
code "ICD-10-CM F51.5": 'F51.5' from "ICD10CM"
code "ICD-10-CM F51.8": 'F51.8' from "ICD10CM"
code "ICD-10-CM F51.9": 'F51.9' from "ICD10CM"
code "ICD-10-CM F52.0": 'F52.0' from "ICD10CM"
code "ICD-10-CM F52.1": 'F52.1' from "ICD10CM"
code "ICD-10-CM F52.21": 'F52.21' from "ICD10CM"
code "ICD-10-CM F52.22": 'F52.22' from "ICD10CM"
code "ICD-10-CM F52.31": 'F52.31' from "ICD10CM"
code "ICD-10-CM F52.32": 'F52.32' from "ICD10CM"
code "ICD-10-CM F52.4": 'F52.4' from "ICD10CM"
code "ICD-10-CM F52.5": 'F52.5' from "ICD10CM"
code "ICD-10-CM F52.6": 'F52.6' from "ICD10CM"
code "ICD-10-CM F52.8": 'F52.8' from "ICD10CM"
code "ICD-10-CM F52.9": 'F52.9' from "ICD10CM"
code "ICD-10-CM F53.0": 'F53.0' from "ICD10CM"
code "ICD-10-CM F53.1": 'F53.1' from "ICD10CM"
code "ICD-10-CM F55.0": 'F55.0' from "ICD10CM"
code "ICD-10-CM F55.1": 'F55.1' from "ICD10CM"
code "ICD-10-CM F55.2": 'F55.2' from "ICD10CM"
code "ICD-10-CM F55.3": 'F55.3' from "ICD10CM"
code "ICD-10-CM F55.4": 'F55.4' from "ICD10CM"
code "ICD-10-CM F55.8": 'F55.8' from "ICD10CM"
code "ICD-10-CM F59": 'F59' from "ICD10CM"
code "ICD-10-CM F60.0": 'F60.0' from "ICD10CM"
code "ICD-10-CM F60.1": 'F60.1' from "ICD10CM"
code "ICD-10-CM F60.2": 'F60.2' from "ICD10CM"
code "ICD-10-CM F60.3": 'F60.3' from "ICD10CM"
code "ICD-10-CM F60.4": 'F60.4' from "ICD10CM"
code "ICD-10-CM F60.5": 'F60.5' from "ICD10CM"
code "ICD-10-CM F60.6": 'F60.6' from "ICD10CM"
code "ICD-10-CM F60.7": 'F60.7' from "ICD10CM"
code "ICD-10-CM F60.81": 'F60.81' from "ICD10CM"
code "ICD-10-CM F60.89": 'F60.89' from "ICD10CM"
code "ICD-10-CM F60.9": 'F60.9' from "ICD10CM"
code "ICD-10-CM F63.0": 'F63.0' from "ICD10CM"
code "ICD-10-CM F63.1": 'F63.1' from "ICD10CM"
code "ICD-10-CM F63.2": 'F63.2' from "ICD10CM"
code "ICD-10-CM F63.3": 'F63.3' from "ICD10CM"
code "ICD-10-CM F63.81": 'F63.81' from "ICD10CM"
code "ICD-10-CM F63.89": 'F63.89' from "ICD10CM"
code "ICD-10-CM F63.9": 'F63.9' from "ICD10CM"
code "ICD-10-CM F64.0": 'F64.0' from "ICD10CM"
code "ICD-10-CM F64.1": 'F64.1' from "ICD10CM"
code "ICD-10-CM F64.2": 'F64.2' from "ICD10CM"
code "ICD-10-CM F64.8": 'F64.8' from "ICD10CM"
code "ICD-10-CM F64.9": 'F64.9' from "ICD10CM"
code "ICD-10-CM F65.0": 'F65.0' from "ICD10CM"
code "ICD-10-CM F65.1": 'F65.1' from "ICD10CM"
code "ICD-10-CM F65.2": 'F65.2' from "ICD10CM"
code "ICD-10-CM F65.3": 'F65.3' from "ICD10CM"
code "ICD-10-CM F65.4": 'F65.4' from "ICD10CM"
code "ICD-10-CM F65.50": 'F65.50' from "ICD10CM"
code "ICD-10-CM F65.51": 'F65.51' from "ICD10CM"
code "ICD-10-CM F65.52": 'F65.52' from "ICD10CM"
code "ICD-10-CM F65.81": 'F65.81' from "ICD10CM"
code "ICD-10-CM F65.89": 'F65.89' from "ICD10CM"
code "ICD-10-CM F65.9": 'F65.9' from "ICD10CM"
code "ICD-10-CM F66": 'F66' from "ICD10CM"
code "ICD-10-CM F68.A": 'F68.A' from "ICD10CM"
code "ICD-10-CM F68.10": 'F68.10' from "ICD10CM"
code "ICD-10-CM F68.11": 'F68.11' from "ICD10CM"
code "ICD-10-CM F68.12": 'F68.12' from "ICD10CM"
code "ICD-10-CM F68.13": 'F68.13' from "ICD10CM"
code "ICD-10-CM F68.8": 'F68.8' from "ICD10CM"
code "ICD-10-CM F69": 'F69' from "ICD10CM"
code "ICD-10-CM F70": 'F70' from "ICD10CM"
code "ICD-10-CM F71": 'F71' from "ICD10CM"
code "ICD-10-CM F72": 'F72' from "ICD10CM"
code "ICD-10-CM F73": 'F73' from "ICD10CM"
code "ICD-10-CM F78.A1": 'F78.A1' from "ICD10CM"
code "ICD-10-CM F78.A9": 'F78.A9' from "ICD10CM"
code "ICD-10-CM F79": 'F79' from "ICD10CM"
code "ICD-10-CM F80.0": 'F80.0' from "ICD10CM"
code "ICD-10-CM F80.1": 'F80.1' from "ICD10CM"
code "ICD-10-CM F80.2": 'F80.2' from "ICD10CM"
code "ICD-10-CM F80.4": 'F80.4' from "ICD10CM"
code "ICD-10-CM F80.81": 'F80.81' from "ICD10CM"
code "ICD-10-CM F80.82": 'F80.82' from "ICD10CM"
code "ICD-10-CM F80.89": 'F80.89' from "ICD10CM"
code "ICD-10-CM F80.9": 'F80.9' from "ICD10CM"
code "ICD-10-CM F81.0": 'F81.0' from "ICD10CM"
code "ICD-10-CM F81.2": 'F81.2' from "ICD10CM"
code "ICD-10-CM F81.81": 'F81.81' from "ICD10CM"
code "ICD-10-CM F81.89": 'F81.89' from "ICD10CM"
code "ICD-10-CM F81.9": 'F81.9' from "ICD10CM"
code "ICD-10-CM F82": 'F82' from "ICD10CM"
code "ICD-10-CM F84.0": 'F84.0' from "ICD10CM"
code "ICD-10-CM F84.2": 'F84.2' from "ICD10CM"
code "ICD-10-CM F84.3": 'F84.3' from "ICD10CM"
code "ICD-10-CM F84.5": 'F84.5' from "ICD10CM"
code "ICD-10-CM F84.8": 'F84.8' from "ICD10CM"
code "ICD-10-CM F84.9": 'F84.9' from "ICD10CM"
code "ICD-10-CM F88": 'F88' from "ICD10CM"
code "ICD-10-CM F89": 'F89' from "ICD10CM"
code "ICD-10-CM F90.0": 'F90.0' from "ICD10CM"
code "ICD-10-CM F90.1": 'F90.1' from "ICD10CM"
code "ICD-10-CM F90.2": 'F90.2' from "ICD10CM"
code "ICD-10-CM F90.8": 'F90.8' from "ICD10CM"
code "ICD-10-CM F90.9": 'F90.9' from "ICD10CM"
code "ICD-10-CM F91.0": 'F91.0' from "ICD10CM"
code "ICD-10-CM F91.1": 'F91.1' from "ICD10CM"
code "ICD-10-CM F91.2": 'F91.2' from "ICD10CM"
code "ICD-10-CM F91.3": 'F91.3' from "ICD10CM"
code "ICD-10-CM F91.8": 'F91.8' from "ICD10CM"
code "ICD-10-CM F91.9": 'F91.9' from "ICD10CM"
code "ICD-10-CM F93.0": 'F93.0' from "ICD10CM"
code "ICD-10-CM F93.8": 'F93.8' from "ICD10CM"
code "ICD-10-CM F93.9": 'F93.9' from "ICD10CM"
code "ICD-10-CM F94.0": 'F94.0' from "ICD10CM"
code "ICD-10-CM F94.1": 'F94.1' from "ICD10CM"
code "ICD-10-CM F94.2": 'F94.2' from "ICD10CM"
code "ICD-10-CM F94.8": 'F94.8' from "ICD10CM"
code "ICD-10-CM F94.9": 'F94.9' from "ICD10CM"
code "ICD-10-CM F95.0": 'F95.0' from "ICD10CM"
code "ICD-10-CM F95.1": 'F95.1' from "ICD10CM"
code "ICD-10-CM F95.2": 'F95.2' from "ICD10CM"
code "ICD-10-CM F95.8": 'F95.8' from "ICD10CM"
code "ICD-10-CM F95.9": 'F95.9' from "ICD10CM"
code "ICD-10-CM F98.0": 'F98.0' from "ICD10CM"
code "ICD-10-CM F98.1": 'F98.1' from "ICD10CM"
code "ICD-10-CM F98.21": 'F98.21' from "ICD10CM"
code "ICD-10-CM F98.29": 'F98.29' from "ICD10CM"
code "ICD-10-CM F98.3": 'F98.3' from "ICD10CM"
code "ICD-10-CM F98.4": 'F98.4' from "ICD10CM"
code "ICD-10-CM F98.5": 'F98.5' from "ICD10CM"
code "ICD-10-CM F98.8": 'F98.8' from "ICD10CM"
code "ICD-10-CM F98.9": 'F98.9' from "ICD10CM"
code "ICD-10-CM F99": 'F99' from "ICD10CM"
code "ICD-10-CM G25.61": 'G25.61' from "ICD10CM"
code "ICD-10-CM R40.1": 'R40.1' from "ICD10CM"
code "ICD-10-CM R40.4": 'R40.4' from "ICD10CM"
code "ICD-10-CM R41.0": 'R41.0' from "ICD10CM"
code "ICD-10-CM R41.1": 'R41.1' from "ICD10CM"
code "ICD-10-CM R41.2": 'R41.2' from "ICD10CM"
code "ICD-10-CM R41.3": 'R41.3' from "ICD10CM"
code "ICD-10-CM R41.82": 'R41.82' from "ICD10CM"
code "ICD-10-CM R41.85": 'R41.85' from "ICD10CM"
code "ICD-10-CM R41.89": 'R41.89' from "ICD10CM"
code "ICD-10-CM R44.0": 'R44.0' from "ICD10CM"
code "ICD-10-CM R44.1": 'R44.1' from "ICD10CM"
code "ICD-10-CM R44.2": 'R44.2' from "ICD10CM"
code "ICD-10-CM R44.3": 'R44.3' from "ICD10CM"
code "ICD-10-CM R44.8": 'R44.8' from "ICD10CM"
code "ICD-10-CM R45.0": 'R45.0' from "ICD10CM"
code "ICD-10-CM R45.1": 'R45.1' from "ICD10CM"
code "ICD-10-CM R45.2": 'R45.2' from "ICD10CM"
code "ICD-10-CM R45.3": 'R45.3' from "ICD10CM"
code "ICD-10-CM R45.4": 'R45.4' from "ICD10CM"
code "ICD-10-CM R45.5": 'R45.5' from "ICD10CM"
code "ICD-10-CM R45.6": 'R45.6' from "ICD10CM"
code "ICD-10-CM R45.7": 'R45.7' from "ICD10CM"
code "ICD-10-CM R45.81": 'R45.81' from "ICD10CM"
code "ICD-10-CM R45.82": 'R45.82' from "ICD10CM"
code "ICD-10-CM R45.83": 'R45.83' from "ICD10CM"
code "ICD-10-CM R45.84": 'R45.84' from "ICD10CM"
code "ICD-10-CM R45.88": 'R45.88' from "ICD10CM"
code "ICD-10-CM R45.850": 'R45.850' from "ICD10CM"
code "ICD-10-CM R45.851": 'R45.851' from "ICD10CM"
code "ICD-10-CM R45.86": 'R45.86' from "ICD10CM"
code "ICD-10-CM R45.87": 'R45.87' from "ICD10CM"
code "ICD-10-CM R45.89": 'R45.89' from "ICD10CM"
code "ICD-10-CM R46.1": 'R46.1' from "ICD10CM"
code "ICD-10-CM R46.2": 'R46.2' from "ICD10CM"
code "ICD-10-CM R46.3": 'R46.3' from "ICD10CM"
code "ICD-10-CM R46.5": 'R46.5' from "ICD10CM"
code "ICD-10-CM R46.6": 'R46.6' from "ICD10CM"
code "ICD-10-CM R46.7": 'R46.7' from "ICD10CM"
code "ICD-10-CM R46.81": 'R46.81' from "ICD10CM"
code "ICD-10-CM R46.89": 'R46.89' from "ICD10CM"
code "ICD-10-CM T14.91XA": 'T14.91XA' from "ICD10CM"
code "ICD-10-CM T14.91XD": 'T14.91XD' from "ICD10CM"
code "ICD-10-CM T14.91XS": 'T14.91XS' from "ICD10CM"
code "ICD-10-CM T36.0X2A": 'T36.0X2A' from "ICD10CM"
code "ICD-10-CM T36.0X2D": 'T36.0X2D' from "ICD10CM"
code "ICD-10-CM T36.0X2S": 'T36.0X2S' from "ICD10CM"
code "ICD-10-CM T36.1X2A": 'T36.1X2A' from "ICD10CM"
code "ICD-10-CM T36.1X2D": 'T36.1X2D' from "ICD10CM"
code "ICD-10-CM T36.1X2S": 'T36.1X2S' from "ICD10CM"
code "ICD-10-CM T36.2X2A": 'T36.2X2A' from "ICD10CM"
code "ICD-10-CM T36.2X2D": 'T36.2X2D' from "ICD10CM"
code "ICD-10-CM T36.2X2S": 'T36.2X2S' from "ICD10CM"
code "ICD-10-CM T36.3X2A": 'T36.3X2A' from "ICD10CM"
code "ICD-10-CM T36.3X2D": 'T36.3X2D' from "ICD10CM"
code "ICD-10-CM T36.3X2S": 'T36.3X2S' from "ICD10CM"
code "ICD-10-CM T36.4X2A": 'T36.4X2A' from "ICD10CM"
code "ICD-10-CM T36.4X2D": 'T36.4X2D' from "ICD10CM"
code "ICD-10-CM T36.4X2S": 'T36.4X2S' from "ICD10CM"
code "ICD-10-CM T36.5X2A": 'T36.5X2A' from "ICD10CM"
code "ICD-10-CM T36.5X2D": 'T36.5X2D' from "ICD10CM"
code "ICD-10-CM T36.5X2S": 'T36.5X2S' from "ICD10CM"
code "ICD-10-CM T36.6X2A": 'T36.6X2A' from "ICD10CM"
code "ICD-10-CM T36.6X2D": 'T36.6X2D' from "ICD10CM"
code "ICD-10-CM T36.6X2S": 'T36.6X2S' from "ICD10CM"
code "ICD-10-CM T36.7X2A": 'T36.7X2A' from "ICD10CM"
code "ICD-10-CM T36.7X2D": 'T36.7X2D' from "ICD10CM"
code "ICD-10-CM T36.7X2S": 'T36.7X2S' from "ICD10CM"
code "ICD-10-CM T36.8X2A": 'T36.8X2A' from "ICD10CM"
code "ICD-10-CM T36.8X2D": 'T36.8X2D' from "ICD10CM"
code "ICD-10-CM T36.8X2S": 'T36.8X2S' from "ICD10CM"
code "ICD-10-CM T36.92XA": 'T36.92XA' from "ICD10CM"
code "ICD-10-CM T36.92XD": 'T36.92XD' from "ICD10CM"
code "ICD-10-CM T36.92XS": 'T36.92XS' from "ICD10CM"
code "ICD-10-CM T37.0X2A": 'T37.0X2A' from "ICD10CM"
code "ICD-10-CM T37.0X2D": 'T37.0X2D' from "ICD10CM"
code "ICD-10-CM T37.0X2S": 'T37.0X2S' from "ICD10CM"
code "ICD-10-CM T37.1X2A": 'T37.1X2A' from "ICD10CM"
code "ICD-10-CM T37.1X2D": 'T37.1X2D' from "ICD10CM"
code "ICD-10-CM T37.1X2S": 'T37.1X2S' from "ICD10CM"
code "ICD-10-CM T37.2X2A": 'T37.2X2A' from "ICD10CM"
code "ICD-10-CM T37.2X2D": 'T37.2X2D' from "ICD10CM"
code "ICD-10-CM T37.2X2S": 'T37.2X2S' from "ICD10CM"
code "ICD-10-CM T37.3X2A": 'T37.3X2A' from "ICD10CM"
code "ICD-10-CM T37.3X2D": 'T37.3X2D' from "ICD10CM"
code "ICD-10-CM T37.3X2S": 'T37.3X2S' from "ICD10CM"
code "ICD-10-CM T37.4X2A": 'T37.4X2A' from "ICD10CM"
code "ICD-10-CM T37.4X2D": 'T37.4X2D' from "ICD10CM"
code "ICD-10-CM T37.4X2S": 'T37.4X2S' from "ICD10CM"
code "ICD-10-CM T37.5X2A": 'T37.5X2A' from "ICD10CM"
code "ICD-10-CM T37.5X2D": 'T37.5X2D' from "ICD10CM"
code "ICD-10-CM T37.5X2S": 'T37.5X2S' from "ICD10CM"
code "ICD-10-CM T37.8X2A": 'T37.8X2A' from "ICD10CM"
code "ICD-10-CM T37.8X2D": 'T37.8X2D' from "ICD10CM"
code "ICD-10-CM T37.8X2S": 'T37.8X2S' from "ICD10CM"
code "ICD-10-CM T37.92XA": 'T37.92XA' from "ICD10CM"
code "ICD-10-CM T37.92XD": 'T37.92XD' from "ICD10CM"
code "ICD-10-CM T37.92XS": 'T37.92XS' from "ICD10CM"
code "ICD-10-CM T38.0X2A": 'T38.0X2A' from "ICD10CM"
code "ICD-10-CM T38.0X2D": 'T38.0X2D' from "ICD10CM"
code "ICD-10-CM T38.0X2S": 'T38.0X2S' from "ICD10CM"
code "ICD-10-CM T38.1X2A": 'T38.1X2A' from "ICD10CM"
code "ICD-10-CM T38.1X2D": 'T38.1X2D' from "ICD10CM"
code "ICD-10-CM T38.1X2S": 'T38.1X2S' from "ICD10CM"
code "ICD-10-CM T38.2X2A": 'T38.2X2A' from "ICD10CM"
code "ICD-10-CM T38.2X2D": 'T38.2X2D' from "ICD10CM"
code "ICD-10-CM T38.2X2S": 'T38.2X2S' from "ICD10CM"
code "ICD-10-CM T38.3X2A": 'T38.3X2A' from "ICD10CM"
code "ICD-10-CM T38.3X2D": 'T38.3X2D' from "ICD10CM"
code "ICD-10-CM T38.3X2S": 'T38.3X2S' from "ICD10CM"
code "ICD-10-CM T38.4X2A": 'T38.4X2A' from "ICD10CM"
code "ICD-10-CM T38.4X2D": 'T38.4X2D' from "ICD10CM"
code "ICD-10-CM T38.4X2S": 'T38.4X2S' from "ICD10CM"
code "ICD-10-CM T38.5X2A": 'T38.5X2A' from "ICD10CM"
code "ICD-10-CM T38.5X2D": 'T38.5X2D' from "ICD10CM"
code "ICD-10-CM T38.5X2S": 'T38.5X2S' from "ICD10CM"
code "ICD-10-CM T38.6X2A": 'T38.6X2A' from "ICD10CM"
code "ICD-10-CM T38.6X2D": 'T38.6X2D' from "ICD10CM"
code "ICD-10-CM T38.6X2S": 'T38.6X2S' from "ICD10CM"
code "ICD-10-CM T38.7X2A": 'T38.7X2A' from "ICD10CM"
code "ICD-10-CM T38.7X2D": 'T38.7X2D' from "ICD10CM"
code "ICD-10-CM T38.7X2S": 'T38.7X2S' from "ICD10CM"
code "ICD-10-CM T38.802A": 'T38.802A' from "ICD10CM"
code "ICD-10-CM T38.802D": 'T38.802D' from "ICD10CM"
code "ICD-10-CM T38.802S": 'T38.802S' from "ICD10CM"
code "ICD-10-CM T38.812A": 'T38.812A' from "ICD10CM"
code "ICD-10-CM T38.812D": 'T38.812D' from "ICD10CM"
code "ICD-10-CM T38.812S": 'T38.812S' from "ICD10CM"
code "ICD-10-CM T38.892A": 'T38.892A' from "ICD10CM"
code "ICD-10-CM T38.892D": 'T38.892D' from "ICD10CM"
code "ICD-10-CM T38.892S": 'T38.892S' from "ICD10CM"
code "ICD-10-CM T38.902A": 'T38.902A' from "ICD10CM"
code "ICD-10-CM T38.902D": 'T38.902D' from "ICD10CM"
code "ICD-10-CM T38.902S": 'T38.902S' from "ICD10CM"
code "ICD-10-CM T38.992A": 'T38.992A' from "ICD10CM"
code "ICD-10-CM T38.992D": 'T38.992D' from "ICD10CM"
code "ICD-10-CM T38.992S": 'T38.992S' from "ICD10CM"
code "ICD-10-CM T39.012A": 'T39.012A' from "ICD10CM"
code "ICD-10-CM T39.012D": 'T39.012D' from "ICD10CM"
code "ICD-10-CM T39.012S": 'T39.012S' from "ICD10CM"
code "ICD-10-CM T39.092A": 'T39.092A' from "ICD10CM"
code "ICD-10-CM T39.092D": 'T39.092D' from "ICD10CM"
code "ICD-10-CM T39.092S": 'T39.092S' from "ICD10CM"
code "ICD-10-CM T39.1X2A": 'T39.1X2A' from "ICD10CM"
code "ICD-10-CM T39.1X2D": 'T39.1X2D' from "ICD10CM"
code "ICD-10-CM T39.1X2S": 'T39.1X2S' from "ICD10CM"
code "ICD-10-CM T39.2X2A": 'T39.2X2A' from "ICD10CM"
code "ICD-10-CM T39.2X2D": 'T39.2X2D' from "ICD10CM"
code "ICD-10-CM T39.2X2S": 'T39.2X2S' from "ICD10CM"
code "ICD-10-CM T39.312A": 'T39.312A' from "ICD10CM"
code "ICD-10-CM T39.312D": 'T39.312D' from "ICD10CM"
code "ICD-10-CM T39.312S": 'T39.312S' from "ICD10CM"
code "ICD-10-CM T39.392A": 'T39.392A' from "ICD10CM"
code "ICD-10-CM T39.392D": 'T39.392D' from "ICD10CM"
code "ICD-10-CM T39.392S": 'T39.392S' from "ICD10CM"
code "ICD-10-CM T39.4X2A": 'T39.4X2A' from "ICD10CM"
code "ICD-10-CM T39.4X2D": 'T39.4X2D' from "ICD10CM"
code "ICD-10-CM T39.4X2S": 'T39.4X2S' from "ICD10CM"
code "ICD-10-CM T39.8X2A": 'T39.8X2A' from "ICD10CM"
code "ICD-10-CM T39.8X2D": 'T39.8X2D' from "ICD10CM"
code "ICD-10-CM T39.8X2S": 'T39.8X2S' from "ICD10CM"
code "ICD-10-CM T39.92XA": 'T39.92XA' from "ICD10CM"
code "ICD-10-CM T39.92XD": 'T39.92XD' from "ICD10CM"
code "ICD-10-CM T39.92XS": 'T39.92XS' from "ICD10CM"
code "ICD-10-CM T40.0X2A": 'T40.0X2A' from "ICD10CM"
code "ICD-10-CM T40.0X2D": 'T40.0X2D' from "ICD10CM"
code "ICD-10-CM T40.0X2S": 'T40.0X2S' from "ICD10CM"
code "ICD-10-CM T40.1X2A": 'T40.1X2A' from "ICD10CM"
code "ICD-10-CM T40.1X2D": 'T40.1X2D' from "ICD10CM"
code "ICD-10-CM T40.1X2S": 'T40.1X2S' from "ICD10CM"
code "ICD-10-CM T40.2X2A": 'T40.2X2A' from "ICD10CM"
code "ICD-10-CM T40.2X2D": 'T40.2X2D' from "ICD10CM"
code "ICD-10-CM T40.2X2S": 'T40.2X2S' from "ICD10CM"
code "ICD-10-CM T40.3X2A": 'T40.3X2A' from "ICD10CM"
code "ICD-10-CM T40.3X2D": 'T40.3X2D' from "ICD10CM"
code "ICD-10-CM T40.3X2S": 'T40.3X2S' from "ICD10CM"
code "ICD-10-CM T40.412A": 'T40.412A' from "ICD10CM"
code "ICD-10-CM T40.412D": 'T40.412D' from "ICD10CM"
code "ICD-10-CM T40.412S": 'T40.412S' from "ICD10CM"
code "ICD-10-CM T40.422A": 'T40.422A' from "ICD10CM"
code "ICD-10-CM T40.422D": 'T40.422D' from "ICD10CM"
code "ICD-10-CM T40.422S": 'T40.422S' from "ICD10CM"
code "ICD-10-CM T40.492A": 'T40.492A' from "ICD10CM"
code "ICD-10-CM T40.492D": 'T40.492D' from "ICD10CM"
code "ICD-10-CM T40.492S": 'T40.492S' from "ICD10CM"
code "ICD-10-CM T40.5X2A": 'T40.5X2A' from "ICD10CM"
code "ICD-10-CM T40.5X2D": 'T40.5X2D' from "ICD10CM"
code "ICD-10-CM T40.5X2S": 'T40.5X2S' from "ICD10CM"
code "ICD-10-CM T40.602A": 'T40.602A' from "ICD10CM"
code "ICD-10-CM T40.602D": 'T40.602D' from "ICD10CM"
code "ICD-10-CM T40.602S": 'T40.602S' from "ICD10CM"
code "ICD-10-CM T40.692A": 'T40.692A' from "ICD10CM"
code "ICD-10-CM T40.692D": 'T40.692D' from "ICD10CM"
code "ICD-10-CM T40.692S": 'T40.692S' from "ICD10CM"
code "ICD-10-CM T40.712A": 'T40.712A' from "ICD10CM"
code "ICD-10-CM T40.712D": 'T40.712D' from "ICD10CM"
code "ICD-10-CM T40.712S": 'T40.712S' from "ICD10CM"
code "ICD-10-CM T40.8X2A": 'T40.8X2A' from "ICD10CM"
code "ICD-10-CM T40.8X2D": 'T40.8X2D' from "ICD10CM"
code "ICD-10-CM T40.8X2S": 'T40.8X2S' from "ICD10CM"
code "ICD-10-CM T40.902A": 'T40.902A' from "ICD10CM"
code "ICD-10-CM T40.902D": 'T40.902D' from "ICD10CM"
code "ICD-10-CM T40.902S": 'T40.902S' from "ICD10CM"
code "ICD-10-CM T40.992A": 'T40.992A' from "ICD10CM"
code "ICD-10-CM T40.992D": 'T40.992D' from "ICD10CM"
code "ICD-10-CM T40.992S": 'T40.992S' from "ICD10CM"
code "ICD-10-CM T41.0X2A": 'T41.0X2A' from "ICD10CM"
code "ICD-10-CM T41.0X2D": 'T41.0X2D' from "ICD10CM"
code "ICD-10-CM T41.0X2S": 'T41.0X2S' from "ICD10CM"
code "ICD-10-CM T41.1X2A": 'T41.1X2A' from "ICD10CM"
code "ICD-10-CM T41.1X2D": 'T41.1X2D' from "ICD10CM"
code "ICD-10-CM T41.1X2S": 'T41.1X2S' from "ICD10CM"
code "ICD-10-CM T41.202A": 'T41.202A' from "ICD10CM"
code "ICD-10-CM T41.202D": 'T41.202D' from "ICD10CM"
code "ICD-10-CM T41.202S": 'T41.202S' from "ICD10CM"
code "ICD-10-CM T41.292A": 'T41.292A' from "ICD10CM"
code "ICD-10-CM T41.292D": 'T41.292D' from "ICD10CM"
code "ICD-10-CM T41.292S": 'T41.292S' from "ICD10CM"
code "ICD-10-CM T41.3X2A": 'T41.3X2A' from "ICD10CM"
code "ICD-10-CM T41.3X2D": 'T41.3X2D' from "ICD10CM"
code "ICD-10-CM T41.3X2S": 'T41.3X2S' from "ICD10CM"
code "ICD-10-CM T41.42XA": 'T41.42XA' from "ICD10CM"
code "ICD-10-CM T41.42XD": 'T41.42XD' from "ICD10CM"
code "ICD-10-CM T41.42XS": 'T41.42XS' from "ICD10CM"
code "ICD-10-CM T41.5X2A": 'T41.5X2A' from "ICD10CM"
code "ICD-10-CM T41.5X2D": 'T41.5X2D' from "ICD10CM"
code "ICD-10-CM T41.5X2S": 'T41.5X2S' from "ICD10CM"
code "ICD-10-CM T42.0X2A": 'T42.0X2A' from "ICD10CM"
code "ICD-10-CM T42.0X2D": 'T42.0X2D' from "ICD10CM"
code "ICD-10-CM T42.0X2S": 'T42.0X2S' from "ICD10CM"
code "ICD-10-CM T42.1X2A": 'T42.1X2A' from "ICD10CM"
code "ICD-10-CM T42.1X2D": 'T42.1X2D' from "ICD10CM"
code "ICD-10-CM T42.1X2S": 'T42.1X2S' from "ICD10CM"
code "ICD-10-CM T42.2X2A": 'T42.2X2A' from "ICD10CM"
code "ICD-10-CM T42.2X2D": 'T42.2X2D' from "ICD10CM"
code "ICD-10-CM T42.2X2S": 'T42.2X2S' from "ICD10CM"
code "ICD-10-CM T42.3X2A": 'T42.3X2A' from "ICD10CM"
code "ICD-10-CM T42.3X2D": 'T42.3X2D' from "ICD10CM"
code "ICD-10-CM T42.3X2S": 'T42.3X2S' from "ICD10CM"
code "ICD-10-CM T42.4X2A": 'T42.4X2A' from "ICD10CM"
code "ICD-10-CM T42.4X2D": 'T42.4X2D' from "ICD10CM"
code "ICD-10-CM T42.4X2S": 'T42.4X2S' from "ICD10CM"
code "ICD-10-CM T42.5X2A": 'T42.5X2A' from "ICD10CM"
code "ICD-10-CM T42.5X2D": 'T42.5X2D' from "ICD10CM"
code "ICD-10-CM T42.5X2S": 'T42.5X2S' from "ICD10CM"
code "ICD-10-CM T42.6X2A": 'T42.6X2A' from "ICD10CM"
code "ICD-10-CM T42.6X2D": 'T42.6X2D' from "ICD10CM"
code "ICD-10-CM T42.6X2S": 'T42.6X2S' from "ICD10CM"
code "ICD-10-CM T42.72XA": 'T42.72XA' from "ICD10CM"
code "ICD-10-CM T42.72XD": 'T42.72XD' from "ICD10CM"
code "ICD-10-CM T42.72XS": 'T42.72XS' from "ICD10CM"
code "ICD-10-CM T42.8X2A": 'T42.8X2A' from "ICD10CM"
code "ICD-10-CM T42.8X2D": 'T42.8X2D' from "ICD10CM"
code "ICD-10-CM T42.8X2S": 'T42.8X2S' from "ICD10CM"
code "ICD-10-CM T43.012A": 'T43.012A' from "ICD10CM"
code "ICD-10-CM T43.012D": 'T43.012D' from "ICD10CM"
code "ICD-10-CM T43.012S": 'T43.012S' from "ICD10CM"
code "ICD-10-CM T43.022A": 'T43.022A' from "ICD10CM"
code "ICD-10-CM T43.022D": 'T43.022D' from "ICD10CM"
code "ICD-10-CM T43.022S": 'T43.022S' from "ICD10CM"
code "ICD-10-CM T43.1X2A": 'T43.1X2A' from "ICD10CM"
code "ICD-10-CM T43.1X2D": 'T43.1X2D' from "ICD10CM"
code "ICD-10-CM T43.1X2S": 'T43.1X2S' from "ICD10CM"
code "ICD-10-CM T43.202A": 'T43.202A' from "ICD10CM"
code "ICD-10-CM T43.202D": 'T43.202D' from "ICD10CM"
code "ICD-10-CM T43.202S": 'T43.202S' from "ICD10CM"
code "ICD-10-CM T43.212A": 'T43.212A' from "ICD10CM"
code "ICD-10-CM T43.212D": 'T43.212D' from "ICD10CM"
code "ICD-10-CM T43.212S": 'T43.212S' from "ICD10CM"
code "ICD-10-CM T43.222A": 'T43.222A' from "ICD10CM"
code "ICD-10-CM T43.222D": 'T43.222D' from "ICD10CM"
code "ICD-10-CM T43.222S": 'T43.222S' from "ICD10CM"
code "ICD-10-CM T43.292A": 'T43.292A' from "ICD10CM"
code "ICD-10-CM T43.292D": 'T43.292D' from "ICD10CM"
code "ICD-10-CM T43.292S": 'T43.292S' from "ICD10CM"
code "ICD-10-CM T43.3X2A": 'T43.3X2A' from "ICD10CM"
code "ICD-10-CM T43.3X2D": 'T43.3X2D' from "ICD10CM"
code "ICD-10-CM T43.3X2S": 'T43.3X2S' from "ICD10CM"
code "ICD-10-CM T43.4X2A": 'T43.4X2A' from "ICD10CM"
code "ICD-10-CM T43.4X2D": 'T43.4X2D' from "ICD10CM"
code "ICD-10-CM T43.4X2S": 'T43.4X2S' from "ICD10CM"
code "ICD-10-CM T43.502A": 'T43.502A' from "ICD10CM"
code "ICD-10-CM T43.502D": 'T43.502D' from "ICD10CM"
code "ICD-10-CM T43.502S": 'T43.502S' from "ICD10CM"
code "ICD-10-CM T43.592A": 'T43.592A' from "ICD10CM"
code "ICD-10-CM T43.592D": 'T43.592D' from "ICD10CM"
code "ICD-10-CM T43.592S": 'T43.592S' from "ICD10CM"
code "ICD-10-CM T43.602A": 'T43.602A' from "ICD10CM"
code "ICD-10-CM T43.602D": 'T43.602D' from "ICD10CM"
code "ICD-10-CM T43.602S": 'T43.602S' from "ICD10CM"
code "ICD-10-CM T43.612A": 'T43.612A' from "ICD10CM"
code "ICD-10-CM T43.612D": 'T43.612D' from "ICD10CM"
code "ICD-10-CM T43.612S": 'T43.612S' from "ICD10CM"
code "ICD-10-CM T43.622A": 'T43.622A' from "ICD10CM"
code "ICD-10-CM T43.622D": 'T43.622D' from "ICD10CM"
code "ICD-10-CM T43.622S": 'T43.622S' from "ICD10CM"
code "ICD-10-CM T43.632A": 'T43.632A' from "ICD10CM"
code "ICD-10-CM T43.632D": 'T43.632D' from "ICD10CM"
code "ICD-10-CM T43.632S": 'T43.632S' from "ICD10CM"
code "ICD-10-CM T43.652A": 'T43.652A' from "ICD10CM"
code "ICD-10-CM T43.652D": 'T43.652D' from "ICD10CM"
code "ICD-10-CM T43.652S": 'T43.652S' from "ICD10CM"
code "ICD-10-CM T44.0X2A": 'T44.0X2A' from "ICD10CM"
code "ICD-10-CM T44.0X2D": 'T44.0X2D' from "ICD10CM"
code "ICD-10-CM T44.0X2S": 'T44.0X2S' from "ICD10CM"
code "ICD-10-CM T44.1X2A": 'T44.1X2A' from "ICD10CM"
code "ICD-10-CM T44.1X2D": 'T44.1X2D' from "ICD10CM"
code "ICD-10-CM T44.1X2S": 'T44.1X2S' from "ICD10CM"
code "ICD-10-CM T44.2X2A": 'T44.2X2A' from "ICD10CM"
code "ICD-10-CM T44.2X2D": 'T44.2X2D' from "ICD10CM"
code "ICD-10-CM T44.2X2S": 'T44.2X2S' from "ICD10CM"
code "ICD-10-CM T44.3X2A": 'T44.3X2A' from "ICD10CM"
code "ICD-10-CM T44.3X2D": 'T44.3X2D' from "ICD10CM"
code "ICD-10-CM T44.3X2S": 'T44.3X2S' from "ICD10CM"
code "ICD-10-CM T44.4X2A": 'T44.4X2A' from "ICD10CM"
code "ICD-10-CM T44.4X2D": 'T44.4X2D' from "ICD10CM"
code "ICD-10-CM T44.4X2S": 'T44.4X2S' from "ICD10CM"
code "ICD-10-CM T44.5X2A": 'T44.5X2A' from "ICD10CM"
code "ICD-10-CM T44.5X2D": 'T44.5X2D' from "ICD10CM"
code "ICD-10-CM T44.5X2S": 'T44.5X2S' from "ICD10CM"
code "ICD-10-CM T44.6X2A": 'T44.6X2A' from "ICD10CM"
code "ICD-10-CM T44.6X2D": 'T44.6X2D' from "ICD10CM"
code "ICD-10-CM T44.6X2S": 'T44.6X2S' from "ICD10CM"
code "ICD-10-CM T44.7X2A": 'T44.7X2A' from "ICD10CM"
code "ICD-10-CM T44.7X2D": 'T44.7X2D' from "ICD10CM"
code "ICD-10-CM T44.7X2S": 'T44.7X2S' from "ICD10CM"
code "ICD-10-CM T44.8X2A": 'T44.8X2A' from "ICD10CM"
code "ICD-10-CM T44.8X2D": 'T44.8X2D' from "ICD10CM"
code "ICD-10-CM T44.8X2S": 'T44.8X2S' from "ICD10CM"
code "ICD-10-CM T44.902A": 'T44.902A' from "ICD10CM"
code "ICD-10-CM T44.902D": 'T44.902D' from "ICD10CM"
code "ICD-10-CM T44.902S": 'T44.902S' from "ICD10CM"
code "ICD-10-CM T44.992A": 'T44.992A' from "ICD10CM"
code "ICD-10-CM T44.992D": 'T44.992D' from "ICD10CM"
code "ICD-10-CM T44.992S": 'T44.992S' from "ICD10CM"
code "ICD-10-CM T45.0X2A": 'T45.0X2A' from "ICD10CM"
code "ICD-10-CM T45.0X2D": 'T45.0X2D' from "ICD10CM"
code "ICD-10-CM T45.0X2S": 'T45.0X2S' from "ICD10CM"
code "ICD-10-CM T45.1X2A": 'T45.1X2A' from "ICD10CM"
code "ICD-10-CM T45.1X2D": 'T45.1X2D' from "ICD10CM"
code "ICD-10-CM T45.1X2S": 'T45.1X2S' from "ICD10CM"
code "ICD-10-CM T45.2X2A": 'T45.2X2A' from "ICD10CM"
code "ICD-10-CM T45.2X2D": 'T45.2X2D' from "ICD10CM"
code "ICD-10-CM T45.2X2S": 'T45.2X2S' from "ICD10CM"
code "ICD-10-CM T45.3X2A": 'T45.3X2A' from "ICD10CM"
code "ICD-10-CM T45.3X2D": 'T45.3X2D' from "ICD10CM"
code "ICD-10-CM T45.3X2S": 'T45.3X2S' from "ICD10CM"
code "ICD-10-CM T45.4X2A": 'T45.4X2A' from "ICD10CM"
code "ICD-10-CM T45.4X2D": 'T45.4X2D' from "ICD10CM"
code "ICD-10-CM T45.4X2S": 'T45.4X2S' from "ICD10CM"
code "ICD-10-CM T45.512A": 'T45.512A' from "ICD10CM"
code "ICD-10-CM T45.512D": 'T45.512D' from "ICD10CM"
code "ICD-10-CM T45.512S": 'T45.512S' from "ICD10CM"
code "ICD-10-CM T45.522A": 'T45.522A' from "ICD10CM"
code "ICD-10-CM T45.522D": 'T45.522D' from "ICD10CM"
code "ICD-10-CM T45.522S": 'T45.522S' from "ICD10CM"
code "ICD-10-CM T45.602A": 'T45.602A' from "ICD10CM"
code "ICD-10-CM T45.602D": 'T45.602D' from "ICD10CM"
code "ICD-10-CM T45.602S": 'T45.602S' from "ICD10CM"
code "ICD-10-CM T45.612A": 'T45.612A' from "ICD10CM"
code "ICD-10-CM T45.612D": 'T45.612D' from "ICD10CM"
code "ICD-10-CM T45.612S": 'T45.612S' from "ICD10CM"
code "ICD-10-CM T45.622A": 'T45.622A' from "ICD10CM"
code "ICD-10-CM T45.622D": 'T45.622D' from "ICD10CM"
code "ICD-10-CM T45.622S": 'T45.622S' from "ICD10CM"
code "ICD-10-CM T45.692A": 'T45.692A' from "ICD10CM"
code "ICD-10-CM T45.692D": 'T45.692D' from "ICD10CM"
code "ICD-10-CM T45.692S": 'T45.692S' from "ICD10CM"
code "ICD-10-CM T45.7X2A": 'T45.7X2A' from "ICD10CM"
code "ICD-10-CM T45.7X2D": 'T45.7X2D' from "ICD10CM"
code "ICD-10-CM T45.7X2S": 'T45.7X2S' from "ICD10CM"
code "ICD-10-CM T45.8X2A": 'T45.8X2A' from "ICD10CM"
code "ICD-10-CM T45.8X2D": 'T45.8X2D' from "ICD10CM"
code "ICD-10-CM T45.8X2S": 'T45.8X2S' from "ICD10CM"
code "ICD-10-CM T45.92XA": 'T45.92XA' from "ICD10CM"
code "ICD-10-CM T45.92XD": 'T45.92XD' from "ICD10CM"
code "ICD-10-CM T45.92XS": 'T45.92XS' from "ICD10CM"
code "ICD-10-CM T45.AX2A": 'T45.AX2A' from "ICD10CM"
code "ICD-10-CM T45.AX2D": 'T45.AX2D' from "ICD10CM"
code "ICD-10-CM T45.AX2S": 'T45.AX2S' from "ICD10CM"
code "ICD-10-CM T46.0X2A": 'T46.0X2A' from "ICD10CM"
code "ICD-10-CM T46.0X2D": 'T46.0X2D' from "ICD10CM"
code "ICD-10-CM T46.0X2S": 'T46.0X2S' from "ICD10CM"
code "ICD-10-CM T46.1X2A": 'T46.1X2A' from "ICD10CM"
code "ICD-10-CM T46.1X2D": 'T46.1X2D' from "ICD10CM"
code "ICD-10-CM T46.1X2S": 'T46.1X2S' from "ICD10CM"
code "ICD-10-CM T46.2X2A": 'T46.2X2A' from "ICD10CM"
code "ICD-10-CM T46.2X2D": 'T46.2X2D' from "ICD10CM"
code "ICD-10-CM T46.2X2S": 'T46.2X2S' from "ICD10CM"
code "ICD-10-CM T46.3X2A": 'T46.3X2A' from "ICD10CM"
code "ICD-10-CM T46.3X2D": 'T46.3X2D' from "ICD10CM"
code "ICD-10-CM T46.3X2S": 'T46.3X2S' from "ICD10CM"
code "ICD-10-CM T46.4X2A": 'T46.4X2A' from "ICD10CM"
code "ICD-10-CM T46.4X2D": 'T46.4X2D' from "ICD10CM"
code "ICD-10-CM T46.4X2S": 'T46.4X2S' from "ICD10CM"
code "ICD-10-CM T46.5X2A": 'T46.5X2A' from "ICD10CM"
code "ICD-10-CM T46.5X2D": 'T46.5X2D' from "ICD10CM"
code "ICD-10-CM T46.5X2S": 'T46.5X2S' from "ICD10CM"
code "ICD-10-CM T46.6X2A": 'T46.6X2A' from "ICD10CM"
code "ICD-10-CM T46.6X2D": 'T46.6X2D' from "ICD10CM"
code "ICD-10-CM T46.6X2S": 'T46.6X2S' from "ICD10CM"
code "ICD-10-CM T46.7X2A": 'T46.7X2A' from "ICD10CM"
code "ICD-10-CM T46.7X2D": 'T46.7X2D' from "ICD10CM"
code "ICD-10-CM T46.7X2S": 'T46.7X2S' from "ICD10CM"
code "ICD-10-CM T46.8X2A": 'T46.8X2A' from "ICD10CM"
code "ICD-10-CM T46.8X2D": 'T46.8X2D' from "ICD10CM"
code "ICD-10-CM T46.8X2S": 'T46.8X2S' from "ICD10CM"
code "ICD-10-CM T46.902A": 'T46.902A' from "ICD10CM"
code "ICD-10-CM T46.902D": 'T46.902D' from "ICD10CM"
code "ICD-10-CM T46.902S": 'T46.902S' from "ICD10CM"
code "ICD-10-CM T46.992A": 'T46.992A' from "ICD10CM"
code "ICD-10-CM T46.992D": 'T46.992D' from "ICD10CM"
code "ICD-10-CM T46.992S": 'T46.992S' from "ICD10CM"
code "ICD-10-CM T47.0X2A": 'T47.0X2A' from "ICD10CM"
code "ICD-10-CM T47.0X2D": 'T47.0X2D' from "ICD10CM"
code "ICD-10-CM T47.0X2S": 'T47.0X2S' from "ICD10CM"
code "ICD-10-CM T47.1X2A": 'T47.1X2A' from "ICD10CM"
code "ICD-10-CM T47.1X2D": 'T47.1X2D' from "ICD10CM"
code "ICD-10-CM T47.1X2S": 'T47.1X2S' from "ICD10CM"
code "ICD-10-CM T47.2X2A": 'T47.2X2A' from "ICD10CM"
code "ICD-10-CM T47.2X2D": 'T47.2X2D' from "ICD10CM"
code "ICD-10-CM T47.2X2S": 'T47.2X2S' from "ICD10CM"
code "ICD-10-CM T47.3X2A": 'T47.3X2A' from "ICD10CM"
code "ICD-10-CM T47.3X2D": 'T47.3X2D' from "ICD10CM"
code "ICD-10-CM T47.3X2S": 'T47.3X2S' from "ICD10CM"
code "ICD-10-CM T47.4X2A": 'T47.4X2A' from "ICD10CM"
code "ICD-10-CM T47.4X2D": 'T47.4X2D' from "ICD10CM"
code "ICD-10-CM T47.4X2S": 'T47.4X2S' from "ICD10CM"
code "ICD-10-CM T47.5X2A": 'T47.5X2A' from "ICD10CM"
code "ICD-10-CM T47.5X2D": 'T47.5X2D' from "ICD10CM"
code "ICD-10-CM T47.5X2S": 'T47.5X2S' from "ICD10CM"
code "ICD-10-CM T47.6X2A": 'T47.6X2A' from "ICD10CM"
code "ICD-10-CM T47.6X2D": 'T47.6X2D' from "ICD10CM"
code "ICD-10-CM T47.6X2S": 'T47.6X2S' from "ICD10CM"
code "ICD-10-CM T47.7X2A": 'T47.7X2A' from "ICD10CM"
code "ICD-10-CM T47.7X2D": 'T47.7X2D' from "ICD10CM"
code "ICD-10-CM T47.7X2S": 'T47.7X2S' from "ICD10CM"
code "ICD-10-CM T47.8X2A": 'T47.8X2A' from "ICD10CM"
code "ICD-10-CM T47.8X2D": 'T47.8X2D' from "ICD10CM"
code "ICD-10-CM T47.8X2S": 'T47.8X2S' from "ICD10CM"
code "ICD-10-CM T47.92XA": 'T47.92XA' from "ICD10CM"
code "ICD-10-CM T47.92XD": 'T47.92XD' from "ICD10CM"
code "ICD-10-CM T47.92XS": 'T47.92XS' from "ICD10CM"
code "ICD-10-CM T48.0X2A": 'T48.0X2A' from "ICD10CM"
code "ICD-10-CM T48.0X2D": 'T48.0X2D' from "ICD10CM"
code "ICD-10-CM T48.0X2S": 'T48.0X2S' from "ICD10CM"
code "ICD-10-CM T48.1X2A": 'T48.1X2A' from "ICD10CM"
code "ICD-10-CM T48.1X2D": 'T48.1X2D' from "ICD10CM"
code "ICD-10-CM T48.1X2S": 'T48.1X2S' from "ICD10CM"
code "ICD-10-CM T48.202A": 'T48.202A' from "ICD10CM"
code "ICD-10-CM T48.202D": 'T48.202D' from "ICD10CM"
code "ICD-10-CM T48.202S": 'T48.202S' from "ICD10CM"
code "ICD-10-CM T48.292A": 'T48.292A' from "ICD10CM"
code "ICD-10-CM T48.292D": 'T48.292D' from "ICD10CM"
code "ICD-10-CM T48.292S": 'T48.292S' from "ICD10CM"
code "ICD-10-CM T48.3X2A": 'T48.3X2A' from "ICD10CM"
code "ICD-10-CM T48.3X2D": 'T48.3X2D' from "ICD10CM"
code "ICD-10-CM T48.3X2S": 'T48.3X2S' from "ICD10CM"
code "ICD-10-CM T48.4X2A": 'T48.4X2A' from "ICD10CM"
code "ICD-10-CM T48.4X2D": 'T48.4X2D' from "ICD10CM"
code "ICD-10-CM T48.4X2S": 'T48.4X2S' from "ICD10CM"
code "ICD-10-CM T48.5X2A": 'T48.5X2A' from "ICD10CM"
code "ICD-10-CM T48.5X2D": 'T48.5X2D' from "ICD10CM"
code "ICD-10-CM T48.5X2S": 'T48.5X2S' from "ICD10CM"
code "ICD-10-CM T48.6X2A": 'T48.6X2A' from "ICD10CM"
code "ICD-10-CM T48.6X2D": 'T48.6X2D' from "ICD10CM"
code "ICD-10-CM T48.6X2S": 'T48.6X2S' from "ICD10CM"
code "ICD-10-CM T48.902A": 'T48.902A' from "ICD10CM"
code "ICD-10-CM T48.902D": 'T48.902D' from "ICD10CM"
code "ICD-10-CM T48.902S": 'T48.902S' from "ICD10CM"
code "ICD-10-CM T48.992A": 'T48.992A' from "ICD10CM"
code "ICD-10-CM T48.992D": 'T48.992D' from "ICD10CM"
code "ICD-10-CM T48.992S": 'T48.992S' from "ICD10CM"
code "ICD-10-CM T49.0X2A": 'T49.0X2A' from "ICD10CM"
code "ICD-10-CM T49.0X2D": 'T49.0X2D' from "ICD10CM"
code "ICD-10-CM T49.0X2S": 'T49.0X2S' from "ICD10CM"
code "ICD-10-CM T49.1X2A": 'T49.1X2A' from "ICD10CM"
code "ICD-10-CM T49.1X2D": 'T49.1X2D' from "ICD10CM"
code "ICD-10-CM T49.1X2S": 'T49.1X2S' from "ICD10CM"
code "ICD-10-CM T49.2X2A": 'T49.2X2A' from "ICD10CM"
code "ICD-10-CM T49.2X2D": 'T49.2X2D' from "ICD10CM"
code "ICD-10-CM T49.2X2S": 'T49.2X2S' from "ICD10CM"
code "ICD-10-CM T49.3X2A": 'T49.3X2A' from "ICD10CM"
code "ICD-10-CM T49.3X2D": 'T49.3X2D' from "ICD10CM"
code "ICD-10-CM T49.3X2S": 'T49.3X2S' from "ICD10CM"
code "ICD-10-CM T49.4X2A": 'T49.4X2A' from "ICD10CM"
code "ICD-10-CM T49.4X2D": 'T49.4X2D' from "ICD10CM"
code "ICD-10-CM T49.4X2S": 'T49.4X2S' from "ICD10CM"
code "ICD-10-CM T49.5X2A": 'T49.5X2A' from "ICD10CM"
code "ICD-10-CM T49.5X2D": 'T49.5X2D' from "ICD10CM"
code "ICD-10-CM T49.5X2S": 'T49.5X2S' from "ICD10CM"
code "ICD-10-CM T49.6X2A": 'T49.6X2A' from "ICD10CM"
code "ICD-10-CM T49.6X2D": 'T49.6X2D' from "ICD10CM"
code "ICD-10-CM T49.6X2S": 'T49.6X2S' from "ICD10CM"
code "ICD-10-CM T49.7X2A": 'T49.7X2A' from "ICD10CM"
code "ICD-10-CM T49.7X2D": 'T49.7X2D' from "ICD10CM"
code "ICD-10-CM T49.7X2S": 'T49.7X2S' from "ICD10CM"
code "ICD-10-CM T49.8X2A": 'T49.8X2A' from "ICD10CM"
code "ICD-10-CM T49.8X2D": 'T49.8X2D' from "ICD10CM"
code "ICD-10-CM T49.8X2S": 'T49.8X2S' from "ICD10CM"
code "ICD-10-CM T49.92XA": 'T49.92XA' from "ICD10CM"
code "ICD-10-CM T49.92XD": 'T49.92XD' from "ICD10CM"
code "ICD-10-CM T49.92XS": 'T49.92XS' from "ICD10CM"
code "ICD-10-CM T50.0X2A": 'T50.0X2A' from "ICD10CM"
code "ICD-10-CM T50.0X2D": 'T50.0X2D' from "ICD10CM"
code "ICD-10-CM T50.0X2S": 'T50.0X2S' from "ICD10CM"
code "ICD-10-CM T50.1X2A": 'T50.1X2A' from "ICD10CM"
code "ICD-10-CM T50.1X2D": 'T50.1X2D' from "ICD10CM"
code "ICD-10-CM T50.1X2S": 'T50.1X2S' from "ICD10CM"
code "ICD-10-CM T50.2X2A": 'T50.2X2A' from "ICD10CM"
code "ICD-10-CM T50.2X2D": 'T50.2X2D' from "ICD10CM"
code "ICD-10-CM T50.2X2S": 'T50.2X2S' from "ICD10CM"
code "ICD-10-CM T50.3X2A": 'T50.3X2A' from "ICD10CM"
code "ICD-10-CM T50.3X2D": 'T50.3X2D' from "ICD10CM"
code "ICD-10-CM T50.3X2S": 'T50.3X2S' from "ICD10CM"
code "ICD-10-CM T50.4X2A": 'T50.4X2A' from "ICD10CM"
code "ICD-10-CM T50.4X2D": 'T50.4X2D' from "ICD10CM"
code "ICD-10-CM T50.4X2S": 'T50.4X2S' from "ICD10CM"
code "ICD-10-CM T50.5X2A": 'T50.5X2A' from "ICD10CM"
code "ICD-10-CM T50.5X2D": 'T50.5X2D' from "ICD10CM"
code "ICD-10-CM T50.5X2S": 'T50.5X2S' from "ICD10CM"
code "ICD-10-CM T50.6X2A": 'T50.6X2A' from "ICD10CM"
code "ICD-10-CM T50.6X2D": 'T50.6X2D' from "ICD10CM"
code "ICD-10-CM T50.6X2S": 'T50.6X2S' from "ICD10CM"
code "ICD-10-CM T50.7X2A": 'T50.7X2A' from "ICD10CM"
code "ICD-10-CM T50.7X2D": 'T50.7X2D' from "ICD10CM"
code "ICD-10-CM T50.7X2S": 'T50.7X2S' from "ICD10CM"
code "ICD-10-CM T50.8X2A": 'T50.8X2A' from "ICD10CM"
code "ICD-10-CM T50.8X2D": 'T50.8X2D' from "ICD10CM"
code "ICD-10-CM T50.8X2S": 'T50.8X2S' from "ICD10CM"
code "ICD-10-CM T50.902A": 'T50.902A' from "ICD10CM"
code "ICD-10-CM T50.902D": 'T50.902D' from "ICD10CM"
code "ICD-10-CM T50.902S": 'T50.902S' from "ICD10CM"
code "ICD-10-CM T50.912A": 'T50.912A' from "ICD10CM"
code "ICD-10-CM T50.912D": 'T50.912D' from "ICD10CM"
code "ICD-10-CM T50.912S": 'T50.912S' from "ICD10CM"
code "ICD-10-CM T50.992A": 'T50.992A' from "ICD10CM"
code "ICD-10-CM T50.992D": 'T50.992D' from "ICD10CM"
code "ICD-10-CM T50.992S": 'T50.992S' from "ICD10CM"
code "ICD-10-CM T50.A12A": 'T50.A12A' from "ICD10CM"
code "ICD-10-CM T50.A12D": 'T50.A12D' from "ICD10CM"
code "ICD-10-CM T50.A12S": 'T50.A12S' from "ICD10CM"
code "ICD-10-CM T50.A22A": 'T50.A22A' from "ICD10CM"
code "ICD-10-CM T50.A22D": 'T50.A22D' from "ICD10CM"
code "ICD-10-CM T50.A22S": 'T50.A22S' from "ICD10CM"
code "ICD-10-CM T50.A92A": 'T50.A92A' from "ICD10CM"
code "ICD-10-CM T50.A92D": 'T50.A92D' from "ICD10CM"
code "ICD-10-CM T50.A92S": 'T50.A92S' from "ICD10CM"
code "ICD-10-CM T50.B12A": 'T50.B12A' from "ICD10CM"
code "ICD-10-CM T50.B12D": 'T50.B12D' from "ICD10CM"
code "ICD-10-CM T50.B12S": 'T50.B12S' from "ICD10CM"
code "ICD-10-CM T50.B92A": 'T50.B92A' from "ICD10CM"
code "ICD-10-CM T50.B92D": 'T50.B92D' from "ICD10CM"
code "ICD-10-CM T50.B92S": 'T50.B92S' from "ICD10CM"
code "ICD-10-CM T50.Z12A": 'T50.Z12A' from "ICD10CM"
code "ICD-10-CM T50.Z12D": 'T50.Z12D' from "ICD10CM"
code "ICD-10-CM T50.Z12S": 'T50.Z12S' from "ICD10CM"
code "ICD-10-CM T50.Z92A": 'T50.Z92A' from "ICD10CM"
code "ICD-10-CM T50.Z92D": 'T50.Z92D' from "ICD10CM"
code "ICD-10-CM T50.Z92S": 'T50.Z92S' from "ICD10CM"
code "ICD-10-CM T51.0X2A": 'T51.0X2A' from "ICD10CM"
code "ICD-10-CM T51.0X2D": 'T51.0X2D' from "ICD10CM"
code "ICD-10-CM T51.0X2S": 'T51.0X2S' from "ICD10CM"
code "ICD-10-CM T51.1X2A": 'T51.1X2A' from "ICD10CM"
code "ICD-10-CM T51.1X2D": 'T51.1X2D' from "ICD10CM"
code "ICD-10-CM T51.1X2S": 'T51.1X2S' from "ICD10CM"
code "ICD-10-CM T51.2X2A": 'T51.2X2A' from "ICD10CM"
code "ICD-10-CM T51.2X2D": 'T51.2X2D' from "ICD10CM"
code "ICD-10-CM T51.2X2S": 'T51.2X2S' from "ICD10CM"
code "ICD-10-CM T51.3X2A": 'T51.3X2A' from "ICD10CM"
code "ICD-10-CM T51.3X2D": 'T51.3X2D' from "ICD10CM"
code "ICD-10-CM T51.3X2S": 'T51.3X2S' from "ICD10CM"
code "ICD-10-CM T51.8X2A": 'T51.8X2A' from "ICD10CM"
code "ICD-10-CM T51.8X2D": 'T51.8X2D' from "ICD10CM"
code "ICD-10-CM T51.8X2S": 'T51.8X2S' from "ICD10CM"
code "ICD-10-CM T51.92XA": 'T51.92XA' from "ICD10CM"
code "ICD-10-CM T51.92XD": 'T51.92XD' from "ICD10CM"
code "ICD-10-CM T51.92XS": 'T51.92XS' from "ICD10CM"
code "ICD-10-CM T52.0X2A": 'T52.0X2A' from "ICD10CM"
code "ICD-10-CM T52.0X2D": 'T52.0X2D' from "ICD10CM"
code "ICD-10-CM T52.0X2S": 'T52.0X2S' from "ICD10CM"
code "ICD-10-CM T52.1X2A": 'T52.1X2A' from "ICD10CM"
code "ICD-10-CM T52.1X2D": 'T52.1X2D' from "ICD10CM"
code "ICD-10-CM T52.1X2S": 'T52.1X2S' from "ICD10CM"
code "ICD-10-CM T52.2X2A": 'T52.2X2A' from "ICD10CM"
code "ICD-10-CM T52.2X2D": 'T52.2X2D' from "ICD10CM"
code "ICD-10-CM T52.2X2S": 'T52.2X2S' from "ICD10CM"
code "ICD-10-CM T52.3X2A": 'T52.3X2A' from "ICD10CM"
code "ICD-10-CM T52.3X2D": 'T52.3X2D' from "ICD10CM"
code "ICD-10-CM T52.3X2S": 'T52.3X2S' from "ICD10CM"
code "ICD-10-CM T52.4X2A": 'T52.4X2A' from "ICD10CM"
code "ICD-10-CM T52.4X2D": 'T52.4X2D' from "ICD10CM"
code "ICD-10-CM T52.4X2S": 'T52.4X2S' from "ICD10CM"
code "ICD-10-CM T52.8X2A": 'T52.8X2A' from "ICD10CM"
code "ICD-10-CM T52.8X2D": 'T52.8X2D' from "ICD10CM"
code "ICD-10-CM T52.8X2S": 'T52.8X2S' from "ICD10CM"
code "ICD-10-CM T55.0X2A": 'T55.0X2A' from "ICD10CM"
code "ICD-10-CM T55.0X2D": 'T55.0X2D' from "ICD10CM"
code "ICD-10-CM T55.0X2S": 'T55.0X2S' from "ICD10CM"
code "ICD-10-CM T55.1X2A": 'T55.1X2A' from "ICD10CM"
code "ICD-10-CM T55.1X2D": 'T55.1X2D' from "ICD10CM"
code "ICD-10-CM T55.1X2S": 'T55.1X2S' from "ICD10CM"
code "ICD-10-CM T56.0X2A": 'T56.0X2A' from "ICD10CM"
code "ICD-10-CM T56.0X2D": 'T56.0X2D' from "ICD10CM"
code "ICD-10-CM T56.0X2S": 'T56.0X2S' from "ICD10CM"
code "ICD-10-CM T56.1X2A": 'T56.1X2A' from "ICD10CM"
code "ICD-10-CM T56.1X2D": 'T56.1X2D' from "ICD10CM"
code "ICD-10-CM T56.1X2S": 'T56.1X2S' from "ICD10CM"
code "ICD-10-CM T56.2X2A": 'T56.2X2A' from "ICD10CM"
code "ICD-10-CM T56.2X2D": 'T56.2X2D' from "ICD10CM"
code "ICD-10-CM T56.2X2S": 'T56.2X2S' from "ICD10CM"
code "ICD-10-CM T56.3X2A": 'T56.3X2A' from "ICD10CM"
code "ICD-10-CM T56.3X2D": 'T56.3X2D' from "ICD10CM"
code "ICD-10-CM T56.3X2S": 'T56.3X2S' from "ICD10CM"
code "ICD-10-CM T56.4X2A": 'T56.4X2A' from "ICD10CM"
code "ICD-10-CM T56.4X2D": 'T56.4X2D' from "ICD10CM"
code "ICD-10-CM T56.4X2S": 'T56.4X2S' from "ICD10CM"
code "ICD-10-CM T56.5X2A": 'T56.5X2A' from "ICD10CM"
code "ICD-10-CM T56.5X2D": 'T56.5X2D' from "ICD10CM"
code "ICD-10-CM T56.5X2S": 'T56.5X2S' from "ICD10CM"
code "ICD-10-CM T56.6X2A": 'T56.6X2A' from "ICD10CM"
code "ICD-10-CM T56.6X2D": 'T56.6X2D' from "ICD10CM"
code "ICD-10-CM T56.6X2S": 'T56.6X2S' from "ICD10CM"
code "ICD-10-CM T56.7X2A": 'T56.7X2A' from "ICD10CM"
code "ICD-10-CM T56.7X2D": 'T56.7X2D' from "ICD10CM"
code "ICD-10-CM T56.7X2S": 'T56.7X2S' from "ICD10CM"
code "ICD-10-CM T56.812A": 'T56.812A' from "ICD10CM"
code "ICD-10-CM T56.812D": 'T56.812D' from "ICD10CM"
code "ICD-10-CM T56.812S": 'T56.812S' from "ICD10CM"
code "ICD-10-CM T56.822D": 'T56.822D' from "ICD10CM"
code "ICD-10-CM T56.822S": 'T56.822S' from "ICD10CM"
code "ICD-10-CM T56.823A": 'T56.823A' from "ICD10CM"
code "ICD-10-CM T56.823D": 'T56.823D' from "ICD10CM"
code "ICD-10-CM T56.823S": 'T56.823S' from "ICD10CM"
code "ICD-10-CM T56.824A": 'T56.824A' from "ICD10CM"
code "ICD-10-CM T56.824D": 'T56.824D' from "ICD10CM"
code "ICD-10-CM T56.824S": 'T56.824S' from "ICD10CM"
code "ICD-10-CM T56.892A": 'T56.892A' from "ICD10CM"
code "ICD-10-CM T56.892D": 'T56.892D' from "ICD10CM"
code "ICD-10-CM T56.892S": 'T56.892S' from "ICD10CM"
code "ICD-10-CM T56.92XA": 'T56.92XA' from "ICD10CM"
code "ICD-10-CM T56.92XD": 'T56.92XD' from "ICD10CM"
code "ICD-10-CM T56.92XS": 'T56.92XS' from "ICD10CM"
code "ICD-10-CM T57.0X2A": 'T57.0X2A' from "ICD10CM"
code "ICD-10-CM T57.0X2D": 'T57.0X2D' from "ICD10CM"
code "ICD-10-CM T57.0X2S": 'T57.0X2S' from "ICD10CM"
code "ICD-10-CM T57.1X2A": 'T57.1X2A' from "ICD10CM"
code "ICD-10-CM T57.1X2D": 'T57.1X2D' from "ICD10CM"
code "ICD-10-CM T57.1X2S": 'T57.1X2S' from "ICD10CM"
code "ICD-10-CM T57.2X2A": 'T57.2X2A' from "ICD10CM"
code "ICD-10-CM T57.2X2D": 'T57.2X2D' from "ICD10CM"
code "ICD-10-CM T57.2X2S": 'T57.2X2S' from "ICD10CM"
code "ICD-10-CM T57.3X2A": 'T57.3X2A' from "ICD10CM"
code "ICD-10-CM T57.3X2D": 'T57.3X2D' from "ICD10CM"
code "ICD-10-CM T57.3X2S": 'T57.3X2S' from "ICD10CM"
code "ICD-10-CM T57.8X2A": 'T57.8X2A' from "ICD10CM"
code "ICD-10-CM T57.8X2D": 'T57.8X2D' from "ICD10CM"
code "ICD-10-CM T57.8X2S": 'T57.8X2S' from "ICD10CM"
code "ICD-10-CM T57.92XA": 'T57.92XA' from "ICD10CM"
code "ICD-10-CM T57.92XD": 'T57.92XD' from "ICD10CM"
code "ICD-10-CM T57.92XS": 'T57.92XS' from "ICD10CM"
code "ICD-10-CM T58.02XA": 'T58.02XA' from "ICD10CM"
code "ICD-10-CM T58.02XD": 'T58.02XD' from "ICD10CM"
code "ICD-10-CM T58.02XS": 'T58.02XS' from "ICD10CM"
code "ICD-10-CM T58.12XA": 'T58.12XA' from "ICD10CM"
code "ICD-10-CM T58.12XD": 'T58.12XD' from "ICD10CM"
code "ICD-10-CM T58.12XS": 'T58.12XS' from "ICD10CM"
code "ICD-10-CM T58.2X2A": 'T58.2X2A' from "ICD10CM"
code "ICD-10-CM T58.2X2D": 'T58.2X2D' from "ICD10CM"
code "ICD-10-CM T58.2X2S": 'T58.2X2S' from "ICD10CM"
code "ICD-10-CM T58.8X2A": 'T58.8X2A' from "ICD10CM"
code "ICD-10-CM T58.8X2D": 'T58.8X2D' from "ICD10CM"
code "ICD-10-CM T58.8X2S": 'T58.8X2S' from "ICD10CM"
code "ICD-10-CM T58.92XA": 'T58.92XA' from "ICD10CM"
code "ICD-10-CM T58.92XD": 'T58.92XD' from "ICD10CM"
code "ICD-10-CM T58.92XS": 'T58.92XS' from "ICD10CM"
code "ICD-10-CM T59.0X2A": 'T59.0X2A' from "ICD10CM"
code "ICD-10-CM T59.0X2D": 'T59.0X2D' from "ICD10CM"
code "ICD-10-CM T59.0X2S": 'T59.0X2S' from "ICD10CM"
code "ICD-10-CM T59.1X2A": 'T59.1X2A' from "ICD10CM"
code "ICD-10-CM T59.1X2D": 'T59.1X2D' from "ICD10CM"
code "ICD-10-CM T59.1X2S": 'T59.1X2S' from "ICD10CM"
code "ICD-10-CM T59.2X2A": 'T59.2X2A' from "ICD10CM"
code "ICD-10-CM T59.2X2D": 'T59.2X2D' from "ICD10CM"
code "ICD-10-CM T59.2X2S": 'T59.2X2S' from "ICD10CM"
code "ICD-10-CM T59.3X2A": 'T59.3X2A' from "ICD10CM"
code "ICD-10-CM T59.3X2D": 'T59.3X2D' from "ICD10CM"
code "ICD-10-CM T59.3X2S": 'T59.3X2S' from "ICD10CM"
code "ICD-10-CM T59.4X2A": 'T59.4X2A' from "ICD10CM"
code "ICD-10-CM T59.4X2D": 'T59.4X2D' from "ICD10CM"
code "ICD-10-CM T59.4X2S": 'T59.4X2S' from "ICD10CM"
code "ICD-10-CM T59.5X2A": 'T59.5X2A' from "ICD10CM"
code "ICD-10-CM T59.5X2D": 'T59.5X2D' from "ICD10CM"
code "ICD-10-CM T59.5X2S": 'T59.5X2S' from "ICD10CM"
code "ICD-10-CM T60.0X2A": 'T60.0X2A' from "ICD10CM"
code "ICD-10-CM T60.0X2D": 'T60.0X2D' from "ICD10CM"
code "ICD-10-CM T60.0X2S": 'T60.0X2S' from "ICD10CM"
code "ICD-10-CM T60.1X2A": 'T60.1X2A' from "ICD10CM"
code "ICD-10-CM T60.1X2D": 'T60.1X2D' from "ICD10CM"
code "ICD-10-CM T60.1X2S": 'T60.1X2S' from "ICD10CM"
code "ICD-10-CM T60.2X2A": 'T60.2X2A' from "ICD10CM"
code "ICD-10-CM T60.2X2D": 'T60.2X2D' from "ICD10CM"
code "ICD-10-CM T60.2X2S": 'T60.2X2S' from "ICD10CM"
code "ICD-10-CM T60.3X2A": 'T60.3X2A' from "ICD10CM"
code "ICD-10-CM T60.3X2D": 'T60.3X2D' from "ICD10CM"
code "ICD-10-CM T60.3X2S": 'T60.3X2S' from "ICD10CM"
code "ICD-10-CM T60.4X2A": 'T60.4X2A' from "ICD10CM"
code "ICD-10-CM T60.4X2D": 'T60.4X2D' from "ICD10CM"
code "ICD-10-CM T60.4X2S": 'T60.4X2S' from "ICD10CM"
code "ICD-10-CM T60.8X2A": 'T60.8X2A' from "ICD10CM"
code "ICD-10-CM T60.8X2D": 'T60.8X2D' from "ICD10CM"
code "ICD-10-CM T60.8X2S": 'T60.8X2S' from "ICD10CM"
code "ICD-10-CM T60.92XA": 'T60.92XA' from "ICD10CM"
code "ICD-10-CM T60.92XD": 'T60.92XD' from "ICD10CM"
code "ICD-10-CM T60.92XS": 'T60.92XS' from "ICD10CM"
code "ICD-10-CM T61.02XA": 'T61.02XA' from "ICD10CM"
code "ICD-10-CM T61.02XD": 'T61.02XD' from "ICD10CM"
code "ICD-10-CM T61.02XS": 'T61.02XS' from "ICD10CM"
code "ICD-10-CM T61.12XA": 'T61.12XA' from "ICD10CM"
code "ICD-10-CM T61.12XD": 'T61.12XD' from "ICD10CM"
code "ICD-10-CM T61.12XS": 'T61.12XS' from "ICD10CM"
code "ICD-10-CM T61.772A": 'T61.772A' from "ICD10CM"
code "ICD-10-CM T61.772D": 'T61.772D' from "ICD10CM"
code "ICD-10-CM T61.772S": 'T61.772S' from "ICD10CM"
code "ICD-10-CM T61.782A": 'T61.782A' from "ICD10CM"
code "ICD-10-CM T61.782D": 'T61.782D' from "ICD10CM"
code "ICD-10-CM T61.782S": 'T61.782S' from "ICD10CM"
code "ICD-10-CM T61.8X2A": 'T61.8X2A' from "ICD10CM"
code "ICD-10-CM T61.8X2D": 'T61.8X2D' from "ICD10CM"
code "ICD-10-CM T61.8X2S": 'T61.8X2S' from "ICD10CM"
code "ICD-10-CM T61.92XA": 'T61.92XA' from "ICD10CM"
code "ICD-10-CM T61.92XD": 'T61.92XD' from "ICD10CM"
code "ICD-10-CM T61.92XS": 'T61.92XS' from "ICD10CM"
code "ICD-10-CM T62.0X2A": 'T62.0X2A' from "ICD10CM"
code "ICD-10-CM T62.0X2D": 'T62.0X2D' from "ICD10CM"
code "ICD-10-CM T62.0X2S": 'T62.0X2S' from "ICD10CM"
code "ICD-10-CM T62.1X2A": 'T62.1X2A' from "ICD10CM"
code "ICD-10-CM T62.1X2D": 'T62.1X2D' from "ICD10CM"
code "ICD-10-CM T62.1X2S": 'T62.1X2S' from "ICD10CM"
code "ICD-10-CM T62.2X2A": 'T62.2X2A' from "ICD10CM"
code "ICD-10-CM T62.2X2D": 'T62.2X2D' from "ICD10CM"
code "ICD-10-CM T62.2X2S": 'T62.2X2S' from "ICD10CM"
code "ICD-10-CM T62.8X2A": 'T62.8X2A' from "ICD10CM"
code "ICD-10-CM T62.8X2D": 'T62.8X2D' from "ICD10CM"
code "ICD-10-CM T62.8X2S": 'T62.8X2S' from "ICD10CM"
code "ICD-10-CM T62.92XA": 'T62.92XA' from "ICD10CM"
code "ICD-10-CM T62.92XD": 'T62.92XD' from "ICD10CM"
code "ICD-10-CM T62.92XS": 'T62.92XS' from "ICD10CM"
code "ICD-10-CM T63.002A": 'T63.002A' from "ICD10CM"
code "ICD-10-CM T63.002D": 'T63.002D' from "ICD10CM"
code "ICD-10-CM T63.002S": 'T63.002S' from "ICD10CM"
code "ICD-10-CM T63.012A": 'T63.012A' from "ICD10CM"
code "ICD-10-CM T63.012D": 'T63.012D' from "ICD10CM"
code "ICD-10-CM T63.012S": 'T63.012S' from "ICD10CM"
code "ICD-10-CM T63.022A": 'T63.022A' from "ICD10CM"
code "ICD-10-CM T63.022D": 'T63.022D' from "ICD10CM"
code "ICD-10-CM T63.022S": 'T63.022S' from "ICD10CM"
code "ICD-10-CM T63.032A": 'T63.032A' from "ICD10CM"
code "ICD-10-CM T63.032D": 'T63.032D' from "ICD10CM"
code "ICD-10-CM T63.032S": 'T63.032S' from "ICD10CM"
code "ICD-10-CM T63.042A": 'T63.042A' from "ICD10CM"
code "ICD-10-CM T63.042D": 'T63.042D' from "ICD10CM"
code "ICD-10-CM T63.042S": 'T63.042S' from "ICD10CM"
code "ICD-10-CM T63.062A": 'T63.062A' from "ICD10CM"
code "ICD-10-CM T63.062D": 'T63.062D' from "ICD10CM"
code "ICD-10-CM T63.062S": 'T63.062S' from "ICD10CM"
code "ICD-10-CM T63.072A": 'T63.072A' from "ICD10CM"
code "ICD-10-CM T63.072D": 'T63.072D' from "ICD10CM"
code "ICD-10-CM T63.072S": 'T63.072S' from "ICD10CM"
code "ICD-10-CM T63.082A": 'T63.082A' from "ICD10CM"
code "ICD-10-CM T63.082D": 'T63.082D' from "ICD10CM"
code "ICD-10-CM T63.082S": 'T63.082S' from "ICD10CM"
code "ICD-10-CM T63.092A": 'T63.092A' from "ICD10CM"
code "ICD-10-CM T63.092D": 'T63.092D' from "ICD10CM"
code "ICD-10-CM T63.092S": 'T63.092S' from "ICD10CM"
code "ICD-10-CM T63.112A": 'T63.112A' from "ICD10CM"
code "ICD-10-CM T63.112D": 'T63.112D' from "ICD10CM"
code "ICD-10-CM T63.112S": 'T63.112S' from "ICD10CM"
code "ICD-10-CM T63.122A": 'T63.122A' from "ICD10CM"
code "ICD-10-CM T63.122D": 'T63.122D' from "ICD10CM"
code "ICD-10-CM T63.122S": 'T63.122S' from "ICD10CM"
code "ICD-10-CM T63.192A": 'T63.192A' from "ICD10CM"
code "ICD-10-CM T63.192D": 'T63.192D' from "ICD10CM"
code "ICD-10-CM T63.192S": 'T63.192S' from "ICD10CM"
code "ICD-10-CM T63.2X2A": 'T63.2X2A' from "ICD10CM"
code "ICD-10-CM T63.2X2D": 'T63.2X2D' from "ICD10CM"
code "ICD-10-CM T63.2X2S": 'T63.2X2S' from "ICD10CM"
code "ICD-10-CM T63.302A": 'T63.302A' from "ICD10CM"
code "ICD-10-CM T63.302D": 'T63.302D' from "ICD10CM"
code "ICD-10-CM T63.302S": 'T63.302S' from "ICD10CM"
code "ICD-10-CM T63.312A": 'T63.312A' from "ICD10CM"
code "ICD-10-CM T63.312D": 'T63.312D' from "ICD10CM"
code "ICD-10-CM T63.312S": 'T63.312S' from "ICD10CM"
code "ICD-10-CM T63.322A": 'T63.322A' from "ICD10CM"
code "ICD-10-CM T63.322D": 'T63.322D' from "ICD10CM"
code "ICD-10-CM T63.322S": 'T63.322S' from "ICD10CM"
code "ICD-10-CM T63.332A": 'T63.332A' from "ICD10CM"
code "ICD-10-CM T63.332D": 'T63.332D' from "ICD10CM"
code "ICD-10-CM T63.332S": 'T63.332S' from "ICD10CM"
code "ICD-10-CM T63.392A": 'T63.392A' from "ICD10CM"
code "ICD-10-CM T63.392D": 'T63.392D' from "ICD10CM"
code "ICD-10-CM T63.392S": 'T63.392S' from "ICD10CM"
code "ICD-10-CM T63.412A": 'T63.412A' from "ICD10CM"
code "ICD-10-CM T63.412D": 'T63.412D' from "ICD10CM"
code "ICD-10-CM T63.412S": 'T63.412S' from "ICD10CM"
code "ICD-10-CM T63.422A": 'T63.422A' from "ICD10CM"
code "ICD-10-CM T63.422D": 'T63.422D' from "ICD10CM"
code "ICD-10-CM T63.422S": 'T63.422S' from "ICD10CM"
code "ICD-10-CM T63.432A": 'T63.432A' from "ICD10CM"
code "ICD-10-CM T63.432D": 'T63.432D' from "ICD10CM"
code "ICD-10-CM T63.432S": 'T63.432S' from "ICD10CM"
code "ICD-10-CM T63.442A": 'T63.442A' from "ICD10CM"
code "ICD-10-CM T63.442D": 'T63.442D' from "ICD10CM"
code "ICD-10-CM T63.442S": 'T63.442S' from "ICD10CM"
code "ICD-10-CM T63.452A": 'T63.452A' from "ICD10CM"
code "ICD-10-CM T63.452D": 'T63.452D' from "ICD10CM"
code "ICD-10-CM T63.452S": 'T63.452S' from "ICD10CM"
code "ICD-10-CM T63.462A": 'T63.462A' from "ICD10CM"
code "ICD-10-CM T63.462D": 'T63.462D' from "ICD10CM"
code "ICD-10-CM T63.462S": 'T63.462S' from "ICD10CM"
code "ICD-10-CM T63.482A": 'T63.482A' from "ICD10CM"
code "ICD-10-CM T63.482D": 'T63.482D' from "ICD10CM"
code "ICD-10-CM T63.482S": 'T63.482S' from "ICD10CM"
code "ICD-10-CM T63.512A": 'T63.512A' from "ICD10CM"
code "ICD-10-CM T63.512D": 'T63.512D' from "ICD10CM"
code "ICD-10-CM T63.512S": 'T63.512S' from "ICD10CM"
code "ICD-10-CM T63.592A": 'T63.592A' from "ICD10CM"
code "ICD-10-CM T63.592D": 'T63.592D' from "ICD10CM"
code "ICD-10-CM T63.592S": 'T63.592S' from "ICD10CM"
code "ICD-10-CM T63.612A": 'T63.612A' from "ICD10CM"
code "ICD-10-CM T63.612D": 'T63.612D' from "ICD10CM"
code "ICD-10-CM T63.612S": 'T63.612S' from "ICD10CM"
code "ICD-10-CM T63.622A": 'T63.622A' from "ICD10CM"
code "ICD-10-CM T63.622D": 'T63.622D' from "ICD10CM"
code "ICD-10-CM T63.622S": 'T63.622S' from "ICD10CM"
code "ICD-10-CM T63.632A": 'T63.632A' from "ICD10CM"
code "ICD-10-CM T63.632D": 'T63.632D' from "ICD10CM"
code "ICD-10-CM T63.632S": 'T63.632S' from "ICD10CM"
code "ICD-10-CM T63.692A": 'T63.692A' from "ICD10CM"
code "ICD-10-CM T63.692D": 'T63.692D' from "ICD10CM"
code "ICD-10-CM T63.692S": 'T63.692S' from "ICD10CM"
code "ICD-10-CM T63.712A": 'T63.712A' from "ICD10CM"
code "ICD-10-CM T63.712D": 'T63.712D' from "ICD10CM"
code "ICD-10-CM T63.712S": 'T63.712S' from "ICD10CM"
code "ICD-10-CM T63.792A": 'T63.792A' from "ICD10CM"
code "ICD-10-CM T63.792D": 'T63.792D' from "ICD10CM"
code "ICD-10-CM T63.792S": 'T63.792S' from "ICD10CM"
code "ICD-10-CM T63.812A": 'T63.812A' from "ICD10CM"
code "ICD-10-CM T63.812D": 'T63.812D' from "ICD10CM"
code "ICD-10-CM T63.812S": 'T63.812S' from "ICD10CM"
code "ICD-10-CM T63.822A": 'T63.822A' from "ICD10CM"
code "ICD-10-CM T63.822D": 'T63.822D' from "ICD10CM"
code "ICD-10-CM T63.822S": 'T63.822S' from "ICD10CM"
code "ICD-10-CM T63.832A": 'T63.832A' from "ICD10CM"
code "ICD-10-CM T63.832D": 'T63.832D' from "ICD10CM"
code "ICD-10-CM T63.832S": 'T63.832S' from "ICD10CM"
code "ICD-10-CM T63.892A": 'T63.892A' from "ICD10CM"
code "ICD-10-CM T63.892D": 'T63.892D' from "ICD10CM"
code "ICD-10-CM T63.892S": 'T63.892S' from "ICD10CM"
code "ICD-10-CM T63.92XA": 'T63.92XA' from "ICD10CM"
code "ICD-10-CM T63.92XD": 'T63.92XD' from "ICD10CM"
code "ICD-10-CM T63.92XS": 'T63.92XS' from "ICD10CM"
code "ICD-10-CM T64.02XA": 'T64.02XA' from "ICD10CM"
code "ICD-10-CM T64.02XD": 'T64.02XD' from "ICD10CM"
code "ICD-10-CM T64.02XS": 'T64.02XS' from "ICD10CM"
code "ICD-10-CM T64.82XA": 'T64.82XA' from "ICD10CM"
code "ICD-10-CM T64.82XD": 'T64.82XD' from "ICD10CM"
code "ICD-10-CM T64.82XS": 'T64.82XS' from "ICD10CM"
code "ICD-10-CM T65.0X2A": 'T65.0X2A' from "ICD10CM"
code "ICD-10-CM T65.0X2D": 'T65.0X2D' from "ICD10CM"
code "ICD-10-CM T65.0X2S": 'T65.0X2S' from "ICD10CM"
code "ICD-10-CM T65.1X2A": 'T65.1X2A' from "ICD10CM"
code "ICD-10-CM T65.1X2D": 'T65.1X2D' from "ICD10CM"
code "ICD-10-CM T65.1X2S": 'T65.1X2S' from "ICD10CM"
code "ICD-10-CM T65.212A": 'T65.212A' from "ICD10CM"
code "ICD-10-CM T65.212D": 'T65.212D' from "ICD10CM"
code "ICD-10-CM T65.212S": 'T65.212S' from "ICD10CM"
code "ICD-10-CM T65.222A": 'T65.222A' from "ICD10CM"
code "ICD-10-CM T65.222D": 'T65.222D' from "ICD10CM"
code "ICD-10-CM T65.222S": 'T65.222S' from "ICD10CM"
code "ICD-10-CM T65.292A": 'T65.292A' from "ICD10CM"
code "ICD-10-CM T65.292D": 'T65.292D' from "ICD10CM"
code "ICD-10-CM T65.292S": 'T65.292S' from "ICD10CM"
code "ICD-10-CM T65.3X2A": 'T65.3X2A' from "ICD10CM"
code "ICD-10-CM T65.3X2D": 'T65.3X2D' from "ICD10CM"
code "ICD-10-CM T65.3X2S": 'T65.3X2S' from "ICD10CM"
code "ICD-10-CM T65.4X2A": 'T65.4X2A' from "ICD10CM"
code "ICD-10-CM T65.4X2D": 'T65.4X2D' from "ICD10CM"
code "ICD-10-CM T65.4X2S": 'T65.4X2S' from "ICD10CM"
code "ICD-10-CM T65.5X2A": 'T65.5X2A' from "ICD10CM"
code "ICD-10-CM T65.5X2D": 'T65.5X2D' from "ICD10CM"
code "ICD-10-CM T65.5X2S": 'T65.5X2S' from "ICD10CM"
code "ICD-10-CM T65.6X2A": 'T65.6X2A' from "ICD10CM"
code "ICD-10-CM T65.6X2D": 'T65.6X2D' from "ICD10CM"
code "ICD-10-CM T65.6X2S": 'T65.6X2S' from "ICD10CM"
code "ICD-10-CM T65.812A": 'T65.812A' from "ICD10CM"
code "ICD-10-CM T65.812D": 'T65.812D' from "ICD10CM"
code "ICD-10-CM T65.812S": 'T65.812S' from "ICD10CM"
code "ICD-10-CM T65.822A": 'T65.822A' from "ICD10CM"
code "ICD-10-CM T65.822D": 'T65.822D' from "ICD10CM"
code "ICD-10-CM T65.822S": 'T65.822S' from "ICD10CM"
code "ICD-10-CM T65.832A": 'T65.832A' from "ICD10CM"
code "ICD-10-CM T65.832D": 'T65.832D' from "ICD10CM"
code "ICD-10-CM T65.832S": 'T65.832S' from "ICD10CM"
code "ICD-10-CM T65.892A": 'T65.892A' from "ICD10CM"
code "ICD-10-CM T65.892D": 'T65.892D' from "ICD10CM"
code "ICD-10-CM T65.892S": 'T65.892S' from "ICD10CM"
code "ICD-10-CM T65.92XA": 'T65.92XA' from "ICD10CM"
code "ICD-10-CM T65.92XD": 'T65.92XD' from "ICD10CM"
code "ICD-10-CM T65.92XS": 'T65.92XS' from "ICD10CM"
code "ICD-10-CM X71.0XXA": 'X71.0XXA' from "ICD10CM"
code "ICD-10-CM X71.0XXD": 'X71.0XXD' from "ICD10CM"
code "ICD-10-CM X71.0XXS": 'X71.0XXS' from "ICD10CM"
code "ICD-10-CM X71.1XXA": 'X71.1XXA' from "ICD10CM"
code "ICD-10-CM X71.1XXD": 'X71.1XXD' from "ICD10CM"
code "ICD-10-CM X71.1XXS": 'X71.1XXS' from "ICD10CM"
code "ICD-10-CM X71.2XXA": 'X71.2XXA' from "ICD10CM"
code "ICD-10-CM X71.2XXD": 'X71.2XXD' from "ICD10CM"
code "ICD-10-CM X71.2XXS": 'X71.2XXS' from "ICD10CM"
code "ICD-10-CM X71.3XXA": 'X71.3XXA' from "ICD10CM"
code "ICD-10-CM X71.3XXD": 'X71.3XXD' from "ICD10CM"
code "ICD-10-CM X71.3XXS": 'X71.3XXS' from "ICD10CM"
code "ICD-10-CM X71.8XXA": 'X71.8XXA' from "ICD10CM"
code "ICD-10-CM X71.8XXD": 'X71.8XXD' from "ICD10CM"
code "ICD-10-CM X71.8XXS": 'X71.8XXS' from "ICD10CM"
code "ICD-10-CM X71.9XXA": 'X71.9XXA' from "ICD10CM"
code "ICD-10-CM X71.9XXD": 'X71.9XXD' from "ICD10CM"
code "ICD-10-CM X71.9XXS": 'X71.9XXS' from "ICD10CM"
code "ICD-10-CM X72.XXXA": 'X72.XXXA' from "ICD10CM"
code "ICD-10-CM X72.XXXD": 'X72.XXXD' from "ICD10CM"
code "ICD-10-CM X72.XXXS": 'X72.XXXS' from "ICD10CM"
code "ICD-10-CM X73.0XXA": 'X73.0XXA' from "ICD10CM"
code "ICD-10-CM X73.0XXD": 'X73.0XXD' from "ICD10CM"
code "ICD-10-CM X73.0XXS": 'X73.0XXS' from "ICD10CM"
code "ICD-10-CM X73.1XXA": 'X73.1XXA' from "ICD10CM"
code "ICD-10-CM X73.1XXD": 'X73.1XXD' from "ICD10CM"
code "ICD-10-CM X73.1XXS": 'X73.1XXS' from "ICD10CM"
code "ICD-10-CM X73.2XXA": 'X73.2XXA' from "ICD10CM"
code "ICD-10-CM X73.2XXD": 'X73.2XXD' from "ICD10CM"
code "ICD-10-CM X73.2XXS": 'X73.2XXS' from "ICD10CM"
code "ICD-10-CM X73.8XXA": 'X73.8XXA' from "ICD10CM"
code "ICD-10-CM X73.8XXD": 'X73.8XXD' from "ICD10CM"
code "ICD-10-CM X73.8XXS": 'X73.8XXS' from "ICD10CM"
code "ICD-10-CM X73.9XXA": 'X73.9XXA' from "ICD10CM"
code "ICD-10-CM X73.9XXD": 'X73.9XXD' from "ICD10CM"
code "ICD-10-CM X73.9XXS": 'X73.9XXS' from "ICD10CM"
code "ICD-10-CM X74.01XA": 'X74.01XA' from "ICD10CM"
code "ICD-10-CM X74.01XD": 'X74.01XD' from "ICD10CM"
code "ICD-10-CM X74.01XS": 'X74.01XS' from "ICD10CM"
code "ICD-10-CM X74.02XA": 'X74.02XA' from "ICD10CM"
code "ICD-10-CM X74.02XD": 'X74.02XD' from "ICD10CM"
code "ICD-10-CM X74.02XS": 'X74.02XS' from "ICD10CM"
code "ICD-10-CM X74.09XA": 'X74.09XA' from "ICD10CM"
code "ICD-10-CM X74.09XD": 'X74.09XD' from "ICD10CM"
code "ICD-10-CM X74.09XS": 'X74.09XS' from "ICD10CM"
code "ICD-10-CM X74.8XXA": 'X74.8XXA' from "ICD10CM"
code "ICD-10-CM X74.8XXD": 'X74.8XXD' from "ICD10CM"
code "ICD-10-CM X74.8XXS": 'X74.8XXS' from "ICD10CM"
code "ICD-10-CM X74.9XXA": 'X74.9XXA' from "ICD10CM"
code "ICD-10-CM X74.9XXD": 'X74.9XXD' from "ICD10CM"
code "ICD-10-CM X74.9XXS": 'X74.9XXS' from "ICD10CM"
code "ICD-10-CM X75.XXXA": 'X75.XXXA' from "ICD10CM"
code "ICD-10-CM X75.XXXD": 'X75.XXXD' from "ICD10CM"
code "ICD-10-CM X75.XXXS": 'X75.XXXS' from "ICD10CM"
code "ICD-10-CM X76.XXXA": 'X76.XXXA' from "ICD10CM"
code "ICD-10-CM X76.XXXD": 'X76.XXXD' from "ICD10CM"
code "ICD-10-CM X76.XXXS": 'X76.XXXS' from "ICD10CM"
code "ICD-10-CM X77.0XXA": 'X77.0XXA' from "ICD10CM"
code "ICD-10-CM X77.0XXD": 'X77.0XXD' from "ICD10CM"
code "ICD-10-CM X77.0XXS": 'X77.0XXS' from "ICD10CM"
code "ICD-10-CM X77.1XXA": 'X77.1XXA' from "ICD10CM"
code "ICD-10-CM X77.1XXD": 'X77.1XXD' from "ICD10CM"
code "ICD-10-CM X77.1XXS": 'X77.1XXS' from "ICD10CM"
code "ICD-10-CM X77.2XXA": 'X77.2XXA' from "ICD10CM"
code "ICD-10-CM X77.2XXD": 'X77.2XXD' from "ICD10CM"
code "ICD-10-CM X77.2XXS": 'X77.2XXS' from "ICD10CM"
code "ICD-10-CM X77.3XXA": 'X77.3XXA' from "ICD10CM"
code "ICD-10-CM X77.3XXD": 'X77.3XXD' from "ICD10CM"
code "ICD-10-CM X77.3XXS": 'X77.3XXS' from "ICD10CM"
code "ICD-10-CM X77.8XXA": 'X77.8XXA' from "ICD10CM"
code "ICD-10-CM X77.8XXD": 'X77.8XXD' from "ICD10CM"
code "ICD-10-CM X77.8XXS": 'X77.8XXS' from "ICD10CM"
code "ICD-10-CM X77.9XXA": 'X77.9XXA' from "ICD10CM"
code "ICD-10-CM X77.9XXD": 'X77.9XXD' from "ICD10CM"
code "ICD-10-CM X77.9XXS": 'X77.9XXS' from "ICD10CM"
code "ICD-10-CM X78.0XXA": 'X78.0XXA' from "ICD10CM"
code "ICD-10-CM X78.0XXD": 'X78.0XXD' from "ICD10CM"
code "ICD-10-CM X78.0XXS": 'X78.0XXS' from "ICD10CM"
code "ICD-10-CM X78.1XXA": 'X78.1XXA' from "ICD10CM"
code "ICD-10-CM X78.1XXD": 'X78.1XXD' from "ICD10CM"
code "ICD-10-CM X78.1XXS": 'X78.1XXS' from "ICD10CM"
code "ICD-10-CM X78.2XXA": 'X78.2XXA' from "ICD10CM"
code "ICD-10-CM X78.2XXD": 'X78.2XXD' from "ICD10CM"
code "ICD-10-CM X78.2XXS": 'X78.2XXS' from "ICD10CM"
code "ICD-10-CM X78.8XXA": 'X78.8XXA' from "ICD10CM"
code "ICD-10-CM X78.8XXD": 'X78.8XXD' from "ICD10CM"
code "ICD-10-CM X78.8XXS": 'X78.8XXS' from "ICD10CM"
code "ICD-10-CM X78.9XXA": 'X78.9XXA' from "ICD10CM"
code "ICD-10-CM X78.9XXD": 'X78.9XXD' from "ICD10CM"
code "ICD-10-CM X78.9XXS": 'X78.9XXS' from "ICD10CM"
code "ICD-10-CM X79.XXXA": 'X79.XXXA' from "ICD10CM"
code "ICD-10-CM X79.XXXD": 'X79.XXXD' from "ICD10CM"
code "ICD-10-CM X79.XXXS": 'X79.XXXS' from "ICD10CM"
code "ICD-10-CM X80.XXXA": 'X80.XXXA' from "ICD10CM"
code "ICD-10-CM X80.XXXD": 'X80.XXXD' from "ICD10CM"
code "ICD-10-CM X80.XXXS": 'X80.XXXS' from "ICD10CM"
code "ICD-10-CM X81.0XXA": 'X81.0XXA' from "ICD10CM"
code "ICD-10-CM X81.0XXD": 'X81.0XXD' from "ICD10CM"
code "ICD-10-CM X81.0XXS": 'X81.0XXS' from "ICD10CM"
code "ICD-10-CM X81.1XXA": 'X81.1XXA' from "ICD10CM"
code "ICD-10-CM X81.1XXD": 'X81.1XXD' from "ICD10CM"
code "ICD-10-CM X81.1XXS": 'X81.1XXS' from "ICD10CM"
code "ICD-10-CM X81.8XXA": 'X81.8XXA' from "ICD10CM"
code "ICD-10-CM X81.8XXD": 'X81.8XXD' from "ICD10CM"
code "ICD-10-CM X81.8XXS": 'X81.8XXS' from "ICD10CM"
code "ICD-10-CM X82.0XXA": 'X82.0XXA' from "ICD10CM"
code "ICD-10-CM X82.0XXD": 'X82.0XXD' from "ICD10CM"
code "ICD-10-CM X82.0XXS": 'X82.0XXS' from "ICD10CM"
code "ICD-10-CM X82.1XXA": 'X82.1XXA' from "ICD10CM"
code "ICD-10-CM X82.1XXD": 'X82.1XXD' from "ICD10CM"
code "ICD-10-CM X82.1XXS": 'X82.1XXS' from "ICD10CM"
code "ICD-10-CM X82.2XXA": 'X82.2XXA' from "ICD10CM"
code "ICD-10-CM X82.2XXD": 'X82.2XXD' from "ICD10CM"
code "ICD-10-CM X82.2XXS": 'X82.2XXS' from "ICD10CM"
code "ICD-10-CM X82.8XXA": 'X82.8XXA' from "ICD10CM"
code "ICD-10-CM X82.8XXD": 'X82.8XXD' from "ICD10CM"
code "ICD-10-CM X82.8XXS": 'X82.8XXS' from "ICD10CM"
code "ICD-10-CM X83.0XXA": 'X83.0XXA' from "ICD10CM"
code "ICD-10-CM X83.0XXD": 'X83.0XXD' from "ICD10CM"
code "ICD-10-CM X83.0XXS": 'X83.0XXS' from "ICD10CM"
code "ICD-10-CM X83.1XXA": 'X83.1XXA' from "ICD10CM"
code "ICD-10-CM X83.1XXD": 'X83.1XXD' from "ICD10CM"
code "ICD-10-CM X83.1XXS": 'X83.1XXS' from "ICD10CM"
code "ICD-10-CM X83.2XXA": 'X83.2XXA' from "ICD10CM"
code "ICD-10-CM X83.2XXD": 'X83.2XXD' from "ICD10CM"
code "ICD-10-CM X83.2XXS": 'X83.2XXS' from "ICD10CM"
code "ICD-10-CM X83.8XXA": 'X83.8XXA' from "ICD10CM"
code "ICD-10-CM X83.8XXD": 'X83.8XXD' from "ICD10CM"
code "ICD-10-CM X83.8XXS": 'X83.8XXS' from "ICD10CM"
code "ICD-10-CM Z55.4": 'Z55.4' from "ICD10CM"
code "ICD-10-CM Z56.3": 'Z56.3' from "ICD10CM"
code "ICD-10-CM Z56.4": 'Z56.4' from "ICD10CM"
code "ICD-10-CM Z56.81": 'Z56.81' from "ICD10CM"
code "ICD-10-CM Z59.2": 'Z59.2' from "ICD10CM"
code "ICD-10-CM Z60.0": 'Z60.0' from "ICD10CM"
code "ICD-10-CM Z60.3": 'Z60.3' from "ICD10CM"
code "ICD-10-CM Z60.4": 'Z60.4' from "ICD10CM"
code "ICD-10-CM Z60.5": 'Z60.5' from "ICD10CM"
code "ICD-10-CM Z62.0": 'Z62.0' from "ICD10CM"
code "ICD-10-CM Z62.1": 'Z62.1' from "ICD10CM"
code "ICD-10-CM Z62.22": 'Z62.22' from "ICD10CM"
code "ICD-10-CM Z62.29": 'Z62.29' from "ICD10CM"
code "ICD-10-CM Z62.3": 'Z62.3' from "ICD10CM"
code "ICD-10-CM Z62.6": 'Z62.6' from "ICD10CM"
code "ICD-10-CM Z62.810": 'Z62.810' from "ICD10CM"
code "ICD-10-CM Z62.811": 'Z62.811' from "ICD10CM"
code "ICD-10-CM Z62.812": 'Z62.812' from "ICD10CM"
code "ICD-10-CM Z62.813": 'Z62.813' from "ICD10CM"
code "ICD-10-CM Z62.819": 'Z62.819' from "ICD10CM"
code "ICD-10-CM Z62.820": 'Z62.820' from "ICD10CM"
code "ICD-10-CM Z62.821": 'Z62.821' from "ICD10CM"
code "ICD-10-CM Z62.822": 'Z62.822' from "ICD10CM"
code "ICD-10-CM Z62.823": 'Z62.823' from "ICD10CM"
code "ICD-10-CM Z62.831": 'Z62.831' from "ICD10CM"
code "ICD-10-CM Z62.832": 'Z62.832' from "ICD10CM"
code "ICD-10-CM Z62.833": 'Z62.833' from "ICD10CM"
code "ICD-10-CM Z62.890": 'Z62.890' from "ICD10CM"
code "ICD-10-CM Z62.891": 'Z62.891' from "ICD10CM"
code "ICD-10-CM Z62.892": 'Z62.892' from "ICD10CM"
code "ICD-10-CM Z62.898": 'Z62.898' from "ICD10CM"
code "ICD-10-CM Z62.9": 'Z62.9' from "ICD10CM"
code "ICD-10-CM Z63.0": 'Z63.0' from "ICD10CM"
code "ICD-10-CM Z63.1": 'Z63.1' from "ICD10CM"
code "ICD-10-CM Z63.4": 'Z63.4' from "ICD10CM"
code "ICD-10-CM Z63.5": 'Z63.5' from "ICD10CM"
code "ICD-10-CM Z63.71": 'Z63.71' from "ICD10CM"
code "ICD-10-CM Z63.72": 'Z63.72' from "ICD10CM"
code "ICD-10-CM Z63.79": 'Z63.79' from "ICD10CM"
code "ICD-10-CM Z63.8": 'Z63.8' from "ICD10CM"
code "ICD-10-CM Z64.4": 'Z64.4' from "ICD10CM"
code "ICD-10-CM Z65.8": 'Z65.8' from "ICD10CM"
code "ICD-10-CM Z69.010": 'Z69.010' from "ICD10CM"
code "ICD-10-CM Z69.011": 'Z69.011' from "ICD10CM"
code "ICD-10-CM Z69.020": 'Z69.020' from "ICD10CM"
code "ICD-10-CM Z69.021": 'Z69.021' from "ICD10CM"
code "ICD-10-CM Z69.11": 'Z69.11' from "ICD10CM"
code "ICD-10-CM Z69.12": 'Z69.12' from "ICD10CM"
code "ICD-10-CM Z69.81": 'Z69.81' from "ICD10CM"
code "ICD-10-CM Z69.82": 'Z69.82' from "ICD10CM"
code "ICD-10-CM Z70.0": 'Z70.0' from "ICD10CM"
code "ICD-10-CM Z70.1": 'Z70.1' from "ICD10CM"
code "ICD-10-CM Z70.2": 'Z70.2' from "ICD10CM"
code "ICD-10-CM Z70.3": 'Z70.3' from "ICD10CM"
code "ICD-10-CM Z70.8": 'Z70.8' from "ICD10CM"
code "ICD-10-CM Z70.9": 'Z70.9' from "ICD10CM"
code "ICD-10-CM Z71.41": 'Z71.41' from "ICD10CM"
code "ICD-10-CM Z71.42": 'Z71.42' from "ICD10CM"
code "ICD-10-CM Z71.51": 'Z71.51' from "ICD10CM"
code "ICD-10-CM Z71.52": 'Z71.52' from "ICD10CM"
code "ICD-10-CM Z71.89": 'Z71.89' from "ICD10CM"
code "ICD-10-CM Z72.51": 'Z72.51' from "ICD10CM"
code "ICD-10-CM Z72.52": 'Z72.52' from "ICD10CM"
code "ICD-10-CM Z72.53": 'Z72.53' from "ICD10CM"
code "ICD-10-CM Z72.6": 'Z72.6' from "ICD10CM"
code "ICD-10-CM Z72.810": 'Z72.810' from "ICD10CM"
code "ICD-10-CM Z72.811": 'Z72.811' from "ICD10CM"
code "ICD-10-CM Z72.820": 'Z72.820' from "ICD10CM"
code "ICD-10-CM Z72.89": 'Z72.89' from "ICD10CM"
code "ICD-10-CM Z73.0": 'Z73.0' from "ICD10CM"
code "ICD-10-CM Z73.1": 'Z73.1' from "ICD10CM"
code "ICD-10-CM Z73.3": 'Z73.3' from "ICD10CM"
code "ICD-10-CM Z73.4": 'Z73.4' from "ICD10CM"
code "ICD-10-CM Z73.5": 'Z73.5' from "ICD10CM"
code "ICD-10-CM Z73.810": 'Z73.810' from "ICD10CM"
code "ICD-10-CM Z73.811": 'Z73.811' from "ICD10CM"
code "ICD-10-CM Z73.812": 'Z73.812' from "ICD10CM"
code "ICD-10-CM Z73.819": 'Z73.819' from "ICD10CM"
code "ICD-10-CM Z73.89": 'Z73.89' from "ICD10CM"
code "ICD-10-CM Z86.51": 'Z86.51' from "ICD10CM"
code "ICD-10-CM Z86.59": 'Z86.59' from "ICD10CM"
code "ICD-10-CM Z87.820": 'Z87.820' from "ICD10CM"
code "ICD-10-CM Z91.410": 'Z91.410' from "ICD10CM"
code "ICD-10-CM Z91.411": 'Z91.411' from "ICD10CM"
code "ICD-10-CM Z91.412": 'Z91.412' from "ICD10CM"
code "ICD-10-CM Z91.419": 'Z91.419' from "ICD10CM"
code "ICD-10-CM Z91.42": 'Z91.42' from "ICD10CM"
code "ICD-10-CM Z91.49": 'Z91.49' from "ICD10CM"
code "ICD-10-CM Z91.51": 'Z91.51' from "ICD10CM"
code "ICD-10-CM Z91.52": 'Z91.52' from "ICD10CM"

concept "OP Table 7.01": {
  "ICD-10-CM F01.50", "ICD-10-CM F01.511", "ICD-10-CM F01.518", "ICD-10-CM F01.52", "ICD-10-CM F01.53",
  "ICD-10-CM F01.54", "ICD-10-CM F01.A0", "ICD-10-CM F01.A11", "ICD-10-CM F01.A18", "ICD-10-CM F01.A2",
  "ICD-10-CM F01.A3", "ICD-10-CM F01.A4", "ICD-10-CM F01.B0", "ICD-10-CM F01.B11", "ICD-10-CM F01.B18",
  "ICD-10-CM F01.B2", "ICD-10-CM F01.B3", "ICD-10-CM F01.B4", "ICD-10-CM F01.C0", "ICD-10-CM F01.C11",
  "ICD-10-CM F01.C18", "ICD-10-CM F01.C2", "ICD-10-CM F01.C3", "ICD-10-CM F01.C4", "ICD-10-CM F02.80",
  "ICD-10-CM F02.811", "ICD-10-CM F02.818", "ICD-10-CM F02.82", "ICD-10-CM F02.83", "ICD-10-CM F02.84",
  "ICD-10-CM F02.A0", "ICD-10-CM F02.A11", "ICD-10-CM F02.A18", "ICD-10-CM F02.A2", "ICD-10-CM F02.A3",
  "ICD-10-CM F02.A4", "ICD-10-CM F02.B0", "ICD-10-CM F02.B11", "ICD-10-CM F02.B18", "ICD-10-CM F02.B2",
  "ICD-10-CM F02.B3", "ICD-10-CM F02.B4", "ICD-10-CM F02.C0", "ICD-10-CM F02.C11", "ICD-10-CM F02.C18",
  "ICD-10-CM F02.C2", "ICD-10-CM F02.C3", "ICD-10-CM F02.C4", "ICD-10-CM F03.90", "ICD-10-CM F03.911",
  "ICD-10-CM F03.918", "ICD-10-CM F03.92", "ICD-10-CM F03.93", "ICD-10-CM F03.94", "ICD-10-CM F03.A0",
  "ICD-10-CM F03.A11", "ICD-10-CM F03.A18", "ICD-10-CM F03.A2", "ICD-10-CM F03.A3", "ICD-10-CM F03.A4",
  "ICD-10-CM F03.B0", "ICD-10-CM F03.B11", "ICD-10-CM F03.B18", "ICD-10-CM F03.B2", "ICD-10-CM F03.B3",
  "ICD-10-CM F03.B4", "ICD-10-CM F03.C0", "ICD-10-CM F03.C11", "ICD-10-CM F03.C18", "ICD-10-CM F03.C2",
  "ICD-10-CM F03.C3", "ICD-10-CM F03.C4", "ICD-10-CM F04", "ICD-10-CM F05", "ICD-10-CM F06.0",
  "ICD-10-CM F06.1", "ICD-10-CM F06.2", "ICD-10-CM F06.30", "ICD-10-CM F06.31", "ICD-10-CM F06.32",
  "ICD-10-CM F06.33", "ICD-10-CM F06.34", "ICD-10-CM F06.4", "ICD-10-CM F06.70", "ICD-10-CM F06.71",
  "ICD-10-CM F06.8", "ICD-10-CM F07.0", "ICD-10-CM F07.81", "ICD-10-CM F07.89", "ICD-10-CM F07.9",
  "ICD-10-CM F09", "ICD-10-CM F10.10", "ICD-10-CM F10.11", "ICD-10-CM F10.120", "ICD-10-CM F10.121",
  "ICD-10-CM F10.129", "ICD-10-CM F10.130", "ICD-10-CM F10.131", "ICD-10-CM F10.132", "ICD-10-CM F10.139",
  "ICD-10-CM F10.930", "ICD-10-CM F10.931", "ICD-10-CM F10.932", "ICD-10-CM F10.939", "ICD-10-CM F10.14",
  "ICD-10-CM F10.150", "ICD-10-CM F10.151", "ICD-10-CM F10.159", "ICD-10-CM F10.180", "ICD-10-CM F10.181",
  "ICD-10-CM F10.182", "ICD-10-CM F10.188", "ICD-10-CM F10.19", "ICD-10-CM F10.20", "ICD-10-CM F10.21",
  "ICD-10-CM F10.220", "ICD-10-CM F10.221", "ICD-10-CM F10.229", "ICD-10-CM F10.230", "ICD-10-CM F10.231",
  "ICD-10-CM F10.232", "ICD-10-CM F10.239", "ICD-10-CM F10.24", "ICD-10-CM F10.250", "ICD-10-CM F10.251",
  "ICD-10-CM F10.259", "ICD-10-CM F10.26", "ICD-10-CM F10.27", "ICD-10-CM F10.280", "ICD-10-CM F10.281",
  "ICD-10-CM F10.282", "ICD-10-CM F10.288", "ICD-10-CM F10.29", "ICD-10-CM F10.90", "ICD-10-CM F10.91",
  "ICD-10-CM F10.920", "ICD-10-CM F10.921", "ICD-10-CM F10.929", "ICD-10-CM F10.94", "ICD-10-CM F10.950",
  "ICD-10-CM F10.951", "ICD-10-CM F10.959", "ICD-10-CM F10.96", "ICD-10-CM F10.97", "ICD-10-CM F10.980",
  "ICD-10-CM F10.981", "ICD-10-CM F10.982", "ICD-10-CM F10.988", "ICD-10-CM F10.99", "ICD-10-CM F11.10",
  "ICD-10-CM F11.11", "ICD-10-CM F11.120", "ICD-10-CM F11.121", "ICD-10-CM F11.122", "ICD-10-CM F11.129",
  "ICD-10-CM F11.13", "ICD-10-CM F11.14", "ICD-10-CM F11.150", "ICD-10-CM F11.151", "ICD-10-CM F11.159",
  "ICD-10-CM F11.181", "ICD-10-CM F11.182", "ICD-10-CM F11.188", "ICD-10-CM F11.19", "ICD-10-CM F11.20",
  "ICD-10-CM F11.21", "ICD-10-CM F11.220", "ICD-10-CM F11.221", "ICD-10-CM F11.222", "ICD-10-CM F11.229",
  "ICD-10-CM F11.23", "ICD-10-CM F11.24", "ICD-10-CM F11.250", "ICD-10-CM F11.251", "ICD-10-CM F11.259",
  "ICD-10-CM F11.281", "ICD-10-CM F11.282", "ICD-10-CM F11.288", "ICD-10-CM F11.29", "ICD-10-CM F11.90",
  "ICD-10-CM F11.91", "ICD-10-CM F11.920", "ICD-10-CM F11.921", "ICD-10-CM F11.922", "ICD-10-CM F11.929",
  "ICD-10-CM F11.93", "ICD-10-CM F11.94", "ICD-10-CM F11.950", "ICD-10-CM F11.951", "ICD-10-CM F11.959",
  "ICD-10-CM F11.981", "ICD-10-CM F11.982", "ICD-10-CM F11.988", "ICD-10-CM F11.99", "ICD-10-CM F12.10",
  "ICD-10-CM F12.11", "ICD-10-CM F12.120", "ICD-10-CM F12.121", "ICD-10-CM F12.122", "ICD-10-CM F12.13",
  "ICD-10-CM F12.129", "ICD-10-CM F12.150", "ICD-10-CM F12.151", "ICD-10-CM F12.159", "ICD-10-CM F12.180",
  "ICD-10-CM F12.188", "ICD-10-CM F12.19", "ICD-10-CM F12.20", "ICD-10-CM F12.21", "ICD-10-CM F12.220",
  "ICD-10-CM F12.221", "ICD-10-CM F12.222", "ICD-10-CM F12.229", "ICD-10-CM F12.23", "ICD-10-CM F12.250",
  "ICD-10-CM F12.251", "ICD-10-CM F12.259", "ICD-10-CM F12.280", "ICD-10-CM F12.288", "ICD-10-CM F12.29",
  "ICD-10-CM F12.90", "ICD-10-CM F12.91", "ICD-10-CM F12.920", "ICD-10-CM F12.921", "ICD-10-CM F12.922",
  "ICD-10-CM F12.929", "ICD-10-CM F12.93", "ICD-10-CM F12.950", "ICD-10-CM F12.951", "ICD-10-CM F12.959",
  "ICD-10-CM F12.980", "ICD-10-CM F12.988", "ICD-10-CM F12.99", "ICD-10-CM F13.10", "ICD-10-CM F13.11",
  "ICD-10-CM F13.120", "ICD-10-CM F13.121", "ICD-10-CM F13.129", "ICD-10-CM F13.130", "ICD-10-CM F13.131",
  "ICD-10-CM F13.132", "ICD-10-CM F13.139", "ICD-10-CM F13.14", "ICD-10-CM F13.150", "ICD-10-CM F13.151",
  "ICD-10-CM F13.159", "ICD-10-CM F13.180", "ICD-10-CM F13.181", "ICD-10-CM F13.182", "ICD-10-CM F13.188",
  "ICD-10-CM F13.19", "ICD-10-CM F13.20", "ICD-10-CM F13.21", "ICD-10-CM F13.220", "ICD-10-CM F13.221",
  "ICD-10-CM F13.229", "ICD-10-CM F13.230", "ICD-10-CM F13.231", "ICD-10-CM F13.232", "ICD-10-CM F13.239",
  "ICD-10-CM F13.24", "ICD-10-CM F13.250", "ICD-10-CM F13.251", "ICD-10-CM F13.259", "ICD-10-CM F13.26",
  "ICD-10-CM F13.27", "ICD-10-CM F13.280", "ICD-10-CM F13.281", "ICD-10-CM F13.282", "ICD-10-CM F13.288",
  "ICD-10-CM F13.29", "ICD-10-CM F13.90", "ICD-10-CM F13.91", "ICD-10-CM F13.920", "ICD-10-CM F13.921",
  "ICD-10-CM F13.929", "ICD-10-CM F13.930", "ICD-10-CM F13.931", "ICD-10-CM F13.932", "ICD-10-CM F13.939",
  "ICD-10-CM F13.94", "ICD-10-CM F13.950", "ICD-10-CM F13.951", "ICD-10-CM F13.959", "ICD-10-CM F13.96",
  "ICD-10-CM F13.97", "ICD-10-CM F13.980", "ICD-10-CM F13.981", "ICD-10-CM F13.982", "ICD-10-CM F13.988",
  "ICD-10-CM F13.99", "ICD-10-CM F14.10", "ICD-10-CM F14.11", "ICD-10-CM F14.120", "ICD-10-CM F14.121",
  "ICD-10-CM F14.122", "ICD-10-CM F14.129", "ICD-10-CM F14.13", "ICD-10-CM F14.14", "ICD-10-CM F14.150",
  "ICD-10-CM F14.151", "ICD-10-CM F14.159", "ICD-10-CM F14.180", "ICD-10-CM F14.181", "ICD-10-CM F14.182",
  "ICD-10-CM F14.188", "ICD-10-CM F14.19", "ICD-10-CM F14.20", "ICD-10-CM F14.21", "ICD-10-CM F14.220",
  "ICD-10-CM F14.221", "ICD-10-CM F14.222", "ICD-10-CM F14.229", "ICD-10-CM F14.23", "ICD-10-CM F14.24",
  "ICD-10-CM F14.250", "ICD-10-CM F14.251", "ICD-10-CM F14.259", "ICD-10-CM F14.280", "ICD-10-CM F14.281",
  "ICD-10-CM F14.282", "ICD-10-CM F14.288", "ICD-10-CM F14.29", "ICD-10-CM F14.90", "ICD-10-CM F14.91",
  "ICD-10-CM F14.920", "ICD-10-CM F14.921", "ICD-10-CM F14.922", "ICD-10-CM F14.929", "ICD-10-CM F14.94",
  "ICD-10-CM F14.950", "ICD-10-CM F14.951", "ICD-10-CM F14.959", "ICD-10-CM F14.980", "ICD-10-CM F14.981",
  "ICD-10-CM F14.982", "ICD-10-CM F14.988", "ICD-10-CM F14.93", "ICD-10-CM F14.99", "ICD-10-CM F15.10",
  "ICD-10-CM F15.11", "ICD-10-CM F15.13", "ICD-10-CM F15.120", "ICD-10-CM F15.121", "ICD-10-CM F15.122",
  "ICD-10-CM F15.129", "ICD-10-CM F15.14", "ICD-10-CM F15.150", "ICD-10-CM F15.151", "ICD-10-CM F15.159",
  "ICD-10-CM F15.180", "ICD-10-CM F15.181", "ICD-10-CM F15.182", "ICD-10-CM F15.188", "ICD-10-CM F15.19",
  "ICD-10-CM F15.20", "ICD-10-CM F15.21", "ICD-10-CM F15.220", "ICD-10-CM F15.221", "ICD-10-CM F15.222",
  "ICD-10-CM F15.229", "ICD-10-CM F15.23", "ICD-10-CM F15.24", "ICD-10-CM F15.250", "ICD-10-CM F15.251",
  "ICD-10-CM F15.259", "ICD-10-CM F15.280", "ICD-10-CM F15.281", "ICD-10-CM F15.282", "ICD-10-CM F15.288",
  "ICD-10-CM F15.29", "ICD-10-CM F15.90", "ICD-10-CM F15.91", "ICD-10-CM F15.920", "ICD-10-CM F15.921",
  "ICD-10-CM F15.922", "ICD-10-CM F15.929", "ICD-10-CM F15.93", "ICD-10-CM F15.94", "ICD-10-CM F15.950",
  "ICD-10-CM F15.951", "ICD-10-CM F15.959", "ICD-10-CM F15.980", "ICD-10-CM F15.981", "ICD-10-CM F15.982",
  "ICD-10-CM F15.988", "ICD-10-CM F15.99", "ICD-10-CM F16.10", "ICD-10-CM F16.11", "ICD-10-CM F16.120",
  "ICD-10-CM F16.121", "ICD-10-CM F16.122", "ICD-10-CM F16.129", "ICD-10-CM F16.14", "ICD-10-CM F16.150",
  "ICD-10-CM F16.151", "ICD-10-CM F16.159", "ICD-10-CM F16.180", "ICD-10-CM F16.183", "ICD-10-CM F16.188",
  "ICD-10-CM F16.19", "ICD-10-CM F16.20", "ICD-10-CM F16.21", "ICD-10-CM F16.220", "ICD-10-CM F16.221",
  "ICD-10-CM F16.229", "ICD-10-CM F16.24", "ICD-10-CM F16.250", "ICD-10-CM F16.251", "ICD-10-CM F16.259",
  "ICD-10-CM F16.280", "ICD-10-CM F16.283", "ICD-10-CM F16.288", "ICD-10-CM F16.29", "ICD-10-CM F16.90",
  "ICD-10-CM F16.91", "ICD-10-CM F16.920", "ICD-10-CM F16.921", "ICD-10-CM F16.929", "ICD-10-CM F16.94",
  "ICD-10-CM F16.950", "ICD-10-CM F16.951", "ICD-10-CM F16.959", "ICD-10-CM F16.980", "ICD-10-CM F16.983",
  "ICD-10-CM F16.988", "ICD-10-CM F16.99", "ICD-10-CM F18.10", "ICD-10-CM F18.11", "ICD-10-CM F18.120",
  "ICD-10-CM F18.121", "ICD-10-CM F18.129", "ICD-10-CM F18.14", "ICD-10-CM F18.150", "ICD-10-CM F18.151",
  "ICD-10-CM F18.159", "ICD-10-CM F18.17", "ICD-10-CM F18.180", "ICD-10-CM F18.188", "ICD-10-CM F18.19",
  "ICD-10-CM F18.20", "ICD-10-CM F18.21", "ICD-10-CM F18.220", "ICD-10-CM F18.221", "ICD-10-CM F18.229",
  "ICD-10-CM F18.24", "ICD-10-CM F18.250", "ICD-10-CM F18.251", "ICD-10-CM F18.259", "ICD-10-CM F18.27",
  "ICD-10-CM F18.280", "ICD-10-CM F18.288", "ICD-10-CM F18.29", "ICD-10-CM F18.90", "ICD-10-CM F18.91",
  "ICD-10-CM F18.920", "ICD-10-CM F18.921", "ICD-10-CM F18.929", "ICD-10-CM F18.94", "ICD-10-CM F18.950",
  "ICD-10-CM F18.951", "ICD-10-CM F18.959", "ICD-10-CM F18.97", "ICD-10-CM F18.980", "ICD-10-CM F18.988",
  "ICD-10-CM F18.99", "ICD-10-CM F19.10", "ICD-10-CM F19.11", "ICD-10-CM F19.120", "ICD-10-CM F19.121",
  "ICD-10-CM F19.122", "ICD-10-CM F19.129", "ICD-10-CM F19.130", "ICD-10-CM F19.131", "ICD-10-CM F19.132",
  "ICD-10-CM F19.139", "ICD-10-CM F19.14", "ICD-10-CM F19.150", "ICD-10-CM F19.151", "ICD-10-CM F19.159",
  "ICD-10-CM F19.16", "ICD-10-CM F19.17", "ICD-10-CM F19.180", "ICD-10-CM F19.181", "ICD-10-CM F19.182",
  "ICD-10-CM F19.188", "ICD-10-CM F19.19", "ICD-10-CM F19.20", "ICD-10-CM F19.21", "ICD-10-CM F19.220",
  "ICD-10-CM F19.221", "ICD-10-CM F19.222", "ICD-10-CM F19.229", "ICD-10-CM F19.230", "ICD-10-CM F19.231",
  "ICD-10-CM F19.232", "ICD-10-CM F19.239", "ICD-10-CM F19.24", "ICD-10-CM F19.250", "ICD-10-CM F19.251",
  "ICD-10-CM F19.259", "ICD-10-CM F19.26", "ICD-10-CM F19.27", "ICD-10-CM F19.280", "ICD-10-CM F19.281",
  "ICD-10-CM F19.282", "ICD-10-CM F19.288", "ICD-10-CM F19.29", "ICD-10-CM F19.90", "ICD-10-CM F19.91",
  "ICD-10-CM F19.920", "ICD-10-CM F19.921", "ICD-10-CM F19.922", "ICD-10-CM F19.929", "ICD-10-CM F19.930",
  "ICD-10-CM F19.931", "ICD-10-CM F19.932", "ICD-10-CM F19.939", "ICD-10-CM F19.94", "ICD-10-CM F19.950",
  "ICD-10-CM F19.951", "ICD-10-CM F19.959", "ICD-10-CM F19.96", "ICD-10-CM F19.97", "ICD-10-CM F19.980",
  "ICD-10-CM F19.981", "ICD-10-CM F19.982", "ICD-10-CM F19.988", "ICD-10-CM F19.99", "ICD-10-CM F20.0",
  "ICD-10-CM F20.1", "ICD-10-CM F20.2", "ICD-10-CM F20.3", "ICD-10-CM F20.5", "ICD-10-CM F20.81",
  "ICD-10-CM F20.89", "ICD-10-CM F20.9", "ICD-10-CM F21", "ICD-10-CM F22", "ICD-10-CM F23",
  "ICD-10-CM F24", "ICD-10-CM F25.0", "ICD-10-CM F25.1", "ICD-10-CM F25.8", "ICD-10-CM F25.9",
  "ICD-10-CM F28", "ICD-10-CM F29", "ICD-10-CM F30.10", "ICD-10-CM F30.11", "ICD-10-CM F30.12",
  "ICD-10-CM F30.13", "ICD-10-CM F30.2", "ICD-10-CM F30.3", "ICD-10-CM F30.4", "ICD-10-CM F30.8",
  "ICD-10-CM F30.9", "ICD-10-CM F31.0", "ICD-10-CM F31.10", "ICD-10-CM F31.11", "ICD-10-CM F31.12",
  "ICD-10-CM F31.13", "ICD-10-CM F31.2", "ICD-10-CM F31.30", "ICD-10-CM F31.31", "ICD-10-CM F31.32",
  "ICD-10-CM F31.4", "ICD-10-CM F31.5", "ICD-10-CM F31.60", "ICD-10-CM F31.61", "ICD-10-CM F31.62",
  "ICD-10-CM F31.63", "ICD-10-CM F31.64", "ICD-10-CM F31.70", "ICD-10-CM F31.71", "ICD-10-CM F31.72",
  "ICD-10-CM F31.73", "ICD-10-CM F31.74", "ICD-10-CM F31.75", "ICD-10-CM F31.76", "ICD-10-CM F31.77",
  "ICD-10-CM F31.78", "ICD-10-CM F31.81", "ICD-10-CM F31.89", "ICD-10-CM F31.9", "ICD-10-CM F32.A",
  "ICD-10-CM F32.0", "ICD-10-CM F32.1", "ICD-10-CM F32.2", "ICD-10-CM F32.3", "ICD-10-CM F32.4",
  "ICD-10-CM F32.5", "ICD-10-CM F32.81", "ICD-10-CM F32.89", "ICD-10-CM F32.9", "ICD-10-CM F33.0",
  "ICD-10-CM F33.1", "ICD-10-CM F33.2", "ICD-10-CM F33.3", "ICD-10-CM F33.40", "ICD-10-CM F33.41",
  "ICD-10-CM F33.42", "ICD-10-CM F33.8", "ICD-10-CM F33.9", "ICD-10-CM F34.0", "ICD-10-CM F34.1",
  "ICD-10-CM F34.81", "ICD-10-CM F34.89", "ICD-10-CM F34.9", "ICD-10-CM F39", "ICD-10-CM F40.00",
  "ICD-10-CM F40.01", "ICD-10-CM F40.02", "ICD-10-CM F40.10", "ICD-10-CM F40.11", "ICD-10-CM F40.210",
  "ICD-10-CM F40.218", "ICD-10-CM F40.220", "ICD-10-CM F40.228", "ICD-10-CM F40.230", "ICD-10-CM F40.231",
  "ICD-10-CM F40.232", "ICD-10-CM F40.233", "ICD-10-CM F40.240", "ICD-10-CM F40.241", "ICD-10-CM F40.242",
  "ICD-10-CM F40.243", "ICD-10-CM F40.248", "ICD-10-CM F40.290", "ICD-10-CM F40.291", "ICD-10-CM F40.298",
  "ICD-10-CM F40.8", "ICD-10-CM F40.9", "ICD-10-CM F41.0", "ICD-10-CM F41.1", "ICD-10-CM F41.3",
  "ICD-10-CM F41.8", "ICD-10-CM F41.9", "ICD-10-CM F42.2", "ICD-10-CM F42.3", "ICD-10-CM F42.4",
  "ICD-10-CM F42.8", "ICD-10-CM F42.9", "ICD-10-CM F43.0", "ICD-10-CM F43.10", "ICD-10-CM F43.11",
  "ICD-10-CM F43.12", "ICD-10-CM F43.20", "ICD-10-CM F43.21", "ICD-10-CM F43.22", "ICD-10-CM F43.23",
  "ICD-10-CM F43.24", "ICD-10-CM F43.25", "ICD-10-CM F43.29", "ICD-10-CM F43.81", "ICD-10-CM F43.89",
  "ICD-10-CM F43.9", "ICD-10-CM F44.0", "ICD-10-CM F44.1", "ICD-10-CM F44.2", "ICD-10-CM F44.4",
  "ICD-10-CM F44.5", "ICD-10-CM F44.6", "ICD-10-CM F44.7", "ICD-10-CM F44.81", "ICD-10-CM F44.89",
  "ICD-10-CM F44.9", "ICD-10-CM F45.0", "ICD-10-CM F45.1", "ICD-10-CM F45.20", "ICD-10-CM F45.21",
  "ICD-10-CM F45.22", "ICD-10-CM F45.29", "ICD-10-CM F45.41", "ICD-10-CM F45.42", "ICD-10-CM F45.8",
  "ICD-10-CM F45.9", "ICD-10-CM F48.1", "ICD-10-CM F48.2", "ICD-10-CM F48.8", "ICD-10-CM F48.9",
  "ICD-10-CM F50.00", "ICD-10-CM F50.010", "ICD-10-CM F50.011", "ICD-10-CM F50.012", "ICD-10-CM F50.013",
  "ICD-10-CM F50.014", "ICD-10-CM F50.019", "ICD-10-CM F50.020", "ICD-10-CM F50.021", "ICD-10-CM F50.022",
  "ICD-10-CM F50.023", "ICD-10-CM F50.024", "ICD-10-CM F50.029", "ICD-10-CM F50.20", "ICD-10-CM F50.21",
  "ICD-10-CM F50.22", "ICD-10-CM F50.23", "ICD-10-CM F50.24", "ICD-10-CM F50.25", "ICD-10-CM F50.810",
  "ICD-10-CM F50.811", "ICD-10-CM F50.812", "ICD-10-CM F50.813", "ICD-10-CM F50.814", "ICD-10-CM F50.819",
  "ICD-10-CM F50.82", "ICD-10-CM F50.83", "ICD-10-CM F50.84", "ICD-10-CM F50.89", "ICD-10-CM F50.9",
  "ICD-10-CM F51.01", "ICD-10-CM F51.02", "ICD-10-CM F51.03", "ICD-10-CM F51.04", "ICD-10-CM F51.05",
  "ICD-10-CM F51.09", "ICD-10-CM F51.11", "ICD-10-CM F51.12", "ICD-10-CM F51.13", "ICD-10-CM F51.19",
  "ICD-10-CM F51.3", "ICD-10-CM F51.4", "ICD-10-CM F51.5", "ICD-10-CM F51.8", "ICD-10-CM F51.9",
  "ICD-10-CM F52.0", "ICD-10-CM F52.1", "ICD-10-CM F52.21", "ICD-10-CM F52.22", "ICD-10-CM F52.31",
  "ICD-10-CM F52.32", "ICD-10-CM F52.4", "ICD-10-CM F52.5", "ICD-10-CM F52.6", "ICD-10-CM F52.8",
  "ICD-10-CM F52.9", "ICD-10-CM F53.0", "ICD-10-CM F53.1", "ICD-10-CM F55.0", "ICD-10-CM F55.1",
  "ICD-10-CM F55.2", "ICD-10-CM F55.3", "ICD-10-CM F55.4", "ICD-10-CM F55.8", "ICD-10-CM F59",
  "ICD-10-CM F60.0", "ICD-10-CM F60.1", "ICD-10-CM F60.2", "ICD-10-CM F60.3", "ICD-10-CM F60.4",
  "ICD-10-CM F60.5", "ICD-10-CM F60.6", "ICD-10-CM F60.7", "ICD-10-CM F60.81", "ICD-10-CM F60.89",
  "ICD-10-CM F60.9", "ICD-10-CM F63.0", "ICD-10-CM F63.1", "ICD-10-CM F63.2", "ICD-10-CM F63.3",
  "ICD-10-CM F63.81", "ICD-10-CM F63.89", "ICD-10-CM F63.9", "ICD-10-CM F64.0", "ICD-10-CM F64.1",
  "ICD-10-CM F64.2", "ICD-10-CM F64.8", "ICD-10-CM F64.9", "ICD-10-CM F65.0", "ICD-10-CM F65.1",
  "ICD-10-CM F65.2", "ICD-10-CM F65.3", "ICD-10-CM F65.4", "ICD-10-CM F65.50", "ICD-10-CM F65.51",
  "ICD-10-CM F65.52", "ICD-10-CM F65.81", "ICD-10-CM F65.89", "ICD-10-CM F65.9", "ICD-10-CM F66",
  "ICD-10-CM F68.A", "ICD-10-CM F68.10", "ICD-10-CM F68.11", "ICD-10-CM F68.12", "ICD-10-CM F68.13",
  "ICD-10-CM F68.8", "ICD-10-CM F69", "ICD-10-CM F70", "ICD-10-CM F71", "ICD-10-CM F72",
  "ICD-10-CM F73", "ICD-10-CM F78.A1", "ICD-10-CM F78.A9", "ICD-10-CM F79", "ICD-10-CM F80.0",
  "ICD-10-CM F80.1", "ICD-10-CM F80.2", "ICD-10-CM F80.4", "ICD-10-CM F80.81", "ICD-10-CM F80.82",
  "ICD-10-CM F80.89", "ICD-10-CM F80.9", "ICD-10-CM F81.0", "ICD-10-CM F81.2", "ICD-10-CM F81.81",
  "ICD-10-CM F81.89", "ICD-10-CM F81.9", "ICD-10-CM F82", "ICD-10-CM F84.0", "ICD-10-CM F84.2",
  "ICD-10-CM F84.3", "ICD-10-CM F84.5", "ICD-10-CM F84.8", "ICD-10-CM F84.9", "ICD-10-CM F88",
  "ICD-10-CM F89", "ICD-10-CM F90.0", "ICD-10-CM F90.1", "ICD-10-CM F90.2", "ICD-10-CM F90.8",
  "ICD-10-CM F90.9", "ICD-10-CM F91.0", "ICD-10-CM F91.1", "ICD-10-CM F91.2", "ICD-10-CM F91.3",
  "ICD-10-CM F91.8", "ICD-10-CM F91.9", "ICD-10-CM F93.0", "ICD-10-CM F93.8", "ICD-10-CM F93.9",
  "ICD-10-CM F94.0", "ICD-10-CM F94.1", "ICD-10-CM F94.2", "ICD-10-CM F94.8", "ICD-10-CM F94.9",
  "ICD-10-CM F95.0", "ICD-10-CM F95.1", "ICD-10-CM F95.2", "ICD-10-CM F95.8", "ICD-10-CM F95.9",
  "ICD-10-CM F98.0", "ICD-10-CM F98.1", "ICD-10-CM F98.21", "ICD-10-CM F98.29", "ICD-10-CM F98.3",
  "ICD-10-CM F98.4", "ICD-10-CM F98.5", "ICD-10-CM F98.8", "ICD-10-CM F98.9", "ICD-10-CM F99",
  "ICD-10-CM G25.61", "ICD-10-CM R40.1", "ICD-10-CM R40.4", "ICD-10-CM R41.0", "ICD-10-CM R41.1",
  "ICD-10-CM R41.2", "ICD-10-CM R41.3", "ICD-10-CM R41.82", "ICD-10-CM R41.85", "ICD-10-CM R41.89",
  "ICD-10-CM R44.0", "ICD-10-CM R44.1", "ICD-10-CM R44.2", "ICD-10-CM R44.3", "ICD-10-CM R44.8",
  "ICD-10-CM R45.0", "ICD-10-CM R45.1", "ICD-10-CM R45.2", "ICD-10-CM R45.3", "ICD-10-CM R45.4",
  "ICD-10-CM R45.5", "ICD-10-CM R45.6", "ICD-10-CM R45.7", "ICD-10-CM R45.81", "ICD-10-CM R45.82",
  "ICD-10-CM R45.83", "ICD-10-CM R45.84", "ICD-10-CM R45.88", "ICD-10-CM R45.850", "ICD-10-CM R45.851",
  "ICD-10-CM R45.86", "ICD-10-CM R45.87", "ICD-10-CM R45.89", "ICD-10-CM R46.1", "ICD-10-CM R46.2",
  "ICD-10-CM R46.3", "ICD-10-CM R46.5", "ICD-10-CM R46.6", "ICD-10-CM R46.7", "ICD-10-CM R46.81",
  "ICD-10-CM R46.89", "ICD-10-CM T14.91XA", "ICD-10-CM T14.91XD", "ICD-10-CM T14.91XS", "ICD-10-CM T36.0X2A",
  "ICD-10-CM T36.0X2D", "ICD-10-CM T36.0X2S", "ICD-10-CM T36.1X2A", "ICD-10-CM T36.1X2D", "ICD-10-CM T36.1X2S",
  "ICD-10-CM T36.2X2A", "ICD-10-CM T36.2X2D", "ICD-10-CM T36.2X2S", "ICD-10-CM T36.3X2A", "ICD-10-CM T36.3X2D",
  "ICD-10-CM T36.3X2S", "ICD-10-CM T36.4X2A", "ICD-10-CM T36.4X2D", "ICD-10-CM T36.4X2S", "ICD-10-CM T36.5X2A",
  "ICD-10-CM T36.5X2D", "ICD-10-CM T36.5X2S", "ICD-10-CM T36.6X2A", "ICD-10-CM T36.6X2D", "ICD-10-CM T36.6X2S",
  "ICD-10-CM T36.7X2A", "ICD-10-CM T36.7X2D", "ICD-10-CM T36.7X2S", "ICD-10-CM T36.8X2A", "ICD-10-CM T36.8X2D",
  "ICD-10-CM T36.8X2S", "ICD-10-CM T36.92XA", "ICD-10-CM T36.92XD", "ICD-10-CM T36.92XS", "ICD-10-CM T37.0X2A",
  "ICD-10-CM T37.0X2D", "ICD-10-CM T37.0X2S", "ICD-10-CM T37.1X2A", "ICD-10-CM T37.1X2D", "ICD-10-CM T37.1X2S",
  "ICD-10-CM T37.2X2A", "ICD-10-CM T37.2X2D", "ICD-10-CM T37.2X2S", "ICD-10-CM T37.3X2A", "ICD-10-CM T37.3X2D",
  "ICD-10-CM T37.3X2S", "ICD-10-CM T37.4X2A", "ICD-10-CM T37.4X2D", "ICD-10-CM T37.4X2S", "ICD-10-CM T37.5X2A",
  "ICD-10-CM T37.5X2D", "ICD-10-CM T37.5X2S", "ICD-10-CM T37.8X2A", "ICD-10-CM T37.8X2D", "ICD-10-CM T37.8X2S",
  "ICD-10-CM T37.92XA", "ICD-10-CM T37.92XD", "ICD-10-CM T37.92XS", "ICD-10-CM T38.0X2A", "ICD-10-CM T38.0X2D",
  "ICD-10-CM T38.0X2S", "ICD-10-CM T38.1X2A", "ICD-10-CM T38.1X2D", "ICD-10-CM T38.1X2S", "ICD-10-CM T38.2X2A",
  "ICD-10-CM T38.2X2D", "ICD-10-CM T38.2X2S", "ICD-10-CM T38.3X2A", "ICD-10-CM T38.3X2D", "ICD-10-CM T38.3X2S",
  "ICD-10-CM T38.4X2A", "ICD-10-CM T38.4X2D", "ICD-10-CM T38.4X2S", "ICD-10-CM T38.5X2A", "ICD-10-CM T38.5X2D",
  "ICD-10-CM T38.5X2S", "ICD-10-CM T38.6X2A", "ICD-10-CM T38.6X2D", "ICD-10-CM T38.6X2S", "ICD-10-CM T38.7X2A",
  "ICD-10-CM T38.7X2D", "ICD-10-CM T38.7X2S", "ICD-10-CM T38.802A", "ICD-10-CM T38.802D", "ICD-10-CM T38.802S",
  "ICD-10-CM T38.812A", "ICD-10-CM T38.812D", "ICD-10-CM T38.812S", "ICD-10-CM T38.892A", "ICD-10-CM T38.892D",
  "ICD-10-CM T38.892S", "ICD-10-CM T38.902A", "ICD-10-CM T38.902D", "ICD-10-CM T38.902S", "ICD-10-CM T38.992A",
  "ICD-10-CM T38.992D", "ICD-10-CM T38.992S", "ICD-10-CM T39.012A", "ICD-10-CM T39.012D", "ICD-10-CM T39.012S",
  "ICD-10-CM T39.092A", "ICD-10-CM T39.092D", "ICD-10-CM T39.092S", "ICD-10-CM T39.1X2A", "ICD-10-CM T39.1X2D",
  "ICD-10-CM T39.1X2S", "ICD-10-CM T39.2X2A", "ICD-10-CM T39.2X2D", "ICD-10-CM T39.2X2S", "ICD-10-CM T39.312A",
  "ICD-10-CM T39.312D", "ICD-10-CM T39.312S", "ICD-10-CM T39.392A", "ICD-10-CM T39.392D", "ICD-10-CM T39.392S",
  "ICD-10-CM T39.4X2A", "ICD-10-CM T39.4X2D", "ICD-10-CM T39.4X2S", "ICD-10-CM T39.8X2A", "ICD-10-CM T39.8X2D",
  "ICD-10-CM T39.8X2S", "ICD-10-CM T39.92XA", "ICD-10-CM T39.92XD", "ICD-10-CM T39.92XS", "ICD-10-CM T40.0X2A",
  "ICD-10-CM T40.0X2D", "ICD-10-CM T40.0X2S", "ICD-10-CM T40.1X2A", "ICD-10-CM T40.1X2D", "ICD-10-CM T40.1X2S",
  "ICD-10-CM T40.2X2A", "ICD-10-CM T40.2X2D", "ICD-10-CM T40.2X2S", "ICD-10-CM T40.3X2A", "ICD-10-CM T40.3X2D",
  "ICD-10-CM T40.3X2S", "ICD-10-CM T40.412A", "ICD-10-CM T40.412D", "ICD-10-CM T40.412S", "ICD-10-CM T40.422A",
  "ICD-10-CM T40.422D", "ICD-10-CM T40.422S", "ICD-10-CM T40.492A", "ICD-10-CM T40.492D", "ICD-10-CM T40.492S",
  "ICD-10-CM T40.5X2A", "ICD-10-CM T40.5X2D", "ICD-10-CM T40.5X2S", "ICD-10-CM T40.602A", "ICD-10-CM T40.602D",
  "ICD-10-CM T40.602S", "ICD-10-CM T40.692A", "ICD-10-CM T40.692D", "ICD-10-CM T40.692S", "ICD-10-CM T40.712A",
  "ICD-10-CM T40.712D", "ICD-10-CM T40.712S", "ICD-10-CM T40.8X2A", "ICD-10-CM T40.8X2D", "ICD-10-CM T40.8X2S",
  "ICD-10-CM T40.902A", "ICD-10-CM T40.902D", "ICD-10-CM T40.902S", "ICD-10-CM T40.992A", "ICD-10-CM T40.992D",
  "ICD-10-CM T40.992S", "ICD-10-CM T41.0X2A", "ICD-10-CM T41.0X2D", "ICD-10-CM T41.0X2S", "ICD-10-CM T41.1X2A",
  "ICD-10-CM T41.1X2D", "ICD-10-CM T41.1X2S", "ICD-10-CM T41.202A", "ICD-10-CM T41.202D", "ICD-10-CM T41.202S",
  "ICD-10-CM T41.292A", "ICD-10-CM T41.292D", "ICD-10-CM T41.292S", "ICD-10-CM T41.3X2A", "ICD-10-CM T41.3X2D",
  "ICD-10-CM T41.3X2S", "ICD-10-CM T41.42XA", "ICD-10-CM T41.42XD", "ICD-10-CM T41.42XS", "ICD-10-CM T41.5X2A",
  "ICD-10-CM T41.5X2D", "ICD-10-CM T41.5X2S", "ICD-10-CM T42.0X2A", "ICD-10-CM T42.0X2D", "ICD-10-CM T42.0X2S",
  "ICD-10-CM T42.1X2A", "ICD-10-CM T42.1X2D", "ICD-10-CM T42.1X2S", "ICD-10-CM T42.2X2A", "ICD-10-CM T42.2X2D",
  "ICD-10-CM T42.2X2S", "ICD-10-CM T42.3X2A", "ICD-10-CM T42.3X2D", "ICD-10-CM T42.3X2S", "ICD-10-CM T42.4X2A",
  "ICD-10-CM T42.4X2D", "ICD-10-CM T42.4X2S", "ICD-10-CM T42.5X2A", "ICD-10-CM T42.5X2D", "ICD-10-CM T42.5X2S",
  "ICD-10-CM T42.6X2A", "ICD-10-CM T42.6X2D", "ICD-10-CM T42.6X2S", "ICD-10-CM T42.72XA", "ICD-10-CM T42.72XD",
  "ICD-10-CM T42.72XS", "ICD-10-CM T42.8X2A", "ICD-10-CM T42.8X2D", "ICD-10-CM T42.8X2S", "ICD-10-CM T43.012A",
  "ICD-10-CM T43.012D", "ICD-10-CM T43.012S", "ICD-10-CM T43.022A", "ICD-10-CM T43.022D", "ICD-10-CM T43.022S",
  "ICD-10-CM T43.1X2A", "ICD-10-CM T43.1X2D", "ICD-10-CM T43.1X2S", "ICD-10-CM T43.202A", "ICD-10-CM T43.202D",
  "ICD-10-CM T43.202S", "ICD-10-CM T43.212A", "ICD-10-CM T43.212D", "ICD-10-CM T43.212S", "ICD-10-CM T43.222A",
  "ICD-10-CM T43.222D", "ICD-10-CM T43.222S", "ICD-10-CM T43.292A", "ICD-10-CM T43.292D", "ICD-10-CM T43.292S",
  "ICD-10-CM T43.3X2A", "ICD-10-CM T43.3X2D", "ICD-10-CM T43.3X2S", "ICD-10-CM T43.4X2A", "ICD-10-CM T43.4X2D",
  "ICD-10-CM T43.4X2S", "ICD-10-CM T43.502A", "ICD-10-CM T43.502D", "ICD-10-CM T43.502S", "ICD-10-CM T43.592A",
  "ICD-10-CM T43.592D", "ICD-10-CM T43.592S", "ICD-10-CM T43.602A", "ICD-10-CM T43.602D", "ICD-10-CM T43.602S",
  "ICD-10-CM T43.612A", "ICD-10-CM T43.612D", "ICD-10-CM T43.612S", "ICD-10-CM T43.622A", "ICD-10-CM T43.622D",
  "ICD-10-CM T43.622S", "ICD-10-CM T43.632A", "ICD-10-CM T43.632D", "ICD-10-CM T43.632S", "ICD-10-CM T43.652A",
  "ICD-10-CM T43.652D", "ICD-10-CM T43.652S", "ICD-10-CM T44.0X2A", "ICD-10-CM T44.0X2D", "ICD-10-CM T44.0X2S",
  "ICD-10-CM T44.1X2A", "ICD-10-CM T44.1X2D", "ICD-10-CM T44.1X2S", "ICD-10-CM T44.2X2A", "ICD-10-CM T44.2X2D",
  "ICD-10-CM T44.2X2S", "ICD-10-CM T44.3X2A", "ICD-10-CM T44.3X2D", "ICD-10-CM T44.3X2S", "ICD-10-CM T44.4X2A",
  "ICD-10-CM T44.4X2D", "ICD-10-CM T44.4X2S", "ICD-10-CM T44.5X2A", "ICD-10-CM T44.5X2D", "ICD-10-CM T44.5X2S",
  "ICD-10-CM T44.6X2A", "ICD-10-CM T44.6X2D", "ICD-10-CM T44.6X2S", "ICD-10-CM T44.7X2A", "ICD-10-CM T44.7X2D",
  "ICD-10-CM T44.7X2S", "ICD-10-CM T44.8X2A", "ICD-10-CM T44.8X2D", "ICD-10-CM T44.8X2S", "ICD-10-CM T44.902A",
  "ICD-10-CM T44.902D", "ICD-10-CM T44.902S", "ICD-10-CM T44.992A", "ICD-10-CM T44.992D", "ICD-10-CM T44.992S",
  "ICD-10-CM T45.0X2A", "ICD-10-CM T45.0X2D", "ICD-10-CM T45.0X2S", "ICD-10-CM T45.1X2A", "ICD-10-CM T45.1X2D",
  "ICD-10-CM T45.1X2S", "ICD-10-CM T45.2X2A", "ICD-10-CM T45.2X2D", "ICD-10-CM T45.2X2S", "ICD-10-CM T45.3X2A",
  "ICD-10-CM T45.3X2D", "ICD-10-CM T45.3X2S", "ICD-10-CM T45.4X2A", "ICD-10-CM T45.4X2D", "ICD-10-CM T45.4X2S",
  "ICD-10-CM T45.512A", "ICD-10-CM T45.512D", "ICD-10-CM T45.512S", "ICD-10-CM T45.522A", "ICD-10-CM T45.522D",
  "ICD-10-CM T45.522S", "ICD-10-CM T45.602A", "ICD-10-CM T45.602D", "ICD-10-CM T45.602S", "ICD-10-CM T45.612A",
  "ICD-10-CM T45.612D", "ICD-10-CM T45.612S", "ICD-10-CM T45.622A", "ICD-10-CM T45.622D", "ICD-10-CM T45.622S",
  "ICD-10-CM T45.692A", "ICD-10-CM T45.692D", "ICD-10-CM T45.692S", "ICD-10-CM T45.7X2A", "ICD-10-CM T45.7X2D",
  "ICD-10-CM T45.7X2S", "ICD-10-CM T45.8X2A", "ICD-10-CM T45.8X2D", "ICD-10-CM T45.8X2S", "ICD-10-CM T45.92XA",
  "ICD-10-CM T45.92XD", "ICD-10-CM T45.92XS", "ICD-10-CM T45.AX2A", "ICD-10-CM T45.AX2D", "ICD-10-CM T45.AX2S",
  "ICD-10-CM T46.0X2A", "ICD-10-CM T46.0X2D", "ICD-10-CM T46.0X2S", "ICD-10-CM T46.1X2A", "ICD-10-CM T46.1X2D",
  "ICD-10-CM T46.1X2S", "ICD-10-CM T46.2X2A", "ICD-10-CM T46.2X2D", "ICD-10-CM T46.2X2S", "ICD-10-CM T46.3X2A",
  "ICD-10-CM T46.3X2D", "ICD-10-CM T46.3X2S", "ICD-10-CM T46.4X2A", "ICD-10-CM T46.4X2D", "ICD-10-CM T46.4X2S",
  "ICD-10-CM T46.5X2A", "ICD-10-CM T46.5X2D", "ICD-10-CM T46.5X2S", "ICD-10-CM T46.6X2A", "ICD-10-CM T46.6X2D",
  "ICD-10-CM T46.6X2S", "ICD-10-CM T46.7X2A", "ICD-10-CM T46.7X2D", "ICD-10-CM T46.7X2S", "ICD-10-CM T46.8X2A",
  "ICD-10-CM T46.8X2D", "ICD-10-CM T46.8X2S", "ICD-10-CM T46.902A", "ICD-10-CM T46.902D", "ICD-10-CM T46.902S",
  "ICD-10-CM T46.992A", "ICD-10-CM T46.992D", "ICD-10-CM T46.992S", "ICD-10-CM T47.0X2A", "ICD-10-CM T47.0X2D",
  "ICD-10-CM T47.0X2S", "ICD-10-CM T47.1X2A", "ICD-10-CM T47.1X2D", "ICD-10-CM T47.1X2S", "ICD-10-CM T47.2X2A",
  "ICD-10-CM T47.2X2D", "ICD-10-CM T47.2X2S", "ICD-10-CM T47.3X2A", "ICD-10-CM T47.3X2D", "ICD-10-CM T47.3X2S",
  "ICD-10-CM T47.4X2A", "ICD-10-CM T47.4X2D", "ICD-10-CM T47.4X2S", "ICD-10-CM T47.5X2A", "ICD-10-CM T47.5X2D",
  "ICD-10-CM T47.5X2S", "ICD-10-CM T47.6X2A", "ICD-10-CM T47.6X2D", "ICD-10-CM T47.6X2S", "ICD-10-CM T47.7X2A",
  "ICD-10-CM T47.7X2D", "ICD-10-CM T47.7X2S", "ICD-10-CM T47.8X2A", "ICD-10-CM T47.8X2D", "ICD-10-CM T47.8X2S",
  "ICD-10-CM T47.92XA", "ICD-10-CM T47.92XD", "ICD-10-CM T47.92XS", "ICD-10-CM T48.0X2A", "ICD-10-CM T48.0X2D",
  "ICD-10-CM T48.0X2S", "ICD-10-CM T48.1X2A", "ICD-10-CM T48.1X2D", "ICD-10-CM T48.1X2S", "ICD-10-CM T48.202A",
  "ICD-10-CM T48.202D", "ICD-10-CM T48.202S", "ICD-10-CM T48.292A", "ICD-10-CM T48.292D", "ICD-10-CM T48.292S",
  "ICD-10-CM T48.3X2A", "ICD-10-CM T48.3X2D", "ICD-10-CM T48.3X2S", "ICD-10-CM T48.4X2A", "ICD-10-CM T48.4X2D",
  "ICD-10-CM T48.4X2S", "ICD-10-CM T48.5X2A", "ICD-10-CM T48.5X2D", "ICD-10-CM T48.5X2S", "ICD-10-CM T48.6X2A",
  "ICD-10-CM T48.6X2D", "ICD-10-CM T48.6X2S", "ICD-10-CM T48.902A", "ICD-10-CM T48.902D", "ICD-10-CM T48.902S",
  "ICD-10-CM T48.992A", "ICD-10-CM T48.992D", "ICD-10-CM T48.992S", "ICD-10-CM T49.0X2A", "ICD-10-CM T49.0X2D",
  "ICD-10-CM T49.0X2S", "ICD-10-CM T49.1X2A", "ICD-10-CM T49.1X2D", "ICD-10-CM T49.1X2S", "ICD-10-CM T49.2X2A",
  "ICD-10-CM T49.2X2D", "ICD-10-CM T49.2X2S", "ICD-10-CM T49.3X2A", "ICD-10-CM T49.3X2D", "ICD-10-CM T49.3X2S",
  "ICD-10-CM T49.4X2A", "ICD-10-CM T49.4X2D", "ICD-10-CM T49.4X2S", "ICD-10-CM T49.5X2A", "ICD-10-CM T49.5X2D",
  "ICD-10-CM T49.5X2S", "ICD-10-CM T49.6X2A", "ICD-10-CM T49.6X2D", "ICD-10-CM T49.6X2S", "ICD-10-CM T49.7X2A",
  "ICD-10-CM T49.7X2D", "ICD-10-CM T49.7X2S", "ICD-10-CM T49.8X2A", "ICD-10-CM T49.8X2D", "ICD-10-CM T49.8X2S",
  "ICD-10-CM T49.92XA", "ICD-10-CM T49.92XD", "ICD-10-CM T49.92XS", "ICD-10-CM T50.0X2A", "ICD-10-CM T50.0X2D",
  "ICD-10-CM T50.0X2S", "ICD-10-CM T50.1X2A", "ICD-10-CM T50.1X2D", "ICD-10-CM T50.1X2S", "ICD-10-CM T50.2X2A",
  "ICD-10-CM T50.2X2D", "ICD-10-CM T50.2X2S", "ICD-10-CM T50.3X2A", "ICD-10-CM T50.3X2D", "ICD-10-CM T50.3X2S",
  "ICD-10-CM T50.4X2A", "ICD-10-CM T50.4X2D", "ICD-10-CM T50.4X2S", "ICD-10-CM T50.5X2A", "ICD-10-CM T50.5X2D",
  "ICD-10-CM T50.5X2S", "ICD-10-CM T50.6X2A", "ICD-10-CM T50.6X2D", "ICD-10-CM T50.6X2S", "ICD-10-CM T50.7X2A",
  "ICD-10-CM T50.7X2D", "ICD-10-CM T50.7X2S", "ICD-10-CM T50.8X2A", "ICD-10-CM T50.8X2D", "ICD-10-CM T50.8X2S",
  "ICD-10-CM T50.902A", "ICD-10-CM T50.902D", "ICD-10-CM T50.902S", "ICD-10-CM T50.912A", "ICD-10-CM T50.912D",
  "ICD-10-CM T50.912S", "ICD-10-CM T50.992A", "ICD-10-CM T50.992D", "ICD-10-CM T50.992S", "ICD-10-CM T50.A12A",
  "ICD-10-CM T50.A12D", "ICD-10-CM T50.A12S", "ICD-10-CM T50.A22A", "ICD-10-CM T50.A22D", "ICD-10-CM T50.A22S",
  "ICD-10-CM T50.A92A", "ICD-10-CM T50.A92D", "ICD-10-CM T50.A92S", "ICD-10-CM T50.B12A", "ICD-10-CM T50.B12D",
  "ICD-10-CM T50.B12S", "ICD-10-CM T50.B92A", "ICD-10-CM T50.B92D", "ICD-10-CM T50.B92S", "ICD-10-CM T50.Z12A",
  "ICD-10-CM T50.Z12D", "ICD-10-CM T50.Z12S", "ICD-10-CM T50.Z92A", "ICD-10-CM T50.Z92D", "ICD-10-CM T50.Z92S",
  "ICD-10-CM T51.0X2A", "ICD-10-CM T51.0X2D", "ICD-10-CM T51.0X2S", "ICD-10-CM T51.1X2A", "ICD-10-CM T51.1X2D",
  "ICD-10-CM T51.1X2S", "ICD-10-CM T51.2X2A", "ICD-10-CM T51.2X2D", "ICD-10-CM T51.2X2S", "ICD-10-CM T51.3X2A",
  "ICD-10-CM T51.3X2D", "ICD-10-CM T51.3X2S", "ICD-10-CM T51.8X2A", "ICD-10-CM T51.8X2D", "ICD-10-CM T51.8X2S",
  "ICD-10-CM T51.92XA", "ICD-10-CM T51.92XD", "ICD-10-CM T51.92XS", "ICD-10-CM T52.0X2A", "ICD-10-CM T52.0X2D",
  "ICD-10-CM T52.0X2S", "ICD-10-CM T52.1X2A", "ICD-10-CM T52.1X2D", "ICD-10-CM T52.1X2S", "ICD-10-CM T52.2X2A",
  "ICD-10-CM T52.2X2D", "ICD-10-CM T52.2X2S", "ICD-10-CM T52.3X2A", "ICD-10-CM T52.3X2D", "ICD-10-CM T52.3X2S",
  "ICD-10-CM T52.4X2A", "ICD-10-CM T52.4X2D", "ICD-10-CM T52.4X2S", "ICD-10-CM T52.8X2A", "ICD-10-CM T52.8X2D",
  "ICD-10-CM T52.8X2S", "ICD-10-CM T55.0X2A", "ICD-10-CM T55.0X2D", "ICD-10-CM T55.0X2S", "ICD-10-CM T55.1X2A",
  "ICD-10-CM T55.1X2D", "ICD-10-CM T55.1X2S", "ICD-10-CM T56.0X2A", "ICD-10-CM T56.0X2D", "ICD-10-CM T56.0X2S",
  "ICD-10-CM T56.1X2A", "ICD-10-CM T56.1X2D", "ICD-10-CM T56.1X2S", "ICD-10-CM T56.2X2A", "ICD-10-CM T56.2X2D",
  "ICD-10-CM T56.2X2S", "ICD-10-CM T56.3X2A", "ICD-10-CM T56.3X2D", "ICD-10-CM T56.3X2S", "ICD-10-CM T56.4X2A",
  "ICD-10-CM T56.4X2D", "ICD-10-CM T56.4X2S", "ICD-10-CM T56.5X2A", "ICD-10-CM T56.5X2D", "ICD-10-CM T56.5X2S",
  "ICD-10-CM T56.6X2A", "ICD-10-CM T56.6X2D", "ICD-10-CM T56.6X2S", "ICD-10-CM T56.7X2A", "ICD-10-CM T56.7X2D",
  "ICD-10-CM T56.7X2S", "ICD-10-CM T56.812A", "ICD-10-CM T56.812D", "ICD-10-CM T56.812S", "ICD-10-CM T56.822D",
  "ICD-10-CM T56.822S", "ICD-10-CM T56.823A", "ICD-10-CM T56.823D", "ICD-10-CM T56.823S", "ICD-10-CM T56.824A",
  "ICD-10-CM T56.824D", "ICD-10-CM T56.824S", "ICD-10-CM T56.892A", "ICD-10-CM T56.892D", "ICD-10-CM T56.892S",
  "ICD-10-CM T56.92XA", "ICD-10-CM T56.92XD", "ICD-10-CM T56.92XS", "ICD-10-CM T57.0X2A", "ICD-10-CM T57.0X2D",
  "ICD-10-CM T57.0X2S", "ICD-10-CM T57.1X2A", "ICD-10-CM T57.1X2D", "ICD-10-CM T57.1X2S", "ICD-10-CM T57.2X2A",
  "ICD-10-CM T57.2X2D", "ICD-10-CM T57.2X2S", "ICD-10-CM T57.3X2A", "ICD-10-CM T57.3X2D", "ICD-10-CM T57.3X2S",
  "ICD-10-CM T57.8X2A", "ICD-10-CM T57.8X2D", "ICD-10-CM T57.8X2S", "ICD-10-CM T57.92XA", "ICD-10-CM T57.92XD",
  "ICD-10-CM T57.92XS", "ICD-10-CM T58.02XA", "ICD-10-CM T58.02XD", "ICD-10-CM T58.02XS", "ICD-10-CM T58.12XA",
  "ICD-10-CM T58.12XD", "ICD-10-CM T58.12XS", "ICD-10-CM T58.2X2A", "ICD-10-CM T58.2X2D", "ICD-10-CM T58.2X2S",
  "ICD-10-CM T58.8X2A", "ICD-10-CM T58.8X2D", "ICD-10-CM T58.8X2S", "ICD-10-CM T58.92XA", "ICD-10-CM T58.92XD",
  "ICD-10-CM T58.92XS", "ICD-10-CM T59.0X2A", "ICD-10-CM T59.0X2D", "ICD-10-CM T59.0X2S", "ICD-10-CM T59.1X2A",
  "ICD-10-CM T59.1X2D", "ICD-10-CM T59.1X2S", "ICD-10-CM T59.2X2A", "ICD-10-CM T59.2X2D", "ICD-10-CM T59.2X2S",
  "ICD-10-CM T59.3X2A", "ICD-10-CM T59.3X2D", "ICD-10-CM T59.3X2S", "ICD-10-CM T59.4X2A", "ICD-10-CM T59.4X2D",
  "ICD-10-CM T59.4X2S", "ICD-10-CM T59.5X2A", "ICD-10-CM T59.5X2D", "ICD-10-CM T59.5X2S", "ICD-10-CM T60.0X2A",
  "ICD-10-CM T60.0X2D", "ICD-10-CM T60.0X2S", "ICD-10-CM T60.1X2A", "ICD-10-CM T60.1X2D", "ICD-10-CM T60.1X2S",
  "ICD-10-CM T60.2X2A", "ICD-10-CM T60.2X2D", "ICD-10-CM T60.2X2S", "ICD-10-CM T60.3X2A", "ICD-10-CM T60.3X2D",
  "ICD-10-CM T60.3X2S", "ICD-10-CM T60.4X2A", "ICD-10-CM T60.4X2D", "ICD-10-CM T60.4X2S", "ICD-10-CM T60.8X2A",
  "ICD-10-CM T60.8X2D", "ICD-10-CM T60.8X2S", "ICD-10-CM T60.92XA", "ICD-10-CM T60.92XD", "ICD-10-CM T60.92XS",
  "ICD-10-CM T61.02XA", "ICD-10-CM T61.02XD", "ICD-10-CM T61.02XS", "ICD-10-CM T61.12XA", "ICD-10-CM T61.12XD",
  "ICD-10-CM T61.12XS", "ICD-10-CM T61.772A", "ICD-10-CM T61.772D", "ICD-10-CM T61.772S", "ICD-10-CM T61.782A",
  "ICD-10-CM T61.782D", "ICD-10-CM T61.782S", "ICD-10-CM T61.8X2A", "ICD-10-CM T61.8X2D", "ICD-10-CM T61.8X2S",
  "ICD-10-CM T61.92XA", "ICD-10-CM T61.92XD", "ICD-10-CM T61.92XS", "ICD-10-CM T62.0X2A", "ICD-10-CM T62.0X2D",
  "ICD-10-CM T62.0X2S", "ICD-10-CM T62.1X2A", "ICD-10-CM T62.1X2D", "ICD-10-CM T62.1X2S", "ICD-10-CM T62.2X2A",
  "ICD-10-CM T62.2X2D", "ICD-10-CM T62.2X2S", "ICD-10-CM T62.8X2A", "ICD-10-CM T62.8X2D", "ICD-10-CM T62.8X2S",
  "ICD-10-CM T62.92XA", "ICD-10-CM T62.92XD", "ICD-10-CM T62.92XS", "ICD-10-CM T63.002A", "ICD-10-CM T63.002D",
  "ICD-10-CM T63.002S", "ICD-10-CM T63.012A", "ICD-10-CM T63.012D", "ICD-10-CM T63.012S", "ICD-10-CM T63.022A",
  "ICD-10-CM T63.022D", "ICD-10-CM T63.022S", "ICD-10-CM T63.032A", "ICD-10-CM T63.032D", "ICD-10-CM T63.032S",
  "ICD-10-CM T63.042A", "ICD-10-CM T63.042D", "ICD-10-CM T63.042S", "ICD-10-CM T63.062A", "ICD-10-CM T63.062D",
  "ICD-10-CM T63.062S", "ICD-10-CM T63.072A", "ICD-10-CM T63.072D", "ICD-10-CM T63.072S", "ICD-10-CM T63.082A",
  "ICD-10-CM T63.082D", "ICD-10-CM T63.082S", "ICD-10-CM T63.092A", "ICD-10-CM T63.092D", "ICD-10-CM T63.092S",
  "ICD-10-CM T63.112A", "ICD-10-CM T63.112D", "ICD-10-CM T63.112S", "ICD-10-CM T63.122A", "ICD-10-CM T63.122D",
  "ICD-10-CM T63.122S", "ICD-10-CM T63.192A", "ICD-10-CM T63.192D", "ICD-10-CM T63.192S", "ICD-10-CM T63.2X2A",
  "ICD-10-CM T63.2X2D", "ICD-10-CM T63.2X2S", "ICD-10-CM T63.302A", "ICD-10-CM T63.302D", "ICD-10-CM T63.302S",
  "ICD-10-CM T63.312A", "ICD-10-CM T63.312D", "ICD-10-CM T63.312S", "ICD-10-CM T63.322A", "ICD-10-CM T63.322D",
  "ICD-10-CM T63.322S", "ICD-10-CM T63.332A", "ICD-10-CM T63.332D", "ICD-10-CM T63.332S", "ICD-10-CM T63.392A",
  "ICD-10-CM T63.392D", "ICD-10-CM T63.392S", "ICD-10-CM T63.412A", "ICD-10-CM T63.412D", "ICD-10-CM T63.412S",
  "ICD-10-CM T63.422A", "ICD-10-CM T63.422D", "ICD-10-CM T63.422S", "ICD-10-CM T63.432A", "ICD-10-CM T63.432D",
  "ICD-10-CM T63.432S", "ICD-10-CM T63.442A", "ICD-10-CM T63.442D", "ICD-10-CM T63.442S", "ICD-10-CM T63.452A",
  "ICD-10-CM T63.452D", "ICD-10-CM T63.452S", "ICD-10-CM T63.462A", "ICD-10-CM T63.462D", "ICD-10-CM T63.462S",
  "ICD-10-CM T63.482A", "ICD-10-CM T63.482D", "ICD-10-CM T63.482S", "ICD-10-CM T63.512A", "ICD-10-CM T63.512D",
  "ICD-10-CM T63.512S", "ICD-10-CM T63.592A", "ICD-10-CM T63.592D", "ICD-10-CM T63.592S", "ICD-10-CM T63.612A",
  "ICD-10-CM T63.612D", "ICD-10-CM T63.612S", "ICD-10-CM T63.622A", "ICD-10-CM T63.622D", "ICD-10-CM T63.622S",
  "ICD-10-CM T63.632A", "ICD-10-CM T63.632D", "ICD-10-CM T63.632S", "ICD-10-CM T63.692A", "ICD-10-CM T63.692D",
  "ICD-10-CM T63.692S", "ICD-10-CM T63.712A", "ICD-10-CM T63.712D", "ICD-10-CM T63.712S", "ICD-10-CM T63.792A",
  "ICD-10-CM T63.792D", "ICD-10-CM T63.792S", "ICD-10-CM T63.812A", "ICD-10-CM T63.812D", "ICD-10-CM T63.812S",
  "ICD-10-CM T63.822A", "ICD-10-CM T63.822D", "ICD-10-CM T63.822S", "ICD-10-CM T63.832A", "ICD-10-CM T63.832D",
  "ICD-10-CM T63.832S", "ICD-10-CM T63.892A", "ICD-10-CM T63.892D", "ICD-10-CM T63.892S", "ICD-10-CM T63.92XA",
  "ICD-10-CM T63.92XD", "ICD-10-CM T63.92XS", "ICD-10-CM T64.02XA", "ICD-10-CM T64.02XD", "ICD-10-CM T64.02XS",
  "ICD-10-CM T64.82XA", "ICD-10-CM T64.82XD", "ICD-10-CM T64.82XS", "ICD-10-CM T65.0X2A", "ICD-10-CM T65.0X2D",
  "ICD-10-CM T65.0X2S", "ICD-10-CM T65.1X2A", "ICD-10-CM T65.1X2D", "ICD-10-CM T65.1X2S", "ICD-10-CM T65.212A",
  "ICD-10-CM T65.212D", "ICD-10-CM T65.212S", "ICD-10-CM T65.222A", "ICD-10-CM T65.222D", "ICD-10-CM T65.222S",
  "ICD-10-CM T65.292A", "ICD-10-CM T65.292D", "ICD-10-CM T65.292S", "ICD-10-CM T65.3X2A", "ICD-10-CM T65.3X2D",
  "ICD-10-CM T65.3X2S", "ICD-10-CM T65.4X2A", "ICD-10-CM T65.4X2D", "ICD-10-CM T65.4X2S", "ICD-10-CM T65.5X2A",
  "ICD-10-CM T65.5X2D", "ICD-10-CM T65.5X2S", "ICD-10-CM T65.6X2A", "ICD-10-CM T65.6X2D", "ICD-10-CM T65.6X2S",
  "ICD-10-CM T65.812A", "ICD-10-CM T65.812D", "ICD-10-CM T65.812S", "ICD-10-CM T65.822A", "ICD-10-CM T65.822D",
  "ICD-10-CM T65.822S", "ICD-10-CM T65.832A", "ICD-10-CM T65.832D", "ICD-10-CM T65.832S", "ICD-10-CM T65.892A",
  "ICD-10-CM T65.892D", "ICD-10-CM T65.892S", "ICD-10-CM T65.92XA", "ICD-10-CM T65.92XD", "ICD-10-CM T65.92XS",
  "ICD-10-CM X71.0XXA", "ICD-10-CM X71.0XXD", "ICD-10-CM X71.0XXS", "ICD-10-CM X71.1XXA", "ICD-10-CM X71.1XXD",
  "ICD-10-CM X71.1XXS", "ICD-10-CM X71.2XXA", "ICD-10-CM X71.2XXD", "ICD-10-CM X71.2XXS", "ICD-10-CM X71.3XXA",
  "ICD-10-CM X71.3XXD", "ICD-10-CM X71.3XXS", "ICD-10-CM X71.8XXA", "ICD-10-CM X71.8XXD", "ICD-10-CM X71.8XXS",
  "ICD-10-CM X71.9XXA", "ICD-10-CM X71.9XXD", "ICD-10-CM X71.9XXS", "ICD-10-CM X72.XXXA", "ICD-10-CM X72.XXXD",
  "ICD-10-CM X72.XXXS", "ICD-10-CM X73.0XXA", "ICD-10-CM X73.0XXD", "ICD-10-CM X73.0XXS", "ICD-10-CM X73.1XXA",
  "ICD-10-CM X73.1XXD", "ICD-10-CM X73.1XXS", "ICD-10-CM X73.2XXA", "ICD-10-CM X73.2XXD", "ICD-10-CM X73.2XXS",
  "ICD-10-CM X73.8XXA", "ICD-10-CM X73.8XXD", "ICD-10-CM X73.8XXS", "ICD-10-CM X73.9XXA", "ICD-10-CM X73.9XXD",
  "ICD-10-CM X73.9XXS", "ICD-10-CM X74.01XA", "ICD-10-CM X74.01XD", "ICD-10-CM X74.01XS", "ICD-10-CM X74.02XA",
  "ICD-10-CM X74.02XD", "ICD-10-CM X74.02XS", "ICD-10-CM X74.09XA", "ICD-10-CM X74.09XD", "ICD-10-CM X74.09XS",
  "ICD-10-CM X74.8XXA", "ICD-10-CM X74.8XXD", "ICD-10-CM X74.8XXS", "ICD-10-CM X74.9XXA", "ICD-10-CM X74.9XXD",
  "ICD-10-CM X74.9XXS", "ICD-10-CM X75.XXXA", "ICD-10-CM X75.XXXD", "ICD-10-CM X75.XXXS", "ICD-10-CM X76.XXXA",
  "ICD-10-CM X76.XXXD", "ICD-10-CM X76.XXXS", "ICD-10-CM X77.0XXA", "ICD-10-CM X77.0XXD", "ICD-10-CM X77.0XXS",
  "ICD-10-CM X77.1XXA", "ICD-10-CM X77.1XXD", "ICD-10-CM X77.1XXS", "ICD-10-CM X77.2XXA", "ICD-10-CM X77.2XXD",
  "ICD-10-CM X77.2XXS", "ICD-10-CM X77.3XXA", "ICD-10-CM X77.3XXD", "ICD-10-CM X77.3XXS", "ICD-10-CM X77.8XXA",
  "ICD-10-CM X77.8XXD", "ICD-10-CM X77.8XXS", "ICD-10-CM X77.9XXA", "ICD-10-CM X77.9XXD", "ICD-10-CM X77.9XXS",
  "ICD-10-CM X78.0XXA", "ICD-10-CM X78.0XXD", "ICD-10-CM X78.0XXS", "ICD-10-CM X78.1XXA", "ICD-10-CM X78.1XXD",
  "ICD-10-CM X78.1XXS", "ICD-10-CM X78.2XXA", "ICD-10-CM X78.2XXD", "ICD-10-CM X78.2XXS", "ICD-10-CM X78.8XXA",
  "ICD-10-CM X78.8XXD", "ICD-10-CM X78.8XXS", "ICD-10-CM X78.9XXA", "ICD-10-CM X78.9XXD", "ICD-10-CM X78.9XXS",
  "ICD-10-CM X79.XXXA", "ICD-10-CM X79.XXXD", "ICD-10-CM X79.XXXS", "ICD-10-CM X80.XXXA", "ICD-10-CM X80.XXXD",
  "ICD-10-CM X80.XXXS", "ICD-10-CM X81.0XXA", "ICD-10-CM X81.0XXD", "ICD-10-CM X81.0XXS", "ICD-10-CM X81.1XXA",
  "ICD-10-CM X81.1XXD", "ICD-10-CM X81.1XXS", "ICD-10-CM X81.8XXA", "ICD-10-CM X81.8XXD", "ICD-10-CM X81.8XXS",
  "ICD-10-CM X82.0XXA", "ICD-10-CM X82.0XXD", "ICD-10-CM X82.0XXS", "ICD-10-CM X82.1XXA", "ICD-10-CM X82.1XXD",
  "ICD-10-CM X82.1XXS", "ICD-10-CM X82.2XXA", "ICD-10-CM X82.2XXD", "ICD-10-CM X82.2XXS", "ICD-10-CM X82.8XXA",
  "ICD-10-CM X82.8XXD", "ICD-10-CM X82.8XXS", "ICD-10-CM X83.0XXA", "ICD-10-CM X83.0XXD", "ICD-10-CM X83.0XXS",
  "ICD-10-CM X83.1XXA", "ICD-10-CM X83.1XXD", "ICD-10-CM X83.1XXS", "ICD-10-CM X83.2XXA", "ICD-10-CM X83.2XXD",
  "ICD-10-CM X83.2XXS", "ICD-10-CM X83.8XXA", "ICD-10-CM X83.8XXD", "ICD-10-CM X83.8XXS", "ICD-10-CM Z55.4",
  "ICD-10-CM Z56.3", "ICD-10-CM Z56.4", "ICD-10-CM Z56.81", "ICD-10-CM Z59.2", "ICD-10-CM Z60.0",
  "ICD-10-CM Z60.3", "ICD-10-CM Z60.4", "ICD-10-CM Z60.5", "ICD-10-CM Z62.0", "ICD-10-CM Z62.1",
  "ICD-10-CM Z62.22", "ICD-10-CM Z62.29", "ICD-10-CM Z62.3", "ICD-10-CM Z62.6", "ICD-10-CM Z62.810",
  "ICD-10-CM Z62.811", "ICD-10-CM Z62.812", "ICD-10-CM Z62.813", "ICD-10-CM Z62.819", "ICD-10-CM Z62.820",
  "ICD-10-CM Z62.821", "ICD-10-CM Z62.822", "ICD-10-CM Z62.823", "ICD-10-CM Z62.831", "ICD-10-CM Z62.832",
  "ICD-10-CM Z62.833", "ICD-10-CM Z62.890", "ICD-10-CM Z62.891", "ICD-10-CM Z62.892", "ICD-10-CM Z62.898",
  "ICD-10-CM Z62.9", "ICD-10-CM Z63.0", "ICD-10-CM Z63.1", "ICD-10-CM Z63.4", "ICD-10-CM Z63.5",
  "ICD-10-CM Z63.71", "ICD-10-CM Z63.72", "ICD-10-CM Z63.79", "ICD-10-CM Z63.8", "ICD-10-CM Z64.4",
  "ICD-10-CM Z65.8", "ICD-10-CM Z69.010", "ICD-10-CM Z69.011", "ICD-10-CM Z69.020", "ICD-10-CM Z69.021",
  "ICD-10-CM Z69.11", "ICD-10-CM Z69.12", "ICD-10-CM Z69.81", "ICD-10-CM Z69.82", "ICD-10-CM Z70.0",
  "ICD-10-CM Z70.1", "ICD-10-CM Z70.2", "ICD-10-CM Z70.3", "ICD-10-CM Z70.8", "ICD-10-CM Z70.9",
  "ICD-10-CM Z71.41", "ICD-10-CM Z71.42", "ICD-10-CM Z71.51", "ICD-10-CM Z71.52", "ICD-10-CM Z71.89",
  "ICD-10-CM Z72.51", "ICD-10-CM Z72.52", "ICD-10-CM Z72.53", "ICD-10-CM Z72.6", "ICD-10-CM Z72.810",
  "ICD-10-CM Z72.811", "ICD-10-CM Z72.820", "ICD-10-CM Z72.89", "ICD-10-CM Z73.0", "ICD-10-CM Z73.1",
  "ICD-10-CM Z73.3", "ICD-10-CM Z73.4", "ICD-10-CM Z73.5", "ICD-10-CM Z73.810", "ICD-10-CM Z73.811",
  "ICD-10-CM Z73.812", "ICD-10-CM Z73.819", "ICD-10-CM Z73.89", "ICD-10-CM Z86.51", "ICD-10-CM Z86.59",
  "ICD-10-CM Z87.820", "ICD-10-CM Z91.410", "ICD-10-CM Z91.411", "ICD-10-CM Z91.412", "ICD-10-CM Z91.419",
  "ICD-10-CM Z91.42", "ICD-10-CM Z91.49", "ICD-10-CM Z91.51", "ICD-10-CM Z91.52"
}

parameter "Measurement Period" Interval<DateTime>

context Patient

// ---- OP-18a: all discharged emergency department patients ----

define "Initial Population":
  [Encounter] EDEncounter
    where EDEncounter.status = 'finished'
      and "Has ED Visit Code"(EDEncounter)
      and not "Is Inpatient"(EDEncounter)
      and "Arrival Time"(EDEncounter) during day of "Measurement Period"

define "Measure Population":
  "Initial Population"

define "Measure Population Exclusions":
  "Measure Population" EDEncounter
    where "Is Excluded"(EDEncounter)

// ---- OP-18b, the reporting measure: neither a mental disorder nor a transfer ----

define "Reporting Measure Population":
  "Initial Population" EDEncounter
    where not "Has Mental Disorder Principal Diagnosis"(EDEncounter)
      and not "Is Transfer"(EDEncounter)

define "Reporting Measure Population Exclusions":
  "Reporting Measure Population" EDEncounter
    where "Is Excluded"(EDEncounter)

// ---- OP-18c: patients whose principal diagnosis is a mental disorder ----

define "Mental Health Measure Population":
  "Initial Population" EDEncounter
    where "Has Mental Disorder Principal Diagnosis"(EDEncounter)

define "Mental Health Measure Population Exclusions":
  "Mental Health Measure Population" EDEncounter
    where "Is Excluded"(EDEncounter)

// ---- OP-18d: patients transferred to a general acute or federal hospital ----

define "Transfer Measure Population":
  "Initial Population" EDEncounter
    where "Is Transfer"(EDEncounter)

define "Transfer Measure Population Exclusions":
  "Transfer Measure Population" EDEncounter
    where "Is Excluded"(EDEncounter)

define function "Is Excluded"(EDEncounter Encounter):
  not "Is Discharged To Known Setting"(EDEncounter)
    or not "Has Usable Times"(EDEncounter)

// ---- The value reported for each encounter, in minutes ----

define function "Minutes From Arrival To Departure"(EDEncounter Encounter):
  // Counting minute boundaries drops the seconds from both times.
  difference in minutes between "Arrival Time"(EDEncounter) and "ED Departure Time"(EDEncounter)

// Not a population. Shows the values behind OP-18a for this patient.
define "Minutes For Each Counted Encounter":
  ( "Measure Population" except "Measure Population Exclusions" ) EDEncounter
    return all "Minutes From Arrival To Departure"(EDEncounter)

// ---- Which encounters ----

define "ED Visit Codes":
  { "CPT 99281", "CPT 99282", "CPT 99283", "CPT 99284", "CPT 99285", "CPT 99291" }

define function "Has ED Visit Code"(EDEncounter Encounter):
  exists (
    EDEncounter.type EncounterType
      where exists ( "ED Visit Codes" VisitCode where EncounterType ~ VisitCode )
  )

define function "Is Inpatient"(EDEncounter Encounter):
  Coalesce(
    EDEncounter.class ~ "Inpatient encounter"
      or EDEncounter.class ~ "Inpatient acute"
      or EDEncounter.class ~ "Inpatient non-acute",
    false
  )

// ---- Times ----

// The start and end are read with .low and .high, which are null when nothing was recorded.
// "end of" a period with no recorded end is the largest possible date, not null.

define function "ED Location Periods"(EDEncounter Encounter):
  EDEncounter.location EDLocation
    where EDLocation.location.getLocation().type in "Emergency Department Location"
      and ( EDLocation.status is null or EDLocation.status in { 'active', 'completed' } )
      and EDLocation.period is not null
    return EDLocation.period

// The earlier of the start of the encounter and the first arrival in an emergency department location.
define function "Arrival Time"(EDEncounter Encounter):
  Min(
    { EDEncounter.period.low }
      union ( ( "ED Location Periods"(EDEncounter) ) LocationPeriod
          where LocationPeriod.low is not null
          return LocationPeriod.low )
  )

// The latest recorded end of a stay in an emergency department location.
define function "End Of Last ED Location"(EDEncounter Encounter):
  Max(
    ( "ED Location Periods"(EDEncounter) ) LocationPeriod
      where LocationPeriod.high is not null
      return LocationPeriod.high
  )

// True when the emergency department location that started last has no recorded end. The end of
// an earlier location is then only a move within the department, not a departure.
define function "Last ED Location Is Open"(EDEncounter Encounter):
  exists (
    ( "ED Location Periods"(EDEncounter) ) OpenPeriod
      where OpenPeriod.low is not null
        and OpenPeriod.high is null
        and not exists (
          ( "ED Location Periods"(EDEncounter) ) ClosedPeriod
            where ClosedPeriod.high is not null
              and Coalesce(ClosedPeriod.low, ClosedPeriod.high) after OpenPeriod.low
        )
  )

define function "Recorded Departure Time"(EDEncounter Encounter):
  if "Last ED Location Is Open"(EDEncounter) then EDEncounter.period.high
    else Coalesce("End Of Last ED Location"(EDEncounter), EDEncounter.period.high)

define "Observation Orders":
  [ServiceRequest: "Observation Services"] ObservationOrder
    where ObservationOrder.status in { 'active', 'completed' }
      and ObservationOrder.intent = 'order'

define function "First Observation Order Time"(EDEncounter Encounter):
  Min(
    "Observation Orders" ObservationOrder
      where ObservationOrder.authoredOn during EDEncounter.period
      return ObservationOrder.authoredOn
  )

// A patient placed in observation leaves emergency care when observation is ordered,
// unless the record shows an earlier departure.
define function "ED Departure Time"(EDEncounter Encounter):
  Min({ "Recorded Departure Time"(EDEncounter), "First Observation Order Time"(EDEncounter) })

define function "Has Usable Times"(EDEncounter Encounter):
  Coalesce("Minutes From Arrival To Departure"(EDEncounter) >= 0, false)

// ---- Principal diagnosis ----

define "Submitted Claims":
  [Claim] VisitClaim
    where VisitClaim.status = 'active'
      and VisitClaim.use = 'claim'
    return all VisitClaim

// QI-Core 6 records the principal diagnosis on the claim, on an item that names the encounter.
define function "Has Mental Disorder Principal Diagnosis"(EDEncounter Encounter):
  exists (
    "Submitted Claims" VisitClaim
      where exists (
        VisitClaim.diagnosis ClaimDiagnosis
          where ClaimDiagnosis.type.includesCode("Principal diagnosis")
            and exists (
              VisitClaim.item ClaimItem
                where ClaimItem.encounter.references(EDEncounter)
                  and ClaimDiagnosis.sequence in ClaimItem.diagnosisSequence
            )
            and (
              Coalesce(ClaimDiagnosis.diagnosis as Concept ~ "OP Table 7.01", false)
                or Coalesce((ClaimDiagnosis.diagnosis as Reference).getCondition().code ~ "OP Table 7.01", false)
            )
      )
  )

// ---- Discharge setting ----

define "Transfer Settings":
  { "General hospital", "General hospital, readmission planned",
    "Federal health care facility", "Federal health care facility, readmission planned" }

define "Other Known Settings":
  { "Home", "Home, readmission planned",
    "Home health care", "Home health care, readmission planned",
    "Court or law enforcement", "Court or law enforcement, readmission planned",
    "Hospice at home", "Hospice in a facility",
    "Critical access hospital", "Critical access hospital, readmission planned",
    "Cancer or children's hospital", "Cancer or children's hospital, readmission planned",
    "Skilled nursing facility", "Skilled nursing facility, readmission planned",
    "Intermediate or custodial care facility", "Intermediate or custodial care facility, readmission planned",
    "Swing bed", "Swing bed, readmission planned",
    "Inpatient rehabilitation facility", "Inpatient rehabilitation facility, readmission planned",
    "Long-term care hospital", "Long-term care hospital, readmission planned",
    "Medicaid nursing facility", "Medicaid nursing facility, readmission planned",
    "Psychiatric hospital or unit", "Psychiatric hospital or unit, readmission planned",
    "Disaster alternative care site",
    "Other health care institution", "Other health care institution, readmission planned" }

define function "Is Transfer"(EDEncounter Encounter):
  exists (
    "Transfer Settings" Setting
      where EDEncounter.hospitalization.dischargeDisposition ~ Setting
  )

// Death, leaving against medical advice, and a missing or any other code are not known settings.
define function "Is Discharged To Known Setting"(EDEncounter Encounter):
  "Is Transfer"(EDEncounter)
    or exists (
      "Other Known Settings" Setting
        where EDEncounter.hospitalization.dischargeDisposition ~ Setting
    )
