library HipKneeReplacementReadmission30Day version '0.1.0'

// Computed from Medicare claims. MedicareClaims reads the stays and the enrollment, and
// PlannedReadmission holds the CMS Planned Readmission Algorithm.
using FHIR version '4.0.1'

include FHIRHelpers version '4.4.000' called FHIRHelpers
include MedicareClaims version '0.1.0' called Claims
include PlannedReadmission version '0.1.0' called Readmission

parameter "Measurement Period" Interval<DateTime>

context Patient

// ---- Populations. Each one is a list of hospital stays, one claim for each. ----

// When one admission is billed in two claims, the first claim stands for it, and "Last Claim Of
// Admission" gives the claim that ends it.
define "Initial Population":
  "Hip Or Knee Replacement Stays" Stay
    where not "Is Continuation"(Stay)
      and Claims."Discharge Date"("Last Claim Of Admission"(Stay)) in day of "Performance Period"
      and CalculateAgeInYearsAt(Patient.birthDate.value, Claims."Admission Date"(Stay)) >= 65
      and "Is Elective And Primary"(Stay)
      and Claims."Was Discharged Alive"("Last Claim Of Admission"(Stay))
      and not "Is Transferred Out"("Last Claim Of Admission"(Stay))
      and Claims."Was Enrolled Before And During"(Stay)

define "Denominator":
  "Initial Population"

define "Denominator Exclusions":
  "Initial Population" Stay
    where not (Stay in "Index Stays")

define "Numerator":
  "Index Stays" Stay
    where "Had Unplanned Readmission"("Last Claim Of Admission"(Stay))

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

// The patient left one acute care hospital and entered another on the same day or the next.
define function "Is Transferred Out"(stay FHIR.ExplanationOfBenefit):
  exists ("Hospital Stays" Next where Claims."Is Transfer Between"(stay, Next))

define function "Is Transferred In"(stay FHIR.ExplanationOfBenefit):
  exists ("Hospital Stays" Previous where Claims."Is Transfer Between"(Previous, stay))

// ---- Elective primary total hip or knee replacement ----

define "Hip Or Knee Replacement Stays":
  "Hospital Stays" Stay
    where "Had Hip Replacement"(Stay)
      or "Had Knee Replacement"(Stay)

define function "Had Hip Replacement"(stay FHIR.ExplanationOfBenefit):
  exists ("Procedures Of Stay"(stay) intersect "Total Hip Replacements")

define function "Had Knee Replacement"(stay FHIR.ExplanationOfBenefit):
  exists ("Procedures Of Stay"(stay) intersect "Total Knee Replacements")

define function "Is Elective And Primary"(stay FHIR.ExplanationOfBenefit):
  not "Had Fracture"(stay)
    and not exists ("Procedures Of Stay"(stay) intersect "Partial Replacements")
    and not exists ("Procedures Of Stay"(stay) intersect "Revisions, Resurfacings And Removals")
    and not exists (Claims."Principal Diagnosis Codes"(stay) intersect "Mechanical Complications")
    and not exists (Claims."Principal Diagnosis Codes"(stay) intersect "Malignant Neoplasms")

// Any claim of the stay can list the fracture. A fracture around an implant counts as a secondary
// diagnosis only when it was present on admission, because it can also happen during the operation. The
// other fractures count in any position.
define function "Had Fracture"(stay FHIR.ExplanationOfBenefit):
  exists (
    ("Claims Of Stay"(stay)) Claim
      where exists (
        (Claims."Principal Diagnosis Codes"(Claim) union Claims."Secondary Diagnosis Codes"(Claim)) Entry
          where Readmission."Is Listed"(Entry, "Fractures")
            or Entry in "Fractures Around An Implant, Always Counted"
      )
        or exists (Claims."Principal Diagnosis Codes"(Claim) intersect "Fractures Around An Implant")
        or exists (Claims."Secondary Diagnosis Codes Present On Admission"(Claim) intersect "Fractures Around An Implant")
  )

