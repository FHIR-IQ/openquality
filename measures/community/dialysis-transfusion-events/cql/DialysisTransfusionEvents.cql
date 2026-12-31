library DialysisTransfusionEvents version '0.1.0'

// The observed part of the Standardized Transfusion Ratio: red blood cell transfusion events, and the days on
// which the patient was at risk of one. MedicareClaims reads the claims and the enrollment.
using FHIR version '4.0.1'

include FHIRHelpers version '4.4.000' called FHIRHelpers
include MedicareClaims version '0.1.0' called Claims

codesystem "SNOMEDCT": 'http://snomed.info/sct'
codesystem "LOINC": 'http://loinc.org'
codesystem "CPT": 'http://www.ama-assn.org/go/cpt'
codesystem "HCPCS": 'http://www.cms.gov/Medicare/Coding/HCPCSReleaseCodeSets'
codesystem "NUBC Revenue Codes": 'https://www.nubc.org/CodeSystem/RevenueCodes'
codesystem "NUBC Value Codes": 'https://www.nubc.org/CodeSystem/ValueCodesAndAmounts'
codesystem "PlaceOfService": 'https://www.cms.gov/Medicare/Coding/place-of-service-codes/Place_of_Service_Code_Set'
codesystem "Adjudication": 'http://terminology.hl7.org/CodeSystem/adjudication'
codesystem "SupportingInfoType": 'http://hl7.org/fhir/us/carin-bb/CodeSystem/C4BBSupportingInfoType'

code "Type of bill": 'typeofbill' from "SupportingInfoType"
code "Submitted amount": 'submitted' from "Adjudication"
code "Independent laboratory": '81' from "PlaceOfService"

// Codes that show a transfusion
code "Value 37": '37' from "NUBC Value Codes"
code "Revenue 0380": '0380' from "NUBC Revenue Codes"
code "Revenue 0381": '0381' from "NUBC Revenue Codes"
code "Revenue 0382": '0382' from "NUBC Revenue Codes"
code "Revenue 0389": '0389' from "NUBC Revenue Codes"
code "Revenue 0390": '0390' from "NUBC Revenue Codes"
code "Revenue 0391": '0391' from "NUBC Revenue Codes"
code "Revenue 0392": '0392' from "NUBC Revenue Codes"
code "Revenue 0399": '0399' from "NUBC Revenue Codes"
code "CPT 36430": '36430' from "CPT"
code "HCPCS P9010": 'P9010' from "HCPCS"
code "HCPCS P9011": 'P9011' from "HCPCS"
code "HCPCS P9016": 'P9016' from "HCPCS"
code "HCPCS P9021": 'P9021' from "HCPCS"
code "HCPCS P9022": 'P9022' from "HCPCS"
code "HCPCS P9038": 'P9038' from "HCPCS"
code "HCPCS P9039": 'P9039' from "HCPCS"
code "HCPCS P9040": 'P9040' from "HCPCS"
code "HCPCS P9051": 'P9051' from "HCPCS"
code "HCPCS P9054": 'P9054' from "HCPCS"
code "HCPCS P9056": 'P9056' from "HCPCS"
code "HCPCS P9057": 'P9057' from "HCPCS"
code "HCPCS P9058": 'P9058' from "HCPCS"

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

define function "Transfusion Events"(record FHIR.ServiceRequest):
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

define "With A Transfusion Event":
  "Eligible Facility Records" Entry
    where Entry.eventCount >= 1
    return Entry.record

define "With Two Or More Transfusion Events":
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
      eventCount: Count("Transfusion Dates" Happened
          where exists (atRisk Period where Happened.onDate in day of Period)
          return all Happened.onDate
      )
    }

// Attributed days in a month with Medicare claims, outside Medicare Advantage and more than a year after any
// claim for an excluded condition.
define "At Risk Periods":
  flatten (
    "Attributed Periods" Period
      return all (
        flatten (
          "Months With Medicare Claims" Months
            where Months overlaps Period.attributed
            return all "Without Excluded Time"(Months intersect Period.attributed)
        )
      ) Part
        return all Tuple { facility: Period.facility, atRisk: Part }
  )

