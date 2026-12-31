library HomeHealthPreventableHospitalization version '0.1.0'

// Computed from Medicare claims. PreventableReadmission builds the hospital stays and holds most of the
// code lists.
using FHIR version '4.0.1'

include FHIRHelpers version '4.4.000' called FHIRHelpers
include MedicareClaims version '0.1.0' called Claims
include PreventableReadmission version '0.1.0' called Preventable
include PlannedReadmission version '0.1.0' called Readmission

codesystem "ClaimType": 'http://terminology.hl7.org/CodeSystem/claim-type'
codesystem "SupportingInfoType": 'http://hl7.org/fhir/us/carin-bb/CodeSystem/C4BBSupportingInfoType'

code "Institutional claim": 'institutional' from "ClaimType"
code "Type of bill": 'typeofbill' from "SupportingInfoType"

parameter "Measurement Period" Interval<DateTime>

context Patient

// ---- Populations. Each one is a list of home health stays, and the last claim stands for the stay. ----

define "Initial Population":
  "Home Health Claims" Claim
    where "Is Last Claim Of Stay"(Claim)
      and end of "Period Of Stay"(Claim) in day of "Performance Period"

define "Denominator":
  "Initial Population"

define "Denominator Exclusions":
  "Initial Population" Stay
    where not (Stay in "Index Stays")

define "Numerator":
  "Index Stays" Stay
    where "Had Preventable Hospital Stay"("Period Of Stay"(Stay))
      or "Had Preventable Observation Stay"("Period Of Stay"(Stay))

define "Performance Period":
  Interval[date from start of "Measurement Period", date from end of "Measurement Period"]

// ---- Home health stays ----

// Certification numbers 3100 to 3199, 7000 to 8499 and 9000 to 9799.
define "Home Health Agency":
  '^[0-9A-Z][0-9](31[0-9]{2}|7[0-9]{3}|8[0-4][0-9]{2}|9[0-7][0-9]{2})$'

// The last character of the type of bill says what the claim is for. Unpaid claims (0), requests and
// notices of admission (2 is an old request, 8 a cancelled claim, A and D a notice) are not care.
define "Home Health Claims":
  Claims."Active Claims" Claim
    where Claim.type ~ "Institutional claim"
      and Preventable."Has Facility Number"(Claim, "Home Health Agency")
      and exists (("Types Of Bill"(Claim)) Bill where Matches(Bill, '^0?32[1345679F-Z]$'))
    return all Claim

define function "Types Of Bill"(claim FHIR.ExplanationOfBenefit):
  flatten (
    claim.supportingInfo Info
      where Info.category ~ "Type of bill"
      return Info.code.coding Coding
        where Coding.system.value = 'https://www.nubc.org/CodeSystem/TypeOfBill'
        return Coding.code.value
  )

// Claims with fewer than two days between them are one stay. Each claim is made one day longer so
// that "collapse" joins them, and that day is taken off again.
define "Periods Of Stays":
  ( collapse (
      "Home Health Claims" Claim
        where Claims."Claim End Date"(Claim) on or after Claims."Statement From Date"(Claim)
        return Interval[Claims."Statement From Date"(Claim), Claims."Claim End Date"(Claim) + 1 day]
    ) ) Joined
    return Interval[start of Joined, end of Joined - 1 day]

define function "Period Of Stay"(claim FHIR.ExplanationOfBenefit):
  singleton from (
    "Periods Of Stays" Period
      where Claims."Statement From Date"(claim) in day of Period
  )

define function "Claims Of Stay"(stay FHIR.ExplanationOfBenefit):
  "Home Health Claims" Claim
    where Claims."Statement From Date"(Claim) in day of "Period Of Stay"(stay)
    return all Claim

define function "Is Last Claim Of Stay"(claim FHIR.ExplanationOfBenefit):
  not exists (
    ("Claims Of Stay"(claim)) Other
      where Claims."Claim End Date"(Other) after Claims."Claim End Date"(claim)
        or ( Claims."Claim End Date"(Other) = Claims."Claim End Date"(claim) and Other.id.value > claim.id.value )
  )

// ---- Index stays ----

