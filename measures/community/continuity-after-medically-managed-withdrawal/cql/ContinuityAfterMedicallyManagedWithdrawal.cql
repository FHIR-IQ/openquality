library ContinuityAfterMedicallyManagedWithdrawal version '0.1.0'

// The measure is calculated from claims, read here as ExplanationOfBenefit in the shape of the
// CARIN Blue Button profiles. QI-Core has no profile for that type.
using FHIR version '4.0.1'

include FHIRHelpers version '4.4.000' called FHIRHelpers

codesystem "ICD10CM": 'http://hl7.org/fhir/sid/icd-10-cm'
codesystem "ICD10PCS": 'http://www.cms.gov/Medicare/Coding/ICD10'
codesystem "CPT": 'http://www.ama-assn.org/go/cpt'
codesystem "HCPCS": 'http://www.cms.gov/Medicare/Coding/HCPCSReleaseCodeSets'
codesystem "NDC": 'http://hl7.org/fhir/sid/ndc'
codesystem "NUBCRevenueCodes": 'https://www.nubc.org/CodeSystem/RevenueCodes'
codesystem "DiagnosisType": 'http://terminology.hl7.org/CodeSystem/ex-diagnosistype'
codesystem "C4BBInstitutionalClaimSubType": 'http://hl7.org/fhir/us/carin-bb/CodeSystem/C4BBInstitutionalClaimSubType'

// The code lists come first, as CQL requires. The logic starts at "context Patient", near the end.
// Tab numbers are those of the steward's data dictionary.

code "Principal diagnosis": 'principal' from "DiagnosisType"
concept "Principal": { "Principal diagnosis" }
code "Inpatient claim": 'inpatient' from "C4BBInstitutionalClaimSubType"
concept "Inpatient": { "Inpatient claim" }

// Withdrawal management in a hospital or a residential program (tab 1).
code "HZ2ZZZZ Detoxification Services for Substance Abuse Treatment": 'HZ2ZZZZ' from "ICD10PCS"
code "H0008 Alcohol and/or drug services": 'H0008' from "HCPCS"
code "H0009 Alcohol and/or drug services": 'H0009' from "HCPCS"
code "H0010 Alcohol and/or drug services": 'H0010' from "HCPCS"
code "H0011 Alcohol and/or drug services": 'H0011' from "HCPCS"
concept "Withdrawal management during a stay": {
  "HZ2ZZZZ Detoxification Services for Substance Abuse Treatment",
  "H0008 Alcohol and/or drug services",
  "H0009 Alcohol and/or drug services",
  "H0010 Alcohol and/or drug services",
  "H0011 Alcohol and/or drug services"
}

// Withdrawal management without a stay (tab 1).
code "H0012 Alcohol and/or drug services": 'H0012' from "HCPCS"
code "H0013 Alcohol and/or drug services": 'H0013' from "HCPCS"
code "H0014 Alcohol and/or drug services": 'H0014' from "HCPCS"
code "S9475 Ambulatory setting substance": 'S9475' from "HCPCS"
concept "Outpatient or ambulatory withdrawal management": {
  "H0012 Alcohol and/or drug services",
  "H0013 Alcohol and/or drug services",
  "H0014 Alcohol and/or drug services",
  "S9475 Ambulatory setting substance"
}

// Rooms for withdrawal management (tab 2).
code "Revenue code 0116": '0116' from "NUBCRevenueCodes"
code "Revenue code 0126": '0126' from "NUBCRevenueCodes"
code "Revenue code 0136": '0136' from "NUBCRevenueCodes"
code "Revenue code 0146": '0146' from "NUBCRevenueCodes"
code "Revenue code 0156": '0156' from "NUBCRevenueCodes"
concept "Withdrawal management room": {
  "Revenue code 0116",
  "Revenue code 0126",
  "Revenue code 0136",
  "Revenue code 0146",
  "Revenue code 0156"
}

// Services that show treatment (tabs 4 and 5).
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
code "CPT 90870": '90870' from "CPT"
code "CPT 90875": '90875' from "CPT"
code "CPT 90876": '90876' from "CPT"
code "CPT 90880": '90880' from "CPT"
code "G0137 Inten outpt svs,min 9 pr 7 d": 'G0137' from "HCPCS"
code "G0466 Fqhc visit new patient": 'G0466' from "HCPCS"
code "G0467 Fqhc visit, estab pt": 'G0467' from "HCPCS"
code "G0468 Fqhc visit, ippe or awv": 'G0468' from "HCPCS"
code "G0470 Fqhc visit, mh estab pt": 'G0470' from "HCPCS"
code "G0533 Buprenorphone inj weekly": 'G0533' from "HCPCS"
code "G2067 Med assist tx meth wk": 'G2067' from "HCPCS"
code "G2068 Med assist tx bupre oral": 'G2068' from "HCPCS"
code "G2069 Med assist tx inject": 'G2069' from "HCPCS"
code "G2070 Med assist tx implant": 'G2070' from "HCPCS"
code "G2072 Med tx insert/remove imp": 'G2072' from "HCPCS"
code "G2073 Med tx naltrexone": 'G2073' from "HCPCS"
code "G2074 Med assist tx no drug": 'G2074' from "HCPCS"
code "G2075 Med tx meds nos": 'G2075' from "HCPCS"
code "G2078 Take-home meth": 'G2078' from "HCPCS"
code "G2079 Take-hom buprenorphine": 'G2079' from "HCPCS"
code "G2080 Add 30 mins counsel": 'G2080' from "HCPCS"
code "G2086 Off base opioid tx 70min": 'G2086' from "HCPCS"
code "G2087 Off base opioid tx, 60 m": 'G2087' from "HCPCS"
code "G2088 Off base opioid tx, add30": 'G2088' from "HCPCS"
code "H0004 Alcohol and/or drug services": 'H0004' from "HCPCS"
code "H0005 Alcohol and/or drug services": 'H0005' from "HCPCS"
code "H0006 Alcohol and/or drug services": 'H0006' from "HCPCS"
code "H0007 Alcohol and/or drug services": 'H0007' from "HCPCS"
code "H0015 Alcohol and/or drug services": 'H0015' from "HCPCS"
code "H0016 Alcohol and/or drug services": 'H0016' from "HCPCS"
code "H0017 Alcohol and/or drug services": 'H0017' from "HCPCS"
code "H0018 Alcohol and/or drug services": 'H0018' from "HCPCS"
code "H0019 Alcohol and/or drug services": 'H0019' from "HCPCS"
code "H0020 Alcohol and/or drug services": 'H0020' from "HCPCS"
code "H0022 Alcohol and/or drug interven": 'H0022' from "HCPCS"
code "H0033 Oral med adm direct observe": 'H0033' from "HCPCS"
code "H0034 Med trng & support per 15min": 'H0034' from "HCPCS"
code "H0035 Mh partial hosp tx under 24h": 'H0035' from "HCPCS"
code "H0036 Comm psy face-face per 15min": 'H0036' from "HCPCS"
code "H0037 Comm psy sup tx pgm per diem": 'H0037' from "HCPCS"
code "H0038 Self-help/peer svc per 15min": 'H0038' from "HCPCS"
code "H0039 Asser com tx face-face/15min": 'H0039' from "HCPCS"
code "H0040 Assert comm tx pgm per diem": 'H0040' from "HCPCS"
code "H0047 Alcohol/drug abuse svc nos": 'H0047' from "HCPCS"
code "H2001 Rehabilitation program 1/2 d": 'H2001' from "HCPCS"
code "H2010 Comprehensive med svc 15 min": 'H2010' from "HCPCS"
code "H2011 Crisis interven svc, 15 min": 'H2011' from "HCPCS"
code "H2012 Behav hlth day treat, per hr": 'H2012' from "HCPCS"
code "H2013 Psych hlth fac svc, per diem": 'H2013' from "HCPCS"
code "H2014 Skills train and dev, 15 min": 'H2014' from "HCPCS"
code "H2017 Psysoc rehab svc, per 15 min": 'H2017' from "HCPCS"
code "H2018 Psysoc rehab svc, per diem": 'H2018' from "HCPCS"
code "H2019 Ther behav svc, per 15 min": 'H2019' from "HCPCS"
code "H2020 Ther behav svc, per diem": 'H2020' from "HCPCS"
code "H2027 Psychoed svc, per 15 min": 'H2027' from "HCPCS"
code "H2034 A/d halfway house, per diem": 'H2034' from "HCPCS"
code "H2035 A/d tx program, per hour": 'H2035' from "HCPCS"
code "H2036 A/d tx program, per diem": 'H2036' from "HCPCS"
code "H2038 Skill train and dev/diem": 'H2038' from "HCPCS"
code "J0570 Buprenorphine implant 74.2mg": 'J0570' from "HCPCS"
code "J0571 Buprenorphine oral 1mg": 'J0571' from "HCPCS"
code "J0572 Bupren/nal up to 3mg bupreno": 'J0572' from "HCPCS"
code "J0573 Bupren/nal 3.1 to 6mg bupren": 'J0573' from "HCPCS"
code "J0574 Bupren/nal 6.1 to 10mg bupre": 'J0574' from "HCPCS"
code "J0575 Bupren/nal over 10mg bupreno": 'J0575' from "HCPCS"
code "J0576 Inj buprenorph (brixadi) 1mg": 'J0576' from "HCPCS"
code "J0577 Inj, brixadi, 7 days or less": 'J0577' from "HCPCS"
code "J0578 Inj brixadi, more than 7 day": 'J0578' from "HCPCS"
code "J0592 Buprenorphine hydrochloride": 'J0592' from "HCPCS"
code "J2315 Naltrexone, depot form": 'J2315' from "HCPCS"
code "Q9991 Buprenorph xr 100 mg or less": 'Q9991' from "HCPCS"
code "Q9992 Buprenorphine xr over 100 mg": 'Q9992' from "HCPCS"
code "S0109 Methadone oral 5mg": 'S0109' from "HCPCS"
code "S9480 Intensive outpatient psychia": 'S9480' from "HCPCS"
code "S9482 Family stabilization 15 min": 'S9482' from "HCPCS"
code "S9484 Crisis intervention per hour": 'S9484' from "HCPCS"
code "S9485 Crisis intervention mental h": 'S9485' from "HCPCS"
code "T1006 Family/couple counseling": 'T1006' from "HCPCS"
code "T1007 Treatment plan development": 'T1007' from "HCPCS"
code "T1012 Alcohol/substance abuse skil": 'T1012' from "HCPCS"
code "T1016 Case management": 'T1016' from "HCPCS"
code "T1017 Targeted case management": 'T1017' from "HCPCS"
code "T1040 Comm bh clinic svc per diem": 'T1040' from "HCPCS"
code "T1041 Comm bh clinic svc per month": 'T1041' from "HCPCS"
code "HZ30ZZZ Individual Counseling for Substance Abuse Treatment, Cognitive": 'HZ30ZZZ' from "ICD10PCS"
code "HZ31ZZZ Individual Counseling for Substance Abuse Treatment, Behavioral": 'HZ31ZZZ' from "ICD10PCS"
code "HZ32ZZZ Individual Counseling for Substance Abuse Treatment, Cognitive-Behavioral": 'HZ32ZZZ' from "ICD10PCS"
code "HZ33ZZZ Individual Counseling for Substance Abuse Treatment, 12-Step": 'HZ33ZZZ' from "ICD10PCS"
code "HZ34ZZZ Individual Counseling for Substance Abuse Treatment, Interpersonal": 'HZ34ZZZ' from "ICD10PCS"
code "HZ35ZZZ Individual Counseling for Substance Abuse Treatment, Vocational": 'HZ35ZZZ' from "ICD10PCS"
code "HZ36ZZZ Individual Counseling for Substance Abuse Treatment, Psychoeducation": 'HZ36ZZZ' from "ICD10PCS"
code "HZ37ZZZ Individual Counseling for Substance Abuse Treatment, Motivational Enhancement": 'HZ37ZZZ' from "ICD10PCS"
code "HZ38ZZZ Individual Counseling for Substance Abuse Treatment, Confrontational": 'HZ38ZZZ' from "ICD10PCS"
code "HZ39ZZZ Individual Counseling for Substance Abuse Treatment, Continuing Care": 'HZ39ZZZ' from "ICD10PCS"
code "HZ3BZZZ Individual Counseling for Substance Abuse Treatment, Spiritual": 'HZ3BZZZ' from "ICD10PCS"
code "HZ40ZZZ Group Counseling for Substance Abuse Treatment, Cognitive": 'HZ40ZZZ' from "ICD10PCS"
code "HZ41ZZZ Group Counseling for Substance Abuse Treatment, Behavioral": 'HZ41ZZZ' from "ICD10PCS"
code "HZ42ZZZ Group Counseling for Substance Abuse Treatment, Cognitive-Behavioral": 'HZ42ZZZ' from "ICD10PCS"
code "HZ43ZZZ Group Counseling for Substance Abuse Treatment, 12-Step": 'HZ43ZZZ' from "ICD10PCS"
code "HZ44ZZZ Group Counseling for Substance Abuse Treatment, Interpersonal": 'HZ44ZZZ' from "ICD10PCS"
code "HZ45ZZZ Group Counseling for Substance Abuse Treatment, Vocational": 'HZ45ZZZ' from "ICD10PCS"
code "HZ46ZZZ Group Counseling for Substance Abuse Treatment, Psychoeducation": 'HZ46ZZZ' from "ICD10PCS"
code "HZ47ZZZ Group Counseling for Substance Abuse Treatment, Motivational Enhancement": 'HZ47ZZZ' from "ICD10PCS"
code "HZ48ZZZ Group Counseling for Substance Abuse Treatment, Confrontational": 'HZ48ZZZ' from "ICD10PCS"
code "HZ49ZZZ Group Counseling for Substance Abuse Treatment, Continuing Care": 'HZ49ZZZ' from "ICD10PCS"
code "HZ4BZZZ Group Counseling for Substance Abuse Treatment, Spiritual": 'HZ4BZZZ' from "ICD10PCS"
code "HZ50ZZZ Individual Psychotherapy for Substance Abuse Treatment, Cognitive": 'HZ50ZZZ' from "ICD10PCS"
code "HZ51ZZZ Individual Psychotherapy for Substance Abuse Treatment, Behavioral": 'HZ51ZZZ' from "ICD10PCS"
code "HZ52ZZZ Individual Psychotherapy for Substance Abuse Treatment, Cognitive-Behavioral": 'HZ52ZZZ' from "ICD10PCS"
code "HZ53ZZZ Individual Psychotherapy for Substance Abuse Treatment, 12-Step": 'HZ53ZZZ' from "ICD10PCS"
code "HZ54ZZZ Individual Psychotherapy for Substance Abuse Treatment, Interpersonal": 'HZ54ZZZ' from "ICD10PCS"
code "HZ55ZZZ Individual Psychotherapy for Substance Abuse Treatment, Interactive": 'HZ55ZZZ' from "ICD10PCS"
code "HZ56ZZZ Individual Psychotherapy for Substance Abuse Treatment, Psychoeducation": 'HZ56ZZZ' from "ICD10PCS"
code "HZ57ZZZ Individual Psychotherapy for Substance Abuse Treatment, Motivational Enhancement": 'HZ57ZZZ' from "ICD10PCS"
code "HZ58ZZZ Individual Psychotherapy for Substance Abuse Treatment, Confrontational": 'HZ58ZZZ' from "ICD10PCS"
code "HZ59ZZZ Individual Psychotherapy for Substance Abuse Treatment, Supportive": 'HZ59ZZZ' from "ICD10PCS"
code "HZ5BZZZ Individual Psychotherapy for Substance Abuse Treatment, Psychoanalysis": 'HZ5BZZZ' from "ICD10PCS"
code "HZ5CZZZ Individual Psychotherapy for Substance Abuse Treatment, Psychodynamic": 'HZ5CZZZ' from "ICD10PCS"
code "HZ5DZZZ Individual Psychotherapy for Substance Abuse Treatment, Psychophysiological": 'HZ5DZZZ' from "ICD10PCS"
code "HZ63ZZZ Family Counseling for Substance Abuse Treatment": 'HZ63ZZZ' from "ICD10PCS"
code "HZ81ZZZ Medication Management for Substance Abuse Treatment, Methadone Maintenance": 'HZ81ZZZ' from "ICD10PCS"
code "HZ83ZZZ Medication Management for Substance Abuse Treatment, Antabuse": 'HZ83ZZZ' from "ICD10PCS"
code "HZ84ZZZ Medication Management for Substance Abuse Treatment, Naltrexone": 'HZ84ZZZ' from "ICD10PCS"
code "HZ91ZZZ Pharmacotherapy for Substance Abuse Treatment, Methadone Maintenance": 'HZ91ZZZ' from "ICD10PCS"
code "HZ93ZZZ Pharmacotherapy for Substance Abuse Treatment, Antabuse": 'HZ93ZZZ' from "ICD10PCS"
code "HZ94ZZZ Pharmacotherapy for Substance Abuse Treatment, Naltrexone": 'HZ94ZZZ' from "ICD10PCS"
concept "Substance use disorder treatment service": {
  "CPT 90832",
  "CPT 90833",
  "CPT 90834",
  "CPT 90836",
  "CPT 90837",
  "CPT 90838",
  "CPT 90839",
  "CPT 90840",
  "CPT 90845",
  "CPT 90847",
  "CPT 90849",
  "CPT 90853",
  "CPT 90863",
  "CPT 90870",
  "CPT 90875",
  "CPT 90876",
  "CPT 90880",
  "G0137 Inten outpt svs,min 9 pr 7 d",
  "G0466 Fqhc visit new patient",
  "G0467 Fqhc visit, estab pt",
  "G0468 Fqhc visit, ippe or awv",
  "G0470 Fqhc visit, mh estab pt",
  "G0533 Buprenorphone inj weekly",
  "G2067 Med assist tx meth wk",
  "G2068 Med assist tx bupre oral",
  "G2069 Med assist tx inject",
  "G2070 Med assist tx implant",
  "G2072 Med tx insert/remove imp",
  "G2073 Med tx naltrexone",
  "G2074 Med assist tx no drug",
  "G2075 Med tx meds nos",
  "G2078 Take-home meth",
  "G2079 Take-hom buprenorphine",
  "G2080 Add 30 mins counsel",
  "G2086 Off base opioid tx 70min",
  "G2087 Off base opioid tx, 60 m",
  "G2088 Off base opioid tx, add30",
  "H0004 Alcohol and/or drug services",
  "H0005 Alcohol and/or drug services",
  "H0006 Alcohol and/or drug services",
  "H0007 Alcohol and/or drug services",
  "H0015 Alcohol and/or drug services",
  "H0016 Alcohol and/or drug services",
  "H0017 Alcohol and/or drug services",
  "H0018 Alcohol and/or drug services",
  "H0019 Alcohol and/or drug services",
  "H0020 Alcohol and/or drug services",
  "H0022 Alcohol and/or drug interven",
  "H0033 Oral med adm direct observe",
  "H0034 Med trng & support per 15min",
  "H0035 Mh partial hosp tx under 24h",
  "H0036 Comm psy face-face per 15min",
  "H0037 Comm psy sup tx pgm per diem",
  "H0038 Self-help/peer svc per 15min",
  "H0039 Asser com tx face-face/15min",
  "H0040 Assert comm tx pgm per diem",
  "H0047 Alcohol/drug abuse svc nos",
  "H2001 Rehabilitation program 1/2 d",
  "H2010 Comprehensive med svc 15 min",
  "H2011 Crisis interven svc, 15 min",
  "H2012 Behav hlth day treat, per hr",
  "H2013 Psych hlth fac svc, per diem",
  "H2014 Skills train and dev, 15 min",
  "H2017 Psysoc rehab svc, per 15 min",
  "H2018 Psysoc rehab svc, per diem",
  "H2019 Ther behav svc, per 15 min",
  "H2020 Ther behav svc, per diem",
  "H2027 Psychoed svc, per 15 min",
  "H2034 A/d halfway house, per diem",
  "H2035 A/d tx program, per hour",
  "H2036 A/d tx program, per diem",
  "H2038 Skill train and dev/diem",
  "J0570 Buprenorphine implant 74.2mg",
  "J0571 Buprenorphine oral 1mg",
  "J0572 Bupren/nal up to 3mg bupreno",
  "J0573 Bupren/nal 3.1 to 6mg bupren",
  "J0574 Bupren/nal 6.1 to 10mg bupre",
  "J0575 Bupren/nal over 10mg bupreno",
  "J0576 Inj buprenorph (brixadi) 1mg",
  "J0577 Inj, brixadi, 7 days or less",
  "J0578 Inj brixadi, more than 7 day",
  "J0592 Buprenorphine hydrochloride",
  "J2315 Naltrexone, depot form",
  "Q9991 Buprenorph xr 100 mg or less",
  "Q9992 Buprenorphine xr over 100 mg",
  "S0109 Methadone oral 5mg",
  "S9480 Intensive outpatient psychia",
  "S9482 Family stabilization 15 min",
  "S9484 Crisis intervention per hour",
  "S9485 Crisis intervention mental h",
  "T1006 Family/couple counseling",
  "T1007 Treatment plan development",
  "T1012 Alcohol/substance abuse skil",
  "T1016 Case management",
  "T1017 Targeted case management",
  "T1040 Comm bh clinic svc per diem",
  "T1041 Comm bh clinic svc per month",
  "HZ30ZZZ Individual Counseling for Substance Abuse Treatment, Cognitive",
  "HZ31ZZZ Individual Counseling for Substance Abuse Treatment, Behavioral",
  "HZ32ZZZ Individual Counseling for Substance Abuse Treatment, Cognitive-Behavioral",
  "HZ33ZZZ Individual Counseling for Substance Abuse Treatment, 12-Step",
  "HZ34ZZZ Individual Counseling for Substance Abuse Treatment, Interpersonal",
  "HZ35ZZZ Individual Counseling for Substance Abuse Treatment, Vocational",
  "HZ36ZZZ Individual Counseling for Substance Abuse Treatment, Psychoeducation",
  "HZ37ZZZ Individual Counseling for Substance Abuse Treatment, Motivational Enhancement",
  "HZ38ZZZ Individual Counseling for Substance Abuse Treatment, Confrontational",
  "HZ39ZZZ Individual Counseling for Substance Abuse Treatment, Continuing Care",
  "HZ3BZZZ Individual Counseling for Substance Abuse Treatment, Spiritual",
  "HZ40ZZZ Group Counseling for Substance Abuse Treatment, Cognitive",
  "HZ41ZZZ Group Counseling for Substance Abuse Treatment, Behavioral",
  "HZ42ZZZ Group Counseling for Substance Abuse Treatment, Cognitive-Behavioral",
  "HZ43ZZZ Group Counseling for Substance Abuse Treatment, 12-Step",
  "HZ44ZZZ Group Counseling for Substance Abuse Treatment, Interpersonal",
  "HZ45ZZZ Group Counseling for Substance Abuse Treatment, Vocational",
  "HZ46ZZZ Group Counseling for Substance Abuse Treatment, Psychoeducation",
  "HZ47ZZZ Group Counseling for Substance Abuse Treatment, Motivational Enhancement",
  "HZ48ZZZ Group Counseling for Substance Abuse Treatment, Confrontational",
  "HZ49ZZZ Group Counseling for Substance Abuse Treatment, Continuing Care",
  "HZ4BZZZ Group Counseling for Substance Abuse Treatment, Spiritual",
  "HZ50ZZZ Individual Psychotherapy for Substance Abuse Treatment, Cognitive",
  "HZ51ZZZ Individual Psychotherapy for Substance Abuse Treatment, Behavioral",
  "HZ52ZZZ Individual Psychotherapy for Substance Abuse Treatment, Cognitive-Behavioral",
  "HZ53ZZZ Individual Psychotherapy for Substance Abuse Treatment, 12-Step",
  "HZ54ZZZ Individual Psychotherapy for Substance Abuse Treatment, Interpersonal",
  "HZ55ZZZ Individual Psychotherapy for Substance Abuse Treatment, Interactive",
  "HZ56ZZZ Individual Psychotherapy for Substance Abuse Treatment, Psychoeducation",
  "HZ57ZZZ Individual Psychotherapy for Substance Abuse Treatment, Motivational Enhancement",
  "HZ58ZZZ Individual Psychotherapy for Substance Abuse Treatment, Confrontational",
  "HZ59ZZZ Individual Psychotherapy for Substance Abuse Treatment, Supportive",
  "HZ5BZZZ Individual Psychotherapy for Substance Abuse Treatment, Psychoanalysis",
  "HZ5CZZZ Individual Psychotherapy for Substance Abuse Treatment, Psychodynamic",
  "HZ5DZZZ Individual Psychotherapy for Substance Abuse Treatment, Psychophysiological",
  "HZ63ZZZ Family Counseling for Substance Abuse Treatment",
  "HZ81ZZZ Medication Management for Substance Abuse Treatment, Methadone Maintenance",
  "HZ83ZZZ Medication Management for Substance Abuse Treatment, Antabuse",
  "HZ84ZZZ Medication Management for Substance Abuse Treatment, Naltrexone",
  "HZ91ZZZ Pharmacotherapy for Substance Abuse Treatment, Methadone Maintenance",
  "HZ93ZZZ Pharmacotherapy for Substance Abuse Treatment, Antabuse",
  "HZ94ZZZ Pharmacotherapy for Substance Abuse Treatment, Naltrexone"
}

