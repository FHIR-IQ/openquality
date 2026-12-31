library IRFDrugRegimenReview version '0.1.0'

// Inpatient rehabilitation facility stays in which drug regimens were reviewed at
// admission and every clinically significant medication issue was followed up in time.
// One Observation is one IRF-PAI record, which covers one stay from admission to
// discharge. Its components are the IRF-PAI items.

using QICore version '6.0.0'

include FHIRHelpers version '4.4.000' called FHIRHelpers

codesystem "LOINC": 'http://loinc.org'

// IRF-PAI record: one code for the whole instrument in each version
code "IRF-PAI v4.4": '113114-3' from "LOINC" display 'Inpatient Rehabilitation Facility - Patient Assessment Instrument - version 4.4 during assessment period [CMS Assessment]'
code "IRF-PAI v4.2": '103991-6' from "LOINC" display 'CMS - Inpatient Rehabilitation Facility - Patient Assessment Instrument (IRF-PAI) - version 4.2 during assessment period [CMS Assessment]'

// Items that define the stay
code "Item 12 Admission date": '52455-3' from "LOINC" display 'Admission date'
code "Item 40 Discharge date": '52525-3' from "LOINC" display 'Discharge date'
code "A1400 Payer information": '52556-8' from "LOINC" display 'Payment sources'
code "Original Medicare": 'LA6259-1' from "LOINC" display 'Medicare (traditional fee-for-service)'
code "Medicare Advantage": 'LA27554-7' from "LOINC" display 'Medicare (managed care/Part C/Medicare Advantage)'

// Drug regimen review at admission, answers 0, 1 and 9
code "N2001 Drug regimen review": '57255-2' from "LOINC" display 'Drug regimen review identified potential medication issues during assessment period [CMS Assessment]'
code "No issues found": 'LA27634-7' from "LOINC" display 'No - No issues found during review'
code "Issues found": 'LA27635-4' from "LOINC" display 'Yes - Issues found during review'
code "Not taking any medications": 'LA30361-2' from "LOINC" display 'Not applicable - Patient is not taking any medications'

// Follow-up of issues found at admission, answer 1
code "N2003 Medication follow-up": '57281-8' from "LOINC" display 'Medication follow-up during assessment period [CMS Assessment]'
code "Yes": 'LA33-6' from "LOINC" display 'Yes'

// Follow-up of every issue during the stay, answers 1 (Yes, above) and 9
code "N2005 Medication intervention": '57256-0' from "LOINC" display 'Medication intervention since admission/reentry during assessment period [CMS Assessment]'
code "No issues during the stay": 'LA30352-1' from "LOINC" display 'Not applicable - There were no potential clinically significant medication issues identified since admission or patient is not taking any medications'

parameter "Measurement Period" Interval<DateTime>

context Patient

// ---------------------------------------------------------------- Populations

define "Initial Population":
  "IRF Stays" Stay
    return all Stay.observation

define "Denominator":
  "Initial Population"

define "Numerator":
  "Denominator" Record
    where "Is Admission Review Complete"(Record)
      and "Is Follow-Up During Stay Complete"(Record)

// -------------------------------------------------------- 1. IRF-PAI records

define "IRF-PAI Observations":
  [ObservationScreeningAssessment: { "IRF-PAI v4.4", "IRF-PAI v4.2" }] Record
    where Record.status in { 'final', 'amended', 'corrected' }

// Records of Medicare patients discharged in the target period. Of several records with
// the same facility and admission date, the one with the latest discharge sorts first,
// then the one issued last.
define "Medicare Records":
  "IRF-PAI Observations" Observation
    let admissionDate: "Date Answer"(Observation, "Item 12 Admission date"),
      dischargeDate: "Date Answer"(Observation, "Item 40 Discharge date")
    where admissionDate is not null
      and dischargeDate during Interval[date from start of "Measurement Period", date from end of "Measurement Period"]
      and exists ( ("Coded Answers"(Observation, "A1400 Payer information")) Payer
          where Payer ~ "Original Medicare"
            or Payer ~ "Medicare Advantage"
      )
    return all Tuple {
      observation: Observation,
      facility: Coalesce(First(Observation.performer.reference), ''),
      admissionDate: admissionDate,
      dischargeDate: dischargeDate,
      issuedSecond: Coalesce(difference in seconds between @2000-01-01T00:00:00.0Z and Observation.issued, minimum Integer),
      recordId: Observation.id
    }
    // Whole numbers only. Some engines do not see two equal dates as a tie.
    sort by (difference in days between dischargeDate and @2100-01-01), (-issuedSecond), recordId desc

// ------------------------------------------------------------------ 2. Stays

define "Records Without Duplicates":
  ( "Positions"(Count("Medicare Records")) ) Position
    let record: "Medicare Records"[Position]
    where not exists ( ("Positions"(Count("Medicare Records"))) Better
        where Better < Position
          and "Medicare Records"[Better].facility = record.facility
          and "Medicare Records"[Better].admissionDate = record.admissionDate
    )
    return all record

// Two stays in one facility overlap when the later one starts before the earlier one
// ends. Neither can be trusted, so both are left out.
define "IRF Stays":
  "Records Without Duplicates" Stay
    where not exists ( "Records Without Duplicates" Other
        where Other.facility = Stay.facility
          and ( ( Other.admissionDate after Stay.admissionDate
                and Other.admissionDate before Stay.dischargeDate
            )
              or ( Other.admissionDate before Stay.admissionDate
                  and Stay.admissionDate before Other.dischargeDate
              )
          )
    )

// -------------------------------------------------------- 3. Medication review

// Nothing found, no medications, or issues found and dealt with by midnight of the next day
define function "Is Admission Review Complete"(record ObservationScreeningAssessment):
  "Coded Answer"(record, "N2001 Drug regimen review") ~ "No issues found"
    or "Coded Answer"(record, "N2001 Drug regimen review") ~ "Not taking any medications"
    or ( "Coded Answer"(record, "N2001 Drug regimen review") ~ "Issues found"
        and "Coded Answer"(record, "N2003 Medication follow-up") ~ "Yes"
    )

define function "Is Follow-Up During Stay Complete"(record ObservationScreeningAssessment):
  "Coded Answer"(record, "N2005 Medication intervention") ~ "Yes"
    or "Coded Answer"(record, "N2005 Medication intervention") ~ "No issues during the stay"

// ------------------------------------------------------------------ Functions

define function "Coded Answers"(record ObservationScreeningAssessment, item Code):
  ( record.component Component
      where Component.code ~ item
      return all Component.value as Concept
  ) Answer
    where Answer is not null

define function "Coded Answer"(record ObservationScreeningAssessment, item Code):
  First("Coded Answers"(record, item))

// A date without a day, such as 2026-11, cannot place a record in time, so it counts as no date.
define function "Date Answer"(record ObservationScreeningAssessment, item Code):
  "Date With Day"(date from First(record.component Component
      where Component.code ~ item
      return all Component.value as DateTime
  ))

define function "Date With Day"(value Date):
  if day from value is null then null else value

// 0, 1, ... size - 1
define function "Positions"(size Integer):
  if size < 1 then List<Integer>{ }
    else ( expand { Interval[0, size - 1] } ) Unit
      return all start of Unit
