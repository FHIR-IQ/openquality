library ScreeningForMetabolicDisordersIPF version '0.1.0'

using QICore version '6.0.0'

include FHIRHelpers version '4.4.000' called FHIRHelpers

codesystem "LOINC": 'http://loinc.org'
codesystem "RxNorm": 'http://www.nlm.nih.gov/research/umls/rxnorm'
codesystem "ActCode": 'http://terminology.hl7.org/CodeSystem/v3-ActCode'
codesystem "RoleCode": 'http://terminology.hl7.org/CodeSystem/v3-RoleCode'
codesystem "DischargeDisposition": 'http://terminology.hl7.org/CodeSystem/discharge-disposition'
codesystem "MedicationRequestCategory": 'http://terminology.hl7.org/CodeSystem/medicationrequest-category'
codesystem "DataAbsentReason": 'http://terminology.hl7.org/CodeSystem/data-absent-reason'
codesystem "SNOMEDCT": 'http://snomed.info/sct'

code "Inpatient encounter": 'IMP' from "ActCode"
code "Inpatient acute": 'ACUTE' from "ActCode"
code "Psychiatric hospital unit": 'PHU' from "RoleCode"
code "Psychiatric care facility": 'PSYCHF' from "RoleCode"
code "Expired": 'exp' from "DischargeDisposition"
code "Patient deceased during stay": '371828006' from "SNOMEDCT"
code "Discharge order": 'discharge' from "MedicationRequestCategory"
code "Could not be calculated": 'not-a-number' from "DataAbsentReason"

code "Body mass index": '39156-5' from "LOINC"
code "Blood pressure panel": '85354-9' from "LOINC"
code "Systolic blood pressure": '8480-6' from "LOINC"
code "Diastolic blood pressure": '8462-4' from "LOINC"

code "LOINC 2093-3": '2093-3' from "LOINC"
code "LOINC 14647-2": '14647-2' from "LOINC"
code "LOINC 2571-8": '2571-8' from "LOINC"
code "LOINC 14927-8": '14927-8' from "LOINC"
code "LOINC 1644-4": '1644-4' from "LOINC"
code "LOINC 2085-9": '2085-9' from "LOINC"
code "LOINC 14646-4": '14646-4' from "LOINC"
code "LOINC 2089-1": '2089-1' from "LOINC"
code "LOINC 13457-7": '13457-7' from "LOINC"
code "LOINC 18262-6": '18262-6' from "LOINC"
code "LOINC 22748-8": '22748-8' from "LOINC"
code "LOINC 39469-2": '39469-2' from "LOINC"
code "LOINC 69419-0": '69419-0' from "LOINC"
code "LOINC 96259-7": '96259-7' from "LOINC"
// Hemoglobin A1c (4548-4, 4549-2, 17856-6, 59261-8, 71875-9), fasting glucose in serum or plasma
// (1558-6, 14771-0), and glucose two hours after 75 g of glucose by mouth (1518-0, 14995-5).
code "LOINC 4548-4": '4548-4' from "LOINC"
code "LOINC 17856-6": '17856-6' from "LOINC"
code "LOINC 59261-8": '59261-8' from "LOINC"
code "LOINC 4549-2": '4549-2' from "LOINC"
code "LOINC 71875-9": '71875-9' from "LOINC"
code "LOINC 1558-6": '1558-6' from "LOINC"
code "LOINC 14771-0": '14771-0' from "LOINC"
code "LOINC 1518-0": '1518-0' from "LOINC"
code "LOINC 14995-5": '14995-5' from "LOINC"

// Products that contain a drug in Table 1 of Appendix B, without short-acting injections and suppositories.
// The specification names drugs, not codes. The codes come from RxNorm (version of December 7, 2026).

// aripiprazole
code "RxNorm 349490": '349490' from "RxNorm"
code "RxNorm 349545": '349545' from "RxNorm"
code "RxNorm 349547": '349547' from "RxNorm"
code "RxNorm 349553": '349553' from "RxNorm"
code "RxNorm 352307": '352307' from "RxNorm"
code "RxNorm 352308": '352308' from "RxNorm"
code "RxNorm 352309": '352309' from "RxNorm"
code "RxNorm 352310": '352310' from "RxNorm"
code "RxNorm 402131": '402131' from "RxNorm"
code "RxNorm 404602": '404602' from "RxNorm"
code "RxNorm 485496": '485496' from "RxNorm"
code "RxNorm 602964": '602964' from "RxNorm"
code "RxNorm 615172": '615172' from "RxNorm"
code "RxNorm 643019": '643019' from "RxNorm"
code "RxNorm 643022": '643022' from "RxNorm"
code "RxNorm 643027": '643027' from "RxNorm"
code "RxNorm 643058": '643058' from "RxNorm"
code "RxNorm 1602163": '1602163' from "RxNorm"
code "RxNorm 1602171": '1602171' from "RxNorm"
code "RxNorm 1602604": '1602604' from "RxNorm"
code "RxNorm 1602607": '1602607' from "RxNorm"
code "RxNorm 1659812": '1659812' from "RxNorm"
code "RxNorm 1659814": '1659814' from "RxNorm"
code "RxNorm 1659816": '1659816' from "RxNorm"
code "RxNorm 1659818": '1659818' from "RxNorm"
code "RxNorm 1998451": '1998451' from "RxNorm"
code "RxNorm 1998453": '1998453' from "RxNorm"
code "RxNorm 1998454": '1998454' from "RxNorm"
code "RxNorm 1998455": '1998455' from "RxNorm"
code "RxNorm 1998456": '1998456' from "RxNorm"
code "RxNorm 1998457": '1998457' from "RxNorm"
code "RxNorm 1998458": '1998458' from "RxNorm"
code "RxNorm 1998459": '1998459' from "RxNorm"
code "RxNorm 1998460": '1998460' from "RxNorm"
code "RxNorm 1998461": '1998461' from "RxNorm"
code "RxNorm 1998462": '1998462' from "RxNorm"
code "RxNorm 1998463": '1998463' from "RxNorm"
code "RxNorm 2636637": '2636637' from "RxNorm"
code "RxNorm 2636640": '2636640' from "RxNorm"
code "RxNorm 2636645": '2636645' from "RxNorm"
code "RxNorm 2636646": '2636646' from "RxNorm"
code "RxNorm 2697158": '2697158' from "RxNorm"
code "RxNorm 2697164": '2697164' from "RxNorm"
code "RxNorm 2697165": '2697165' from "RxNorm"
code "RxNorm 2697167": '2697167' from "RxNorm"
code "RxNorm 2697168": '2697168' from "RxNorm"
code "RxNorm 2697170": '2697170' from "RxNorm"

