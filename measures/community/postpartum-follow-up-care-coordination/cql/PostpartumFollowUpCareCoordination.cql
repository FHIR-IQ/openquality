library PostpartumFollowUpCareCoordination version '0.1.0'

using QICore version '6.0.0'

include FHIRHelpers version '4.4.000' called FHIRHelpers
include QICoreCommon version '4.0.000' called QICoreCommon

codesystem "CPT": 'http://www.ama-assn.org/go/cpt'
codesystem "HCPCS": 'http://www.cms.gov/Medicare/Coding/HCPCSReleaseCodeSets'

// Delivery and postpartum care procedures
code "CPT 59400": '59400' from "CPT"
code "CPT 59410": '59410' from "CPT"
code "CPT 59430": '59430' from "CPT"
code "CPT 59510": '59510' from "CPT"
code "CPT 59515": '59515' from "CPT"
code "CPT 59610": '59610' from "CPT"
code "CPT 59614": '59614' from "CPT"
code "CPT 59618": '59618' from "CPT"
code "CPT 59622": '59622' from "CPT"

// Quality data codes
code "Postpartum visit within 12 weeks reported": 'M1445' from "HCPCS"
code "Postpartum components reported as performed": 'G9357' from "HCPCS"
code "Postpartum components reported as not performed": 'G9358' from "HCPCS"

parameter "Measurement Period" Interval<DateTime>

context Patient

define "Initial Population":
  exists "Maternity Procedures With Postpartum Visit"

define "Denominator":
  "Initial Population"

// One report that all components were done is enough, whatever else is reported.
define "Numerator":
  exists ( "Maternity Procedures With Postpartum Visit" Maternity
      with [Procedure: "Postpartum components reported as performed"] Report
        such that Report.isReportedWithin12WeeksOf ( Maternity )
          and Report.isNotTelehealth ( )
  )

// Not a population. False in a denominator patient means the specification's
// "data completeness" test is not met for that patient.
define "Has Performance Reported":
  "Numerator"
    or exists ( "Maternity Procedures With Postpartum Visit" Maternity
        with [Procedure: "Postpartum components reported as not performed"] Report
          such that Report.isReportedWithin12WeeksOf ( Maternity )
            and Report.isNotTelehealth ( )
    )

define "Maternity Procedures in Measurement Period":
  ( [Procedure: "CPT 59400"]
    union [Procedure: "CPT 59410"]
    union [Procedure: "CPT 59430"]
    union [Procedure: "CPT 59510"]
    union [Procedure: "CPT 59515"]
    union [Procedure: "CPT 59610"]
    union [Procedure: "CPT 59614"]
    union [Procedure: "CPT 59618"]
    union [Procedure: "CPT 59622"] ) Maternity
    where Maternity.status = 'completed'
      and Maternity.performed is not null
      and Maternity.performedDate ( ) during day of "Measurement Period"
      and Maternity.isNotTelehealth ( )

define "Postpartum Visits Not by Telehealth":
  [Procedure: "Postpartum visit within 12 weeks reported"] Visit
    where Visit.isNotTelehealth ( )

define "Maternity Procedures With Postpartum Visit":
  "Maternity Procedures in Measurement Period" Maternity
    with "Postpartum Visits Not by Telehealth" Visit
      such that Visit.isReportedWithin12WeeksOf ( Maternity )

// False only when the procedure names an encounter of class virtual that is not
// cancelled or entered in error.
define fluent function isNotTelehealth(Event Procedure):
  not exists ( [Encounter] EventEncounter
      where Event.encounter.references ( EventEncounter )
        and not ( EventEncounter.status in { 'cancelled', 'entered-in-error' } )
        and EventEncounter.class ~ QICoreCommon."virtual"
  )

define fluent function performedDate(Event Procedure):
  date from start of Event.performed.toInterval ( )

// From the day of the maternity procedure through the day 12 weeks later.
define fluent function isReportedWithin12WeeksOf(Report Procedure, Maternity Procedure):
  Report.status = 'completed'
    and Report.performed is not null
    and Report.performedDate ( ) during day of Interval[Maternity.performedDate ( ), Maternity.performedDate ( ) + 12 weeks]
