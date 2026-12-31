library DialysisHospitalizations version '0.1.0'

// The observed part of the Standardized Hospitalization Ratio: hospital admissions, and the days on which the
// patient was at risk of one. MedicareClaims reads the claims and the enrollment.
using FHIR version '4.0.1'

include FHIRHelpers version '4.4.000' called FHIRHelpers
include MedicareClaims version '0.1.0' called Claims

codesystem "SNOMEDCT": 'http://snomed.info/sct'
codesystem "LOINC": 'http://loinc.org'
codesystem "SupportingInfoType": 'http://hl7.org/fhir/us/carin-bb/CodeSystem/C4BBSupportingInfoType'

code "Type of bill": 'typeofbill' from "SupportingInfoType"

code "Hemodialysis": '302497006' from "SNOMEDCT"
code "Intermittent hemodialysis": '233575001' from "SNOMEDCT"
code "Maintenance hemodialysis": '708931003' from "SNOMEDCT"
code "Maintenance hemodialysis in hospital": '34897002' from "SNOMEDCT"
code "Maintenance hemodialysis at home": '67970008' from "SNOMEDCT"
code "Nocturnal home hemodialysis": '1231768001' from "SNOMEDCT"
code "Hemodiafiltration": '233586004' from "SNOMEDCT"
code "Intermittent hemodiafiltration": '233587008' from "SNOMEDCT"
code "Maintenance hemodiafiltration": '708930002' from "SNOMEDCT"
code "Peritoneal dialysis": '71192002' from "SNOMEDCT"
code "Chronic peritoneal dialysis": '225230008' from "SNOMEDCT"
code "Continuous ambulatory peritoneal dialysis": '238318009' from "SNOMEDCT"
code "Continuous cycling peritoneal dialysis": '238319001' from "SNOMEDCT"
code "Automated peritoneal dialysis": '428648006' from "SNOMEDCT"
code "Transplant of kidney": '70536003' from "SNOMEDCT"
code "Date chronic dialysis began": '68358-1' from "LOINC"

concept "Dialysis Types": {
  "Hemodialysis",
  "Intermittent hemodialysis",
  "Maintenance hemodialysis",
  "Maintenance hemodialysis in hospital",
  "Maintenance hemodialysis at home",
  "Nocturnal home hemodialysis",
  "Hemodiafiltration",
  "Intermittent hemodiafiltration",
  "Maintenance hemodiafiltration",
  "Peritoneal dialysis",
  "Chronic peritoneal dialysis",
  "Continuous ambulatory peritoneal dialysis",
  "Continuous cycling peritoneal dialysis",
  "Automated peritoneal dialysis"
}

parameter "Measurement Period" Interval<DateTime>

context Patient

// ---- Populations. Each entry is a dialysis facility the patient was attributed to, shown by the first
// dialysis prescription there. ----

define "Initial Population":
  "Facility Records" Entry
    return Entry.record

define "Measure Population":
  "Initial Population"

define "Measure Population Exclusions":
  "Initial Population" Record
    where not (Record in "Eligible Records")

define "Performance Period":
  Interval[date from start of "Measurement Period", date from end of "Measurement Period"]

// ---- The two sums. The second divided by the first, times 365.25, is the observed rate for a patient-year. ----

define function "Days At Risk"(record FHIR.ServiceRequest):
  Sum("Eligible Facility Records" Entry
      where Entry.record.id.value = record.id.value
      return all Entry.dayCount
  )

define function "Hospitalizations"(record FHIR.ServiceRequest):
  Sum("Eligible Facility Records" Entry
      where Entry.record.id.value = record.id.value
      return all Entry.eventCount
  )

// ---- The two values as counts of entries ----

define "Eligible Records":
  "Eligible Facility Records" Entry
    return Entry.record

define "At Risk For 30 Days Or More":
  "Eligible Facility Records" Entry
    where Entry.dayCount >= 30
    return Entry.record

define "With A Hospitalization":
  "Eligible Facility Records" Entry
    where Entry.eventCount >= 1
    return Entry.record

define "With Two Or More Hospitalizations":
  "Eligible Facility Records" Entry
    where Entry.eventCount >= 2
    return Entry.record

// ---- One entry for each facility ----

