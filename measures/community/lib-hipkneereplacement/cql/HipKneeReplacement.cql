library HipKneeReplacement version '0.1.0'

// Elective first-time total hip and knee replacement in a hospital, and the complications that follow it, as the
// two CMS complication measures define them (hospitals and MIPS). MedicareClaims reads the claims.
using FHIR version '4.0.1'

include FHIRHelpers version '4.4.000' called FHIRHelpers
include MedicareClaims version '0.1.0' called Claims
include PlannedReadmission version '0.1.0' called Readmission

codesystem "DiagnosisType": 'http://terminology.hl7.org/CodeSystem/ex-diagnosistype'
codesystem "C4BBClaimDiagnosisType": 'http://hl7.org/fhir/us/carin-bb/CodeSystem/C4BBClaimDiagnosisType'
codesystem "PresentOnAdmission": 'https://www.cms.gov/Medicare/Medicare-Fee-for-Service-Payment/HospitalAcqCond/Coding'

code "Principal diagnosis": 'principal' from "DiagnosisType"
code "Admitting diagnosis": 'admitting' from "DiagnosisType"
code "Patient reason for visit": 'patientreasonforvisit' from "C4BBClaimDiagnosisType"
code "Not present on admission": 'N' from "PresentOnAdmission"

context Patient

// ---- Stays in an acute care hospital ----

// One claim for each stay. When a hospital bills one stay in parts, the claims share an admission date, and the one
// with the latest discharge date stands for the stay. A claim that admits and discharges the patient on one day is a
// stay of its own, so a longer claim from the same day is a new admission. Claims."Acute Care Stays" would join the two.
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

define function "Is Complete One-Day Stay"(claim FHIR.ExplanationOfBenefit):
  Claims."Admission Date"(claim) = Claims."Discharge Date"(claim)
    and not "Is Still A Patient"(claim)

// Discharge status 30: the claim is only the first part of a stay.
define function "Is Still A Patient"(claim FHIR.ExplanationOfBenefit):
  '30' in Claims."Discharge Status Codes"(claim)

// The next stay began on the day this one ended or later. After a stay of one day, both can have the same admission
// date, and then the longer one came second.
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

define function "Is Transferred In"(stay FHIR.ExplanationOfBenefit):
  exists ("Hospital Stays" Previous where Claims."Is Transfer Between"(Previous, stay))

// The first day on the claim, which includes outpatient care in the same hospital in the three days before the
// admission. CMS counts the follow-up from it, and to it.
define function "Start Of Stay"(stay FHIR.ExplanationOfBenefit):
  Min({ Claims."Admission Date"(stay), Claims."Statement From Date"(stay) })

// ---- Elective first-time total hip or knee replacement ----

// One claim for each admission, the first one when it was billed in two.
define "Elective Replacement Stays":
  "Hospital Stays" Stay
    where ("Had Hip Replacement"(Stay) or "Had Knee Replacement"(Stay))
      and not "Is Continuation"(Stay)
      and not "Is Still A Patient"("Last Claim Of Admission"(Stay))
      and CalculateAgeInYearsAt(Patient.birthDate.value, Claims."Admission Date"(Stay)) >= 65
      and "Is Elective And Primary"(Stay)

define function "Had Hip Replacement"(stay FHIR.ExplanationOfBenefit):
  exists (Claims."Procedure Codes"(stay) intersect "Total Hip Replacements")

define function "Had Knee Replacement"(stay FHIR.ExplanationOfBenefit):
  exists (Claims."Procedure Codes"(stay) intersect "Total Knee Replacements")

define function "Is Elective And Primary"(stay FHIR.ExplanationOfBenefit):
  not "Had Fracture"(stay)
    and not "Had Partial Replacement Or Revision"(stay)
    and not exists (Claims."Principal Diagnosis Codes"(stay) intersect "Mechanical Complications Before The Operation")
    and not exists (Claims."Principal Diagnosis Codes"(stay) intersect "Malignant Neoplasms")

define function "Had Partial Replacement Or Revision"(stay FHIR.ExplanationOfBenefit):
  exists (Claims."Procedure Codes"(stay) intersect "Partial Replacements")
    or exists (Claims."Procedure Codes"(stay) intersect "Revisions, Resurfacings And Removals")

// A fracture around an implant counts as a secondary diagnosis only when it was present on admission, because it can
// also happen during the operation, and then it is a complication. The other fractures count in any position.
define function "Had Fracture"(stay FHIR.ExplanationOfBenefit):
  exists (
    ("Discharge Diagnosis Codes"(stay)) Entry
      where Readmission."Is Listed"(Entry, "Fractures")
        or Entry in "Fractures Around An Implant, Always Counted"
  )
    or exists (Claims."Principal Diagnosis Codes"(stay) intersect "Fractures Around An Implant")
    or exists (Claims."Secondary Diagnosis Codes Present On Admission"(stay) intersect "Fractures Around An Implant")

// Counts entries and not distinct codes, so a code written twice counts twice.
define function "Replacement Count"(stay FHIR.ExplanationOfBenefit):
  Count(
    stay.procedure Performed
      where exists (
        ((Performed.procedure as FHIR.CodeableConcept).coding) Coding
          where Coding.system.value = 'http://www.cms.gov/Medicare/Coding/ICD10'
            and ( Claims."Without Point"(Coding.code.value) in "Total Hip Replacements"
              or Claims."Without Point"(Coding.code.value) in "Total Knee Replacements" )
      )
  )

// ---- One admission billed in two claims ----

// The same hospital billed a second claim from the day the first one ended, with the same principal diagnosis and a
// replacement of the same kind of joint.
define function "Continues"(next FHIR.ExplanationOfBenefit, stay FHIR.ExplanationOfBenefit):
  next.id != stay.id
    and Claims."Same Facility"(next, stay)
    and "Is Later Stay"(next, stay)
    and Claims."Admission Date"(next) = Claims."Discharge Date"(stay)
    and exists (Claims."Principal Diagnosis Codes"(stay) intersect Claims."Principal Diagnosis Codes"(next))
    and ( ("Had Hip Replacement"(stay) and "Had Hip Replacement"(next))
      or ("Had Knee Replacement"(stay) and "Had Knee Replacement"(next)) )

define function "Is Continuation"(stay FHIR.ExplanationOfBenefit):
  exists ("Hospital Stays" Previous where "Continues"(stay, Previous))

define function "Claims Of Admission"(stay FHIR.ExplanationOfBenefit):
  "Hospital Stays In Order" Next
    aggregate Parts starting ({ stay }):
      if "Continues"(Next.stay, Last(Parts)) then flatten { Parts, { Next.stay } } else Parts

define function "Last Claim Of Admission"(stay FHIR.ExplanationOfBenefit):
  Last("Claims Of Admission"(stay))

// ---- Complications ----

// `indexStays` holds every index stay of the patient. A complication that could belong to two of them belongs to
// the later one.
define function "Had Complication"(stay FHIR.ExplanationOfBenefit, indexStays List<FHIR.ExplanationOfBenefit>):
  "Died During Stay"(stay)
    or "Died Within 30 Days"(stay, indexStays)
    or exists (("Claims Of Admission"(stay)) Part where "Had Complication During Stay"(Part))
    or exists (
      ("Counted Later Admissions"(stay, indexStays)) Next
        where "Shows Complication"(Next, difference in days between "Start Of Stay"(stay) and "Start Of Stay"(Next))
    )

define function "Died During Stay"(stay FHIR.ExplanationOfBenefit):
  '20' in Claims."Discharge Status Codes"("Last Claim Of Admission"(stay))
    or Coalesce(
      Claims."Date Of Death" between Claims."Admission Date"(stay) and Claims."Discharge Date"("Last Claim Of Admission"(stay)),
      false
    )

define function "Died Within Days"(stay FHIR.ExplanationOfBenefit, followUpDays Integer):
  Coalesce(
    (difference in days between "Start Of Stay"(stay) and Claims."Date Of Death") between 0 and followUpDays,
    false
  )

define function "Died Within 30 Days"(stay FHIR.ExplanationOfBenefit, indexStays List<FHIR.ExplanationOfBenefit>):
  "Died Within Days"(stay, 30)
    and not exists (
      indexStays Other
        where "Is Later Stay"(Other, "Last Claim Of Admission"(stay))
          and Claims."Admission Date"(Other) on or before Claims."Date Of Death"
    )

// During the stay itself the number of days does not matter. Only a secondary diagnosis marked as not present on
// admission counts.
define function "Had Complication During Stay"(claim FHIR.ExplanationOfBenefit):
  exists ("Diagnosis Codes Not Present On Admission"(claim) intersect "Acute Myocardial Infarction")
    or exists ("Diagnosis Codes Not Present On Admission"(claim) intersect "Pneumonia And Other Respiratory Complications")
    or exists ("Diagnosis Codes Not Present On Admission"(claim) intersect "Sepsis Or Shock")
    or exists ("Diagnosis Codes Not Present On Admission"(claim) intersect "Pulmonary Embolism")
    or exists ("Diagnosis Codes Not Present On Admission"(claim) intersect "Mechanical Complications")
    or ( exists ("Diagnosis Codes Not Present On Admission"(claim) intersect "Surgical Site Bleeding")
      and exists (Claims."Procedure Codes"(claim) intersect "Surgical Site Bleeding Procedures") )
    or ( exists ("Diagnosis Codes Not Present On Admission"(claim) intersect "Joint Or Wound Infection")
      and exists (Claims."Procedure Codes"(claim) intersect "Joint Or Wound Infection Procedures") )

