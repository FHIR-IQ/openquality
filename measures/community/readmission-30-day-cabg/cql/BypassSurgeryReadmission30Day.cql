library BypassSurgeryReadmission30Day version '0.1.0'

// Computed from Medicare claims. MedicareClaims reads the stays and the enrollment, and
// PlannedReadmission holds the CMS Planned Readmission Algorithm.
using FHIR version '4.0.1'

include FHIRHelpers version '4.4.000' called FHIRHelpers
include MedicareClaims version '0.1.0' called Claims
include PlannedReadmission version '0.1.0' called Readmission

parameter "Measurement Period" Interval<DateTime>

context Patient

// ---- Populations. Each one is a list of hospital stays, one claim for each. ----

// A transfer does not remove a stay. The hospital that did the surgery keeps it, and what happens
// after discharge is read from the last stay of the episode.
define "Initial Population":
  "Isolated Bypass Surgery Stays" Stay
    where Claims."Discharge Date"(Stay) in day of "Performance Period"
      and CalculateAgeInYearsAt(Patient.birthDate.value, Claims."Admission Date"(Stay)) >= 65
      and Claims."Was Discharged Alive"("Last Stay Of Episode"(Stay))
      and not "Had Earlier Bypass Surgery In Episode"(Stay)
      and Claims."Was Enrolled Before And During"(Stay)

define "Denominator":
  "Initial Population"

define "Denominator Exclusions":
  "Initial Population" Stay
    where not (Stay in "Index Stays")

define "Numerator":
  "Index Stays" Stay
    where "Had Unplanned Readmission"("Last Stay Of Episode"(Stay))

define "Performance Period":
  Interval[date from start of "Measurement Period", date from end of "Measurement Period"]

// ---- Stays in an acute care hospital ----

// One claim for each stay. When a hospital bills one stay in parts, the claims share an admission
// date, and the one with the latest discharge date stands for the stay. A claim that admits and
// discharges the patient on one day is a stay of its own, so a longer claim from the same day is a
// new admission. Claims."Acute Care Stays" would join the two.
define "Hospital Stays":
  Claims."Acute Care Claims" Claim
    where not exists (
      Claims."Acute Care Claims" Other
        where Other.id != Claim.id
          and Claims."Same Facility"(Other, Claim)
          and Claims."Admission Date"(Other) = Claims."Admission Date"(Claim)
          and ( ( Claims."Discharge Date"(Other) > Claims."Discharge Date"(Claim)
              and not "Is Complete One-Day Stay"(Claim) )
            or ( Claims."Discharge Date"(Other) = Claims."Discharge Date"(Claim) and Other.id.value > Claim.id.value ) )
    )

// Discharge status 30 is still a patient, so such a claim is only the first part of a stay.
define function "Is Complete One-Day Stay"(claim FHIR.ExplanationOfBenefit):
  Claims."Admission Date"(claim) = Claims."Discharge Date"(claim)
    and not ('30' in Claims."Discharge Status Codes"(claim))

// Every claim that bills part of the stay, `stay` included. A later claim need not repeat the codes of
// an earlier one, and its first day is the start of that bill and not of the care.
define function "Claims Of Stay"(stay FHIR.ExplanationOfBenefit):
  Claims."Acute Care Claims" Claim
    where Claim.id = stay.id
      or ( Claims."Same Facility"(Claim, stay)
        and Claims."Admission Date"(Claim) = Claims."Admission Date"(stay)
        and ( Claims."Discharge Date"(Claim) = Claims."Discharge Date"(stay)
          or ( Claims."Discharge Date"(Claim) < Claims."Discharge Date"(stay)
            and not "Is Complete One-Day Stay"(Claim) ) ) )

// What the claims of a stay say together, worked out once for each stay.
// The first day of care can be up to three days before the admission, when the hospital put
// emergency or observation care on the same claim.
define "Whole Stays":
  "Hospital Stays" Stay
    return all Tuple {
      id: Stay.id.value,
      procedures: distinct flatten (
        ("Claims Of Stay"(Stay)) Claim
          where exists Claims."Procedure Codes"(Claim)
          return Claims."Procedure Codes"(Claim)
      ),
      firstDay: Min(flatten (
        ("Claims Of Stay"(Stay)) Claim
          return { Claims."Statement From Date"(Claim), Claims."Admission Date"(Claim) }
      ))
    }

define function "Procedures Of Stay"(stay FHIR.ExplanationOfBenefit):
  flatten ("Whole Stays" Whole where Whole.id = stay.id.value return Whole.procedures)

define function "First Day Of Care"(stay FHIR.ExplanationOfBenefit):
  First("Whole Stays" Whole where Whole.id = stay.id.value return Whole.firstDay)

// The next stay began on the day this one ended or later. After a stay of one day, both can have the
// same admission date, and then the longer one came second.
define function "Is Later Stay"(next FHIR.ExplanationOfBenefit, stay FHIR.ExplanationOfBenefit):
  Claims."Admission Date"(next) on or after Claims."Discharge Date"(stay)
    and ( Claims."Admission Date"(next) after Claims."Admission Date"(stay)
      or Claims."Discharge Date"(next) after Claims."Discharge Date"(stay) )

