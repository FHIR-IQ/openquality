library HospiceVisitsLastDaysOfLife version '0.1.0'

// Medicare hospice claims are read as ExplanationOfBenefit, in the shape of the
// CARIN Blue Button Institutional profiles. QI-Core has no profile for that type.
using FHIR version '4.0.1'

include FHIRHelpers version '4.4.000' called FHIRHelpers

codesystem "ClaimType": 'http://terminology.hl7.org/CodeSystem/claim-type'
codesystem "C4BBSupportingInfoType": 'http://hl7.org/fhir/us/carin-bb/CodeSystem/C4BBSupportingInfoType'
codesystem "NUBCDischargeStatus": 'https://www.nubc.org/CodeSystem/PatDischargeStatus'
codesystem "NUBCRevenueCodes": 'https://www.nubc.org/CodeSystem/RevenueCodes'
codesystem "HCPCS": 'http://www.cms.gov/Medicare/Coding/HCPCSReleaseCodeSets'
// CARIN Blue Button writes the same HCPCS code system with https.
codesystem "HCPCSCARIN": 'https://www.cms.gov/Medicare/Coding/HCPCSReleaseCodeSets'

code "Institutional claim": 'institutional' from "ClaimType"
code "Admission period": 'admissionperiod' from "C4BBSupportingInfoType"
code "Discharge status": 'discharge-status' from "C4BBSupportingInfoType"

// The three hospice discharge statuses for a patient who died.
code "Discharge status 40": '40' from "NUBCDischargeStatus"
code "Discharge status 41": '41' from "NUBCDischargeStatus"
code "Discharge status 42": '42' from "NUBCDischargeStatus"
concept "Died in hospice care": { "Discharge status 40", "Discharge status 41", "Discharge status 42" }

// Hospice level of care lines.
code "Routine home care": '0651' from "NUBCRevenueCodes"
code "Continuous home care": '0652' from "NUBCRevenueCodes"
code "Inpatient respite care": '0655' from "NUBCRevenueCodes"
code "General inpatient care": '0656' from "NUBCRevenueCodes"
concept "Hospice level of care": { "Routine home care", "Continuous home care", "Inpatient respite care", "General inpatient care" }
concept "Inpatient level of care": { "Inpatient respite care", "General inpatient care" }

code "Social worker phone call": '0569' from "NUBCRevenueCodes"

code "RN visit G0299": 'G0299' from "HCPCS"
code "RN visit G0299 (CARIN)": 'G0299' from "HCPCSCARIN"
concept "RN visit": { "RN visit G0299", "RN visit G0299 (CARIN)" }
code "Social worker visit G0155": 'G0155' from "HCPCS"
code "Social worker visit G0155 (CARIN)": 'G0155' from "HCPCSCARIN"
concept "Social worker visit": { "Social worker visit G0155", "Social worker visit G0155 (CARIN)" }
code "Post-mortem modifier PM": 'PM' from "HCPCS"
code "Post-mortem modifier PM (CARIN)": 'PM' from "HCPCSCARIN"
concept "Post-mortem modifier": { "Post-mortem modifier PM", "Post-mortem modifier PM (CARIN)" }

parameter "Measurement Period" Interval<DateTime>

context Patient

define "Initial Population":
  "Death Claim" is not null

define "Denominator":
  "Initial Population"

define "Denominator Exclusions":
  "Enrolled Fewer Than Three Calendar Days"
    or "Higher Level Of Care In Final Three Days"

define "Numerator":
  Count("Final Days With A Qualifying Visit") >= 2

// ---- The stay that ended in death ----

define "Hospice Claims":
  [ExplanationOfBenefit] Claim
    where Claim.status = 'active'
      and Claim.use = 'claim'
      and Claim.type ~ "Institutional claim"
      and exists (Claim.item Line where Line.revenue ~ "Hospice level of care")

define "Death Claims":
  "Hospice Claims" Claim
    where exists (
        Claim.supportingInfo Info
          where Info.category ~ "Discharge status"
            and Info.code ~ "Died in hospice care"
      )
      and "Through Date"(Claim) in day of "Measurement Period Dates"

// Two claims can end on the same day. The lower id is used, so that the result
// does not depend on the order the claims arrive in. The latest day is found
// first, because engines differ on whether equal dates in a sort are a tie.
define "Death Claim":
  First(
    "Death Claims" Claim
      where "Through Date"(Claim) same day as Max("Death Claims" Each return all "Through Date"(Each))
      sort by id.value
  )

define "Measurement Period Dates":
  Interval[date from start of "Measurement Period", date from end of "Measurement Period"]

// The last claim of a hospice stay runs through the date of death.
define "Date Of Death":
  "Through Date"("Death Claim")

