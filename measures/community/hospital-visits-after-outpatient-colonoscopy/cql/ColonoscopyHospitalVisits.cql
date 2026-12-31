library ColonoscopyHospitalVisits version '0.1.0'

// Computed from Medicare claims. HospitalVisitsAfterProcedure finds the procedures and the hospital
// visits, and holds the rules that the five CMS measures of this kind share.
using FHIR version '4.0.1'

include FHIRHelpers version '4.4.000' called FHIRHelpers
include MedicareClaims version '0.1.0' called Claims
include HospitalVisitsAfterProcedure version '0.1.0' called Visits

parameter "Measurement Period" Interval<DateTime>

context Patient

// ---- Populations. Each one is a list of colonoscopies, one professional claim for each date. ----

define "Initial Population":
  (Visits."Surgical Center Procedures"("Colonoscopies")) Claim
    where "Colonoscopy Date"(Claim) in "Performance Period"
      and not ("Colonoscopy Date"(Claim) in "Dates Of High-Risk Colonoscopy Or Colectomy")

define "Denominator":
  "Initial Population"

define "Denominator Exclusions":
  "Initial Population" Claim
    where not Visits."Was Fee-For-Service After"("Colonoscopy Date"(Claim))
      or "Colonoscopy Date"(Claim) in "Dates Of High-Risk Upper Endoscopy"
      or "Had Bowel Inflammation"(Claim)
      or "Was Followed By Another Colonoscopy"("Colonoscopy Date"(Claim))

define "Numerator":
  ("Initial Population" except "Denominator Exclusions") Claim
    where Visits."Had Unplanned Visit"(
      "Colonoscopy Date"(Claim),
      Visits."Seven Days From"("Colonoscopy Date"(Claim)),
      'colonoscopy'
    )

define "Performance Period":
  Interval[date from start of "Measurement Period", date from end of "Measurement Period"]

define function "Colonoscopy Date"(claim FHIR.ExplanationOfBenefit):
  Visits."Surgical Center Date"(claim, "Colonoscopies")

// ---- Exclusions ----

define "Outpatient Claims":
  Claims."Professional Claims" union Claims."Outpatient Institutional Claims"

define "Dates Of High-Risk Colonoscopy Or Colectomy":
  Visits."Dates Billed"("Outpatient Claims", "High-Risk Colonoscopies And Colectomies")

define "Dates Of High-Risk Upper Endoscopy":
  Visits."Dates Billed"("Outpatient Claims", "High-Risk Upper Endoscopies")

// The later one must have a code of the cohort list and no high-risk code for its date, because the
// report calls it the index procedure of the two.
define function "Was Followed By Another Colonoscopy"(onDate Date):
  exists (
    "Outpatient Colonoscopy Dates" Later
      where difference in days between onDate and Later between 1 and 7
        and not (Later in "Dates Of High-Risk Colonoscopy Or Colectomy")
  )

// In a surgical center, a hospital outpatient department or an office.
define "Outpatient Colonoscopy Dates":
  Visits."Dates Billed"(Claims."Outpatient Institutional Claims", "Colonoscopies")
    union (
      (Visits."Procedure Claims"("Colonoscopies", "Outpatient Places")) Next
        return Visits."Procedure Date"(Next, "Colonoscopies", "Outpatient Places")
    )

define "Outpatient Places":
  { '11', '19', '22', '24' }

// Inflammatory bowel disease or diverticulitis, in any position: on a claim that ended in the year before
// the colonoscopy or on its date, on the colonoscopy claim, or on a claim for a hospital visit within 7 days.
define function "Had Bowel Inflammation"(claim FHIR.ExplanationOfBenefit):
  exists (
    "Claims With Bowel Inflammation" Earlier
      where ( Earlier.id = claim.id
        or Claims."Claim End Date"(Earlier) in Interval["Colonoscopy Date"(claim) - 1 year, "Colonoscopy Date"(claim)] )
  )
    or exists (
      (Visits."Claims For Hospital Visits"(Visits."Seven Days From"("Colonoscopy Date"(claim)))) Visit
        where "Has Bowel Inflammation"(Visit)
    )

define "Claims With Bowel Inflammation":
  Claims."Active Claims" Claim
    where "Has Bowel Inflammation"(Claim)
    return all Claim

define function "Has Bowel Inflammation"(claim FHIR.ExplanationOfBenefit):
  exists (
    ( Claims."Principal Diagnosis Codes"(claim) union Claims."Secondary Diagnosis Codes"(claim) )
      intersect ( "Inflammatory Bowel Disease" union "Diverticulitis" )
  )

// ---- Code lists: the data dictionary for payment year 2027, tables 1 and 2 ----

define "Colonoscopies":
  ' 45378 45380 45381 45384 45385 45388 G0105 G0121 '

define "High-Risk Colonoscopies And Colectomies":
  ' 44150 44151 44155 44156 44157 44158 44210 44211 44212 44388 44389 44390 44391 44392 44394 44401 44402 
 44403 44404 44405 44406 44407 44408 45379 45382 45386 45389 45390 45391 45393 45398 45399 G6019 G6020 
 G6025 '

define "High-Risk Upper Endoscopies":
  ' 43180 43204 43205 43210 43212 43215 43216 43217 43227 43229 43231 43232 43237 43238 43240 43241 43242 
 43243 43244 43245 43246 43247 43250 43251 43255 43257 43259 43266 43270 43290 43291 '

// codes: icd-10-cm
define "Inflammatory Bowel Disease":
  {
    'K5000', 'K50011', 'K50012', 'K50013', 'K50014', 'K50018', 'K50019', 'K5010', 'K50111', 'K50112',
    'K50113', 'K50114', 'K50118', 'K50119', 'K5080', 'K50811', 'K50812', 'K50813', 'K50814', 'K50818',
    'K50819', 'K5090', 'K50911', 'K50912', 'K50913', 'K50914', 'K50918', 'K50919', 'K5100', 'K51011',
    'K51012', 'K51013', 'K51014', 'K51018', 'K51019', 'K5120', 'K51211', 'K51212', 'K51213', 'K51214',
    'K51218', 'K51219', 'K5130', 'K51311', 'K51312', 'K51313', 'K51314', 'K51318', 'K51319', 'K5140',
    'K51411', 'K51412', 'K51413', 'K51414', 'K51418', 'K51419', 'K5150', 'K51511', 'K51512', 'K51513',
    'K51514', 'K51518', 'K51519', 'K5180', 'K51811', 'K51812', 'K51813', 'K51814', 'K51818', 'K51819',
    'K5190', 'K51911', 'K51912', 'K51913', 'K51914', 'K51918', 'K51919'
  }

// codes: icd-10-cm
define "Diverticulitis":
  {
    'K5720', 'K5721', 'K5732', 'K5733', 'K5740', 'K5741', 'K5752', 'K5753', 'K5780', 'K5781', 'K5792',
    'K5793'
  }
