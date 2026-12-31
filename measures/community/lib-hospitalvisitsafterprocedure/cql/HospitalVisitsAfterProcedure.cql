library HospitalVisitsAfterProcedure version '0.1.0'

// Unplanned hospital visits within 7 days of an outpatient procedure, read from Medicare claims, as the
// CMS measures for ambulatory surgical centers and hospital outpatient departments define them.
using FHIR version '4.0.1'

include FHIRHelpers version '4.4.000' called FHIRHelpers
include MedicareClaims version '0.1.0' called Claims
include PlannedReadmission version '0.1.0' called Readmission
include AcuteCareReturnDays version '0.1.0' called Returns

context Patient

// ==== Procedures ====

// `listed` is a text of CPT and HCPCS codes with a space on both sides of each, and `places` the place of
// service codes that count. The surgeon and the facility each send a claim for one procedure, so one
// claim stands for each date.
define function "Procedure Claims"(listed String, places List<String>):
  ("Claims For Procedures"(listed, places)) Claim
    where not exists (
      ("Claims For Procedures"(listed, places)) Other
        where Other.id.value < Claim.id.value
          and "Procedure Date"(Other, listed, places) = "Procedure Date"(Claim, listed, places)
    )

define function "Claims For Procedures"(listed String, places List<String>):
  Claims."Professional Claims" Claim
    where "Procedure Date"(Claim, listed, places) is not null

// The first date on the claim with a listed code in one of the places.
define function "Procedure Date"(claim FHIR.ExplanationOfBenefit, listed String, places List<String>):
  Min(
    ("Listed Lines"(claim, listed)) Line
      where exists ("Place Of Service Codes"(Line) intersect places)
      return Returns."Line Date"(claim, Line)
  )

// Every date on which one of the claims has a listed code, wherever the service was.
define function "Dates Billed"(claims List<FHIR.ExplanationOfBenefit>, listed String):
  distinct flatten (
    claims Claim
      return ("Listed Lines"(Claim, listed)) Line
        return Returns."Line Date"(Claim, Line)
  )

define function "Listed Lines"(claim FHIR.ExplanationOfBenefit, listed String):
  claim.item Line
    where exists (
      Line.productOrService.coding Coding
        where Coding.system.value in {
            'http://www.ama-assn.org/go/cpt',
            'http://www.cms.gov/Medicare/Coding/HCPCSReleaseCodeSets'
          }
          and PositionOf(' ' + Coding.code.value + ' ', listed) >= 0
    )

define function "Place Of Service Codes"(line FHIR.ExplanationOfBenefit.Item):
  ((line.location as FHIR.CodeableConcept).coding) Coding
    where Coding.system.value = 'https://www.cms.gov/Medicare/Coding/place-of-service-codes/Place_of_Service_Code_Set'
    return Coding.code.value

// ---- Procedures in an ambulatory surgical center, place of service 24 ----

// Those of a patient aged 65 or over with 12 months of fee-for-service Medicare before the procedure.
define function "Surgical Center Procedures"(listed String):
  ("Procedure Claims"(listed, { '24' })) Claim
    where "Is Eligible On"("Surgical Center Date"(Claim, listed))

define function "Surgical Center Date"(claim FHIR.ExplanationOfBenefit, listed String):
  "Procedure Date"(claim, listed, { '24' })

// ==== The patient at the time of the procedure ====

define function "Is Eligible On"(onDate Date):
  CalculateAgeInYearsAt(Patient.birthDate.value, onDate) >= 65
    and "Was Fee-For-Service Before"(onDate)

// Part A and Part B for the 12 months that end the day before. A member of a Medicare Advantage plan
// (Part C) keeps Part A and Part B, so a day in Part C is not a fee-for-service day.
define function "Was Fee-For-Service Before"(onDate Date):
  Claims."Covers"(Claims."Fee-For-Service A And B Periods", Claims."Twelve Months Before"(onDate))
    and not Returns."Has Medicare Advantage In"(Interval[onDate - 1 year, onDate])

define function "Was Fee-For-Service After"(onDate Date):
  Claims."Covers"(Claims."Fee-For-Service A And B Periods", "Seven Days From"(onDate))
    and not Returns."Has Medicare Advantage In"("Seven Days From"(onDate))

define function "Died Within Seven Days"(onDate Date):
  Coalesce((difference in days between onDate and Claims."Date Of Death") between 0 and 6, false)

// The day of the procedure is day 0.
define function "Seven Days From"(onDate Date):
  Interval[onDate, Returns."Days Later"(onDate, 7)]

// ==== Hospital visits ====