// `elapsedDays` runs from the start of the index stay to the start of this admission.
define function "Shows Complication"(claim FHIR.ExplanationOfBenefit, elapsedDays Integer):
  ( elapsedDays <= 7
      and ( exists ("Diagnosis Codes Present On Admission"(claim) intersect "Acute Myocardial Infarction")
        or exists ("Diagnosis Codes Present On Admission"(claim) intersect "Pneumonia And Other Respiratory Complications")
        or exists ("Discharge Diagnosis Codes"(claim) intersect "Sepsis Or Shock")
        or exists ("Discharge Diagnosis Codes"(claim) intersect "Sepsis Or Shock, Later Admission Only") ) )
    or ( elapsedDays <= 30
      and ( exists ("Discharge Diagnosis Codes"(claim) intersect "Pulmonary Embolism")
        or exists ("Discharge Diagnosis Codes"(claim) intersect "Pulmonary Embolism, Later Admission Only")
        or "Shows Surgical Site Bleeding"(claim) ) )
    or ( elapsedDays <= 90
      and ( exists ("Discharge Diagnosis Codes"(claim) intersect "Mechanical Complications")
        or exists ("Discharge Diagnosis Codes"(claim) intersect "Mechanical Complications, Later Admission Only")
        or "Shows Joint Or Wound Infection"(claim) ) )

// Bleeding and infection need a diagnosis and a procedure from the lists on the same claim.
define function "Shows Surgical Site Bleeding"(claim FHIR.ExplanationOfBenefit):
  exists (Claims."Procedure Codes"(claim) intersect "Surgical Site Bleeding Procedures")
    and ( exists ("Discharge Diagnosis Codes"(claim) intersect "Surgical Site Bleeding")
      or exists ("Discharge Diagnosis Codes"(claim) intersect "Surgical Site Bleeding, Later Admission Only") )

define function "Shows Joint Or Wound Infection"(claim FHIR.ExplanationOfBenefit):
  ( exists (Claims."Procedure Codes"(claim) intersect "Joint Or Wound Infection Procedures")
      or exists (Claims."Procedure Codes"(claim) intersect "Joint Or Wound Infection Procedures, Later Admission Only") )
    and ( exists ("Discharge Diagnosis Codes"(claim) intersect "Joint Or Wound Infection")
      or exists ("Discharge Diagnosis Codes"(claim) intersect "Joint Or Wound Infection, Later Admission Only") )

// ---- Later admissions ----

define function "Later Admissions"(stay FHIR.ExplanationOfBenefit):
  "Hospital Stays" Next
    where "Is Later Stay"(Next, "Last Claim Of Admission"(stay))

// Leaves out a move to rehabilitation or psychiatric care, and everything from the next index stay or from a planned
// second replacement on.
define function "Counted Later Admissions"(stay FHIR.ExplanationOfBenefit, indexStays List<FHIR.ExplanationOfBenefit>):
  ("Later Admissions"(stay)) Next
    where not Readmission."Is Move To Rehabilitation"("Last Claim Of Admission"(stay), Next)
      and not Readmission."Is Move To Psychiatric Care"("Last Claim Of Admission"(stay), Next)
      and not exists (
        indexStays Other
          where "Is Later Stay"(Other, "Last Claim Of Admission"(stay))
            and Claims."Admission Date"(Next) on or after Claims."Admission Date"(Other)
      )
      and not exists (
        ("Later Admissions"(stay)) Second
          where "Is Planned Second Replacement"(Second)
            and difference in days between "Start Of Stay"(stay) and "Start Of Stay"(Second) <= 90
            and Claims."Admission Date"(Next) on or after Claims."Admission Date"(Second)
      )

define function "Is Planned Second Replacement"(claim FHIR.ExplanationOfBenefit):
  ("Had Hip Replacement"(claim) or "Had Knee Replacement"(claim))
    and not "Had Partial Replacement Or Revision"(claim)
    and exists (Claims."Principal Diagnosis Codes"(claim) intersect "Reasons For A Planned Replacement")

// ---- Diagnoses on a claim ----

// Every diagnosis but the principal one. The diagnosis given at admission and the reason for a visit are separate
// entries on a claim, and alone they are not discharge diagnoses.
define function "Secondary Diagnoses"(claim FHIR.ExplanationOfBenefit):
  claim.diagnosis Diagnosis
    where not exists (Diagnosis.type Type where Type ~ "Principal diagnosis")
      and ( not exists Diagnosis.type
        or exists (
          Diagnosis.type Type
            where not (Type ~ "Admitting diagnosis")
              and not (Type ~ "Patient reason for visit")
        ) )

define function "Discharge Diagnosis Codes"(claim FHIR.ExplanationOfBenefit):
  Claims."Principal Diagnosis Codes"(claim) union Claims."ICD-10-CM Codes"("Secondary Diagnoses"(claim))

define function "Diagnosis Codes Not Present On Admission"(claim FHIR.ExplanationOfBenefit):
  Claims."ICD-10-CM Codes"(
    ("Secondary Diagnoses"(claim)) Diagnosis
      where Diagnosis.onAdmission ~ "Not present on admission"
  )

// The principal diagnosis is the reason for the admission, so it needs no indicator.
define function "Diagnosis Codes Present On Admission"(claim FHIR.ExplanationOfBenefit):
  Claims."Principal Diagnosis Codes"(claim) union Claims."Secondary Diagnosis Codes Present On Admission"(claim)

// ---- Code lists for the operation ----
// The 2026 code specifications, tables 1 and 2, written without the decimal point. The hospital file and the MIPS file
// have the same codes.

// codes: icd-10-pcs
define "Total Hip Replacements":
  {
    '0SR9019', '0SR901A', '0SR901Z', '0SR9029', '0SR902A', '0SR902Z', '0SR9039', '0SR903A', '0SR903Z',
    '0SR9049', '0SR904A', '0SR904Z', '0SR9069', '0SR906A', '0SR906Z', '0SR90J9', '0SR90JA', '0SR90JZ',
    '0SRB019', '0SRB01A', '0SRB01Z', '0SRB029', '0SRB02A', '0SRB02Z', '0SRB039', '0SRB03A', '0SRB03Z',
    '0SRB049', '0SRB04A', '0SRB04Z', '0SRB069', '0SRB06A', '0SRB06Z', '0SRB0J9', '0SRB0JA', '0SRB0JZ'
  }

// codes: icd-10-pcs
define "Total Knee Replacements":
  {
    '0SRC069', '0SRC06A', '0SRC06Z', '0SRC0J9', '0SRC0JA', '0SRC0JZ', '0SRD069', '0SRD06A', '0SRD06Z',
    '0SRD0J9', '0SRD0JA', '0SRD0JZ'
  }

// codes: icd-10-pcs
define "Partial Replacements":
  {
    '0QRD0JZ', '0QRD3JZ', '0QRD4JZ', '0QRF0JZ', '0QRF3JZ', '0QRF4JZ', '0SRA009', '0SRA00A', '0SRA00Z',
    '0SRA019', '0SRA01A', '0SRA01Z', '0SRA039', '0SRA03A', '0SRA03Z', '0SRA07Z', '0SRA0J9', '0SRA0JA',
    '0SRA0JZ', '0SRA0KZ', '0SRC0L9', '0SRC0LA', '0SRC0LZ', '0SRC0M9', '0SRC0MA', '0SRC0MZ', '0SRC0N9',
    '0SRC0NA', '0SRC0NZ', '0SRD0L9', '0SRD0LA', '0SRD0LZ', '0SRD0M9', '0SRD0MA', '0SRD0MZ', '0SRD0N9',
    '0SRD0NA', '0SRD0NZ', '0SRE009', '0SRE00A', '0SRE00Z', '0SRE019', '0SRE01A', '0SRE01Z', '0SRE039',
    '0SRE03A', '0SRE03Z', '0SRE07Z', '0SRE0J9', '0SRE0JA', '0SRE0JZ', '0SRE0KZ', '0SRR019', '0SRR01A',
    '0SRR01Z', '0SRR039', '0SRR03A', '0SRR03Z', '0SRR07Z', '0SRR0J9', '0SRR0JA', '0SRR0JZ', '0SRR0KZ',
    '0SRS019', '0SRS01A', '0SRS01Z', '0SRS039', '0SRS03A', '0SRS03Z', '0SRS07Z', '0SRS0J9', '0SRS0JA',
    '0SRS0JZ', '0SRS0KZ', '0SRT07Z', '0SRT0J9', '0SRT0JA', '0SRT0JZ', '0SRT0KZ', '0SRU07Z', '0SRU0J9',
    '0SRU0JA', '0SRU0JZ', '0SRU0KZ', '0SRV07Z', '0SRV0J9', '0SRV0JA', '0SRV0JZ', '0SRV0KZ', '0SRW07Z',
    '0SRW0J9', '0SRW0JA', '0SRW0JZ', '0SRW0KZ', 'XRRG0L8', 'XRRG0M8', 'XRRH0L8', 'XRRH0M8'
  }

