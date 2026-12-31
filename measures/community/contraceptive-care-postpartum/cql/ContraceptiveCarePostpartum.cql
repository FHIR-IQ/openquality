library ContraceptiveCarePostpartum version '0.1.0'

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

// ---- Code lists: tables CCP-A to CCP-D of the steward's 2025 code sets ----

// Delivery of a live birth (CCP-A).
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

// Miscarriage, ectopic pregnancy, stillbirth or induced abortion (CCP-B).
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

// Each population returns one claim for each delivery: the claim that dates the live birth.

define "Initial Population":
  "Live Births" Birth
    where Patient.gender = 'female'
      and ("Age 15 To 20" or "Age 21 To 44")
      and "Is Enrolled For 90 Days"(Birth.delivered)
    return Birth.claim

define "Denominator":
  "Initial Population"

define "Denominator Exclusions":
  "Live Births" Birth
    where "Is In The Last Three Months"(Birth.delivered)
      or exists ("Pregnancy Without A Live Birth Services" Service
        where (start of Service.dates) in day of Birth.episode)
    return Birth.claim

// Rate 1, within 3 days and within 90 days of delivery.
define "Numerator 1 Within 3 Days":
  "Live Births" Birth
    where "Received Most Or Moderately Effective"(Interval[Birth.delivered, Birth.delivered + 3 days])
    return Birth.claim

define "Numerator 1 Within 90 Days":
  "Live Births" Birth
    where "Received Most Or Moderately Effective"(Interval[Birth.delivered, Birth.delivered + 90 days])
    return Birth.claim

// Rate 2, within 3 days and within 90 days of delivery.
define "Numerator 2 Within 3 Days":
  "Live Births" Birth
    where "Received Long-Acting Reversible"(Interval[Birth.delivered, Birth.delivered + 3 days])
    return Birth.claim

define "Numerator 2 Within 90 Days":
  "Live Births" Birth
    where "Received Long-Acting Reversible"(Interval[Birth.delivered, Birth.delivered + 90 days])
    return Birth.claim

// ---- Deliveries ----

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
// is a new one. A third could only fall in the last week of the year, where it would be excluded.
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

// The claim that shows the birth on the delivery date. If there are several, the lowest id is used.
define function "Delivery Claim"(delivered Date):
  First(("Live Birth Claims" Birth
    where Birth.birthDate same day as delivered
    return all Tuple { claim: Birth.claim, id: Birth.claim.id.value }
    sort by id)).claim

// The steward's program gives every claim in the year to a delivery: those from day 180 on to the
// second delivery if there is one, and all others to the first.
define "Live Births":
  (({ "First Delivery Date" }) Delivered
    where Delivered is not null
    return Tuple {
      claim: "Delivery Claim"(Delivered),
      delivered: Delivered,
      episode: Interval[
        start of "Measurement Period Dates",
        if "Second Delivery Date" is null then end of "Measurement Period Dates"
          else Delivered + 179 days] })
  union (({ "Second Delivery Date" }) Delivered
    where Delivered is not null
    return Tuple {
      claim: "Delivery Claim"(Delivered),
      delivered: Delivered,
      episode: Interval["First Delivery Date" + 180 days, end of "Measurement Period Dates"] })

define function "Is In The Last Three Months"(delivered Date):
  delivered after day of date from (end of "Measurement Period" - 3 months)

// No gap is allowed from delivery to day 90, or to the end of the year if that comes first.
define function "Is Enrolled For 90 Days"(delivered Date):
  exists ("Enrolled Spans" Span
    where delivered in day of Span
      and Min({ delivered + 90 days, end of "Measurement Period Dates" }) in day of Span)

// ---- Contraception after delivery ----

// The day of delivery is day 0. A code that has only its claim's dates counts when any day of the
// claim is in the window, so that care given during the delivery stay is not lost.
define function "Received Most Or Moderately Effective"(window Interval<Date>):
  exists ("Most Or Moderately Effective Services" Service
    where Service.dates overlaps day of window)

define function "Received Long-Acting Reversible"(window Interval<Date>):
  exists ("Long-Acting Reversible Services" Service
    where Service.dates overlaps day of window)

// Every delivery is in the year, so no other service can be within 90 days after one.
define "Services In The Year Or 90 Days After":
  "All Services" Service
    where Service.dates overlaps day of Interval[start of "Measurement Period Dates", end of "Measurement Period Dates" + 90 days]
    return all Service

define "Most Or Moderately Effective Services":
  "Services In The Year Or 90 Days After" Service
    where "Is Most Or Moderately Effective"(Service.code)
    return all Service

define "Long-Acting Reversible Services":
  "Services In The Year Or 90 Days After" Service
    where "Is In"(Service.code, "Long-acting reversible contraception")
    return all Service

define "Pregnancy Without A Live Birth Services":
  "Services In The Year Or 90 Days After" Service
    where "Is In"(Service.code, "Pregnancy without a live birth")
    return all Service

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
