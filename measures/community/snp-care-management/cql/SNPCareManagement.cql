library SNPCareManagement version '0.1.0'

using QICore version '6.0.0'

include FHIRHelpers version '4.4.000' called FHIRHelpers
include QICoreCommon version '4.0.000' called QICoreCommon

codesystem "SNOMEDCT": 'http://snomed.info/sct'
codesystem "CoverageClass": 'http://terminology.hl7.org/CodeSystem/coverage-class'

code "Assessment of health and social care needs": '710824005' from "SNOMEDCT" display 'Assessment of health and social care needs (procedure)'
code "Plan": 'plan' from "CoverageClass" display 'Plan'

parameter "Measurement Period" Interval<DateTime>

context Patient

// ---- Populations. "Initial" is the first rate, "Reassessment" the second ----

define "Initial Population":
  exists "Enrollments In Year"

// Element A of the Part C reporting section
define "Denominator Initial":
  exists "New Enrollments Due For Initial Assessment"

// Element C
define "Numerator Initial":
  exists ( "New Enrollments Due For Initial Assessment" Enrollment
      where Enrollment.hasInitialAssessment ( )
  )

// Element B
define "Denominator Reassessment":
  exists ( "Enrollments Open To Reassessment" Enrollment
      where Enrollment.hasTimelyReassessment ( )
        or Enrollment.hasMissedReassessment ( )
  )

// Element F
define "Numerator Reassessment":
  exists ( "Enrollments Open To Reassessment" Enrollment
      where Enrollment.hasTimelyReassessment ( )
  )

// ---- Enrollment ----

define "First Day":
  date from start of "Measurement Period"

define "Last Day":
  date from end of "Measurement Period"

// Days after the measurement period are cut off, because no rule looks past it.
define "Enrollment Records":
  [Coverage] Record
    let firstDate: date from start of Record.period,
      lastDate: Coalesce(date from end of Record.period, "Last Day")
    where Record.status = 'active'
      and Record.contractNumber ( ) is not null
      and firstDate is not null
      and firstDate on or before "Last Day"
      and firstDate on or before lastDate
    return all Tuple {
      contract: Record.contractNumber ( ),
      firstDate: firstDate,
      lastDate: Min({ lastDate, "Last Day" })
    }

// The contract the person joined last, out of those with enrollment in the year.
define "Contract":
  Last("Enrollment Records" Record
      where Record.lastDate on or after "First Day"
      sort by firstDate
  ).contract

// Records that overlap, or that follow each other without a day between them, are
// one enrollment.
define "Enrollments":
  collapse ( "Enrollment Records" Record
      where Record.contract = "Contract"
      return all Interval[Record.firstDate, Record.lastDate]
  ) per day

define "Enrollments In Year":
  "Enrollments" Enrollment
    where end of Enrollment on or after "First Day"

// ---- Health risk assessments ----

define "Assessment Dates":
  ( [Procedure: "Assessment of health and social care needs"] Assessment
      where Assessment.status = 'completed'
        and Assessment.performed is not null
      return date from end of Assessment.performed.toInterval ( )
  ) AssessmentDate
    where AssessmentDate on or before "Last Day"

// ---- Initial assessment ----

// The effective date is day 0, so the deadline is the date 90 days after it. A
// deadline after December 31 belongs to the next year unless the assessment is done.
define "New Enrollments Due For Initial Assessment":
  "Enrollments In Year" Enrollment
    let deadline: start of Enrollment + 90 days
    where ( deadline on or before end of Enrollment
        or Enrollment.hasInitialAssessment ( )
    )
      and ( start of Enrollment on or after "First Day"
          or ( deadline on or after "First Day"
              and not exists ( ( Enrollment.initialAssessmentDates ( ) ) AssessmentDate
                  where AssessmentDate before "First Day"
              )
          )
      )

define fluent function initialWindow(Enrollment Interval<Date>):
  Interval[start of Enrollment - 90 days, start of Enrollment + 90 days]