// The parts of a window that no excluded period touches. Each begins at the start of the window or on the day
// after an excluded period.
define function "Without Excluded Time"(window Interval<Date>):
  ( { start of window }
      union ("Excluded Periods" Excluded return all end of Excluded + 1 day)
  ) First
    where First in day of window
      and not exists ("Excluded Periods" Excluded where First in day of Excluded)
    return all Interval[
      First,
      Min({
        end of window,
        Min("Excluded Periods" Excluded where start of Excluded after First return all start of Excluded) - 1 day
      })
    ]

define "Excluded Periods":
  collapse (
    ( ("Medicare Advantage Periods" union "Years After Excluded Conditions") Excluded
        where Excluded overlaps "Performance Period"
        return all Interval[start of Excluded, Min({ end of Excluded, end of "Performance Period" })]
    )
  )

define "Medicare Advantage Periods":
  Claims."Enrolled Periods"('Part C')

// ---- Excluded conditions ----

// The year runs from the last day of the claim.
define "Years After Excluded Conditions":
  "Claims That Can Show A Condition" Claim
    where exists (Claims."Principal Diagnosis Codes"(Claim) intersect "Excluded Conditions")
      or exists (Claims."Secondary Diagnosis Codes"(Claim) intersect "Excluded Conditions")
    return all Interval[Claims."Claim End Date"(Claim), Claims."Claim End Date"(Claim) + 1 year - 1 day]

// A laboratory writes the diagnosis that a test looks for, so its claims do not count: type of bill 014x, or
// a professional claim with every line at place of service 81.
define "Claims That Can Show A Condition":
  Claims."Active Claims" Claim
    where ( Claim.type ~ Claims."Institutional claim" or Claim.type ~ Claims."Professional claim" )
      and not "Has Type Of Bill"(Claim, '0?14[0-9A-Z]?')
      and not ( Claim.type ~ Claims."Professional claim"
        and exists Claim.item
        and not exists (
          Claim.item Line
            where not Coalesce((Line.location as FHIR.CodeableConcept) ~ "Independent laboratory", false)
        ) )
    return all Claim

// ---- Transfusion events ----

// One for a claim, on its last day, and one at most for a day.
define "Transfusion Dates":
  ( distinct (
      ( "Hospital Claims" Claim
          where "Shows Inpatient Transfusion"(Claim)
          return all Claims."Claim End Date"(Claim)
      ) union (
        Claims."Outpatient Institutional Claims" Claim
          where "Shows Outpatient Transfusion"(Claim)
          return all Claims."Claim End Date"(Claim)
      )
    ) ) Happened
    return all Tuple { onDate: Happened }

define function "Shows Inpatient Transfusion"(claim FHIR.ExplanationOfBenefit):
  exists (Claims."Procedure Codes"(claim) intersect "Transfusion Procedures")
    or exists (
      claim.item Line
        where "Is Transfusion Revenue Line"(Line)
          and Line.quantity.value.value > 0
    )
    or "Has Blood Units"(claim)

// The procedure and the revenue code can be on different lines.
define function "Shows Outpatient Transfusion"(claim FHIR.ExplanationOfBenefit):
  ( exists (claim.item Line where exists ("Transfusion Services" Service where Line.productOrService ~ Service))
      and exists (
        claim.item Line
          where "Is Transfusion Revenue Line"(Line)
            and ( Line.quantity.value.value > 0
              or Line.net.value.value > 0
              or exists (
                Line.adjudication Amount
                  where Amount.category ~ "Submitted amount"
                    and Amount.amount.value.value > 0
              ) )
      ) )
    or "Has Blood Units"(claim)

define function "Is Transfusion Revenue Line"(line FHIR.ExplanationOfBenefit.Item):
  exists ("Transfusion Revenue Codes" Entry where line.revenue ~ Entry)

// Value code 37 with its amount, in an entry of supportingInfo.
define function "Has Blood Units"(claim FHIR.ExplanationOfBenefit):
  exists (
    claim.supportingInfo Info
      where Info.code ~ "Value 37"
        and (Info.value as FHIR.Quantity).value.value > 0
  )