// Overdose (tab 6).
code "T36.0X1A Poisoning by penicillins, accidental (unintentional), initial encounter": 'T36.0X1A' from "ICD10CM"
code "T36.0X4A Poisoning by penicillins, undetermined, initial encounter": 'T36.0X4A' from "ICD10CM"
code "T36.1X1A Poisoning by cephalosporins and other beta-lactam antibiotics, accidental (unintentional), initial encounter": 'T36.1X1A' from "ICD10CM"
code "T36.1X4A Poisoning by cephalosporins and other beta-lactam antibiotics, undetermined, initial encounter": 'T36.1X4A' from "ICD10CM"
code "T36.2X1A Poisoning by chloramphenicol group, accidental (unintentional), initial encounter": 'T36.2X1A' from "ICD10CM"
code "T36.2X4A Poisoning by chloramphenicol group, undetermined, initial encounter": 'T36.2X4A' from "ICD10CM"
code "T36.3X1A Poisoning by macrolides, accidental (unintentional), initial encounter": 'T36.3X1A' from "ICD10CM"
code "T36.3X4A Poisoning by macrolides, undetermined, initial encounter": 'T36.3X4A' from "ICD10CM"
code "T36.4X1A Poisoning by tetracyclines, accidental (unintentional), initial encounter": 'T36.4X1A' from "ICD10CM"
code "T36.4X4A Poisoning by tetracyclines, undetermined, initial encounter": 'T36.4X4A' from "ICD10CM"
code "T36.5X1A Poisoning by aminoglycosides, accidental (unintentional), initial encounter": 'T36.5X1A' from "ICD10CM"
code "T36.5X4A Poisoning by aminoglycosides, undetermined, initial encounter": 'T36.5X4A' from "ICD10CM"
code "T36.6X1A Poisoning by rifampicins, accidental (unintentional), initial encounter": 'T36.6X1A' from "ICD10CM"
code "T36.6X4A Poisoning by rifampicins, undetermined, initial encounter": 'T36.6X4A' from "ICD10CM"
code "T36.7X1A Poisoning by antifungal antibiotics, systemically used, accidental (unintentional), initial encounter": 'T36.7X1A' from "ICD10CM"
code "T36.7X4A Poisoning by antifungal antibiotics, systemically used, undetermined, initial encounter": 'T36.7X4A' from "ICD10CM"
code "T36.8X1A Poisoning by other systemic antibiotics, accidental (unintentional), initial encounter": 'T36.8X1A' from "ICD10CM"
code "T36.8X4A Poisoning by other systemic antibiotics, undetermined, initial encounter": 'T36.8X4A' from "ICD10CM"
code "T36.91XA Poisoning by unspecified systemic antibiotic, accidental (unintentional), initial encounter": 'T36.91XA' from "ICD10CM"
code "T36.94XA Poisoning by unspecified systemic antibiotic, undetermined, initial encounter": 'T36.94XA' from "ICD10CM"
code "T37.0X1A Poisoning by sulfonamides, accidental (unintentional), initial encounter": 'T37.0X1A' from "ICD10CM"
code "T37.0X4A Poisoning by sulfonamides, undetermined, initial encounter": 'T37.0X4A' from "ICD10CM"
code "T37.1X1A Poisoning by antimycobacterial drugs, accidental (unintentional), initial encounter": 'T37.1X1A' from "ICD10CM"
code "T37.1X4A Poisoning by antimycobacterial drugs, undetermined, initial encounter": 'T37.1X4A' from "ICD10CM"
code "T37.2X1A Poisoning by antimalarials and drugs acting on other blood protozoa, accidental (unintentional), initial encounter": 'T37.2X1A' from "ICD10CM"
code "T37.2X4A Poisoning by antimalarials and drugs acting on other blood protozoa, undetermined, initial encounter": 'T37.2X4A' from "ICD10CM"
code "T37.3X1A Poisoning by other antiprotozoal drugs, accidental (unintentional), initial encounter": 'T37.3X1A' from "ICD10CM"
code "T37.3X4A Poisoning by other antiprotozoal drugs, undetermined, initial encounter": 'T37.3X4A' from "ICD10CM"
code "T37.4X1A Poisoning by anthelminthics, accidental (unintentional), initial encounter": 'T37.4X1A' from "ICD10CM"
code "T37.4X4A Poisoning by anthelminthics, undetermined, initial encounter": 'T37.4X4A' from "ICD10CM"
code "T37.5X1A Poisoning by antiviral drugs, accidental (unintentional), initial encounter": 'T37.5X1A' from "ICD10CM"
code "T37.5X4A Poisoning by antiviral drugs, undetermined, initial encounter": 'T37.5X4A' from "ICD10CM"
code "T37.8X1A Poisoning by other specified systemic anti-infectives and antiparasitics, accidental (unintentional), initial encounter": 'T37.8X1A' from "ICD10CM"
code "T37.8X4A Poisoning by other specified systemic anti-infectives and antiparasitics, undetermined, initial encounter": 'T37.8X4A' from "ICD10CM"
code "T37.91XA Poisoning by unspecified systemic anti-infective and antiparasitics, accidental (unintentional), initial encounter": 'T37.91XA' from "ICD10CM"
code "T37.94XA Poisoning by unspecified systemic anti-infective and antiparasitics, undetermined, initial encounter": 'T37.94XA' from "ICD10CM"
code "T38.0X1A Poisoning by glucocorticoids and synthetic analogues, accidental (unintentional), initial encounter": 'T38.0X1A' from "ICD10CM"
code "T38.0X4A Poisoning by glucocorticoids and synthetic analogues, undetermined, initial encounter": 'T38.0X4A' from "ICD10CM"
code "T38.1X1A Poisoning by thyroid hormones and substitutes, accidental (unintentional), initial encounter": 'T38.1X1A' from "ICD10CM"
code "T38.1X4A Poisoning by thyroid hormones and substitutes, undetermined, initial encounter": 'T38.1X4A' from "ICD10CM"
code "T38.2X1A Poisoning by antithyroid drugs, accidental (unintentional), initial encounter": 'T38.2X1A' from "ICD10CM"
code "T38.2X4A Poisoning by antithyroid drugs, undetermined, initial encounter": 'T38.2X4A' from "ICD10CM"
code "T38.3X1A Poisoning by insulin and oral hypoglycemic [antidiabetic] drugs, accidental (unintentional), initial encounter": 'T38.3X1A' from "ICD10CM"
code "T38.3X4A Poisoning by insulin and oral hypoglycemic [antidiabetic] drugs, undetermined, initial encounter": 'T38.3X4A' from "ICD10CM"
code "T38.4X1A Poisoning by oral contraceptives, accidental (unintentional), initial encounter": 'T38.4X1A' from "ICD10CM"
code "T38.4X4A Poisoning by oral contraceptives, undetermined, initial encounter": 'T38.4X4A' from "ICD10CM"
code "T38.5X1A Poisoning by other estrogens and progestogens, accidental (unintentional), initial encounter": 'T38.5X1A' from "ICD10CM"
code "T38.5X4A Poisoning by other estrogens and progestogens, undetermined, initial encounter": 'T38.5X4A' from "ICD10CM"
code "T38.6X1A Poisoning by antigonadotrophins, antiestrogens, antiandrogens, not elsewhere classified, accidental (unintentional), initial encounter": 'T38.6X1A' from "ICD10CM"
code "T38.6X4A Poisoning by antigonadotrophins, antiestrogens, antiandrogens, not elsewhere classified, undetermined, initial encounter": 'T38.6X4A' from "ICD10CM"
code "T38.7X1A Poisoning by androgens and anabolic congeners, accidental (unintentional), initial encounter": 'T38.7X1A' from "ICD10CM"
code "T38.7X4A Poisoning by androgens and anabolic congeners, undetermined, initial encounter": 'T38.7X4A' from "ICD10CM"
code "T38.801A Poisoning by unspecified hormones and synthetic substitutes, accidental (unintentional), initial encounter": 'T38.801A' from "ICD10CM"
code "T38.804A Poisoning by unspecified hormones and synthetic substitutes, undetermined, initial encounter": 'T38.804A' from "ICD10CM"
code "T38.811A Poisoning by anterior pituitary [adenohypophyseal] hormones, accidental (unintentional), initial encounter": 'T38.811A' from "ICD10CM"
code "T38.814A Poisoning by anterior pituitary [adenohypophyseal] hormones, undetermined, initial encounter": 'T38.814A' from "ICD10CM"
code "T38.891A Poisoning by other hormones and synthetic substitutes, accidental (unintentional), initial encounter": 'T38.891A' from "ICD10CM"
code "T38.894A Poisoning by other hormones and synthetic substitutes, undetermined, initial encounter": 'T38.894A' from "ICD10CM"
code "T38.901A Poisoning by unspecified hormone antagonists, accidental (unintentional), initial encounter": 'T38.901A' from "ICD10CM"
code "T38.904A Poisoning by unspecified hormone antagonists, undetermined, initial encounter": 'T38.904A' from "ICD10CM"
code "T38.991A Poisoning by other hormone antagonists, accidental (unintentional), initial encounter": 'T38.991A' from "ICD10CM"
code "T38.994A Poisoning by other hormone antagonists, undetermined, initial encounter": 'T38.994A' from "ICD10CM"
code "T39.011A Poisoning by aspirin, accidental (unintentional), initial encounter": 'T39.011A' from "ICD10CM"
code "T39.014A Poisoning by aspirin, undetermined, initial encounter": 'T39.014A' from "ICD10CM"
code "T39.091A Poisoning by salicylates, accidental (unintentional), initial encounter": 'T39.091A' from "ICD10CM"
code "T39.094A Poisoning by salicylates, undetermined, initial encounter": 'T39.094A' from "ICD10CM"
code "T39.1X1A Poisoning by 4-Aminophenol derivatives, accidental (unintentional), initial encounter": 'T39.1X1A' from "ICD10CM"
code "T39.1X4A Poisoning by 4-Aminophenol derivatives, undetermined, initial encounter": 'T39.1X4A' from "ICD10CM"
code "T39.2X1A Poisoning by pyrazolone derivatives, accidental (unintentional), initial encounter": 'T39.2X1A' from "ICD10CM"
code "T39.2X4A Poisoning by pyrazolone derivatives, undetermined, initial encounter": 'T39.2X4A' from "ICD10CM"
code "T39.311A Poisoning by propionic acid derivatives, accidental (unintentional), initial encounter": 'T39.311A' from "ICD10CM"
code "T39.314A Poisoning by propionic acid derivatives, undetermined, initial encounter": 'T39.314A' from "ICD10CM"
code "T39.391A Poisoning by other nonsteroidal anti-inflammatory drugs [NSAID], accidental (unintentional), initial encounter": 'T39.391A' from "ICD10CM"
code "T39.394A Poisoning by other nonsteroidal anti-inflammatory drugs [NSAID], undetermined, initial encounter": 'T39.394A' from "ICD10CM"
code "T39.4X1A Poisoning by antirheumatics, not elsewhere classified, accidental (unintentional), initial encounter": 'T39.4X1A' from "ICD10CM"
code "T39.4X4A Poisoning by antirheumatics, not elsewhere classified, undetermined, initial encounter": 'T39.4X4A' from "ICD10CM"
code "T39.8X1A Poisoning by other nonopioid analgesics and antipyretics, not elsewhere classified, accidental (unintentional), initial encounter": 'T39.8X1A' from "ICD10CM"
code "T39.8X4A Poisoning by other nonopioid analgesics and antipyretics, not elsewhere classified, undetermined, initial encounter": 'T39.8X4A' from "ICD10CM"
code "T39.91XA Poisoning by unspecified nonopioid analgesic, antipyretic and antirheumatic, accidental (unintentional), initial encounter": 'T39.91XA' from "ICD10CM"
code "T39.94XA Poisoning by unspecified nonopioid analgesic, antipyretic and antirheumatic, undetermined, initial encounter": 'T39.94XA' from "ICD10CM"
code "T40.0X1A Poisoning by opium, accidental (unintentional), initial encounter": 'T40.0X1A' from "ICD10CM"
code "T40.0X4A Poisoning by opium, undetermined, initial encounter": 'T40.0X4A' from "ICD10CM"
code "T40.1X1A Poisoning by heroin, accidental (unintentional), initial encounter": 'T40.1X1A' from "ICD10CM"
code "T40.1X4A Poisoning by heroin, undetermined, initial encounter": 'T40.1X4A' from "ICD10CM"
code "T40.2X1A Poisoning by other opioids, accidental (unintentional), initial encounter": 'T40.2X1A' from "ICD10CM"
code "T40.2X4A Poisoning by other opioids, undetermined, initial encounter": 'T40.2X4A' from "ICD10CM"
code "T40.3X1A Poisoning by methadone, accidental (unintentional), initial encounter": 'T40.3X1A' from "ICD10CM"
code "T40.3X4A Poisoning by methadone, undetermined, initial encounter": 'T40.3X4A' from "ICD10CM"
code "T40.411A Poisoning by fentanyl or fentanyl analogs, accidental (unintentional), initial encounter": 'T40.411A' from "ICD10CM"
code "T40.414A Poisoning by fentanyl or fentanyl analogs, undetermined, initial encounter": 'T40.414A' from "ICD10CM"
code "T40.421A Poisoning by tramadol, accidental (unintentional), initial encounter": 'T40.421A' from "ICD10CM"
code "T40.424A Poisoning by tramadol, undetermined, initial encounter": 'T40.424A' from "ICD10CM"
code "T40.491A Poisoning by other synthetic narcotics, accidental (unintentional), initial encounter": 'T40.491A' from "ICD10CM"
code "T40.494A Poisoning by other synthetic narcotics, undetermined, initial encounter": 'T40.494A' from "ICD10CM"
code "T40.5X1A Poisoning by cocaine, accidental (unintentional), initial encounter": 'T40.5X1A' from "ICD10CM"
code "T40.5X4A Poisoning by cocaine, undetermined, initial encounter": 'T40.5X4A' from "ICD10CM"
code "T40.601A Poisoning by unspecified narcotics, accidental (unintentional), initial encounter": 'T40.601A' from "ICD10CM"
code "T40.604A Poisoning by unspecified narcotics, undetermined, initial encounter": 'T40.604A' from "ICD10CM"
code "T40.691A Poisoning by other narcotics, accidental (unintentional), initial encounter": 'T40.691A' from "ICD10CM"
code "T40.694A Poisoning by other narcotics, undetermined, initial encounter": 'T40.694A' from "ICD10CM"
code "T40.711A Poisoning by cannabis, accidental (unintentional), initial encounter": 'T40.711A' from "ICD10CM"
code "T40.714A Poisoning by cannabis, undetermined, initial encounter": 'T40.714A' from "ICD10CM"
code "T40.721A Poisoning by synthetic cannabinoids, accidental (unintentional), initial encounter": 'T40.721A' from "ICD10CM"
code "T40.724A Poisoning by synthetic cannabinoids, undetermined, initial encounter": 'T40.724A' from "ICD10CM"
code "T40.8X1A Poisoning by lysergide [LSD], accidental (unintentional), initial encounter": 'T40.8X1A' from "ICD10CM"
code "T40.8X4A Poisoning by lysergide [LSD], undetermined, initial encounter": 'T40.8X4A' from "ICD10CM"
code "T40.901A Poisoning by unspecified psychodysleptics [hallucinogens], accidental (unintentional), initial encounter": 'T40.901A' from "ICD10CM"
code "T40.904A Poisoning by unspecified psychodysleptics [hallucinogens], undetermined, initial encounter": 'T40.904A' from "ICD10CM"
code "T40.991A Poisoning by other psychodysleptics [hallucinogens], accidental (unintentional), initial encounter": 'T40.991A' from "ICD10CM"
code "T40.994A Poisoning by other psychodysleptics [hallucinogens], undetermined, initial encounter": 'T40.994A' from "ICD10CM"
code "T41.0X1A Poisoning by inhaled anesthetics, accidental (unintentional), initial encounter": 'T41.0X1A' from "ICD10CM"
code "T41.0X4A Poisoning by inhaled anesthetics, undetermined, initial encounter": 'T41.0X4A' from "ICD10CM"
code "T41.1X1A Poisoning by intravenous anesthetics, accidental (unintentional), initial encounter": 'T41.1X1A' from "ICD10CM"
code "T41.1X4A Poisoning by intravenous anesthetics, undetermined, initial encounter": 'T41.1X4A' from "ICD10CM"
code "T41.201A Poisoning by unspecified general anesthetics, accidental (unintentional), initial encounter": 'T41.201A' from "ICD10CM"
code "T41.204A Poisoning by unspecified general anesthetics, undetermined, initial encounter": 'T41.204A' from "ICD10CM"
code "T41.291A Poisoning by other general anesthetics, accidental (unintentional), initial encounter": 'T41.291A' from "ICD10CM"
code "T41.294A Poisoning by other general anesthetics, undetermined, initial encounter": 'T41.294A' from "ICD10CM"
code "T41.3X1A Poisoning by local anesthetics, accidental (unintentional), initial encounter": 'T41.3X1A' from "ICD10CM"
code "T41.3X4A Poisoning by local anesthetics, undetermined, initial encounter": 'T41.3X4A' from "ICD10CM"
code "T41.41XA Poisoning by unspecified anesthetic, accidental (unintentional), initial encounter": 'T41.41XA' from "ICD10CM"
code "T41.44XA Poisoning by unspecified anesthetic, undetermined, initial encounter": 'T41.44XA' from "ICD10CM"
code "T41.5X1A Poisoning by therapeutic gases, accidental (unintentional), initial encounter": 'T41.5X1A' from "ICD10CM"
code "T41.5X4A Poisoning by therapeutic gases, undetermined, initial encounter": 'T41.5X4A' from "ICD10CM"
code "T42.0X1A Poisoning by hydantoin derivatives, accidental (unintentional), initial encounter": 'T42.0X1A' from "ICD10CM"
code "T42.0X4A Poisoning by hydantoin derivatives, undetermined, initial encounter": 'T42.0X4A' from "ICD10CM"
code "T42.1X1A Poisoning by iminostilbenes, accidental (unintentional), initial encounter": 'T42.1X1A' from "ICD10CM"
code "T42.1X4A Poisoning by iminostilbenes, undetermined, initial encounter": 'T42.1X4A' from "ICD10CM"
code "T42.2X1A Poisoning by succinimides and oxazolidinediones, accidental (unintentional), initial encounter": 'T42.2X1A' from "ICD10CM"
code "T42.2X4A Poisoning by succinimides and oxazolidinediones, undetermined, initial encounter": 'T42.2X4A' from "ICD10CM"
code "T42.3X1A Poisoning by barbiturates, accidental (unintentional), initial encounter": 'T42.3X1A' from "ICD10CM"
code "T42.3X4A Poisoning by barbiturates, undetermined, initial encounter": 'T42.3X4A' from "ICD10CM"
code "T42.4X1A Poisoning by benzodiazepines, accidental (unintentional), initial encounter": 'T42.4X1A' from "ICD10CM"
code "T42.4X4A Poisoning by benzodiazepines, undetermined, initial encounter": 'T42.4X4A' from "ICD10CM"
code "T42.5X1A Poisoning by mixed antiepileptics, accidental (unintentional), initial encounter": 'T42.5X1A' from "ICD10CM"
code "T42.5X4A Poisoning by mixed antiepileptics, undetermined, initial encounter": 'T42.5X4A' from "ICD10CM"
code "T42.6X1A Poisoning by other antiepileptic and sedative-hypnotic drugs, accidental (unintentional), initial encounter": 'T42.6X1A' from "ICD10CM"
code "T42.6X4A Poisoning by other antiepileptic and sedative-hypnotic drugs, undetermined, initial encounter": 'T42.6X4A' from "ICD10CM"
code "T42.71XA Poisoning by unspecified antiepileptic and sedative-hypnotic drugs, accidental (unintentional), initial encounter": 'T42.71XA' from "ICD10CM"
code "T42.74XA Poisoning by unspecified antiepileptic and sedative-hypnotic drugs, undetermined, initial encounter": 'T42.74XA' from "ICD10CM"
code "T42.8X1A Poisoning by antiparkinsonism drugs and other central muscle-tone depressants, accidental (unintentional), initial encounter": 'T42.8X1A' from "ICD10CM"
code "T42.8X4A Poisoning by antiparkinsonism drugs and other central muscle-tone depressants, undetermined, initial encounter": 'T42.8X4A' from "ICD10CM"
code "T43.011A Poisoning by tricyclic antidepressants, accidental (unintentional), initial encounter": 'T43.011A' from "ICD10CM"
code "T43.014A Poisoning by tricyclic antidepressants, undetermined, initial encounter": 'T43.014A' from "ICD10CM"
code "T43.021A Poisoning by tetracyclic antidepressants, accidental (unintentional), initial encounter": 'T43.021A' from "ICD10CM"
code "T43.024A Poisoning by tetracyclic antidepressants, undetermined, initial encounter": 'T43.024A' from "ICD10CM"
code "T43.1X1A Poisoning by monoamine-oxidase-inhibitor antidepressants, accidental (unintentional), initial encounter": 'T43.1X1A' from "ICD10CM"
code "T43.1X4A Poisoning by monoamine-oxidase-inhibitor antidepressants, undetermined, initial encounter": 'T43.1X4A' from "ICD10CM"
code "T43.201A Poisoning by unspecified antidepressants, accidental (unintentional), initial encounter": 'T43.201A' from "ICD10CM"
code "T43.204A Poisoning by unspecified antidepressants, undetermined, initial encounter": 'T43.204A' from "ICD10CM"
code "T43.211A Poisoning by selective serotonin and norepinephrine reuptake inhibitors, accidental (unintentional), initial encounter": 'T43.211A' from "ICD10CM"
code "T43.214A Poisoning by selective serotonin and norepinephrine reuptake inhibitors, undetermined, initial encounter": 'T43.214A' from "ICD10CM"
code "T43.221A Poisoning by selective serotonin reuptake inhibitors, accidental (unintentional), initial encounter": 'T43.221A' from "ICD10CM"
code "T43.224A Poisoning by selective serotonin reuptake inhibitors, undetermined, initial encounter": 'T43.224A' from "ICD10CM"
code "T43.291A Poisoning by other antidepressants, accidental (unintentional), initial encounter": 'T43.291A' from "ICD10CM"
code "T43.294A Poisoning by other antidepressants, undetermined, initial encounter": 'T43.294A' from "ICD10CM"
code "T43.3X1A Poisoning by phenothiazine antipsychotics and neuroleptics, accidental (unintentional), initial encounter": 'T43.3X1A' from "ICD10CM"
code "T43.3X4A Poisoning by phenothiazine antipsychotics and neuroleptics, undetermined, initial encounter": 'T43.3X4A' from "ICD10CM"
code "T43.4X1A Poisoning by butyrophenone and thiothixene neuroleptics, accidental (unintentional), initial encounter": 'T43.4X1A' from "ICD10CM"
code "T43.4X4A Poisoning by butyrophenone and thiothixene neuroleptics, undetermined, initial encounter": 'T43.4X4A' from "ICD10CM"
code "T43.501A Poisoning by unspecified antipsychotics and neuroleptics, accidental (unintentional), initial encounter": 'T43.501A' from "ICD10CM"
code "T43.504A Poisoning by unspecified antipsychotics and neuroleptics, undetermined, initial encounter": 'T43.504A' from "ICD10CM"
code "T43.591A Poisoning by other antipsychotics and neuroleptics, accidental (unintentional), initial encounter": 'T43.591A' from "ICD10CM"
code "T43.594A Poisoning by other antipsychotics and neuroleptics, undetermined, initial encounter": 'T43.594A' from "ICD10CM"
code "T43.601A Poisoning by unspecified psychostimulants, accidental (unintentional), initial encounter": 'T43.601A' from "ICD10CM"
code "T43.604A Poisoning by unspecified psychostimulants, undetermined, initial encounter": 'T43.604A' from "ICD10CM"
code "T43.611A Poisoning by caffeine, accidental (unintentional), initial encounter": 'T43.611A' from "ICD10CM"
code "T43.614A Poisoning by caffeine, undetermined, initial encounter": 'T43.614A' from "ICD10CM"
code "T43.621A Poisoning by amphetamines, accidental (unintentional), initial encounter": 'T43.621A' from "ICD10CM"
code "T43.624A Poisoning by amphetamines, undetermined, initial encounter": 'T43.624A' from "ICD10CM"
code "T43.631A Poisoning by methylphenidate, accidental (unintentional), initial encounter": 'T43.631A' from "ICD10CM"
code "T43.634A Poisoning by methylphenidate, undetermined, initial encounter": 'T43.634A' from "ICD10CM"
code "T43.641A Poisoning by ecstasy, accidental (unintentional), initial encounter": 'T43.641A' from "ICD10CM"
code "T43.644A Poisoning by ecstasy, undetermined, initial encounter": 'T43.644A' from "ICD10CM"
code "T43.651A Poisoning by methamphetamines accidental (unintentional), initial encounter": 'T43.651A' from "ICD10CM"
code "T43.654A Poisoning by methamphetamines, undetermined, initial encounter": 'T43.654A' from "ICD10CM"
code "T43.691A Poisoning by other psychostimulants, accidental (unintentional), initial encounter": 'T43.691A' from "ICD10CM"
code "T43.694A Poisoning by other psychostimulants, undetermined, initial encounter": 'T43.694A' from "ICD10CM"
code "T43.8X1A Poisoning by other psychotropic drugs, accidental (unintentional), initial encounter": 'T43.8X1A' from "ICD10CM"
code "T43.8X4A Poisoning by other psychotropic drugs, undetermined, initial encounter": 'T43.8X4A' from "ICD10CM"
code "T43.91XA Poisoning by unspecified psychotropic drug, accidental (unintentional), initial encounter": 'T43.91XA' from "ICD10CM"
code "T43.94XA Poisoning by unspecified psychotropic drug, undetermined, initial encounter": 'T43.94XA' from "ICD10CM"
code "T44.0X1A Poisoning by anticholinesterase agents, accidental (unintentional), initial encounter": 'T44.0X1A' from "ICD10CM"
code "T44.0X4A Poisoning by anticholinesterase agents, undetermined, initial encounter": 'T44.0X4A' from "ICD10CM"
code "T44.1X1A Poisoning by other parasympathomimetics [cholinergics], accidental (unintentional), initial encounter": 'T44.1X1A' from "ICD10CM"
code "T44.1X4A Poisoning by other parasympathomimetics [cholinergics], undetermined, initial encounter": 'T44.1X4A' from "ICD10CM"
code "T44.2X1A Poisoning by ganglionic blocking drugs, accidental (unintentional), initial encounter": 'T44.2X1A' from "ICD10CM"
code "T44.2X4A Poisoning by ganglionic blocking drugs, undetermined, initial encounter": 'T44.2X4A' from "ICD10CM"
code "T44.3X1A Poisoning by other parasympatholytics [anticholinergics and antimuscarinics] and spasmolytics, accidental (unintentional), initial encounter": 'T44.3X1A' from "ICD10CM"
code "T44.3X4A Poisoning by other parasympatholytics [anticholinergics and antimuscarinics] and spasmolytics, undetermined, initial encounter": 'T44.3X4A' from "ICD10CM"
code "T44.4X1A Poisoning by predominantly alpha-adrenoreceptor agonists, accidental (unintentional), initial encounter": 'T44.4X1A' from "ICD10CM"
code "T44.4X4A Poisoning by predominantly alpha-adrenoreceptor agonists, undetermined, initial encounter": 'T44.4X4A' from "ICD10CM"
code "T44.5X1A Poisoning by predominantly beta-adrenoreceptor agonists, accidental (unintentional), initial encounter": 'T44.5X1A' from "ICD10CM"
code "T44.5X4A Poisoning by predominantly beta-adrenoreceptor agonists, undetermined, initial encounter": 'T44.5X4A' from "ICD10CM"
code "T44.6X1A Poisoning by alpha-adrenoreceptor antagonists, accidental (unintentional), initial encounter": 'T44.6X1A' from "ICD10CM"
code "T44.6X4A Poisoning by alpha-adrenoreceptor antagonists, undetermined, initial encounter": 'T44.6X4A' from "ICD10CM"
code "T44.7X1A Poisoning by beta-adrenoreceptor antagonists, accidental (unintentional), initial encounter": 'T44.7X1A' from "ICD10CM"
code "T44.7X4A Poisoning by beta-adrenoreceptor antagonists, undetermined, initial encounter": 'T44.7X4A' from "ICD10CM"
code "T44.8X1A Poisoning by centrally-acting and adrenergic-neuron-blocking agents, accidental (unintentional), initial encounter": 'T44.8X1A' from "ICD10CM"
code "T44.8X4A Poisoning by centrally-acting and adrenergic-neuron-blocking agents, undetermined, initial encounter": 'T44.8X4A' from "ICD10CM"
code "T44.901A Poisoning by unspecified drugs primarily affecting the autonomic nervous system, accidental (unintentional), initial encounter": 'T44.901A' from "ICD10CM"
code "T44.904A Poisoning by unspecified drugs primarily affecting the autonomic nervous system, undetermined, initial encounter": 'T44.904A' from "ICD10CM"
code "T44.991A Poisoning by other drug primarily affecting the autonomic nervous system, accidental (unintentional), initial encounter": 'T44.991A' from "ICD10CM"
code "T44.994A Poisoning by other drug primarily affecting the autonomic nervous system, undetermined, initial encounter": 'T44.994A' from "ICD10CM"
code "T45.0X1A Poisoning by antiallergic and antiemetic drugs, accidental (unintentional), initial encounter": 'T45.0X1A' from "ICD10CM"
code "T45.0X4A Poisoning by antiallergic and antiemetic drugs, undetermined, initial encounter": 'T45.0X4A' from "ICD10CM"
code "T45.1X1A Poisoning by antineoplastic and immunosuppressive drugs, accidental (unintentional), initial encounter": 'T45.1X1A' from "ICD10CM"
code "T45.1X4A Poisoning by antineoplastic and immunosuppressive drugs, undetermined, initial encounter": 'T45.1X4A' from "ICD10CM"
code "T45.2X1A Poisoning by vitamins, accidental (unintentional), initial encounter": 'T45.2X1A' from "ICD10CM"
code "T45.2X4A Poisoning by vitamins, undetermined, initial encounter": 'T45.2X4A' from "ICD10CM"
code "T45.3X1A Poisoning by enzymes, accidental (unintentional), initial encounter": 'T45.3X1A' from "ICD10CM"
code "T45.3X4A Poisoning by enzymes, undetermined, initial encounter": 'T45.3X4A' from "ICD10CM"
code "T45.4X1A Poisoning by iron and its compounds, accidental (unintentional), initial encounter": 'T45.4X1A' from "ICD10CM"
code "T45.4X4A Poisoning by iron and its compounds, undetermined, initial encounter": 'T45.4X4A' from "ICD10CM"
code "T45.511A Poisoning by anticoagulants, accidental (unintentional), initial encounter": 'T45.511A' from "ICD10CM"
code "T45.514A Poisoning by anticoagulants, undetermined, initial encounter": 'T45.514A' from "ICD10CM"
code "T45.521A Poisoning by antithrombotic drugs, accidental (unintentional), initial encounter": 'T45.521A' from "ICD10CM"
code "T45.524A Poisoning by antithrombotic drugs, undetermined, initial encounter": 'T45.524A' from "ICD10CM"
code "T45.601A Poisoning by unspecified fibrinolysis-affecting drugs, accidental (unintentional), initial encounter": 'T45.601A' from "ICD10CM"
code "T45.604A Poisoning by unspecified fibrinolysis-affecting drugs, undetermined, initial encounter": 'T45.604A' from "ICD10CM"
code "T45.611A Poisoning by thrombolytic drug, accidental (unintentional), initial encounter": 'T45.611A' from "ICD10CM"
code "T45.614A Poisoning by thrombolytic drug, undetermined, initial encounter": 'T45.614A' from "ICD10CM"
code "T45.621A Poisoning by hemostatic drug, accidental (unintentional), initial encounter": 'T45.621A' from "ICD10CM"
code "T45.624A Poisoning by hemostatic drug, undetermined, initial encounter": 'T45.624A' from "ICD10CM"
code "T45.691A Poisoning by other fibrinolysis-affecting drugs, accidental (unintentional), initial encounter": 'T45.691A' from "ICD10CM"
code "T45.694A Poisoning by other fibrinolysis-affecting drugs, undetermined, initial encounter": 'T45.694A' from "ICD10CM"
code "T45.7X1A Poisoning by anticoagulant antagonists, vitamin K and other coagulants, accidental (unintentional), initial encounter": 'T45.7X1A' from "ICD10CM"
code "T45.7X4A Poisoning by anticoagulant antagonists, vitamin K and other coagulants, undetermined, initial encounter": 'T45.7X4A' from "ICD10CM"
code "T45.8X1A Poisoning by other primarily systemic and hematological agents, accidental (unintentional), initial encounter": 'T45.8X1A' from "ICD10CM"
code "T45.8X4A Poisoning by other primarily systemic and hematological agents, undetermined, initial encounter": 'T45.8X4A' from "ICD10CM"
code "T45.91XA Poisoning by unspecified primarily systemic and hematological agent, accidental (unintentional), initial encounter": 'T45.91XA' from "ICD10CM"
code "T45.94XA Poisoning by unspecified primarily systemic and hematological agent, undetermined, initial encounter": 'T45.94XA' from "ICD10CM"
code "T46.0X1A Poisoning by cardiac-stimulant glycosides and drugs of similar action, accidental (unintentional), initial encounter": 'T46.0X1A' from "ICD10CM"
code "T46.0X4A Poisoning by cardiac-stimulant glycosides and drugs of similar action, undetermined, initial encounter": 'T46.0X4A' from "ICD10CM"
code "T46.1X1A Poisoning by calcium-channel blockers, accidental (unintentional), initial encounter": 'T46.1X1A' from "ICD10CM"
code "T46.1X4A Poisoning by calcium-channel blockers, undetermined, initial encounter": 'T46.1X4A' from "ICD10CM"
code "T46.2X1A Poisoning by other antidysrhythmic drugs, accidental (unintentional), initial encounter": 'T46.2X1A' from "ICD10CM"
code "T46.2X4A Poisoning by other antidysrhythmic drugs, undetermined, initial encounter": 'T46.2X4A' from "ICD10CM"
code "T46.3X1A Poisoning by coronary vasodilators, accidental (unintentional), initial encounter": 'T46.3X1A' from "ICD10CM"
code "T46.3X4A Poisoning by coronary vasodilators, undetermined, initial encounter": 'T46.3X4A' from "ICD10CM"
code "T46.4X1A Poisoning by angiotensin-converting-enzyme inhibitors, accidental (unintentional), initial encounter": 'T46.4X1A' from "ICD10CM"
code "T46.4X4A Poisoning by angiotensin-converting-enzyme inhibitors, undetermined, initial encounter": 'T46.4X4A' from "ICD10CM"
code "T46.5X1A Poisoning by other antihypertensive drugs, accidental (unintentional), initial encounter": 'T46.5X1A' from "ICD10CM"
code "T46.5X4A Poisoning by other antihypertensive drugs, undetermined, initial encounter": 'T46.5X4A' from "ICD10CM"
code "T46.6X1A Poisoning by antihyperlipidemic and antiarteriosclerotic drugs, accidental (unintentional), initial encounter": 'T46.6X1A' from "ICD10CM"
code "T46.6X4A Poisoning by antihyperlipidemic and antiarteriosclerotic drugs, undetermined, initial encounter": 'T46.6X4A' from "ICD10CM"
code "T46.7X1A Poisoning by peripheral vasodilators, accidental (unintentional), initial encounter": 'T46.7X1A' from "ICD10CM"
code "T46.7X4A Poisoning by peripheral vasodilators, undetermined, initial encounter": 'T46.7X4A' from "ICD10CM"
code "T46.8X1A Poisoning by antivaricose drugs, including sclerosing agents, accidental (unintentional), initial encounter": 'T46.8X1A' from "ICD10CM"
code "T46.8X4A Poisoning by antivaricose drugs, including sclerosing agents, undetermined, initial encounter": 'T46.8X4A' from "ICD10CM"
code "T46.901A Poisoning by unspecified agents primarily affecting the cardiovascular system, accidental (unintentional), initial encounter": 'T46.901A' from "ICD10CM"
code "T46.904A Poisoning by unspecified agents primarily affecting the cardiovascular system, undetermined, initial encounter": 'T46.904A' from "ICD10CM"
code "T46.991A Poisoning by other agents primarily affecting the cardiovascular system, accidental (unintentional), initial encounter": 'T46.991A' from "ICD10CM"
code "T46.994A Poisoning by other agents primarily affecting the cardiovascular system, undetermined, initial encounter": 'T46.994A' from "ICD10CM"
code "T47.0X1A Poisoning by histamine H2-receptor blockers, accidental (unintentional), initial encounter": 'T47.0X1A' from "ICD10CM"
code "T47.0X4A Poisoning by histamine H2-receptor blockers, undetermined, initial encounter": 'T47.0X4A' from "ICD10CM"
code "T47.1X1A Poisoning by other antacids and anti-gastric-secretion drugs, accidental (unintentional), initial encounter": 'T47.1X1A' from "ICD10CM"
code "T47.1X4A Poisoning by other antacids and anti-gastric-secretion drugs, undetermined, initial encounter": 'T47.1X4A' from "ICD10CM"
code "T47.2X1A Poisoning by stimulant laxatives, accidental (unintentional), initial encounter": 'T47.2X1A' from "ICD10CM"
code "T47.2X4A Poisoning by stimulant laxatives, undetermined, initial encounter": 'T47.2X4A' from "ICD10CM"
code "T47.3X1A Poisoning by saline and osmotic laxatives, accidental (unintentional), initial encounter": 'T47.3X1A' from "ICD10CM"
code "T47.3X4A Poisoning by saline and osmotic laxatives, undetermined, initial encounter": 'T47.3X4A' from "ICD10CM"
code "T47.4X1A Poisoning by other laxatives, accidental (unintentional), initial encounter": 'T47.4X1A' from "ICD10CM"
code "T47.4X4A Poisoning by other laxatives, undetermined, initial encounter": 'T47.4X4A' from "ICD10CM"
code "T47.5X1A Poisoning by digestants, accidental (unintentional), initial encounter": 'T47.5X1A' from "ICD10CM"
code "T47.5X4A Poisoning by digestants, undetermined, initial encounter": 'T47.5X4A' from "ICD10CM"
code "T47.6X1A Poisoning by antidiarrheal drugs, accidental (unintentional), initial encounter": 'T47.6X1A' from "ICD10CM"
code "T47.6X4A Poisoning by antidiarrheal drugs, undetermined, initial encounter": 'T47.6X4A' from "ICD10CM"
code "T47.7X1A Poisoning by emetics, accidental (unintentional), initial encounter": 'T47.7X1A' from "ICD10CM"
code "T47.7X4A Poisoning by emetics, undetermined, initial encounter": 'T47.7X4A' from "ICD10CM"
code "T47.8X1A Poisoning by other agents primarily affecting gastrointestinal system, accidental (unintentional), initial encounter": 'T47.8X1A' from "ICD10CM"
code "T47.8X4A Poisoning by other agents primarily affecting gastrointestinal system, undetermined, initial encounter": 'T47.8X4A' from "ICD10CM"
code "T47.91XA Poisoning by unspecified agents primarily affecting the gastrointestinal system, accidental (unintentional), initial encounter": 'T47.91XA' from "ICD10CM"
code "T47.94XA Poisoning by unspecified agents primarily affecting the gastrointestinal system, undetermined, initial encounter": 'T47.94XA' from "ICD10CM"
code "T48.0X1A Poisoning by oxytocic drugs, accidental (unintentional), initial encounter": 'T48.0X1A' from "ICD10CM"
code "T48.0X4A Poisoning by oxytocic drugs, undetermined, initial encounter": 'T48.0X4A' from "ICD10CM"
code "T48.1X1A Poisoning by skeletal muscle relaxants [neuromuscular blocking agents], accidental (unintentional), initial encounter": 'T48.1X1A' from "ICD10CM"
code "T48.1X4A Poisoning by skeletal muscle relaxants [neuromuscular blocking agents], undetermined, initial encounter": 'T48.1X4A' from "ICD10CM"
code "T48.201A Poisoning by unspecified drugs acting on muscles, accidental (unintentional), initial encounter": 'T48.201A' from "ICD10CM"
code "T48.204A Poisoning by unspecified drugs acting on muscles, undetermined, initial encounter": 'T48.204A' from "ICD10CM"
code "T48.291A Poisoning by other drugs acting on muscles, accidental (unintentional), initial encounter": 'T48.291A' from "ICD10CM"
code "T48.294A Poisoning by other drugs acting on muscles, undetermined, initial encounter": 'T48.294A' from "ICD10CM"
code "T48.3X1A Poisoning by antitussives, accidental (unintentional), initial encounter": 'T48.3X1A' from "ICD10CM"
code "T48.3X4A Poisoning by antitussives, undetermined, initial encounter": 'T48.3X4A' from "ICD10CM"
code "T48.4X1A Poisoning by expectorants, accidental (unintentional), initial encounter": 'T48.4X1A' from "ICD10CM"
code "T48.4X4A Poisoning by expectorants, undetermined, initial encounter": 'T48.4X4A' from "ICD10CM"
code "T48.5X1A Poisoning by other anti-common-cold drugs, accidental (unintentional), initial encounter": 'T48.5X1A' from "ICD10CM"
code "T48.5X4A Poisoning by other anti-common-cold drugs, undetermined, initial encounter": 'T48.5X4A' from "ICD10CM"
code "T48.6X1A Poisoning by antiasthmatics, accidental (unintentional), initial encounter": 'T48.6X1A' from "ICD10CM"
code "T48.6X4A Poisoning by antiasthmatics, undetermined, initial encounter": 'T48.6X4A' from "ICD10CM"
code "T48.901A Poisoning by unspecified agents primarily acting on the respiratory system, accidental (unintentional), initial encounter": 'T48.901A' from "ICD10CM"
code "T48.904A Poisoning by unspecified agents primarily acting on the respiratory system, undetermined, initial encounter": 'T48.904A' from "ICD10CM"
code "T48.991A Poisoning by other agents primarily acting on the respiratory system, accidental (unintentional), initial encounter": 'T48.991A' from "ICD10CM"
code "T48.994A Poisoning by other agents primarily acting on the respiratory system, undetermined, initial encounter": 'T48.994A' from "ICD10CM"
code "T49.0X1A Poisoning by local antifungal, anti-infective and anti-inflammatory drugs, accidental (unintentional), initial encounter": 'T49.0X1A' from "ICD10CM"
code "T49.0X4A Poisoning by local antifungal, anti-infective and anti-inflammatory drugs, undetermined, initial encounter": 'T49.0X4A' from "ICD10CM"
code "T49.1X1A Poisoning by antipruritics, accidental (unintentional), initial encounter": 'T49.1X1A' from "ICD10CM"
code "T49.1X4A Poisoning by antipruritics, undetermined, initial encounter": 'T49.1X4A' from "ICD10CM"
code "T49.2X1A Poisoning by local astringents and local detergents, accidental (unintentional), initial encounter": 'T49.2X1A' from "ICD10CM"
code "T49.2X4A Poisoning by local astringents and local detergents, undetermined, initial encounter": 'T49.2X4A' from "ICD10CM"
code "T49.3X1A Poisoning by emollients, demulcents and protectants, accidental (unintentional), initial encounter": 'T49.3X1A' from "ICD10CM"
code "T49.3X4A Poisoning by emollients, demulcents and protectants, undetermined, initial encounter": 'T49.3X4A' from "ICD10CM"
code "T49.4X1A Poisoning by keratolytics, keratoplastics, and other hair treatment drugs and preparations, accidental (unintentional), initial encounter": 'T49.4X1A' from "ICD10CM"
code "T49.4X4A Poisoning by keratolytics, keratoplastics, and other hair treatment drugs and preparations, undetermined, initial encounter": 'T49.4X4A' from "ICD10CM"
code "T49.5X1A Poisoning by ophthalmological drugs and preparations, accidental (unintentional), initial encounter": 'T49.5X1A' from "ICD10CM"
code "T49.5X4A Poisoning by ophthalmological drugs and preparations, undetermined, initial encounter": 'T49.5X4A' from "ICD10CM"
code "T49.6X1A Poisoning by otorhinolaryngological drugs and preparations, accidental (unintentional), initial encounter": 'T49.6X1A' from "ICD10CM"
code "T49.6X4A Poisoning by otorhinolaryngological drugs and preparations, undetermined, initial encounter": 'T49.6X4A' from "ICD10CM"
code "T49.7X1A Poisoning by dental drugs, topically applied, accidental (unintentional), initial encounter": 'T49.7X1A' from "ICD10CM"
code "T49.7X4A Poisoning by dental drugs, topically applied, undetermined, initial encounter": 'T49.7X4A' from "ICD10CM"
code "T49.8X1A Poisoning by other topical agents, accidental (unintentional), initial encounter": 'T49.8X1A' from "ICD10CM"
code "T49.8X4A Poisoning by other topical agents, undetermined, initial encounter": 'T49.8X4A' from "ICD10CM"
code "T49.91XA Poisoning by unspecified topical agent, accidental (unintentional), initial encounter": 'T49.91XA' from "ICD10CM"
code "T49.94XA Poisoning by unspecified topical agent, undetermined, initial encounter": 'T49.94XA' from "ICD10CM"
code "T50.0X1A Poisoning by mineralocorticoids and their antagonists, accidental (unintentional), initial encounter": 'T50.0X1A' from "ICD10CM"
code "T50.0X4A Poisoning by mineralocorticoids and their antagonists, undetermined, initial encounter": 'T50.0X4A' from "ICD10CM"
code "T50.1X1A Poisoning by loop [high-ceiling] diuretics, accidental (unintentional), initial encounter": 'T50.1X1A' from "ICD10CM"
code "T50.1X4A Poisoning by loop [high-ceiling] diuretics, undetermined, initial encounter": 'T50.1X4A' from "ICD10CM"
code "T50.2X1A Poisoning by carbonic-anhydrase inhibitors, benzothiadiazides and other diuretics, accidental (unintentional), initial encounter": 'T50.2X1A' from "ICD10CM"
code "T50.2X4A Poisoning by carbonic-anhydrase inhibitors, benzothiadiazides and other diuretics, undetermined, initial encounter": 'T50.2X4A' from "ICD10CM"
code "T50.3X1A Poisoning by electrolytic, caloric and water-balance agents, accidental (unintentional), initial encounter": 'T50.3X1A' from "ICD10CM"
code "T50.3X4A Poisoning by electrolytic, caloric and water-balance agents, undetermined, initial encounter": 'T50.3X4A' from "ICD10CM"
code "T50.4X1A Poisoning by drugs affecting uric acid metabolism, accidental (unintentional), initial encounter": 'T50.4X1A' from "ICD10CM"
code "T50.4X4A Poisoning by drugs affecting uric acid metabolism, undetermined, initial encounter": 'T50.4X4A' from "ICD10CM"
code "T50.5X1A Poisoning by appetite depressants, accidental (unintentional), initial encounter": 'T50.5X1A' from "ICD10CM"
code "T50.5X4A Poisoning by appetite depressants, undetermined, initial encounter": 'T50.5X4A' from "ICD10CM"
code "T50.6X1A Poisoning by antidotes and chelating agents, accidental (unintentional), initial encounter": 'T50.6X1A' from "ICD10CM"
code "T50.6X4A Poisoning by antidotes and chelating agents, undetermined, initial encounter": 'T50.6X4A' from "ICD10CM"
code "T50.7X1A Poisoning by analeptics and opioid receptor antagonists, accidental (unintentional), initial encounter": 'T50.7X1A' from "ICD10CM"
code "T50.7X4A Poisoning by analeptics and opioid receptor antagonists, undetermined, initial encounter": 'T50.7X4A' from "ICD10CM"
code "T50.8X1A Poisoning by diagnostic agents, accidental (unintentional), initial encounter": 'T50.8X1A' from "ICD10CM"
code "T50.8X4A Poisoning by diagnostic agents, undetermined, initial encounter": 'T50.8X4A' from "ICD10CM"
code "T50.901A Poisoning by unspecified drugs, medicaments and biological substances, accidental (unintentional), initial encounter": 'T50.901A' from "ICD10CM"
code "T50.904A Poisoning by unspecified drugs, medicaments and biological substances, undetermined, initial encounter": 'T50.904A' from "ICD10CM"
code "T50.911A Poisoning by multiple unspecified drugs, medicaments and biological substances, accidental (unintentional), initial encounter": 'T50.911A' from "ICD10CM"
code "T50.914A Poisoning by multiple unspecified drugs, medicaments and biological substances, undetermined, initial encounter": 'T50.914A' from "ICD10CM"
code "T50.991A Poisoning by other drugs, medicaments and biological substances, accidental (unintentional), initial encounter": 'T50.991A' from "ICD10CM"
code "T50.994A Poisoning by other drugs, medicaments and biological substances, undetermined, initial encounter": 'T50.994A' from "ICD10CM"
code "T50.A11A Poisoning by pertussis vaccine, including combinations with a pertussis component, accidental (unintentional), initial encounter": 'T50.A11A' from "ICD10CM"
code "T50.A14A Poisoning by pertussis vaccine, including combinations with a pertussis component, undetermined, initial encounter": 'T50.A14A' from "ICD10CM"
code "T50.A21A Poisoning by mixed bacterial vaccines without a pertussis component, accidental (unintentional), initial encounter": 'T50.A21A' from "ICD10CM"
code "T50.A24A Poisoning by mixed bacterial vaccines without a pertussis component, undetermined, initial encounter": 'T50.A24A' from "ICD10CM"
code "T50.A91A Poisoning by other bacterial vaccines, accidental (unintentional), initial encounter": 'T50.A91A' from "ICD10CM"
code "T50.A94A Poisoning by other bacterial vaccines, undetermined, initial encounter": 'T50.A94A' from "ICD10CM"
code "T50.B11A Poisoning by smallpox vaccines, accidental (unintentional), initial encounter": 'T50.B11A' from "ICD10CM"
code "T50.B14A Poisoning by smallpox vaccines, undetermined, initial encounter": 'T50.B14A' from "ICD10CM"
code "T50.B91A Poisoning by other viral vaccines, accidental (unintentional), initial encounter": 'T50.B91A' from "ICD10CM"
code "T50.B94A Poisoning by other viral vaccines, undetermined, initial encounter": 'T50.B94A' from "ICD10CM"
code "T50.Z11A Poisoning by immunoglobulin, accidental (unintentional), initial encounter": 'T50.Z11A' from "ICD10CM"
code "T50.Z14A Poisoning by immunoglobulin, undetermined, initial encounter": 'T50.Z14A' from "ICD10CM"
code "T50.Z91A Poisoning by other vaccines and biological substances, accidental (unintentional), initial encounter": 'T50.Z91A' from "ICD10CM"
code "T50.Z94A Poisoning by other vaccines and biological substances, undetermined, initial encounter": 'T50.Z94A' from "ICD10CM"
concept "Overdose": {
  "T36.0X1A Poisoning by penicillins, accidental (unintentional), initial encounter",
  "T36.0X4A Poisoning by penicillins, undetermined, initial encounter",
  "T36.1X1A Poisoning by cephalosporins and other beta-lactam antibiotics, accidental (unintentional), initial encounter",
  "T36.1X4A Poisoning by cephalosporins and other beta-lactam antibiotics, undetermined, initial encounter",
  "T36.2X1A Poisoning by chloramphenicol group, accidental (unintentional), initial encounter",
  "T36.2X4A Poisoning by chloramphenicol group, undetermined, initial encounter",
  "T36.3X1A Poisoning by macrolides, accidental (unintentional), initial encounter",
  "T36.3X4A Poisoning by macrolides, undetermined, initial encounter",
  "T36.4X1A Poisoning by tetracyclines, accidental (unintentional), initial encounter",
  "T36.4X4A Poisoning by tetracyclines, undetermined, initial encounter",
  "T36.5X1A Poisoning by aminoglycosides, accidental (unintentional), initial encounter",
  "T36.5X4A Poisoning by aminoglycosides, undetermined, initial encounter",
  "T36.6X1A Poisoning by rifampicins, accidental (unintentional), initial encounter",
  "T36.6X4A Poisoning by rifampicins, undetermined, initial encounter",
  "T36.7X1A Poisoning by antifungal antibiotics, systemically used, accidental (unintentional), initial encounter",
  "T36.7X4A Poisoning by antifungal antibiotics, systemically used, undetermined, initial encounter",
  "T36.8X1A Poisoning by other systemic antibiotics, accidental (unintentional), initial encounter",
  "T36.8X4A Poisoning by other systemic antibiotics, undetermined, initial encounter",
  "T36.91XA Poisoning by unspecified systemic antibiotic, accidental (unintentional), initial encounter",
  "T36.94XA Poisoning by unspecified systemic antibiotic, undetermined, initial encounter",
  "T37.0X1A Poisoning by sulfonamides, accidental (unintentional), initial encounter",
  "T37.0X4A Poisoning by sulfonamides, undetermined, initial encounter",
  "T37.1X1A Poisoning by antimycobacterial drugs, accidental (unintentional), initial encounter",
  "T37.1X4A Poisoning by antimycobacterial drugs, undetermined, initial encounter",
  "T37.2X1A Poisoning by antimalarials and drugs acting on other blood protozoa, accidental (unintentional), initial encounter",
  "T37.2X4A Poisoning by antimalarials and drugs acting on other blood protozoa, undetermined, initial encounter",
  "T37.3X1A Poisoning by other antiprotozoal drugs, accidental (unintentional), initial encounter",
  "T37.3X4A Poisoning by other antiprotozoal drugs, undetermined, initial encounter",
  "T37.4X1A Poisoning by anthelminthics, accidental (unintentional), initial encounter",
  "T37.4X4A Poisoning by anthelminthics, undetermined, initial encounter",
  "T37.5X1A Poisoning by antiviral drugs, accidental (unintentional), initial encounter",
  "T37.5X4A Poisoning by antiviral drugs, undetermined, initial encounter",
  "T37.8X1A Poisoning by other specified systemic anti-infectives and antiparasitics, accidental (unintentional), initial encounter",
  "T37.8X4A Poisoning by other specified systemic anti-infectives and antiparasitics, undetermined, initial encounter",
  "T37.91XA Poisoning by unspecified systemic anti-infective and antiparasitics, accidental (unintentional), initial encounter",
  "T37.94XA Poisoning by unspecified systemic anti-infective and antiparasitics, undetermined, initial encounter",
  "T38.0X1A Poisoning by glucocorticoids and synthetic analogues, accidental (unintentional), initial encounter",
  "T38.0X4A Poisoning by glucocorticoids and synthetic analogues, undetermined, initial encounter",
  "T38.1X1A Poisoning by thyroid hormones and substitutes, accidental (unintentional), initial encounter",
  "T38.1X4A Poisoning by thyroid hormones and substitutes, undetermined, initial encounter",
  "T38.2X1A Poisoning by antithyroid drugs, accidental (unintentional), initial encounter",
  "T38.2X4A Poisoning by antithyroid drugs, undetermined, initial encounter",
  "T38.3X1A Poisoning by insulin and oral hypoglycemic [antidiabetic] drugs, accidental (unintentional), initial encounter",
  "T38.3X4A Poisoning by insulin and oral hypoglycemic [antidiabetic] drugs, undetermined, initial encounter",
  "T38.4X1A Poisoning by oral contraceptives, accidental (unintentional), initial encounter",
  "T38.4X4A Poisoning by oral contraceptives, undetermined, initial encounter",
  "T38.5X1A Poisoning by other estrogens and progestogens, accidental (unintentional), initial encounter",
  "T38.5X4A Poisoning by other estrogens and progestogens, undetermined, initial encounter",
  "T38.6X1A Poisoning by antigonadotrophins, antiestrogens, antiandrogens, not elsewhere classified, accidental (unintentional), initial encounter",
  "T38.6X4A Poisoning by antigonadotrophins, antiestrogens, antiandrogens, not elsewhere classified, undetermined, initial encounter",
  "T38.7X1A Poisoning by androgens and anabolic congeners, accidental (unintentional), initial encounter",
  "T38.7X4A Poisoning by androgens and anabolic congeners, undetermined, initial encounter",
  "T38.801A Poisoning by unspecified hormones and synthetic substitutes, accidental (unintentional), initial encounter",
  "T38.804A Poisoning by unspecified hormones and synthetic substitutes, undetermined, initial encounter",
  "T38.811A Poisoning by anterior pituitary [adenohypophyseal] hormones, accidental (unintentional), initial encounter",
  "T38.814A Poisoning by anterior pituitary [adenohypophyseal] hormones, undetermined, initial encounter",
  "T38.891A Poisoning by other hormones and synthetic substitutes, accidental (unintentional), initial encounter",
  "T38.894A Poisoning by other hormones and synthetic substitutes, undetermined, initial encounter",
  "T38.901A Poisoning by unspecified hormone antagonists, accidental (unintentional), initial encounter",
  "T38.904A Poisoning by unspecified hormone antagonists, undetermined, initial encounter",
  "T38.991A Poisoning by other hormone antagonists, accidental (unintentional), initial encounter",
  "T38.994A Poisoning by other hormone antagonists, undetermined, initial encounter",
  "T39.011A Poisoning by aspirin, accidental (unintentional), initial encounter",
  "T39.014A Poisoning by aspirin, undetermined, initial encounter",
  "T39.091A Poisoning by salicylates, accidental (unintentional), initial encounter",
  "T39.094A Poisoning by salicylates, undetermined, initial encounter",
  "T39.1X1A Poisoning by 4-Aminophenol derivatives, accidental (unintentional), initial encounter",
  "T39.1X4A Poisoning by 4-Aminophenol derivatives, undetermined, initial encounter",
  "T39.2X1A Poisoning by pyrazolone derivatives, accidental (unintentional), initial encounter",
  "T39.2X4A Poisoning by pyrazolone derivatives, undetermined, initial encounter",
  "T39.311A Poisoning by propionic acid derivatives, accidental (unintentional), initial encounter",
  "T39.314A Poisoning by propionic acid derivatives, undetermined, initial encounter",
  "T39.391A Poisoning by other nonsteroidal anti-inflammatory drugs [NSAID], accidental (unintentional), initial encounter",
  "T39.394A Poisoning by other nonsteroidal anti-inflammatory drugs [NSAID], undetermined, initial encounter",
  "T39.4X1A Poisoning by antirheumatics, not elsewhere classified, accidental (unintentional), initial encounter",
  "T39.4X4A Poisoning by antirheumatics, not elsewhere classified, undetermined, initial encounter",
  "T39.8X1A Poisoning by other nonopioid analgesics and antipyretics, not elsewhere classified, accidental (unintentional), initial encounter",
  "T39.8X4A Poisoning by other nonopioid analgesics and antipyretics, not elsewhere classified, undetermined, initial encounter",
  "T39.91XA Poisoning by unspecified nonopioid analgesic, antipyretic and antirheumatic, accidental (unintentional), initial encounter",
  "T39.94XA Poisoning by unspecified nonopioid analgesic, antipyretic and antirheumatic, undetermined, initial encounter",
  "T40.0X1A Poisoning by opium, accidental (unintentional), initial encounter",
  "T40.0X4A Poisoning by opium, undetermined, initial encounter",
  "T40.1X1A Poisoning by heroin, accidental (unintentional), initial encounter",
  "T40.1X4A Poisoning by heroin, undetermined, initial encounter",
  "T40.2X1A Poisoning by other opioids, accidental (unintentional), initial encounter",
  "T40.2X4A Poisoning by other opioids, undetermined, initial encounter",
  "T40.3X1A Poisoning by methadone, accidental (unintentional), initial encounter",
  "T40.3X4A Poisoning by methadone, undetermined, initial encounter",
  "T40.411A Poisoning by fentanyl or fentanyl analogs, accidental (unintentional), initial encounter",
  "T40.414A Poisoning by fentanyl or fentanyl analogs, undetermined, initial encounter",
  "T40.421A Poisoning by tramadol, accidental (unintentional), initial encounter",
  "T40.424A Poisoning by tramadol, undetermined, initial encounter",
  "T40.491A Poisoning by other synthetic narcotics, accidental (unintentional), initial encounter",
  "T40.494A Poisoning by other synthetic narcotics, undetermined, initial encounter",
  "T40.5X1A Poisoning by cocaine, accidental (unintentional), initial encounter",
  "T40.5X4A Poisoning by cocaine, undetermined, initial encounter",
  "T40.601A Poisoning by unspecified narcotics, accidental (unintentional), initial encounter",
  "T40.604A Poisoning by unspecified narcotics, undetermined, initial encounter",
  "T40.691A Poisoning by other narcotics, accidental (unintentional), initial encounter",
  "T40.694A Poisoning by other narcotics, undetermined, initial encounter",
  "T40.711A Poisoning by cannabis, accidental (unintentional), initial encounter",
  "T40.714A Poisoning by cannabis, undetermined, initial encounter",
  "T40.721A Poisoning by synthetic cannabinoids, accidental (unintentional), initial encounter",
  "T40.724A Poisoning by synthetic cannabinoids, undetermined, initial encounter",
  "T40.8X1A Poisoning by lysergide [LSD], accidental (unintentional), initial encounter",
  "T40.8X4A Poisoning by lysergide [LSD], undetermined, initial encounter",
  "T40.901A Poisoning by unspecified psychodysleptics [hallucinogens], accidental (unintentional), initial encounter",
  "T40.904A Poisoning by unspecified psychodysleptics [hallucinogens], undetermined, initial encounter",
  "T40.991A Poisoning by other psychodysleptics [hallucinogens], accidental (unintentional), initial encounter",
  "T40.994A Poisoning by other psychodysleptics [hallucinogens], undetermined, initial encounter",
  "T41.0X1A Poisoning by inhaled anesthetics, accidental (unintentional), initial encounter",
  "T41.0X4A Poisoning by inhaled anesthetics, undetermined, initial encounter",
  "T41.1X1A Poisoning by intravenous anesthetics, accidental (unintentional), initial encounter",
  "T41.1X4A Poisoning by intravenous anesthetics, undetermined, initial encounter",
  "T41.201A Poisoning by unspecified general anesthetics, accidental (unintentional), initial encounter",
  "T41.204A Poisoning by unspecified general anesthetics, undetermined, initial encounter",
  "T41.291A Poisoning by other general anesthetics, accidental (unintentional), initial encounter",
  "T41.294A Poisoning by other general anesthetics, undetermined, initial encounter",
  "T41.3X1A Poisoning by local anesthetics, accidental (unintentional), initial encounter",
  "T41.3X4A Poisoning by local anesthetics, undetermined, initial encounter",
  "T41.41XA Poisoning by unspecified anesthetic, accidental (unintentional), initial encounter",
  "T41.44XA Poisoning by unspecified anesthetic, undetermined, initial encounter",
  "T41.5X1A Poisoning by therapeutic gases, accidental (unintentional), initial encounter",
  "T41.5X4A Poisoning by therapeutic gases, undetermined, initial encounter",
  "T42.0X1A Poisoning by hydantoin derivatives, accidental (unintentional), initial encounter",
  "T42.0X4A Poisoning by hydantoin derivatives, undetermined, initial encounter",
  "T42.1X1A Poisoning by iminostilbenes, accidental (unintentional), initial encounter",
  "T42.1X4A Poisoning by iminostilbenes, undetermined, initial encounter",
  "T42.2X1A Poisoning by succinimides and oxazolidinediones, accidental (unintentional), initial encounter",
  "T42.2X4A Poisoning by succinimides and oxazolidinediones, undetermined, initial encounter",
  "T42.3X1A Poisoning by barbiturates, accidental (unintentional), initial encounter",
  "T42.3X4A Poisoning by barbiturates, undetermined, initial encounter",
  "T42.4X1A Poisoning by benzodiazepines, accidental (unintentional), initial encounter",
  "T42.4X4A Poisoning by benzodiazepines, undetermined, initial encounter",
  "T42.5X1A Poisoning by mixed antiepileptics, accidental (unintentional), initial encounter",
  "T42.5X4A Poisoning by mixed antiepileptics, undetermined, initial encounter",
  "T42.6X1A Poisoning by other antiepileptic and sedative-hypnotic drugs, accidental (unintentional), initial encounter",
  "T42.6X4A Poisoning by other antiepileptic and sedative-hypnotic drugs, undetermined, initial encounter",
  "T42.71XA Poisoning by unspecified antiepileptic and sedative-hypnotic drugs, accidental (unintentional), initial encounter",
  "T42.74XA Poisoning by unspecified antiepileptic and sedative-hypnotic drugs, undetermined, initial encounter",
  "T42.8X1A Poisoning by antiparkinsonism drugs and other central muscle-tone depressants, accidental (unintentional), initial encounter",
  "T42.8X4A Poisoning by antiparkinsonism drugs and other central muscle-tone depressants, undetermined, initial encounter",
  "T43.011A Poisoning by tricyclic antidepressants, accidental (unintentional), initial encounter",
  "T43.014A Poisoning by tricyclic antidepressants, undetermined, initial encounter",
  "T43.021A Poisoning by tetracyclic antidepressants, accidental (unintentional), initial encounter",
  "T43.024A Poisoning by tetracyclic antidepressants, undetermined, initial encounter",
  "T43.1X1A Poisoning by monoamine-oxidase-inhibitor antidepressants, accidental (unintentional), initial encounter",
  "T43.1X4A Poisoning by monoamine-oxidase-inhibitor antidepressants, undetermined, initial encounter",
  "T43.201A Poisoning by unspecified antidepressants, accidental (unintentional), initial encounter",
  "T43.204A Poisoning by unspecified antidepressants, undetermined, initial encounter",
  "T43.211A Poisoning by selective serotonin and norepinephrine reuptake inhibitors, accidental (unintentional), initial encounter",
  "T43.214A Poisoning by selective serotonin and norepinephrine reuptake inhibitors, undetermined, initial encounter",
  "T43.221A Poisoning by selective serotonin reuptake inhibitors, accidental (unintentional), initial encounter",
  "T43.224A Poisoning by selective serotonin reuptake inhibitors, undetermined, initial encounter",
  "T43.291A Poisoning by other antidepressants, accidental (unintentional), initial encounter",
  "T43.294A Poisoning by other antidepressants, undetermined, initial encounter",
  "T43.3X1A Poisoning by phenothiazine antipsychotics and neuroleptics, accidental (unintentional), initial encounter",
  "T43.3X4A Poisoning by phenothiazine antipsychotics and neuroleptics, undetermined, initial encounter",
  "T43.4X1A Poisoning by butyrophenone and thiothixene neuroleptics, accidental (unintentional), initial encounter",
  "T43.4X4A Poisoning by butyrophenone and thiothixene neuroleptics, undetermined, initial encounter",
  "T43.501A Poisoning by unspecified antipsychotics and neuroleptics, accidental (unintentional), initial encounter",
  "T43.504A Poisoning by unspecified antipsychotics and neuroleptics, undetermined, initial encounter",
  "T43.591A Poisoning by other antipsychotics and neuroleptics, accidental (unintentional), initial encounter",
  "T43.594A Poisoning by other antipsychotics and neuroleptics, undetermined, initial encounter",
  "T43.601A Poisoning by unspecified psychostimulants, accidental (unintentional), initial encounter",
  "T43.604A Poisoning by unspecified psychostimulants, undetermined, initial encounter",
  "T43.611A Poisoning by caffeine, accidental (unintentional), initial encounter",
  "T43.614A Poisoning by caffeine, undetermined, initial encounter",
  "T43.621A Poisoning by amphetamines, accidental (unintentional), initial encounter",
  "T43.624A Poisoning by amphetamines, undetermined, initial encounter",
  "T43.631A Poisoning by methylphenidate, accidental (unintentional), initial encounter",
  "T43.634A Poisoning by methylphenidate, undetermined, initial encounter",
  "T43.641A Poisoning by ecstasy, accidental (unintentional), initial encounter",
  "T43.644A Poisoning by ecstasy, undetermined, initial encounter",
  "T43.651A Poisoning by methamphetamines accidental (unintentional), initial encounter",
  "T43.654A Poisoning by methamphetamines, undetermined, initial encounter",
  "T43.691A Poisoning by other psychostimulants, accidental (unintentional), initial encounter",
  "T43.694A Poisoning by other psychostimulants, undetermined, initial encounter",
  "T43.8X1A Poisoning by other psychotropic drugs, accidental (unintentional), initial encounter",
  "T43.8X4A Poisoning by other psychotropic drugs, undetermined, initial encounter",
  "T43.91XA Poisoning by unspecified psychotropic drug, accidental (unintentional), initial encounter",
  "T43.94XA Poisoning by unspecified psychotropic drug, undetermined, initial encounter",
  "T44.0X1A Poisoning by anticholinesterase agents, accidental (unintentional), initial encounter",
  "T44.0X4A Poisoning by anticholinesterase agents, undetermined, initial encounter",
  "T44.1X1A Poisoning by other parasympathomimetics [cholinergics], accidental (unintentional), initial encounter",
  "T44.1X4A Poisoning by other parasympathomimetics [cholinergics], undetermined, initial encounter",
  "T44.2X1A Poisoning by ganglionic blocking drugs, accidental (unintentional), initial encounter",
  "T44.2X4A Poisoning by ganglionic blocking drugs, undetermined, initial encounter",
  "T44.3X1A Poisoning by other parasympatholytics [anticholinergics and antimuscarinics] and spasmolytics, accidental (unintentional), initial encounter",
  "T44.3X4A Poisoning by other parasympatholytics [anticholinergics and antimuscarinics] and spasmolytics, undetermined, initial encounter",
  "T44.4X1A Poisoning by predominantly alpha-adrenoreceptor agonists, accidental (unintentional), initial encounter",
  "T44.4X4A Poisoning by predominantly alpha-adrenoreceptor agonists, undetermined, initial encounter",
  "T44.5X1A Poisoning by predominantly beta-adrenoreceptor agonists, accidental (unintentional), initial encounter",
  "T44.5X4A Poisoning by predominantly beta-adrenoreceptor agonists, undetermined, initial encounter",
  "T44.6X1A Poisoning by alpha-adrenoreceptor antagonists, accidental (unintentional), initial encounter",
  "T44.6X4A Poisoning by alpha-adrenoreceptor antagonists, undetermined, initial encounter",
  "T44.7X1A Poisoning by beta-adrenoreceptor antagonists, accidental (unintentional), initial encounter",
  "T44.7X4A Poisoning by beta-adrenoreceptor antagonists, undetermined, initial encounter",
  "T44.8X1A Poisoning by centrally-acting and adrenergic-neuron-blocking agents, accidental (unintentional), initial encounter",
  "T44.8X4A Poisoning by centrally-acting and adrenergic-neuron-blocking agents, undetermined, initial encounter",
  "T44.901A Poisoning by unspecified drugs primarily affecting the autonomic nervous system, accidental (unintentional), initial encounter",
  "T44.904A Poisoning by unspecified drugs primarily affecting the autonomic nervous system, undetermined, initial encounter",
  "T44.991A Poisoning by other drug primarily affecting the autonomic nervous system, accidental (unintentional), initial encounter",
  "T44.994A Poisoning by other drug primarily affecting the autonomic nervous system, undetermined, initial encounter",
  "T45.0X1A Poisoning by antiallergic and antiemetic drugs, accidental (unintentional), initial encounter",
  "T45.0X4A Poisoning by antiallergic and antiemetic drugs, undetermined, initial encounter",
  "T45.1X1A Poisoning by antineoplastic and immunosuppressive drugs, accidental (unintentional), initial encounter",
  "T45.1X4A Poisoning by antineoplastic and immunosuppressive drugs, undetermined, initial encounter",
  "T45.2X1A Poisoning by vitamins, accidental (unintentional), initial encounter",
  "T45.2X4A Poisoning by vitamins, undetermined, initial encounter",
  "T45.3X1A Poisoning by enzymes, accidental (unintentional), initial encounter",
  "T45.3X4A Poisoning by enzymes, undetermined, initial encounter",
  "T45.4X1A Poisoning by iron and its compounds, accidental (unintentional), initial encounter",
  "T45.4X4A Poisoning by iron and its compounds, undetermined, initial encounter",
  "T45.511A Poisoning by anticoagulants, accidental (unintentional), initial encounter",
  "T45.514A Poisoning by anticoagulants, undetermined, initial encounter",
  "T45.521A Poisoning by antithrombotic drugs, accidental (unintentional), initial encounter",
  "T45.524A Poisoning by antithrombotic drugs, undetermined, initial encounter",
  "T45.601A Poisoning by unspecified fibrinolysis-affecting drugs, accidental (unintentional), initial encounter",
  "T45.604A Poisoning by unspecified fibrinolysis-affecting drugs, undetermined, initial encounter",
  "T45.611A Poisoning by thrombolytic drug, accidental (unintentional), initial encounter",
  "T45.614A Poisoning by thrombolytic drug, undetermined, initial encounter",
  "T45.621A Poisoning by hemostatic drug, accidental (unintentional), initial encounter",
  "T45.624A Poisoning by hemostatic drug, undetermined, initial encounter",
  "T45.691A Poisoning by other fibrinolysis-affecting drugs, accidental (unintentional), initial encounter",
  "T45.694A Poisoning by other fibrinolysis-affecting drugs, undetermined, initial encounter",
  "T45.7X1A Poisoning by anticoagulant antagonists, vitamin K and other coagulants, accidental (unintentional), initial encounter",
  "T45.7X4A Poisoning by anticoagulant antagonists, vitamin K and other coagulants, undetermined, initial encounter",
  "T45.8X1A Poisoning by other primarily systemic and hematological agents, accidental (unintentional), initial encounter",
  "T45.8X4A Poisoning by other primarily systemic and hematological agents, undetermined, initial encounter",
  "T45.91XA Poisoning by unspecified primarily systemic and hematological agent, accidental (unintentional), initial encounter",
  "T45.94XA Poisoning by unspecified primarily systemic and hematological agent, undetermined, initial encounter",
  "T46.0X1A Poisoning by cardiac-stimulant glycosides and drugs of similar action, accidental (unintentional), initial encounter",
  "T46.0X4A Poisoning by cardiac-stimulant glycosides and drugs of similar action, undetermined, initial encounter",
  "T46.1X1A Poisoning by calcium-channel blockers, accidental (unintentional), initial encounter",
  "T46.1X4A Poisoning by calcium-channel blockers, undetermined, initial encounter",
  "T46.2X1A Poisoning by other antidysrhythmic drugs, accidental (unintentional), initial encounter",
  "T46.2X4A Poisoning by other antidysrhythmic drugs, undetermined, initial encounter",
  "T46.3X1A Poisoning by coronary vasodilators, accidental (unintentional), initial encounter",
  "T46.3X4A Poisoning by coronary vasodilators, undetermined, initial encounter",
  "T46.4X1A Poisoning by angiotensin-converting-enzyme inhibitors, accidental (unintentional), initial encounter",
  "T46.4X4A Poisoning by angiotensin-converting-enzyme inhibitors, undetermined, initial encounter",
  "T46.5X1A Poisoning by other antihypertensive drugs, accidental (unintentional), initial encounter",
  "T46.5X4A Poisoning by other antihypertensive drugs, undetermined, initial encounter",
  "T46.6X1A Poisoning by antihyperlipidemic and antiarteriosclerotic drugs, accidental (unintentional), initial encounter",
  "T46.6X4A Poisoning by antihyperlipidemic and antiarteriosclerotic drugs, undetermined, initial encounter",
  "T46.7X1A Poisoning by peripheral vasodilators, accidental (unintentional), initial encounter",
  "T46.7X4A Poisoning by peripheral vasodilators, undetermined, initial encounter",
  "T46.8X1A Poisoning by antivaricose drugs, including sclerosing agents, accidental (unintentional), initial encounter",
  "T46.8X4A Poisoning by antivaricose drugs, including sclerosing agents, undetermined, initial encounter",
  "T46.901A Poisoning by unspecified agents primarily affecting the cardiovascular system, accidental (unintentional), initial encounter",
  "T46.904A Poisoning by unspecified agents primarily affecting the cardiovascular system, undetermined, initial encounter",
  "T46.991A Poisoning by other agents primarily affecting the cardiovascular system, accidental (unintentional), initial encounter",
  "T46.994A Poisoning by other agents primarily affecting the cardiovascular system, undetermined, initial encounter",
  "T47.0X1A Poisoning by histamine H2-receptor blockers, accidental (unintentional), initial encounter",
  "T47.0X4A Poisoning by histamine H2-receptor blockers, undetermined, initial encounter",
  "T47.1X1A Poisoning by other antacids and anti-gastric-secretion drugs, accidental (unintentional), initial encounter",
  "T47.1X4A Poisoning by other antacids and anti-gastric-secretion drugs, undetermined, initial encounter",
  "T47.2X1A Poisoning by stimulant laxatives, accidental (unintentional), initial encounter",
  "T47.2X4A Poisoning by stimulant laxatives, undetermined, initial encounter",
  "T47.3X1A Poisoning by saline and osmotic laxatives, accidental (unintentional), initial encounter",
  "T47.3X4A Poisoning by saline and osmotic laxatives, undetermined, initial encounter",
  "T47.4X1A Poisoning by other laxatives, accidental (unintentional), initial encounter",
  "T47.4X4A Poisoning by other laxatives, undetermined, initial encounter",
  "T47.5X1A Poisoning by digestants, accidental (unintentional), initial encounter",
  "T47.5X4A Poisoning by digestants, undetermined, initial encounter",
  "T47.6X1A Poisoning by antidiarrheal drugs, accidental (unintentional), initial encounter",
  "T47.6X4A Poisoning by antidiarrheal drugs, undetermined, initial encounter",
  "T47.7X1A Poisoning by emetics, accidental (unintentional), initial encounter",
  "T47.7X4A Poisoning by emetics, undetermined, initial encounter",
  "T47.8X1A Poisoning by other agents primarily affecting gastrointestinal system, accidental (unintentional), initial encounter",
  "T47.8X4A Poisoning by other agents primarily affecting gastrointestinal system, undetermined, initial encounter",
  "T47.91XA Poisoning by unspecified agents primarily affecting the gastrointestinal system, accidental (unintentional), initial encounter",
  "T47.94XA Poisoning by unspecified agents primarily affecting the gastrointestinal system, undetermined, initial encounter",
  "T48.0X1A Poisoning by oxytocic drugs, accidental (unintentional), initial encounter",
  "T48.0X4A Poisoning by oxytocic drugs, undetermined, initial encounter",
  "T48.1X1A Poisoning by skeletal muscle relaxants [neuromuscular blocking agents], accidental (unintentional), initial encounter",
  "T48.1X4A Poisoning by skeletal muscle relaxants [neuromuscular blocking agents], undetermined, initial encounter",
  "T48.201A Poisoning by unspecified drugs acting on muscles, accidental (unintentional), initial encounter",
  "T48.204A Poisoning by unspecified drugs acting on muscles, undetermined, initial encounter",
  "T48.291A Poisoning by other drugs acting on muscles, accidental (unintentional), initial encounter",
  "T48.294A Poisoning by other drugs acting on muscles, undetermined, initial encounter",
  "T48.3X1A Poisoning by antitussives, accidental (unintentional), initial encounter",
  "T48.3X4A Poisoning by antitussives, undetermined, initial encounter",
  "T48.4X1A Poisoning by expectorants, accidental (unintentional), initial encounter",
  "T48.4X4A Poisoning by expectorants, undetermined, initial encounter",
  "T48.5X1A Poisoning by other anti-common-cold drugs, accidental (unintentional), initial encounter",
  "T48.5X4A Poisoning by other anti-common-cold drugs, undetermined, initial encounter",
  "T48.6X1A Poisoning by antiasthmatics, accidental (unintentional), initial encounter",
  "T48.6X4A Poisoning by antiasthmatics, undetermined, initial encounter",
  "T48.901A Poisoning by unspecified agents primarily acting on the respiratory system, accidental (unintentional), initial encounter",
  "T48.904A Poisoning by unspecified agents primarily acting on the respiratory system, undetermined, initial encounter",
  "T48.991A Poisoning by other agents primarily acting on the respiratory system, accidental (unintentional), initial encounter",
  "T48.994A Poisoning by other agents primarily acting on the respiratory system, undetermined, initial encounter",
  "T49.0X1A Poisoning by local antifungal, anti-infective and anti-inflammatory drugs, accidental (unintentional), initial encounter",
  "T49.0X4A Poisoning by local antifungal, anti-infective and anti-inflammatory drugs, undetermined, initial encounter",
  "T49.1X1A Poisoning by antipruritics, accidental (unintentional), initial encounter",
  "T49.1X4A Poisoning by antipruritics, undetermined, initial encounter",
  "T49.2X1A Poisoning by local astringents and local detergents, accidental (unintentional), initial encounter",
  "T49.2X4A Poisoning by local astringents and local detergents, undetermined, initial encounter",
  "T49.3X1A Poisoning by emollients, demulcents and protectants, accidental (unintentional), initial encounter",
  "T49.3X4A Poisoning by emollients, demulcents and protectants, undetermined, initial encounter",
  "T49.4X1A Poisoning by keratolytics, keratoplastics, and other hair treatment drugs and preparations, accidental (unintentional), initial encounter",
  "T49.4X4A Poisoning by keratolytics, keratoplastics, and other hair treatment drugs and preparations, undetermined, initial encounter",
  "T49.5X1A Poisoning by ophthalmological drugs and preparations, accidental (unintentional), initial encounter",
  "T49.5X4A Poisoning by ophthalmological drugs and preparations, undetermined, initial encounter",
  "T49.6X1A Poisoning by otorhinolaryngological drugs and preparations, accidental (unintentional), initial encounter",
  "T49.6X4A Poisoning by otorhinolaryngological drugs and preparations, undetermined, initial encounter",
  "T49.7X1A Poisoning by dental drugs, topically applied, accidental (unintentional), initial encounter",
  "T49.7X4A Poisoning by dental drugs, topically applied, undetermined, initial encounter",
  "T49.8X1A Poisoning by other topical agents, accidental (unintentional), initial encounter",
  "T49.8X4A Poisoning by other topical agents, undetermined, initial encounter",
  "T49.91XA Poisoning by unspecified topical agent, accidental (unintentional), initial encounter",
  "T49.94XA Poisoning by unspecified topical agent, undetermined, initial encounter",
  "T50.0X1A Poisoning by mineralocorticoids and their antagonists, accidental (unintentional), initial encounter",
  "T50.0X4A Poisoning by mineralocorticoids and their antagonists, undetermined, initial encounter",
  "T50.1X1A Poisoning by loop [high-ceiling] diuretics, accidental (unintentional), initial encounter",
  "T50.1X4A Poisoning by loop [high-ceiling] diuretics, undetermined, initial encounter",
  "T50.2X1A Poisoning by carbonic-anhydrase inhibitors, benzothiadiazides and other diuretics, accidental (unintentional), initial encounter",
  "T50.2X4A Poisoning by carbonic-anhydrase inhibitors, benzothiadiazides and other diuretics, undetermined, initial encounter",
  "T50.3X1A Poisoning by electrolytic, caloric and water-balance agents, accidental (unintentional), initial encounter",
  "T50.3X4A Poisoning by electrolytic, caloric and water-balance agents, undetermined, initial encounter",
  "T50.4X1A Poisoning by drugs affecting uric acid metabolism, accidental (unintentional), initial encounter",
  "T50.4X4A Poisoning by drugs affecting uric acid metabolism, undetermined, initial encounter",
  "T50.5X1A Poisoning by appetite depressants, accidental (unintentional), initial encounter",
  "T50.5X4A Poisoning by appetite depressants, undetermined, initial encounter",
  "T50.6X1A Poisoning by antidotes and chelating agents, accidental (unintentional), initial encounter",
  "T50.6X4A Poisoning by antidotes and chelating agents, undetermined, initial encounter",
  "T50.7X1A Poisoning by analeptics and opioid receptor antagonists, accidental (unintentional), initial encounter",
  "T50.7X4A Poisoning by analeptics and opioid receptor antagonists, undetermined, initial encounter",
  "T50.8X1A Poisoning by diagnostic agents, accidental (unintentional), initial encounter",
  "T50.8X4A Poisoning by diagnostic agents, undetermined, initial encounter",
  "T50.901A Poisoning by unspecified drugs, medicaments and biological substances, accidental (unintentional), initial encounter",
  "T50.904A Poisoning by unspecified drugs, medicaments and biological substances, undetermined, initial encounter",
  "T50.911A Poisoning by multiple unspecified drugs, medicaments and biological substances, accidental (unintentional), initial encounter",
  "T50.914A Poisoning by multiple unspecified drugs, medicaments and biological substances, undetermined, initial encounter",
  "T50.991A Poisoning by other drugs, medicaments and biological substances, accidental (unintentional), initial encounter",
  "T50.994A Poisoning by other drugs, medicaments and biological substances, undetermined, initial encounter",
  "T50.A11A Poisoning by pertussis vaccine, including combinations with a pertussis component, accidental (unintentional), initial encounter",
  "T50.A14A Poisoning by pertussis vaccine, including combinations with a pertussis component, undetermined, initial encounter",
  "T50.A21A Poisoning by mixed bacterial vaccines without a pertussis component, accidental (unintentional), initial encounter",
  "T50.A24A Poisoning by mixed bacterial vaccines without a pertussis component, undetermined, initial encounter",
  "T50.A91A Poisoning by other bacterial vaccines, accidental (unintentional), initial encounter",
  "T50.A94A Poisoning by other bacterial vaccines, undetermined, initial encounter",
  "T50.B11A Poisoning by smallpox vaccines, accidental (unintentional), initial encounter",
  "T50.B14A Poisoning by smallpox vaccines, undetermined, initial encounter",
  "T50.B91A Poisoning by other viral vaccines, accidental (unintentional), initial encounter",
  "T50.B94A Poisoning by other viral vaccines, undetermined, initial encounter",
  "T50.Z11A Poisoning by immunoglobulin, accidental (unintentional), initial encounter",
  "T50.Z14A Poisoning by immunoglobulin, undetermined, initial encounter",
  "T50.Z91A Poisoning by other vaccines and biological substances, accidental (unintentional), initial encounter",
  "T50.Z94A Poisoning by other vaccines and biological substances, undetermined, initial encounter"
}

