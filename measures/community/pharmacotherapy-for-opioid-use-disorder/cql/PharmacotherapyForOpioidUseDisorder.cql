library PharmacotherapyForOpioidUseDisorder version '0.1.0'

// The measure is calculated from claims, read here as ExplanationOfBenefit in the shape of the
// CARIN Blue Button profiles. QI-Core has no profile for that type.
using FHIR version '4.0.1'

include FHIRHelpers version '4.4.000' called FHIRHelpers

codesystem "ICD10CM": 'http://hl7.org/fhir/sid/icd-10-cm'
codesystem "HCPCS": 'http://www.cms.gov/Medicare/Coding/HCPCSReleaseCodeSets'
codesystem "NDC": 'http://hl7.org/fhir/sid/ndc'

// The code lists come first, as CQL requires. The logic starts at "context Patient", near the end.

// Opioid use disorder: abuse, dependence, and either one in remission (tab 1 of the steward's value sets).
// The steward lists F11.189, which is not an ICD-10-CM code. Its description belongs to F11.188.
code "F11.1 Opioid abuse": 'F11.1' from "ICD10CM"
code "F11.10 Opioid abuse, uncomplicated": 'F11.10' from "ICD10CM"
code "F11.11 Opioid abuse, in remission": 'F11.11' from "ICD10CM"
code "F11.12 Opioid abuse with intoxication": 'F11.12' from "ICD10CM"
code "F11.120 Opioid abuse with intoxication, uncomplicated": 'F11.120' from "ICD10CM"
code "F11.121 Opioid abuse with intoxication delirium": 'F11.121' from "ICD10CM"
code "F11.122 Opioid abuse with intoxication with perceptual disturbance": 'F11.122' from "ICD10CM"
code "F11.129 Opioid abuse with intoxication, unspecified": 'F11.129' from "ICD10CM"
code "F11.13 Opioid abuse with withdrawal": 'F11.13' from "ICD10CM"
code "F11.14 Opioid abuse with opioid-induced mood disorder": 'F11.14' from "ICD10CM"
code "F11.15 Opioid abuse with opioid-induced psychotic disorder": 'F11.15' from "ICD10CM"
code "F11.150 Opioid abuse with opioid-induced psychotic disorder with delusions": 'F11.150' from "ICD10CM"
code "F11.151 Opioid abuse with opioid-induced psychotic disorder with hallucinations": 'F11.151' from "ICD10CM"
code "F11.159 Opioid abuse with opioid-induced psychotic disorder, unspecified": 'F11.159' from "ICD10CM"
code "F11.18 Opioid abuse with other opioid-induced disorder": 'F11.18' from "ICD10CM"
code "F11.181 Opioid abuse with opioid-induced sexual dysfunction": 'F11.181' from "ICD10CM"
code "F11.182 Opioid abuse with opioid-induced sleep disorder": 'F11.182' from "ICD10CM"
code "F11.188 Opioid abuse with other opioid-induced disorder": 'F11.188' from "ICD10CM"
code "F11.19 Opioid abuse with unspecified opioid-induced disorder": 'F11.19' from "ICD10CM"
code "F11.2 Opioid dependence": 'F11.2' from "ICD10CM"
code "F11.20 Opioid dependence, uncomplicated": 'F11.20' from "ICD10CM"
code "F11.21 Opioid dependence, in remission": 'F11.21' from "ICD10CM"
code "F11.22 Opioid dependence with intoxication": 'F11.22' from "ICD10CM"
code "F11.220 Opioid dependence with intoxication, uncomplicated": 'F11.220' from "ICD10CM"
code "F11.221 Opioid dependence with intoxication delirium": 'F11.221' from "ICD10CM"
code "F11.222 Opioid dependence with intoxication with perceptual disturbance": 'F11.222' from "ICD10CM"
code "F11.229 Opioid dependence with intoxication, unspecified": 'F11.229' from "ICD10CM"
code "F11.23 Opioid dependence with withdrawal": 'F11.23' from "ICD10CM"
code "F11.24 Opioid dependence with opioid-induced mood disorder": 'F11.24' from "ICD10CM"
code "F11.25 Opioid dependence with opioid-induced psychotic disorder": 'F11.25' from "ICD10CM"
code "F11.250 Opioid dependence with opioid-induced psychotic disorder with delusions": 'F11.250' from "ICD10CM"
code "F11.251 Opioid dependence with opioid-induced psychotic disorder with hallucinations": 'F11.251' from "ICD10CM"
code "F11.259 Opioid dependence with opioid-induced psychotic disorder, unspecified": 'F11.259' from "ICD10CM"
code "F11.28 Opioid dependence with other opioid-induced disorder": 'F11.28' from "ICD10CM"
code "F11.281 Opioid dependence with opioid-induced sexual dysfunction": 'F11.281' from "ICD10CM"
code "F11.282 Opioid dependence with opioid-induced sleep disorder": 'F11.282' from "ICD10CM"
code "F11.288 Opioid dependence with other opioid-induced disorder": 'F11.288' from "ICD10CM"
code "F11.29 Opioid dependence with unspecified opioid-induced disorder": 'F11.29' from "ICD10CM"
concept "Opioid use disorder": {
  "F11.1 Opioid abuse",
  "F11.10 Opioid abuse, uncomplicated",
  "F11.11 Opioid abuse, in remission",
  "F11.12 Opioid abuse with intoxication",
  "F11.120 Opioid abuse with intoxication, uncomplicated",
  "F11.121 Opioid abuse with intoxication delirium",
  "F11.122 Opioid abuse with intoxication with perceptual disturbance",
  "F11.129 Opioid abuse with intoxication, unspecified",
  "F11.13 Opioid abuse with withdrawal",
  "F11.14 Opioid abuse with opioid-induced mood disorder",
  "F11.15 Opioid abuse with opioid-induced psychotic disorder",
  "F11.150 Opioid abuse with opioid-induced psychotic disorder with delusions",
  "F11.151 Opioid abuse with opioid-induced psychotic disorder with hallucinations",
  "F11.159 Opioid abuse with opioid-induced psychotic disorder, unspecified",
  "F11.18 Opioid abuse with other opioid-induced disorder",
  "F11.181 Opioid abuse with opioid-induced sexual dysfunction",
  "F11.182 Opioid abuse with opioid-induced sleep disorder",
  "F11.188 Opioid abuse with other opioid-induced disorder",
  "F11.19 Opioid abuse with unspecified opioid-induced disorder",
  "F11.2 Opioid dependence",
  "F11.20 Opioid dependence, uncomplicated",
  "F11.21 Opioid dependence, in remission",
  "F11.22 Opioid dependence with intoxication",
  "F11.220 Opioid dependence with intoxication, uncomplicated",
  "F11.221 Opioid dependence with intoxication delirium",
  "F11.222 Opioid dependence with intoxication with perceptual disturbance",
  "F11.229 Opioid dependence with intoxication, unspecified",
  "F11.23 Opioid dependence with withdrawal",
  "F11.24 Opioid dependence with opioid-induced mood disorder",
  "F11.25 Opioid dependence with opioid-induced psychotic disorder",
  "F11.250 Opioid dependence with opioid-induced psychotic disorder with delusions",
  "F11.251 Opioid dependence with opioid-induced psychotic disorder with hallucinations",
  "F11.259 Opioid dependence with opioid-induced psychotic disorder, unspecified",
  "F11.28 Opioid dependence with other opioid-induced disorder",
  "F11.281 Opioid dependence with opioid-induced sexual dysfunction",
  "F11.282 Opioid dependence with opioid-induced sleep disorder",
  "F11.288 Opioid dependence with other opioid-induced disorder",
  "F11.29 Opioid dependence with unspecified opioid-induced disorder"
}

