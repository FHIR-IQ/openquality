library ChemotherapyHospitalVisits version '0.1.0'

// Computed from Medicare claims. MedicareClaims finds hospital stays and enrollment, AcuteCareReturnDays
// finds emergency visits and observation stays, and PlannedReadmission holds the lists of planned care.
using FHIR version '4.0.1'

include FHIRHelpers version '4.4.000' called FHIRHelpers
include MedicareClaims version '0.1.0' called Claims
include PlannedReadmission version '0.1.0' called Readmission
include AcuteCareReturnDays version '0.1.0' called Returns

codesystem "HCPCS": 'http://www.cms.gov/Medicare/Coding/HCPCSReleaseCodeSets'
codesystem "NUBC Revenue Codes": 'https://www.nubc.org/CodeSystem/RevenueCodes'

code "HCPCS G0379": 'G0379' from "HCPCS"
code "Revenue 0331": '0331' from "NUBC Revenue Codes"
code "Revenue 0335": '0335' from "NUBC Revenue Codes"

parameter "Measurement Period" Interval<DateTime>

context Patient

// ---- Populations. The unit is the patient. ----

define "Initial Population":
  CalculateAgeInYearsAt(Patient.birthDate.value, start of "Performance Period") >= 18
    and "Has Diagnosis In Period"("Cancer Diagnoses")
    and exists "Treatment Dates"

define "Denominator":
  "Initial Population"

define "Denominator Exclusions":
  "Initial Population"
    and ( "Has Diagnosis In Period"("Leukemia Diagnoses")
      or not exists "Cancer Treatment Dates"
      or not "Was Enrolled Before First Treatment"
      or not exists "Followed Treatment Dates" )

define "Numerator Inpatient Admission":
  "Denominator"
    and not "Denominator Exclusions"
    and exists "Qualifying Admissions"

// A patient counts for one outcome only, and an admission takes precedence.
define "Numerator Emergency Visit":
  "Denominator"
    and not "Denominator Exclusions"
    and not exists "Qualifying Admissions"
    and exists "Qualifying Emergency Visits"

define "Performance Period":
  Interval[date from start of "Measurement Period", date from end of "Measurement Period"]

// ---- Chemotherapy treatments ----

// Every date in the period with chemotherapy in a hospital outpatient department.
define "Treatment Dates":
  "Outpatient Dates In Period"(flatten ("Hospital Claims" Claim return "Chemotherapy Dates"(Claim)))

// Without the treatments that were for an autoimmune condition.
define "Cancer Treatment Dates":
  "Outpatient Dates In Period"(
    flatten (
      "Hospital Claims" Claim
        return ("Chemotherapy Dates"(Claim)) OnDate
          where not "Is For Autoimmune Condition"(Claim, OnDate)
    )
  )

// Only after these is it known what happened in the next 30 days.
define "Followed Treatment Dates":
  "Cancer Treatment Dates" OnDate
    where "Was Followed For 30 Days"(OnDate)

define "Hospital Claims":
  flatten {
    Claims."Outpatient Institutional Claims" Claim
      where Claims."Is Short-Term Acute Care Hospital"(Claim)
      return all Claim,
    Claims."Acute Care Claims"
  }

define function "Outpatient Dates In Period"(dates List<Date>):
  (distinct dates) OnDate
    where OnDate in "Performance Period"
      and not "Was In Hospital On"(OnDate)

// The day of admission counts as in the hospital, and the day of discharge does not.
define function "Was In Hospital On"(onDate Date):
  exists (
    "Hospital Inpatient Claims" Claim
      where onDate = Claims."Admission Date"(Claim)
        or ( onDate after Claims."Admission Date"(Claim) and onDate before Claims."Discharge Date"(Claim) )
  )

// Any kind of hospital. A nursing facility or a swing bed also bills as inpatient, and is not a hospital stay.
define "Hospital Inpatient Claims":
  Claims."Inpatient Claims" Claim
    where Claims."Is Short-Term Acute Care Hospital"(Claim)
      or "Is Other Hospital"(Claim)
    return all Claim

// The last four digits of the certification number are 2000 to 2299 for long-term care, 3025 to 3099 for
// rehabilitation, 3300 to 3399 for children's and 4000 to 4499 for psychiatric hospitals. The letters M, R,
// S and T in the third place are psychiatric and rehabilitation units inside another hospital.
define function "Is Other Hospital"(claim FHIR.ExplanationOfBenefit):
  exists (
    (Claims."Certification Numbers"(claim)) Number
      where Matches(Number, '^[0-9A-Z][0-9](2[0-2][0-9]{2}|302[5-9]|30[3-9][0-9]|33[0-9]{2}|4[0-4][0-9]{2}|[MRST][0-9]{3})$')
  )

// Medicare pays for outpatient care in the last days before an admission as part of the stay. The treatment
// is then a procedure on the inpatient claim with a date before the admission. Without a date of its own, a
// procedure does not show that it came first.
define function "Chemotherapy Dates"(claim FHIR.ExplanationOfBenefit):
  if claim.subType ~ Claims."Inpatient claim"
    then ("Recorded Procedure Dates"(claim)) OnDate where OnDate before Claims."Admission Date"(claim)
  else if exists "Billed Dates"(claim) then "Billed Dates"(claim)
  // Without any other code, the diagnosis code for a chemotherapy encounter shows the treatment.
  else if 'Z5111' in "Diagnosis Codes"(claim) then { Claims."Statement From Date"(claim) }
  else List<Date>{ }

define function "Billed Dates"(claim FHIR.ExplanationOfBenefit):
  ( claim.item Line
      where "Has Listed Code"(Line, "Chemotherapy Services And Drugs")
        or Line.revenue ~ "Revenue 0331"
        or Line.revenue ~ "Revenue 0335"
      return Returns."Line Date"(claim, Line)
  )
    union "Procedure Dates"(claim)

// On an outpatient claim, a procedure without a date has the first day of the claim.
define function "Procedure Dates"(claim FHIR.ExplanationOfBenefit):
  ("Chemotherapy Procedures On Claim"(claim)) Performed
    return Coalesce(date from Performed.date.value, Claims."Statement From Date"(claim))

define function "Recorded Procedure Dates"(claim FHIR.ExplanationOfBenefit):
  ("Chemotherapy Procedures On Claim"(claim)) Performed
    where Performed.date.value is not null
    return date from Performed.date.value