// aripiprazole lauroxil
code "RxNorm 1673269": '1673269' from "RxNorm"
code "RxNorm 1673274": '1673274' from "RxNorm"
code "RxNorm 1673277": '1673277' from "RxNorm"
code "RxNorm 1673278": '1673278' from "RxNorm"
code "RxNorm 1673279": '1673279' from "RxNorm"
code "RxNorm 1673280": '1673280' from "RxNorm"
code "RxNorm 1925262": '1925262' from "RxNorm"
code "RxNorm 1925264": '1925264' from "RxNorm"
code "RxNorm 2049341": '2049341' from "RxNorm"
code "RxNorm 2049343": '2049343' from "RxNorm"

// asenapine
code "RxNorm 859975": '859975' from "RxNorm"
code "RxNorm 859979": '859979' from "RxNorm"
code "RxNorm 859981": '859981' from "RxNorm"
code "RxNorm 859983": '859983' from "RxNorm"
code "RxNorm 1606337": '1606337' from "RxNorm"
code "RxNorm 1606490": '1606490' from "RxNorm"
code "RxNorm 2261741": '2261741' from "RxNorm"
code "RxNorm 2261750": '2261750' from "RxNorm"
code "RxNorm 2261758": '2261758' from "RxNorm"
code "RxNorm 2265729": '2265729' from "RxNorm"
code "RxNorm 2265732": '2265732' from "RxNorm"
code "RxNorm 2265735": '2265735' from "RxNorm"

// brexpiprazole
code "RxNorm 1658319": '1658319' from "RxNorm"
code "RxNorm 1658325": '1658325' from "RxNorm"
code "RxNorm 1658327": '1658327' from "RxNorm"
code "RxNorm 1658329": '1658329' from "RxNorm"
code "RxNorm 1658331": '1658331' from "RxNorm"
code "RxNorm 1658333": '1658333' from "RxNorm"
code "RxNorm 1658335": '1658335' from "RxNorm"
code "RxNorm 1658337": '1658337' from "RxNorm"
code "RxNorm 1658339": '1658339' from "RxNorm"
code "RxNorm 1658341": '1658341' from "RxNorm"
code "RxNorm 1658343": '1658343' from "RxNorm"
code "RxNorm 1658345": '1658345' from "RxNorm"

// cariprazine
code "RxNorm 1667660": '1667660' from "RxNorm"
code "RxNorm 1667666": '1667666' from "RxNorm"
code "RxNorm 1667668": '1667668' from "RxNorm"
code "RxNorm 1667670": '1667670' from "RxNorm"
code "RxNorm 1667672": '1667672' from "RxNorm"
code "RxNorm 1667674": '1667674' from "RxNorm"
code "RxNorm 1667676": '1667676' from "RxNorm"
code "RxNorm 1667678": '1667678' from "RxNorm"
code "RxNorm 1741746": '1741746' from "RxNorm"
code "RxNorm 1741747": '1741747' from "RxNorm"
code "RxNorm 2729792": '2729792' from "RxNorm"
code "RxNorm 2729794": '2729794' from "RxNorm"
code "RxNorm 2729796": '2729796' from "RxNorm"
code "RxNorm 2729798": '2729798' from "RxNorm"

// chlorpromazine
code "RxNorm 991039": '991039' from "RxNorm"
code "RxNorm 991044": '991044' from "RxNorm"
code "RxNorm 991053": '991053' from "RxNorm"
code "RxNorm 991184": '991184' from "RxNorm"
code "RxNorm 991188": '991188' from "RxNorm"
code "RxNorm 991194": '991194' from "RxNorm"
code "RxNorm 991238": '991238' from "RxNorm"
code "RxNorm 991241": '991241' from "RxNorm"
code "RxNorm 991332": '991332' from "RxNorm"
code "RxNorm 991336": '991336' from "RxNorm"
code "RxNorm 991344": '991344' from "RxNorm"
code "RxNorm 991366": '991366' from "RxNorm"

// clozapine
code "RxNorm 104775": '104775' from "RxNorm"
code "RxNorm 104776": '104776' from "RxNorm"
code "RxNorm 197535": '197535' from "RxNorm"
code "RxNorm 197536": '197536' from "RxNorm"
code "RxNorm 309374": '309374' from "RxNorm"
code "RxNorm 404669": '404669' from "RxNorm"
code "RxNorm 429212": '429212' from "RxNorm"
code "RxNorm 476177": '476177' from "RxNorm"
code "RxNorm 476179": '476179' from "RxNorm"
code "RxNorm 721773": '721773' from "RxNorm"
code "RxNorm 996921": '996921' from "RxNorm"
code "RxNorm 1006801": '1006801' from "RxNorm"
code "RxNorm 1369825": '1369825' from "RxNorm"
code "RxNorm 1369831": '1369831' from "RxNorm"
code "RxNorm 2269079": '2269079' from "RxNorm"
code "RxNorm 2269081": '2269081' from "RxNorm"

// fluphenazine
code "RxNorm 859824": '859824' from "RxNorm"
code "RxNorm 859835": '859835' from "RxNorm"
code "RxNorm 859841": '859841' from "RxNorm"
code "RxNorm 860918": '860918' from "RxNorm"
code "RxNorm 861848": '861848' from "RxNorm"
code "RxNorm 865117": '865117' from "RxNorm"
code "RxNorm 865123": '865123' from "RxNorm"
code "RxNorm 865143": '865143' from "RxNorm"
code "RxNorm 865146": '865146' from "RxNorm"
code "RxNorm 865148": '865148' from "RxNorm"