// The first dialysis prescription at a facility stands for the patient's time there.
define "Facility Records":
  "Dialysis Orders" Order
    where exists ("Attributed Periods" Period where Period.facility = Order.facility)
      and not exists (
        "Dialysis Orders" Other
          where Other.facility = Order.facility
            and ( Other.starts before Order.starts
              or ( Other.starts = Order.starts and Other.record.id.value < Order.record.id.value ) )
      )
    return all Tuple { record: Order.record, facility: Order.facility }

define "Eligible Facility Records":
  "Facility Records" Entry
    let atRisk: ("At Risk Periods" Period where Period.facility = Entry.facility return all Period.atRisk)
    where exists atRisk
    return all Tuple {
      record: Entry.record,
      facility: Entry.facility,
      dayCount: Sum((collapse atRisk) Period
          return all (difference in days between start of Period and end of Period) + 1
      ),
      eventCount: Count("Admissions Counted" Happened
          where exists (atRisk Period where Happened.onDate in day of Period)
          return all Happened.onDate
      )
    }

define "At Risk Periods":
  flatten (
    "Attributed Periods" Period
      return all (
        "Eligible Months" Months
          where Months overlaps Period.attributed
          return all Tuple { facility: Period.facility, atRisk: Months intersect Period.attributed }
      )
  )

// ---- Dialysis treatment history ----

// CMS reads the history from its ESRD Quality Reporting System. Here a dialysis prescription holds the same
// facts, as in the other dialysis packages: the facility is the performer, and the dates are those of the
// prescription. It counts while it is active, or up to its end date once completed.
define "Dialysis Orders":
  [ServiceRequest] Request
    let given: "Order Period"(Request)
    where Request.intent in { 'order', 'original-order', 'filler-order', 'instance-order' }
      and Request.code ~ "Dialysis Types"
      and given.start is not null
      and ( Request.status = 'active'
        or ( Request.status = 'completed' and given.end is not null ) )
    return all Tuple {
      record: Request,
      facility: "Facility Of"(Request),
      starts: date from given.start.value,
      stops: date from given.end.value
    }

define function "Order Period"(request FHIR.ServiceRequest):
  Coalesce(
    request.occurrence as FHIR.Period,
    (request.occurrence as FHIR.Timing).repeat.bounds as FHIR.Period
  )

// The Organization that performs the dialysis, by its reference or its identifier. A clinician can be a
// performer too and does not name the facility.
define function "Facility Of"(request FHIR.ServiceRequest):
  Coalesce(
    Min(
      request.performer Performer
        where Matches(Performer.reference.value, '(.*/)?Organization/.+')
        return all Performer.reference.value
    ),
    Min(
      request.performer Performer
        where Performer.reference is null
        return all Performer.identifier.value.value
    ),
    'not named'
  )

// From a Procedure, or from a hospital claim with an ICD-10-PCS code for it.
define "Kidney Transplant Dates":
  distinct (
    ( [Procedure] Transplant
        where Transplant.status = 'completed'
          and ( Transplant.code ~ "Transplant of kidney"
            or exists (
              Transplant.code.coding Coding
                where Coding.system.value = 'http://www.cms.gov/Medicare/Coding/ICD10'
                  and Coding.code.value in "Kidney Transplants"
            ) )
          and "Date Performed"(Transplant) is not null
        return all "Date Performed"(Transplant)
    ) union flatten (
      Claims."Inpatient Claims" Claim
        where exists Claim.procedure
        return all (
          Claim.procedure Performed
            where exists (
              ((Performed.procedure as FHIR.CodeableConcept).coding) Coding
                where Coding.system.value = 'http://www.cms.gov/Medicare/Coding/ICD10'
                  and Coding.code.value in "Kidney Transplants"
            )
            return all Coalesce(date from Performed.date.value, Claims."Admission Date"(Claim))
        )
    )
  )

define function "Date Performed"(procedure FHIR.Procedure):
  date from Coalesce(
    (procedure.performed as FHIR.dateTime).value,
    (procedure.performed as FHIR.Period).start.value
  )

// The earliest recorded date, dialysis prescription at any facility, or transplant.
define "First Date Of ESRD Treatment":
  Min(
    ( [Observation] Recorded
        where Recorded.status in { 'final', 'amended', 'corrected' }
          and Recorded.code ~ "Date chronic dialysis began"
          and Recorded.value is FHIR.dateTime
        return all date from (Recorded.value as FHIR.dateTime).value
    )
      union ("Dialysis Orders" Order return all Order.starts)
      union "Kidney Transplant Dates"
  )

// ---- Which facility treated the patient on each day ----