define "Final Three Days":
  Interval["Date Of Death" - 2 days, "Date Of Death"]

// CARIN's outpatient profile, the one that fits hospice claims, has no admission
// period. Without one, the first day billed in the stay is the admission date.
define "Admission Date":
  Coalesce(date from start of "Admission Period"("Death Claim"), "First Day Billed In The Stay")

// Monthly claims for one stay follow each other without a gap. The stay starts with
// the latest claim that has no claim by the same hospice covering the day before.
define "First Day Billed In The Stay":
  Max(
    "Claims From The Same Hospice" Claim
      where "From Date"(Claim) <= "Date Of Death"
        and not exists (
          "Claims From The Same Hospice" Earlier
            where "From Date"(Earlier) < "From Date"(Claim)
              and "Through Date"(Earlier) >= "From Date"(Claim) - 1 day
        )
      return "From Date"(Claim)
  )

// Claims are monthly, so the final three days can fall on two claims.
define "Claims From The Same Hospice":
  "Hospice Claims" Claim
    where Claim.id = "Death Claim".id
      or "Hospice Key"(Claim) = "Hospice Key"("Death Claim")

// ---- Exclusions ----

// The day of admission counts: admission two days before death is three calendar days.
define "Enrolled Fewer Than Three Calendar Days":
  "Admission Date" is not null
    and "Admission Date" after day of start of "Final Three Days"

define "Higher Level Of Care In Final Three Days":
  exists (
    "Claims From The Same Hospice" Claim
      where exists (
        Claim.item Line
          where ( Line.revenue ~ "Continuous home care"
              and "First Day"(Line) <= end of "Final Three Days"
              and "Last Day"(Line) >= start of "Final Three Days" )
            or ( Line.revenue ~ "Inpatient level of care"
              and "First Day"(Line) <= end of "Final Three Days"
              and ( "Last Day"(Line) >= start of "Final Three Days"
                  // The line is dated on its first day and its units are days.
                  or difference in days between "First Day"(Line) and start of "Final Three Days" < Line.quantity.value ) )
      )
  )

// ---- Visits ----

define "Final Days With A Qualifying Visit":
  distinct (
    flatten (
      "Claims From The Same Hospice" Claim
        return Claim.item Line
          where ( "Is Registered Nurse Visit"(Line) or "Is Social Worker Visit"(Line) )
            and not "Is Post-Mortem"(Line)
            and "Last Day"(Line) in day of "Final Three Days"
          return "Last Day"(Line)
    )
  )

define function "Is Registered Nurse Visit"(line FHIR.ExplanationOfBenefit.Item):
  "Has Revenue Category"(line, '055')
    and line.productOrService ~ "RN visit"

define function "Is Social Worker Visit"(line FHIR.ExplanationOfBenefit.Item):
  "Has Revenue Category"(line, '056')
    and not (line.revenue ~ "Social worker phone call")
    and line.productOrService ~ "Social worker visit"

define function "Is Post-Mortem"(line FHIR.ExplanationOfBenefit.Item):
  exists (line.modifier Modifier where Modifier ~ "Post-mortem modifier")

// The specification writes 055x and 056x: any fourth digit in the category.
define function "Has Revenue Category"(line FHIR.ExplanationOfBenefit.Item, category String):
  exists (
    line.revenue.coding Coding
      where Coding.system = 'https://www.nubc.org/CodeSystem/RevenueCodes'
        and StartsWith(Coding.code, category)
  )

// ---- Dates on a claim ----

define function "Admission Period"(claim FHIR.ExplanationOfBenefit):
  FHIRHelpers.ToInterval(
    First(claim.supportingInfo Info where Info.category ~ "Admission period").timing as FHIR.Period
  )

define function "From Date"(claim FHIR.ExplanationOfBenefit):
  date from claim.billablePeriod.start.value

define function "Through Date"(claim FHIR.ExplanationOfBenefit):
  date from Coalesce(claim.billablePeriod."end".value, end of "Admission Period"(claim))

define function "First Day"(line FHIR.ExplanationOfBenefit.Item):
  Coalesce(
    (line.serviced as FHIR.date).value,
    date from (line.serviced as FHIR.Period)."start".value
  )

// A visit that crosses midnight is dated on the day it ended.
define function "Last Day"(line FHIR.ExplanationOfBenefit.Item):
  Coalesce(
    (line.serviced as FHIR.date).value,
    date from (line.serviced as FHIR.Period)."end".value,
    date from (line.serviced as FHIR.Period)."start".value
  )

define function "Hospice Key"(claim FHIR.ExplanationOfBenefit):
  Coalesce(claim.provider.reference.value, claim.provider.identifier.value.value)