// A claim without procedures gives null, and "flatten" needs a list from every claim.
define function "Chemotherapy Procedures On Claim"(claim FHIR.ExplanationOfBenefit):
  Coalesce(
    claim.procedure Performed
      where exists (
        ((Performed.procedure as FHIR.CodeableConcept).coding) Coding
          where Coding.system.value = 'http://www.cms.gov/Medicare/Coding/ICD10'
            and Claims."Without Point"(Coding.code.value) in "Chemotherapy Procedures"
      ),
    List<FHIR.ExplanationOfBenefit.Procedure>{ }
  )

// `listed` is a text of CPT and HCPCS codes with a space on both sides of each.
define function "Has Listed Code"(line FHIR.ExplanationOfBenefit.Item, listed String):
  exists (
    line.productOrService.coding Coding
      where Coding.system.value in {
          'http://www.ama-assn.org/go/cpt',
          'http://www.cms.gov/Medicare/Coding/HCPCSReleaseCodeSets'
        }
        and PositionOf(' ' + Coding.code.value + ' ', listed) >= 0
  )

// The claim has an autoimmune diagnosis and no cancer diagnosis, and the treatment has one of the codes
// that are also used for conditions other than cancer.
define function "Is For Autoimmune Condition"(claim FHIR.ExplanationOfBenefit, onDate Date):
  exists ("Diagnosis Codes"(claim) intersect "Autoimmune Diagnoses")
    and not exists ("Diagnosis Codes"(claim) intersect "Cancer Diagnoses")
    and ( 'Z5111' in "Diagnosis Codes"(claim)
      or exists (
        claim.item Line
          where "Has Listed Code"(Line, "Chemotherapy Services Also For Other Conditions")
            and Returns."Line Date"(claim, Line) = onDate
      ) )

// ---- Diagnoses ----

define function "Has Diagnosis In Period"(listed List<String>):
  exists (
    "Claims In Period" Claim
      where exists ("Diagnosis Codes"(Claim) intersect listed)
  )

// Inpatient, outpatient and physician claims with any day in the period.
define "Claims In Period":
  (flatten { Claims."Inpatient Claims", Claims."Outpatient Institutional Claims", Claims."Professional Claims" }) Claim
    where Claims."Statement From Date"(Claim) on or before end of "Performance Period"
      and Claims."Claim End Date"(Claim) on or after start of "Performance Period"
    return all Claim

define function "Diagnosis Codes"(claim FHIR.ExplanationOfBenefit):
  Claims."Principal Diagnosis Codes"(claim) union Claims."Secondary Diagnosis Codes"(claim)

// ---- Enrollment ----

define "Was Enrolled Before First Treatment":
  Claims."Was Fee-For-Service Throughout"(Claims."Twelve Months Before"(Min("Cancer Treatment Dates")))

// Through day 30, or until death when that came first.
define function "Was Followed For 30 Days"(onDate Date):
  if (difference in days between onDate and Claims."Date Of Death") between 0 and 30
    then Claims."Was Fee-For-Service Throughout"(Interval[onDate, Claims."Date Of Death"])
  else Claims."Was Fee-For-Service Throughout"(Interval[onDate, Returns."Days Later"(onDate, 30)])

// ---- Outcomes ----

define "Qualifying Admissions":
  Claims."Acute Care Stays" Stay
    where "Has Qualifying Diagnosis"(Stay)
      and "Is Within 30 Days After Treatment"(Claims."Admission Date"(Stay))
      and not "Is Always Planned"(Stay)

// Outpatient hospital claims with an emergency visit, an observation stay, or one that led to the other.
define "Qualifying Emergency Visits":
  Claims."Outpatient Institutional Claims" Claim
    where "Has Qualifying Diagnosis"(Claim)
      and exists (("Visit Periods"(Claim)) Visited where "Is Within 30 Days After Treatment"(start of Visited))
    return all Claim

// The day of treatment is day 0, and a visit on that day does not count for that treatment.
define function "Is Within 30 Days After Treatment"(onDate Date):
  exists (
    "Followed Treatment Dates" Treated
      where difference in days between Treated and onDate between 1 and 30
  )

define function "Has Qualifying Diagnosis"(claim FHIR.ExplanationOfBenefit):
  exists (Claims."Principal Diagnosis Codes"(claim) intersect "Outcome Diagnoses")
    or ( exists (Claims."Principal Diagnosis Codes"(claim) intersect "Cancer Diagnoses")
      and exists (Claims."Secondary Diagnosis Codes"(claim) intersect "Outcome Diagnoses") )

define function "Is Always Planned"(stay FHIR.ExplanationOfBenefit):
  exists ((Claims."Procedure Codes Of Stay"(stay)) Entry
      where Readmission."Is Listed"(Entry, Readmission."Always Planned Procedures"))
    or exists ((Claims."Principal Diagnosis Codes"(stay)) Entry
      where Readmission."Is Listed"(Entry, Readmission."Always Planned Diagnoses"))

// Emergency and observation days that follow each other on one claim are one visit, dated by its first day.
define function "Visit Periods"(claim FHIR.ExplanationOfBenefit):
  collapse (
    Returns."Emergency Visit Periods"(claim)
      union Returns."Observation Periods"(claim)
      union ( claim.item Line
        where Line.productOrService ~ "HCPCS G0379"
        return Interval[Returns."Line Date"(claim, Line), Returns."Line Date"(claim, Line)]
      )
  )

// ---- Code lists, from the CMS data dictionary for the July 2024 to June 2025 performance period ----