// Medications, in the four groups of tab 2 of the steward's value sets.

// Buprenorphine.
code "J0570 Buprenorphine implant 74.2 mg": 'J0570' from "HCPCS"
code "J0571 Buprenorphine oral 1 mg": 'J0571' from "HCPCS"
code "J0572 Buprenorphine/Naloxone up to 3 mg buprenorphine": 'J0572' from "HCPCS"
code "J0573 Buprenorphine/Naloxone 3.1 to 6 mg buprenorphine": 'J0573' from "HCPCS"
code "J0574 Buprenorphine/Naloxone 6.1 to 10 mg buprenorphine": 'J0574' from "HCPCS"
code "J0575 Buprenorphine/Naloxone over 10 mg buprenorphine": 'J0575' from "HCPCS"
code "J0592 Buprenorphine Hydrochloride": 'J0592' from "HCPCS"
code "Q9991 Injection, buprenorphine extended-release (Sublocade), less than or equal to 100 mg": 'Q9991' from "HCPCS"
code "Q9992 Injection, buprenorphine extended-release (Sublocade), greater than 100 mg": 'Q9992' from "HCPCS"
code "G2068 Medication assisted treatment, buprenorphine (oral)": 'G2068' from "HCPCS"
code "G2069 Medication assisted treatment, buprenorphine (injectable)": 'G2069' from "HCPCS"
code "G2070 Medication assisted treatment, buprenorphine (implant insertion)": 'G2070' from "HCPCS"
code "G2072 Medication assisted treatment, buprenorphine (implant insertion and removal)": 'G2072' from "HCPCS"
code "G2079 Take-home supplies of oral buprenorphine": 'G2079' from "HCPCS"
code "G2215 Take-home supplies of nasal naloxone": 'G2215' from "HCPCS"
code "G2216 Take-home supplies of injectable naloxone": 'G2216' from "HCPCS"
code "Buprenorphine NDC 00054017613": '00054017613' from "NDC"
code "Buprenorphine NDC 00054017713": '00054017713' from "NDC"
code "Buprenorphine NDC 00054018813": '00054018813' from "NDC"
code "Buprenorphine NDC 00054018913": '00054018913' from "NDC"
code "Buprenorphine NDC 00093537856": '00093537856' from "NDC"
code "Buprenorphine NDC 00093537956": '00093537956' from "NDC"
code "Buprenorphine NDC 00093572056": '00093572056' from "NDC"
code "Buprenorphine NDC 00093572156": '00093572156' from "NDC"
code "Buprenorphine NDC 00228315303": '00228315303' from "NDC"
code "Buprenorphine NDC 00228315403": '00228315403' from "NDC"
code "Buprenorphine NDC 00228315473": '00228315473' from "NDC"
code "Buprenorphine NDC 00228315503": '00228315503' from "NDC"
code "Buprenorphine NDC 00228315573": '00228315573' from "NDC"
code "Buprenorphine NDC 00228315603": '00228315603' from "NDC"
code "Buprenorphine NDC 00378092393": '00378092393' from "NDC"
code "Buprenorphine NDC 00378092493": '00378092493' from "NDC"
code "Buprenorphine NDC 00378876593": '00378876593' from "NDC"
code "Buprenorphine NDC 00378876693": '00378876693' from "NDC"
code "Buprenorphine NDC 00378876793": '00378876793' from "NDC"
code "Buprenorphine NDC 00378876893": '00378876893' from "NDC"
code "Buprenorphine NDC 00406192303": '00406192303' from "NDC"
code "Buprenorphine NDC 00406192403": '00406192403' from "NDC"
code "Buprenorphine NDC 00406800503": '00406800503' from "NDC"
code "Buprenorphine NDC 00406802003": '00406802003' from "NDC"
code "Buprenorphine NDC 00781721664": '00781721664' from "NDC"
code "Buprenorphine NDC 00781722764": '00781722764' from "NDC"
code "Buprenorphine NDC 00781723864": '00781723864' from "NDC"
code "Buprenorphine NDC 00781724964": '00781724964' from "NDC"
code "Buprenorphine NDC 00904700906": '00904700906' from "NDC"
code "Buprenorphine NDC 00904701006": '00904701006' from "NDC"
code "Buprenorphine NDC 12496010001": '12496010001' from "NDC"
code "Buprenorphine NDC 12496030001": '12496030001' from "NDC"
code "Buprenorphine NDC 12496120203": '12496120203' from "NDC"
code "Buprenorphine NDC 12496120403": '12496120403' from "NDC"
code "Buprenorphine NDC 12496120803": '12496120803' from "NDC"
code "Buprenorphine NDC 12496121203": '12496121203' from "NDC"
code "Buprenorphine NDC 12496127802": '12496127802' from "NDC"
code "Buprenorphine NDC 12496128302": '12496128302' from "NDC"
code "Buprenorphine NDC 12496130602": '12496130602' from "NDC"
code "Buprenorphine NDC 12496131002": '12496131002' from "NDC"
code "Buprenorphine NDC 16729054910": '16729054910' from "NDC"
code "Buprenorphine NDC 16729055010": '16729055010' from "NDC"
code "Buprenorphine NDC 35356000407": '35356000407' from "NDC"
code "Buprenorphine NDC 35356000430": '35356000430' from "NDC"
code "Buprenorphine NDC 35356055630": '35356055630' from "NDC"
code "Buprenorphine NDC 38779088800": '38779088800' from "NDC"
code "Buprenorphine NDC 38779088801": '38779088801' from "NDC"
code "Buprenorphine NDC 38779088803": '38779088803' from "NDC"
code "Buprenorphine NDC 38779088805": '38779088805' from "NDC"
code "Buprenorphine NDC 38779088806": '38779088806' from "NDC"
code "Buprenorphine NDC 38779088809": '38779088809' from "NDC"
code "Buprenorphine NDC 42291017430": '42291017430' from "NDC"
code "Buprenorphine NDC 42291017530": '42291017530' from "NDC"
code "Buprenorphine NDC 42858050103": '42858050103' from "NDC"
code "Buprenorphine NDC 42858050203": '42858050203' from "NDC"
code "Buprenorphine NDC 43063018407": '43063018407' from "NDC"
code "Buprenorphine NDC 43063018430": '43063018430' from "NDC"
code "Buprenorphine NDC 43063075306": '43063075306' from "NDC"
code "Buprenorphine NDC 43598057930": '43598057930' from "NDC"
code "Buprenorphine NDC 43598058030": '43598058030' from "NDC"
code "Buprenorphine NDC 43598058130": '43598058130' from "NDC"
code "Buprenorphine NDC 43598058230": '43598058230' from "NDC"
code "Buprenorphine NDC 47781035503": '47781035503' from "NDC"
code "Buprenorphine NDC 47781035603": '47781035603' from "NDC"
code "Buprenorphine NDC 47781035703": '47781035703' from "NDC"
code "Buprenorphine NDC 47781035803": '47781035803' from "NDC"
code "Buprenorphine NDC 49452825301": '49452825301' from "NDC"
code "Buprenorphine NDC 49452825302": '49452825302' from "NDC"
code "Buprenorphine NDC 49452825303": '49452825303' from "NDC"
code "Buprenorphine NDC 49452825304": '49452825304' from "NDC"
code "Buprenorphine NDC 49452825305": '49452825305' from "NDC"
code "Buprenorphine NDC 50090292400": '50090292400' from "NDC"
code "Buprenorphine NDC 50268014415": '50268014415' from "NDC"
code "Buprenorphine NDC 50268014515": '50268014515' from "NDC"
code "Buprenorphine NDC 50383028793": '50383028793' from "NDC"
code "Buprenorphine NDC 50383029493": '50383029493' from "NDC"
code "Buprenorphine NDC 50383092493": '50383092493' from "NDC"
code "Buprenorphine NDC 50383093093": '50383093093' from "NDC"
code "Buprenorphine NDC 51552076501": '51552076501' from "NDC"
code "Buprenorphine NDC 51552076506": '51552076506' from "NDC"
code "Buprenorphine NDC 51552076509": '51552076509' from "NDC"
code "Buprenorphine NDC 51927101200": '51927101200' from "NDC"
code "Buprenorphine NDC 52427069203": '52427069203' from "NDC"
code "Buprenorphine NDC 52427069403": '52427069403' from "NDC"
code "Buprenorphine NDC 52427069803": '52427069803' from "NDC"
code "Buprenorphine NDC 52427071203": '52427071203' from "NDC"
code "Buprenorphine NDC 52440010014": '52440010014' from "NDC"
code "Buprenorphine NDC 53217013830": '53217013830' from "NDC"
code "Buprenorphine NDC 53217024630": '53217024630' from "NDC"
code "Buprenorphine NDC 54123011430": '54123011430' from "NDC"
code "Buprenorphine NDC 54123090730": '54123090730' from "NDC"
code "Buprenorphine NDC 54123091430": '54123091430' from "NDC"
code "Buprenorphine NDC 54123092930": '54123092930' from "NDC"
code "Buprenorphine NDC 54123095730": '54123095730' from "NDC"
code "Buprenorphine NDC 54123098630": '54123098630' from "NDC"
code "Buprenorphine NDC 54569573900": '54569573900' from "NDC"
code "Buprenorphine NDC 54569573901": '54569573901' from "NDC"
code "Buprenorphine NDC 54569573902": '54569573902' from "NDC"
code "Buprenorphine NDC 54569639900": '54569639900' from "NDC"
code "Buprenorphine NDC 54569640800": '54569640800' from "NDC"
code "Buprenorphine NDC 54569657800": '54569657800' from "NDC"
code "Buprenorphine NDC 54868570700": '54868570700' from "NDC"
code "Buprenorphine NDC 54868570701": '54868570701' from "NDC"
code "Buprenorphine NDC 54868570702": '54868570702' from "NDC"
code "Buprenorphine NDC 54868570703": '54868570703' from "NDC"
code "Buprenorphine NDC 54868570704": '54868570704' from "NDC"
code "Buprenorphine NDC 54868575000": '54868575000' from "NDC"
code "Buprenorphine NDC 55700014730": '55700014730' from "NDC"
code "Buprenorphine NDC 55700030230": '55700030230' from "NDC"
code "Buprenorphine NDC 55700030330": '55700030330' from "NDC"
code "Buprenorphine NDC 55700090130": '55700090130' from "NDC"
code "Buprenorphine NDC 58284010014": '58284010014' from "NDC"
code "Buprenorphine NDC 59385001230": '59385001230' from "NDC"
code "Buprenorphine NDC 59385001430": '59385001430' from "NDC"
code "Buprenorphine NDC 59385001630": '59385001630' from "NDC"
code "Buprenorphine NDC 60429058630": '60429058630' from "NDC"
code "Buprenorphine NDC 60429058633": '60429058633' from "NDC"
code "Buprenorphine NDC 60429058730": '60429058730' from "NDC"
code "Buprenorphine NDC 60429058733": '60429058733' from "NDC"
code "Buprenorphine NDC 60687048121": '60687048121' from "NDC"
code "Buprenorphine NDC 60687049221": '60687049221' from "NDC"
code "Buprenorphine NDC 62175045232": '62175045232' from "NDC"
code "Buprenorphine NDC 62175045832": '62175045832' from "NDC"
code "Buprenorphine NDC 62756045983": '62756045983' from "NDC"
code "Buprenorphine NDC 62756046083": '62756046083' from "NDC"
code "Buprenorphine NDC 62756096983": '62756096983' from "NDC"
code "Buprenorphine NDC 62756097083": '62756097083' from "NDC"
code "Buprenorphine NDC 62991158301": '62991158301' from "NDC"
code "Buprenorphine NDC 62991158302": '62991158302' from "NDC"
code "Buprenorphine NDC 62991158303": '62991158303' from "NDC"
code "Buprenorphine NDC 62991158304": '62991158304' from "NDC"
code "Buprenorphine NDC 62991158306": '62991158306' from "NDC"
code "Buprenorphine NDC 62991158307": '62991158307' from "NDC"
code "Buprenorphine NDC 62991158308": '62991158308' from "NDC"
code "Buprenorphine NDC 63275992201": '63275992201' from "NDC"
code "Buprenorphine NDC 63275992202": '63275992202' from "NDC"
code "Buprenorphine NDC 63275992203": '63275992203' from "NDC"
code "Buprenorphine NDC 63275992204": '63275992204' from "NDC"
code "Buprenorphine NDC 63275992205": '63275992205' from "NDC"
code "Buprenorphine NDC 63275992207": '63275992207' from "NDC"
code "Buprenorphine NDC 63275992209": '63275992209' from "NDC"
code "Buprenorphine NDC 63629402801": '63629402801' from "NDC"
code "Buprenorphine NDC 63629403401": '63629403401' from "NDC"
code "Buprenorphine NDC 63629403402": '63629403402' from "NDC"
code "Buprenorphine NDC 63629403403": '63629403403' from "NDC"
code "Buprenorphine NDC 63629409201": '63629409201' from "NDC"
code "Buprenorphine NDC 65162041503": '65162041503' from "NDC"
code "Buprenorphine NDC 65162041603": '65162041603' from "NDC"
code "Buprenorphine NDC 68308020230": '68308020230' from "NDC"
code "Buprenorphine NDC 68308020830": '68308020830' from "NDC"
code "Buprenorphine NDC 71335095001": '71335095001' from "NDC"
code "Buprenorphine NDC 71335095002": '71335095002' from "NDC"
code "Buprenorphine NDC 71335095003": '71335095003' from "NDC"
code "Buprenorphine NDC 71335115401": '71335115401' from "NDC"
code "Buprenorphine NDC 71335115402": '71335115402' from "NDC"
code "Buprenorphine NDC 71335115403": '71335115403' from "NDC"
code "Buprenorphine NDC 71335116301": '71335116301' from "NDC"
code "Buprenorphine NDC 71335116302": '71335116302' from "NDC"
code "Buprenorphine NDC 71335116303": '71335116303' from "NDC"
code "Buprenorphine NDC 71335129601": '71335129601' from "NDC"
code "Buprenorphine NDC 43063066706": '43063066706' from "NDC"
code "Buprenorphine NDC 00228315373": '00228315373' from "NDC"
code "Buprenorphine NDC 00228315673": '00228315673' from "NDC"
code "Buprenorphine NDC 61786091102": '61786091102' from "NDC"
code "Buprenorphine NDC 61786091202": '61786091202' from "NDC"
code "Buprenorphine NDC 00517072505": '00517072505' from "NDC"
code "Buprenorphine NDC 42023017910": '42023017910' from "NDC"
code "Buprenorphine NDC 49349055402": '49349055402' from "NDC"
code "Buprenorphine NDC 50090157100": '50090157100' from "NDC"
code "Buprenorphine NDC 52125067802": '52125067802' from "NDC"
code "Buprenorphine NDC 55154496204": '55154496204' from "NDC"
code "Buprenorphine NDC 63629409202": '63629409202' from "NDC"
code "Buprenorphine NDC 64725093004": '64725093004' from "NDC"
code "Buprenorphine NDC 64725192404": '64725192404' from "NDC"
code "Buprenorphine NDC 00406192309": '00406192309' from "NDC"
code "Buprenorphine NDC 00406192409": '00406192409' from "NDC"
code "Buprenorphine NDC 63629507401": '63629507401' from "NDC"
code "Buprenorphine NDC 65162041509": '65162041509' from "NDC"
code "Buprenorphine NDC 65162041609": '65162041609' from "NDC"
code "Buprenorphine NDC 61786067802": '61786067802' from "NDC"
code "Buprenorphine NDC 63629402802": '63629402802' from "NDC"
code "Buprenorphine NDC 63629403404": '63629403404' from "NDC"
code "Buprenorphine NDC 00121101830": '00121101830' from "NDC"
code "Buprenorphine NDC 00121101930": '00121101930' from "NDC"
code "Buprenorphine NDC 00121203630": '00121203630' from "NDC"
code "Buprenorphine NDC 00121203830": '00121203830' from "NDC"
code "Buprenorphine NDC 00904715404": '00904715404' from "NDC"
code "Buprenorphine NDC 00904715504": '00904715504' from "NDC"
code "Buprenorphine NDC 42858060103": '42858060103' from "NDC"
code "Buprenorphine NDC 42858060203": '42858060203' from "NDC"
code "Buprenorphine NDC 50742036430": '50742036430' from "NDC"
code "Buprenorphine NDC 50742036530": '50742036530' from "NDC"
code "Buprenorphine NDC 51552076503": '51552076503' from "NDC"
code "Buprenorphine NDC 51862060830": '51862060830' from "NDC"
code "Buprenorphine NDC 58284020801": '58284020801' from "NDC"
code "Buprenorphine NDC 58284021601": '58284021601' from "NDC"
code "Buprenorphine NDC 58284022401": '58284022401' from "NDC"
code "Buprenorphine NDC 58284022801": '58284022801' from "NDC"
code "Buprenorphine NDC 58284023201": '58284023201' from "NDC"
code "Buprenorphine NDC 58284026401": '58284026401' from "NDC"
code "Buprenorphine NDC 58284029601": '58284029601' from "NDC"
code "Buprenorphine NDC 60687062665": '60687062665' from "NDC"
code "Buprenorphine NDC 60687063765": '60687063765' from "NDC"
code "Buprenorphine NDC 63629712501": '63629712501' from "NDC"
code "Buprenorphine NDC 63629712502": '63629712502' from "NDC"
code "Buprenorphine NDC 63629712601": '63629712601' from "NDC"
code "Buprenorphine NDC 63629712602": '63629712602' from "NDC"
code "Buprenorphine NDC 63629947501": '63629947501' from "NDC"
code "Buprenorphine NDC 63629948201": '63629948201' from "NDC"
code "Buprenorphine NDC 63629948301": '63629948301' from "NDC"
code "Buprenorphine NDC 70518100700": '70518100700' from "NDC"
code "Buprenorphine NDC 70518162500": '70518162500' from "NDC"
code "Buprenorphine NDC 70518201400": '70518201400' from "NDC"
code "Buprenorphine NDC 70518201401": '70518201401' from "NDC"
code "Buprenorphine NDC 70518221700": '70518221700' from "NDC"
code "Buprenorphine NDC 70518221800": '70518221800' from "NDC"
code "Buprenorphine NDC 70518222600": '70518222600' from "NDC"
code "Buprenorphine NDC 70518222601": '70518222601' from "NDC"
code "Buprenorphine NDC 70518222602": '70518222602' from "NDC"
code "Buprenorphine NDC 70518222603": '70518222603' from "NDC"
code "Buprenorphine NDC 70518231100": '70518231100' from "NDC"
code "Buprenorphine NDC 70518312900": '70518312900' from "NDC"
code "Buprenorphine NDC 70518338900": '70518338900' from "NDC"
code "Buprenorphine NDC 71335137801": '71335137801' from "NDC"
code "Buprenorphine NDC 71335172501": '71335172501' from "NDC"
code "Buprenorphine NDC 71335172502": '71335172502' from "NDC"
code "Buprenorphine NDC 71335185801": '71335185801' from "NDC"
code "Buprenorphine NDC 71335185802": '71335185802' from "NDC"
code "Buprenorphine NDC 82393011503": '82393011503' from "NDC"
code "Buprenorphine NDC 82393011504": '82393011504' from "NDC"
code "Buprenorphine NDC 82393011505": '82393011505' from "NDC"
code "Buprenorphine NDC 82393011507": '82393011507' from "NDC"
code "Buprenorphine NDC 82393011508": '82393011508' from "NDC"
concept "Buprenorphine": {
  "J0570 Buprenorphine implant 74.2 mg",
  "J0571 Buprenorphine oral 1 mg",
  "J0572 Buprenorphine/Naloxone up to 3 mg buprenorphine",
  "J0573 Buprenorphine/Naloxone 3.1 to 6 mg buprenorphine",
  "J0574 Buprenorphine/Naloxone 6.1 to 10 mg buprenorphine",
  "J0575 Buprenorphine/Naloxone over 10 mg buprenorphine",
  "J0592 Buprenorphine Hydrochloride",
  "Q9991 Injection, buprenorphine extended-release (Sublocade), less than or equal to 100 mg",
  "Q9992 Injection, buprenorphine extended-release (Sublocade), greater than 100 mg",
  "G2068 Medication assisted treatment, buprenorphine (oral)",
  "G2069 Medication assisted treatment, buprenorphine (injectable)",
  "G2070 Medication assisted treatment, buprenorphine (implant insertion)",
  "G2072 Medication assisted treatment, buprenorphine (implant insertion and removal)",
  "G2079 Take-home supplies of oral buprenorphine",
  "G2215 Take-home supplies of nasal naloxone",
  "G2216 Take-home supplies of injectable naloxone",
  "Buprenorphine NDC 00054017613",
  "Buprenorphine NDC 00054017713",
  "Buprenorphine NDC 00054018813",
  "Buprenorphine NDC 00054018913",
  "Buprenorphine NDC 00093537856",
  "Buprenorphine NDC 00093537956",
  "Buprenorphine NDC 00093572056",
  "Buprenorphine NDC 00093572156",
  "Buprenorphine NDC 00228315303",
  "Buprenorphine NDC 00228315403",
  "Buprenorphine NDC 00228315473",
  "Buprenorphine NDC 00228315503",
  "Buprenorphine NDC 00228315573",
  "Buprenorphine NDC 00228315603",
  "Buprenorphine NDC 00378092393",
  "Buprenorphine NDC 00378092493",
  "Buprenorphine NDC 00378876593",
  "Buprenorphine NDC 00378876693",
  "Buprenorphine NDC 00378876793",
  "Buprenorphine NDC 00378876893",
  "Buprenorphine NDC 00406192303",
  "Buprenorphine NDC 00406192403",
  "Buprenorphine NDC 00406800503",
  "Buprenorphine NDC 00406802003",
  "Buprenorphine NDC 00781721664",
  "Buprenorphine NDC 00781722764",
  "Buprenorphine NDC 00781723864",
  "Buprenorphine NDC 00781724964",
  "Buprenorphine NDC 00904700906",
  "Buprenorphine NDC 00904701006",
  "Buprenorphine NDC 12496010001",
  "Buprenorphine NDC 12496030001",
  "Buprenorphine NDC 12496120203",
  "Buprenorphine NDC 12496120403",
  "Buprenorphine NDC 12496120803",
  "Buprenorphine NDC 12496121203",
  "Buprenorphine NDC 12496127802",
  "Buprenorphine NDC 12496128302",
  "Buprenorphine NDC 12496130602",
  "Buprenorphine NDC 12496131002",
  "Buprenorphine NDC 16729054910",
  "Buprenorphine NDC 16729055010",
  "Buprenorphine NDC 35356000407",
  "Buprenorphine NDC 35356000430",
  "Buprenorphine NDC 35356055630",
  "Buprenorphine NDC 38779088800",
  "Buprenorphine NDC 38779088801",
  "Buprenorphine NDC 38779088803",
  "Buprenorphine NDC 38779088805",
  "Buprenorphine NDC 38779088806",
  "Buprenorphine NDC 38779088809",
  "Buprenorphine NDC 42291017430",
  "Buprenorphine NDC 42291017530",
  "Buprenorphine NDC 42858050103",
  "Buprenorphine NDC 42858050203",
  "Buprenorphine NDC 43063018407",
  "Buprenorphine NDC 43063018430",
  "Buprenorphine NDC 43063075306",
  "Buprenorphine NDC 43598057930",
  "Buprenorphine NDC 43598058030",
  "Buprenorphine NDC 43598058130",
  "Buprenorphine NDC 43598058230",
  "Buprenorphine NDC 47781035503",
  "Buprenorphine NDC 47781035603",
  "Buprenorphine NDC 47781035703",
  "Buprenorphine NDC 47781035803",
  "Buprenorphine NDC 49452825301",
  "Buprenorphine NDC 49452825302",
  "Buprenorphine NDC 49452825303",
  "Buprenorphine NDC 49452825304",
  "Buprenorphine NDC 49452825305",
  "Buprenorphine NDC 50090292400",
  "Buprenorphine NDC 50268014415",
  "Buprenorphine NDC 50268014515",
  "Buprenorphine NDC 50383028793",
  "Buprenorphine NDC 50383029493",
  "Buprenorphine NDC 50383092493",
  "Buprenorphine NDC 50383093093",
  "Buprenorphine NDC 51552076501",
  "Buprenorphine NDC 51552076506",
  "Buprenorphine NDC 51552076509",
  "Buprenorphine NDC 51927101200",
  "Buprenorphine NDC 52427069203",
  "Buprenorphine NDC 52427069403",
  "Buprenorphine NDC 52427069803",
  "Buprenorphine NDC 52427071203",
  "Buprenorphine NDC 52440010014",
  "Buprenorphine NDC 53217013830",
  "Buprenorphine NDC 53217024630",
  "Buprenorphine NDC 54123011430",
  "Buprenorphine NDC 54123090730",
  "Buprenorphine NDC 54123091430",
  "Buprenorphine NDC 54123092930",
  "Buprenorphine NDC 54123095730",
  "Buprenorphine NDC 54123098630",
  "Buprenorphine NDC 54569573900",
  "Buprenorphine NDC 54569573901",
  "Buprenorphine NDC 54569573902",
  "Buprenorphine NDC 54569639900",
  "Buprenorphine NDC 54569640800",
  "Buprenorphine NDC 54569657800",
  "Buprenorphine NDC 54868570700",
  "Buprenorphine NDC 54868570701",
  "Buprenorphine NDC 54868570702",
  "Buprenorphine NDC 54868570703",
  "Buprenorphine NDC 54868570704",
  "Buprenorphine NDC 54868575000",
  "Buprenorphine NDC 55700014730",
  "Buprenorphine NDC 55700030230",
  "Buprenorphine NDC 55700030330",
  "Buprenorphine NDC 55700090130",
  "Buprenorphine NDC 58284010014",
  "Buprenorphine NDC 59385001230",
  "Buprenorphine NDC 59385001430",
  "Buprenorphine NDC 59385001630",
  "Buprenorphine NDC 60429058630",
  "Buprenorphine NDC 60429058633",
  "Buprenorphine NDC 60429058730",
  "Buprenorphine NDC 60429058733",
  "Buprenorphine NDC 60687048121",
  "Buprenorphine NDC 60687049221",
  "Buprenorphine NDC 62175045232",
  "Buprenorphine NDC 62175045832",
  "Buprenorphine NDC 62756045983",
  "Buprenorphine NDC 62756046083",
  "Buprenorphine NDC 62756096983",
  "Buprenorphine NDC 62756097083",
  "Buprenorphine NDC 62991158301",
  "Buprenorphine NDC 62991158302",
  "Buprenorphine NDC 62991158303",
  "Buprenorphine NDC 62991158304",
  "Buprenorphine NDC 62991158306",
  "Buprenorphine NDC 62991158307",
  "Buprenorphine NDC 62991158308",
  "Buprenorphine NDC 63275992201",
  "Buprenorphine NDC 63275992202",
  "Buprenorphine NDC 63275992203",
  "Buprenorphine NDC 63275992204",
  "Buprenorphine NDC 63275992205",
  "Buprenorphine NDC 63275992207",
  "Buprenorphine NDC 63275992209",
  "Buprenorphine NDC 63629402801",
  "Buprenorphine NDC 63629403401",
  "Buprenorphine NDC 63629403402",
  "Buprenorphine NDC 63629403403",
  "Buprenorphine NDC 63629409201",
  "Buprenorphine NDC 65162041503",
  "Buprenorphine NDC 65162041603",
  "Buprenorphine NDC 68308020230",
  "Buprenorphine NDC 68308020830",
  "Buprenorphine NDC 71335095001",
  "Buprenorphine NDC 71335095002",
  "Buprenorphine NDC 71335095003",
  "Buprenorphine NDC 71335115401",
  "Buprenorphine NDC 71335115402",
  "Buprenorphine NDC 71335115403",
  "Buprenorphine NDC 71335116301",
  "Buprenorphine NDC 71335116302",
  "Buprenorphine NDC 71335116303",
  "Buprenorphine NDC 71335129601",
  "Buprenorphine NDC 43063066706",
  "Buprenorphine NDC 00228315373",
  "Buprenorphine NDC 00228315673",
  "Buprenorphine NDC 61786091102",
  "Buprenorphine NDC 61786091202",
  "Buprenorphine NDC 00517072505",
  "Buprenorphine NDC 42023017910",
  "Buprenorphine NDC 49349055402",
  "Buprenorphine NDC 50090157100",
  "Buprenorphine NDC 52125067802",
  "Buprenorphine NDC 55154496204",
  "Buprenorphine NDC 63629409202",
  "Buprenorphine NDC 64725093004",
  "Buprenorphine NDC 64725192404",
  "Buprenorphine NDC 00406192309",
  "Buprenorphine NDC 00406192409",
  "Buprenorphine NDC 63629507401",
  "Buprenorphine NDC 65162041509",
  "Buprenorphine NDC 65162041609",
  "Buprenorphine NDC 61786067802",
  "Buprenorphine NDC 63629402802",
  "Buprenorphine NDC 63629403404",
  "Buprenorphine NDC 00121101830",
  "Buprenorphine NDC 00121101930",
  "Buprenorphine NDC 00121203630",
  "Buprenorphine NDC 00121203830",
  "Buprenorphine NDC 00904715404",
  "Buprenorphine NDC 00904715504",
  "Buprenorphine NDC 42858060103",
  "Buprenorphine NDC 42858060203",
  "Buprenorphine NDC 50742036430",
  "Buprenorphine NDC 50742036530",
  "Buprenorphine NDC 51552076503",
  "Buprenorphine NDC 51862060830",
  "Buprenorphine NDC 58284020801",
  "Buprenorphine NDC 58284021601",
  "Buprenorphine NDC 58284022401",
  "Buprenorphine NDC 58284022801",
  "Buprenorphine NDC 58284023201",
  "Buprenorphine NDC 58284026401",
  "Buprenorphine NDC 58284029601",
  "Buprenorphine NDC 60687062665",
  "Buprenorphine NDC 60687063765",
  "Buprenorphine NDC 63629712501",
  "Buprenorphine NDC 63629712502",
  "Buprenorphine NDC 63629712601",
  "Buprenorphine NDC 63629712602",
  "Buprenorphine NDC 63629947501",
  "Buprenorphine NDC 63629948201",
  "Buprenorphine NDC 63629948301",
  "Buprenorphine NDC 70518100700",
  "Buprenorphine NDC 70518162500",
  "Buprenorphine NDC 70518201400",
  "Buprenorphine NDC 70518201401",
  "Buprenorphine NDC 70518221700",
  "Buprenorphine NDC 70518221800",
  "Buprenorphine NDC 70518222600",
  "Buprenorphine NDC 70518222601",
  "Buprenorphine NDC 70518222602",
  "Buprenorphine NDC 70518222603",
  "Buprenorphine NDC 70518231100",
  "Buprenorphine NDC 70518312900",
  "Buprenorphine NDC 70518338900",
  "Buprenorphine NDC 71335137801",
  "Buprenorphine NDC 71335172501",
  "Buprenorphine NDC 71335172502",
  "Buprenorphine NDC 71335185801",
  "Buprenorphine NDC 71335185802",
  "Buprenorphine NDC 82393011503",
  "Buprenorphine NDC 82393011504",
  "Buprenorphine NDC 82393011505",
  "Buprenorphine NDC 82393011507",
  "Buprenorphine NDC 82393011508"
}

