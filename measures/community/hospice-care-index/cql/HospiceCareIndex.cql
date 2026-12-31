library HospiceCareIndex version '0.1.0'

// The parts of the Hospice Care Index that can be worked out for one patient.
// Medicare claims are read as ExplanationOfBenefit, in the shape of the CARIN
// Blue Button Institutional profiles. QI-Core has no profile for that type.
//
// Section 1 is the six indicators that count stays, discharges or patients.
// Section 2 is what one patient adds to the four indicators that are ratios of
// days, minutes or dollars. The index itself compares hospices with each other,
// so it cannot be written for one patient.
using FHIR version '4.0.1'

include FHIRHelpers version '4.4.000' called FHIRHelpers

codesystem "ClaimType": 'http://terminology.hl7.org/CodeSystem/claim-type'
codesystem "C4BBInstitutionalClaimSubType": 'http://hl7.org/fhir/us/carin-bb/CodeSystem/C4BBInstitutionalClaimSubType'
codesystem "C4BBSupportingInfoType": 'http://hl7.org/fhir/us/carin-bb/CodeSystem/C4BBSupportingInfoType'
codesystem "NUBCDischargeStatus": 'https://www.nubc.org/CodeSystem/PatDischargeStatus'
codesystem "NUBCRevenueCodes": 'https://www.nubc.org/CodeSystem/RevenueCodes'
codesystem "HCPCS": 'http://www.cms.gov/Medicare/Coding/HCPCSReleaseCodeSets'
// CARIN Blue Button writes the same HCPCS code system with https.
codesystem "HCPCSCARIN": 'https://www.cms.gov/Medicare/Coding/HCPCSReleaseCodeSets'

code "Institutional claim": 'institutional' from "ClaimType"
code "Inpatient claim": 'inpatient' from "C4BBInstitutionalClaimSubType"
code "Discharge status": 'discharge-status' from "C4BBSupportingInfoType"
code "Type of bill": 'typeofbill' from "C4BBSupportingInfoType"

// Discharge statuses that are not a live discharge.
code "Still a patient": '30' from "NUBCDischargeStatus"
code "Discharge status 40": '40' from "NUBCDischargeStatus"
code "Discharge status 41": '41' from "NUBCDischargeStatus"
code "Discharge status 42": '42' from "NUBCDischargeStatus"
code "Transfer to home hospice": '50' from "NUBCDischargeStatus"
code "Transfer to facility hospice": '51' from "NUBCDischargeStatus"
concept "Died in hospice care": { "Discharge status 40", "Discharge status 41", "Discharge status 42" }
concept "Still in hospice care": { "Still a patient", "Transfer to home hospice", "Transfer to facility hospice" }
concept "Not a live discharge": { "Still a patient", "Discharge status 40", "Discharge status 41", "Discharge status 42", "Transfer to home hospice", "Transfer to facility hospice" }

// Hospice level of care lines.
code "Routine home care": '0651' from "NUBCRevenueCodes"
code "Continuous home care": '0652' from "NUBCRevenueCodes"
code "Inpatient respite care": '0655' from "NUBCRevenueCodes"
code "General inpatient care": '0656' from "NUBCRevenueCodes"
concept "Hospice level of care": { "Routine home care", "Continuous home care", "Inpatient respite care", "General inpatient care" }
concept "Continuous home care or general inpatient care": { "Continuous home care", "General inpatient care" }

code "Post-mortem modifier PM": 'PM' from "HCPCS"
code "Post-mortem modifier PM (CARIN)": 'PM' from "HCPCSCARIN"
concept "Post-mortem modifier": { "Post-mortem modifier PM", "Post-mortem modifier PM (CARIN)" }

parameter "Measurement Period" Interval<DateTime>

context Patient

// ============================================ 1. Indicators counted per claim

// ---- Indicator 2: gaps in skilled nursing visits. One claim stands for one stay.

define "Stays":
  "Claims In Period" Claim
    where "Stay Ending On"(Claim) is not null

define "Stays Of 30 Days Or More":
  "Stays" Claim
    where "Days In"("Stay Ending On"(Claim)) >= 30

define "Stays With A Nursing Gap":
  "Stays Of 30 Days Or More" Claim
    where "Has Eight Days Without Nursing"("Stay Ending On"(Claim), "Nursing Days"("Hospice Key"(Claim)))

// ---- Indicators 3 to 6: live discharges

