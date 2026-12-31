library ContraceptiveCareAllWomen version '0.1.0'

// The measure is calculated from claims, read here as ExplanationOfBenefit in the shape of the
// CARIN Blue Button profiles. QI-Core has no profile for that type.
using FHIR version '4.0.1'

include FHIRHelpers version '4.4.000' called FHIRHelpers

codesystem "ICD10CM": 'http://hl7.org/fhir/sid/icd-10-cm'
codesystem "ICD10PCS": 'http://www.cms.gov/Medicare/Coding/ICD10'
codesystem "CPT": 'http://www.ama-assn.org/go/cpt'
codesystem "HCPCS": 'http://www.cms.gov/Medicare/Coding/HCPCSReleaseCodeSets'
codesystem "NDC": 'http://hl7.org/fhir/sid/ndc'

// The code lists come first, as CQL requires. The logic starts at "context Patient", near the end.

// ---- Code lists: tables CCW-A to CCW-F of the steward's 2025 code sets ----

// Unable to conceive for a reason other than contraception (CCW-A).
code "E28.310 Symptomatic premature menopause": 'E28.310' from "ICD10CM"
code "E28.319 Asymptomatic premature menopause": 'E28.319' from "ICD10CM"
code "E28.39 Other primary ovarian failure": 'E28.39' from "ICD10CM"
code "E89.40 Asymptomatic postprocedural ovarian failure": 'E89.40' from "ICD10CM"
code "E89.41 Symptomatic postprocedural ovarian failure": 'E89.41' from "ICD10CM"
code "N95.0 Postmenopausal bleeding": 'N95.0' from "ICD10CM"
code "N95.1 Menopausal and female climacteric states": 'N95.1' from "ICD10CM"
code "N95.2 Postmenopausal atrophic vaginitis": 'N95.2' from "ICD10CM"
code "N97.0 Female infertility associated with anovulation": 'N97.0' from "ICD10CM"
code "N97.1 Female infertility of tubal origin": 'N97.1' from "ICD10CM"
code "N97.2 Female infertility of uterine origin": 'N97.2' from "ICD10CM"
code "N97.8 Female infertility of other origin": 'N97.8' from "ICD10CM"
code "N97.9 Female infertility, unspecified": 'N97.9' from "ICD10CM"
code "Z31.83 Encounter for assisted reproductive fertility procedure cycle": 'Z31.83' from "ICD10CM"
code "Z78.0 Asymptomatic menopausal state": 'Z78.0' from "ICD10CM"
code "Z90.710 Acquired absence of both cervix and uterus": 'Z90.710' from "ICD10CM"
code "Z90.722 Acquired absence of ovaries, bilateral": 'Z90.722' from "ICD10CM"
code "0U520ZZ Destruction of Bilateral Ovaries, Open Approach": '0U520ZZ' from "ICD10PCS"
code "0U523ZZ Destruction of Bilateral Ovaries, Percutaneous Approach": '0U523ZZ' from "ICD10PCS"
code "0U524ZZ Destruction of Bilateral Ovaries, Percutaneous Endoscopic Approach": '0U524ZZ' from "ICD10PCS"
code "0U528ZZ Destruction of Bilateral Ovaries, Via Natural or Artificial Opening Endoscopic": '0U528ZZ' from "ICD10PCS"
code "0UT20ZZ Resection of Bilateral Ovaries, Open Approach": '0UT20ZZ' from "ICD10PCS"
code "0UT24ZZ Resection of Bilateral Ovaries, Percutaneous Endoscopic Approach": '0UT24ZZ' from "ICD10PCS"
code "0UT27ZZ Resection of Bilateral Ovaries, Via Natural or Artificial Opening": '0UT27ZZ' from "ICD10PCS"
code "0UT28ZZ Resection of Bilateral Ovaries, Via Natural or Artificial Opening Endoscopic": '0UT28ZZ' from "ICD10PCS"
code "0UT2FZZ Resection of Bilateral Ovaries, Via Natural or Artificial Opening With Percutaneous Endoscopic Assistance": '0UT2FZZ' from "ICD10PCS"
code "0UT90ZL Resection of Uterus, Supracervical, Open Approach": '0UT90ZL' from "ICD10PCS"
code "0UT90ZZ Resection of Uterus, Open Approach": '0UT90ZZ' from "ICD10PCS"
code "0UT94ZL Resection of Uterus, Supracervical, Percutaneous Endoscopic Approach": '0UT94ZL' from "ICD10PCS"
code "0UT94ZZ Resection of Uterus, Percutaneous Endoscopic Approach": '0UT94ZZ' from "ICD10PCS"
code "0UT97ZL Resection of Uterus, Supracervical, Via Natural or Artificial Opening": '0UT97ZL' from "ICD10PCS"
code "0UT97ZZ Resection of Uterus, Via Natural or Artificial Opening": '0UT97ZZ' from "ICD10PCS"
code "0UT98ZL Resection of Uterus, Supracervical, Via Natural or Artificial Opening Endoscopic": '0UT98ZL' from "ICD10PCS"
code "0UT98ZZ Resection of Uterus, Via Natural or Artificial Opening Endoscopic": '0UT98ZZ' from "ICD10PCS"
code "0UT9FZL Resection of Uterus, Supracervical, Via Natural or Artificial Opening With Percutaneous Endoscopic Assistance": '0UT9FZL' from "ICD10PCS"
code "0UT9FZZ Resection of Uterus, Via Natural or Artificial Opening With Percutaneous Endoscopic Assistance": '0UT9FZZ' from "ICD10PCS"
code "CPT 51925": '51925' from "CPT"
code "CPT 58150": '58150' from "CPT"
code "CPT 58152": '58152' from "CPT"
code "CPT 58180": '58180' from "CPT"
code "CPT 58200": '58200' from "CPT"
code "CPT 58210": '58210' from "CPT"
code "CPT 58240": '58240' from "CPT"
code "CPT 58260": '58260' from "CPT"
code "CPT 58262": '58262' from "CPT"
code "CPT 58263": '58263' from "CPT"
code "CPT 58267": '58267' from "CPT"
code "CPT 58270": '58270' from "CPT"
code "CPT 58275": '58275' from "CPT"
code "CPT 58280": '58280' from "CPT"
code "CPT 58285": '58285' from "CPT"
code "CPT 58290": '58290' from "CPT"
code "CPT 58291": '58291' from "CPT"
code "CPT 58292": '58292' from "CPT"
code "CPT 58294": '58294' from "CPT"
code "CPT 58541": '58541' from "CPT"
code "CPT 58542": '58542' from "CPT"
code "CPT 58543": '58543' from "CPT"
code "CPT 58544": '58544' from "CPT"
code "CPT 58548": '58548' from "CPT"
code "CPT 58550": '58550' from "CPT"
code "CPT 58552": '58552' from "CPT"
code "CPT 58553": '58553' from "CPT"
code "CPT 58554": '58554' from "CPT"
code "CPT 58570": '58570' from "CPT"
code "CPT 58571": '58571' from "CPT"
code "CPT 58572": '58572' from "CPT"
code "CPT 58573": '58573' from "CPT"
code "CPT 58575": '58575' from "CPT"
code "CPT 58943": '58943' from "CPT"
code "CPT 58950": '58950' from "CPT"
code "CPT 58951": '58951' from "CPT"
code "CPT 58952": '58952' from "CPT"
code "CPT 58953": '58953' from "CPT"
code "CPT 58954": '58954' from "CPT"
code "CPT 58956": '58956' from "CPT"
code "CPT 59525": '59525' from "CPT"
concept "Infecund": {
  "E28.310 Symptomatic premature menopause",
  "E28.319 Asymptomatic premature menopause",
  "E28.39 Other primary ovarian failure",
  "E89.40 Asymptomatic postprocedural ovarian failure",
  "E89.41 Symptomatic postprocedural ovarian failure",
  "N95.0 Postmenopausal bleeding",
  "N95.1 Menopausal and female climacteric states",
  "N95.2 Postmenopausal atrophic vaginitis",
  "N97.0 Female infertility associated with anovulation",
  "N97.1 Female infertility of tubal origin",
  "N97.2 Female infertility of uterine origin",
  "N97.8 Female infertility of other origin",
  "N97.9 Female infertility, unspecified",
  "Z31.83 Encounter for assisted reproductive fertility procedure cycle",
  "Z78.0 Asymptomatic menopausal state",
  "Z90.710 Acquired absence of both cervix and uterus",
  "Z90.722 Acquired absence of ovaries, bilateral",
  "0U520ZZ Destruction of Bilateral Ovaries, Open Approach",
  "0U523ZZ Destruction of Bilateral Ovaries, Percutaneous Approach",
  "0U524ZZ Destruction of Bilateral Ovaries, Percutaneous Endoscopic Approach",
  "0U528ZZ Destruction of Bilateral Ovaries, Via Natural or Artificial Opening Endoscopic",
  "0UT20ZZ Resection of Bilateral Ovaries, Open Approach",
  "0UT24ZZ Resection of Bilateral Ovaries, Percutaneous Endoscopic Approach",
  "0UT27ZZ Resection of Bilateral Ovaries, Via Natural or Artificial Opening",
  "0UT28ZZ Resection of Bilateral Ovaries, Via Natural or Artificial Opening Endoscopic",
  "0UT2FZZ Resection of Bilateral Ovaries, Via Natural or Artificial Opening With Percutaneous Endoscopic Assistance",
  "0UT90ZL Resection of Uterus, Supracervical, Open Approach",
  "0UT90ZZ Resection of Uterus, Open Approach",
  "0UT94ZL Resection of Uterus, Supracervical, Percutaneous Endoscopic Approach",
  "0UT94ZZ Resection of Uterus, Percutaneous Endoscopic Approach",
  "0UT97ZL Resection of Uterus, Supracervical, Via Natural or Artificial Opening",
  "0UT97ZZ Resection of Uterus, Via Natural or Artificial Opening",
  "0UT98ZL Resection of Uterus, Supracervical, Via Natural or Artificial Opening Endoscopic",
  "0UT98ZZ Resection of Uterus, Via Natural or Artificial Opening Endoscopic",
  "0UT9FZL Resection of Uterus, Supracervical, Via Natural or Artificial Opening With Percutaneous Endoscopic Assistance",
  "0UT9FZZ Resection of Uterus, Via Natural or Artificial Opening With Percutaneous Endoscopic Assistance",
  "CPT 51925",
  "CPT 58150",
  "CPT 58152",
  "CPT 58180",
  "CPT 58200",
  "CPT 58210",
  "CPT 58240",
  "CPT 58260",
  "CPT 58262",
  "CPT 58263",
  "CPT 58267",
  "CPT 58270",
  "CPT 58275",
  "CPT 58280",
  "CPT 58285",
  "CPT 58290",
  "CPT 58291",
  "CPT 58292",
  "CPT 58294",
  "CPT 58541",
  "CPT 58542",
  "CPT 58543",
  "CPT 58544",
  "CPT 58548",
  "CPT 58550",
  "CPT 58552",
  "CPT 58553",
  "CPT 58554",
  "CPT 58570",
  "CPT 58571",
  "CPT 58572",
  "CPT 58573",
  "CPT 58575",
  "CPT 58943",
  "CPT 58950",
  "CPT 58951",
  "CPT 58952",
  "CPT 58953",
  "CPT 58954",
  "CPT 58956",
  "CPT 59525"
}

// Pregnancy (CCW-B).
code "ICD-10-CM O09.00": 'O09.00' from "ICD10CM"
code "ICD-10-CM O09.01": 'O09.01' from "ICD10CM"
code "ICD-10-CM O09.02": 'O09.02' from "ICD10CM"
code "ICD-10-CM O09.03": 'O09.03' from "ICD10CM"
code "ICD-10-CM O09.10": 'O09.10' from "ICD10CM"
code "ICD-10-CM O09.11": 'O09.11' from "ICD10CM"
code "ICD-10-CM O09.12": 'O09.12' from "ICD10CM"
code "ICD-10-CM O09.13": 'O09.13' from "ICD10CM"
code "ICD-10-CM O09.211": 'O09.211' from "ICD10CM"
code "ICD-10-CM O09.212": 'O09.212' from "ICD10CM"
code "ICD-10-CM O09.213": 'O09.213' from "ICD10CM"
code "ICD-10-CM O09.219": 'O09.219' from "ICD10CM"
code "ICD-10-CM O09.291": 'O09.291' from "ICD10CM"
code "ICD-10-CM O09.292": 'O09.292' from "ICD10CM"
code "ICD-10-CM O09.293": 'O09.293' from "ICD10CM"
code "ICD-10-CM O09.299": 'O09.299' from "ICD10CM"
code "ICD-10-CM O09.30": 'O09.30' from "ICD10CM"
code "ICD-10-CM O09.31": 'O09.31' from "ICD10CM"
code "ICD-10-CM O09.32": 'O09.32' from "ICD10CM"
code "ICD-10-CM O09.33": 'O09.33' from "ICD10CM"
code "ICD-10-CM O09.40": 'O09.40' from "ICD10CM"
code "ICD-10-CM O09.41": 'O09.41' from "ICD10CM"
code "ICD-10-CM O09.42": 'O09.42' from "ICD10CM"
code "ICD-10-CM O09.43": 'O09.43' from "ICD10CM"
code "ICD-10-CM O09.511": 'O09.511' from "ICD10CM"
code "ICD-10-CM O09.512": 'O09.512' from "ICD10CM"
code "ICD-10-CM O09.513": 'O09.513' from "ICD10CM"
code "ICD-10-CM O09.519": 'O09.519' from "ICD10CM"
code "ICD-10-CM O09.521": 'O09.521' from "ICD10CM"
code "ICD-10-CM O09.522": 'O09.522' from "ICD10CM"
code "ICD-10-CM O09.523": 'O09.523' from "ICD10CM"
code "ICD-10-CM O09.529": 'O09.529' from "ICD10CM"
code "ICD-10-CM O09.611": 'O09.611' from "ICD10CM"
code "ICD-10-CM O09.612": 'O09.612' from "ICD10CM"
code "ICD-10-CM O09.613": 'O09.613' from "ICD10CM"
code "ICD-10-CM O09.619": 'O09.619' from "ICD10CM"
code "ICD-10-CM O09.621": 'O09.621' from "ICD10CM"
code "ICD-10-CM O09.622": 'O09.622' from "ICD10CM"
code "ICD-10-CM O09.623": 'O09.623' from "ICD10CM"
code "ICD-10-CM O09.629": 'O09.629' from "ICD10CM"
code "ICD-10-CM O09.70": 'O09.70' from "ICD10CM"
code "ICD-10-CM O09.71": 'O09.71' from "ICD10CM"
code "ICD-10-CM O09.72": 'O09.72' from "ICD10CM"
code "ICD-10-CM O09.73": 'O09.73' from "ICD10CM"
code "ICD-10-CM O09.811": 'O09.811' from "ICD10CM"
code "ICD-10-CM O09.812": 'O09.812' from "ICD10CM"
code "ICD-10-CM O09.813": 'O09.813' from "ICD10CM"
code "ICD-10-CM O09.819": 'O09.819' from "ICD10CM"
code "ICD-10-CM O09.821": 'O09.821' from "ICD10CM"
code "ICD-10-CM O09.822": 'O09.822' from "ICD10CM"
code "ICD-10-CM O09.823": 'O09.823' from "ICD10CM"
code "ICD-10-CM O09.829": 'O09.829' from "ICD10CM"
code "ICD-10-CM O09.891": 'O09.891' from "ICD10CM"
code "ICD-10-CM O09.892": 'O09.892' from "ICD10CM"
code "ICD-10-CM O09.893": 'O09.893' from "ICD10CM"
code "ICD-10-CM O09.899": 'O09.899' from "ICD10CM"
code "ICD-10-CM O09.90": 'O09.90' from "ICD10CM"
code "ICD-10-CM O09.91": 'O09.91' from "ICD10CM"
code "ICD-10-CM O09.92": 'O09.92' from "ICD10CM"
code "ICD-10-CM O09.93": 'O09.93' from "ICD10CM"
code "ICD-10-CM O09.A0": 'O09.A0' from "ICD10CM"
code "ICD-10-CM O09.A1": 'O09.A1' from "ICD10CM"
code "ICD-10-CM O09.A2": 'O09.A2' from "ICD10CM"
code "ICD-10-CM O09.A3": 'O09.A3' from "ICD10CM"
code "ICD-10-CM O10.011": 'O10.011' from "ICD10CM"
code "ICD-10-CM O10.012": 'O10.012' from "ICD10CM"
code "ICD-10-CM O10.013": 'O10.013' from "ICD10CM"
code "ICD-10-CM O10.019": 'O10.019' from "ICD10CM"
code "ICD-10-CM O10.111": 'O10.111' from "ICD10CM"
code "ICD-10-CM O10.112": 'O10.112' from "ICD10CM"
code "ICD-10-CM O10.113": 'O10.113' from "ICD10CM"
code "ICD-10-CM O10.119": 'O10.119' from "ICD10CM"
code "ICD-10-CM O10.211": 'O10.211' from "ICD10CM"
code "ICD-10-CM O10.212": 'O10.212' from "ICD10CM"
code "ICD-10-CM O10.213": 'O10.213' from "ICD10CM"
code "ICD-10-CM O10.219": 'O10.219' from "ICD10CM"
code "ICD-10-CM O10.311": 'O10.311' from "ICD10CM"
code "ICD-10-CM O10.312": 'O10.312' from "ICD10CM"
code "ICD-10-CM O10.313": 'O10.313' from "ICD10CM"
code "ICD-10-CM O10.319": 'O10.319' from "ICD10CM"
code "ICD-10-CM O10.411": 'O10.411' from "ICD10CM"
code "ICD-10-CM O10.412": 'O10.412' from "ICD10CM"
code "ICD-10-CM O10.413": 'O10.413' from "ICD10CM"
code "ICD-10-CM O10.419": 'O10.419' from "ICD10CM"
code "ICD-10-CM O10.911": 'O10.911' from "ICD10CM"
code "ICD-10-CM O10.912": 'O10.912' from "ICD10CM"
code "ICD-10-CM O10.913": 'O10.913' from "ICD10CM"
code "ICD-10-CM O10.919": 'O10.919' from "ICD10CM"
code "ICD-10-CM O11.1": 'O11.1' from "ICD10CM"
code "ICD-10-CM O11.2": 'O11.2' from "ICD10CM"
code "ICD-10-CM O11.3": 'O11.3' from "ICD10CM"
code "ICD-10-CM O11.9": 'O11.9' from "ICD10CM"
code "ICD-10-CM O12.00": 'O12.00' from "ICD10CM"
code "ICD-10-CM O12.01": 'O12.01' from "ICD10CM"
code "ICD-10-CM O12.02": 'O12.02' from "ICD10CM"
code "ICD-10-CM O12.03": 'O12.03' from "ICD10CM"
code "ICD-10-CM O12.10": 'O12.10' from "ICD10CM"
code "ICD-10-CM O12.11": 'O12.11' from "ICD10CM"
code "ICD-10-CM O12.12": 'O12.12' from "ICD10CM"
code "ICD-10-CM O12.13": 'O12.13' from "ICD10CM"
code "ICD-10-CM O12.20": 'O12.20' from "ICD10CM"
code "ICD-10-CM O12.21": 'O12.21' from "ICD10CM"
code "ICD-10-CM O12.22": 'O12.22' from "ICD10CM"
code "ICD-10-CM O12.23": 'O12.23' from "ICD10CM"
code "ICD-10-CM O13.1": 'O13.1' from "ICD10CM"
code "ICD-10-CM O13.2": 'O13.2' from "ICD10CM"
code "ICD-10-CM O13.3": 'O13.3' from "ICD10CM"
code "ICD-10-CM O13.9": 'O13.9' from "ICD10CM"
code "ICD-10-CM O14.00": 'O14.00' from "ICD10CM"
code "ICD-10-CM O14.02": 'O14.02' from "ICD10CM"
code "ICD-10-CM O14.03": 'O14.03' from "ICD10CM"
code "ICD-10-CM O14.10": 'O14.10' from "ICD10CM"
code "ICD-10-CM O14.12": 'O14.12' from "ICD10CM"
code "ICD-10-CM O14.13": 'O14.13' from "ICD10CM"
code "ICD-10-CM O14.20": 'O14.20' from "ICD10CM"
code "ICD-10-CM O14.22": 'O14.22' from "ICD10CM"
code "ICD-10-CM O14.23": 'O14.23' from "ICD10CM"
code "ICD-10-CM O14.90": 'O14.90' from "ICD10CM"
code "ICD-10-CM O14.92": 'O14.92' from "ICD10CM"
code "ICD-10-CM O14.93": 'O14.93' from "ICD10CM"
code "ICD-10-CM O15.00": 'O15.00' from "ICD10CM"
code "ICD-10-CM O15.02": 'O15.02' from "ICD10CM"
code "ICD-10-CM O15.03": 'O15.03' from "ICD10CM"
code "ICD-10-CM O15.9": 'O15.9' from "ICD10CM"
code "ICD-10-CM O16.1": 'O16.1' from "ICD10CM"
code "ICD-10-CM O16.2": 'O16.2' from "ICD10CM"
code "ICD-10-CM O16.3": 'O16.3' from "ICD10CM"
code "ICD-10-CM O16.9": 'O16.9' from "ICD10CM"
code "ICD-10-CM O20.0": 'O20.0' from "ICD10CM"
code "ICD-10-CM O20.8": 'O20.8' from "ICD10CM"
code "ICD-10-CM O20.9": 'O20.9' from "ICD10CM"
code "ICD-10-CM O21.0": 'O21.0' from "ICD10CM"
code "ICD-10-CM O21.1": 'O21.1' from "ICD10CM"
code "ICD-10-CM O21.2": 'O21.2' from "ICD10CM"
code "ICD-10-CM O21.8": 'O21.8' from "ICD10CM"
code "ICD-10-CM O21.9": 'O21.9' from "ICD10CM"
code "ICD-10-CM O22.00": 'O22.00' from "ICD10CM"
code "ICD-10-CM O22.01": 'O22.01' from "ICD10CM"
code "ICD-10-CM O22.02": 'O22.02' from "ICD10CM"
code "ICD-10-CM O22.03": 'O22.03' from "ICD10CM"
code "ICD-10-CM O22.10": 'O22.10' from "ICD10CM"
code "ICD-10-CM O22.11": 'O22.11' from "ICD10CM"
code "ICD-10-CM O22.12": 'O22.12' from "ICD10CM"
code "ICD-10-CM O22.13": 'O22.13' from "ICD10CM"
code "ICD-10-CM O22.20": 'O22.20' from "ICD10CM"
code "ICD-10-CM O22.21": 'O22.21' from "ICD10CM"
code "ICD-10-CM O22.22": 'O22.22' from "ICD10CM"
code "ICD-10-CM O22.23": 'O22.23' from "ICD10CM"
code "ICD-10-CM O22.30": 'O22.30' from "ICD10CM"
code "ICD-10-CM O22.31": 'O22.31' from "ICD10CM"
code "ICD-10-CM O22.32": 'O22.32' from "ICD10CM"
code "ICD-10-CM O22.33": 'O22.33' from "ICD10CM"
code "ICD-10-CM O22.40": 'O22.40' from "ICD10CM"
code "ICD-10-CM O22.41": 'O22.41' from "ICD10CM"
code "ICD-10-CM O22.42": 'O22.42' from "ICD10CM"
code "ICD-10-CM O22.43": 'O22.43' from "ICD10CM"
code "ICD-10-CM O22.50": 'O22.50' from "ICD10CM"
code "ICD-10-CM O22.51": 'O22.51' from "ICD10CM"
code "ICD-10-CM O22.52": 'O22.52' from "ICD10CM"
code "ICD-10-CM O22.53": 'O22.53' from "ICD10CM"
code "ICD-10-CM O22.8X1": 'O22.8X1' from "ICD10CM"
code "ICD-10-CM O22.8X2": 'O22.8X2' from "ICD10CM"
code "ICD-10-CM O22.8X3": 'O22.8X3' from "ICD10CM"
code "ICD-10-CM O22.8X9": 'O22.8X9' from "ICD10CM"
code "ICD-10-CM O22.90": 'O22.90' from "ICD10CM"
code "ICD-10-CM O22.91": 'O22.91' from "ICD10CM"
code "ICD-10-CM O22.92": 'O22.92' from "ICD10CM"
code "ICD-10-CM O22.93": 'O22.93' from "ICD10CM"
code "ICD-10-CM O23.00": 'O23.00' from "ICD10CM"
code "ICD-10-CM O23.01": 'O23.01' from "ICD10CM"
code "ICD-10-CM O23.02": 'O23.02' from "ICD10CM"
code "ICD-10-CM O23.03": 'O23.03' from "ICD10CM"
code "ICD-10-CM O23.10": 'O23.10' from "ICD10CM"
code "ICD-10-CM O23.11": 'O23.11' from "ICD10CM"
code "ICD-10-CM O23.12": 'O23.12' from "ICD10CM"
code "ICD-10-CM O23.13": 'O23.13' from "ICD10CM"
code "ICD-10-CM O23.20": 'O23.20' from "ICD10CM"
code "ICD-10-CM O23.21": 'O23.21' from "ICD10CM"
code "ICD-10-CM O23.22": 'O23.22' from "ICD10CM"
code "ICD-10-CM O23.23": 'O23.23' from "ICD10CM"
code "ICD-10-CM O23.30": 'O23.30' from "ICD10CM"
code "ICD-10-CM O23.31": 'O23.31' from "ICD10CM"
code "ICD-10-CM O23.32": 'O23.32' from "ICD10CM"
code "ICD-10-CM O23.33": 'O23.33' from "ICD10CM"
code "ICD-10-CM O23.40": 'O23.40' from "ICD10CM"
code "ICD-10-CM O23.41": 'O23.41' from "ICD10CM"
code "ICD-10-CM O23.42": 'O23.42' from "ICD10CM"
code "ICD-10-CM O23.43": 'O23.43' from "ICD10CM"
code "ICD-10-CM O23.511": 'O23.511' from "ICD10CM"
code "ICD-10-CM O23.512": 'O23.512' from "ICD10CM"
code "ICD-10-CM O23.513": 'O23.513' from "ICD10CM"
code "ICD-10-CM O23.519": 'O23.519' from "ICD10CM"
code "ICD-10-CM O23.521": 'O23.521' from "ICD10CM"
code "ICD-10-CM O23.522": 'O23.522' from "ICD10CM"
code "ICD-10-CM O23.523": 'O23.523' from "ICD10CM"
code "ICD-10-CM O23.529": 'O23.529' from "ICD10CM"
code "ICD-10-CM O23.591": 'O23.591' from "ICD10CM"
code "ICD-10-CM O23.592": 'O23.592' from "ICD10CM"
code "ICD-10-CM O23.593": 'O23.593' from "ICD10CM"
code "ICD-10-CM O23.599": 'O23.599' from "ICD10CM"
code "ICD-10-CM O23.90": 'O23.90' from "ICD10CM"
code "ICD-10-CM O23.91": 'O23.91' from "ICD10CM"
code "ICD-10-CM O23.92": 'O23.92' from "ICD10CM"
code "ICD-10-CM O23.93": 'O23.93' from "ICD10CM"
code "ICD-10-CM O24.011": 'O24.011' from "ICD10CM"
code "ICD-10-CM O24.012": 'O24.012' from "ICD10CM"
code "ICD-10-CM O24.013": 'O24.013' from "ICD10CM"
code "ICD-10-CM O24.019": 'O24.019' from "ICD10CM"
code "ICD-10-CM O24.111": 'O24.111' from "ICD10CM"
code "ICD-10-CM O24.112": 'O24.112' from "ICD10CM"
code "ICD-10-CM O24.113": 'O24.113' from "ICD10CM"
code "ICD-10-CM O24.119": 'O24.119' from "ICD10CM"
code "ICD-10-CM O24.311": 'O24.311' from "ICD10CM"
code "ICD-10-CM O24.312": 'O24.312' from "ICD10CM"
code "ICD-10-CM O24.313": 'O24.313' from "ICD10CM"
code "ICD-10-CM O24.319": 'O24.319' from "ICD10CM"
code "ICD-10-CM O24.410": 'O24.410' from "ICD10CM"
code "ICD-10-CM O24.414": 'O24.414' from "ICD10CM"
code "ICD-10-CM O24.415": 'O24.415' from "ICD10CM"
code "ICD-10-CM O24.419": 'O24.419' from "ICD10CM"
code "ICD-10-CM O24.811": 'O24.811' from "ICD10CM"
code "ICD-10-CM O24.812": 'O24.812' from "ICD10CM"
code "ICD-10-CM O24.813": 'O24.813' from "ICD10CM"
code "ICD-10-CM O24.819": 'O24.819' from "ICD10CM"
code "ICD-10-CM O24.911": 'O24.911' from "ICD10CM"
code "ICD-10-CM O24.912": 'O24.912' from "ICD10CM"
code "ICD-10-CM O24.913": 'O24.913' from "ICD10CM"
code "ICD-10-CM O24.919": 'O24.919' from "ICD10CM"
code "ICD-10-CM O25.10": 'O25.10' from "ICD10CM"
code "ICD-10-CM O25.11": 'O25.11' from "ICD10CM"
code "ICD-10-CM O25.12": 'O25.12' from "ICD10CM"
code "ICD-10-CM O25.13": 'O25.13' from "ICD10CM"
code "ICD-10-CM O26.00": 'O26.00' from "ICD10CM"
code "ICD-10-CM O26.01": 'O26.01' from "ICD10CM"
code "ICD-10-CM O26.02": 'O26.02' from "ICD10CM"
code "ICD-10-CM O26.03": 'O26.03' from "ICD10CM"
code "ICD-10-CM O26.10": 'O26.10' from "ICD10CM"
code "ICD-10-CM O26.11": 'O26.11' from "ICD10CM"
code "ICD-10-CM O26.12": 'O26.12' from "ICD10CM"
code "ICD-10-CM O26.13": 'O26.13' from "ICD10CM"
code "ICD-10-CM O26.20": 'O26.20' from "ICD10CM"
code "ICD-10-CM O26.21": 'O26.21' from "ICD10CM"
code "ICD-10-CM O26.22": 'O26.22' from "ICD10CM"
code "ICD-10-CM O26.23": 'O26.23' from "ICD10CM"
code "ICD-10-CM O26.30": 'O26.30' from "ICD10CM"
code "ICD-10-CM O26.31": 'O26.31' from "ICD10CM"
code "ICD-10-CM O26.32": 'O26.32' from "ICD10CM"
code "ICD-10-CM O26.33": 'O26.33' from "ICD10CM"
code "ICD-10-CM O26.40": 'O26.40' from "ICD10CM"
code "ICD-10-CM O26.41": 'O26.41' from "ICD10CM"
code "ICD-10-CM O26.42": 'O26.42' from "ICD10CM"
code "ICD-10-CM O26.43": 'O26.43' from "ICD10CM"
code "ICD-10-CM O26.50": 'O26.50' from "ICD10CM"
code "ICD-10-CM O26.51": 'O26.51' from "ICD10CM"
code "ICD-10-CM O26.52": 'O26.52' from "ICD10CM"
code "ICD-10-CM O26.53": 'O26.53' from "ICD10CM"
code "ICD-10-CM O26.611": 'O26.611' from "ICD10CM"
code "ICD-10-CM O26.612": 'O26.612' from "ICD10CM"
code "ICD-10-CM O26.613": 'O26.613' from "ICD10CM"
code "ICD-10-CM O26.619": 'O26.619' from "ICD10CM"
code "ICD-10-CM O26.641": 'O26.641' from "ICD10CM"
code "ICD-10-CM O26.642": 'O26.642' from "ICD10CM"
code "ICD-10-CM O26.643": 'O26.643' from "ICD10CM"
code "ICD-10-CM O26.649": 'O26.649' from "ICD10CM"
code "ICD-10-CM O26.711": 'O26.711' from "ICD10CM"
code "ICD-10-CM O26.712": 'O26.712' from "ICD10CM"
code "ICD-10-CM O26.713": 'O26.713' from "ICD10CM"
code "ICD-10-CM O26.719": 'O26.719' from "ICD10CM"
code "ICD-10-CM O26.811": 'O26.811' from "ICD10CM"
code "ICD-10-CM O26.812": 'O26.812' from "ICD10CM"
code "ICD-10-CM O26.813": 'O26.813' from "ICD10CM"
code "ICD-10-CM O26.819": 'O26.819' from "ICD10CM"
code "ICD-10-CM O26.821": 'O26.821' from "ICD10CM"
code "ICD-10-CM O26.822": 'O26.822' from "ICD10CM"
code "ICD-10-CM O26.823": 'O26.823' from "ICD10CM"
code "ICD-10-CM O26.829": 'O26.829' from "ICD10CM"
code "ICD-10-CM O26.831": 'O26.831' from "ICD10CM"
code "ICD-10-CM O26.832": 'O26.832' from "ICD10CM"
code "ICD-10-CM O26.833": 'O26.833' from "ICD10CM"
code "ICD-10-CM O26.839": 'O26.839' from "ICD10CM"
code "ICD-10-CM O26.841": 'O26.841' from "ICD10CM"
code "ICD-10-CM O26.842": 'O26.842' from "ICD10CM"
code "ICD-10-CM O26.843": 'O26.843' from "ICD10CM"
code "ICD-10-CM O26.849": 'O26.849' from "ICD10CM"
code "ICD-10-CM O26.851": 'O26.851' from "ICD10CM"
code "ICD-10-CM O26.852": 'O26.852' from "ICD10CM"
code "ICD-10-CM O26.853": 'O26.853' from "ICD10CM"
code "ICD-10-CM O26.859": 'O26.859' from "ICD10CM"
code "ICD-10-CM O26.86": 'O26.86' from "ICD10CM"
code "ICD-10-CM O26.872": 'O26.872' from "ICD10CM"
code "ICD-10-CM O26.873": 'O26.873' from "ICD10CM"
code "ICD-10-CM O26.879": 'O26.879' from "ICD10CM"
code "ICD-10-CM O26.891": 'O26.891' from "ICD10CM"
code "ICD-10-CM O26.892": 'O26.892' from "ICD10CM"
code "ICD-10-CM O26.893": 'O26.893' from "ICD10CM"
code "ICD-10-CM O26.899": 'O26.899' from "ICD10CM"
code "ICD-10-CM O26.90": 'O26.90' from "ICD10CM"
code "ICD-10-CM O26.91": 'O26.91' from "ICD10CM"
code "ICD-10-CM O26.92": 'O26.92' from "ICD10CM"
code "ICD-10-CM O26.93": 'O26.93' from "ICD10CM"
code "ICD-10-CM O28.0": 'O28.0' from "ICD10CM"
code "ICD-10-CM O28.1": 'O28.1' from "ICD10CM"
code "ICD-10-CM O28.2": 'O28.2' from "ICD10CM"
code "ICD-10-CM O28.3": 'O28.3' from "ICD10CM"
code "ICD-10-CM O28.4": 'O28.4' from "ICD10CM"
code "ICD-10-CM O28.5": 'O28.5' from "ICD10CM"
code "ICD-10-CM O28.8": 'O28.8' from "ICD10CM"
code "ICD-10-CM O28.9": 'O28.9' from "ICD10CM"
code "ICD-10-CM O29.011": 'O29.011' from "ICD10CM"
code "ICD-10-CM O29.012": 'O29.012' from "ICD10CM"
code "ICD-10-CM O29.013": 'O29.013' from "ICD10CM"
code "ICD-10-CM O29.019": 'O29.019' from "ICD10CM"
code "ICD-10-CM O29.021": 'O29.021' from "ICD10CM"
code "ICD-10-CM O29.022": 'O29.022' from "ICD10CM"
code "ICD-10-CM O29.023": 'O29.023' from "ICD10CM"
code "ICD-10-CM O29.029": 'O29.029' from "ICD10CM"
code "ICD-10-CM O29.091": 'O29.091' from "ICD10CM"
code "ICD-10-CM O29.092": 'O29.092' from "ICD10CM"
code "ICD-10-CM O29.093": 'O29.093' from "ICD10CM"
code "ICD-10-CM O29.099": 'O29.099' from "ICD10CM"
code "ICD-10-CM O29.111": 'O29.111' from "ICD10CM"
code "ICD-10-CM O29.112": 'O29.112' from "ICD10CM"
code "ICD-10-CM O29.113": 'O29.113' from "ICD10CM"
code "ICD-10-CM O29.119": 'O29.119' from "ICD10CM"
code "ICD-10-CM O29.121": 'O29.121' from "ICD10CM"
code "ICD-10-CM O29.122": 'O29.122' from "ICD10CM"
code "ICD-10-CM O29.123": 'O29.123' from "ICD10CM"
code "ICD-10-CM O29.129": 'O29.129' from "ICD10CM"
code "ICD-10-CM O29.191": 'O29.191' from "ICD10CM"
code "ICD-10-CM O29.192": 'O29.192' from "ICD10CM"
code "ICD-10-CM O29.193": 'O29.193' from "ICD10CM"
code "ICD-10-CM O29.199": 'O29.199' from "ICD10CM"
code "ICD-10-CM O29.211": 'O29.211' from "ICD10CM"
code "ICD-10-CM O29.212": 'O29.212' from "ICD10CM"
code "ICD-10-CM O29.213": 'O29.213' from "ICD10CM"
code "ICD-10-CM O29.219": 'O29.219' from "ICD10CM"
code "ICD-10-CM O29.291": 'O29.291' from "ICD10CM"
code "ICD-10-CM O29.292": 'O29.292' from "ICD10CM"
code "ICD-10-CM O29.293": 'O29.293' from "ICD10CM"
code "ICD-10-CM O29.299": 'O29.299' from "ICD10CM"
code "ICD-10-CM O29.3X1": 'O29.3X1' from "ICD10CM"
code "ICD-10-CM O29.3X2": 'O29.3X2' from "ICD10CM"
code "ICD-10-CM O29.3X3": 'O29.3X3' from "ICD10CM"
code "ICD-10-CM O29.3X9": 'O29.3X9' from "ICD10CM"
code "ICD-10-CM O29.40": 'O29.40' from "ICD10CM"
code "ICD-10-CM O29.41": 'O29.41' from "ICD10CM"
code "ICD-10-CM O29.42": 'O29.42' from "ICD10CM"
code "ICD-10-CM O29.43": 'O29.43' from "ICD10CM"
code "ICD-10-CM O29.5X1": 'O29.5X1' from "ICD10CM"
code "ICD-10-CM O29.5X2": 'O29.5X2' from "ICD10CM"
code "ICD-10-CM O29.5X3": 'O29.5X3' from "ICD10CM"
code "ICD-10-CM O29.5X9": 'O29.5X9' from "ICD10CM"
code "ICD-10-CM O29.60": 'O29.60' from "ICD10CM"
code "ICD-10-CM O29.61": 'O29.61' from "ICD10CM"
code "ICD-10-CM O29.62": 'O29.62' from "ICD10CM"
code "ICD-10-CM O29.63": 'O29.63' from "ICD10CM"
code "ICD-10-CM O29.8X1": 'O29.8X1' from "ICD10CM"
code "ICD-10-CM O29.8X2": 'O29.8X2' from "ICD10CM"
code "ICD-10-CM O29.8X3": 'O29.8X3' from "ICD10CM"
code "ICD-10-CM O29.8X9": 'O29.8X9' from "ICD10CM"
code "ICD-10-CM O29.90": 'O29.90' from "ICD10CM"
code "ICD-10-CM O29.91": 'O29.91' from "ICD10CM"
code "ICD-10-CM O29.92": 'O29.92' from "ICD10CM"
code "ICD-10-CM O29.93": 'O29.93' from "ICD10CM"
code "ICD-10-CM O30.001": 'O30.001' from "ICD10CM"
code "ICD-10-CM O30.002": 'O30.002' from "ICD10CM"
code "ICD-10-CM O30.003": 'O30.003' from "ICD10CM"
code "ICD-10-CM O30.009": 'O30.009' from "ICD10CM"
code "ICD-10-CM O30.011": 'O30.011' from "ICD10CM"
code "ICD-10-CM O30.012": 'O30.012' from "ICD10CM"
code "ICD-10-CM O30.013": 'O30.013' from "ICD10CM"
code "ICD-10-CM O30.019": 'O30.019' from "ICD10CM"
code "ICD-10-CM O30.021": 'O30.021' from "ICD10CM"
code "ICD-10-CM O30.022": 'O30.022' from "ICD10CM"
code "ICD-10-CM O30.023": 'O30.023' from "ICD10CM"
code "ICD-10-CM O30.029": 'O30.029' from "ICD10CM"
code "ICD-10-CM O30.031": 'O30.031' from "ICD10CM"
code "ICD-10-CM O30.032": 'O30.032' from "ICD10CM"
code "ICD-10-CM O30.033": 'O30.033' from "ICD10CM"
code "ICD-10-CM O30.039": 'O30.039' from "ICD10CM"
code "ICD-10-CM O30.041": 'O30.041' from "ICD10CM"
code "ICD-10-CM O30.042": 'O30.042' from "ICD10CM"
code "ICD-10-CM O30.043": 'O30.043' from "ICD10CM"
code "ICD-10-CM O30.049": 'O30.049' from "ICD10CM"
code "ICD-10-CM O30.091": 'O30.091' from "ICD10CM"
code "ICD-10-CM O30.092": 'O30.092' from "ICD10CM"
code "ICD-10-CM O30.093": 'O30.093' from "ICD10CM"
code "ICD-10-CM O30.099": 'O30.099' from "ICD10CM"
code "ICD-10-CM O30.101": 'O30.101' from "ICD10CM"
code "ICD-10-CM O30.102": 'O30.102' from "ICD10CM"
code "ICD-10-CM O30.103": 'O30.103' from "ICD10CM"
code "ICD-10-CM O30.109": 'O30.109' from "ICD10CM"
code "ICD-10-CM O30.111": 'O30.111' from "ICD10CM"
code "ICD-10-CM O30.112": 'O30.112' from "ICD10CM"
code "ICD-10-CM O30.113": 'O30.113' from "ICD10CM"
code "ICD-10-CM O30.119": 'O30.119' from "ICD10CM"
code "ICD-10-CM O30.121": 'O30.121' from "ICD10CM"
code "ICD-10-CM O30.122": 'O30.122' from "ICD10CM"
code "ICD-10-CM O30.123": 'O30.123' from "ICD10CM"
code "ICD-10-CM O30.129": 'O30.129' from "ICD10CM"
code "ICD-10-CM O30.131": 'O30.131' from "ICD10CM"
code "ICD-10-CM O30.132": 'O30.132' from "ICD10CM"
code "ICD-10-CM O30.133": 'O30.133' from "ICD10CM"
code "ICD-10-CM O30.139": 'O30.139' from "ICD10CM"
code "ICD-10-CM O30.191": 'O30.191' from "ICD10CM"
code "ICD-10-CM O30.192": 'O30.192' from "ICD10CM"
code "ICD-10-CM O30.193": 'O30.193' from "ICD10CM"
code "ICD-10-CM O30.199": 'O30.199' from "ICD10CM"
code "ICD-10-CM O30.201": 'O30.201' from "ICD10CM"
code "ICD-10-CM O30.202": 'O30.202' from "ICD10CM"
code "ICD-10-CM O30.203": 'O30.203' from "ICD10CM"
code "ICD-10-CM O30.209": 'O30.209' from "ICD10CM"
code "ICD-10-CM O30.211": 'O30.211' from "ICD10CM"
code "ICD-10-CM O30.212": 'O30.212' from "ICD10CM"
code "ICD-10-CM O30.213": 'O30.213' from "ICD10CM"
code "ICD-10-CM O30.219": 'O30.219' from "ICD10CM"
code "ICD-10-CM O30.221": 'O30.221' from "ICD10CM"
code "ICD-10-CM O30.222": 'O30.222' from "ICD10CM"
code "ICD-10-CM O30.223": 'O30.223' from "ICD10CM"
code "ICD-10-CM O30.229": 'O30.229' from "ICD10CM"
code "ICD-10-CM O30.231": 'O30.231' from "ICD10CM"
code "ICD-10-CM O30.232": 'O30.232' from "ICD10CM"
code "ICD-10-CM O30.233": 'O30.233' from "ICD10CM"
code "ICD-10-CM O30.239": 'O30.239' from "ICD10CM"
code "ICD-10-CM O30.291": 'O30.291' from "ICD10CM"
code "ICD-10-CM O30.292": 'O30.292' from "ICD10CM"
code "ICD-10-CM O30.293": 'O30.293' from "ICD10CM"
code "ICD-10-CM O30.299": 'O30.299' from "ICD10CM"
code "ICD-10-CM O30.801": 'O30.801' from "ICD10CM"
code "ICD-10-CM O30.802": 'O30.802' from "ICD10CM"
code "ICD-10-CM O30.803": 'O30.803' from "ICD10CM"
code "ICD-10-CM O30.809": 'O30.809' from "ICD10CM"
code "ICD-10-CM O30.811": 'O30.811' from "ICD10CM"
code "ICD-10-CM O30.812": 'O30.812' from "ICD10CM"
code "ICD-10-CM O30.813": 'O30.813' from "ICD10CM"
code "ICD-10-CM O30.819": 'O30.819' from "ICD10CM"
code "ICD-10-CM O30.821": 'O30.821' from "ICD10CM"
code "ICD-10-CM O30.822": 'O30.822' from "ICD10CM"
code "ICD-10-CM O30.823": 'O30.823' from "ICD10CM"
code "ICD-10-CM O30.829": 'O30.829' from "ICD10CM"
code "ICD-10-CM O30.831": 'O30.831' from "ICD10CM"
code "ICD-10-CM O30.832": 'O30.832' from "ICD10CM"
code "ICD-10-CM O30.833": 'O30.833' from "ICD10CM"
code "ICD-10-CM O30.839": 'O30.839' from "ICD10CM"
code "ICD-10-CM O30.891": 'O30.891' from "ICD10CM"
code "ICD-10-CM O30.892": 'O30.892' from "ICD10CM"
code "ICD-10-CM O30.893": 'O30.893' from "ICD10CM"
code "ICD-10-CM O30.899": 'O30.899' from "ICD10CM"
code "ICD-10-CM O30.90": 'O30.90' from "ICD10CM"
code "ICD-10-CM O30.91": 'O30.91' from "ICD10CM"
code "ICD-10-CM O30.92": 'O30.92' from "ICD10CM"
code "ICD-10-CM O30.93": 'O30.93' from "ICD10CM"
code "ICD-10-CM O31.00X0": 'O31.00X0' from "ICD10CM"
code "ICD-10-CM O31.00X1": 'O31.00X1' from "ICD10CM"
code "ICD-10-CM O31.00X2": 'O31.00X2' from "ICD10CM"
code "ICD-10-CM O31.00X3": 'O31.00X3' from "ICD10CM"
code "ICD-10-CM O31.00X4": 'O31.00X4' from "ICD10CM"
code "ICD-10-CM O31.00X5": 'O31.00X5' from "ICD10CM"
code "ICD-10-CM O31.00X9": 'O31.00X9' from "ICD10CM"
code "ICD-10-CM O31.01X0": 'O31.01X0' from "ICD10CM"
code "ICD-10-CM O31.01X1": 'O31.01X1' from "ICD10CM"
code "ICD-10-CM O31.01X2": 'O31.01X2' from "ICD10CM"
code "ICD-10-CM O31.01X3": 'O31.01X3' from "ICD10CM"
code "ICD-10-CM O31.01X4": 'O31.01X4' from "ICD10CM"
code "ICD-10-CM O31.01X5": 'O31.01X5' from "ICD10CM"
code "ICD-10-CM O31.01X9": 'O31.01X9' from "ICD10CM"
code "ICD-10-CM O31.02X0": 'O31.02X0' from "ICD10CM"
code "ICD-10-CM O31.02X1": 'O31.02X1' from "ICD10CM"
code "ICD-10-CM O31.02X2": 'O31.02X2' from "ICD10CM"
code "ICD-10-CM O31.02X3": 'O31.02X3' from "ICD10CM"
code "ICD-10-CM O31.02X4": 'O31.02X4' from "ICD10CM"
code "ICD-10-CM O31.02X5": 'O31.02X5' from "ICD10CM"
code "ICD-10-CM O31.02X9": 'O31.02X9' from "ICD10CM"
code "ICD-10-CM O31.03X0": 'O31.03X0' from "ICD10CM"
code "ICD-10-CM O31.03X1": 'O31.03X1' from "ICD10CM"
code "ICD-10-CM O31.03X2": 'O31.03X2' from "ICD10CM"
code "ICD-10-CM O31.03X3": 'O31.03X3' from "ICD10CM"
code "ICD-10-CM O31.03X4": 'O31.03X4' from "ICD10CM"
code "ICD-10-CM O31.03X5": 'O31.03X5' from "ICD10CM"
code "ICD-10-CM O31.03X9": 'O31.03X9' from "ICD10CM"
code "ICD-10-CM O31.10X0": 'O31.10X0' from "ICD10CM"
code "ICD-10-CM O31.10X1": 'O31.10X1' from "ICD10CM"
code "ICD-10-CM O31.10X2": 'O31.10X2' from "ICD10CM"
code "ICD-10-CM O31.10X3": 'O31.10X3' from "ICD10CM"
code "ICD-10-CM O31.10X4": 'O31.10X4' from "ICD10CM"
code "ICD-10-CM O31.10X5": 'O31.10X5' from "ICD10CM"
code "ICD-10-CM O31.10X9": 'O31.10X9' from "ICD10CM"
code "ICD-10-CM O31.11X0": 'O31.11X0' from "ICD10CM"
code "ICD-10-CM O31.11X1": 'O31.11X1' from "ICD10CM"
code "ICD-10-CM O31.11X2": 'O31.11X2' from "ICD10CM"
code "ICD-10-CM O31.11X3": 'O31.11X3' from "ICD10CM"
code "ICD-10-CM O31.11X4": 'O31.11X4' from "ICD10CM"
code "ICD-10-CM O31.11X5": 'O31.11X5' from "ICD10CM"
code "ICD-10-CM O31.11X9": 'O31.11X9' from "ICD10CM"
code "ICD-10-CM O31.12X0": 'O31.12X0' from "ICD10CM"
code "ICD-10-CM O31.12X1": 'O31.12X1' from "ICD10CM"
code "ICD-10-CM O31.12X2": 'O31.12X2' from "ICD10CM"
code "ICD-10-CM O31.12X3": 'O31.12X3' from "ICD10CM"
code "ICD-10-CM O31.12X4": 'O31.12X4' from "ICD10CM"
code "ICD-10-CM O31.12X5": 'O31.12X5' from "ICD10CM"
code "ICD-10-CM O31.12X9": 'O31.12X9' from "ICD10CM"
code "ICD-10-CM O31.13X0": 'O31.13X0' from "ICD10CM"
code "ICD-10-CM O31.13X1": 'O31.13X1' from "ICD10CM"
code "ICD-10-CM O31.13X2": 'O31.13X2' from "ICD10CM"
code "ICD-10-CM O31.13X3": 'O31.13X3' from "ICD10CM"
code "ICD-10-CM O31.13X4": 'O31.13X4' from "ICD10CM"
code "ICD-10-CM O31.13X5": 'O31.13X5' from "ICD10CM"
code "ICD-10-CM O31.13X9": 'O31.13X9' from "ICD10CM"
code "ICD-10-CM O31.20X0": 'O31.20X0' from "ICD10CM"
code "ICD-10-CM O31.20X1": 'O31.20X1' from "ICD10CM"
code "ICD-10-CM O31.20X2": 'O31.20X2' from "ICD10CM"
code "ICD-10-CM O31.20X3": 'O31.20X3' from "ICD10CM"
code "ICD-10-CM O31.20X4": 'O31.20X4' from "ICD10CM"
code "ICD-10-CM O31.20X5": 'O31.20X5' from "ICD10CM"
code "ICD-10-CM O31.20X9": 'O31.20X9' from "ICD10CM"
code "ICD-10-CM O31.21X0": 'O31.21X0' from "ICD10CM"
code "ICD-10-CM O31.21X1": 'O31.21X1' from "ICD10CM"
code "ICD-10-CM O31.21X2": 'O31.21X2' from "ICD10CM"
code "ICD-10-CM O31.21X3": 'O31.21X3' from "ICD10CM"
code "ICD-10-CM O31.21X4": 'O31.21X4' from "ICD10CM"
code "ICD-10-CM O31.21X5": 'O31.21X5' from "ICD10CM"
code "ICD-10-CM O31.21X9": 'O31.21X9' from "ICD10CM"
code "ICD-10-CM O31.22X0": 'O31.22X0' from "ICD10CM"
code "ICD-10-CM O31.22X1": 'O31.22X1' from "ICD10CM"
code "ICD-10-CM O31.22X2": 'O31.22X2' from "ICD10CM"
code "ICD-10-CM O31.22X3": 'O31.22X3' from "ICD10CM"
code "ICD-10-CM O31.22X4": 'O31.22X4' from "ICD10CM"
code "ICD-10-CM O31.22X5": 'O31.22X5' from "ICD10CM"
code "ICD-10-CM O31.22X9": 'O31.22X9' from "ICD10CM"
code "ICD-10-CM O31.23X0": 'O31.23X0' from "ICD10CM"
code "ICD-10-CM O31.23X1": 'O31.23X1' from "ICD10CM"
code "ICD-10-CM O31.23X2": 'O31.23X2' from "ICD10CM"
code "ICD-10-CM O31.23X3": 'O31.23X3' from "ICD10CM"
code "ICD-10-CM O31.23X4": 'O31.23X4' from "ICD10CM"
code "ICD-10-CM O31.23X5": 'O31.23X5' from "ICD10CM"
code "ICD-10-CM O31.23X9": 'O31.23X9' from "ICD10CM"
code "ICD-10-CM O31.30X0": 'O31.30X0' from "ICD10CM"
code "ICD-10-CM O31.30X1": 'O31.30X1' from "ICD10CM"
code "ICD-10-CM O31.30X2": 'O31.30X2' from "ICD10CM"
code "ICD-10-CM O31.30X3": 'O31.30X3' from "ICD10CM"
code "ICD-10-CM O31.30X4": 'O31.30X4' from "ICD10CM"
code "ICD-10-CM O31.30X5": 'O31.30X5' from "ICD10CM"
code "ICD-10-CM O31.30X9": 'O31.30X9' from "ICD10CM"
code "ICD-10-CM O31.31X0": 'O31.31X0' from "ICD10CM"
code "ICD-10-CM O31.31X1": 'O31.31X1' from "ICD10CM"
code "ICD-10-CM O31.31X2": 'O31.31X2' from "ICD10CM"
code "ICD-10-CM O31.31X3": 'O31.31X3' from "ICD10CM"
code "ICD-10-CM O31.31X4": 'O31.31X4' from "ICD10CM"
code "ICD-10-CM O31.31X5": 'O31.31X5' from "ICD10CM"
code "ICD-10-CM O31.31X9": 'O31.31X9' from "ICD10CM"
code "ICD-10-CM O31.32X0": 'O31.32X0' from "ICD10CM"
code "ICD-10-CM O31.32X1": 'O31.32X1' from "ICD10CM"
code "ICD-10-CM O31.32X2": 'O31.32X2' from "ICD10CM"
code "ICD-10-CM O31.32X3": 'O31.32X3' from "ICD10CM"
code "ICD-10-CM O31.32X4": 'O31.32X4' from "ICD10CM"
code "ICD-10-CM O31.32X5": 'O31.32X5' from "ICD10CM"
code "ICD-10-CM O31.32X9": 'O31.32X9' from "ICD10CM"
code "ICD-10-CM O31.33X0": 'O31.33X0' from "ICD10CM"
code "ICD-10-CM O31.33X1": 'O31.33X1' from "ICD10CM"
code "ICD-10-CM O31.33X2": 'O31.33X2' from "ICD10CM"
code "ICD-10-CM O31.33X3": 'O31.33X3' from "ICD10CM"
code "ICD-10-CM O31.33X4": 'O31.33X4' from "ICD10CM"
code "ICD-10-CM O31.33X5": 'O31.33X5' from "ICD10CM"
code "ICD-10-CM O31.33X9": 'O31.33X9' from "ICD10CM"
code "ICD-10-CM O31.8X10": 'O31.8X10' from "ICD10CM"
code "ICD-10-CM O31.8X11": 'O31.8X11' from "ICD10CM"
code "ICD-10-CM O31.8X12": 'O31.8X12' from "ICD10CM"
code "ICD-10-CM O31.8X13": 'O31.8X13' from "ICD10CM"
code "ICD-10-CM O31.8X14": 'O31.8X14' from "ICD10CM"
code "ICD-10-CM O31.8X15": 'O31.8X15' from "ICD10CM"
code "ICD-10-CM O31.8X19": 'O31.8X19' from "ICD10CM"
code "ICD-10-CM O31.8X20": 'O31.8X20' from "ICD10CM"
code "ICD-10-CM O31.8X21": 'O31.8X21' from "ICD10CM"
code "ICD-10-CM O31.8X22": 'O31.8X22' from "ICD10CM"
code "ICD-10-CM O31.8X23": 'O31.8X23' from "ICD10CM"
code "ICD-10-CM O31.8X24": 'O31.8X24' from "ICD10CM"
code "ICD-10-CM O31.8X25": 'O31.8X25' from "ICD10CM"
code "ICD-10-CM O31.8X29": 'O31.8X29' from "ICD10CM"
code "ICD-10-CM O31.8X30": 'O31.8X30' from "ICD10CM"
code "ICD-10-CM O31.8X31": 'O31.8X31' from "ICD10CM"
code "ICD-10-CM O31.8X32": 'O31.8X32' from "ICD10CM"
code "ICD-10-CM O31.8X33": 'O31.8X33' from "ICD10CM"
code "ICD-10-CM O31.8X34": 'O31.8X34' from "ICD10CM"
code "ICD-10-CM O31.8X35": 'O31.8X35' from "ICD10CM"
code "ICD-10-CM O31.8X39": 'O31.8X39' from "ICD10CM"
code "ICD-10-CM O31.8X90": 'O31.8X90' from "ICD10CM"
code "ICD-10-CM O31.8X91": 'O31.8X91' from "ICD10CM"
code "ICD-10-CM O31.8X92": 'O31.8X92' from "ICD10CM"
code "ICD-10-CM O31.8X93": 'O31.8X93' from "ICD10CM"
code "ICD-10-CM O31.8X94": 'O31.8X94' from "ICD10CM"
code "ICD-10-CM O31.8X95": 'O31.8X95' from "ICD10CM"
code "ICD-10-CM O31.8X99": 'O31.8X99' from "ICD10CM"
code "ICD-10-CM O32.0XX0": 'O32.0XX0' from "ICD10CM"
code "ICD-10-CM O32.0XX1": 'O32.0XX1' from "ICD10CM"
code "ICD-10-CM O32.0XX2": 'O32.0XX2' from "ICD10CM"
code "ICD-10-CM O32.0XX3": 'O32.0XX3' from "ICD10CM"
code "ICD-10-CM O32.0XX4": 'O32.0XX4' from "ICD10CM"
code "ICD-10-CM O32.0XX5": 'O32.0XX5' from "ICD10CM"
code "ICD-10-CM O32.0XX9": 'O32.0XX9' from "ICD10CM"
code "ICD-10-CM O32.1XX0": 'O32.1XX0' from "ICD10CM"
code "ICD-10-CM O32.1XX1": 'O32.1XX1' from "ICD10CM"
code "ICD-10-CM O32.1XX2": 'O32.1XX2' from "ICD10CM"
code "ICD-10-CM O32.1XX3": 'O32.1XX3' from "ICD10CM"
code "ICD-10-CM O32.1XX4": 'O32.1XX4' from "ICD10CM"
code "ICD-10-CM O32.1XX5": 'O32.1XX5' from "ICD10CM"
code "ICD-10-CM O32.1XX9": 'O32.1XX9' from "ICD10CM"
code "ICD-10-CM O32.2XX0": 'O32.2XX0' from "ICD10CM"
code "ICD-10-CM O32.2XX1": 'O32.2XX1' from "ICD10CM"
code "ICD-10-CM O32.2XX2": 'O32.2XX2' from "ICD10CM"
code "ICD-10-CM O32.2XX3": 'O32.2XX3' from "ICD10CM"
code "ICD-10-CM O32.2XX4": 'O32.2XX4' from "ICD10CM"
code "ICD-10-CM O32.2XX5": 'O32.2XX5' from "ICD10CM"
code "ICD-10-CM O32.2XX9": 'O32.2XX9' from "ICD10CM"
code "ICD-10-CM O32.3XX0": 'O32.3XX0' from "ICD10CM"
code "ICD-10-CM O32.3XX1": 'O32.3XX1' from "ICD10CM"
code "ICD-10-CM O32.3XX2": 'O32.3XX2' from "ICD10CM"
code "ICD-10-CM O32.3XX3": 'O32.3XX3' from "ICD10CM"
code "ICD-10-CM O32.3XX4": 'O32.3XX4' from "ICD10CM"
code "ICD-10-CM O32.3XX5": 'O32.3XX5' from "ICD10CM"
code "ICD-10-CM O32.3XX9": 'O32.3XX9' from "ICD10CM"
code "ICD-10-CM O32.4XX0": 'O32.4XX0' from "ICD10CM"
code "ICD-10-CM O32.4XX1": 'O32.4XX1' from "ICD10CM"
code "ICD-10-CM O32.4XX2": 'O32.4XX2' from "ICD10CM"
code "ICD-10-CM O32.4XX3": 'O32.4XX3' from "ICD10CM"
code "ICD-10-CM O32.4XX4": 'O32.4XX4' from "ICD10CM"
code "ICD-10-CM O32.4XX5": 'O32.4XX5' from "ICD10CM"
code "ICD-10-CM O32.4XX9": 'O32.4XX9' from "ICD10CM"
code "ICD-10-CM O32.6XX0": 'O32.6XX0' from "ICD10CM"
code "ICD-10-CM O32.6XX1": 'O32.6XX1' from "ICD10CM"
code "ICD-10-CM O32.6XX2": 'O32.6XX2' from "ICD10CM"
code "ICD-10-CM O32.6XX3": 'O32.6XX3' from "ICD10CM"
code "ICD-10-CM O32.6XX4": 'O32.6XX4' from "ICD10CM"
code "ICD-10-CM O32.6XX5": 'O32.6XX5' from "ICD10CM"
code "ICD-10-CM O32.6XX9": 'O32.6XX9' from "ICD10CM"
code "ICD-10-CM O32.8XX0": 'O32.8XX0' from "ICD10CM"
code "ICD-10-CM O32.8XX1": 'O32.8XX1' from "ICD10CM"
code "ICD-10-CM O32.8XX2": 'O32.8XX2' from "ICD10CM"
code "ICD-10-CM O32.8XX3": 'O32.8XX3' from "ICD10CM"
code "ICD-10-CM O32.8XX4": 'O32.8XX4' from "ICD10CM"
code "ICD-10-CM O32.8XX5": 'O32.8XX5' from "ICD10CM"
code "ICD-10-CM O32.8XX9": 'O32.8XX9' from "ICD10CM"
code "ICD-10-CM O32.9XX0": 'O32.9XX0' from "ICD10CM"
code "ICD-10-CM O32.9XX1": 'O32.9XX1' from "ICD10CM"
code "ICD-10-CM O32.9XX2": 'O32.9XX2' from "ICD10CM"
code "ICD-10-CM O32.9XX3": 'O32.9XX3' from "ICD10CM"
code "ICD-10-CM O32.9XX4": 'O32.9XX4' from "ICD10CM"
code "ICD-10-CM O32.9XX5": 'O32.9XX5' from "ICD10CM"
code "ICD-10-CM O32.9XX9": 'O32.9XX9' from "ICD10CM"
code "ICD-10-CM O33.0": 'O33.0' from "ICD10CM"
code "ICD-10-CM O33.1": 'O33.1' from "ICD10CM"
code "ICD-10-CM O33.2": 'O33.2' from "ICD10CM"
code "ICD-10-CM O33.3XX0": 'O33.3XX0' from "ICD10CM"
code "ICD-10-CM O33.3XX1": 'O33.3XX1' from "ICD10CM"
code "ICD-10-CM O33.3XX2": 'O33.3XX2' from "ICD10CM"
code "ICD-10-CM O33.3XX3": 'O33.3XX3' from "ICD10CM"
code "ICD-10-CM O33.3XX4": 'O33.3XX4' from "ICD10CM"
code "ICD-10-CM O33.3XX5": 'O33.3XX5' from "ICD10CM"
code "ICD-10-CM O33.3XX9": 'O33.3XX9' from "ICD10CM"
code "ICD-10-CM O33.4XX0": 'O33.4XX0' from "ICD10CM"
code "ICD-10-CM O33.4XX1": 'O33.4XX1' from "ICD10CM"
code "ICD-10-CM O33.4XX2": 'O33.4XX2' from "ICD10CM"
code "ICD-10-CM O33.4XX3": 'O33.4XX3' from "ICD10CM"
code "ICD-10-CM O33.4XX4": 'O33.4XX4' from "ICD10CM"
code "ICD-10-CM O33.4XX5": 'O33.4XX5' from "ICD10CM"
code "ICD-10-CM O33.4XX9": 'O33.4XX9' from "ICD10CM"
code "ICD-10-CM O33.5XX0": 'O33.5XX0' from "ICD10CM"
code "ICD-10-CM O33.5XX1": 'O33.5XX1' from "ICD10CM"
code "ICD-10-CM O33.5XX2": 'O33.5XX2' from "ICD10CM"
code "ICD-10-CM O33.5XX3": 'O33.5XX3' from "ICD10CM"
code "ICD-10-CM O33.5XX4": 'O33.5XX4' from "ICD10CM"
code "ICD-10-CM O33.5XX5": 'O33.5XX5' from "ICD10CM"
code "ICD-10-CM O33.5XX9": 'O33.5XX9' from "ICD10CM"
code "ICD-10-CM O33.6XX0": 'O33.6XX0' from "ICD10CM"
code "ICD-10-CM O33.6XX1": 'O33.6XX1' from "ICD10CM"
code "ICD-10-CM O33.6XX2": 'O33.6XX2' from "ICD10CM"
code "ICD-10-CM O33.6XX3": 'O33.6XX3' from "ICD10CM"
code "ICD-10-CM O33.6XX4": 'O33.6XX4' from "ICD10CM"
code "ICD-10-CM O33.6XX5": 'O33.6XX5' from "ICD10CM"
code "ICD-10-CM O33.6XX9": 'O33.6XX9' from "ICD10CM"
code "ICD-10-CM O33.7XX0": 'O33.7XX0' from "ICD10CM"
code "ICD-10-CM O33.7XX1": 'O33.7XX1' from "ICD10CM"
code "ICD-10-CM O33.7XX2": 'O33.7XX2' from "ICD10CM"
code "ICD-10-CM O33.7XX3": 'O33.7XX3' from "ICD10CM"
code "ICD-10-CM O33.7XX4": 'O33.7XX4' from "ICD10CM"
code "ICD-10-CM O33.7XX5": 'O33.7XX5' from "ICD10CM"
code "ICD-10-CM O33.7XX9": 'O33.7XX9' from "ICD10CM"
code "ICD-10-CM O33.8": 'O33.8' from "ICD10CM"
code "ICD-10-CM O33.9": 'O33.9' from "ICD10CM"
code "ICD-10-CM O34.00": 'O34.00' from "ICD10CM"
code "ICD-10-CM O34.01": 'O34.01' from "ICD10CM"
code "ICD-10-CM O34.02": 'O34.02' from "ICD10CM"
code "ICD-10-CM O34.03": 'O34.03' from "ICD10CM"
code "ICD-10-CM O34.10": 'O34.10' from "ICD10CM"
code "ICD-10-CM O34.11": 'O34.11' from "ICD10CM"
code "ICD-10-CM O34.12": 'O34.12' from "ICD10CM"
code "ICD-10-CM O34.13": 'O34.13' from "ICD10CM"
code "ICD-10-CM O34.29": 'O34.29' from "ICD10CM"
code "ICD-10-CM O34.30": 'O34.30' from "ICD10CM"
code "ICD-10-CM O34.31": 'O34.31' from "ICD10CM"
code "ICD-10-CM O34.32": 'O34.32' from "ICD10CM"
code "ICD-10-CM O34.33": 'O34.33' from "ICD10CM"
code "ICD-10-CM O34.40": 'O34.40' from "ICD10CM"
code "ICD-10-CM O34.41": 'O34.41' from "ICD10CM"
code "ICD-10-CM O34.42": 'O34.42' from "ICD10CM"
code "ICD-10-CM O34.43": 'O34.43' from "ICD10CM"
code "ICD-10-CM O34.511": 'O34.511' from "ICD10CM"
code "ICD-10-CM O34.512": 'O34.512' from "ICD10CM"
code "ICD-10-CM O34.513": 'O34.513' from "ICD10CM"
code "ICD-10-CM O34.519": 'O34.519' from "ICD10CM"
code "ICD-10-CM O34.521": 'O34.521' from "ICD10CM"
code "ICD-10-CM O34.522": 'O34.522' from "ICD10CM"
code "ICD-10-CM O34.523": 'O34.523' from "ICD10CM"
code "ICD-10-CM O34.529": 'O34.529' from "ICD10CM"
code "ICD-10-CM O34.531": 'O34.531' from "ICD10CM"
code "ICD-10-CM O34.532": 'O34.532' from "ICD10CM"
code "ICD-10-CM O34.533": 'O34.533' from "ICD10CM"
code "ICD-10-CM O34.539": 'O34.539' from "ICD10CM"
code "ICD-10-CM O34.591": 'O34.591' from "ICD10CM"
code "ICD-10-CM O34.592": 'O34.592' from "ICD10CM"
code "ICD-10-CM O34.593": 'O34.593' from "ICD10CM"
code "ICD-10-CM O34.599": 'O34.599' from "ICD10CM"
code "ICD-10-CM O34.60": 'O34.60' from "ICD10CM"
code "ICD-10-CM O34.61": 'O34.61' from "ICD10CM"
code "ICD-10-CM O34.62": 'O34.62' from "ICD10CM"
code "ICD-10-CM O34.63": 'O34.63' from "ICD10CM"
code "ICD-10-CM O34.70": 'O34.70' from "ICD10CM"
code "ICD-10-CM O34.71": 'O34.71' from "ICD10CM"
code "ICD-10-CM O34.72": 'O34.72' from "ICD10CM"
code "ICD-10-CM O34.73": 'O34.73' from "ICD10CM"
code "ICD-10-CM O34.80": 'O34.80' from "ICD10CM"
code "ICD-10-CM O34.81": 'O34.81' from "ICD10CM"
code "ICD-10-CM O34.82": 'O34.82' from "ICD10CM"
code "ICD-10-CM O34.83": 'O34.83' from "ICD10CM"
code "ICD-10-CM O34.90": 'O34.90' from "ICD10CM"
code "ICD-10-CM O34.91": 'O34.91' from "ICD10CM"
code "ICD-10-CM O34.92": 'O34.92' from "ICD10CM"
code "ICD-10-CM O34.93": 'O34.93' from "ICD10CM"
code "ICD-10-CM O35.00X0": 'O35.00X0' from "ICD10CM"
code "ICD-10-CM O35.00X1": 'O35.00X1' from "ICD10CM"
code "ICD-10-CM O35.00X2": 'O35.00X2' from "ICD10CM"
code "ICD-10-CM O35.00X3": 'O35.00X3' from "ICD10CM"
code "ICD-10-CM O35.00X4": 'O35.00X4' from "ICD10CM"
code "ICD-10-CM O35.00X5": 'O35.00X5' from "ICD10CM"
code "ICD-10-CM O35.00X9": 'O35.00X9' from "ICD10CM"
code "ICD-10-CM O35.01X0": 'O35.01X0' from "ICD10CM"
code "ICD-10-CM O35.01X1": 'O35.01X1' from "ICD10CM"
code "ICD-10-CM O35.01X2": 'O35.01X2' from "ICD10CM"
code "ICD-10-CM O35.01X3": 'O35.01X3' from "ICD10CM"
code "ICD-10-CM O35.01X4": 'O35.01X4' from "ICD10CM"
code "ICD-10-CM O35.01X5": 'O35.01X5' from "ICD10CM"
code "ICD-10-CM O35.01X9": 'O35.01X9' from "ICD10CM"
code "ICD-10-CM O35.02X0": 'O35.02X0' from "ICD10CM"
code "ICD-10-CM O35.02X1": 'O35.02X1' from "ICD10CM"
code "ICD-10-CM O35.02X2": 'O35.02X2' from "ICD10CM"
code "ICD-10-CM O35.02X3": 'O35.02X3' from "ICD10CM"
code "ICD-10-CM O35.02X4": 'O35.02X4' from "ICD10CM"
code "ICD-10-CM O35.02X5": 'O35.02X5' from "ICD10CM"
code "ICD-10-CM O35.02X9": 'O35.02X9' from "ICD10CM"
code "ICD-10-CM O35.03X0": 'O35.03X0' from "ICD10CM"
code "ICD-10-CM O35.03X1": 'O35.03X1' from "ICD10CM"
code "ICD-10-CM O35.03X2": 'O35.03X2' from "ICD10CM"
code "ICD-10-CM O35.03X3": 'O35.03X3' from "ICD10CM"
code "ICD-10-CM O35.03X4": 'O35.03X4' from "ICD10CM"
code "ICD-10-CM O35.03X5": 'O35.03X5' from "ICD10CM"
code "ICD-10-CM O35.03X9": 'O35.03X9' from "ICD10CM"
code "ICD-10-CM O35.04X0": 'O35.04X0' from "ICD10CM"
code "ICD-10-CM O35.04X1": 'O35.04X1' from "ICD10CM"
code "ICD-10-CM O35.04X2": 'O35.04X2' from "ICD10CM"
code "ICD-10-CM O35.04X3": 'O35.04X3' from "ICD10CM"
code "ICD-10-CM O35.04X4": 'O35.04X4' from "ICD10CM"
code "ICD-10-CM O35.04X5": 'O35.04X5' from "ICD10CM"
code "ICD-10-CM O35.04X9": 'O35.04X9' from "ICD10CM"
code "ICD-10-CM O35.05X0": 'O35.05X0' from "ICD10CM"
code "ICD-10-CM O35.05X1": 'O35.05X1' from "ICD10CM"
code "ICD-10-CM O35.05X2": 'O35.05X2' from "ICD10CM"
code "ICD-10-CM O35.05X3": 'O35.05X3' from "ICD10CM"
code "ICD-10-CM O35.05X4": 'O35.05X4' from "ICD10CM"
code "ICD-10-CM O35.05X5": 'O35.05X5' from "ICD10CM"
code "ICD-10-CM O35.05X9": 'O35.05X9' from "ICD10CM"
code "ICD-10-CM O35.06X0": 'O35.06X0' from "ICD10CM"
code "ICD-10-CM O35.06X1": 'O35.06X1' from "ICD10CM"
code "ICD-10-CM O35.06X2": 'O35.06X2' from "ICD10CM"
code "ICD-10-CM O35.06X3": 'O35.06X3' from "ICD10CM"
code "ICD-10-CM O35.06X4": 'O35.06X4' from "ICD10CM"
code "ICD-10-CM O35.06X5": 'O35.06X5' from "ICD10CM"
code "ICD-10-CM O35.06X9": 'O35.06X9' from "ICD10CM"
code "ICD-10-CM O35.07X0": 'O35.07X0' from "ICD10CM"
code "ICD-10-CM O35.07X1": 'O35.07X1' from "ICD10CM"
code "ICD-10-CM O35.07X2": 'O35.07X2' from "ICD10CM"
code "ICD-10-CM O35.07X3": 'O35.07X3' from "ICD10CM"
code "ICD-10-CM O35.07X4": 'O35.07X4' from "ICD10CM"
code "ICD-10-CM O35.07X5": 'O35.07X5' from "ICD10CM"
code "ICD-10-CM O35.07X9": 'O35.07X9' from "ICD10CM"
code "ICD-10-CM O35.08X0": 'O35.08X0' from "ICD10CM"
code "ICD-10-CM O35.08X1": 'O35.08X1' from "ICD10CM"
code "ICD-10-CM O35.08X2": 'O35.08X2' from "ICD10CM"
code "ICD-10-CM O35.08X3": 'O35.08X3' from "ICD10CM"
code "ICD-10-CM O35.08X4": 'O35.08X4' from "ICD10CM"
code "ICD-10-CM O35.08X5": 'O35.08X5' from "ICD10CM"
code "ICD-10-CM O35.08X9": 'O35.08X9' from "ICD10CM"
code "ICD-10-CM O35.09X0": 'O35.09X0' from "ICD10CM"
code "ICD-10-CM O35.09X1": 'O35.09X1' from "ICD10CM"
code "ICD-10-CM O35.09X2": 'O35.09X2' from "ICD10CM"
code "ICD-10-CM O35.09X3": 'O35.09X3' from "ICD10CM"
code "ICD-10-CM O35.09X4": 'O35.09X4' from "ICD10CM"
code "ICD-10-CM O35.09X5": 'O35.09X5' from "ICD10CM"
code "ICD-10-CM O35.09X9": 'O35.09X9' from "ICD10CM"
code "ICD-10-CM O35.10X0": 'O35.10X0' from "ICD10CM"
code "ICD-10-CM O35.10X1": 'O35.10X1' from "ICD10CM"
code "ICD-10-CM O35.10X2": 'O35.10X2' from "ICD10CM"
code "ICD-10-CM O35.10X3": 'O35.10X3' from "ICD10CM"
code "ICD-10-CM O35.10X4": 'O35.10X4' from "ICD10CM"
code "ICD-10-CM O35.10X5": 'O35.10X5' from "ICD10CM"
code "ICD-10-CM O35.10X9": 'O35.10X9' from "ICD10CM"
code "ICD-10-CM O35.11X0": 'O35.11X0' from "ICD10CM"
code "ICD-10-CM O35.11X1": 'O35.11X1' from "ICD10CM"
code "ICD-10-CM O35.11X2": 'O35.11X2' from "ICD10CM"
code "ICD-10-CM O35.11X3": 'O35.11X3' from "ICD10CM"
code "ICD-10-CM O35.11X4": 'O35.11X4' from "ICD10CM"
code "ICD-10-CM O35.11X5": 'O35.11X5' from "ICD10CM"
code "ICD-10-CM O35.11X9": 'O35.11X9' from "ICD10CM"
code "ICD-10-CM O35.12X0": 'O35.12X0' from "ICD10CM"
code "ICD-10-CM O35.12X1": 'O35.12X1' from "ICD10CM"
code "ICD-10-CM O35.12X2": 'O35.12X2' from "ICD10CM"
code "ICD-10-CM O35.12X3": 'O35.12X3' from "ICD10CM"
code "ICD-10-CM O35.12X4": 'O35.12X4' from "ICD10CM"
code "ICD-10-CM O35.12X5": 'O35.12X5' from "ICD10CM"
code "ICD-10-CM O35.12X9": 'O35.12X9' from "ICD10CM"
code "ICD-10-CM O35.13X0": 'O35.13X0' from "ICD10CM"
code "ICD-10-CM O35.13X1": 'O35.13X1' from "ICD10CM"
code "ICD-10-CM O35.13X2": 'O35.13X2' from "ICD10CM"
code "ICD-10-CM O35.13X3": 'O35.13X3' from "ICD10CM"
code "ICD-10-CM O35.13X4": 'O35.13X4' from "ICD10CM"
code "ICD-10-CM O35.13X5": 'O35.13X5' from "ICD10CM"
code "ICD-10-CM O35.13X9": 'O35.13X9' from "ICD10CM"
code "ICD-10-CM O35.14X0": 'O35.14X0' from "ICD10CM"
code "ICD-10-CM O35.14X1": 'O35.14X1' from "ICD10CM"
code "ICD-10-CM O35.14X2": 'O35.14X2' from "ICD10CM"
code "ICD-10-CM O35.14X3": 'O35.14X3' from "ICD10CM"
code "ICD-10-CM O35.14X4": 'O35.14X4' from "ICD10CM"
code "ICD-10-CM O35.14X5": 'O35.14X5' from "ICD10CM"
code "ICD-10-CM O35.14X9": 'O35.14X9' from "ICD10CM"
code "ICD-10-CM O35.15X0": 'O35.15X0' from "ICD10CM"
code "ICD-10-CM O35.15X1": 'O35.15X1' from "ICD10CM"
code "ICD-10-CM O35.15X2": 'O35.15X2' from "ICD10CM"
code "ICD-10-CM O35.15X3": 'O35.15X3' from "ICD10CM"
code "ICD-10-CM O35.15X4": 'O35.15X4' from "ICD10CM"
code "ICD-10-CM O35.15X5": 'O35.15X5' from "ICD10CM"
code "ICD-10-CM O35.15X9": 'O35.15X9' from "ICD10CM"
code "ICD-10-CM O35.19X0": 'O35.19X0' from "ICD10CM"
code "ICD-10-CM O35.19X1": 'O35.19X1' from "ICD10CM"
code "ICD-10-CM O35.19X2": 'O35.19X2' from "ICD10CM"
code "ICD-10-CM O35.19X3": 'O35.19X3' from "ICD10CM"
code "ICD-10-CM O35.19X4": 'O35.19X4' from "ICD10CM"
code "ICD-10-CM O35.19X5": 'O35.19X5' from "ICD10CM"
code "ICD-10-CM O35.19X9": 'O35.19X9' from "ICD10CM"
code "ICD-10-CM O35.2XX0": 'O35.2XX0' from "ICD10CM"
code "ICD-10-CM O35.2XX1": 'O35.2XX1' from "ICD10CM"
code "ICD-10-CM O35.2XX2": 'O35.2XX2' from "ICD10CM"
code "ICD-10-CM O35.2XX3": 'O35.2XX3' from "ICD10CM"
code "ICD-10-CM O35.2XX4": 'O35.2XX4' from "ICD10CM"
code "ICD-10-CM O35.2XX5": 'O35.2XX5' from "ICD10CM"
code "ICD-10-CM O35.2XX9": 'O35.2XX9' from "ICD10CM"
code "ICD-10-CM O35.3XX0": 'O35.3XX0' from "ICD10CM"
code "ICD-10-CM O35.3XX1": 'O35.3XX1' from "ICD10CM"
code "ICD-10-CM O35.3XX2": 'O35.3XX2' from "ICD10CM"
code "ICD-10-CM O35.3XX3": 'O35.3XX3' from "ICD10CM"
code "ICD-10-CM O35.3XX4": 'O35.3XX4' from "ICD10CM"
code "ICD-10-CM O35.3XX5": 'O35.3XX5' from "ICD10CM"
code "ICD-10-CM O35.3XX9": 'O35.3XX9' from "ICD10CM"
code "ICD-10-CM O35.4XX0": 'O35.4XX0' from "ICD10CM"
code "ICD-10-CM O35.4XX1": 'O35.4XX1' from "ICD10CM"
code "ICD-10-CM O35.4XX2": 'O35.4XX2' from "ICD10CM"
code "ICD-10-CM O35.4XX3": 'O35.4XX3' from "ICD10CM"
code "ICD-10-CM O35.4XX4": 'O35.4XX4' from "ICD10CM"
code "ICD-10-CM O35.4XX5": 'O35.4XX5' from "ICD10CM"
code "ICD-10-CM O35.4XX9": 'O35.4XX9' from "ICD10CM"
code "ICD-10-CM O35.5XX0": 'O35.5XX0' from "ICD10CM"
code "ICD-10-CM O35.5XX1": 'O35.5XX1' from "ICD10CM"
code "ICD-10-CM O35.5XX2": 'O35.5XX2' from "ICD10CM"
code "ICD-10-CM O35.5XX3": 'O35.5XX3' from "ICD10CM"
code "ICD-10-CM O35.5XX4": 'O35.5XX4' from "ICD10CM"
code "ICD-10-CM O35.5XX5": 'O35.5XX5' from "ICD10CM"
code "ICD-10-CM O35.5XX9": 'O35.5XX9' from "ICD10CM"
code "ICD-10-CM O35.6XX0": 'O35.6XX0' from "ICD10CM"
code "ICD-10-CM O35.6XX1": 'O35.6XX1' from "ICD10CM"
code "ICD-10-CM O35.6XX2": 'O35.6XX2' from "ICD10CM"
code "ICD-10-CM O35.6XX3": 'O35.6XX3' from "ICD10CM"
code "ICD-10-CM O35.6XX4": 'O35.6XX4' from "ICD10CM"
code "ICD-10-CM O35.6XX5": 'O35.6XX5' from "ICD10CM"
code "ICD-10-CM O35.6XX9": 'O35.6XX9' from "ICD10CM"
code "ICD-10-CM O35.7XX0": 'O35.7XX0' from "ICD10CM"
code "ICD-10-CM O35.7XX1": 'O35.7XX1' from "ICD10CM"
code "ICD-10-CM O35.7XX2": 'O35.7XX2' from "ICD10CM"
code "ICD-10-CM O35.7XX3": 'O35.7XX3' from "ICD10CM"
code "ICD-10-CM O35.7XX4": 'O35.7XX4' from "ICD10CM"
code "ICD-10-CM O35.7XX5": 'O35.7XX5' from "ICD10CM"
code "ICD-10-CM O35.7XX9": 'O35.7XX9' from "ICD10CM"
code "ICD-10-CM O35.8XX0": 'O35.8XX0' from "ICD10CM"
code "ICD-10-CM O35.8XX1": 'O35.8XX1' from "ICD10CM"
code "ICD-10-CM O35.8XX2": 'O35.8XX2' from "ICD10CM"
code "ICD-10-CM O35.8XX3": 'O35.8XX3' from "ICD10CM"
code "ICD-10-CM O35.8XX4": 'O35.8XX4' from "ICD10CM"
code "ICD-10-CM O35.8XX5": 'O35.8XX5' from "ICD10CM"
code "ICD-10-CM O35.8XX9": 'O35.8XX9' from "ICD10CM"
code "ICD-10-CM O35.9XX0": 'O35.9XX0' from "ICD10CM"
code "ICD-10-CM O35.9XX1": 'O35.9XX1' from "ICD10CM"
code "ICD-10-CM O35.9XX2": 'O35.9XX2' from "ICD10CM"
code "ICD-10-CM O35.9XX3": 'O35.9XX3' from "ICD10CM"
code "ICD-10-CM O35.9XX4": 'O35.9XX4' from "ICD10CM"
code "ICD-10-CM O35.9XX5": 'O35.9XX5' from "ICD10CM"
code "ICD-10-CM O35.9XX9": 'O35.9XX9' from "ICD10CM"
code "ICD-10-CM O35.AXX0": 'O35.AXX0' from "ICD10CM"
code "ICD-10-CM O35.AXX1": 'O35.AXX1' from "ICD10CM"
code "ICD-10-CM O35.AXX2": 'O35.AXX2' from "ICD10CM"
code "ICD-10-CM O35.AXX3": 'O35.AXX3' from "ICD10CM"
code "ICD-10-CM O35.AXX4": 'O35.AXX4' from "ICD10CM"
code "ICD-10-CM O35.AXX5": 'O35.AXX5' from "ICD10CM"
code "ICD-10-CM O35.AXX9": 'O35.AXX9' from "ICD10CM"
code "ICD-10-CM O35.BXX0": 'O35.BXX0' from "ICD10CM"
code "ICD-10-CM O35.BXX1": 'O35.BXX1' from "ICD10CM"
code "ICD-10-CM O35.BXX2": 'O35.BXX2' from "ICD10CM"
code "ICD-10-CM O35.BXX3": 'O35.BXX3' from "ICD10CM"
code "ICD-10-CM O35.BXX4": 'O35.BXX4' from "ICD10CM"
code "ICD-10-CM O35.BXX5": 'O35.BXX5' from "ICD10CM"
code "ICD-10-CM O35.BXX9": 'O35.BXX9' from "ICD10CM"
code "ICD-10-CM O35.CXX0": 'O35.CXX0' from "ICD10CM"
code "ICD-10-CM O35.CXX1": 'O35.CXX1' from "ICD10CM"
code "ICD-10-CM O35.CXX2": 'O35.CXX2' from "ICD10CM"
code "ICD-10-CM O35.CXX3": 'O35.CXX3' from "ICD10CM"
code "ICD-10-CM O35.CXX4": 'O35.CXX4' from "ICD10CM"
code "ICD-10-CM O35.CXX5": 'O35.CXX5' from "ICD10CM"
code "ICD-10-CM O35.CXX9": 'O35.CXX9' from "ICD10CM"
code "ICD-10-CM O35.DXX0": 'O35.DXX0' from "ICD10CM"
code "ICD-10-CM O35.DXX1": 'O35.DXX1' from "ICD10CM"
code "ICD-10-CM O35.DXX2": 'O35.DXX2' from "ICD10CM"
code "ICD-10-CM O35.DXX3": 'O35.DXX3' from "ICD10CM"
code "ICD-10-CM O35.DXX4": 'O35.DXX4' from "ICD10CM"
code "ICD-10-CM O35.DXX5": 'O35.DXX5' from "ICD10CM"
code "ICD-10-CM O35.DXX9": 'O35.DXX9' from "ICD10CM"
code "ICD-10-CM O35.EXX0": 'O35.EXX0' from "ICD10CM"
code "ICD-10-CM O35.EXX1": 'O35.EXX1' from "ICD10CM"
code "ICD-10-CM O35.EXX2": 'O35.EXX2' from "ICD10CM"
code "ICD-10-CM O35.EXX3": 'O35.EXX3' from "ICD10CM"
code "ICD-10-CM O35.EXX4": 'O35.EXX4' from "ICD10CM"
code "ICD-10-CM O35.EXX5": 'O35.EXX5' from "ICD10CM"
code "ICD-10-CM O35.EXX9": 'O35.EXX9' from "ICD10CM"
code "ICD-10-CM O35.FXX0": 'O35.FXX0' from "ICD10CM"
code "ICD-10-CM O35.FXX1": 'O35.FXX1' from "ICD10CM"
code "ICD-10-CM O35.FXX2": 'O35.FXX2' from "ICD10CM"
code "ICD-10-CM O35.FXX3": 'O35.FXX3' from "ICD10CM"
code "ICD-10-CM O35.FXX4": 'O35.FXX4' from "ICD10CM"
code "ICD-10-CM O35.FXX5": 'O35.FXX5' from "ICD10CM"
code "ICD-10-CM O35.FXX9": 'O35.FXX9' from "ICD10CM"
code "ICD-10-CM O35.GXX0": 'O35.GXX0' from "ICD10CM"
code "ICD-10-CM O35.GXX1": 'O35.GXX1' from "ICD10CM"
code "ICD-10-CM O35.GXX2": 'O35.GXX2' from "ICD10CM"
code "ICD-10-CM O35.GXX3": 'O35.GXX3' from "ICD10CM"
code "ICD-10-CM O35.GXX4": 'O35.GXX4' from "ICD10CM"
code "ICD-10-CM O35.GXX5": 'O35.GXX5' from "ICD10CM"
code "ICD-10-CM O35.GXX9": 'O35.GXX9' from "ICD10CM"
code "ICD-10-CM O35.HXX0": 'O35.HXX0' from "ICD10CM"
code "ICD-10-CM O35.HXX1": 'O35.HXX1' from "ICD10CM"
code "ICD-10-CM O35.HXX2": 'O35.HXX2' from "ICD10CM"
code "ICD-10-CM O35.HXX3": 'O35.HXX3' from "ICD10CM"
code "ICD-10-CM O35.HXX4": 'O35.HXX4' from "ICD10CM"
code "ICD-10-CM O35.HXX5": 'O35.HXX5' from "ICD10CM"
code "ICD-10-CM O35.HXX9": 'O35.HXX9' from "ICD10CM"
code "ICD-10-CM O36.0110": 'O36.0110' from "ICD10CM"
code "ICD-10-CM O36.0111": 'O36.0111' from "ICD10CM"
code "ICD-10-CM O36.0112": 'O36.0112' from "ICD10CM"
code "ICD-10-CM O36.0113": 'O36.0113' from "ICD10CM"
code "ICD-10-CM O36.0114": 'O36.0114' from "ICD10CM"
code "ICD-10-CM O36.0115": 'O36.0115' from "ICD10CM"
code "ICD-10-CM O36.0119": 'O36.0119' from "ICD10CM"
code "ICD-10-CM O36.0120": 'O36.0120' from "ICD10CM"
code "ICD-10-CM O36.0121": 'O36.0121' from "ICD10CM"
code "ICD-10-CM O36.0122": 'O36.0122' from "ICD10CM"
code "ICD-10-CM O36.0123": 'O36.0123' from "ICD10CM"
code "ICD-10-CM O36.0124": 'O36.0124' from "ICD10CM"
code "ICD-10-CM O36.0125": 'O36.0125' from "ICD10CM"
code "ICD-10-CM O36.0129": 'O36.0129' from "ICD10CM"
code "ICD-10-CM O36.0130": 'O36.0130' from "ICD10CM"
code "ICD-10-CM O36.0131": 'O36.0131' from "ICD10CM"
code "ICD-10-CM O36.0132": 'O36.0132' from "ICD10CM"
code "ICD-10-CM O36.0133": 'O36.0133' from "ICD10CM"
code "ICD-10-CM O36.0134": 'O36.0134' from "ICD10CM"
code "ICD-10-CM O36.0135": 'O36.0135' from "ICD10CM"
code "ICD-10-CM O36.0139": 'O36.0139' from "ICD10CM"
code "ICD-10-CM O36.0190": 'O36.0190' from "ICD10CM"
code "ICD-10-CM O36.0191": 'O36.0191' from "ICD10CM"
code "ICD-10-CM O36.0192": 'O36.0192' from "ICD10CM"
code "ICD-10-CM O36.0193": 'O36.0193' from "ICD10CM"
code "ICD-10-CM O36.0194": 'O36.0194' from "ICD10CM"
code "ICD-10-CM O36.0195": 'O36.0195' from "ICD10CM"
code "ICD-10-CM O36.0199": 'O36.0199' from "ICD10CM"
code "ICD-10-CM O36.0910": 'O36.0910' from "ICD10CM"
code "ICD-10-CM O36.0911": 'O36.0911' from "ICD10CM"
code "ICD-10-CM O36.0912": 'O36.0912' from "ICD10CM"
code "ICD-10-CM O36.0913": 'O36.0913' from "ICD10CM"
code "ICD-10-CM O36.0914": 'O36.0914' from "ICD10CM"
code "ICD-10-CM O36.0915": 'O36.0915' from "ICD10CM"
code "ICD-10-CM O36.0919": 'O36.0919' from "ICD10CM"
code "ICD-10-CM O36.0920": 'O36.0920' from "ICD10CM"
code "ICD-10-CM O36.0921": 'O36.0921' from "ICD10CM"
code "ICD-10-CM O36.0922": 'O36.0922' from "ICD10CM"
code "ICD-10-CM O36.0923": 'O36.0923' from "ICD10CM"
code "ICD-10-CM O36.0924": 'O36.0924' from "ICD10CM"
code "ICD-10-CM O36.0925": 'O36.0925' from "ICD10CM"
code "ICD-10-CM O36.0929": 'O36.0929' from "ICD10CM"
code "ICD-10-CM O36.0930": 'O36.0930' from "ICD10CM"
code "ICD-10-CM O36.0931": 'O36.0931' from "ICD10CM"
code "ICD-10-CM O36.0932": 'O36.0932' from "ICD10CM"
code "ICD-10-CM O36.0933": 'O36.0933' from "ICD10CM"
code "ICD-10-CM O36.0934": 'O36.0934' from "ICD10CM"
code "ICD-10-CM O36.0935": 'O36.0935' from "ICD10CM"
code "ICD-10-CM O36.0939": 'O36.0939' from "ICD10CM"
code "ICD-10-CM O36.0990": 'O36.0990' from "ICD10CM"
code "ICD-10-CM O36.0991": 'O36.0991' from "ICD10CM"
code "ICD-10-CM O36.0992": 'O36.0992' from "ICD10CM"
code "ICD-10-CM O36.0993": 'O36.0993' from "ICD10CM"
code "ICD-10-CM O36.0994": 'O36.0994' from "ICD10CM"
code "ICD-10-CM O36.0995": 'O36.0995' from "ICD10CM"
code "ICD-10-CM O36.0999": 'O36.0999' from "ICD10CM"
code "ICD-10-CM O36.1110": 'O36.1110' from "ICD10CM"
code "ICD-10-CM O36.1111": 'O36.1111' from "ICD10CM"
code "ICD-10-CM O36.1112": 'O36.1112' from "ICD10CM"
code "ICD-10-CM O36.1113": 'O36.1113' from "ICD10CM"
code "ICD-10-CM O36.1114": 'O36.1114' from "ICD10CM"
code "ICD-10-CM O36.1115": 'O36.1115' from "ICD10CM"
code "ICD-10-CM O36.1119": 'O36.1119' from "ICD10CM"
code "ICD-10-CM O36.1120": 'O36.1120' from "ICD10CM"
code "ICD-10-CM O36.1121": 'O36.1121' from "ICD10CM"
code "ICD-10-CM O36.1122": 'O36.1122' from "ICD10CM"
code "ICD-10-CM O36.1123": 'O36.1123' from "ICD10CM"
code "ICD-10-CM O36.1124": 'O36.1124' from "ICD10CM"
code "ICD-10-CM O36.1125": 'O36.1125' from "ICD10CM"
code "ICD-10-CM O36.1129": 'O36.1129' from "ICD10CM"
code "ICD-10-CM O36.1130": 'O36.1130' from "ICD10CM"
code "ICD-10-CM O36.1131": 'O36.1131' from "ICD10CM"
code "ICD-10-CM O36.1132": 'O36.1132' from "ICD10CM"
code "ICD-10-CM O36.1133": 'O36.1133' from "ICD10CM"
code "ICD-10-CM O36.1134": 'O36.1134' from "ICD10CM"
code "ICD-10-CM O36.1135": 'O36.1135' from "ICD10CM"
code "ICD-10-CM O36.1139": 'O36.1139' from "ICD10CM"
code "ICD-10-CM O36.1190": 'O36.1190' from "ICD10CM"
code "ICD-10-CM O36.1191": 'O36.1191' from "ICD10CM"
code "ICD-10-CM O36.1192": 'O36.1192' from "ICD10CM"
code "ICD-10-CM O36.1193": 'O36.1193' from "ICD10CM"
code "ICD-10-CM O36.1194": 'O36.1194' from "ICD10CM"
code "ICD-10-CM O36.1195": 'O36.1195' from "ICD10CM"
code "ICD-10-CM O36.1199": 'O36.1199' from "ICD10CM"
code "ICD-10-CM O36.1910": 'O36.1910' from "ICD10CM"
code "ICD-10-CM O36.1911": 'O36.1911' from "ICD10CM"
code "ICD-10-CM O36.1912": 'O36.1912' from "ICD10CM"
code "ICD-10-CM O36.1913": 'O36.1913' from "ICD10CM"
code "ICD-10-CM O36.1914": 'O36.1914' from "ICD10CM"
code "ICD-10-CM O36.1915": 'O36.1915' from "ICD10CM"
code "ICD-10-CM O36.1919": 'O36.1919' from "ICD10CM"
code "ICD-10-CM O36.1920": 'O36.1920' from "ICD10CM"
code "ICD-10-CM O36.1921": 'O36.1921' from "ICD10CM"
code "ICD-10-CM O36.1922": 'O36.1922' from "ICD10CM"
code "ICD-10-CM O36.1923": 'O36.1923' from "ICD10CM"
code "ICD-10-CM O36.1924": 'O36.1924' from "ICD10CM"
code "ICD-10-CM O36.1925": 'O36.1925' from "ICD10CM"
code "ICD-10-CM O36.1929": 'O36.1929' from "ICD10CM"
code "ICD-10-CM O36.1930": 'O36.1930' from "ICD10CM"
code "ICD-10-CM O36.1931": 'O36.1931' from "ICD10CM"
code "ICD-10-CM O36.1932": 'O36.1932' from "ICD10CM"
code "ICD-10-CM O36.1933": 'O36.1933' from "ICD10CM"
code "ICD-10-CM O36.1934": 'O36.1934' from "ICD10CM"
code "ICD-10-CM O36.1935": 'O36.1935' from "ICD10CM"
code "ICD-10-CM O36.1939": 'O36.1939' from "ICD10CM"
code "ICD-10-CM O36.1990": 'O36.1990' from "ICD10CM"
code "ICD-10-CM O36.1991": 'O36.1991' from "ICD10CM"
code "ICD-10-CM O36.1992": 'O36.1992' from "ICD10CM"
code "ICD-10-CM O36.1993": 'O36.1993' from "ICD10CM"
code "ICD-10-CM O36.1994": 'O36.1994' from "ICD10CM"
code "ICD-10-CM O36.1995": 'O36.1995' from "ICD10CM"
code "ICD-10-CM O36.1999": 'O36.1999' from "ICD10CM"
code "ICD-10-CM O36.20X0": 'O36.20X0' from "ICD10CM"
code "ICD-10-CM O36.20X1": 'O36.20X1' from "ICD10CM"
code "ICD-10-CM O36.20X2": 'O36.20X2' from "ICD10CM"
code "ICD-10-CM O36.20X3": 'O36.20X3' from "ICD10CM"
code "ICD-10-CM O36.20X4": 'O36.20X4' from "ICD10CM"
code "ICD-10-CM O36.20X5": 'O36.20X5' from "ICD10CM"
code "ICD-10-CM O36.20X9": 'O36.20X9' from "ICD10CM"
code "ICD-10-CM O36.21X0": 'O36.21X0' from "ICD10CM"
code "ICD-10-CM O36.21X1": 'O36.21X1' from "ICD10CM"
code "ICD-10-CM O36.21X2": 'O36.21X2' from "ICD10CM"
code "ICD-10-CM O36.21X3": 'O36.21X3' from "ICD10CM"
code "ICD-10-CM O36.21X4": 'O36.21X4' from "ICD10CM"
code "ICD-10-CM O36.21X5": 'O36.21X5' from "ICD10CM"
code "ICD-10-CM O36.21X9": 'O36.21X9' from "ICD10CM"
code "ICD-10-CM O36.22X0": 'O36.22X0' from "ICD10CM"
code "ICD-10-CM O36.22X1": 'O36.22X1' from "ICD10CM"
code "ICD-10-CM O36.22X2": 'O36.22X2' from "ICD10CM"
code "ICD-10-CM O36.22X3": 'O36.22X3' from "ICD10CM"
code "ICD-10-CM O36.22X4": 'O36.22X4' from "ICD10CM"
code "ICD-10-CM O36.22X5": 'O36.22X5' from "ICD10CM"
code "ICD-10-CM O36.22X9": 'O36.22X9' from "ICD10CM"
code "ICD-10-CM O36.23X0": 'O36.23X0' from "ICD10CM"
code "ICD-10-CM O36.23X1": 'O36.23X1' from "ICD10CM"
code "ICD-10-CM O36.23X2": 'O36.23X2' from "ICD10CM"
code "ICD-10-CM O36.23X3": 'O36.23X3' from "ICD10CM"
code "ICD-10-CM O36.23X4": 'O36.23X4' from "ICD10CM"
code "ICD-10-CM O36.23X5": 'O36.23X5' from "ICD10CM"
code "ICD-10-CM O36.23X9": 'O36.23X9' from "ICD10CM"
code "ICD-10-CM O36.5110": 'O36.5110' from "ICD10CM"
code "ICD-10-CM O36.5111": 'O36.5111' from "ICD10CM"
code "ICD-10-CM O36.5112": 'O36.5112' from "ICD10CM"
code "ICD-10-CM O36.5113": 'O36.5113' from "ICD10CM"
code "ICD-10-CM O36.5114": 'O36.5114' from "ICD10CM"
code "ICD-10-CM O36.5115": 'O36.5115' from "ICD10CM"
code "ICD-10-CM O36.5119": 'O36.5119' from "ICD10CM"
code "ICD-10-CM O36.5120": 'O36.5120' from "ICD10CM"
code "ICD-10-CM O36.5121": 'O36.5121' from "ICD10CM"
code "ICD-10-CM O36.5122": 'O36.5122' from "ICD10CM"
code "ICD-10-CM O36.5123": 'O36.5123' from "ICD10CM"
code "ICD-10-CM O36.5124": 'O36.5124' from "ICD10CM"
code "ICD-10-CM O36.5125": 'O36.5125' from "ICD10CM"
code "ICD-10-CM O36.5129": 'O36.5129' from "ICD10CM"
code "ICD-10-CM O36.5130": 'O36.5130' from "ICD10CM"
code "ICD-10-CM O36.5131": 'O36.5131' from "ICD10CM"
code "ICD-10-CM O36.5132": 'O36.5132' from "ICD10CM"
code "ICD-10-CM O36.5133": 'O36.5133' from "ICD10CM"
code "ICD-10-CM O36.5134": 'O36.5134' from "ICD10CM"
code "ICD-10-CM O36.5135": 'O36.5135' from "ICD10CM"
code "ICD-10-CM O36.5139": 'O36.5139' from "ICD10CM"
code "ICD-10-CM O36.5190": 'O36.5190' from "ICD10CM"
code "ICD-10-CM O36.5191": 'O36.5191' from "ICD10CM"
code "ICD-10-CM O36.5192": 'O36.5192' from "ICD10CM"
code "ICD-10-CM O36.5193": 'O36.5193' from "ICD10CM"
code "ICD-10-CM O36.5194": 'O36.5194' from "ICD10CM"
code "ICD-10-CM O36.5195": 'O36.5195' from "ICD10CM"
code "ICD-10-CM O36.5199": 'O36.5199' from "ICD10CM"
code "ICD-10-CM O36.5910": 'O36.5910' from "ICD10CM"
code "ICD-10-CM O36.5911": 'O36.5911' from "ICD10CM"
code "ICD-10-CM O36.5912": 'O36.5912' from "ICD10CM"
code "ICD-10-CM O36.5913": 'O36.5913' from "ICD10CM"
code "ICD-10-CM O36.5914": 'O36.5914' from "ICD10CM"
code "ICD-10-CM O36.5915": 'O36.5915' from "ICD10CM"
code "ICD-10-CM O36.5919": 'O36.5919' from "ICD10CM"
code "ICD-10-CM O36.5920": 'O36.5920' from "ICD10CM"
code "ICD-10-CM O36.5921": 'O36.5921' from "ICD10CM"
code "ICD-10-CM O36.5922": 'O36.5922' from "ICD10CM"
code "ICD-10-CM O36.5923": 'O36.5923' from "ICD10CM"
code "ICD-10-CM O36.5924": 'O36.5924' from "ICD10CM"
code "ICD-10-CM O36.5925": 'O36.5925' from "ICD10CM"
code "ICD-10-CM O36.5929": 'O36.5929' from "ICD10CM"
code "ICD-10-CM O36.5930": 'O36.5930' from "ICD10CM"
code "ICD-10-CM O36.5931": 'O36.5931' from "ICD10CM"
code "ICD-10-CM O36.5932": 'O36.5932' from "ICD10CM"
code "ICD-10-CM O36.5933": 'O36.5933' from "ICD10CM"
code "ICD-10-CM O36.5934": 'O36.5934' from "ICD10CM"
code "ICD-10-CM O36.5935": 'O36.5935' from "ICD10CM"
code "ICD-10-CM O36.5939": 'O36.5939' from "ICD10CM"
code "ICD-10-CM O36.5990": 'O36.5990' from "ICD10CM"
code "ICD-10-CM O36.5991": 'O36.5991' from "ICD10CM"
code "ICD-10-CM O36.5992": 'O36.5992' from "ICD10CM"
code "ICD-10-CM O36.5993": 'O36.5993' from "ICD10CM"
code "ICD-10-CM O36.5994": 'O36.5994' from "ICD10CM"
code "ICD-10-CM O36.5995": 'O36.5995' from "ICD10CM"
code "ICD-10-CM O36.5999": 'O36.5999' from "ICD10CM"
code "ICD-10-CM O36.60X0": 'O36.60X0' from "ICD10CM"
code "ICD-10-CM O36.60X1": 'O36.60X1' from "ICD10CM"
code "ICD-10-CM O36.60X2": 'O36.60X2' from "ICD10CM"
code "ICD-10-CM O36.60X3": 'O36.60X3' from "ICD10CM"
code "ICD-10-CM O36.60X4": 'O36.60X4' from "ICD10CM"
code "ICD-10-CM O36.60X5": 'O36.60X5' from "ICD10CM"
code "ICD-10-CM O36.60X9": 'O36.60X9' from "ICD10CM"
code "ICD-10-CM O36.61X0": 'O36.61X0' from "ICD10CM"
code "ICD-10-CM O36.61X1": 'O36.61X1' from "ICD10CM"
code "ICD-10-CM O36.61X2": 'O36.61X2' from "ICD10CM"
code "ICD-10-CM O36.61X3": 'O36.61X3' from "ICD10CM"
code "ICD-10-CM O36.61X4": 'O36.61X4' from "ICD10CM"
code "ICD-10-CM O36.61X5": 'O36.61X5' from "ICD10CM"
code "ICD-10-CM O36.61X9": 'O36.61X9' from "ICD10CM"
code "ICD-10-CM O36.62X0": 'O36.62X0' from "ICD10CM"
code "ICD-10-CM O36.62X1": 'O36.62X1' from "ICD10CM"
code "ICD-10-CM O36.62X2": 'O36.62X2' from "ICD10CM"
code "ICD-10-CM O36.62X3": 'O36.62X3' from "ICD10CM"
code "ICD-10-CM O36.62X4": 'O36.62X4' from "ICD10CM"
code "ICD-10-CM O36.62X5": 'O36.62X5' from "ICD10CM"
code "ICD-10-CM O36.62X9": 'O36.62X9' from "ICD10CM"
code "ICD-10-CM O36.63X0": 'O36.63X0' from "ICD10CM"
code "ICD-10-CM O36.63X1": 'O36.63X1' from "ICD10CM"
code "ICD-10-CM O36.63X2": 'O36.63X2' from "ICD10CM"
code "ICD-10-CM O36.63X3": 'O36.63X3' from "ICD10CM"
code "ICD-10-CM O36.63X4": 'O36.63X4' from "ICD10CM"
code "ICD-10-CM O36.63X5": 'O36.63X5' from "ICD10CM"
code "ICD-10-CM O36.63X9": 'O36.63X9' from "ICD10CM"
code "ICD-10-CM O36.70X0": 'O36.70X0' from "ICD10CM"
code "ICD-10-CM O36.70X1": 'O36.70X1' from "ICD10CM"
code "ICD-10-CM O36.70X2": 'O36.70X2' from "ICD10CM"
code "ICD-10-CM O36.70X3": 'O36.70X3' from "ICD10CM"
code "ICD-10-CM O36.70X4": 'O36.70X4' from "ICD10CM"
code "ICD-10-CM O36.70X5": 'O36.70X5' from "ICD10CM"
code "ICD-10-CM O36.70X9": 'O36.70X9' from "ICD10CM"
code "ICD-10-CM O36.71X0": 'O36.71X0' from "ICD10CM"
code "ICD-10-CM O36.71X1": 'O36.71X1' from "ICD10CM"
code "ICD-10-CM O36.71X2": 'O36.71X2' from "ICD10CM"
code "ICD-10-CM O36.71X3": 'O36.71X3' from "ICD10CM"
code "ICD-10-CM O36.71X4": 'O36.71X4' from "ICD10CM"
code "ICD-10-CM O36.71X5": 'O36.71X5' from "ICD10CM"
code "ICD-10-CM O36.71X9": 'O36.71X9' from "ICD10CM"
code "ICD-10-CM O36.72X0": 'O36.72X0' from "ICD10CM"
code "ICD-10-CM O36.72X1": 'O36.72X1' from "ICD10CM"
code "ICD-10-CM O36.72X2": 'O36.72X2' from "ICD10CM"
code "ICD-10-CM O36.72X3": 'O36.72X3' from "ICD10CM"
code "ICD-10-CM O36.72X4": 'O36.72X4' from "ICD10CM"
code "ICD-10-CM O36.72X5": 'O36.72X5' from "ICD10CM"
code "ICD-10-CM O36.72X9": 'O36.72X9' from "ICD10CM"
code "ICD-10-CM O36.73X0": 'O36.73X0' from "ICD10CM"
code "ICD-10-CM O36.73X1": 'O36.73X1' from "ICD10CM"
code "ICD-10-CM O36.73X2": 'O36.73X2' from "ICD10CM"
code "ICD-10-CM O36.73X3": 'O36.73X3' from "ICD10CM"
code "ICD-10-CM O36.73X4": 'O36.73X4' from "ICD10CM"
code "ICD-10-CM O36.73X5": 'O36.73X5' from "ICD10CM"
code "ICD-10-CM O36.73X9": 'O36.73X9' from "ICD10CM"
code "ICD-10-CM O36.80X0": 'O36.80X0' from "ICD10CM"
code "ICD-10-CM O36.80X1": 'O36.80X1' from "ICD10CM"
code "ICD-10-CM O36.80X2": 'O36.80X2' from "ICD10CM"
code "ICD-10-CM O36.80X3": 'O36.80X3' from "ICD10CM"
code "ICD-10-CM O36.80X4": 'O36.80X4' from "ICD10CM"
code "ICD-10-CM O36.80X5": 'O36.80X5' from "ICD10CM"
code "ICD-10-CM O36.80X9": 'O36.80X9' from "ICD10CM"
code "ICD-10-CM O36.8120": 'O36.8120' from "ICD10CM"
code "ICD-10-CM O36.8121": 'O36.8121' from "ICD10CM"
code "ICD-10-CM O36.8122": 'O36.8122' from "ICD10CM"
code "ICD-10-CM O36.8123": 'O36.8123' from "ICD10CM"
code "ICD-10-CM O36.8124": 'O36.8124' from "ICD10CM"
code "ICD-10-CM O36.8125": 'O36.8125' from "ICD10CM"
code "ICD-10-CM O36.8129": 'O36.8129' from "ICD10CM"
code "ICD-10-CM O36.8130": 'O36.8130' from "ICD10CM"
code "ICD-10-CM O36.8131": 'O36.8131' from "ICD10CM"
code "ICD-10-CM O36.8132": 'O36.8132' from "ICD10CM"
code "ICD-10-CM O36.8133": 'O36.8133' from "ICD10CM"
code "ICD-10-CM O36.8134": 'O36.8134' from "ICD10CM"
code "ICD-10-CM O36.8135": 'O36.8135' from "ICD10CM"
code "ICD-10-CM O36.8139": 'O36.8139' from "ICD10CM"
code "ICD-10-CM O36.8190": 'O36.8190' from "ICD10CM"
code "ICD-10-CM O36.8191": 'O36.8191' from "ICD10CM"
code "ICD-10-CM O36.8192": 'O36.8192' from "ICD10CM"
code "ICD-10-CM O36.8193": 'O36.8193' from "ICD10CM"
code "ICD-10-CM O36.8194": 'O36.8194' from "ICD10CM"
code "ICD-10-CM O36.8195": 'O36.8195' from "ICD10CM"
code "ICD-10-CM O36.8199": 'O36.8199' from "ICD10CM"
code "ICD-10-CM O36.8210": 'O36.8210' from "ICD10CM"
code "ICD-10-CM O36.8211": 'O36.8211' from "ICD10CM"
code "ICD-10-CM O36.8212": 'O36.8212' from "ICD10CM"
code "ICD-10-CM O36.8213": 'O36.8213' from "ICD10CM"
code "ICD-10-CM O36.8214": 'O36.8214' from "ICD10CM"
code "ICD-10-CM O36.8215": 'O36.8215' from "ICD10CM"
code "ICD-10-CM O36.8219": 'O36.8219' from "ICD10CM"
code "ICD-10-CM O36.8220": 'O36.8220' from "ICD10CM"
code "ICD-10-CM O36.8221": 'O36.8221' from "ICD10CM"
code "ICD-10-CM O36.8222": 'O36.8222' from "ICD10CM"
code "ICD-10-CM O36.8223": 'O36.8223' from "ICD10CM"
code "ICD-10-CM O36.8224": 'O36.8224' from "ICD10CM"
code "ICD-10-CM O36.8225": 'O36.8225' from "ICD10CM"
code "ICD-10-CM O36.8229": 'O36.8229' from "ICD10CM"
code "ICD-10-CM O36.8230": 'O36.8230' from "ICD10CM"
code "ICD-10-CM O36.8231": 'O36.8231' from "ICD10CM"
code "ICD-10-CM O36.8232": 'O36.8232' from "ICD10CM"
code "ICD-10-CM O36.8233": 'O36.8233' from "ICD10CM"
code "ICD-10-CM O36.8234": 'O36.8234' from "ICD10CM"
code "ICD-10-CM O36.8235": 'O36.8235' from "ICD10CM"
code "ICD-10-CM O36.8239": 'O36.8239' from "ICD10CM"
code "ICD-10-CM O36.8290": 'O36.8290' from "ICD10CM"
code "ICD-10-CM O36.8291": 'O36.8291' from "ICD10CM"
code "ICD-10-CM O36.8292": 'O36.8292' from "ICD10CM"
code "ICD-10-CM O36.8293": 'O36.8293' from "ICD10CM"
code "ICD-10-CM O36.8294": 'O36.8294' from "ICD10CM"
code "ICD-10-CM O36.8295": 'O36.8295' from "ICD10CM"
code "ICD-10-CM O36.8299": 'O36.8299' from "ICD10CM"
code "ICD-10-CM O36.8310": 'O36.8310' from "ICD10CM"
code "ICD-10-CM O36.8311": 'O36.8311' from "ICD10CM"
code "ICD-10-CM O36.8312": 'O36.8312' from "ICD10CM"
code "ICD-10-CM O36.8313": 'O36.8313' from "ICD10CM"
code "ICD-10-CM O36.8314": 'O36.8314' from "ICD10CM"
code "ICD-10-CM O36.8315": 'O36.8315' from "ICD10CM"
code "ICD-10-CM O36.8319": 'O36.8319' from "ICD10CM"
code "ICD-10-CM O36.8320": 'O36.8320' from "ICD10CM"
code "ICD-10-CM O36.8321": 'O36.8321' from "ICD10CM"
code "ICD-10-CM O36.8322": 'O36.8322' from "ICD10CM"
code "ICD-10-CM O36.8323": 'O36.8323' from "ICD10CM"
code "ICD-10-CM O36.8324": 'O36.8324' from "ICD10CM"
code "ICD-10-CM O36.8325": 'O36.8325' from "ICD10CM"
code "ICD-10-CM O36.8329": 'O36.8329' from "ICD10CM"
code "ICD-10-CM O36.8330": 'O36.8330' from "ICD10CM"
code "ICD-10-CM O36.8331": 'O36.8331' from "ICD10CM"
code "ICD-10-CM O36.8332": 'O36.8332' from "ICD10CM"
code "ICD-10-CM O36.8333": 'O36.8333' from "ICD10CM"
code "ICD-10-CM O36.8334": 'O36.8334' from "ICD10CM"
code "ICD-10-CM O36.8335": 'O36.8335' from "ICD10CM"
code "ICD-10-CM O36.8339": 'O36.8339' from "ICD10CM"
code "ICD-10-CM O36.8390": 'O36.8390' from "ICD10CM"
code "ICD-10-CM O36.8391": 'O36.8391' from "ICD10CM"
code "ICD-10-CM O36.8392": 'O36.8392' from "ICD10CM"
code "ICD-10-CM O36.8393": 'O36.8393' from "ICD10CM"
code "ICD-10-CM O36.8394": 'O36.8394' from "ICD10CM"
code "ICD-10-CM O36.8395": 'O36.8395' from "ICD10CM"
code "ICD-10-CM O36.8399": 'O36.8399' from "ICD10CM"
code "ICD-10-CM O36.8910": 'O36.8910' from "ICD10CM"
code "ICD-10-CM O36.8911": 'O36.8911' from "ICD10CM"
code "ICD-10-CM O36.8912": 'O36.8912' from "ICD10CM"
code "ICD-10-CM O36.8913": 'O36.8913' from "ICD10CM"
code "ICD-10-CM O36.8914": 'O36.8914' from "ICD10CM"
code "ICD-10-CM O36.8915": 'O36.8915' from "ICD10CM"
code "ICD-10-CM O36.8919": 'O36.8919' from "ICD10CM"
code "ICD-10-CM O36.8920": 'O36.8920' from "ICD10CM"
code "ICD-10-CM O36.8921": 'O36.8921' from "ICD10CM"
code "ICD-10-CM O36.8922": 'O36.8922' from "ICD10CM"
code "ICD-10-CM O36.8923": 'O36.8923' from "ICD10CM"
code "ICD-10-CM O36.8924": 'O36.8924' from "ICD10CM"
code "ICD-10-CM O36.8925": 'O36.8925' from "ICD10CM"
code "ICD-10-CM O36.8929": 'O36.8929' from "ICD10CM"
code "ICD-10-CM O36.8930": 'O36.8930' from "ICD10CM"
code "ICD-10-CM O36.8931": 'O36.8931' from "ICD10CM"
code "ICD-10-CM O36.8932": 'O36.8932' from "ICD10CM"
code "ICD-10-CM O36.8933": 'O36.8933' from "ICD10CM"
code "ICD-10-CM O36.8934": 'O36.8934' from "ICD10CM"
code "ICD-10-CM O36.8935": 'O36.8935' from "ICD10CM"
code "ICD-10-CM O36.8939": 'O36.8939' from "ICD10CM"
code "ICD-10-CM O36.8990": 'O36.8990' from "ICD10CM"
code "ICD-10-CM O36.8991": 'O36.8991' from "ICD10CM"
code "ICD-10-CM O36.8992": 'O36.8992' from "ICD10CM"
code "ICD-10-CM O36.8993": 'O36.8993' from "ICD10CM"
code "ICD-10-CM O36.8994": 'O36.8994' from "ICD10CM"
code "ICD-10-CM O36.8995": 'O36.8995' from "ICD10CM"
code "ICD-10-CM O36.8999": 'O36.8999' from "ICD10CM"
code "ICD-10-CM O36.90X0": 'O36.90X0' from "ICD10CM"
code "ICD-10-CM O36.90X1": 'O36.90X1' from "ICD10CM"
code "ICD-10-CM O36.90X2": 'O36.90X2' from "ICD10CM"
code "ICD-10-CM O36.90X3": 'O36.90X3' from "ICD10CM"
code "ICD-10-CM O36.90X4": 'O36.90X4' from "ICD10CM"
code "ICD-10-CM O36.90X5": 'O36.90X5' from "ICD10CM"
code "ICD-10-CM O36.90X9": 'O36.90X9' from "ICD10CM"
code "ICD-10-CM O36.91X0": 'O36.91X0' from "ICD10CM"
code "ICD-10-CM O36.91X1": 'O36.91X1' from "ICD10CM"
code "ICD-10-CM O36.91X2": 'O36.91X2' from "ICD10CM"
code "ICD-10-CM O36.91X3": 'O36.91X3' from "ICD10CM"
code "ICD-10-CM O36.91X4": 'O36.91X4' from "ICD10CM"
code "ICD-10-CM O36.91X5": 'O36.91X5' from "ICD10CM"
code "ICD-10-CM O36.91X9": 'O36.91X9' from "ICD10CM"
code "ICD-10-CM O36.92X0": 'O36.92X0' from "ICD10CM"
code "ICD-10-CM O36.92X1": 'O36.92X1' from "ICD10CM"
code "ICD-10-CM O36.92X2": 'O36.92X2' from "ICD10CM"
code "ICD-10-CM O36.92X3": 'O36.92X3' from "ICD10CM"
code "ICD-10-CM O36.92X4": 'O36.92X4' from "ICD10CM"
code "ICD-10-CM O36.92X5": 'O36.92X5' from "ICD10CM"
code "ICD-10-CM O36.92X9": 'O36.92X9' from "ICD10CM"
code "ICD-10-CM O36.93X0": 'O36.93X0' from "ICD10CM"
code "ICD-10-CM O36.93X1": 'O36.93X1' from "ICD10CM"
code "ICD-10-CM O36.93X2": 'O36.93X2' from "ICD10CM"
code "ICD-10-CM O36.93X3": 'O36.93X3' from "ICD10CM"
code "ICD-10-CM O36.93X4": 'O36.93X4' from "ICD10CM"
code "ICD-10-CM O36.93X5": 'O36.93X5' from "ICD10CM"
code "ICD-10-CM O36.93X9": 'O36.93X9' from "ICD10CM"
code "ICD-10-CM O40.1XX0": 'O40.1XX0' from "ICD10CM"
code "ICD-10-CM O40.1XX1": 'O40.1XX1' from "ICD10CM"
code "ICD-10-CM O40.1XX2": 'O40.1XX2' from "ICD10CM"
code "ICD-10-CM O40.1XX3": 'O40.1XX3' from "ICD10CM"
code "ICD-10-CM O40.1XX4": 'O40.1XX4' from "ICD10CM"
code "ICD-10-CM O40.1XX5": 'O40.1XX5' from "ICD10CM"
code "ICD-10-CM O40.1XX9": 'O40.1XX9' from "ICD10CM"
code "ICD-10-CM O40.2XX0": 'O40.2XX0' from "ICD10CM"
code "ICD-10-CM O40.2XX1": 'O40.2XX1' from "ICD10CM"
code "ICD-10-CM O40.2XX2": 'O40.2XX2' from "ICD10CM"
code "ICD-10-CM O40.2XX3": 'O40.2XX3' from "ICD10CM"
code "ICD-10-CM O40.2XX4": 'O40.2XX4' from "ICD10CM"
code "ICD-10-CM O40.2XX5": 'O40.2XX5' from "ICD10CM"
code "ICD-10-CM O40.2XX9": 'O40.2XX9' from "ICD10CM"
code "ICD-10-CM O40.3XX0": 'O40.3XX0' from "ICD10CM"
code "ICD-10-CM O40.3XX1": 'O40.3XX1' from "ICD10CM"
code "ICD-10-CM O40.3XX2": 'O40.3XX2' from "ICD10CM"
code "ICD-10-CM O40.3XX3": 'O40.3XX3' from "ICD10CM"
code "ICD-10-CM O40.3XX4": 'O40.3XX4' from "ICD10CM"
code "ICD-10-CM O40.3XX5": 'O40.3XX5' from "ICD10CM"
code "ICD-10-CM O40.3XX9": 'O40.3XX9' from "ICD10CM"
code "ICD-10-CM O40.9XX0": 'O40.9XX0' from "ICD10CM"
code "ICD-10-CM O40.9XX1": 'O40.9XX1' from "ICD10CM"
code "ICD-10-CM O40.9XX2": 'O40.9XX2' from "ICD10CM"
code "ICD-10-CM O40.9XX3": 'O40.9XX3' from "ICD10CM"
code "ICD-10-CM O40.9XX4": 'O40.9XX4' from "ICD10CM"
code "ICD-10-CM O40.9XX5": 'O40.9XX5' from "ICD10CM"
code "ICD-10-CM O40.9XX9": 'O40.9XX9' from "ICD10CM"
code "ICD-10-CM O41.00X0": 'O41.00X0' from "ICD10CM"
code "ICD-10-CM O41.00X1": 'O41.00X1' from "ICD10CM"
code "ICD-10-CM O41.00X2": 'O41.00X2' from "ICD10CM"
code "ICD-10-CM O41.00X3": 'O41.00X3' from "ICD10CM"
code "ICD-10-CM O41.00X4": 'O41.00X4' from "ICD10CM"
code "ICD-10-CM O41.00X5": 'O41.00X5' from "ICD10CM"
code "ICD-10-CM O41.00X9": 'O41.00X9' from "ICD10CM"
code "ICD-10-CM O41.01X0": 'O41.01X0' from "ICD10CM"
code "ICD-10-CM O41.01X1": 'O41.01X1' from "ICD10CM"
code "ICD-10-CM O41.01X2": 'O41.01X2' from "ICD10CM"
code "ICD-10-CM O41.01X3": 'O41.01X3' from "ICD10CM"
code "ICD-10-CM O41.01X4": 'O41.01X4' from "ICD10CM"
code "ICD-10-CM O41.01X5": 'O41.01X5' from "ICD10CM"
code "ICD-10-CM O41.01X9": 'O41.01X9' from "ICD10CM"
code "ICD-10-CM O41.02X0": 'O41.02X0' from "ICD10CM"
code "ICD-10-CM O41.02X1": 'O41.02X1' from "ICD10CM"
code "ICD-10-CM O41.02X2": 'O41.02X2' from "ICD10CM"
code "ICD-10-CM O41.02X3": 'O41.02X3' from "ICD10CM"
code "ICD-10-CM O41.02X4": 'O41.02X4' from "ICD10CM"
code "ICD-10-CM O41.02X5": 'O41.02X5' from "ICD10CM"
code "ICD-10-CM O41.02X9": 'O41.02X9' from "ICD10CM"
code "ICD-10-CM O41.03X0": 'O41.03X0' from "ICD10CM"
code "ICD-10-CM O41.03X1": 'O41.03X1' from "ICD10CM"
code "ICD-10-CM O41.03X2": 'O41.03X2' from "ICD10CM"
code "ICD-10-CM O41.03X3": 'O41.03X3' from "ICD10CM"
code "ICD-10-CM O41.03X4": 'O41.03X4' from "ICD10CM"
code "ICD-10-CM O41.03X5": 'O41.03X5' from "ICD10CM"
code "ICD-10-CM O41.03X9": 'O41.03X9' from "ICD10CM"
code "ICD-10-CM O41.1010": 'O41.1010' from "ICD10CM"
code "ICD-10-CM O41.1011": 'O41.1011' from "ICD10CM"
code "ICD-10-CM O41.1012": 'O41.1012' from "ICD10CM"
code "ICD-10-CM O41.1013": 'O41.1013' from "ICD10CM"
code "ICD-10-CM O41.1014": 'O41.1014' from "ICD10CM"
code "ICD-10-CM O41.1015": 'O41.1015' from "ICD10CM"
code "ICD-10-CM O41.1019": 'O41.1019' from "ICD10CM"
code "ICD-10-CM O41.1020": 'O41.1020' from "ICD10CM"
code "ICD-10-CM O41.1021": 'O41.1021' from "ICD10CM"
code "ICD-10-CM O41.1022": 'O41.1022' from "ICD10CM"
code "ICD-10-CM O41.1023": 'O41.1023' from "ICD10CM"
code "ICD-10-CM O41.1024": 'O41.1024' from "ICD10CM"
code "ICD-10-CM O41.1025": 'O41.1025' from "ICD10CM"
code "ICD-10-CM O41.1029": 'O41.1029' from "ICD10CM"
code "ICD-10-CM O41.1030": 'O41.1030' from "ICD10CM"
code "ICD-10-CM O41.1031": 'O41.1031' from "ICD10CM"
code "ICD-10-CM O41.1032": 'O41.1032' from "ICD10CM"
code "ICD-10-CM O41.1033": 'O41.1033' from "ICD10CM"
code "ICD-10-CM O41.1034": 'O41.1034' from "ICD10CM"
code "ICD-10-CM O41.1035": 'O41.1035' from "ICD10CM"
code "ICD-10-CM O41.1039": 'O41.1039' from "ICD10CM"
code "ICD-10-CM O41.1090": 'O41.1090' from "ICD10CM"
code "ICD-10-CM O41.1091": 'O41.1091' from "ICD10CM"
code "ICD-10-CM O41.1092": 'O41.1092' from "ICD10CM"
code "ICD-10-CM O41.1093": 'O41.1093' from "ICD10CM"
code "ICD-10-CM O41.1094": 'O41.1094' from "ICD10CM"
code "ICD-10-CM O41.1095": 'O41.1095' from "ICD10CM"
code "ICD-10-CM O41.1099": 'O41.1099' from "ICD10CM"
code "ICD-10-CM O41.1210": 'O41.1210' from "ICD10CM"
code "ICD-10-CM O41.1211": 'O41.1211' from "ICD10CM"
code "ICD-10-CM O41.1212": 'O41.1212' from "ICD10CM"
code "ICD-10-CM O41.1213": 'O41.1213' from "ICD10CM"
code "ICD-10-CM O41.1214": 'O41.1214' from "ICD10CM"
code "ICD-10-CM O41.1215": 'O41.1215' from "ICD10CM"
code "ICD-10-CM O41.1219": 'O41.1219' from "ICD10CM"
code "ICD-10-CM O41.1220": 'O41.1220' from "ICD10CM"
code "ICD-10-CM O41.1221": 'O41.1221' from "ICD10CM"
code "ICD-10-CM O41.1222": 'O41.1222' from "ICD10CM"
code "ICD-10-CM O41.1223": 'O41.1223' from "ICD10CM"
code "ICD-10-CM O41.1224": 'O41.1224' from "ICD10CM"
code "ICD-10-CM O41.1225": 'O41.1225' from "ICD10CM"
code "ICD-10-CM O41.1229": 'O41.1229' from "ICD10CM"
code "ICD-10-CM O41.1230": 'O41.1230' from "ICD10CM"
code "ICD-10-CM O41.1231": 'O41.1231' from "ICD10CM"
code "ICD-10-CM O41.1232": 'O41.1232' from "ICD10CM"
code "ICD-10-CM O41.1233": 'O41.1233' from "ICD10CM"
code "ICD-10-CM O41.1234": 'O41.1234' from "ICD10CM"
code "ICD-10-CM O41.1235": 'O41.1235' from "ICD10CM"
code "ICD-10-CM O41.1239": 'O41.1239' from "ICD10CM"
code "ICD-10-CM O41.1290": 'O41.1290' from "ICD10CM"
code "ICD-10-CM O41.1291": 'O41.1291' from "ICD10CM"
code "ICD-10-CM O41.1292": 'O41.1292' from "ICD10CM"
code "ICD-10-CM O41.1293": 'O41.1293' from "ICD10CM"
code "ICD-10-CM O41.1294": 'O41.1294' from "ICD10CM"
code "ICD-10-CM O41.1295": 'O41.1295' from "ICD10CM"
code "ICD-10-CM O41.1299": 'O41.1299' from "ICD10CM"
code "ICD-10-CM O41.1410": 'O41.1410' from "ICD10CM"
code "ICD-10-CM O41.1411": 'O41.1411' from "ICD10CM"
code "ICD-10-CM O41.1412": 'O41.1412' from "ICD10CM"
code "ICD-10-CM O41.1413": 'O41.1413' from "ICD10CM"
code "ICD-10-CM O41.1414": 'O41.1414' from "ICD10CM"
code "ICD-10-CM O41.1415": 'O41.1415' from "ICD10CM"
code "ICD-10-CM O41.1419": 'O41.1419' from "ICD10CM"
code "ICD-10-CM O41.1420": 'O41.1420' from "ICD10CM"
code "ICD-10-CM O41.1421": 'O41.1421' from "ICD10CM"
code "ICD-10-CM O41.1422": 'O41.1422' from "ICD10CM"
code "ICD-10-CM O41.1423": 'O41.1423' from "ICD10CM"
code "ICD-10-CM O41.1424": 'O41.1424' from "ICD10CM"
code "ICD-10-CM O41.1425": 'O41.1425' from "ICD10CM"
code "ICD-10-CM O41.1429": 'O41.1429' from "ICD10CM"
code "ICD-10-CM O41.1430": 'O41.1430' from "ICD10CM"
code "ICD-10-CM O41.1431": 'O41.1431' from "ICD10CM"
code "ICD-10-CM O41.1432": 'O41.1432' from "ICD10CM"
code "ICD-10-CM O41.1433": 'O41.1433' from "ICD10CM"
code "ICD-10-CM O41.1434": 'O41.1434' from "ICD10CM"
code "ICD-10-CM O41.1435": 'O41.1435' from "ICD10CM"
code "ICD-10-CM O41.1439": 'O41.1439' from "ICD10CM"
code "ICD-10-CM O41.1490": 'O41.1490' from "ICD10CM"
code "ICD-10-CM O41.1491": 'O41.1491' from "ICD10CM"
code "ICD-10-CM O41.1492": 'O41.1492' from "ICD10CM"
code "ICD-10-CM O41.1493": 'O41.1493' from "ICD10CM"
code "ICD-10-CM O41.1494": 'O41.1494' from "ICD10CM"
code "ICD-10-CM O41.1495": 'O41.1495' from "ICD10CM"
code "ICD-10-CM O41.1499": 'O41.1499' from "ICD10CM"
code "ICD-10-CM O41.8X10": 'O41.8X10' from "ICD10CM"
code "ICD-10-CM O41.8X11": 'O41.8X11' from "ICD10CM"
code "ICD-10-CM O41.8X12": 'O41.8X12' from "ICD10CM"
code "ICD-10-CM O41.8X13": 'O41.8X13' from "ICD10CM"
code "ICD-10-CM O41.8X14": 'O41.8X14' from "ICD10CM"
code "ICD-10-CM O41.8X15": 'O41.8X15' from "ICD10CM"
code "ICD-10-CM O41.8X19": 'O41.8X19' from "ICD10CM"
code "ICD-10-CM O41.8X20": 'O41.8X20' from "ICD10CM"
code "ICD-10-CM O41.8X21": 'O41.8X21' from "ICD10CM"
code "ICD-10-CM O41.8X22": 'O41.8X22' from "ICD10CM"
code "ICD-10-CM O41.8X23": 'O41.8X23' from "ICD10CM"
code "ICD-10-CM O41.8X24": 'O41.8X24' from "ICD10CM"
code "ICD-10-CM O41.8X25": 'O41.8X25' from "ICD10CM"
code "ICD-10-CM O41.8X29": 'O41.8X29' from "ICD10CM"
code "ICD-10-CM O41.8X30": 'O41.8X30' from "ICD10CM"
code "ICD-10-CM O41.8X31": 'O41.8X31' from "ICD10CM"
code "ICD-10-CM O41.8X32": 'O41.8X32' from "ICD10CM"
code "ICD-10-CM O41.8X33": 'O41.8X33' from "ICD10CM"
code "ICD-10-CM O41.8X34": 'O41.8X34' from "ICD10CM"
code "ICD-10-CM O41.8X35": 'O41.8X35' from "ICD10CM"
code "ICD-10-CM O41.8X39": 'O41.8X39' from "ICD10CM"
code "ICD-10-CM O41.8X90": 'O41.8X90' from "ICD10CM"
code "ICD-10-CM O41.8X91": 'O41.8X91' from "ICD10CM"
code "ICD-10-CM O41.8X92": 'O41.8X92' from "ICD10CM"
code "ICD-10-CM O41.8X93": 'O41.8X93' from "ICD10CM"
code "ICD-10-CM O41.8X94": 'O41.8X94' from "ICD10CM"
code "ICD-10-CM O41.8X95": 'O41.8X95' from "ICD10CM"
code "ICD-10-CM O41.8X99": 'O41.8X99' from "ICD10CM"
code "ICD-10-CM O41.90X0": 'O41.90X0' from "ICD10CM"
code "ICD-10-CM O41.90X1": 'O41.90X1' from "ICD10CM"
code "ICD-10-CM O41.90X2": 'O41.90X2' from "ICD10CM"
code "ICD-10-CM O41.90X3": 'O41.90X3' from "ICD10CM"
code "ICD-10-CM O41.90X4": 'O41.90X4' from "ICD10CM"
code "ICD-10-CM O41.90X5": 'O41.90X5' from "ICD10CM"
code "ICD-10-CM O41.90X9": 'O41.90X9' from "ICD10CM"
code "ICD-10-CM O41.91X0": 'O41.91X0' from "ICD10CM"
code "ICD-10-CM O41.91X1": 'O41.91X1' from "ICD10CM"
code "ICD-10-CM O41.91X2": 'O41.91X2' from "ICD10CM"
code "ICD-10-CM O41.91X3": 'O41.91X3' from "ICD10CM"
code "ICD-10-CM O41.91X4": 'O41.91X4' from "ICD10CM"
code "ICD-10-CM O41.91X5": 'O41.91X5' from "ICD10CM"
code "ICD-10-CM O41.91X9": 'O41.91X9' from "ICD10CM"
code "ICD-10-CM O41.92X0": 'O41.92X0' from "ICD10CM"
code "ICD-10-CM O41.92X1": 'O41.92X1' from "ICD10CM"
code "ICD-10-CM O41.92X2": 'O41.92X2' from "ICD10CM"
code "ICD-10-CM O41.92X3": 'O41.92X3' from "ICD10CM"
code "ICD-10-CM O41.92X4": 'O41.92X4' from "ICD10CM"
code "ICD-10-CM O41.92X5": 'O41.92X5' from "ICD10CM"
code "ICD-10-CM O41.92X9": 'O41.92X9' from "ICD10CM"
code "ICD-10-CM O41.93X0": 'O41.93X0' from "ICD10CM"
code "ICD-10-CM O41.93X1": 'O41.93X1' from "ICD10CM"
code "ICD-10-CM O41.93X2": 'O41.93X2' from "ICD10CM"
code "ICD-10-CM O41.93X3": 'O41.93X3' from "ICD10CM"
code "ICD-10-CM O41.93X4": 'O41.93X4' from "ICD10CM"
code "ICD-10-CM O41.93X5": 'O41.93X5' from "ICD10CM"
code "ICD-10-CM O41.93X9": 'O41.93X9' from "ICD10CM"
code "ICD-10-CM O43.011": 'O43.011' from "ICD10CM"
code "ICD-10-CM O43.012": 'O43.012' from "ICD10CM"
code "ICD-10-CM O43.013": 'O43.013' from "ICD10CM"
code "ICD-10-CM O43.019": 'O43.019' from "ICD10CM"
code "ICD-10-CM O43.021": 'O43.021' from "ICD10CM"
code "ICD-10-CM O43.022": 'O43.022' from "ICD10CM"
code "ICD-10-CM O43.023": 'O43.023' from "ICD10CM"
code "ICD-10-CM O43.029": 'O43.029' from "ICD10CM"
code "ICD-10-CM O43.101": 'O43.101' from "ICD10CM"
code "ICD-10-CM O43.102": 'O43.102' from "ICD10CM"
code "ICD-10-CM O43.103": 'O43.103' from "ICD10CM"
code "ICD-10-CM O43.109": 'O43.109' from "ICD10CM"
code "ICD-10-CM O43.111": 'O43.111' from "ICD10CM"
code "ICD-10-CM O43.112": 'O43.112' from "ICD10CM"
code "ICD-10-CM O43.113": 'O43.113' from "ICD10CM"
code "ICD-10-CM O43.119": 'O43.119' from "ICD10CM"
code "ICD-10-CM O43.121": 'O43.121' from "ICD10CM"
code "ICD-10-CM O43.122": 'O43.122' from "ICD10CM"
code "ICD-10-CM O43.123": 'O43.123' from "ICD10CM"
code "ICD-10-CM O43.129": 'O43.129' from "ICD10CM"
code "ICD-10-CM O43.191": 'O43.191' from "ICD10CM"
code "ICD-10-CM O43.192": 'O43.192' from "ICD10CM"
code "ICD-10-CM O43.193": 'O43.193' from "ICD10CM"
code "ICD-10-CM O43.199": 'O43.199' from "ICD10CM"
code "ICD-10-CM O43.211": 'O43.211' from "ICD10CM"
code "ICD-10-CM O43.212": 'O43.212' from "ICD10CM"
code "ICD-10-CM O43.213": 'O43.213' from "ICD10CM"
code "ICD-10-CM O43.219": 'O43.219' from "ICD10CM"
code "ICD-10-CM O43.221": 'O43.221' from "ICD10CM"
code "ICD-10-CM O43.222": 'O43.222' from "ICD10CM"
code "ICD-10-CM O43.223": 'O43.223' from "ICD10CM"
code "ICD-10-CM O43.229": 'O43.229' from "ICD10CM"
code "ICD-10-CM O43.231": 'O43.231' from "ICD10CM"
code "ICD-10-CM O43.232": 'O43.232' from "ICD10CM"
code "ICD-10-CM O43.233": 'O43.233' from "ICD10CM"
code "ICD-10-CM O43.239": 'O43.239' from "ICD10CM"
code "ICD-10-CM O43.811": 'O43.811' from "ICD10CM"
code "ICD-10-CM O43.812": 'O43.812' from "ICD10CM"
code "ICD-10-CM O43.813": 'O43.813' from "ICD10CM"
code "ICD-10-CM O43.819": 'O43.819' from "ICD10CM"
code "ICD-10-CM O43.891": 'O43.891' from "ICD10CM"
code "ICD-10-CM O43.892": 'O43.892' from "ICD10CM"
code "ICD-10-CM O43.893": 'O43.893' from "ICD10CM"
code "ICD-10-CM O43.899": 'O43.899' from "ICD10CM"
code "ICD-10-CM O43.90": 'O43.90' from "ICD10CM"
code "ICD-10-CM O43.91": 'O43.91' from "ICD10CM"
code "ICD-10-CM O43.92": 'O43.92' from "ICD10CM"
code "ICD-10-CM O43.93": 'O43.93' from "ICD10CM"
code "ICD-10-CM O44.00": 'O44.00' from "ICD10CM"
code "ICD-10-CM O44.01": 'O44.01' from "ICD10CM"
code "ICD-10-CM O44.02": 'O44.02' from "ICD10CM"
code "ICD-10-CM O44.03": 'O44.03' from "ICD10CM"
code "ICD-10-CM O44.10": 'O44.10' from "ICD10CM"
code "ICD-10-CM O44.11": 'O44.11' from "ICD10CM"
code "ICD-10-CM O44.12": 'O44.12' from "ICD10CM"
code "ICD-10-CM O44.13": 'O44.13' from "ICD10CM"
code "ICD-10-CM O44.20": 'O44.20' from "ICD10CM"
code "ICD-10-CM O44.21": 'O44.21' from "ICD10CM"
code "ICD-10-CM O44.22": 'O44.22' from "ICD10CM"
code "ICD-10-CM O44.23": 'O44.23' from "ICD10CM"
code "ICD-10-CM O44.30": 'O44.30' from "ICD10CM"
code "ICD-10-CM O44.31": 'O44.31' from "ICD10CM"
code "ICD-10-CM O44.32": 'O44.32' from "ICD10CM"
code "ICD-10-CM O44.33": 'O44.33' from "ICD10CM"
code "ICD-10-CM O44.40": 'O44.40' from "ICD10CM"
code "ICD-10-CM O44.41": 'O44.41' from "ICD10CM"
code "ICD-10-CM O44.42": 'O44.42' from "ICD10CM"
code "ICD-10-CM O44.43": 'O44.43' from "ICD10CM"
code "ICD-10-CM O44.50": 'O44.50' from "ICD10CM"
code "ICD-10-CM O44.51": 'O44.51' from "ICD10CM"
code "ICD-10-CM O44.52": 'O44.52' from "ICD10CM"
code "ICD-10-CM O44.53": 'O44.53' from "ICD10CM"
code "ICD-10-CM O45.001": 'O45.001' from "ICD10CM"
code "ICD-10-CM O45.002": 'O45.002' from "ICD10CM"
code "ICD-10-CM O45.003": 'O45.003' from "ICD10CM"
code "ICD-10-CM O45.009": 'O45.009' from "ICD10CM"
code "ICD-10-CM O45.011": 'O45.011' from "ICD10CM"
code "ICD-10-CM O45.012": 'O45.012' from "ICD10CM"
code "ICD-10-CM O45.013": 'O45.013' from "ICD10CM"
code "ICD-10-CM O45.019": 'O45.019' from "ICD10CM"
code "ICD-10-CM O45.021": 'O45.021' from "ICD10CM"
code "ICD-10-CM O45.022": 'O45.022' from "ICD10CM"
code "ICD-10-CM O45.023": 'O45.023' from "ICD10CM"
code "ICD-10-CM O45.029": 'O45.029' from "ICD10CM"
code "ICD-10-CM O45.091": 'O45.091' from "ICD10CM"
code "ICD-10-CM O45.092": 'O45.092' from "ICD10CM"
code "ICD-10-CM O45.093": 'O45.093' from "ICD10CM"
code "ICD-10-CM O45.099": 'O45.099' from "ICD10CM"
code "ICD-10-CM O45.8X1": 'O45.8X1' from "ICD10CM"
code "ICD-10-CM O45.8X2": 'O45.8X2' from "ICD10CM"
code "ICD-10-CM O45.8X3": 'O45.8X3' from "ICD10CM"
code "ICD-10-CM O45.8X9": 'O45.8X9' from "ICD10CM"
code "ICD-10-CM O45.90": 'O45.90' from "ICD10CM"
code "ICD-10-CM O45.91": 'O45.91' from "ICD10CM"
code "ICD-10-CM O45.92": 'O45.92' from "ICD10CM"
code "ICD-10-CM O45.93": 'O45.93' from "ICD10CM"
code "ICD-10-CM O46.001": 'O46.001' from "ICD10CM"
code "ICD-10-CM O46.002": 'O46.002' from "ICD10CM"
code "ICD-10-CM O46.003": 'O46.003' from "ICD10CM"
code "ICD-10-CM O46.009": 'O46.009' from "ICD10CM"
code "ICD-10-CM O46.011": 'O46.011' from "ICD10CM"
code "ICD-10-CM O46.012": 'O46.012' from "ICD10CM"
code "ICD-10-CM O46.013": 'O46.013' from "ICD10CM"
code "ICD-10-CM O46.019": 'O46.019' from "ICD10CM"
code "ICD-10-CM O46.021": 'O46.021' from "ICD10CM"
code "ICD-10-CM O46.022": 'O46.022' from "ICD10CM"
code "ICD-10-CM O46.023": 'O46.023' from "ICD10CM"
code "ICD-10-CM O46.029": 'O46.029' from "ICD10CM"
code "ICD-10-CM O46.091": 'O46.091' from "ICD10CM"
code "ICD-10-CM O46.092": 'O46.092' from "ICD10CM"
code "ICD-10-CM O46.093": 'O46.093' from "ICD10CM"
code "ICD-10-CM O46.099": 'O46.099' from "ICD10CM"
code "ICD-10-CM O46.8X1": 'O46.8X1' from "ICD10CM"
code "ICD-10-CM O46.8X2": 'O46.8X2' from "ICD10CM"
code "ICD-10-CM O46.8X3": 'O46.8X3' from "ICD10CM"
code "ICD-10-CM O46.8X9": 'O46.8X9' from "ICD10CM"
code "ICD-10-CM O46.90": 'O46.90' from "ICD10CM"
code "ICD-10-CM O46.91": 'O46.91' from "ICD10CM"
code "ICD-10-CM O46.92": 'O46.92' from "ICD10CM"
code "ICD-10-CM O46.93": 'O46.93' from "ICD10CM"
code "ICD-10-CM O48.0": 'O48.0' from "ICD10CM"
code "ICD-10-CM O48.1": 'O48.1' from "ICD10CM"
code "ICD-10-CM O86.00": 'O86.00' from "ICD10CM"
code "ICD-10-CM O86.01": 'O86.01' from "ICD10CM"
code "ICD-10-CM O86.02": 'O86.02' from "ICD10CM"
code "ICD-10-CM O86.03": 'O86.03' from "ICD10CM"
code "ICD-10-CM O86.04": 'O86.04' from "ICD10CM"
code "ICD-10-CM O86.09": 'O86.09' from "ICD10CM"
code "ICD-10-CM O88.011": 'O88.011' from "ICD10CM"
code "ICD-10-CM O88.012": 'O88.012' from "ICD10CM"
code "ICD-10-CM O88.013": 'O88.013' from "ICD10CM"
code "ICD-10-CM O88.019": 'O88.019' from "ICD10CM"
code "ICD-10-CM O88.111": 'O88.111' from "ICD10CM"
code "ICD-10-CM O88.112": 'O88.112' from "ICD10CM"
code "ICD-10-CM O88.113": 'O88.113' from "ICD10CM"
code "ICD-10-CM O88.119": 'O88.119' from "ICD10CM"
code "ICD-10-CM O88.211": 'O88.211' from "ICD10CM"
code "ICD-10-CM O88.212": 'O88.212' from "ICD10CM"
code "ICD-10-CM O88.213": 'O88.213' from "ICD10CM"
code "ICD-10-CM O88.219": 'O88.219' from "ICD10CM"
code "ICD-10-CM O88.311": 'O88.311' from "ICD10CM"
code "ICD-10-CM O88.312": 'O88.312' from "ICD10CM"
code "ICD-10-CM O88.313": 'O88.313' from "ICD10CM"
code "ICD-10-CM O88.319": 'O88.319' from "ICD10CM"
code "ICD-10-CM O88.811": 'O88.811' from "ICD10CM"
code "ICD-10-CM O88.812": 'O88.812' from "ICD10CM"
code "ICD-10-CM O88.813": 'O88.813' from "ICD10CM"
code "ICD-10-CM O88.819": 'O88.819' from "ICD10CM"
code "ICD-10-CM O90.1": 'O90.1' from "ICD10CM"
code "ICD-10-CM O90.2": 'O90.2' from "ICD10CM"
code "ICD-10-CM O90.41": 'O90.41' from "ICD10CM"
code "ICD-10-CM O90.49": 'O90.49' from "ICD10CM"
code "ICD-10-CM O91.011": 'O91.011' from "ICD10CM"
code "ICD-10-CM O91.012": 'O91.012' from "ICD10CM"
code "ICD-10-CM O91.013": 'O91.013' from "ICD10CM"
code "ICD-10-CM O91.019": 'O91.019' from "ICD10CM"
code "ICD-10-CM O91.111": 'O91.111' from "ICD10CM"
code "ICD-10-CM O91.112": 'O91.112' from "ICD10CM"
code "ICD-10-CM O91.113": 'O91.113' from "ICD10CM"
code "ICD-10-CM O91.119": 'O91.119' from "ICD10CM"
code "ICD-10-CM O91.211": 'O91.211' from "ICD10CM"
code "ICD-10-CM O91.212": 'O91.212' from "ICD10CM"
code "ICD-10-CM O91.213": 'O91.213' from "ICD10CM"
code "ICD-10-CM O91.219": 'O91.219' from "ICD10CM"
code "ICD-10-CM O92.011": 'O92.011' from "ICD10CM"
code "ICD-10-CM O92.012": 'O92.012' from "ICD10CM"
code "ICD-10-CM O92.013": 'O92.013' from "ICD10CM"
code "ICD-10-CM O92.019": 'O92.019' from "ICD10CM"
code "ICD-10-CM O92.111": 'O92.111' from "ICD10CM"
code "ICD-10-CM O92.112": 'O92.112' from "ICD10CM"
code "ICD-10-CM O92.113": 'O92.113' from "ICD10CM"
code "ICD-10-CM O92.119": 'O92.119' from "ICD10CM"
code "ICD-10-CM O98.011": 'O98.011' from "ICD10CM"
code "ICD-10-CM O98.012": 'O98.012' from "ICD10CM"
code "ICD-10-CM O98.013": 'O98.013' from "ICD10CM"
code "ICD-10-CM O98.019": 'O98.019' from "ICD10CM"
code "ICD-10-CM O98.111": 'O98.111' from "ICD10CM"
code "ICD-10-CM O98.112": 'O98.112' from "ICD10CM"
code "ICD-10-CM O98.113": 'O98.113' from "ICD10CM"
code "ICD-10-CM O98.119": 'O98.119' from "ICD10CM"
code "ICD-10-CM O98.211": 'O98.211' from "ICD10CM"
code "ICD-10-CM O98.212": 'O98.212' from "ICD10CM"
code "ICD-10-CM O98.213": 'O98.213' from "ICD10CM"
code "ICD-10-CM O98.219": 'O98.219' from "ICD10CM"
code "ICD-10-CM O98.311": 'O98.311' from "ICD10CM"
code "ICD-10-CM O98.312": 'O98.312' from "ICD10CM"
code "ICD-10-CM O98.313": 'O98.313' from "ICD10CM"
code "ICD-10-CM O98.319": 'O98.319' from "ICD10CM"
code "ICD-10-CM O98.411": 'O98.411' from "ICD10CM"
code "ICD-10-CM O98.412": 'O98.412' from "ICD10CM"
code "ICD-10-CM O98.413": 'O98.413' from "ICD10CM"
code "ICD-10-CM O98.419": 'O98.419' from "ICD10CM"
code "ICD-10-CM O98.511": 'O98.511' from "ICD10CM"
code "ICD-10-CM O98.512": 'O98.512' from "ICD10CM"
code "ICD-10-CM O98.513": 'O98.513' from "ICD10CM"
code "ICD-10-CM O98.519": 'O98.519' from "ICD10CM"
code "ICD-10-CM O98.611": 'O98.611' from "ICD10CM"
code "ICD-10-CM O98.612": 'O98.612' from "ICD10CM"
code "ICD-10-CM O98.613": 'O98.613' from "ICD10CM"
code "ICD-10-CM O98.619": 'O98.619' from "ICD10CM"
code "ICD-10-CM O98.711": 'O98.711' from "ICD10CM"
code "ICD-10-CM O98.712": 'O98.712' from "ICD10CM"
code "ICD-10-CM O98.713": 'O98.713' from "ICD10CM"
code "ICD-10-CM O98.719": 'O98.719' from "ICD10CM"
code "ICD-10-CM O98.811": 'O98.811' from "ICD10CM"
code "ICD-10-CM O98.812": 'O98.812' from "ICD10CM"
code "ICD-10-CM O98.813": 'O98.813' from "ICD10CM"
code "ICD-10-CM O98.819": 'O98.819' from "ICD10CM"
code "ICD-10-CM O98.911": 'O98.911' from "ICD10CM"
code "ICD-10-CM O98.912": 'O98.912' from "ICD10CM"
code "ICD-10-CM O98.913": 'O98.913' from "ICD10CM"
code "ICD-10-CM O98.919": 'O98.919' from "ICD10CM"
code "ICD-10-CM O99.011": 'O99.011' from "ICD10CM"
code "ICD-10-CM O99.012": 'O99.012' from "ICD10CM"
code "ICD-10-CM O99.013": 'O99.013' from "ICD10CM"
code "ICD-10-CM O99.019": 'O99.019' from "ICD10CM"
code "ICD-10-CM O99.111": 'O99.111' from "ICD10CM"
code "ICD-10-CM O99.112": 'O99.112' from "ICD10CM"
code "ICD-10-CM O99.113": 'O99.113' from "ICD10CM"
code "ICD-10-CM O99.119": 'O99.119' from "ICD10CM"
code "ICD-10-CM O99.210": 'O99.210' from "ICD10CM"
code "ICD-10-CM O99.211": 'O99.211' from "ICD10CM"
code "ICD-10-CM O99.212": 'O99.212' from "ICD10CM"
code "ICD-10-CM O99.213": 'O99.213' from "ICD10CM"
code "ICD-10-CM O99.280": 'O99.280' from "ICD10CM"
code "ICD-10-CM O99.281": 'O99.281' from "ICD10CM"
code "ICD-10-CM O99.282": 'O99.282' from "ICD10CM"
code "ICD-10-CM O99.283": 'O99.283' from "ICD10CM"
code "ICD-10-CM O99.310": 'O99.310' from "ICD10CM"
code "ICD-10-CM O99.311": 'O99.311' from "ICD10CM"
code "ICD-10-CM O99.312": 'O99.312' from "ICD10CM"
code "ICD-10-CM O99.313": 'O99.313' from "ICD10CM"
code "ICD-10-CM O99.320": 'O99.320' from "ICD10CM"
code "ICD-10-CM O99.321": 'O99.321' from "ICD10CM"
code "ICD-10-CM O99.322": 'O99.322' from "ICD10CM"
code "ICD-10-CM O99.323": 'O99.323' from "ICD10CM"
code "ICD-10-CM O99.330": 'O99.330' from "ICD10CM"
code "ICD-10-CM O99.331": 'O99.331' from "ICD10CM"
code "ICD-10-CM O99.332": 'O99.332' from "ICD10CM"
code "ICD-10-CM O99.333": 'O99.333' from "ICD10CM"
code "ICD-10-CM O99.340": 'O99.340' from "ICD10CM"
code "ICD-10-CM O99.341": 'O99.341' from "ICD10CM"
code "ICD-10-CM O99.342": 'O99.342' from "ICD10CM"
code "ICD-10-CM O99.343": 'O99.343' from "ICD10CM"
code "ICD-10-CM O99.350": 'O99.350' from "ICD10CM"
code "ICD-10-CM O99.351": 'O99.351' from "ICD10CM"
code "ICD-10-CM O99.352": 'O99.352' from "ICD10CM"
code "ICD-10-CM O99.353": 'O99.353' from "ICD10CM"
code "ICD-10-CM O99.411": 'O99.411' from "ICD10CM"
code "ICD-10-CM O99.412": 'O99.412' from "ICD10CM"
code "ICD-10-CM O99.413": 'O99.413' from "ICD10CM"
code "ICD-10-CM O99.419": 'O99.419' from "ICD10CM"
code "ICD-10-CM O99.511": 'O99.511' from "ICD10CM"
code "ICD-10-CM O99.512": 'O99.512' from "ICD10CM"
code "ICD-10-CM O99.513": 'O99.513' from "ICD10CM"
code "ICD-10-CM O99.519": 'O99.519' from "ICD10CM"
code "ICD-10-CM O99.611": 'O99.611' from "ICD10CM"
code "ICD-10-CM O99.612": 'O99.612' from "ICD10CM"
code "ICD-10-CM O99.613": 'O99.613' from "ICD10CM"
code "ICD-10-CM O99.619": 'O99.619' from "ICD10CM"
code "ICD-10-CM O99.711": 'O99.711' from "ICD10CM"
code "ICD-10-CM O99.712": 'O99.712' from "ICD10CM"
code "ICD-10-CM O99.713": 'O99.713' from "ICD10CM"
code "ICD-10-CM O99.719": 'O99.719' from "ICD10CM"
code "ICD-10-CM O99.810": 'O99.810' from "ICD10CM"
code "ICD-10-CM O99.820": 'O99.820' from "ICD10CM"
code "ICD-10-CM O99.830": 'O99.830' from "ICD10CM"
code "ICD-10-CM O99.840": 'O99.840' from "ICD10CM"
code "ICD-10-CM O99.841": 'O99.841' from "ICD10CM"
code "ICD-10-CM O99.842": 'O99.842' from "ICD10CM"
code "ICD-10-CM O99.843": 'O99.843' from "ICD10CM"
code "ICD-10-CM O99.891": 'O99.891' from "ICD10CM"
code "ICD-10-CM O9A.111": 'O9A.111' from "ICD10CM"
code "ICD-10-CM O9A.112": 'O9A.112' from "ICD10CM"
code "ICD-10-CM O9A.113": 'O9A.113' from "ICD10CM"
code "ICD-10-CM O9A.119": 'O9A.119' from "ICD10CM"
code "ICD-10-CM O9A.211": 'O9A.211' from "ICD10CM"
code "ICD-10-CM O9A.212": 'O9A.212' from "ICD10CM"
code "ICD-10-CM O9A.213": 'O9A.213' from "ICD10CM"
code "ICD-10-CM O9A.219": 'O9A.219' from "ICD10CM"
code "ICD-10-CM O9A.311": 'O9A.311' from "ICD10CM"
code "ICD-10-CM O9A.312": 'O9A.312' from "ICD10CM"
code "ICD-10-CM O9A.313": 'O9A.313' from "ICD10CM"
code "ICD-10-CM O9A.319": 'O9A.319' from "ICD10CM"
code "ICD-10-CM O9A.411": 'O9A.411' from "ICD10CM"
code "ICD-10-CM O9A.412": 'O9A.412' from "ICD10CM"
code "ICD-10-CM O9A.413": 'O9A.413' from "ICD10CM"
code "ICD-10-CM O9A.419": 'O9A.419' from "ICD10CM"
code "ICD-10-CM O9A.511": 'O9A.511' from "ICD10CM"
code "ICD-10-CM O9A.512": 'O9A.512' from "ICD10CM"
code "ICD-10-CM O9A.513": 'O9A.513' from "ICD10CM"
code "ICD-10-CM O9A.519": 'O9A.519' from "ICD10CM"
code "ICD-10-CM Z03.71": 'Z03.71' from "ICD10CM"
code "ICD-10-CM Z03.72": 'Z03.72' from "ICD10CM"
code "ICD-10-CM Z03.73": 'Z03.73' from "ICD10CM"
code "ICD-10-CM Z03.74": 'Z03.74' from "ICD10CM"
code "ICD-10-CM Z03.75": 'Z03.75' from "ICD10CM"
code "ICD-10-CM Z03.79": 'Z03.79' from "ICD10CM"
code "ICD-10-CM Z32.01": 'Z32.01' from "ICD10CM"
code "ICD-10-CM Z33.1": 'Z33.1' from "ICD10CM"
code "ICD-10-CM Z33.3": 'Z33.3' from "ICD10CM"
code "ICD-10-CM Z34.00": 'Z34.00' from "ICD10CM"
code "ICD-10-CM Z34.01": 'Z34.01' from "ICD10CM"
code "ICD-10-CM Z34.02": 'Z34.02' from "ICD10CM"
code "ICD-10-CM Z34.03": 'Z34.03' from "ICD10CM"
code "ICD-10-CM Z34.80": 'Z34.80' from "ICD10CM"
code "ICD-10-CM Z34.81": 'Z34.81' from "ICD10CM"
code "ICD-10-CM Z34.82": 'Z34.82' from "ICD10CM"
code "ICD-10-CM Z34.83": 'Z34.83' from "ICD10CM"
code "ICD-10-CM Z34.90": 'Z34.90' from "ICD10CM"
code "ICD-10-CM Z34.91": 'Z34.91' from "ICD10CM"
code "ICD-10-CM Z34.92": 'Z34.92' from "ICD10CM"
code "ICD-10-CM Z34.93": 'Z34.93' from "ICD10CM"
code "ICD-10-CM Z36.0": 'Z36.0' from "ICD10CM"
code "ICD-10-CM Z36.1": 'Z36.1' from "ICD10CM"
code "ICD-10-CM Z36.2": 'Z36.2' from "ICD10CM"
code "ICD-10-CM Z36.3": 'Z36.3' from "ICD10CM"
code "ICD-10-CM Z36.4": 'Z36.4' from "ICD10CM"
code "ICD-10-CM Z36.5": 'Z36.5' from "ICD10CM"
code "ICD-10-CM Z36.81": 'Z36.81' from "ICD10CM"
code "ICD-10-CM Z36.82": 'Z36.82' from "ICD10CM"
code "ICD-10-CM Z36.83": 'Z36.83' from "ICD10CM"
code "ICD-10-CM Z36.84": 'Z36.84' from "ICD10CM"
code "ICD-10-CM Z36.85": 'Z36.85' from "ICD10CM"
code "ICD-10-CM Z36.86": 'Z36.86' from "ICD10CM"
code "ICD-10-CM Z36.87": 'Z36.87' from "ICD10CM"
code "ICD-10-CM Z36.88": 'Z36.88' from "ICD10CM"
code "ICD-10-CM Z36.89": 'Z36.89' from "ICD10CM"
code "ICD-10-CM Z36.8A": 'Z36.8A' from "ICD10CM"
code "ICD-10-CM Z36.9": 'Z36.9' from "ICD10CM"
code "ICD-10-CM Z3A.00": 'Z3A.00' from "ICD10CM"
code "ICD-10-CM Z3A.01": 'Z3A.01' from "ICD10CM"
code "ICD-10-CM Z3A.08": 'Z3A.08' from "ICD10CM"
code "ICD-10-CM Z3A.09": 'Z3A.09' from "ICD10CM"
code "ICD-10-CM Z3A.10": 'Z3A.10' from "ICD10CM"
code "ICD-10-CM Z3A.11": 'Z3A.11' from "ICD10CM"
code "ICD-10-CM Z3A.12": 'Z3A.12' from "ICD10CM"
code "ICD-10-CM Z3A.13": 'Z3A.13' from "ICD10CM"
code "ICD-10-CM Z3A.14": 'Z3A.14' from "ICD10CM"
code "ICD-10-CM Z3A.15": 'Z3A.15' from "ICD10CM"
code "ICD-10-CM Z3A.16": 'Z3A.16' from "ICD10CM"
code "ICD-10-CM Z3A.17": 'Z3A.17' from "ICD10CM"
code "ICD-10-CM Z3A.18": 'Z3A.18' from "ICD10CM"
code "ICD-10-CM Z3A.19": 'Z3A.19' from "ICD10CM"
code "ICD-10-CM Z3A.20": 'Z3A.20' from "ICD10CM"
code "ICD-10-CM Z3A.21": 'Z3A.21' from "ICD10CM"
code "ICD-10-CM Z3A.22": 'Z3A.22' from "ICD10CM"
code "ICD-10-CM Z3A.23": 'Z3A.23' from "ICD10CM"
code "ICD-10-CM Z3A.24": 'Z3A.24' from "ICD10CM"
code "ICD-10-CM Z3A.25": 'Z3A.25' from "ICD10CM"
code "ICD-10-CM Z3A.26": 'Z3A.26' from "ICD10CM"
code "ICD-10-CM Z3A.27": 'Z3A.27' from "ICD10CM"
code "ICD-10-CM Z3A.28": 'Z3A.28' from "ICD10CM"
code "ICD-10-CM Z3A.29": 'Z3A.29' from "ICD10CM"
code "ICD-10-CM Z3A.30": 'Z3A.30' from "ICD10CM"
code "ICD-10-CM Z3A.31": 'Z3A.31' from "ICD10CM"
code "ICD-10-CM Z3A.32": 'Z3A.32' from "ICD10CM"
code "ICD-10-CM Z3A.33": 'Z3A.33' from "ICD10CM"
code "ICD-10-CM Z3A.34": 'Z3A.34' from "ICD10CM"
code "ICD-10-CM Z3A.35": 'Z3A.35' from "ICD10CM"
code "ICD-10-CM Z3A.36": 'Z3A.36' from "ICD10CM"
code "ICD-10-CM Z3A.37": 'Z3A.37' from "ICD10CM"
code "ICD-10-CM Z3A.38": 'Z3A.38' from "ICD10CM"
code "ICD-10-CM Z3A.39": 'Z3A.39' from "ICD10CM"
code "ICD-10-CM Z3A.40": 'Z3A.40' from "ICD10CM"
code "ICD-10-CM Z3A.41": 'Z3A.41' from "ICD10CM"
code "ICD-10-CM Z3A.42": 'Z3A.42' from "ICD10CM"
code "ICD-10-CM Z3A.49": 'Z3A.49' from "ICD10CM"
code "ICD-10-PCS 102073Z": '102073Z' from "ICD10PCS"
code "ICD-10-PCS 10207YZ": '10207YZ' from "ICD10PCS"
code "ICD-10-PCS 10H003Z": '10H003Z' from "ICD10PCS"
code "ICD-10-PCS 10H00YZ": '10H00YZ' from "ICD10PCS"
code "ICD-10-PCS 10H073Z": '10H073Z' from "ICD10PCS"
code "ICD-10-PCS 10H07YZ": '10H07YZ' from "ICD10PCS"
code "ICD-10-PCS 10J00ZZ": '10J00ZZ' from "ICD10PCS"
code "ICD-10-PCS 10J03ZZ": '10J03ZZ' from "ICD10PCS"
code "ICD-10-PCS 10J04ZZ": '10J04ZZ' from "ICD10PCS"
code "ICD-10-PCS 10J07ZZ": '10J07ZZ' from "ICD10PCS"
code "ICD-10-PCS 10J08ZZ": '10J08ZZ' from "ICD10PCS"
code "ICD-10-PCS 10J0XZZ": '10J0XZZ' from "ICD10PCS"
code "ICD-10-PCS 10P003Z": '10P003Z' from "ICD10PCS"
code "ICD-10-PCS 10P00YZ": '10P00YZ' from "ICD10PCS"
code "ICD-10-PCS 10P073Z": '10P073Z' from "ICD10PCS"
code "ICD-10-PCS 10P07YZ": '10P07YZ' from "ICD10PCS"
code "ICD-10-PCS 10Q00YE": '10Q00YE' from "ICD10PCS"
code "ICD-10-PCS 10Q00YF": '10Q00YF' from "ICD10PCS"
code "ICD-10-PCS 10Q00YG": '10Q00YG' from "ICD10PCS"
code "ICD-10-PCS 10Q00YH": '10Q00YH' from "ICD10PCS"
code "ICD-10-PCS 10Q00YJ": '10Q00YJ' from "ICD10PCS"
code "ICD-10-PCS 10Q00YK": '10Q00YK' from "ICD10PCS"
code "ICD-10-PCS 10Q00YL": '10Q00YL' from "ICD10PCS"
code "ICD-10-PCS 10Q00YM": '10Q00YM' from "ICD10PCS"
code "ICD-10-PCS 10Q00YN": '10Q00YN' from "ICD10PCS"
code "ICD-10-PCS 10Q00YP": '10Q00YP' from "ICD10PCS"
code "ICD-10-PCS 10Q00YQ": '10Q00YQ' from "ICD10PCS"
code "ICD-10-PCS 10Q00YR": '10Q00YR' from "ICD10PCS"
code "ICD-10-PCS 10Q00YS": '10Q00YS' from "ICD10PCS"
code "ICD-10-PCS 10Q00YT": '10Q00YT' from "ICD10PCS"
code "ICD-10-PCS 10Q00YV": '10Q00YV' from "ICD10PCS"
code "ICD-10-PCS 10Q00YY": '10Q00YY' from "ICD10PCS"
code "ICD-10-PCS 10Q00ZE": '10Q00ZE' from "ICD10PCS"
code "ICD-10-PCS 10Q00ZF": '10Q00ZF' from "ICD10PCS"
code "ICD-10-PCS 10Q00ZG": '10Q00ZG' from "ICD10PCS"
code "ICD-10-PCS 10Q00ZH": '10Q00ZH' from "ICD10PCS"
code "ICD-10-PCS 10Q00ZJ": '10Q00ZJ' from "ICD10PCS"
code "ICD-10-PCS 10Q00ZK": '10Q00ZK' from "ICD10PCS"
code "ICD-10-PCS 10Q00ZL": '10Q00ZL' from "ICD10PCS"
code "ICD-10-PCS 10Q00ZM": '10Q00ZM' from "ICD10PCS"
code "ICD-10-PCS 10Q00ZN": '10Q00ZN' from "ICD10PCS"
code "ICD-10-PCS 10Q00ZP": '10Q00ZP' from "ICD10PCS"
code "ICD-10-PCS 10Q00ZQ": '10Q00ZQ' from "ICD10PCS"
code "ICD-10-PCS 10Q00ZR": '10Q00ZR' from "ICD10PCS"
code "ICD-10-PCS 10Q00ZS": '10Q00ZS' from "ICD10PCS"
code "ICD-10-PCS 10Q00ZT": '10Q00ZT' from "ICD10PCS"
code "ICD-10-PCS 10Q00ZV": '10Q00ZV' from "ICD10PCS"
code "ICD-10-PCS 10Q00ZY": '10Q00ZY' from "ICD10PCS"
code "ICD-10-PCS 10Q03YE": '10Q03YE' from "ICD10PCS"
code "ICD-10-PCS 10Q03YF": '10Q03YF' from "ICD10PCS"
code "ICD-10-PCS 10Q03YG": '10Q03YG' from "ICD10PCS"
code "ICD-10-PCS 10Q03YH": '10Q03YH' from "ICD10PCS"
code "ICD-10-PCS 10Q03YJ": '10Q03YJ' from "ICD10PCS"
code "ICD-10-PCS 10Q03YK": '10Q03YK' from "ICD10PCS"
code "ICD-10-PCS 10Q03YL": '10Q03YL' from "ICD10PCS"
code "ICD-10-PCS 10Q03YM": '10Q03YM' from "ICD10PCS"
code "ICD-10-PCS 10Q03YN": '10Q03YN' from "ICD10PCS"
code "ICD-10-PCS 10Q03YP": '10Q03YP' from "ICD10PCS"
code "ICD-10-PCS 10Q03YQ": '10Q03YQ' from "ICD10PCS"
code "ICD-10-PCS 10Q03YR": '10Q03YR' from "ICD10PCS"
code "ICD-10-PCS 10Q03YS": '10Q03YS' from "ICD10PCS"
code "ICD-10-PCS 10Q03YT": '10Q03YT' from "ICD10PCS"
code "ICD-10-PCS 10Q03YV": '10Q03YV' from "ICD10PCS"
code "ICD-10-PCS 10Q03YY": '10Q03YY' from "ICD10PCS"
code "ICD-10-PCS 10Q03ZE": '10Q03ZE' from "ICD10PCS"
code "ICD-10-PCS 10Q03ZF": '10Q03ZF' from "ICD10PCS"
code "ICD-10-PCS 10Q03ZG": '10Q03ZG' from "ICD10PCS"
code "ICD-10-PCS 10Q03ZH": '10Q03ZH' from "ICD10PCS"
code "ICD-10-PCS 10Q03ZJ": '10Q03ZJ' from "ICD10PCS"
code "ICD-10-PCS 10Q03ZK": '10Q03ZK' from "ICD10PCS"
code "ICD-10-PCS 10Q03ZL": '10Q03ZL' from "ICD10PCS"
code "ICD-10-PCS 10Q03ZM": '10Q03ZM' from "ICD10PCS"
code "ICD-10-PCS 10Q03ZN": '10Q03ZN' from "ICD10PCS"
code "ICD-10-PCS 10Q03ZP": '10Q03ZP' from "ICD10PCS"
code "ICD-10-PCS 10Q03ZQ": '10Q03ZQ' from "ICD10PCS"
code "ICD-10-PCS 10Q03ZR": '10Q03ZR' from "ICD10PCS"
code "ICD-10-PCS 10Q03ZS": '10Q03ZS' from "ICD10PCS"
code "ICD-10-PCS 10Q03ZT": '10Q03ZT' from "ICD10PCS"
code "ICD-10-PCS 10Q03ZV": '10Q03ZV' from "ICD10PCS"
code "ICD-10-PCS 10Q03ZY": '10Q03ZY' from "ICD10PCS"
code "ICD-10-PCS 10Q04YE": '10Q04YE' from "ICD10PCS"
code "ICD-10-PCS 10Q04YF": '10Q04YF' from "ICD10PCS"
code "ICD-10-PCS 10Q04YG": '10Q04YG' from "ICD10PCS"
code "ICD-10-PCS 10Q04YH": '10Q04YH' from "ICD10PCS"
code "ICD-10-PCS 10Q04YJ": '10Q04YJ' from "ICD10PCS"
code "ICD-10-PCS 10Q04YK": '10Q04YK' from "ICD10PCS"
code "ICD-10-PCS 10Q04YL": '10Q04YL' from "ICD10PCS"
code "ICD-10-PCS 10Q04YM": '10Q04YM' from "ICD10PCS"
code "ICD-10-PCS 10Q04YN": '10Q04YN' from "ICD10PCS"
code "ICD-10-PCS 10Q04YP": '10Q04YP' from "ICD10PCS"
code "ICD-10-PCS 10Q04YQ": '10Q04YQ' from "ICD10PCS"
code "ICD-10-PCS 10Q04YR": '10Q04YR' from "ICD10PCS"
code "ICD-10-PCS 10Q04YS": '10Q04YS' from "ICD10PCS"
code "ICD-10-PCS 10Q04YT": '10Q04YT' from "ICD10PCS"
code "ICD-10-PCS 10Q04YV": '10Q04YV' from "ICD10PCS"
code "ICD-10-PCS 10Q04YY": '10Q04YY' from "ICD10PCS"
code "ICD-10-PCS 10Q04ZE": '10Q04ZE' from "ICD10PCS"
code "ICD-10-PCS 10Q04ZF": '10Q04ZF' from "ICD10PCS"
code "ICD-10-PCS 10Q04ZG": '10Q04ZG' from "ICD10PCS"
code "ICD-10-PCS 10Q04ZH": '10Q04ZH' from "ICD10PCS"
code "ICD-10-PCS 10Q04ZJ": '10Q04ZJ' from "ICD10PCS"
code "ICD-10-PCS 10Q04ZK": '10Q04ZK' from "ICD10PCS"
code "ICD-10-PCS 10Q04ZL": '10Q04ZL' from "ICD10PCS"
code "ICD-10-PCS 10Q04ZM": '10Q04ZM' from "ICD10PCS"
code "ICD-10-PCS 10Q04ZN": '10Q04ZN' from "ICD10PCS"
code "ICD-10-PCS 10Q04ZP": '10Q04ZP' from "ICD10PCS"
code "ICD-10-PCS 10Q04ZQ": '10Q04ZQ' from "ICD10PCS"
code "ICD-10-PCS 10Q04ZR": '10Q04ZR' from "ICD10PCS"
code "ICD-10-PCS 10Q04ZS": '10Q04ZS' from "ICD10PCS"
code "ICD-10-PCS 10Q04ZT": '10Q04ZT' from "ICD10PCS"
code "ICD-10-PCS 10Q04ZV": '10Q04ZV' from "ICD10PCS"
code "ICD-10-PCS 10Q04ZY": '10Q04ZY' from "ICD10PCS"
code "ICD-10-PCS 10Q07YE": '10Q07YE' from "ICD10PCS"
code "ICD-10-PCS 10Q07YF": '10Q07YF' from "ICD10PCS"
code "ICD-10-PCS 10Q07YG": '10Q07YG' from "ICD10PCS"
code "ICD-10-PCS 10Q07YH": '10Q07YH' from "ICD10PCS"
code "ICD-10-PCS 10Q07YJ": '10Q07YJ' from "ICD10PCS"
code "ICD-10-PCS 10Q07YK": '10Q07YK' from "ICD10PCS"
code "ICD-10-PCS 10Q07YL": '10Q07YL' from "ICD10PCS"
code "ICD-10-PCS 10Q07YM": '10Q07YM' from "ICD10PCS"
code "ICD-10-PCS 10Q07YN": '10Q07YN' from "ICD10PCS"
code "ICD-10-PCS 10Q07YP": '10Q07YP' from "ICD10PCS"
code "ICD-10-PCS 10Q07YQ": '10Q07YQ' from "ICD10PCS"
code "ICD-10-PCS 10Q07YR": '10Q07YR' from "ICD10PCS"
code "ICD-10-PCS 10Q07YS": '10Q07YS' from "ICD10PCS"
code "ICD-10-PCS 10Q07YT": '10Q07YT' from "ICD10PCS"
code "ICD-10-PCS 10Q07YV": '10Q07YV' from "ICD10PCS"
code "ICD-10-PCS 10Q07YY": '10Q07YY' from "ICD10PCS"
code "ICD-10-PCS 10Q07ZE": '10Q07ZE' from "ICD10PCS"
code "ICD-10-PCS 10Q07ZF": '10Q07ZF' from "ICD10PCS"
code "ICD-10-PCS 10Q07ZG": '10Q07ZG' from "ICD10PCS"
code "ICD-10-PCS 10Q07ZH": '10Q07ZH' from "ICD10PCS"
code "ICD-10-PCS 10Q07ZJ": '10Q07ZJ' from "ICD10PCS"
code "ICD-10-PCS 10Q07ZK": '10Q07ZK' from "ICD10PCS"
code "ICD-10-PCS 10Q07ZL": '10Q07ZL' from "ICD10PCS"
code "ICD-10-PCS 10Q07ZM": '10Q07ZM' from "ICD10PCS"
code "ICD-10-PCS 10Q07ZN": '10Q07ZN' from "ICD10PCS"
code "ICD-10-PCS 10Q07ZP": '10Q07ZP' from "ICD10PCS"
code "ICD-10-PCS 10Q07ZQ": '10Q07ZQ' from "ICD10PCS"
code "ICD-10-PCS 10Q07ZR": '10Q07ZR' from "ICD10PCS"
code "ICD-10-PCS 10Q07ZS": '10Q07ZS' from "ICD10PCS"
code "ICD-10-PCS 10Q07ZT": '10Q07ZT' from "ICD10PCS"
code "ICD-10-PCS 10Q07ZV": '10Q07ZV' from "ICD10PCS"
code "ICD-10-PCS 10Q07ZY": '10Q07ZY' from "ICD10PCS"
code "ICD-10-PCS 10Q08YE": '10Q08YE' from "ICD10PCS"
code "ICD-10-PCS 10Q08YF": '10Q08YF' from "ICD10PCS"
code "ICD-10-PCS 10Q08YG": '10Q08YG' from "ICD10PCS"
code "ICD-10-PCS 10Q08YH": '10Q08YH' from "ICD10PCS"
code "ICD-10-PCS 10Q08YJ": '10Q08YJ' from "ICD10PCS"
code "ICD-10-PCS 10Q08YK": '10Q08YK' from "ICD10PCS"
code "ICD-10-PCS 10Q08YL": '10Q08YL' from "ICD10PCS"
code "ICD-10-PCS 10Q08YM": '10Q08YM' from "ICD10PCS"
code "ICD-10-PCS 10Q08YN": '10Q08YN' from "ICD10PCS"
code "ICD-10-PCS 10Q08YP": '10Q08YP' from "ICD10PCS"
code "ICD-10-PCS 10Q08YQ": '10Q08YQ' from "ICD10PCS"
code "ICD-10-PCS 10Q08YR": '10Q08YR' from "ICD10PCS"
code "ICD-10-PCS 10Q08YS": '10Q08YS' from "ICD10PCS"
code "ICD-10-PCS 10Q08YT": '10Q08YT' from "ICD10PCS"
code "ICD-10-PCS 10Q08YV": '10Q08YV' from "ICD10PCS"
code "ICD-10-PCS 10Q08YY": '10Q08YY' from "ICD10PCS"
code "ICD-10-PCS 10Q08ZE": '10Q08ZE' from "ICD10PCS"
code "ICD-10-PCS 10Q08ZF": '10Q08ZF' from "ICD10PCS"
code "ICD-10-PCS 10Q08ZG": '10Q08ZG' from "ICD10PCS"
code "ICD-10-PCS 10Q08ZH": '10Q08ZH' from "ICD10PCS"
code "ICD-10-PCS 10Q08ZJ": '10Q08ZJ' from "ICD10PCS"
code "ICD-10-PCS 10Q08ZK": '10Q08ZK' from "ICD10PCS"
code "ICD-10-PCS 10Q08ZL": '10Q08ZL' from "ICD10PCS"
code "ICD-10-PCS 10Q08ZM": '10Q08ZM' from "ICD10PCS"
code "ICD-10-PCS 10Q08ZN": '10Q08ZN' from "ICD10PCS"
code "ICD-10-PCS 10Q08ZP": '10Q08ZP' from "ICD10PCS"
code "ICD-10-PCS 10Q08ZQ": '10Q08ZQ' from "ICD10PCS"
code "ICD-10-PCS 10Q08ZR": '10Q08ZR' from "ICD10PCS"
code "ICD-10-PCS 10Q08ZS": '10Q08ZS' from "ICD10PCS"
code "ICD-10-PCS 10Q08ZT": '10Q08ZT' from "ICD10PCS"
code "ICD-10-PCS 10Q08ZV": '10Q08ZV' from "ICD10PCS"
code "ICD-10-PCS 10Q08ZY": '10Q08ZY' from "ICD10PCS"
code "ICD-10-PCS 10S07ZZ": '10S07ZZ' from "ICD10PCS"
code "ICD-10-PCS 10S0XZZ": '10S0XZZ' from "ICD10PCS"
code "ICD-10-PCS 10Y03ZE": '10Y03ZE' from "ICD10PCS"
code "ICD-10-PCS 10Y03ZF": '10Y03ZF' from "ICD10PCS"
code "ICD-10-PCS 10Y03ZG": '10Y03ZG' from "ICD10PCS"
code "ICD-10-PCS 10Y03ZH": '10Y03ZH' from "ICD10PCS"
code "ICD-10-PCS 10Y03ZJ": '10Y03ZJ' from "ICD10PCS"
code "ICD-10-PCS 10Y03ZK": '10Y03ZK' from "ICD10PCS"
code "ICD-10-PCS 10Y03ZL": '10Y03ZL' from "ICD10PCS"
code "ICD-10-PCS 10Y03ZM": '10Y03ZM' from "ICD10PCS"
code "ICD-10-PCS 10Y03ZN": '10Y03ZN' from "ICD10PCS"
code "ICD-10-PCS 10Y03ZP": '10Y03ZP' from "ICD10PCS"
code "ICD-10-PCS 10Y03ZQ": '10Y03ZQ' from "ICD10PCS"
code "ICD-10-PCS 10Y03ZR": '10Y03ZR' from "ICD10PCS"
code "ICD-10-PCS 10Y03ZS": '10Y03ZS' from "ICD10PCS"
code "ICD-10-PCS 10Y03ZT": '10Y03ZT' from "ICD10PCS"
code "ICD-10-PCS 10Y03ZV": '10Y03ZV' from "ICD10PCS"
code "ICD-10-PCS 10Y03ZY": '10Y03ZY' from "ICD10PCS"
code "ICD-10-PCS 10Y04ZE": '10Y04ZE' from "ICD10PCS"
code "ICD-10-PCS 10Y04ZF": '10Y04ZF' from "ICD10PCS"
code "ICD-10-PCS 10Y04ZG": '10Y04ZG' from "ICD10PCS"
code "ICD-10-PCS 10Y04ZH": '10Y04ZH' from "ICD10PCS"
code "ICD-10-PCS 10Y04ZJ": '10Y04ZJ' from "ICD10PCS"
code "ICD-10-PCS 10Y04ZK": '10Y04ZK' from "ICD10PCS"
code "ICD-10-PCS 10Y04ZL": '10Y04ZL' from "ICD10PCS"
code "ICD-10-PCS 10Y04ZM": '10Y04ZM' from "ICD10PCS"
code "ICD-10-PCS 10Y04ZN": '10Y04ZN' from "ICD10PCS"
code "ICD-10-PCS 10Y04ZP": '10Y04ZP' from "ICD10PCS"
code "ICD-10-PCS 10Y04ZQ": '10Y04ZQ' from "ICD10PCS"
code "ICD-10-PCS 10Y04ZR": '10Y04ZR' from "ICD10PCS"
code "ICD-10-PCS 10Y04ZS": '10Y04ZS' from "ICD10PCS"
code "ICD-10-PCS 10Y04ZT": '10Y04ZT' from "ICD10PCS"
code "ICD-10-PCS 10Y04ZV": '10Y04ZV' from "ICD10PCS"
code "ICD-10-PCS 10Y04ZY": '10Y04ZY' from "ICD10PCS"
code "ICD-10-PCS 10Y07ZE": '10Y07ZE' from "ICD10PCS"
code "ICD-10-PCS 10Y07ZF": '10Y07ZF' from "ICD10PCS"
code "ICD-10-PCS 10Y07ZG": '10Y07ZG' from "ICD10PCS"
code "ICD-10-PCS 10Y07ZH": '10Y07ZH' from "ICD10PCS"
code "ICD-10-PCS 10Y07ZJ": '10Y07ZJ' from "ICD10PCS"
code "ICD-10-PCS 10Y07ZK": '10Y07ZK' from "ICD10PCS"
code "ICD-10-PCS 10Y07ZL": '10Y07ZL' from "ICD10PCS"
code "ICD-10-PCS 10Y07ZM": '10Y07ZM' from "ICD10PCS"
code "ICD-10-PCS 10Y07ZN": '10Y07ZN' from "ICD10PCS"
code "ICD-10-PCS 10Y07ZP": '10Y07ZP' from "ICD10PCS"
code "ICD-10-PCS 10Y07ZQ": '10Y07ZQ' from "ICD10PCS"
code "ICD-10-PCS 10Y07ZR": '10Y07ZR' from "ICD10PCS"
code "ICD-10-PCS 10Y07ZS": '10Y07ZS' from "ICD10PCS"
code "ICD-10-PCS 10Y07ZT": '10Y07ZT' from "ICD10PCS"
code "ICD-10-PCS 10Y07ZV": '10Y07ZV' from "ICD10PCS"
code "ICD-10-PCS 10Y07ZY": '10Y07ZY' from "ICD10PCS"
concept "Pregnancy": {
  "ICD-10-CM O09.00", "ICD-10-CM O09.01", "ICD-10-CM O09.02", "ICD-10-CM O09.03", "ICD-10-CM O09.10", "ICD-10-CM O09.11", "ICD-10-CM O09.12", "ICD-10-CM O09.13",
  "ICD-10-CM O09.211", "ICD-10-CM O09.212", "ICD-10-CM O09.213", "ICD-10-CM O09.219", "ICD-10-CM O09.291", "ICD-10-CM O09.292", "ICD-10-CM O09.293", "ICD-10-CM O09.299",
  "ICD-10-CM O09.30", "ICD-10-CM O09.31", "ICD-10-CM O09.32", "ICD-10-CM O09.33", "ICD-10-CM O09.40", "ICD-10-CM O09.41", "ICD-10-CM O09.42", "ICD-10-CM O09.43",
  "ICD-10-CM O09.511", "ICD-10-CM O09.512", "ICD-10-CM O09.513", "ICD-10-CM O09.519", "ICD-10-CM O09.521", "ICD-10-CM O09.522", "ICD-10-CM O09.523", "ICD-10-CM O09.529",
  "ICD-10-CM O09.611", "ICD-10-CM O09.612", "ICD-10-CM O09.613", "ICD-10-CM O09.619", "ICD-10-CM O09.621", "ICD-10-CM O09.622", "ICD-10-CM O09.623", "ICD-10-CM O09.629",
  "ICD-10-CM O09.70", "ICD-10-CM O09.71", "ICD-10-CM O09.72", "ICD-10-CM O09.73", "ICD-10-CM O09.811", "ICD-10-CM O09.812", "ICD-10-CM O09.813", "ICD-10-CM O09.819",
  "ICD-10-CM O09.821", "ICD-10-CM O09.822", "ICD-10-CM O09.823", "ICD-10-CM O09.829", "ICD-10-CM O09.891", "ICD-10-CM O09.892", "ICD-10-CM O09.893", "ICD-10-CM O09.899",
  "ICD-10-CM O09.90", "ICD-10-CM O09.91", "ICD-10-CM O09.92", "ICD-10-CM O09.93", "ICD-10-CM O09.A0", "ICD-10-CM O09.A1", "ICD-10-CM O09.A2", "ICD-10-CM O09.A3",
  "ICD-10-CM O10.011", "ICD-10-CM O10.012", "ICD-10-CM O10.013", "ICD-10-CM O10.019", "ICD-10-CM O10.111", "ICD-10-CM O10.112", "ICD-10-CM O10.113", "ICD-10-CM O10.119",
  "ICD-10-CM O10.211", "ICD-10-CM O10.212", "ICD-10-CM O10.213", "ICD-10-CM O10.219", "ICD-10-CM O10.311", "ICD-10-CM O10.312", "ICD-10-CM O10.313", "ICD-10-CM O10.319",
  "ICD-10-CM O10.411", "ICD-10-CM O10.412", "ICD-10-CM O10.413", "ICD-10-CM O10.419", "ICD-10-CM O10.911", "ICD-10-CM O10.912", "ICD-10-CM O10.913", "ICD-10-CM O10.919",
  "ICD-10-CM O11.1", "ICD-10-CM O11.2", "ICD-10-CM O11.3", "ICD-10-CM O11.9", "ICD-10-CM O12.00", "ICD-10-CM O12.01", "ICD-10-CM O12.02", "ICD-10-CM O12.03",
  "ICD-10-CM O12.10", "ICD-10-CM O12.11", "ICD-10-CM O12.12", "ICD-10-CM O12.13", "ICD-10-CM O12.20", "ICD-10-CM O12.21", "ICD-10-CM O12.22", "ICD-10-CM O12.23",
  "ICD-10-CM O13.1", "ICD-10-CM O13.2", "ICD-10-CM O13.3", "ICD-10-CM O13.9", "ICD-10-CM O14.00", "ICD-10-CM O14.02", "ICD-10-CM O14.03", "ICD-10-CM O14.10",
  "ICD-10-CM O14.12", "ICD-10-CM O14.13", "ICD-10-CM O14.20", "ICD-10-CM O14.22", "ICD-10-CM O14.23", "ICD-10-CM O14.90", "ICD-10-CM O14.92", "ICD-10-CM O14.93",
  "ICD-10-CM O15.00", "ICD-10-CM O15.02", "ICD-10-CM O15.03", "ICD-10-CM O15.9", "ICD-10-CM O16.1", "ICD-10-CM O16.2", "ICD-10-CM O16.3", "ICD-10-CM O16.9",
  "ICD-10-CM O20.0", "ICD-10-CM O20.8", "ICD-10-CM O20.9", "ICD-10-CM O21.0", "ICD-10-CM O21.1", "ICD-10-CM O21.2", "ICD-10-CM O21.8", "ICD-10-CM O21.9",
  "ICD-10-CM O22.00", "ICD-10-CM O22.01", "ICD-10-CM O22.02", "ICD-10-CM O22.03", "ICD-10-CM O22.10", "ICD-10-CM O22.11", "ICD-10-CM O22.12", "ICD-10-CM O22.13",
  "ICD-10-CM O22.20", "ICD-10-CM O22.21", "ICD-10-CM O22.22", "ICD-10-CM O22.23", "ICD-10-CM O22.30", "ICD-10-CM O22.31", "ICD-10-CM O22.32", "ICD-10-CM O22.33",
  "ICD-10-CM O22.40", "ICD-10-CM O22.41", "ICD-10-CM O22.42", "ICD-10-CM O22.43", "ICD-10-CM O22.50", "ICD-10-CM O22.51", "ICD-10-CM O22.52", "ICD-10-CM O22.53",
  "ICD-10-CM O22.8X1", "ICD-10-CM O22.8X2", "ICD-10-CM O22.8X3", "ICD-10-CM O22.8X9", "ICD-10-CM O22.90", "ICD-10-CM O22.91", "ICD-10-CM O22.92", "ICD-10-CM O22.93",
  "ICD-10-CM O23.00", "ICD-10-CM O23.01", "ICD-10-CM O23.02", "ICD-10-CM O23.03", "ICD-10-CM O23.10", "ICD-10-CM O23.11", "ICD-10-CM O23.12", "ICD-10-CM O23.13",
  "ICD-10-CM O23.20", "ICD-10-CM O23.21", "ICD-10-CM O23.22", "ICD-10-CM O23.23", "ICD-10-CM O23.30", "ICD-10-CM O23.31", "ICD-10-CM O23.32", "ICD-10-CM O23.33",
  "ICD-10-CM O23.40", "ICD-10-CM O23.41", "ICD-10-CM O23.42", "ICD-10-CM O23.43", "ICD-10-CM O23.511", "ICD-10-CM O23.512", "ICD-10-CM O23.513", "ICD-10-CM O23.519",
  "ICD-10-CM O23.521", "ICD-10-CM O23.522", "ICD-10-CM O23.523", "ICD-10-CM O23.529", "ICD-10-CM O23.591", "ICD-10-CM O23.592", "ICD-10-CM O23.593", "ICD-10-CM O23.599",
  "ICD-10-CM O23.90", "ICD-10-CM O23.91", "ICD-10-CM O23.92", "ICD-10-CM O23.93", "ICD-10-CM O24.011", "ICD-10-CM O24.012", "ICD-10-CM O24.013", "ICD-10-CM O24.019",
  "ICD-10-CM O24.111", "ICD-10-CM O24.112", "ICD-10-CM O24.113", "ICD-10-CM O24.119", "ICD-10-CM O24.311", "ICD-10-CM O24.312", "ICD-10-CM O24.313", "ICD-10-CM O24.319",
  "ICD-10-CM O24.410", "ICD-10-CM O24.414", "ICD-10-CM O24.415", "ICD-10-CM O24.419", "ICD-10-CM O24.811", "ICD-10-CM O24.812", "ICD-10-CM O24.813", "ICD-10-CM O24.819",
  "ICD-10-CM O24.911", "ICD-10-CM O24.912", "ICD-10-CM O24.913", "ICD-10-CM O24.919", "ICD-10-CM O25.10", "ICD-10-CM O25.11", "ICD-10-CM O25.12", "ICD-10-CM O25.13",
  "ICD-10-CM O26.00", "ICD-10-CM O26.01", "ICD-10-CM O26.02", "ICD-10-CM O26.03", "ICD-10-CM O26.10", "ICD-10-CM O26.11", "ICD-10-CM O26.12", "ICD-10-CM O26.13",
  "ICD-10-CM O26.20", "ICD-10-CM O26.21", "ICD-10-CM O26.22", "ICD-10-CM O26.23", "ICD-10-CM O26.30", "ICD-10-CM O26.31", "ICD-10-CM O26.32", "ICD-10-CM O26.33",
  "ICD-10-CM O26.40", "ICD-10-CM O26.41", "ICD-10-CM O26.42", "ICD-10-CM O26.43", "ICD-10-CM O26.50", "ICD-10-CM O26.51", "ICD-10-CM O26.52", "ICD-10-CM O26.53",
  "ICD-10-CM O26.611", "ICD-10-CM O26.612", "ICD-10-CM O26.613", "ICD-10-CM O26.619", "ICD-10-CM O26.641", "ICD-10-CM O26.642", "ICD-10-CM O26.643", "ICD-10-CM O26.649",
  "ICD-10-CM O26.711", "ICD-10-CM O26.712", "ICD-10-CM O26.713", "ICD-10-CM O26.719", "ICD-10-CM O26.811", "ICD-10-CM O26.812", "ICD-10-CM O26.813", "ICD-10-CM O26.819",
  "ICD-10-CM O26.821", "ICD-10-CM O26.822", "ICD-10-CM O26.823", "ICD-10-CM O26.829", "ICD-10-CM O26.831", "ICD-10-CM O26.832", "ICD-10-CM O26.833", "ICD-10-CM O26.839",
  "ICD-10-CM O26.841", "ICD-10-CM O26.842", "ICD-10-CM O26.843", "ICD-10-CM O26.849", "ICD-10-CM O26.851", "ICD-10-CM O26.852", "ICD-10-CM O26.853", "ICD-10-CM O26.859",
  "ICD-10-CM O26.86", "ICD-10-CM O26.872", "ICD-10-CM O26.873", "ICD-10-CM O26.879", "ICD-10-CM O26.891", "ICD-10-CM O26.892", "ICD-10-CM O26.893", "ICD-10-CM O26.899",
  "ICD-10-CM O26.90", "ICD-10-CM O26.91", "ICD-10-CM O26.92", "ICD-10-CM O26.93", "ICD-10-CM O28.0", "ICD-10-CM O28.1", "ICD-10-CM O28.2", "ICD-10-CM O28.3",
  "ICD-10-CM O28.4", "ICD-10-CM O28.5", "ICD-10-CM O28.8", "ICD-10-CM O28.9", "ICD-10-CM O29.011", "ICD-10-CM O29.012", "ICD-10-CM O29.013", "ICD-10-CM O29.019",
  "ICD-10-CM O29.021", "ICD-10-CM O29.022", "ICD-10-CM O29.023", "ICD-10-CM O29.029", "ICD-10-CM O29.091", "ICD-10-CM O29.092", "ICD-10-CM O29.093", "ICD-10-CM O29.099",
  "ICD-10-CM O29.111", "ICD-10-CM O29.112", "ICD-10-CM O29.113", "ICD-10-CM O29.119", "ICD-10-CM O29.121", "ICD-10-CM O29.122", "ICD-10-CM O29.123", "ICD-10-CM O29.129",
  "ICD-10-CM O29.191", "ICD-10-CM O29.192", "ICD-10-CM O29.193", "ICD-10-CM O29.199", "ICD-10-CM O29.211", "ICD-10-CM O29.212", "ICD-10-CM O29.213", "ICD-10-CM O29.219",
  "ICD-10-CM O29.291", "ICD-10-CM O29.292", "ICD-10-CM O29.293", "ICD-10-CM O29.299", "ICD-10-CM O29.3X1", "ICD-10-CM O29.3X2", "ICD-10-CM O29.3X3", "ICD-10-CM O29.3X9",
  "ICD-10-CM O29.40", "ICD-10-CM O29.41", "ICD-10-CM O29.42", "ICD-10-CM O29.43", "ICD-10-CM O29.5X1", "ICD-10-CM O29.5X2", "ICD-10-CM O29.5X3", "ICD-10-CM O29.5X9",
  "ICD-10-CM O29.60", "ICD-10-CM O29.61", "ICD-10-CM O29.62", "ICD-10-CM O29.63", "ICD-10-CM O29.8X1", "ICD-10-CM O29.8X2", "ICD-10-CM O29.8X3", "ICD-10-CM O29.8X9",
  "ICD-10-CM O29.90", "ICD-10-CM O29.91", "ICD-10-CM O29.92", "ICD-10-CM O29.93", "ICD-10-CM O30.001", "ICD-10-CM O30.002", "ICD-10-CM O30.003", "ICD-10-CM O30.009",
  "ICD-10-CM O30.011", "ICD-10-CM O30.012", "ICD-10-CM O30.013", "ICD-10-CM O30.019", "ICD-10-CM O30.021", "ICD-10-CM O30.022", "ICD-10-CM O30.023", "ICD-10-CM O30.029",
  "ICD-10-CM O30.031", "ICD-10-CM O30.032", "ICD-10-CM O30.033", "ICD-10-CM O30.039", "ICD-10-CM O30.041", "ICD-10-CM O30.042", "ICD-10-CM O30.043", "ICD-10-CM O30.049",
  "ICD-10-CM O30.091", "ICD-10-CM O30.092", "ICD-10-CM O30.093", "ICD-10-CM O30.099", "ICD-10-CM O30.101", "ICD-10-CM O30.102", "ICD-10-CM O30.103", "ICD-10-CM O30.109",
  "ICD-10-CM O30.111", "ICD-10-CM O30.112", "ICD-10-CM O30.113", "ICD-10-CM O30.119", "ICD-10-CM O30.121", "ICD-10-CM O30.122", "ICD-10-CM O30.123", "ICD-10-CM O30.129",
  "ICD-10-CM O30.131", "ICD-10-CM O30.132", "ICD-10-CM O30.133", "ICD-10-CM O30.139", "ICD-10-CM O30.191", "ICD-10-CM O30.192", "ICD-10-CM O30.193", "ICD-10-CM O30.199",
  "ICD-10-CM O30.201", "ICD-10-CM O30.202", "ICD-10-CM O30.203", "ICD-10-CM O30.209", "ICD-10-CM O30.211", "ICD-10-CM O30.212", "ICD-10-CM O30.213", "ICD-10-CM O30.219",
  "ICD-10-CM O30.221", "ICD-10-CM O30.222", "ICD-10-CM O30.223", "ICD-10-CM O30.229", "ICD-10-CM O30.231", "ICD-10-CM O30.232", "ICD-10-CM O30.233", "ICD-10-CM O30.239",
  "ICD-10-CM O30.291", "ICD-10-CM O30.292", "ICD-10-CM O30.293", "ICD-10-CM O30.299", "ICD-10-CM O30.801", "ICD-10-CM O30.802", "ICD-10-CM O30.803", "ICD-10-CM O30.809",
  "ICD-10-CM O30.811", "ICD-10-CM O30.812", "ICD-10-CM O30.813", "ICD-10-CM O30.819", "ICD-10-CM O30.821", "ICD-10-CM O30.822", "ICD-10-CM O30.823", "ICD-10-CM O30.829",
  "ICD-10-CM O30.831", "ICD-10-CM O30.832", "ICD-10-CM O30.833", "ICD-10-CM O30.839", "ICD-10-CM O30.891", "ICD-10-CM O30.892", "ICD-10-CM O30.893", "ICD-10-CM O30.899",
  "ICD-10-CM O30.90", "ICD-10-CM O30.91", "ICD-10-CM O30.92", "ICD-10-CM O30.93", "ICD-10-CM O31.00X0", "ICD-10-CM O31.00X1", "ICD-10-CM O31.00X2", "ICD-10-CM O31.00X3",
  "ICD-10-CM O31.00X4", "ICD-10-CM O31.00X5", "ICD-10-CM O31.00X9", "ICD-10-CM O31.01X0", "ICD-10-CM O31.01X1", "ICD-10-CM O31.01X2", "ICD-10-CM O31.01X3", "ICD-10-CM O31.01X4",
  "ICD-10-CM O31.01X5", "ICD-10-CM O31.01X9", "ICD-10-CM O31.02X0", "ICD-10-CM O31.02X1", "ICD-10-CM O31.02X2", "ICD-10-CM O31.02X3", "ICD-10-CM O31.02X4", "ICD-10-CM O31.02X5",
  "ICD-10-CM O31.02X9", "ICD-10-CM O31.03X0", "ICD-10-CM O31.03X1", "ICD-10-CM O31.03X2", "ICD-10-CM O31.03X3", "ICD-10-CM O31.03X4", "ICD-10-CM O31.03X5", "ICD-10-CM O31.03X9",
  "ICD-10-CM O31.10X0", "ICD-10-CM O31.10X1", "ICD-10-CM O31.10X2", "ICD-10-CM O31.10X3", "ICD-10-CM O31.10X4", "ICD-10-CM O31.10X5", "ICD-10-CM O31.10X9", "ICD-10-CM O31.11X0",
  "ICD-10-CM O31.11X1", "ICD-10-CM O31.11X2", "ICD-10-CM O31.11X3", "ICD-10-CM O31.11X4", "ICD-10-CM O31.11X5", "ICD-10-CM O31.11X9", "ICD-10-CM O31.12X0", "ICD-10-CM O31.12X1",
  "ICD-10-CM O31.12X2", "ICD-10-CM O31.12X3", "ICD-10-CM O31.12X4", "ICD-10-CM O31.12X5", "ICD-10-CM O31.12X9", "ICD-10-CM O31.13X0", "ICD-10-CM O31.13X1", "ICD-10-CM O31.13X2",
  "ICD-10-CM O31.13X3", "ICD-10-CM O31.13X4", "ICD-10-CM O31.13X5", "ICD-10-CM O31.13X9", "ICD-10-CM O31.20X0", "ICD-10-CM O31.20X1", "ICD-10-CM O31.20X2", "ICD-10-CM O31.20X3",
  "ICD-10-CM O31.20X4", "ICD-10-CM O31.20X5", "ICD-10-CM O31.20X9", "ICD-10-CM O31.21X0", "ICD-10-CM O31.21X1", "ICD-10-CM O31.21X2", "ICD-10-CM O31.21X3", "ICD-10-CM O31.21X4",
  "ICD-10-CM O31.21X5", "ICD-10-CM O31.21X9", "ICD-10-CM O31.22X0", "ICD-10-CM O31.22X1", "ICD-10-CM O31.22X2", "ICD-10-CM O31.22X3", "ICD-10-CM O31.22X4", "ICD-10-CM O31.22X5",
  "ICD-10-CM O31.22X9", "ICD-10-CM O31.23X0", "ICD-10-CM O31.23X1", "ICD-10-CM O31.23X2", "ICD-10-CM O31.23X3", "ICD-10-CM O31.23X4", "ICD-10-CM O31.23X5", "ICD-10-CM O31.23X9",
  "ICD-10-CM O31.30X0", "ICD-10-CM O31.30X1", "ICD-10-CM O31.30X2", "ICD-10-CM O31.30X3", "ICD-10-CM O31.30X4", "ICD-10-CM O31.30X5", "ICD-10-CM O31.30X9", "ICD-10-CM O31.31X0",
  "ICD-10-CM O31.31X1", "ICD-10-CM O31.31X2", "ICD-10-CM O31.31X3", "ICD-10-CM O31.31X4", "ICD-10-CM O31.31X5", "ICD-10-CM O31.31X9", "ICD-10-CM O31.32X0", "ICD-10-CM O31.32X1",
  "ICD-10-CM O31.32X2", "ICD-10-CM O31.32X3", "ICD-10-CM O31.32X4", "ICD-10-CM O31.32X5", "ICD-10-CM O31.32X9", "ICD-10-CM O31.33X0", "ICD-10-CM O31.33X1", "ICD-10-CM O31.33X2",
  "ICD-10-CM O31.33X3", "ICD-10-CM O31.33X4", "ICD-10-CM O31.33X5", "ICD-10-CM O31.33X9", "ICD-10-CM O31.8X10", "ICD-10-CM O31.8X11", "ICD-10-CM O31.8X12", "ICD-10-CM O31.8X13",
  "ICD-10-CM O31.8X14", "ICD-10-CM O31.8X15", "ICD-10-CM O31.8X19", "ICD-10-CM O31.8X20", "ICD-10-CM O31.8X21", "ICD-10-CM O31.8X22", "ICD-10-CM O31.8X23", "ICD-10-CM O31.8X24",
  "ICD-10-CM O31.8X25", "ICD-10-CM O31.8X29", "ICD-10-CM O31.8X30", "ICD-10-CM O31.8X31", "ICD-10-CM O31.8X32", "ICD-10-CM O31.8X33", "ICD-10-CM O31.8X34", "ICD-10-CM O31.8X35",
  "ICD-10-CM O31.8X39", "ICD-10-CM O31.8X90", "ICD-10-CM O31.8X91", "ICD-10-CM O31.8X92", "ICD-10-CM O31.8X93", "ICD-10-CM O31.8X94", "ICD-10-CM O31.8X95", "ICD-10-CM O31.8X99",
  "ICD-10-CM O32.0XX0", "ICD-10-CM O32.0XX1", "ICD-10-CM O32.0XX2", "ICD-10-CM O32.0XX3", "ICD-10-CM O32.0XX4", "ICD-10-CM O32.0XX5", "ICD-10-CM O32.0XX9", "ICD-10-CM O32.1XX0",
  "ICD-10-CM O32.1XX1", "ICD-10-CM O32.1XX2", "ICD-10-CM O32.1XX3", "ICD-10-CM O32.1XX4", "ICD-10-CM O32.1XX5", "ICD-10-CM O32.1XX9", "ICD-10-CM O32.2XX0", "ICD-10-CM O32.2XX1",
  "ICD-10-CM O32.2XX2", "ICD-10-CM O32.2XX3", "ICD-10-CM O32.2XX4", "ICD-10-CM O32.2XX5", "ICD-10-CM O32.2XX9", "ICD-10-CM O32.3XX0", "ICD-10-CM O32.3XX1", "ICD-10-CM O32.3XX2",
  "ICD-10-CM O32.3XX3", "ICD-10-CM O32.3XX4", "ICD-10-CM O32.3XX5", "ICD-10-CM O32.3XX9", "ICD-10-CM O32.4XX0", "ICD-10-CM O32.4XX1", "ICD-10-CM O32.4XX2", "ICD-10-CM O32.4XX3",
  "ICD-10-CM O32.4XX4", "ICD-10-CM O32.4XX5", "ICD-10-CM O32.4XX9", "ICD-10-CM O32.6XX0", "ICD-10-CM O32.6XX1", "ICD-10-CM O32.6XX2", "ICD-10-CM O32.6XX3", "ICD-10-CM O32.6XX4",
  "ICD-10-CM O32.6XX5", "ICD-10-CM O32.6XX9", "ICD-10-CM O32.8XX0", "ICD-10-CM O32.8XX1", "ICD-10-CM O32.8XX2", "ICD-10-CM O32.8XX3", "ICD-10-CM O32.8XX4", "ICD-10-CM O32.8XX5",
  "ICD-10-CM O32.8XX9", "ICD-10-CM O32.9XX0", "ICD-10-CM O32.9XX1", "ICD-10-CM O32.9XX2", "ICD-10-CM O32.9XX3", "ICD-10-CM O32.9XX4", "ICD-10-CM O32.9XX5", "ICD-10-CM O32.9XX9",
  "ICD-10-CM O33.0", "ICD-10-CM O33.1", "ICD-10-CM O33.2", "ICD-10-CM O33.3XX0", "ICD-10-CM O33.3XX1", "ICD-10-CM O33.3XX2", "ICD-10-CM O33.3XX3", "ICD-10-CM O33.3XX4",
  "ICD-10-CM O33.3XX5", "ICD-10-CM O33.3XX9", "ICD-10-CM O33.4XX0", "ICD-10-CM O33.4XX1", "ICD-10-CM O33.4XX2", "ICD-10-CM O33.4XX3", "ICD-10-CM O33.4XX4", "ICD-10-CM O33.4XX5",
  "ICD-10-CM O33.4XX9", "ICD-10-CM O33.5XX0", "ICD-10-CM O33.5XX1", "ICD-10-CM O33.5XX2", "ICD-10-CM O33.5XX3", "ICD-10-CM O33.5XX4", "ICD-10-CM O33.5XX5", "ICD-10-CM O33.5XX9",
  "ICD-10-CM O33.6XX0", "ICD-10-CM O33.6XX1", "ICD-10-CM O33.6XX2", "ICD-10-CM O33.6XX3", "ICD-10-CM O33.6XX4", "ICD-10-CM O33.6XX5", "ICD-10-CM O33.6XX9", "ICD-10-CM O33.7XX0",
  "ICD-10-CM O33.7XX1", "ICD-10-CM O33.7XX2", "ICD-10-CM O33.7XX3", "ICD-10-CM O33.7XX4", "ICD-10-CM O33.7XX5", "ICD-10-CM O33.7XX9", "ICD-10-CM O33.8", "ICD-10-CM O33.9",
  "ICD-10-CM O34.00", "ICD-10-CM O34.01", "ICD-10-CM O34.02", "ICD-10-CM O34.03", "ICD-10-CM O34.10", "ICD-10-CM O34.11", "ICD-10-CM O34.12", "ICD-10-CM O34.13",
  "ICD-10-CM O34.29", "ICD-10-CM O34.30", "ICD-10-CM O34.31", "ICD-10-CM O34.32", "ICD-10-CM O34.33", "ICD-10-CM O34.40", "ICD-10-CM O34.41", "ICD-10-CM O34.42",
  "ICD-10-CM O34.43", "ICD-10-CM O34.511", "ICD-10-CM O34.512", "ICD-10-CM O34.513", "ICD-10-CM O34.519", "ICD-10-CM O34.521", "ICD-10-CM O34.522", "ICD-10-CM O34.523",
  "ICD-10-CM O34.529", "ICD-10-CM O34.531", "ICD-10-CM O34.532", "ICD-10-CM O34.533", "ICD-10-CM O34.539", "ICD-10-CM O34.591", "ICD-10-CM O34.592", "ICD-10-CM O34.593",
  "ICD-10-CM O34.599", "ICD-10-CM O34.60", "ICD-10-CM O34.61", "ICD-10-CM O34.62", "ICD-10-CM O34.63", "ICD-10-CM O34.70", "ICD-10-CM O34.71", "ICD-10-CM O34.72",
  "ICD-10-CM O34.73", "ICD-10-CM O34.80", "ICD-10-CM O34.81", "ICD-10-CM O34.82", "ICD-10-CM O34.83", "ICD-10-CM O34.90", "ICD-10-CM O34.91", "ICD-10-CM O34.92",
  "ICD-10-CM O34.93", "ICD-10-CM O35.00X0", "ICD-10-CM O35.00X1", "ICD-10-CM O35.00X2", "ICD-10-CM O35.00X3", "ICD-10-CM O35.00X4", "ICD-10-CM O35.00X5", "ICD-10-CM O35.00X9",
  "ICD-10-CM O35.01X0", "ICD-10-CM O35.01X1", "ICD-10-CM O35.01X2", "ICD-10-CM O35.01X3", "ICD-10-CM O35.01X4", "ICD-10-CM O35.01X5", "ICD-10-CM O35.01X9", "ICD-10-CM O35.02X0",
  "ICD-10-CM O35.02X1", "ICD-10-CM O35.02X2", "ICD-10-CM O35.02X3", "ICD-10-CM O35.02X4", "ICD-10-CM O35.02X5", "ICD-10-CM O35.02X9", "ICD-10-CM O35.03X0", "ICD-10-CM O35.03X1",
  "ICD-10-CM O35.03X2", "ICD-10-CM O35.03X3", "ICD-10-CM O35.03X4", "ICD-10-CM O35.03X5", "ICD-10-CM O35.03X9", "ICD-10-CM O35.04X0", "ICD-10-CM O35.04X1", "ICD-10-CM O35.04X2",
  "ICD-10-CM O35.04X3", "ICD-10-CM O35.04X4", "ICD-10-CM O35.04X5", "ICD-10-CM O35.04X9", "ICD-10-CM O35.05X0", "ICD-10-CM O35.05X1", "ICD-10-CM O35.05X2", "ICD-10-CM O35.05X3",
  "ICD-10-CM O35.05X4", "ICD-10-CM O35.05X5", "ICD-10-CM O35.05X9", "ICD-10-CM O35.06X0", "ICD-10-CM O35.06X1", "ICD-10-CM O35.06X2", "ICD-10-CM O35.06X3", "ICD-10-CM O35.06X4",
  "ICD-10-CM O35.06X5", "ICD-10-CM O35.06X9", "ICD-10-CM O35.07X0", "ICD-10-CM O35.07X1", "ICD-10-CM O35.07X2", "ICD-10-CM O35.07X3", "ICD-10-CM O35.07X4", "ICD-10-CM O35.07X5",
  "ICD-10-CM O35.07X9", "ICD-10-CM O35.08X0", "ICD-10-CM O35.08X1", "ICD-10-CM O35.08X2", "ICD-10-CM O35.08X3", "ICD-10-CM O35.08X4", "ICD-10-CM O35.08X5", "ICD-10-CM O35.08X9",
  "ICD-10-CM O35.09X0", "ICD-10-CM O35.09X1", "ICD-10-CM O35.09X2", "ICD-10-CM O35.09X3", "ICD-10-CM O35.09X4", "ICD-10-CM O35.09X5", "ICD-10-CM O35.09X9", "ICD-10-CM O35.10X0",
  "ICD-10-CM O35.10X1", "ICD-10-CM O35.10X2", "ICD-10-CM O35.10X3", "ICD-10-CM O35.10X4", "ICD-10-CM O35.10X5", "ICD-10-CM O35.10X9", "ICD-10-CM O35.11X0", "ICD-10-CM O35.11X1",
  "ICD-10-CM O35.11X2", "ICD-10-CM O35.11X3", "ICD-10-CM O35.11X4", "ICD-10-CM O35.11X5", "ICD-10-CM O35.11X9", "ICD-10-CM O35.12X0", "ICD-10-CM O35.12X1", "ICD-10-CM O35.12X2",
  "ICD-10-CM O35.12X3", "ICD-10-CM O35.12X4", "ICD-10-CM O35.12X5", "ICD-10-CM O35.12X9", "ICD-10-CM O35.13X0", "ICD-10-CM O35.13X1", "ICD-10-CM O35.13X2", "ICD-10-CM O35.13X3",
  "ICD-10-CM O35.13X4", "ICD-10-CM O35.13X5", "ICD-10-CM O35.13X9", "ICD-10-CM O35.14X0", "ICD-10-CM O35.14X1", "ICD-10-CM O35.14X2", "ICD-10-CM O35.14X3", "ICD-10-CM O35.14X4",
  "ICD-10-CM O35.14X5", "ICD-10-CM O35.14X9", "ICD-10-CM O35.15X0", "ICD-10-CM O35.15X1", "ICD-10-CM O35.15X2", "ICD-10-CM O35.15X3", "ICD-10-CM O35.15X4", "ICD-10-CM O35.15X5",
  "ICD-10-CM O35.15X9", "ICD-10-CM O35.19X0", "ICD-10-CM O35.19X1", "ICD-10-CM O35.19X2", "ICD-10-CM O35.19X3", "ICD-10-CM O35.19X4", "ICD-10-CM O35.19X5", "ICD-10-CM O35.19X9",
  "ICD-10-CM O35.2XX0", "ICD-10-CM O35.2XX1", "ICD-10-CM O35.2XX2", "ICD-10-CM O35.2XX3", "ICD-10-CM O35.2XX4", "ICD-10-CM O35.2XX5", "ICD-10-CM O35.2XX9", "ICD-10-CM O35.3XX0",
  "ICD-10-CM O35.3XX1", "ICD-10-CM O35.3XX2", "ICD-10-CM O35.3XX3", "ICD-10-CM O35.3XX4", "ICD-10-CM O35.3XX5", "ICD-10-CM O35.3XX9", "ICD-10-CM O35.4XX0", "ICD-10-CM O35.4XX1",
  "ICD-10-CM O35.4XX2", "ICD-10-CM O35.4XX3", "ICD-10-CM O35.4XX4", "ICD-10-CM O35.4XX5", "ICD-10-CM O35.4XX9", "ICD-10-CM O35.5XX0", "ICD-10-CM O35.5XX1", "ICD-10-CM O35.5XX2",
  "ICD-10-CM O35.5XX3", "ICD-10-CM O35.5XX4", "ICD-10-CM O35.5XX5", "ICD-10-CM O35.5XX9", "ICD-10-CM O35.6XX0", "ICD-10-CM O35.6XX1", "ICD-10-CM O35.6XX2", "ICD-10-CM O35.6XX3",
  "ICD-10-CM O35.6XX4", "ICD-10-CM O35.6XX5", "ICD-10-CM O35.6XX9", "ICD-10-CM O35.7XX0", "ICD-10-CM O35.7XX1", "ICD-10-CM O35.7XX2", "ICD-10-CM O35.7XX3", "ICD-10-CM O35.7XX4",
  "ICD-10-CM O35.7XX5", "ICD-10-CM O35.7XX9", "ICD-10-CM O35.8XX0", "ICD-10-CM O35.8XX1", "ICD-10-CM O35.8XX2", "ICD-10-CM O35.8XX3", "ICD-10-CM O35.8XX4", "ICD-10-CM O35.8XX5",
  "ICD-10-CM O35.8XX9", "ICD-10-CM O35.9XX0", "ICD-10-CM O35.9XX1", "ICD-10-CM O35.9XX2", "ICD-10-CM O35.9XX3", "ICD-10-CM O35.9XX4", "ICD-10-CM O35.9XX5", "ICD-10-CM O35.9XX9",
  "ICD-10-CM O35.AXX0", "ICD-10-CM O35.AXX1", "ICD-10-CM O35.AXX2", "ICD-10-CM O35.AXX3", "ICD-10-CM O35.AXX4", "ICD-10-CM O35.AXX5", "ICD-10-CM O35.AXX9", "ICD-10-CM O35.BXX0",
  "ICD-10-CM O35.BXX1", "ICD-10-CM O35.BXX2", "ICD-10-CM O35.BXX3", "ICD-10-CM O35.BXX4", "ICD-10-CM O35.BXX5", "ICD-10-CM O35.BXX9", "ICD-10-CM O35.CXX0", "ICD-10-CM O35.CXX1",
  "ICD-10-CM O35.CXX2", "ICD-10-CM O35.CXX3", "ICD-10-CM O35.CXX4", "ICD-10-CM O35.CXX5", "ICD-10-CM O35.CXX9", "ICD-10-CM O35.DXX0", "ICD-10-CM O35.DXX1", "ICD-10-CM O35.DXX2",
  "ICD-10-CM O35.DXX3", "ICD-10-CM O35.DXX4", "ICD-10-CM O35.DXX5", "ICD-10-CM O35.DXX9", "ICD-10-CM O35.EXX0", "ICD-10-CM O35.EXX1", "ICD-10-CM O35.EXX2", "ICD-10-CM O35.EXX3",
  "ICD-10-CM O35.EXX4", "ICD-10-CM O35.EXX5", "ICD-10-CM O35.EXX9", "ICD-10-CM O35.FXX0", "ICD-10-CM O35.FXX1", "ICD-10-CM O35.FXX2", "ICD-10-CM O35.FXX3", "ICD-10-CM O35.FXX4",
  "ICD-10-CM O35.FXX5", "ICD-10-CM O35.FXX9", "ICD-10-CM O35.GXX0", "ICD-10-CM O35.GXX1", "ICD-10-CM O35.GXX2", "ICD-10-CM O35.GXX3", "ICD-10-CM O35.GXX4", "ICD-10-CM O35.GXX5",
  "ICD-10-CM O35.GXX9", "ICD-10-CM O35.HXX0", "ICD-10-CM O35.HXX1", "ICD-10-CM O35.HXX2", "ICD-10-CM O35.HXX3", "ICD-10-CM O35.HXX4", "ICD-10-CM O35.HXX5", "ICD-10-CM O35.HXX9",
  "ICD-10-CM O36.0110", "ICD-10-CM O36.0111", "ICD-10-CM O36.0112", "ICD-10-CM O36.0113", "ICD-10-CM O36.0114", "ICD-10-CM O36.0115", "ICD-10-CM O36.0119", "ICD-10-CM O36.0120",
  "ICD-10-CM O36.0121", "ICD-10-CM O36.0122", "ICD-10-CM O36.0123", "ICD-10-CM O36.0124", "ICD-10-CM O36.0125", "ICD-10-CM O36.0129", "ICD-10-CM O36.0130", "ICD-10-CM O36.0131",
  "ICD-10-CM O36.0132", "ICD-10-CM O36.0133", "ICD-10-CM O36.0134", "ICD-10-CM O36.0135", "ICD-10-CM O36.0139", "ICD-10-CM O36.0190", "ICD-10-CM O36.0191", "ICD-10-CM O36.0192",
  "ICD-10-CM O36.0193", "ICD-10-CM O36.0194", "ICD-10-CM O36.0195", "ICD-10-CM O36.0199", "ICD-10-CM O36.0910", "ICD-10-CM O36.0911", "ICD-10-CM O36.0912", "ICD-10-CM O36.0913",
  "ICD-10-CM O36.0914", "ICD-10-CM O36.0915", "ICD-10-CM O36.0919", "ICD-10-CM O36.0920", "ICD-10-CM O36.0921", "ICD-10-CM O36.0922", "ICD-10-CM O36.0923", "ICD-10-CM O36.0924",
  "ICD-10-CM O36.0925", "ICD-10-CM O36.0929", "ICD-10-CM O36.0930", "ICD-10-CM O36.0931", "ICD-10-CM O36.0932", "ICD-10-CM O36.0933", "ICD-10-CM O36.0934", "ICD-10-CM O36.0935",
  "ICD-10-CM O36.0939", "ICD-10-CM O36.0990", "ICD-10-CM O36.0991", "ICD-10-CM O36.0992", "ICD-10-CM O36.0993", "ICD-10-CM O36.0994", "ICD-10-CM O36.0995", "ICD-10-CM O36.0999",
  "ICD-10-CM O36.1110", "ICD-10-CM O36.1111", "ICD-10-CM O36.1112", "ICD-10-CM O36.1113", "ICD-10-CM O36.1114", "ICD-10-CM O36.1115", "ICD-10-CM O36.1119", "ICD-10-CM O36.1120",
  "ICD-10-CM O36.1121", "ICD-10-CM O36.1122", "ICD-10-CM O36.1123", "ICD-10-CM O36.1124", "ICD-10-CM O36.1125", "ICD-10-CM O36.1129", "ICD-10-CM O36.1130", "ICD-10-CM O36.1131",
  "ICD-10-CM O36.1132", "ICD-10-CM O36.1133", "ICD-10-CM O36.1134", "ICD-10-CM O36.1135", "ICD-10-CM O36.1139", "ICD-10-CM O36.1190", "ICD-10-CM O36.1191", "ICD-10-CM O36.1192",
  "ICD-10-CM O36.1193", "ICD-10-CM O36.1194", "ICD-10-CM O36.1195", "ICD-10-CM O36.1199", "ICD-10-CM O36.1910", "ICD-10-CM O36.1911", "ICD-10-CM O36.1912", "ICD-10-CM O36.1913",
  "ICD-10-CM O36.1914", "ICD-10-CM O36.1915", "ICD-10-CM O36.1919", "ICD-10-CM O36.1920", "ICD-10-CM O36.1921", "ICD-10-CM O36.1922", "ICD-10-CM O36.1923", "ICD-10-CM O36.1924",
  "ICD-10-CM O36.1925", "ICD-10-CM O36.1929", "ICD-10-CM O36.1930", "ICD-10-CM O36.1931", "ICD-10-CM O36.1932", "ICD-10-CM O36.1933", "ICD-10-CM O36.1934", "ICD-10-CM O36.1935",
  "ICD-10-CM O36.1939", "ICD-10-CM O36.1990", "ICD-10-CM O36.1991", "ICD-10-CM O36.1992", "ICD-10-CM O36.1993", "ICD-10-CM O36.1994", "ICD-10-CM O36.1995", "ICD-10-CM O36.1999",
  "ICD-10-CM O36.20X0", "ICD-10-CM O36.20X1", "ICD-10-CM O36.20X2", "ICD-10-CM O36.20X3", "ICD-10-CM O36.20X4", "ICD-10-CM O36.20X5", "ICD-10-CM O36.20X9", "ICD-10-CM O36.21X0",
  "ICD-10-CM O36.21X1", "ICD-10-CM O36.21X2", "ICD-10-CM O36.21X3", "ICD-10-CM O36.21X4", "ICD-10-CM O36.21X5", "ICD-10-CM O36.21X9", "ICD-10-CM O36.22X0", "ICD-10-CM O36.22X1",
  "ICD-10-CM O36.22X2", "ICD-10-CM O36.22X3", "ICD-10-CM O36.22X4", "ICD-10-CM O36.22X5", "ICD-10-CM O36.22X9", "ICD-10-CM O36.23X0", "ICD-10-CM O36.23X1", "ICD-10-CM O36.23X2",
  "ICD-10-CM O36.23X3", "ICD-10-CM O36.23X4", "ICD-10-CM O36.23X5", "ICD-10-CM O36.23X9", "ICD-10-CM O36.5110", "ICD-10-CM O36.5111", "ICD-10-CM O36.5112", "ICD-10-CM O36.5113",
  "ICD-10-CM O36.5114", "ICD-10-CM O36.5115", "ICD-10-CM O36.5119", "ICD-10-CM O36.5120", "ICD-10-CM O36.5121", "ICD-10-CM O36.5122", "ICD-10-CM O36.5123", "ICD-10-CM O36.5124",
  "ICD-10-CM O36.5125", "ICD-10-CM O36.5129", "ICD-10-CM O36.5130", "ICD-10-CM O36.5131", "ICD-10-CM O36.5132", "ICD-10-CM O36.5133", "ICD-10-CM O36.5134", "ICD-10-CM O36.5135",
  "ICD-10-CM O36.5139", "ICD-10-CM O36.5190", "ICD-10-CM O36.5191", "ICD-10-CM O36.5192", "ICD-10-CM O36.5193", "ICD-10-CM O36.5194", "ICD-10-CM O36.5195", "ICD-10-CM O36.5199",
  "ICD-10-CM O36.5910", "ICD-10-CM O36.5911", "ICD-10-CM O36.5912", "ICD-10-CM O36.5913", "ICD-10-CM O36.5914", "ICD-10-CM O36.5915", "ICD-10-CM O36.5919", "ICD-10-CM O36.5920",
  "ICD-10-CM O36.5921", "ICD-10-CM O36.5922", "ICD-10-CM O36.5923", "ICD-10-CM O36.5924", "ICD-10-CM O36.5925", "ICD-10-CM O36.5929", "ICD-10-CM O36.5930", "ICD-10-CM O36.5931",
  "ICD-10-CM O36.5932", "ICD-10-CM O36.5933", "ICD-10-CM O36.5934", "ICD-10-CM O36.5935", "ICD-10-CM O36.5939", "ICD-10-CM O36.5990", "ICD-10-CM O36.5991", "ICD-10-CM O36.5992",
  "ICD-10-CM O36.5993", "ICD-10-CM O36.5994", "ICD-10-CM O36.5995", "ICD-10-CM O36.5999", "ICD-10-CM O36.60X0", "ICD-10-CM O36.60X1", "ICD-10-CM O36.60X2", "ICD-10-CM O36.60X3",
  "ICD-10-CM O36.60X4", "ICD-10-CM O36.60X5", "ICD-10-CM O36.60X9", "ICD-10-CM O36.61X0", "ICD-10-CM O36.61X1", "ICD-10-CM O36.61X2", "ICD-10-CM O36.61X3", "ICD-10-CM O36.61X4",
  "ICD-10-CM O36.61X5", "ICD-10-CM O36.61X9", "ICD-10-CM O36.62X0", "ICD-10-CM O36.62X1", "ICD-10-CM O36.62X2", "ICD-10-CM O36.62X3", "ICD-10-CM O36.62X4", "ICD-10-CM O36.62X5",
  "ICD-10-CM O36.62X9", "ICD-10-CM O36.63X0", "ICD-10-CM O36.63X1", "ICD-10-CM O36.63X2", "ICD-10-CM O36.63X3", "ICD-10-CM O36.63X4", "ICD-10-CM O36.63X5", "ICD-10-CM O36.63X9",
  "ICD-10-CM O36.70X0", "ICD-10-CM O36.70X1", "ICD-10-CM O36.70X2", "ICD-10-CM O36.70X3", "ICD-10-CM O36.70X4", "ICD-10-CM O36.70X5", "ICD-10-CM O36.70X9", "ICD-10-CM O36.71X0",
  "ICD-10-CM O36.71X1", "ICD-10-CM O36.71X2", "ICD-10-CM O36.71X3", "ICD-10-CM O36.71X4", "ICD-10-CM O36.71X5", "ICD-10-CM O36.71X9", "ICD-10-CM O36.72X0", "ICD-10-CM O36.72X1",
  "ICD-10-CM O36.72X2", "ICD-10-CM O36.72X3", "ICD-10-CM O36.72X4", "ICD-10-CM O36.72X5", "ICD-10-CM O36.72X9", "ICD-10-CM O36.73X0", "ICD-10-CM O36.73X1", "ICD-10-CM O36.73X2",
  "ICD-10-CM O36.73X3", "ICD-10-CM O36.73X4", "ICD-10-CM O36.73X5", "ICD-10-CM O36.73X9", "ICD-10-CM O36.80X0", "ICD-10-CM O36.80X1", "ICD-10-CM O36.80X2", "ICD-10-CM O36.80X3",
  "ICD-10-CM O36.80X4", "ICD-10-CM O36.80X5", "ICD-10-CM O36.80X9", "ICD-10-CM O36.8120", "ICD-10-CM O36.8121", "ICD-10-CM O36.8122", "ICD-10-CM O36.8123", "ICD-10-CM O36.8124",
  "ICD-10-CM O36.8125", "ICD-10-CM O36.8129", "ICD-10-CM O36.8130", "ICD-10-CM O36.8131", "ICD-10-CM O36.8132", "ICD-10-CM O36.8133", "ICD-10-CM O36.8134", "ICD-10-CM O36.8135",
  "ICD-10-CM O36.8139", "ICD-10-CM O36.8190", "ICD-10-CM O36.8191", "ICD-10-CM O36.8192", "ICD-10-CM O36.8193", "ICD-10-CM O36.8194", "ICD-10-CM O36.8195", "ICD-10-CM O36.8199",
  "ICD-10-CM O36.8210", "ICD-10-CM O36.8211", "ICD-10-CM O36.8212", "ICD-10-CM O36.8213", "ICD-10-CM O36.8214", "ICD-10-CM O36.8215", "ICD-10-CM O36.8219", "ICD-10-CM O36.8220",
  "ICD-10-CM O36.8221", "ICD-10-CM O36.8222", "ICD-10-CM O36.8223", "ICD-10-CM O36.8224", "ICD-10-CM O36.8225", "ICD-10-CM O36.8229", "ICD-10-CM O36.8230", "ICD-10-CM O36.8231",
  "ICD-10-CM O36.8232", "ICD-10-CM O36.8233", "ICD-10-CM O36.8234", "ICD-10-CM O36.8235", "ICD-10-CM O36.8239", "ICD-10-CM O36.8290", "ICD-10-CM O36.8291", "ICD-10-CM O36.8292",
  "ICD-10-CM O36.8293", "ICD-10-CM O36.8294", "ICD-10-CM O36.8295", "ICD-10-CM O36.8299", "ICD-10-CM O36.8310", "ICD-10-CM O36.8311", "ICD-10-CM O36.8312", "ICD-10-CM O36.8313",
  "ICD-10-CM O36.8314", "ICD-10-CM O36.8315", "ICD-10-CM O36.8319", "ICD-10-CM O36.8320", "ICD-10-CM O36.8321", "ICD-10-CM O36.8322", "ICD-10-CM O36.8323", "ICD-10-CM O36.8324",
  "ICD-10-CM O36.8325", "ICD-10-CM O36.8329", "ICD-10-CM O36.8330", "ICD-10-CM O36.8331", "ICD-10-CM O36.8332", "ICD-10-CM O36.8333", "ICD-10-CM O36.8334", "ICD-10-CM O36.8335",
  "ICD-10-CM O36.8339", "ICD-10-CM O36.8390", "ICD-10-CM O36.8391", "ICD-10-CM O36.8392", "ICD-10-CM O36.8393", "ICD-10-CM O36.8394", "ICD-10-CM O36.8395", "ICD-10-CM O36.8399",
  "ICD-10-CM O36.8910", "ICD-10-CM O36.8911", "ICD-10-CM O36.8912", "ICD-10-CM O36.8913", "ICD-10-CM O36.8914", "ICD-10-CM O36.8915", "ICD-10-CM O36.8919", "ICD-10-CM O36.8920",
  "ICD-10-CM O36.8921", "ICD-10-CM O36.8922", "ICD-10-CM O36.8923", "ICD-10-CM O36.8924", "ICD-10-CM O36.8925", "ICD-10-CM O36.8929", "ICD-10-CM O36.8930", "ICD-10-CM O36.8931",
  "ICD-10-CM O36.8932", "ICD-10-CM O36.8933", "ICD-10-CM O36.8934", "ICD-10-CM O36.8935", "ICD-10-CM O36.8939", "ICD-10-CM O36.8990", "ICD-10-CM O36.8991", "ICD-10-CM O36.8992",
  "ICD-10-CM O36.8993", "ICD-10-CM O36.8994", "ICD-10-CM O36.8995", "ICD-10-CM O36.8999", "ICD-10-CM O36.90X0", "ICD-10-CM O36.90X1", "ICD-10-CM O36.90X2", "ICD-10-CM O36.90X3",
  "ICD-10-CM O36.90X4", "ICD-10-CM O36.90X5", "ICD-10-CM O36.90X9", "ICD-10-CM O36.91X0", "ICD-10-CM O36.91X1", "ICD-10-CM O36.91X2", "ICD-10-CM O36.91X3", "ICD-10-CM O36.91X4",
  "ICD-10-CM O36.91X5", "ICD-10-CM O36.91X9", "ICD-10-CM O36.92X0", "ICD-10-CM O36.92X1", "ICD-10-CM O36.92X2", "ICD-10-CM O36.92X3", "ICD-10-CM O36.92X4", "ICD-10-CM O36.92X5",
  "ICD-10-CM O36.92X9", "ICD-10-CM O36.93X0", "ICD-10-CM O36.93X1", "ICD-10-CM O36.93X2", "ICD-10-CM O36.93X3", "ICD-10-CM O36.93X4", "ICD-10-CM O36.93X5", "ICD-10-CM O36.93X9",
  "ICD-10-CM O40.1XX0", "ICD-10-CM O40.1XX1", "ICD-10-CM O40.1XX2", "ICD-10-CM O40.1XX3", "ICD-10-CM O40.1XX4", "ICD-10-CM O40.1XX5", "ICD-10-CM O40.1XX9", "ICD-10-CM O40.2XX0",
  "ICD-10-CM O40.2XX1", "ICD-10-CM O40.2XX2", "ICD-10-CM O40.2XX3", "ICD-10-CM O40.2XX4", "ICD-10-CM O40.2XX5", "ICD-10-CM O40.2XX9", "ICD-10-CM O40.3XX0", "ICD-10-CM O40.3XX1",
  "ICD-10-CM O40.3XX2", "ICD-10-CM O40.3XX3", "ICD-10-CM O40.3XX4", "ICD-10-CM O40.3XX5", "ICD-10-CM O40.3XX9", "ICD-10-CM O40.9XX0", "ICD-10-CM O40.9XX1", "ICD-10-CM O40.9XX2",
  "ICD-10-CM O40.9XX3", "ICD-10-CM O40.9XX4", "ICD-10-CM O40.9XX5", "ICD-10-CM O40.9XX9", "ICD-10-CM O41.00X0", "ICD-10-CM O41.00X1", "ICD-10-CM O41.00X2", "ICD-10-CM O41.00X3",
  "ICD-10-CM O41.00X4", "ICD-10-CM O41.00X5", "ICD-10-CM O41.00X9", "ICD-10-CM O41.01X0", "ICD-10-CM O41.01X1", "ICD-10-CM O41.01X2", "ICD-10-CM O41.01X3", "ICD-10-CM O41.01X4",
  "ICD-10-CM O41.01X5", "ICD-10-CM O41.01X9", "ICD-10-CM O41.02X0", "ICD-10-CM O41.02X1", "ICD-10-CM O41.02X2", "ICD-10-CM O41.02X3", "ICD-10-CM O41.02X4", "ICD-10-CM O41.02X5",
  "ICD-10-CM O41.02X9", "ICD-10-CM O41.03X0", "ICD-10-CM O41.03X1", "ICD-10-CM O41.03X2", "ICD-10-CM O41.03X3", "ICD-10-CM O41.03X4", "ICD-10-CM O41.03X5", "ICD-10-CM O41.03X9",
  "ICD-10-CM O41.1010", "ICD-10-CM O41.1011", "ICD-10-CM O41.1012", "ICD-10-CM O41.1013", "ICD-10-CM O41.1014", "ICD-10-CM O41.1015", "ICD-10-CM O41.1019", "ICD-10-CM O41.1020",
  "ICD-10-CM O41.1021", "ICD-10-CM O41.1022", "ICD-10-CM O41.1023", "ICD-10-CM O41.1024", "ICD-10-CM O41.1025", "ICD-10-CM O41.1029", "ICD-10-CM O41.1030", "ICD-10-CM O41.1031",
  "ICD-10-CM O41.1032", "ICD-10-CM O41.1033", "ICD-10-CM O41.1034", "ICD-10-CM O41.1035", "ICD-10-CM O41.1039", "ICD-10-CM O41.1090", "ICD-10-CM O41.1091", "ICD-10-CM O41.1092",
  "ICD-10-CM O41.1093", "ICD-10-CM O41.1094", "ICD-10-CM O41.1095", "ICD-10-CM O41.1099", "ICD-10-CM O41.1210", "ICD-10-CM O41.1211", "ICD-10-CM O41.1212", "ICD-10-CM O41.1213",
  "ICD-10-CM O41.1214", "ICD-10-CM O41.1215", "ICD-10-CM O41.1219", "ICD-10-CM O41.1220", "ICD-10-CM O41.1221", "ICD-10-CM O41.1222", "ICD-10-CM O41.1223", "ICD-10-CM O41.1224",
  "ICD-10-CM O41.1225", "ICD-10-CM O41.1229", "ICD-10-CM O41.1230", "ICD-10-CM O41.1231", "ICD-10-CM O41.1232", "ICD-10-CM O41.1233", "ICD-10-CM O41.1234", "ICD-10-CM O41.1235",
  "ICD-10-CM O41.1239", "ICD-10-CM O41.1290", "ICD-10-CM O41.1291", "ICD-10-CM O41.1292", "ICD-10-CM O41.1293", "ICD-10-CM O41.1294", "ICD-10-CM O41.1295", "ICD-10-CM O41.1299",
  "ICD-10-CM O41.1410", "ICD-10-CM O41.1411", "ICD-10-CM O41.1412", "ICD-10-CM O41.1413", "ICD-10-CM O41.1414", "ICD-10-CM O41.1415", "ICD-10-CM O41.1419", "ICD-10-CM O41.1420",
  "ICD-10-CM O41.1421", "ICD-10-CM O41.1422", "ICD-10-CM O41.1423", "ICD-10-CM O41.1424", "ICD-10-CM O41.1425", "ICD-10-CM O41.1429", "ICD-10-CM O41.1430", "ICD-10-CM O41.1431",
  "ICD-10-CM O41.1432", "ICD-10-CM O41.1433", "ICD-10-CM O41.1434", "ICD-10-CM O41.1435", "ICD-10-CM O41.1439", "ICD-10-CM O41.1490", "ICD-10-CM O41.1491", "ICD-10-CM O41.1492",
  "ICD-10-CM O41.1493", "ICD-10-CM O41.1494", "ICD-10-CM O41.1495", "ICD-10-CM O41.1499", "ICD-10-CM O41.8X10", "ICD-10-CM O41.8X11", "ICD-10-CM O41.8X12", "ICD-10-CM O41.8X13",
  "ICD-10-CM O41.8X14", "ICD-10-CM O41.8X15", "ICD-10-CM O41.8X19", "ICD-10-CM O41.8X20", "ICD-10-CM O41.8X21", "ICD-10-CM O41.8X22", "ICD-10-CM O41.8X23", "ICD-10-CM O41.8X24",
  "ICD-10-CM O41.8X25", "ICD-10-CM O41.8X29", "ICD-10-CM O41.8X30", "ICD-10-CM O41.8X31", "ICD-10-CM O41.8X32", "ICD-10-CM O41.8X33", "ICD-10-CM O41.8X34", "ICD-10-CM O41.8X35",
  "ICD-10-CM O41.8X39", "ICD-10-CM O41.8X90", "ICD-10-CM O41.8X91", "ICD-10-CM O41.8X92", "ICD-10-CM O41.8X93", "ICD-10-CM O41.8X94", "ICD-10-CM O41.8X95", "ICD-10-CM O41.8X99",
  "ICD-10-CM O41.90X0", "ICD-10-CM O41.90X1", "ICD-10-CM O41.90X2", "ICD-10-CM O41.90X3", "ICD-10-CM O41.90X4", "ICD-10-CM O41.90X5", "ICD-10-CM O41.90X9", "ICD-10-CM O41.91X0",
  "ICD-10-CM O41.91X1", "ICD-10-CM O41.91X2", "ICD-10-CM O41.91X3", "ICD-10-CM O41.91X4", "ICD-10-CM O41.91X5", "ICD-10-CM O41.91X9", "ICD-10-CM O41.92X0", "ICD-10-CM O41.92X1",
  "ICD-10-CM O41.92X2", "ICD-10-CM O41.92X3", "ICD-10-CM O41.92X4", "ICD-10-CM O41.92X5", "ICD-10-CM O41.92X9", "ICD-10-CM O41.93X0", "ICD-10-CM O41.93X1", "ICD-10-CM O41.93X2",
  "ICD-10-CM O41.93X3", "ICD-10-CM O41.93X4", "ICD-10-CM O41.93X5", "ICD-10-CM O41.93X9", "ICD-10-CM O43.011", "ICD-10-CM O43.012", "ICD-10-CM O43.013", "ICD-10-CM O43.019",
  "ICD-10-CM O43.021", "ICD-10-CM O43.022", "ICD-10-CM O43.023", "ICD-10-CM O43.029", "ICD-10-CM O43.101", "ICD-10-CM O43.102", "ICD-10-CM O43.103", "ICD-10-CM O43.109",
  "ICD-10-CM O43.111", "ICD-10-CM O43.112", "ICD-10-CM O43.113", "ICD-10-CM O43.119", "ICD-10-CM O43.121", "ICD-10-CM O43.122", "ICD-10-CM O43.123", "ICD-10-CM O43.129",
  "ICD-10-CM O43.191", "ICD-10-CM O43.192", "ICD-10-CM O43.193", "ICD-10-CM O43.199", "ICD-10-CM O43.211", "ICD-10-CM O43.212", "ICD-10-CM O43.213", "ICD-10-CM O43.219",
  "ICD-10-CM O43.221", "ICD-10-CM O43.222", "ICD-10-CM O43.223", "ICD-10-CM O43.229", "ICD-10-CM O43.231", "ICD-10-CM O43.232", "ICD-10-CM O43.233", "ICD-10-CM O43.239",
  "ICD-10-CM O43.811", "ICD-10-CM O43.812", "ICD-10-CM O43.813", "ICD-10-CM O43.819", "ICD-10-CM O43.891", "ICD-10-CM O43.892", "ICD-10-CM O43.893", "ICD-10-CM O43.899",
  "ICD-10-CM O43.90", "ICD-10-CM O43.91", "ICD-10-CM O43.92", "ICD-10-CM O43.93", "ICD-10-CM O44.00", "ICD-10-CM O44.01", "ICD-10-CM O44.02", "ICD-10-CM O44.03",
  "ICD-10-CM O44.10", "ICD-10-CM O44.11", "ICD-10-CM O44.12", "ICD-10-CM O44.13", "ICD-10-CM O44.20", "ICD-10-CM O44.21", "ICD-10-CM O44.22", "ICD-10-CM O44.23",
  "ICD-10-CM O44.30", "ICD-10-CM O44.31", "ICD-10-CM O44.32", "ICD-10-CM O44.33", "ICD-10-CM O44.40", "ICD-10-CM O44.41", "ICD-10-CM O44.42", "ICD-10-CM O44.43",
  "ICD-10-CM O44.50", "ICD-10-CM O44.51", "ICD-10-CM O44.52", "ICD-10-CM O44.53", "ICD-10-CM O45.001", "ICD-10-CM O45.002", "ICD-10-CM O45.003", "ICD-10-CM O45.009",
  "ICD-10-CM O45.011", "ICD-10-CM O45.012", "ICD-10-CM O45.013", "ICD-10-CM O45.019", "ICD-10-CM O45.021", "ICD-10-CM O45.022", "ICD-10-CM O45.023", "ICD-10-CM O45.029",
  "ICD-10-CM O45.091", "ICD-10-CM O45.092", "ICD-10-CM O45.093", "ICD-10-CM O45.099", "ICD-10-CM O45.8X1", "ICD-10-CM O45.8X2", "ICD-10-CM O45.8X3", "ICD-10-CM O45.8X9",
  "ICD-10-CM O45.90", "ICD-10-CM O45.91", "ICD-10-CM O45.92", "ICD-10-CM O45.93", "ICD-10-CM O46.001", "ICD-10-CM O46.002", "ICD-10-CM O46.003", "ICD-10-CM O46.009",
  "ICD-10-CM O46.011", "ICD-10-CM O46.012", "ICD-10-CM O46.013", "ICD-10-CM O46.019", "ICD-10-CM O46.021", "ICD-10-CM O46.022", "ICD-10-CM O46.023", "ICD-10-CM O46.029",
  "ICD-10-CM O46.091", "ICD-10-CM O46.092", "ICD-10-CM O46.093", "ICD-10-CM O46.099", "ICD-10-CM O46.8X1", "ICD-10-CM O46.8X2", "ICD-10-CM O46.8X3", "ICD-10-CM O46.8X9",
  "ICD-10-CM O46.90", "ICD-10-CM O46.91", "ICD-10-CM O46.92", "ICD-10-CM O46.93", "ICD-10-CM O48.0", "ICD-10-CM O48.1", "ICD-10-CM O86.00", "ICD-10-CM O86.01",
  "ICD-10-CM O86.02", "ICD-10-CM O86.03", "ICD-10-CM O86.04", "ICD-10-CM O86.09", "ICD-10-CM O88.011", "ICD-10-CM O88.012", "ICD-10-CM O88.013", "ICD-10-CM O88.019",
  "ICD-10-CM O88.111", "ICD-10-CM O88.112", "ICD-10-CM O88.113", "ICD-10-CM O88.119", "ICD-10-CM O88.211", "ICD-10-CM O88.212", "ICD-10-CM O88.213", "ICD-10-CM O88.219",
  "ICD-10-CM O88.311", "ICD-10-CM O88.312", "ICD-10-CM O88.313", "ICD-10-CM O88.319", "ICD-10-CM O88.811", "ICD-10-CM O88.812", "ICD-10-CM O88.813", "ICD-10-CM O88.819",
  "ICD-10-CM O90.1", "ICD-10-CM O90.2", "ICD-10-CM O90.41", "ICD-10-CM O90.49", "ICD-10-CM O91.011", "ICD-10-CM O91.012", "ICD-10-CM O91.013", "ICD-10-CM O91.019",
  "ICD-10-CM O91.111", "ICD-10-CM O91.112", "ICD-10-CM O91.113", "ICD-10-CM O91.119", "ICD-10-CM O91.211", "ICD-10-CM O91.212", "ICD-10-CM O91.213", "ICD-10-CM O91.219",
  "ICD-10-CM O92.011", "ICD-10-CM O92.012", "ICD-10-CM O92.013", "ICD-10-CM O92.019", "ICD-10-CM O92.111", "ICD-10-CM O92.112", "ICD-10-CM O92.113", "ICD-10-CM O92.119",
  "ICD-10-CM O98.011", "ICD-10-CM O98.012", "ICD-10-CM O98.013", "ICD-10-CM O98.019", "ICD-10-CM O98.111", "ICD-10-CM O98.112", "ICD-10-CM O98.113", "ICD-10-CM O98.119",
  "ICD-10-CM O98.211", "ICD-10-CM O98.212", "ICD-10-CM O98.213", "ICD-10-CM O98.219", "ICD-10-CM O98.311", "ICD-10-CM O98.312", "ICD-10-CM O98.313", "ICD-10-CM O98.319",
  "ICD-10-CM O98.411", "ICD-10-CM O98.412", "ICD-10-CM O98.413", "ICD-10-CM O98.419", "ICD-10-CM O98.511", "ICD-10-CM O98.512", "ICD-10-CM O98.513", "ICD-10-CM O98.519",
  "ICD-10-CM O98.611", "ICD-10-CM O98.612", "ICD-10-CM O98.613", "ICD-10-CM O98.619", "ICD-10-CM O98.711", "ICD-10-CM O98.712", "ICD-10-CM O98.713", "ICD-10-CM O98.719",
  "ICD-10-CM O98.811", "ICD-10-CM O98.812", "ICD-10-CM O98.813", "ICD-10-CM O98.819", "ICD-10-CM O98.911", "ICD-10-CM O98.912", "ICD-10-CM O98.913", "ICD-10-CM O98.919",
  "ICD-10-CM O99.011", "ICD-10-CM O99.012", "ICD-10-CM O99.013", "ICD-10-CM O99.019", "ICD-10-CM O99.111", "ICD-10-CM O99.112", "ICD-10-CM O99.113", "ICD-10-CM O99.119",
  "ICD-10-CM O99.210", "ICD-10-CM O99.211", "ICD-10-CM O99.212", "ICD-10-CM O99.213", "ICD-10-CM O99.280", "ICD-10-CM O99.281", "ICD-10-CM O99.282", "ICD-10-CM O99.283",
  "ICD-10-CM O99.310", "ICD-10-CM O99.311", "ICD-10-CM O99.312", "ICD-10-CM O99.313", "ICD-10-CM O99.320", "ICD-10-CM O99.321", "ICD-10-CM O99.322", "ICD-10-CM O99.323",
  "ICD-10-CM O99.330", "ICD-10-CM O99.331", "ICD-10-CM O99.332", "ICD-10-CM O99.333", "ICD-10-CM O99.340", "ICD-10-CM O99.341", "ICD-10-CM O99.342", "ICD-10-CM O99.343",
  "ICD-10-CM O99.350", "ICD-10-CM O99.351", "ICD-10-CM O99.352", "ICD-10-CM O99.353", "ICD-10-CM O99.411", "ICD-10-CM O99.412", "ICD-10-CM O99.413", "ICD-10-CM O99.419",
  "ICD-10-CM O99.511", "ICD-10-CM O99.512", "ICD-10-CM O99.513", "ICD-10-CM O99.519", "ICD-10-CM O99.611", "ICD-10-CM O99.612", "ICD-10-CM O99.613", "ICD-10-CM O99.619",
  "ICD-10-CM O99.711", "ICD-10-CM O99.712", "ICD-10-CM O99.713", "ICD-10-CM O99.719", "ICD-10-CM O99.810", "ICD-10-CM O99.820", "ICD-10-CM O99.830", "ICD-10-CM O99.840",
  "ICD-10-CM O99.841", "ICD-10-CM O99.842", "ICD-10-CM O99.843", "ICD-10-CM O99.891", "ICD-10-CM O9A.111", "ICD-10-CM O9A.112", "ICD-10-CM O9A.113", "ICD-10-CM O9A.119",
  "ICD-10-CM O9A.211", "ICD-10-CM O9A.212", "ICD-10-CM O9A.213", "ICD-10-CM O9A.219", "ICD-10-CM O9A.311", "ICD-10-CM O9A.312", "ICD-10-CM O9A.313", "ICD-10-CM O9A.319",
  "ICD-10-CM O9A.411", "ICD-10-CM O9A.412", "ICD-10-CM O9A.413", "ICD-10-CM O9A.419", "ICD-10-CM O9A.511", "ICD-10-CM O9A.512", "ICD-10-CM O9A.513", "ICD-10-CM O9A.519",
  "ICD-10-CM Z03.71", "ICD-10-CM Z03.72", "ICD-10-CM Z03.73", "ICD-10-CM Z03.74", "ICD-10-CM Z03.75", "ICD-10-CM Z03.79", "ICD-10-CM Z32.01", "ICD-10-CM Z33.1",
  "ICD-10-CM Z33.3", "ICD-10-CM Z34.00", "ICD-10-CM Z34.01", "ICD-10-CM Z34.02", "ICD-10-CM Z34.03", "ICD-10-CM Z34.80", "ICD-10-CM Z34.81", "ICD-10-CM Z34.82",
  "ICD-10-CM Z34.83", "ICD-10-CM Z34.90", "ICD-10-CM Z34.91", "ICD-10-CM Z34.92", "ICD-10-CM Z34.93", "ICD-10-CM Z36.0", "ICD-10-CM Z36.1", "ICD-10-CM Z36.2",
  "ICD-10-CM Z36.3", "ICD-10-CM Z36.4", "ICD-10-CM Z36.5", "ICD-10-CM Z36.81", "ICD-10-CM Z36.82", "ICD-10-CM Z36.83", "ICD-10-CM Z36.84", "ICD-10-CM Z36.85",
  "ICD-10-CM Z36.86", "ICD-10-CM Z36.87", "ICD-10-CM Z36.88", "ICD-10-CM Z36.89", "ICD-10-CM Z36.8A", "ICD-10-CM Z36.9", "ICD-10-CM Z3A.00", "ICD-10-CM Z3A.01",
  "ICD-10-CM Z3A.08", "ICD-10-CM Z3A.09", "ICD-10-CM Z3A.10", "ICD-10-CM Z3A.11", "ICD-10-CM Z3A.12", "ICD-10-CM Z3A.13", "ICD-10-CM Z3A.14", "ICD-10-CM Z3A.15",
  "ICD-10-CM Z3A.16", "ICD-10-CM Z3A.17", "ICD-10-CM Z3A.18", "ICD-10-CM Z3A.19", "ICD-10-CM Z3A.20", "ICD-10-CM Z3A.21", "ICD-10-CM Z3A.22", "ICD-10-CM Z3A.23",
  "ICD-10-CM Z3A.24", "ICD-10-CM Z3A.25", "ICD-10-CM Z3A.26", "ICD-10-CM Z3A.27", "ICD-10-CM Z3A.28", "ICD-10-CM Z3A.29", "ICD-10-CM Z3A.30", "ICD-10-CM Z3A.31",
  "ICD-10-CM Z3A.32", "ICD-10-CM Z3A.33", "ICD-10-CM Z3A.34", "ICD-10-CM Z3A.35", "ICD-10-CM Z3A.36", "ICD-10-CM Z3A.37", "ICD-10-CM Z3A.38", "ICD-10-CM Z3A.39",
  "ICD-10-CM Z3A.40", "ICD-10-CM Z3A.41", "ICD-10-CM Z3A.42", "ICD-10-CM Z3A.49", "ICD-10-PCS 102073Z", "ICD-10-PCS 10207YZ", "ICD-10-PCS 10H003Z", "ICD-10-PCS 10H00YZ",
  "ICD-10-PCS 10H073Z", "ICD-10-PCS 10H07YZ", "ICD-10-PCS 10J00ZZ", "ICD-10-PCS 10J03ZZ", "ICD-10-PCS 10J04ZZ", "ICD-10-PCS 10J07ZZ", "ICD-10-PCS 10J08ZZ", "ICD-10-PCS 10J0XZZ",
  "ICD-10-PCS 10P003Z", "ICD-10-PCS 10P00YZ", "ICD-10-PCS 10P073Z", "ICD-10-PCS 10P07YZ", "ICD-10-PCS 10Q00YE", "ICD-10-PCS 10Q00YF", "ICD-10-PCS 10Q00YG", "ICD-10-PCS 10Q00YH",
  "ICD-10-PCS 10Q00YJ", "ICD-10-PCS 10Q00YK", "ICD-10-PCS 10Q00YL", "ICD-10-PCS 10Q00YM", "ICD-10-PCS 10Q00YN", "ICD-10-PCS 10Q00YP", "ICD-10-PCS 10Q00YQ", "ICD-10-PCS 10Q00YR",
  "ICD-10-PCS 10Q00YS", "ICD-10-PCS 10Q00YT", "ICD-10-PCS 10Q00YV", "ICD-10-PCS 10Q00YY", "ICD-10-PCS 10Q00ZE", "ICD-10-PCS 10Q00ZF", "ICD-10-PCS 10Q00ZG", "ICD-10-PCS 10Q00ZH",
  "ICD-10-PCS 10Q00ZJ", "ICD-10-PCS 10Q00ZK", "ICD-10-PCS 10Q00ZL", "ICD-10-PCS 10Q00ZM", "ICD-10-PCS 10Q00ZN", "ICD-10-PCS 10Q00ZP", "ICD-10-PCS 10Q00ZQ", "ICD-10-PCS 10Q00ZR",
  "ICD-10-PCS 10Q00ZS", "ICD-10-PCS 10Q00ZT", "ICD-10-PCS 10Q00ZV", "ICD-10-PCS 10Q00ZY", "ICD-10-PCS 10Q03YE", "ICD-10-PCS 10Q03YF", "ICD-10-PCS 10Q03YG", "ICD-10-PCS 10Q03YH",
  "ICD-10-PCS 10Q03YJ", "ICD-10-PCS 10Q03YK", "ICD-10-PCS 10Q03YL", "ICD-10-PCS 10Q03YM", "ICD-10-PCS 10Q03YN", "ICD-10-PCS 10Q03YP", "ICD-10-PCS 10Q03YQ", "ICD-10-PCS 10Q03YR",
  "ICD-10-PCS 10Q03YS", "ICD-10-PCS 10Q03YT", "ICD-10-PCS 10Q03YV", "ICD-10-PCS 10Q03YY", "ICD-10-PCS 10Q03ZE", "ICD-10-PCS 10Q03ZF", "ICD-10-PCS 10Q03ZG", "ICD-10-PCS 10Q03ZH",
  "ICD-10-PCS 10Q03ZJ", "ICD-10-PCS 10Q03ZK", "ICD-10-PCS 10Q03ZL", "ICD-10-PCS 10Q03ZM", "ICD-10-PCS 10Q03ZN", "ICD-10-PCS 10Q03ZP", "ICD-10-PCS 10Q03ZQ", "ICD-10-PCS 10Q03ZR",
  "ICD-10-PCS 10Q03ZS", "ICD-10-PCS 10Q03ZT", "ICD-10-PCS 10Q03ZV", "ICD-10-PCS 10Q03ZY", "ICD-10-PCS 10Q04YE", "ICD-10-PCS 10Q04YF", "ICD-10-PCS 10Q04YG", "ICD-10-PCS 10Q04YH",
  "ICD-10-PCS 10Q04YJ", "ICD-10-PCS 10Q04YK", "ICD-10-PCS 10Q04YL", "ICD-10-PCS 10Q04YM", "ICD-10-PCS 10Q04YN", "ICD-10-PCS 10Q04YP", "ICD-10-PCS 10Q04YQ", "ICD-10-PCS 10Q04YR",
  "ICD-10-PCS 10Q04YS", "ICD-10-PCS 10Q04YT", "ICD-10-PCS 10Q04YV", "ICD-10-PCS 10Q04YY", "ICD-10-PCS 10Q04ZE", "ICD-10-PCS 10Q04ZF", "ICD-10-PCS 10Q04ZG", "ICD-10-PCS 10Q04ZH",
  "ICD-10-PCS 10Q04ZJ", "ICD-10-PCS 10Q04ZK", "ICD-10-PCS 10Q04ZL", "ICD-10-PCS 10Q04ZM", "ICD-10-PCS 10Q04ZN", "ICD-10-PCS 10Q04ZP", "ICD-10-PCS 10Q04ZQ", "ICD-10-PCS 10Q04ZR",
  "ICD-10-PCS 10Q04ZS", "ICD-10-PCS 10Q04ZT", "ICD-10-PCS 10Q04ZV", "ICD-10-PCS 10Q04ZY", "ICD-10-PCS 10Q07YE", "ICD-10-PCS 10Q07YF", "ICD-10-PCS 10Q07YG", "ICD-10-PCS 10Q07YH",
  "ICD-10-PCS 10Q07YJ", "ICD-10-PCS 10Q07YK", "ICD-10-PCS 10Q07YL", "ICD-10-PCS 10Q07YM", "ICD-10-PCS 10Q07YN", "ICD-10-PCS 10Q07YP", "ICD-10-PCS 10Q07YQ", "ICD-10-PCS 10Q07YR",
  "ICD-10-PCS 10Q07YS", "ICD-10-PCS 10Q07YT", "ICD-10-PCS 10Q07YV", "ICD-10-PCS 10Q07YY", "ICD-10-PCS 10Q07ZE", "ICD-10-PCS 10Q07ZF", "ICD-10-PCS 10Q07ZG", "ICD-10-PCS 10Q07ZH",
  "ICD-10-PCS 10Q07ZJ", "ICD-10-PCS 10Q07ZK", "ICD-10-PCS 10Q07ZL", "ICD-10-PCS 10Q07ZM", "ICD-10-PCS 10Q07ZN", "ICD-10-PCS 10Q07ZP", "ICD-10-PCS 10Q07ZQ", "ICD-10-PCS 10Q07ZR",
  "ICD-10-PCS 10Q07ZS", "ICD-10-PCS 10Q07ZT", "ICD-10-PCS 10Q07ZV", "ICD-10-PCS 10Q07ZY", "ICD-10-PCS 10Q08YE", "ICD-10-PCS 10Q08YF", "ICD-10-PCS 10Q08YG", "ICD-10-PCS 10Q08YH",
  "ICD-10-PCS 10Q08YJ", "ICD-10-PCS 10Q08YK", "ICD-10-PCS 10Q08YL", "ICD-10-PCS 10Q08YM", "ICD-10-PCS 10Q08YN", "ICD-10-PCS 10Q08YP", "ICD-10-PCS 10Q08YQ", "ICD-10-PCS 10Q08YR",
  "ICD-10-PCS 10Q08YS", "ICD-10-PCS 10Q08YT", "ICD-10-PCS 10Q08YV", "ICD-10-PCS 10Q08YY", "ICD-10-PCS 10Q08ZE", "ICD-10-PCS 10Q08ZF", "ICD-10-PCS 10Q08ZG", "ICD-10-PCS 10Q08ZH",
  "ICD-10-PCS 10Q08ZJ", "ICD-10-PCS 10Q08ZK", "ICD-10-PCS 10Q08ZL", "ICD-10-PCS 10Q08ZM", "ICD-10-PCS 10Q08ZN", "ICD-10-PCS 10Q08ZP", "ICD-10-PCS 10Q08ZQ", "ICD-10-PCS 10Q08ZR",
  "ICD-10-PCS 10Q08ZS", "ICD-10-PCS 10Q08ZT", "ICD-10-PCS 10Q08ZV", "ICD-10-PCS 10Q08ZY", "ICD-10-PCS 10S07ZZ", "ICD-10-PCS 10S0XZZ", "ICD-10-PCS 10Y03ZE", "ICD-10-PCS 10Y03ZF",
  "ICD-10-PCS 10Y03ZG", "ICD-10-PCS 10Y03ZH", "ICD-10-PCS 10Y03ZJ", "ICD-10-PCS 10Y03ZK", "ICD-10-PCS 10Y03ZL", "ICD-10-PCS 10Y03ZM", "ICD-10-PCS 10Y03ZN", "ICD-10-PCS 10Y03ZP",
  "ICD-10-PCS 10Y03ZQ", "ICD-10-PCS 10Y03ZR", "ICD-10-PCS 10Y03ZS", "ICD-10-PCS 10Y03ZT", "ICD-10-PCS 10Y03ZV", "ICD-10-PCS 10Y03ZY", "ICD-10-PCS 10Y04ZE", "ICD-10-PCS 10Y04ZF",
  "ICD-10-PCS 10Y04ZG", "ICD-10-PCS 10Y04ZH", "ICD-10-PCS 10Y04ZJ", "ICD-10-PCS 10Y04ZK", "ICD-10-PCS 10Y04ZL", "ICD-10-PCS 10Y04ZM", "ICD-10-PCS 10Y04ZN", "ICD-10-PCS 10Y04ZP",
  "ICD-10-PCS 10Y04ZQ", "ICD-10-PCS 10Y04ZR", "ICD-10-PCS 10Y04ZS", "ICD-10-PCS 10Y04ZT", "ICD-10-PCS 10Y04ZV", "ICD-10-PCS 10Y04ZY", "ICD-10-PCS 10Y07ZE", "ICD-10-PCS 10Y07ZF",
  "ICD-10-PCS 10Y07ZG", "ICD-10-PCS 10Y07ZH", "ICD-10-PCS 10Y07ZJ", "ICD-10-PCS 10Y07ZK", "ICD-10-PCS 10Y07ZL", "ICD-10-PCS 10Y07ZM", "ICD-10-PCS 10Y07ZN", "ICD-10-PCS 10Y07ZP",
  "ICD-10-PCS 10Y07ZQ", "ICD-10-PCS 10Y07ZR", "ICD-10-PCS 10Y07ZS", "ICD-10-PCS 10Y07ZT", "ICD-10-PCS 10Y07ZV", "ICD-10-PCS 10Y07ZY"
}

// Miscarriage, ectopic pregnancy, stillbirth or induced abortion (CCW-C).
code "O00.00 Abdominal pregnancy without intrauterine pregnancy": 'O00.00' from "ICD10CM"
code "O00.01 Abdominal pregnancy with intrauterine pregnancy": 'O00.01' from "ICD10CM"
code "O00.101 Right tubal pregnancy without intrauterine pregnancy": 'O00.101' from "ICD10CM"
code "O00.102 Left tubal pregnancy without intrauterine pregnancy": 'O00.102' from "ICD10CM"
code "O00.109 Unspecified tubal pregnancy without intrauterine pregnancy": 'O00.109' from "ICD10CM"
code "O00.111 Right tubal pregnancy with intrauterine pregnancy": 'O00.111' from "ICD10CM"
code "O00.112 Left tubal pregnancy with intrauterine pregnancy": 'O00.112' from "ICD10CM"
code "O00.119 Unspecified tubal pregnancy with intrauterine pregnancy": 'O00.119' from "ICD10CM"
code "O00.201 Right ovarian pregnancy without intrauterine pregnancy": 'O00.201' from "ICD10CM"
code "O00.202 Left ovarian pregnancy without intrauterine pregnancy": 'O00.202' from "ICD10CM"
code "O00.209 Unspecified ovarian pregnancy without intrauterine pregnancy": 'O00.209' from "ICD10CM"
code "O00.211 Right ovarian pregnancy with intrauterine pregnancy": 'O00.211' from "ICD10CM"
code "O00.212 Left ovarian pregnancy with intrauterine pregnancy": 'O00.212' from "ICD10CM"
code "O00.219 Unspecified ovarian pregnancy with intrauterine pregnancy": 'O00.219' from "ICD10CM"
code "O00.80 Other ectopic pregnancy without intrauterine pregnancy": 'O00.80' from "ICD10CM"
code "O00.81 Other ectopic pregnancy with intrauterine pregnancy": 'O00.81' from "ICD10CM"
code "O00.90 Unspecified ectopic pregnancy without intrauterine pregnancy": 'O00.90' from "ICD10CM"
code "O00.91 Unspecified ectopic pregnancy with intrauterine pregnancy": 'O00.91' from "ICD10CM"
code "O01.0 Classical hydatidiform mole": 'O01.0' from "ICD10CM"
code "O01.1 Incomplete and partial hydatidiform mole": 'O01.1' from "ICD10CM"
code "O01.9 Hydatidiform mole, unspecified": 'O01.9' from "ICD10CM"
code "O02.0 Blighted ovum and nonhydatidiform mole": 'O02.0' from "ICD10CM"
code "O02.1 Missed abortion": 'O02.1' from "ICD10CM"
code "O02.81 Inappropriate change in quantitative human chorionic gonadotropin (hCG) in early pregnancy": 'O02.81' from "ICD10CM"
code "O02.89 Other abnormal products of conception": 'O02.89' from "ICD10CM"
code "O03.0 Genital tract and pelvic infection following incomplete spontaneous abortion": 'O03.0' from "ICD10CM"
code "O03.1 Delayed or excessive hemorrhage following incomplete spontaneous abortion": 'O03.1' from "ICD10CM"
code "O03.2 Embolism following incomplete spontaneous abortion": 'O03.2' from "ICD10CM"
code "O03.30 Unspecified complication following incomplete spontaneous abortion": 'O03.30' from "ICD10CM"
code "O03.31 Shock following incomplete spontaneous abortion": 'O03.31' from "ICD10CM"
code "O03.32 Renal failure following incomplete spontaneous abortion": 'O03.32' from "ICD10CM"
code "O03.33 Metabolic disorder following incomplete spontaneous abortion": 'O03.33' from "ICD10CM"
code "O03.34 Damage to pelvic organs following incomplete spontaneous abortion": 'O03.34' from "ICD10CM"
code "O03.35 Other venous complications following incomplete spontaneous abortion": 'O03.35' from "ICD10CM"
code "O03.36 Cardiac arrest following incomplete spontaneous abortion": 'O03.36' from "ICD10CM"
code "O03.37 Sepsis following incomplete spontaneous abortion": 'O03.37' from "ICD10CM"
code "O03.38 Urinary tract infection following incomplete spontaneous abortion": 'O03.38' from "ICD10CM"
code "O03.39 Incomplete spontaneous abortion with other complications": 'O03.39' from "ICD10CM"
code "O03.4 Incomplete spontaneous abortion without complication": 'O03.4' from "ICD10CM"
code "O03.5 Genital tract and pelvic infection following complete or unspecified spontaneous abortion": 'O03.5' from "ICD10CM"
code "O03.6 Delayed or excessive hemorrhage following complete or unspecified spontaneous abortion": 'O03.6' from "ICD10CM"
code "O03.7 Embolism following complete or unspecified spontaneous abortion": 'O03.7' from "ICD10CM"
code "O03.80 Unspecified complication following complete or unspecified spontaneous abortion": 'O03.80' from "ICD10CM"
code "O03.81 Shock following complete or unspecified spontaneous abortion": 'O03.81' from "ICD10CM"
code "O03.82 Renal failure following complete or unspecified spontaneous abortion": 'O03.82' from "ICD10CM"
code "O03.83 Metabolic disorder following complete or unspecified spontaneous abortion": 'O03.83' from "ICD10CM"
code "O03.84 Damage to pelvic organs following complete or unspecified spontaneous abortion": 'O03.84' from "ICD10CM"
code "O03.85 Other venous complications following complete or unspecified spontaneous abortion": 'O03.85' from "ICD10CM"
code "O03.86 Cardiac arrest following complete or unspecified spontaneous abortion": 'O03.86' from "ICD10CM"
code "O03.87 Sepsis following complete or unspecified spontaneous abortion": 'O03.87' from "ICD10CM"
code "O03.88 Urinary tract infection following complete or unspecified spontaneous abortion": 'O03.88' from "ICD10CM"
code "O03.89 Complete or unspecified spontaneous abortion with other complications": 'O03.89' from "ICD10CM"
code "O03.9 Complete or unspecified spontaneous abortion without complication": 'O03.9' from "ICD10CM"
code "O04.5 Genital tract and pelvic infection following (induced) termination of pregnancy": 'O04.5' from "ICD10CM"
code "O04.6 Delayed or excessive hemorrhage following (induced) termination of pregnancy": 'O04.6' from "ICD10CM"
code "O04.7 Embolism following (induced) termination of pregnancy": 'O04.7' from "ICD10CM"
code "O04.80 (Induced) termination of pregnancy with unspecified complications": 'O04.80' from "ICD10CM"
code "O04.81 Shock following (induced) termination of pregnancy": 'O04.81' from "ICD10CM"
code "O04.82 Renal failure following (induced) termination of pregnancy": 'O04.82' from "ICD10CM"
code "O04.83 Metabolic disorder following (induced) termination of pregnancy": 'O04.83' from "ICD10CM"
code "O04.84 Damage to pelvic organs following (induced) termination of pregnancy": 'O04.84' from "ICD10CM"
code "O04.85 Other venous complications following (induced) termination of pregnancy": 'O04.85' from "ICD10CM"
code "O04.86 Cardiac arrest following (induced) termination of pregnancy": 'O04.86' from "ICD10CM"
code "O04.87 Sepsis following (induced) termination of pregnancy": 'O04.87' from "ICD10CM"
code "O04.88 Urinary tract infection following (induced) termination of pregnancy": 'O04.88' from "ICD10CM"
code "O04.89 (Induced) termination of pregnancy with other complications": 'O04.89' from "ICD10CM"
code "O08.0 Genital tract and pelvic infection following ectopic and molar pregnancy": 'O08.0' from "ICD10CM"
code "O08.1 Delayed or excessive hemorrhage following ectopic and molar pregnancy": 'O08.1' from "ICD10CM"
code "O08.2 Embolism following ectopic and molar pregnancy": 'O08.2' from "ICD10CM"
code "O08.3 Shock following ectopic and molar pregnancy": 'O08.3' from "ICD10CM"
code "O08.4 Renal failure following ectopic and molar pregnancy": 'O08.4' from "ICD10CM"
code "O08.5 Metabolic disorders following an ectopic and molar pregnancy": 'O08.5' from "ICD10CM"
code "O08.6 Damage to pelvic organs and tissues following an ectopic and molar pregnancy": 'O08.6' from "ICD10CM"
code "O08.7 Other venous complications following an ectopic and molar pregnancy": 'O08.7' from "ICD10CM"
code "O08.81 Cardiac arrest following an ectopic and molar pregnancy": 'O08.81' from "ICD10CM"
code "O08.82 Sepsis following ectopic and molar pregnancy": 'O08.82' from "ICD10CM"
code "O08.83 Urinary tract infection following an ectopic and molar pregnancy": 'O08.83' from "ICD10CM"
code "O08.89 Other complications following an ectopic and molar pregnancy": 'O08.89' from "ICD10CM"
code "O08.9 Unspecified complication following an ectopic and molar pregnancy": 'O08.9' from "ICD10CM"
code "O36.4XX0 Maternal care for intrauterine death, not applicable or unspecified": 'O36.4XX0' from "ICD10CM"
code "O36.4XX1 Maternal care for intrauterine death, fetus 1": 'O36.4XX1' from "ICD10CM"
code "O36.4XX2 Maternal care for intrauterine death, fetus 2": 'O36.4XX2' from "ICD10CM"
code "O36.4XX3 Maternal care for intrauterine death, fetus 3": 'O36.4XX3' from "ICD10CM"
code "O36.4XX4 Maternal care for intrauterine death, fetus 4": 'O36.4XX4' from "ICD10CM"
code "O36.4XX5 Maternal care for intrauterine death, fetus 5": 'O36.4XX5' from "ICD10CM"
code "O36.4XX9 Maternal care for intrauterine death, other fetus": 'O36.4XX9' from "ICD10CM"
code "Z33.2 Encounter for elective termination of pregnancy": 'Z33.2' from "ICD10CM"
code "Z37.1 Single stillbirth": 'Z37.1' from "ICD10CM"
code "Z37.4 Twins, both stillborn": 'Z37.4' from "ICD10CM"
code "Z37.7 Other multiple births, all stillborn": 'Z37.7' from "ICD10CM"
code "10A00ZZ Abortion of Products of Conception, Open Approach": '10A00ZZ' from "ICD10PCS"
code "10A03ZZ Abortion of Products of Conception, Percutaneous Approach": '10A03ZZ' from "ICD10PCS"
code "10A04ZZ Abortion of Products of Conception, Percutaneous Endoscopic Approach": '10A04ZZ' from "ICD10PCS"
code "10A07Z6 Abortion of Products of Conception, Vacuum, Via Natural or Artificial Opening": '10A07Z6' from "ICD10PCS"
code "10A07ZW Abortion of Products of Conception, Laminaria, Via Natural or Artificial Opening": '10A07ZW' from "ICD10PCS"
code "10A07ZX Abortion of Products of Conception, Abortifacient, Via Natural or Artificial Opening": '10A07ZX' from "ICD10PCS"
code "10A07ZZ Abortion of Products of Conception, Via Natural or Artificial Opening": '10A07ZZ' from "ICD10PCS"
code "10A08ZZ Abortion of Products of Conception, Via Natural or Artificial Opening Endoscopic": '10A08ZZ' from "ICD10PCS"
code "10D20ZZ Extraction of Products of Conception, Ectopic, Open Approach": '10D20ZZ' from "ICD10PCS"
code "10D24ZZ Extraction of Products of Conception, Ectopic, Percutaneous Endoscopic Approach": '10D24ZZ' from "ICD10PCS"
code "10D27ZZ Extraction of Products of Conception, Ectopic, Via Natural or Artificial Opening": '10D27ZZ' from "ICD10PCS"
code "10D28ZZ Extraction of Products of Conception, Ectopic, Via Natural or Artificial Opening Endoscopic": '10D28ZZ' from "ICD10PCS"
code "10J20ZZ Inspection of Products of Conception, Ectopic, Open Approach": '10J20ZZ' from "ICD10PCS"
code "10J23ZZ Inspection of Products of Conception, Ectopic, Percutaneous Approach": '10J23ZZ' from "ICD10PCS"
code "10J24ZZ Inspection of Products of Conception, Ectopic, Percutaneous Endoscopic Approach": '10J24ZZ' from "ICD10PCS"
code "10J27ZZ Inspection of Products of Conception, Ectopic, Via Natural or Artificial Opening": '10J27ZZ' from "ICD10PCS"
code "10J2XZZ Inspection of Products of Conception, Ectopic, External Approach": '10J2XZZ' from "ICD10PCS"
code "10S20ZZ Reposition Products of Conception, Ectopic, Open Approach": '10S20ZZ' from "ICD10PCS"
code "10S23ZZ Reposition Products of Conception, Ectopic, Percutaneous Approach": '10S23ZZ' from "ICD10PCS"
code "10S24ZZ Reposition Products of Conception, Ectopic, Percutaneous Endoscopic Approach": '10S24ZZ' from "ICD10PCS"
code "10S27ZZ Reposition Products of Conception, Ectopic, Via Natural or Artificial Opening": '10S27ZZ' from "ICD10PCS"
code "10S28ZZ Reposition Products of Conception, Ectopic, Via Natural or Artificial Opening Endoscopic": '10S28ZZ' from "ICD10PCS"
code "10T20ZZ Resection of Products of Conception, Ectopic, Open Approach": '10T20ZZ' from "ICD10PCS"
code "10T23ZZ Resection of Products of Conception, Ectopic, Percutaneous Approach": '10T23ZZ' from "ICD10PCS"
code "10T24ZZ Resection of Products of Conception, Ectopic, Percutaneous Endoscopic Approach": '10T24ZZ' from "ICD10PCS"
code "10T27ZZ Resection of Products of Conception, Ectopic, Via Natural or Artificial Opening": '10T27ZZ' from "ICD10PCS"
code "10T28ZZ Resection of Products of Conception, Ectopic, Via Natural or Artificial Opening Endoscopic": '10T28ZZ' from "ICD10PCS"
code "CPT 59100": '59100' from "CPT"
code "CPT 59120": '59120' from "CPT"
code "CPT 59121": '59121' from "CPT"
code "CPT 59130": '59130' from "CPT"
code "CPT 59136": '59136' from "CPT"
code "CPT 59140": '59140' from "CPT"
code "CPT 59150": '59150' from "CPT"
code "CPT 59151": '59151' from "CPT"
code "CPT 59812": '59812' from "CPT"
code "CPT 59820": '59820' from "CPT"
code "CPT 59821": '59821' from "CPT"
code "CPT 59830": '59830' from "CPT"
code "CPT 59840": '59840' from "CPT"
code "CPT 59841": '59841' from "CPT"
code "CPT 59850": '59850' from "CPT"
code "CPT 59851": '59851' from "CPT"
code "CPT 59852": '59852' from "CPT"
code "CPT 59855": '59855' from "CPT"
code "CPT 59856": '59856' from "CPT"
code "CPT 59857": '59857' from "CPT"
code "CPT 59870": '59870' from "CPT"
concept "Pregnancy without a live birth": {
  "O00.00 Abdominal pregnancy without intrauterine pregnancy",
  "O00.01 Abdominal pregnancy with intrauterine pregnancy",
  "O00.101 Right tubal pregnancy without intrauterine pregnancy",
  "O00.102 Left tubal pregnancy without intrauterine pregnancy",
  "O00.109 Unspecified tubal pregnancy without intrauterine pregnancy",
  "O00.111 Right tubal pregnancy with intrauterine pregnancy",
  "O00.112 Left tubal pregnancy with intrauterine pregnancy",
  "O00.119 Unspecified tubal pregnancy with intrauterine pregnancy",
  "O00.201 Right ovarian pregnancy without intrauterine pregnancy",
  "O00.202 Left ovarian pregnancy without intrauterine pregnancy",
  "O00.209 Unspecified ovarian pregnancy without intrauterine pregnancy",
  "O00.211 Right ovarian pregnancy with intrauterine pregnancy",
  "O00.212 Left ovarian pregnancy with intrauterine pregnancy",
  "O00.219 Unspecified ovarian pregnancy with intrauterine pregnancy",
  "O00.80 Other ectopic pregnancy without intrauterine pregnancy",
  "O00.81 Other ectopic pregnancy with intrauterine pregnancy",
  "O00.90 Unspecified ectopic pregnancy without intrauterine pregnancy",
  "O00.91 Unspecified ectopic pregnancy with intrauterine pregnancy",
  "O01.0 Classical hydatidiform mole",
  "O01.1 Incomplete and partial hydatidiform mole",
  "O01.9 Hydatidiform mole, unspecified",
  "O02.0 Blighted ovum and nonhydatidiform mole",
  "O02.1 Missed abortion",
  "O02.81 Inappropriate change in quantitative human chorionic gonadotropin (hCG) in early pregnancy",
  "O02.89 Other abnormal products of conception",
  "O03.0 Genital tract and pelvic infection following incomplete spontaneous abortion",
  "O03.1 Delayed or excessive hemorrhage following incomplete spontaneous abortion",
  "O03.2 Embolism following incomplete spontaneous abortion",
  "O03.30 Unspecified complication following incomplete spontaneous abortion",
  "O03.31 Shock following incomplete spontaneous abortion",
  "O03.32 Renal failure following incomplete spontaneous abortion",
  "O03.33 Metabolic disorder following incomplete spontaneous abortion",
  "O03.34 Damage to pelvic organs following incomplete spontaneous abortion",
  "O03.35 Other venous complications following incomplete spontaneous abortion",
  "O03.36 Cardiac arrest following incomplete spontaneous abortion",
  "O03.37 Sepsis following incomplete spontaneous abortion",
  "O03.38 Urinary tract infection following incomplete spontaneous abortion",
  "O03.39 Incomplete spontaneous abortion with other complications",
  "O03.4 Incomplete spontaneous abortion without complication",
  "O03.5 Genital tract and pelvic infection following complete or unspecified spontaneous abortion",
  "O03.6 Delayed or excessive hemorrhage following complete or unspecified spontaneous abortion",
  "O03.7 Embolism following complete or unspecified spontaneous abortion",
  "O03.80 Unspecified complication following complete or unspecified spontaneous abortion",
  "O03.81 Shock following complete or unspecified spontaneous abortion",
  "O03.82 Renal failure following complete or unspecified spontaneous abortion",
  "O03.83 Metabolic disorder following complete or unspecified spontaneous abortion",
  "O03.84 Damage to pelvic organs following complete or unspecified spontaneous abortion",
  "O03.85 Other venous complications following complete or unspecified spontaneous abortion",
  "O03.86 Cardiac arrest following complete or unspecified spontaneous abortion",
  "O03.87 Sepsis following complete or unspecified spontaneous abortion",
  "O03.88 Urinary tract infection following complete or unspecified spontaneous abortion",
  "O03.89 Complete or unspecified spontaneous abortion with other complications",
  "O03.9 Complete or unspecified spontaneous abortion without complication",
  "O04.5 Genital tract and pelvic infection following (induced) termination of pregnancy",
  "O04.6 Delayed or excessive hemorrhage following (induced) termination of pregnancy",
  "O04.7 Embolism following (induced) termination of pregnancy",
  "O04.80 (Induced) termination of pregnancy with unspecified complications",
  "O04.81 Shock following (induced) termination of pregnancy",
  "O04.82 Renal failure following (induced) termination of pregnancy",
  "O04.83 Metabolic disorder following (induced) termination of pregnancy",
  "O04.84 Damage to pelvic organs following (induced) termination of pregnancy",
  "O04.85 Other venous complications following (induced) termination of pregnancy",
  "O04.86 Cardiac arrest following (induced) termination of pregnancy",
  "O04.87 Sepsis following (induced) termination of pregnancy",
  "O04.88 Urinary tract infection following (induced) termination of pregnancy",
  "O04.89 (Induced) termination of pregnancy with other complications",
  "O08.0 Genital tract and pelvic infection following ectopic and molar pregnancy",
  "O08.1 Delayed or excessive hemorrhage following ectopic and molar pregnancy",
  "O08.2 Embolism following ectopic and molar pregnancy",
  "O08.3 Shock following ectopic and molar pregnancy",
  "O08.4 Renal failure following ectopic and molar pregnancy",
  "O08.5 Metabolic disorders following an ectopic and molar pregnancy",
  "O08.6 Damage to pelvic organs and tissues following an ectopic and molar pregnancy",
  "O08.7 Other venous complications following an ectopic and molar pregnancy",
  "O08.81 Cardiac arrest following an ectopic and molar pregnancy",
  "O08.82 Sepsis following ectopic and molar pregnancy",
  "O08.83 Urinary tract infection following an ectopic and molar pregnancy",
  "O08.89 Other complications following an ectopic and molar pregnancy",
  "O08.9 Unspecified complication following an ectopic and molar pregnancy",
  "O36.4XX0 Maternal care for intrauterine death, not applicable or unspecified",
  "O36.4XX1 Maternal care for intrauterine death, fetus 1",
  "O36.4XX2 Maternal care for intrauterine death, fetus 2",
  "O36.4XX3 Maternal care for intrauterine death, fetus 3",
  "O36.4XX4 Maternal care for intrauterine death, fetus 4",
  "O36.4XX5 Maternal care for intrauterine death, fetus 5",
  "O36.4XX9 Maternal care for intrauterine death, other fetus",
  "Z33.2 Encounter for elective termination of pregnancy",
  "Z37.1 Single stillbirth",
  "Z37.4 Twins, both stillborn",
  "Z37.7 Other multiple births, all stillborn",
  "10A00ZZ Abortion of Products of Conception, Open Approach",
  "10A03ZZ Abortion of Products of Conception, Percutaneous Approach",
  "10A04ZZ Abortion of Products of Conception, Percutaneous Endoscopic Approach",
  "10A07Z6 Abortion of Products of Conception, Vacuum, Via Natural or Artificial Opening",
  "10A07ZW Abortion of Products of Conception, Laminaria, Via Natural or Artificial Opening",
  "10A07ZX Abortion of Products of Conception, Abortifacient, Via Natural or Artificial Opening",
  "10A07ZZ Abortion of Products of Conception, Via Natural or Artificial Opening",
  "10A08ZZ Abortion of Products of Conception, Via Natural or Artificial Opening Endoscopic",
  "10D20ZZ Extraction of Products of Conception, Ectopic, Open Approach",
  "10D24ZZ Extraction of Products of Conception, Ectopic, Percutaneous Endoscopic Approach",
  "10D27ZZ Extraction of Products of Conception, Ectopic, Via Natural or Artificial Opening",
  "10D28ZZ Extraction of Products of Conception, Ectopic, Via Natural or Artificial Opening Endoscopic",
  "10J20ZZ Inspection of Products of Conception, Ectopic, Open Approach",
  "10J23ZZ Inspection of Products of Conception, Ectopic, Percutaneous Approach",
  "10J24ZZ Inspection of Products of Conception, Ectopic, Percutaneous Endoscopic Approach",
  "10J27ZZ Inspection of Products of Conception, Ectopic, Via Natural or Artificial Opening",
  "10J2XZZ Inspection of Products of Conception, Ectopic, External Approach",
  "10S20ZZ Reposition Products of Conception, Ectopic, Open Approach",
  "10S23ZZ Reposition Products of Conception, Ectopic, Percutaneous Approach",
  "10S24ZZ Reposition Products of Conception, Ectopic, Percutaneous Endoscopic Approach",
  "10S27ZZ Reposition Products of Conception, Ectopic, Via Natural or Artificial Opening",
  "10S28ZZ Reposition Products of Conception, Ectopic, Via Natural or Artificial Opening Endoscopic",
  "10T20ZZ Resection of Products of Conception, Ectopic, Open Approach",
  "10T23ZZ Resection of Products of Conception, Ectopic, Percutaneous Approach",
  "10T24ZZ Resection of Products of Conception, Ectopic, Percutaneous Endoscopic Approach",
  "10T27ZZ Resection of Products of Conception, Ectopic, Via Natural or Artificial Opening",
  "10T28ZZ Resection of Products of Conception, Ectopic, Via Natural or Artificial Opening Endoscopic",
  "CPT 59100",
  "CPT 59120",
  "CPT 59121",
  "CPT 59130",
  "CPT 59136",
  "CPT 59140",
  "CPT 59150",
  "CPT 59151",
  "CPT 59812",
  "CPT 59820",
  "CPT 59821",
  "CPT 59830",
  "CPT 59840",
  "CPT 59841",
  "CPT 59850",
  "CPT 59851",
  "CPT 59852",
  "CPT 59855",
  "CPT 59856",
  "CPT 59857",
  "CPT 59870"
}

// Delivery of a live birth (CCW-D).
code "O80 Encounter for full-term uncomplicated delivery": 'O80' from "ICD10CM"
code "O82 Encounter for cesarean delivery without indication": 'O82' from "ICD10CM"
code "Z37.0 Single live birth": 'Z37.0' from "ICD10CM"
code "Z37.2 Twins, both liveborn": 'Z37.2' from "ICD10CM"
code "Z37.3 Twins, one liveborn and one stillborn": 'Z37.3' from "ICD10CM"
code "Z37.50 Multiple births, unspecified, all liveborn": 'Z37.50' from "ICD10CM"
code "Z37.51 Triplets, all liveborn": 'Z37.51' from "ICD10CM"
code "Z37.52 Quadruplets, all liveborn": 'Z37.52' from "ICD10CM"
code "Z37.53 Quintuplets, all liveborn": 'Z37.53' from "ICD10CM"
code "Z37.54 Sextuplets, all liveborn": 'Z37.54' from "ICD10CM"
code "Z37.59 Other multiple births, all liveborn": 'Z37.59' from "ICD10CM"
code "Z37.60 Multiple births, unspecified, some liveborn": 'Z37.60' from "ICD10CM"
code "Z37.61 Triplets, some liveborn": 'Z37.61' from "ICD10CM"
code "Z37.62 Quadruplets, some liveborn": 'Z37.62' from "ICD10CM"
code "Z37.63 Quintuplets, some liveborn": 'Z37.63' from "ICD10CM"
code "Z37.64 Sextuplets, some liveborn": 'Z37.64' from "ICD10CM"
code "Z37.69 Other multiple births, some liveborn": 'Z37.69' from "ICD10CM"
code "10D00Z0 Extraction of Products of Conception, High, Open Approach": '10D00Z0' from "ICD10PCS"
code "10D00Z1 Extraction of Products of Conception, Low, Open Approach": '10D00Z1' from "ICD10PCS"
code "10D00Z2 Extraction of Products of Conception, Extraperitoneal, Open Approach": '10D00Z2' from "ICD10PCS"
code "10D07Z3 Extraction of Products of Conception, Low Forceps, Via Natural or Artificial Opening": '10D07Z3' from "ICD10PCS"
code "10D07Z4 Extraction of Products of Conception, Mid Forceps, Via Natural or Artificial Opening": '10D07Z4' from "ICD10PCS"
code "10D07Z5 Extraction of Products of Conception, High Forceps, Via Natural or Artificial Opening": '10D07Z5' from "ICD10PCS"
code "10D07Z6 Extraction of Products of Conception, Vacuum, Via Natural or Artificial Opening": '10D07Z6' from "ICD10PCS"
code "10D07Z7 Extraction of Products of Conception, Internal Version, Via Natural or Artificial Opening": '10D07Z7' from "ICD10PCS"
code "10D07Z8 Extraction of Products of Conception, Other, Via Natural or Artificial Opening": '10D07Z8' from "ICD10PCS"
code "10E0XZZ Delivery of Products of Conception, External Approach": '10E0XZZ' from "ICD10PCS"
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
concept "Live birth": {
  "O80 Encounter for full-term uncomplicated delivery",
  "O82 Encounter for cesarean delivery without indication",
  "Z37.0 Single live birth",
  "Z37.2 Twins, both liveborn",
  "Z37.3 Twins, one liveborn and one stillborn",
  "Z37.50 Multiple births, unspecified, all liveborn",
  "Z37.51 Triplets, all liveborn",
  "Z37.52 Quadruplets, all liveborn",
  "Z37.53 Quintuplets, all liveborn",
  "Z37.54 Sextuplets, all liveborn",
  "Z37.59 Other multiple births, all liveborn",
  "Z37.60 Multiple births, unspecified, some liveborn",
  "Z37.61 Triplets, some liveborn",
  "Z37.62 Quadruplets, some liveborn",
  "Z37.63 Quintuplets, some liveborn",
  "Z37.64 Sextuplets, some liveborn",
  "Z37.69 Other multiple births, some liveborn",
  "10D00Z0 Extraction of Products of Conception, High, Open Approach",
  "10D00Z1 Extraction of Products of Conception, Low, Open Approach",
  "10D00Z2 Extraction of Products of Conception, Extraperitoneal, Open Approach",
  "10D07Z3 Extraction of Products of Conception, Low Forceps, Via Natural or Artificial Opening",
  "10D07Z4 Extraction of Products of Conception, Mid Forceps, Via Natural or Artificial Opening",
  "10D07Z5 Extraction of Products of Conception, High Forceps, Via Natural or Artificial Opening",
  "10D07Z6 Extraction of Products of Conception, Vacuum, Via Natural or Artificial Opening",
  "10D07Z7 Extraction of Products of Conception, Internal Version, Via Natural or Artificial Opening",
  "10D07Z8 Extraction of Products of Conception, Other, Via Natural or Artificial Opening",
  "10E0XZZ Delivery of Products of Conception, External Approach",
  "CPT 59400",
  "CPT 59409",
  "CPT 59410",
  "CPT 59510",
  "CPT 59514",
  "CPT 59515",
  "CPT 59610",
  "CPT 59612",
  "CPT 59614",
  "CPT 59618",
  "CPT 59620",
  "CPT 59622"
}

// Sterilization.
code "Z30.2 Encounter for sterilization": 'Z30.2' from "ICD10CM"
code "0U570ZZ Destruction of Bilateral Fallopian Tubes, Open Approach": '0U570ZZ' from "ICD10PCS"
code "0U573ZZ Destruction of Bilateral Fallopian Tubes, Percutaneous Approach": '0U573ZZ' from "ICD10PCS"
code "0U574ZZ Destruction of Bilateral Fallopian Tubes, Percutaneous Endoscopic Approach": '0U574ZZ' from "ICD10PCS"
code "0U577ZZ Destruction of Bilateral Fallopian Tubes, Via Natural or Artificial Opening": '0U577ZZ' from "ICD10PCS"
code "0U578ZZ Destruction of Bilateral Fallopian Tubes, Via Natural or Artificial Opening Endoscopic": '0U578ZZ' from "ICD10PCS"
code "0UL70CZ Occlusion of Bilateral Fallopian Tubes with Extraluminal Device, Open Approach": '0UL70CZ' from "ICD10PCS"
code "0UL70DZ Occlusion of Bilateral Fallopian Tubes with Intraluminal Device, Open Approach": '0UL70DZ' from "ICD10PCS"
code "0UL70ZZ Occlusion of Bilateral Fallopian Tubes, Open Approach": '0UL70ZZ' from "ICD10PCS"
code "0UL73CZ Occlusion of Bilateral Fallopian Tubes with Extraluminal Device, Percutaneous Approach": '0UL73CZ' from "ICD10PCS"
code "0UL73DZ Occlusion of Bilateral Fallopian Tubes with Intraluminal Device, Percutaneous Approach": '0UL73DZ' from "ICD10PCS"
code "0UL73ZZ Occlusion of Bilateral Fallopian Tubes, Percutaneous Approach": '0UL73ZZ' from "ICD10PCS"
code "0UL74CZ Occlusion of Bilateral Fallopian Tubes with Extraluminal Device, Percutaneous Endoscopic Approach": '0UL74CZ' from "ICD10PCS"
code "0UL74DZ Occlusion of Bilateral Fallopian Tubes with Intraluminal Device, Percutaneous Endoscopic Approach": '0UL74DZ' from "ICD10PCS"
code "0UL74ZZ Occlusion of Bilateral Fallopian Tubes, Percutaneous Endoscopic Approach": '0UL74ZZ' from "ICD10PCS"
code "0UL77DZ Occlusion of Bilateral Fallopian Tubes with Intraluminal Device, Via Natural or Artificial Opening": '0UL77DZ' from "ICD10PCS"
code "0UL77ZZ Occlusion of Bilateral Fallopian Tubes, Via Natural or Artificial Opening": '0UL77ZZ' from "ICD10PCS"
code "0UL78DZ Occlusion of Bilateral Fallopian Tubes with Intraluminal Device, Via Natural or Artificial Opening Endoscopic": '0UL78DZ' from "ICD10PCS"
code "0UL78ZZ Occlusion of Bilateral Fallopian Tubes, Via Natural or Artificial Opening Endoscopic": '0UL78ZZ' from "ICD10PCS"
code "0UT70ZZ Resection of Bilateral Fallopian Tubes, Open Approach": '0UT70ZZ' from "ICD10PCS"
code "0UT74ZZ Resection of Bilateral Fallopian Tubes, Percutaneous Endoscopic Approach": '0UT74ZZ' from "ICD10PCS"
code "0UT77ZZ Resection of Bilateral Fallopian Tubes, Via Natural or Artificial Opening": '0UT77ZZ' from "ICD10PCS"
code "0UT78ZZ Resection of Bilateral Fallopian Tubes, Via Natural or Artificial Opening Endoscopic": '0UT78ZZ' from "ICD10PCS"
code "0UT7FZZ Resection of Bilateral Fallopian Tubes, Via Natural or Artificial Opening With Percutaneous Endoscopic Assistance": '0UT7FZZ' from "ICD10PCS"
code "CPT 58565": '58565' from "CPT"
code "CPT 58600": '58600' from "CPT"
code "CPT 58605": '58605' from "CPT"
code "CPT 58611": '58611' from "CPT"
code "CPT 58615": '58615' from "CPT"
code "CPT 58670": '58670' from "CPT"
code "CPT 58671": '58671' from "CPT"
code "HCPCS A4264": 'A4264' from "HCPCS"
concept "Sterilization": {
  "Z30.2 Encounter for sterilization",
  "0U570ZZ Destruction of Bilateral Fallopian Tubes, Open Approach",
  "0U573ZZ Destruction of Bilateral Fallopian Tubes, Percutaneous Approach",
  "0U574ZZ Destruction of Bilateral Fallopian Tubes, Percutaneous Endoscopic Approach",
  "0U577ZZ Destruction of Bilateral Fallopian Tubes, Via Natural or Artificial Opening",
  "0U578ZZ Destruction of Bilateral Fallopian Tubes, Via Natural or Artificial Opening Endoscopic",
  "0UL70CZ Occlusion of Bilateral Fallopian Tubes with Extraluminal Device, Open Approach",
  "0UL70DZ Occlusion of Bilateral Fallopian Tubes with Intraluminal Device, Open Approach",
  "0UL70ZZ Occlusion of Bilateral Fallopian Tubes, Open Approach",
  "0UL73CZ Occlusion of Bilateral Fallopian Tubes with Extraluminal Device, Percutaneous Approach",
  "0UL73DZ Occlusion of Bilateral Fallopian Tubes with Intraluminal Device, Percutaneous Approach",
  "0UL73ZZ Occlusion of Bilateral Fallopian Tubes, Percutaneous Approach",
  "0UL74CZ Occlusion of Bilateral Fallopian Tubes with Extraluminal Device, Percutaneous Endoscopic Approach",
  "0UL74DZ Occlusion of Bilateral Fallopian Tubes with Intraluminal Device, Percutaneous Endoscopic Approach",
  "0UL74ZZ Occlusion of Bilateral Fallopian Tubes, Percutaneous Endoscopic Approach",
  "0UL77DZ Occlusion of Bilateral Fallopian Tubes with Intraluminal Device, Via Natural or Artificial Opening",
  "0UL77ZZ Occlusion of Bilateral Fallopian Tubes, Via Natural or Artificial Opening",
  "0UL78DZ Occlusion of Bilateral Fallopian Tubes with Intraluminal Device, Via Natural or Artificial Opening Endoscopic",
  "0UL78ZZ Occlusion of Bilateral Fallopian Tubes, Via Natural or Artificial Opening Endoscopic",
  "0UT70ZZ Resection of Bilateral Fallopian Tubes, Open Approach",
  "0UT74ZZ Resection of Bilateral Fallopian Tubes, Percutaneous Endoscopic Approach",
  "0UT77ZZ Resection of Bilateral Fallopian Tubes, Via Natural or Artificial Opening",
  "0UT78ZZ Resection of Bilateral Fallopian Tubes, Via Natural or Artificial Opening Endoscopic",
  "0UT7FZZ Resection of Bilateral Fallopian Tubes, Via Natural or Artificial Opening With Percutaneous Endoscopic Assistance",
  "CPT 58565",
  "CPT 58600",
  "CPT 58605",
  "CPT 58611",
  "CPT 58615",
  "CPT 58670",
  "CPT 58671",
  "HCPCS A4264"
}

// IUD.
code "T83.31XA Breakdown (mechanical) of intrauterine contraceptive device, initial encounter": 'T83.31XA' from "ICD10CM"
code "T83.31XD Breakdown (mechanical) of intrauterine contraceptive device, subsequent encounter": 'T83.31XD' from "ICD10CM"
code "T83.31XS Breakdown (mechanical) of intrauterine contraceptive device, sequela": 'T83.31XS' from "ICD10CM"
code "T83.32XA Displacement of intrauterine contraceptive device, initial encounter": 'T83.32XA' from "ICD10CM"
code "T83.32XD Displacement of intrauterine contraceptive device, subsequent encounter": 'T83.32XD' from "ICD10CM"
code "T83.32XS Displacement of intrauterine contraceptive device, sequela": 'T83.32XS' from "ICD10CM"
code "T83.39XA Other mechanical complication of intrauterine contraceptive device, initial encounter": 'T83.39XA' from "ICD10CM"
code "T83.39XD Other mechanical complication of intrauterine contraceptive device, subsequent encounter": 'T83.39XD' from "ICD10CM"
code "T83.39XS Other mechanical complication of intrauterine contraceptive device, sequela": 'T83.39XS' from "ICD10CM"
code "Z30.014 Encounter for initial prescription of intrauterine contraceptive device": 'Z30.014' from "ICD10CM"
code "Z30.430 Encounter for insertion of intrauterine contraceptive device": 'Z30.430' from "ICD10CM"
code "Z30.431 Encounter for routine checking of intrauterine contraceptive device": 'Z30.431' from "ICD10CM"
code "Z30.433 Encounter for removal and reinsertion of intrauterine contraceptive device": 'Z30.433' from "ICD10CM"
code "0UH90HZ Insertion of Contraceptive Device into Uterus, Open Approach": '0UH90HZ' from "ICD10PCS"
code "0UH97HZ Insertion of Contraceptive Device into Uterus, Via Natural or Artificial Opening": '0UH97HZ' from "ICD10PCS"
code "0UH98HZ Insertion of Contraceptive Device into Uterus, Via Natural or Artificial Opening Endoscopic": '0UH98HZ' from "ICD10PCS"
code "0UHC7HZ Insertion of Contraceptive Device into Cervix, Via Natural or Artificial Opening": '0UHC7HZ' from "ICD10PCS"
code "0UHC8HZ Insertion of Contraceptive Device into Cervix, Via Natural or Artificial Opening Endoscopic": '0UHC8HZ' from "ICD10PCS"
code "CPT 58300": '58300' from "CPT"
code "HCPCS J7296": 'J7296' from "HCPCS"
code "HCPCS J7297": 'J7297' from "HCPCS"
code "HCPCS J7298": 'J7298' from "HCPCS"
code "HCPCS J7300": 'J7300' from "HCPCS"
code "HCPCS J7301": 'J7301' from "HCPCS"
code "HCPCS S4981": 'S4981' from "HCPCS"
code "HCPCS S4989": 'S4989' from "HCPCS"
code "IUD NDC 00023585801": '00023585801' from "NDC"
code "IUD NDC 50419042101": '50419042101' from "NDC"
code "IUD NDC 50419042201": '50419042201' from "NDC"
code "IUD NDC 50419042208": '50419042208' from "NDC"
code "IUD NDC 50419042271": '50419042271' from "NDC"
code "IUD NDC 50419042301": '50419042301' from "NDC"
code "IUD NDC 50419042308": '50419042308' from "NDC"
code "IUD NDC 50419042401": '50419042401' from "NDC"
code "IUD NDC 50419042408": '50419042408' from "NDC"
code "IUD NDC 50419042471": '50419042471' from "NDC"
code "IUD NDC 59365512801": '59365512801' from "NDC"
code "IUD NDC 59365512901": '59365512901' from "NDC"
concept "IUD": {
  "T83.31XA Breakdown (mechanical) of intrauterine contraceptive device, initial encounter",
  "T83.31XD Breakdown (mechanical) of intrauterine contraceptive device, subsequent encounter",
  "T83.31XS Breakdown (mechanical) of intrauterine contraceptive device, sequela",
  "T83.32XA Displacement of intrauterine contraceptive device, initial encounter",
  "T83.32XD Displacement of intrauterine contraceptive device, subsequent encounter",
  "T83.32XS Displacement of intrauterine contraceptive device, sequela",
  "T83.39XA Other mechanical complication of intrauterine contraceptive device, initial encounter",
  "T83.39XD Other mechanical complication of intrauterine contraceptive device, subsequent encounter",
  "T83.39XS Other mechanical complication of intrauterine contraceptive device, sequela",
  "Z30.014 Encounter for initial prescription of intrauterine contraceptive device",
  "Z30.430 Encounter for insertion of intrauterine contraceptive device",
  "Z30.431 Encounter for routine checking of intrauterine contraceptive device",
  "Z30.433 Encounter for removal and reinsertion of intrauterine contraceptive device",
  "0UH90HZ Insertion of Contraceptive Device into Uterus, Open Approach",
  "0UH97HZ Insertion of Contraceptive Device into Uterus, Via Natural or Artificial Opening",
  "0UH98HZ Insertion of Contraceptive Device into Uterus, Via Natural or Artificial Opening Endoscopic",
  "0UHC7HZ Insertion of Contraceptive Device into Cervix, Via Natural or Artificial Opening",
  "0UHC8HZ Insertion of Contraceptive Device into Cervix, Via Natural or Artificial Opening Endoscopic",
  "CPT 58300",
  "HCPCS J7296",
  "HCPCS J7297",
  "HCPCS J7298",
  "HCPCS J7300",
  "HCPCS J7301",
  "HCPCS S4981",
  "HCPCS S4989",
  "IUD NDC 00023585801",
  "IUD NDC 50419042101",
  "IUD NDC 50419042201",
  "IUD NDC 50419042208",
  "IUD NDC 50419042271",
  "IUD NDC 50419042301",
  "IUD NDC 50419042308",
  "IUD NDC 50419042401",
  "IUD NDC 50419042408",
  "IUD NDC 50419042471",
  "IUD NDC 59365512801",
  "IUD NDC 59365512901"
}

// Implant.
code "Z30.017 Encounter for initial prescription of implantable subdermal contraceptive": 'Z30.017' from "ICD10CM"
code "Z30.46 Encounter for surveillance of implantable subdermal contraceptive": 'Z30.46' from "ICD10CM"
code "0JHD0HZ Insertion of Contraceptive Device into Right Upper Arm Subcutaneous Tissue and Fascia, Open Approach": '0JHD0HZ' from "ICD10PCS"
code "0JHD3HZ Insertion of Contraceptive Device into Right Upper Arm Subcutaneous Tissue and Fascia, Percutaneous Approach": '0JHD3HZ' from "ICD10PCS"
code "0JHF0HZ Insertion of Contraceptive Device into Left Upper Arm Subcutaneous Tissue and Fascia, Open Approach": '0JHF0HZ' from "ICD10PCS"
code "0JHF3HZ Insertion of Contraceptive Device into Left Upper Arm Subcutaneous Tissue and Fascia, Percutaneous Approach": '0JHF3HZ' from "ICD10PCS"
code "0JHG0HZ Insertion of Contraceptive Device into Right Lower Arm Subcutaneous Tissue and Fascia, Open Approach": '0JHG0HZ' from "ICD10PCS"
code "0JHG3HZ Insertion of Contraceptive Device into Right Lower Arm Subcutaneous Tissue and Fascia, Percutaneous Approach": '0JHG3HZ' from "ICD10PCS"
code "0JHH0HZ Insertion of Contraceptive Device into Left Lower Arm Subcutaneous Tissue and Fascia, Open Approach": '0JHH0HZ' from "ICD10PCS"
code "0JHH3HZ Insertion of Contraceptive Device into Left Lower Arm Subcutaneous Tissue and Fascia, Percutaneous Approach": '0JHH3HZ' from "ICD10PCS"
code "CPT 11981": '11981' from "CPT"
code "CPT 11983": '11983' from "CPT"
code "HCPCS J7306": 'J7306' from "HCPCS"
code "HCPCS J7307": 'J7307' from "HCPCS"
code "Implant NDC 00052433001": '00052433001' from "NDC"
code "Implant NDC 78206014501": '78206014501' from "NDC"
concept "Implant": {
  "Z30.017 Encounter for initial prescription of implantable subdermal contraceptive",
  "Z30.46 Encounter for surveillance of implantable subdermal contraceptive",
  "0JHD0HZ Insertion of Contraceptive Device into Right Upper Arm Subcutaneous Tissue and Fascia, Open Approach",
  "0JHD3HZ Insertion of Contraceptive Device into Right Upper Arm Subcutaneous Tissue and Fascia, Percutaneous Approach",
  "0JHF0HZ Insertion of Contraceptive Device into Left Upper Arm Subcutaneous Tissue and Fascia, Open Approach",
  "0JHF3HZ Insertion of Contraceptive Device into Left Upper Arm Subcutaneous Tissue and Fascia, Percutaneous Approach",
  "0JHG0HZ Insertion of Contraceptive Device into Right Lower Arm Subcutaneous Tissue and Fascia, Open Approach",
  "0JHG3HZ Insertion of Contraceptive Device into Right Lower Arm Subcutaneous Tissue and Fascia, Percutaneous Approach",
  "0JHH0HZ Insertion of Contraceptive Device into Left Lower Arm Subcutaneous Tissue and Fascia, Open Approach",
  "0JHH3HZ Insertion of Contraceptive Device into Left Lower Arm Subcutaneous Tissue and Fascia, Percutaneous Approach",
  "CPT 11981",
  "CPT 11983",
  "HCPCS J7306",
  "HCPCS J7307",
  "Implant NDC 00052433001",
  "Implant NDC 78206014501"
}

// Injectable.
code "Z30.013 Encounter for initial prescription of injectable contraceptive": 'Z30.013' from "ICD10CM"
code "Z30.42 Encounter for surveillance of injectable contraceptive": 'Z30.42' from "ICD10CM"
code "HCPCS J1050": 'J1050' from "HCPCS"
code "Injectable NDC 00009074630": '00009074630' from "NDC"
code "Injectable NDC 00009074635": '00009074635' from "NDC"
code "Injectable NDC 00009470913": '00009470913' from "NDC"
code "Injectable NDC 00009737611": '00009737611' from "NDC"
code "Injectable NDC 00548540000": '00548540000' from "NDC"
code "Injectable NDC 00548540025": '00548540025' from "NDC"
code "Injectable NDC 00548540125": '00548540125' from "NDC"
code "Injectable NDC 00548541000": '00548541000' from "NDC"
code "Injectable NDC 00548541025": '00548541025' from "NDC"
code "Injectable NDC 00548570100": '00548570100' from "NDC"
code "Injectable NDC 00548571100": '00548571100' from "NDC"
code "Injectable NDC 00703680101": '00703680101' from "NDC"
code "Injectable NDC 00703680104": '00703680104' from "NDC"
code "Injectable NDC 16714002801": '16714002801' from "NDC"
code "Injectable NDC 16714002825": '16714002825' from "NDC"
code "Injectable NDC 16714098101": '16714098101' from "NDC"
code "Injectable NDC 16714098102": '16714098102' from "NDC"
code "Injectable NDC 16714099901": '16714099901' from "NDC"
code "Injectable NDC 24201015001": '24201015001' from "NDC"
code "Injectable NDC 24201015025": '24201015025' from "NDC"
code "Injectable NDC 50090088300": '50090088300' from "NDC"
code "Injectable NDC 50090332800": '50090332800' from "NDC"
code "Injectable NDC 50090561900": '50090561900' from "NDC"
code "Injectable NDC 50090574700": '50090574700' from "NDC"
code "Injectable NDC 50090592500": '50090592500' from "NDC"
code "Injectable NDC 50102059140": '50102059140' from "NDC"
code "Injectable NDC 55150032901": '55150032901' from "NDC"
code "Injectable NDC 55150032925": '55150032925' from "NDC"
code "Injectable NDC 55150033001": '55150033001' from "NDC"
code "Injectable NDC 59762453701": '59762453701' from "NDC"
code "Injectable NDC 59762453702": '59762453702' from "NDC"
code "Injectable NDC 59762453802": '59762453802' from "NDC"
code "Injectable NDC 62756009040": '62756009040' from "NDC"
code "Injectable NDC 62756009045": '62756009045' from "NDC"
code "Injectable NDC 62756009140": '62756009140' from "NDC"
code "Injectable NDC 63629874401": '63629874401' from "NDC"
code "Injectable NDC 66993037025": '66993037025' from "NDC"
code "Injectable NDC 66993037083": '66993037083' from "NDC"
code "Injectable NDC 66993037179": '66993037179' from "NDC"
code "Injectable NDC 67457088701": '67457088701' from "NDC"
code "Injectable NDC 67457088799": '67457088799' from "NDC"
code "Injectable NDC 69097053931": '69097053931' from "NDC"
code "Injectable NDC 70121146702": '70121146702' from "NDC"
code "Injectable NDC 70121146705": '70121146705' from "NDC"
code "Injectable NDC 70121148001": '70121148001' from "NDC"
code "Injectable NDC 70518432400": '70518432400' from "NDC"
code "Injectable NDC 70700031522": '70700031522' from "NDC"
code "Injectable NDC 70700031525": '70700031525' from "NDC"
code "Injectable NDC 70700031527": '70700031527' from "NDC"
code "Injectable NDC 71205011801": '71205011801' from "NDC"
concept "Injectable": {
  "Z30.013 Encounter for initial prescription of injectable contraceptive", "Z30.42 Encounter for surveillance of injectable contraceptive", "HCPCS J1050", "Injectable NDC 00009074630",
  "Injectable NDC 00009074635", "Injectable NDC 00009470913", "Injectable NDC 00009737611", "Injectable NDC 00548540000",
  "Injectable NDC 00548540025", "Injectable NDC 00548540125", "Injectable NDC 00548541000", "Injectable NDC 00548541025",
  "Injectable NDC 00548570100", "Injectable NDC 00548571100", "Injectable NDC 00703680101", "Injectable NDC 00703680104",
  "Injectable NDC 16714002801", "Injectable NDC 16714002825", "Injectable NDC 16714098101", "Injectable NDC 16714098102",
  "Injectable NDC 16714099901", "Injectable NDC 24201015001", "Injectable NDC 24201015025", "Injectable NDC 50090088300",
  "Injectable NDC 50090332800", "Injectable NDC 50090561900", "Injectable NDC 50090574700", "Injectable NDC 50090592500",
  "Injectable NDC 50102059140", "Injectable NDC 55150032901", "Injectable NDC 55150032925", "Injectable NDC 55150033001",
  "Injectable NDC 59762453701", "Injectable NDC 59762453702", "Injectable NDC 59762453802", "Injectable NDC 62756009040",
  "Injectable NDC 62756009045", "Injectable NDC 62756009140", "Injectable NDC 63629874401", "Injectable NDC 66993037025",
  "Injectable NDC 66993037083", "Injectable NDC 66993037179", "Injectable NDC 67457088701", "Injectable NDC 67457088799",
  "Injectable NDC 69097053931", "Injectable NDC 70121146702", "Injectable NDC 70121146705", "Injectable NDC 70121148001",
  "Injectable NDC 70518432400", "Injectable NDC 70700031522", "Injectable NDC 70700031525", "Injectable NDC 70700031527",
  "Injectable NDC 71205011801"
}

// Oral pill.
code "Z30.011 Encounter for initial prescription of contraceptive pills": 'Z30.011' from "ICD10CM"
code "Z30.41 Encounter for surveillance of contraceptive pills": 'Z30.41' from "ICD10CM"
code "HCPCS S4993": 'S4993' from "HCPCS"
code "Oral pill NDC 00023586229": '00023586229' from "NDC"
code "Oral pill NDC 00023586230": '00023586230' from "NDC"
code "Oral pill NDC 00023586231": '00023586231' from "NDC"
code "Oral pill NDC 00023603003": '00023603003' from "NDC"
code "Oral pill NDC 00093214062": '00093214062' from "NDC"
code "Oral pill NDC 00093313482": '00093313482' from "NDC"
code "Oral pill NDC 00093313491": '00093313491' from "NDC"
code "Oral pill NDC 00093330416": '00093330416' from "NDC"
code "Oral pill NDC 00093400062": '00093400062' from "NDC"
code "Oral pill NDC 00093532862": '00093532862' from "NDC"
code "Oral pill NDC 00093542362": '00093542362' from "NDC"
code "Oral pill NDC 00093603182": '00093603182' from "NDC"
code "Oral pill NDC 00093614882": '00093614882' from "NDC"
code "Oral pill NDC 00093614891": '00093614891' from "NDC"
code "Oral pill NDC 00093807316": '00093807316' from "NDC"
code "Oral pill NDC 00113810101": '00113810101' from "NDC"
code "Oral pill NDC 00113810103": '00113810103' from "NDC"
code "Oral pill NDC 00113810104": '00113810104' from "NDC"
code "Oral pill NDC 00113810106": '00113810106' from "NDC"
code "Oral pill NDC 00254202980": '00254202980' from "NDC"
code "Oral pill NDC 00254202991": '00254202991' from "NDC"
code "Oral pill NDC 00254203080": '00254203080' from "NDC"
code "Oral pill NDC 00254203273": '00254203273' from "NDC"
code "Oral pill NDC 00254203280": '00254203280' from "NDC"
code "Oral pill NDC 00254203373": '00254203373' from "NDC"
code "Oral pill NDC 00254203380": '00254203380' from "NDC"
code "Oral pill NDC 00378655053": '00378655053' from "NDC"
code "Oral pill NDC 00378655056": '00378655056' from "NDC"
code "Oral pill NDC 00378727253": '00378727253' from "NDC"
code "Oral pill NDC 00378727453": '00378727453' from "NDC"
code "Oral pill NDC 00378728053": '00378728053' from "NDC"
code "Oral pill NDC 00378728098": '00378728098' from "NDC"
code "Oral pill NDC 00378728153": '00378728153' from "NDC"
code "Oral pill NDC 00378728253": '00378728253' from "NDC"
code "Oral pill NDC 00378728353": '00378728353' from "NDC"
code "Oral pill NDC 00378728490": '00378728490' from "NDC"
code "Oral pill NDC 00378728590": '00378728590' from "NDC"
code "Oral pill NDC 00378728653": '00378728653' from "NDC"
code "Oral pill NDC 00378728753": '00378728753' from "NDC"
code "Oral pill NDC 00378728756": '00378728756' from "NDC"
code "Oral pill NDC 00378728853": '00378728853' from "NDC"
code "Oral pill NDC 00378729253": '00378729253' from "NDC"
code "Oral pill NDC 00378729256": '00378729256' from "NDC"
code "Oral pill NDC 00378729353": '00378729353' from "NDC"
code "Oral pill NDC 00378729653": '00378729653' from "NDC"
code "Oral pill NDC 00378729656": '00378729656' from "NDC"
code "Oral pill NDC 00378729753": '00378729753' from "NDC"
code "Oral pill NDC 00378729953": '00378729953' from "NDC"
code "Oral pill NDC 00378730053": '00378730053' from "NDC"
code "Oral pill NDC 00378730153": '00378730153' from "NDC"
code "Oral pill NDC 00378730353": '00378730353' from "NDC"
code "Oral pill NDC 00378730653": '00378730653' from "NDC"
code "Oral pill NDC 00378730753": '00378730753' from "NDC"
code "Oral pill NDC 00378730853": '00378730853' from "NDC"
code "Oral pill NDC 00378731685": '00378731685' from "NDC"
code "Oral pill NDC 00430042014": '00430042014' from "NDC"
code "Oral pill NDC 00430042095": '00430042095' from "NDC"
code "Oral pill NDC 00430054050": '00430054050' from "NDC"
code "Oral pill NDC 00480347224": '00480347224' from "NDC"
code "Oral pill NDC 00480347516": '00480347516' from "NDC"
code "Oral pill NDC 00480400062": '00480400062' from "NDC"
code "Oral pill NDC 00555900867": '00555900867' from "NDC"
code "Oral pill NDC 00555900942": '00555900942' from "NDC"
code "Oral pill NDC 00555901058": '00555901058' from "NDC"
code "Oral pill NDC 00555901258": '00555901258' from "NDC"
code "Oral pill NDC 00555901467": '00555901467' from "NDC"
code "Oral pill NDC 00555901658": '00555901658' from "NDC"
code "Oral pill NDC 00555901858": '00555901858' from "NDC"
code "Oral pill NDC 00555902058": '00555902058' from "NDC"
code "Oral pill NDC 00555902542": '00555902542' from "NDC"
code "Oral pill NDC 00555902658": '00555902658' from "NDC"
code "Oral pill NDC 00555902742": '00555902742' from "NDC"
code "Oral pill NDC 00555902858": '00555902858' from "NDC"
code "Oral pill NDC 00555903270": '00555903270' from "NDC"
code "Oral pill NDC 00555903458": '00555903458' from "NDC"
code "Oral pill NDC 00555904358": '00555904358' from "NDC"
code "Oral pill NDC 00555904558": '00555904558' from "NDC"
code "Oral pill NDC 00555904758": '00555904758' from "NDC"
code "Oral pill NDC 00555904958": '00555904958' from "NDC"
code "Oral pill NDC 00555905058": '00555905058' from "NDC"
code "Oral pill NDC 00555905167": '00555905167' from "NDC"
code "Oral pill NDC 00555906458": '00555906458' from "NDC"
code "Oral pill NDC 00555906667": '00555906667' from "NDC"
code "Oral pill NDC 00555912366": '00555912366' from "NDC"
code "Oral pill NDC 00555913167": '00555913167' from "NDC"
code "Oral pill NDC 00603752117": '00603752117' from "NDC"
code "Oral pill NDC 00603752149": '00603752149' from "NDC"
code "Oral pill NDC 00603752517": '00603752517' from "NDC"
code "Oral pill NDC 00603752549": '00603752549' from "NDC"
code "Oral pill NDC 00603764217": '00603764217' from "NDC"
code "Oral pill NDC 00642747001": '00642747001' from "NDC"
code "Oral pill NDC 00642747002": '00642747002' from "NDC"
code "Oral pill NDC 00642747101": '00642747101' from "NDC"
code "Oral pill NDC 00642747102": '00642747102' from "NDC"
code "Oral pill NDC 00781407515": '00781407515' from "NDC"
code "Oral pill NDC 00781410315": '00781410315' from "NDC"
code "Oral pill NDC 00781410352": '00781410352' from "NDC"
code "Oral pill NDC 00781411015": '00781411015' from "NDC"
code "Oral pill NDC 16714015503": '16714015503' from "NDC"
code "Oral pill NDC 16714034001": '16714034001' from "NDC"
code "Oral pill NDC 16714034002": '16714034002' from "NDC"
code "Oral pill NDC 16714034003": '16714034003' from "NDC"
code "Oral pill NDC 16714034004": '16714034004' from "NDC"
code "Oral pill NDC 16714034601": '16714034601' from "NDC"
code "Oral pill NDC 16714034602": '16714034602' from "NDC"
code "Oral pill NDC 16714034603": '16714034603' from "NDC"
code "Oral pill NDC 16714034604": '16714034604' from "NDC"
code "Oral pill NDC 16714034701": '16714034701' from "NDC"
code "Oral pill NDC 16714034702": '16714034702' from "NDC"
code "Oral pill NDC 16714034703": '16714034703' from "NDC"
code "Oral pill NDC 16714034704": '16714034704' from "NDC"
code "Oral pill NDC 16714034801": '16714034801' from "NDC"
code "Oral pill NDC 16714034802": '16714034802' from "NDC"
code "Oral pill NDC 16714034803": '16714034803' from "NDC"
code "Oral pill NDC 16714034804": '16714034804' from "NDC"
code "Oral pill NDC 16714035901": '16714035901' from "NDC"
code "Oral pill NDC 16714035902": '16714035902' from "NDC"
code "Oral pill NDC 16714035903": '16714035903' from "NDC"
code "Oral pill NDC 16714035904": '16714035904' from "NDC"
code "Oral pill NDC 16714036001": '16714036001' from "NDC"
code "Oral pill NDC 16714036002": '16714036002' from "NDC"
code "Oral pill NDC 16714036003": '16714036003' from "NDC"
code "Oral pill NDC 16714036004": '16714036004' from "NDC"
code "Oral pill NDC 16714036301": '16714036301' from "NDC"
code "Oral pill NDC 16714036302": '16714036302' from "NDC"
code "Oral pill NDC 16714036303": '16714036303' from "NDC"
code "Oral pill NDC 16714036304": '16714036304' from "NDC"
code "Oral pill NDC 16714036501": '16714036501' from "NDC"
code "Oral pill NDC 16714036502": '16714036502' from "NDC"
code "Oral pill NDC 16714036503": '16714036503' from "NDC"
code "Oral pill NDC 16714036504": '16714036504' from "NDC"
code "Oral pill NDC 16714036603": '16714036603' from "NDC"
code "Oral pill NDC 16714037001": '16714037001' from "NDC"
code "Oral pill NDC 16714037002": '16714037002' from "NDC"
code "Oral pill NDC 16714037003": '16714037003' from "NDC"
code "Oral pill NDC 16714037004": '16714037004' from "NDC"
code "Oral pill NDC 16714040401": '16714040401' from "NDC"
code "Oral pill NDC 16714040402": '16714040402' from "NDC"
code "Oral pill NDC 16714040403": '16714040403' from "NDC"
code "Oral pill NDC 16714040404": '16714040404' from "NDC"
code "Oral pill NDC 16714040501": '16714040501' from "NDC"
code "Oral pill NDC 16714040502": '16714040502' from "NDC"
code "Oral pill NDC 16714040503": '16714040503' from "NDC"
code "Oral pill NDC 16714040504": '16714040504' from "NDC"
code "Oral pill NDC 16714040601": '16714040601' from "NDC"
code "Oral pill NDC 16714040602": '16714040602' from "NDC"
code "Oral pill NDC 16714040603": '16714040603' from "NDC"
code "Oral pill NDC 16714040604": '16714040604' from "NDC"
code "Oral pill NDC 16714040701": '16714040701' from "NDC"
code "Oral pill NDC 16714040702": '16714040702' from "NDC"
code "Oral pill NDC 16714040703": '16714040703' from "NDC"
code "Oral pill NDC 16714040704": '16714040704' from "NDC"
code "Oral pill NDC 16714040801": '16714040801' from "NDC"
code "Oral pill NDC 16714040802": '16714040802' from "NDC"
code "Oral pill NDC 16714040803": '16714040803' from "NDC"
code "Oral pill NDC 16714040804": '16714040804' from "NDC"
code "Oral pill NDC 16714041601": '16714041601' from "NDC"
code "Oral pill NDC 16714041602": '16714041602' from "NDC"
code "Oral pill NDC 16714041603": '16714041603' from "NDC"
code "Oral pill NDC 16714041604": '16714041604' from "NDC"
code "Oral pill NDC 16714044001": '16714044001' from "NDC"
code "Oral pill NDC 16714044002": '16714044002' from "NDC"
code "Oral pill NDC 16714044003": '16714044003' from "NDC"
code "Oral pill NDC 16714044004": '16714044004' from "NDC"
code "Oral pill NDC 16714044101": '16714044101' from "NDC"
code "Oral pill NDC 16714044102": '16714044102' from "NDC"
code "Oral pill NDC 16714044103": '16714044103' from "NDC"
code "Oral pill NDC 16714044104": '16714044104' from "NDC"
code "Oral pill NDC 16714046401": '16714046401' from "NDC"
code "Oral pill NDC 16714046402": '16714046402' from "NDC"
code "Oral pill NDC 16714046403": '16714046403' from "NDC"
code "Oral pill NDC 16714046404": '16714046404' from "NDC"
code "Oral pill NDC 31722093431": '31722093431' from "NDC"
code "Oral pill NDC 31722093432": '31722093432' from "NDC"
code "Oral pill NDC 31722094432": '31722094432' from "NDC"
code "Oral pill NDC 31722094531": '31722094531' from "NDC"
code "Oral pill NDC 31722094532": '31722094532' from "NDC"
code "Oral pill NDC 42192062303": '42192062303' from "NDC"
code "Oral pill NDC 42192062328": '42192062328' from "NDC"
code "Oral pill NDC 42291055384": '42291055384' from "NDC"
code "Oral pill NDC 42291056584": '42291056584' from "NDC"
code "Oral pill NDC 42291059084": '42291059084' from "NDC"
code "Oral pill NDC 43386037132": '43386037132' from "NDC"
code "Oral pill NDC 50090138000": '50090138000' from "NDC"
code "Oral pill NDC 50090139500": '50090139500' from "NDC"
code "Oral pill NDC 50090145600": '50090145600' from "NDC"
code "Oral pill NDC 50090147700": '50090147700' from "NDC"
code "Oral pill NDC 50090147800": '50090147800' from "NDC"
code "Oral pill NDC 50090209700": '50090209700' from "NDC"
code "Oral pill NDC 50090218300": '50090218300' from "NDC"
code "Oral pill NDC 50090219100": '50090219100' from "NDC"
code "Oral pill NDC 50090225900": '50090225900' from "NDC"
code "Oral pill NDC 50090232600": '50090232600' from "NDC"
code "Oral pill NDC 50090242900": '50090242900' from "NDC"
code "Oral pill NDC 50090248100": '50090248100' from "NDC"
code "Oral pill NDC 50090249400": '50090249400' from "NDC"
code "Oral pill NDC 50090250500": '50090250500' from "NDC"
code "Oral pill NDC 50090259400": '50090259400' from "NDC"
code "Oral pill NDC 50090260300": '50090260300' from "NDC"
code "Oral pill NDC 50090312200": '50090312200' from "NDC"
code "Oral pill NDC 50090322900": '50090322900' from "NDC"
code "Oral pill NDC 50090323700": '50090323700' from "NDC"
code "Oral pill NDC 50090323900": '50090323900' from "NDC"
code "Oral pill NDC 50090430300": '50090430300' from "NDC"
code "Oral pill NDC 50090488100": '50090488100' from "NDC"
code "Oral pill NDC 50090558000": '50090558000' from "NDC"
code "Oral pill NDC 50090616100": '50090616100' from "NDC"
code "Oral pill NDC 50090632100": '50090632100' from "NDC"
code "Oral pill NDC 50090637400": '50090637400' from "NDC"
code "Oral pill NDC 50090678200": '50090678200' from "NDC"
code "Oral pill NDC 50102010001": '50102010001' from "NDC"
code "Oral pill NDC 50102010003": '50102010003' from "NDC"
code "Oral pill NDC 50102010048": '50102010048' from "NDC"
code "Oral pill NDC 50102012003": '50102012003' from "NDC"
code "Oral pill NDC 50102012048": '50102012048' from "NDC"
code "Oral pill NDC 50102012803": '50102012803' from "NDC"
code "Oral pill NDC 50102013003": '50102013003' from "NDC"
code "Oral pill NDC 50102013048": '50102013048' from "NDC"
code "Oral pill NDC 50102015403": '50102015403' from "NDC"
code "Oral pill NDC 50102020013": '50102020013' from "NDC"
code "Oral pill NDC 50102022023": '50102022023' from "NDC"
code "Oral pill NDC 50102022423": '50102022423' from "NDC"
code "Oral pill NDC 50102022823": '50102022823' from "NDC"
code "Oral pill NDC 50102023023": '50102023023' from "NDC"
code "Oral pill NDC 50102023113": '50102023113' from "NDC"
code "Oral pill NDC 50102023311": '50102023311' from "NDC"
code "Oral pill NDC 50102023313": '50102023313' from "NDC"
code "Oral pill NDC 50102023511": '50102023511' from "NDC"
code "Oral pill NDC 50102023513": '50102023513' from "NDC"
code "Oral pill NDC 50102024023": '50102024023' from "NDC"
code "Oral pill NDC 50102025423": '50102025423' from "NDC"
code "Oral pill NDC 50102030013": '50102030013' from "NDC"
code "Oral pill NDC 50419040203": '50419040203' from "NDC"
code "Oral pill NDC 50419040300": '50419040300' from "NDC"
code "Oral pill NDC 50419040303": '50419040303' from "NDC"
code "Oral pill NDC 50419040370": '50419040370' from "NDC"
code "Oral pill NDC 50419040375": '50419040375' from "NDC"
code "Oral pill NDC 50419040503": '50419040503' from "NDC"
code "Oral pill NDC 50419040700": '50419040700' from "NDC"
code "Oral pill NDC 50419040703": '50419040703' from "NDC"
code "Oral pill NDC 50419040770": '50419040770' from "NDC"
code "Oral pill NDC 50419040775": '50419040775' from "NDC"
code "Oral pill NDC 50419040900": '50419040900' from "NDC"
code "Oral pill NDC 50419040903": '50419040903' from "NDC"
code "Oral pill NDC 50419040973": '50419040973' from "NDC"
code "Oral pill NDC 50419040976": '50419040976' from "NDC"
code "Oral pill NDC 50458017606": '50458017606' from "NDC"
code "Oral pill NDC 50458017806": '50458017806' from "NDC"
code "Oral pill NDC 50458017820": '50458017820' from "NDC"
code "Oral pill NDC 50458019120": '50458019120' from "NDC"
code "Oral pill NDC 50458025106": '50458025106' from "NDC"
code "Oral pill NDC 50742065928": '50742065928' from "NDC"
code "Oral pill NDC 50742065968": '50742065968' from "NDC"
code "Oral pill NDC 50742065984": '50742065984' from "NDC"
code "Oral pill NDC 51285008787": '51285008787' from "NDC"
code "Oral pill NDC 51285009287": '51285009287' from "NDC"
code "Oral pill NDC 51285012058": '51285012058' from "NDC"
code "Oral pill NDC 51285012570": '51285012570' from "NDC"
code "Oral pill NDC 51285012797": '51285012797' from "NDC"
code "Oral pill NDC 51285012870": '51285012870' from "NDC"
code "Oral pill NDC 51285013197": '51285013197' from "NDC"
code "Oral pill NDC 51285043165": '51285043165' from "NDC"
code "Oral pill NDC 51285043187": '51285043187' from "NDC"
code "Oral pill NDC 51660012786": '51660012786' from "NDC"
code "Oral pill NDC 51660057286": '51660057286' from "NDC"
code "Oral pill NDC 51862000706": '51862000706' from "NDC"
code "Oral pill NDC 51862001206": '51862001206' from "NDC"
code "Oral pill NDC 51862002806": '51862002806' from "NDC"
code "Oral pill NDC 51862003603": '51862003603' from "NDC"
code "Oral pill NDC 51862004791": '51862004791' from "NDC"
code "Oral pill NDC 51862007206": '51862007206' from "NDC"
code "Oral pill NDC 51862009706": '51862009706' from "NDC"
code "Oral pill NDC 51862023803": '51862023803' from "NDC"
code "Oral pill NDC 51862025800": '51862025800' from "NDC"
code "Oral pill NDC 51862025801": '51862025801' from "NDC"
code "Oral pill NDC 51862026006": '51862026006' from "NDC"
code "Oral pill NDC 51862027906": '51862027906' from "NDC"
code "Oral pill NDC 51862028403": '51862028403' from "NDC"
code "Oral pill NDC 51862029206": '51862029206' from "NDC"
code "Oral pill NDC 51862031803": '51862031803' from "NDC"
code "Oral pill NDC 51862047106": '51862047106' from "NDC"
code "Oral pill NDC 51862051006": '51862051006' from "NDC"
code "Oral pill NDC 51862051401": '51862051401' from "NDC"
code "Oral pill NDC 51862051402": '51862051402' from "NDC"
code "Oral pill NDC 51862051403": '51862051403' from "NDC"
code "Oral pill NDC 51862051406": '51862051406' from "NDC"
code "Oral pill NDC 51862054506": '51862054506' from "NDC"
code "Oral pill NDC 51862056406": '51862056406' from "NDC"
code "Oral pill NDC 51862064501": '51862064501' from "NDC"
code "Oral pill NDC 51862064502": '51862064502' from "NDC"
code "Oral pill NDC 51862064503": '51862064503' from "NDC"
code "Oral pill NDC 51862064506": '51862064506' from "NDC"
code "Oral pill NDC 51862064601": '51862064601' from "NDC"
code "Oral pill NDC 51862064602": '51862064602' from "NDC"
code "Oral pill NDC 51862064603": '51862064603' from "NDC"
code "Oral pill NDC 51862064606": '51862064606' from "NDC"
code "Oral pill NDC 51862064801": '51862064801' from "NDC"
code "Oral pill NDC 51862064802": '51862064802' from "NDC"
code "Oral pill NDC 51862064803": '51862064803' from "NDC"
code "Oral pill NDC 51862064806": '51862064806' from "NDC"
code "Oral pill NDC 51862086601": '51862086601' from "NDC"
code "Oral pill NDC 51862086602": '51862086602' from "NDC"
code "Oral pill NDC 51862086603": '51862086603' from "NDC"
code "Oral pill NDC 51862086606": '51862086606' from "NDC"
code "Oral pill NDC 51862086801": '51862086801' from "NDC"
code "Oral pill NDC 51862086802": '51862086802' from "NDC"
code "Oral pill NDC 51862086803": '51862086803' from "NDC"
code "Oral pill NDC 51862086806": '51862086806' from "NDC"
code "Oral pill NDC 51862087001": '51862087001' from "NDC"
code "Oral pill NDC 51862087002": '51862087002' from "NDC"
code "Oral pill NDC 51862087003": '51862087003' from "NDC"
code "Oral pill NDC 51862087006": '51862087006' from "NDC"
code "Oral pill NDC 51862087201": '51862087201' from "NDC"
code "Oral pill NDC 51862087202": '51862087202' from "NDC"
code "Oral pill NDC 51862087203": '51862087203' from "NDC"
code "Oral pill NDC 51862087206": '51862087206' from "NDC"
code "Oral pill NDC 51862088403": '51862088403' from "NDC"
code "Oral pill NDC 51862088603": '51862088603' from "NDC"
code "Oral pill NDC 51862089001": '51862089001' from "NDC"
code "Oral pill NDC 51862089002": '51862089002' from "NDC"
code "Oral pill NDC 51862089003": '51862089003' from "NDC"
code "Oral pill NDC 51862089006": '51862089006' from "NDC"
code "Oral pill NDC 51862089201": '51862089201' from "NDC"
code "Oral pill NDC 51862089202": '51862089202' from "NDC"
code "Oral pill NDC 51862089203": '51862089203' from "NDC"
code "Oral pill NDC 51862089206": '51862089206' from "NDC"
code "Oral pill NDC 51862089401": '51862089401' from "NDC"
code "Oral pill NDC 51862089403": '51862089403' from "NDC"
code "Oral pill NDC 51862089406": '51862089406' from "NDC"
code "Oral pill NDC 51862089601": '51862089601' from "NDC"
code "Oral pill NDC 51862089602": '51862089602' from "NDC"
code "Oral pill NDC 51862089603": '51862089603' from "NDC"
code "Oral pill NDC 51862089606": '51862089606' from "NDC"
code "Oral pill NDC 52544005872": '52544005872' from "NDC"
code "Oral pill NDC 52544006431": '52544006431' from "NDC"
code "Oral pill NDC 52544029528": '52544029528' from "NDC"
code "Oral pill NDC 52544062928": '52544062928' from "NDC"
code "Oral pill NDC 53002118801": '53002118801' from "NDC"
code "Oral pill NDC 53002118803": '53002118803' from "NDC"
code "Oral pill NDC 53002153901": '53002153901' from "NDC"
code "Oral pill NDC 53002153903": '53002153903' from "NDC"
code "Oral pill NDC 53002153906": '53002153906' from "NDC"
code "Oral pill NDC 53002154901": '53002154901' from "NDC"
code "Oral pill NDC 53002154906": '53002154906' from "NDC"
code "Oral pill NDC 53002156501": '53002156501' from "NDC"
code "Oral pill NDC 53002156503": '53002156503' from "NDC"
code "Oral pill NDC 53002156506": '53002156506' from "NDC"
code "Oral pill NDC 53002156601": '53002156601' from "NDC"
code "Oral pill NDC 53002156603": '53002156603' from "NDC"
code "Oral pill NDC 53002156606": '53002156606' from "NDC"
code "Oral pill NDC 53002157701": '53002157701' from "NDC"
code "Oral pill NDC 53002157703": '53002157703' from "NDC"
code "Oral pill NDC 53002160101": '53002160101' from "NDC"
code "Oral pill NDC 53002160102": '53002160102' from "NDC"
code "Oral pill NDC 53002160103": '53002160103' from "NDC"
code "Oral pill NDC 53002163101": '53002163101' from "NDC"
code "Oral pill NDC 53002163103": '53002163103' from "NDC"
code "Oral pill NDC 53002163106": '53002163106' from "NDC"
code "Oral pill NDC 53002163701": '53002163701' from "NDC"
code "Oral pill NDC 53002163703": '53002163703' from "NDC"
code "Oral pill NDC 53002163706": '53002163706' from "NDC"
code "Oral pill NDC 53002172501": '53002172501' from "NDC"
code "Oral pill NDC 53002173201": '53002173201' from "NDC"
code "Oral pill NDC 53002173203": '53002173203' from "NDC"
code "Oral pill NDC 53002173206": '53002173206' from "NDC"
code "Oral pill NDC 53002173401": '53002173401' from "NDC"
code "Oral pill NDC 53002173403": '53002173403' from "NDC"
code "Oral pill NDC 53002173406": '53002173406' from "NDC"
code "Oral pill NDC 53002173501": '53002173501' from "NDC"
code "Oral pill NDC 53002173503": '53002173503' from "NDC"
code "Oral pill NDC 53002173506": '53002173506' from "NDC"
code "Oral pill NDC 53002177501": '53002177501' from "NDC"
code "Oral pill NDC 53002177503": '53002177503' from "NDC"
code "Oral pill NDC 53002177506": '53002177506' from "NDC"
code "Oral pill NDC 53002177601": '53002177601' from "NDC"
code "Oral pill NDC 53002177603": '53002177603' from "NDC"
code "Oral pill NDC 53002177606": '53002177606' from "NDC"
code "Oral pill NDC 53002177701": '53002177701' from "NDC"
code "Oral pill NDC 53002177703": '53002177703' from "NDC"
code "Oral pill NDC 53002177706": '53002177706' from "NDC"
code "Oral pill NDC 53002177801": '53002177801' from "NDC"
code "Oral pill NDC 53002177803": '53002177803' from "NDC"
code "Oral pill NDC 53002177806": '53002177806' from "NDC"
code "Oral pill NDC 53002177901": '53002177901' from "NDC"
code "Oral pill NDC 53002177903": '53002177903' from "NDC"
code "Oral pill NDC 53002177906": '53002177906' from "NDC"
code "Oral pill NDC 53002178001": '53002178001' from "NDC"
code "Oral pill NDC 53002178003": '53002178003' from "NDC"
code "Oral pill NDC 53002178006": '53002178006' from "NDC"
code "Oral pill NDC 53002178301": '53002178301' from "NDC"
code "Oral pill NDC 53002178303": '53002178303' from "NDC"
code "Oral pill NDC 53002178306": '53002178306' from "NDC"
code "Oral pill NDC 53002178901": '53002178901' from "NDC"
code "Oral pill NDC 53002178903": '53002178903' from "NDC"
code "Oral pill NDC 53002178906": '53002178906' from "NDC"
code "Oral pill NDC 53002179301": '53002179301' from "NDC"
code "Oral pill NDC 53002179303": '53002179303' from "NDC"
code "Oral pill NDC 53002181201": '53002181201' from "NDC"
code "Oral pill NDC 53002181203": '53002181203' from "NDC"
code "Oral pill NDC 53002181206": '53002181206' from "NDC"
code "Oral pill NDC 53002181301": '53002181301' from "NDC"
code "Oral pill NDC 53002181303": '53002181303' from "NDC"
code "Oral pill NDC 53002181306": '53002181306' from "NDC"
code "Oral pill NDC 53002181401": '53002181401' from "NDC"
code "Oral pill NDC 53002181403": '53002181403' from "NDC"
code "Oral pill NDC 53002181406": '53002181406' from "NDC"
code "Oral pill NDC 53002261601": '53002261601' from "NDC"
code "Oral pill NDC 53002261603": '53002261603' from "NDC"
code "Oral pill NDC 53002261606": '53002261606' from "NDC"
code "Oral pill NDC 53002268301": '53002268301' from "NDC"
code "Oral pill NDC 53002268303": '53002268303' from "NDC"
code "Oral pill NDC 53002268306": '53002268306' from "NDC"
code "Oral pill NDC 53002269201": '53002269201' from "NDC"
code "Oral pill NDC 53002269203": '53002269203' from "NDC"
code "Oral pill NDC 53002269206": '53002269206' from "NDC"
code "Oral pill NDC 53002272201": '53002272201' from "NDC"
code "Oral pill NDC 53002272203": '53002272203' from "NDC"
code "Oral pill NDC 53002272206": '53002272206' from "NDC"
code "Oral pill NDC 53002356701": '53002356701' from "NDC"
code "Oral pill NDC 53002356703": '53002356703' from "NDC"
code "Oral pill NDC 53002356706": '53002356706' from "NDC"
code "Oral pill NDC 53002371101": '53002371101' from "NDC"
code "Oral pill NDC 53002371103": '53002371103' from "NDC"
code "Oral pill NDC 53002371106": '53002371106' from "NDC"
code "Oral pill NDC 59651002987": '59651002987' from "NDC"
code "Oral pill NDC 59651002988": '59651002988' from "NDC"
code "Oral pill NDC 59651003028": '59651003028' from "NDC"
code "Oral pill NDC 59651003085": '59651003085' from "NDC"
code "Oral pill NDC 59651003087": '59651003087' from "NDC"
code "Oral pill NDC 59651003088": '59651003088' from "NDC"
code "Oral pill NDC 59651050488": '59651050488' from "NDC"
code "Oral pill NDC 59762159905": '59762159905' from "NDC"
code "Oral pill NDC 60219103107": '60219103107' from "NDC"
code "Oral pill NDC 60219153106": '60219153106' from "NDC"
code "Oral pill NDC 60219155406": '60219155406' from "NDC"
code "Oral pill NDC 63187045828": '63187045828' from "NDC"
code "Oral pill NDC 63187074828": '63187074828' from "NDC"
code "Oral pill NDC 63187075428": '63187075428' from "NDC"
code "Oral pill NDC 63187088928": '63187088928' from "NDC"
code "Oral pill NDC 63187089028": '63187089028' from "NDC"
code "Oral pill NDC 63187091128": '63187091128' from "NDC"
code "Oral pill NDC 63629193101": '63629193101' from "NDC"
code "Oral pill NDC 63629233301": '63629233301' from "NDC"
code "Oral pill NDC 63629233501": '63629233501' from "NDC"
code "Oral pill NDC 63629233601": '63629233601' from "NDC"
code "Oral pill NDC 63629234301": '63629234301' from "NDC"
code "Oral pill NDC 63629234401": '63629234401' from "NDC"
code "Oral pill NDC 63629234501": '63629234501' from "NDC"
code "Oral pill NDC 63629234901": '63629234901' from "NDC"
code "Oral pill NDC 63629235001": '63629235001' from "NDC"
code "Oral pill NDC 63629235101": '63629235101' from "NDC"
code "Oral pill NDC 63629244901": '63629244901' from "NDC"
code "Oral pill NDC 63629874601": '63629874601' from "NDC"
code "Oral pill NDC 63629875101": '63629875101' from "NDC"
code "Oral pill NDC 65162055815": '65162055815' from "NDC"
code "Oral pill NDC 65862077628": '65862077628' from "NDC"
code "Oral pill NDC 65862077685": '65862077685' from "NDC"
code "Oral pill NDC 65862077686": '65862077686' from "NDC"
code "Oral pill NDC 65862077687": '65862077687' from "NDC"
code "Oral pill NDC 65862077688": '65862077688' from "NDC"
code "Oral pill NDC 65862077692": '65862077692' from "NDC"
code "Oral pill NDC 65862077728": '65862077728' from "NDC"
code "Oral pill NDC 65862077785": '65862077785' from "NDC"
code "Oral pill NDC 65862077786": '65862077786' from "NDC"
code "Oral pill NDC 65862077787": '65862077787' from "NDC"
code "Oral pill NDC 65862077788": '65862077788' from "NDC"
code "Oral pill NDC 65862077792": '65862077792' from "NDC"
code "Oral pill NDC 65862077828": '65862077828' from "NDC"
code "Oral pill NDC 65862077885": '65862077885' from "NDC"
code "Oral pill NDC 65862077886": '65862077886' from "NDC"
code "Oral pill NDC 65862077887": '65862077887' from "NDC"
code "Oral pill NDC 65862077888": '65862077888' from "NDC"
code "Oral pill NDC 65862077892": '65862077892' from "NDC"
code "Oral pill NDC 65862084888": '65862084888' from "NDC"
code "Oral pill NDC 65862084892": '65862084892' from "NDC"
code "Oral pill NDC 65862084988": '65862084988' from "NDC"
code "Oral pill NDC 65862084992": '65862084992' from "NDC"
code "Oral pill NDC 65862086495": '65862086495' from "NDC"
code "Oral pill NDC 65862086583": '65862086583' from "NDC"
code "Oral pill NDC 65862086695": '65862086695' from "NDC"
code "Oral pill NDC 65862088688": '65862088688' from "NDC"
code "Oral pill NDC 65862088692": '65862088692' from "NDC"
code "Oral pill NDC 65862088788": '65862088788' from "NDC"
code "Oral pill NDC 65862088792": '65862088792' from "NDC"
code "Oral pill NDC 65862089788": '65862089788' from "NDC"
code "Oral pill NDC 65862089792": '65862089792' from "NDC"
code "Oral pill NDC 65862089888": '65862089888' from "NDC"
code "Oral pill NDC 65862089892": '65862089892' from "NDC"
code "Oral pill NDC 65862089988": '65862089988' from "NDC"
code "Oral pill NDC 65862089992": '65862089992' from "NDC"
code "Oral pill NDC 65862092528": '65862092528' from "NDC"
code "Oral pill NDC 65862092585": '65862092585' from "NDC"
code "Oral pill NDC 65862092586": '65862092586' from "NDC"
code "Oral pill NDC 65862092587": '65862092587' from "NDC"
code "Oral pill NDC 65862092588": '65862092588' from "NDC"
code "Oral pill NDC 65862092592": '65862092592' from "NDC"
code "Oral pill NDC 65862092658": '65862092658' from "NDC"
code "Oral pill NDC 65862092687": '65862092687' from "NDC"
code "Oral pill NDC 65862092688": '65862092688' from "NDC"
code "Oral pill NDC 65862092697": '65862092697' from "NDC"
code "Oral pill NDC 65862093458": '65862093458' from "NDC"
code "Oral pill NDC 65862093487": '65862093487' from "NDC"
code "Oral pill NDC 65862093488": '65862093488' from "NDC"
code "Oral pill NDC 65862093554": '65862093554' from "NDC"
code "Oral pill NDC 65862093574": '65862093574' from "NDC"
code "Oral pill NDC 65862093954": '65862093954' from "NDC"
code "Oral pill NDC 65862093988": '65862093988' from "NDC"
code "Oral pill NDC 65862094058": '65862094058' from "NDC"
code "Oral pill NDC 65862094088": '65862094088' from "NDC"
code "Oral pill NDC 65862094158": '65862094158' from "NDC"
code "Oral pill NDC 65862094188": '65862094188' from "NDC"
code "Oral pill NDC 67296095201": '67296095201' from "NDC"
code "Oral pill NDC 67296115901": '67296115901' from "NDC"
code "Oral pill NDC 67296165201": '67296165201' from "NDC"
code "Oral pill NDC 67296193802": '67296193802' from "NDC"
code "Oral pill NDC 68180027573": '68180027573' from "NDC"
code "Oral pill NDC 68180073973": '68180073973' from "NDC"
code "Oral pill NDC 68180083713": '68180083713' from "NDC"
code "Oral pill NDC 68180083773": '68180083773' from "NDC"
code "Oral pill NDC 68180083813": '68180083813' from "NDC"
code "Oral pill NDC 68180083873": '68180083873' from "NDC"
code "Oral pill NDC 68180084013": '68180084013' from "NDC"
code "Oral pill NDC 68180084073": '68180084073' from "NDC"
code "Oral pill NDC 68180084313": '68180084313' from "NDC"
code "Oral pill NDC 68180084413": '68180084413' from "NDC"
code "Oral pill NDC 68180084473": '68180084473' from "NDC"
code "Oral pill NDC 68180084613": '68180084613' from "NDC"
code "Oral pill NDC 68180084813": '68180084813' from "NDC"
code "Oral pill NDC 68180085413": '68180085413' from "NDC"
code "Oral pill NDC 68180085473": '68180085473' from "NDC"
code "Oral pill NDC 68180085713": '68180085713' from "NDC"
code "Oral pill NDC 68180085773": '68180085773' from "NDC"
code "Oral pill NDC 68180086012": '68180086012' from "NDC"
code "Oral pill NDC 68180086413": '68180086413' from "NDC"
code "Oral pill NDC 68180086473": '68180086473' from "NDC"
code "Oral pill NDC 68180086573": '68180086573' from "NDC"
code "Oral pill NDC 68180086613": '68180086613' from "NDC"
code "Oral pill NDC 68180086673": '68180086673' from "NDC"
code "Oral pill NDC 68180086873": '68180086873' from "NDC"
code "Oral pill NDC 68180087313": '68180087313' from "NDC"
code "Oral pill NDC 68180087373": '68180087373' from "NDC"
code "Oral pill NDC 68180087513": '68180087513' from "NDC"
code "Oral pill NDC 68180087573": '68180087573' from "NDC"
code "Oral pill NDC 68180087613": '68180087613' from "NDC"
code "Oral pill NDC 68180087673": '68180087673' from "NDC"
code "Oral pill NDC 68180087713": '68180087713' from "NDC"
code "Oral pill NDC 68180087773": '68180087773' from "NDC"
code "Oral pill NDC 68180088213": '68180088213' from "NDC"
code "Oral pill NDC 68180088613": '68180088613' from "NDC"
code "Oral pill NDC 68180088673": '68180088673' from "NDC"
code "Oral pill NDC 68180089113": '68180089113' from "NDC"
code "Oral pill NDC 68180089173": '68180089173' from "NDC"
code "Oral pill NDC 68180089213": '68180089213' from "NDC"
code "Oral pill NDC 68180089273": '68180089273' from "NDC"
code "Oral pill NDC 68180089313": '68180089313' from "NDC"
code "Oral pill NDC 68180089373": '68180089373' from "NDC"
code "Oral pill NDC 68180089413": '68180089413' from "NDC"
code "Oral pill NDC 68180089473": '68180089473' from "NDC"
code "Oral pill NDC 68180090213": '68180090213' from "NDC"
code "Oral pill NDC 68180090273": '68180090273' from "NDC"
code "Oral pill NDC 68180090313": '68180090313' from "NDC"
code "Oral pill NDC 68180090373": '68180090373' from "NDC"
code "Oral pill NDC 68180090413": '68180090413' from "NDC"
code "Oral pill NDC 68180090473": '68180090473' from "NDC"
code "Oral pill NDC 68180091113": '68180091113' from "NDC"
code "Oral pill NDC 68180091173": '68180091173' from "NDC"
code "Oral pill NDC 68462013281": '68462013281' from "NDC"
code "Oral pill NDC 68462030329": '68462030329' from "NDC"
code "Oral pill NDC 68462030529": '68462030529' from "NDC"
code "Oral pill NDC 68462030929": '68462030929' from "NDC"
code "Oral pill NDC 68462031629": '68462031629' from "NDC"
code "Oral pill NDC 68462031829": '68462031829' from "NDC"
code "Oral pill NDC 68462037629": '68462037629' from "NDC"
code "Oral pill NDC 68462038829": '68462038829' from "NDC"
code "Oral pill NDC 68462039429": '68462039429' from "NDC"
code "Oral pill NDC 68462041929": '68462041929' from "NDC"
code "Oral pill NDC 68462050329": '68462050329' from "NDC"
code "Oral pill NDC 68462050481": '68462050481' from "NDC"
code "Oral pill NDC 68462055629": '68462055629' from "NDC"
code "Oral pill NDC 68462056529": '68462056529' from "NDC"
code "Oral pill NDC 68462063729": '68462063729' from "NDC"
code "Oral pill NDC 68462064693": '68462064693' from "NDC"
code "Oral pill NDC 68462065629": '68462065629' from "NDC"
code "Oral pill NDC 68462065690": '68462065690' from "NDC"
code "Oral pill NDC 68462065729": '68462065729' from "NDC"
code "Oral pill NDC 68462065790": '68462065790' from "NDC"
code "Oral pill NDC 68462067295": '68462067295' from "NDC"
code "Oral pill NDC 68462071929": '68462071929' from "NDC"
code "Oral pill NDC 68462072029": '68462072029' from "NDC"
code "Oral pill NDC 68462073129": '68462073129' from "NDC"
code "Oral pill NDC 68462073329": '68462073329' from "NDC"
code "Oral pill NDC 68462084929": '68462084929' from "NDC"
code "Oral pill NDC 68462085229": '68462085229' from "NDC"
code "Oral pill NDC 68788632502": '68788632502' from "NDC"
code "Oral pill NDC 68788683202": '68788683202' from "NDC"
code "Oral pill NDC 68788742902": '68788742902' from "NDC"
code "Oral pill NDC 68788789402": '68788789402' from "NDC"
code "Oral pill NDC 68788811302": '68788811302' from "NDC"
code "Oral pill NDC 68788844202": '68788844202' from "NDC"
code "Oral pill NDC 69238103107": '69238103107' from "NDC"
code "Oral pill NDC 69238153106": '69238153106' from "NDC"
code "Oral pill NDC 69238155106": '69238155106' from "NDC"
code "Oral pill NDC 69238155406": '69238155406' from "NDC"
code "Oral pill NDC 69238158103": '69238158103' from "NDC"
code "Oral pill NDC 69238158203": '69238158203' from "NDC"
code "Oral pill NDC 69238158306": '69238158306' from "NDC"
code "Oral pill NDC 69238160706": '69238160706' from "NDC"
code "Oral pill NDC 69238168603": '69238168603' from "NDC"
code "Oral pill NDC 70518084200": '70518084200' from "NDC"
code "Oral pill NDC 70518421100": '70518421100' from "NDC"
code "Oral pill NDC 70700010185": '70700010185' from "NDC"
code "Oral pill NDC 70700011385": '70700011385' from "NDC"
code "Oral pill NDC 70700011485": '70700011485' from "NDC"
code "Oral pill NDC 70700011585": '70700011585' from "NDC"
code "Oral pill NDC 70700011685": '70700011685' from "NDC"
code "Oral pill NDC 70700011787": '70700011787' from "NDC"
code "Oral pill NDC 70700011885": '70700011885' from "NDC"
code "Oral pill NDC 70700011985": '70700011985' from "NDC"
code "Oral pill NDC 70700012085": '70700012085' from "NDC"
code "Oral pill NDC 70700012185": '70700012185' from "NDC"
code "Oral pill NDC 70700012285": '70700012285' from "NDC"
code "Oral pill NDC 70700012387": '70700012387' from "NDC"
code "Oral pill NDC 70700012487": '70700012487' from "NDC"
code "Oral pill NDC 70700015285": '70700015285' from "NDC"
code "Oral pill NDC 70700020693": '70700020693' from "NDC"
code "Oral pill NDC 70700020793": '70700020793' from "NDC"
code "Oral pill NDC 70700020888": '70700020888' from "NDC"
code "Oral pill NDC 71205014428": '71205014428' from "NDC"
code "Oral pill NDC 71205017028": '71205017028' from "NDC"
code "Oral pill NDC 71205019128": '71205019128' from "NDC"
code "Oral pill NDC 71205028728": '71205028728' from "NDC"
code "Oral pill NDC 71205052628": '71205052628' from "NDC"
code "Oral pill NDC 71205068528": '71205068528' from "NDC"
code "Oral pill NDC 71205074628": '71205074628' from "NDC"
code "Oral pill NDC 71205080328": '71205080328' from "NDC"
code "Oral pill NDC 71225013001": '71225013001' from "NDC"
code "Oral pill NDC 72189021528": '72189021528' from "NDC"
code "Oral pill NDC 72789043479": '72789043479' from "NDC"
code "Oral pill NDC 72789043579": '72789043579' from "NDC"
code "Oral pill NDC 72789043979": '72789043979' from "NDC"
code "Oral pill NDC 72789045079": '72789045079' from "NDC"
code "Oral pill NDC 75834011529": '75834011529' from "NDC"
code "Oral pill NDC 75834011584": '75834011584' from "NDC"
code "Oral pill NDC 75834011629": '75834011629' from "NDC"
code "Oral pill NDC 75834011684": '75834011684' from "NDC"
code "Oral pill NDC 75834012929": '75834012929' from "NDC"
code "Oral pill NDC 75834012990": '75834012990' from "NDC"
code "Oral pill NDC 75834013029": '75834013029' from "NDC"
code "Oral pill NDC 75834013090": '75834013090' from "NDC"
code "Oral pill NDC 75854060202": '75854060202' from "NDC"
code "Oral pill NDC 75854060203": '75854060203' from "NDC"
code "Oral pill NDC 75854060228": '75854060228' from "NDC"
code "Oral pill NDC 75907007432": '75907007432' from "NDC"
code "Oral pill NDC 75907007532": '75907007532' from "NDC"
code "Oral pill NDC 75907007855": '75907007855' from "NDC"
code "Oral pill NDC 75907007955": '75907007955' from "NDC"
code "Oral pill NDC 75907008128": '75907008128' from "NDC"
code "Oral pill NDC 75907008162": '75907008162' from "NDC"
code "Oral pill NDC 75907008228": '75907008228' from "NDC"
code "Oral pill NDC 75907008262": '75907008262' from "NDC"
code "Oral pill NDC 75907008321": '75907008321' from "NDC"
code "Oral pill NDC 75907008363": '75907008363' from "NDC"
code "Oral pill NDC 75907008421": '75907008421' from "NDC"
code "Oral pill NDC 75907008463": '75907008463' from "NDC"
code "Oral pill NDC 75907008528": '75907008528' from "NDC"
code "Oral pill NDC 75907008532": '75907008532' from "NDC"
code "Oral pill NDC 75907008628": '75907008628' from "NDC"
code "Oral pill NDC 75907008632": '75907008632' from "NDC"
code "Oral pill NDC 75907008728": '75907008728' from "NDC"
code "Oral pill NDC 75907008762": '75907008762' from "NDC"
code "Oral pill NDC 75907008955": '75907008955' from "NDC"
code "Oral pill NDC 75907009055": '75907009055' from "NDC"
code "Oral pill NDC 75907009128": '75907009128' from "NDC"
code "Oral pill NDC 75907009162": '75907009162' from "NDC"
code "Oral pill NDC 79929000307": '79929000307' from "NDC"
code "Oral pill NDC 79929000407": '79929000407' from "NDC"
code "Oral pill NDC 79929000507": '79929000507' from "NDC"
code "Oral pill NDC 79929000607": '79929000607' from "NDC"
code "Oral pill NDC 79929000707": '79929000707' from "NDC"
code "Oral pill NDC 79929000807": '79929000807' from "NDC"
code "Oral pill NDC 79929000907": '79929000907' from "NDC"
code "Oral pill NDC 79929001507": '79929001507' from "NDC"
code "Oral pill NDC 79929001907": '79929001907' from "NDC"
code "Oral pill NDC 79929002007": '79929002007' from "NDC"
code "Oral pill NDC 82804009628": '82804009628' from "NDC"
code "Oral pill NDC 82804015828": '82804015828' from "NDC"
code "Oral pill NDC 82804017221": '82804017221' from "NDC"
code "Oral pill NDC 82804017528": '82804017528' from "NDC"
concept "Oral pill": {
  "Z30.011 Encounter for initial prescription of contraceptive pills", "Z30.41 Encounter for surveillance of contraceptive pills", "HCPCS S4993", "Oral pill NDC 00023586229",
  "Oral pill NDC 00023586230", "Oral pill NDC 00023586231", "Oral pill NDC 00023603003", "Oral pill NDC 00093214062",
  "Oral pill NDC 00093313482", "Oral pill NDC 00093313491", "Oral pill NDC 00093330416", "Oral pill NDC 00093400062",
  "Oral pill NDC 00093532862", "Oral pill NDC 00093542362", "Oral pill NDC 00093603182", "Oral pill NDC 00093614882",
  "Oral pill NDC 00093614891", "Oral pill NDC 00093807316", "Oral pill NDC 00113810101", "Oral pill NDC 00113810103",
  "Oral pill NDC 00113810104", "Oral pill NDC 00113810106", "Oral pill NDC 00254202980", "Oral pill NDC 00254202991",
  "Oral pill NDC 00254203080", "Oral pill NDC 00254203273", "Oral pill NDC 00254203280", "Oral pill NDC 00254203373",
  "Oral pill NDC 00254203380", "Oral pill NDC 00378655053", "Oral pill NDC 00378655056", "Oral pill NDC 00378727253",
  "Oral pill NDC 00378727453", "Oral pill NDC 00378728053", "Oral pill NDC 00378728098", "Oral pill NDC 00378728153",
  "Oral pill NDC 00378728253", "Oral pill NDC 00378728353", "Oral pill NDC 00378728490", "Oral pill NDC 00378728590",
  "Oral pill NDC 00378728653", "Oral pill NDC 00378728753", "Oral pill NDC 00378728756", "Oral pill NDC 00378728853",
  "Oral pill NDC 00378729253", "Oral pill NDC 00378729256", "Oral pill NDC 00378729353", "Oral pill NDC 00378729653",
  "Oral pill NDC 00378729656", "Oral pill NDC 00378729753", "Oral pill NDC 00378729953", "Oral pill NDC 00378730053",
  "Oral pill NDC 00378730153", "Oral pill NDC 00378730353", "Oral pill NDC 00378730653", "Oral pill NDC 00378730753",
  "Oral pill NDC 00378730853", "Oral pill NDC 00378731685", "Oral pill NDC 00430042014", "Oral pill NDC 00430042095",
  "Oral pill NDC 00430054050", "Oral pill NDC 00480347224", "Oral pill NDC 00480347516", "Oral pill NDC 00480400062",
  "Oral pill NDC 00555900867", "Oral pill NDC 00555900942", "Oral pill NDC 00555901058", "Oral pill NDC 00555901258",
  "Oral pill NDC 00555901467", "Oral pill NDC 00555901658", "Oral pill NDC 00555901858", "Oral pill NDC 00555902058",
  "Oral pill NDC 00555902542", "Oral pill NDC 00555902658", "Oral pill NDC 00555902742", "Oral pill NDC 00555902858",
  "Oral pill NDC 00555903270", "Oral pill NDC 00555903458", "Oral pill NDC 00555904358", "Oral pill NDC 00555904558",
  "Oral pill NDC 00555904758", "Oral pill NDC 00555904958", "Oral pill NDC 00555905058", "Oral pill NDC 00555905167",
  "Oral pill NDC 00555906458", "Oral pill NDC 00555906667", "Oral pill NDC 00555912366", "Oral pill NDC 00555913167",
  "Oral pill NDC 00603752117", "Oral pill NDC 00603752149", "Oral pill NDC 00603752517", "Oral pill NDC 00603752549",
  "Oral pill NDC 00603764217", "Oral pill NDC 00642747001", "Oral pill NDC 00642747002", "Oral pill NDC 00642747101",
  "Oral pill NDC 00642747102", "Oral pill NDC 00781407515", "Oral pill NDC 00781410315", "Oral pill NDC 00781410352",
  "Oral pill NDC 00781411015", "Oral pill NDC 16714015503", "Oral pill NDC 16714034001", "Oral pill NDC 16714034002",
  "Oral pill NDC 16714034003", "Oral pill NDC 16714034004", "Oral pill NDC 16714034601", "Oral pill NDC 16714034602",
  "Oral pill NDC 16714034603", "Oral pill NDC 16714034604", "Oral pill NDC 16714034701", "Oral pill NDC 16714034702",
  "Oral pill NDC 16714034703", "Oral pill NDC 16714034704", "Oral pill NDC 16714034801", "Oral pill NDC 16714034802",
  "Oral pill NDC 16714034803", "Oral pill NDC 16714034804", "Oral pill NDC 16714035901", "Oral pill NDC 16714035902",
  "Oral pill NDC 16714035903", "Oral pill NDC 16714035904", "Oral pill NDC 16714036001", "Oral pill NDC 16714036002",
  "Oral pill NDC 16714036003", "Oral pill NDC 16714036004", "Oral pill NDC 16714036301", "Oral pill NDC 16714036302",
  "Oral pill NDC 16714036303", "Oral pill NDC 16714036304", "Oral pill NDC 16714036501", "Oral pill NDC 16714036502",
  "Oral pill NDC 16714036503", "Oral pill NDC 16714036504", "Oral pill NDC 16714036603", "Oral pill NDC 16714037001",
  "Oral pill NDC 16714037002", "Oral pill NDC 16714037003", "Oral pill NDC 16714037004", "Oral pill NDC 16714040401",
  "Oral pill NDC 16714040402", "Oral pill NDC 16714040403", "Oral pill NDC 16714040404", "Oral pill NDC 16714040501",
  "Oral pill NDC 16714040502", "Oral pill NDC 16714040503", "Oral pill NDC 16714040504", "Oral pill NDC 16714040601",
  "Oral pill NDC 16714040602", "Oral pill NDC 16714040603", "Oral pill NDC 16714040604", "Oral pill NDC 16714040701",
  "Oral pill NDC 16714040702", "Oral pill NDC 16714040703", "Oral pill NDC 16714040704", "Oral pill NDC 16714040801",
  "Oral pill NDC 16714040802", "Oral pill NDC 16714040803", "Oral pill NDC 16714040804", "Oral pill NDC 16714041601",
  "Oral pill NDC 16714041602", "Oral pill NDC 16714041603", "Oral pill NDC 16714041604", "Oral pill NDC 16714044001",
  "Oral pill NDC 16714044002", "Oral pill NDC 16714044003", "Oral pill NDC 16714044004", "Oral pill NDC 16714044101",
  "Oral pill NDC 16714044102", "Oral pill NDC 16714044103", "Oral pill NDC 16714044104", "Oral pill NDC 16714046401",
  "Oral pill NDC 16714046402", "Oral pill NDC 16714046403", "Oral pill NDC 16714046404", "Oral pill NDC 31722093431",
  "Oral pill NDC 31722093432", "Oral pill NDC 31722094432", "Oral pill NDC 31722094531", "Oral pill NDC 31722094532",
  "Oral pill NDC 42192062303", "Oral pill NDC 42192062328", "Oral pill NDC 42291055384", "Oral pill NDC 42291056584",
  "Oral pill NDC 42291059084", "Oral pill NDC 43386037132", "Oral pill NDC 50090138000", "Oral pill NDC 50090139500",
  "Oral pill NDC 50090145600", "Oral pill NDC 50090147700", "Oral pill NDC 50090147800", "Oral pill NDC 50090209700",
  "Oral pill NDC 50090218300", "Oral pill NDC 50090219100", "Oral pill NDC 50090225900", "Oral pill NDC 50090232600",
  "Oral pill NDC 50090242900", "Oral pill NDC 50090248100", "Oral pill NDC 50090249400", "Oral pill NDC 50090250500",
  "Oral pill NDC 50090259400", "Oral pill NDC 50090260300", "Oral pill NDC 50090312200", "Oral pill NDC 50090322900",
  "Oral pill NDC 50090323700", "Oral pill NDC 50090323900", "Oral pill NDC 50090430300", "Oral pill NDC 50090488100",
  "Oral pill NDC 50090558000", "Oral pill NDC 50090616100", "Oral pill NDC 50090632100", "Oral pill NDC 50090637400",
  "Oral pill NDC 50090678200", "Oral pill NDC 50102010001", "Oral pill NDC 50102010003", "Oral pill NDC 50102010048",
  "Oral pill NDC 50102012003", "Oral pill NDC 50102012048", "Oral pill NDC 50102012803", "Oral pill NDC 50102013003",
  "Oral pill NDC 50102013048", "Oral pill NDC 50102015403", "Oral pill NDC 50102020013", "Oral pill NDC 50102022023",
  "Oral pill NDC 50102022423", "Oral pill NDC 50102022823", "Oral pill NDC 50102023023", "Oral pill NDC 50102023113",
  "Oral pill NDC 50102023311", "Oral pill NDC 50102023313", "Oral pill NDC 50102023511", "Oral pill NDC 50102023513",
  "Oral pill NDC 50102024023", "Oral pill NDC 50102025423", "Oral pill NDC 50102030013", "Oral pill NDC 50419040203",
  "Oral pill NDC 50419040300", "Oral pill NDC 50419040303", "Oral pill NDC 50419040370", "Oral pill NDC 50419040375",
  "Oral pill NDC 50419040503", "Oral pill NDC 50419040700", "Oral pill NDC 50419040703", "Oral pill NDC 50419040770",
  "Oral pill NDC 50419040775", "Oral pill NDC 50419040900", "Oral pill NDC 50419040903", "Oral pill NDC 50419040973",
  "Oral pill NDC 50419040976", "Oral pill NDC 50458017606", "Oral pill NDC 50458017806", "Oral pill NDC 50458017820",
  "Oral pill NDC 50458019120", "Oral pill NDC 50458025106", "Oral pill NDC 50742065928", "Oral pill NDC 50742065968",
  "Oral pill NDC 50742065984", "Oral pill NDC 51285008787", "Oral pill NDC 51285009287", "Oral pill NDC 51285012058",
  "Oral pill NDC 51285012570", "Oral pill NDC 51285012797", "Oral pill NDC 51285012870", "Oral pill NDC 51285013197",
  "Oral pill NDC 51285043165", "Oral pill NDC 51285043187", "Oral pill NDC 51660012786", "Oral pill NDC 51660057286",
  "Oral pill NDC 51862000706", "Oral pill NDC 51862001206", "Oral pill NDC 51862002806", "Oral pill NDC 51862003603",
  "Oral pill NDC 51862004791", "Oral pill NDC 51862007206", "Oral pill NDC 51862009706", "Oral pill NDC 51862023803",
  "Oral pill NDC 51862025800", "Oral pill NDC 51862025801", "Oral pill NDC 51862026006", "Oral pill NDC 51862027906",
  "Oral pill NDC 51862028403", "Oral pill NDC 51862029206", "Oral pill NDC 51862031803", "Oral pill NDC 51862047106",
  "Oral pill NDC 51862051006", "Oral pill NDC 51862051401", "Oral pill NDC 51862051402", "Oral pill NDC 51862051403",
  "Oral pill NDC 51862051406", "Oral pill NDC 51862054506", "Oral pill NDC 51862056406", "Oral pill NDC 51862064501",
  "Oral pill NDC 51862064502", "Oral pill NDC 51862064503", "Oral pill NDC 51862064506", "Oral pill NDC 51862064601",
  "Oral pill NDC 51862064602", "Oral pill NDC 51862064603", "Oral pill NDC 51862064606", "Oral pill NDC 51862064801",
  "Oral pill NDC 51862064802", "Oral pill NDC 51862064803", "Oral pill NDC 51862064806", "Oral pill NDC 51862086601",
  "Oral pill NDC 51862086602", "Oral pill NDC 51862086603", "Oral pill NDC 51862086606", "Oral pill NDC 51862086801",
  "Oral pill NDC 51862086802", "Oral pill NDC 51862086803", "Oral pill NDC 51862086806", "Oral pill NDC 51862087001",
  "Oral pill NDC 51862087002", "Oral pill NDC 51862087003", "Oral pill NDC 51862087006", "Oral pill NDC 51862087201",
  "Oral pill NDC 51862087202", "Oral pill NDC 51862087203", "Oral pill NDC 51862087206", "Oral pill NDC 51862088403",
  "Oral pill NDC 51862088603", "Oral pill NDC 51862089001", "Oral pill NDC 51862089002", "Oral pill NDC 51862089003",
  "Oral pill NDC 51862089006", "Oral pill NDC 51862089201", "Oral pill NDC 51862089202", "Oral pill NDC 51862089203",
  "Oral pill NDC 51862089206", "Oral pill NDC 51862089401", "Oral pill NDC 51862089403", "Oral pill NDC 51862089406",
  "Oral pill NDC 51862089601", "Oral pill NDC 51862089602", "Oral pill NDC 51862089603", "Oral pill NDC 51862089606",
  "Oral pill NDC 52544005872", "Oral pill NDC 52544006431", "Oral pill NDC 52544029528", "Oral pill NDC 52544062928",
  "Oral pill NDC 53002118801", "Oral pill NDC 53002118803", "Oral pill NDC 53002153901", "Oral pill NDC 53002153903",
  "Oral pill NDC 53002153906", "Oral pill NDC 53002154901", "Oral pill NDC 53002154906", "Oral pill NDC 53002156501",
  "Oral pill NDC 53002156503", "Oral pill NDC 53002156506", "Oral pill NDC 53002156601", "Oral pill NDC 53002156603",
  "Oral pill NDC 53002156606", "Oral pill NDC 53002157701", "Oral pill NDC 53002157703", "Oral pill NDC 53002160101",
  "Oral pill NDC 53002160102", "Oral pill NDC 53002160103", "Oral pill NDC 53002163101", "Oral pill NDC 53002163103",
  "Oral pill NDC 53002163106", "Oral pill NDC 53002163701", "Oral pill NDC 53002163703", "Oral pill NDC 53002163706",
  "Oral pill NDC 53002172501", "Oral pill NDC 53002173201", "Oral pill NDC 53002173203", "Oral pill NDC 53002173206",
  "Oral pill NDC 53002173401", "Oral pill NDC 53002173403", "Oral pill NDC 53002173406", "Oral pill NDC 53002173501",
  "Oral pill NDC 53002173503", "Oral pill NDC 53002173506", "Oral pill NDC 53002177501", "Oral pill NDC 53002177503",
  "Oral pill NDC 53002177506", "Oral pill NDC 53002177601", "Oral pill NDC 53002177603", "Oral pill NDC 53002177606",
  "Oral pill NDC 53002177701", "Oral pill NDC 53002177703", "Oral pill NDC 53002177706", "Oral pill NDC 53002177801",
  "Oral pill NDC 53002177803", "Oral pill NDC 53002177806", "Oral pill NDC 53002177901", "Oral pill NDC 53002177903",
  "Oral pill NDC 53002177906", "Oral pill NDC 53002178001", "Oral pill NDC 53002178003", "Oral pill NDC 53002178006",
  "Oral pill NDC 53002178301", "Oral pill NDC 53002178303", "Oral pill NDC 53002178306", "Oral pill NDC 53002178901",
  "Oral pill NDC 53002178903", "Oral pill NDC 53002178906", "Oral pill NDC 53002179301", "Oral pill NDC 53002179303",
  "Oral pill NDC 53002181201", "Oral pill NDC 53002181203", "Oral pill NDC 53002181206", "Oral pill NDC 53002181301",
  "Oral pill NDC 53002181303", "Oral pill NDC 53002181306", "Oral pill NDC 53002181401", "Oral pill NDC 53002181403",
  "Oral pill NDC 53002181406", "Oral pill NDC 53002261601", "Oral pill NDC 53002261603", "Oral pill NDC 53002261606",
  "Oral pill NDC 53002268301", "Oral pill NDC 53002268303", "Oral pill NDC 53002268306", "Oral pill NDC 53002269201",
  "Oral pill NDC 53002269203", "Oral pill NDC 53002269206", "Oral pill NDC 53002272201", "Oral pill NDC 53002272203",
  "Oral pill NDC 53002272206", "Oral pill NDC 53002356701", "Oral pill NDC 53002356703", "Oral pill NDC 53002356706",
  "Oral pill NDC 53002371101", "Oral pill NDC 53002371103", "Oral pill NDC 53002371106", "Oral pill NDC 59651002987",
  "Oral pill NDC 59651002988", "Oral pill NDC 59651003028", "Oral pill NDC 59651003085", "Oral pill NDC 59651003087",
  "Oral pill NDC 59651003088", "Oral pill NDC 59651050488", "Oral pill NDC 59762159905", "Oral pill NDC 60219103107",
  "Oral pill NDC 60219153106", "Oral pill NDC 60219155406", "Oral pill NDC 63187045828", "Oral pill NDC 63187074828",
  "Oral pill NDC 63187075428", "Oral pill NDC 63187088928", "Oral pill NDC 63187089028", "Oral pill NDC 63187091128",
  "Oral pill NDC 63629193101", "Oral pill NDC 63629233301", "Oral pill NDC 63629233501", "Oral pill NDC 63629233601",
  "Oral pill NDC 63629234301", "Oral pill NDC 63629234401", "Oral pill NDC 63629234501", "Oral pill NDC 63629234901",
  "Oral pill NDC 63629235001", "Oral pill NDC 63629235101", "Oral pill NDC 63629244901", "Oral pill NDC 63629874601",
  "Oral pill NDC 63629875101", "Oral pill NDC 65162055815", "Oral pill NDC 65862077628", "Oral pill NDC 65862077685",
  "Oral pill NDC 65862077686", "Oral pill NDC 65862077687", "Oral pill NDC 65862077688", "Oral pill NDC 65862077692",
  "Oral pill NDC 65862077728", "Oral pill NDC 65862077785", "Oral pill NDC 65862077786", "Oral pill NDC 65862077787",
  "Oral pill NDC 65862077788", "Oral pill NDC 65862077792", "Oral pill NDC 65862077828", "Oral pill NDC 65862077885",
  "Oral pill NDC 65862077886", "Oral pill NDC 65862077887", "Oral pill NDC 65862077888", "Oral pill NDC 65862077892",
  "Oral pill NDC 65862084888", "Oral pill NDC 65862084892", "Oral pill NDC 65862084988", "Oral pill NDC 65862084992",
  "Oral pill NDC 65862086495", "Oral pill NDC 65862086583", "Oral pill NDC 65862086695", "Oral pill NDC 65862088688",
  "Oral pill NDC 65862088692", "Oral pill NDC 65862088788", "Oral pill NDC 65862088792", "Oral pill NDC 65862089788",
  "Oral pill NDC 65862089792", "Oral pill NDC 65862089888", "Oral pill NDC 65862089892", "Oral pill NDC 65862089988",
  "Oral pill NDC 65862089992", "Oral pill NDC 65862092528", "Oral pill NDC 65862092585", "Oral pill NDC 65862092586",
  "Oral pill NDC 65862092587", "Oral pill NDC 65862092588", "Oral pill NDC 65862092592", "Oral pill NDC 65862092658",
  "Oral pill NDC 65862092687", "Oral pill NDC 65862092688", "Oral pill NDC 65862092697", "Oral pill NDC 65862093458",
  "Oral pill NDC 65862093487", "Oral pill NDC 65862093488", "Oral pill NDC 65862093554", "Oral pill NDC 65862093574",
  "Oral pill NDC 65862093954", "Oral pill NDC 65862093988", "Oral pill NDC 65862094058", "Oral pill NDC 65862094088",
  "Oral pill NDC 65862094158", "Oral pill NDC 65862094188", "Oral pill NDC 67296095201", "Oral pill NDC 67296115901",
  "Oral pill NDC 67296165201", "Oral pill NDC 67296193802", "Oral pill NDC 68180027573", "Oral pill NDC 68180073973",
  "Oral pill NDC 68180083713", "Oral pill NDC 68180083773", "Oral pill NDC 68180083813", "Oral pill NDC 68180083873",
  "Oral pill NDC 68180084013", "Oral pill NDC 68180084073", "Oral pill NDC 68180084313", "Oral pill NDC 68180084413",
  "Oral pill NDC 68180084473", "Oral pill NDC 68180084613", "Oral pill NDC 68180084813", "Oral pill NDC 68180085413",
  "Oral pill NDC 68180085473", "Oral pill NDC 68180085713", "Oral pill NDC 68180085773", "Oral pill NDC 68180086012",
  "Oral pill NDC 68180086413", "Oral pill NDC 68180086473", "Oral pill NDC 68180086573", "Oral pill NDC 68180086613",
  "Oral pill NDC 68180086673", "Oral pill NDC 68180086873", "Oral pill NDC 68180087313", "Oral pill NDC 68180087373",
  "Oral pill NDC 68180087513", "Oral pill NDC 68180087573", "Oral pill NDC 68180087613", "Oral pill NDC 68180087673",
  "Oral pill NDC 68180087713", "Oral pill NDC 68180087773", "Oral pill NDC 68180088213", "Oral pill NDC 68180088613",
  "Oral pill NDC 68180088673", "Oral pill NDC 68180089113", "Oral pill NDC 68180089173", "Oral pill NDC 68180089213",
  "Oral pill NDC 68180089273", "Oral pill NDC 68180089313", "Oral pill NDC 68180089373", "Oral pill NDC 68180089413",
  "Oral pill NDC 68180089473", "Oral pill NDC 68180090213", "Oral pill NDC 68180090273", "Oral pill NDC 68180090313",
  "Oral pill NDC 68180090373", "Oral pill NDC 68180090413", "Oral pill NDC 68180090473", "Oral pill NDC 68180091113",
  "Oral pill NDC 68180091173", "Oral pill NDC 68462013281", "Oral pill NDC 68462030329", "Oral pill NDC 68462030529",
  "Oral pill NDC 68462030929", "Oral pill NDC 68462031629", "Oral pill NDC 68462031829", "Oral pill NDC 68462037629",
  "Oral pill NDC 68462038829", "Oral pill NDC 68462039429", "Oral pill NDC 68462041929", "Oral pill NDC 68462050329",
  "Oral pill NDC 68462050481", "Oral pill NDC 68462055629", "Oral pill NDC 68462056529", "Oral pill NDC 68462063729",
  "Oral pill NDC 68462064693", "Oral pill NDC 68462065629", "Oral pill NDC 68462065690", "Oral pill NDC 68462065729",
  "Oral pill NDC 68462065790", "Oral pill NDC 68462067295", "Oral pill NDC 68462071929", "Oral pill NDC 68462072029",
  "Oral pill NDC 68462073129", "Oral pill NDC 68462073329", "Oral pill NDC 68462084929", "Oral pill NDC 68462085229",
  "Oral pill NDC 68788632502", "Oral pill NDC 68788683202", "Oral pill NDC 68788742902", "Oral pill NDC 68788789402",
  "Oral pill NDC 68788811302", "Oral pill NDC 68788844202", "Oral pill NDC 69238103107", "Oral pill NDC 69238153106",
  "Oral pill NDC 69238155106", "Oral pill NDC 69238155406", "Oral pill NDC 69238158103", "Oral pill NDC 69238158203",
  "Oral pill NDC 69238158306", "Oral pill NDC 69238160706", "Oral pill NDC 69238168603", "Oral pill NDC 70518084200",
  "Oral pill NDC 70518421100", "Oral pill NDC 70700010185", "Oral pill NDC 70700011385", "Oral pill NDC 70700011485",
  "Oral pill NDC 70700011585", "Oral pill NDC 70700011685", "Oral pill NDC 70700011787", "Oral pill NDC 70700011885",
  "Oral pill NDC 70700011985", "Oral pill NDC 70700012085", "Oral pill NDC 70700012185", "Oral pill NDC 70700012285",
  "Oral pill NDC 70700012387", "Oral pill NDC 70700012487", "Oral pill NDC 70700015285", "Oral pill NDC 70700020693",
  "Oral pill NDC 70700020793", "Oral pill NDC 70700020888", "Oral pill NDC 71205014428", "Oral pill NDC 71205017028",
  "Oral pill NDC 71205019128", "Oral pill NDC 71205028728", "Oral pill NDC 71205052628", "Oral pill NDC 71205068528",
  "Oral pill NDC 71205074628", "Oral pill NDC 71205080328", "Oral pill NDC 71225013001", "Oral pill NDC 72189021528",
  "Oral pill NDC 72789043479", "Oral pill NDC 72789043579", "Oral pill NDC 72789043979", "Oral pill NDC 72789045079",
  "Oral pill NDC 75834011529", "Oral pill NDC 75834011584", "Oral pill NDC 75834011629", "Oral pill NDC 75834011684",
  "Oral pill NDC 75834012929", "Oral pill NDC 75834012990", "Oral pill NDC 75834013029", "Oral pill NDC 75834013090",
  "Oral pill NDC 75854060202", "Oral pill NDC 75854060203", "Oral pill NDC 75854060228", "Oral pill NDC 75907007432",
  "Oral pill NDC 75907007532", "Oral pill NDC 75907007855", "Oral pill NDC 75907007955", "Oral pill NDC 75907008128",
  "Oral pill NDC 75907008162", "Oral pill NDC 75907008228", "Oral pill NDC 75907008262", "Oral pill NDC 75907008321",
  "Oral pill NDC 75907008363", "Oral pill NDC 75907008421", "Oral pill NDC 75907008463", "Oral pill NDC 75907008528",
  "Oral pill NDC 75907008532", "Oral pill NDC 75907008628", "Oral pill NDC 75907008632", "Oral pill NDC 75907008728",
  "Oral pill NDC 75907008762", "Oral pill NDC 75907008955", "Oral pill NDC 75907009055", "Oral pill NDC 75907009128",
  "Oral pill NDC 75907009162", "Oral pill NDC 79929000307", "Oral pill NDC 79929000407", "Oral pill NDC 79929000507",
  "Oral pill NDC 79929000607", "Oral pill NDC 79929000707", "Oral pill NDC 79929000807", "Oral pill NDC 79929000907",
  "Oral pill NDC 79929001507", "Oral pill NDC 79929001907", "Oral pill NDC 79929002007", "Oral pill NDC 82804009628",
  "Oral pill NDC 82804015828", "Oral pill NDC 82804017221", "Oral pill NDC 82804017528"
}

// Patch.
code "Z30.016 Encounter for initial prescription of transdermal patch hormonal contraceptive device": 'Z30.016' from "ICD10CM"
code "Z30.45 Encounter for surveillance of transdermal patch hormonal contraceptive device": 'Z30.45' from "ICD10CM"
code "HCPCS J7304": 'J7304' from "HCPCS"
code "Patch NDC 00378334032": '00378334032' from "NDC"
code "Patch NDC 00378334053": '00378334053' from "NDC"
code "Patch NDC 42291093003": '42291093003' from "NDC"
code "Patch NDC 50090168300": '50090168300' from "NDC"
code "Patch NDC 65162035803": '65162035803' from "NDC"
code "Patch NDC 69238152103": '69238152103' from "NDC"
code "Patch NDC 70710119003": '70710119003' from "NDC"
code "Patch NDC 70771177703": '70771177703' from "NDC"
code "Patch NDC 71671010001": '71671010001' from "NDC"
code "Patch NDC 71671010003": '71671010003' from "NDC"
code "Patch NDC 72162222001": '72162222001' from "NDC"
concept "Patch": {
  "Z30.016 Encounter for initial prescription of transdermal patch hormonal contraceptive device",
  "Z30.45 Encounter for surveillance of transdermal patch hormonal contraceptive device",
  "HCPCS J7304",
  "Patch NDC 00378334032",
  "Patch NDC 00378334053",
  "Patch NDC 42291093003",
  "Patch NDC 50090168300",
  "Patch NDC 65162035803",
  "Patch NDC 69238152103",
  "Patch NDC 70710119003",
  "Patch NDC 70771177703",
  "Patch NDC 71671010001",
  "Patch NDC 71671010003",
  "Patch NDC 72162222001"
}

// Vaginal ring.
code "Z30.015 Encounter for initial prescription of vaginal ring hormonal contraceptive": 'Z30.015' from "ICD10CM"
code "Z30.44 Encounter for surveillance of vaginal ring hormonal contraceptive device": 'Z30.44' from "ICD10CM"
code "HCPCS J7294": 'J7294' from "HCPCS"
code "HCPCS J7295": 'J7295' from "HCPCS"
code "Vaginal ring NDC 00052027303": '00052027303' from "NDC"
code "Vaginal ring NDC 00093767902": '00093767902' from "NDC"
code "Vaginal ring NDC 16714002903": '16714002903' from "NDC"
code "Vaginal ring NDC 42291047803": '42291047803' from "NDC"
code "Vaginal ring NDC 50090100800": '50090100800' from "NDC"
code "Vaginal ring NDC 50090561100": '50090561100' from "NDC"
code "Vaginal ring NDC 50261031301": '50261031301' from "NDC"
code "Vaginal ring NDC 59212014603": '59212014603' from "NDC"
code "Vaginal ring NDC 65162046935": '65162046935' from "NDC"
code "Vaginal ring NDC 66993060536": '66993060536' from "NDC"
code "Vaginal ring NDC 68308075201": '68308075201' from "NDC"
code "Vaginal ring NDC 78206014603": '78206014603' from "NDC"
concept "Vaginal ring": {
  "Z30.015 Encounter for initial prescription of vaginal ring hormonal contraceptive",
  "Z30.44 Encounter for surveillance of vaginal ring hormonal contraceptive device",
  "HCPCS J7294",
  "HCPCS J7295",
  "Vaginal ring NDC 00052027303",
  "Vaginal ring NDC 00093767902",
  "Vaginal ring NDC 16714002903",
  "Vaginal ring NDC 42291047803",
  "Vaginal ring NDC 50090100800",
  "Vaginal ring NDC 50090561100",
  "Vaginal ring NDC 50261031301",
  "Vaginal ring NDC 59212014603",
  "Vaginal ring NDC 65162046935",
  "Vaginal ring NDC 66993060536",
  "Vaginal ring NDC 68308075201",
  "Vaginal ring NDC 78206014603"
}

// Provision of an IUD or implant. The surveillance and complication codes above are not in this list.
concept "Long-acting reversible contraception": {
  "Z30.014 Encounter for initial prescription of intrauterine contraceptive device",
  "Z30.017 Encounter for initial prescription of implantable subdermal contraceptive",
  "Z30.430 Encounter for insertion of intrauterine contraceptive device",
  "Z30.433 Encounter for removal and reinsertion of intrauterine contraceptive device",
  "0JHD0HZ Insertion of Contraceptive Device into Right Upper Arm Subcutaneous Tissue and Fascia, Open Approach",
  "0JHD3HZ Insertion of Contraceptive Device into Right Upper Arm Subcutaneous Tissue and Fascia, Percutaneous Approach",
  "0JHF0HZ Insertion of Contraceptive Device into Left Upper Arm Subcutaneous Tissue and Fascia, Open Approach",
  "0JHF3HZ Insertion of Contraceptive Device into Left Upper Arm Subcutaneous Tissue and Fascia, Percutaneous Approach",
  "0JHG0HZ Insertion of Contraceptive Device into Right Lower Arm Subcutaneous Tissue and Fascia, Open Approach",
  "0JHG3HZ Insertion of Contraceptive Device into Right Lower Arm Subcutaneous Tissue and Fascia, Percutaneous Approach",
  "0JHH0HZ Insertion of Contraceptive Device into Left Lower Arm Subcutaneous Tissue and Fascia, Open Approach",
  "0JHH3HZ Insertion of Contraceptive Device into Left Lower Arm Subcutaneous Tissue and Fascia, Percutaneous Approach",
  "0UH90HZ Insertion of Contraceptive Device into Uterus, Open Approach",
  "0UH97HZ Insertion of Contraceptive Device into Uterus, Via Natural or Artificial Opening",
  "0UH98HZ Insertion of Contraceptive Device into Uterus, Via Natural or Artificial Opening Endoscopic",
  "0UHC7HZ Insertion of Contraceptive Device into Cervix, Via Natural or Artificial Opening",
  "0UHC8HZ Insertion of Contraceptive Device into Cervix, Via Natural or Artificial Opening Endoscopic",
  "CPT 11981",
  "CPT 11983",
  "CPT 58300",
  "HCPCS J7296",
  "HCPCS J7297",
  "HCPCS J7298",
  "HCPCS J7300",
  "HCPCS J7301",
  "HCPCS J7306",
  "HCPCS J7307",
  "HCPCS S4981",
  "HCPCS S4989",
  "IUD NDC 00023585801",
  "Implant NDC 00052433001",
  "IUD NDC 50419042101",
  "IUD NDC 50419042201",
  "IUD NDC 50419042208",
  "IUD NDC 50419042271",
  "IUD NDC 50419042301",
  "IUD NDC 50419042308",
  "IUD NDC 50419042401",
  "IUD NDC 50419042408",
  "IUD NDC 50419042471",
  "IUD NDC 59365512801",
  "Implant NDC 78206014501"
}

parameter "Measurement Period" Interval<DateTime>

context Patient

define "Initial Population":
  Patient.gender = 'female'
    and ("Age 15 To 20" or "Age 21 To 44")
    and "Continuously Enrolled"

define "Denominator":
  "Initial Population"

define "Denominator Exclusions":
  "Infecund In The Year"
    or "Live Birth In The Last Three Months"
    or "Still Pregnant At End Of Year"

// Rate 1.
define "Numerator 1":
  exists ("Services In The Year" Service where "Is Most Or Moderately Effective"(Service.code))

// Rate 2.
define "Numerator 2":
  exists ("Services In The Year" Service where "Is In"(Service.code, "Long-acting reversible contraception"))

// A service belongs to the year in which it started.
define "Services In The Year":
  "All Services" Service
    where (start of Service.dates) in day of "Measurement Period Dates"

// ---- Not at risk of unintended pregnancy ----

define "Infecund In The Year":
  exists ("Services In The Year" Service where "Is In"(Service.code, "Infecund"))

define "Live Birth In The Last Three Months":
  exists (({ "First Delivery Date", "Second Delivery Date" }) Delivered
    where Delivered after day of date from (end of "Measurement Period" - 3 months))

// Any outcome in the year ends the pregnancy, whichever claim came first.
define "Still Pregnant At End Of Year":
  exists ("Services In The Year" Service where "Is In"(Service.code, "Pregnancy"))
    and not exists "Live Birth Dates"
    and not exists ("Services In The Year" Service where "Is In"(Service.code, "Pregnancy without a live birth"))

// ---- Delivery dates ----

define "Live Birth Dates":
  "Live Birth Claims" Birth
    where Birth.birthDate in day of "Measurement Period Dates"
    return Birth.birthDate

define "Delivery Procedure Dates":
  "Live Birth Claims" Birth
    where Birth.procedureDate in day of "Measurement Period Dates"
    return Birth.procedureDate

define "First Delivery Date":
  "Delivery Date"(Min("Live Birth Dates"))

// Live birth codes are repeated on later claims. A date 180 days or more after the first delivery
// is a new one. A third in the same year is not looked for.
define "Second Delivery Date":
  "Delivery Date"(Min(("Live Birth Dates" Birth
    where Birth on or after day of ("First Delivery Date" + 180 days))))

// Codes less than 180 days apart belong to one delivery. The date of the delivery procedure on any
// of its claims is the delivery date. Without one, it is the first day of the earliest claim.
define function "Delivery Date"(earliest Date):
  if earliest is null then null as Date
    else Coalesce(
      Min(("Delivery Procedure Dates" Procedure
        where Procedure in day of Interval[earliest, earliest + 179 days])),
      earliest)

// ---- Continuous enrollment ----

define "Enrolled Spans In The Year":
  "Enrolled Spans" Span
    where Span overlaps day of "Measurement Period Dates"
    return Span intersect "Measurement Period Dates"

// Enrolled on the last day of the year, with at most one gap, of at most 45 days.
define "Continuously Enrolled":
  exists ("Enrolled Spans In The Year" Span where end of Span same day as end of "Measurement Period Dates")
    and "Number Of Gaps" <= 1
    and "Days Not Enrolled" <= 45

// Every span that does not start on the first day of the year has a gap before it.
define "Number Of Gaps":
  Count(("Enrolled Spans In The Year" Span where start of Span after day of start of "Measurement Period Dates"))

define "Days Not Enrolled":
  "Number Of Days"("Measurement Period Dates")
    - Sum(("Enrolled Spans In The Year" Span return all "Number Of Days"(Span)))

define function "Number Of Days"(span Interval<Date>):
  (difference in days between start of span and end of span) + 1

// ---- Reading claims ----

define "Measurement Period Dates":
  Interval[date from start of "Measurement Period", date from end of "Measurement Period"]

// Paid, pending and denied claims all count. Claims that were cancelled or entered in error do not.
define "Claims":
  [ExplanationOfBenefit] Claim
    where Claim.status = 'active'
      and Claim.use = 'claim'
    return all Claim

// Every diagnosis, procedure and drug on a claim, with the days it can belong to. "dated" is true
// when the code has a date of its own; otherwise it has only the dates of the whole claim.
define function "Services"(claim FHIR.ExplanationOfBenefit):
  (claim.diagnosis Diagnosis
    return Tuple {
      code: Diagnosis.diagnosis as FHIR.CodeableConcept,
      dated: false,
      dates: "Claim Days"(claim) })
  union (claim.procedure Procedure
    return Tuple {
      code: Procedure.procedure as FHIR.CodeableConcept,
      dated: Procedure.date is not null,
      dates: if Procedure.date is null then "Claim Days"(claim)
        else Interval[date from Procedure.date.value, date from Procedure.date.value] })
  union (claim.item Line
    return Tuple {
      code: Line.productOrService,
      dated: "First Day"(Line) is not null,
      dates: "Line Days"(claim, Line) })
  // The drugs in a compound, and a drug code under a procedure line.
  union flatten (claim.item Line
    where exists Line.detail
    return all (Line.detail Detail
      return Tuple {
        code: Detail.productOrService,
        dated: "First Day"(Line) is not null,
        dates: "Line Days"(claim, Line) }))

define "Claims With Services":
  "Claims" Claim
    return all Tuple { claim: Claim, services: "Services"(Claim) }

// A claim with no codes is left out, so that it cannot hide the others.
define "All Services":
  flatten ("Claims With Services" Billed
    where Billed.services is not null
    return all Billed.services)

// "Is any of these codes in the list?" The second part is for a code whose system address starts with
// https (see the next function). It goes through the list code by code, so it looks only at such codes.
define function "Is In"(claimed FHIR.CodeableConcept, listed Concept):
  claimed ~ listed
    or exists ((claimed.coding Coding
      where Coding.system.value = 'https://www.cms.gov/Medicare/Coding/HCPCSReleaseCodeSets') Billed
      where exists ((listed.codes Listed where Listed.code = Billed.code.value) SameCode
        where "Is Same Code System"(SameCode.system, Billed.system.value)))

// CARIN Blue Button writes the HCPCS code system address with https. Both forms are accepted.
define function "Is Same Code System"(listed String, claimed String):
  claimed = listed
    or (listed = 'http://www.cms.gov/Medicare/Coding/HCPCSReleaseCodeSets'
      and claimed = 'https://www.cms.gov/Medicare/Coding/HCPCSReleaseCodeSets')

define function "Claim Days"(claim FHIR.ExplanationOfBenefit):
  "Days Between"(
    Coalesce(
      date from claim.billablePeriod.start.value,
      Min((claim.item Line return "First Day"(Line)))),
    date from claim.billablePeriod."end".value
  )

define function "Line Days"(claim FHIR.ExplanationOfBenefit, line FHIR.ExplanationOfBenefit.Item):
  if "First Day"(line) is null then "Claim Days"(claim)
    else "Days Between"("First Day"(line), date from (line.serviced as FHIR.Period)."end".value)

define function "First Day"(line FHIR.ExplanationOfBenefit.Item):
  Coalesce(
    (line.serviced as FHIR.date).value,
    date from (line.serviced as FHIR.Period).start.value
  )

// Without an end, or with one before the start, the service is one day long.
define function "Days Between"(first Date, last Date):
  if first is null then null as Interval<Date>
    else if last is null or last before day of first then Interval[first, first]
    else Interval[first, last]

// Only a claim with a service that starts in the year can date a birth in the year.
define "Claims In The Year":
  "Claims With Services" Billed
    where exists (Billed.services Service where (start of Service.dates) in day of "Measurement Period Dates")
    return all Billed

// A delivery procedure that falls on one known day gives the delivery date. A diagnosis has no date
// of its own, and a line that covers several days does not say which one was the delivery. Without
// such a procedure, the first day of any live birth code on the claim is used. Both dates are null
// for a claim without a live birth code.
define "Live Birth Claims":
  "Claims In The Year" Billed
    let births: (Billed.services Service where "Is In"(Service.code, "Live birth") return all Service),
      procedureDate: Min((births Birth
        where Birth.dated
          and start of Birth.dates same day as end of Birth.dates
        return start of Birth.dates))
    return all Tuple {
      claim: Billed.claim,
      procedureDate: procedureDate,
      birthDate: Coalesce(procedureDate, Min((births Birth return start of Birth.dates))) }

define function "Is Most Or Moderately Effective"(code FHIR.CodeableConcept):
  "Is In"(code, "Sterilization")
    or "Is In"(code, "IUD")
    or "Is In"(code, "Implant")
    or "Is In"(code, "Injectable")
    or "Is In"(code, "Oral pill")
    or "Is In"(code, "Patch")
    or "Is In"(code, "Vaginal ring")

// ---- Enrollment ----

// Spans that touch or overlap are joined. An ended span may be recorded as cancelled.
define "Enrolled Spans":
  collapse (
    ([Coverage] Coverage
      where Coverage.status in { 'active', 'cancelled' }
        and Coverage.period.start.value is not null
      return "Days Between"(
        date from Coverage.period.start.value,
        Coalesce(date from Coverage.period."end".value, date from end of "Measurement Period")))
  )

// ---- Age groups the steward reports separately ----

define "Age At End Of Year":
  AgeInYearsAt(date from end of "Measurement Period")

define "Age 15 To 20":
  "Age At End Of Year" between 15 and 20

define "Age 21 To 44":
  "Age At End Of Year" between 21 and 44

// ---- Drug codes left out ----

// The steward lists these 285 drug codes too, and the logic does not use them. A package here may
// use a code only when the public terminology server finds it by lookup, and it does not find these.
// That does not make them old or wrong: most are the inner packs, such as one blister card or one
// ring, of packages that the current FDA directory lists. A claim that carries only one of them is missed.

// The server prints these 202 as the inner pack in its description of a package used above.
// Injectable (2):
//   24201015000 67457088700
// Oral pill (183):
//   00023586228 00093214028 00093330428 00093400028 00093532828 00093542328 00093603191 00093807328
//   00254203091 00254203291 00378655085 00378727285 00378727485 00378728085 00378728185 00378728285
//   00378728385 00378728485 00378728585 00378728685 00378728785 00378728885 00378729285 00378729385
//   00378729685 00378729785 00378729985 00378730085 00378730185 00378730385 00378730685 00378730785
//   00378730885 00480400028 00555900879 00555900980 00555901079 00555901279 00555901479 00555902079
//   00555903479 00555904379 00555904579 00555904979 00555905079 00555905179 00555906479 00555906679
//   00555913179 00603752101 00603752501 00603764201 00781407552 00781411052 16714015501 31722094528
//   42291055328 42291056528 42291059028 50102010000 50102010010 50102012000 50102012001 50102012010
//   50102012801 50102013000 50102013001 50102013010 50102015401 50102020001 50102020011 50102022021
//   50102022421 50102022821 50102023021 50102023101 50102023111 50102024021 50102025421 50102030001
//   50102030011 50419040301 50419040371 50419040701 50419040771 50419040901 50419040970 50458017628
//   50458017800 50458017828 50458025128 51285008782 51862002801 51862003601 51862004701 51862007201
//   51862009701 51862023801 51862025924 51862026001 51862028401 51862031801 51862047101 51862051001
//   51862054501 51862056401 51862088401 51862088601 52544005841 59651002928 59762159901 60219103106
//   65162055858 65862084828 65862084928 65862086494 65862086594 65862086694 65862088628 65862088728
//   65862089728 65862089828 65862089928 65862094087 65862094187 68180027571 68180049574 68180083274
//   68180083711 68180083811 68180084011 68180084174 68180085411 68180085711 68180086011 68180087511
//   68180088611 68180089211 68180089271 68180089311 68180089371 68180089411 68180090211 68180090271
//   68180090311 68180090411 68180091111 68462013279 68462030384 68462030584 68462030984 68462031884
//   68462038884 68462039484 68462041984 68462050384 68462050479 68462055684 68462056584 68462063784
//   68462064691 68462067291 68462071984 68462072084 68462073184 68462073384 68462084984 69238103106
//   69238158209 69238168606 70700012284 70700015284 70700020687 70700020787 70700020887 75834012984
//   75834013084 75907007428 75907007528 75907007828 75907007928 75907008928 75907009028
// Patch (9):
//   00378334016 00378334017 42291093001 65162035801 69238152101 70710119001 70771177701 71671010011
//   72162222002
// Vaginal ring (8):
//   00052027301 00093767901 16714002901 42291047811 59212014601 65162046932 66993060581 78206014601

// These 83 are not printed there.
// Injectable (1):
//   00247210801
// Oral pill (82):
//   00062141111 00254203391 00378719098 00378727785 00378729885 00430054014 00480347519 16714036601
//   31722046428 31722093428 35356025528 35356037028 50091219100 50102022401 50102024001 50419040201
//   50419040501 50458019428 51862000701 51862001201 51862004501 51862010001 51862010201 51862027901
//   51862029201 52544016541 52544029531 60505418301 63629266601 65162031658 65162055816 65862093521
//   65862093921 68180073971 68180083771 68180083871 68180084071 68180084311 68180084411 68180084471
//   68180084611 68180084811 68180085471 68180085771 68180086411 68180086471 68180086571 68180086611
//   68180086671 68180086871 68180087311 68180087371 68180087571 68180087611 68180087671 68180087711
//   68180087771 68180088211 68180088671 68180089111 68180089171 68180089471 68180090371 68180090471
//   68180091171 68462031684 68462065684 68462065784 68462085284 70700010184 70700011384 70700011484
//   70700011584 70700011684 70700011884 70700011984 70700012084 70700012184 73302078901 73302078902
//   73302078903 73302078906