// haloperidol
code "RxNorm 108375": '108375' from "RxNorm"
code "RxNorm 108872": '108872' from "RxNorm"
code "RxNorm 108873": '108873' from "RxNorm"
code "RxNorm 141935": '141935' from "RxNorm"
code "RxNorm 197754": '197754' from "RxNorm"
code "RxNorm 199319": '199319' from "RxNorm"
code "RxNorm 249960": '249960' from "RxNorm"
code "RxNorm 310670": '310670' from "RxNorm"
code "RxNorm 310671": '310671' from "RxNorm"
code "RxNorm 310672": '310672' from "RxNorm"
code "RxNorm 310673": '310673' from "RxNorm"
code "RxNorm 314034": '314034' from "RxNorm"
code "RxNorm 314035": '314035' from "RxNorm"
code "RxNorm 859867": '859867' from "RxNorm"
code "RxNorm 859871": '859871' from "RxNorm"
code "RxNorm 1719803": '1719803' from "RxNorm"
code "RxNorm 1719847": '1719847' from "RxNorm"
code "RxNorm 1719862": '1719862' from "RxNorm"
code "RxNorm 1720026": '1720026' from "RxNorm"

// iloperidone
code "RxNorm 848722": '848722' from "RxNorm"
code "RxNorm 848726": '848726' from "RxNorm"
code "RxNorm 848728": '848728' from "RxNorm"
code "RxNorm 848730": '848730' from "RxNorm"
code "RxNorm 848732": '848732' from "RxNorm"
code "RxNorm 848734": '848734' from "RxNorm"
code "RxNorm 848736": '848736' from "RxNorm"
code "RxNorm 848738": '848738' from "RxNorm"
code "RxNorm 848740": '848740' from "RxNorm"
code "RxNorm 848742": '848742' from "RxNorm"
code "RxNorm 848744": '848744' from "RxNorm"
code "RxNorm 848746": '848746' from "RxNorm"
code "RxNorm 848748": '848748' from "RxNorm"
code "RxNorm 848750": '848750' from "RxNorm"
code "RxNorm 848751": '848751' from "RxNorm"
code "RxNorm 848752": '848752' from "RxNorm"
code "RxNorm 2714234": '2714234' from "RxNorm"
code "RxNorm 2714235": '2714235' from "RxNorm"
code "RxNorm 2720356": '2720356' from "RxNorm"
code "RxNorm 2720357": '2720357' from "RxNorm"

// loxapine
code "RxNorm 311385": '311385' from "RxNorm"
code "RxNorm 311386": '311386' from "RxNorm"
code "RxNorm 314075": '314075' from "RxNorm"
code "RxNorm 314078": '314078' from "RxNorm"
code "RxNorm 1367518": '1367518' from "RxNorm"
code "RxNorm 1367521": '1367521' from "RxNorm"

// lumateperone
code "RxNorm 2275607": '2275607' from "RxNorm"
code "RxNorm 2275613": '2275613' from "RxNorm"
code "RxNorm 2607529": '2607529' from "RxNorm"
code "RxNorm 2607531": '2607531' from "RxNorm"
code "RxNorm 2607533": '2607533' from "RxNorm"
code "RxNorm 2607535": '2607535' from "RxNorm"

// lurasidone
code "RxNorm 1040031": '1040031' from "RxNorm"
code "RxNorm 1040036": '1040036' from "RxNorm"
code "RxNorm 1040041": '1040041' from "RxNorm"
code "RxNorm 1040043": '1040043' from "RxNorm"
code "RxNorm 1235247": '1235247' from "RxNorm"
code "RxNorm 1235249": '1235249' from "RxNorm"
code "RxNorm 1297278": '1297278' from "RxNorm"
code "RxNorm 1297357": '1297357' from "RxNorm"
code "RxNorm 1431235": '1431235' from "RxNorm"
code "RxNorm 1431237": '1431237' from "RxNorm"

// olanzapine
code "RxNorm 153046": '153046' from "RxNorm"
code "RxNorm 153047": '153047' from "RxNorm"
code "RxNorm 153048": '153048' from "RxNorm"
code "RxNorm 200034": '200034' from "RxNorm"
code "RxNorm 212405": '212405' from "RxNorm"
code "RxNorm 261337": '261337' from "RxNorm"
code "RxNorm 283639": '283639' from "RxNorm"
code "RxNorm 284514": '284514' from "RxNorm"
code "RxNorm 312076": '312076' from "RxNorm"
code "RxNorm 312077": '312077' from "RxNorm"
code "RxNorm 312078": '312078' from "RxNorm"
code "RxNorm 312079": '312079' from "RxNorm"
code "RxNorm 314154": '314154' from "RxNorm"
code "RxNorm 314155": '314155' from "RxNorm"
code "RxNorm 351107": '351107' from "RxNorm"
code "RxNorm 351108": '351108' from "RxNorm"
code "RxNorm 403969": '403969' from "RxNorm"
code "RxNorm 403970": '403970' from "RxNorm"
code "RxNorm 403971": '403971' from "RxNorm"
code "RxNorm 403972": '403972' from "RxNorm"
code "RxNorm 721787": '721787' from "RxNorm"
code "RxNorm 725064": '725064' from "RxNorm"
code "RxNorm 725080": '725080' from "RxNorm"
code "RxNorm 754503": '754503' from "RxNorm"
code "RxNorm 754504": '754504' from "RxNorm"
code "RxNorm 754505": '754505' from "RxNorm"
code "RxNorm 754506": '754506' from "RxNorm"
code "RxNorm 1718925": '1718925' from "RxNorm"
code "RxNorm 1718928": '1718928' from "RxNorm"
code "RxNorm 1718930": '1718930' from "RxNorm"
code "RxNorm 1718932": '1718932' from "RxNorm"
code "RxNorm 1718934": '1718934' from "RxNorm"
code "RxNorm 1718936": '1718936' from "RxNorm"
code "RxNorm 2570392": '2570392' from "RxNorm"
code "RxNorm 2570398": '2570398' from "RxNorm"
code "RxNorm 2570399": '2570399' from "RxNorm"
code "RxNorm 2570401": '2570401' from "RxNorm"
code "RxNorm 2570402": '2570402' from "RxNorm"
code "RxNorm 2570404": '2570404' from "RxNorm"
code "RxNorm 2570405": '2570405' from "RxNorm"
code "RxNorm 2570407": '2570407' from "RxNorm"