// CPT and HCPCS codes.
define "Chemotherapy Services And Drugs":
  ' 51720 61517 96401 96402 96405 96406 96409 96411 96413 96415 96416 96417 96420 96422 96423 96425 96440 96446 
 96450 96542 96547 96548 96549 J9000 J9010 J9011 J9015 J9017 J9019 J9020 J9021 J9022 J9023 J9024 J9025 J9026 
 J9027 J9028 J9029 J9030 J9031 J9032 J9033 J9034 J9035 J9036 J9037 J9039 J9040 J9041 J9042 J9043 J9045 J9046 
 J9047 J9048 J9049 J9050 J9051 J9052 J9054 J9055 J9056 J9057 J9058 J9059 J9060 J9061 J9063 J9064 J9065 J9071 
 J9072 J9073 J9074 J9075 J9076 J9098 J9100 J9118 J9119 J9120 J9130 J9144 J9145 J9150 J9151 J9153 J9155 J9160 
 J9161 J9165 J9171 J9172 J9173 J9174 J9175 J9176 J9177 J9178 J9179 J9181 J9185 J9190 J9196 J9198 J9199 J9200 
 J9201 J9202 J9203 J9204 J9205 J9206 J9207 J9208 J9209 J9210 J9211 J9212 J9213 J9214 J9215 J9216 J9217 J9218 
 J9219 J9223 J9225 J9227 J9228 J9229 J9230 J9245 J9246 J9247 J9248 J9249 J9255 J9258 J9259 J9260 J9261 J9262 
 J9263 J9264 J9265 J9266 J9267 J9268 J9269 J9270 J9271 J9272 J9273 J9274 J9275 J9276 J9280 J9281 J9285 J9286 
 J9289 J9292 J9293 J9294 J9295 J9296 J9297 J9298 J9299 J9300 J9301 J9302 J9303 J9304 J9305 J9306 J9307 J9308 
 J9309 J9310 J9311 J9312 J9313 J9314 J9315 J9316 J9317 J9318 J9319 J9320 J9321 J9322 J9323 J9324 J9325 J9328 
 J9329 J9330 J9331 J9340 J9341 J9342 J9345 J9347 J9348 J9349 J9350 J9351 J9352 J9353 J9354 J9355 J9356 J9357 
 J9358 J9359 J9360 J9361 J9370 J9371 J9376 J9380 J9381 J9382 J9390 J9393 J9394 J9395 J9400 J9600 J9999 Q0083 
 Q0084 Q0085 Q5100 Q5101 Q5102 Q5106 Q5107 Q5108 Q5120 Q5122 Q5123 Q5125 Q5126 Q5127 Q5129 '

// CPT codes.
define "Chemotherapy Services Also For Other Conditions":
  ' 51720 96401 96402 96405 96406 96411 96413 96415 96416 96417 96420 96422 96423 96425 96440 96446 96450 96549 '

// Anemia, dehydration, diarrhea, emesis, fever, nausea, neutropenia, pain, pneumonia and sepsis.
// codes: icd-10-cm
define "Outcome Diagnoses":
  {
    'A0103', 'A0222', 'A150', 'A207', 'A267', 'A327', 'A3701', 'A3711', 'A3781', 'A400', 'A401', 'A403', 'A408',
    'A409', 'A4101', 'A4102', 'A411', 'A412', 'A413', 'A414', 'A4150', 'A4151', 'A4152', 'A4153', 'A4154',
    'A4159', 'A4181', 'A4189', 'A419', 'A427', 'A481', 'A5004', 'A5484', 'A70', 'B007', 'B012', 'B052', 'B250',
    'B377', 'B390', 'B391', 'B392', 'B440', 'B441', 'B7781', 'D590', 'D5910', 'D5911', 'D5912', 'D5913',
    'D5919', 'D592', 'D5930', 'D5931', 'D5932', 'D5939', 'D599', 'D611', 'D612', 'D61810', 'D61811', 'D61818',
    'D6182', 'D6189', 'D630', 'D641', 'D642', 'D643', 'D6481', 'D6489', 'D649', 'D701', 'D702', 'D703', 'D708',
    'D709', 'E860', 'E861', 'E869', 'E870', 'G8929', 'G893', 'H5710', 'H5711', 'H5712', 'H5713', 'H9201',
    'H9202', 'H9203', 'H9209', 'J09X1', 'J1000', 'J1001', 'J1008', 'J120', 'J121', 'J122', 'J123', 'J1281',
    'J1282', 'J1289', 'J129', 'J13', 'J14', 'J150', 'J151', 'J1520', 'J15211', 'J15212', 'J1529', 'J153',
    'J154', 'J155', 'J156', 'J1561', 'J1569', 'J157', 'J158', 'J159', 'J160', 'J168', 'J17', 'J180', 'J181',
    'J182', 'J188', 'J189', 'J851', 'K1230', 'K1231', 'K1232', 'K1239', 'K1379', 'K521', 'K52831', 'K52832',
    'K52838', 'K52839', 'K5289', 'K6289', 'K920', 'M2550', 'M25511', 'M25512', 'M25519', 'M25521', 'M25522',
    'M25529', 'M25531', 'M25532', 'M25539', 'M25541', 'M25542', 'M25549', 'M25551', 'M25552', 'M25559',
    'M25561', 'M25562', 'M25569', 'M25571', 'M25572', 'M25579', 'M2559', 'M5380', 'M5381', 'M5382', 'M5383',
    'M5450', 'M5451', 'M5459', 'M546', 'M5481', 'M5489', 'M549', 'M7910', 'M7911', 'M7912', 'M7918', 'M79601',
    'M79602', 'M79603', 'M79604', 'M79605', 'M79606', 'M79609', 'M79621', 'M79622', 'M79629', 'M79631',
    'M79632', 'M79639', 'M79641', 'M79642', 'M79643', 'M79644', 'M79645', 'M79646', 'M79651', 'M79652',
    'M79659', 'M79661', 'M79662', 'M79669', 'M79671', 'M79672', 'M79673', 'M79674', 'M79675', 'M79676', 'R070',
    'R071', 'R072', 'R0781', 'R0782', 'R0789', 'R079', 'R100', 'R1010', 'R1011', 'R1012', 'R1013', 'R102',
    'R1020', 'R1021', 'R1022', 'R1023', 'R1024', 'R1030', 'R1031', 'R1032', 'R1033', 'R1084', 'R1085', 'R108A1',
    'R108A2', 'R108A3', 'R108A9', 'R109', 'R110', 'R1110', 'R1111', 'R1112', 'R1113', 'R1114', 'R1115', 'R112',
    'R197', 'R502', 'R5081', 'R5082', 'R509', 'R51', 'R510', 'R519', 'R52', 'R5600', 'R5601', 'R6520', 'R6521',
    'R6884', 'T8112XA', 'T8112XD', 'T8112XS', 'T8144XA', 'T8144XD', 'T8144XS'
  }