// Type of bill 011x is an inpatient bill of a hospital of any kind. Nursing facility bills have other types.
define "Hospital Claims":
  Claims."Inpatient Claims" Claim
    where "Has Type Of Bill"(Claim, '0?11[0-9A-Z]?')
      and Claims."Admission Date"(Claim) is not null
    return all Claim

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
        start of "Performance Period",
        Patient.birthDate.value + 18 years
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

// ---- Code lists ----

define "Transfusion Revenue Codes":
  {
    "Revenue 0380", "Revenue 0381", "Revenue 0382", "Revenue 0389", "Revenue 0390", "Revenue 0391", "Revenue 0392",
    "Revenue 0399"
  }

define "Transfusion Services":
  {
    "CPT 36430", "HCPCS P9010", "HCPCS P9011", "HCPCS P9016", "HCPCS P9021", "HCPCS P9022", "HCPCS P9038",
    "HCPCS P9039", "HCPCS P9040", "HCPCS P9051", "HCPCS P9054", "HCPCS P9056", "HCPCS P9057", "HCPCS P9058"
  }

define "Transfusion Procedures":
  "Transfusion Procedures In Use" union "Transfusion Procedures No Longer In Use"

// codes: icd-10-pcs
define "Transfusion Procedures In Use":
  {
    '30233H1', '30233N1', '30233P1', '30243H1', '30243N1', '30243P1', '302A3H1', '302A3N1', '302A3P1'
  }

// In the CMS file, and in none of the ICD-10-PCS releases of 2023 to 2026.
define "Transfusion Procedures No Longer In Use":
  {
    '30230H1', '30230N1', '30230P1', '30240H1', '30240N1', '30240P1', '30250H1', '30250N1', '30250P1', '30253H1',
    '30253N1', '30253P1', '30260H1', '30260N1', '30260P1', '30263H1', '30263N1', '30263P1'
  }

// ICD-10-PCS codes for a transplanted kidney, from the CMS list of always planned procedures.
// codes: icd-10-pcs
define "Kidney Transplants":
  {
    '0TY00Z0', '0TY00Z1', '0TY00Z2', '0TY10Z0', '0TY10Z1', '0TY10Z2'
  }

// Twelve groups in the CMS file of January 30, 2026: anemias, clotting disorders and cancers.