// paliperidone
code "RxNorm 672567": '672567' from "RxNorm"
code "RxNorm 672569": '672569' from "RxNorm"
code "RxNorm 672571": '672571' from "RxNorm"
code "RxNorm 686441": '686441' from "RxNorm"
code "RxNorm 686443": '686443' from "RxNorm"
code "RxNorm 686445": '686445' from "RxNorm"
code "RxNorm 858048": '858048' from "RxNorm"
code "RxNorm 858051": '858051' from "RxNorm"
code "RxNorm 858052": '858052' from "RxNorm"
code "RxNorm 858053": '858053' from "RxNorm"
code "RxNorm 858054": '858054' from "RxNorm"
code "RxNorm 858055": '858055' from "RxNorm"
code "RxNorm 858056": '858056' from "RxNorm"
code "RxNorm 858057": '858057' from "RxNorm"
code "RxNorm 858073": '858073' from "RxNorm"
code "RxNorm 858074": '858074' from "RxNorm"
code "RxNorm 866103": '866103' from "RxNorm"
code "RxNorm 866105": '866105' from "RxNorm"
code "RxNorm 1650966": '1650966' from "RxNorm"
code "RxNorm 1650968": '1650968' from "RxNorm"
code "RxNorm 1650971": '1650971' from "RxNorm"
code "RxNorm 1650972": '1650972' from "RxNorm"
code "RxNorm 1650973": '1650973' from "RxNorm"
code "RxNorm 1650974": '1650974' from "RxNorm"
code "RxNorm 1650975": '1650975' from "RxNorm"
code "RxNorm 1650976": '1650976' from "RxNorm"
code "RxNorm 2570418": '2570418' from "RxNorm"
code "RxNorm 2570419": '2570419' from "RxNorm"
code "RxNorm 2570420": '2570420' from "RxNorm"
code "RxNorm 2570421": '2570421' from "RxNorm"
code "RxNorm 2699342": '2699342' from "RxNorm"
code "RxNorm 2699348": '2699348' from "RxNorm"
code "RxNorm 2699350": '2699350' from "RxNorm"
code "RxNorm 2699351": '2699351' from "RxNorm"
code "RxNorm 2699352": '2699352' from "RxNorm"
code "RxNorm 2699353": '2699353' from "RxNorm"
code "RxNorm 2699354": '2699354' from "RxNorm"

// perphenazine
code "RxNorm 108874": '108874' from "RxNorm"
code "RxNorm 108875": '108875' from "RxNorm"
code "RxNorm 198075": '198075' from "RxNorm"
code "RxNorm 198076": '198076' from "RxNorm"
code "RxNorm 198077": '198077' from "RxNorm"
code "RxNorm 198078": '198078' from "RxNorm"
code "RxNorm 856706": '856706' from "RxNorm"
code "RxNorm 856720": '856720' from "RxNorm"
code "RxNorm 856797": '856797' from "RxNorm"
code "RxNorm 856825": '856825' from "RxNorm"
code "RxNorm 856840": '856840' from "RxNorm"

// pimozide
code "RxNorm 104748": '104748' from "RxNorm"
code "RxNorm 198103": '198103' from "RxNorm"
code "RxNorm 312439": '312439' from "RxNorm"

// quetiapine
code "RxNorm 153638": '153638' from "RxNorm"
code "RxNorm 153639": '153639' from "RxNorm"
code "RxNorm 153640": '153640' from "RxNorm"
code "RxNorm 284509": '284509' from "RxNorm"
code "RxNorm 312743": '312743' from "RxNorm"
code "RxNorm 312744": '312744' from "RxNorm"
code "RxNorm 312745": '312745' from "RxNorm"
code "RxNorm 317174": '317174' from "RxNorm"
code "RxNorm 389201": '389201' from "RxNorm"
code "RxNorm 616483": '616483' from "RxNorm"
code "RxNorm 616485": '616485' from "RxNorm"
code "RxNorm 616487": '616487' from "RxNorm"
code "RxNorm 616489": '616489' from "RxNorm"
code "RxNorm 721791": '721791' from "RxNorm"
code "RxNorm 721793": '721793' from "RxNorm"
code "RxNorm 721794": '721794' from "RxNorm"
code "RxNorm 721795": '721795' from "RxNorm"
code "RxNorm 721796": '721796' from "RxNorm"
code "RxNorm 721797": '721797' from "RxNorm"
code "RxNorm 853201": '853201' from "RxNorm"
code "RxNorm 853202": '853202' from "RxNorm"
code "RxNorm 895670": '895670' from "RxNorm"
code "RxNorm 895671": '895671' from "RxNorm"
code "RxNorm 1648646": '1648646' from "RxNorm"
code "RxNorm 1648647": '1648647' from "RxNorm"

