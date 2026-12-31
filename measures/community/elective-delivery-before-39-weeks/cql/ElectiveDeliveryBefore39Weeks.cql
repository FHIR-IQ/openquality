library ElectiveDeliveryBefore39Weeks version '0.1.0'

using QICore version '6.0.0'

include FHIRHelpers version '4.4.000' called FHIRHelpers
include QICoreCommon version '4.0.000' called QICoreCommon

codesystem "CPT": 'http://www.ama-assn.org/go/cpt'
codesystem "HCPCS": 'http://www.cms.gov/Medicare/Coding/HCPCSReleaseCodeSets'
codesystem "ICD10CM": 'http://hl7.org/fhir/sid/icd-10-cm'

// Delivery procedures
code "CPT 59400": '59400' from "CPT"
code "CPT 59409": '59409' from "CPT"
code "CPT 59410": '59410' from "CPT"
code "CPT 59510": '59510' from "CPT"
code "CPT 59514": '59514' from "CPT"
code "CPT 59515": '59515' from "CPT"
code "CPT 59610": '59610' from "CPT"
code "CPT 59612": '59612' from "CPT"
code "CPT 59614": '59614' from "CPT"
code "CPT 59618": '59618' from "CPT"
code "CPT 59620": '59620' from "CPT"
code "CPT 59622": '59622' from "CPT"

code "Single live birth": 'Z37.0' from "ICD10CM"

// Quality data codes, each a statement about the delivery it is reported with
code "Delivery before 39 weeks reported": 'M1444' from "HCPCS"
code "Elective delivery reported as not performed": 'G9355' from "HCPCS"
code "Elective delivery reported as performed": 'G9356' from "HCPCS"
code "Medical indication for early delivery reported": 'G9361' from "HCPCS"

parameter "Measurement Period" Interval<DateTime>

context Patient

define "Initial Population":
  "Deliveries in Measurement Period" Delivery
    where Delivery.hasSingleLiveBirth ( )
      and Delivery.isBefore39Weeks ( )

define "Denominator":
  "Initial Population"

// The specification checks the quality data codes in this order: elective delivery
// not performed, medical indication, elective delivery performed. The first one found decides.
define "Denominator Exceptions":
  "Denominator" Delivery
    where Delivery.hasMedicalIndicationReported ( )
      and not Delivery.hasNoElectiveDeliveryReported ( )

define "Numerator":
  "Denominator" Delivery
    where Delivery.hasElectiveDeliveryReported ( )
      and not Delivery.hasNoElectiveDeliveryReported ( )
      and not Delivery.hasMedicalIndicationReported ( )

// Not a population. A denominator delivery that is not in this list fails the
// specification's "data completeness" test.
define "Deliveries With Performance Reported":
  "Denominator" Delivery
    where Delivery.hasNoElectiveDeliveryReported ( )
      or Delivery.hasMedicalIndicationReported ( )
      or Delivery.hasElectiveDeliveryReported ( )

define "Deliveries in Measurement Period":
  ( [Procedure: "CPT 59400"]
    union [Procedure: "CPT 59409"]
    union [Procedure: "CPT 59410"]
    union [Procedure: "CPT 59510"]
    union [Procedure: "CPT 59514"]
    union [Procedure: "CPT 59515"]
    union [Procedure: "CPT 59610"]
    union [Procedure: "CPT 59612"]
    union [Procedure: "CPT 59614"]
    union [Procedure: "CPT 59618"]
    union [Procedure: "CPT 59620"]
    union [Procedure: "CPT 59622"] ) Delivery
    where Delivery.status = 'completed'
      and Delivery.performed is not null
      and Delivery.performedDate ( ) during day of "Measurement Period"

define "Single Live Birth Diagnoses":
  ( [ConditionEncounterDiagnosis: "Single live birth"]
    union [ConditionProblemsHealthConcerns: "Single live birth"] ) BirthOutcome
    where BirthOutcome.verificationStatus is null
      or BirthOutcome.verificationStatus ~ QICoreCommon."confirmed"

define fluent function performedDate(Event Procedure):
  date from start of Event.performed.toInterval ( )

// True when both resources name the same encounter.
define fluent function sharesEncounter(First Reference, Second Reference):
  First.reference is not null
    and Second.reference is not null
    and First.reference = Second.reference

define fluent function hasSingleLiveBirth(Delivery Procedure):
  exists ( "Single Live Birth Diagnoses" BirthOutcome
      where BirthOutcome.encounter.sharesEncounter ( Delivery.encounter )
        or date from BirthOutcome.recordedDate same day as Delivery.performedDate ( )
        or date from start of BirthOutcome.onset.toInterval ( ) same day as Delivery.performedDate ( )
  )

define fluent function isReportedFor(Report Procedure, Delivery Procedure):
  Report.status = 'completed'
    and ( Report.encounter.sharesEncounter ( Delivery.encounter )
        or ( Report.performed is not null
            and Report.performedDate ( ) same day as Delivery.performedDate ( )
        )
    )

define fluent function isBefore39Weeks(Delivery Procedure):
  exists ( [Procedure: "Delivery before 39 weeks reported"] Report
      where Report.isReportedFor ( Delivery )
  )

define fluent function hasNoElectiveDeliveryReported(Delivery Procedure):
  exists ( [Procedure: "Elective delivery reported as not performed"] Report
      where Report.isReportedFor ( Delivery )
  )

define fluent function hasMedicalIndicationReported(Delivery Procedure):
  exists ( [Procedure: "Medical indication for early delivery reported"] Report
      where Report.isReportedFor ( Delivery )
  )

define fluent function hasElectiveDeliveryReported(Delivery Procedure):
  exists ( [Procedure: "Elective delivery reported as performed"] Report
      where Report.isReportedFor ( Delivery )
  )