// codes: icd-10-pcs
define "Revisions, Resurfacings And Removals":
  {
    '0QP604Z', '0QP605Z', '0QP607Z', '0QP60JZ', '0QP60KZ', '0QP634Z', '0QP635Z', '0QP637Z', '0QP63JZ',
    '0QP63KZ', '0QP644Z', '0QP645Z', '0QP647Z', '0QP64JZ', '0QP64KZ', '0QP704Z', '0QP705Z', '0QP707Z',
    '0QP70JZ', '0QP70KZ', '0QP734Z', '0QP735Z', '0QP737Z', '0QP73JZ', '0QP73KZ', '0QP744Z', '0QP745Z',
    '0QP747Z', '0QP74JZ', '0QP74KZ', '0QP804Z', '0QP805Z', '0QP807Z', '0QP80JZ', '0QP80KZ', '0QP834Z',
    '0QP835Z', '0QP837Z', '0QP83JZ', '0QP83KZ', '0QP844Z', '0QP845Z', '0QP847Z', '0QP84JZ', '0QP84KZ',
    '0QP904Z', '0QP905Z', '0QP907Z', '0QP90JZ', '0QP90KZ', '0QP934Z', '0QP935Z', '0QP937Z', '0QP93JZ',
    '0QP93KZ', '0QP944Z', '0QP945Z', '0QP947Z', '0QP94JZ', '0QP94KZ', '0QPB04Z', '0QPB05Z', '0QPB07Z',
    '0QPB0JZ', '0QPB0KZ', '0QPB34Z', '0QPB35Z', '0QPB37Z', '0QPB3JZ', '0QPB3KZ', '0QPB44Z', '0QPB45Z',
    '0QPB47Z', '0QPB4JZ', '0QPB4KZ', '0QPC04Z', '0QPC05Z', '0QPC07Z', '0QPC0JZ', '0QPC0KZ', '0QPC34Z',
    '0QPC35Z', '0QPC37Z', '0QPC3JZ', '0QPC3KZ', '0QPC44Z', '0QPC45Z', '0QPC47Z', '0QPC4JZ', '0QPC4KZ',
    '0QPD04Z', '0QPD05Z', '0QPD07Z', '0QPD0JZ', '0QPD0KZ', '0QPD34Z', '0QPD35Z', '0QPD37Z', '0QPD3JZ',
    '0QPD3KZ', '0QPD44Z', '0QPD45Z', '0QPD47Z', '0QPD4JZ', '0QPD4KZ', '0QPF04Z', '0QPF05Z', '0QPF07Z',
    '0QPF0JZ', '0QPF0KZ', '0QPF34Z', '0QPF35Z', '0QPF37Z', '0QPF3JZ', '0QPF3KZ', '0QPF44Z', '0QPF45Z',
    '0QPF47Z', '0QPF4JZ', '0QPF4KZ', '0QPG04Z', '0QPG05Z', '0QPG07Z', '0QPG0JZ', '0QPG0KZ', '0QPG34Z',
    '0QPG35Z', '0QPG37Z', '0QPG3JZ', '0QPG3KZ', '0QPG44Z', '0QPG45Z', '0QPG47Z', '0QPG4JZ', '0QPG4KZ',
    '0QPH04Z', '0QPH05Z', '0QPH07Z', '0QPH0JZ', '0QPH0KZ', '0QPH34Z', '0QPH35Z', '0QPH37Z', '0QPH3JZ',
    '0QPH3KZ', '0QPH44Z', '0QPH45Z', '0QPH47Z', '0QPH4JZ', '0QPH4KZ', '0QPJ04Z', '0QPJ05Z', '0QPJ07Z',
    '0QPJ0JZ', '0QPJ0KZ', '0QPJ34Z', '0QPJ35Z', '0QPJ37Z', '0QPJ3JZ', '0QPJ3KZ', '0QPJ44Z', '0QPJ45Z',
    '0QPJ47Z', '0QPJ4JZ', '0QPJ4KZ', '0QPK04Z', '0QPK05Z', '0QPK07Z', '0QPK0JZ', '0QPK0KZ', '0QPK34Z',
    '0QPK35Z', '0QPK37Z', '0QPK3JZ', '0QPK3KZ', '0QPK44Z', '0QPK45Z', '0QPK47Z', '0QPK4JZ', '0QPK4KZ',
    '0QUD0JZ', '0QUD3JZ', '0QUD4JZ', '0QUF0JZ', '0QUF3JZ', '0QUF4JZ', '0RP00JZ', '0RP03JZ', '0RP04JZ',
    '0RP10JZ', '0RP13JZ', '0RP14JZ', '0RP30JZ', '0RP33JZ', '0RP34JZ', '0RP40JZ', '0RP43JZ', '0RP44JZ',
    '0RP50JZ', '0RP53JZ', '0RP54JZ', '0RP60JZ', '0RP63JZ', '0RP64JZ', '0RP90JZ', '0RP93JZ', '0RP94JZ',
    '0RPA0JZ', '0RPA3JZ', '0RPA4JZ', '0RPB0JZ', '0RPB3JZ', '0RPB4JZ', '0SP00JZ', '0SP03JZ', '0SP04JZ',
    '0SP20JZ', '0SP23JZ', '0SP24JZ', '0SP30JZ', '0SP33JZ', '0SP34JZ', '0SP40JZ', '0SP43JZ', '0SP44JZ',
    '0SP50JZ', '0SP53JZ', '0SP54JZ', '0SP60JZ', '0SP63JZ', '0SP64JZ', '0SP70JZ', '0SP73JZ', '0SP74JZ',
    '0SP80JZ', '0SP83JZ', '0SP84JZ', '0SP904Z', '0SP905Z', '0SP908Z', '0SP909Z', '0SP90BZ', '0SP90EZ',
    '0SP90JZ', '0SP934Z', '0SP935Z', '0SP93JZ', '0SP944Z', '0SP945Z', '0SP94JZ', '0SP9X4Z', '0SP9X5Z',
    '0SPA0JZ', '0SPA3JZ', '0SPA4JZ', '0SPB04Z', '0SPB05Z', '0SPB08Z', '0SPB09Z', '0SPB0BZ', '0SPB0EZ',
    '0SPB0JZ', '0SPB34Z', '0SPB35Z', '0SPB3JZ', '0SPB44Z', '0SPB45Z', '0SPB4JZ', '0SPBX4Z', '0SPBX5Z',
    '0SPC04Z', '0SPC05Z', '0SPC08Z', '0SPC09Z', '0SPC0EZ', '0SPC0JC', '0SPC0JZ', '0SPC0LZ', '0SPC0MZ',
    '0SPC0NZ', '0SPC34Z', '0SPC35Z', '0SPC3JC', '0SPC3JZ', '0SPC3LZ', '0SPC3MZ', '0SPC3NZ', '0SPC44Z',
    '0SPC45Z', '0SPC4JC', '0SPC4JZ', '0SPC4LZ', '0SPC4MZ', '0SPC4NZ', '0SPCX4Z', '0SPCX5Z', '0SPD04Z',
    '0SPD05Z', '0SPD08Z', '0SPD09Z', '0SPD0EZ', '0SPD0JC', '0SPD0JZ', '0SPD0LZ', '0SPD0MZ', '0SPD0NZ',
    '0SPD34Z', '0SPD35Z', '0SPD3JC', '0SPD3JZ', '0SPD3LZ', '0SPD3MZ', '0SPD3NZ', '0SPD44Z', '0SPD45Z',
    '0SPD4JC', '0SPD4JZ', '0SPD4LZ', '0SPD4MZ', '0SPD4NZ', '0SPDX4Z', '0SPDX5Z', '0SPE0JZ', '0SPE3JZ',
    '0SPE4JZ', '0SPR0JZ', '0SPR3JZ', '0SPR4JZ', '0SPS0JZ', '0SPS3JZ', '0SPS4JZ', '0SPT0JZ', '0SPT3JZ',
    '0SPT4JZ', '0SPU0JZ', '0SPU3JZ', '0SPU4JZ', '0SPV0JZ', '0SPV3JZ', '0SPV4JZ', '0SPW0JZ', '0SPW3JZ',
    '0SPW4JZ', '0SR90EZ', '0SRB0EZ', '0SRC0EZ', '0SRD0EZ', '0SU909Z', '0SU90BZ', '0SUA09Z', '0SUA0BZ',
    '0SUB09Z', '0SUB0BZ', '0SUC09C', '0SUC0JZ', '0SUC4JZ', '0SUD09C', '0SUD0JZ', '0SUD4JZ', '0SUE09Z',
    '0SUE0BZ', '0SUR09Z', '0SUR0BZ', '0SUS09Z', '0SUS0BZ', '0SUT09Z', '0SUU09Z', '0SUV09Z', '0SUW09Z',
    '0SW90JZ', '0SW93JZ', '0SW94JZ', '0SWA0JZ', '0SWA3JZ', '0SWA4JZ', '0SWB0JZ', '0SWB3JZ', '0SWB4JZ',
    '0SWC0JC', '0SWC0JZ', '0SWC3JC', '0SWC3JZ', '0SWC4JC', '0SWC4JZ', '0SWD0JC', '0SWD0JZ', '0SWD3JC',
    '0SWD3JZ', '0SWD4JC', '0SWD4JZ', '0SWE0JZ', '0SWE3JZ', '0SWE4JZ', '0SWF0JZ', '0SWF3JZ', '0SWF4JZ',
    '0SWG0JZ', '0SWG3JZ', '0SWG4JZ', '0SWH0JZ', '0SWH3JZ', '0SWH4JZ', '0SWJ0JZ', '0SWJ3JZ', '0SWJ4JZ',
    '0SWK0JZ', '0SWK3JZ', '0SWK4JZ', '0SWL0JZ', '0SWL3JZ', '0SWL4JZ', '0SWM0JZ', '0SWM3JZ', '0SWM4JZ',
    '0SWN0JZ', '0SWN3JZ', '0SWN4JZ', '0SWP0JZ', '0SWP3JZ', '0SWP4JZ', '0SWQ0JZ', '0SWQ3JZ', '0SWQ4JZ',
    '0SWR0JZ', '0SWR3JZ', '0SWR4JZ', '0SWS0JZ', '0SWS3JZ', '0SWS4JZ', '0SWT0JZ', '0SWT3JZ', '0SWT4JZ',
    '0SWU0JZ', '0SWU3JZ', '0SWU4JZ', '0SWV0JZ', '0SWV3JZ', '0SWV4JZ', '0SWW0JZ', '0SWW3JZ', '0SWW4JZ'
  }