// Emergency department (tab 7).
code "CPT 99281": '99281' from "CPT"
code "CPT 99282": '99282' from "CPT"
code "CPT 99283": '99283' from "CPT"
code "CPT 99284": '99284' from "CPT"
code "CPT 99285": '99285' from "CPT"
code "Revenue code 0450": '0450' from "NUBCRevenueCodes"
code "Revenue code 0451": '0451' from "NUBCRevenueCodes"
code "Revenue code 0452": '0452' from "NUBCRevenueCodes"
code "Revenue code 0456": '0456' from "NUBCRevenueCodes"
code "Revenue code 0459": '0459' from "NUBCRevenueCodes"
code "Revenue code 0762": '0762' from "NUBCRevenueCodes"
code "Revenue code 0981": '0981' from "NUBCRevenueCodes"
concept "Emergency department visit": {
  "CPT 99281",
  "CPT 99282",
  "CPT 99283",
  "CPT 99284",
  "CPT 99285",
  "Revenue code 0450",
  "Revenue code 0451",
  "Revenue code 0452",
  "Revenue code 0456",
  "Revenue code 0459",
  "Revenue code 0762",
  "Revenue code 0981"
}

// Laboratory and ambulance services (tab 8).
code "G0477 Drug test presump optical": 'G0477' from "HCPCS"
code "G0478 Drug test presump opt inst": 'G0478' from "HCPCS"
code "G0479 Drug test presump not opt": 'G0479' from "HCPCS"
code "G0480 Drug test def 1-7 classes": 'G0480' from "HCPCS"
code "G0481 Drug test def 8-14 classes": 'G0481' from "HCPCS"
code "G0482 Drug test def 15-21 classes": 'G0482' from "HCPCS"
code "G0483 Drug test def 22+ classes": 'G0483' from "HCPCS"
code "G0659 Drug test def simple all cl": 'G0659' from "HCPCS"
code "Revenue code 0300": '0300' from "NUBCRevenueCodes"
code "Revenue code 0301": '0301' from "NUBCRevenueCodes"
code "Revenue code 0302": '0302' from "NUBCRevenueCodes"
code "Revenue code 0303": '0303' from "NUBCRevenueCodes"
code "Revenue code 0304": '0304' from "NUBCRevenueCodes"
code "Revenue code 0305": '0305' from "NUBCRevenueCodes"
code "Revenue code 0306": '0306' from "NUBCRevenueCodes"
code "Revenue code 0307": '0307' from "NUBCRevenueCodes"
code "Revenue code 0309": '0309' from "NUBCRevenueCodes"
code "Revenue code 0310": '0310' from "NUBCRevenueCodes"
code "Revenue code 0311": '0311' from "NUBCRevenueCodes"
code "Revenue code 0312": '0312' from "NUBCRevenueCodes"
code "Revenue code 0314": '0314' from "NUBCRevenueCodes"
code "Revenue code 0319": '0319' from "NUBCRevenueCodes"
code "Revenue code 0540": '0540' from "NUBCRevenueCodes"
code "Revenue code 0541": '0541' from "NUBCRevenueCodes"
code "Revenue code 0542": '0542' from "NUBCRevenueCodes"
code "Revenue code 0543": '0543' from "NUBCRevenueCodes"
code "Revenue code 0544": '0544' from "NUBCRevenueCodes"
code "Revenue code 0545": '0545' from "NUBCRevenueCodes"
code "Revenue code 0546": '0546' from "NUBCRevenueCodes"
code "Revenue code 0547": '0547' from "NUBCRevenueCodes"
code "Revenue code 0548": '0548' from "NUBCRevenueCodes"
code "Revenue code 0549": '0549' from "NUBCRevenueCodes"
code "Revenue code 0971": '0971' from "NUBCRevenueCodes"
concept "Laboratory or transport service": {
  "G0477 Drug test presump optical",
  "G0478 Drug test presump opt inst",
  "G0479 Drug test presump not opt",
  "G0480 Drug test def 1-7 classes",
  "G0481 Drug test def 8-14 classes",
  "G0482 Drug test def 15-21 classes",
  "G0483 Drug test def 22+ classes",
  "G0659 Drug test def simple all cl",
  "Revenue code 0300",
  "Revenue code 0301",
  "Revenue code 0302",
  "Revenue code 0303",
  "Revenue code 0304",
  "Revenue code 0305",
  "Revenue code 0306",
  "Revenue code 0307",
  "Revenue code 0309",
  "Revenue code 0310",
  "Revenue code 0311",
  "Revenue code 0312",
  "Revenue code 0314",
  "Revenue code 0319",
  "Revenue code 0540",
  "Revenue code 0541",
  "Revenue code 0542",
  "Revenue code 0543",
  "Revenue code 0544",
  "Revenue code 0545",
  "Revenue code 0546",
  "Revenue code 0547",
  "Revenue code 0548",
  "Revenue code 0549",
  "Revenue code 0971"
}