// Oral naltrexone.
code "G2073 Medication assisted treatment, naltrexone": 'G2073' from "HCPCS"
code "Oral naltrexone NDC 00185003901": '00185003901' from "NDC"
code "Oral naltrexone NDC 00185003930": '00185003930' from "NDC"
code "Oral naltrexone NDC 00395808319": '00395808319' from "NDC"
code "Oral naltrexone NDC 00395808335": '00395808335' from "NDC"
code "Oral naltrexone NDC 00395808362": '00395808362' from "NDC"
code "Oral naltrexone NDC 00406117001": '00406117001' from "NDC"
code "Oral naltrexone NDC 00406117003": '00406117003' from "NDC"
code "Oral naltrexone NDC 00555090201": '00555090201' from "NDC"
code "Oral naltrexone NDC 00555090202": '00555090202' from "NDC"
code "Oral naltrexone NDC 00904703604": '00904703604' from "NDC"
code "Oral naltrexone NDC 10695004305": '10695004305' from "NDC"
code "Oral naltrexone NDC 10695004310": '10695004310' from "NDC"
code "Oral naltrexone NDC 10695006014": '10695006014' from "NDC"
code "Oral naltrexone NDC 10695006017": '10695006017' from "NDC"
code "Oral naltrexone NDC 16729008101": '16729008101' from "NDC"
code "Oral naltrexone NDC 16729008110": '16729008110' from "NDC"
code "Oral naltrexone NDC 38779088703": '38779088703' from "NDC"
code "Oral naltrexone NDC 38779088704": '38779088704' from "NDC"
code "Oral naltrexone NDC 38779088705": '38779088705' from "NDC"
code "Oral naltrexone NDC 38779088706": '38779088706' from "NDC"
code "Oral naltrexone NDC 38779088708": '38779088708' from "NDC"
code "Oral naltrexone NDC 42291063230": '42291063230' from "NDC"
code "Oral naltrexone NDC 43063059115": '43063059115' from "NDC"
code "Oral naltrexone NDC 47335032683": '47335032683' from "NDC"
code "Oral naltrexone NDC 47335032688": '47335032688' from "NDC"
code "Oral naltrexone NDC 49452483401": '49452483401' from "NDC"
code "Oral naltrexone NDC 49452483402": '49452483402' from "NDC"
code "Oral naltrexone NDC 49452483403": '49452483403' from "NDC"
code "Oral naltrexone NDC 49452483405": '49452483405' from "NDC"
code "Oral naltrexone NDC 49452483406": '49452483406' from "NDC"
code "Oral naltrexone NDC 49452483501": '49452483501' from "NDC"
code "Oral naltrexone NDC 49452483502": '49452483502' from "NDC"
code "Oral naltrexone NDC 49452483503": '49452483503' from "NDC"
code "Oral naltrexone NDC 49452483504": '49452483504' from "NDC"
code "Oral naltrexone NDC 49452483505": '49452483505' from "NDC"
code "Oral naltrexone NDC 50090286600": '50090286600' from "NDC"
code "Oral naltrexone NDC 50090307600": '50090307600' from "NDC"
code "Oral naltrexone NDC 50436010501": '50436010501' from "NDC"
code "Oral naltrexone NDC 51224020630": '51224020630' from "NDC"
code "Oral naltrexone NDC 51224020650": '51224020650' from "NDC"
code "Oral naltrexone NDC 51285027501": '51285027501' from "NDC"
code "Oral naltrexone NDC 51552073701": '51552073701' from "NDC"
code "Oral naltrexone NDC 51552073702": '51552073702' from "NDC"
code "Oral naltrexone NDC 51552073704": '51552073704' from "NDC"
code "Oral naltrexone NDC 51552073705": '51552073705' from "NDC"
code "Oral naltrexone NDC 51927437700": '51927437700' from "NDC"
code "Oral naltrexone NDC 51927508600": '51927508600' from "NDC"
code "Oral naltrexone NDC 52372075101": '52372075101' from "NDC"
code "Oral naltrexone NDC 52372075102": '52372075102' from "NDC"
code "Oral naltrexone NDC 52372075103": '52372075103' from "NDC"
code "Oral naltrexone NDC 53217026130": '53217026130' from "NDC"
code "Oral naltrexone NDC 54868557400": '54868557400' from "NDC"
code "Oral naltrexone NDC 60966014404": '60966014404' from "NDC"
code "Oral naltrexone NDC 60966024403": '60966024403' from "NDC"
code "Oral naltrexone NDC 60966034402": '60966034402' from "NDC"
code "Oral naltrexone NDC 62991124301": '62991124301' from "NDC"
code "Oral naltrexone NDC 62991124302": '62991124302' from "NDC"
code "Oral naltrexone NDC 62991124303": '62991124303' from "NDC"
code "Oral naltrexone NDC 62991124304": '62991124304' from "NDC"
code "Oral naltrexone NDC 62991312501": '62991312501' from "NDC"
code "Oral naltrexone NDC 62991312502": '62991312502' from "NDC"
code "Oral naltrexone NDC 62991312503": '62991312503' from "NDC"
code "Oral naltrexone NDC 62991312504": '62991312504' from "NDC"
code "Oral naltrexone NDC 63275987401": '63275987401' from "NDC"
code "Oral naltrexone NDC 63275987402": '63275987402' from "NDC"
code "Oral naltrexone NDC 63275987404": '63275987404' from "NDC"
code "Oral naltrexone NDC 63275987409": '63275987409' from "NDC"
code "Oral naltrexone NDC 63275990101": '63275990101' from "NDC"
code "Oral naltrexone NDC 63275990102": '63275990102' from "NDC"
code "Oral naltrexone NDC 63275990103": '63275990103' from "NDC"
code "Oral naltrexone NDC 63275990104": '63275990104' from "NDC"
code "Oral naltrexone NDC 63275990105": '63275990105' from "NDC"
code "Oral naltrexone NDC 63629104601": '63629104601' from "NDC"
code "Oral naltrexone NDC 63629104701": '63629104701' from "NDC"
code "Oral naltrexone NDC 68084029121": '68084029121' from "NDC"
code "Oral naltrexone NDC 68094085362": '68094085362' from "NDC"
code "Oral naltrexone NDC 68788708401": '68788708401' from "NDC"
code "Oral naltrexone NDC 68788708402": '68788708402' from "NDC"
code "Oral naltrexone NDC 68788708403": '68788708403' from "NDC"
code "Oral naltrexone NDC 68788708409": '68788708409' from "NDC"
code "Oral naltrexone NDC 71052064825": '71052064825' from "NDC"
code "Oral naltrexone NDC 75839064801": '75839064801' from "NDC"
code "Oral naltrexone NDC 75839064810": '75839064810' from "NDC"
code "Oral naltrexone NDC 75839064825": '75839064825' from "NDC"
code "Oral naltrexone NDC 43063046915": '43063046915' from "NDC"
code "Oral naltrexone NDC 52125072702": '52125072702' from "NDC"
code "Oral naltrexone NDC 63629530402": '63629530402' from "NDC"
code "Oral naltrexone NDC 50090492500": '50090492500' from "NDC"
code "Oral naltrexone NDC 62135024230": '62135024230' from "NDC"
code "Oral naltrexone NDC 62135024290": '62135024290' from "NDC"
code "Oral naltrexone NDC 68981003701": '68981003701' from "NDC"
code "Oral naltrexone NDC 68981003702": '68981003702' from "NDC"
code "Oral naltrexone NDC 71052064810": '71052064810' from "NDC"
code "Oral naltrexone NDC 71052068201": '71052068201' from "NDC"
code "Oral naltrexone NDC 71052068225": '71052068225' from "NDC"
code "Oral naltrexone NDC 82393011104": '82393011104' from "NDC"
code "Oral naltrexone NDC 82393011105": '82393011105' from "NDC"
code "Oral naltrexone NDC 82393011107": '82393011107' from "NDC"
code "Oral naltrexone NDC 82393011108": '82393011108' from "NDC"
code "Oral naltrexone NDC 82393021110": '82393021110' from "NDC"
code "Oral naltrexone NDC 82393021111": '82393021111' from "NDC"
code "Oral naltrexone NDC 82393021113": '82393021113' from "NDC"
code "Oral naltrexone NDC 82393021114": '82393021114' from "NDC"
concept "Oral naltrexone": {
  "G2073 Medication assisted treatment, naltrexone",
  "Oral naltrexone NDC 00185003901",
  "Oral naltrexone NDC 00185003930",
  "Oral naltrexone NDC 00395808319",
  "Oral naltrexone NDC 00395808335",
  "Oral naltrexone NDC 00395808362",
  "Oral naltrexone NDC 00406117001",
  "Oral naltrexone NDC 00406117003",
  "Oral naltrexone NDC 00555090201",
  "Oral naltrexone NDC 00555090202",
  "Oral naltrexone NDC 00904703604",
  "Oral naltrexone NDC 10695004305",
  "Oral naltrexone NDC 10695004310",
  "Oral naltrexone NDC 10695006014",
  "Oral naltrexone NDC 10695006017",
  "Oral naltrexone NDC 16729008101",
  "Oral naltrexone NDC 16729008110",
  "Oral naltrexone NDC 38779088703",
  "Oral naltrexone NDC 38779088704",
  "Oral naltrexone NDC 38779088705",
  "Oral naltrexone NDC 38779088706",
  "Oral naltrexone NDC 38779088708",
  "Oral naltrexone NDC 42291063230",
  "Oral naltrexone NDC 43063059115",
  "Oral naltrexone NDC 47335032683",
  "Oral naltrexone NDC 47335032688",
  "Oral naltrexone NDC 49452483401",
  "Oral naltrexone NDC 49452483402",
  "Oral naltrexone NDC 49452483403",
  "Oral naltrexone NDC 49452483405",
  "Oral naltrexone NDC 49452483406",
  "Oral naltrexone NDC 49452483501",
  "Oral naltrexone NDC 49452483502",
  "Oral naltrexone NDC 49452483503",
  "Oral naltrexone NDC 49452483504",
  "Oral naltrexone NDC 49452483505",
  "Oral naltrexone NDC 50090286600",
  "Oral naltrexone NDC 50090307600",
  "Oral naltrexone NDC 50436010501",
  "Oral naltrexone NDC 51224020630",
  "Oral naltrexone NDC 51224020650",
  "Oral naltrexone NDC 51285027501",
  "Oral naltrexone NDC 51552073701",
  "Oral naltrexone NDC 51552073702",
  "Oral naltrexone NDC 51552073704",
  "Oral naltrexone NDC 51552073705",
  "Oral naltrexone NDC 51927437700",
  "Oral naltrexone NDC 51927508600",
  "Oral naltrexone NDC 52372075101",
  "Oral naltrexone NDC 52372075102",
  "Oral naltrexone NDC 52372075103",
  "Oral naltrexone NDC 53217026130",
  "Oral naltrexone NDC 54868557400",
  "Oral naltrexone NDC 60966014404",
  "Oral naltrexone NDC 60966024403",
  "Oral naltrexone NDC 60966034402",
  "Oral naltrexone NDC 62991124301",
  "Oral naltrexone NDC 62991124302",
  "Oral naltrexone NDC 62991124303",
  "Oral naltrexone NDC 62991124304",
  "Oral naltrexone NDC 62991312501",
  "Oral naltrexone NDC 62991312502",
  "Oral naltrexone NDC 62991312503",
  "Oral naltrexone NDC 62991312504",
  "Oral naltrexone NDC 63275987401",
  "Oral naltrexone NDC 63275987402",
  "Oral naltrexone NDC 63275987404",
  "Oral naltrexone NDC 63275987409",
  "Oral naltrexone NDC 63275990101",
  "Oral naltrexone NDC 63275990102",
  "Oral naltrexone NDC 63275990103",
  "Oral naltrexone NDC 63275990104",
  "Oral naltrexone NDC 63275990105",
  "Oral naltrexone NDC 63629104601",
  "Oral naltrexone NDC 63629104701",
  "Oral naltrexone NDC 68084029121",
  "Oral naltrexone NDC 68094085362",
  "Oral naltrexone NDC 68788708401",
  "Oral naltrexone NDC 68788708402",
  "Oral naltrexone NDC 68788708403",
  "Oral naltrexone NDC 68788708409",
  "Oral naltrexone NDC 71052064825",
  "Oral naltrexone NDC 75839064801",
  "Oral naltrexone NDC 75839064810",
  "Oral naltrexone NDC 75839064825",
  "Oral naltrexone NDC 43063046915",
  "Oral naltrexone NDC 52125072702",
  "Oral naltrexone NDC 63629530402",
  "Oral naltrexone NDC 50090492500",
  "Oral naltrexone NDC 62135024230",
  "Oral naltrexone NDC 62135024290",
  "Oral naltrexone NDC 68981003701",
  "Oral naltrexone NDC 68981003702",
  "Oral naltrexone NDC 71052064810",
  "Oral naltrexone NDC 71052068201",
  "Oral naltrexone NDC 71052068225",
  "Oral naltrexone NDC 82393011104",
  "Oral naltrexone NDC 82393011105",
  "Oral naltrexone NDC 82393011107",
  "Oral naltrexone NDC 82393011108",
  "Oral naltrexone NDC 82393021110",
  "Oral naltrexone NDC 82393021111",
  "Oral naltrexone NDC 82393021113",
  "Oral naltrexone NDC 82393021114"
}