// A transplant ends the treatment before it. Only a prescription that begins after the transplant shows that
// the patient returned to dialysis.
define "Treatment Orders":
  "Dialysis Orders" Order
    let transplanted: Min("Kidney Transplant Dates" Transplant where Transplant on or after Order.starts),
      stops: Min({ Order.stops, end of "Performance Period", transplanted - 1 day })
    where Order.starts on or before stops
    return all Tuple { facility: Order.facility, starts: Order.starts, stops: stops }

// The days on which the facility can change.
define "Change Dates":
  distinct (
    ("Treatment Orders" Order return all Order.starts)
      union ("Treatment Orders" Order return all Order.stops + 1 day)
  )

define "Stretches Of Treatment":
  "Change Dates" Change
    let next: Min("Change Dates" Later where Later after Change)
    where next is not null
    return all Tuple { facility: "Facility On"(Change), treated: Interval[Change, next - 1 day] }

// When prescriptions at two facilities cover a day, the patient has moved to the one that began later. Two
// that began on the same day do not show which one treats the patient.
define function "Facility On"(onDate Date):
  singleton from (
    ({ "Latest Facilities On"(onDate) }) Names
      where Count(Names) = 1
      return First(Names)
  )

define function "Latest Facilities On"(onDate Date):
  distinct (
    "Treatment Orders" Order
      where onDate in day of Interval[Order.starts, Order.stops]
        and Order.starts = Max(
          "Treatment Orders" Each
            where onDate in day of Interval[Each.starts, Each.stops]
            return all Each.starts
        )
      return all Order.facility
  )

define "Facilities":
  distinct ("Dialysis Orders" Order where Order.facility != 'not named' return all Order.facility)

// Unbroken treatment at one facility.
define "Facility Treatments":
  flatten (
    "Facilities" Facility
      return all (
        ( collapse (
            "Stretches Of Treatment" Stretch
              where Stretch.facility = Facility
              return all Stretch.treated
          ) ) Treated
          return all Tuple { facility: Facility, treated: Treated }
      )
  )

// ---- Which facility the patient is attributed to ----

// From day 91 of ESRD treatment and after 60 days at the facility, until 60 days after leaving it. That is
// the day on which a facility the patient moved to takes over. Time ends with death, and three days before a
// transplant.
define "Attributed Periods":
  "Facility Treatments" Treatment
    let first: Max({
        start of Treatment.treated + 60 days,
        "First Date Of ESRD Treatment" + 90 days,
        start of "Performance Period"
      }),
      last: Min({
        end of Treatment.treated + 60 days,
        Claims."Date Of Death",
        end of "Performance Period",
        Min("Kidney Transplant Dates" Transplant where Transplant after start of Treatment.treated) - 4 days
      })
    where difference in days between start of Treatment.treated and end of Treatment.treated >= 59
      and first on or before last
    return all Tuple { facility: Treatment.facility, attributed: Interval[first, last] }

// ---- Months in which Medicare claims show all of the patient's hospital care ----

// Each month with enough paid dialysis claims or with an inpatient claim, and the two months after it.
define "Months With Medicare Claims":
  collapse (
    ( "Months With 1,200 Dollars Of Dialysis Claims" Billed
        return all Interval[Billed, Billed + 3 months - 1 day]
    ) union (
      Claims."Inpatient Claims" Claim
        where Claims."Statement From Date"(Claim) on or before Claims."Claim End Date"(Claim)
        return all Interval[
          "First Of Month"(Claims."Statement From Date"(Claim)),
          "First Of Month"(Claims."Claim End Date"(Claim)) + 3 months - 1 day
        ]
    )
  )

define "Months With 1,200 Dollars Of Dialysis Claims":
  ( distinct ("Dialysis Claims" Claim return all "First Of Month"(Claims."Claim End Date"(Claim))) ) Billed
    where Sum(
      "Dialysis Claims" Claim
        where "First Of Month"(Claims."Claim End Date"(Claim)) = Billed
        return all Claim.payment.amount.value.value
    ) >= 1200

// Type of bill 072x is a dialysis facility. The first 0 is often left out.
define "Dialysis Claims":
  Claims."Outpatient Institutional Claims" Claim
    where "Has Type Of Bill"(Claim, '0?72[0-9A-Z]?')
    return all Claim