// Medications for substance use disorder: buprenorphine, naltrexone, acamprosate and disulfiram (tab 9).
code "Buprenorphine NDC 67296212303": '67296212303' from "NDC"
code "Buprenorphine NDC 72189057960": '72189057960' from "NDC"
code "Buprenorphine NDC 72189058060": '72189058060' from "NDC"
code "Buprenorphine NDC 72189058090": '72189058090' from "NDC"
code "Buprenorphine NDC 71335095001": '71335095001' from "NDC"
code "Buprenorphine NDC 71335095002": '71335095002' from "NDC"
code "Buprenorphine NDC 71335095003": '71335095003' from "NDC"
code "Buprenorphine NDC 71335095004": '71335095004' from "NDC"
code "Buprenorphine NDC 71335095005": '71335095005' from "NDC"
code "Buprenorphine NDC 71335095006": '71335095006' from "NDC"
code "Buprenorphine NDC 71335095007": '71335095007' from "NDC"
code "Buprenorphine NDC 71335095008": '71335095008' from "NDC"
code "Buprenorphine NDC 72888018230": '72888018230' from "NDC"
code "Buprenorphine NDC 72888018290": '72888018290' from "NDC"
code "Buprenorphine NDC 72888018330": '72888018330' from "NDC"
code "Buprenorphine NDC 72888018390": '72888018390' from "NDC"
code "Buprenorphine NDC 50742039730": '50742039730' from "NDC"
code "Buprenorphine NDC 50742039830": '50742039830' from "NDC"
code "Buprenorphine NDC 67296209603": '67296209603' from "NDC"
code "Buprenorphine NDC 67296209609": '67296209609' from "NDC"
code "Buprenorphine NDC 58118046008": '58118046008' from "NDC"
code "Buprenorphine NDC 58118017608": '58118017608' from "NDC"
code "Buprenorphine NDC 58118017708": '58118017708' from "NDC"
code "Buprenorphine NDC 58118050208": '58118050208' from "NDC"
code "Buprenorphine NDC 58118050108": '58118050108' from "NDC"
code "Buprenorphine NDC 60687062665": '60687062665' from "NDC"
code "Buprenorphine NDC 50268012815": '50268012815' from "NDC"
code "Buprenorphine NDC 60687063765": '60687063765' from "NDC"
code "Buprenorphine NDC 76420053430": '76420053430' from "NDC"
code "Buprenorphine NDC 50268012915": '50268012915' from "NDC"
code "Buprenorphine NDC 58118800508": '58118800508' from "NDC"
code "Buprenorphine NDC 58118802008": '58118802008' from "NDC"
code "Buprenorphine NDC 71335185800": '71335185800' from "NDC"
code "Buprenorphine NDC 71335185801": '71335185801' from "NDC"
code "Buprenorphine NDC 71335185802": '71335185802' from "NDC"
code "Buprenorphine NDC 71335185803": '71335185803' from "NDC"
code "Buprenorphine NDC 71335185804": '71335185804' from "NDC"
code "Buprenorphine NDC 71335185805": '71335185805' from "NDC"
code "Buprenorphine NDC 71335185806": '71335185806' from "NDC"
code "Buprenorphine NDC 71335185807": '71335185807' from "NDC"
code "Buprenorphine NDC 71335185808": '71335185808' from "NDC"
code "Buprenorphine NDC 71335185809": '71335185809' from "NDC"
code "Buprenorphine NDC 00121101830": '00121101830' from "NDC"
code "Buprenorphine NDC 42858050103": '42858050103' from "NDC"
code "Buprenorphine NDC 00054018813": '00054018813' from "NDC"
code "Buprenorphine NDC 42858050203": '42858050203' from "NDC"
code "Buprenorphine NDC 63629947501": '63629947501' from "NDC"
code "Buprenorphine NDC 00121101930": '00121101930' from "NDC"
code "Buprenorphine NDC 42858060103": '42858060103' from "NDC"
code "Buprenorphine NDC 42858060203": '42858060203' from "NDC"
code "Buprenorphine NDC 63629948301": '63629948301' from "NDC"
code "Buprenorphine NDC 63629948201": '63629948201' from "NDC"
code "Buprenorphine NDC 58284020801": '58284020801' from "NDC"
code "Buprenorphine NDC 50090755900": '50090755900' from "NDC"
code "Buprenorphine NDC 58284022801": '58284022801' from "NDC"
code "Buprenorphine NDC 58284021601": '58284021601' from "NDC"
code "Buprenorphine NDC 58284022401": '58284022401' from "NDC"
code "Buprenorphine NDC 58284023201": '58284023201' from "NDC"
code "Buprenorphine NDC 71335151401": '71335151401' from "NDC"
code "Buprenorphine NDC 71335151402": '71335151402' from "NDC"
code "Buprenorphine NDC 58284026401": '58284026401' from "NDC"
code "Buprenorphine NDC 58284029601": '58284029601' from "NDC"
code "Buprenorphine NDC 43598058030": '43598058030' from "NDC"
code "Buprenorphine NDC 43598057930": '43598057930' from "NDC"
code "Buprenorphine NDC 43598058130": '43598058130' from "NDC"
code "Buprenorphine NDC 43598058230": '43598058230' from "NDC"
code "Buprenorphine NDC 00054017613": '00054017613' from "NDC"
code "Buprenorphine NDC 00228315303": '00228315303' from "NDC"
code "Buprenorphine NDC 70518338900": '70518338900' from "NDC"
code "Buprenorphine NDC 00228315403": '00228315403' from "NDC"
code "Buprenorphine NDC 00904715404": '00904715404' from "NDC"
code "Buprenorphine NDC 71335115400": '71335115400' from "NDC"
code "Buprenorphine NDC 71335115401": '71335115401' from "NDC"
code "Buprenorphine NDC 71335115402": '71335115402' from "NDC"
code "Buprenorphine NDC 71335115403": '71335115403' from "NDC"
code "Buprenorphine NDC 71335115404": '71335115404' from "NDC"
code "Buprenorphine NDC 71335115405": '71335115405' from "NDC"
code "Buprenorphine NDC 71335115406": '71335115406' from "NDC"
code "Buprenorphine NDC 71335115407": '71335115407' from "NDC"
code "Buprenorphine NDC 71335115408": '71335115408' from "NDC"
code "Buprenorphine NDC 71335115409": '71335115409' from "NDC"
code "Buprenorphine NDC 00228315503": '00228315503' from "NDC"
code "Buprenorphine NDC 16729054910": '16729054910' from "NDC"
code "Buprenorphine NDC 72162134503": '72162134503' from "NDC"
code "Buprenorphine NDC 71335116300": '71335116300' from "NDC"
code "Buprenorphine NDC 71335116301": '71335116301' from "NDC"
code "Buprenorphine NDC 71335116302": '71335116302' from "NDC"
code "Buprenorphine NDC 71335116303": '71335116303' from "NDC"
code "Buprenorphine NDC 71335116304": '71335116304' from "NDC"
code "Buprenorphine NDC 71335116305": '71335116305' from "NDC"
code "Buprenorphine NDC 71335116306": '71335116306' from "NDC"
code "Buprenorphine NDC 71335116307": '71335116307' from "NDC"
code "Buprenorphine NDC 71335116308": '71335116308' from "NDC"
code "Buprenorphine NDC 71335116309": '71335116309' from "NDC"
code "Buprenorphine NDC 72162134403": '72162134403' from "NDC"
code "Buprenorphine NDC 72162134603": '72162134603' from "NDC"
code "Buprenorphine NDC 16729055010": '16729055010' from "NDC"
code "Buprenorphine NDC 72162134703": '72162134703' from "NDC"
code "Buprenorphine NDC 00228315603": '00228315603' from "NDC"
code "Buprenorphine NDC 00904715504": '00904715504' from "NDC"
code "Buprenorphine NDC 63629507400": '63629507400' from "NDC"
code "Buprenorphine NDC 63629507401": '63629507401' from "NDC"
code "Buprenorphine NDC 63629507402": '63629507402' from "NDC"
code "Buprenorphine NDC 63629507403": '63629507403' from "NDC"
code "Buprenorphine NDC 63629507404": '63629507404' from "NDC"
code "Buprenorphine NDC 63629507405": '63629507405' from "NDC"
code "Buprenorphine NDC 63629507406": '63629507406' from "NDC"
code "Buprenorphine NDC 63629507407": '63629507407' from "NDC"
code "Buprenorphine NDC 63629507408": '63629507408' from "NDC"
code "Buprenorphine NDC 63629507409": '63629507409' from "NDC"
code "Buprenorphine NDC 00904700906": '00904700906' from "NDC"
code "Buprenorphine NDC 50268014515": '50268014515' from "NDC"
code "Buprenorphine NDC 58118445908": '58118445908' from "NDC"
code "Buprenorphine NDC 72189058260": '72189058260' from "NDC"
code "Buprenorphine NDC 50268014415": '50268014415' from "NDC"
code "Buprenorphine NDC 00904701006": '00904701006' from "NDC"
code "Buprenorphine NDC 71335165301": '71335165301' from "NDC"
code "Buprenorphine NDC 62756045964": '62756045964' from "NDC"
code "Buprenorphine NDC 62756045983": '62756045983' from "NDC"
code "Buprenorphine NDC 70518348700": '70518348700' from "NDC"
code "Buprenorphine NDC 62756046064": '62756046064' from "NDC"
code "Buprenorphine NDC 62756046083": '62756046083' from "NDC"
code "Buprenorphine NDC 67296186203": '67296186203' from "NDC"
code "Buprenorphine NDC 67296187703": '67296187703' from "NDC"
code "Buprenorphine NDC 67296187709": '67296187709' from "NDC"
code "Buprenorphine NDC 00054018913": '00054018913' from "NDC"
code "Buprenorphine NDC 63629726901": '63629726901' from "NDC"
code "Buprenorphine NDC 60687048121": '60687048121' from "NDC"
code "Buprenorphine NDC 60687049221": '60687049221' from "NDC"
code "Buprenorphine NDC 65162041503": '65162041503' from "NDC"
code "Buprenorphine NDC 65162041509": '65162041509' from "NDC"
code "Buprenorphine NDC 62756096964": '62756096964' from "NDC"
code "Buprenorphine NDC 62756096983": '62756096983' from "NDC"
code "Buprenorphine NDC 62756097064": '62756097064' from "NDC"
code "Buprenorphine NDC 62756097083": '62756097083' from "NDC"
code "Buprenorphine NDC 65162041603": '65162041603' from "NDC"
code "Buprenorphine NDC 65162041609": '65162041609' from "NDC"
code "Buprenorphine NDC 70518201400": '70518201400' from "NDC"
code "Buprenorphine NDC 00378876593": '00378876593' from "NDC"
code "Buprenorphine NDC 54123011430": '54123011430' from "NDC"
code "Buprenorphine NDC 71335129601": '71335129601' from "NDC"
code "Buprenorphine NDC 71335129602": '71335129602' from "NDC"
code "Buprenorphine NDC 71335172001": '71335172001' from "NDC"
code "Buprenorphine NDC 71335172002": '71335172002' from "NDC"
code "Buprenorphine NDC 54123095730": '54123095730' from "NDC"
code "Buprenorphine NDC 00378876693": '00378876693' from "NDC"
code "Buprenorphine NDC 54123090730": '54123090730' from "NDC"
code "Buprenorphine NDC 54123091430": '54123091430' from "NDC"
code "Buprenorphine NDC 00054017713": '00054017713' from "NDC"
code "Buprenorphine NDC 71335172500": '71335172500' from "NDC"
code "Buprenorphine NDC 71335172501": '71335172501' from "NDC"
code "Buprenorphine NDC 71335172502": '71335172502' from "NDC"
code "Buprenorphine NDC 71335172503": '71335172503' from "NDC"
code "Buprenorphine NDC 71335172504": '71335172504' from "NDC"
code "Buprenorphine NDC 71335172505": '71335172505' from "NDC"
code "Buprenorphine NDC 71335172506": '71335172506' from "NDC"
code "Buprenorphine NDC 71335172507": '71335172507' from "NDC"
code "Buprenorphine NDC 71335172508": '71335172508' from "NDC"
code "Buprenorphine NDC 71335172509": '71335172509' from "NDC"
code "Buprenorphine NDC 54123092930": '54123092930' from "NDC"
code "Buprenorphine NDC 00121203630": '00121203630' from "NDC"
code "Buprenorphine NDC 54123098630": '54123098630' from "NDC"
code "Buprenorphine NDC 67296193301": '67296193301' from "NDC"
code "Buprenorphine NDC 67296193309": '67296193309' from "NDC"
code "Buprenorphine NDC 00378876793": '00378876793' from "NDC"
code "Buprenorphine NDC 00121203830": '00121203830' from "NDC"
code "Buprenorphine NDC 00378876893": '00378876893' from "NDC"
code "Buprenorphine NDC 47781035703": '47781035703' from "NDC"
code "Buprenorphine NDC 47781035503": '47781035503' from "NDC"
code "Buprenorphine NDC 70518400100": '70518400100' from "NDC"
code "Buprenorphine NDC 47781035603": '47781035603' from "NDC"
code "Buprenorphine NDC 62175045232": '62175045232' from "NDC"
code "Buprenorphine NDC 70518400200": '70518400200' from "NDC"
code "Buprenorphine NDC 00406800503": '00406800503' from "NDC"
code "Buprenorphine NDC 62175045832": '62175045832' from "NDC"
code "Buprenorphine NDC 47781035803": '47781035803' from "NDC"
code "Buprenorphine NDC 67296150603": '67296150603' from "NDC"
code "Buprenorphine NDC 71335137800": '71335137800' from "NDC"
code "Buprenorphine NDC 71335137801": '71335137801' from "NDC"
code "Buprenorphine NDC 71335137802": '71335137802' from "NDC"
code "Buprenorphine NDC 71335137803": '71335137803' from "NDC"
code "Buprenorphine NDC 71335137804": '71335137804' from "NDC"
code "Buprenorphine NDC 71335137805": '71335137805' from "NDC"
code "Buprenorphine NDC 71335137806": '71335137806' from "NDC"
code "Buprenorphine NDC 71335137807": '71335137807' from "NDC"
code "Buprenorphine NDC 71335137808": '71335137808' from "NDC"
code "Buprenorphine NDC 71335137809": '71335137809' from "NDC"
code "Buprenorphine NDC 12496120203": '12496120203' from "NDC"
code "Buprenorphine NDC 50742036530": '50742036530' from "NDC"
code "Buprenorphine NDC 12496010001": '12496010001' from "NDC"
code "Buprenorphine NDC 67296206303": '67296206303' from "NDC"
code "Buprenorphine NDC 00406802003": '00406802003' from "NDC"
code "Buprenorphine NDC 12496030001": '12496030001' from "NDC"
code "Buprenorphine NDC 50742036430": '50742036430' from "NDC"
code "Buprenorphine NDC 12496120403": '12496120403' from "NDC"
code "Buprenorphine NDC 12496120803": '12496120803' from "NDC"
code "Buprenorphine NDC 12496121203": '12496121203' from "NDC"
code "Buprenorphine NDC 70518222600": '70518222600' from "NDC"
code "Buprenorphine NDC 70518222602": '70518222602' from "NDC"
code "Buprenorphine NDC 70518222603": '70518222603' from "NDC"
code "Buprenorphine NDC 63629727001": '63629727001' from "NDC"
code "Buprenorphine NDC 63629727002": '63629727002' from "NDC"
code "Buprenorphine NDC 00228315309": '00228315309' from "NDC"
code "Buprenorphine NDC 00378092377": '00378092377' from "NDC"
code "Buprenorphine NDC 47781047374": '47781047374' from "NDC"
code "Buprenorphine NDC 61786091102": '61786091102' from "NDC"
code "Buprenorphine NDC 76519117002": '76519117002' from "NDC"
code "Buprenorphine NDC 55154496204": '55154496204' from "NDC"
code "Buprenorphine NDC 71335035303": '71335035303' from "NDC"
code "Buprenorphine NDC 47781047574": '47781047574' from "NDC"
code "Buprenorphine NDC 70518222604": '70518222604' from "NDC"
code "Buprenorphine NDC 49349055402": '49349055402' from "NDC"
code "Buprenorphine NDC 70518386200": '70518386200' from "NDC"
code "Buprenorphine NDC 71335035302": '71335035302' from "NDC"
code "Buprenorphine NDC 00378092405": '00378092405' from "NDC"
code "Buprenorphine NDC 12496128302": '12496128302' from "NDC"
code "Buprenorphine NDC 63629409201": '63629409201' from "NDC"
code "Buprenorphine NDC 70518312900": '70518312900' from "NDC"
code "Buprenorphine NDC 00228315573": '00228315573' from "NDC"
code "Buprenorphine NDC 67046099430": '67046099430' from "NDC"
code "Buprenorphine NDC 70518071101": '70518071101' from "NDC"
code "Buprenorphine NDC 00228315473": '00228315473' from "NDC"
code "Buprenorphine NDC 63629403402": '63629403402' from "NDC"
code "Buprenorphine NDC 55154307504": '55154307504' from "NDC"
code "Buprenorphine NDC 52440010014": '52440010014' from "NDC"
code "Buprenorphine NDC 60429058733": '60429058733' from "NDC"
code "Buprenorphine NDC 60429058630": '60429058630' from "NDC"
code "Buprenorphine NDC 43063075306": '43063075306' from "NDC"
code "Buprenorphine NDC 63629712507": '63629712507' from "NDC"
code "Buprenorphine NDC 00781723864": '00781723864' from "NDC"
code "Buprenorphine NDC 54868570702": '54868570702' from "NDC"
code "Buprenorphine NDC 67046099730": '67046099730' from "NDC"
code "Buprenorphine NDC 00093572056": '00093572056' from "NDC"
code "Buprenorphine NDC 51862060830": '51862060830' from "NDC"
code "Buprenorphine NDC 55700030230": '55700030230' from "NDC"
code "Buprenorphine NDC 60846097103": '60846097103' from "NDC"
code "Buprenorphine NDC 69189059101": '69189059101' from "NDC"
code "Buprenorphine NDC 54569573902": '54569573902' from "NDC"
code "Buprenorphine NDC 63629712601": '63629712601' from "NDC"
code "Buprenorphine NDC 50090580500": '50090580500' from "NDC"
code "Buprenorphine NDC 52427069203": '52427069203' from "NDC"
code "Buprenorphine NDC 55154307604": '55154307604' from "NDC"
code "Buprenorphine NDC 50383029493": '50383029493' from "NDC"
code "Buprenorphine NDC 52427069803": '52427069803' from "NDC"
code "Buprenorphine NDC 59385001430": '59385001430' from "NDC"
code "Buprenorphine NDC 52427071203": '52427071203' from "NDC"
code "Buprenorphine NDC 71335035305": '71335035305' from "NDC"
code "Buprenorphine NDC 50090157100": '50090157100' from "NDC"
code "Buprenorphine NDC 64725192404": '64725192404' from "NDC"
code "Buprenorphine NDC 70518201401": '70518201401' from "NDC"
code "Buprenorphine NDC 00781724964": '00781724964' from "NDC"
code "Buprenorphine NDC 12496130602": '12496130602' from "NDC"
code "Buprenorphine NDC 63629402801": '63629402801' from "NDC"
code "Buprenorphine NDC 50383028793": '50383028793' from "NDC"
code "Buprenorphine NDC 47781047274": '47781047274' from "NDC"
code "Buprenorphine NDC 76519117004": '76519117004' from "NDC"
code "Buprenorphine NDC 43063018407": '43063018407' from "NDC"
code "Buprenorphine NDC 70518232700": '70518232700' from "NDC"
code "Buprenorphine NDC 61786067802": '61786067802' from "NDC"
code "Buprenorphine NDC 00093537956": '00093537956' from "NDC"
code "Buprenorphine NDC 76519117003": '76519117003' from "NDC"
code "Buprenorphine NDC 43063018430": '43063018430' from "NDC"
code "Buprenorphine NDC 47781040074": '47781040074' from "NDC"
code "Buprenorphine NDC 63629712603": '63629712603' from "NDC"
code "Buprenorphine NDC 59385001630": '59385001630' from "NDC"
code "Buprenorphine NDC 64725093003": '64725093003' from "NDC"
code "Buprenorphine NDC 54569640800": '54569640800' from "NDC"
code "Buprenorphine NDC 70518221600": '70518221600' from "NDC"
code "Buprenorphine NDC 70518360300": '70518360300' from "NDC"
code "Buprenorphine NDC 55154307500": '55154307500' from "NDC"
code "Buprenorphine NDC 55700090130": '55700090130' from "NDC"
code "Buprenorphine NDC 42291017430": '42291017430' from "NDC"
code "Buprenorphine NDC 67046099130": '67046099130' from "NDC"
code "Buprenorphine NDC 70518071100": '70518071100' from "NDC"
code "Buprenorphine NDC 71335035307": '71335035307' from "NDC"
code "Buprenorphine NDC 63629712506": '63629712506' from "NDC"
code "Buprenorphine NDC 64725093004": '64725093004' from "NDC"
code "Buprenorphine NDC 60846097003": '60846097003' from "NDC"
code "Buprenorphine NDC 12496127802": '12496127802' from "NDC"
code "Buprenorphine NDC 54569657800": '54569657800' from "NDC"
code "Buprenorphine NDC 59385001230": '59385001230' from "NDC"
code "Buprenorphine NDC 50383093093": '50383093093' from "NDC"
code "Buprenorphine NDC 54868570701": '54868570701' from "NDC"
code "Buprenorphine NDC 55700030330": '55700030330' from "NDC"
code "Buprenorphine NDC 76519117005": '76519117005' from "NDC"
code "Buprenorphine NDC 50383092493": '50383092493' from "NDC"
code "Buprenorphine NDC 70518065202": '70518065202' from "NDC"
code "Buprenorphine NDC 63629712609": '63629712609' from "NDC"
code "Buprenorphine NDC 00781721664": '00781721664' from "NDC"
code "Buprenorphine NDC 50090292400": '50090292400' from "NDC"
code "Buprenorphine NDC 54569573900": '54569573900' from "NDC"
code "Buprenorphine NDC 00378092305": '00378092305' from "NDC"
code "Buprenorphine NDC 67046099230": '67046099230' from "NDC"
code "Buprenorphine NDC 70518162500": '70518162500' from "NDC"
code "Buprenorphine NDC 35356055630": '35356055630' from "NDC"
code "Buprenorphine NDC 63629712602": '63629712602' from "NDC"
code "Buprenorphine NDC 35356000430": '35356000430' from "NDC"
code "Buprenorphine NDC 70518222601": '70518222601' from "NDC"
code "Buprenorphine NDC 53217013830": '53217013830' from "NDC"
code "Buprenorphine NDC 60505705305": '60505705305' from "NDC"
code "Buprenorphine NDC 00093537856": '00093537856' from "NDC"
code "Buprenorphine NDC 00228315509": '00228315509' from "NDC"
code "Buprenorphine NDC 00228315673": '00228315673' from "NDC"
code "Buprenorphine NDC 63629409202": '63629409202' from "NDC"
code "Buprenorphine NDC 63629712501": '63629712501' from "NDC"
code "Buprenorphine NDC 63629712503": '63629712503' from "NDC"
code "Buprenorphine NDC 67046099930": '67046099930' from "NDC"
code "Buprenorphine NDC 35356000407": '35356000407' from "NDC"
code "Buprenorphine NDC 70518065201": '70518065201' from "NDC"
code "Buprenorphine NDC 63629712508": '63629712508' from "NDC"
code "Buprenorphine NDC 63629712607": '63629712607' from "NDC"
code "Buprenorphine NDC 61786091202": '61786091202' from "NDC"
code "Buprenorphine NDC 68308020830": '68308020830' from "NDC"
code "Buprenorphine NDC 63629403404": '63629403404' from "NDC"
code "Buprenorphine NDC 00093572156": '00093572156' from "NDC"
code "Buprenorphine NDC 52125064902": '52125064902' from "NDC"
code "Buprenorphine NDC 63629712604": '63629712604' from "NDC"
code "Buprenorphine NDC 63629712605": '63629712605' from "NDC"
code "Buprenorphine NDC 67046099830": '67046099830' from "NDC"
code "Buprenorphine NDC 71335035301": '71335035301' from "NDC"
code "Buprenorphine NDC 68071259203": '68071259203' from "NDC"
code "Buprenorphine NDC 71335035306": '71335035306' from "NDC"
code "Buprenorphine NDC 55154307600": '55154307600' from "NDC"
code "Buprenorphine NDC 63629402802": '63629402802' from "NDC"
code "Buprenorphine NDC 71335035304": '71335035304' from "NDC"
code "Buprenorphine NDC 67046099530": '67046099530' from "NDC"
code "Buprenorphine NDC 70518044200": '70518044200' from "NDC"
code "Buprenorphine NDC 67046099030": '67046099030' from "NDC"
code "Buprenorphine NDC 24555800503": '24555800503' from "NDC"
code "Buprenorphine NDC 49349042102": '49349042102' from "NDC"
code "Buprenorphine NDC 53217024630": '53217024630' from "NDC"
code "Buprenorphine NDC 64725192403": '64725192403' from "NDC"
code "Buprenorphine NDC 76519117001": '76519117001' from "NDC"
code "Buprenorphine NDC 52427069403": '52427069403' from "NDC"
code "Buprenorphine NDC 70518384400": '70518384400' from "NDC"
code "Buprenorphine NDC 00228315609": '00228315609' from "NDC"
code "Buprenorphine NDC 00406192409": '00406192409' from "NDC"
code "Buprenorphine NDC 00378092493": '00378092493' from "NDC"
code "Buprenorphine NDC 70518168400": '70518168400' from "NDC"
code "Buprenorphine NDC 47781047474": '47781047474' from "NDC"
code "Buprenorphine NDC 54569573901": '54569573901' from "NDC"
code "Buprenorphine NDC 70518221700": '70518221700' from "NDC"
code "Buprenorphine NDC 60429058730": '60429058730' from "NDC"
code "Buprenorphine NDC 43063066706": '43063066706' from "NDC"
code "Buprenorphine NDC 54868570704": '54868570704' from "NDC"
code "Buprenorphine NDC 00781722764": '00781722764' from "NDC"
code "Buprenorphine NDC 24555000203": '24555000203' from "NDC"
code "Buprenorphine NDC 63629712502": '63629712502' from "NDC"
code "Buprenorphine NDC 24555000803": '24555000803' from "NDC"
code "Buprenorphine NDC 24555222203": '24555222203' from "NDC"
code "Buprenorphine NDC 60429058633": '60429058633' from "NDC"
code "Buprenorphine NDC 47781042574": '47781042574' from "NDC"
code "Buprenorphine NDC 47781047174": '47781047174' from "NDC"
code "Buprenorphine NDC 55154496200": '55154496200' from "NDC"
code "Buprenorphine NDC 63629712504": '63629712504' from "NDC"
code "Buprenorphine NDC 70518221800": '70518221800' from "NDC"
code "Buprenorphine NDC 63629712608": '63629712608' from "NDC"
code "Buprenorphine NDC 70518155700": '70518155700' from "NDC"
code "Buprenorphine NDC 54868570700": '54868570700' from "NDC"
code "Buprenorphine NDC 54569639900": '54569639900' from "NDC"
code "Buprenorphine NDC 63629403401": '63629403401' from "NDC"
code "Buprenorphine NDC 76519117000": '76519117000' from "NDC"
code "Buprenorphine NDC 00228315409": '00228315409' from "NDC"
code "Buprenorphine NDC 00378092393": '00378092393' from "NDC"
code "Buprenorphine NDC 24555097003": '24555097003' from "NDC"
code "Buprenorphine NDC 67046099630": '67046099630' from "NDC"
code "Buprenorphine NDC 42291017530": '42291017530' from "NDC"
code "Buprenorphine NDC 70518071102": '70518071102' from "NDC"
code "Buprenorphine NDC 70518100700": '70518100700' from "NDC"
code "Buprenorphine NDC 00228315373": '00228315373' from "NDC"
code "Buprenorphine NDC 12496131002": '12496131002' from "NDC"
code "Buprenorphine NDC 00406192303": '00406192303' from "NDC"
code "Buprenorphine NDC 63629712606": '63629712606' from "NDC"
code "Buprenorphine NDC 63629403403": '63629403403' from "NDC"
code "Buprenorphine NDC 68308020230": '68308020230' from "NDC"
code "Buprenorphine NDC 70518065200": '70518065200' from "NDC"
code "Buprenorphine NDC 53217032801": '53217032801' from "NDC"
code "Buprenorphine NDC 71335035308": '71335035308' from "NDC"
code "Buprenorphine NDC 52125067802": '52125067802' from "NDC"
code "Buprenorphine NDC 00406192309": '00406192309' from "NDC"
code "Buprenorphine NDC 67046099330": '67046099330' from "NDC"
code "Buprenorphine NDC 54868570703": '54868570703' from "NDC"
code "Buprenorphine NDC 68071291503": '68071291503' from "NDC"
code "Buprenorphine NDC 70518231100": '70518231100' from "NDC"
code "Buprenorphine NDC 54868575000": '54868575000' from "NDC"
code "Buprenorphine NDC 60505705405": '60505705405' from "NDC"
code "Buprenorphine NDC 55700014730": '55700014730' from "NDC"
code "Buprenorphine NDC 58118315608": '58118315608' from "NDC"
code "Buprenorphine NDC 63629712505": '63629712505' from "NDC"
code "Buprenorphine NDC 58284010014": '58284010014' from "NDC"
code "Buprenorphine NDC 24555888803": '24555888803' from "NDC"
code "Buprenorphine NDC 00406192403": '00406192403' from "NDC"
code "Naltrexone NDC 71335206201": '71335206201' from "NDC"
code "Naltrexone NDC 71335206202": '71335206202' from "NDC"
code "Naltrexone NDC 71335206203": '71335206203' from "NDC"
code "Naltrexone NDC 71335206204": '71335206204' from "NDC"
code "Naltrexone NDC 71335206205": '71335206205' from "NDC"
code "Naltrexone NDC 71335206206": '71335206206' from "NDC"
code "Naltrexone NDC 47335032608": '47335032608' from "NDC"
code "Naltrexone NDC 47335032618": '47335032618' from "NDC"
code "Naltrexone NDC 47335032683": '47335032683' from "NDC"
code "Naltrexone NDC 47335032688": '47335032688' from "NDC"
code "Naltrexone NDC 00904703604": '00904703604' from "NDC"
code "Naltrexone NDC 00406117001": '00406117001' from "NDC"
code "Naltrexone NDC 00406117003": '00406117003' from "NDC"
code "Naltrexone NDC 71335148001": '71335148001' from "NDC"
code "Naltrexone NDC 71335148002": '71335148002' from "NDC"
code "Naltrexone NDC 71335148003": '71335148003' from "NDC"
code "Naltrexone NDC 71335148004": '71335148004' from "NDC"
code "Naltrexone NDC 71335148005": '71335148005' from "NDC"
code "Naltrexone NDC 71335148006": '71335148006' from "NDC"
code "Naltrexone NDC 82804019930": '82804019930' from "NDC"
code "Naltrexone NDC 70518434400": '70518434400' from "NDC"
code "Naltrexone NDC 68094085361": '68094085361' from "NDC"
code "Naltrexone NDC 68094085362": '68094085362' from "NDC"
code "Naltrexone NDC 68094085366": '68094085366' from "NDC"
code "Naltrexone NDC 71335241901": '71335241901' from "NDC"
code "Naltrexone NDC 71335241902": '71335241902' from "NDC"
code "Naltrexone NDC 71335241903": '71335241903' from "NDC"
code "Naltrexone NDC 71335241904": '71335241904' from "NDC"
code "Naltrexone NDC 71335241905": '71335241905' from "NDC"
code "Naltrexone NDC 71335241906": '71335241906' from "NDC"
code "Naltrexone NDC 68094090930": '68094090930' from "NDC"
code "Naltrexone NDC 68094090950": '68094090950' from "NDC"
code "Naltrexone NDC 51224020630": '51224020630' from "NDC"
code "Naltrexone NDC 51224020650": '51224020650' from "NDC"
code "Naltrexone NDC 72162231101": '72162231101' from "NDC"
code "Naltrexone NDC 72162231103": '72162231103' from "NDC"
code "Naltrexone NDC 71335001401": '71335001401' from "NDC"
code "Naltrexone NDC 71335001402": '71335001402' from "NDC"
code "Naltrexone NDC 71335001403": '71335001403' from "NDC"
code "Naltrexone NDC 71335001404": '71335001404' from "NDC"
code "Naltrexone NDC 71335001405": '71335001405' from "NDC"
code "Naltrexone NDC 71335001406": '71335001406' from "NDC"
code "Naltrexone NDC 42291063230": '42291063230' from "NDC"
code "Naltrexone NDC 68071365403": '68071365403' from "NDC"
code "Naltrexone NDC 71335248101": '71335248101' from "NDC"
code "Naltrexone NDC 71335248001": '71335248001' from "NDC"
code "Naltrexone NDC 72162156601": '72162156601' from "NDC"
code "Naltrexone NDC 72162156603": '72162156603' from "NDC"
code "Naltrexone NDC 68084029121": '68084029121' from "NDC"
code "Naltrexone NDC 70518271800": '70518271800' from "NDC"
code "Naltrexone NDC 23155088601": '23155088601' from "NDC"
code "Naltrexone NDC 23155088603": '23155088603' from "NDC"
code "Naltrexone NDC 62135024230": '62135024230' from "NDC"
code "Naltrexone NDC 62135024260": '62135024260' from "NDC"
code "Naltrexone NDC 62135024290": '62135024290' from "NDC"
code "Naltrexone NDC 65757030001": '65757030001' from "NDC"
code "Naltrexone NDC 50090492500": '50090492500' from "NDC"
code "Naltrexone NDC 70518420600": '70518420600' from "NDC"
code "Naltrexone NDC 65757030101": '65757030101' from "NDC"
code "Naltrexone NDC 16729008101": '16729008101' from "NDC"
code "Naltrexone NDC 16729008110": '16729008110' from "NDC"
code "Naltrexone NDC 63629104601": '63629104601' from "NDC"
code "Naltrexone NDC 63629104701": '63629104701' from "NDC"
code "Naltrexone NDC 50090682000": '50090682000' from "NDC"
code "Naltrexone NDC 72162215403": '72162215403' from "NDC"
code "Naltrexone NDC 70518114601": '70518114601' from "NDC"
code "Naltrexone NDC 68071215603": '68071215603' from "NDC"
code "Naltrexone NDC 69189049901": '69189049901' from "NDC"
code "Naltrexone NDC 68788708402": '68788708402' from "NDC"
code "Naltrexone NDC 63629530405": '63629530405' from "NDC"
code "Naltrexone NDC 68788708403": '68788708403' from "NDC"
code "Naltrexone NDC 43063046915": '43063046915' from "NDC"
code "Naltrexone NDC 51285027501": '51285027501' from "NDC"
code "Naltrexone NDC 70518271801": '70518271801' from "NDC"
code "Naltrexone NDC 54868557400": '54868557400' from "NDC"
code "Naltrexone NDC 63629530401": '63629530401' from "NDC"
code "Naltrexone NDC 50090392900": '50090392900' from "NDC"
code "Naltrexone NDC 43063059115": '43063059115' from "NDC"
code "Naltrexone NDC 76519116005": '76519116005' from "NDC"
code "Naltrexone NDC 00555090202": '00555090202' from "NDC"
code "Naltrexone NDC 60505424208": '60505424208' from "NDC"
code "Naltrexone NDC 50090286600": '50090286600' from "NDC"
code "Naltrexone NDC 50090492600": '50090492600' from "NDC"
code "Naltrexone NDC 50090307600": '50090307600' from "NDC"
code "Naltrexone NDC 00185003930": '00185003930' from "NDC"
code "Naltrexone NDC 52125072702": '52125072702' from "NDC"
code "Naltrexone NDC 68788708401": '68788708401' from "NDC"
code "Naltrexone NDC 60505424209": '60505424209' from "NDC"
code "Naltrexone NDC 68071272103": '68071272103' from "NDC"
code "Naltrexone NDC 00185003901": '00185003901' from "NDC"
code "Naltrexone NDC 68788708406": '68788708406' from "NDC"
code "Naltrexone NDC 70518131200": '70518131200' from "NDC"
code "Naltrexone NDC 63629530402": '63629530402' from "NDC"
code "Naltrexone NDC 63629530404": '63629530404' from "NDC"
code "Naltrexone NDC 50436010501": '50436010501' from "NDC"
code "Naltrexone NDC 63629530403": '63629530403' from "NDC"
code "Naltrexone NDC 60505424201": '60505424201' from "NDC"
code "Naltrexone NDC 70518114600": '70518114600' from "NDC"
code "Naltrexone NDC 53217026130": '53217026130' from "NDC"
code "Naltrexone NDC 60505424203": '60505424203' from "NDC"
code "Naltrexone NDC 00555090201": '00555090201' from "NDC"
code "Naltrexone NDC 63459030042": '63459030042' from "NDC"
code "Naltrexone NDC 68788708409": '68788708409' from "NDC"
code "Disulfiram NDC 47781060730": '47781060730' from "NDC"
code "Disulfiram NDC 63629546601": '63629546601' from "NDC"
code "Disulfiram NDC 60429019601": '60429019601' from "NDC"
code "Disulfiram NDC 60429019630": '60429019630' from "NDC"
code "Disulfiram NDC 42794002808": '42794002808' from "NDC"
code "Disulfiram NDC 42794002908": '42794002908' from "NDC"
code "Disulfiram NDC 62135043130": '62135043130' from "NDC"
code "Disulfiram NDC 62135043190": '62135043190' from "NDC"
code "Disulfiram NDC 62135043230": '62135043230' from "NDC"
code "Disulfiram NDC 62135043290": '62135043290' from "NDC"
code "Disulfiram NDC 00603343228": '00603343228' from "NDC"
code "Disulfiram NDC 51285052302": '51285052302' from "NDC"
code "Disulfiram NDC 00603343219": '00603343219' from "NDC"
code "Disulfiram NDC 00054035625": '00054035625' from "NDC"
code "Disulfiram NDC 64980017101": '64980017101' from "NDC"
code "Disulfiram NDC 00378414001": '00378414001' from "NDC"
code "Disulfiram NDC 00054035613": '00054035613' from "NDC"
code "Disulfiram NDC 64980017103": '64980017103' from "NDC"
code "Disulfiram NDC 64980017201": '64980017201' from "NDC"
code "Disulfiram NDC 00093503501": '00093503501' from "NDC"
code "Disulfiram NDC 00378414005": '00378414005' from "NDC"
code "Disulfiram NDC 68151269400": '68151269400' from "NDC"
code "Disulfiram NDC 00603343319": '00603343319' from "NDC"
code "Disulfiram NDC 00603343328": '00603343328' from "NDC"
code "Disulfiram NDC 00093503601": '00093503601' from "NDC"
code "Disulfiram NDC 54868503402": '54868503402' from "NDC"
code "Disulfiram NDC 00054035725": '00054035725' from "NDC"
code "Disulfiram NDC 00603343321": '00603343321' from "NDC"
code "Disulfiram NDC 54868503400": '54868503400' from "NDC"
code "Disulfiram NDC 00378414105": '00378414105' from "NDC"
code "Disulfiram NDC 00378414101": '00378414101' from "NDC"
code "Disulfiram NDC 54868503401": '54868503401' from "NDC"
code "Disulfiram NDC 63629685401": '63629685401' from "NDC"
code "Disulfiram NDC 00054035713": '00054035713' from "NDC"
code "Disulfiram NDC 00603343221": '00603343221' from "NDC"
code "Disulfiram NDC 47781060701": '47781060701' from "NDC"
code "Disulfiram NDC 51285052402": '51285052402' from "NDC"
code "Disulfiram NDC 64980017203": '64980017203' from "NDC"
code "Acamprosate NDC 00904721304": '00904721304' from "NDC"
code "Acamprosate NDC 60687012125": '60687012125' from "NDC"
code "Acamprosate NDC 00378633380": '00378633380' from "NDC"
code "Acamprosate NDC 68382056901": '68382056901' from "NDC"
code "Acamprosate NDC 68382056905": '68382056905' from "NDC"
code "Acamprosate NDC 68382056906": '68382056906' from "NDC"
code "Acamprosate NDC 68382056910": '68382056910' from "NDC"
code "Acamprosate NDC 68382056916": '68382056916' from "NDC"
code "Acamprosate NDC 68382056928": '68382056928' from "NDC"
code "Acamprosate NDC 00615856039": '00615856039' from "NDC"
code "Acamprosate NDC 68462043511": '68462043511' from "NDC"
code "Acamprosate NDC 68462043518": '68462043518' from "NDC"
code "Acamprosate NDC 70771105700": '70771105700' from "NDC"
code "Acamprosate NDC 70771105701": '70771105701' from "NDC"
code "Acamprosate NDC 70771105703": '70771105703' from "NDC"
code "Acamprosate NDC 70771105705": '70771105705' from "NDC"
code "Acamprosate NDC 70771105708": '70771105708' from "NDC"
code "Acamprosate NDC 70771105709": '70771105709' from "NDC"
code "Acamprosate NDC 42291010418": '42291010418' from "NDC"
code "Acamprosate NDC 00456333001": '00456333001' from "NDC"
code "Acamprosate NDC 00093535286": '00093535286' from "NDC"
code "Acamprosate NDC 00258400060": '00258400060' from "NDC"
code "Acamprosate NDC 54868529300": '54868529300' from "NDC"
code "Acamprosate NDC 68151476000": '68151476000' from "NDC"
code "Acamprosate NDC 69189043701": '69189043701' from "NDC"
code "Acamprosate NDC 00456333063": '00456333063' from "NDC"
code "Acamprosate NDC 00456333060": '00456333060' from "NDC"
code "Acamprosate NDC 10135063632": '10135063632' from "NDC"
code "Acamprosate NDC 00378633305": '00378633305' from "NDC"
code "Acamprosate NDC 51079024106": '51079024106' from "NDC"
code "Buprenorphine NDC 00093323940": '00093323940' from "NDC"
code "Buprenorphine NDC 00093360040": '00093360040' from "NDC"
code "Buprenorphine NDC 00093360140": '00093360140' from "NDC"
code "Buprenorphine NDC 00093360240": '00093360240' from "NDC"
code "Buprenorphine NDC 00093360340": '00093360340' from "NDC"
code "Buprenorphine NDC 00093365640": '00093365640' from "NDC"
code "Buprenorphine NDC 00093365740": '00093365740' from "NDC"
code "Buprenorphine NDC 00093365840": '00093365840' from "NDC"
code "Buprenorphine NDC 00093365940": '00093365940' from "NDC"
code "Buprenorphine NDC 00143924605": '00143924605' from "NDC"
code "Buprenorphine NDC 00409201232": '00409201232' from "NDC"
code "Buprenorphine NDC 21695051510": '21695051510' from "NDC"
code "Naltrexone NDC 38779088703": '38779088703' from "NDC"
code "Naltrexone NDC 38779088704": '38779088704' from "NDC"
code "Naltrexone NDC 38779088705": '38779088705' from "NDC"
code "Naltrexone NDC 38779088706": '38779088706' from "NDC"
code "Naltrexone NDC 38779088708": '38779088708' from "NDC"
code "Buprenorphine NDC 38779088800": '38779088800' from "NDC"
code "Buprenorphine NDC 38779088801": '38779088801' from "NDC"
code "Buprenorphine NDC 38779088803": '38779088803' from "NDC"
code "Buprenorphine NDC 38779088805": '38779088805' from "NDC"
code "Buprenorphine NDC 38779088806": '38779088806' from "NDC"
code "Buprenorphine NDC 38779088809": '38779088809' from "NDC"
code "Disulfiram NDC 38779197102": '38779197102' from "NDC"
code "Disulfiram NDC 38779197105": '38779197105' from "NDC"
code "Disulfiram NDC 38779197108": '38779197108' from "NDC"
code "Disulfiram NDC 38779197109": '38779197109' from "NDC"
code "Buprenorphine NDC 42023017905": '42023017905' from "NDC"
code "Buprenorphine NDC 42858035340": '42858035340' from "NDC"
code "Buprenorphine NDC 42858049340": '42858049340' from "NDC"
code "Buprenorphine NDC 42858058640": '42858058640' from "NDC"
code "Buprenorphine NDC 42858075040": '42858075040' from "NDC"
code "Buprenorphine NDC 42858083940": '42858083940' from "NDC"
code "Buprenorphine NDC 47781040604": '47781040604' from "NDC"
code "Buprenorphine NDC 47781040704": '47781040704' from "NDC"
code "Buprenorphine NDC 47781040804": '47781040804' from "NDC"
code "Buprenorphine NDC 47781041904": '47781041904' from "NDC"
code "Naltrexone NDC 49452483401": '49452483401' from "NDC"
code "Naltrexone NDC 49452483402": '49452483402' from "NDC"
code "Naltrexone NDC 49452483403": '49452483403' from "NDC"
code "Naltrexone NDC 49452483405": '49452483405' from "NDC"
code "Naltrexone NDC 49452483406": '49452483406' from "NDC"
code "Naltrexone NDC 49452483501": '49452483501' from "NDC"
code "Naltrexone NDC 49452483502": '49452483502' from "NDC"
code "Naltrexone NDC 49452483503": '49452483503' from "NDC"
code "Naltrexone NDC 49452483504": '49452483504' from "NDC"
code "Naltrexone NDC 49452483505": '49452483505' from "NDC"
code "Buprenorphine NDC 49452825301": '49452825301' from "NDC"
code "Buprenorphine NDC 49452825302": '49452825302' from "NDC"
code "Buprenorphine NDC 49452825303": '49452825303' from "NDC"
code "Buprenorphine NDC 49452825304": '49452825304' from "NDC"
code "Buprenorphine NDC 49452825305": '49452825305' from "NDC"
code "Naltrexone NDC 51552073701": '51552073701' from "NDC"
code "Naltrexone NDC 51552073702": '51552073702' from "NDC"
code "Naltrexone NDC 51552073704": '51552073704' from "NDC"
code "Naltrexone NDC 51552073705": '51552073705' from "NDC"
code "Buprenorphine NDC 51552076501": '51552076501' from "NDC"
code "Buprenorphine NDC 51552076503": '51552076503' from "NDC"
code "Buprenorphine NDC 51552076506": '51552076506' from "NDC"
code "Buprenorphine NDC 51552076509": '51552076509' from "NDC"
code "Buprenorphine NDC 51927101200": '51927101200' from "NDC"
code "Disulfiram NDC 51927312100": '51927312100' from "NDC"
code "Naltrexone NDC 51927437700": '51927437700' from "NDC"
code "Naltrexone NDC 51927508600": '51927508600' from "NDC"
code "Naltrexone NDC 52372075101": '52372075101' from "NDC"
code "Naltrexone NDC 52372075102": '52372075102' from "NDC"
code "Naltrexone NDC 52372075103": '52372075103' from "NDC"
code "Buprenorphine NDC 55390010010": '55390010010' from "NDC"
code "Buprenorphine NDC 55700056804": '55700056804' from "NDC"
code "Buprenorphine NDC 55700057904": '55700057904' from "NDC"
code "Buprenorphine NDC 60505707505": '60505707505' from "NDC"
code "Buprenorphine NDC 60505707605": '60505707605' from "NDC"
code "Buprenorphine NDC 60505707705": '60505707705' from "NDC"
code "Buprenorphine NDC 60505707805": '60505707805' from "NDC"
code "Buprenorphine NDC 60505707905": '60505707905' from "NDC"
code "Naltrexone NDC 60966014404": '60966014404' from "NDC"
code "Naltrexone NDC 60966024403": '60966024403' from "NDC"
code "Naltrexone NDC 60966034402": '60966034402' from "NDC"
code "Naltrexone NDC 62991124301": '62991124301' from "NDC"
code "Naltrexone NDC 62991124302": '62991124302' from "NDC"
code "Naltrexone NDC 62991124303": '62991124303' from "NDC"
code "Naltrexone NDC 62991124304": '62991124304' from "NDC"
code "Buprenorphine NDC 62991158301": '62991158301' from "NDC"
code "Buprenorphine NDC 62991158302": '62991158302' from "NDC"
code "Buprenorphine NDC 62991158303": '62991158303' from "NDC"
code "Buprenorphine NDC 62991158306": '62991158306' from "NDC"
code "Buprenorphine NDC 62991158307": '62991158307' from "NDC"
code "Buprenorphine NDC 62991158308": '62991158308' from "NDC"
code "Naltrexone NDC 62991312501": '62991312501' from "NDC"
code "Naltrexone NDC 62991312502": '62991312502' from "NDC"
code "Naltrexone NDC 62991312503": '62991312503' from "NDC"
code "Naltrexone NDC 62991312504": '62991312504' from "NDC"
code "Buprenorphine NDC 69238120202": '69238120202' from "NDC"
code "Buprenorphine NDC 69238120302": '69238120302' from "NDC"
code "Buprenorphine NDC 69238120402": '69238120402' from "NDC"
code "Buprenorphine NDC 69238120502": '69238120502' from "NDC"
code "Buprenorphine NDC 69238150502": '69238150502' from "NDC"
code "Disulfiram NDC 71052022110": '71052022110' from "NDC"
code "Disulfiram NDC 71052022120": '71052022120' from "NDC"
code "Disulfiram NDC 71052022150": '71052022150' from "NDC"
code "Naltrexone NDC 71052064825": '71052064825' from "NDC"
code "Buprenorphine NDC 82393011503": '82393011503' from "NDC"
code "Buprenorphine NDC 82393011504": '82393011504' from "NDC"
code "Buprenorphine NDC 82393011505": '82393011505' from "NDC"
code "Buprenorphine NDC 82393011507": '82393011507' from "NDC"
code "Buprenorphine NDC 82393011508": '82393011508' from "NDC"
code "Naltrexone NDC 00395808319": '00395808319' from "NDC"
code "Naltrexone NDC 00395808335": '00395808335' from "NDC"
code "Naltrexone NDC 00395808362": '00395808362' from "NDC"
code "Naltrexone NDC 10695004305": '10695004305' from "NDC"
code "Naltrexone NDC 10695004310": '10695004310' from "NDC"
code "Naltrexone NDC 10695006014": '10695006014' from "NDC"
code "Naltrexone NDC 10695006017": '10695006017' from "NDC"
code "Buprenorphine NDC 62991158304": '62991158304' from "NDC"
code "Naltrexone NDC 63275987401": '63275987401' from "NDC"
code "Naltrexone NDC 63275987402": '63275987402' from "NDC"
code "Naltrexone NDC 63275987404": '63275987404' from "NDC"
code "Naltrexone NDC 63275987409": '63275987409' from "NDC"
code "Naltrexone NDC 63275990101": '63275990101' from "NDC"
code "Naltrexone NDC 63275990102": '63275990102' from "NDC"
code "Naltrexone NDC 63275990103": '63275990103' from "NDC"
code "Naltrexone NDC 63275990104": '63275990104' from "NDC"
code "Naltrexone NDC 63275990105": '63275990105' from "NDC"
code "Buprenorphine NDC 63275992201": '63275992201' from "NDC"
code "Buprenorphine NDC 63275992202": '63275992202' from "NDC"
code "Buprenorphine NDC 63275992203": '63275992203' from "NDC"
code "Buprenorphine NDC 63275992204": '63275992204' from "NDC"
code "Buprenorphine NDC 63275992205": '63275992205' from "NDC"
code "Buprenorphine NDC 63275992207": '63275992207' from "NDC"
code "Buprenorphine NDC 63275992209": '63275992209' from "NDC"
code "Naltrexone NDC 75839064801": '75839064801' from "NDC"
code "Naltrexone NDC 75839064810": '75839064810' from "NDC"
code "Naltrexone NDC 75839064825": '75839064825' from "NDC"
code "Buprenorphine NDC 00517072505": '00517072505' from "NDC"
code "Buprenorphine NDC 42023017910": '42023017910' from "NDC"
code "Buprenorphine NDC 31722085030": '31722085030' from "NDC"
code "Buprenorphine NDC 31722085130": '31722085130' from "NDC"
code "Buprenorphine NDC 70518457000": '70518457000' from "NDC"
code "Buprenorphine NDC 70518457100": '70518457100' from "NDC"
code "Buprenorphine NDC 31722087030": '31722087030' from "NDC"
code "Buprenorphine NDC 31722087130": '31722087130' from "NDC"
code "Buprenorphine NDC 71335282801": '71335282801' from "NDC"
code "Buprenorphine NDC 67296193303": '67296193303' from "NDC"
code "Buprenorphine NDC 87441000101": '87441000101' from "NDC"
code "Buprenorphine NDC 87441000201": '87441000201' from "NDC"
code "Buprenorphine NDC 87441000301": '87441000301' from "NDC"
code "Buprenorphine NDC 87441001101": '87441001101' from "NDC"
code "Buprenorphine NDC 67296206306": '67296206306' from "NDC"
code "Buprenorphine NDC 03215652130": '03215652130' from "NDC"
code "Buprenorphine NDC 03215652230": '03215652230' from "NDC"
code "Buprenorphine NDC 03215652330": '03215652330' from "NDC"
code "Buprenorphine NDC 03215652430": '03215652430' from "NDC"
code "Buprenorphine NDC 71335315200": '71335315200' from "NDC"
code "Buprenorphine NDC 71335315201": '71335315201' from "NDC"
code "Buprenorphine NDC 71335315202": '71335315202' from "NDC"
code "Buprenorphine NDC 71335315203": '71335315203' from "NDC"
code "Buprenorphine NDC 71335315204": '71335315204' from "NDC"
code "Buprenorphine NDC 71335315205": '71335315205' from "NDC"
code "Buprenorphine NDC 71335315206": '71335315206' from "NDC"
code "Buprenorphine NDC 71335315207": '71335315207' from "NDC"
code "Buprenorphine NDC 71335315208": '71335315208' from "NDC"
code "Buprenorphine NDC 71335315209": '71335315209' from "NDC"
code "Buprenorphine NDC 72162134500": '72162134500' from "NDC"
code "Buprenorphine NDC 72162134502": '72162134502' from "NDC"
code "Buprenorphine NDC 72162134504": '72162134504' from "NDC"
code "Buprenorphine NDC 72162134505": '72162134505' from "NDC"
code "Buprenorphine NDC 72162134506": '72162134506' from "NDC"
code "Buprenorphine NDC 72162134507": '72162134507' from "NDC"
code "Buprenorphine NDC 72162134508": '72162134508' from "NDC"
code "Buprenorphine NDC 72162134509": '72162134509' from "NDC"
code "Buprenorphine NDC 67296216401": '67296216401' from "NDC"
code "Buprenorphine NDC 67296216406": '67296216406' from "NDC"
code "Buprenorphine NDC 87441008201": '87441008201' from "NDC"
code "Buprenorphine NDC 67296217303": '67296217303' from "NDC"
code "Buprenorphine NDC 51407094830": '51407094830' from "NDC"
code "Buprenorphine NDC 51407094930": '51407094930' from "NDC"
code "Buprenorphine NDC 67296219101": '67296219101' from "NDC"
code "Buprenorphine NDC 67296219106": '67296219106' from "NDC"
code "Buprenorphine NDC 67877060630": '67877060630' from "NDC"
code "Buprenorphine NDC 67877060684": '67877060684' from "NDC"
code "Buprenorphine NDC 67877060690": '67877060690' from "NDC"
code "Buprenorphine NDC 67877060730": '67877060730' from "NDC"
code "Buprenorphine NDC 67877060784": '67877060784' from "NDC"
code "Buprenorphine NDC 67877060790": '67877060790' from "NDC"
code "Buprenorphine NDC 71335298100": '71335298100' from "NDC"
code "Buprenorphine NDC 71335298101": '71335298101' from "NDC"
code "Buprenorphine NDC 71335298102": '71335298102' from "NDC"
code "Buprenorphine NDC 71335298103": '71335298103' from "NDC"
code "Buprenorphine NDC 71335298104": '71335298104' from "NDC"
code "Buprenorphine NDC 71335298105": '71335298105' from "NDC"
code "Buprenorphine NDC 71335298106": '71335298106' from "NDC"
code "Buprenorphine NDC 71335298107": '71335298107' from "NDC"
code "Buprenorphine NDC 71335298108": '71335298108' from "NDC"
code "Buprenorphine NDC 71335298109": '71335298109' from "NDC"
code "Buprenorphine NDC 58118054908": '58118054908' from "NDC"
code "Buprenorphine NDC 58118118808": '58118118808' from "NDC"
code "Buprenorphine NDC 58118118908": '58118118908' from "NDC"
code "Buprenorphine NDC 82111020130": '82111020130' from "NDC"
code "Buprenorphine NDC 82111020230": '82111020230' from "NDC"
code "Buprenorphine NDC 82111020330": '82111020330' from "NDC"
code "Buprenorphine NDC 82111020430": '82111020430' from "NDC"
code "Buprenorphine NDC 82111020530": '82111020530' from "NDC"
code "Buprenorphine NDC 82111020630": '82111020630' from "NDC"
code "Buprenorphine NDC 67296222801": '67296222801' from "NDC"
code "Buprenorphine NDC 67296222803": '67296222803' from "NDC"
code "Buprenorphine NDC 00406701203": '00406701203' from "NDC"
code "Buprenorphine NDC 31722047930": '31722047930' from "NDC"
code "Buprenorphine NDC 31722048030": '31722048030' from "NDC"
code "Buprenorphine NDC 31722048130": '31722048130' from "NDC"
code "Buprenorphine NDC 31722048230": '31722048230' from "NDC"
code "Buprenorphine NDC 00406701803": '00406701803' from "NDC"
code "Naltrexone NDC 71335310401": '71335310401' from "NDC"
code "Naltrexone NDC 71335310402": '71335310402' from "NDC"
code "Naltrexone NDC 71335310403": '71335310403' from "NDC"
code "Naltrexone NDC 71335310404": '71335310404' from "NDC"
code "Naltrexone NDC 71335310405": '71335310405' from "NDC"
code "Naltrexone NDC 71335310406": '71335310406' from "NDC"
code "Naltrexone NDC 71335310407": '71335310407' from "NDC"
code "Naltrexone NDC 71335241907": '71335241907' from "NDC"
code "Naltrexone NDC 42291063260": '42291063260' from "NDC"
code "Naltrexone NDC 53401000831": '53401000831' from "NDC"
code "Naltrexone NDC 64850030001": '64850030001' from "NDC"
code "Naltrexone NDC 64850030030": '64850030030' from "NDC"
code "Naltrexone NDC 72162252901": '72162252901' from "NDC"
code "Naltrexone NDC 72162252903": '72162252903' from "NDC"
code "Naltrexone NDC 51407095901": '51407095901' from "NDC"
code "Naltrexone NDC 51407095930": '51407095930' from "NDC"
code "Naltrexone NDC 71335001407": '71335001407' from "NDC"
code "Naltrexone NDC 71610091931": '71610091931' from "NDC"
code "Naltrexone NDC 71335274301": '71335274301' from "NDC"
code "Naltrexone NDC 67046030603": '67046030603' from "NDC"
code "Naltrexone NDC 71335298701": '71335298701' from "NDC"
code "Naltrexone NDC 69238279401": '69238279401' from "NDC"
code "Naltrexone NDC 71335301101": '71335301101' from "NDC"
code "Naltrexone NDC 71335301201": '71335301201' from "NDC"
code "Naltrexone NDC 71610096431": '71610096431' from "NDC"
code "Naltrexone NDC 00615857939": '00615857939' from "NDC"
code "Naltrexone NDC 71335303901": '71335303901' from "NDC"
code "Naltrexone NDC 71335304001": '71335304001' from "NDC"
code "Disulfiram NDC 49884015401": '49884015401' from "NDC"
code "Disulfiram NDC 49884015301": '49884015301' from "NDC"
code "Acamprosate NDC 70518461600": '70518461600' from "NDC"
code "Acamprosate NDC 69452035325": '69452035325' from "NDC"
concept "Medication for substance use disorder": {
  "Buprenorphine NDC 67296212303",
  "Buprenorphine NDC 72189057960",
  "Buprenorphine NDC 72189058060",
  "Buprenorphine NDC 72189058090",
  "Buprenorphine NDC 71335095001",
  "Buprenorphine NDC 71335095002",
  "Buprenorphine NDC 71335095003",
  "Buprenorphine NDC 71335095004",
  "Buprenorphine NDC 71335095005",
  "Buprenorphine NDC 71335095006",
  "Buprenorphine NDC 71335095007",
  "Buprenorphine NDC 71335095008",
  "Buprenorphine NDC 72888018230",
  "Buprenorphine NDC 72888018290",
  "Buprenorphine NDC 72888018330",
  "Buprenorphine NDC 72888018390",
  "Buprenorphine NDC 50742039730",
  "Buprenorphine NDC 50742039830",
  "Buprenorphine NDC 67296209603",
  "Buprenorphine NDC 67296209609",
  "Buprenorphine NDC 58118046008",
  "Buprenorphine NDC 58118017608",
  "Buprenorphine NDC 58118017708",
  "Buprenorphine NDC 58118050208",
  "Buprenorphine NDC 58118050108",
  "Buprenorphine NDC 60687062665",
  "Buprenorphine NDC 50268012815",
  "Buprenorphine NDC 60687063765",
  "Buprenorphine NDC 76420053430",
  "Buprenorphine NDC 50268012915",
  "Buprenorphine NDC 58118800508",
  "Buprenorphine NDC 58118802008",
  "Buprenorphine NDC 71335185800",
  "Buprenorphine NDC 71335185801",
  "Buprenorphine NDC 71335185802",
  "Buprenorphine NDC 71335185803",
  "Buprenorphine NDC 71335185804",
  "Buprenorphine NDC 71335185805",
  "Buprenorphine NDC 71335185806",
  "Buprenorphine NDC 71335185807",
  "Buprenorphine NDC 71335185808",
  "Buprenorphine NDC 71335185809",
  "Buprenorphine NDC 00121101830",
  "Buprenorphine NDC 42858050103",
  "Buprenorphine NDC 00054018813",
  "Buprenorphine NDC 42858050203",
  "Buprenorphine NDC 63629947501",
  "Buprenorphine NDC 00121101930",
  "Buprenorphine NDC 42858060103",
  "Buprenorphine NDC 42858060203",
  "Buprenorphine NDC 63629948301",
  "Buprenorphine NDC 63629948201",
  "Buprenorphine NDC 58284020801",
  "Buprenorphine NDC 50090755900",
  "Buprenorphine NDC 58284022801",
  "Buprenorphine NDC 58284021601",
  "Buprenorphine NDC 58284022401",
  "Buprenorphine NDC 58284023201",
  "Buprenorphine NDC 71335151401",
  "Buprenorphine NDC 71335151402",
  "Buprenorphine NDC 58284026401",
  "Buprenorphine NDC 58284029601",
  "Buprenorphine NDC 43598058030",
  "Buprenorphine NDC 43598057930",
  "Buprenorphine NDC 43598058130",
  "Buprenorphine NDC 43598058230",
  "Buprenorphine NDC 00054017613",
  "Buprenorphine NDC 00228315303",
  "Buprenorphine NDC 70518338900",
  "Buprenorphine NDC 00228315403",
  "Buprenorphine NDC 00904715404",
  "Buprenorphine NDC 71335115400",
  "Buprenorphine NDC 71335115401",
  "Buprenorphine NDC 71335115402",
  "Buprenorphine NDC 71335115403",
  "Buprenorphine NDC 71335115404",
  "Buprenorphine NDC 71335115405",
  "Buprenorphine NDC 71335115406",
  "Buprenorphine NDC 71335115407",
  "Buprenorphine NDC 71335115408",
  "Buprenorphine NDC 71335115409",
  "Buprenorphine NDC 00228315503",
  "Buprenorphine NDC 16729054910",
  "Buprenorphine NDC 72162134503",
  "Buprenorphine NDC 71335116300",
  "Buprenorphine NDC 71335116301",
  "Buprenorphine NDC 71335116302",
  "Buprenorphine NDC 71335116303",
  "Buprenorphine NDC 71335116304",
  "Buprenorphine NDC 71335116305",
  "Buprenorphine NDC 71335116306",
  "Buprenorphine NDC 71335116307",
  "Buprenorphine NDC 71335116308",
  "Buprenorphine NDC 71335116309",
  "Buprenorphine NDC 72162134403",
  "Buprenorphine NDC 72162134603",
  "Buprenorphine NDC 16729055010",
  "Buprenorphine NDC 72162134703",
  "Buprenorphine NDC 00228315603",
  "Buprenorphine NDC 00904715504",
  "Buprenorphine NDC 63629507400",
  "Buprenorphine NDC 63629507401",
  "Buprenorphine NDC 63629507402",
  "Buprenorphine NDC 63629507403",
  "Buprenorphine NDC 63629507404",
  "Buprenorphine NDC 63629507405",
  "Buprenorphine NDC 63629507406",
  "Buprenorphine NDC 63629507407",
  "Buprenorphine NDC 63629507408",
  "Buprenorphine NDC 63629507409",
  "Buprenorphine NDC 00904700906",
  "Buprenorphine NDC 50268014515",
  "Buprenorphine NDC 58118445908",
  "Buprenorphine NDC 72189058260",
  "Buprenorphine NDC 50268014415",
  "Buprenorphine NDC 00904701006",
  "Buprenorphine NDC 71335165301",
  "Buprenorphine NDC 62756045964",
  "Buprenorphine NDC 62756045983",
  "Buprenorphine NDC 70518348700",
  "Buprenorphine NDC 62756046064",
  "Buprenorphine NDC 62756046083",
  "Buprenorphine NDC 67296186203",
  "Buprenorphine NDC 67296187703",
  "Buprenorphine NDC 67296187709",
  "Buprenorphine NDC 00054018913",
  "Buprenorphine NDC 63629726901",
  "Buprenorphine NDC 60687048121",
  "Buprenorphine NDC 60687049221",
  "Buprenorphine NDC 65162041503",
  "Buprenorphine NDC 65162041509",
  "Buprenorphine NDC 62756096964",
  "Buprenorphine NDC 62756096983",
  "Buprenorphine NDC 62756097064",
  "Buprenorphine NDC 62756097083",
  "Buprenorphine NDC 65162041603",
  "Buprenorphine NDC 65162041609",
  "Buprenorphine NDC 70518201400",
  "Buprenorphine NDC 00378876593",
  "Buprenorphine NDC 54123011430",
  "Buprenorphine NDC 71335129601",
  "Buprenorphine NDC 71335129602",
  "Buprenorphine NDC 71335172001",
  "Buprenorphine NDC 71335172002",
  "Buprenorphine NDC 54123095730",
  "Buprenorphine NDC 00378876693",
  "Buprenorphine NDC 54123090730",
  "Buprenorphine NDC 54123091430",
  "Buprenorphine NDC 00054017713",
  "Buprenorphine NDC 71335172500",
  "Buprenorphine NDC 71335172501",
  "Buprenorphine NDC 71335172502",
  "Buprenorphine NDC 71335172503",
  "Buprenorphine NDC 71335172504",
  "Buprenorphine NDC 71335172505",
  "Buprenorphine NDC 71335172506",
  "Buprenorphine NDC 71335172507",
  "Buprenorphine NDC 71335172508",
  "Buprenorphine NDC 71335172509",
  "Buprenorphine NDC 54123092930",
  "Buprenorphine NDC 00121203630",
  "Buprenorphine NDC 54123098630",
  "Buprenorphine NDC 67296193301",
  "Buprenorphine NDC 67296193309",
  "Buprenorphine NDC 00378876793",
  "Buprenorphine NDC 00121203830",
  "Buprenorphine NDC 00378876893",
  "Buprenorphine NDC 47781035703",
  "Buprenorphine NDC 47781035503",
  "Buprenorphine NDC 70518400100",
  "Buprenorphine NDC 47781035603",
  "Buprenorphine NDC 62175045232",
  "Buprenorphine NDC 70518400200",
  "Buprenorphine NDC 00406800503",
  "Buprenorphine NDC 62175045832",
  "Buprenorphine NDC 47781035803",
  "Buprenorphine NDC 67296150603",
  "Buprenorphine NDC 71335137800",
  "Buprenorphine NDC 71335137801",
  "Buprenorphine NDC 71335137802",
  "Buprenorphine NDC 71335137803",
  "Buprenorphine NDC 71335137804",
  "Buprenorphine NDC 71335137805",
  "Buprenorphine NDC 71335137806",
  "Buprenorphine NDC 71335137807",
  "Buprenorphine NDC 71335137808",
  "Buprenorphine NDC 71335137809",
  "Buprenorphine NDC 12496120203",
  "Buprenorphine NDC 50742036530",
  "Buprenorphine NDC 12496010001",
  "Buprenorphine NDC 67296206303",
  "Buprenorphine NDC 00406802003",
  "Buprenorphine NDC 12496030001",
  "Buprenorphine NDC 50742036430",
  "Buprenorphine NDC 12496120403",
  "Buprenorphine NDC 12496120803",
  "Buprenorphine NDC 12496121203",
  "Buprenorphine NDC 70518222600",
  "Buprenorphine NDC 70518222602",
  "Buprenorphine NDC 70518222603",
  "Buprenorphine NDC 63629727001",
  "Buprenorphine NDC 63629727002",
  "Buprenorphine NDC 00228315309",
  "Buprenorphine NDC 00378092377",
  "Buprenorphine NDC 47781047374",
  "Buprenorphine NDC 61786091102",
  "Buprenorphine NDC 76519117002",
  "Buprenorphine NDC 55154496204",
  "Buprenorphine NDC 71335035303",
  "Buprenorphine NDC 47781047574",
  "Buprenorphine NDC 70518222604",
  "Buprenorphine NDC 49349055402",
  "Buprenorphine NDC 70518386200",
  "Buprenorphine NDC 71335035302",
  "Buprenorphine NDC 00378092405",
  "Buprenorphine NDC 12496128302",
  "Buprenorphine NDC 63629409201",
  "Buprenorphine NDC 70518312900",
  "Buprenorphine NDC 00228315573",
  "Buprenorphine NDC 67046099430",
  "Buprenorphine NDC 70518071101",
  "Buprenorphine NDC 00228315473",
  "Buprenorphine NDC 63629403402",
  "Buprenorphine NDC 55154307504",
  "Buprenorphine NDC 52440010014",
  "Buprenorphine NDC 60429058733",
  "Buprenorphine NDC 60429058630",
  "Buprenorphine NDC 43063075306",
  "Buprenorphine NDC 63629712507",
  "Buprenorphine NDC 00781723864",
  "Buprenorphine NDC 54868570702",
  "Buprenorphine NDC 67046099730",
  "Buprenorphine NDC 00093572056",
  "Buprenorphine NDC 51862060830",
  "Buprenorphine NDC 55700030230",
  "Buprenorphine NDC 60846097103",
  "Buprenorphine NDC 69189059101",
  "Buprenorphine NDC 54569573902",
  "Buprenorphine NDC 63629712601",
  "Buprenorphine NDC 50090580500",
  "Buprenorphine NDC 52427069203",
  "Buprenorphine NDC 55154307604",
  "Buprenorphine NDC 50383029493",
  "Buprenorphine NDC 52427069803",
  "Buprenorphine NDC 59385001430",
  "Buprenorphine NDC 52427071203",
  "Buprenorphine NDC 71335035305",
  "Buprenorphine NDC 50090157100",
  "Buprenorphine NDC 64725192404",
  "Buprenorphine NDC 70518201401",
  "Buprenorphine NDC 00781724964",
  "Buprenorphine NDC 12496130602",
  "Buprenorphine NDC 63629402801",
  "Buprenorphine NDC 50383028793",
  "Buprenorphine NDC 47781047274",
  "Buprenorphine NDC 76519117004",
  "Buprenorphine NDC 43063018407",
  "Buprenorphine NDC 70518232700",
  "Buprenorphine NDC 61786067802",
  "Buprenorphine NDC 00093537956",
  "Buprenorphine NDC 76519117003",
  "Buprenorphine NDC 43063018430",
  "Buprenorphine NDC 47781040074",
  "Buprenorphine NDC 63629712603",
  "Buprenorphine NDC 59385001630",
  "Buprenorphine NDC 64725093003",
  "Buprenorphine NDC 54569640800",
  "Buprenorphine NDC 70518221600",
  "Buprenorphine NDC 70518360300",
  "Buprenorphine NDC 55154307500",
  "Buprenorphine NDC 55700090130",
  "Buprenorphine NDC 42291017430",
  "Buprenorphine NDC 67046099130",
  "Buprenorphine NDC 70518071100",
  "Buprenorphine NDC 71335035307",
  "Buprenorphine NDC 63629712506",
  "Buprenorphine NDC 64725093004",
  "Buprenorphine NDC 60846097003",
  "Buprenorphine NDC 12496127802",
  "Buprenorphine NDC 54569657800",
  "Buprenorphine NDC 59385001230",
  "Buprenorphine NDC 50383093093",
  "Buprenorphine NDC 54868570701",
  "Buprenorphine NDC 55700030330",
  "Buprenorphine NDC 76519117005",
  "Buprenorphine NDC 50383092493",
  "Buprenorphine NDC 70518065202",
  "Buprenorphine NDC 63629712609",
  "Buprenorphine NDC 00781721664",
  "Buprenorphine NDC 50090292400",
  "Buprenorphine NDC 54569573900",
  "Buprenorphine NDC 00378092305",
  "Buprenorphine NDC 67046099230",
  "Buprenorphine NDC 70518162500",
  "Buprenorphine NDC 35356055630",
  "Buprenorphine NDC 63629712602",
  "Buprenorphine NDC 35356000430",
  "Buprenorphine NDC 70518222601",
  "Buprenorphine NDC 53217013830",
  "Buprenorphine NDC 60505705305",
  "Buprenorphine NDC 00093537856",
  "Buprenorphine NDC 00228315509",
  "Buprenorphine NDC 00228315673",
  "Buprenorphine NDC 63629409202",
  "Buprenorphine NDC 63629712501",
  "Buprenorphine NDC 63629712503",
  "Buprenorphine NDC 67046099930",
  "Buprenorphine NDC 35356000407",
  "Buprenorphine NDC 70518065201",
  "Buprenorphine NDC 63629712508",
  "Buprenorphine NDC 63629712607",
  "Buprenorphine NDC 61786091202",
  "Buprenorphine NDC 68308020830",
  "Buprenorphine NDC 63629403404",
  "Buprenorphine NDC 00093572156",
  "Buprenorphine NDC 52125064902",
  "Buprenorphine NDC 63629712604",
  "Buprenorphine NDC 63629712605",
  "Buprenorphine NDC 67046099830",
  "Buprenorphine NDC 71335035301",
  "Buprenorphine NDC 68071259203",
  "Buprenorphine NDC 71335035306",
  "Buprenorphine NDC 55154307600",
  "Buprenorphine NDC 63629402802",
  "Buprenorphine NDC 71335035304",
  "Buprenorphine NDC 67046099530",
  "Buprenorphine NDC 70518044200",
  "Buprenorphine NDC 67046099030",
  "Buprenorphine NDC 24555800503",
  "Buprenorphine NDC 49349042102",
  "Buprenorphine NDC 53217024630",
  "Buprenorphine NDC 64725192403",
  "Buprenorphine NDC 76519117001",
  "Buprenorphine NDC 52427069403",
  "Buprenorphine NDC 70518384400",
  "Buprenorphine NDC 00228315609",
  "Buprenorphine NDC 00406192409",
  "Buprenorphine NDC 00378092493",
  "Buprenorphine NDC 70518168400",
  "Buprenorphine NDC 47781047474",
  "Buprenorphine NDC 54569573901",
  "Buprenorphine NDC 70518221700",
  "Buprenorphine NDC 60429058730",
  "Buprenorphine NDC 43063066706",
  "Buprenorphine NDC 54868570704",
  "Buprenorphine NDC 00781722764",
  "Buprenorphine NDC 24555000203",
  "Buprenorphine NDC 63629712502",
  "Buprenorphine NDC 24555000803",
  "Buprenorphine NDC 24555222203",
  "Buprenorphine NDC 60429058633",
  "Buprenorphine NDC 47781042574",
  "Buprenorphine NDC 47781047174",
  "Buprenorphine NDC 55154496200",
  "Buprenorphine NDC 63629712504",
  "Buprenorphine NDC 70518221800",
  "Buprenorphine NDC 63629712608",
  "Buprenorphine NDC 70518155700",
  "Buprenorphine NDC 54868570700",
  "Buprenorphine NDC 54569639900",
  "Buprenorphine NDC 63629403401",
  "Buprenorphine NDC 76519117000",
  "Buprenorphine NDC 00228315409",
  "Buprenorphine NDC 00378092393",
  "Buprenorphine NDC 24555097003",
  "Buprenorphine NDC 67046099630",
  "Buprenorphine NDC 42291017530",
  "Buprenorphine NDC 70518071102",
  "Buprenorphine NDC 70518100700",
  "Buprenorphine NDC 00228315373",
  "Buprenorphine NDC 12496131002",
  "Buprenorphine NDC 00406192303",
  "Buprenorphine NDC 63629712606",
  "Buprenorphine NDC 63629403403",
  "Buprenorphine NDC 68308020230",
  "Buprenorphine NDC 70518065200",
  "Buprenorphine NDC 53217032801",
  "Buprenorphine NDC 71335035308",
  "Buprenorphine NDC 52125067802",
  "Buprenorphine NDC 00406192309",
  "Buprenorphine NDC 67046099330",
  "Buprenorphine NDC 54868570703",
  "Buprenorphine NDC 68071291503",
  "Buprenorphine NDC 70518231100",
  "Buprenorphine NDC 54868575000",
  "Buprenorphine NDC 60505705405",
  "Buprenorphine NDC 55700014730",
  "Buprenorphine NDC 58118315608",
  "Buprenorphine NDC 63629712505",
  "Buprenorphine NDC 58284010014",
  "Buprenorphine NDC 24555888803",
  "Buprenorphine NDC 00406192403",
  "Naltrexone NDC 71335206201",
  "Naltrexone NDC 71335206202",
  "Naltrexone NDC 71335206203",
  "Naltrexone NDC 71335206204",
  "Naltrexone NDC 71335206205",
  "Naltrexone NDC 71335206206",
  "Naltrexone NDC 47335032608",
  "Naltrexone NDC 47335032618",
  "Naltrexone NDC 47335032683",
  "Naltrexone NDC 47335032688",
  "Naltrexone NDC 00904703604",
  "Naltrexone NDC 00406117001",
  "Naltrexone NDC 00406117003",
  "Naltrexone NDC 71335148001",
  "Naltrexone NDC 71335148002",
  "Naltrexone NDC 71335148003",
  "Naltrexone NDC 71335148004",
  "Naltrexone NDC 71335148005",
  "Naltrexone NDC 71335148006",
  "Naltrexone NDC 82804019930",
  "Naltrexone NDC 70518434400",
  "Naltrexone NDC 68094085361",
  "Naltrexone NDC 68094085362",
  "Naltrexone NDC 68094085366",
  "Naltrexone NDC 71335241901",
  "Naltrexone NDC 71335241902",
  "Naltrexone NDC 71335241903",
  "Naltrexone NDC 71335241904",
  "Naltrexone NDC 71335241905",
  "Naltrexone NDC 71335241906",
  "Naltrexone NDC 68094090930",
  "Naltrexone NDC 68094090950",
  "Naltrexone NDC 51224020630",
  "Naltrexone NDC 51224020650",
  "Naltrexone NDC 72162231101",
  "Naltrexone NDC 72162231103",
  "Naltrexone NDC 71335001401",
  "Naltrexone NDC 71335001402",
  "Naltrexone NDC 71335001403",
  "Naltrexone NDC 71335001404",
  "Naltrexone NDC 71335001405",
  "Naltrexone NDC 71335001406",
  "Naltrexone NDC 42291063230",
  "Naltrexone NDC 68071365403",
  "Naltrexone NDC 71335248101",
  "Naltrexone NDC 71335248001",
  "Naltrexone NDC 72162156601",
  "Naltrexone NDC 72162156603",
  "Naltrexone NDC 68084029121",
  "Naltrexone NDC 70518271800",
  "Naltrexone NDC 23155088601",
  "Naltrexone NDC 23155088603",
  "Naltrexone NDC 62135024230",
  "Naltrexone NDC 62135024260",
  "Naltrexone NDC 62135024290",
  "Naltrexone NDC 65757030001",
  "Naltrexone NDC 50090492500",
  "Naltrexone NDC 70518420600",
  "Naltrexone NDC 65757030101",
  "Naltrexone NDC 16729008101",
  "Naltrexone NDC 16729008110",
  "Naltrexone NDC 63629104601",
  "Naltrexone NDC 63629104701",
  "Naltrexone NDC 50090682000",
  "Naltrexone NDC 72162215403",
  "Naltrexone NDC 70518114601",
  "Naltrexone NDC 68071215603",
  "Naltrexone NDC 69189049901",
  "Naltrexone NDC 68788708402",
  "Naltrexone NDC 63629530405",
  "Naltrexone NDC 68788708403",
  "Naltrexone NDC 43063046915",
  "Naltrexone NDC 51285027501",
  "Naltrexone NDC 70518271801",
  "Naltrexone NDC 54868557400",
  "Naltrexone NDC 63629530401",
  "Naltrexone NDC 50090392900",
  "Naltrexone NDC 43063059115",
  "Naltrexone NDC 76519116005",
  "Naltrexone NDC 00555090202",
  "Naltrexone NDC 60505424208",
  "Naltrexone NDC 50090286600",
  "Naltrexone NDC 50090492600",
  "Naltrexone NDC 50090307600",
  "Naltrexone NDC 00185003930",
  "Naltrexone NDC 52125072702",
  "Naltrexone NDC 68788708401",
  "Naltrexone NDC 60505424209",
  "Naltrexone NDC 68071272103",
  "Naltrexone NDC 00185003901",
  "Naltrexone NDC 68788708406",
  "Naltrexone NDC 70518131200",
  "Naltrexone NDC 63629530402",
  "Naltrexone NDC 63629530404",
  "Naltrexone NDC 50436010501",
  "Naltrexone NDC 63629530403",
  "Naltrexone NDC 60505424201",
  "Naltrexone NDC 70518114600",
  "Naltrexone NDC 53217026130",
  "Naltrexone NDC 60505424203",
  "Naltrexone NDC 00555090201",
  "Naltrexone NDC 63459030042",
  "Naltrexone NDC 68788708409",
  "Disulfiram NDC 47781060730",
  "Disulfiram NDC 63629546601",
  "Disulfiram NDC 60429019601",
  "Disulfiram NDC 60429019630",
  "Disulfiram NDC 42794002808",
  "Disulfiram NDC 42794002908",
  "Disulfiram NDC 62135043130",
  "Disulfiram NDC 62135043190",
  "Disulfiram NDC 62135043230",
  "Disulfiram NDC 62135043290",
  "Disulfiram NDC 00603343228",
  "Disulfiram NDC 51285052302",
  "Disulfiram NDC 00603343219",
  "Disulfiram NDC 00054035625",
  "Disulfiram NDC 64980017101",
  "Disulfiram NDC 00378414001",
  "Disulfiram NDC 00054035613",
  "Disulfiram NDC 64980017103",
  "Disulfiram NDC 64980017201",
  "Disulfiram NDC 00093503501",
  "Disulfiram NDC 00378414005",
  "Disulfiram NDC 68151269400",
  "Disulfiram NDC 00603343319",
  "Disulfiram NDC 00603343328",
  "Disulfiram NDC 00093503601",
  "Disulfiram NDC 54868503402",
  "Disulfiram NDC 00054035725",
  "Disulfiram NDC 00603343321",
  "Disulfiram NDC 54868503400",
  "Disulfiram NDC 00378414105",
  "Disulfiram NDC 00378414101",
  "Disulfiram NDC 54868503401",
  "Disulfiram NDC 63629685401",
  "Disulfiram NDC 00054035713",
  "Disulfiram NDC 00603343221",
  "Disulfiram NDC 47781060701",
  "Disulfiram NDC 51285052402",
  "Disulfiram NDC 64980017203",
  "Acamprosate NDC 00904721304",
  "Acamprosate NDC 60687012125",
  "Acamprosate NDC 00378633380",
  "Acamprosate NDC 68382056901",
  "Acamprosate NDC 68382056905",
  "Acamprosate NDC 68382056906",
  "Acamprosate NDC 68382056910",
  "Acamprosate NDC 68382056916",
  "Acamprosate NDC 68382056928",
  "Acamprosate NDC 00615856039",
  "Acamprosate NDC 68462043511",
  "Acamprosate NDC 68462043518",
  "Acamprosate NDC 70771105700",
  "Acamprosate NDC 70771105701",
  "Acamprosate NDC 70771105703",
  "Acamprosate NDC 70771105705",
  "Acamprosate NDC 70771105708",
  "Acamprosate NDC 70771105709",
  "Acamprosate NDC 42291010418",
  "Acamprosate NDC 00456333001",
  "Acamprosate NDC 00093535286",
  "Acamprosate NDC 00258400060",
  "Acamprosate NDC 54868529300",
  "Acamprosate NDC 68151476000",
  "Acamprosate NDC 69189043701",
  "Acamprosate NDC 00456333063",
  "Acamprosate NDC 00456333060",
  "Acamprosate NDC 10135063632",
  "Acamprosate NDC 00378633305",
  "Acamprosate NDC 51079024106",
  "Buprenorphine NDC 00093323940",
  "Buprenorphine NDC 00093360040",
  "Buprenorphine NDC 00093360140",
  "Buprenorphine NDC 00093360240",
  "Buprenorphine NDC 00093360340",
  "Buprenorphine NDC 00093365640",
  "Buprenorphine NDC 00093365740",
  "Buprenorphine NDC 00093365840",
  "Buprenorphine NDC 00093365940",
  "Buprenorphine NDC 00143924605",
  "Buprenorphine NDC 00409201232",
  "Buprenorphine NDC 21695051510",
  "Naltrexone NDC 38779088703",
  "Naltrexone NDC 38779088704",
  "Naltrexone NDC 38779088705",
  "Naltrexone NDC 38779088706",
  "Naltrexone NDC 38779088708",
  "Buprenorphine NDC 38779088800",
  "Buprenorphine NDC 38779088801",
  "Buprenorphine NDC 38779088803",
  "Buprenorphine NDC 38779088805",
  "Buprenorphine NDC 38779088806",
  "Buprenorphine NDC 38779088809",
  "Disulfiram NDC 38779197102",
  "Disulfiram NDC 38779197105",
  "Disulfiram NDC 38779197108",
  "Disulfiram NDC 38779197109",
  "Buprenorphine NDC 42023017905",
  "Buprenorphine NDC 42858035340",
  "Buprenorphine NDC 42858049340",
  "Buprenorphine NDC 42858058640",
  "Buprenorphine NDC 42858075040",
  "Buprenorphine NDC 42858083940",
  "Buprenorphine NDC 47781040604",
  "Buprenorphine NDC 47781040704",
  "Buprenorphine NDC 47781040804",
  "Buprenorphine NDC 47781041904",
  "Naltrexone NDC 49452483401",
  "Naltrexone NDC 49452483402",
  "Naltrexone NDC 49452483403",
  "Naltrexone NDC 49452483405",
  "Naltrexone NDC 49452483406",
  "Naltrexone NDC 49452483501",
  "Naltrexone NDC 49452483502",
  "Naltrexone NDC 49452483503",
  "Naltrexone NDC 49452483504",
  "Naltrexone NDC 49452483505",
  "Buprenorphine NDC 49452825301",
  "Buprenorphine NDC 49452825302",
  "Buprenorphine NDC 49452825303",
  "Buprenorphine NDC 49452825304",
  "Buprenorphine NDC 49452825305",
  "Naltrexone NDC 51552073701",
  "Naltrexone NDC 51552073702",
  "Naltrexone NDC 51552073704",
  "Naltrexone NDC 51552073705",
  "Buprenorphine NDC 51552076501",
  "Buprenorphine NDC 51552076503",
  "Buprenorphine NDC 51552076506",
  "Buprenorphine NDC 51552076509",
  "Buprenorphine NDC 51927101200",
  "Disulfiram NDC 51927312100",
  "Naltrexone NDC 51927437700",
  "Naltrexone NDC 51927508600",
  "Naltrexone NDC 52372075101",
  "Naltrexone NDC 52372075102",
  "Naltrexone NDC 52372075103",
  "Buprenorphine NDC 55390010010",
  "Buprenorphine NDC 55700056804",
  "Buprenorphine NDC 55700057904",
  "Buprenorphine NDC 60505707505",
  "Buprenorphine NDC 60505707605",
  "Buprenorphine NDC 60505707705",
  "Buprenorphine NDC 60505707805",
  "Buprenorphine NDC 60505707905",
  "Naltrexone NDC 60966014404",
  "Naltrexone NDC 60966024403",
  "Naltrexone NDC 60966034402",
  "Naltrexone NDC 62991124301",
  "Naltrexone NDC 62991124302",
  "Naltrexone NDC 62991124303",
  "Naltrexone NDC 62991124304",
  "Buprenorphine NDC 62991158301",
  "Buprenorphine NDC 62991158302",
  "Buprenorphine NDC 62991158303",
  "Buprenorphine NDC 62991158306",
  "Buprenorphine NDC 62991158307",
  "Buprenorphine NDC 62991158308",
  "Naltrexone NDC 62991312501",
  "Naltrexone NDC 62991312502",
  "Naltrexone NDC 62991312503",
  "Naltrexone NDC 62991312504",
  "Buprenorphine NDC 69238120202",
  "Buprenorphine NDC 69238120302",
  "Buprenorphine NDC 69238120402",
  "Buprenorphine NDC 69238120502",
  "Buprenorphine NDC 69238150502",
  "Disulfiram NDC 71052022110",
  "Disulfiram NDC 71052022120",
  "Disulfiram NDC 71052022150",
  "Naltrexone NDC 71052064825",
  "Buprenorphine NDC 82393011503",
  "Buprenorphine NDC 82393011504",
  "Buprenorphine NDC 82393011505",
  "Buprenorphine NDC 82393011507",
  "Buprenorphine NDC 82393011508",
  "Naltrexone NDC 00395808319",
  "Naltrexone NDC 00395808335",
  "Naltrexone NDC 00395808362",
  "Naltrexone NDC 10695004305",
  "Naltrexone NDC 10695004310",
  "Naltrexone NDC 10695006014",
  "Naltrexone NDC 10695006017",
  "Buprenorphine NDC 62991158304",
  "Naltrexone NDC 63275987401",
  "Naltrexone NDC 63275987402",
  "Naltrexone NDC 63275987404",
  "Naltrexone NDC 63275987409",
  "Naltrexone NDC 63275990101",
  "Naltrexone NDC 63275990102",
  "Naltrexone NDC 63275990103",
  "Naltrexone NDC 63275990104",
  "Naltrexone NDC 63275990105",
  "Buprenorphine NDC 63275992201",
  "Buprenorphine NDC 63275992202",
  "Buprenorphine NDC 63275992203",
  "Buprenorphine NDC 63275992204",
  "Buprenorphine NDC 63275992205",
  "Buprenorphine NDC 63275992207",
  "Buprenorphine NDC 63275992209",
  "Naltrexone NDC 75839064801",
  "Naltrexone NDC 75839064810",
  "Naltrexone NDC 75839064825",
  "Buprenorphine NDC 00517072505",
  "Buprenorphine NDC 42023017910",
  "Buprenorphine NDC 31722085030",
  "Buprenorphine NDC 31722085130",
  "Buprenorphine NDC 70518457000",
  "Buprenorphine NDC 70518457100",
  "Buprenorphine NDC 31722087030",
  "Buprenorphine NDC 31722087130",
  "Buprenorphine NDC 71335282801",
  "Buprenorphine NDC 67296193303",
  "Buprenorphine NDC 87441000101",
  "Buprenorphine NDC 87441000201",
  "Buprenorphine NDC 87441000301",
  "Buprenorphine NDC 87441001101",
  "Buprenorphine NDC 67296206306",
  "Buprenorphine NDC 03215652130",
  "Buprenorphine NDC 03215652230",
  "Buprenorphine NDC 03215652330",
  "Buprenorphine NDC 03215652430",
  "Buprenorphine NDC 71335315200",
  "Buprenorphine NDC 71335315201",
  "Buprenorphine NDC 71335315202",
  "Buprenorphine NDC 71335315203",
  "Buprenorphine NDC 71335315204",
  "Buprenorphine NDC 71335315205",
  "Buprenorphine NDC 71335315206",
  "Buprenorphine NDC 71335315207",
  "Buprenorphine NDC 71335315208",
  "Buprenorphine NDC 71335315209",
  "Buprenorphine NDC 72162134500",
  "Buprenorphine NDC 72162134502",
  "Buprenorphine NDC 72162134504",
  "Buprenorphine NDC 72162134505",
  "Buprenorphine NDC 72162134506",
  "Buprenorphine NDC 72162134507",
  "Buprenorphine NDC 72162134508",
  "Buprenorphine NDC 72162134509",
  "Buprenorphine NDC 67296216401",
  "Buprenorphine NDC 67296216406",
  "Buprenorphine NDC 87441008201",
  "Buprenorphine NDC 67296217303",
  "Buprenorphine NDC 51407094830",
  "Buprenorphine NDC 51407094930",
  "Buprenorphine NDC 67296219101",
  "Buprenorphine NDC 67296219106",
  "Buprenorphine NDC 67877060630",
  "Buprenorphine NDC 67877060684",
  "Buprenorphine NDC 67877060690",
  "Buprenorphine NDC 67877060730",
  "Buprenorphine NDC 67877060784",
  "Buprenorphine NDC 67877060790",
  "Buprenorphine NDC 71335298100",
  "Buprenorphine NDC 71335298101",
  "Buprenorphine NDC 71335298102",
  "Buprenorphine NDC 71335298103",
  "Buprenorphine NDC 71335298104",
  "Buprenorphine NDC 71335298105",
  "Buprenorphine NDC 71335298106",
  "Buprenorphine NDC 71335298107",
  "Buprenorphine NDC 71335298108",
  "Buprenorphine NDC 71335298109",
  "Buprenorphine NDC 58118054908",
  "Buprenorphine NDC 58118118808",
  "Buprenorphine NDC 58118118908",
  "Buprenorphine NDC 82111020130",
  "Buprenorphine NDC 82111020230",
  "Buprenorphine NDC 82111020330",
  "Buprenorphine NDC 82111020430",
  "Buprenorphine NDC 82111020530",
  "Buprenorphine NDC 82111020630",
  "Buprenorphine NDC 67296222801",
  "Buprenorphine NDC 67296222803",
  "Buprenorphine NDC 00406701203",
  "Buprenorphine NDC 31722047930",
  "Buprenorphine NDC 31722048030",
  "Buprenorphine NDC 31722048130",
  "Buprenorphine NDC 31722048230",
  "Buprenorphine NDC 00406701803",
  "Naltrexone NDC 71335310401",
  "Naltrexone NDC 71335310402",
  "Naltrexone NDC 71335310403",
  "Naltrexone NDC 71335310404",
  "Naltrexone NDC 71335310405",
  "Naltrexone NDC 71335310406",
  "Naltrexone NDC 71335310407",
  "Naltrexone NDC 71335241907",
  "Naltrexone NDC 42291063260",
  "Naltrexone NDC 53401000831",
  "Naltrexone NDC 64850030001",
  "Naltrexone NDC 64850030030",
  "Naltrexone NDC 72162252901",
  "Naltrexone NDC 72162252903",
  "Naltrexone NDC 51407095901",
  "Naltrexone NDC 51407095930",
  "Naltrexone NDC 71335001407",
  "Naltrexone NDC 71610091931",
  "Naltrexone NDC 71335274301",
  "Naltrexone NDC 67046030603",
  "Naltrexone NDC 71335298701",
  "Naltrexone NDC 69238279401",
  "Naltrexone NDC 71335301101",
  "Naltrexone NDC 71335301201",
  "Naltrexone NDC 71610096431",
  "Naltrexone NDC 00615857939",
  "Naltrexone NDC 71335303901",
  "Naltrexone NDC 71335304001",
  "Disulfiram NDC 49884015401",
  "Disulfiram NDC 49884015301",
  "Acamprosate NDC 70518461600",
  "Acamprosate NDC 69452035325"
}