// As the principal diagnosis: the operation treats a problem with an earlier implant.
// codes: icd-10-cm
define "Mechanical Complications Before The Operation":
  {
    'T84010D', 'T84010S', 'T84011D', 'T84011S', 'T84012D', 'T84012S', 'T84013D', 'T84013S', 'T84020A',
    'T84020D', 'T84020S', 'T84021A', 'T84021D', 'T84021S', 'T84022A', 'T84022D', 'T84022S', 'T84023A',
    'T84023D', 'T84023S', 'T84030A', 'T84030D', 'T84030S', 'T84031A', 'T84031D', 'T84031S', 'T84032A',
    'T84032D', 'T84032S', 'T84033A', 'T84033D', 'T84033S', 'T84038A', 'T84038D', 'T84038S', 'T84039A',
    'T84039D', 'T84039S', 'T84050A', 'T84050D', 'T84050S', 'T84051A', 'T84051D', 'T84051S', 'T84052A',
    'T84052D', 'T84052S', 'T84053A', 'T84053D', 'T84053S', 'T84060A', 'T84060D', 'T84060S', 'T84061A',
    'T84061D', 'T84061S', 'T84062A', 'T84062D', 'T84062S', 'T84063A', 'T84063D', 'T84063S', 'T84068A',
    'T84068D', 'T84068S', 'T84069A', 'T84069D', 'T84069S', 'T84090A', 'T84090D', 'T84090S', 'T84091A',
    'T84091D', 'T84091S', 'T84092A', 'T84092D', 'T84092S', 'T84093A', 'T84093D', 'T84093S', 'T84114A',
    'T84114D', 'T84114S', 'T84115A', 'T84115D', 'T84115S', 'T84116A', 'T84116D', 'T84116S', 'T84117A',
    'T84117D', 'T84117S', 'T84124A', 'T84124D', 'T84124S', 'T84125A', 'T84125D', 'T84125S', 'T84126A',
    'T84126D', 'T84126S', 'T84127A', 'T84127D', 'T84127S', 'T84194A', 'T84194D', 'T84194S', 'T84195A',
    'T84195D', 'T84195S', 'T84196A', 'T84196D', 'T84196S', 'T84197A', 'T84197D', 'T84197S', 'T84218A',
    'T84218D', 'T84218S', 'T84228A', 'T84228D', 'T84228S', 'T84310A', 'T84310D', 'T84310S', 'T84318A',
    'T84318D', 'T84318S', 'T84320A', 'T84320D', 'T84320S', 'T84328A', 'T84328D', 'T84328S', 'T84390A',
    'T84390D', 'T84390S', 'T84398A', 'T84398D', 'T84398S', 'T84410A', 'T84410D', 'T84410S', 'T84418A',
    'T84418D', 'T84418S', 'T84420A', 'T84420D', 'T84420S', 'T84428A', 'T84428D', 'T84428S', 'T84490A',
    'T84490D', 'T84490S', 'T84498A', 'T84498D', 'T84498S', 'T8481XA', 'T8482XA', 'T8483XA', 'T8484XA',
    'T8485XA', 'T8486XA', 'T8489XA', 'T8489XD', 'T8489XS', 'T849XXA', 'T849XXD', 'T849XXS'
  }

// codes: icd-10-cm
define "Malignant Neoplasms":
  {
    'C4020', 'C4021', 'C4022', 'C4080', 'C4081', 'C4082', 'C4090', 'C4091', 'C4092', 'C414', 'C419', 'C763',
    'C7650', 'C7651', 'C7652', 'C7951', 'C7952', 'C800'
  }

// As a secondary diagnosis, only when present on admission.
// codes: icd-10-cm
define "Fractures Around An Implant":
  {
    'M9665', 'M96661', 'M96662', 'M96669', 'M96671', 'M96672', 'M96679', 'M9669', 'M9701XA', 'M9702XA',
    'M9711XA', 'M9712XA', 'M978XXA', 'M979XXA', 'T84010A', 'T84011A', 'T84012A', 'T84013A'
  }

// Later encounters and sequelae, which need no present on admission indicator.
// codes: icd-10-cm
define "Fractures Around An Implant, Always Counted":
  {
    'M9701XD', 'M9701XS', 'M9702XD', 'M9702XS', 'M9711XD', 'M9711XS', 'M9712XD', 'M9712XS', 'M978XXD',
    'M978XXS', 'M979XXD', 'M979XXS'
  }

// 6,654 codes for fractures of the pelvis and legs, written as the shortest beginnings of codes that select exactly
// the codes CMS lists, with a space on both sides of each. PlannedReadmission."Is Listed" reads it. An entry that ends
// in '=' is one code.
define "Fractures":
  ' M8005 M8006 M800B M8085 M8086 M808B M8435 M8436 M8445 M8446 M8455 M8456 M8465 M8466 M847 S323 S324 S325 
 S326 S328 S72 S790 S791 S820 S821 S822 S823 S824 S8281 S8282 S8283 S8286 S8287 S8289 S829 S890 S891 S892 
 S893 '

// ---- Code lists for the complications ----
// Tables 6 and 7 of the hospital file, which are tables 5 and 6 of the MIPS file. A list named "Later Admission Only"
// holds codes for later encounters and sequelae, or procedures, that count on a later admission and not on the index stay.

// codes: icd-10-cm
define "Acute Myocardial Infarction":
  {
    'I2101', 'I2102', 'I2109', 'I2111', 'I2119', 'I2121', 'I2129', 'I213', 'I214', 'I219', 'I21A1', 'I21B'
  }

// codes: icd-10-cm
define "Pneumonia And Other Respiratory Complications":
  {
    'A481', 'J09X1', 'J1000', 'J1001', 'J1008', 'J1100', 'J1108', 'J120', 'J121', 'J122', 'J123', 'J1281',
    'J1289', 'J129', 'J13', 'J14', 'J150', 'J151', 'J1520', 'J15211', 'J15212', 'J1529', 'J153', 'J154',
    'J155', 'J156', 'J1561', 'J1569', 'J157', 'J158', 'J159', 'J160', 'J168', 'J180', 'J181', 'J188',
    'J189', 'J690', 'J9589'
  }

// codes: icd-10-cm
define "Sepsis Or Shock":
  {
    'A021', 'A227', 'A267', 'A327', 'A400', 'A401', 'A403', 'A408', 'A409', 'A4101', 'A4102', 'A411',
    'A412', 'A413', 'A414', 'A4150', 'A4151', 'A4152', 'A4153', 'A4154', 'A4159', 'A4181', 'A4189', 'A419',
    'A427', 'A5486', 'B377', 'R570', 'R571', 'R578', 'R579', 'R6520', 'R6521', 'R7881', 'T8110XA',
    'T8111XA', 'T8112XA', 'T8119XA', 'T8144XA'
  }

// codes: icd-10-cm
define "Sepsis Or Shock, Later Admission Only":
  {
    'T8110XD', 'T8110XS', 'T8111XD', 'T8111XS', 'T8112XD', 'T8112XS', 'T8119XD', 'T8119XS', 'T8144XD',
    'T8144XS'
  }

// codes: icd-10-cm
define "Pulmonary Embolism":
  {
    'I2601', 'I2602', 'I2603', 'I2604', 'I2609', 'I2690', 'I2692', 'I2693', 'I2694', 'I2695', 'I2696',
    'I2699', 'T81718A', 'T81719A', 'T8172XA', 'T82817A', 'T82818A', 'T8481XA'
  }

// codes: icd-10-cm
define "Pulmonary Embolism, Later Admission Only":
  {
    'T81718D', 'T81718S', 'T81719D', 'T81719S', 'T8172XD', 'T8172XS', 'T82817D', 'T82817S', 'T82818D',
    'T82818S', 'T8481XD', 'T8481XS'
  }

// codes: icd-10-cm
define "Surgical Site Bleeding":
  {
    'D7802', 'D7822', 'E3602', 'G9732', 'G9752', 'I9742', 'I9752', 'I97620', 'J9562', 'J95831', 'K9162',
    'K91841', 'L7602', 'L7622', 'M2500', 'M25051', 'M25052', 'M25059', 'M25061', 'M25062', 'M25069',
    'M96810', 'M96811', 'M96830', 'M96831', 'N9962', 'N99821', 'T8483XA', 'T888XXA'
  }

// codes: icd-10-cm
define "Surgical Site Bleeding, Later Admission Only":
  {
    'T8483XD', 'T8483XS', 'T888XXD', 'T888XXS'
  }