// Injectable naltrexone.
code "J2315 Injection, Naltrexone, Depot form, 1 mg": 'J2315' from "HCPCS"
code "Injectable naltrexone NDC 63459030042": '63459030042' from "NDC"
code "Injectable naltrexone NDC 65757030001": '65757030001' from "NDC"
concept "Injectable naltrexone": {
  "J2315 Injection, Naltrexone, Depot form, 1 mg",
  "Injectable naltrexone NDC 63459030042",
  "Injectable naltrexone NDC 65757030001"
}

// Methadone.
code "H0020 Alcohol and/or drug services; Methadone administration and/or service (provision of the drug by a licensed program)": 'H0020' from "HCPCS"
code "S0109 Methadone, oral, 5 mg": 'S0109' from "HCPCS"
code "G2067 Medication assisted treatment, methadone": 'G2067' from "HCPCS"
code "G2078 Take-home supplies of methadone": 'G2078' from "HCPCS"
concept "Methadone": {
  "H0020 Alcohol and/or drug services; Methadone administration and/or service (provision of the drug by a licensed program)",
  "S0109 Methadone, oral, 5 mg",
  "G2067 Medication assisted treatment, methadone",
  "G2078 Take-home supplies of methadone"
}

parameter "Measurement Period" Interval<DateTime>

