library SkilledNursingInfectionHospitalization version '0.1.0'

// Computed from Medicare claims. MedicareClaims reads the stays and the enrollment.
using FHIR version '4.0.1'

include FHIRHelpers version '4.4.000' called FHIRHelpers
include MedicareClaims version '0.1.0' called Claims

parameter "Measurement Period" Interval<DateTime>

context Patient

// ---- Populations. Each one is a list of skilled nursing stays, one claim for each. ----

// A stay ends on the last day of its last claim, also when that claim says still a patient (status 30).
define "Initial Population":
  "Skilled Nursing Stays" Stay
    where Claims."Discharge Date"(Stay) in day of "Performance Period"

define "Denominator":
  "Initial Population"

define "Denominator Exclusions":
  "Initial Population" Stay
    where not (Stay in "Index Stays")

define "Numerator":
  "Index Stays" Stay
    where exists (
      ("Hospital Admissions In Incubation Window"(Stay)) Admission
        where exists (
          ("Infections Present On Admission"(Admission)) Infection
            where not "Is Repeat Infection"(Infection, "Prior Hospital Stay"(Stay), Admission)
        )
    )

define "Performance Period":
  Interval[date from start of "Measurement Period", date from end of "Measurement Period"]

// ---- Index stays ----

define "Index Stays":
  "Initial Population" Stay
    where CalculateAgeInYearsAt(Patient.birthDate.value, Claims."Admission Date"(Stay)) >= 18
      and difference in days between Claims."Admission Date"(Stay) and Claims."Discharge Date"(Stay) >= 4
      and "Was Enrolled Before And After"(Stay)
      and "Prior Hospital Stay"(Stay) is not null
      and not "Has Discharge Status"(Stay, "Federal Hospital Statuses")
      and not "Is Outside The United States"(Stay)
      and not "Is Critical Access Hospital Swing Bed"(Stay)

// The second is the same place with a planned readmission to a hospital.
define "Federal Hospital Statuses": { '43', '88' }

// Part A or Medicare Advantage from 365 days before admission to 3 days after discharge, or until death.
define function "Was Enrolled Before And After"(stay FHIR.ExplanationOfBenefit):
  Claims."Covers"(
    Claims."Fee-For-Service Part A Or Medicare Advantage Periods",
    Interval[
      Claims."Admission Date"(stay) - 365 days,
      Min({ Claims."Discharge Date"(stay) + 3 days, Claims."Date Of Death" })
    ]
  )

// ---- Outcome ----

// The day of admission is day 1, so day 4 is three days after it.
define function "Hospital Admissions In Incubation Window"(stay FHIR.ExplanationOfBenefit):
  Claims."Acute Care Stays" Next
    where Claims."Admission Date"(Next) in day of
      Interval[Claims."Admission Date"(stay) + 3 days, Claims."Discharge Date"(stay) + 3 days]

// Only the principal diagnosis counts.
define function "Infections Present On Admission"(admission FHIR.ExplanationOfBenefit):
  Claims."ICD-10-CM Codes"(
    admission.diagnosis Diagnosis
      where exists (Diagnosis.type Type where Type ~ Claims."Principal diagnosis")
        and Diagnosis.onAdmission ~ Claims."Present on admission"
  ) intersect "Healthcare-Associated Infections"

// Fewer than 14 days after the hospital stay before, and that stay already had a related diagnosis.
define function "Is Repeat Infection"(infection String, hospital FHIR.ExplanationOfBenefit, admission FHIR.ExplanationOfBenefit):
  difference in days between Claims."Discharge Date"(hospital) and Claims."Admission Date"(admission) < 14
    and exists (
      "Related Diagnoses By Infection" Row
        where First(Split(Row, ' ')) = infection
          and exists (Split(Row, ' ') intersect "Diagnoses Of Stay"(hospital))
    )

// ---- The hospital stay before ----

// The last acute care stay of at least one night to end in the 30 days before admission to skilled nursing.
define function "Prior Hospital Stay"(stay FHIR.ExplanationOfBenefit):
  singleton from (
    ("Earlier Hospital Stays"(stay)) Hospital
      where not exists (
        ("Earlier Hospital Stays"(stay)) Other
          where Other.id != Hospital.id
            and ( Claims."Discharge Date"(Other) after Claims."Discharge Date"(Hospital)
              or ( Claims."Discharge Date"(Other) = Claims."Discharge Date"(Hospital)
                and Claims."Admission Date"(Other) after Claims."Admission Date"(Hospital) )
              or ( Claims."Discharge Date"(Other) = Claims."Discharge Date"(Hospital)
                and Claims."Admission Date"(Other) = Claims."Admission Date"(Hospital)
                and Other.id.value > Hospital.id.value ) )
      )
  )

