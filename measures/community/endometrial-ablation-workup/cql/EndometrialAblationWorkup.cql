library EndometrialAblationWorkup version '0.1.0'

using QICore version '6.0.0'

include FHIRHelpers version '4.4.000' called FHIRHelpers
include QICoreCommon version '4.0.000' called QICoreCommon

codesystem "CPT": 'http://www.ama-assn.org/go/cpt'
codesystem "HCPCS": 'http://www.cms.gov/Medicare/Coding/HCPCSReleaseCodeSets'
codesystem "ICD10PCS": 'http://www.cms.gov/Medicare/Coding/ICD10'

// Endometrial ablation
code "CPT 58353": '58353' from "CPT"
code "CPT 58356": '58356' from "CPT"
code "CPT 58563": '58563' from "CPT"
code "Destruction of endometrium, open approach": '0U5B0ZZ' from "ICD10PCS"
code "Destruction of endometrium, percutaneous approach": '0U5B3ZZ' from "ICD10PCS"
code "Destruction of endometrium, percutaneous endoscopic approach": '0U5B4ZZ' from "ICD10PCS"
code "Destruction of endometrium, via natural or artificial opening": '0U5B7ZZ' from "ICD10PCS"
code "Destruction of endometrium, via natural or artificial opening endoscopic": '0U5B8ZZ' from "ICD10PCS"

// Quality data codes, each a statement about the 12 months before the index date
code "Prior ablation reported": 'G9822' from "HCPCS"
code "Sampling or hysteroscopy with biopsy and results reported": 'G9823' from "HCPCS"
code "Sampling or hysteroscopy with biopsy and results reported as not documented": 'G9824' from "HCPCS"

parameter "Measurement Period" Interval<DateTime>

context Patient

define "Initial Population":
  AgeInYearsAt("Index Date") >= 18

define "Denominator":
  "Initial Population"

define "Denominator Exclusions":
  "Has Ablation in 12 Months Before Index Date"
    or "Has Prior Ablation Reported"

define "Numerator":
  "Has Workup With Results Reported"

// The first endometrial ablation in the measurement period sets the index date.
define "Index Date":
  Min("Endometrial Ablation Dates" AblationDate
      where AblationDate during day of "Measurement Period"
  )

// From the day 12 months before the index date up to, not including, the index date.
define "12 Months Before Index Date":
  if "Index Date" is null then null
    else Interval["Index Date" - 12 months, "Index Date" )

define "Has Ablation in 12 Months Before Index Date":
  exists ( "Endometrial Ablation Dates" AblationDate
      where AblationDate during day of "12 Months Before Index Date"
  )

define "Has Prior Ablation Reported":
  exists ( [Procedure: "Prior ablation reported"] Report
      where Report.isReportedForIndexAblation ( )
  )

define "Has Workup With Results Reported":
  exists ( [Procedure: "Sampling or hysteroscopy with biopsy and results reported"] Report
      where Report.isReportedForIndexAblation ( )
  )

// Not a population. False in a denominator patient means the specification's
// "data completeness" test is not met for that patient.
define "Has Performance Reported":
  "Has Workup With Results Reported"
    or exists ( [Procedure: "Sampling or hysteroscopy with biopsy and results reported as not documented"] Report
        where Report.isReportedForIndexAblation ( )
    )

define "Endometrial Ablations":
  ( [Procedure: "CPT 58353"]
    union [Procedure: "CPT 58356"]
    union [Procedure: "CPT 58563"]
    union [Procedure: "Destruction of endometrium, open approach"]
    union [Procedure: "Destruction of endometrium, percutaneous approach"]
    union [Procedure: "Destruction of endometrium, percutaneous endoscopic approach"]
    union [Procedure: "Destruction of endometrium, via natural or artificial opening"]
    union [Procedure: "Destruction of endometrium, via natural or artificial opening endoscopic"] ) Ablation
    where Ablation.status = 'completed'
      and Ablation.performed is not null

define "Endometrial Ablation Dates":
  "Endometrial Ablations" Ablation
    return date from start of Ablation.performed.toInterval ( )

define fluent function isReportedForIndexAblation(Report Procedure):
  Report.status = 'completed'
    and Report.performed is not null
    and date from start of Report.performed.toInterval ( ) same day as "Index Date"