context Patient

define "Initial Population":
  AgeInYearsAt(date from start of "Measurement Period") >= 18
    and "Enrolled All Year"
    and "Has Opioid Use Disorder"

define "Denominator":
  "Initial Population"

// The total counts a patient once, however many of the four medications they received.
define "Numerator":
  "Received Buprenorphine"
    or "Received Oral Naltrexone"
    or "Received Injectable Naltrexone"
    or "Received Methadone"

define "Received Buprenorphine":
  exists ("Services In The Year" Service where "Is In"(Service.code, "Buprenorphine"))

define "Received Oral Naltrexone":
  exists ("Services In The Year" Service where "Is In"(Service.code, "Oral naltrexone"))

define "Received Injectable Naltrexone":
  exists ("Services In The Year" Service where "Is In"(Service.code, "Injectable naltrexone"))

define "Received Methadone":
  exists ("Services In The Year" Service where "Is In"(Service.code, "Methadone"))

// ---- Diagnosis ----

// Any position on any claim for care. A pharmacy claim is not an encounter.
define "Has Opioid Use Disorder":
  exists ("Claims" Claim
    where not "Is Pharmacy"(Claim)
      and "Claim Days"(Claim) overlaps day of "Measurement Period Dates"
      and exists (Claim.diagnosis Diagnosis
        where "Is In"(Diagnosis.diagnosis as FHIR.CodeableConcept, "Opioid use disorder")))