parameter "Measurement Period" Interval<DateTime>

context Patient

// Each episode is counted as its first claim, because an episode is not a resource of its own.
define "Initial Population":
  "First Claims"("Qualifying Episodes")

define "Denominator":
  "Initial Population"

define "Numerator 7 Days":
  "First Claims"(("Qualifying Episodes" Episode where "Has Follow-up"(end of Episode.span, 7)))

define "Numerator 14 Days":
  "First Claims"(("Qualifying Episodes" Episode where "Has Follow-up"(end of Episode.span, 14)))

// The second pair of rates leaves out withdrawal management given without a stay.
define "Initial Population With Stay":
  "First Claims"("Qualifying Episodes With Stay")

define "Denominator With Stay":
  "Initial Population With Stay"

define "Numerator 7 Days With Stay":
  "First Claims"(("Qualifying Episodes With Stay" Episode where "Has Follow-up"(end of Episode.span, 7)))

define "Numerator 14 Days With Stay":
  "First Claims"(("Qualifying Episodes With Stay" Episode where "Has Follow-up"(end of Episode.span, 14)))

// ---- Episodes of withdrawal management ----

define "Qualifying Episodes":
  "Episodes" Episode
    where AgeInYearsAt(date from start of "Measurement Period") >= 18
      and end of Episode.span in day of "Discharge Dates Counted"
      and "Is Enrolled For Two Months"(end of Episode.span)