// codes: icd-10-cm
define "Excluded Conditions":
  {
    'C000', 'C001', 'C002', 'C003', 'C004', 'C005', 'C006', 'C008', 'C009', 'C01', 'C020', 'C021', 'C022', 'C023',
    'C024', 'C028', 'C029', 'C030', 'C031', 'C039', 'C040', 'C041', 'C048', 'C049', 'C050', 'C051', 'C052', 'C058',
    'C059', 'C060', 'C061', 'C062', 'C0680', 'C0689', 'C069', 'C07', 'C080', 'C081', 'C089', 'C090', 'C091', 'C098',
    'C099', 'C100', 'C101', 'C102', 'C103', 'C104', 'C108', 'C109', 'C110', 'C111', 'C112', 'C113', 'C118', 'C119',
    'C12', 'C130', 'C131', 'C132', 'C138', 'C139', 'C140', 'C142', 'C148', 'C153', 'C154', 'C155', 'C158', 'C159',
    'C160', 'C161', 'C162', 'C163', 'C164', 'C165', 'C166', 'C168', 'C169', 'C170', 'C171', 'C172', 'C173', 'C178',
    'C179', 'C180', 'C181', 'C182', 'C183', 'C184', 'C185', 'C186', 'C187', 'C188', 'C189', 'C19', 'C20', 'C210',
    'C211', 'C212', 'C218', 'C220', 'C221', 'C222', 'C223', 'C224', 'C227', 'C228', 'C229', 'C23', 'C240', 'C241',
    'C248', 'C249', 'C250', 'C251', 'C252', 'C253', 'C254', 'C257', 'C258', 'C259', 'C260', 'C261', 'C269', 'C300',
    'C301', 'C310', 'C311', 'C312', 'C313', 'C318', 'C319', 'C320', 'C321', 'C322', 'C323', 'C328', 'C329', 'C33',
    'C3400', 'C3401', 'C3402', 'C3410', 'C3411', 'C3412', 'C342', 'C3430', 'C3431', 'C3432', 'C3480', 'C3481',
    'C3482', 'C3490', 'C3491', 'C3492', 'C37', 'C380', 'C381', 'C382', 'C383', 'C384', 'C388', 'C390', 'C399',
    'C4000', 'C4001', 'C4002', 'C4010', 'C4011', 'C4012', 'C4020', 'C4021', 'C4022', 'C4030', 'C4031', 'C4032',
    'C4080', 'C4081', 'C4082', 'C4090', 'C4091', 'C4092', 'C410', 'C411', 'C412', 'C413', 'C414', 'C419', 'C430',
    'C4310', 'C4311', 'C43111', 'C43112', 'C4312', 'C43121', 'C43122', 'C4320', 'C4321', 'C4322', 'C4330', 'C4331',
    'C4339', 'C434', 'C4351', 'C4352', 'C4359', 'C4360', 'C4361', 'C4362', 'C4370', 'C4371', 'C4372', 'C438', 'C439',
    'C450', 'C451', 'C452', 'C457', 'C459', 'C460', 'C461', 'C462', 'C463', 'C464', 'C4650', 'C4651', 'C4652',
    'C467', 'C469', 'C470', 'C4710', 'C4711', 'C4712', 'C4720', 'C4721', 'C4722', 'C473', 'C474', 'C475', 'C476',
    'C478', 'C479', 'C480', 'C481', 'C482', 'C488', 'C490', 'C4910', 'C4911', 'C4912', 'C4920', 'C4921', 'C4922',
    'C493', 'C494', 'C495', 'C496', 'C498', 'C499', 'C49A0', 'C49A1', 'C49A2', 'C49A3', 'C49A4', 'C49A5', 'C49A9',
    'C4A111', 'C4A112', 'C4A121', 'C4A122', 'C50011', 'C50012', 'C50019', 'C50021', 'C50022', 'C50029', 'C50111',
    'C50112', 'C50119', 'C50121', 'C50122', 'C50129', 'C50211', 'C50212', 'C50219', 'C50221', 'C50222', 'C50229',
    'C50311', 'C50312', 'C50319', 'C50321', 'C50322', 'C50329', 'C50411', 'C50412', 'C50419', 'C50421', 'C50422',
    'C50429', 'C50511', 'C50512', 'C50519', 'C50521', 'C50522', 'C50529', 'C50611', 'C50612', 'C50619', 'C50621',
    'C50622', 'C50629', 'C50811', 'C50812', 'C50819', 'C50821', 'C50822', 'C50829', 'C50911', 'C50912', 'C50919',
    'C50921', 'C50922', 'C50929', 'C50A0', 'C50A1', 'C50A2', 'C510', 'C511', 'C512', 'C518', 'C519', 'C52', 'C530',
    'C531', 'C538', 'C539', 'C540', 'C541', 'C542', 'C543', 'C548', 'C549', 'C55', 'C561', 'C562', 'C563', 'C569',
    'C5700', 'C5701', 'C5702', 'C5710', 'C5711', 'C5712', 'C5720', 'C5721', 'C5722', 'C573', 'C574', 'C577', 'C578',
    'C579', 'C58', 'C600', 'C601', 'C602', 'C608', 'C609', 'C61', 'C6200', 'C6201', 'C6202', 'C6210', 'C6211',
    'C6212', 'C6290', 'C6291', 'C6292', 'C6300', 'C6301', 'C6302', 'C6310', 'C6311', 'C6312', 'C632', 'C637', 'C638',
    'C639', 'C641', 'C642', 'C649', 'C651', 'C652', 'C659', 'C661', 'C662', 'C669', 'C670', 'C671', 'C672', 'C673',
    'C674', 'C675', 'C676', 'C677', 'C678', 'C679', 'C680', 'C681', 'C688', 'C689', 'C6900', 'C6901', 'C6902',
    'C6910', 'C6911', 'C6912', 'C6920', 'C6921', 'C6922', 'C6930', 'C6931', 'C6932', 'C6940', 'C6941', 'C6942',
    'C6950', 'C6951', 'C6952', 'C6960', 'C6961', 'C6962', 'C6980', 'C6981', 'C6982', 'C6990', 'C6991', 'C6992',
    'C700', 'C701', 'C709', 'C710', 'C711', 'C712', 'C713', 'C714', 'C715', 'C716', 'C717', 'C718', 'C719', 'C720',
    'C721', 'C7220', 'C7221', 'C7222', 'C7230', 'C7231', 'C7232', 'C7240', 'C7241', 'C7242', 'C7250', 'C7259',
    'C729', 'C73', 'C7400', 'C7401', 'C7402', 'C7410', 'C7411', 'C7412', 'C7490', 'C7491', 'C7492', 'C750', 'C751',
    'C752', 'C753', 'C754', 'C755', 'C758', 'C759', 'C760', 'C761', 'C762', 'C763', 'C7640', 'C7641', 'C7642',
    'C7650', 'C7651', 'C7652', 'C768', 'C770', 'C771', 'C772', 'C773', 'C774', 'C775', 'C778', 'C779', 'C7800',
    'C7801', 'C7802', 'C781', 'C782', 'C7830', 'C7839', 'C784', 'C785', 'C786', 'C787', 'C7880', 'C7889', 'C7900',
    'C7901', 'C7902', 'C7910', 'C7911', 'C7919', 'C792', 'C7931', 'C7932', 'C7940', 'C7949', 'C7951', 'C7952',
    'C7960', 'C7961', 'C7962', 'C7963', 'C7970', 'C7971', 'C7972', 'C7981', 'C7982', 'C7989', 'C799', 'C800', 'C801',
    'C802', 'C8100', 'C8101', 'C8102', 'C8103', 'C8104', 'C8105', 'C8106', 'C8107', 'C8108', 'C8109', 'C8110',
    'C8111', 'C8112', 'C8113', 'C8114', 'C8115', 'C8116', 'C8117', 'C8118', 'C8119', 'C8120', 'C8121', 'C8122',
    'C8123', 'C8124', 'C8125', 'C8126', 'C8127', 'C8128', 'C8129', 'C8130', 'C8131', 'C8132', 'C8133', 'C8134',
    'C8135', 'C8136', 'C8137', 'C8138', 'C8139', 'C8140', 'C8141', 'C8142', 'C8143', 'C8144', 'C8145', 'C8146',
    'C8147', 'C8148', 'C8149', 'C8170', 'C8171', 'C8172', 'C8173', 'C8174', 'C8175', 'C8176', 'C8177', 'C8178',
    'C8179', 'C8190', 'C8191', 'C8192', 'C8193', 'C8194', 'C8195', 'C8196', 'C8197', 'C8198', 'C8199', 'C8200',
    'C8201', 'C8202', 'C8203', 'C8204', 'C8205', 'C8206', 'C8207', 'C8208', 'C8209', 'C8210', 'C8211', 'C8212',
    'C8213', 'C8214', 'C8215', 'C8216', 'C8217', 'C8218', 'C8219', 'C8220', 'C8221', 'C8222', 'C8223', 'C8224',
    'C8225', 'C8226', 'C8227', 'C8228', 'C8229', 'C8230', 'C8231', 'C8232', 'C8233', 'C8234', 'C8235', 'C8236',
    'C8237', 'C8238', 'C8239', 'C8240', 'C8241', 'C8242', 'C8243', 'C8244', 'C8245', 'C8246', 'C8247', 'C8248',
    'C8249', 'C8250', 'C8251', 'C8252', 'C8253', 'C8254', 'C8255', 'C8256', 'C8257', 'C8258', 'C8259', 'C8260',
    'C8261', 'C8262', 'C8263', 'C8264', 'C8265', 'C8266', 'C8267', 'C8268', 'C8269', 'C8280', 'C8281', 'C8282',
    'C8283', 'C8284', 'C8285', 'C8286', 'C8287', 'C8288', 'C8289', 'C8290', 'C8291', 'C8292', 'C8293', 'C8294',
    'C8295', 'C8296', 'C8297', 'C8298', 'C8299', 'C8300', 'C8301', 'C8302', 'C8303', 'C8304', 'C8305', 'C8306',
    'C8307', 'C8308', 'C8309', 'C8310', 'C8311', 'C8312', 'C8313', 'C8314', 'C8315', 'C8316', 'C8317', 'C8318',
    'C8319', 'C8330', 'C8331', 'C8332', 'C8333', 'C8334', 'C8335', 'C8336', 'C8337', 'C8338', 'C8339', 'C83390',
    'C83398', 'C8350', 'C8351', 'C8352', 'C8353', 'C8354', 'C8355', 'C8356', 'C8357', 'C8358', 'C8359', 'C8370',
    'C8371', 'C8372', 'C8373', 'C8374', 'C8375', 'C8376', 'C8377', 'C8378', 'C8379', 'C8380', 'C8381', 'C8382',
    'C8383', 'C8384', 'C8385', 'C8386', 'C8387', 'C8388', 'C8389', 'C8390', 'C8391', 'C8392', 'C8393', 'C8394',
    'C8395', 'C8396', 'C8397', 'C8398', 'C8399', 'C8400', 'C8401', 'C8402', 'C8403', 'C8404', 'C8405', 'C8406',
    'C8407', 'C8408', 'C8409', 'C8410', 'C8411', 'C8412', 'C8413', 'C8414', 'C8415', 'C8416', 'C8417', 'C8418',
    'C8419', 'C8440', 'C8441', 'C8442', 'C8443', 'C8444', 'C8445', 'C8446', 'C8447', 'C8448', 'C8449', 'C8460',
    'C8461', 'C8462', 'C8463', 'C8464', 'C8465', 'C8466', 'C8467', 'C8468', 'C8469', 'C8470', 'C8471', 'C8472',
    'C8473', 'C8474', 'C8475', 'C8476', 'C8477', 'C8478', 'C8479', 'C847A', 'C8490', 'C8491', 'C8492', 'C8493',
    'C8494', 'C8495', 'C8496', 'C8497', 'C8498', 'C8499', 'C84A0', 'C84A1', 'C84A2', 'C84A3', 'C84A4', 'C84A5',
    'C84A6', 'C84A7', 'C84A8', 'C84A9', 'C84Z0', 'C84Z1', 'C84Z2', 'C84Z3', 'C84Z4', 'C84Z5', 'C84Z6', 'C84Z7',
    'C84Z8', 'C84Z9', 'C8510', 'C8511', 'C8512', 'C8513', 'C8514', 'C8515', 'C8516', 'C8517', 'C8518', 'C8519',
    'C8520', 'C8521', 'C8522', 'C8523', 'C8524', 'C8525', 'C8526', 'C8527', 'C8528', 'C8529', 'C8580', 'C8581',
    'C8582', 'C8583', 'C8584', 'C8585', 'C8586', 'C8587', 'C8588', 'C8589', 'C8590', 'C8591', 'C8592', 'C8593',
    'C8594', 'C8595', 'C8596', 'C8597', 'C8598', 'C8599', 'C860', 'C8600', 'C861', 'C8610', 'C862', 'C8620', 'C863',
    'C8630', 'C864', 'C8640', 'C865', 'C8650', 'C866', 'C8660', 'C8800', 'C882', 'C8820', 'C883', 'C8830', 'C884',
    'C8840', 'C888', 'C8880', 'C889', 'C8890', 'C9000', 'C9001', 'C9002', 'C9010', 'C9011', 'C9012', 'C9020',
    'C9021', 'C9022', 'C9030', 'C9031', 'C9032', 'C9100', 'C9101', 'C9102', 'C9110', 'C9111', 'C9112', 'C9130',
    'C9131', 'C9132', 'C9140', 'C9141', 'C9142', 'C9150', 'C9151', 'C9152', 'C9160', 'C9161', 'C9162', 'C9190',
    'C9191', 'C9192', 'C91A0', 'C91A1', 'C91A2', 'C91Z0', 'C91Z1', 'C91Z2', 'C9200', 'C9201', 'C9202', 'C9210',
    'C9211', 'C9212', 'C9220', 'C9221', 'C9222', 'C9230', 'C9231', 'C9232', 'C9240', 'C9241', 'C9242', 'C9250',
    'C9251', 'C9252', 'C9260', 'C9261', 'C9262', 'C9290', 'C9291', 'C9292', 'C92A0', 'C92A1', 'C92A2', 'C92Z0',
    'C92Z1', 'C92Z2', 'C9300', 'C9301', 'C9302', 'C9310', 'C9311', 'C9312', 'C9330', 'C9331', 'C9332', 'C9390',
    'C9391', 'C9392', 'C93Z0', 'C93Z1', 'C93Z2', 'C9400', 'C9401', 'C9402', 'C9420', 'C9421', 'C9422', 'C9430',
    'C9431', 'C9432', 'C9440', 'C9441', 'C9442', 'C946', 'C9480', 'C9481', 'C9482', 'C9500', 'C9501', 'C9502',
    'C9510', 'C9511', 'C9512', 'C9590', 'C9591', 'C9592', 'C960', 'C962', 'C9620', 'C9621', 'C9622', 'C9629', 'C964',
    'C969', 'C96A', 'C96Z', 'D0000', 'D0001', 'D0002', 'D0003', 'D0004', 'D0005', 'D0006', 'D0007', 'D0008', 'D001',
    'D002', 'D010', 'D011', 'D012', 'D013', 'D0140', 'D0149', 'D015', 'D017', 'D019', 'D020', 'D021', 'D0220',
    'D0221', 'D0222', 'D023', 'D024', 'D030', 'D0310', 'D0311', 'D03111', 'D03112', 'D0312', 'D03121', 'D03122',
    'D0320', 'D0321', 'D0322', 'D0330', 'D0339', 'D034', 'D0351', 'D0352', 'D0359', 'D0360', 'D0361', 'D0362',
    'D0370', 'D0371', 'D0372', 'D038', 'D039', 'D0500', 'D0501', 'D0502', 'D0510', 'D0511', 'D0512', 'D0580',
    'D0581', 'D0582', 'D0590', 'D0591', 'D0592', 'D060', 'D061', 'D067', 'D069', 'D070', 'D071', 'D072', 'D0730',
    'D0739', 'D074', 'D075', 'D0760', 'D0761', 'D0769', 'D090', 'D0910', 'D0919', 'D0920', 'D0921', 'D0922', 'D093',
    'D098', 'D099', 'D45', 'D460', 'D461', 'D4620', 'D4621', 'D4622', 'D464', 'D469', 'D46A', 'D46B', 'D46C', 'D46Z',
    'D471', 'D473', 'D474', 'D479', 'D47Z1', 'D47Z2', 'D47Z9', 'D550', 'D551', 'D552', 'D5521', 'D5529', 'D553',
    'D558', 'D559', 'D560', 'D561', 'D562', 'D563', 'D564', 'D565', 'D568', 'D569', 'D5700', 'D5701', 'D5702',
    'D5703', 'D5704', 'D5709', 'D571', 'D5720', 'D57211', 'D57212', 'D57213', 'D57214', 'D57218', 'D57219', 'D5740',
    'D57411', 'D57412', 'D57413', 'D57414', 'D57418', 'D57419', 'D5742', 'D57431', 'D57432', 'D57433', 'D57434',
    'D57438', 'D57439', 'D5744', 'D57451', 'D57452', 'D57453', 'D57454', 'D57458', 'D57459', 'D5780', 'D57811',
    'D57812', 'D57813', 'D57814', 'D57818', 'D57819', 'D580', 'D581', 'D582', 'D588', 'D589', 'D590', 'D591',
    'D5910', 'D5911', 'D5912', 'D5913', 'D5919', 'D592', 'D593', 'D5930', 'D5931', 'D5932', 'D5939', 'D594', 'D595',
    'D596', 'D598', 'D599', 'D600', 'D601', 'D608', 'D609', 'D6101', 'D6103', 'D6109', 'D611', 'D612', 'D613',
    'D61810', 'D61811', 'D61818', 'D6182', 'D6189', 'D619', 'D65', 'D66', 'D67', 'D680', 'D6800', 'D6801', 'D68020',
    'D68021', 'D68022', 'D68023', 'D68029', 'D6803', 'D6804', 'D6809', 'D681', 'D682', 'D68311', 'D68312', 'D68318',
    'D6832', 'D684', 'D688', 'D689', 'D75821', 'D75822', 'D75828', 'D75829', 'D7584', 'D7589', 'D77', 'D892',
    'H36811', 'H36812', 'H36813', 'H36819', 'H36821', 'H36822', 'H36823', 'H36829', 'Z854A', 'Z86006', 'Z8600A'
  }