// ---- Enrollment in the year ----

define "Enrolled All Year":
  exists ("Enrolled Spans" Span where Span includes day of "Measurement Period Dates")

define "Measurement Period Dates":
  Interval[date from start of "Measurement Period", date from end of "Measurement Period"]

// ---- Medication services ----

// Every drug or service code on a claim, with the day it was given or dispensed. A drug code can
// sit on the line itself or on a detail under it, as for a compound.
define function "Services"(claim FHIR.ExplanationOfBenefit):
  (claim.item Line
    return Tuple { code: Line.productOrService, given: "Service Day"(claim, Line) })
  union flatten (claim.item Line
    where exists Line.detail
    return all (Line.detail Detail
      return Tuple { code: Detail.productOrService, given: "Service Day"(claim, Line) }))

// A claim with no lines is left out, so that it cannot hide the others.
define "Services In The Year":
  (flatten ("Claims" Claim
    let services: "Services"(Claim)
    where services is not null
    return all services)) Service
    where Service.given in day of "Measurement Period Dates"

define function "Service Day"(claim FHIR.ExplanationOfBenefit, line FHIR.ExplanationOfBenefit.Item):
  Coalesce("Line First Day"(line), start of "Claim Days"(claim))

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
      where Coding.system.value = 'https://www.cms.gov/Medicare/Coding/HCPCSReleaseCodeSets') Billed
      where exists ((listed.codes Listed where Listed.code = Billed.code.value) SameCode
        where "Is Same Code System"(SameCode.system, Billed.system.value)))