define "Qualifying Episodes With Stay":
  "Qualifying Episodes" Episode
    where not Episode.withoutStay

// January 1 through December 16.
define "Discharge Dates Counted":
  Interval[date from start of "Measurement Period", (date from end of "Measurement Period") - 15 days]

define "Withdrawal Claims":
  "Claims" Claim
    where "Is Withdrawal Management"(Claim)
    return Tuple {
      id: Claim.id.value,
      span: "Withdrawal Days"(Claim),
      withoutStay: "Has Code"(Claim, "Outpatient or ambulatory withdrawal management")
        and not "Has Code"(Claim, "Withdrawal management during a stay") }

// Claims up to two days apart are one episode. Each claim is stretched by one day, so that two claims
// two days apart touch and are joined. The extra day is then taken off the end.
define "Episode Days":
  (collapse ("Withdrawal Claims" Claim
    where Claim.span is not null
    return Interval[start of Claim.span, end of Claim.span + 1 day])) Stretched
    return Interval[start of Stretched, end of Stretched - 1 day]

// The first claim gives the setting. If several claims start on the first day, one with a stay decides.
define "Episodes":
  "Episode Days" Days
    let firstClaims: ("Withdrawal Claims" Claim where start of Claim.span same day as start of Days)
    return Tuple {
      span: Days,
      firstClaimId: Min((firstClaims Claim return Claim.id)),
      withoutStay: not exists (firstClaims Claim where not Claim.withoutStay) }