// Text that sorts stays by admission date, then discharge date, then claim id.
define function "Stay Order"(stay FHIR.ExplanationOfBenefit):
  ToString(Claims."Admission Date"(stay)) + ' ' + ToString(Claims."Discharge Date"(stay)) + ' ' + stay.id.value

define "Hospital Stays In Order":
  ("Hospital Stays") Stay
    return all Tuple { stay: Stay, position: "Stay Order"(Stay) }
    sort by position

// ---- Isolated coronary artery bypass surgery ----

define "Isolated Bypass Surgery Stays":
  "Hospital Stays" Stay
    where "Had Isolated Bypass Surgery"(Stay)

// Bypass surgery without another major procedure on the heart, vessels or chest in the same stay.
define function "Had Isolated Bypass Surgery"(stay FHIR.ExplanationOfBenefit):
  exists ("Procedures Of Stay"(stay) intersect "Coronary Artery Bypass Procedures")
    and not exists (
      ("Procedures Of Stay"(stay)) Entry
        where Readmission."Is Listed"(Entry, "Other Major Procedures")
    )

// ---- Episode: the surgery stay and the stays that follow it without a break ----

// The walk goes through the stays in order and moves on each time one continues the stay it is at.
define function "Last Stay Of Episode"(stay FHIR.ExplanationOfBenefit):
  "Hospital Stays In Order" Next
    aggregate Current starting (stay):
      if "Continues"(Next.stay, Current) then Next.stay else Current

// A transfer to another hospital, or a second claim for bypass surgery that the same hospital billed
// from the day the first one ended.
define function "Continues"(next FHIR.ExplanationOfBenefit, stay FHIR.ExplanationOfBenefit):
  Claims."Is Transfer Between"(stay, next)
    or ( next.id != stay.id
      and Claims."Same Facility"(next, stay)
      and "Is Later Stay"(next, stay)
      and Claims."Admission Date"(next) = Claims."Discharge Date"(stay)
      and "Had Isolated Bypass Surgery"(stay)
      and "Had Isolated Bypass Surgery"(next) )

// Only the first hospital that did the surgery in an episode has an index stay.
define function "Had Earlier Bypass Surgery In Episode"(stay FHIR.ExplanationOfBenefit):
  exists (
    "Isolated Bypass Surgery Stays" Earlier
      where Earlier.id != stay.id
        and "Stay Order"(Earlier) < "Stay Order"(stay)
        and "Last Stay Of Episode"(Earlier).id = "Last Stay Of Episode"(stay).id
  )

// ---- Index stays ----

// One for each patient: the first stay for bypass surgery that has no other exclusion.
define "Index Stays":
  "Stays Without Another Exclusion" Stay
    where not exists (
      "Stays Without Another Exclusion" Earlier
        where "Stay Order"(Earlier) < "Stay Order"(Stay)
    )

define "Stays Without Another Exclusion":
  "Initial Population" Stay
    where Claims."Was Enrolled Or Died After Discharge"("Last Stay Of Episode"(Stay), 30)
      and not Claims."Left Against Medical Advice"("Last Stay Of Episode"(Stay))

// ---- Outcome ----

// `stay` is the last stay of the episode. Only the first admission after it counts. If that one was
// planned, a later one does not count.
define function "Had Unplanned Readmission"(stay FHIR.ExplanationOfBenefit):
  exists (
    ({ "First Admission Within 30 Days"(stay) }) Next
      where Next is not null
        and not "Is Planned"(Next)
  )

define function "First Admission Within 30 Days"(stay FHIR.ExplanationOfBenefit):
  First(
    ("Admissions Within 30 Days"(stay)) Next
      where "Admission Order"(stay, Next) = Min(("Admissions Within 30 Days"(stay)) Each return "Admission Order"(stay, Each))
      sort by id.value
  )

// By the first day of care, then by the discharge date.
define function "Admission Order"(stay FHIR.ExplanationOfBenefit, next FHIR.ExplanationOfBenefit):
  "Days To Admission"(stay, next) * 1000
    + (difference in days between Claims."Discharge Date"(stay) and Claims."Discharge Date"(next))

define function "Admissions Within 30 Days"(stay FHIR.ExplanationOfBenefit):
  "Hospital Stays" Next
    where Next.id != stay.id
      and "Is Later Stay"(Next, stay)
      and "Days To Admission"(stay, Next) <= 30
      and not "Is Move To Rehabilitation"(stay, Next)
      and not "Is Move To Psychiatric Care"(stay, Next)

define function "Days To Admission"(stay FHIR.ExplanationOfBenefit, next FHIR.ExplanationOfBenefit):
  Max({ 0, difference in days between Claims."Discharge Date"(stay) and "First Day Of Care"(next) })

// Discharge status 62 is to a rehabilitation hospital or unit.
define function "Is Move To Rehabilitation"(stay FHIR.ExplanationOfBenefit, next FHIR.ExplanationOfBenefit):
  '62' in Claims."Discharge Status Codes"(stay)
    and "Days To Admission"(stay, next) <= 1