// Assessments from 90 days before to 90 days after the effective date.
define fluent function assessmentDatesInWindow(Enrollment Interval<Date>):
  "Assessment Dates" AssessmentDate
    where AssessmentDate during Enrollment.initialWindow ( )
      and AssessmentDate on or before end of Enrollment

// An initial assessment or reassessment that belongs to an earlier enrollment with the
// same contract still counts when the person returns within 365 days of it.
define fluent function assessmentDatesCarriedOver(Enrollment Interval<Date>):
  "Assessment Dates" AssessmentDate
    where AssessmentDate + 365 days on or after start of Enrollment
      and exists ( "Enrollments" Earlier
          where end of Earlier before start of Enrollment
            and AssessmentDate on or after start of Earlier - 90 days
            and AssessmentDate on or before end of Earlier
      )

define fluent function initialAssessmentDates(Enrollment Interval<Date>):
  Enrollment.assessmentDatesInWindow ( )
    union Enrollment.assessmentDatesCarriedOver ( )

define fluent function hasInitialAssessment(Enrollment Interval<Date>):
  exists ( Enrollment.initialAssessmentDates ( ) )

// ---- Reassessment ----

// A new enrollee whose initial assessment was completed in this year is not yet
// eligible for a reassessment in it.
define "Enrollments Open To Reassessment":
  "Enrollments In Year" Enrollment
    where not Coalesce(Enrollment.initialAssessmentDate() on or after "First Day", false)

// The initial assessment for this enrollment. For a person who returned in the year,
// one done around the return is preferred to one carried over. For a person who
// returned in an earlier year, one carried over was already credited in that year.
define fluent function initialAssessmentDate(Enrollment Interval<Date>):
  if start of Enrollment on or after "First Day"
    then Coalesce(Min(Enrollment.assessmentDatesInWindow()), Min(Enrollment.assessmentDatesCarriedOver()))
    else Min(Enrollment.initialAssessmentDates())

// Every assessment that belongs to this enrollment, or was carried over to it.
define fluent function countedAssessmentDates(Enrollment Interval<Date>):
  ( "Assessment Dates" AssessmentDate
      where AssessmentDate on or after start of Enrollment - 90 days
        and AssessmentDate on or before end of Enrollment
  )
    union Enrollment.assessmentDatesCarriedOver ( )

// Each assessment starts a new 365-day clock. Only without an initial assessment does
// the first clock start on the effective date.
define fluent function clockStarts(Enrollment Interval<Date>):
  Enrollment.countedAssessmentDates ( )
    union ( if Enrollment.hasInitialAssessment ( ) then { } as List<Date>
      else { start of Enrollment }
    )

define fluent function nextAssessmentDate(Enrollment Interval<Date>, clockStart Date):
  Min(( Enrollment.countedAssessmentDates ( ) ) AssessmentDate
      where AssessmentDate after clockStart
  )

define fluent function hasTimelyReassessment(Enrollment Interval<Date>):
  exists ( ( Enrollment.clockStarts ( ) ) ClockStart
      let next: Enrollment.nextAssessmentDate ( ClockStart )
      where next is not null
        and next on or after "First Day"
        and next on or after start of Enrollment
        and next on or before ClockStart + 365 days
  )

// The day on which 365 days of enrollment have passed without an assessment. Days
// before a return do not count, unless the assessment was in the 90 days before it.
define fluent function missedOn(Enrollment Interval<Date>, clockStart Date):
  if clockStart before start of Enrollment - 90 days
    then start of Enrollment + 365 days
    else clockStart + 365 days

// That day came while the person was enrolled, and no assessment had been done when
// the year began.
define fluent function hasMissedReassessment(Enrollment Interval<Date>):
  exists ( ( Enrollment.clockStarts ( ) ) ClockStart
      let next: Enrollment.nextAssessmentDate ( ClockStart ),
        missedDate: Enrollment.missedOn ( ClockStart )
      where missedDate on or before end of Enrollment
        and ( next is null
            or ( next after missedDate
                and next on or after "First Day"
            )
        )
  )

define fluent function contractNumber(Record Coverage):
  First(Record.class PlanClass
      where PlanClass.type ~ "Plan"
      return PlanClass.value
  )