// risperidone
code "RxNorm 104781": '104781' from "RxNorm"
code "RxNorm 104782": '104782' from "RxNorm"
code "RxNorm 104783": '104783' from "RxNorm"
code "RxNorm 104784": '104784' from "RxNorm"
code "RxNorm 153791": '153791' from "RxNorm"
code "RxNorm 199387": '199387' from "RxNorm"
code "RxNorm 211489": '211489' from "RxNorm"
code "RxNorm 262222": '262222' from "RxNorm"
code "RxNorm 312828": '312828' from "RxNorm"
code "RxNorm 312829": '312829' from "RxNorm"
code "RxNorm 312830": '312830' from "RxNorm"
code "RxNorm 312831": '312831' from "RxNorm"
code "RxNorm 312832": '312832' from "RxNorm"
code "RxNorm 314211": '314211' from "RxNorm"
code "RxNorm 401953": '401953' from "RxNorm"
code "RxNorm 401954": '401954' from "RxNorm"
code "RxNorm 402010": '402010' from "RxNorm"
code "RxNorm 402011": '402011' from "RxNorm"
code "RxNorm 402012": '402012' from "RxNorm"
code "RxNorm 403825": '403825' from "RxNorm"
code "RxNorm 616698": '616698' from "RxNorm"
code "RxNorm 616705": '616705' from "RxNorm"
code "RxNorm 645037": '645037' from "RxNorm"
code "RxNorm 706822": '706822' from "RxNorm"
code "RxNorm 706825": '706825' from "RxNorm"
code "RxNorm 706827": '706827' from "RxNorm"
code "RxNorm 706829": '706829' from "RxNorm"
code "RxNorm 706831": '706831' from "RxNorm"
code "RxNorm 2055667": '2055667' from "RxNorm"
code "RxNorm 2055672": '2055672' from "RxNorm"
code "RxNorm 2055675": '2055675' from "RxNorm"
code "RxNorm 2055676": '2055676' from "RxNorm"
code "RxNorm 2636033": '2636033' from "RxNorm"
code "RxNorm 2636039": '2636039' from "RxNorm"
code "RxNorm 2636041": '2636041' from "RxNorm"
code "RxNorm 2636042": '2636042' from "RxNorm"
code "RxNorm 2636043": '2636043' from "RxNorm"
code "RxNorm 2636044": '2636044' from "RxNorm"
code "RxNorm 2636045": '2636045' from "RxNorm"
code "RxNorm 2636046": '2636046' from "RxNorm"
code "RxNorm 2636047": '2636047' from "RxNorm"
code "RxNorm 2636048": '2636048' from "RxNorm"
code "RxNorm 2636049": '2636049' from "RxNorm"
code "RxNorm 2636050": '2636050' from "RxNorm"
code "RxNorm 2636051": '2636051' from "RxNorm"
code "RxNorm 2636052": '2636052' from "RxNorm"
code "RxNorm 2639732": '2639732' from "RxNorm"
code "RxNorm 2639734": '2639734' from "RxNorm"
code "RxNorm 2639736": '2639736' from "RxNorm"
code "RxNorm 2639738": '2639738' from "RxNorm"

// thioridazine
code "RxNorm 108878": '108878' from "RxNorm"
code "RxNorm 198270": '198270' from "RxNorm"
code "RxNorm 198271": '198271' from "RxNorm"
code "RxNorm 198272": '198272' from "RxNorm"
code "RxNorm 198273": '198273' from "RxNorm"
code "RxNorm 198274": '198274' from "RxNorm"
code "RxNorm 198275": '198275' from "RxNorm"
code "RxNorm 246229": '246229' from "RxNorm"
code "RxNorm 313352": '313352' from "RxNorm"
code "RxNorm 313353": '313353' from "RxNorm"
code "RxNorm 313354": '313354' from "RxNorm"
code "RxNorm 313357": '313357' from "RxNorm"
code "RxNorm 313358": '313358' from "RxNorm"
code "RxNorm 392994": '392994' from "RxNorm"

// thiothixene
code "RxNorm 313361": '313361' from "RxNorm"
code "RxNorm 313362": '313362' from "RxNorm"
code "RxNorm 313364": '313364' from "RxNorm"
code "RxNorm 313366": '313366' from "RxNorm"
code "RxNorm 313368": '313368' from "RxNorm"

// trifluoperazine
code "RxNorm 104762": '104762' from "RxNorm"
code "RxNorm 104763": '104763' from "RxNorm"
code "RxNorm 104764": '104764' from "RxNorm"
code "RxNorm 198322": '198322' from "RxNorm"
code "RxNorm 198323": '198323' from "RxNorm"
code "RxNorm 198324": '198324' from "RxNorm"
code "RxNorm 198325": '198325' from "RxNorm"
code "RxNorm 245380": '245380' from "RxNorm"
code "RxNorm 313473": '313473' from "RxNorm"
code "RxNorm 483998": '483998' from "RxNorm"
code "RxNorm 756203": '756203' from "RxNorm"

// xanomeline
code "RxNorm 2694843": '2694843' from "RxNorm"
code "RxNorm 2694850": '2694850' from "RxNorm"
code "RxNorm 2694853": '2694853' from "RxNorm"
code "RxNorm 2694855": '2694855' from "RxNorm"
code "RxNorm 2694989": '2694989' from "RxNorm"
code "RxNorm 2694991": '2694991' from "RxNorm"
code "RxNorm 2694992": '2694992' from "RxNorm"
code "RxNorm 2694993": '2694993' from "RxNorm"
code "RxNorm 2695671": '2695671' from "RxNorm"
code "RxNorm 2695672": '2695672' from "RxNorm"

// ziprasidone
code "RxNorm 284548": '284548' from "RxNorm"
code "RxNorm 284549": '284549' from "RxNorm"
code "RxNorm 284550": '284550' from "RxNorm"
code "RxNorm 285127": '285127' from "RxNorm"
code "RxNorm 313776": '313776' from "RxNorm"
code "RxNorm 313777": '313777' from "RxNorm"
code "RxNorm 313778": '313778' from "RxNorm"
code "RxNorm 314286": '314286' from "RxNorm"

concept "Total cholesterol": {
  "LOINC 2093-3", "LOINC 14647-2"
}

concept "Triglycerides": {
  "LOINC 2571-8", "LOINC 14927-8", "LOINC 1644-4"
}

concept "HDL cholesterol": {
  "LOINC 2085-9", "LOINC 14646-4"
}

concept "LDL cholesterol": {
  "LOINC 2089-1", "LOINC 13457-7", "LOINC 18262-6", "LOINC 22748-8", "LOINC 39469-2", "LOINC 69419-0", "LOINC 96259-7"
}

concept "Blood glucose test": {
  "LOINC 4548-4", "LOINC 17856-6", "LOINC 59261-8", "LOINC 4549-2", "LOINC 71875-9", "LOINC 1558-6", "LOINC 14771-0",
  "LOINC 1518-0", "LOINC 14995-5"
}