// codes: icd-10-pcs
define "Surgical Site Bleeding Procedures":
  {
    '0H99X0Z', '0H99XZZ', '0H9HX0Z', '0H9HXZZ', '0H9JX0Z', '0H9JXZZ', '0H9KX0Z', '0H9KXZZ', '0H9LX0Z',
    '0H9LXZZ', '0J9900Z', '0J990ZZ', '0J9930Z', '0J993ZZ', '0J9B00Z', '0J9B0ZZ', '0J9B30Z', '0J9B3ZZ',
    '0J9C00Z', '0J9C0ZZ', '0J9C30Z', '0J9C3ZZ', '0J9L00Z', '0J9L0ZZ', '0J9L30Z', '0J9L3ZZ', '0J9M00Z',
    '0J9M0ZZ', '0J9M30Z', '0J9M3ZZ', '0J9N00Z', '0J9N0ZZ', '0J9N30Z', '0J9N3ZZ', '0J9P00Z', '0J9P0ZZ',
    '0J9P30Z', '0J9P3ZZ', '0S9C00Z', '0S9C0ZZ', '0S9C30Z', '0S9C3ZZ', '0S9C40Z', '0S9C4ZZ', '0S9D00Z',
    '0S9D0ZZ', '0S9D30Z', '0S9D3ZZ', '0S9D40Z', '0S9D4ZZ', '0W3J0ZZ', '0W3J3ZZ', '0W3J4ZZ', '0W3M0ZZ',
    '0W3M3ZZ', '0W3M4ZZ', '0W3N0ZZ', '0W3N3ZZ', '0W3N4ZZ', '0W3P0ZZ', '0W3P3ZZ', '0W3P4ZZ', '0W3P7ZZ',
    '0W3P8ZZ', '0W3R0ZZ', '0W3R3ZZ', '0W3R4ZZ', '0W3R7ZZ', '0W3R8ZZ', '0W9H00Z', '0W9H0ZZ', '0W9H30Z',
    '0W9H3ZZ', '0W9H40Z', '0W9H4ZZ', '0W9J70Z', '0W9J7ZX', '0W9J7ZZ', '0W9J80Z', '0W9J8ZX', '0W9J8ZZ',
    '0W9M00Z', '0W9M0ZZ', '0W9M30Z', '0W9M3ZZ', '0W9M40Z', '0W9M4ZZ', '0W9N00Z', '0W9N0ZZ', '0W9N30Z',
    '0W9N3ZZ', '0W9N40Z', '0W9N4ZZ', '0Y300ZZ', '0Y303ZZ', '0Y304ZZ', '0Y310ZZ', '0Y313ZZ', '0Y314ZZ',
    '0Y350ZZ', '0Y353ZZ', '0Y354ZZ', '0Y360ZZ', '0Y363ZZ', '0Y364ZZ', '0Y370ZZ', '0Y373ZZ', '0Y374ZZ',
    '0Y380ZZ', '0Y383ZZ', '0Y384ZZ', '0Y390ZZ', '0Y393ZZ', '0Y394ZZ', '0Y3B0ZZ', '0Y3B3ZZ', '0Y3B4ZZ',
    '0Y3C0ZZ', '0Y3C3ZZ', '0Y3C4ZZ', '0Y3D0ZZ', '0Y3D3ZZ', '0Y3D4ZZ', '0Y3F0ZZ', '0Y3F3ZZ', '0Y3F4ZZ',
    '0Y3G0ZZ', '0Y3G3ZZ', '0Y3G4ZZ', '0Y3H0ZZ', '0Y3H3ZZ', '0Y3H4ZZ', '0Y3J0ZZ', '0Y3J3ZZ', '0Y3J4ZZ',
    '0Y9000Z', '0Y900ZZ', '0Y9030Z', '0Y903ZZ', '0Y9040Z', '0Y904ZZ', '0Y9100Z', '0Y910ZZ', '0Y9130Z',
    '0Y913ZZ', '0Y9140Z', '0Y914ZZ', '0Y9500Z', '0Y950ZZ', '0Y9530Z', '0Y953ZZ', '0Y9540Z', '0Y954ZZ',
    '0Y9600Z', '0Y960ZZ', '0Y9630Z', '0Y963ZZ', '0Y9640Z', '0Y964ZZ', '0Y9700Z', '0Y970ZZ', '0Y9730Z',
    '0Y973ZZ', '0Y9740Z', '0Y974ZZ', '0Y9800Z', '0Y980ZZ', '0Y9830Z', '0Y983ZZ', '0Y9840Z', '0Y984ZZ',
    '0Y9900Z', '0Y990ZZ', '0Y9930Z', '0Y993ZZ', '0Y9940Z', '0Y994ZZ', '0Y9B00Z', '0Y9B0ZZ', '0Y9B30Z',
    '0Y9B3ZZ', '0Y9B40Z', '0Y9B4ZZ', '0Y9C00Z', '0Y9C0ZZ', '0Y9C30Z', '0Y9C3ZZ', '0Y9C40Z', '0Y9C4ZZ',
    '0Y9D00Z', '0Y9D0ZZ', '0Y9D30Z', '0Y9D3ZZ', '0Y9D40Z', '0Y9D4ZZ', '0Y9F00Z', '0Y9F0ZZ', '0Y9F30Z',
    '0Y9F3ZZ', '0Y9F40Z', '0Y9F4ZZ', '0Y9G00Z', '0Y9G0ZZ', '0Y9G30Z', '0Y9G3ZZ', '0Y9G40Z', '0Y9G4ZZ',
    '0Y9H00Z', '0Y9H0ZZ', '0Y9H30Z', '0Y9H3ZZ', '0Y9H40Z', '0Y9H4ZZ', '0Y9J00Z', '0Y9J0ZZ', '0Y9J30Z',
    '0Y9J3ZZ', '0Y9J40Z', '0Y9J4ZZ'
  }

// codes: icd-10-cm
define "Mechanical Complications":
  {
    'M9665', 'M96661', 'M96662', 'M96669', 'M96671', 'M96672', 'M96679', 'M9669', 'M9701XA', 'M9702XA',
    'M9711XA', 'M9712XA', 'M978XXA', 'M979XXA', 'T84010A', 'T84011A', 'T84012A', 'T84013A', 'T84018A',
    'T84019A', 'T84020A', 'T84021A', 'T84022A', 'T84023A', 'T84028A', 'T84029A', 'T84030A', 'T84031A',
    'T84032A', 'T84033A', 'T84038A', 'T84039A', 'T84050A', 'T84051A', 'T84052A', 'T84053A', 'T84058A',
    'T84059A', 'T84060A', 'T84061A', 'T84062A', 'T84063A', 'T84068A', 'T84069A', 'T84090A', 'T84091A',
    'T84092A', 'T84093A', 'T84098A', 'T84099A', 'T84114A', 'T84115A', 'T84116A', 'T84117A', 'T84119A',
    'T84124A', 'T84125A', 'T84126A', 'T84127A', 'T84129A', 'T84194A', 'T84195A', 'T84196A', 'T84197A',
    'T84199A', 'T84318A', 'T84328A', 'T84398A', 'T84418A', 'T84428A', 'T84498A', 'T8489XA', 'T849XXA'
  }

// codes: icd-10-cm
define "Mechanical Complications, Later Admission Only":
  {
    'M9701XD', 'M9701XS', 'M9702XD', 'M9702XS', 'M9711XD', 'M9711XS', 'M9712XD', 'M9712XS', 'M978XXD',
    'M978XXS', 'M979XXD', 'M979XXS', 'T84010D', 'T84010S', 'T84011D', 'T84011S', 'T84012D', 'T84012S',
    'T84013D', 'T84013S', 'T84018D', 'T84018S', 'T84019D', 'T84019S', 'T84020D', 'T84020S', 'T84021D',
    'T84021S', 'T84022D', 'T84022S', 'T84023D', 'T84023S', 'T84028D', 'T84028S', 'T84029D', 'T84029S',
    'T84030D', 'T84030S', 'T84031D', 'T84031S', 'T84032D', 'T84032S', 'T84033D', 'T84033S', 'T84038D',
    'T84038S', 'T84039D', 'T84039S', 'T84050D', 'T84050S', 'T84051D', 'T84051S', 'T84052D', 'T84052S',
    'T84053D', 'T84053S', 'T84058D', 'T84058S', 'T84059D', 'T84059S', 'T84060D', 'T84060S', 'T84061D',
    'T84061S', 'T84062D', 'T84062S', 'T84063D', 'T84063S', 'T84068D', 'T84068S', 'T84069D', 'T84069S',
    'T84090D', 'T84090S', 'T84091D', 'T84091S', 'T84092D', 'T84092S', 'T84093D', 'T84093S', 'T84098D',
    'T84098S', 'T84099D', 'T84099S', 'T84114D', 'T84114S', 'T84115D', 'T84115S', 'T84116D', 'T84116S',
    'T84117D', 'T84117S', 'T84119D', 'T84119S', 'T84124D', 'T84124S', 'T84125D', 'T84125S', 'T84126D',
    'T84126S', 'T84127D', 'T84127S', 'T84129D', 'T84129S', 'T84194D', 'T84194S', 'T84195D', 'T84195S',
    'T84196D', 'T84196S', 'T84197D', 'T84197S', 'T84199D', 'T84199S', 'T84318D', 'T84318S', 'T84328D',
    'T84328S', 'T84398D', 'T84398S', 'T84418D', 'T84418S', 'T84428D', 'T84428S', 'T84498D', 'T84498S',
    'T8489XD', 'T8489XS', 'T849XXD', 'T849XXS'
  }

// codes: icd-10-cm
define "Joint Or Wound Infection":
  {
    'K6811', 'K6819', 'T8130XA', 'T8131XA', 'T81328A', 'T81329A', 'T8132XA', 'T8133XA', 'T8140XA',
    'T8141XA', 'T8142XA', 'T8143XA', 'T8183XA', 'T8189XA', 'T819XXA', 'T8450XA', 'T8451XA', 'T8452XA',
    'T8453XA', 'T8454XA', 'T8459XA', 'T8460XA', 'T84620A', 'T84621A', 'T84622A', 'T84623A', 'T84624A',
    'T84625A', 'T84629A', 'T847XXA'
  }