define "Live Discharges":
  "Claims In Period" Claim
    where exists (
        Claim.supportingInfo Info
          where Info.category ~ "Discharge status"
            and exists (Info.code.coding Coding where Coding.system.value = 'https://www.nubc.org/CodeSystem/PatDischargeStatus')
            and not (Info.code ~ "Not a live discharge")
      )

define "Early Live Discharges":
  "Live Discharges" Discharge
    where "Lifetime Hospice Days"(Discharge) <= 7

define "Late Live Discharges":
  "Live Discharges" Discharge
    where "Lifetime Hospice Days"(Discharge) >= 180

define "Burdensome Transitions Type 1":
  "Live Discharges" Discharge
    where exists (
      "Hospitalizations" Hospitalization
        where "Follows Within Two Days"(start of Hospitalization, "Through Date"(Discharge))
          and exists (
            "Hospice Admissions" Readmission
              where Readmission.id != Discharge.id
                and "Follows Within Two Days"("From Date"(Readmission), end of Hospitalization)
          )
    )

define "Burdensome Transitions Type 2":
  "Live Discharges" Discharge
    where exists (
      "Hospitalizations" Hospitalization
        where "Follows Within Two Days"(start of Hospitalization, "Through Date"(Discharge))
          and "Date Of Death" during day of Hospitalization
    )

// ---- Indicator 10: visits near death. One claim stands for the patient at one hospice.

define "Hospice Care Near Death":
  "Claims With Care In Final Three Days" Claim
    where "Date Of Death" during day of "Measurement Period Dates"
      and not exists (
        "Claims With Care In Final Three Days" Later
          where "Hospice Key"(Later) = "Hospice Key"(Claim)
            and ( "From Date"(Later) after day of "From Date"(Claim)
                or ( "From Date"(Later) same day as "From Date"(Claim) and Later.id > Claim.id ) )
      )

define "Hospice Care Near Death With A Visit":
  "Hospice Care Near Death" Claim
    where exists (
      "Hospice Claims" Other
        where "Hospice Key"(Other) = "Hospice Key"(Claim)
          and exists (
            Other.item Line
              where ( ( "Is Skilled Nursing"(Line) or "Is Medical Social Services"(Line) )
                  and not "Is Post-Mortem"(Line)
                  and "Visit Day"(Line) during day of "Final Three Days" )
                or ( Line.revenue ~ "General inpatient care"
                  and "First Day"(Line) is not null
                  and "Days Billed"(Line) overlaps day of "Final Three Days" )
          )
    )

define "Claims With Care In Final Three Days":
  "Hospice Claims" Claim
    where exists ( ("Care Days"(Claim)) Days where Days overlaps day of "Final Three Days" )

// ============== 2. What this patient adds to the ratios of indicators 1, 7, 8, 9

// One row for each hospice. Add the rows of all patients of a hospice, then divide:
//   indicator 1: continuousOrInpatientDays / serviceDays
//   indicator 7: medicarePayments / number of rows
//   indicator 8: nursingMinutes / routineHomeCareDays
//   indicator 9: weekendNursingMinutes / nursingMinutes
define "Contributions By Hospice":
  ( distinct ("Claims In Period" Claim return "Hospice Key"(Claim)) ) Hospice
    return Tuple {
      hospice: Hospice,
      serviceDays: "Total Days"(("Lines Of Hospice"(Hospice)) Line where Line.revenue ~ "Hospice level of care" and "First Day"(Line) is not null return "Days Billed"(Line)),
      continuousOrInpatientDays: "Total Days"(("Lines Of Hospice"(Hospice)) Line where Line.revenue ~ "Continuous home care or general inpatient care" and "First Day"(Line) is not null return "Days Billed"(Line)),
      routineHomeCareDays: "Total Days"("Routine Days"(Hospice)),
      nursingMinutes: Coalesce(Sum(("Routine Day Visits"(Hospice)) Line return all Line.quantity.value.value * 15.0), 0.0),
      weekendNursingMinutes: Coalesce(Sum(("Routine Day Visits"(Hospice)) Line where "Is Weekend"("Visit Day"(Line)) return all Line.quantity.value.value * 15.0), 0.0),
      medicarePayments: Coalesce(Sum("Claims In Period" Claim where "Hospice Key"(Claim) = Hospice return all Claim.payment.amount.value.value), 0.0)
    }

define function "Lines Of Hospice"(hospice String):
  flatten (
    "Claims In Period" Claim
      where "Hospice Key"(Claim) = hospice
      return all Claim.item
  )