// codes: icd-10-cm
define "Leukemia Diagnoses":
  {
    'C9010', 'C9011', 'C9012', 'C9021', 'C9022', 'C9031', 'C9032', 'C9100', 'C9101', 'C9102', 'C9110', 'C9111',
    'C9112', 'C9130', 'C9131', 'C9132', 'C9140', 'C9141', 'C9142', 'C9150', 'C9151', 'C9152', 'C9160', 'C9161',
    'C9162', 'C9190', 'C9192', 'C91A0', 'C91A1', 'C91A2', 'C91Z0', 'C91Z1', 'C91Z2', 'C9200', 'C9201', 'C9202',
    'C9210', 'C9211', 'C9212', 'C9220', 'C9221', 'C9222', 'C9230', 'C9231', 'C9232', 'C9240', 'C9241', 'C9242',
    'C9250', 'C9251', 'C9252', 'C9260', 'C9261', 'C9262', 'C9290', 'C9291', 'C9292', 'C92A0', 'C92A1', 'C92A2',
    'C92Z0', 'C92Z1', 'C92Z2', 'C9300', 'C9301', 'C9302', 'C9310', 'C9312', 'C9330', 'C9332', 'C9390', 'C9391',
    'C9392', 'C93Z0', 'C93Z2', 'C9400', 'C9401', 'C9402', 'C9420', 'C9421', 'C9422', 'C9430', 'C9431', 'C9432',
    'C9440', 'C9442', 'C946', 'C9480', 'C9481', 'C9482', 'C9500', 'C9501', 'C9502', 'C9510', 'C9511', 'C9512',
    'C9590', 'C9591', 'C9592', 'D45'
  }

// codes: icd-10-cm
define "Autoimmune Diagnoses":
  {
    'D55', 'D550', 'D551', 'D5521', 'D5529', 'D553', 'D558', 'D559', 'D56', 'D560', 'D561', 'D562', 'D563',
    'D564', 'D565', 'D568', 'D569', 'D57', 'D570', 'D5700', 'D5701', 'D5702', 'D5703', 'D5704', 'D5709', 'D571',
    'D572', 'D5720', 'D5721', 'D57211', 'D57212', 'D57213', 'D57214', 'D57218', 'D57219', 'D573', 'D574',
    'D5740', 'D5741', 'D57411', 'D57412', 'D57413', 'D57414', 'D57418', 'D57419', 'D5742', 'D57431', 'D57432',
    'D57433', 'D57434', 'D57438', 'D57439', 'D5744', 'D57451', 'D57452', 'D57453', 'D57454', 'D57458', 'D57459',
    'D578', 'D5780', 'D5781', 'D57811', 'D57812', 'D57813', 'D57814', 'D57818', 'D57819', 'D58', 'D580', 'D581',
    'D582', 'D588', 'D589', 'D59', 'D590', 'D591', 'D5910', 'D5911', 'D5912', 'D5913', 'D5919', 'D592', 'D593',
    'D5930', 'D5931', 'D5932', 'D5939', 'D594', 'D595', 'D596', 'D598', 'D599', 'D6861', 'D693', 'D75A', 'D86',
    'D860', 'D861', 'D862', 'D863', 'D868', 'D8681', 'D8682', 'D8683', 'D8684', 'D8685', 'D8686', 'D8687',
    'D8689', 'D869', 'D891', 'D8944', 'D8984', 'E050', 'G35', 'G700', 'G7000', 'G7001', 'H1624', 'H16241',
    'H16242', 'H16243', 'H16249', 'K50', 'K500', 'K5000', 'K5001', 'K50011', 'K50012', 'K50013', 'K50014',
    'K50018', 'K50019', 'K501', 'K5010', 'K5011', 'K50111', 'K50112', 'K50113', 'K50114', 'K50118', 'K50119',
    'K508', 'K5080', 'K5081', 'K50811', 'K50812', 'K50813', 'K50814', 'K50818', 'K50819', 'K509', 'K5090',
    'K5091', 'K50911', 'K50912', 'K50913', 'K50914', 'K50918', 'K50919', 'K754', 'L120', 'L40', 'L400', 'L401',
    'L402', 'L403', 'L404', 'L405', 'L4050', 'L4051', 'L4052', 'L4053', 'L4054', 'L4059', 'L408', 'L409',
    'L500', 'M05', 'M050', 'M0500', 'M0501', 'M05011', 'M05012', 'M05019', 'M0502', 'M05021', 'M05022',
    'M05029', 'M0503', 'M05031', 'M05032', 'M05039', 'M0504', 'M05041', 'M05042', 'M05049', 'M0505', 'M05051',
    'M05052', 'M05059', 'M0506', 'M05061', 'M05062', 'M05069', 'M0507', 'M05071', 'M05072', 'M05079', 'M0509',
    'M051', 'M0510', 'M0511', 'M05111', 'M05112', 'M05119', 'M0512', 'M05121', 'M05122', 'M05129', 'M0513',
    'M05131', 'M05132', 'M05139', 'M0514', 'M05141', 'M05142', 'M05149', 'M0515', 'M05151', 'M05152', 'M05159',
    'M0516', 'M05161', 'M05162', 'M05169', 'M0517', 'M05171', 'M05172', 'M05179', 'M0519', 'M052', 'M0520',
    'M0521', 'M05211', 'M05212', 'M05219', 'M0522', 'M05221', 'M05222', 'M05229', 'M0523', 'M05231', 'M05232',
    'M05239', 'M0524', 'M05241', 'M05242', 'M05249', 'M0525', 'M05251', 'M05252', 'M05259', 'M0526', 'M05261',
    'M05262', 'M05269', 'M0527', 'M05271', 'M05272', 'M05279', 'M0529', 'M053', 'M0530', 'M0531', 'M05311',
    'M05312', 'M05319', 'M0532', 'M05321', 'M05322', 'M05329', 'M0533', 'M05331', 'M05332', 'M05339', 'M0534',
    'M05341', 'M05342', 'M05349', 'M0535', 'M05351', 'M05352', 'M05359', 'M0536', 'M05361', 'M05362', 'M05369',
    'M0537', 'M05371', 'M05372', 'M05379', 'M0539', 'M054', 'M0540', 'M0541', 'M05411', 'M05412', 'M05419',
    'M0542', 'M05421', 'M05422', 'M05429', 'M0543', 'M05431', 'M05432', 'M05439', 'M0544', 'M05441', 'M05442',
    'M05449', 'M0545', 'M05451', 'M05452', 'M05459', 'M0546', 'M05461', 'M05462', 'M05469', 'M0547', 'M05471',
    'M05472', 'M05479', 'M0549', 'M055', 'M0550', 'M0551', 'M05511', 'M05512', 'M05519', 'M0552', 'M05521',
    'M05522', 'M05529', 'M0553', 'M05531', 'M05532', 'M05539', 'M0554', 'M05541', 'M05542', 'M05549', 'M0555',
    'M05551', 'M05552', 'M05559', 'M0556', 'M05561', 'M05562', 'M05569', 'M0557', 'M05571', 'M05572', 'M05579',
    'M0559', 'M056', 'M0560', 'M0561', 'M05611', 'M05612', 'M05619', 'M0562', 'M05621', 'M05622', 'M05629',
    'M0563', 'M05631', 'M05632', 'M05639', 'M0564', 'M05641', 'M05642', 'M05649', 'M0565', 'M05651', 'M05652',
    'M05659', 'M0566', 'M05661', 'M05662', 'M05669', 'M0567', 'M05671', 'M05672', 'M05679', 'M0569', 'M057',
    'M0570', 'M0571', 'M05711', 'M05712', 'M05719', 'M0572', 'M05721', 'M05722', 'M05729', 'M0573', 'M05731',
    'M05732', 'M05739', 'M0574', 'M05741', 'M05742', 'M05749', 'M0575', 'M05751', 'M05752', 'M05759', 'M0576',
    'M05761', 'M05762', 'M05769', 'M0577', 'M05771', 'M05772', 'M05779', 'M0579', 'M057A', 'M058', 'M0580',
    'M0581', 'M05811', 'M05812', 'M05819', 'M0582', 'M05821', 'M05822', 'M05829', 'M0583', 'M05831', 'M05832',
    'M05839', 'M0584', 'M05841', 'M05842', 'M05849', 'M0585', 'M05851', 'M05852', 'M05859', 'M0586', 'M05861',
    'M05862', 'M05869', 'M0587', 'M05871', 'M05872', 'M05879', 'M0589', 'M058A', 'M059', 'M06', 'M060', 'M0600',
    'M0601', 'M06011', 'M06012', 'M06019', 'M0602', 'M06021', 'M06022', 'M06029', 'M0603', 'M06031', 'M06032',
    'M06039', 'M0604', 'M06041', 'M06042', 'M06049', 'M0605', 'M06051', 'M06052', 'M06059', 'M0606', 'M06061',
    'M06062', 'M06069', 'M0607', 'M06071', 'M06072', 'M06079', 'M0608', 'M0609', 'M060A', 'M061', 'M062',
    'M0620', 'M0621', 'M06211', 'M06212', 'M06219', 'M0622', 'M06221', 'M06222', 'M06229', 'M0623', 'M06231',
    'M06232', 'M06239', 'M0624', 'M06241', 'M06242', 'M06249', 'M0625', 'M06251', 'M06252', 'M06259', 'M0626',
    'M06261', 'M06262', 'M06269', 'M0627', 'M06271', 'M06272', 'M06279', 'M0628', 'M0629', 'M063', 'M0630',
    'M0631', 'M06311', 'M06312', 'M06319', 'M0632', 'M06321', 'M06322', 'M06329', 'M0633', 'M06331', 'M06332',
    'M06339', 'M0634', 'M06341', 'M06342', 'M06349', 'M0635', 'M06351', 'M06352', 'M06359', 'M0636', 'M06361',
    'M06362', 'M06369', 'M0637', 'M06371', 'M06372', 'M06379', 'M0638', 'M0639', 'M064', 'M068', 'M0680',
    'M0681', 'M06811', 'M06812', 'M06819', 'M0682', 'M06821', 'M06822', 'M06829', 'M0683', 'M06831', 'M06832',
    'M06839', 'M0684', 'M06841', 'M06842', 'M06849', 'M0685', 'M06851', 'M06852', 'M06859', 'M0686', 'M06861',
    'M06862', 'M06869', 'M0687', 'M06871', 'M06872', 'M06879', 'M0688', 'M0689', 'M068A', 'M069', 'M32', 'M320',
    'M321', 'M3210', 'M3211', 'M3212', 'M3213', 'M3214', 'M3215', 'M3219', 'M328', 'M329', 'M350', 'M3500',
    'M3501', 'M3502', 'M3503', 'M3504', 'M3505', 'M3506', 'M3507', 'M3508', 'M3509', 'M350A', 'M350B', 'M350C',
    'M352', 'M941'
  }