// codes: icd-10-cm
define "Joint Or Wound Infection, Later Admission Only":
  {
    'T8130XD', 'T8130XS', 'T8131XD', 'T8131XS', 'T81328D', 'T81328S', 'T81329D', 'T81329S', 'T8132XD',
    'T8132XS', 'T8133XD', 'T8133XS', 'T8140XD', 'T8140XS', 'T8141XD', 'T8141XS', 'T8142XD', 'T8142XS',
    'T8143XD', 'T8143XS', 'T8183XD', 'T8183XS', 'T8189XD', 'T8189XS', 'T819XXD', 'T819XXS', 'T8450XD',
    'T8450XS', 'T8451XD', 'T8451XS', 'T8452XD', 'T8452XS', 'T8453XD', 'T8453XS', 'T8454XD', 'T8454XS',
    'T8459XD', 'T8459XS', 'T8460XD', 'T8460XS', 'T84620D', 'T84620S', 'T84621D', 'T84621S', 'T84622D',
    'T84622S', 'T84623D', 'T84623S', 'T84624D', 'T84624S', 'T84625D', 'T84625S', 'T84629D', 'T84629S'
  }

// codes: icd-10-pcs
define "Joint Or Wound Infection Procedures":
  {
    '0H99X0Z', '0H99XZZ', '0H9HX0Z', '0H9HXZZ', '0H9JX0Z', '0H9JXZZ', '0H9KX0Z', '0H9KXZZ', '0H9LX0Z',
    '0H9LXZZ', '0HB8XZZ', '0HB9XZZ', '0HBAXZZ', '0HBHXZZ', '0HBJXZZ', '0HBKXZZ', '0HBLXZZ', '0HD8XZZ',
    '0HD9XZZ', '0HDAXZZ', '0HDHXZZ', '0HDJXZZ', '0HDKXZZ', '0HDLXZZ', '0J9900Z', '0J990ZZ', '0J9930Z',
    '0J993ZZ', '0J9B00Z', '0J9B0ZZ', '0J9B30Z', '0J9B3ZZ', '0J9C00Z', '0J9C0ZZ', '0J9C30Z', '0J9C3ZZ',
    '0J9L00Z', '0J9L0ZZ', '0J9L30Z', '0J9L3ZZ', '0J9M00Z', '0J9M0ZZ', '0J9M30Z', '0J9M3ZZ', '0J9N00Z',
    '0J9N0ZZ', '0J9N30Z', '0J9N3ZZ', '0J9P00Z', '0J9P0ZZ', '0J9P30Z', '0J9P3ZZ', '0JB90ZZ', '0JB93ZZ',
    '0JBB0ZZ', '0JBB3ZZ', '0JBC0ZZ', '0JBC3ZZ', '0JBL0ZZ', '0JBL3ZZ', '0JBM0ZZ', '0JBM3ZZ', '0JBN0ZZ',
    '0JBN3ZZ', '0JBP0ZZ', '0JBP3ZZ', '0JD90ZZ', '0JD93ZZ', '0JDB0ZZ', '0JDB3ZZ', '0JDC0ZZ', '0JDC3ZZ',
    '0JDL0ZZ', '0JDL3ZZ', '0JDM0ZZ', '0JDM3ZZ', '0JDN0ZZ', '0JDN3ZZ', '0JDP0ZZ', '0JDP3ZZ', '0QP204Z',
    '0QP205Z', '0QP207Z', '0QP20JZ', '0QP20KZ', '0QP234Z', '0QP235Z', '0QP237Z', '0QP23JZ', '0QP23KZ',
    '0QP244Z', '0QP245Z', '0QP247Z', '0QP24JZ', '0QP24KZ', '0QP2X4Z', '0QP2X5Z', '0QP304Z', '0QP305Z',
    '0QP307Z', '0QP30JZ', '0QP30KZ', '0QP334Z', '0QP335Z', '0QP337Z', '0QP33JZ', '0QP33KZ', '0QP344Z',
    '0QP345Z', '0QP347Z', '0QP34JZ', '0QP34KZ', '0QP3X4Z', '0QP3X5Z', '0QP404Z', '0QP405Z', '0QP407Z',
    '0QP40JZ', '0QP40KZ', '0QP434Z', '0QP435Z', '0QP437Z', '0QP43JZ', '0QP43KZ', '0QP444Z', '0QP445Z',
    '0QP447Z', '0QP44JZ', '0QP44KZ', '0QP4X4Z', '0QP4X5Z', '0QP504Z', '0QP505Z', '0QP507Z', '0QP50JZ',
    '0QP50KZ', '0QP534Z', '0QP535Z', '0QP537Z', '0QP53JZ', '0QP53KZ', '0QP544Z', '0QP545Z', '0QP547Z',
    '0QP54JZ', '0QP54KZ', '0QP5X4Z', '0QP5X5Z', '0QP6X4Z', '0QP6X5Z', '0QP7X4Z', '0QP7X5Z', '0QP8X4Z',
    '0QP8X5Z', '0QP9X4Z', '0QP9X5Z', '0QPBX4Z', '0QPBX5Z', '0QPCX4Z', '0QPCX5Z', '0QPDX4Z', '0QPDX5Z',
    '0QPFX4Z', '0QPFX5Z', '0QPGX4Z', '0QPGX5Z', '0QPHX4Z', '0QPHX5Z', '0QU207Z', '0QU20JZ', '0QU20KZ',
    '0QU237Z', '0QU23JZ', '0QU23KZ', '0QU247Z', '0QU24JZ', '0QU24KZ', '0QU307Z', '0QU30JZ', '0QU30KZ',
    '0QU337Z', '0QU33JZ', '0QU33KZ', '0QU347Z', '0QU34JZ', '0QU34KZ', '0QU607Z', '0QU60JZ', '0QU60KZ',
    '0QU637Z', '0QU63JZ', '0QU63KZ', '0QU647Z', '0QU64JZ', '0QU64KZ', '0QU707Z', '0QU70JZ', '0QU70KZ',
    '0QU737Z', '0QU73JZ', '0QU73KZ', '0QU747Z', '0QU74JZ', '0QU74KZ', '0QU807Z', '0QU80JZ', '0QU80KZ',
    '0QU837Z', '0QU83JZ', '0QU83KZ', '0QU847Z', '0QU84JZ', '0QU84KZ', '0QU907Z', '0QU90JZ', '0QU90KZ',
    '0QU937Z', '0QU93JZ', '0QU93KZ', '0QU947Z', '0QU94JZ', '0QU94KZ', '0QUB07Z', '0QUB0JZ', '0QUB0KZ',
    '0QUB37Z', '0QUB3JZ', '0QUB3KZ', '0QUB47Z', '0QUB4JZ', '0QUB4KZ', '0QUC07Z', '0QUC0JZ', '0QUC0KZ',
    '0QUC37Z', '0QUC3JZ', '0QUC3KZ', '0QUC47Z', '0QUC4JZ', '0QUC4KZ', '0QUD07Z', '0QUD0KZ', '0QUD37Z',
    '0QUD3KZ', '0QUD47Z', '0QUD4KZ', '0QUF07Z', '0QUF0KZ', '0QUF37Z', '0QUF3KZ', '0QUF47Z', '0QUF4KZ',
    '0QUG07Z', '0QUG0JZ', '0QUG0KZ', '0QUG37Z', '0QUG3JZ', '0QUG3KZ', '0QUG47Z', '0QUG4JZ', '0QUG4KZ',
    '0QUH07Z', '0QUH0JZ', '0QUH0KZ', '0QUH37Z', '0QUH3JZ', '0QUH3KZ', '0QUH47Z', '0QUH4JZ', '0QUH4KZ',
    '0QUJ07Z', '0QUJ0JZ', '0QUJ0KZ', '0QUJ37Z', '0QUJ3JZ', '0QUJ3KZ', '0QUJ47Z', '0QUJ4JZ', '0QUJ4KZ',
    '0QUK07Z', '0QUK0JZ', '0QUK0KZ', '0QUK37Z', '0QUK3JZ', '0QUK3KZ', '0QUK47Z', '0QUK4JZ', '0QUK4KZ',
    '0S9C00Z', '0S9C0ZZ', '0S9C30Z', '0S9C3ZZ', '0S9C40Z', '0S9C4ZZ', '0S9D00Z', '0S9D0ZZ', '0S9D30Z',
    '0S9D3ZZ', '0S9D40Z', '0S9D4ZZ', '0SP900Z', '0SP903Z', '0SP907Z', '0SP90KZ', '0SP930Z', '0SP933Z',
    '0SP937Z', '0SP938Z', '0SP93KZ', '0SP940Z', '0SP943Z', '0SP947Z', '0SP948Z', '0SP94KZ', '0SP9X0Z',
    '0SP9X3Z', '0SPB00Z', '0SPB03Z', '0SPB07Z', '0SPB0KZ', '0SPB30Z', '0SPB33Z', '0SPB37Z', '0SPB38Z',
    '0SPB3KZ', '0SPB40Z', '0SPB43Z', '0SPB47Z', '0SPB48Z', '0SPB4KZ', '0SPBX0Z', '0SPBX3Z', '0SPC00Z',
    '0SPC03Z', '0SPC07Z', '0SPC0KZ', '0SPC30Z', '0SPC33Z', '0SPC37Z', '0SPC38Z', '0SPC3KZ', '0SPC40Z',
    '0SPC43Z', '0SPC47Z', '0SPC48Z', '0SPC4KZ', '0SPCX0Z', '0SPCX3Z', '0SPD00Z', '0SPD03Z', '0SPD07Z',
    '0SPD0KZ', '0SPD30Z', '0SPD33Z', '0SPD37Z', '0SPD38Z', '0SPD3KZ', '0SPD40Z', '0SPD43Z', '0SPD47Z',
    '0SPD48Z', '0SPD4KZ', '0SPDX0Z', '0SPDX3Z', '0SU907Z', '0SU90JZ', '0SU90KZ', '0SU937Z', '0SU93JZ',
    '0SU93KZ', '0SU947Z', '0SU94JZ', '0SU94KZ', '0SUB07Z', '0SUB0JZ', '0SUB0KZ', '0SUB37Z', '0SUB3JZ',
    '0SUB3KZ', '0SUB47Z', '0SUB4JZ', '0SUB4KZ', '0SUC07Z', '0SUC09Z', '0SUC0KZ', '0SUC37Z', '0SUC3JZ',
    '0SUC3KZ', '0SUC47Z', '0SUC4KZ', '0SUD07Z', '0SUD09Z', '0SUD0KZ', '0SUD37Z', '0SUD3JZ', '0SUD3KZ',
    '0SUD47Z', '0SUD4KZ', '0SW900Z', '0SW903Z', '0SW904Z', '0SW905Z', '0SW907Z', '0SW908Z', '0SW909Z',
    '0SW90BZ', '0SW90KZ', '0SW930Z', '0SW933Z', '0SW934Z', '0SW935Z', '0SW937Z', '0SW938Z', '0SW93KZ',
    '0SW940Z', '0SW943Z', '0SW944Z', '0SW945Z', '0SW947Z', '0SW948Z', '0SW94KZ', '0SW9X0Z', '0SW9X3Z',
    '0SW9X4Z', '0SW9X5Z', '0SW9X7Z', '0SW9X8Z', '0SW9XJZ', '0SW9XKZ', '0SWAXJZ', '0SWB00Z', '0SWB03Z',
    '0SWB04Z', '0SWB05Z', '0SWB07Z', '0SWB08Z', '0SWB09Z', '0SWB0BZ', '0SWB0KZ', '0SWB30Z', '0SWB33Z',
    '0SWB34Z', '0SWB35Z', '0SWB37Z', '0SWB38Z', '0SWB3KZ', '0SWB40Z', '0SWB43Z', '0SWB44Z', '0SWB45Z',
    '0SWB47Z', '0SWB48Z', '0SWB4KZ', '0SWBX0Z', '0SWBX3Z', '0SWBX4Z', '0SWBX5Z', '0SWBX7Z', '0SWBX8Z',
    '0SWBXJZ', '0SWBXKZ', '0SWC00Z', '0SWC03Z', '0SWC04Z', '0SWC05Z', '0SWC07Z', '0SWC08Z', '0SWC09Z',
    '0SWC0KZ', '0SWC30Z', '0SWC33Z', '0SWC34Z', '0SWC35Z', '0SWC37Z', '0SWC38Z', '0SWC3KZ', '0SWC40Z',
    '0SWC43Z', '0SWC44Z', '0SWC45Z', '0SWC47Z', '0SWC48Z', '0SWC4KZ', '0SWCX0Z', '0SWCX3Z', '0SWCX4Z',
    '0SWCX5Z', '0SWCX7Z', '0SWCX8Z', '0SWCXJC', '0SWCXJZ', '0SWCXKZ', '0SWD00Z', '0SWD03Z', '0SWD04Z',
    '0SWD05Z', '0SWD07Z', '0SWD08Z', '0SWD09Z', '0SWD0KZ', '0SWD30Z', '0SWD33Z', '0SWD34Z', '0SWD35Z',
    '0SWD37Z', '0SWD38Z', '0SWD3KZ', '0SWD40Z', '0SWD43Z', '0SWD44Z', '0SWD45Z', '0SWD47Z', '0SWD48Z',
    '0SWD4KZ', '0SWDX0Z', '0SWDX3Z', '0SWDX4Z', '0SWDX5Z', '0SWDX7Z', '0SWDX8Z', '0SWDXJC', '0SWDXJZ',
    '0SWDXKZ', '0SWEXJZ', '0SWTXJZ', '0SWUXJZ', '0SWVXJZ', '0SWWXJZ', '0W9H00Z', '0W9H0ZZ', '0W9H30Z',
    '0W9H3ZZ', '0W9H40Z', '0W9H4ZZ', '0W9J70Z', '0W9J7ZX', '0W9J7ZZ', '0W9J80Z', '0W9J8ZX', '0W9J8ZZ',
    '0W9M00Z', '0W9M0ZZ', '0W9M30Z', '0W9M3ZZ', '0W9M40Z', '0W9M4ZZ', '0W9N00Z', '0W9N0ZZ', '0W9N30Z',
    '0W9N3ZZ', '0W9N40Z', '0W9N4ZZ', '0Y9000Z', '0Y900ZZ', '0Y9030Z', '0Y903ZZ', '0Y9040Z', '0Y904ZZ',
    '0Y9100Z', '0Y910ZZ', '0Y9130Z', '0Y913ZZ', '0Y9140Z', '0Y914ZZ', '0Y9500Z', '0Y950ZZ', '0Y9530Z',
    '0Y953ZZ', '0Y9540Z', '0Y954ZZ', '0Y9600Z', '0Y960ZZ', '0Y9630Z', '0Y963ZZ', '0Y9640Z', '0Y964ZZ',
    '0Y9700Z', '0Y970ZZ', '0Y9730Z', '0Y973ZZ', '0Y9740Z', '0Y974ZZ', '0Y9800Z', '0Y980ZZ', '0Y9830Z',
    '0Y983ZZ', '0Y9840Z', '0Y984ZZ', '0Y9900Z', '0Y990ZZ', '0Y9930Z', '0Y993ZZ', '0Y9940Z', '0Y994ZZ',
    '0Y9B00Z', '0Y9B0ZZ', '0Y9B30Z', '0Y9B3ZZ', '0Y9B40Z', '0Y9B4ZZ', '0Y9C00Z', '0Y9C0ZZ', '0Y9C30Z',
    '0Y9C3ZZ', '0Y9C40Z', '0Y9C4ZZ', '0Y9D00Z', '0Y9D0ZZ', '0Y9D30Z', '0Y9D3ZZ', '0Y9D40Z', '0Y9D4ZZ',
    '0Y9F00Z', '0Y9F0ZZ', '0Y9F30Z', '0Y9F3ZZ', '0Y9F40Z', '0Y9F4ZZ', '0Y9G00Z', '0Y9G0ZZ', '0Y9G30Z',
    '0Y9G3ZZ', '0Y9G40Z', '0Y9G4ZZ', '0Y9H00Z', '0Y9H0ZZ', '0Y9H30Z', '0Y9H3ZZ', '0Y9H40Z', '0Y9H4ZZ',
    '0Y9J00Z', '0Y9J0ZZ', '0Y9J30Z', '0Y9J3ZZ', '0Y9J40Z', '0Y9J4ZZ', '3E1038Z', '3E10X8Z'
  }