// Through day 7, or through the day of the next procedure when that comes first. A visit belongs to one
// procedure only, so a day that ends one follow-up is not in the next one.
define function "Follow-Up"(onDate Date, procedureDates List<Date>):
  Interval[
    if "Ends An Earlier Follow-Up"(onDate, procedureDates) then onDate + 1 day else onDate,
    Min(
      { Returns."Days Later"(onDate, 7) }
        union (procedureDates Next where Next after onDate)
    )
  ]

define function "Ends An Earlier Follow-Up"(onDate Date, procedureDates List<Date>):
  exists (procedureDates Earlier where difference in days between Earlier and onDate between 1 and 7)

// `edition` is 'surgery', or 'colonoscopy' for the longer lists that measure uses for planned care.
define function "Had Unplanned Visit"(procedureDate Date, followUp Interval<Date>, edition String):
  exists "Outpatient Visits"(followUp)
    or exists (
      ("Admissions"(followUp)) Admission
        where not "Is Planned"(Admission, procedureDate, edition)
    )

// The claims of every visit, planned or not. A stay that was billed in parts has several.
define function "Claims For Hospital Visits"(window Interval<Date>):
  "Outpatient Visits"(window)
    union flatten (("Admissions"(window)) Stay return Claims."Claims Of Stay"(Stay))

// Emergency visits and observation stays, from any outpatient hospital claim. One claim is one visit, dated
// by its first emergency or observation line, so an emergency visit that led to observation counts once.
define function "Outpatient Visits"(window Interval<Date>):
  Claims."Outpatient Institutional Claims" Claim
    where Min({ "Emergency Date"(Claim), "Observation Date"(Claim) }) in window

// The visit is dated by the first emergency line on the claim.
define function "Emergency Visits"(window Interval<Date>):
  Claims."Outpatient Institutional Claims" Claim
    where "Emergency Date"(Claim) in window

define function "Emergency Date"(claim FHIR.ExplanationOfBenefit):
  Min((Returns."Emergency Visit Periods"(claim)) Visited return start of Visited)

define function "Observation Date"(claim FHIR.ExplanationOfBenefit):
  Min((Returns."Observation Periods"(claim)) Observed return start of Observed)

define function "Admissions"(window Interval<Date>):
  Claims."Acute Care Stays" Stay
    where Claims."Admission Date"(Stay) in window

// ---- Planned admissions ----

// An admission on the day of the procedure or the day after always counts as unplanned.
define function "Is Planned"(admission FHIR.ExplanationOfBenefit, procedureDate Date, edition String):
  difference in days between procedureDate and Claims."Admission Date"(admission) >= 2
    and ( if edition = 'colonoscopy' then "Is Planned After Colonoscopy"(admission)
      else Readmission."Is Planned"(admission, 'standard') )

define function "Is Planned After Colonoscopy"(admission FHIR.ExplanationOfBenefit):
  exists ((Claims."Procedure Codes Of Stay"(admission)) Entry
      where Readmission."Is Listed"(Entry, Readmission."Always Planned Procedures"))
    or exists ((Claims."Principal Diagnosis Codes"(admission)) Entry
      where Readmission."Is Listed"(Entry, Readmission."Always Planned Diagnoses"))
    or ( exists ((Claims."Procedure Codes Of Stay"(admission)) Entry
        where Readmission."Is Listed"(Entry, Readmission."Potentially Planned Procedures")
          or Readmission."Is Listed"(Entry, "Also Potentially Planned After Colonoscopy"))
      and not exists ((Claims."Principal Diagnosis Codes"(admission)) Entry
        where Readmission."Is Acute"(Entry, 'standard')
          or Entry in "Also Acute After Colonoscopy") )

// codes: icd-10-cm
define "Also Acute After Colonoscopy":
  { 'I480', 'I481', 'I482', 'I4891', 'K631' }