// The leukemias are in this list too, and the exclusion takes those patients out.
// codes: icd-10-cm
define "Cancer Diagnoses":
  {
    'C000', 'C001', 'C002', 'C003', 'C004', 'C005', 'C006', 'C008', 'C009', 'C01', 'C020', 'C021', 'C022',
    'C023', 'C024', 'C028', 'C029', 'C030', 'C031', 'C039', 'C040', 'C041', 'C048', 'C049', 'C050', 'C051',
    'C052', 'C058', 'C059', 'C060', 'C061', 'C062', 'C0680', 'C0689', 'C069', 'C07', 'C080', 'C081', 'C089',
    'C090', 'C091', 'C098', 'C099', 'C100', 'C101', 'C102', 'C103', 'C104', 'C108', 'C109', 'C110', 'C111',
    'C112', 'C113', 'C118', 'C119', 'C12', 'C130', 'C131', 'C132', 'C138', 'C139', 'C140', 'C142', 'C148',
    'C153', 'C154', 'C155', 'C158', 'C159', 'C160', 'C161', 'C162', 'C163', 'C164', 'C165', 'C166', 'C168',
    'C169', 'C170', 'C171', 'C172', 'C173', 'C178', 'C179', 'C180', 'C181', 'C182', 'C183', 'C184', 'C185',
    'C186', 'C187', 'C188', 'C189', 'C19', 'C20', 'C210', 'C211', 'C212', 'C218', 'C220', 'C221', 'C222',
    'C223', 'C224', 'C227', 'C228', 'C229', 'C23', 'C240', 'C241', 'C248', 'C249', 'C250', 'C251', 'C252',
    'C253', 'C254', 'C257', 'C258', 'C259', 'C260', 'C261', 'C269', 'C300', 'C301', 'C310', 'C311', 'C312',
    'C313', 'C318', 'C319', 'C320', 'C321', 'C322', 'C323', 'C328', 'C329', 'C33', 'C3400', 'C3401', 'C3402',
    'C3410', 'C3411', 'C3412', 'C342', 'C3430', 'C3431', 'C3432', 'C3480', 'C3481', 'C3482', 'C3490', 'C3491',
    'C3492', 'C37', 'C380', 'C381', 'C382', 'C383', 'C384', 'C388', 'C390', 'C399', 'C4000', 'C4001', 'C4002',
    'C4010', 'C4011', 'C4012', 'C4020', 'C4021', 'C4022', 'C4030', 'C4031', 'C4032', 'C4080', 'C4081', 'C4082',
    'C4090', 'C4091', 'C4092', 'C410', 'C411', 'C412', 'C413', 'C414', 'C419', 'C430', 'C4310', 'C4311',
    'C43111', 'C43112', 'C4312', 'C43121', 'C43122', 'C4320', 'C4321', 'C4322', 'C4330', 'C4331', 'C4339',
    'C434', 'C4351', 'C4352', 'C4359', 'C4360', 'C4361', 'C4362', 'C4370', 'C4371', 'C4372', 'C438', 'C439',
    'C4400', 'C4409', 'C44101', 'C44102', 'C441021', 'C441022', 'C44109', 'C441091', 'C441092', 'C44191',
    'C44192', 'C441921', 'C441922', 'C44199', 'C441991', 'C441992', 'C44201', 'C44202', 'C44209', 'C44291',
    'C44292', 'C44299', 'C44300', 'C44301', 'C44309', 'C44390', 'C44391', 'C44399', 'C4440', 'C4449', 'C44500',
    'C44501', 'C44509', 'C44590', 'C44591', 'C44599', 'C44601', 'C44602', 'C44609', 'C44691', 'C44692',
    'C44699', 'C44701', 'C44702', 'C44709', 'C44791', 'C44792', 'C44799', 'C4480', 'C4489', 'C4490', 'C4499',
    'C450', 'C451', 'C452', 'C457', 'C459', 'C460', 'C461', 'C462', 'C463', 'C464', 'C4650', 'C4651', 'C4652',
    'C467', 'C469', 'C470', 'C4710', 'C4711', 'C4712', 'C4720', 'C4721', 'C4722', 'C473', 'C474', 'C475',
    'C476', 'C478', 'C479', 'C480', 'C481', 'C482', 'C488', 'C490', 'C4910', 'C4911', 'C4912', 'C4920', 'C4921',
    'C4922', 'C493', 'C494', 'C495', 'C496', 'C498', 'C499', 'C49A0', 'C49A1', 'C49A2', 'C49A3', 'C49A4',
    'C49A5', 'C49A9', 'C4A0', 'C4A10', 'C4A11', 'C4A111', 'C4A112', 'C4A12', 'C4A121', 'C4A122', 'C4A20',
    'C4A21', 'C4A22', 'C4A30', 'C4A31', 'C4A39', 'C4A4', 'C4A51', 'C4A52', 'C4A59', 'C4A60', 'C4A61', 'C4A62',
    'C4A70', 'C4A71', 'C4A72', 'C4A8', 'C4A9', 'C50011', 'C50012', 'C50019', 'C50021', 'C50022', 'C50029',
    'C50111', 'C50112', 'C50119', 'C50121', 'C50122', 'C50129', 'C50211', 'C50212', 'C50219', 'C50221',
    'C50222', 'C50229', 'C50311', 'C50312', 'C50319', 'C50321', 'C50322', 'C50329', 'C50411', 'C50412',
    'C50419', 'C50421', 'C50422', 'C50429', 'C50511', 'C50512', 'C50519', 'C50521', 'C50522', 'C50529',
    'C50611', 'C50612', 'C50619', 'C50621', 'C50622', 'C50629', 'C50811', 'C50812', 'C50819', 'C50821',
    'C50822', 'C50829', 'C50911', 'C50912', 'C50919', 'C50921', 'C50922', 'C50929', 'C510', 'C511', 'C512',
    'C518', 'C519', 'C52', 'C530', 'C531', 'C538', 'C539', 'C540', 'C541', 'C542', 'C543', 'C548', 'C549',
    'C55', 'C561', 'C562', 'C563', 'C569', 'C5700', 'C5701', 'C5702', 'C5710', 'C5711', 'C5712', 'C5720',
    'C5721', 'C5722', 'C573', 'C574', 'C577', 'C578', 'C579', 'C58', 'C600', 'C601', 'C602', 'C608', 'C609',
    'C61', 'C6200', 'C6201', 'C6202', 'C6210', 'C6211', 'C6212', 'C6290', 'C6291', 'C6292', 'C6300', 'C6301',
    'C6302', 'C6310', 'C6311', 'C6312', 'C632', 'C637', 'C638', 'C639', 'C641', 'C642', 'C649', 'C651', 'C652',
    'C659', 'C661', 'C662', 'C669', 'C670', 'C671', 'C672', 'C673', 'C674', 'C675', 'C676', 'C677', 'C678',
    'C679', 'C680', 'C681', 'C688', 'C689', 'C6900', 'C6901', 'C6902', 'C6910', 'C6911', 'C6912', 'C6920',
    'C6921', 'C6922', 'C6930', 'C6931', 'C6932', 'C6940', 'C6941', 'C6942', 'C6950', 'C6951', 'C6952', 'C6960',
    'C6961', 'C6962', 'C6980', 'C6981', 'C6982', 'C6990', 'C6991', 'C6992', 'C700', 'C701', 'C709', 'C710',
    'C711', 'C712', 'C713', 'C714', 'C715', 'C716', 'C717', 'C718', 'C719', 'C720', 'C721', 'C7220', 'C7221',
    'C7222', 'C7230', 'C7231', 'C7232', 'C7240', 'C7241', 'C7242', 'C7250', 'C7259', 'C729', 'C73', 'C7400',
    'C7401', 'C7402', 'C7410', 'C7411', 'C7412', 'C7490', 'C7491', 'C7492', 'C750', 'C751', 'C752', 'C753',
    'C754', 'C755', 'C758', 'C759', 'C760', 'C761', 'C762', 'C763', 'C7640', 'C7641', 'C7642', 'C7650', 'C7651',
    'C7652', 'C768', 'C770', 'C771', 'C772', 'C773', 'C774', 'C775', 'C778', 'C779', 'C7800', 'C7801', 'C7802',
    'C781', 'C782', 'C7830', 'C7839', 'C784', 'C785', 'C786', 'C787', 'C7880', 'C7889', 'C7900', 'C7901',
    'C7902', 'C7910', 'C7911', 'C7919', 'C792', 'C7931', 'C7932', 'C7940', 'C7949', 'C7951', 'C7952', 'C7960',
    'C7961', 'C7962', 'C7963', 'C7970', 'C7971', 'C7972', 'C7981', 'C7982', 'C7989', 'C799', 'C7A00', 'C7A010',
    'C7A011', 'C7A012', 'C7A019', 'C7A020', 'C7A021', 'C7A022', 'C7A023', 'C7A024', 'C7A025', 'C7A026',
    'C7A029', 'C7A090', 'C7A091', 'C7A092', 'C7A093', 'C7A094', 'C7A095', 'C7A096', 'C7A098', 'C7A1', 'C7A8',
    'C7B00', 'C7B01', 'C7B02', 'C7B03', 'C7B04', 'C7B09', 'C7B1', 'C7B8', 'C800', 'C801', 'C802', 'C8100',
    'C8101', 'C8102', 'C8103', 'C8104', 'C8105', 'C8106', 'C8107', 'C8108', 'C8109', 'C810A', 'C8110', 'C8111',
    'C8112', 'C8113', 'C8114', 'C8115', 'C8116', 'C8117', 'C8118', 'C8119', 'C811A', 'C8120', 'C8121', 'C8122',
    'C8123', 'C8124', 'C8125', 'C8126', 'C8127', 'C8128', 'C8129', 'C812A', 'C8130', 'C8131', 'C8132', 'C8133',
    'C8134', 'C8135', 'C8136', 'C8137', 'C8138', 'C8139', 'C813A', 'C8140', 'C8141', 'C8142', 'C8143', 'C8144',
    'C8145', 'C8146', 'C8147', 'C8148', 'C8149', 'C814A', 'C8170', 'C8171', 'C8172', 'C8173', 'C8174', 'C8175',
    'C8176', 'C8177', 'C8178', 'C8179', 'C817A', 'C8190', 'C8191', 'C8192', 'C8193', 'C8194', 'C8195', 'C8196',
    'C8197', 'C8198', 'C8199', 'C819A', 'C8200', 'C8201', 'C8202', 'C8203', 'C8204', 'C8205', 'C8206', 'C8207',
    'C8208', 'C8209', 'C820A', 'C8210', 'C8211', 'C8212', 'C8213', 'C8214', 'C8215', 'C8216', 'C8217', 'C8218',
    'C8219', 'C821A', 'C8220', 'C8221', 'C8222', 'C8223', 'C8224', 'C8225', 'C8226', 'C8227', 'C8228', 'C8229',
    'C822A', 'C8230', 'C8231', 'C8232', 'C8233', 'C8234', 'C8235', 'C8236', 'C8237', 'C8238', 'C8239', 'C823A',
    'C8240', 'C8241', 'C8242', 'C8243', 'C8244', 'C8245', 'C8246', 'C8247', 'C8248', 'C8249', 'C824A', 'C8250',
    'C8251', 'C8252', 'C8253', 'C8254', 'C8255', 'C8256', 'C8257', 'C8258', 'C8259', 'C825A', 'C8260', 'C8261',
    'C8262', 'C8263', 'C8264', 'C8265', 'C8266', 'C8267', 'C8268', 'C8269', 'C826A', 'C8280', 'C8281', 'C8282',
    'C8283', 'C8284', 'C8285', 'C8286', 'C8287', 'C8288', 'C8289', 'C828A', 'C8290', 'C8291', 'C8292', 'C8293',
    'C8294', 'C8295', 'C8296', 'C8297', 'C8298', 'C8299', 'C829A', 'C8300', 'C8301', 'C8302', 'C8303', 'C8304',
    'C8305', 'C8306', 'C8307', 'C8308', 'C8309', 'C830A', 'C8310', 'C8311', 'C8312', 'C8313', 'C8314', 'C8315',
    'C8316', 'C8317', 'C8318', 'C8319', 'C831A', 'C8330', 'C8331', 'C8332', 'C8333', 'C8334', 'C8335', 'C8336',
    'C8337', 'C8338', 'C8339', 'C83390', 'C83398', 'C833A', 'C8350', 'C8351', 'C8352', 'C8353', 'C8354',
    'C8355', 'C8356', 'C8357', 'C8358', 'C8359', 'C835A', 'C8370', 'C8371', 'C8372', 'C8373', 'C8374', 'C8375',
    'C8376', 'C8377', 'C8378', 'C8379', 'C837A', 'C8380', 'C8381', 'C8382', 'C8383', 'C8384', 'C8385', 'C8386',
    'C8387', 'C8388', 'C8389', 'C838A', 'C8390', 'C8391', 'C8392', 'C8393', 'C8394', 'C8395', 'C8396', 'C8397',
    'C8398', 'C8399', 'C839A', 'C8400', 'C8401', 'C8402', 'C8403', 'C8404', 'C8405', 'C8406', 'C8407', 'C8408',
    'C8409', 'C840A', 'C8410', 'C8411', 'C8412', 'C8413', 'C8414', 'C8415', 'C8416', 'C8417', 'C8418', 'C8419',
    'C841A', 'C8440', 'C8441', 'C8442', 'C8443', 'C8444', 'C8445', 'C8446', 'C8447', 'C8448', 'C8449', 'C844A',
    'C8460', 'C8461', 'C8462', 'C8463', 'C8464', 'C8465', 'C8466', 'C8467', 'C8468', 'C8469', 'C846A', 'C8470',
    'C8471', 'C8472', 'C8473', 'C8474', 'C8475', 'C8476', 'C8477', 'C8478', 'C8479', 'C847A', 'C847B', 'C8490',
    'C8491', 'C8492', 'C8493', 'C8494', 'C8495', 'C8496', 'C8497', 'C8498', 'C8499', 'C849A', 'C84A0', 'C84A1',
    'C84A2', 'C84A3', 'C84A4', 'C84A5', 'C84A6', 'C84A7', 'C84A8', 'C84A9', 'C84AA', 'C84Z0', 'C84Z1', 'C84Z2',
    'C84Z3', 'C84Z4', 'C84Z5', 'C84Z6', 'C84Z7', 'C84Z8', 'C84Z9', 'C84ZA', 'C8510', 'C8511', 'C8512', 'C8513',
    'C8514', 'C8515', 'C8516', 'C8517', 'C8518', 'C8519', 'C851A', 'C8520', 'C8521', 'C8522', 'C8523', 'C8524',
    'C8525', 'C8526', 'C8527', 'C8528', 'C8529', 'C852A', 'C8580', 'C8581', 'C8582', 'C8583', 'C8584', 'C8585',
    'C8586', 'C8587', 'C8588', 'C8589', 'C858A', 'C8590', 'C8591', 'C8592', 'C8593', 'C8594', 'C8595', 'C8596',
    'C8597', 'C8598', 'C8599', 'C859A', 'C860', 'C8600', 'C8601', 'C861', 'C8610', 'C8611', 'C862', 'C8620',
    'C8621', 'C863', 'C8630', 'C8631', 'C864', 'C8640', 'C8641', 'C865', 'C8650', 'C8651', 'C866', 'C8660',
    'C8661', 'C882', 'C8820', 'C8821', 'C883', 'C8830', 'C8831', 'C884', 'C8840', 'C8841', 'C888', 'C8880',
    'C8881', 'C889', 'C8890', 'C8891', 'C9000', 'C9001', 'C9002', 'C9010', 'C9011', 'C9012', 'C9020', 'C9021',
    'C9022', 'C9030', 'C9031', 'C9032', 'C9100', 'C9101', 'C9102', 'C9110', 'C9111', 'C9112', 'C9130', 'C9131',
    'C9132', 'C9140', 'C9141', 'C9142', 'C9150', 'C9151', 'C9152', 'C9160', 'C9161', 'C9162', 'C9190', 'C9191',
    'C9192', 'C91A0', 'C91A1', 'C91A2', 'C91Z0', 'C91Z1', 'C91Z2', 'C9200', 'C9201', 'C9202', 'C9210', 'C9211',
    'C9212', 'C9220', 'C9221', 'C9222', 'C9230', 'C9231', 'C9232', 'C9240', 'C9241', 'C9242', 'C9250', 'C9251',
    'C9252', 'C9260', 'C9261', 'C9262', 'C9290', 'C9291', 'C9292', 'C92A0', 'C92A1', 'C92A2', 'C92Z0', 'C92Z1',
    'C92Z2', 'C9300', 'C9301', 'C9302', 'C9310', 'C9311', 'C9312', 'C9330', 'C9331', 'C9332', 'C9390', 'C9391',
    'C9392', 'C93Z0', 'C93Z1', 'C93Z2', 'C9400', 'C9401', 'C9402', 'C9420', 'C9421', 'C9422', 'C9430', 'C9431',
    'C9432', 'C9480', 'C9481', 'C9482', 'C9500', 'C9501', 'C9502', 'C9510', 'C9511', 'C9512', 'C9590', 'C9591',
    'C9592', 'C960', 'C962', 'C9620', 'C9621', 'C9622', 'C9629', 'C964', 'C969', 'C96A', 'C96Z', 'D45', 'J910',
    'R180'
  }