concept "Routinely scheduled antipsychotic": {
  "RxNorm 349490", "RxNorm 349545", "RxNorm 349547", "RxNorm 349553", "RxNorm 352307", "RxNorm 352308",
  "RxNorm 352309", "RxNorm 352310", "RxNorm 402131", "RxNorm 404602", "RxNorm 485496", "RxNorm 602964",
  "RxNorm 615172", "RxNorm 643019", "RxNorm 643022", "RxNorm 643027", "RxNorm 643058", "RxNorm 1602163",
  "RxNorm 1602171", "RxNorm 1602604", "RxNorm 1602607", "RxNorm 1659812", "RxNorm 1659814", "RxNorm 1659816",
  "RxNorm 1659818", "RxNorm 1998451", "RxNorm 1998453", "RxNorm 1998454", "RxNorm 1998455", "RxNorm 1998456",
  "RxNorm 1998457", "RxNorm 1998458", "RxNorm 1998459", "RxNorm 1998460", "RxNorm 1998461", "RxNorm 1998462",
  "RxNorm 1998463", "RxNorm 2636637", "RxNorm 2636640", "RxNorm 2636645", "RxNorm 2636646", "RxNorm 2697158",
  "RxNorm 2697164", "RxNorm 2697165", "RxNorm 2697167", "RxNorm 2697168", "RxNorm 2697170", "RxNorm 1673269",
  "RxNorm 1673274", "RxNorm 1673277", "RxNorm 1673278", "RxNorm 1673279", "RxNorm 1673280", "RxNorm 1925262",
  "RxNorm 1925264", "RxNorm 2049341", "RxNorm 2049343", "RxNorm 859975", "RxNorm 859979", "RxNorm 859981",
  "RxNorm 859983", "RxNorm 1606337", "RxNorm 1606490", "RxNorm 2261741", "RxNorm 2261750", "RxNorm 2261758",
  "RxNorm 2265729", "RxNorm 2265732", "RxNorm 2265735", "RxNorm 1658319", "RxNorm 1658325", "RxNorm 1658327",
  "RxNorm 1658329", "RxNorm 1658331", "RxNorm 1658333", "RxNorm 1658335", "RxNorm 1658337", "RxNorm 1658339",
  "RxNorm 1658341", "RxNorm 1658343", "RxNorm 1658345", "RxNorm 1667660", "RxNorm 1667666", "RxNorm 1667668",
  "RxNorm 1667670", "RxNorm 1667672", "RxNorm 1667674", "RxNorm 1667676", "RxNorm 1667678", "RxNorm 1741746",
  "RxNorm 1741747", "RxNorm 2729792", "RxNorm 2729794", "RxNorm 2729796", "RxNorm 2729798", "RxNorm 991039",
  "RxNorm 991044", "RxNorm 991053", "RxNorm 991184", "RxNorm 991188", "RxNorm 991194", "RxNorm 991238",
  "RxNorm 991241", "RxNorm 991332", "RxNorm 991336", "RxNorm 991344", "RxNorm 991366", "RxNorm 104775",
  "RxNorm 104776", "RxNorm 197535", "RxNorm 197536", "RxNorm 309374", "RxNorm 404669", "RxNorm 429212",
  "RxNorm 476177", "RxNorm 476179", "RxNorm 721773", "RxNorm 996921", "RxNorm 1006801", "RxNorm 1369825",
  "RxNorm 1369831", "RxNorm 2269079", "RxNorm 2269081", "RxNorm 859824", "RxNorm 859835", "RxNorm 859841",
  "RxNorm 860918", "RxNorm 861848", "RxNorm 865117", "RxNorm 865123", "RxNorm 865143", "RxNorm 865146",
  "RxNorm 865148", "RxNorm 108375", "RxNorm 108872", "RxNorm 108873", "RxNorm 141935", "RxNorm 197754",
  "RxNorm 199319", "RxNorm 249960", "RxNorm 310670", "RxNorm 310671", "RxNorm 310672", "RxNorm 310673",
  "RxNorm 314034", "RxNorm 314035", "RxNorm 859867", "RxNorm 859871", "RxNorm 1719803", "RxNorm 1719847",
  "RxNorm 1719862", "RxNorm 1720026", "RxNorm 848722", "RxNorm 848726", "RxNorm 848728", "RxNorm 848730",
  "RxNorm 848732", "RxNorm 848734", "RxNorm 848736", "RxNorm 848738", "RxNorm 848740", "RxNorm 848742",
  "RxNorm 848744", "RxNorm 848746", "RxNorm 848748", "RxNorm 848750", "RxNorm 848751", "RxNorm 848752",
  "RxNorm 2714234", "RxNorm 2714235", "RxNorm 2720356", "RxNorm 2720357", "RxNorm 311385", "RxNorm 311386",
  "RxNorm 314075", "RxNorm 314078", "RxNorm 1367518", "RxNorm 1367521", "RxNorm 2275607", "RxNorm 2275613",
  "RxNorm 2607529", "RxNorm 2607531", "RxNorm 2607533", "RxNorm 2607535", "RxNorm 1040031", "RxNorm 1040036",
  "RxNorm 1040041", "RxNorm 1040043", "RxNorm 1235247", "RxNorm 1235249", "RxNorm 1297278", "RxNorm 1297357",
  "RxNorm 1431235", "RxNorm 1431237", "RxNorm 153046", "RxNorm 153047", "RxNorm 153048", "RxNorm 200034",
  "RxNorm 212405", "RxNorm 261337", "RxNorm 283639", "RxNorm 284514", "RxNorm 312076", "RxNorm 312077",
  "RxNorm 312078", "RxNorm 312079", "RxNorm 314154", "RxNorm 314155", "RxNorm 351107", "RxNorm 351108",
  "RxNorm 403969", "RxNorm 403970", "RxNorm 403971", "RxNorm 403972", "RxNorm 721787", "RxNorm 725064",
  "RxNorm 725080", "RxNorm 754503", "RxNorm 754504", "RxNorm 754505", "RxNorm 754506", "RxNorm 1718925",
  "RxNorm 1718928", "RxNorm 1718930", "RxNorm 1718932", "RxNorm 1718934", "RxNorm 1718936", "RxNorm 2570392",
  "RxNorm 2570398", "RxNorm 2570399", "RxNorm 2570401", "RxNorm 2570402", "RxNorm 2570404", "RxNorm 2570405",
  "RxNorm 2570407", "RxNorm 672567", "RxNorm 672569", "RxNorm 672571", "RxNorm 686441", "RxNorm 686443",
  "RxNorm 686445", "RxNorm 858048", "RxNorm 858051", "RxNorm 858052", "RxNorm 858053", "RxNorm 858054",
  "RxNorm 858055", "RxNorm 858056", "RxNorm 858057", "RxNorm 858073", "RxNorm 858074", "RxNorm 866103",
  "RxNorm 866105", "RxNorm 1650966", "RxNorm 1650968", "RxNorm 1650971", "RxNorm 1650972", "RxNorm 1650973",
  "RxNorm 1650974", "RxNorm 1650975", "RxNorm 1650976", "RxNorm 2570418", "RxNorm 2570419", "RxNorm 2570420",
  "RxNorm 2570421", "RxNorm 2699342", "RxNorm 2699348", "RxNorm 2699350", "RxNorm 2699351", "RxNorm 2699352",
  "RxNorm 2699353", "RxNorm 2699354", "RxNorm 108874", "RxNorm 108875", "RxNorm 198075", "RxNorm 198076",
  "RxNorm 198077", "RxNorm 198078", "RxNorm 856706", "RxNorm 856720", "RxNorm 856797", "RxNorm 856825",
  "RxNorm 856840", "RxNorm 104748", "RxNorm 198103", "RxNorm 312439", "RxNorm 153638", "RxNorm 153639",
  "RxNorm 153640", "RxNorm 284509", "RxNorm 312743", "RxNorm 312744", "RxNorm 312745", "RxNorm 317174",
  "RxNorm 389201", "RxNorm 616483", "RxNorm 616485", "RxNorm 616487", "RxNorm 616489", "RxNorm 721791",
  "RxNorm 721793", "RxNorm 721794", "RxNorm 721795", "RxNorm 721796", "RxNorm 721797", "RxNorm 853201",
  "RxNorm 853202", "RxNorm 895670", "RxNorm 895671", "RxNorm 1648646", "RxNorm 1648647", "RxNorm 104781",
  "RxNorm 104782", "RxNorm 104783", "RxNorm 104784", "RxNorm 153791", "RxNorm 199387", "RxNorm 211489",
  "RxNorm 262222", "RxNorm 312828", "RxNorm 312829", "RxNorm 312830", "RxNorm 312831", "RxNorm 312832",
  "RxNorm 314211", "RxNorm 401953", "RxNorm 401954", "RxNorm 402010", "RxNorm 402011", "RxNorm 402012",
  "RxNorm 403825", "RxNorm 616698", "RxNorm 616705", "RxNorm 645037", "RxNorm 706822", "RxNorm 706825",
  "RxNorm 706827", "RxNorm 706829", "RxNorm 706831", "RxNorm 2055667", "RxNorm 2055672", "RxNorm 2055675",
  "RxNorm 2055676", "RxNorm 2636033", "RxNorm 2636039", "RxNorm 2636041", "RxNorm 2636042", "RxNorm 2636043",
  "RxNorm 2636044", "RxNorm 2636045", "RxNorm 2636046", "RxNorm 2636047", "RxNorm 2636048", "RxNorm 2636049",
  "RxNorm 2636050", "RxNorm 2636051", "RxNorm 2636052", "RxNorm 2639732", "RxNorm 2639734", "RxNorm 2639736",
  "RxNorm 2639738", "RxNorm 108878", "RxNorm 198270", "RxNorm 198271", "RxNorm 198272", "RxNorm 198273",
  "RxNorm 198274", "RxNorm 198275", "RxNorm 246229", "RxNorm 313352", "RxNorm 313353", "RxNorm 313354",
  "RxNorm 313357", "RxNorm 313358", "RxNorm 392994", "RxNorm 313361", "RxNorm 313362", "RxNorm 313364",
  "RxNorm 313366", "RxNorm 313368", "RxNorm 104762", "RxNorm 104763", "RxNorm 104764", "RxNorm 198322",
  "RxNorm 198323", "RxNorm 198324", "RxNorm 198325", "RxNorm 245380", "RxNorm 313473", "RxNorm 483998",
  "RxNorm 756203", "RxNorm 2694843", "RxNorm 2694850", "RxNorm 2694853", "RxNorm 2694855", "RxNorm 2694989",
  "RxNorm 2694991", "RxNorm 2694992", "RxNorm 2694993", "RxNorm 2695671", "RxNorm 2695672", "RxNorm 284548",
  "RxNorm 284549", "RxNorm 284550", "RxNorm 285127", "RxNorm 313776", "RxNorm 313777", "RxNorm 313778",
  "RxNorm 314286"
}