// The AHRQ procedure categories 70, 72, 73, 75, 76, 77, 90, 92, 93, 95, 97, 98 and 194, without the codes
// that PlannedReadmission lists already. Each entry is the shortest beginning of codes that selects only
// codes of the two lists, and one that ends in '=' stands for that one code.
define "Also Potentially Planned After Colonoscopy":
  ' 07N 0D1B 0D1H 0D1K 0D1L 0D1M 0D1N 0D2 0D5 0D76 0D77 0D78 0D79 0D7A 0D7B 0D7C 0D7E 0D7F 0D7G 0D7H 0D7K 
 0D7L 0D7M 0D7N 0D7P 0D7Q 0D91 0D92 0D93 0D94 0D95 0D960 0D963 0D964 0D967Z 0D968Z 0D970 0D973 0D974 
 0D977ZX 0D978ZX 0D98 0D99 0D9A 0D9B 0D9C 0D9E 0D9F 0D9G 0D9H 0D9J 0D9K 0D9L 0D9M 0D9N 0D9P 0D9Q 0D9R 
 0D9U0 0D9U3ZX 0D9U4Z 0D9V0 0D9V3ZX 0D9V4ZX 0D9W0 0D9W3ZX 0D9W4ZX 0DB 0DD 0DH0 0DH1 0DH2 0DH3 0DH50 
 0DH53 0DH54 0DH572 0DH573 0DH57D 0DH57U 0DH57Y 0DH582 0DH583 0DH58D 0DH58U 0DH58Y 0DH602 0DH632 0DH63Y 
 0DH642 0DH64Y 0DH67 0DH68 0DH8 0DH9 0DHA 0DHB 0DHD 0DHE 0DHP 0DJ03 0DJ04 0DJ07 0DJ08 0DJ0X 0DJ63 0DJ64 
 0DJ67 0DJ68 0DJ6X 0DJD3 0DJD7 0DJD8 0DJDX 0DJU3 0DJUX 0DJV3 0DJVX 0DJW3 0DJWX 0DL 0DN 0DP 0DS 0DT8 0DT9 
 0DTA 0DTB 0DTC 0DV 0DW 0F2 0F5 0F7 0F9 0FB4 0FB5 0FB6 0FB7 0FB8 0FB9 0FBC 0FBD 0FBF 0FBG 0FC 0FD 0FF48 
 0FF58 0FF68 0FF78 0FF88 0FF98 0FFC8 0FH 0FJ 0FL 0FM 0FN 0FP 0FT 0FV 0FW 0W1G 0W1J 0W2F 0W2G 0W2H 0W2J 
 0W3 0W9F0 0W9F3ZX 0W9F4ZX 0W9G0 0W9G3ZX 0W9G4ZX 0W9H 0W9J0 0W9J3ZX 0W9J4ZX 0W9J7ZX 0W9J8ZX 0WBF 0WBH 
 0WCH 0WCP7 0WCP8 0WFJ0 0WFJ3 0WFJ4 0WFP0 0WFP3 0WFP4 0WFP7 0WFP8 0WHP 0WJF0 0WJF3 0WJFX 0WJG0 0WJG3 
 0WJH0 0WJH3 0WJJ0 0WJJ3 0WJP3 0WJP7 0WJP8 0WPF 0WPG 0WPH 0WPJ 0WPP 0WWF 0WWG 0WWH 0WWJ 0WWP 0Y95 0Y96 
 0YB 0YJ5 0YJ6 0YJA 0YQ 2Y03 2Y43 2Y53 3E0G32 3E0G33 3E0G37 3E0G3B 3E0G3G 3E0G3K 3E0G3N 3E0G3S 3E0G3T 
 3E0G4 3E0G72 3E0G73 3E0G77 3E0G7B 3E0G7G 3E0G7K 3E0G7N 3E0G7S 3E0G7T 3E0G82 3E0G83 3E0G87 3E0G8B 3E0G8G 
 3E0G8K 3E0G8N 3E0G8S 3E0G8T 3E0H32 3E0H33 3E0H37 3E0H3B 3E0H3G 3E0H3K 3E0H3N 3E0H3S 3E0H3T 3E0H4 3E0H72 
 3E0H73 3E0H77 3E0H7B 3E0H7G 3E0H7K 3E0H7N 3E0H7S 3E0H7T 3E0H82 3E0H83 3E0H87 3E0H8B 3E0H8G 3E0H8K 
 3E0H8N 3E0H8S 3E0H8T 3E0J32 3E0J33 3E0J36 3E0J37 3E0J3B 3E0J3G 3E0J3K 3E0J3N 3E0J3S 3E0J3T 3E0J4 3E0J72 
 3E0J73 3E0J76 3E0J77 3E0J7B 3E0J7G 3E0J7K 3E0J7N 3E0J7S 3E0J7T 3E0J82 3E0J83 3E0J86 3E0J87 3E0J8B 
 3E0J8G 3E0J8K 3E0J8N 3E0J8S 3E0J8T 3E0M0 3E0M32 3E0M33 3E0M35 3E0M36 3E0M37 3E0M3B 3E0M3G 3E0M3K 3E0M3N 
 3E0M3S 3E0M3T 3E0M4 3E0M7 3E1G 3E1H 3E1J 3E1M38 3E1M4 4A0B 4A0C 4A1B7 4A1B8 5A1C 8E0VX1D BD4 BF4 XDP XF 
 XW0G XW0H '