// Counts entries and not distinct codes, so a code written twice on one claim counts twice. A code
// that a later claim of the same stay repeats is not counted again.
define function "Replacement Count"(stay FHIR.ExplanationOfBenefit):
  Sum(
    ("Procedures Of Stay"(stay)) Replacement
      where Replacement in "Total Hip Replacements"
        or Replacement in "Total Knee Replacements"
      return all Max(("Claims Of Stay"(stay)) Claim return all "Entries Of Procedure"(Claim, Replacement))
  )

define function "Entries Of Procedure"(claim FHIR.ExplanationOfBenefit, procedureCode String):
  Count(
    claim.procedure Performed
      where exists (
        ((Performed.procedure as FHIR.CodeableConcept).coding) Coding
          where Coding.system.value = 'http://www.cms.gov/Medicare/Coding/ICD10'
            and Claims."Without Point"(Coding.code.value) = procedureCode
      )
  )

// ---- One admission billed in two claims ----

// The same hospital billed a second claim from the day the first one ended, with the same principal
// diagnosis and a replacement of the same kind of joint.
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

define function "Last Claim Of Admission"(stay FHIR.ExplanationOfBenefit):
  "Hospital Stays In Order" Next
    aggregate Current starting (stay):
      if "Continues"(Next.stay, Current) then Next.stay else Current

// ---- Index stays ----

// A stay cannot be an index stay within 30 days of the discharge from the index stay before it.
// The 30 days run from the last stay that was kept, so a stay that is dropped does not extend them.
define "Index Stays":
  "Stays Without Another Exclusion" Stay
    where exists ("Kept Stays" Kept where Kept.id = Stay.id.value)

define "Kept Stays":
  ( "Stays Without Another Exclusion" Stay
      return all Tuple {
        id: Stay.id.value,
        position: "Stay Order"(Stay),
        entered: Readmission."Day Number"(Claims."Admission Date"(Stay)),
        left: Readmission."Day Number"(Claims."Discharge Date"("Last Claim Of Admission"(Stay)))
      }
      sort by position
  ) Next
    aggregate Kept starting (List<Tuple { id String, position String, entered Integer, left Integer }>{ }):
      if not exists Kept or Next.entered - Max(Kept Each return Each.left) > 30 then Kept union { Next } else Kept

define "Stays Without Another Exclusion":
  "Initial Population" Stay
    where Claims."Was Enrolled Or Died After Discharge"("Last Claim Of Admission"(Stay), 30)
      and not Claims."Left Against Medical Advice"("Last Claim Of Admission"(Stay))
      and not "Is Transferred In"(Stay)
      and "Replacement Count"(Stay) <= 2

// ---- Outcome ----

// `stay` is the claim that ends the admission. Only the first admission after it counts. If that one
// was planned, a later one does not count.
define function "Had Unplanned Readmission"(stay FHIR.ExplanationOfBenefit):
  exists (
    ({ "First Admission Within 30 Days"(stay) }) Next
      where Next is not null
        and not "Is Planned"(Next)
        and not "Repeats The Operation"(Next, stay)
  )

// A claim from the same hospital that starts on the day of discharge and lists the same first
// procedure is billing for the same admission, whatever its diagnosis.
define function "Repeats The Operation"(next FHIR.ExplanationOfBenefit, stay FHIR.ExplanationOfBenefit):
  "Days To Admission"(stay, next) = 0
    and Claims."Same Facility"(stay, next)
    and exists ("First Procedures Of Stay"(stay) intersect "First Procedures Of Stay"(next))

// The first procedure on each claim of the stay.
define function "First Procedures Of Stay"(stay FHIR.ExplanationOfBenefit):
  distinct flatten (
    ("Claims Of Stay"(stay)) Claim
      where exists "First Procedure Codes"(Claim)
      return "First Procedure Codes"(Claim)
  )