parameter "Measurement Period" Interval<DateTime>

context Patient

// ---- The stay ----

define "Initial Population":
  [Encounter] Stay
    where Stay.status = 'finished'
      and (Stay.class ~ "Inpatient encounter" or Stay.class ~ "Inpatient acute")
      and "Discharge Date"(Stay) during day of "Measurement Period"
      and "At A Psychiatric Facility"(Stay)

define function "At A Psychiatric Facility"(Stay Encounter):
  exists "Psychiatric Locations"(Stay)

define "Psychiatric Units":
  [Location] Unit
    where exists (
      Unit.type Type
        where Type ~ "Psychiatric hospital unit"
          or Type ~ "Psychiatric care facility"
    )

// The parts of the Encounter that were spent at a psychiatric hospital or on a psychiatric unit.
// A planned or reserved location was never used.
define function "Psychiatric Locations"(Stay Encounter):
  Stay.location Place
    where (Place.status is null or not (Place.status in { 'planned', 'reserved' }))
      and exists (
        "Psychiatric Units" Unit
          where Last(Split(Place.location.reference, '/')) = Unit.id
      )

// The specification asks for the dates of inpatient psychiatric care. On a unit of a general hospital
// those are the dates of the unit. A date that the location does not have is taken from the Encounter.
define function "Admission Date"(Stay Encounter):
  date from Min(("Psychiatric Locations"(Stay)) Place return Coalesce(Place.period.low, Stay.period.low))