// codes: icd-10-pcs
define "Chemotherapy Procedures":
  {
    '3E00X05', '3E00X0M', '3E01305', '3E0130M', '3E02305', '3E0230M', '3E03002', '3E03003', '3E03005',
    '3E0300M', '3E0300P', '3E03302', '3E03303', '3E03305', '3E0330M', '3E0330P', '3E04002', '3E04003',
    '3E04005', '3E0400M', '3E0400P', '3E04302', '3E04303', '3E04305', '3E0430M', '3E0430P', '3E05002',
    '3E05003', '3E0500M', '3E0500P', '3E05302', '3E05303', '3E05305', '3E0530M', '3E0530P', '3E06002',
    '3E06003', '3E06005', '3E0600M', '3E0600P', '3E06302', '3E06303', '3E06305', '3E0630M', '3E0630P',
    '3E09305', '3E0930M', '3E09705', '3E0970M', '3E09X05', '3E09X0M', '3E0A305', '3E0A30M', '3E0B305',
    '3E0B30M', '3E0B705', '3E0B70M', '3E0BX05', '3E0BX0M', '3E0C305', '3E0C30M', '3E0C705', '3E0C70M',
    '3E0CX05', '3E0CX0M', '3E0D305', '3E0D30M', '3E0D705', '3E0D70M', '3E0DX05', '3E0DX0M', '3E0E305',
    '3E0E30M', '3E0E705', '3E0E70M', '3E0E805', '3E0E80M', '3E0F305', '3E0F30M', '3E0F705', '3E0F70M',
    '3E0F805', '3E0F80M', '3E0G305', '3E0G30M', '3E0G705', '3E0G70M', '3E0G805', '3E0G80M', '3E0H305',
    '3E0H30M', '3E0H705', '3E0H70M', '3E0H805', '3E0H80M', '3E0J305', '3E0J30M', '3E0J705', '3E0J70M',
    '3E0J805', '3E0J80M', '3E0K305', '3E0K30M', '3E0K705', '3E0K70M', '3E0K805', '3E0K80M', '3E0L305',
    '3E0L30M', '3E0L705', '3E0L70M', '3E0M305', '3E0M30M', '3E0M30Y', '3E0M705', '3E0M70M', '3E0N305',
    '3E0N30M', '3E0N705', '3E0N70M', '3E0N805', '3E0N80M', '3E0P305', '3E0P30M', '3E0P705', '3E0P70M',
    '3E0P805', '3E0P80M', '3E0Q005', '3E0Q00M', '3E0Q305', '3E0Q30M', '3E0Q705', '3E0Q70M', '3E0R302',
    '3E0R303', '3E0R305', '3E0R30M', '3E0S302', '3E0S303', '3E0S305', '3E0S30M', '3E0U305', '3E0U30M',
    '3E0V305', '3E0V30M', '3E0W305', '3E0W30M', '3E0Y305', '3E0Y30M', '3E0Y705', '3E0Y70M', 'XW01318',
    'XW01329', 'XW01348', 'XW013L9', 'XW013S9', 'XW03336', 'XW0333A', 'XW03358', 'XW0335A', 'XW03368',
    'XW03378', 'XW03387', 'XW033B3', 'XW033B7', 'XW033D6', 'XW033P9', 'XW033Q5', 'XW033S5', 'XW04336',
    'XW04358', 'XW04368', 'XW04378', 'XW04387', 'XW043A7', 'XW043B3', 'XW043B7', 'XW043C7', 'XW043CA',
    'XW043D6', 'XW043G7', 'XW043H7', 'XW043J7', 'XW043K7', 'XW043L7', 'XW043M7', 'XW043N7', 'XW043NA',
    'XW043P9', 'XW043Q5', 'XW043S5', 'XW053T9', 'XW0DXJ5', 'XW0DXJ9', 'XW0DXL5', 'XW0DXR5', 'XW0DXV5'
  }