define function "Routine Days"(hospice String):
  collapse (
    ("Lines Of Hospice"(hospice)) Line
      where Line.revenue ~ "Routine home care"
        and "First Day"(Line) is not null
      return "Days Billed"(Line)
  )

// Skilled nursing lines dated on a routine home care day of the same hospice.
define function "Routine Day Visits"(hospice String):
  ("Lines Of Hospice"(hospice)) Line
    where "Is Skilled Nursing"(Line)
      and exists ( ("Routine Days"(hospice)) Days where "Visit Day"(Line) during day of Days )

// ============================================================== 3. The claims

define "Measurement Period Dates":
  Interval[date from start of "Measurement Period", date from end of "Measurement Period"]

define "Hospice Claims":
  [ExplanationOfBenefit] Claim
    where Claim.status = 'active'
      and Claim.use = 'claim'
      and Claim.type ~ "Institutional claim"
      and exists (Claim.item Line where Line.revenue ~ "Hospice level of care")

// Claims are assigned to the period by their through date.
define "Claims In Period":
  "Hospice Claims" Claim
    where "Through Date"(Claim) during day of "Measurement Period Dates"

// Inpatient claims that touch or overlap are one hospitalization. A hospice's own inpatient
// claim is not a hospital stay.
define "Hospitalizations":
  collapse (
    [ExplanationOfBenefit] Claim
      where Claim.status = 'active'
        and Claim.use = 'claim'
        and Claim.type ~ "Institutional claim"
        and Claim.subType ~ "Inpatient claim"
        and "Is Hospital Bill Or Unstated"(Claim)
        and not exists (Claim.item Line where Line.revenue ~ "Hospice level of care")
        and "From Date"(Claim) on or before day of "Through Date"(Claim)
      return Interval["From Date"(Claim), "Through Date"(Claim)]
  )

// Skilled nursing claims are also inpatient institutional claims. Hospital inpatient bills are
// type 11x, written with or without a leading zero. The last digit can be any.
define function "Is Hospital Bill Or Unstated"(claim FHIR.ExplanationOfBenefit):
  not exists (
    claim.supportingInfo Info
      where Info.category ~ "Type of bill"
        and exists (
          Info.code.coding Coding
            where Coding.system.value = 'https://www.nubc.org/CodeSystem/TypeOfBill'
              and not StartsWith(Coding.code.value, '011')
              and not StartsWith(Coding.code.value, '11')
        )
  )

// The date of death on the patient record, or the end of the hospice claim that shows the death.
define "Date Of Death":
  Coalesce(
    date from (Patient.deceased as FHIR.dateTime).value,
    Max(
      "Hospice Claims" Claim
        where exists (Claim.supportingInfo Info where Info.category ~ "Discharge status" and Info.code ~ "Died in hospice care")
        return "Through Date"(Claim)
    )
  )

define "Final Three Days":
  if "Date Of Death" is null then null
    else Interval["Date Of Death" - 2 days, "Date Of Death"]

// ===================================================== 4. Stays and gaps

// Days billed by one hospice without a break, in the claims of the period, where the last of
// those days is on this claim. Null when the stay goes on in a later claim.
define function "Stay Ending On"(claim FHIR.ExplanationOfBenefit):
  First(
    ( collapse flatten (
        "Claims In Period" Other
          where "Hospice Key"(Other) = "Hospice Key"(claim)
          return all "Care Days"(Other)
      ) ) Stay
      where exists ( ("Care Days"(claim)) Days where end of Days same day as end of Stay )
  )

// Days with a skilled nursing visit, and days of continuous home care or general inpatient care,
// which are taken to include one. A line with no date cannot show nursing on any day.
define function "Nursing Days"(hospice String):
  collapse flatten (
    "Claims In Period" Claim
      where "Hospice Key"(Claim) = hospice
      return all (
        Claim.item Line
          where ("Is Skilled Nursing"(Line) and "Visit Day"(Line) is not null)
            or (Line.revenue ~ "Continuous home care or general inpatient care" and "First Day"(Line) is not null)
          return if "Is Skilled Nursing"(Line) then Interval["Visit Day"(Line), "Visit Day"(Line)] else "Days Billed"(Line)
      )
  )

// A run of days without nursing starts on the first day of the stay or on the day after nursing.
define function "Has Eight Days Without Nursing"(stay Interval<Date>, nursing List<Interval<Date>>):
  exists (
    ( { start of stay } union (nursing Days return (end of Days) + 1 day) ) FirstDay
      where FirstDay on or after day of start of stay
        and FirstDay + 7 days on or before day of end of stay
        and not exists (nursing Days where Days overlaps day of Interval[FirstDay, FirstDay + 7 days])
  )