define function "Earlier Hospital Stays"(stay FHIR.ExplanationOfBenefit):
  Claims."Acute Care Stays" Hospital
    where Claims."Discharge Date"(Hospital) on or before Claims."Admission Date"(stay)
      and Claims."Discharge Date"(Hospital) on or after (Claims."Admission Date"(stay) - 30 days)
      and Claims."Discharge Date"(Hospital) after Claims."Admission Date"(Hospital)

// ---- Hospital stays billed in several claims ----

// Every claim for one stay: the same facility and admission date, up to the claim that stands for the
// stay. A later claim need not repeat what an earlier one said.
// A finished stay of one day is a stay of its own, although a longer one may start the same day.
define function "Claims Of Stay"(stay FHIR.ExplanationOfBenefit):
  Claims."Inpatient Claims" Claim
    where Claim.id = stay.id
      or ( Claims."Same Facility"(Claim, stay)
        and Claims."Admission Date"(Claim) = Claims."Admission Date"(stay)
        and ( Claims."Discharge Date"(Claim) = Claims."Discharge Date"(stay)
          or ( Claims."Discharge Date"(Claim) < Claims."Discharge Date"(stay)
            and not Claims."Is Complete One-Day Stay"(Claim) ) ) )
    return all Claim

// The diagnosis given at admission and the reason for the visit are not among these.
define function "Diagnoses Of Stay"(stay FHIR.ExplanationOfBenefit):
  distinct flatten (
    ("Claims Of Stay"(stay)) Claim
      return Claims."Principal Diagnosis Codes"(Claim) union Claims."Secondary Diagnosis Codes"(Claim)
  )

// ---- Skilled nursing stays ----

// Facilities bill by the month, so one stay can be several claims with the same admission date.
// The last claim stands for the stay and carries the discharge status.
define "Skilled Nursing Stays":
  "Last Claim Of Each Stay"(
    Claims."Inpatient Claims" Claim
      where "Is Skilled Nursing Facility"(Claim)
  )

define function "Last Claim Of Each Stay"(claims List<FHIR.ExplanationOfBenefit>):
  claims Claim
    where Claims."Discharge Date"(Claim) on or after Claims."Admission Date"(Claim)
      and not exists (
        claims Other
          where Other.id != Claim.id
            and Claims."Same Facility"(Other, Claim)
            and Claims."Admission Date"(Other) = Claims."Admission Date"(Claim)
            and ( Claims."Discharge Date"(Other) after Claims."Discharge Date"(Claim)
              or ( Claims."Discharge Date"(Other) = Claims."Discharge Date"(Claim) and Other.id.value > Claim.id.value ) )
      )

// ---- Kinds of facility, from the CMS certification number ----

// The first two characters are the state. After them, 5000 to 6499 is a skilled nursing facility.
// U, W and Z are swing beds in a short-term, long-term care or critical access hospital.
define function "Is Skilled Nursing Facility"(claim FHIR.ExplanationOfBenefit):
  "Has Facility Number"(claim, '^[0-9A-Z][0-9](5[0-9]{3}|6[0-4][0-9]{2}|[UWZ][0-9]{3})$')

define function "Is Critical Access Hospital Swing Bed"(claim FHIR.ExplanationOfBenefit):
  "Has Facility Number"(claim, '^[0-9A-Z][0-9]Z[0-9]{3}$')

// State codes 56 (Canada), 59 (Mexico) and 99 (other countries).
define function "Is Outside The United States"(claim FHIR.ExplanationOfBenefit):
  "Has Facility Number"(claim, '^(56|59|99)[0-9A-Z]{4}$')

define function "Has Facility Number"(claim FHIR.ExplanationOfBenefit, pattern String):
  exists ((Claims."Certification Numbers"(claim)) Number where Matches(Number, pattern))