// CARIN Blue Button writes the HCPCS code system address with https. Both forms are accepted.
define function "Is Same Code System"(listed String, claimed String):
  claimed = listed
    or (listed = 'http://www.cms.gov/Medicare/Coding/HCPCSReleaseCodeSets'
      and claimed = 'https://www.cms.gov/Medicare/Coding/HCPCSReleaseCodeSets')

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
// Buprenorphine (89):
//   00228315567 00378876516 00378876616 00378876716 00378876816 00490005100 00490005130 00490005160
//   00490005190 00781721606 00781722706 00781723806 00781724906 12496010002 12496010005 12496030002
//   12496030005 12496120201 12496120401 12496120801 12496121201 16590066605 16590066630 16590066705
//   16590066730 16590066790 23490927003 23490927006 23490927009 35356055530 43598057901 43598058001
//   43598058101 43598058201 47781035511 47781035611 47781035711 47781035811 49999039507 49999039515
//   49999039530 49999063830 49999063930 50268014411 50268014511 50742036401 50742036501 51552076502
//   52427069211 52427069411 52427069811 52427071211 52959030430 52959074930 54569549600 55045378403
//   55700018430 55887031204 55887031215 58284021691 58284022491 58284022891 58284023291 58284026491
//   58284029691 59385001201 59385001401 59385001601 60429058611 60429058711 60687048111 60687049211
//   60687062611 60687063711 63275992208 63370090506 63370090509 63370090510 63370090515 63874108403
//   63874108503 63874117303 63874117403 66336001530 66336001630 68071138003 68071151003 68258299103
//   68258299903
// Oral naltrexone (34):
//   00056001130 00056001170 00406009201 00406009203 37803140102 49452480801 49452480802 51285027502
//   51927275300 51927354800 51927360200 52152010502 52152010504 52152010530 54569672000 54569913900
//   55812033301 55812033302 55812033303 58597840701 58597840702 58597840704 58597840706 63370015810
//   63370015815 63370015825 63370015835 63370015845 65694010003 65694010010 68084029111 68115068030
//   68788708460 70350782001
// Injectable naltrexone (1):
//   65757030202