// Discharge status 65 is to a psychiatric hospital or unit. Codes that start with F are mental disorders.
define function "Is Move To Psychiatric Care"(stay FHIR.ExplanationOfBenefit, next FHIR.ExplanationOfBenefit):
  '65' in Claims."Discharge Status Codes"(stay)
    and "Days To Admission"(stay, next) <= 1
    and exists ((Claims."Principal Diagnosis Codes"(next)) Diagnosis where StartsWith(Diagnosis, 'F'))

// The CMS Planned Readmission Algorithm with the lists of PlannedReadmission, over the procedures on
// every claim of the stay. The principal diagnosis is the one on the claim that ends it.
define function "Is Planned"(admission FHIR.ExplanationOfBenefit):
  exists (("Procedures Of Stay"(admission)) Entry where Readmission."Is Listed"(Entry, Readmission."Always Planned Procedures"))
    or exists ((Claims."Principal Diagnosis Codes"(admission)) Entry where Readmission."Is Listed"(Entry, Readmission."Always Planned Diagnoses"))
    or ( exists (("Procedures Of Stay"(admission)) Entry where Readmission."Is Potentially Planned"(Entry, 'bypass-surgery'))
      and not exists ((Claims."Principal Diagnosis Codes"(admission)) Entry where Readmission."Is Acute"(Entry, 'bypass-surgery')) )

// ---- Code lists: the 2026 code specifications, tables 1 and 2, written without the decimal point ----

// codes: icd-10-pcs
define "Coronary Artery Bypass Procedures":
  {
    '0210083', '0210088', '0210089', '021008C', '021008F', '021008W', '0210093', '0210098',
    '0210099', '021009C', '021009F', '021009W', '02100A3', '02100A8', '02100A9', '02100AC',
    '02100AF', '02100AW', '02100J3', '02100J8', '02100J9', '02100JC', '02100JF', '02100JW',
    '02100K3', '02100K8', '02100K9', '02100KC', '02100KF', '02100KW', '02100Z3', '02100Z8',
    '02100Z9', '02100ZC', '02100ZF', '0210483', '0210488', '0210489', '021048C', '021048F',
    '021048W', '0210493', '0210498', '0210499', '021049C', '021049F', '021049W', '02104A3',
    '02104A8', '02104A9', '02104AC', '02104AF', '02104AW', '02104J3', '02104J8', '02104J9',
    '02104JC', '02104JF', '02104JW', '02104K3', '02104K8', '02104K9', '02104KC', '02104KF',
    '02104KW', '02104Z3', '02104Z8', '02104Z9', '02104ZC', '02104ZF', '0211083', '0211088',
    '0211089', '021108C', '021108F', '021108W', '0211093', '0211098', '0211099', '021109C',
    '021109F', '021109W', '02110A3', '02110A8', '02110A9', '02110AC', '02110AF', '02110AW',
    '02110J3', '02110J8', '02110J9', '02110JC', '02110JF', '02110JW', '02110K3', '02110K8',
    '02110K9', '02110KC', '02110KF', '02110KW', '02110Z3', '02110Z8', '02110Z9', '02110ZC',
    '02110ZF', '0211483', '0211488', '0211489', '021148C', '021148F', '021148W', '0211493',
    '0211498', '0211499', '021149C', '021149F', '021149W', '02114A3', '02114A8', '02114A9',
    '02114AC', '02114AF', '02114AW', '02114J3', '02114J8', '02114J9', '02114JC', '02114JF',
    '02114JW', '02114K3', '02114K8', '02114K9', '02114KC', '02114KF', '02114KW', '02114Z3',
    '02114Z8', '02114Z9', '02114ZC', '02114ZF', '0212083', '0212088', '0212089', '021208C',
    '021208F', '021208W', '0212093', '0212098', '0212099', '021209C', '021209F', '021209W',
    '02120A3', '02120A8', '02120A9', '02120AC', '02120AF', '02120AW', '02120J3', '02120J8',
    '02120J9', '02120JC', '02120JF', '02120JW', '02120K3', '02120K8', '02120K9', '02120KC',
    '02120KF', '02120KW', '02120Z3', '02120Z8', '02120Z9', '02120ZC', '02120ZF', '0212483',
    '0212488', '0212489', '021248C', '021248F', '021248W', '0212493', '0212498', '0212499',
    '021249C', '021249F', '021249W', '02124A3', '02124A8', '02124A9', '02124AC', '02124AF',
    '02124AW', '02124J3', '02124J8', '02124J9', '02124JC', '02124JF', '02124JW', '02124K3',
    '02124K8', '02124K9', '02124KC', '02124KF', '02124KW', '02124Z3', '02124Z8', '02124Z9',
    '02124ZC', '02124ZF', '0213083', '0213088', '0213089', '021308C', '021308F', '021308W',
    '0213093', '0213098', '0213099', '021309C', '021309F', '021309W', '02130A3', '02130A8',
    '02130A9', '02130AC', '02130AF', '02130AW', '02130J3', '02130J8', '02130J9', '02130JC',
    '02130JF', '02130JW', '02130K3', '02130K8', '02130K9', '02130KC', '02130KF', '02130KW',
    '02130Z3', '02130Z8', '02130Z9', '02130ZC', '02130ZF', '0213483', '0213488', '0213489',
    '021348C', '021348F', '021348W', '0213493', '0213498', '0213499', '021349C', '021349F',
    '021349W', '02134A3', '02134A8', '02134A9', '02134AC', '02134AF', '02134AW', '02134J3',
    '02134J8', '02134J9', '02134JC', '02134JF', '02134JW', '02134K3', '02134K8', '02134K9',
    '02134KC', '02134KF', '02134KW', '02134Z3', '02134Z8', '02134Z9', '02134ZC', '02134ZF'
  }