define "Index Stays":
  "Initial Population" Stay
    let Period: "Period Of Stay"(Stay)
    where CalculateAgeInYearsAt(Patient.birthDate.value, start of Period) >= 18
      and Patient.gender.value in { 'male', 'female' }
      and Preventable."Was In Fee-For-Service Part A Until Death"(
        Interval[start of Period - 1 year, end of Period]
      )
      and not "Began With Low Utilization"(Stay)
      and not "Had More Than One Agency"(Stay)
      and not (Interval[start of Period - 1 year, start of Period - 1 day] overlaps "First Months Of The Pandemic")

define "First Months Of The Pandemic":
  Interval[@2020-01-01, @2020-06-30]

// Medicare marks a claim that got the low utilization payment adjustment.
define function "Began With Low Utilization"(stay FHIR.ExplanationOfBenefit):
  exists (
    ("Claims Of Stay"(stay)) Claim
      where Claims."Statement From Date"(Claim) = start of "Period Of Stay"(stay)
        and "Has Low Utilization Payment"(Claim)
  )

define function "Has Low Utilization Payment"(claim FHIR.ExplanationOfBenefit):
  exists (
    claim.supportingInfo Info
      where exists (
        Info.code.coding Coding
          where Coding.system.value = 'https://bluebutton.cms.gov/resources/variables/clm_hha_lupa_ind_cd'
            and Coding.code.value = 'L'
      )
  )

define function "Had More Than One Agency"(stay FHIR.ExplanationOfBenefit):
  exists (("Claims Of Stay"(stay)) Claim where not Claims."Same Facility"(Claim, stay))

// ---- Outcome ----

// It begins on a day of the home health stay, from the first to the last. One that was over by the
// first day came before home health care.
define function "Had Preventable Hospital Stay"(period Interval<Date>):
  exists (
    Preventable."Acute And Long-Term Care Stays" Hospital
      where Claims."Admission Date"(Hospital) in day of period
        and Claims."Discharge Date"(Hospital) after start of period
        and "Is Preventable"(Hospital)
        and not Preventable."Is Planned"(Hospital, 'home-health')
  )

define function "Had Preventable Observation Stay"(period Interval<Date>):
  exists (
    "Observation Stays" Observed
      where "First Day Of Observation"(Observed) in day of period
        and Claims."Claim End Date"(Observed) after start of period
        and "Is Preventable"(Observed)
        and not "Is Planned Observation"(Observed)
  )

// One group of codes is on the home health list only, and one code needs dehydration here only.
define function "Is Preventable"(claim FHIR.ExplanationOfBenefit):
  ( Preventable."Is Preventable"(claim, Preventable."Preventable Within Stay")
      and ( not exists (Claims."Principal Diagnosis Codes"(claim) intersect "Counts Only With Dehydration In Home Health")
        or Preventable."Has Secondary Dehydration"(claim) ) )
    or exists (Claims."Principal Diagnosis Codes"(claim) intersect "Preventable In Home Health Only")

// codes: icd-10-cm
define "Counts Only With Dehydration In Home Health":
  { 'E870' }

// codes: icd-10-cm
define "Preventable In Home Health Only":
  {
    'A4154', 'E16A1', 'E16A2', 'E16A3', 'I1A0', 'I2695', 'I2696', 'J1561', 'J1569', 'J4489',
    'L02217', 'L0331A', 'L0332A', 'T81328D', 'W44F1XA', 'W44F1XD', 'W44F1XS', 'W44F3XA', 'W44F3XD', 'W44F3XS'
  }

// ---- Observation stays ----

define "Observation Stays":
  Claims."Outpatient Institutional Claims" Claim
    where exists "Observation Lines"(Claim)
    return all Claim

// Revenue code 0762, or HCPCS code G0378 for hours of observation.
define function "Observation Lines"(claim FHIR.ExplanationOfBenefit):
  claim.item Line
    where exists (
        Line.revenue.coding Coding
          where Coding.system.value = 'https://www.nubc.org/CodeSystem/RevenueCodes'
            and Coding.code.value = '0762'
      )
      or 'G0378' in "Line Codes"(Line)

define function "Line Codes"(line FHIR.ExplanationOfBenefit.Item):
  line.productOrService.coding Coding
    where Coding.system.value in {
      'http://www.ama-assn.org/go/cpt',
      'http://www.cms.gov/Medicare/Coding/HCPCSReleaseCodeSets'
    }
    return Coding.code.value

// A visit can begin in the emergency department the day before observation does.
define function "First Day Of Observation"(claim FHIR.ExplanationOfBenefit):
  Coalesce(
    Min(("Observation Lines"(claim)) Line return "Service Date"(Line)),
    Claims."Statement From Date"(claim)
  )