define function "Discharge Date"(Stay Encounter):
  date from Max(("Psychiatric Locations"(Stay)) Place return Coalesce(Place.period.high, Stay.period.high))

define function "Length Of Stay"(Stay Encounter):
  difference in days between "Admission Date"(Stay) and "Discharge Date"(Stay)

// ---- Denominator ----

// The drugs are those prescribed when the patient left the hospital, which can be after the unit.
define "Denominator":
  "Initial Population" Stay
    where exists (
      "Scheduled Antipsychotic Discharge Orders" Prescription
        where date from Prescription.authoredOn during day of
          Interval["Admission Date"(Stay), date from end of Stay.period]
    )

define "Scheduled Antipsychotic Discharge Orders":
  [MedicationRequest] Prescription
    where Prescription.status in { 'active', 'completed' }
      and Prescription.intent in { 'order', 'original-order', 'reflex-order', 'filler-order', 'instance-order' }
      and Prescription.doNotPerform is not true
      and exists (Prescription.category Category where Category ~ "Discharge order")
      and "Medication Code"(Prescription) ~ "Routinely scheduled antipsychotic"
      and not "Taken Only As Needed"(Prescription)

define "Medications":
  [Medication]

define function "Medication Code"(Prescription MedicationRequest):
  if Prescription.medication is Concept then Prescription.medication as Concept
  else First(
    "Medications" Drug
      where Last(Split((Prescription.medication as Reference).reference, '/')) = Drug.id
      return Drug.code
  )

// An order with a scheduled instruction and an as-needed instruction is still scheduled.
define function "Taken Only As Needed"(Prescription MedicationRequest):
  exists Prescription.dosageInstruction
    and not exists (
      Prescription.dosageInstruction Instruction
        where not (
          Instruction.asNeeded is not null
            and Coalesce(Instruction.asNeeded as Boolean, true)
        )
    )

// ---- Denominator exclusions ----

define "Denominator Exclusions":
  "Denominator" Stay
    where "Length Of Stay"(Stay) <= 3
      or "Length Of Stay"(Stay) >= 365
      or Stay.hospitalization.dischargeDisposition ~ "Expired"
      or Stay.hospitalization.dischargeDisposition ~ "Patient deceased during stay"
      or ( "Screening Could Not Be Completed"(Stay)
          and not "Screening Is Complete"(Stay)
      )

// The specification accepts only this exact wording, so it is matched as text, ignoring capital letters.
define "Screenings Not Completed":
  [ObservationCancelled] Missed
    where Missed.status = 'cancelled'
      and ( PositionOf('enduring unstable medical condition', Lower(Missed.notDoneReason.display)) >= 0
          or PositionOf('enduring unstable psychological condition', Lower(Missed.notDoneReason.display)) >= 0
      )

define function "Screening Could Not Be Completed"(Stay Encounter):
  exists (
    "Screenings Not Completed" Missed
      where date from Missed.issued during day of Interval["Admission Date"(Stay), "Discharge Date"(Stay)]
  )

// ---- Numerator ----

define "Numerator":
  "Denominator" Stay
    where "Screening Is Complete"(Stay)

define function "Screening Is Complete"(Stay Encounter):
  "In The Year Before Discharge"("Body Mass Index Dates", Stay)
    and "In The Year Before Discharge"("Blood Pressure Dates", Stay)
    and "In The Year Before Discharge"("Blood Glucose Dates", Stay)
    and "In The Year Before Discharge"("Lipid Dates"("Total cholesterol"), Stay)
    and "In The Year Before Discharge"("Lipid Dates"("Triglycerides"), Stay)
    and "In The Year Before Discharge"("Lipid Dates"("HDL cholesterol"), Stay)
    and "In The Year Before Discharge"("Lipid Dates"("LDL cholesterol"), Stay)

// The same calendar day one year before discharge counts, and so does the day of discharge.
define function "In The Year Before Discharge"(Dates List<Date>, Stay Encounter):
  exists (
    Dates ResultDate
      where ResultDate during day of
        Interval["Discharge Date"(Stay) - 12 months, "Discharge Date"(Stay)]
  )

define "Body Mass Index Dates":
  ["USCoreBMIProfile"] BMI
    where BMI.status in { 'final', 'amended', 'corrected' }
      and BMI.code ~ "Body mass index"
      and (BMI.value as Quantity).value is not null
    return "Observed Date"(BMI.effective)

define "Blood Pressure Dates":
  ["USCoreBloodPressureProfile"] Reading
    where Reading.status in { 'final', 'amended', 'corrected' }
      and Reading.code ~ "Blood pressure panel"
      and exists (
        Reading.component Part
          where Part.code ~ "Systolic blood pressure"
            and (Part.value as Quantity).value is not null
      )
      and exists (
        Reading.component Part
          where Part.code ~ "Diastolic blood pressure"
            and (Part.value as Quantity).value is not null
      )
      and not exists (
        Reading.performer Performer
          where Performer.reference = 'Patient/' + Patient.id
      )
    return "Observed Date"(Reading.effective)

define "Reported Results":
  ["LaboratoryResultObservation"] Result
    where Result.status in { 'final', 'amended', 'corrected' }

define "Blood Glucose Dates":
  "Reported Results" Result
    where Result.code ~ "Blood glucose test"
      and (Result.value as Quantity).value is not null
    return "Result Date"(Result)

// A lipid value that the laboratory reports as not calculable counts. An LDL value often cannot be
// calculated when triglycerides are very high.
define function "Lipid Dates"(Test Concept):
  "Reported Results" Result
    where Result.code ~ Test
      and ( (Result.value as Quantity).value is not null
          or Result.dataAbsentReason ~ "Could not be calculated"
      )
    return "Result Date"(Result)

define function "Observed Date"(Timing Choice<DateTime, Interval<DateTime>>):
  date from Coalesce(Timing as DateTime, end of (Timing as Interval<DateTime>))

// The specification asks for the result date, so the time of issue comes first.
define function "Result Date"(Result LaboratoryResultObservation):
  date from Coalesce(Result.issued, Result.effective as DateTime, end of (Result.effective as Interval<DateTime>))