define function "Has Type Of Bill"(claim FHIR.ExplanationOfBenefit, pattern String):
  exists (
    claim.supportingInfo Info
      where Info.category ~ "Type of bill"
        and exists (
          Info.code.coding Coding
            where Coding.system.value = 'https://www.nubc.org/CodeSystem/TypeOfBill'
              and Matches(Coding.code.value, '^' + pattern + '$')
        )
  )

define function "First Of Month"(onDate Date):
  Date(year from onDate, month from onDate, 1)

// A month in a Medicare Advantage plan counts too, because hospitals send Medicare a record of those stays.
define "Eligible Months":
  collapse ("Months With Medicare Claims" union "Months In Medicare Advantage")

define "Months In Medicare Advantage":
  (Claims."Enrolled Periods"('Part C')) PartC
    where PartC overlaps "Performance Period"
    return all Interval[
      "First Of Month"(start of PartC),
      "First Of Month"(Min({ end of PartC, end of "Performance Period" })) + 1 month - 1 day
    ]

// ---- Hospital admissions ----

define "Admissions Counted":
  "Hospital Admissions" Admission
    where not "Is Index COVID-19 Hospitalization"(Admission)
    return all Tuple { onDate: Claims."Admission Date"(Admission) }

// Type of bill 011x is an inpatient bill of a hospital of any kind. Nursing facility bills have other types.
define "Hospital Claims":
  Claims."Inpatient Claims" Claim
    where "Has Type Of Bill"(Claim, '0?11[0-9A-Z]?')
      and Claims."Admission Date"(Claim) is not null
    return all Claim

// A stay can be billed in parts, with one admission date on every claim. The last claim stands for it. As in
// MedicareClaims, a claim that admits and discharges on one day is a stay of its own.
define "Hospital Admissions":
  "Hospital Claims" Claim
    where not exists (
      "Hospital Claims" Other
        where Other.id != Claim.id
          and Claims."Same Facility"(Other, Claim)
          and Claims."Admission Date"(Other) = Claims."Admission Date"(Claim)
          and ( ( Claims."Discharge Date"(Other) after Claims."Discharge Date"(Claim)
              and not Claims."Is Complete One-Day Stay"(Claim) )
            or ( Claims."Discharge Date"(Other) = Claims."Discharge Date"(Claim) and Other.id.value > Claim.id.value ) )
    )
    return all Claim

// The patient's first hospital stay with a COVID-19 diagnosis, from February 20, 2020.
define function "Is Index COVID-19 Hospitalization"(admission FHIR.ExplanationOfBenefit):
  "Has COVID-19 Diagnosis"(admission)
    and Claims."Admission Date"(admission) on or after @2020-02-20
    and not exists (
      "Hospital Admissions" Other
        where Other.id != admission.id
          and "Has COVID-19 Diagnosis"(Other)
          and Claims."Admission Date"(Other) on or after @2020-02-20
          and ( Claims."Admission Date"(Other) before Claims."Admission Date"(admission)
            or ( Claims."Admission Date"(Other) = Claims."Admission Date"(admission)
              and ( Claims."Discharge Date"(Other) before Claims."Discharge Date"(admission)
                or ( Claims."Discharge Date"(Other) = Claims."Discharge Date"(admission)
                  and Other.id.value < admission.id.value ) ) ) )
    )

// On any claim of the stay.
define function "Has COVID-19 Diagnosis"(admission FHIR.ExplanationOfBenefit):
  exists (
    "Hospital Claims" Claim
      where ( Claim.id = admission.id
          or ( Claims."Same Facility"(Claim, admission)
            and Claims."Admission Date"(Claim) = Claims."Admission Date"(admission)
            and Claims."Discharge Date"(Claim) on or before Claims."Discharge Date"(admission)
            and not Claims."Is Complete One-Day Stay"(Claim) ) )
        and ( exists (Claims."Principal Diagnosis Codes"(Claim) intersect "COVID-19")
          or exists (Claims."Secondary Diagnosis Codes"(Claim) intersect "COVID-19") )
  )

// ---- Code lists ----

// ICD-10-PCS codes for a transplanted kidney, from the CMS list of always planned procedures.
// codes: icd-10-pcs
define "Kidney Transplants":
  {
    '0TY00Z0', '0TY00Z1', '0TY00Z2', '0TY10Z0', '0TY10Z1', '0TY10Z2'
  }

// The three codes the manual gives.
// codes: icd-10-cm
define "COVID-19":
  {
    'B9729', 'J1282', 'U071'
  }