define function "Has Discharge Status"(stay FHIR.ExplanationOfBenefit, statuses List<String>):
  exists (Claims."Discharge Status Codes"(stay) intersect statuses)

// ---- Code lists: table 1 of the CMS supplemental codes, written without the decimal point ----

// codes: icd-10-cm
define "Healthcare-Associated Infections":
  {
    'A020', 'A021', 'A0220', 'A0223', 'A0224', 'A0225', 'A0229', 'A028', 'A029', 'A030', 'A031', 'A032', 'A033',
    'A038', 'A039', 'A040', 'A041', 'A042', 'A043', 'A044', 'A045', 'A046', 'A0472', 'A048', 'A049', 'A073',
    'A074', 'A078', 'A0811', 'A0819', 'A082', 'A0831', 'A0832', 'A0839', 'A084', 'A088', 'A09', 'A329', 'A3700',
    'A3701', 'A3710', 'A3711', 'A3780', 'A3781', 'A3790', 'A3791', 'A390', 'A392', 'A394', 'A3981', 'A3982',
    'A3989', 'A399', 'A400', 'A401', 'A403', 'A408', 'A409', 'A4101', 'A4102', 'A411', 'A412', 'A413', 'A414',
    'A4150', 'A4151', 'A4152', 'A4153', 'A4154', 'A4159', 'A4181', 'A4189', 'A419', 'A480', 'A481', 'A482',
    'A4852', 'A488', 'A4901', 'A4902', 'A491', 'A492', 'A493', 'A498', 'A499', 'A691', 'A850', 'A851', 'A858',
    'A86', 'A870', 'A871', 'A878', 'A879', 'B150', 'B159', 'B169', 'B1710', 'B1711', 'B178', 'B179', 'B1910',
    'B1920', 'B199', 'B300', 'B301', 'B302', 'B303', 'B308', 'B309', 'B340', 'B341', 'B342', 'B348', 'B349',
    'B376', 'B377', 'B86', 'B870', 'B871', 'G001', 'G002', 'G003', 'G008', 'G009', 'G038', 'G039', 'H02019',
    'H05011', 'H05012', 'H05013', 'I2601', 'I2690', 'I76', 'J00', 'J0130', 'J0140', 'J020', 'J028', 'J029',
    'J0300', 'J0380', 'J0390', 'J040', 'J0410', 'J0411', 'J042', 'J050', 'J0510', 'J0511', 'J060', 'J069',
    'J09X1', 'J09X2', 'J09X3', 'J09X9', 'J1000', 'J1001', 'J1008', 'J101', 'J102', 'J1081', 'J1082', 'J1083',
    'J1089', 'J1100', 'J1108', 'J111', 'J112', 'J1181', 'J1182', 'J1183', 'J1189', 'J120', 'J121', 'J122',
    'J123', 'J1289', 'J129', 'J13', 'J14', 'J150', 'J151', 'J1520', 'J15211', 'J15212', 'J1529', 'J153', 'J154',
    'J155', 'J156', 'J1561', 'J1569', 'J157', 'J158', 'J159', 'J168', 'J180', 'J181', 'J182', 'J188', 'J189',
    'J200', 'J201', 'J202', 'J203', 'J204', 'J205', 'J206', 'J207', 'J208', 'J209', 'J210', 'J211', 'J218',
    'J219', 'J22', 'J391', 'J40', 'J440', 'J470', 'J852', 'J9502', 'J95851', 'K638211', 'K638212', 'K638219',
    'K9402', 'K9422', 'L00', 'L0100', 'L0102', 'L0103', 'L02217', 'L02227', 'L03011', 'L03012', 'L03019',
    'L03031', 'L03032', 'L03039', 'L03111', 'L03112', 'L03113', 'L03114', 'L03115', 'L03116', 'L03119',
    'L03211', 'L03221', 'L03311', 'L03312', 'L03313', 'L03314', 'L03315', 'L03316', 'L03317', 'L03319',
    'L0331A', 'L0332A', 'L03811', 'L03818', 'L0390', 'L0889', 'L089', 'L303', 'N10', 'N3000', 'N3001', 'N340',
    'N390', 'N410', 'N451', 'N453', 'N454', 'N493', 'N7682', 'N99511', 'N99521', 'N99531', 'R6520', 'R6521',
    'R7881', 'T80211A', 'T80212A', 'T80218A', 'T80219A', 'T83510A', 'T83511A', 'T83512A', 'T83518A', 'T83590A',
    'T83591A', 'T83592A', 'T83593A', 'T83598A', 'T8361XA', 'T8362XA', 'T8369XA', 'T8571XA', 'T8572XA', 'T86822',
    'T8740', 'T8741', 'T8742', 'T8743', 'T8744', 'T880XXA', 'U071'
  }