define function "Service Date"(line FHIR.ExplanationOfBenefit.Item):
  Coalesce(
    (line.serviced as FHIR.date).value,
    date from (line.serviced as FHIR.Period)."start".value
  )

// The Planned Readmission Algorithm for a claim that has procedures in CPT and HCPCS.
define function "Is Planned Observation"(claim FHIR.ExplanationOfBenefit):
  Preventable."Has Always Planned Diagnosis"(claim)
    or ( "Has Potentially Planned Procedure"(claim)
      and not Preventable."Has Acute Diagnosis"(claim) )

define function "Has Potentially Planned Procedure"(claim FHIR.ExplanationOfBenefit):
  exists (
    claim.item Line
      where exists (("Line Codes"(Line)) Entry
        where Readmission."Is Listed"(Entry, "Potentially Planned Outpatient Procedures"))
  )

// The CMS list of CPT and HCPCS codes, with no descriptions. The spaces are for "Is Listed".
define "Potentially Planned Outpatient Procedures":
  ' 00100 00120 00126 00140 00144 00145 00147 00160 00170 00190 00210 00220 00300 00320 00350 00352 00402 00404 
 00406 00410 00450 00470 00500 00520 00522 00528 00529 00540 00541 00560 00600 00620 00625 00626 00630 00670 
 00700 00730 00731 00732 00740 00750 00752 00756 00770 00790 00797 00800 00802 00810 00811 00812 00813 00820 
 00830 00832 00840 00848 00860 00862 00865 00880 00902 00904 00906 00908 00910 00914 00916 00920 00926 00930 
 00938 00952 01120 01160 01170 01200 01202 01210 01212 01214 01215 01220 01230 01250 01270 01320 01360 01392 
 01400 01402 01440 01470 01472 01474 01480 01482 01484 01486 01500 01610 01630 01638 01710 01712 01716 01740 
 01742 01744 01770 01920 01952 01953 0237T 0238T 0493U 0509U 0738T 0739T 0744T 0745T 0746T 0747T 0748T 0784T 
 0785T 0786T 0787T 0790T 0793T 0795T 0796T 0797T 0798T 0799T 0800T 0801T 0802T 0803T 0805T 0806T 0810T 0813T 
 0814T 0816T 0817T 0818T 0819T 0823T 0824T 0825T 0858T 0861T 0862T 0863T 0864T 0869T 0870T 0871T 0872T 0873T 
 0874T 0875T 0882T 0883T 0884T 0885T 0886T 0887T 0888T 0950T 0951T 0952T 0953T 0954T 0955T 0956T 0957T 0958T 
 0959T 0960T 0964T 0965T 0966T 0967T 0968T 0969T 0970T 0971T 0981T 0988T 0989T 0990T 0991T 10035 10036 1003T 
 10120 10121 1013T 1014T 11008 11010 11971 15736 15738 15769 15771 15772 15777 15853 15854 20555 20665 20670 
 22586 22810 22819 22841 22843 22846 22848 22849 22850 22852 22854 22855 22857 22858 22859 22860 22861 22865 
 22868 22869 22870 24900 24920 25907 25927 26910 26951 26952 27244 27245 27446 27458 27488 27506 27713 30465 
 30469 31242 31243 31626 31643 32553 32561 33010 33227 33233 33276 33277 33278 33279 33280 33281 33282 33287 
 33288 33340 33882 33900 33901 33902 33903 33904 33990 34101 35011 35301 35321 35602 36100 36556 36569 36580 
 36581 36831 36832 36833 36836 36837 36902 36904 36905 36906 36907 37184 37185 37186 37187 37195 37197 37215 
 37220 37222 37223 37224 37225 37227 37228 37229 37230 37231 37232 37233 37234 37237 37238 37239 37246 37247 
 37248 37254 37255 37256 37257 37258 37259 37260 37261 37262 37263 37264 37265 37266 37267 37268 37269 37270 
 37271 37272 37273 37274 37275 37276 37277 37278 37279 37280 37281 37282 37283 37284 37285 37286 37287 37288 
 37289 37290 37291 37292 37293 37294 37295 37296 37297 37298 37299 41019 43210 43262 43264 43277 43281 43290 
 43291 43870 43889 44186 44500 45130 45340 45347 45386 46270 46275 46922 47384 49324 49327 49411 49419 49442 
 49591 49592 49593 49594 49595 49596 49613 49614 49615 49616 49617 49618 49621 49622 49623 50081 50384 50390 
 50395 50432 50434 50436 50437 50541 50542 50544 50557 50561 50576 50592 50593 50949 50957 51040 51702 51720 
 51860 52214 52224 52234 52240 52250 52265 52284 52287 52320 52330 52332 52443 52500 52597 53447 55707 55708 
 55709 55710 55711 55712 55713 55714 55715 55867 55868 55869 55875 55876 55877 55920 57155 57156 57267 58346 
 58580 61889 61891 61892 62330 62331 62367 62368 62370 63032 64595 67218 69728 69729 69730 77263 77280 77290 
 77293 77295 77300 77301 77306 77307 77316 77317 77318 77321 77331 77332 77333 77334 77338 77371 77372 77373 
 77385 77386 77387 77399 77401 77402 77407 77412 77417 77424 77425 77427 77436 77437 77438 77439 77470 77523 
 77600 77615 77761 77768 77770 77771 77772 77778 77799 90371 90375 90376 90377 90389 90870 92920 92928 92974 
 92997 93454 93455 93457 93459 93462 93505 93613 93650 93653 93655 93657 94640 94644 94645 96401 96402 96405 
 96409 96411 96413 96415 96416 96417 96420 96422 96423 96425 96446 96450 96542 96549 C1714 C1715 C1716 C1717 
 C1719 C1724 C1728 C2616 C2634 C2638 C2639 C2640 C2641 C2698 C2699 C8003 C9602 C9603 C9604 C9605 C9606 C9607 
 C9608 C9726 C9728 C9764 C9765 C9766 C9767 C9772 C9773 C9774 G0498 G6002 G6012 G6015 J0133 J0135 J0202 J0594 
 J0716 J0841 J0850 J1459 J1460 J1554 J1557 J1559 J1561 J1566 J1568 J1569 J1570 J1572 J1573 J1580 J1595 J1599 
 J1602 J1670 J1745 J1950 J2182 J2788 J2790 J2791 J2792 J7504 J7511 J7514 J7519 J7521 J7626 J7627 J7633 J7634 
 J8499 J8515 J8520 J8521 J8522 J8530 J8541 J8560 J8600 J8610 J8611 J8612 J8700 J8999 J9000 J9011 J9015 J9017 
 J9022 J9023 J9024 J9025 J9026 J9027 J9028 J9029 J9030 J9031 J9032 J9033 J9034 J9035 J9037 J9038 J9039 J9040 
 J9041 J9042 J9043 J9044 J9045 J9046 J9047 J9048 J9049 J9050 J9051 J9052 J9054 J9055 J9056 J9060 J9063 J9064 
 J9070 J9072 J9073 J9074 J9075 J9076 J9098 J9100 J9119 J9120 J9130 J9144 J9145 J9150 J9153 J9155 J9161 J9171 
 J9172 J9173 J9174 J9175 J9176 J9177 J9178 J9179 J9181 J9185 J9190 J9196 J9200 J9201 J9202 J9204 J9206 J9207 
 J9208 J9209 J9211 J9214 J9217 J9218 J9220 J9227 J9228 J9229 J9230 J9245 J9248 J9249 J9250 J9255 J9260 J9261 
 J9262 J9263 J9264 J9266 J9267 J9270 J9271 J9275 J9276 J9280 J9286 J9289 J9292 J9293 J9294 J9296 J9297 J9299 
 J9301 J9302 J9303 J9305 J9306 J9307 J9308 J9309 J9310 J9311 J9312 J9314 J9315 J9316 J9321 J9322 J9323 J9324 
 J9325 J9329 J9330 J9333 J9334 J9340 J9341 J9342 J9345 J9347 J9350 J9351 J9352 J9354 J9355 J9356 J9358 J9360 
 J9361 J9370 J9376 J9380 J9381 J9382 J9390 J9393 J9394 J9395 J9400 J9999 Q2050 Q5098 Q5099 Q5100 Q5126 Q5127 
 Q5128 Q5129 Q5130 Q5133 Q5134 Q5135 Q5136 Q5137 Q5138 Q5140 Q5141 Q5142 Q5143 Q5144 Q5145 Q5146 Q5147 Q5148 
 Q5149 Q5150 Q5151 Q5152 Q5153 Q5154 Q5155 Q5156 Q5157 Q5158 Q5159 Q9996 Q9997 Q9998 Q9999 '