// codes: icd-10-pcs
define "Joint Or Wound Infection Procedures, Later Admission Only":
  {
    '0QP604Z', '0QP605Z', '0QP607Z', '0QP60JZ', '0QP60KZ', '0QP634Z', '0QP635Z', '0QP637Z', '0QP63JZ',
    '0QP63KZ', '0QP644Z', '0QP645Z', '0QP647Z', '0QP64JZ', '0QP64KZ', '0QP704Z', '0QP705Z', '0QP707Z',
    '0QP70JZ', '0QP70KZ', '0QP734Z', '0QP735Z', '0QP737Z', '0QP73JZ', '0QP73KZ', '0QP744Z', '0QP745Z',
    '0QP747Z', '0QP74JZ', '0QP74KZ', '0QP804Z', '0QP805Z', '0QP807Z', '0QP80JZ', '0QP80KZ', '0QP834Z',
    '0QP835Z', '0QP837Z', '0QP83JZ', '0QP83KZ', '0QP844Z', '0QP845Z', '0QP847Z', '0QP84JZ', '0QP84KZ',
    '0QP904Z', '0QP905Z', '0QP907Z', '0QP90JZ', '0QP90KZ', '0QP934Z', '0QP935Z', '0QP937Z', '0QP93JZ',
    '0QP93KZ', '0QP944Z', '0QP945Z', '0QP947Z', '0QP94JZ', '0QP94KZ', '0QPB04Z', '0QPB05Z', '0QPB07Z',
    '0QPB0JZ', '0QPB0KZ', '0QPB34Z', '0QPB35Z', '0QPB37Z', '0QPB3JZ', '0QPB3KZ', '0QPB44Z', '0QPB45Z',
    '0QPB47Z', '0QPB4JZ', '0QPB4KZ', '0QPC04Z', '0QPC05Z', '0QPC07Z', '0QPC0JZ', '0QPC0KZ', '0QPC34Z',
    '0QPC35Z', '0QPC37Z', '0QPC3JZ', '0QPC3KZ', '0QPC44Z', '0QPC45Z', '0QPC47Z', '0QPC4JZ', '0QPC4KZ',
    '0QPD04Z', '0QPD05Z', '0QPD07Z', '0QPD0JZ', '0QPD0KZ', '0QPD34Z', '0QPD35Z', '0QPD37Z', '0QPD3JZ',
    '0QPD3KZ', '0QPD44Z', '0QPD45Z', '0QPD47Z', '0QPD4JZ', '0QPD4KZ', '0QPF04Z', '0QPF05Z', '0QPF07Z',
    '0QPF0JZ', '0QPF0KZ', '0QPF34Z', '0QPF35Z', '0QPF37Z', '0QPF3JZ', '0QPF3KZ', '0QPF44Z', '0QPF45Z',
    '0QPF47Z', '0QPF4JZ', '0QPF4KZ', '0QPG04Z', '0QPG05Z', '0QPG07Z', '0QPG0JZ', '0QPG0KZ', '0QPG34Z',
    '0QPG35Z', '0QPG37Z', '0QPG3JZ', '0QPG3KZ', '0QPG44Z', '0QPG45Z', '0QPG47Z', '0QPG4JZ', '0QPG4KZ',
    '0QPH04Z', '0QPH05Z', '0QPH07Z', '0QPH0JZ', '0QPH0KZ', '0QPH34Z', '0QPH35Z', '0QPH37Z', '0QPH3JZ',
    '0QPH3KZ', '0QPH44Z', '0QPH45Z', '0QPH47Z', '0QPH4JZ', '0QPH4KZ', '0QPJ04Z', '0QPJ05Z', '0QPJ07Z',
    '0QPJ0JZ', '0QPJ0KZ', '0QPJ34Z', '0QPJ35Z', '0QPJ37Z', '0QPJ3JZ', '0QPJ3KZ', '0QPJ44Z', '0QPJ45Z',
    '0QPJ47Z', '0QPJ4JZ', '0QPJ4KZ', '0QPK04Z', '0QPK05Z', '0QPK07Z', '0QPK0JZ', '0QPK0KZ', '0QPK34Z',
    '0QPK35Z', '0QPK37Z', '0QPK3JZ', '0QPK3KZ', '0QPK44Z', '0QPK45Z', '0QPK47Z', '0QPK4JZ', '0QPK4KZ',
    '0QUD0JZ', '0QUD3JZ', '0QUD4JZ', '0QUF0JZ', '0QUF3JZ', '0QUF4JZ', '0SP904Z', '0SP905Z', '0SP908Z',
    '0SP909Z', '0SP90BZ', '0SP90JZ', '0SP934Z', '0SP935Z', '0SP93JZ', '0SP944Z', '0SP945Z', '0SP94JZ',
    '0SP9X4Z', '0SP9X5Z', '0SPA0JZ', '0SPA3JZ', '0SPA4JZ', '0SPB04Z', '0SPB05Z', '0SPB08Z', '0SPB09Z',
    '0SPB0BZ', '0SPB0JZ', '0SPB34Z', '0SPB35Z', '0SPB3JZ', '0SPB44Z', '0SPB45Z', '0SPB4JZ', '0SPBX4Z',
    '0SPBX5Z', '0SPC04Z', '0SPC05Z', '0SPC08Z', '0SPC09Z', '0SPC0JC', '0SPC0JZ', '0SPC34Z', '0SPC35Z',
    '0SPC3JC', '0SPC3JZ', '0SPC44Z', '0SPC45Z', '0SPC4JC', '0SPC4JZ', '0SPCX4Z', '0SPCX5Z', '0SPD04Z',
    '0SPD05Z', '0SPD08Z', '0SPD09Z', '0SPD0JC', '0SPD0JZ', '0SPD34Z', '0SPD35Z', '0SPD3JC', '0SPD3JZ',
    '0SPD44Z', '0SPD45Z', '0SPD4JC', '0SPD4JZ', '0SPDX4Z', '0SPDX5Z', '0SPE0JZ', '0SPE3JZ', '0SPE4JZ',
    '0SPR0JZ', '0SPR3JZ', '0SPR4JZ', '0SPS0JZ', '0SPS3JZ', '0SPS4JZ', '0SPT0JZ', '0SPT3JZ', '0SPT4JZ',
    '0SPU0JZ', '0SPU3JZ', '0SPU4JZ', '0SPV0JZ', '0SPV3JZ', '0SPV4JZ', '0SPW0JZ', '0SPW3JZ', '0SPW4JZ',
    '0SU909Z', '0SU90BZ', '0SUA09Z', '0SUA0BZ', '0SUB09Z', '0SUB0BZ', '0SUC09C', '0SUC0JZ', '0SUC4JZ',
    '0SUD09C', '0SUD0JZ', '0SUD4JZ', '0SUE09Z', '0SUE0BZ', '0SUR09Z', '0SUR0BZ', '0SUS09Z', '0SUS0BZ',
    '0SUT09Z', '0SUU09Z', '0SUV09Z', '0SUW09Z', '0SW90JZ', '0SW93JZ', '0SW94JZ', '0SWA0JZ', '0SWA3JZ',
    '0SWA4JZ', '0SWB0JZ', '0SWB3JZ', '0SWB4JZ', '0SWC0JC', '0SWC0JZ', '0SWC3JC', '0SWC3JZ', '0SWC4JC',
    '0SWC4JZ', '0SWD0JC', '0SWD0JZ', '0SWD3JC', '0SWD3JZ', '0SWD4JC', '0SWD4JZ', '0SWE0JZ', '0SWE3JZ',
    '0SWE4JZ', '0SWR0JZ', '0SWR3JZ', '0SWR4JZ', '0SWS0JZ', '0SWS3JZ', '0SWS4JZ', '0SWT0JZ', '0SWT3JZ',
    '0SWT4JZ', '0SWU0JZ', '0SWU3JZ', '0SWU4JZ', '0SWV0JZ', '0SWV3JZ', '0SWV4JZ', '0SWW0JZ', '0SWW3JZ',
    '0SWW4JZ'
  }