define function "First Claims"(episodes List<Tuple { span Interval<Date>, firstClaimId String, withoutStay Boolean }>):
  "Claims" Claim
    where exists (episodes Episode where Episode.firstClaimId = Claim.id.value)

define function "Is Withdrawal Management"(claim FHIR.ExplanationOfBenefit):
  "Has Code"(claim, "Withdrawal management during a stay")
    or "Has Code"(claim, "Outpatient or ambulatory withdrawal management")
    or exists (claim.item Line where "Is In"(Line.revenue, "Withdrawal management room"))

// An inpatient claim covers the stay from admission to discharge. Any other claim can also hold later
// care, so only the lines for withdrawal management are used if they have dates.
define function "Withdrawal Days"(claim FHIR.ExplanationOfBenefit):
  if "Is Inpatient"(claim) then "Claim Days"(claim)
    else Coalesce("Withdrawal Line Days"(claim), "Claim Days"(claim))

define function "Withdrawal Line Days"(claim FHIR.ExplanationOfBenefit):
  "Days Between"(
    Min((("Withdrawal Lines"(claim)) Line return "Line First Day"(Line))),
    Max((("Withdrawal Lines"(claim)) Line return end of "Line Days"(Line)))
  )

define function "Withdrawal Lines"(claim FHIR.ExplanationOfBenefit):
  claim.item Line
    where "Is Withdrawal Line"(Line)