define function "First Procedure Codes"(claim FHIR.ExplanationOfBenefit):
  flatten (
    claim.procedure Performed
      where Performed.sequence.value = Min(claim.procedure Each return Each.sequence.value)
      return ((Performed.procedure as FHIR.CodeableConcept).coding) Coding
        where Coding.system.value = 'http://www.cms.gov/Medicare/Coding/ICD10'
        return Claims."Without Point"(Coding.code.value)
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
    or ( exists (("Procedures Of Stay"(admission)) Entry where Readmission."Is Potentially Planned"(Entry, 'hip-or-knee-replacement'))
      and not exists ((Claims."Principal Diagnosis Codes"(admission)) Entry where Readmission."Is Acute"(Entry, 'hip-or-knee-replacement')) )

// ---- Code lists: the 2026 code specifications, tables 1 and 2, written without the decimal point ----

// codes: icd-10-pcs
define "Total Hip Replacements":
  {
    '0SR9019', '0SR901A', '0SR901Z', '0SR9029', '0SR902A', '0SR902Z', '0SR9039', '0SR903A',
    '0SR903Z', '0SR9049', '0SR904A', '0SR904Z', '0SR9069', '0SR906A', '0SR906Z', '0SR90J9',
    '0SR90JA', '0SR90JZ', '0SRB019', '0SRB01A', '0SRB01Z', '0SRB029', '0SRB02A', '0SRB02Z',
    '0SRB039', '0SRB03A', '0SRB03Z', '0SRB049', '0SRB04A', '0SRB04Z', '0SRB069', '0SRB06A',
    '0SRB06Z', '0SRB0J9', '0SRB0JA', '0SRB0JZ'
  }

// codes: icd-10-pcs
define "Total Knee Replacements":
  {
    '0SRC069', '0SRC06A', '0SRC06Z', '0SRC0J9', '0SRC0JA', '0SRC0JZ', '0SRD069', '0SRD06A',
    '0SRD06Z', '0SRD0J9', '0SRD0JA', '0SRD0JZ'
  }

// codes: icd-10-pcs
define "Partial Replacements":
  {
    '0QRD0JZ', '0QRD3JZ', '0QRD4JZ', '0QRF0JZ', '0QRF3JZ', '0QRF4JZ', '0SRA009', '0SRA00A',
    '0SRA00Z', '0SRA019', '0SRA01A', '0SRA01Z', '0SRA039', '0SRA03A', '0SRA03Z', '0SRA07Z',
    '0SRA0J9', '0SRA0JA', '0SRA0JZ', '0SRA0KZ', '0SRC0L9', '0SRC0LA', '0SRC0LZ', '0SRC0M9',
    '0SRC0MA', '0SRC0MZ', '0SRC0N9', '0SRC0NA', '0SRC0NZ', '0SRD0L9', '0SRD0LA', '0SRD0LZ',
    '0SRD0M9', '0SRD0MA', '0SRD0MZ', '0SRD0N9', '0SRD0NA', '0SRD0NZ', '0SRE009', '0SRE00A',
    '0SRE00Z', '0SRE019', '0SRE01A', '0SRE01Z', '0SRE039', '0SRE03A', '0SRE03Z', '0SRE07Z',
    '0SRE0J9', '0SRE0JA', '0SRE0JZ', '0SRE0KZ', '0SRR019', '0SRR01A', '0SRR01Z', '0SRR039',
    '0SRR03A', '0SRR03Z', '0SRR07Z', '0SRR0J9', '0SRR0JA', '0SRR0JZ', '0SRR0KZ', '0SRS019',
    '0SRS01A', '0SRS01Z', '0SRS039', '0SRS03A', '0SRS03Z', '0SRS07Z', '0SRS0J9', '0SRS0JA',
    '0SRS0JZ', '0SRS0KZ', '0SRT07Z', '0SRT0J9', '0SRT0JA', '0SRT0JZ', '0SRT0KZ', '0SRU07Z',
    '0SRU0J9', '0SRU0JA', '0SRU0JZ', '0SRU0KZ', '0SRV07Z', '0SRV0J9', '0SRV0JA', '0SRV0JZ',
    '0SRV0KZ', '0SRW07Z', '0SRW0J9', '0SRW0JA', '0SRW0JZ', '0SRW0KZ', 'XRRG0L8', 'XRRG0M8',
    'XRRH0L8', 'XRRH0M8'
  }

// codes: icd-10-pcs
define "Revisions, Resurfacings And Removals":
  {
    '0QP604Z', '0QP605Z', '0QP607Z', '0QP60JZ', '0QP60KZ', '0QP634Z', '0QP635Z', '0QP637Z',
    '0QP63JZ', '0QP63KZ', '0QP644Z', '0QP645Z', '0QP647Z', '0QP64JZ', '0QP64KZ', '0QP704Z',
    '0QP705Z', '0QP707Z', '0QP70JZ', '0QP70KZ', '0QP734Z', '0QP735Z', '0QP737Z', '0QP73JZ',
    '0QP73KZ', '0QP744Z', '0QP745Z', '0QP747Z', '0QP74JZ', '0QP74KZ', '0QP804Z', '0QP805Z',
    '0QP807Z', '0QP80JZ', '0QP80KZ', '0QP834Z', '0QP835Z', '0QP837Z', '0QP83JZ', '0QP83KZ',
    '0QP844Z', '0QP845Z', '0QP847Z', '0QP84JZ', '0QP84KZ', '0QP904Z', '0QP905Z', '0QP907Z',
    '0QP90JZ', '0QP90KZ', '0QP934Z', '0QP935Z', '0QP937Z', '0QP93JZ', '0QP93KZ', '0QP944Z',
    '0QP945Z', '0QP947Z', '0QP94JZ', '0QP94KZ', '0QPB04Z', '0QPB05Z', '0QPB07Z', '0QPB0JZ',
    '0QPB0KZ', '0QPB34Z', '0QPB35Z', '0QPB37Z', '0QPB3JZ', '0QPB3KZ', '0QPB44Z', '0QPB45Z',
    '0QPB47Z', '0QPB4JZ', '0QPB4KZ', '0QPC04Z', '0QPC05Z', '0QPC07Z', '0QPC0JZ', '0QPC0KZ',
    '0QPC34Z', '0QPC35Z', '0QPC37Z', '0QPC3JZ', '0QPC3KZ', '0QPC44Z', '0QPC45Z', '0QPC47Z',
    '0QPC4JZ', '0QPC4KZ', '0QPD04Z', '0QPD05Z', '0QPD07Z', '0QPD0JZ', '0QPD0KZ', '0QPD34Z',
    '0QPD35Z', '0QPD37Z', '0QPD3JZ', '0QPD3KZ', '0QPD44Z', '0QPD45Z', '0QPD47Z', '0QPD4JZ',
    '0QPD4KZ', '0QPF04Z', '0QPF05Z', '0QPF07Z', '0QPF0JZ', '0QPF0KZ', '0QPF34Z', '0QPF35Z',
    '0QPF37Z', '0QPF3JZ', '0QPF3KZ', '0QPF44Z', '0QPF45Z', '0QPF47Z', '0QPF4JZ', '0QPF4KZ',
    '0QPG04Z', '0QPG05Z', '0QPG07Z', '0QPG0JZ', '0QPG0KZ', '0QPG34Z', '0QPG35Z', '0QPG37Z',
    '0QPG3JZ', '0QPG3KZ', '0QPG44Z', '0QPG45Z', '0QPG47Z', '0QPG4JZ', '0QPG4KZ', '0QPH04Z',
    '0QPH05Z', '0QPH07Z', '0QPH0JZ', '0QPH0KZ', '0QPH34Z', '0QPH35Z', '0QPH37Z', '0QPH3JZ',
    '0QPH3KZ', '0QPH44Z', '0QPH45Z', '0QPH47Z', '0QPH4JZ', '0QPH4KZ', '0QPJ04Z', '0QPJ05Z',
    '0QPJ07Z', '0QPJ0JZ', '0QPJ0KZ', '0QPJ34Z', '0QPJ35Z', '0QPJ37Z', '0QPJ3JZ', '0QPJ3KZ',
    '0QPJ44Z', '0QPJ45Z', '0QPJ47Z', '0QPJ4JZ', '0QPJ4KZ', '0QPK04Z', '0QPK05Z', '0QPK07Z',
    '0QPK0JZ', '0QPK0KZ', '0QPK34Z', '0QPK35Z', '0QPK37Z', '0QPK3JZ', '0QPK3KZ', '0QPK44Z',
    '0QPK45Z', '0QPK47Z', '0QPK4JZ', '0QPK4KZ', '0QUD0JZ', '0QUD3JZ', '0QUD4JZ', '0QUF0JZ',
    '0QUF3JZ', '0QUF4JZ', '0RP00JZ', '0RP03JZ', '0RP04JZ', '0RP10JZ', '0RP13JZ', '0RP14JZ',
    '0RP30JZ', '0RP33JZ', '0RP34JZ', '0RP40JZ', '0RP43JZ', '0RP44JZ', '0RP50JZ', '0RP53JZ',
    '0RP54JZ', '0RP60JZ', '0RP63JZ', '0RP64JZ', '0RP90JZ', '0RP93JZ', '0RP94JZ', '0RPA0JZ',
    '0RPA3JZ', '0RPA4JZ', '0RPB0JZ', '0RPB3JZ', '0RPB4JZ', '0SP00JZ', '0SP03JZ', '0SP04JZ',
    '0SP20JZ', '0SP23JZ', '0SP24JZ', '0SP30JZ', '0SP33JZ', '0SP34JZ', '0SP40JZ', '0SP43JZ',
    '0SP44JZ', '0SP50JZ', '0SP53JZ', '0SP54JZ', '0SP60JZ', '0SP63JZ', '0SP64JZ', '0SP70JZ',
    '0SP73JZ', '0SP74JZ', '0SP80JZ', '0SP83JZ', '0SP84JZ', '0SP904Z', '0SP905Z', '0SP908Z',
    '0SP909Z', '0SP90BZ', '0SP90EZ', '0SP90JZ', '0SP934Z', '0SP935Z', '0SP93JZ', '0SP944Z',
    '0SP945Z', '0SP94JZ', '0SP9X4Z', '0SP9X5Z', '0SPA0JZ', '0SPA3JZ', '0SPA4JZ', '0SPB04Z',
    '0SPB05Z', '0SPB08Z', '0SPB09Z', '0SPB0BZ', '0SPB0EZ', '0SPB0JZ', '0SPB34Z', '0SPB35Z',
    '0SPB3JZ', '0SPB44Z', '0SPB45Z', '0SPB4JZ', '0SPBX4Z', '0SPBX5Z', '0SPC04Z', '0SPC05Z',
    '0SPC08Z', '0SPC09Z', '0SPC0EZ', '0SPC0JC', '0SPC0JZ', '0SPC0LZ', '0SPC0MZ', '0SPC0NZ',
    '0SPC34Z', '0SPC35Z', '0SPC3JC', '0SPC3JZ', '0SPC3LZ', '0SPC3MZ', '0SPC3NZ', '0SPC44Z',
    '0SPC45Z', '0SPC4JC', '0SPC4JZ', '0SPC4LZ', '0SPC4MZ', '0SPC4NZ', '0SPCX4Z', '0SPCX5Z',
    '0SPD04Z', '0SPD05Z', '0SPD08Z', '0SPD09Z', '0SPD0EZ', '0SPD0JC', '0SPD0JZ', '0SPD0LZ',
    '0SPD0MZ', '0SPD0NZ', '0SPD34Z', '0SPD35Z', '0SPD3JC', '0SPD3JZ', '0SPD3LZ', '0SPD3MZ',
    '0SPD3NZ', '0SPD44Z', '0SPD45Z', '0SPD4JC', '0SPD4JZ', '0SPD4LZ', '0SPD4MZ', '0SPD4NZ',
    '0SPDX4Z', '0SPDX5Z', '0SPE0JZ', '0SPE3JZ', '0SPE4JZ', '0SPR0JZ', '0SPR3JZ', '0SPR4JZ',
    '0SPS0JZ', '0SPS3JZ', '0SPS4JZ', '0SPT0JZ', '0SPT3JZ', '0SPT4JZ', '0SPU0JZ', '0SPU3JZ',
    '0SPU4JZ', '0SPV0JZ', '0SPV3JZ', '0SPV4JZ', '0SPW0JZ', '0SPW3JZ', '0SPW4JZ', '0SR90EZ',
    '0SRB0EZ', '0SRC0EZ', '0SRD0EZ', '0SU909Z', '0SU90BZ', '0SUA09Z', '0SUA0BZ', '0SUB09Z',
    '0SUB0BZ', '0SUC09C', '0SUC0JZ', '0SUC4JZ', '0SUD09C', '0SUD0JZ', '0SUD4JZ', '0SUE09Z',
    '0SUE0BZ', '0SUR09Z', '0SUR0BZ', '0SUS09Z', '0SUS0BZ', '0SUT09Z', '0SUU09Z', '0SUV09Z',
    '0SUW09Z', '0SW90JZ', '0SW93JZ', '0SW94JZ', '0SWA0JZ', '0SWA3JZ', '0SWA4JZ', '0SWB0JZ',
    '0SWB3JZ', '0SWB4JZ', '0SWC0JC', '0SWC0JZ', '0SWC3JC', '0SWC3JZ', '0SWC4JC', '0SWC4JZ',
    '0SWD0JC', '0SWD0JZ', '0SWD3JC', '0SWD3JZ', '0SWD4JC', '0SWD4JZ', '0SWE0JZ', '0SWE3JZ',
    '0SWE4JZ', '0SWF0JZ', '0SWF3JZ', '0SWF4JZ', '0SWG0JZ', '0SWG3JZ', '0SWG4JZ', '0SWH0JZ',
    '0SWH3JZ', '0SWH4JZ', '0SWJ0JZ', '0SWJ3JZ', '0SWJ4JZ', '0SWK0JZ', '0SWK3JZ', '0SWK4JZ',
    '0SWL0JZ', '0SWL3JZ', '0SWL4JZ', '0SWM0JZ', '0SWM3JZ', '0SWM4JZ', '0SWN0JZ', '0SWN3JZ',
    '0SWN4JZ', '0SWP0JZ', '0SWP3JZ', '0SWP4JZ', '0SWQ0JZ', '0SWQ3JZ', '0SWQ4JZ', '0SWR0JZ',
    '0SWR3JZ', '0SWR4JZ', '0SWS0JZ', '0SWS3JZ', '0SWS4JZ', '0SWT0JZ', '0SWT3JZ', '0SWT4JZ',
    '0SWU0JZ', '0SWU3JZ', '0SWU4JZ', '0SWV0JZ', '0SWV3JZ', '0SWV4JZ', '0SWW0JZ', '0SWW3JZ',
    '0SWW4JZ'
  }

// codes: icd-10-cm
define "Mechanical Complications":
  {
    'T84010D', 'T84010S', 'T84011D', 'T84011S', 'T84012D', 'T84012S', 'T84013D', 'T84013S',
    'T84020A', 'T84020D', 'T84020S', 'T84021A', 'T84021D', 'T84021S', 'T84022A', 'T84022D',
    'T84022S', 'T84023A', 'T84023D', 'T84023S', 'T84030A', 'T84030D', 'T84030S', 'T84031A',
    'T84031D', 'T84031S', 'T84032A', 'T84032D', 'T84032S', 'T84033A', 'T84033D', 'T84033S',
    'T84038A', 'T84038D', 'T84038S', 'T84039A', 'T84039D', 'T84039S', 'T84050A', 'T84050D',
    'T84050S', 'T84051A', 'T84051D', 'T84051S', 'T84052A', 'T84052D', 'T84052S', 'T84053A',
    'T84053D', 'T84053S', 'T84060A', 'T84060D', 'T84060S', 'T84061A', 'T84061D', 'T84061S',
    'T84062A', 'T84062D', 'T84062S', 'T84063A', 'T84063D', 'T84063S', 'T84068A', 'T84068D',
    'T84068S', 'T84069A', 'T84069D', 'T84069S', 'T84090A', 'T84090D', 'T84090S', 'T84091A',
    'T84091D', 'T84091S', 'T84092A', 'T84092D', 'T84092S', 'T84093A', 'T84093D', 'T84093S',
    'T84114A', 'T84114D', 'T84114S', 'T84115A', 'T84115D', 'T84115S', 'T84116A', 'T84116D',
    'T84116S', 'T84117A', 'T84117D', 'T84117S', 'T84124A', 'T84124D', 'T84124S', 'T84125A',
    'T84125D', 'T84125S', 'T84126A', 'T84126D', 'T84126S', 'T84127A', 'T84127D', 'T84127S',
    'T84194A', 'T84194D', 'T84194S', 'T84195A', 'T84195D', 'T84195S', 'T84196A', 'T84196D',
    'T84196S', 'T84197A', 'T84197D', 'T84197S', 'T84218A', 'T84218D', 'T84218S', 'T84228A',
    'T84228D', 'T84228S', 'T84310A', 'T84310D', 'T84310S', 'T84318A', 'T84318D', 'T84318S',
    'T84320A', 'T84320D', 'T84320S', 'T84328A', 'T84328D', 'T84328S', 'T84390A', 'T84390D',
    'T84390S', 'T84398A', 'T84398D', 'T84398S', 'T84410A', 'T84410D', 'T84410S', 'T84418A',
    'T84418D', 'T84418S', 'T84420A', 'T84420D', 'T84420S', 'T84428A', 'T84428D', 'T84428S',
    'T84490A', 'T84490D', 'T84490S', 'T84498A', 'T84498D', 'T84498S', 'T8481XA', 'T8482XA',
    'T8483XA', 'T8484XA', 'T8485XA', 'T8486XA', 'T8489XA', 'T8489XD', 'T8489XS', 'T849XXA',
    'T849XXD', 'T849XXS'
  }

// codes: icd-10-cm
define "Malignant Neoplasms":
  {
    'C4020', 'C4021', 'C4022', 'C4080', 'C4081', 'C4082', 'C4090', 'C4091', 'C4092', 'C414', 'C419',
    'C763', 'C7650', 'C7651', 'C7652', 'C7951', 'C7952', 'C800'
  }

// As a secondary diagnosis, only when present on admission.
// codes: icd-10-cm
define "Fractures Around An Implant":
  {
    'M9665', 'M96661', 'M96662', 'M96669', 'M96671', 'M96672', 'M96679', 'M9669', 'M9701XA',
    'M9702XA', 'M9711XA', 'M9712XA', 'M978XXA', 'M979XXA', 'T84010A', 'T84011A', 'T84012A',
    'T84013A'
  }

// Later encounters and sequelae, which are exempt from the present on admission indicator.
// codes: icd-10-cm
define "Fractures Around An Implant, Always Counted":
  {
    'M9701XD', 'M9701XS', 'M9702XD', 'M9702XS', 'M9711XD', 'M9711XS', 'M9712XD', 'M9712XS',
    'M978XXD', 'M978XXS', 'M979XXD', 'M979XXS'
  }

// Table 2: 6,654 codes for fractures of the pelvis and legs.
// Written as the shortest beginnings of codes that select exactly the codes CMS lists, with a space on
// both sides of each. PlannedReadmission."Is Listed" reads it. An entry that ends in '=' is one code.
define "Fractures":
  ' M8005 M8006 M800B M8085 M8086 M808B M8435 M8436 M8445 M8446 M8455 M8456 M8465 M8466 M847 S323 S324 S325 S326 
 S328 S72 S790 S791 S820 S821 S822 S823 S824 S8281 S8282 S8283 S8286 S8287 S8289 S829 S890 S891 S892 S893 '