// Principal diagnosis of a stay for a planned second replacement, such as osteoarthritis of the other knee.
// codes: icd-10-cm
define "Reasons For A Planned Replacement":
  {
    'M0500', 'M05051', 'M05052', 'M05059', 'M05061', 'M05062', 'M05069', 'M0509', 'M0510', 'M05151',
    'M05152', 'M05159', 'M05161', 'M05162', 'M05169', 'M0519', 'M0520', 'M05251', 'M05252', 'M05259',
    'M05261', 'M05262', 'M05269', 'M0529', 'M0530', 'M05351', 'M05352', 'M05359', 'M05361', 'M05362',
    'M05369', 'M0539', 'M0540', 'M05451', 'M05452', 'M05459', 'M05461', 'M05462', 'M05469', 'M0549',
    'M0550', 'M05551', 'M05552', 'M05559', 'M05561', 'M05562', 'M05569', 'M0559', 'M0560', 'M05651',
    'M05652', 'M05659', 'M05661', 'M05662', 'M05669', 'M0569', 'M0570', 'M05751', 'M05752', 'M05759',
    'M05761', 'M05762', 'M05769', 'M0579', 'M057A', 'M0580', 'M05851', 'M05852', 'M05859', 'M05861',
    'M05862', 'M05869', 'M0589', 'M058A', 'M059', 'M0600', 'M06051', 'M06052', 'M06059', 'M06061', 'M06062',
    'M06069', 'M0609', 'M060A', 'M061', 'M064', 'M0680', 'M06851', 'M06852', 'M06859', 'M06861', 'M06862',
    'M06869', 'M0689', 'M068A', 'M069', 'M0800', 'M08051', 'M08052', 'M08059', 'M08061', 'M08062', 'M08069',
    'M0809', 'M080A', 'M0820', 'M08251', 'M08252', 'M08259', 'M08261', 'M08262', 'M08269', 'M0829', 'M082A',
    'M083', 'M0840', 'M08451', 'M08452', 'M08459', 'M08461', 'M08462', 'M08469', 'M084A', 'M0880', 'M08851',
    'M08852', 'M08859', 'M08861', 'M08862', 'M08869', 'M0888', 'M0889', 'M0890', 'M08951', 'M08952',
    'M08959', 'M08961', 'M08962', 'M08969', 'M0899', 'M089A', 'M1200', 'M12051', 'M12052', 'M12059',
    'M12061', 'M12062', 'M12069', 'M1208', 'M1209', 'M1230', 'M12351', 'M12352', 'M12359', 'M12361',
    'M12362', 'M12369', 'M1238', 'M1239', 'M1280', 'M12851', 'M12852', 'M12859', 'M12861', 'M12862',
    'M12869', 'M1288', 'M1289', 'M129', 'M130', 'M1380', 'M13851', 'M13852', 'M13859', 'M13861', 'M13862',
    'M13869', 'M1388', 'M1389', 'M150', 'M153', 'M154', 'M158', 'M159', 'M160', 'M1610', 'M1611', 'M1612',
    'M166', 'M167', 'M169', 'M170', 'M1710', 'M1711', 'M1712', 'M174', 'M175', 'M179', 'M1909', 'M1919',
    'M1929', 'M1990', 'M1991', 'M1993', 'M8700', 'M87050', 'M87051', 'M87052', 'M87059', 'M87061', 'M87062',
    'M87063', 'M87064', 'M87065', 'M87066', 'M8708', 'M8709', 'M8730', 'M87350', 'M87351', 'M87352',
    'M87353', 'M87361', 'M87362', 'M87363', 'M87364', 'M87365', 'M87366', 'M8738', 'M8739', 'M8780',
    'M87850', 'M87851', 'M87852', 'M87859', 'M87861', 'M87862', 'M87863', 'M87864', 'M87865', 'M87869',
    'M8788', 'M8789'
  }