define function "Is Withdrawal Line"(line FHIR.ExplanationOfBenefit.Item):
  "Is In"(line.productOrService, "Withdrawal management during a stay")
    or "Is In"(line.productOrService, "Outpatient or ambulatory withdrawal management")
    or "Is In"(line.revenue, "Withdrawal management room")

// ---- Enrollment ----

// All of the month of discharge and all of the next month.
define function "Is Enrolled For Two Months"(discharge Date):
  exists ("Enrolled Spans" Span
    where Span includes day of Interval[
      Date(year from discharge, month from discharge, 1),
      Date(year from discharge, month from discharge, 1) + 2 months - 1 day])

// ---- Follow-up ----

// Medication can be filled on the day of discharge. Other care counts from the next day.
define function "Has Follow-up"(discharge Date, lastDay Integer):
  exists ("Medication Fill Days" Day
    where difference in days between discharge and Day between 0 and lastDay)
  or exists ("Follow-up Care Days" Day
    where difference in days between discharge and Day between 1 and lastDay)

define "Medication Fill Days":
  flatten ("Claims" Claim
    where "Is Pharmacy"(Claim)
      and exists Claim.item
    return all "Medication Days"(Claim))

define function "Medication Days"(claim FHIR.ExplanationOfBenefit):
  claim.item Line
    where "Is In"(Line.productOrService, "Medication for substance use disorder")
      or exists (Line.detail Detail where "Is In"(Detail.productOrService, "Medication for substance use disorder"))
    return "Service Day"(claim, Line)

define "Follow-up Care Days":
  "Days Of Care For Substance Use Disorder" union "Days Of Listed Treatment Services"

// The first way: substance use disorder is the primary diagnosis, with some kinds of care left out.
// Days inside any withdrawal episode, first to last, belong to that episode whichever claim bills them.
define "Days Of Care For Substance Use Disorder":
  (flatten ("Claims For Care" Claim
    where "Has Primary Substance Use Disorder"(Claim)
      and not "Is Emergency Visit"(Claim)
      and not "Is Overdose"(Claim)
    return all "Days Of Care"(Claim))) Day
    where not exists ("Episode Days" Episode where Day in day of Episode)

// The second way: a listed service, with substance use disorder as a diagnosis that is not primary.
define "Days Of Listed Treatment Services":
  flatten ("Claims For Care" Claim
    let listedDays: "Listed Service Days"(Claim)
    where not "Has Primary Substance Use Disorder"(Claim)
      and exists (Claim.diagnosis Diagnosis where "Is Substance Use Disorder"(Diagnosis))
      and listedDays is not null
    return all listedDays)

define "Claims For Care":
  "Claims" Claim
    where not "Is Pharmacy"(Claim)
    return all Claim

// Lines for withdrawal management, laboratory tests and ambulances do not count. Other lines on the same
// claim do. A claim without lines is dated on its first day.
define function "Days Of Care"(claim FHIR.ExplanationOfBenefit):
  if not exists claim.item then { start of "Claim Days"(claim) }
    else flatten (claim.item Line
      where not "Is Laboratory Or Transport"(Line)
        and not "Is Withdrawal Line"(Line)
      return all "Service Days"(claim, Line))

define function "Listed Service Days"(claim FHIR.ExplanationOfBenefit):
  (flatten (claim.item Line
    where "Is In"(Line.productOrService, "Substance use disorder treatment service")
    return all "Service Days"(claim, Line)))
  union (claim.procedure Procedure
    where "Is In"(Procedure.procedure as FHIR.CodeableConcept, "Substance use disorder treatment service")
    return if "Is Inpatient"(claim) then start of "Claim Days"(claim)
      else Coalesce(date from Procedure.date.value, start of "Claim Days"(claim)))

// A line that covers several days, such as residential treatment, is care on each of them. Care during a
// hospital stay is dated on the day of admission.
define function "Service Days"(claim FHIR.ExplanationOfBenefit, line FHIR.ExplanationOfBenefit.Item):
  if "Is Inpatient"(claim) or "Line First Day"(line) is null then { "Service Day"(claim, line) }
    else (expand { "Line Days"(line) } per day) Day
      return start of Day

define function "Line Days"(line FHIR.ExplanationOfBenefit.Item):
  "Days Between"("Line First Day"(line), date from (line.serviced as FHIR.Period)."end".value)

// The first day of care, or the day a medication was filled.
define function "Service Day"(claim FHIR.ExplanationOfBenefit, line FHIR.ExplanationOfBenefit.Item):
  if "Is Inpatient"(claim) then start of "Claim Days"(claim)
    else Coalesce("Line First Day"(line), start of "Claim Days"(claim))

define function "Is Laboratory Or Transport"(line FHIR.ExplanationOfBenefit.Item):
  "Is In"(line.productOrService, "Laboratory or transport service")
    or "Is In"(line.revenue, "Laboratory or transport service")

// A patient admitted to hospital through the emergency department has more than an emergency visit.
define function "Is Emergency Visit"(claim FHIR.ExplanationOfBenefit):
  not "Is Inpatient"(claim)
    and exists (claim.item Line
      where "Is In"(Line.productOrService, "Emergency department visit")
        or "Is In"(Line.revenue, "Emergency department visit"))

// ---- Diagnoses ----

define function "Is Overdose"(claim FHIR.ExplanationOfBenefit):
  exists (claim.diagnosis Diagnosis
    where "Is In"(Diagnosis.diagnosis as FHIR.CodeableConcept, "Overdose"))

// If no diagnosis is marked as principal, the first one listed is used.
define function "Has Primary Substance Use Disorder"(claim FHIR.ExplanationOfBenefit):
  exists (claim.diagnosis Diagnosis
    where "Is Substance Use Disorder"(Diagnosis)
      and ( "Is Principal"(Diagnosis)
        or ( Diagnosis.sequence.value = 1
          and not exists (claim.diagnosis Other where "Is Principal"(Other)) ) ))

define function "Is Principal"(diagnosis FHIR.ExplanationOfBenefit.Diagnosis):
  exists (diagnosis.type Type where "Is In"(Type, "Principal"))

// Tab 3 gives families of codes, such as F10.1xx: abuse (.1) or dependence (.2) of each substance.
define function "Is Substance Use Disorder"(diagnosis FHIR.ExplanationOfBenefit.Diagnosis):
  exists (((diagnosis.diagnosis as FHIR.CodeableConcept).coding) Coding
    where Coding.system.value = 'http://hl7.org/fhir/sid/icd-10-cm'
      and exists ("Substance Use Disorder Families" Family where StartsWith(Coding.code.value, Family)))

define "Substance Use Disorder Families":
  { 'F10.1', 'F10.2', 'F11.1', 'F11.2', 'F12.1', 'F12.2', 'F13.1', 'F13.2', 'F14.1', 'F14.2',
    'F15.1', 'F15.2', 'F16.1', 'F16.2', 'F18.1', 'F18.2', 'F19.1', 'F19.2' }

define function "Has Code"(claim FHIR.ExplanationOfBenefit, listed Concept):
  exists (claim.item Line where "Is In"(Line.productOrService, listed))
    or exists (claim.procedure Procedure where "Is In"(Procedure.procedure as FHIR.CodeableConcept, listed))

define function "Is Inpatient"(claim FHIR.ExplanationOfBenefit):
  "Is In"(claim.subType, "Inpatient")

// ---- Reading claims ----

// Claims that were cancelled or entered in error do not count.
define "Claims":
  [ExplanationOfBenefit] Claim
    where Claim.status = 'active'
      and Claim.use = 'claim'
    return all Claim

define function "Is Pharmacy"(claim FHIR.ExplanationOfBenefit):
  exists (claim.type.coding Coding
    where Coding.system.value = 'http://terminology.hl7.org/CodeSystem/claim-type'
      and Coding.code.value = 'pharmacy')

// "Is any of these codes in the list?" The second part is for a code whose system address starts with
// https (see the next function). It goes through the list code by code, so it looks only at such codes.
define function "Is In"(claimed FHIR.CodeableConcept, listed Concept):
  claimed ~ listed
    or exists ((claimed.coding Coding
      where Coding.system.value in { 'https://www.cms.gov/Medicare/Coding/HCPCSReleaseCodeSets', 'https://www.cms.gov/Medicare/Coding/ICD10' }) Billed
      where exists ((listed.codes Listed where Listed.code = Billed.code.value) SameCode
        where "Is Same Code System"(SameCode.system, Billed.system.value)))

// CARIN Blue Button writes the HCPCS and ICD-10-PCS addresses with https. Both forms are accepted.
define function "Is Same Code System"(listed String, claimed String):
  claimed = listed
    or (listed = 'http://www.cms.gov/Medicare/Coding/HCPCSReleaseCodeSets'
      and claimed = 'https://www.cms.gov/Medicare/Coding/HCPCSReleaseCodeSets')
    or (listed = 'http://www.cms.gov/Medicare/Coding/ICD10'
      and claimed = 'https://www.cms.gov/Medicare/Coding/ICD10')

define function "Claim Days"(claim FHIR.ExplanationOfBenefit):
  "Days Between"(
    Coalesce(
      date from claim.billablePeriod.start.value,
      Min((claim.item Line return "Line First Day"(Line)))),
    date from claim.billablePeriod."end".value
  )

define function "Line First Day"(line FHIR.ExplanationOfBenefit.Item):
  Coalesce(
    (line.serviced as FHIR.date).value,
    date from (line.serviced as FHIR.Period).start.value
  )

// Without an end, or with one before the start, the service is one day long.
define function "Days Between"(first Date, last Date):
  if first is null then null as Interval<Date>
    else if last is null or last before day of first then Interval[first, first]
    else Interval[first, last]

// ---- Enrollment ----

// Spans that touch or overlap are joined. An ended span may be recorded as cancelled.
// A span without an end is still open.
define "Enrolled Spans":
  collapse (
    ([Coverage] Coverage
      where Coverage.status in { 'active', 'cancelled' }
        and Coverage.period.start.value is not null
      return "Days Enrolled"(Coverage))
  )

define function "Days Enrolled"(coverage FHIR.Coverage):
  Interval[
    date from coverage.period.start.value,
    Coalesce(date from coverage.period."end".value, @2999-12-31)]

// ---- Drug codes left out ----

// The steward lists these drug codes too. The current FDA directory on the public terminology server
// does not have them, so they could not be checked and the logic does not use them. Most are obsolete
// or name the inner package of a product whose carton code is in the logic.
// Medication for substance use disorder (190):
//   00054035735 00056001130 00056001170 00074201232 00093323921 00093360021 00093360121 00093360221
//   00093360321 00093365621 00093365721 00093365821 00093365921 00093537801 00093537901 00143924601
//   00228315567 00378876516 00378876616 00378876716 00378876816 00406009201 00406009203 00409201203
//   00409201231 00490005100 00490005130 00490005160 00490005190 00555090210 00781721606 00781722706
//   00781723806 00781724906 03215652101 03215652201 03215652301 03215652401 12496010002 12496010005
//   12496030002 12496030005 12496120201 12496120401 12496120801 12496121201 16590066605 16590066630
//   16590066705 16590066730 16590066790 23490927003 23490927006 23490927009 31722047931 31722048031
//   31722048131 31722048231 35356055530 37803140102 40042001001 42023017901 42291017490 43598057901
//   43598058001 43598058101 43598058201 47781035511 47781035611 47781035711 47781035811 47781040011
//   47781042511 47781047111 47781047211 47781047311 47781047411 47781047511 49452264501 49452264502
//   49452264503 49452480801 49452480802 49999039507 49999039515 49999039530 49999063830 49999063930
//   50268012811 50268012911 50268014411 50268014511 50268014550 50383028733 50383029433 50742036401
//   50742036501 50742039701 50742039801 51079024101 51285027502 51552076502 51552109505 51927275300
//   51927354800 51927360200 52152010502 52152010504 52152010530 52427069211 52427069411 52427069811
//   52427071211 52959030430 52959074930 54569179002 54569549600 54569576700 54569672000 54569913900
//   55045329601 55045378403 55154307506 55154307606 55154496206 55700018430 55812033301 55812033302
//   55812033303 55887031204 55887031215 58284021691 58284022491 58284022891 58284023291 58284026491
//   58284029691 58597840701 58597840702 58597840704 58597840706 59385001201 59385001401 59385001601
//   60429058611 60429058711 60505705300 60505705400 60687012195 60687048111 60687049211 60687062611
//   60687063711 62991159401 62991159402 63275992208 63370015810 63370015815 63370015825 63370015835
//   63370015845 63370090506 63370090509 63370090510 63370090515 63874108403 63874108503 63874117303
//   63874117403 63874117503 64850030050 65473070601 65473070701 65694010003 65694010010 65757030202
//   66336001530 66336001630 68071138003 68071151003 68084029111 68094085359 68115068030 68258299103
//   68258299903 68788708460 70350782001 70518457001 70518457101 70518461601