// Table 2: 5,086 codes for valve, other heart, vascular, chest and similar procedures.
// Written as the shortest beginnings of codes that select exactly the codes CMS lists, with a space on
// both sides of each. PlannedReadmission."Is Listed" reads it. An entry that ends in '=' is one code.
define "Other Major Procedures":
  ' 001607A 00160JA 00160KA 001637A 00163JA 00163KA 001647A 00164JA 00164KA 021608 021609 02160A 02160J 02160K 
 02160ZP 02160ZQ 02160ZR 02163 021648 021649 02164A 02164J 02164K 02164ZP 02164ZQ 02164ZR 0217 021K08 021K09 
 021K0A 021K0J 021K0K 021K0ZP 021K0ZQ 021K0ZR 021K48 021K49 021K4A 021K4J 021K4K 021K4ZP 021K4ZQ 021K4ZR 021L0ZW 
 021L4ZW 021V 021W08 021W09 021W0A 021W0J 021W0K 021W0ZA 021W0ZB 021W0ZD 021W48A 021W48B 021W48D 021W49A 021W49B 
 021W49D 021W4AA 021W4AB 021W4AD 021W4JA 021W4JB 021W4JD 021W4KA 021W4KB 021W4KD 021W4ZA 021W4ZB 021W4ZD 021X08A 
 021X08B 021X08D 021X09A 021X09B 021X09D 021X0AA 021X0AB 021X0AD 021X0JA 021X0JB 021X0JD 021X0KA 021X0KB 021X0KD 
 021X0ZA 021X0ZB 021X0ZD 021X48A 021X48B 021X48D 021X49A 021X49B 021X49D 021X4AA 021X4AB 021X4AD 021X4JA 021X4JB 
 021X4JD 021X4KA 021X4KB 021X4KD 021X4ZA 021X4ZB 021X4ZD 024 02550 02560 02570ZZ 02580 02590 025D 025F0 025G0 
 025H0 025J0 025K0 025L0 025M0 025N 027F 027G 027H 027J 0289 028D 02B50ZZ 02B53ZZ 02B54ZZ 02B60ZZ 02B63ZZ 
 02B64ZZ 02B70ZZ 02B73ZZ 02B74ZZ 02B80ZZ 02B90ZZ 02BD0ZZ 02BD3ZZ 02BD4ZZ 02BF0ZZ 02BG0ZZ 02BH0ZZ 02BJ0ZZ 02BK0ZZ 
 02BK3ZZ 02BK4ZZ 02BL0ZZ 02BL3ZZ 02BL4ZZ 02BM0ZZ 02BN0ZZ 02BN3ZZ 02BN4ZZ 02BW0ZZ 02BW4ZZ 02BX0ZZ 02BX4ZZ 02C5 
 02CD 02CF 02CG 02CH 02CJ 02CM 02CP 02CQ 02CR 02CS 02CT 02CV 02CW 02CX 02H00D 02H03 02H04 02H1 02H2 02H3 02LH 
 02LS3D 02LS3Z 02LT3D 02LT3Z 02N5 02N9 02ND 02NF 02NG 02NH 02NJ 02NK 02NL 02NM 02PA0J 02PA0Q 02PA3Q 02PA4Q 02Q5 
 02Q9 02QA 02QB 02QC 02QD 02QF 02QG 02QH 02QJ 02QM 02R9 02RA 02RD 02RF07 02RF08Z 02RF0J 02RF0K 02RF37 02RF38Z 
 02RF3J 02RF3K 02RF47 02RF48Z 02RF4J 02RF4K 02RG 02RH0 02RH37 02RH38H 02RH38Z 02RH3J 02RH3K 02RH4 02RJ 02RK07 
 02RK0J 02RK0K 02RK47 02RK4K 02RL07 02RL0J 02RL0K 02RL47 02RL4K 02RM07 02RM0J 02RM0K 02RM47 02RM4J 02RM4K 02RP 
 02RQ 02RR 02RS 02RT 02RV 02RW 02RX 02S0 02S1 02SP 02SW 02SX 02T5 02T80 02T9 02TD 02TH 02TM 02TN 02U008 02U03 
 02U04 02U108 02U10K 02U13 02U14 02U208 02U20J 02U20K 02U23 02U24 02U308 02U30J 02U33 02U34 02U5 02U607 02U608 
 02U60K 02U707 02U708 02U70K 02U737 02U738 02U73K 02U747 02U748 02U74K 02U9 02UD 02UF 02UG 02UH 02UJ 02UK0K 
 02UK3K 02UK4K 02UL0K 02UL3K 02UL4K 02UM 02UW3J 02UW4J 02UX3J 02UX4J 02VG 02VP3D 02VP3Z 02VQ3D 02VQ3Z 02VR3D 
 02VR3Z 02VS3D 02VS3Z 02VT3D 02VT3Z 02VW0D 02VW3D 02VW3Z 02VW4D 02VX0D 02VX3D 02VX3Z 02VX4D 02W5 02WA0J 02WA0Q 
 02WA0R 02WA3Q 02WA3R 02WA4Q 02WA4R 02WF 02WG 02WH 02WJ 02WM 02WW 02Y 0312 0313090 0313091 0313092 0313093 
 0313094 0313095 0313096 0313097 0313098 0313099 031309B 031309C 031309D 031309F 031309J 031309K 031309W 03130A0 
 03130A1 03130A2 03130A3 03130A4 03130A5 03130A6 03130A7 03130A8 03130A9 03130AB 03130AC 03130AD 03130AF 03130AJ 
 03130AK 03130AW 03130J0 03130J1 03130J2 03130J3 03130J4 03130J5 03130J6 03130J7 03130J8 03130J9 03130JB 03130JC 
 03130JD 03130JF 03130JJ 03130JK 03130JW 03130K0 03130K1 03130K2 03130K3 03130K4 03130K5 03130K6 03130K7 03130K8 
 03130K9 03130KB 03130KC 03130KD 03130KF 03130KJ 03130KK 03130KW 03130Z0 03130Z1 03130Z2 03130Z3 03130Z4 03130Z5 
 03130Z6 03130Z7 03130Z8 03130Z9 03130ZB 03130ZC 03130ZD 03130ZF 03130ZJ 03130ZK 03130ZW 0314090 0314091 0314092 
 0314093 0314094 0314095 0314096 0314097 0314098 0314099 031409B 031409C 031409D 031409F 031409J 031409K 031409W 
 03140A0 03140A1 03140A2 03140A3 03140A4 03140A5 03140A6 03140A7 03140A8 03140A9 03140AB 03140AC 03140AD 03140AF 
 03140AJ 03140AK 03140AW 03140J0 03140J1 03140J2 03140J3 03140J4 03140J5 03140J6 03140J7 03140J8 03140J9 03140JB 
 03140JC 03140JD 03140JF 03140JJ 03140JK 03140JW 03140K0 03140K1 03140K2 03140K3 03140K4 03140K5 03140K6 03140K7 
 03140K8 03140K9 03140KB 03140KC 03140KD 03140KF 03140KJ 03140KK 03140KW 03140Z0 03140Z1 03140Z2 03140Z3 03140Z4 
 03140Z5 03140Z6 03140Z7 03140Z8 03140Z9 03140ZB 03140ZC 03140ZD 03140ZF 03140ZJ 03140ZK 03140ZW 0315 0316 
 0317090 0317093 031709D 031709F 031709W 03170A0 03170A3 03170AD 03170AF 03170AW 03170J0 03170J3 03170JD 03170JF 
 03170JW 03170K0 03170K3 03170KD 03170KF 03170KW 03170Z0 03170Z3 03170ZD 03170ZF 03170ZW 0318091 0318094 031809D 
 031809F 031809W 03180A1 03180A4 03180AD 03180AF 03180AW 03180J1 03180J4 03180JD 03180JF 03180JW 03180K1 03180K4 
 03180KD 03180KF 03180KW 03180Z1 03180Z4 03180ZD 03180ZF 03180ZW 0319 031A 031B 031C 031G 031H 031J 031K 031L 
 031M 031N 031S 031T 037G3 037G4 037H3 037H4 037J3 037J4 037K3 037K4 037L3 037L4 037M3 037M4 037N3 037N4 037P3 
 037P4 037Q3 037Q4 037R3D 037R3E 037R3F 037R3G 037R4D 037R4E 037R4F 037R4G 037S3D 037S3E 037S3F 037S3G 037S4D 
 037S4E 037S4F 037S4G 037T3D 037T3E 037T3F 037T3G 037T4D 037T4E 037T4F 037T4G 03C0 03C1 03C2 03C3 03C4 03C53 
 03C63 03C73 03C83 03C93 03CA3 03CB3 03CC3 03CD3 03CF3 03CG 03CH 03CJ 03CK 03CL 03CM 03CN 03CP 03CQ 03CR 03CS 
 03CT 03CU 03CV 03CY3 03L03Z 03L13Z 03L23Z 03L33Z 03L43Z 03L50D 03L53D 03L53Z 03L54D 03L60D 03L63D 03L63Z 03L64D 
 03L70D 03L73D 03L73Z 03L74D 03L80D 03L83D 03L83Z 03L84D 03L90D 03L93D 03L93Z 03L94D 03LA0D 03LA3D 03LA3Z 03LA4D 
 03LB0D 03LB3D 03LB3Z 03LB4D 03LC0D 03LC3D 03LC3Z 03LC4D 03LD0D 03LD3D 03LD3Z 03LD4D 03LF0D 03LF3D 03LF3Z 03LF4D 
 03LG0B 03LG0D 03LG3B 03LG3D 03LG3Z 03LG4B 03LG4D 03LH0B 03LH0D 03LH3B 03LH3D 03LH3Z 03LH4B 03LH4D 03LJ0B 03LJ0D 
 03LJ3B 03LJ3D 03LJ3Z 03LJ4B 03LJ4D 03LK0B 03LK0D 03LK3B 03LK3D 03LK3Z 03LK4B 03LK4D 03LL0B 03LL0D 03LL3B 03LL3D 
 03LL3Z 03LL4B 03LL4D 03LM0B 03LM0D 03LM3B 03LM3D 03LM3Z 03LM4B 03LM4D 03LN0B 03LN0D 03LN3B 03LN3D 03LN3Z 03LN4B 
 03LN4D 03LP0B 03LP0D 03LP3B 03LP3D 03LP3Z 03LP4B 03LP4D 03LQ0B 03LQ0D 03LQ3B 03LQ3D 03LQ3Z 03LQ4B 03LQ4D 03LR0D 
 03LR3D 03LR3Z 03LR4D 03LS0D 03LS3D 03LS3Z 03LS4D 03LT0D 03LT3D 03LT3Z 03LT4D 03LU3Z 03LV3Z 03LY0D 03LY3D 03LY3Z 
 03LY4D 03R0 03R1 03R2 03R3 03R4 03RH 03RJ 03RK 03RL 03RM 03RN 03RP 03RQ 03RR 03RS 03RT 03RU 03RV 03V00D 03V03D 
 03V03Z 03V04D 03V10D 03V13D 03V13Z 03V14D 03V20D 03V23D 03V23Z 03V24D 03V30D 03V33D 03V33Z 03V34D 03V40D 03V43D 
 03V43Z 03V44D 03V50D 03V53D 03V53Z 03V54D 03V60D 03V63D 03V63Z 03V64D 03V70D 03V73D 03V73Z 03V74D 03V80D 03V83D 
 03V83Z 03V84D 03V90D 03V93D 03V93Z 03V94D 03VA0D 03VA3D 03VA3Z 03VA4D 03VB0D 03VB3D 03VB3Z 03VB4D 03VC0D 03VC3D 
 03VC3Z 03VC4D 03VD0D 03VD3D 03VD3Z 03VD4D 03VF0D 03VF3D 03VF3Z 03VF4D 03VG0B 03VG0D 03VG0H 03VG3B 03VG3D 03VG3H 
 03VG3Z 03VG4B 03VG4D 03VG4H 03VH0B 03VH0D 03VH0H 03VH3B 03VH3D 03VH3H 03VH3Z 03VH4B 03VH4D 03VH4H 03VJ0B 03VJ0D 
 03VJ0H 03VJ3B 03VJ3D 03VJ3H 03VJ3Z 03VJ4B 03VJ4D 03VJ4H 03VK0B 03VK0D 03VK0H 03VK3B 03VK3D 03VK3H 03VK3Z 03VK4B 
 03VK4D 03VK4H 03VL0B 03VL0D 03VL0H 03VL3B 03VL3D 03VL3H 03VL3Z 03VL4B 03VL4D 03VL4H 03VM0B 03VM0D 03VM0H 03VM3B 
 03VM3D 03VM3H 03VM3Z 03VM4B 03VM4D 03VM4H 03VN0B 03VN0D 03VN0H 03VN3B 03VN3D 03VN3H 03VN3Z 03VN4B 03VN4D 03VN4H 
 03VP0B 03VP0D 03VP0H 03VP3B 03VP3D 03VP3H 03VP3Z 03VP4B 03VP4D 03VP4H 03VQ0B 03VQ0D 03VQ0H 03VQ3B 03VQ3D 03VQ3H 
 03VQ3Z 03VQ4B 03VQ4D 03VQ4H 03VR0D 03VR3D 03VR3Z 03VR4D 03VS0D 03VS3D 03VS3Z 03VS4D 03VT0D 03VT3D 03VT3Z 03VT4D 
 03VU0D 03VU3D 03VU3Z 03VU4D 03VV0D 03VV3D 03VV3Z 03VV4D 03VY0D 03VY3D 03VY3Z 03VY4D 0410 0413 0414 041C 041D 
 041E 041F 041H 041J 041K 041L 041M 041N 041P 041Q 041R 041S 04B00ZZ 04B04ZZ 04C0 04C1 04C2 04C3 04C4 04C5 04C6 
 04C7 04C8 04C9 04CA 04CB 04CC 04CD 04CE 04CF 04CH 04CJ 04CK3 04CL3 04CM3 04CN3 04CP3 04CQ3 04CR3 04CS3 04CT3 
 04CU3 04CV3 04CW3 04CY3 04L03Z 04L13Z 04L23Z 04L33Z 04L43Z 04L53Z 04L63Z 04L73Z 04L83Z 04L93Z 04LA3Z 04LB3Z 
 04LC0D 04LC3D 04LC3Z 04LC4D 04LD0D 04LD3D 04LD3Z 04LD4D 04LE0DZ 04LE3DZ 04LE3ZZ 04LE4DZ 04LF0DZ 04LF3DZ 04LF3ZZ 
 04LF4DZ 04LH0D 04LH3D 04LH3Z 04LH4D 04LJ0D 04LJ3D 04LJ3Z 04LJ4D 04LK0D 04LK3D 04LK3Z 04LK4D 04LL0D 04LL3D 
 04LL3Z 04LL4D 04LM0D 04LM3D 04LM3Z 04LM4D 04LN0D 04LN3D 04LN3Z 04LN4D 04LP0D 04LP3D 04LP3Z 04LP4D 04LQ0D 04LQ3D 
 04LQ3Z 04LQ4D 04LR0D 04LR3D 04LR3Z 04LR4D 04LS0D 04LS3D 04LS3Z 04LS4D 04LT0D 04LT3D 04LT3Z 04LT4D 04LU0D 04LU3D 
 04LU3Z 04LU4D 04LV0D 04LV3D 04LV3Z 04LV4D 04LW0D 04LW3D 04LW3Z 04LW4D 04LY0D 04LY3D 04LY3Z 04LY4D 04R0 04U03J 
 04U04J 04V00DZ 04V03DZ 04V03Z 04V04DZ 04V10D 04V13D 04V13Z 04V14D 04V20D 04V23D 04V23Z 04V24D 04V30D 04V33D 
 04V33Z 04V34D 04V40D 04V43D 04V43Z 04V44D 04V50D 04V53D 04V53Z 04V54D 04V60D 04V63D 04V63Z 04V64D 04V70D 04V73D 
 04V73Z 04V74D 04V80D 04V83D 04V83Z 04V84D 04V90D 04V93D 04V93Z 04V94D 04VA0D 04VA3D 04VA3Z 04VA4D 04VB0D 04VB3D 
 04VB3Z 04VB4D 04VC0D 04VC0E 04VC3D 04VC3E 04VC3Z 04VC4D 04VC4E 04VD0D 04VD0E 04VD3D 04VD3E 04VD3Z 04VD4D 04VD4E 
 04VE0D 04VE3D 04VE3Z 04VE4D 04VF0D 04VF3D 04VF3Z 04VF4D 04VH0D 04VH3D 04VH3Z 04VH4D 04VJ0D 04VJ3D 04VJ3Z 04VJ4D 
 04VK0D 04VK3D 04VK3Z 04VK4D 04VL0D 04VL3D 04VL3Z 04VL4D 04VM0D 04VM3D 04VM3Z 04VM4D 04VN0D 04VN3D 04VN3Z 04VN4D 
 04VP0D 04VP3D 04VP3Z 04VP4D 04VQ0D 04VQ3D 04VQ3Z 04VQ4D 04VR0D 04VR3D 04VR3Z 04VR4D 04VS0D 04VS3D 04VS3Z 04VS4D 
 04VT0D 04VT3D 04VT3Z 04VT4D 04VU0D 04VU3D 04VU3Z 04VU4D 04VV0D 04VV3D 04VV3Z 04VV4D 04VW0D 04VW3D 04VW3Z 04VW4D 
 04VY0D 04VY3D 04VY3Z 04VY4D 051 057L3D 057L4D 057M3D 057M4D 057N3D 057N4D 057P3D 057P4D 057Q3D 057Q4D 057R3D 
 057R4D 057S3D 057S4D 057T3D 057T4D 05C03 05C13 05C33 05C43 05C53 05C63 05C73 05C83 05C93 05CA3 05CB3 05CC3 
 05CD3 05CF3 05CG3 05CH3 05CL3 05CM3 05CN3 05CP3 05CQ3 05CR3 05CS3 05CT3 05CV3 05CY3 05L03Z 05L13Z 05L33Z 05L43Z 
 05L53Z 05L63Z 05L70D 05L73D 05L73Z 05L74D 05L80D 05L83D 05L83Z 05L84D 05L90D 05L93D 05L93Z 05L94D 05LA0D 05LA3D 
 05LA3Z 05LA4D 05LB0D 05LB3D 05LB3Z 05LB4D 05LC0D 05LC3D 05LC3Z 05LC4D 05LD0D 05LD3D 05LD3Z 05LD4D 05LF0D 05LF3D 
 05LF3Z 05LF4D 05LG0D 05LG3D 05LG3Z 05LG4D 05LH0D 05LH3D 05LH3Z 05LH4D 05LL3Z 05LM3Z 05LN3Z 05LP3Z 05LQ3Z 05LR3Z 
 05LS3Z 05LT3Z 05LV3Z 05LY0D 05LY3Z 05R0 05R1 05R3 05R4 05R5 05R6 05RM 05RN 05RP 05RQ 05RR 05RS 05RT 05RV 05V00D 
 05V03D 05V03Z 05V04D 05V10D 05V13D 05V13Z 05V14D 05V30D 05V33D 05V33Z 05V34D 05V40D 05V43D 05V43Z 05V44D 05V50D 
 05V53D 05V53Z 05V54D 05V60D 05V63D 05V63Z 05V64D 05V70D 05V73D 05V73Z 05V74D 05V80D 05V83D 05V83Z 05V84D 05V90D 
 05V93D 05V93Z 05V94D 05VA0D 05VA3D 05VA3Z 05VA4D 05VB0D 05VB3D 05VB3Z 05VB4D 05VC0D 05VC3D 05VC3Z 05VC4D 05VD0D 
 05VD3D 05VD3Z 05VD4D 05VF0D 05VF3D 05VF3Z 05VF4D 05VG0D 05VG3D 05VG3Z 05VG4D 05VH0D 05VH3D 05VH3Z 05VH4D 05VL0D 
 05VL3D 05VL3Z 05VL4D 05VM0D 05VM3D 05VM3Z 05VM4D 05VN0D 05VN3D 05VN3Z 05VN4D 05VP0D 05VP3D 05VP3Z 05VP4D 05VQ0D 
 05VQ3D 05VQ3Z 05VQ4D 05VR0D 05VR3D 05VR3Z 05VR4D 05VS0D 05VS3D 05VS3Z 05VS4D 05VT0D 05VT3D 05VT3Z 05VT4D 05VV0D 
 05VV3D 05VV3Z 05VV4D 05VY3D 05VY3Z 0613 061C 061D 061F 061G 061H 061M 061N 061P 061Q 061T 061V 06C03 06C13 
 06C23 06C33 06C43 06C53 06C63 06C73 06C83 06C93 06CB3 06CC3 06CD3 06CF3 06CG3 06CH3 06CJ3 06CM3 06CN3 06CP3 
 06CQ3 06CT3 06CV3 06CY3 06L13Z 06L23Z 06L27 06L28 06L33Z 06L43Z 06L53Z 06L63Z 06L73Z 06L83Z 06L93Z 06LB3Z 
 06LC0D 06LC3D 06LC3Z 06LC4D 06LD0D 06LD3D 06LD3Z 06LD4D 06LF0D 06LF3D 06LF3Z 06LF4D 06LG0D 06LG3D 06LG3Z 06LG4D 
 06LH3Z 06LJ3Z 06LM0D 06LM3D 06LM3Z 06LM4D 06LN0D 06LN3D 06LN3Z 06LN4D 06LP0D 06LP3D 06LP3Z 06LP4D 06LQ0D 06LQ3D 
 06LQ3Z 06LQ4D 06LT0D 06LT3D 06LT3Z 06LT4D 06LV0D 06LV3D 06LV3Z 06LV4D 06LY0DZ 06LY3DZ 06LY3ZZ 06LY4DZ 06LY7CZ 
 06LY7DZ 06LY7ZZ 06LY8CZ 06LY8DZ 06LY8ZZ 06R3 06V10D 06V13D 06V13Z 06V14D 06V20D 06V23D 06V23Z 06V24D 06V30D 
 06V33D 06V33Z 06V34D 06V40D 06V43D 06V43Z 06V44D 06V50D 06V53D 06V53Z 06V54D 06V60D 06V63D 06V63Z 06V64D 06V70D 
 06V73D 06V73Z 06V74D 06V80D 06V83D 06V83Z 06V84D 06V90D 06V93D 06V93Z 06V94D 06VB0D 06VB3D 06VB3Z 06VB4D 06VC0D 
 06VC3D 06VC3Z 06VC4D 06VD0D 06VD3D 06VD3Z 06VD4D 06VF0D 06VF3D 06VF3Z 06VF4D 06VG0D 06VG3D 06VG3Z 06VG4D 06VH0D 
 06VH3D 06VH3Z 06VH4D 06VJ0D 06VJ3D 06VJ3Z 06VJ4D 06VM0D 06VM3D 06VM3Z 06VM4D 06VN0D 06VN3D 06VN3Z 06VN4D 06VP0D 
 06VP3D 06VP3Z 06VP4D 06VQ0D 06VQ3D 06VQ3Z 06VQ4D 06VT0D 06VT3D 06VT3Z 06VT4D 06VV0D 06VV3D 06VV3Z 06VV4D 06VY3D 
 06VY3Z 0BTC 0BTD 0BTF 0BTG 0BTJ 0BY 0HBT0ZZ 0HBT3ZZ 0HBU0ZZ 0HBU3ZZ 0HBV0ZZ 0HBV3ZZ 0HDT 0HDU 0HDV 0HDY 0HTT 
 0HTU 0HTV 0JH60F 0JH63F 0JPT0F 0JPT3F 0JWT0F 0JWT3F 0JWTXF X28 X2KA X2KH X2KJ X2RF X2RJ X2RX X2U9 X2V7 X2VW '