// ============================================ 5. Live discharges and what follows

// Days billed by any hospice, up to and including the day of this discharge. Later days are cut
// off, because another hospice can bill from the same day on.
define function "Lifetime Hospice Days"(discharge FHIR.ExplanationOfBenefit):
  "Total Days"(
    ( flatten ("Hospice Claims" Claim return all "Care Days"(Claim)) ) Days
      where start of Days on or before day of "Through Date"(discharge)
      return all Days intersect Interval[start of Days, "Through Date"(discharge)]
  )

// Claims that start hospice care. A claim that takes over from one that ended the same day or the
// day before, with the patient still in care or moved to another hospice, is not a new admission.
define "Hospice Admissions":
  "Hospice Claims" Claim
    where not exists (
      "Hospice Claims" Earlier
        where Earlier.id != Claim.id
          and difference in days between "Through Date"(Earlier) and "From Date"(Claim) between 0 and 1
          and exists (Earlier.supportingInfo Info where Info.category ~ "Discharge status" and Info.code ~ "Still in hospice care")
    )

// The same day, or one or two days later.
define function "Follows Within Two Days"(later Date, earlier Date):
  difference in days between earlier and later between 0 and 2

// ============================================================ 6. Claim lines

define function "Is Skilled Nursing"(line FHIR.ExplanationOfBenefit.Item):
  "Has Revenue Category"(line, '055')

define function "Is Medical Social Services"(line FHIR.ExplanationOfBenefit.Item):
  "Has Revenue Category"(line, '056')

// The specification writes 055x and 056x: any fourth digit in the category.
define function "Has Revenue Category"(line FHIR.ExplanationOfBenefit.Item, category String):
  exists (
    line.revenue.coding Coding
      where Coding.system.value = 'https://www.nubc.org/CodeSystem/RevenueCodes'
        and StartsWith(Coding.code.value, category)
  )

define function "Is Post-Mortem"(line FHIR.ExplanationOfBenefit.Item):
  exists (line.modifier Modifier where Modifier ~ "Post-mortem modifier")

define function "Care Days"(claim FHIR.ExplanationOfBenefit):
  claim.item Line
    where Line.revenue ~ "Hospice level of care"
      and "First Day"(Line) is not null
    return "Days Billed"(Line)

// A level of care line is dated on its first day and its units are days. Continuous home
// care is the exception: each day has its own line and the units are 15 minutes.
define function "Days Billed"(line FHIR.ExplanationOfBenefit.Item):
  Interval["First Day"(line),
    case
      when line.revenue ~ "Continuous home care" then "First Day"(line)
      when line.quantity.value >= 1 then "First Day"(line) + System.Quantity { value: line.quantity.value.value - 1, unit: 'days' }
      else Coalesce(date from (line.serviced as FHIR.Period)."end".value, "First Day"(line))
    end]

define function "First Day"(line FHIR.ExplanationOfBenefit.Item):
  Coalesce(
    (line.serviced as FHIR.date).value,
    date from (line.serviced as FHIR.Period)."start".value
  )

// A visit that crosses midnight is dated on the day it ended.
define function "Visit Day"(line FHIR.ExplanationOfBenefit.Item):
  Coalesce(
    (line.serviced as FHIR.date).value,
    date from (line.serviced as FHIR.Period)."end".value,
    date from (line.serviced as FHIR.Period)."start".value
  )

// ================================================================== 7. Dates

define function "From Date"(claim FHIR.ExplanationOfBenefit):
  date from claim.billablePeriod."start".value

define function "Through Date"(claim FHIR.ExplanationOfBenefit):
  date from claim.billablePeriod."end".value

define function "Hospice Key"(claim FHIR.ExplanationOfBenefit):
  Coalesce(claim.provider.reference.value, claim.provider.identifier.value.value, '')

define function "Days In"(span Interval<Date>):
  (difference in days between start of span and end of span) + 1

// Each day counts once, however many lines or claims bill it.
define function "Total Days"(spans List<Interval<Date>>):
  Coalesce(Sum((collapse spans) Span return all "Days In"(Span)), 0)

// January 2, 2000 was a Sunday, so the remainder is 0 on Sundays and 6 on Saturdays.
define function "Is Weekend"(visitDay Date):
  (difference in days between @2000-01-02 and visitDay) mod 7 in { 0, 6 }
