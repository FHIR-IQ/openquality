library UrologySurgeryCenterHospitalVisits version '0.1.0'

// Computed from Medicare claims. HospitalVisitsAfterProcedure finds the procedures and the hospital
// visits, and holds the rules that the five CMS measures of this kind share.
using FHIR version '4.0.1'

include FHIRHelpers version '4.4.000' called FHIRHelpers
include HospitalVisitsAfterProcedure version '0.1.0' called Visits

parameter "Measurement Period" Interval<DateTime>

context Patient

// ---- Populations. Each one is a list of procedures, one professional claim for each date. ----

define "Initial Population":
  "Qualifying Procedures" Claim
    where "Procedure Date"(Claim) in "Performance Period"

define "Denominator":
  "Initial Population"

define "Denominator Exclusions":
  "Initial Population" Claim
    where "Is Excluded"("Procedure Date"(Claim))

define "Numerator":
  ("Initial Population" except "Denominator Exclusions") Claim
    where Visits."Had Unplanned Visit"(
      "Procedure Date"(Claim),
      Visits."Follow-Up"("Procedure Date"(Claim), "Index Procedure Dates"),
      'surgery'
    )

define "Performance Period":
  Interval[date from start of "Measurement Period", date from end of "Measurement Period"]

// ---- Procedures ----

// Also those outside the performance period, because the next procedure ends the follow-up of the one before.
define "Qualifying Procedures":
  Visits."Surgical Center Procedures"("Urology Procedures")

// Only these share the hospital visits between them. An excluded procedure takes no visit from another.
define "Index Procedure Dates":
  "Qualifying Procedures" Claim
    where not "Is Excluded"("Procedure Date"(Claim))
    return "Procedure Date"(Claim)

define function "Procedure Date"(claim FHIR.ExplanationOfBenefit):
  Visits."Surgical Center Date"(claim, "Urology Procedures")

// A patient who died before day 7 is kept without the full 7 days of enrollment.
define function "Is Excluded"(procedureDate Date):
  not Visits."Was Fee-For-Service After"(procedureDate)
    and not Visits."Died Within Seven Days"(procedureDate)

// ---- Code list: the data dictionary for payment year 2027, the cohort table. 227 CPT codes. ----

define "Urology Procedures":
  ' 50562 50590 50592 50593 50688 50727 50947 50948 51020 51030 51040 51045 51050 51065 51080 51500 51520 
 51535 51880 51992 52001 52005 52010 52214 52224 52234 52235 52240 52250 52260 52265 52270 52275 52276 
 52277 52281 52282 52283 52284 52285 52287 52290 52300 52301 52305 52310 52315 52317 52318 52320 52325 
 52327 52330 52332 52341 52342 52343 52344 52345 52346 52352 52353 52354 52355 52356 52400 52402 52450 
 52500 52601 52630 52640 52647 52648 52649 52700 53000 53010 53040 53060 53080 53085 53210 53215 53220 
 53230 53235 53240 53250 53260 53265 53270 53275 53400 53405 53410 53420 53425 53430 53431 53440 53442 
 53444 53445 53446 53447 53449 53450 53451 53452 53460 53502 53505 53510 53515 53520 53850 53852 53854 
 53860 54000 54001 54015 54050 54055 54056 54057 54060 54065 54105 54110 54111 54112 54115 54120 54160 
 54161 54162 54163 54164 54200 54205 54300 54304 54308 54312 54316 54318 54322 54324 54326 54328 54340 
 54344 54348 54352 54360 54380 54385 54400 54401 54405 54406 54408 54410 54415 54416 54420 54435 54437 
 54440 54505 54512 54520 54522 54530 54550 54560 54600 54620 54640 54650 54660 54670 54680 54690 54692 
 54700 54830 54840 54860 54861 54865 54900 54901 55040 55041 55060 55100 55110 55120 55150 55175 55180 
 55200 55250 55400 55500 55520 55530 55535 55550 55600 55680 55705 55706 55720 55725 55860 55873 55875 
 55880 57220 57287 57288 57310 57320 '