// The first code in each row is the infection. Any code in the row, in the hospital stay before,
// makes it a repeat infection.
define "Related Diagnoses By Infection":
  {
    'A020 A020 A0220 A029 A049 A09',
    'A021 A021 A0220 A029',
    'A0220 A0220 A029',
    'A0223 A0220 A0223 A029',
    'A0224 A0220 A0224 A029',
    'A0225 A0220 A0225 A029',
    'A0229 A0220 A0229 A029',
    'A028 A0220 A028 A029',
    'A029 A0220 A029',
    'A030 A030 A039',
    'A031 A031 A039',
    'A032 A032 A039',
    'A033 A033 A039',
    'A038 A038 A039',
    'A039 A039',
    'A040 A040 A049 A09',
    'A041 A041 A049 A09',
    'A042 A042 A049 A09',
    'A043 A043 A049 A09',
    'A044 A044 A049 A09',
    'A045 A045 A049 A09',
    'A046 A046 A049 A09',
    'A0472 A0472 A049 A09',
    'A048 A048 A049 A09',
    'A049 A049',
    'A073 A073 A09',
    'A074 A074 A09',
    'A078 A078 A09',
    'A0811 A0811 A084 A09',
    'A0819 A0819 A084 A09',
    'A082 A082 A084 A09',
    'A0831 A0831 A084 A09',
    'A0832 A0832 A084 A09',
    'A0839 A0839 A084 A09',
    'A084 A084 A09',
    'A088 A088 A09',
    'A09 A09',
    'A329 A329',
    'A3700 A3700 A3790',
    'A3701 A3700 A3701 A3790 A3791',
    'A3710 A3710 A3790',
    'A3711 A3710 A3711 A3790 A3791',
    'A3780 A3780 A3790',
    'A3781 A3780 A3781 A3790 A3791',
    'A3790 A3790',
    'A3791 A3790 A3791',
    'A390 A390 A399 G039',
    'A392 A392 A394 A399',
    'A394 A394',
    'A3981 A3981 A399',
    'A3982 A3982 A399',
    'A3989 A3989 A399',
    'A399 A399',
    'A400 A400 A419 A491',
    'A401 A401 A419 A491',
    'A403 A403 A419 A491',
    'A408 A408 A409 A419 A491',
    'A409 A409 A419',
    'A4101 A4101 A412 A419 A4901',
    'A4102 A4102 A412 A419 A4902',
    'A411 A411 A412 A419',
    'A412 A412 A419',
    'A413 A413 A419 A492',
    'A414 A414 A419',
    'A4150 A4150 A419',
    'A4151 A4150 A4151 A419',
    'A4152 A4150 A4152 A419',
    'A4153 A4150 A4153 A419',
    'A4154 A4154 A4159 A419',
    'A4159 A4154 A4159 A419',
    'A4181 A4181 A419',
    'A4189 A4189 A419',
    'A419 A419',
    'A480 A480 L089',
    'A481 A481',
    'A482 A482',
    'A4852 A4852 L089',
    'A488 A488',
    'A4901 A4901',
    'A4902 A4902',
    'A491 A419 A491',
    'A492 A4150 A492',
    'A493 A493',
    'A498 A498',
    'A499 A499',
    'A691 A691',
    'A850 A850 A86',
    'A851 A851 A86',
    'A858 A858 A86',
    'A86 A86',
    'A870 A870 A879 G039',
    'A871 A871 A879 G039',
    'A878 A878 A879 G039',
    'A879 A879 G039',
    'B150 B150 B179 B199',
    'B159 B159 B179 B199',
    'B169 B169 B179 B1910 B199',
    'B1710 B1710 B179 B1920 B199',
    'B1711 B1711 B179 B1920 B199',
    'B178 B178 B179 B199',
    'B179 B179 B199',
    'B1910 B1910 B199',
    'B1920 B1920 B199',
    'B199 B199',
    'B300 B300 B308 B309',
    'B301 B301 B308 B309',
    'B302 B302 B308 B309',
    'B303 B303 B308 B309',
    'B308 B308 B309',
    'B309 B308 B309',
    'B340 B340',
    'B341 B341',
    'B342 B342',
    'B348 B348',
    'B349 B349',
    'B376 B376 B377',
    'B377 A419 B377',
    'B86 B86 L089',
    'B870 B870 L089',
    'B871 B871 L089',
    'G001 G001 G009 G039',
    'G002 G002 G009 G039',
    'G003 G003 G009 G039',
    'G008 G008 G009 G039',
    'G009 G009 G039',
    'G038 G038 G039',
    'G039 G039',
    'H02019 H02019 H05011 H05012 H05013',
    'H05011 H05011',
    'H05012 H05012',
    'H05013 H05013',
    'I2601 A419 I2601',
    'I2690 A419 I2690',
    'I76 A419 I76',
    'J00 J00 J069',
    'J0130 J00 J0130 J069',
    'J0140 J00 J0140 J069',
    'J020 J020 J029 J069',
    'J028 J028 J029 J069',
    'J029 J029 J069',
    'J0300 J020 J0300 J0390 J069',
    'J0380 J028 J0380 J0390 J069',
    'J0390 J0390 J069',
    'J040 J040 J069',
    'J0410 J0410 J22',
    'J0411 J0411 J22',
    'J042 J042 J22',
    'J050 J050 J069',
    'J0510 J0510 J069',
    'J0511 J0511 J069',
    'J060 J060 J069',
    'J069 J069',
    'J09X1 J09X1 J1100 J1108',
    'J09X2 J09X2 J111',
    'J09X3 J09X3 J112',
    'J09X9 J09X9 J1189',
    'J1000 J1000 J1100',
    'J1001 J1001',
    'J1008 J1008 J1108',
    'J101 J101 J111',
    'J102 J102 J112',
    'J1081 J1081 J1181',
    'J1082 J1082 J1182',
    'J1083 J1083 J1183',
    'J1089 J1089 J1189',
    'J1100 J1100',
    'J1108 J1108',
    'J111 J111',
    'J112 J112',
    'J1181 J1181',
    'J1182 J1182',
    'J1183 J1183',
    'J1189 J1189',
    'J120 J120 J129 J189 J22',
    'J121 J121 J129 J189 J210 J22',
    'J122 J122 J129 J189 J22',
    'J123 J123 J129 J189 J211 J22',
    'J1289 J1282 J1289 J129 J189 J22',
    'J129 J129 J189 J22',
    'J13 J13 J159 J189 J22',
    'J14 J14 J159 J189 J22',
    'J150 J150 J159 J189 J22',
    'J151 J151 J159 J189 J22',
    'J1520 J1520 J159 J189 J22',
    'J15211 J1520 J15211 J159 J189 J22',
    'J15212 J1520 J15212 J159 J189 J22',
    'J1529 J1520 J1529 J159 J189 J22',
    'J153 J153 J159 J189 J22',
    'J154 J154 J159 J189 J22',
    'J155 J155 J159 J189 J22',
    'J156 J156 J1561 J1569 J159 J189 J22',
    'J1561 J156 J1561 J159 J189 J22',
    'J1569 J156 J1569 J159 J189 J22',
    'J157 J157 J159 J189 J22',
    'J158 J158 J159 J189 J22',
    'J159 J159 J22',
    'J168 J159 J168 J189 J22',
    'J180 J180 J22',
    'J181 J181 J22',
    'J182 J182 J22',
    'J188 J188 J22',
    'J189 J189 J22',
    'J200 J200 J209 J22',
    'J201 J201 J209 J22',
    'J202 J202 J209 J22',
    'J203 J203 J209 J22',
    'J204 J204 J209 J22',
    'J205 J205 J209 J22',
    'J206 J206 J209 J22',
    'J207 J207 J209 J22',
    'J208 J208 J209 J22',
    'J209 J209 J22',
    'J210 J205 J209 J210 J219 J22',
    'J211 J209 J211 J219 J22',
    'J218 J208 J209 J218 J219 J22',
    'J219 J209 J219 J22',
    'J22 J22',
    'J391 J028 J029 J069 J391',
    'J40 J209 J22 J40',
    'J440 J440',
    'J470 J209 J22 J470',
    'J852 J852',
    'J9502 J9502',
    'J95851 J22 J95851',
    'K638211 K638211',
    'K638212 K638212',
    'K638219 K638219',
    'K9402 K9402',
    'K9422 K9422',
    'L00 L00 L0103 L089',
    'L0100 L0100 L089',
    'L0102 L0100 L0102 L089',
    'L0103 L0100 L0103 L089',
    'L02217 L02217',
    'L02227 L02227',
    'L03011 L03011 L03019 L03113 L0390 L089',
    'L03012 L03012 L03019 L03114 L0390 L089',
    'L03019 L03019 L0390 L089',
    'L03031 L03031 L03039 L03115 L0390 L089',
    'L03032 L03032 L03039 L03116 L0390 L089',
    'L03039 L03039 L0390 L089',
    'L03111 L03111 L03312 L03313 L03319 L0331A L0390 L089',
    'L03112 L03112 L03313 L03319 L0390 L089',
    'L03113 L03113 L03119 L03221 L03312 L03313 L03319 L0331A L0390 L089',
    'L03114 L03114 L03119 L03221 L03312 L03313 L03319 L0331A L0390 L089',
    'L03115 L03115 L03119 L03314 L03319 L0390 L089',
    'L03116 L03116 L03119 L03314 L03319 L0390 L089',
    'L03119 L03119 L0390 L089',
    'L03211 L03211 L03811 L0390 L089',
    'L03221 L03211 L03221 L03811 L0390 L089',
    'L03311 L03311 L03313 L03319 L0390 L089',
    'L03312 L03312 L03319 L0331A L0390 L089',
    'L03313 L03313 L03319 L0390 L089',
    'L03314 L03311 L03314 L03319 L0390 L089',
    'L03315 L03312 L03314 L03315 L03319 L0331A L0390 L089',
    'L03316 L03316 L03319 L0390 L089',
    'L03317 L03312 L03317 L03319 L0331A L0390 L089',
    'L03319 L03221 L03319 L0390 L089',
    'L0331A L03312 L03319 L0331A L0390 L089',
    'L0332A L0332A',
    'L03811 L03811 L0390 L089',
    'L03818 L03818 L0390 L089',
    'L0390 L0390 L089',
    'L0889 L0889 L089',
    'L089 L089',
    'L303 L303',
    'N10 N10 N390',
    'N3000 N3000 N390',
    'N3001 N3001 N390',
    'N340 N340 N390',
    'N390 N390',
    'N410 N390 N410 N451',
    'N451 N451',
    'N453 N451 N453',
    'N454 N451 N454',
    'N493 N390 N493',
    'N7682 K610 K611 K612 K6131 K6139 K614 K615 N751 N7681 N7682 N7689',
    'N99511 N390 N99511',
    'N99521 N390 N99521',
    'N99531 N390 N99531',
    'R6520 A419 R6520',
    'R6521 A419 R6521',
    'R7881 A419 R7881',
    'T80211A T80211A T80212A T80218A T80219A',
    'T80212A T80212A T80218A T80219A',
    'T80218A T80212A T80218A T80219A',
    'T80219A T80212A T80218A T80219A',
    'T83510A T83510A T83511A T83512A T83518A',
    'T83511A T83510A T83511A T83512A T83518A',
    'T83512A T83510A T83511A T83512A T83518A',
    'T83518A T83510A T83511A T83512A T83518A',
    'T83590A T83590A T83591A T83592A T83593A T83598A',
    'T83591A T83590A T83591A T83592A T83593A T83598A',
    'T83592A T83590A T83591A T83592A T83593A T83598A',
    'T83593A T83590A T83591A T83592A T83593A T83598A',
    'T83598A T83590A T83591A T83592A T83593A T83598A',
    'T8361XA T8361XA T8362XA T8369XA',
    'T8362XA T8361XA T8362XA T8369XA',
    'T8369XA T8361XA T8362XA T8369XA',
    'T8571XA T8571XA',
    'T8572XA T8572XA',
    'T86822 T86822',
    'T8740 T8740',
    'T8741 T8740 T8741',
    'T8742 T8740 T8742',
    'T8743 T8740 T8743',
    'T8744 T8740 T8744',
    'T880XXA T880XXA',
    'U071 J1282 U071'
  }
