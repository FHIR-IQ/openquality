library PatientSafetyIndicators90 version '0.1.0'

// The ten patient safety indicators that make up CMS PSI 90, read from Medicare inpatient claims.
// Each indicator is one group: the discharges at risk, those left out, and those with the event.
// The composite itself needs national reference rates and weights, and is not computed here.
using FHIR version '4.0.1'

include FHIRHelpers version '4.4.000' called FHIRHelpers
include MedicareClaims version '0.1.0' called Claims

parameter "Measurement Period" Interval<DateTime>

context Patient

// ---- Discharges. Each population is a list of hospital stays, one claim for each. ----

define "Initial Population":
  Claims."Acute Care Stays" Stay
    where Claims."Discharge Date"(Stay) in day of "Performance Period"
      and "Is Paid Under The Inpatient Prospective Payment System"(Stay)
      and not ('30' in Claims."Discharge Status Codes"(Stay))
      and CalculateAgeInYearsAt(Patient.birthDate.value, Claims."Admission Date"(Stay)) >= 18
      and Claims."Covers"(Claims."Enrolled Periods"('Part A'), "Day Of Discharge"(Stay))
      and not Claims."Covers"(Claims."Enrolled Periods"('Part C'), "Day Of Discharge"(Stay))

define "Performance Period":
  Interval[date from start of "Measurement Period", date from end of "Measurement Period"]

define function "Day Of Discharge"(stay FHIR.ExplanationOfBenefit):
  Interval[Claims."Discharge Date"(stay), Claims."Discharge Date"(stay)]

// Critical access hospitals report no present-on-admission codes, so only 0001 to 0879 is left.
define function "Is Paid Under The Inpatient Prospective Payment System"(stay FHIR.ExplanationOfBenefit):
  exists (
    (Claims."Certification Numbers"(stay)) Number
      where Matches(Number, '^[0-9A-Z][0-9]{5}$')
        and Substring(Number, 2) >= '0001'
        and Substring(Number, 2) <= '0879'
  )

define "Medical And Surgical Discharges":
  "Initial Population" Stay
    where "Is Surgical"(Stay)
      or exists ("MS-DRG"(Stay) intersect "Medical MS-DRGs")

define "Surgical Discharges With An Operating Room Procedure":
  "Initial Population" Stay
    where "Is Surgical"(Stay)
      and exists "Operating Room Procedure Entries"(Stay)

define "Elective Surgical Discharges With An Operating Room Procedure":
  "Surgical Discharges With An Operating Room Procedure" Stay
    where '3' in "Claim Codes"(Stay, 'admtype', 'https://www.nubc.org/CodeSystem/PriorityTypeOfAdmitOrVisit')

define function "Is Surgical"(stay FHIR.ExplanationOfBenefit):
  exists ("MS-DRG"(stay) intersect "Surgical MS-DRGs")

// ---- Left out of every indicator ----

define function "Is Excluded From Every Indicator"(stay FHIR.ExplanationOfBenefit):
  "Any Listed"(Claims."Principal Diagnosis Codes"(stay), "Pregnancy And Childbirth Principal Diagnoses")
    or "Any Listed"(Claims."Principal Diagnosis Codes"(stay), "Newborn Principal Diagnoses")
    or not exists Claims."Principal Diagnosis Codes"(stay)
    or '999' in "MS-DRG"(stay)
    or "Sex Is Missing"
    or "Has Contradictory Death Information"(stay)

define "Sex Is Missing":
  Patient.gender is null
    or not (Patient.gender.value in { 'male', 'female' })

define function "Has Contradictory Death Information"(stay FHIR.ExplanationOfBenefit):
  Coalesce("Recorded Date Of Death" before day of Claims."Admission Date"(stay), false)
    or ( Coalesce("Recorded Date Of Death" before day of Claims."Discharge Date"(stay), false)
      and not ('20' in Claims."Discharge Status Codes"(stay)) )
    or ( '20' in Claims."Discharge Status Codes"(stay)
      and exists (
        Claims."Inpatient Claims" Later
          where Later.id != stay.id
            and Claims."Discharge Date"(Later) after day of Claims."Discharge Date"(stay)
      ) )

define "Recorded Date Of Death":
  date from (Patient.deceased as FHIR.dateTime).value

// ---- PSI 03: pressure ulcer ----

define "PSI 03 Denominator":
  "Medical And Surgical Discharges"

define "PSI 03 Denominator Exclusions":
  "PSI 03 Denominator" Stay
    where "Is Excluded From Every Indicator"(Stay)
      or "Length Of Stay"(Stay) < 3
      or exists ("All Diagnoses"(Stay) intersect "Severe Burns")
      or exists ("All Diagnoses"(Stay) intersect "Exfoliative Skin Disorders")
      or exists ("Pressure Ulcer Sites" Site
        where exists (Claims."Principal Diagnosis Codes"(Stay) intersect Site.onArrival)
          and exists ("Secondary Diagnoses Not Present On Admission"(Stay) intersect Site.acquired))
      or not exists ("Pressure Ulcer Sites" Site where not "Had Deep Injury On Admission"(Stay, Site.deepInjury))

define "PSI 03 Numerator":
  ("PSI 03 Denominator" except "PSI 03 Denominator Exclusions") Stay
    where exists ("Secondary Diagnoses Not Present On Admission"(Stay) intersect "Pressure Ulcers Of Unspecified Site")
      or exists ("Pressure Ulcer Sites" Site
        where exists ("Secondary Diagnoses Not Present On Admission"(Stay) intersect Site.acquired)
          and not "Had Deep Injury On Admission"(Stay, Site.deepInjury))

define function "Had Deep Injury On Admission"(stay FHIR.ExplanationOfBenefit, deepInjury List<String>):
  exists ( "Secondary Diagnoses Present On Admission"(stay) intersect deepInjury )

// ---- PSI 06: iatrogenic pneumothorax ----

define "PSI 06 Denominator":
  "Medical And Surgical Discharges"

define "PSI 06 Denominator Exclusions":
  "PSI 06 Denominator" Stay
    where "Is Excluded From Every Indicator"(Stay)
      or exists ("Principal Or Present On Admission"(Stay) intersect "Other Pneumothorax")
      or exists ("All Diagnoses"(Stay) intersect "Chest Trauma")
      or exists ("All Diagnoses"(Stay) intersect "Pleural Effusion")
      or "Any Listed"("Procedure Codes"(Stay), "Chest Surgery")
      or "Any Listed"("Procedure Codes"(Stay), "Heart Procedures Through The Pleura")

define "PSI 06 Numerator":
  ("PSI 06 Denominator" except "PSI 06 Denominator Exclusions") Stay
    where exists ("Secondary Diagnoses"(Stay) intersect "Iatrogenic Pneumothorax")

// ---- PSI 08: fracture from a fall in the hospital ----

define "PSI 08 Denominator":
  "Medical And Surgical Discharges"

define "PSI 08 Denominator Exclusions":
  "PSI 08 Denominator" Stay
    where "Is Excluded From Every Indicator"(Stay)
      or "Any Listed"("Principal Or Present On Admission"(Stay), "Fractures")
      or exists ("All Diagnoses"(Stay) intersect "Fractures Around A Joint Prosthesis")

define "PSI 08 Numerator":
  ("PSI 08 Denominator" except "PSI 08 Denominator Exclusions") Stay
    where "Any Listed"("Secondary Diagnoses"(Stay), "Fractures")

// ---- PSI 09: hemorrhage or hematoma after surgery ----

define "PSI 09 Denominator":
  "Surgical Discharges With An Operating Room Procedure"

define "PSI 09 Denominator Exclusions":
  "PSI 09 Denominator" Stay
    where "Is Excluded From Every Indicator"(Stay)
      or exists ("Principal Or Present On Admission"(Stay) intersect "Hemorrhage Or Hematoma After A Procedure")
      or not exists (("Operating Room Procedure Entries"(Stay)) Entry
        where not "Is Listed"(Entry.code, "Treatments Of Hemorrhage Or Hematoma"))
      or "First Treatment Of Hemorrhage Date"(Stay) before day of "First Operating Room Date"(Stay)
      or exists ("All Diagnoses"(Stay) intersect "Coagulation Disorders")
      or exists ("Principal Or Present On Admission"(Stay) intersect "Bleeding From Medication")
      or exists (("Procedures"(Stay)) Entry
        where Entry.code in "Thrombolytic Administration"
          and Entry.performed on or before day of "First Treatment Of Hemorrhage Date"(Stay))

define "PSI 09 Numerator":
  ("PSI 09 Denominator" except "PSI 09 Denominator Exclusions") Stay
    where exists ("Secondary Diagnoses"(Stay) intersect "Hemorrhage Or Hematoma After A Procedure")
      and "Any Listed"("Procedure Codes"(Stay), "Treatments Of Hemorrhage Or Hematoma")

define function "First Treatment Of Hemorrhage Date"(stay FHIR.ExplanationOfBenefit):
  Min(("Procedures"(stay)) Entry
    where "Is Listed"(Entry.code, "Treatments Of Hemorrhage Or Hematoma")
    return Entry.performed)

// ---- PSI 10: acute kidney injury with dialysis after surgery ----

define "PSI 10 Denominator":
  "Elective Surgical Discharges With An Operating Room Procedure"

define "PSI 10 Denominator Exclusions":
  "PSI 10 Denominator" Stay
    where "Is Excluded From Every Indicator"(Stay)
      or exists ("Principal Or Present On Admission"(Stay) intersect "Acute Kidney Failure")
      or "Was Done By The First Operating Room Day"(Stay, "Dialysis")
      or "Was Done By The First Operating Room Day"(Stay, "Dialysis Access")
      or exists ("Principal Or Present On Admission"(Stay) intersect "Cardiac Arrest")
      or exists ("Principal Or Present On Admission"(Stay) intersect "Severe Heart Rhythm Disorders")
      or exists ("Principal Or Present On Admission"(Stay) intersect "Shock")
      or exists ("Principal Or Present On Admission"(Stay) intersect "Kidney Disease Stage 5")
      or exists (Claims."Principal Diagnosis Codes"(Stay) intersect "Urinary Tract Obstruction")
      or ( exists ("Principal Or Present On Admission"(Stay) intersect "Single Kidney")
        and exists ("Procedure Codes"(Stay) intersect "Kidney Removal") )

define "PSI 10 Numerator":
  ("PSI 10 Denominator" except "PSI 10 Denominator Exclusions") Stay
    where exists ("Secondary Diagnoses"(Stay) intersect "Acute Kidney Failure")
      and exists ("Procedure Codes"(Stay) intersect "Dialysis")

// ---- PSI 11: respiratory failure after surgery ----

define "PSI 11 Denominator":
  "Elective Surgical Discharges With An Operating Room Procedure"

define "PSI 11 Denominator Exclusions":
  "PSI 11 Denominator" Stay
    where "Is Excluded From Every Indicator"(Stay)
      or exists ("Principal Or Present On Admission"(Stay) intersect "Acute Respiratory Failure")
      or exists ("Principal Or Present On Admission"(Stay) intersect "End Stage Heart Failure")
      or exists ("Principal Or Present On Admission"(Stay) intersect "Tracheostomy Status Or Complication")
      or not exists (("Operating Room Procedure Entries"(Stay)) Entry where not (Entry.code in "Tracheostomy"))
      or exists (("Procedures"(Stay)) Entry
        where Entry.code in "Tracheostomy"
          and Entry.performed before day of "First Operating Room Date"(Stay))
      or exists ("All Diagnoses"(Stay) intersect "Malignant Hyperthermia")
      or exists ("Principal Or Present On Admission"(Stay) intersect "Neuromuscular Disorders")
      or exists ("Principal Or Present On Admission"(Stay) intersect "Degenerative Neurological Disorders")
      or "Any Listed"("Procedure Codes"(Stay), "Airway And Face Surgery")
      or exists ("Procedure Codes"(Stay) intersect "Esophageal Surgery")
      or exists ("Procedure Codes"(Stay) intersect "Lung Cancer Surgery")
      or exists ("Procedure Codes"(Stay) intersect "Lung Or Heart Transplant")
      or "Is In The Respiratory Category"(Stay)

define "PSI 11 Numerator":
  ("PSI 11 Denominator" except "PSI 11 Denominator Exclusions") Stay
    where exists ("Secondary Diagnoses"(Stay) intersect "Acute Respiratory Failure After A Procedure")
      or "Days From First Operating Room Day To Last"(Stay, "Ventilation Over 96 Hours") >= 0
      or "Days From First Operating Room Day To Last"(Stay, "Ventilation 24 To 96 Hours") >= 2
      or "Days From First Operating Room Day To Last"(Stay, "Intubation") >= 1

define function "Days From First Operating Room Day To Last"(stay FHIR.ExplanationOfBenefit, codes List<String>):
  difference in days between "First Operating Room Date"(stay)
    and Max(("Procedures"(stay)) Entry where Entry.code in codes return Entry.performed)

// Major diagnostic category 4. The principal diagnosis assigns the category, except that the MS-DRGs
// for multiple trauma and for HIV belong to categories of their own.
define function "Is In The Respiratory Category"(stay FHIR.ExplanationOfBenefit):
  "Any Listed"(Claims."Principal Diagnosis Codes"(stay), "Respiratory Principal Diagnoses")
    and not exists ("MS-DRG"(stay) intersect { '955', '956', '957', '958', '959', '969', '970' })

// ---- PSI 12: pulmonary embolism or deep vein thrombosis around surgery ----

define "PSI 12 Denominator":
  "Surgical Discharges With An Operating Room Procedure"

define "PSI 12 Denominator Exclusions":
  "PSI 12 Denominator" Stay
    where "Is Excluded From Every Indicator"(Stay)
      or exists ("Principal Or Present On Admission"(Stay) intersect "Proximal Deep Vein Thrombosis")
      or exists ("Principal Or Present On Admission"(Stay) intersect "Pulmonary Embolism")
      or exists ("Secondary Diagnoses"(Stay) intersect "Heparin-Induced Thrombocytopenia")
      or "Was Done By The First Operating Room Day"(Stay, "Vena Cava Interruption")
      or "Was Done By The First Operating Room Day"(Stay, "Lung Or Dialysis Access Clot Removal")
      or "First Operating Room Day Is Late"(Stay)
      or not exists (("Operating Room Procedure Entries"(Stay)) Entry
        where not (Entry.code in "Vena Cava Interruption")
          and not (Entry.code in "Lung Or Dialysis Access Clot Removal"))
      or exists ("Principal Or Present On Admission"(Stay) intersect "Acute Brain Or Spinal Injury")
      or exists ("Procedure Codes"(Stay) intersect "Extracorporeal Membrane Oxygenation")

define "PSI 12 Numerator":
  ("PSI 12 Denominator" except "PSI 12 Denominator Exclusions") Stay
    where exists ("Secondary Diagnoses"(Stay) intersect "Proximal Deep Vein Thrombosis")
      or exists ("Secondary Diagnoses"(Stay) intersect "Pulmonary Embolism")

// ---- PSI 13: sepsis after surgery ----

define "PSI 13 Denominator":
  "Elective Surgical Discharges With An Operating Room Procedure"

define "PSI 13 Denominator Exclusions":
  "PSI 13 Denominator" Stay
    where "Is Excluded From Every Indicator"(Stay)
      or exists ("Principal Or Present On Admission"(Stay) intersect "Sepsis")
      or "Any Listed"("Principal Or Present On Admission"(Stay), "Infections")
      or "First Operating Room Day Is Late"(Stay)

define "PSI 13 Numerator":
  ("PSI 13 Denominator" except "PSI 13 Denominator Exclusions") Stay
    where exists ("Secondary Diagnoses"(Stay) intersect "Sepsis")

// ---- PSI 14: abdominal wound that reopens after surgery ----

define "PSI 14 Denominator":
  "Initial Population" Stay
    where exists "Abdominal Surgery Entries"(Stay)

// The last repair must come after the first abdominal operation, whichever way that was done.
define "PSI 14 Denominator Exclusions":
  "PSI 14 Denominator" Stay
    where "Is Excluded From Every Indicator"(Stay)
      or "Length Of Stay"(Stay) < 2
      or exists ("Principal Or Present On Admission"(Stay) intersect "Internal Surgical Wound Disruption")
      or Max(("Procedures"(Stay)) Entry where Entry.code in "Abdominal Wall Repair" return Entry.performed)
        on or before day of Min(("Abdominal Surgery Entries"(Stay)) Entry return Entry.performed)

define "PSI 14 Numerator":
  ("PSI 14 Denominator" except "PSI 14 Denominator Exclusions") Stay
    where exists ("Procedure Codes"(Stay) intersect "Abdominal Wall Repair")
      and exists ("All Diagnoses"(Stay) intersect "Internal Surgical Wound Disruption")

define function "Abdominal Surgery Entries"(stay FHIR.ExplanationOfBenefit):
  ("Procedures"(stay)) Entry
    where "Is Listed"(Entry.code, "Open Abdominal Surgery")
      or "Is Listed"(Entry.code, "Abdominal Surgery Not Open")

// ---- PSI 15: accidental puncture or laceration in abdominal surgery ----

define "PSI 15 Denominator":
  "Medical And Surgical Discharges" Stay
    where exists "Abdominopelvic Procedure Entries"(Stay)

define "PSI 15 Denominator Exclusions":
  "PSI 15 Denominator" Stay
    where "Is Excluded From Every Indicator"(Stay)
      or "Lacks Abdominopelvic Procedure Dates"(Stay)
      or not exists ("Injured Organs" Organ
        where not exists ("Principal Or Present On Admission"(Stay) intersect Organ.injuries))

define "PSI 15 Numerator":
  ("PSI 15 Denominator" except "PSI 15 Denominator Exclusions") Stay
    where exists ("Injured Organs" Organ
      where exists ("Secondary Diagnoses"(Stay) intersect Organ.injuries)
        and not exists ("Principal Or Present On Admission"(Stay) intersect Organ.injuries)
        and exists (("Procedures"(Stay)) Entry
          where "Is Listed"(Entry.code, Organ.repairs)
            and difference in days between "First Abdominopelvic Procedure Date"(Stay) and Entry.performed between 1 and 30))

define function "Abdominopelvic Procedure Entries"(stay FHIR.ExplanationOfBenefit):
  ("Procedures"(stay)) Entry
    where "Is Listed"(Entry.code, "Abdominopelvic Procedures")

define function "First Abdominopelvic Procedure Date"(stay FHIR.ExplanationOfBenefit):
  Min(("Abdominopelvic Procedure Entries"(stay)) Entry return Entry.performed)

// No date at all, or several procedures of which only one has a date.
define function "Lacks Abdominopelvic Procedure Dates"(stay FHIR.ExplanationOfBenefit):
  not exists (("Abdominopelvic Procedure Entries"(stay)) Entry where Entry.performed is not null)
    or ( Count(("Abdominopelvic Procedure Entries"(stay)) Entry where Entry.performed is not null) = 1
      and exists (("Abdominopelvic Procedure Entries"(stay)) Entry where Entry.performed is null) )

define "Injured Organs":
  {
    Tuple { injuries: "Spleen Injuries", repairs: "Spleen Repairs" },
    Tuple { injuries: "Adrenal Gland Injuries", repairs: "Adrenal Gland Repairs" },
    Tuple { injuries: "Blood Vessel Injuries", repairs: "Blood Vessel Repairs" },
    Tuple { injuries: "Diaphragm Injuries", repairs: "Diaphragm Repairs" },
    Tuple { injuries: "Digestive Organ Injuries", repairs: "Digestive Organ Repairs" },
    Tuple { injuries: "Genitourinary Organ Injuries", repairs: "Genitourinary Organ Repairs" }
  }

// ---- Dates ----

// CMS starts the stay on the first day of the claim, which includes emergency and observation care
// in the same hospital in the three days before the admission.
define function "First Day Of Stay"(stay FHIR.ExplanationOfBenefit):
  Min({ Claims."Statement From Date"(stay), Claims."Admission Date"(stay) })

define function "Length Of Stay"(stay FHIR.ExplanationOfBenefit):
  difference in days between "First Day Of Stay"(stay) and Claims."Discharge Date"(stay)

define function "First Operating Room Date"(stay FHIR.ExplanationOfBenefit):
  Min(("Operating Room Procedure Entries"(stay)) Entry return Entry.performed)

define function "First Operating Room Day Is Late"(stay FHIR.ExplanationOfBenefit):
  difference in days between "First Day Of Stay"(stay) and "First Operating Room Date"(stay) >= 10

define function "Was Done By The First Operating Room Day"(stay FHIR.ExplanationOfBenefit, codes List<String>):
  exists (
    ("Procedures"(stay)) Entry
      where Entry.code in codes
        and Entry.performed on or before day of "First Operating Room Date"(stay)
  )

define function "Operating Room Procedure Entries"(stay FHIR.ExplanationOfBenefit):
  ("Procedures"(stay)) Entry
    where "Is Listed"(Entry.code, "Operating Room Procedures")

define function "Procedure Codes"(stay FHIR.ExplanationOfBenefit):
  Claims."Procedure Codes"(stay)

define function "All Diagnoses"(stay FHIR.ExplanationOfBenefit):
  Claims."Principal Diagnosis Codes"(stay) union "Secondary Diagnoses"(stay)

define function "Secondary Diagnoses Present On Admission"(stay FHIR.ExplanationOfBenefit):
  Claims."ICD-10-CM Codes"(("Secondary Diagnosis Entries"(stay)) Entry where "Is Present On Admission"(Entry))

// ---- Reading a claim: what MedicareClaims does not give ----

// A supporting-information entry of one category, such as the MS-DRG.
define function "Claim Codes"(stay FHIR.ExplanationOfBenefit, category String, codeSystem String):
  flatten (
    stay.supportingInfo Info
      where exists (Info.category.coding Coding
        where Coding.system.value = 'http://hl7.org/fhir/us/carin-bb/CodeSystem/C4BBSupportingInfoType'
          and Coding.code.value = category)
      return (Info.code.coding) Coding
        where Coding.system.value = codeSystem
        return Coding.code.value
  )

define function "MS-DRG"(stay FHIR.ExplanationOfBenefit):
  "Claim Codes"(stay, 'drg',
    'https://www.cms.gov/Medicare/Medicare-Fee-for-Service-Payment/AcuteInpatientPPS/MS-DRG-Classifications-and-Software')

// Every diagnosis on the claim except the principal one, the admitting one and the reason for the
// visit. The last two are not diagnoses of the stay, and carry no present-on-admission code.
define function "Secondary Diagnosis Entries"(stay FHIR.ExplanationOfBenefit):
  stay.diagnosis Diagnosis
    where not exists (
      (flatten (Diagnosis.type Type return (Type.coding Coding return Coding.code.value))) Kind
        where Kind in { 'principal', 'admitting', 'patientreasonforvisit' }
    )

// A diagnosis on the CMS exempt list counts as present whatever code the claim gives, because hospitals
// leave the code out for it. Any other diagnosis is present only with Y (present) or W (clinically
// undetermined). N, U, 1 and a missing code all mean not present.
define function "Is Present On Admission"(diagnosis FHIR.ExplanationOfBenefit.Diagnosis):
  exists (Claims."ICD-10-CM Codes"({ diagnosis }) intersect "Diagnoses Exempt From Present On Admission Reporting")
    or exists (
      diagnosis.onAdmission.coding Coding
        where Coding.system.value = 'https://www.cms.gov/Medicare/Medicare-Fee-for-Service-Payment/HospitalAcqCond/Coding'
          and Coding.code.value in { 'Y', 'W' }
    )

define function "Secondary Diagnoses"(stay FHIR.ExplanationOfBenefit):
  Claims."ICD-10-CM Codes"("Secondary Diagnosis Entries"(stay))

define function "Secondary Diagnoses Not Present On Admission"(stay FHIR.ExplanationOfBenefit):
  Claims."ICD-10-CM Codes"(("Secondary Diagnosis Entries"(stay)) Entry where not "Is Present On Admission"(Entry))

define function "Principal Or Present On Admission"(stay FHIR.ExplanationOfBenefit):
  Claims."Principal Diagnosis Codes"(stay)
    union Claims."ICD-10-CM Codes"(("Secondary Diagnosis Entries"(stay)) Entry where "Is Present On Admission"(Entry))

// Each ICD-10-PCS code with its date. The date is null when the claim does not give one.
define function "Procedures"(stay FHIR.ExplanationOfBenefit):
  flatten (
    stay.procedure Performed
      return ((Performed.procedure as FHIR.CodeableConcept).coding) Coding
        where Coding.system.value = 'http://www.cms.gov/Medicare/Coding/ICD10'
        return Tuple { code: Claims."Without Point"(Coding.code.value), performed: date from Performed.date.value }
  )

// ---- Code lists: CMS PSI 90 version 16 workbooks. The name CMS gives each list is above it. ----

// The long lists are kept as text: the shortest beginnings of codes that select exactly the codes CMS
// lists, with a space on both sides of each. ' 0DB ' stands for every code that begins with 0DB. An
// entry that ends in '=' stands for that one code only.
define function "Is Listed"(value String, listed String):
  PositionOf(' ' + value + '= ', listed) >= 0
    or exists (
      ({ 1, 2, 3, 4, 5, 6, 7 }) Size
        where Size <= Length(value)
          and PositionOf(' ' + Substring(value, 0, Size) + ' ', listed) >= 0
    )

define function "Any Listed"(codes List<String>, listed String):
  exists (codes Entry where "Is Listed"(Entry, listed))

// Codes of the lists below that the CMS present on admission exempt lists hold, fiscal years 2023 to 2025
// codes: icd-10-cm
define "Diagnoses Exempt From Present On Admission Reporting":
  {
    'Q600', 'Q602', 'Q606', 'Z430', 'Z905', 'Z930', 'Z9911', 'Z9912'
  }

// Appendix C, SURGI2R
define "Surgical MS-DRGs":
  {
    '001', '002', '003', '004', '005', '006', '007', '008', '010', '011', '012', '013', '019', '020', '021', '022',
    '023', '024', '025', '026', '027', '028', '029', '030', '031', '032', '033', '034', '035', '036', '037', '038',
    '039', '040', '041', '042', '113', '114', '115', '116', '117', '129', '130', '131', '132', '133', '134', '135',
    '136', '137', '138', '139', '140', '141', '142', '143', '144', '145', '163', '164', '165', '166', '167', '168',
    '173', '212', '215', '216', '217', '218', '219', '220', '221', '222', '223', '224', '225', '226', '227', '228',
    '229', '230', '231', '232', '233', '234', '235', '236', '239', '240', '241', '242', '243', '244', '245', '246',
    '247', '248', '249', '250', '251', '252', '253', '254', '255', '256', '257', '258', '259', '260', '261', '262',
    '263', '264', '265', '266', '267', '268', '269', '270', '271', '272', '273', '274', '275', '276', '277', '278',
    '279', '317', '319', '320', '321', '322', '323', '324', '325', '326', '327', '328', '329', '330', '331', '332',
    '333', '334', '335', '336', '337', '338', '339', '340', '341', '342', '343', '344', '345', '346', '347', '348',
    '349', '350', '351', '352', '353', '354', '355', '356', '357', '358', '397', '398', '399', '402', '405', '406',
    '407', '408', '409', '410', '411', '412', '413', '414', '415', '416', '417', '418', '419', '420', '421', '422',
    '423', '424', '425', '426', '427', '428', '429', '430', '447', '448', '450', '451', '453', '454', '455', '456',
    '457', '458', '459', '460', '461', '462', '463', '464', '465', '466', '467', '468', '469', '470', '471', '472',
    '473', '474', '475', '476', '477', '478', '479', '480', '481', '482', '483', '485', '486', '487', '488', '489',
    '492', '493', '494', '495', '496', '497', '498', '499', '500', '501', '502', '503', '504', '505', '506', '507',
    '508', '509', '510', '511', '512', '513', '514', '515', '516', '517', '518', '519', '520', '521', '522', '570',
    '571', '572', '573', '574', '575', '576', '577', '578', '579', '580', '581', '582', '583', '584', '585', '614',
    '615', '616', '617', '618', '619', '620', '621', '622', '623', '624', '625', '626', '627', '628', '629', '630',
    '650', '651', '652', '653', '654', '655', '656', '657', '658', '659', '660', '661', '662', '663', '664', '665',
    '666', '667', '668', '669', '670', '671', '672', '673', '674', '675', '707', '708', '709', '710', '711', '712',
    '713', '714', '715', '716', '717', '718', '734', '735', '736', '737', '738', '739', '740', '741', '742', '743',
    '744', '745', '746', '747', '748', '749', '750', '765', '766', '767', '768', '769', '770', '783', '784', '785',
    '786', '787', '788', '796', '797', '798', '799', '800', '801', '802', '803', '804', '817', '818', '819', '820',
    '821', '822', '823', '824', '825', '826', '827', '828', '829', '830', '850', '853', '854', '855', '856', '857',
    '858', '876', '901', '902', '903', '904', '905', '906', '907', '908', '909', '927', '928', '929', '939', '940',
    '941', '955', '956', '957', '958', '959', '969', '970', '981', '982', '983', '984', '985', '986', '987', '988',
    '989'
  }

// Appendix B, MEDIC2R
define "Medical MS-DRGs":
  {
    '014', '016', '017', '018', '052', '053', '054', '055', '056', '057', '058', '059', '060', '061', '062', '063',
    '064', '065', '066', '067', '068', '069', '070', '071', '072', '073', '074', '075', '076', '077', '078', '079',
    '080', '081', '082', '083', '084', '085', '086', '087', '088', '089', '090', '091', '092', '093', '094', '095',
    '096', '097', '098', '099', '100', '101', '102', '103', '121', '122', '123', '124', '125', '146', '147', '148',
    '149', '150', '151', '152', '153', '154', '155', '156', '157', '158', '159', '175', '176', '177', '178', '179',
    '180', '181', '182', '183', '184', '185', '186', '187', '188', '189', '190', '191', '192', '193', '194', '195',
    '196', '197', '198', '199', '200', '201', '202', '203', '204', '205', '206', '207', '208', '280', '281', '282',
    '283', '284', '285', '286', '287', '288', '289', '290', '291', '292', '293', '294', '295', '296', '297', '298',
    '299', '300', '301', '302', '303', '304', '305', '306', '307', '308', '309', '310', '311', '312', '313', '314',
    '315', '316', '368', '369', '370', '371', '372', '373', '374', '375', '376', '377', '378', '379', '380', '381',
    '382', '383', '384', '385', '386', '387', '388', '389', '390', '391', '392', '393', '394', '395', '432', '433',
    '434', '435', '436', '437', '438', '439', '440', '441', '442', '443', '444', '445', '446', '533', '534', '535',
    '536', '537', '538', '539', '540', '541', '542', '543', '544', '545', '546', '547', '548', '549', '550', '551',
    '552', '553', '554', '555', '556', '557', '558', '559', '560', '561', '562', '563', '564', '565', '566', '592',
    '593', '594', '595', '596', '597', '598', '599', '600', '601', '602', '603', '604', '605', '606', '607', '637',
    '638', '639', '640', '641', '642', '643', '644', '645', '682', '683', '684', '685', '686', '687', '688', '689',
    '690', '691', '692', '693', '694', '695', '696', '697', '698', '699', '700', '722', '723', '724', '725', '726',
    '727', '728', '729', '730', '754', '755', '756', '757', '758', '759', '760', '761', '774', '775', '776', '777',
    '778', '779', '780', '781', '782', '789', '790', '791', '792', '793', '794', '795', '805', '806', '807', '808',
    '809', '810', '811', '812', '813', '814', '815', '816', '831', '832', '833', '834', '835', '836', '837', '838',
    '839', '840', '841', '842', '843', '844', '845', '846', '847', '848', '849', '862', '863', '864', '865', '866',
    '867', '868', '869', '870', '871', '872', '880', '881', '882', '883', '884', '885', '886', '887', '894', '895',
    '896', '897', '913', '914', '915', '916', '917', '918', '919', '920', '921', '922', '923', '933', '934', '935',
    '945', '946', '947', '948', '949', '950', '951', '963', '964', '965', '974', '975', '976', '977'
  }

// Appendix A, ORPROC
define "Operating Room Procedures":
  ' 001 0050 0051 0052 0056 0057 0058 0059 005A 005B 005C 005D 005F0 005F4 005G0 005G4 005H0 005H4 005J0 005J4 
 005K0 005K4 005L0 005L4 005M0 005M4 005N0 005N4 005P0 005P4 005Q0 005Q4 005R0 005R4 005S0 005S4 005T 005W 005X 
 005Y 007 008 00900 009030 00903ZZ 00904 00910 00914 00920 00924 00930 00934 00940 00944 00950 00954 00960 
 009630 00963ZZ 00964 00970 009730 00973ZZ 00974 00980 009830 00983ZZ 00984 00990 009930 00993ZZ 00994 009A0 
 009A30 009A3ZZ 009A4 009B0 009B30 009B3ZZ 009B4 009C0 009C30 009C3ZZ 009C4 009D0 009D30 009D3ZZ 009D4 009F0 
 009F30 009F3ZZ 009F4 009G0 009G30 009G3ZZ 009G4 009H0 009H30 009H3ZZ 009H4 009J0 009J30 009J3ZZ 009J4 009K0 
 009K30 009K3ZZ 009K4 009L0 009L30 009L3ZZ 009L4 009M0 009M30 009M3ZZ 009M4 009N0 009N30 009N3ZZ 009N4 009P0 
 009P30 009P3ZZ 009P4 009Q0 009Q30 009Q3ZZ 009Q4 009R0 009R30 009R3ZZ 009R4 009S0 009S30 009S3ZZ 009S4 009T0 
 009T4 009U0 009U4 009W0 009W4 009X0 009X4 009Y0 009Y4 00B0 00B1 00B2 00B6 00B7 00B8 00B9 00BA 00BB 00BC 00BD 
 00BF0 00BF3ZZ 00BF4 00BG0 00BG3ZZ 00BG4 00BH0 00BH3ZZ 00BH4 00BJ0 00BJ3ZZ 00BJ4 00BK0 00BK3ZZ 00BK4 00BL0 
 00BL3ZZ 00BL4 00BM0 00BM3ZZ 00BM4 00BN0 00BN3ZZ 00BN4 00BP0 00BP3ZZ 00BP4 00BQ0 00BQ3ZZ 00BQ4 00BR0 00BR3ZZ 
 00BR4 00BS0 00BS3ZZ 00BS4 00BT 00BW 00BX 00BY 00C 00D 00F30 00F33 00F34 00F40 00F43 00F44 00F50 00F53 00F54 
 00F60 00F63 00F64 00FU 00H00 00H033Z 00H03M 00H03Y 00H04 00H60 00H633 00H63M 00H63Y 00H64 00HE0 00HE33 00HE3M 
 00HE3Y 00HE4 00HU0 00HU3M 00HU4 00HV0 00HV3M 00HV3Y 00HV4 00J00 00J04 00JE0 00JE4 00JU0 00JU4 00JV0 00JV4 00K00 
 00K03 00K04 00K7 00K8 00K9 00KA 00KB 00KC 00KD 00N 00P00 00P037 00P03J 00P03K 00P03M 00P04 00P60 00P63J 00P63M 
 00P64 00PE0 00PE37 00PE3M 00PE4 00PU0 00PU3J 00PU3M 00PU4 00PV0 00PV37 00PV3J 00PV3K 00PV3M 00PV4 00Q 00R 00S 
 00T 00U 00W00 00W030 00W032 00W033 00W037 00W03J 00W03K 00W03M 00W04 00W60 00W630 00W632 00W633 00W63J 00W63M 
 00W64 00WE0 00WE30 00WE32 00WE33 00WE37 00WE3M 00WE4 00WU0 00WU30 00WU32 00WU33 00WU3J 00WU3M 00WU4 00WV0 
 00WV30 00WV32 00WV33 00WV37 00WV3J 00WV3K 00WV3M 00WV4 00X 01500 01504 01510 01514 01520 01524 01530 01534 
 01540 01544 01550 01554 01560 01564 01580 01584 01590 01594 015A0 015A4 015B0 015B4 015C0 015C4 015D0 015D4 
 015F0 015F4 015G0 015G4 015H0 015H4 015K 015L 015M 015N 015P 015Q0 015Q4 015R0 015R4 018 01900 01904 01910 
 01914 01920 01924 01930 01934 01940 01944 01950 01954 01960 01964 01980 01984 01990 01994 019A0 019A4 019B0 
 019B4 019C0 019C4 019D0 019D4 019F0 019F4 019G0 019G4 019H0 019H4 019K0 019K4 019L0 019L4 019M0 019M4 019N0 
 019N4 019P0 019P4 019Q0 019Q4 019R0 019R4 01B00 01B03ZZ 01B04 01B10 01B13ZZ 01B14 01B20 01B23ZZ 01B24 01B30 
 01B33ZZ 01B34 01B40 01B43ZZ 01B44 01B50 01B53ZZ 01B54 01B60 01B63ZZ 01B64 01B80 01B83ZZ 01B84 01B90 01B93ZZ 
 01B94 01BA0 01BA3ZZ 01BA4 01BB0 01BB3ZZ 01BB4 01BC0 01BC3ZZ 01BC4 01BD0 01BD3ZZ 01BD4 01BF0 01BF3ZZ 01BF4 01BG0 
 01BG3ZZ 01BG4 01BH0 01BH3ZZ 01BH4 01BK 01BL 01BM 01BN 01BP 01BQ0 01BQ3ZZ 01BQ4 01BR0 01BR3ZZ 01BR4 01C 01D 
 01HY0 01HY32 01HY3M 01HY4 01JY0 01JY4 01N 01PY0 01PY37 01PY3M 01PY4 01Q 01R 01S 01U 01WY0 01WY30 01WY32 01WY37 
 01WY3M 01WY4 01X 021 024 0254 0255 0256 02570 02573ZZ 02574 0258 0259 025D 025F 025G 025H 025J 025K 025L 025M 
 025N 025P 025Q 025R 025S 025T 025V 025W 025X 027 0288 0289 028D 02B40 02B43ZZ 02B44 02B50 02B53ZZ 02B54 02B60 
 02B63ZZ 02B64 02B70 02B73ZZ 02B74 02B80 02B83ZZ 02B84 02B90 02B93ZZ 02B94 02BD0 02BD3ZZ 02BD4 02BF0 02BF3ZZ 
 02BF4 02BG0 02BG3ZZ 02BG4 02BH0 02BH3ZZ 02BH4 02BJ0 02BJ3ZZ 02BJ4 02BK0 02BK3ZZ 02BK4 02BL0 02BL3ZZ 02BL4 02BM0 
 02BM3ZZ 02BM4 02BN0 02BN3ZZ 02BN4 02BP0 02BP3ZZ 02BP4 02BQ0 02BQ3ZZ 02BQ4 02BR0 02BR3ZZ 02BR4 02BS0 02BS3ZZ 
 02BS4 02BT0 02BT3ZZ 02BT4 02BV0 02BV3ZZ 02BV4 02BW0 02BW3ZZ 02BW4 02BX0 02BX3ZZ 02BX4 02C 02F0 02F1 02F2 02F3 
 02FN0 02FN3 02FN4 02H0 02H1 02H2 02H3 02H40 02H430 02H43K 02H43N 02H43Y 02H44 02H60 02H630 02H63K 02H63N 02H63Y 
 02H64 02H70 02H730 02H73K 02H73N 02H73Y 02H74 02HA 02HK0 02HK3K 02HK3N 02HK3Y 02HK4 02HL0 02HL30 02HL3K 02HL3N 
 02HL3Y 02HL4 02HN00 02HN02 02HN0K 02HN0Y 02HN30 02HN3K 02HN3Y 02HN4 02HP0 02HP4 02HQ02 02HQ03 02HQ0D 02HQ0Y 
 02HQ4 02HR02 02HR03 02HR0D 02HR0Y 02HR4 02HS0 02HS30 02HS3Y 02HS4 02HT0 02HT30 02HT3Y 02HT4 02HV03 02HV0Y 
 02HV30 02HV4 02HW0 02HW3R 02HW4 02HX0 02HX4 02JA0 02JA4 02JY0 02JY4 02K80 02K84 02L70 02L74 02LH 02LP 02LQ 02LR 
 02LS 02LT 02LV 02LW0 02N 02PA0 02PA37 02PA38 02PA3C 02PA3J 02PA3K 02PA3M 02PA3N 02PA3Q 02PA3R 02PA4 02PW 02PY0 
 02PY37 02PY38 02PY3C 02PY3J 02PY3K 02PY4 02Q 02R 02S 02T 02U0 02U1 02U2 02U3 02U5 02U6 02U70 02U737 02U738 
 02U73K 02U74 02U9 02UA 02UD 02UF 02UG 02UH 02UJ 02UK 02UL 02UM 02UN 02UP 02UQ 02UR 02US 02UT 02UV 02UW0 02UW37 
 02UW38 02UW3J 02UW3K 02UW4 02UX 02V 02W5 02WA0 02WA37 02WA38 02WA3C 02WA3J 02WA3K 02WA3M 02WA3N 02WA3Q 02WA3R 
 02WA4 02WF 02WG 02WH 02WJ 02WM 02WW 02WY0 02WY37 02WY38 02WY3C 02WY3D 02WY3J 02WY3K 02WY4 02Y 0312090 0312091 
 0312092 0312093 0312094 0312095 0312096 0312097 0312098 0312099 031209B 031209C 031209D 031209F 031209J 031209K 
 031209W 03120A0 03120A1 03120A2 03120A3 03120A4 03120A5 03120A6 03120A7 03120A8 03120A9 03120AB 03120AC 03120AD 
 03120AF 03120AJ 03120AK 03120AW 03120J0 03120J1 03120J2 03120J3 03120J4 03120J5 03120J6 03120J7 03120J8 03120J9 
 03120JB 03120JC 03120JD 03120JF 03120JJ 03120JK 03120JW 03120K0 03120K1 03120K2 03120K3 03120K4 03120K5 03120K6 
 03120K7 03120K8 03120K9 03120KB 03120KC 03120KD 03120KF 03120KJ 03120KK 03120KW 03120Z0 03120Z1 03120Z2 03120Z3 
 03120Z4 03120Z5 03120Z6 03120Z7 03120Z8 03120Z9 03120ZB 03120ZC 03120ZD 03120ZF 03120ZJ 03120ZK 03120ZW 0313 
 0314 0315 0316 0317 0318 0319 031A 031B 031C 031G 031H 031J 031K 031L 031M 031N 031S 031T 035 037 03900 03904 
 03910 03914 03920 03924 03930 03934 03940 03944 03950 03954 03960 03964 03970 03974 03980 03984 03990 03994 
 039A0 039A4 039B0 039B4 039C0 039C4 039D0 039D4 039F0 039F4 039G0 039G4 039H0 039H4 039J0 039J4 039K0 039K4 
 039L0 039L4 039M0 039M4 039N0 039N4 039P0 039P4 039Q0 039Q4 039R0 039R4 039S0 039S4 039T0 039T4 039U0 039U4 
 039V0 039V4 039Y0 039Y4 03B00 03B03ZZ 03B04 03B10 03B13ZZ 03B14 03B20 03B23ZZ 03B24 03B30 03B33ZZ 03B34 03B40 
 03B43ZZ 03B44 03B50 03B53ZZ 03B54 03B60 03B63ZZ 03B64 03B70 03B73ZZ 03B74 03B80 03B83ZZ 03B84 03B90 03B93ZZ 
 03B94 03BA0 03BA3ZZ 03BA4 03BB0 03BB3ZZ 03BB4 03BC0 03BC3ZZ 03BC4 03BD0 03BD3ZZ 03BD4 03BF0 03BF3ZZ 03BF4 03BG0 
 03BG3ZZ 03BG4 03BH0 03BH3ZZ 03BH4 03BJ0 03BJ3ZZ 03BJ4 03BK0 03BK3ZZ 03BK4 03BL0 03BL3ZZ 03BL4 03BM0 03BM3ZZ 
 03BM4 03BN0 03BN3ZZ 03BN4 03BP0 03BP3ZZ 03BP4 03BQ0 03BQ3ZZ 03BQ4 03BR0 03BR3ZZ 03BR4 03BS0 03BS3ZZ 03BS4 03BT0 
 03BT3ZZ 03BT4 03BU0 03BU3ZZ 03BU4 03BV0 03BV3ZZ 03BV4 03BY0 03BY3ZZ 03BY4 03C 03FG 03H00 03H03D 03H04 03H10 
 03H13D 03H14 03H20 03H23D 03H24 03H30 03H33D 03H34 03H40 03H43D 03H44 03H50 03H53D 03H54 03H60 03H63D 03H64 
 03H70 03H73D 03H74 03H80 03H83D 03H84 03H90 03H93D 03H94 03HA0 03HA3D 03HA4 03HB0 03HB3D 03HB4 03HC0 03HC3D 
 03HC4 03HD0 03HD3D 03HD4 03HF0 03HF3D 03HF4 03HG0 03HG3D 03HG4 03HH0 03HH3D 03HH4 03HJ0 03HJ3D 03HJ4 03HK0 
 03HK3D 03HK3M 03HK4 03HL0 03HL3D 03HL3M 03HL4 03HM0 03HM3D 03HM4 03HN0 03HN3D 03HN4 03HP0 03HP3D 03HP4 03HQ0 
 03HQ3D 03HQ4 03HR0 03HR3D 03HR4 03HS0 03HS3D 03HS4 03HT0 03HT3D 03HT4 03HU0 03HU3D 03HU4 03HV0 03HV3D 03HV4 
 03HY0 03HY3D 03HY4 03JY0 03JY4 03L 03N 03PY0 03PY37 03PY3C 03PY3J 03PY3K 03PY3M 03PY4 03Q 03R 03S 03U 03V 03WY0 
 03WY37 03WY3C 03WY3D 03WY3J 03WY3K 03WY3M 03WY4 041 045 047 04900 04904 04910 04914 04920 04924 04930 04934 
 04940 04944 04950 04954 04960 04964 04970 04974 04980 04984 04990 04994 049A0 049A4 049B0 049B4 049C0 049C4 
 049D0 049D4 049E0 049E4 049F0 049F4 049H0 049H4 049J0 049J4 049K0 049K4 049L0 049L4 049M0 049M4 049N0 049N4 
 049P0 049P4 049Q0 049Q4 049R0 049R4 049S0 049S4 049T0 049T4 049U0 049U4 049V0 049V4 049W0 049W4 049Y0 049Y4 
 04B00 04B03ZZ 04B04 04B10 04B13ZZ 04B14 04B20 04B23ZZ 04B24 04B30 04B33ZZ 04B34 04B40 04B43ZZ 04B44 04B50 
 04B53ZZ 04B54 04B60 04B63ZZ 04B64 04B70 04B73ZZ 04B74 04B80 04B83ZZ 04B84 04B90 04B93ZZ 04B94 04BA0 04BA3ZZ 
 04BA4 04BB0 04BB3ZZ 04BB4 04BC0 04BC3ZZ 04BC4 04BD0 04BD3ZZ 04BD4 04BE0 04BE3ZZ 04BE4 04BF0 04BF3ZZ 04BF4 04BH0 
 04BH3ZZ 04BH4 04BJ0 04BJ3ZZ 04BJ4 04BK0 04BK3ZZ 04BK4 04BL0 04BL3ZZ 04BL4 04BM0 04BM3ZZ 04BM4 04BN0 04BN3ZZ 
 04BN4 04BP0 04BP3ZZ 04BP4 04BQ0 04BQ3ZZ 04BQ4 04BR0 04BR3ZZ 04BR4 04BS0 04BS3ZZ 04BS4 04BT0 04BT3ZZ 04BT4 04BU0 
 04BU3ZZ 04BU4 04BV0 04BV3ZZ 04BV4 04BW0 04BW3ZZ 04BW4 04BY0 04BY3ZZ 04BY4 04C 04H00 04H03D 04H04 04H10 04H13D 
 04H14 04H20 04H23D 04H24 04H30 04H33D 04H34 04H40 04H43D 04H44 04H50 04H53D 04H54 04H60 04H63D 04H64 04H70 
 04H73D 04H74 04H80 04H83D 04H84 04H90 04H93D 04H94 04HA0 04HA3D 04HA4 04HB0 04HB3D 04HB4 04HC0 04HC3D 04HC4 
 04HD0 04HD3D 04HD4 04HE0 04HE3D 04HE4 04HF0 04HF3D 04HF4 04HH0 04HH3D 04HH4 04HJ0 04HJ3D 04HJ4 04HK0 04HK3D 
 04HK4 04HL0 04HL3D 04HL4 04HM0 04HM3D 04HM4 04HN0 04HN3D 04HN4 04HP0 04HP3D 04HP4 04HQ0 04HQ3D 04HQ4 04HR0 
 04HR3D 04HR4 04HS0 04HS3D 04HS4 04HT0 04HT3D 04HT4 04HU0 04HU3D 04HU4 04HV0 04HV3D 04HV4 04HW0 04HW3D 04HW4 
 04HY0 04HY3D 04HY4 04JY0 04JY4 04L00 04L03C 04L03DZ 04L03Z 04L04 04L1 04L2 04L3 04L4 04L5 04L6 04L7 04L8 04L9 
 04LA 04LB 04LC 04LD 04LE 04LF 04LH 04LJ 04LK 04LL 04LM 04LN 04LP 04LQ 04LR 04LS 04LT 04LU 04LV 04LW 04LY 04N 
 04PY0 04PY37 04PY3C 04PY3J 04PY3K 04PY4 04Q 04R 04S 04U00 04U037 04U03J 04U03K 04U04 04U1 04U2 04U3 04U4 04U5 
 04U6 04U7 04U8 04U9 04UA 04UB 04UC 04UD 04UE 04UF 04UH 04UJ 04UK 04UL 04UM 04UN 04UP 04UQ 04UR 04US 04UT 04UU 
 04UV 04UW 04UY 04V00 04V03C 04V03D6 04V03DZ 04V03E 04V03F 04V03Z 04V04 04V1 04V2 04V3 04V4 04V5 04V6 04V7 04V8 
 04V9 04VA 04VB 04VC 04VD 04VE 04VF 04VH 04VJ 04VK 04VL 04VM 04VN 04VP 04VQ 04VR 04VS 04VT 04VU 04VV 04VW 04VY 
 04WY0 04WY37 04WY3C 04WY3D 04WY3J 04WY3K 04WY4 051 055 057 05900 05904 05910 05914 05930 05934 05940 05944 
 05950 05954 05960 05964 05970 05974 05980 05984 05990 05994 059A0 059A4 059B0 059B4 059C0 059C4 059D0 059D4 
 059F0 059F4 059G0 059G4 059H0 059H4 059L0 059L4 059M0 059M4 059N0 059N4 059P0 059P4 059Q0 059Q4 059R0 059R4 
 059S0 059S4 059T0 059T4 059V0 059V4 059Y0 059Y4 05B00 05B03ZZ 05B04 05B10 05B13ZZ 05B14 05B30 05B33ZZ 05B34 
 05B40 05B43ZZ 05B44 05B50 05B53ZZ 05B54 05B60 05B63ZZ 05B64 05B70 05B73ZZ 05B74 05B80 05B83ZZ 05B84 05B90 
 05B93ZZ 05B94 05BA0 05BA3ZZ 05BA4 05BB0 05BB3ZZ 05BB4 05BC0 05BC3ZZ 05BC4 05BD0 05BD3ZZ 05BD4 05BF0 05BF3ZZ 
 05BF4 05BG0 05BG3ZZ 05BG4 05BH0 05BH3ZZ 05BH4 05BL0 05BL3ZZ 05BL4 05BM0 05BM3ZZ 05BM4 05BN0 05BN3ZZ 05BN4 05BP0 
 05BP3ZZ 05BP4 05BQ0 05BQ3ZZ 05BQ4 05BR0 05BR3ZZ 05BR4 05BS0 05BS3ZZ 05BS4 05BT0 05BT3ZZ 05BT4 05BV0 05BV3ZZ 
 05BV4 05BY0 05BY3ZZ 05BY4 05C 05D 05H00 05H03D 05H04 05H10 05H13D 05H14 05H30 05H33D 05H34 05H40 05H43D 05H44 
 05H50 05H53D 05H54 05H60 05H63D 05H64 05H70 05H73D 05H74 05H80 05H83D 05H84 05H90 05H93D 05H94 05HA0 05HA3D 
 05HA4 05HB0 05HB3D 05HB4 05HC0 05HC3D 05HC4 05HD0 05HD3D 05HD4 05HF0 05HF3D 05HF4 05HG0 05HG3D 05HG4 05HH0 
 05HH3D 05HH4 05HL0 05HL3D 05HL4 05HM0 05HM3D 05HM4 05HN0 05HN3D 05HN4 05HP0 05HP3D 05HP4 05HQ0 05HQ3D 05HQ4 
 05HR0 05HR3D 05HR4 05HS0 05HS3D 05HS4 05HT0 05HT3D 05HT4 05HV0 05HV3D 05HV4 05HY0 05HY3D 05HY4 05JY0 05JY4 05L 
 05N 05P00 05P04 05P30 05P34 05P40 05P44 05PY0 05PY37 05PY3C 05PY3J 05PY3K 05PY4 05Q 05R 05S 05U 05V 05W00 05W04 
 05W30 05W34 05W40 05W44 05WY0 05WY37 05WY3C 05WY3D 05WY3J 05WY3K 05WY4 061 065 067 06900 06904 06910 06914 
 06920 06924 06930 06934 06940 06944 06950 06954 06960 06964 06970 06974 06980 06984 06990 06994 069B0 069B4 
 069C0 069C4 069D0 069D4 069F0 069F4 069G0 069G4 069H0 069H4 069J0 069J4 069M0 069M4 069N0 069N4 069P0 069P4 
 069Q0 069Q4 069R 069S 069T0 069T4 069V0 069V4 069Y0 069Y4 06B00 06B03ZZ 06B04 06B10 06B13ZZ 06B14 06B20 06B23ZZ 
 06B24 06B30 06B33ZZ 06B34 06B40 06B43ZZ 06B44 06B50 06B53ZZ 06B54 06B60 06B63ZZ 06B64 06B70 06B73ZZ 06B74 06B80 
 06B83ZZ 06B84 06B90 06B93ZZ 06B94 06BB0 06BB3ZZ 06BB4 06BC0 06BC3ZZ 06BC4 06BD0 06BD3ZZ 06BD4 06BF0 06BF3ZZ 
 06BF4 06BG0 06BG3ZZ 06BG4 06BH0 06BH3ZZ 06BH4 06BJ0 06BJ3ZZ 06BJ4 06BM0 06BM3ZZ 06BM4 06BN0 06BN3ZZ 06BN4 06BP0 
 06BP3ZZ 06BP4 06BQ0 06BQ3ZZ 06BQ4 06BR 06BS 06BT0 06BT3ZZ 06BT4 06BV0 06BV3ZZ 06BV4 06BY0 06BY3ZC 06BY3ZZ 06BY4 
 06C 06D 06H003Z 06H00D 06H04 06H10 06H13D 06H14 06H20 06H23D 06H24 06H30 06H33D 06H34 06H40 06H43D 06H44 06H50 
 06H53D 06H54 06H60 06H63D 06H64 06H70 06H73D 06H74 06H80 06H83D 06H84 06H90 06H93D 06H94 06HB0 06HB3D 06HB4 
 06HC0 06HC3D 06HC4 06HD0 06HD3D 06HD4 06HF0 06HF3D 06HF4 06HG0 06HG3D 06HG4 06HH0 06HH3D 06HH4 06HJ0 06HJ3D 
 06HJ4 06HM0 06HM3D 06HM4 06HN0 06HN3D 06HN4 06HP0 06HP3D 06HP4 06HQ0 06HQ3D 06HQ4 06HR 06HS 06HT0 06HT3D 06HT4 
 06HV0 06HV3D 06HV4 06HY0 06HY3D 06HY4 06JY0 06JY4 06L0 06L1 06L20 06L23 06L24 06L30 06L33 06L34 06L4 06L5 06L6 
 06L7 06L8 06L9 06LB 06LC 06LD 06LF 06LG 06LH 06LJ 06LM 06LN 06LP 06LQ 06LR 06LS 06LT 06LV 06LY 06N 06PY0 06PY37 
 06PY3C 06PY3J 06PY3K 06PY4 06Q 06R 06S 06U 06V 06WY0 06WY37 06WY3C 06WY3D 06WY3J 06WY3K 06WY4 071 075 07900 
 07904 07910 07914 07920 07924 07930 07934 07940 07944 07950 07954 07960 07964 07970 07974 07980 07984 07990 
 07994 079B0 079B4 079C0 079C4 079D0 079D4 079F0 079F4 079G0 079G4 079H0 079H4 079J0 079J4 079K0 079K4 079L0 
 079L4 079M0 079M4 079P0 079P4 079T0 079T4 07B00 07B03ZZ 07B04 07B10 07B13ZZ 07B14 07B20 07B23ZZ 07B24 07B30 
 07B33ZZ 07B34 07B40 07B43ZZ 07B44 07B50 07B53ZZ 07B54 07B60 07B63ZZ 07B64 07B70 07B73ZZ 07B74 07B80 07B83ZZ 
 07B84 07B90 07B93ZZ 07B94 07BB0 07BB3ZZ 07BB4 07BC0 07BC3ZZ 07BC4 07BD0 07BD3ZZ 07BD4 07BF0 07BF3ZZ 07BF4 07BG0 
 07BG3ZZ 07BG4 07BH0 07BH3ZZ 07BH4 07BJ0 07BJ3ZZ 07BJ4 07BK0 07BK3ZZ 07BK4 07BL0 07BL3ZZ 07BL4 07BM0 07BM3ZZ 
 07BM4 07BP0 07BP3ZZ 07BP4 07C0 07C1 07C2 07C3 07C4 07C5 07C6 07C7 07C8 07C9 07CB 07CC 07CD 07CF 07CG 07CH 07CJ 
 07CK 07CL 07CM 07CP0 07CP4 07D04 07D14 07D24 07D34 07D44 07D54 07D64 07D74 07D84 07D94 07DB4 07DC4 07DD4 07DF4 
 07DG4 07DH4 07DJ4 07DK4 07DL4 07DM4 07DP4 07HK0 07HK4 07HL0 07HL4 07HM0 07HM4 07HN0 07HN4 07HP0 07HP4 07HT0 
 07HT4 07JK0 07JK4 07JL0 07JL4 07JM0 07JM4 07JN0 07JN4 07JP0 07JP4 07JT0 07JT4 07L 07N 07PK0 07PK30 07PK33 
 07PK37 07PK3C 07PK3D 07PK3J 07PK3K 07PK4 07PL0 07PL30 07PL33 07PL37 07PL3C 07PL3D 07PL3J 07PL3K 07PL4 07PM0 
 07PM30 07PM33 07PM4 07PN0 07PN30 07PN33 07PN37 07PN3C 07PN3D 07PN3J 07PN3K 07PN4 07PP0 07PP30 07PP33 07PP4 
 07PT0 07PT4 07Q 07S 07T 07U 07V 07WK0 07WK30 07WK33 07WK37 07WK3C 07WK3D 07WK3J 07WK3K 07WK4 07WL0 07WL30 
 07WL33 07WL37 07WL3C 07WL3D 07WL3J 07WL3K 07WL4 07WM0 07WM30 07WM33 07WM4 07WN0 07WN30 07WN33 07WN37 07WN3C 
 07WN3D 07WN3J 07WN3K 07WN4 07WP0 07WP30 07WP33 07WP4 07WT0 07WT4 07Y 081 0850 0851 0852 0853 0854 0855 0856 
 0857 0858 0859 085A 085B 085C 085D 085G 085H 085J 085K 085L 085M 085N 085P 085Q 085R 085S 085T 085V 085W 085X 
 085Y 087 0890X0 0891X0 0892 0893 0894 0895 0896X0 0897X0 0898X0 0899X0 089A 089B 089C 089D 089E 089F 089G 089H 
 089J 089K 089L 089M 089N0Z 089P0Z 089Q0Z 089R0Z 089SX0 089TX0 089V 089W 089X 089Y 08B 08C23 08C33 08C4 08C5 
 08C8 08C9 08CA 08CB 08CC 08CD 08CE 08CF 08CG 08CH 08CJ 08CK 08CL 08CM 08CV 08CW 08CX 08CY 08D 08F43 08F53 08H00 
 08H03 08H0X3 08H10 08H13 08H1X3 08JL0 08JM0 08L 08M 08N 08P00 08P03 08P071 08P077 08P07C 08P07J 08P07K 08P081 
 08P087 08P08C 08P08J 08P08K 08P0X7 08P0XK 08P10 08P13 08P171 08P177 08P17C 08P17J 08P17K 08P181 08P187 08P18C 
 08P18J 08P18K 08P1X7 08P1XK 08PJ 08PK 08PL 08PM 08Q0 08Q1 08Q2 08Q3 08Q4 08Q5 08Q6 08Q7 08Q8 08Q9 08QA 08QB 
 08QC 08QD 08QE 08QF 08QG 08QH 08QJ 08QK 08QL 08QM 08QS 08QT 08QV 08QW 08QX 08QY 08R 08S 08T 08U 08V 08W00 08W03 
 08W07 08W08 08W10 08W13 08W17 08W18 08WJ3 08WK3 08WL 08WM 08X 090 091 09500 09504 09510 09514 09530 09534 09540 
 09544 0955 0956 0957 0958 0959 095A 095B 095C 095D 095E 095F0 095F4 095G0 095G4 095K4 095L 095M4 095N 095P 095Q 
 095R 095S 095T 095U 095V 095W 095X 097F0Z 097F4 097G0Z 097G4 097N0 098 09904 09914 09930 09934 09940 09944 
 09950 099570 099580 09960 099670 099680 09970 09973 09974 099770 099780 09980 09983 09984 099870 099880 0999 
 099A 099B0 099B4 099B7 099B8 099C0 099C4 099C7 099C8 099D 099E 099F0 099F4 099G0 099G4 099K00 099K4 099L4 099M4 
 099N00 099N0ZZ 099N4 099P0 099P4 099Q0 099Q4 099R0 099R4 099S0 099S4 099T0 099T4 099U0 099U4 099V0 099V4 099W0 
 099W4 099X0 099X4 09B04 09B14 09B30 09B34 09B40 09B44 09B5 09B6 09B7 09B8 09B9 09BA 09BB 09BC 09BD 09BE 09BF0 
 09BF4 09BG0 09BG4 09BK4 09BL0ZZ 09BL3ZZ 09BL4 09BL7ZZ 09BL8ZZ 09BM0ZZ 09BM3ZZ 09BM4 09BM8ZZ 09BN0ZZ 09BN3ZZ 
 09BN4 09BN7ZZ 09BN8ZZ 09BP0 09BP3ZZ 09BP4 09BP8ZZ 09BQ0 09BQ3ZZ 09BQ4 09BQ8ZZ 09BR0 09BR3ZZ 09BR4 09BR8ZZ 09BS0 
 09BS3ZZ 09BS4 09BS8ZZ 09BT0 09BT3ZZ 09BT4 09BT8ZZ 09BU0 09BU3ZZ 09BU4 09BU8ZZ 09BV0 09BV3ZZ 09BV4 09BV8ZZ 09BW0 
 09BW3ZZ 09BW4 09BW8ZZ 09BX0 09BX3ZZ 09BX4 09BX8ZZ 09C00 09C04 09C10 09C14 09C30 09C34 09C40 09C44 09C5 09C6 
 09C70 09C74 09C80 09C84 09C9 09CA 09CB 09CC 09CD 09CE 09CF0 09CF4 09CG0 09CG4 09CK4 09CL4 09CM4 09CN 09CP 09CQ 
 09CR 09CS 09CT 09CU 09CV 09CW 09CX 09D 09HD0 09HD34 09HD35 09HD36 09HD3S 09HD4 09HE0 09HE34 09HE35 09HE36 
 09HE3S 09HE4 09HH0 09HH4 09HJ0 09HJ4 09HK0 09HK4 09HY0 09HY4 09J70 09J74 09J80 09J84 09JD0 09JD4 09JE0 09JE4 
 09JH4 09JJ4 09JK4 09JY4 09M 09N00 09N03 09N04 09N10 09N13 09N14 09N30 09N33 09N34 09N37 09N38 09N40 09N43 09N44 
 09N47 09N48 09N5 09N6 09N7 09N8 09N9 09NA 09NB 09NC 09ND 09NE 09NF0 09NF4 09NG0 09NG4 09NK4 09NL4 09NM4 09NN 
 09NP 09NQ 09NR 09NS 09NT 09NU 09NV 09NW 09NX 09PD 09PE 09PH0 09PH37 09PH3D 09PH4 09PH77 09PH7J 09PH7K 09PH87 
 09PH8J 09PH8K 09PJ0 09PJ37 09PJ3D 09PJ4 09PJ77 09PJ7J 09PJ7K 09PJ87 09PJ8J 09PJ8K 09PK4 09PY0 09PY3 09PY4 09Q00 
 09Q03 09Q04 09Q10 09Q13 09Q14 09Q20 09Q23 09Q24 09Q30 09Q33 09Q34 09Q37 09Q38 09Q40 09Q43 09Q44 09Q47 09Q48 
 09Q5 09Q6 09Q7 09Q8 09Q9 09QA 09QB 09QC 09QD 09QE 09QF0 09QF4 09QG0 09QG4 09QK0 09QK3 09QK4 09QK8 09QL 09QM 
 09QN 09QP 09QQ 09QR 09QS 09QT 09QU 09QV 09QW 09QX 09R 09S0 09S1 09S2 09S7 09S8 09S9 09SA 09SF0 09SF4 09SG0 
 09SG4 09SK 09SL 09SM 09T0 09T1 09T5 09T6 09T7 09T8 09T9 09TA 09TB 09TC 09TD 09TE 09TF0 09TF4 09TG0 09TG4 09TK 
 09TL 09TM 09TN 09TP 09TQ 09TR 09TS 09TT 09TU 09TV 09TW 09TX 09U 09W7 09W8 09W9 09WA 09WD 09WE 09WH0 09WH30 
 09WH37 09WH3D 09WH4 09WH70 09WH77 09WH7J 09WH7K 09WH80 09WH87 09WH8J 09WH8K 09WJ0 09WJ30 09WJ37 09WJ3D 09WJ4 
 09WJ70 09WJ77 09WJ7J 09WJ7K 09WJ80 09WJ87 09WJ8J 09WJ8K 09WK4 09WY0 09WY3 09WY4 0B110 0B114 0B51 0B52 0B530 
 0B533 0B534 0B537 0B540 0B543 0B544 0B547 0B550 0B553 0B554 0B557 0B560 0B563 0B564 0B567 0B570 0B573 0B574 
 0B577 0B580 0B583 0B584 0B587 0B590 0B593 0B594 0B597 0B5B0 0B5B3 0B5B4 0B5B7 0B5C0 0B5C3 0B5C4 0B5C7 0B5D0 
 0B5D3 0B5D4 0B5D7 0B5F0 0B5F3 0B5F4 0B5F7 0B5G0 0B5G3 0B5G4 0B5G7 0B5H0 0B5H3 0B5H4 0B5H7 0B5J0 0B5J3 0B5J4 
 0B5J7 0B5K0 0B5K3 0B5K4 0B5K7 0B5L0 0B5L3 0B5L4 0B5L7 0B5M0 0B5M3 0B5M4 0B5M7 0B5N 0B5P 0B5R 0B5S 0B5T 0B71 
 0B72 0B730 0B734 0B740 0B744 0B750 0B754 0B760 0B764 0B770 0B774 0B780 0B784 0B790 0B794 0B7B0 0B7B4 0B910 
 0B9130 0B913ZZ 0B914 0B920 0B9230 0B923ZZ 0B924 0B930 0B9330 0B933ZZ 0B934 0B940 0B9430 0B943ZZ 0B944 0B950 
 0B9530 0B953ZZ 0B954 0B960 0B9630 0B963ZZ 0B964 0B970 0B9730 0B973ZZ 0B974 0B980 0B9830 0B983ZZ 0B984 0B990 
 0B9930 0B993ZZ 0B994 0B9B0 0B9B30 0B9B3ZZ 0B9B4 0B9C0 0B9C30 0B9C3ZZ 0B9C4 0B9C70 0B9C7ZZ 0B9D0 0B9D30 0B9D3ZZ 
 0B9D4 0B9D70 0B9D7ZZ 0B9F0 0B9F30 0B9F3ZZ 0B9F4 0B9F70 0B9F7ZZ 0B9G0 0B9G30 0B9G3ZZ 0B9G4 0B9G70 0B9G7ZZ 0B9H0 
 0B9H30 0B9H3ZZ 0B9H4 0B9H70 0B9H7ZZ 0B9J0 0B9J30 0B9J3ZZ 0B9J4 0B9J70 0B9J7ZZ 0B9K0 0B9K30 0B9K3ZZ 0B9K4 0B9K70 
 0B9K7ZZ 0B9L0 0B9L30 0B9L3ZZ 0B9L4 0B9L70 0B9L7ZZ 0B9M0 0B9M30 0B9M3ZZ 0B9M4 0B9M70 0B9M7ZZ 0B9N0 0B9N4 0B9P0 
 0B9P4 0B9R0 0B9R4 0B9S0 0B9S4 0B9T0 0B9T4 0BB10 0BB13ZZ 0BB14 0BB17ZZ 0BB18ZZ 0BB20 0BB23ZZ 0BB24 0BB27ZZ 
 0BB28ZZ 0BB30 0BB33ZZ 0BB34 0BB37ZZ 0BB40 0BB43ZZ 0BB44 0BB47ZZ 0BB50 0BB53ZZ 0BB54 0BB57ZZ 0BB60 0BB63ZZ 0BB64 
 0BB67ZZ 0BB70 0BB73ZZ 0BB74 0BB77ZZ 0BB80 0BB83ZZ 0BB84 0BB87ZZ 0BB90 0BB93ZZ 0BB94 0BB97ZZ 0BBB0 0BBB3ZZ 0BBB4 
 0BBB7ZZ 0BBC0 0BBC3ZZ 0BBC4 0BBC7 0BBD0 0BBD3ZZ 0BBD4 0BBD7 0BBF0 0BBF3ZZ 0BBF4 0BBF7 0BBG0 0BBG3ZZ 0BBG4 0BBG7 
 0BBH0 0BBH3ZZ 0BBH4 0BBH7 0BBJ0 0BBJ3ZZ 0BBJ4 0BBJ7 0BBK0 0BBK3ZZ 0BBK4 0BBK7 0BBL0 0BBL3ZZ 0BBL4 0BBL7 0BBM0 
 0BBM3ZZ 0BBM4 0BBM7 0BBN0 0BBN3ZZ 0BBN4 0BBN8 0BBP0 0BBP3ZZ 0BBP4 0BBP8 0BBR 0BBS 0BBT 0BC10 0BC13 0BC14 0BC20 
 0BC23 0BC24 0BC30 0BC33 0BC34 0BC40 0BC43 0BC44 0BC50 0BC53 0BC54 0BC60 0BC63 0BC64 0BC70 0BC73 0BC74 0BC80 
 0BC83 0BC84 0BC90 0BC93 0BC94 0BCB0 0BCB3 0BCB4 0BCC0 0BCC3 0BCC4 0BCC7 0BCD0 0BCD3 0BCD4 0BCD7 0BCF0 0BCF3 
 0BCF4 0BCF7 0BCG0 0BCG3 0BCG4 0BCG7 0BCH0 0BCH3 0BCH4 0BCH7 0BCJ0 0BCJ3 0BCJ4 0BCJ7 0BCK0 0BCK3 0BCK4 0BCK7 
 0BCL0 0BCL3 0BCL4 0BCL7 0BCM0 0BCM3 0BCM4 0BCM7 0BCN0 0BCN4 0BCP0 0BCP4 0BCR 0BCS 0BCT 0BD14 0BD24 0BD34 0BD44 
 0BD54 0BD64 0BD74 0BD84 0BD94 0BDB4 0BDC4 0BDD4 0BDF4 0BDG4 0BDH4 0BDJ4 0BDK4 0BDL4 0BDM4 0BDN 0BDP 0BF10 0BF13 
 0BF14 0BF17 0BF18 0BF20 0BF23 0BF24 0BF27 0BF28 0BF30 0BF33 0BF34 0BF40 0BF43 0BF44 0BF50 0BF53 0BF54 0BF60 
 0BF63 0BF64 0BF70 0BF73 0BF74 0BF80 0BF83 0BF84 0BF90 0BF93 0BF94 0BFB0 0BFB3 0BFB4 0BH00 0BH032 0BH033 0BH03D 
 0BH03Y 0BH04 0BH10 0BH13D 0BH14 0BH30 0BH33 0BH34 0BH37 0BH40 0BH43 0BH44 0BH47 0BH50 0BH53 0BH54 0BH57 0BH60 
 0BH63 0BH64 0BH67 0BH70 0BH73 0BH74 0BH77 0BH80 0BH83 0BH84 0BH87 0BH90 0BH93 0BH94 0BH97 0BHB0 0BHB3 0BHB4 
 0BHB7 0BHK0 0BHK32 0BHK33 0BHK3Y 0BHK4 0BHL0 0BHL32 0BHL33 0BHL3Y 0BHL4 0BHQ0 0BHQ4 0BHQ8 0BHR 0BHS 0BHT0 0BHT3 
 0BHT4 0BJ00 0BJ04 0BJ10 0BJ14 0BJK0 0BJK4 0BJL0 0BJL4 0BJQ0 0BJQ4 0BJT0 0BJT4 0BL 0BM 0BN 0BP00 0BP030 0BP032 
 0BP033 0BP037 0BP03C 0BP03D 0BP03J 0BP03K 0BP04 0BP077 0BP07C 0BP07J 0BP07K 0BP087 0BP08C 0BP08J 0BP08K 0BP10 
 0BP130 0BP132 0BP137 0BP13C 0BP13D 0BP13J 0BP13K 0BP14 0BP177 0BP17C 0BP17J 0BP17K 0BP187 0BP18C 0BP18J 0BP18K 
 0BPK0 0BPK30 0BPK32 0BPK33 0BPK4 0BPL0 0BPL30 0BPL32 0BPL33 0BPL4 0BPQ0 0BPQ4 0BPT0 0BPT30 0BPT32 0BPT37 0BPT3J 
 0BPT3K 0BPT3M 0BPT4 0BPT77 0BPT7J 0BPT7K 0BPT7M 0BPT87 0BPT8J 0BPT8K 0BPT8M 0BQ 0BR 0BS 0BT 0BU 0BV 0BW00 0BW03 
 0BW04 0BW077 0BW07C 0BW07J 0BW07K 0BW087 0BW08C 0BW08J 0BW08K 0BW10 0BW13 0BW14 0BW177 0BW17C 0BW17J 0BW17K 
 0BW187 0BW18C 0BW18J 0BW18K 0BWK0 0BWK3 0BWK4 0BWK8Y 0BWL0 0BWL3 0BWL4 0BWL8Y 0BWQ0 0BWQ4 0BWQ8Y 0BWT0 0BWT3 
 0BWT4 0BWT70 0BWT72 0BWT77 0BWT7J 0BWT7K 0BWT7M 0BWT80 0BWT82 0BWT87 0BWT8J 0BWT8K 0BWT8M 0BY 0C0 0C50 0C51 
 0C52 0C53 0C54 0C57 0C58 0C59 0C5B 0C5C 0C5D 0C5F 0C5G 0C5H 0C5J 0C5M 0C5N 0C5P 0C5Q 0C5R 0C5S 0C5T 0C5V 0C7S 
 0C9000 0C900ZZ 0C90X0 0C90XZZ 0C9100 0C910ZZ 0C91X0 0C91XZZ 0C920 0C92X 0C930 0C93X 0C9400 0C940ZZ 0C94X0 
 0C94XZZ 0C970 0C97X0 0C97XZZ 0C980Z 0C990Z 0C9B0Z 0C9C0Z 0C9D0Z 0C9F0Z 0C9G0Z 0C9H0Z 0C9J0Z 0C9M00 0C9M0ZZ 
 0C9M4 0C9M70 0C9M80 0C9N0 0C9NX 0C9P0 0C9PX 0C9Q0 0C9QX 0C9R0 0C9R4 0C9R70 0C9R7ZZ 0C9R80 0C9R8ZZ 0C9S0 0C9S4 
 0C9S70 0C9S7ZZ 0C9S80 0C9S8ZZ 0C9T0 0C9T4 0C9T70 0C9T7ZZ 0C9T80 0C9T8ZZ 0C9V0 0C9V4 0C9V70 0C9V7ZZ 0C9V80 
 0C9V8ZZ 0CB00ZZ 0CB03ZZ 0CB0XZZ 0CB10ZZ 0CB13ZZ 0CB1XZZ 0CB2 0CB3 0CB40ZZ 0CB43ZZ 0CB4XZZ 0CB70 0CB73ZZ 0CB7XZZ 
 0CB80 0CB83ZZ 0CB90 0CB93ZZ 0CBB0 0CBB3ZZ 0CBC0 0CBC3ZZ 0CBD0 0CBD3ZZ 0CBF0 0CBF3ZZ 0CBG0 0CBG3ZZ 0CBH0 0CBH3ZZ 
 0CBJ0 0CBJ3ZZ 0CBM0ZZ 0CBM3ZZ 0CBM4 0CBM7ZZ 0CBM8ZZ 0CBN 0CBP 0CBQ 0CBR0 0CBR3ZZ 0CBR4 0CBR7ZZ 0CBR8ZZ 0CBS0 
 0CBS3ZZ 0CBS4 0CBS7ZZ 0CBS8ZZ 0CBT0 0CBT3ZZ 0CBT4 0CBT7ZZ 0CBT8ZZ 0CBV0 0CBV3ZZ 0CBV4 0CBV7ZZ 0CBV8ZZ 0CC00 
 0CC03 0CC10 0CC13 0CC20 0CC23 0CC30 0CC33 0CC40 0CC43 0CC70 0CC73 0CCM0 0CCM3 0CCM4 0CCN0 0CCN3 0CCP0 0CCP3 
 0CCQ0 0CCQ3 0CCR 0CCS0 0CCS3 0CCS4 0CCT 0CCV 0CDT 0CDV 0CFB0 0CFC0 0CH70 0CHA0 0CHS0 0CHY0 0CJS0 0CJS4 0CJY0 
 0CJY4 0CL 0CM0 0CM1 0CM3 0CM7 0CMN 0CN2 0CN3 0CN40 0CN43 0CN8 0CN9 0CNB 0CNC 0CND 0CNF 0CNG 0CNH 0CNJ 0CNM 0CNN 
 0CNP 0CNQ 0CNR 0CNS 0CNT 0CNV 0CPS0 0CPS3 0CPS77 0CPS7J 0CPS7K 0CPS87 0CPS8J 0CPS8K 0CPY0 0CPY30 0CPY37 0CPY3D 
 0CPY3J 0CPY3K 0CPY3Y 0CPY77 0CPY7J 0CPY7K 0CPY87 0CPY8J 0CPY8K 0CQ00 0CQ03 0CQ10 0CQ13 0CQ2 0CQ3 0CQ40 0CQ43 
 0CQ70 0CQ73 0CQ8 0CQ9 0CQB 0CQC 0CQD 0CQF 0CQG 0CQH 0CQJ 0CQM 0CQN 0CQP 0CQQ 0CQR 0CQS 0CQT 0CQV 0CR0 0CR1 0CR2 
 0CR3 0CR4 0CR5 0CR6 0CR7 0CRB 0CRC 0CRM 0CRN 0CRR 0CRS 0CRT 0CRV 0CS0 0CS1 0CS2 0CS3 0CS7 0CSB 0CSC 0CSN 0CSR 
 0CSS 0CST 0CSV 0CT0 0CT1 0CT2 0CT3 0CT7 0CT8 0CT9 0CTB 0CTC 0CTD 0CTF 0CTG 0CTH 0CTJ 0CTM 0CTN 0CTP 0CTQ 0CTR 
 0CTS 0CTT 0CTV 0CU0 0CU1 0CU207 0CU20K 0CU237 0CU23K 0CU2X 0CU3 0CU4 0CU5 0CU6 0CU7 0CUM 0CUN 0CUR 0CUS 0CUT 
 0CUV 0CV 0CWS0 0CWS3 0CWS70 0CWS77 0CWS7D 0CWS7J 0CWS7K 0CWS80 0CWS87 0CWS8D 0CWS8J 0CWS8K 0CWY00 0CWY01 0CWY0D 
 0CWY0J 0CWY0K 0CWY0Y 0CWY30 0CWY37 0CWY3D 0CWY3J 0CWY3K 0CWY3Y 0CWY70 0CWY77 0CWY7D 0CWY7J 0CWY7K 0CWY80 0CWY87 
 0CWY8D 0CWY8J 0CWY8K 0CX0 0CX1 0CX3 0CX4 0CX50 0CX60 0CX7 0D11 0D12 0D13 0D15 0D160 0D164 0D16879 0D1687A 
 0D1687B 0D1687L 0D168J9 0D168JA 0D168JB 0D168JL 0D168K9 0D168KA 0D168KB 0D168KL 0D168Z9 0D168ZA 0D168ZB 0D168ZL 
 0D18 0D19 0D1A 0D1B 0D1E 0D1H 0D1K 0D1L 0D1M 0D1N 0D510 0D513 0D514 0D517 0D520 0D523 0D524 0D527 0D530 0D533 
 0D534 0D537 0D540 0D543 0D544 0D547 0D550 0D553 0D554 0D557 0D560 0D563 0D564 0D567 0D570 0D573 0D574 0D577 
 0D580 0D583 0D584 0D587 0D590 0D593 0D594 0D597 0D5A0 0D5A3 0D5A4 0D5A7 0D5B0 0D5B3 0D5B4 0D5B7 0D5C0 0D5C3 
 0D5C4 0D5C7 0D5E0 0D5E3 0D5E4 0D5E7 0D5F0 0D5F3 0D5F4 0D5F7 0D5G0 0D5G3 0D5G4 0D5G7 0D5H0 0D5H3 0D5H4 0D5H7 
 0D5J 0D5K0 0D5K3 0D5K4 0D5K7 0D5L0 0D5L3 0D5L4 0D5L7 0D5M0 0D5M3 0D5M4 0D5M7 0D5N0 0D5N3 0D5N4 0D5N7 0D5P0 
 0D5P3Z3 0D5P4 0D5Q0 0D5Q3Z3 0D5Q4 0D5R0 0D5R4 0D5S 0D5T 0D5U 0D5V 0D5W 0D710 0D713 0D714 0D720 0D723 0D724 
 0D730 0D733 0D734 0D740 0D743 0D744 0D750 0D753 0D754 0D760 0D763 0D764 0D770 0D773 0D774 0D780 0D783Z 0D784 
 0D790 0D793Z 0D794 0D7A0 0D7A3Z 0D7A4 0D7B0 0D7B3Z 0D7B4 0D7C0 0D7C3Z 0D7C4 0D7E0 0D7E3Z 0D7E4 0D7F0 0D7F3Z 
 0D7F4 0D7G0 0D7G3Z 0D7G4 0D7H0 0D7H3Z 0D7H4 0D7K0 0D7K3Z 0D7K4 0D7L0 0D7L3Z 0D7L4 0D7M0 0D7M3Z 0D7M4 0D7N0 
 0D7N3Z 0D7N4 0D7P0 0D7P3 0D7P4 0D7Q0 0D7Q3 0D7Q4 0D8 0D910 0D914 0D920 0D924 0D930 0D934 0D940 0D944 0D950 
 0D954 0D960 0D964 0D970 0D974 0D980 0D984 0D990 0D994 0D9A0 0D9A4 0D9B0 0D9B4 0D9C0 0D9C4 0D9E0 0D9E4 0D9F0 
 0D9F4 0D9G0 0D9G4 0D9H0 0D9H4 0D9J0 0D9J4 0D9K0 0D9K4 0D9L0 0D9L4 0D9M0 0D9M4 0D9N0 0D9N4 0D9P0 0D9P4 0D9Q0 
 0D9Q4 0D9QX0 0D9QXZZ 0D9R0 0D9R4 0D9S0 0D9S4ZX 0D9T0 0D9T4ZX 0D9U0 0D9U4 0D9V0 0D9V4 0D9W0 0D9W4 0DB10 0DB13ZZ 
 0DB14 0DB17ZZ 0DB20 0DB23ZZ 0DB24 0DB27ZZ 0DB30 0DB33ZZ 0DB34 0DB37ZZ 0DB40 0DB43ZZ 0DB44 0DB47ZZ 0DB50 0DB53ZZ 
 0DB54 0DB57ZZ 0DB60 0DB63Z3 0DB63ZZ 0DB64 0DB67Z3 0DB67ZZ 0DB68Z3 0DB70 0DB73ZZ 0DB74 0DB77ZZ 0DB80 0DB83ZZ 
 0DB84 0DB87ZZ 0DB88ZZ 0DB90 0DB93ZZ 0DB94 0DB97ZZ 0DBA0 0DBA3ZZ 0DBA4 0DBA7ZZ 0DBA8ZZ 0DBB0 0DBB3ZZ 0DBB4 
 0DBB7ZZ 0DBB8ZZ 0DBC0 0DBC3ZZ 0DBC4 0DBC7ZZ 0DBC8ZZ 0DBE0 0DBE3ZZ 0DBE4 0DBE7ZZ 0DBF0 0DBF3ZZ 0DBF4 0DBF7ZZ 
 0DBG0 0DBG3ZZ 0DBG4 0DBG7ZZ 0DBGF 0DBH0 0DBH3ZZ 0DBH4 0DBH7ZZ 0DBJ 0DBK0 0DBK3ZZ 0DBK4 0DBK7ZZ 0DBL0 0DBL3ZZ 
 0DBL4 0DBL7ZZ 0DBLF 0DBM0 0DBM3ZZ 0DBM4 0DBM7ZZ 0DBMF 0DBN0 0DBN3ZZ 0DBN4 0DBN7ZZ 0DBNF 0DBP0 0DBP3ZZ 0DBP4 
 0DBP7ZZ 0DBQ0 0DBQ3ZZ 0DBQ4 0DBQ7ZZ 0DBQXZZ 0DBR0 0DBR3ZZ 0DBR4 0DBS0 0DBS3ZZ 0DBS4ZZ 0DBT0 0DBT3ZZ 0DBT4ZZ 
 0DBU0 0DBU3ZZ 0DBU4 0DBV0 0DBV3ZZ 0DBV4 0DBW0 0DBW3ZZ 0DBW4 0DC10 0DC13 0DC14 0DC20 0DC23 0DC24 0DC30 0DC33 
 0DC34 0DC40 0DC43 0DC44 0DC50 0DC53 0DC54 0DC60 0DC63 0DC64 0DC70 0DC73 0DC74 0DC80 0DC83 0DC84 0DC90 0DC93 
 0DC94 0DCA0 0DCA3 0DCA4 0DCB0 0DCB3 0DCB4 0DCC0 0DCC3 0DCC4 0DCE0 0DCE3 0DCE4 0DCF0 0DCF3 0DCF4 0DCG0 0DCG3 
 0DCG4 0DCH0 0DCH3 0DCH4 0DCJ0 0DCJ4 0DCK0 0DCK3 0DCK4 0DCL0 0DCL3 0DCL4 0DCM0 0DCM3 0DCM4 0DCN0 0DCN3 0DCN4 
 0DCP0 0DCP3 0DCP4 0DCQ0 0DCQ3 0DCQ4 0DCR 0DCS 0DCT 0DCU 0DCV 0DCW 0DD14 0DD24 0DD34 0DD44 0DD54 0DD64 0DD74 
 0DD84 0DD94 0DDA4 0DDB4 0DDC4 0DDE4 0DDF4 0DDG4 0DDH4 0DDJ 0DDK4 0DDL4 0DDM4 0DDN4 0DDP4 0DDQ4 0DF50 0DF53 
 0DF54 0DF57 0DF58 0DF60 0DF63 0DF64 0DF67 0DF68 0DF80 0DF83 0DF84 0DF87 0DF88 0DF90 0DF93 0DF94 0DF97 0DF98 
 0DFA0 0DFA3 0DFA4 0DFA7 0DFA8 0DFB0 0DFB3 0DFB4 0DFB7 0DFB8 0DFE0 0DFE3 0DFE4 0DFE7 0DFE8 0DFF0 0DFF3 0DFF4 
 0DFF7 0DFF8 0DFG0 0DFG3 0DFG4 0DFG7 0DFG8 0DFH0 0DFH3 0DFH4 0DFH7 0DFH8 0DFJ0 0DFJ3 0DFJ4 0DFJ7 0DFJ8 0DFK0 
 0DFK3 0DFK4 0DFK7 0DFK8 0DFL0 0DFL3 0DFL4 0DFL7 0DFL8 0DFM0 0DFM3 0DFM4 0DFM7 0DFM8 0DFN0 0DFN3 0DFN4 0DFN7 
 0DFN8 0DFP0 0DFP3 0DFP4 0DFP7 0DFP8 0DFQ0 0DFQ3 0DFQ4 0DFQ7 0DFQ8 0DH00 0DH04 0DH50 0DH532 0DH533 0DH541 0DH542 
 0DH543 0DH54D 0DH54Y 0DH60 0DH632 0DH633 0DH63D 0DH63M 0DH641 0DH642 0DH643 0DH64D 0DH64M 0DH64Y 0DH80 0DH832 
 0DH833 0DH841 0DH842 0DH843 0DH84D 0DH90 0DH932 0DH933 0DH941 0DH942 0DH943 0DH94D 0DHA0 0DHA32 0DHA33 0DHA41 
 0DHA42 0DHA43 0DHA4D 0DHB0 0DHB32 0DHB33 0DHB41 0DHB42 0DHB43 0DHB4D 0DHD0 0DHD4 0DHE0 0DHE4 0DHP0 0DHP4 0DHQ0 
 0DHQ3 0DHQ4 0DHR 0DJ00 0DJ04 0DJ60 0DJ64 0DJD0 0DJD4 0DJU0 0DJU4 0DJV0 0DJV4 0DJW0 0DJW4 0DL10 0DL14 0DL20 
 0DL24 0DL30 0DL34 0DL40 0DL44 0DL50 0DL54 0DL6 0DL7 0DL8 0DL9 0DLA 0DLB 0DLC 0DLE 0DLF 0DLG 0DLH 0DLK 0DLL 0DLM 
 0DLN 0DLP 0DLQ 0DM 0DN1 0DN2 0DN3 0DN4 0DN5 0DN6 0DN7 0DN80 0DN83 0DN84 0DN90 0DN93 0DN94 0DNA0 0DNA3 0DNA4 
 0DNB0 0DNB3 0DNB4 0DNC 0DNE0 0DNE3 0DNE4 0DNF0 0DNF3 0DNF4 0DNG0 0DNG3 0DNG4 0DNH0 0DNH3 0DNH4 0DNJ 0DNK0 0DNK3 
 0DNK4 0DNL0 0DNL3 0DNL4 0DNM0 0DNM3 0DNM4 0DNN0 0DNN3 0DNN4 0DNP 0DNQ 0DNR 0DNS 0DNT 0DNU 0DNV 0DNW 0DP00 
 0DP030 0DP032 0DP033 0DP037 0DP03C 0DP03D 0DP03J 0DP03K 0DP03Y 0DP04 0DP077 0DP07C 0DP07J 0DP07K 0DP087 0DP08C 
 0DP08J 0DP08K 0DP50 0DP532 0DP533 0DP53Y 0DP54 0DP60 0DP630 0DP632 0DP633 0DP637 0DP63C 0DP63D 0DP63J 0DP63K 
 0DP63M 0DP63Y 0DP64 0DP677 0DP67C 0DP67J 0DP67K 0DP687 0DP68C 0DP68J 0DP68K 0DPD0 0DPD30 0DPD32 0DPD33 0DPD37 
 0DPD3C 0DPD3D 0DPD3J 0DPD3K 0DPD3Y 0DPD4 0DPD77 0DPD7C 0DPD7J 0DPD7K 0DPD87 0DPD8C 0DPD8J 0DPD8K 0DPP0 0DPP4 
 0DPQ 0DPR 0DPU0 0DPU30 0DPU37 0DPU3J 0DPU3K 0DPU4 0DPV0 0DPV30 0DPV37 0DPV3J 0DPV3K 0DPV4 0DPW0 0DPW30 0DPW37 
 0DPW3J 0DPW3K 0DPW4 0DQ 0DR 0DS50 0DS54 0DS57 0DS58 0DS60 0DS64 0DS67 0DS68 0DS8 0DS90 0DS94 0DS97 0DS98 0DSA0 
 0DSA4 0DSA7 0DSA8 0DSB0 0DSB4 0DSB7 0DSB8 0DSE 0DSH0 0DSH4 0DSH7 0DSH8 0DSK0 0DSK4 0DSK7 0DSK8 0DSL0 0DSL4 
 0DSL7 0DSL8 0DSM0 0DSM4 0DSM7 0DSM8 0DSN0 0DSN4 0DSN7 0DSN8 0DSP0 0DSP4 0DSP7 0DSP8 0DSQ0 0DSQ4 0DSQ7 0DSQ8 0DT 
 0DU 0DV1 0DV2 0DV3 0DV4 0DV5 0DV60 0DV63 0DV64 0DV67Z 0DV68Z 0DV7 0DV8 0DV9 0DVA 0DVB 0DVC 0DVE 0DVF 0DVG 0DVH 
 0DVK 0DVL 0DVM 0DVN 0DVP 0DVQ 0DW00 0DW03 0DW04 0DW072 0DW073 0DW077 0DW07C 0DW07D 0DW07J 0DW07K 0DW082 0DW083 
 0DW087 0DW08C 0DW08D 0DW08J 0DW08K 0DW50 0DW53 0DW54 0DW57D 0DW58D 0DW60 0DW63 0DW64 0DW672 0DW673 0DW677 
 0DW67C 0DW67D 0DW67J 0DW67K 0DW67Y 0DW682 0DW683 0DW687 0DW68C 0DW68D 0DW68J 0DW68K 0DW68Y 0DW8 0DWD0 0DWD3 
 0DWD4 0DWD72 0DWD73 0DWD77 0DWD7C 0DWD7D 0DWD7J 0DWD7K 0DWD82 0DWD83 0DWD87 0DWD8C 0DWD8D 0DWD8J 0DWD8K 0DWE 
 0DWQ 0DWR 0DWU0 0DWU37 0DWU3J 0DWU3K 0DWU4 0DWV0 0DWV37 0DWV3J 0DWV3K 0DWV4 0DWW0 0DWW37 0DWW3J 0DWW3K 0DWW4 
 0DX6 0DX80Z5 0DX80ZB 0DX80ZC 0DX80ZD 0DX80ZF 0DX84Z5 0DX84ZB 0DX84ZC 0DX84ZD 0DX84ZF 0DXE 0DXU 0DY6 0DY8 0DYE 
 0F14 0F15 0F16 0F17 0F18 0F190 0F194 0F1D 0F1F 0F1G 0F50 0F51 0F52 0F54 0F550 0F553 0F554 0F557 0F560 0F563 
 0F564 0F567 0F570 0F573 0F574 0F577 0F580 0F583 0F584 0F587 0F590 0F593 0F594 0F597 0F5C0 0F5C3 0F5C4 0F5C7 
 0F5D0 0F5D3 0F5D4 0F5D7 0F5F0 0F5F3 0F5F4 0F5F7 0F5G0 0F5G3 0F5G4 0F750 0F754 0F757Z 0F760 0F764 0F767Z 0F770 
 0F774 0F777Z 0F780 0F784 0F787Z 0F790 0F794 0F797Z 0F7C0 0F7C3 0F7C4 0F7C7 0F7D0 0F7D3 0F7D4 0F7D7Z 0F7F0 0F7F3 
 0F7F4 0F7F7 0F800 0F804 0F810 0F814 0F820 0F824 0F8G 0F900 0F904 0F910 0F914 0F920 0F924 0F940 0F944 0F950 
 0F954 0F960 0F964 0F970 0F974 0F980 0F984 0F990 0F994 0F9C0 0F9C4 0F9D0 0F9D4 0F9F0 0F9F4 0F9G0 0F9G4 0FB00 
 0FB03ZZ 0FB04 0FB10 0FB13ZZ 0FB14 0FB20 0FB23ZZ 0FB24 0FB40 0FB43ZZ 0FB44 0FB48ZZ 0FB50 0FB53ZZ 0FB54 0FB57ZZ 
 0FB60 0FB63ZZ 0FB64 0FB67ZZ 0FB70 0FB73ZZ 0FB74 0FB77ZZ 0FB80 0FB83ZZ 0FB84 0FB87ZZ 0FB90 0FB93ZZ 0FB94 0FB97ZZ 
 0FBC0 0FBC3ZZ 0FBC4 0FBC7ZZ 0FBD0 0FBD3ZZ 0FBD4 0FBD7ZZ 0FBF0 0FBF3ZZ 0FBF4 0FBF7ZZ 0FBG0 0FBG3ZZ 0FBG4 0FBG8ZZ 
 0FC0 0FC1 0FC2 0FC4 0FC50 0FC54 0FC60 0FC64 0FC70 0FC74 0FC80 0FC84 0FC90 0FC94 0FCC0 0FCC3 0FCC4 0FCC7 0FCD0 
 0FCD4 0FCD7 0FCF0 0FCF4 0FCF7 0FCG0 0FCG3 0FCG4 0FD04 0FD14 0FD24 0FD44 0FD54 0FD64 0FD74 0FD84 0FD94 0FDC4 
 0FDD4 0FDF4 0FDG4 0FF40 0FF43 0FF44 0FF47 0FF50 0FF53 0FF54 0FF57 0FF60 0FF63 0FF64 0FF67 0FF70 0FF73 0FF74 
 0FF77 0FF80 0FF83 0FF84 0FF87 0FF90 0FF93 0FF94 0FF97 0FFC0 0FFC3 0FFC4 0FFC7 0FFD0 0FFD3 0FFD4 0FFD7 0FFF0 
 0FFF3 0FFF4 0FFF7 0FH00 0FH032 0FH04 0FH10 0FH132 0FH14 0FH20 0FH232 0FH24 0FH40 0FH432 0FH44 0FHB0 0FHB32 
 0FHB3D 0FHB4 0FHD0 0FHD32 0FHD3D 0FHD4 0FHG0 0FHG32 0FHG4 0FJ00 0FJ04 0FJ40 0FJ44 0FJB0 0FJB4 0FJD0 0FJD4 0FJG0 
 0FJG4 0FL50 0FL54 0FL60 0FL64 0FL70 0FL74 0FL80 0FL84 0FL90 0FL94 0FLC 0FLD 0FLF 0FM 0FN 0FP00 0FP03 0FP04 
 0FP40 0FP43 0FP44 0FPB0 0FPB30 0FPB32 0FPB33 0FPB37 0FPB3C 0FPB3D 0FPB3J 0FPB3K 0FPB3Y 0FPB4 0FPB77 0FPB7C 
 0FPB7J 0FPB7K 0FPB87 0FPB8C 0FPB8J 0FPB8K 0FPD0 0FPD30 0FPD32 0FPD33 0FPD37 0FPD3C 0FPD3D 0FPD3J 0FPD3K 0FPD3Y 
 0FPD4 0FPD77 0FPD7C 0FPD7J 0FPD7K 0FPD87 0FPD8C 0FPD8J 0FPD8K 0FPG0 0FPG32 0FPG33 0FPG3D 0FPG3Y 0FPG4 0FPGXD 
 0FQ 0FR 0FS 0FT0 0FT1 0FT2 0FT4 0FT5 0FT6 0FT7 0FT8 0FT9 0FTC 0FTD0 0FTD4 0FTD7 0FTF0 0FTF4 0FTF7 0FTG 0FU 
 0FV50 0FV54 0FV60 0FV64 0FV70 0FV74 0FV80 0FV84 0FV90 0FV94 0FVC 0FVD 0FVF 0FW00 0FW03 0FW04 0FW40 0FW43 0FW44 
 0FWB0 0FWB3 0FWB4 0FWB77 0FWB7C 0FWB7J 0FWB7K 0FWB87 0FWB8C 0FWB8J 0FWB8K 0FWD0 0FWD3 0FWD4 0FWD77 0FWD7C 
 0FWD7J 0FWD7K 0FWD87 0FWD8C 0FWD8J 0FWD8K 0FWG0 0FWG3 0FWG4 0FY 0G5 0G8 0G900 0G904 0G910 0G914 0G920 0G924 
 0G930 0G934 0G940 0G944 0G960 0G964 0G970 0G974 0G980 0G984 0G990 0G994 0G9B0 0G9B4 0G9C0 0G9C4 0G9D0 0G9D4 
 0G9F0 0G9F4 0G9G0 0G9G4 0G9H0 0G9H4 0G9K0 0G9K4 0G9L0 0G9L4 0G9M0 0G9M4 0G9N0 0G9N4 0G9P0 0G9P4 0G9Q0 0G9Q4 
 0G9R0 0G9R4 0GB0 0GB1 0GB20 0GB23ZZ 0GB24 0GB30 0GB33ZZ 0GB34 0GB40 0GB43ZZ 0GB44 0GB60 0GB64 0GB70 0GB74 0GB80 
 0GB84 0GB90 0GB94 0GBB0 0GBB4 0GBC0 0GBC4 0GBD0 0GBD4 0GBF0 0GBF4 0GBG0 0GBG3ZZ 0GBG4 0GBH0 0GBH3ZZ 0GBH4 0GBJ0 
 0GBJ3ZZ 0GBJ4 0GBL 0GBM 0GBN 0GBP 0GBQ 0GBR 0GC0 0GC1 0GC2 0GC3 0GC4 0GC60 0GC64 0GC70 0GC74 0GC80 0GC84 0GC90 
 0GC94 0GCB0 0GCB4 0GCC0 0GCC4 0GCD0 0GCD4 0GCF0 0GCF4 0GCG 0GCH 0GCK 0GCL 0GCM 0GCN 0GCP 0GCQ 0GCR 0GHS0 0GHS32 
 0GHS33 0GHS3Y 0GHS4 0GJ00 0GJ04 0GJ10 0GJ14 0GJ50 0GJ54 0GJK0 0GJK4 0GJR0 0GJR4 0GJS0 0GJS4 0GM 0GN0 0GN1 0GN2 
 0GN3 0GN4 0GN60 0GN64 0GN70 0GN74 0GN80 0GN84 0GN90 0GN94 0GNB0 0GNB4 0GNC0 0GNC4 0GND0 0GND4 0GNF0 0GNF4 0GNG 
 0GNH 0GNK 0GNL 0GNM 0GNN 0GNP 0GNQ 0GNR 0GP00 0GP03 0GP04 0GP10 0GP13 0GP14 0GP50 0GP53 0GP54 0GPK0 0GPK3 0GPK4 
 0GPR0 0GPR3 0GPR4 0GPS0 0GPS4 0GQ0 0GQ1 0GQ2 0GQ3 0GQ4 0GQ60 0GQ64 0GQ70 0GQ74 0GQ80 0GQ84 0GQ90 0GQ94 0GQB0 
 0GQB4 0GQC0 0GQC4 0GQD0 0GQD4 0GQF0 0GQF4 0GQG 0GQH 0GQJ 0GQK 0GQL 0GQM 0GQN 0GQP 0GQQ 0GQR 0GS 0GT 0GW00 0GW03 
 0GW04 0GW10 0GW13 0GW14 0GW50 0GW53 0GW54 0GWK0 0GWK3 0GWK4 0GWR0 0GWR3 0GWR4 0GWS0 0GWS4 0H0T0 0H0T37 0H0T3K 
 0H0T3Z 0H0TX 0H0U0 0H0U37 0H0U3K 0H0U3Z 0H0UX 0H0V0 0H0V37 0H0V3K 0H0V3Z 0H0VX 0H5T 0H5U 0H5V 0H5W 0H5X 0H99X0 
 0H99XZZ 0H9T0Z 0H9U0Z 0H9V0Z 0H9W0Z 0H9X0Z 0HBT0 0HBT3ZZ 0HBT7ZZ 0HBT8ZZ 0HBU0 0HBU3ZZ 0HBU7ZZ 0HBU8ZZ 0HBV0 
 0HBV3ZZ 0HBV7ZZ 0HBV8ZZ 0HBW0 0HBW3ZZ 0HBW7ZZ 0HBW8ZZ 0HBX0 0HBX3ZZ 0HBX7ZZ 0HBX8ZZ 0HBY0 0HBY3ZZ 0HBY7ZZ 
 0HBY8ZZ 0HHT0 0HHT3N 0HHT7N 0HHT7Y 0HHT8N 0HHT8Y 0HHU0 0HHU3N 0HHU7N 0HHU7Y 0HHU8N 0HHU8Y 0HHV0 0HHV3N 0HHV7N 
 0HHV8N 0HHW0 0HHW3N 0HHW7N 0HHW8N 0HHX0 0HHX3N 0HHX7N 0HHX8N 0HM1 0HM2 0HM3 0HM4 0HM5 0HM6 0HM7 0HM8 0HM9 0HMA 
 0HMB 0HMC 0HMD 0HME 0HMF 0HMG 0HMH 0HMJ 0HMK 0HML 0HMM 0HMN 0HMT 0HMU 0HMV 0HMW 0HMX 0HN 0HPT01 0HPT0J 0HPT0N 
 0HPT0Y 0HPT3J 0HPT3N 0HPU01 0HPU0J 0HPU0N 0HPU0Y 0HPU3J 0HPU3N 0HQQ 0HQR 0HQT 0HQU 0HQV 0HQW 0HQX 0HQY 0HR0 
 0HR1 0HR2 0HR3 0HR4 0HR5 0HR6 0HR7 0HR8 0HR9 0HRA 0HRB 0HRC 0HRD 0HRE 0HRF 0HRG 0HRH 0HRJ 0HRK 0HRL 0HRM 0HRN 
 0HRQ 0HRR 0HRSXJ 0HRSXK 0HRT 0HRU 0HRV 0HRW 0HRX 0HST 0HSU 0HSV 0HSW 0HSX 0HTT 0HTU 0HTV 0HTW 0HTX 0HTY 0HUT0 
 0HUT37 0HUT3K 0HUT7 0HUT8 0HUTX 0HUU0 0HUU37 0HUU3K 0HUU7 0HUU8 0HUUX 0HUV0 0HUV37 0HUV3K 0HUV7 0HUV8 0HUVX 
 0HUW 0HUX 0HWT0J 0HWT0Y 0HWT3J 0HWU0J 0HWU0Y 0HWU3J 0HX 0J0 0J8 0JB00ZZ 0JB10ZZ 0JB13ZZ 0JB40ZZ 0JB50ZZ 0JB60ZZ 
 0JB70ZZ 0JB80ZZ 0JB90ZZ 0JBB0ZZ 0JBC0ZZ 0JBD0ZZ 0JBF0ZZ 0JBG0ZZ 0JBH0ZZ 0JBJ0ZZ 0JBJ3ZZ 0JBK0ZZ 0JBK3ZZ 0JBL0ZZ 
 0JBM0ZZ 0JBN0ZZ 0JBP0ZZ 0JBQ0ZZ 0JBR0ZZ 0JC00 0JC10 0JC40 0JC50 0JC60 0JC70 0JC80 0JC90 0JCB0 0JCC0 0JCD0 0JCF0 
 0JCG0 0JCH0 0JCJ0 0JCK0 0JCL0 0JCM0 0JCN0 0JCP0 0JCQ0 0JCR0 0JH0 0JH1 0JH4 0JH5 0JH600 0JH608 0JH609 0JH60A 
 0JH60B 0JH60C 0JH60D 0JH60E 0JH60F 0JH60M 0JH60N 0JH60V 0JH60W 0JH60Y 0JH630 0JH638 0JH639 0JH63A 0JH63B 0JH63C 
 0JH63D 0JH63E 0JH63F 0JH63M 0JH63N 0JH63V 0JH70 0JH73B 0JH73C 0JH73D 0JH73E 0JH73M 0JH73N 0JH73V 0JH800 0JH808 
 0JH809 0JH80A 0JH80B 0JH80C 0JH80D 0JH80E 0JH80M 0JH80N 0JH80V 0JH80W 0JH80Y 0JH830 0JH838 0JH839 0JH83A 0JH83B 
 0JH83C 0JH83D 0JH83E 0JH83M 0JH83N 0JH83V 0JH9 0JHB 0JHC 0JHD0N 0JHD0V 0JHD0W 0JHD3N 0JHF0N 0JHF0V 0JHF0W 
 0JHF3N 0JHG0N 0JHG0V 0JHG0W 0JHG3N 0JHH0N 0JHH0V 0JHH0W 0JHH3N 0JHJ 0JHK 0JHL0N 0JHL0V 0JHL0W 0JHL3N 0JHM0N 
 0JHM0V 0JHM0W 0JHM3N 0JHN0N 0JHN0V 0JHN0W 0JHN3N 0JHP0N 0JHP0V 0JHP0W 0JHP3N 0JHQ 0JHR 0JHS01 0JHS0Y 0JHT01 
 0JHT0V 0JHT0Y 0JHT3V 0JHV01 0JHV0Y 0JHW01 0JHW0Y 0JN00 0JN03 0JN10 0JN13 0JN40 0JN43 0JN50 0JN53 0JN60 0JN63 
 0JN70 0JN73 0JN80 0JN83 0JN90 0JN93 0JNB0 0JNB3 0JNC0 0JNC3 0JND0 0JND3 0JNF0 0JNF3 0JNG0 0JNG3 0JNH0 0JNH3 
 0JNJ0 0JNJ3 0JNK0 0JNK3 0JNL0 0JNL3 0JNM0 0JNM3 0JNN0 0JNN3 0JNP0 0JNP3 0JNQ0 0JNQ3 0JNR0 0JNR3 0JPS01 0JPT01 
 0JPT0F 0JPT0W 0JPT3F 0JPV01 0JPV0W 0JPW01 0JPW0W 0JR 0JU 0JWS0Y 0JWT0F 0JWT0W 0JWT0Y 0JWT3F 0JWV0W 0JWV0Y 
 0JWW0W 0JWW0Y 0JX 0K5 0K8 0K900 0K904 0K910 0K914 0K920 0K924 0K930 0K934 0K940 0K944 0K950 0K954 0K960 0K964 
 0K970 0K974 0K980 0K984 0K990 0K994 0K9B0 0K9B4 0K9C0 0K9C4 0K9D0 0K9D4 0K9F0 0K9F4 0K9G0 0K9G4 0K9H0 0K9H4 
 0K9J0 0K9J4 0K9K0 0K9K4 0K9L0 0K9L4 0K9M0 0K9M4 0K9N0 0K9N4 0K9P0 0K9P4 0K9Q0 0K9Q4 0K9R0 0K9R4 0K9S0 0K9S4 
 0K9T0 0K9T4 0K9V0 0K9V4 0K9W0 0K9W4 0KB00 0KB04 0KB10 0KB14 0KB20 0KB24 0KB30 0KB34 0KB40 0KB44 0KB50 0KB54 
 0KB60 0KB64 0KB70 0KB74 0KB80 0KB84 0KB90 0KB94 0KBB0 0KBB4 0KBC0 0KBC4 0KBD0 0KBD4 0KBF0 0KBF4 0KBG0 0KBG4 
 0KBH0 0KBH4 0KBJ0 0KBJ4 0KBK0 0KBK4 0KBL0 0KBL4 0KBM0 0KBM4 0KBN0 0KBN4 0KBP0 0KBP4 0KBQ0 0KBQ4 0KBR0 0KBR4 
 0KBS0 0KBS4 0KBT0 0KBT4 0KBV0 0KBV4 0KBW0 0KBW4 0KC 0KD 0KHX0 0KHX3M 0KHX4 0KHY0 0KHY3M 0KHY4 0KJX0 0KJX4 0KJY0 
 0KJY4 0KM 0KN00 0KN03 0KN04 0KN10 0KN13 0KN14 0KN20 0KN23 0KN24 0KN30 0KN33 0KN34 0KN40 0KN43 0KN44 0KN50 0KN53 
 0KN54 0KN60 0KN63 0KN64 0KN70 0KN73 0KN74 0KN80 0KN83 0KN84 0KN90 0KN93 0KN94 0KNB0 0KNB3 0KNB4 0KNC0 0KNC3 
 0KNC4 0KND0 0KND3 0KND4 0KNF0 0KNF3 0KNF4 0KNG0 0KNG3 0KNG4 0KNH0 0KNH3 0KNH4 0KNJ0 0KNJ3 0KNJ4 0KNK0 0KNK3 
 0KNK4 0KNL0 0KNL3 0KNL4 0KNM0 0KNM3 0KNM4 0KNN0 0KNN3 0KNN4 0KNP0 0KNP3 0KNP4 0KNQ0 0KNQ3 0KNQ4 0KNR0 0KNR3 
 0KNR4 0KNS0 0KNS3 0KNS4 0KNT0 0KNT3 0KNT4 0KNV0 0KNV3 0KNV4 0KNW0 0KNW3 0KNW4 0KPX0 0KPX30 0KPX37 0KPX3J 0KPX3K 
 0KPX3M 0KPX4 0KPY0 0KPY30 0KPY37 0KPY3J 0KPY3K 0KPY3M 0KPY4 0KQ 0KR 0KS 0KT 0KU 0KWX0 0KWX30 0KWX37 0KWX3J 
 0KWX3K 0KWX3M 0KWX4 0KWY0 0KWY30 0KWY37 0KWY3J 0KWY3K 0KWY3M 0KWY4 0KX 0L5 0L8 0L900 0L904 0L910 0L914 0L920 
 0L924 0L930 0L934 0L940 0L944 0L950 0L954 0L960 0L964 0L970 0L974 0L980 0L984 0L990 0L994 0L9B0 0L9B4 0L9C0 
 0L9C4 0L9D0 0L9D4 0L9F0 0L9F4 0L9G0 0L9G4 0L9H0 0L9H4 0L9J0 0L9J4 0L9K0 0L9K4 0L9L0 0L9L4 0L9M0 0L9M4 0L9N0 
 0L9N4 0L9P0 0L9P4 0L9Q0 0L9Q4 0L9R0 0L9R4 0L9S0 0L9S4 0L9T0 0L9T4 0L9V0 0L9V4 0L9W0 0L9W4 0LB00 0LB03ZZ 0LB04 
 0LB10 0LB13ZZ 0LB14 0LB20 0LB23ZZ 0LB24 0LB30 0LB33ZZ 0LB34 0LB40 0LB43ZZ 0LB44 0LB50 0LB53ZZ 0LB54 0LB60 
 0LB63ZZ 0LB64 0LB70 0LB73ZZ 0LB74 0LB80 0LB83ZZ 0LB84 0LB90 0LB93ZZ 0LB94 0LBB0 0LBB3ZZ 0LBB4 0LBC0 0LBC3ZZ 
 0LBC4 0LBD0 0LBD3ZZ 0LBD4 0LBF0 0LBF3ZZ 0LBF4 0LBG0 0LBG3ZZ 0LBG4 0LBH0 0LBH3ZZ 0LBH4 0LBJ0 0LBJ3ZZ 0LBJ4 0LBK0 
 0LBK3ZZ 0LBK4 0LBL0 0LBL3ZZ 0LBL4 0LBM0 0LBM3ZZ 0LBM4 0LBN0 0LBN3ZZ 0LBN4 0LBP0 0LBP3ZZ 0LBP4 0LBQ0 0LBQ3ZZ 
 0LBQ4 0LBR0 0LBR3ZZ 0LBR4 0LBS0 0LBS3ZZ 0LBS4 0LBT0 0LBT3ZZ 0LBT4 0LBV0 0LBV3ZZ 0LBV4 0LBW0 0LBW3ZZ 0LBW4 0LC 
 0LD 0LHX0 0LHX4 0LHY0 0LHY4 0LJX0 0LJX4 0LJY0 0LJY4 0LM 0LN00 0LN03 0LN04 0LN10 0LN13 0LN14 0LN20 0LN23 0LN24 
 0LN30 0LN33 0LN34 0LN40 0LN43 0LN44 0LN50 0LN53 0LN54 0LN60 0LN63 0LN64 0LN70 0LN73 0LN74 0LN80 0LN83 0LN84 
 0LN90 0LN93 0LN94 0LNB0 0LNB3 0LNB4 0LNC0 0LNC3 0LNC4 0LND0 0LND3 0LND4 0LNF0 0LNF3 0LNF4 0LNG0 0LNG3 0LNG4 
 0LNH0 0LNH3 0LNH4 0LNJ0 0LNJ3 0LNJ4 0LNK0 0LNK3 0LNK4 0LNL0 0LNL3 0LNL4 0LNM0 0LNM3 0LNM4 0LNN0 0LNN3 0LNN4 
 0LNP0 0LNP3 0LNP4 0LNQ0 0LNQ3 0LNQ4 0LNR0 0LNR3 0LNR4 0LNS0 0LNS3 0LNS4 0LNT0 0LNT3 0LNT4 0LNV0 0LNV3 0LNV4 
 0LNW0 0LNW3 0LNW4 0LPX0 0LPX37 0LPX3J 0LPX3K 0LPX4 0LPY0 0LPY37 0LPY3J 0LPY3K 0LPY4 0LQ 0LR 0LS 0LT 0LU 0LWX0 
 0LWX30 0LWX37 0LWX3J 0LWX3K 0LWX4 0LWY0 0LWY30 0LWY37 0LWY3J 0LWY3K 0LWY4 0LX 0M5 0M80 0M81 0M82 0M83 0M84 
 0M850 0M854 0M860 0M864 0M87 0M88 0M89 0M8B 0M8C 0M8D 0M8F 0M8G 0M8H 0M8J 0M8K 0M8L 0M8M 0M8N 0M8P 0M8Q 0M8R 
 0M8S 0M8T 0M8V 0M8W 0M900 0M904 0M910 0M914 0M920 0M924 0M930 0M934 0M940 0M944 0M950 0M954 0M960 0M964 0M970 
 0M974 0M980 0M984 0M990 0M994 0M9B0 0M9B4 0M9C0 0M9C4 0M9D0 0M9D4 0M9F0 0M9F4 0M9G0 0M9G4 0M9H0 0M9H4 0M9J0 
 0M9J4 0M9K0 0M9K4 0M9L0 0M9L4 0M9M0 0M9M4 0M9N0 0M9N4 0M9P0 0M9P4 0M9Q0 0M9Q4 0M9R0 0M9R4 0M9S0 0M9S4 0M9T0 
 0M9T4 0M9V0 0M9V4 0M9W0 0M9W4 0MB00 0MB03ZZ 0MB04 0MB10 0MB13ZZ 0MB14 0MB20 0MB23ZZ 0MB24 0MB30 0MB33ZZ 0MB34 
 0MB40 0MB43ZZ 0MB44 0MB50 0MB53ZZ 0MB54 0MB60 0MB63ZZ 0MB64 0MB70 0MB73ZZ 0MB74 0MB80 0MB83ZZ 0MB84 0MB90 
 0MB93ZZ 0MB94 0MBB0 0MBB3ZZ 0MBB4 0MBC0 0MBC3ZZ 0MBC4 0MBD0 0MBD3ZZ 0MBD4 0MBF0 0MBF3ZZ 0MBF4 0MBG0 0MBG3ZZ 
 0MBG4 0MBH0 0MBH3ZZ 0MBH4 0MBJ0 0MBJ3ZZ 0MBJ4 0MBK0 0MBK3ZZ 0MBK4 0MBL0 0MBL3ZZ 0MBL4 0MBM0 0MBM3ZZ 0MBM4 0MBN0 
 0MBN3ZZ 0MBN4 0MBP0 0MBP3ZZ 0MBP4 0MBQ0 0MBQ3ZZ 0MBQ4 0MBR0 0MBR3ZZ 0MBR4 0MBS0 0MBS3ZZ 0MBS4 0MBT0 0MBT3ZZ 
 0MBT4 0MBV0 0MBV3ZZ 0MBV4 0MBW0 0MBW3ZZ 0MBW4 0MC 0MD 0MHX0 0MHX4 0MHY0 0MHY4 0MJX0 0MJX4 0MJY0 0MJY4 0MM 0MN00 
 0MN03 0MN04 0MN10 0MN13 0MN14 0MN20 0MN23 0MN24 0MN30 0MN33 0MN34 0MN40 0MN43 0MN44 0MN50 0MN53 0MN54 0MN60 
 0MN63 0MN64 0MN70 0MN73 0MN74 0MN80 0MN83 0MN84 0MN90 0MN93 0MN94 0MNB0 0MNB3 0MNB4 0MNC0 0MNC3 0MNC4 0MND0 
 0MND3 0MND4 0MNF0 0MNF3 0MNF4 0MNG0 0MNG3 0MNG4 0MNH0 0MNH3 0MNH4 0MNJ0 0MNJ3 0MNJ4 0MNK0 0MNK3 0MNK4 0MNL0 
 0MNL3 0MNL4 0MNM0 0MNM3 0MNM4 0MNN0 0MNN3 0MNN4 0MNP0 0MNP3 0MNP4 0MNQ0 0MNQ3 0MNQ4 0MNR0 0MNR3 0MNR4 0MNS0 
 0MNS3 0MNS4 0MNT0 0MNT3 0MNT4 0MNV0 0MNV3 0MNV4 0MNW0 0MNW3 0MNW4 0MPX0 0MPX37 0MPX3J 0MPX3K 0MPX4 0MPY0 0MPY37 
 0MPY3J 0MPY3K 0MPY4 0MQ 0MR 0MS 0MT 0MU 0MWX0 0MWX30 0MWX37 0MWX3J 0MWX3K 0MWX4 0MWY0 0MWY30 0MWY37 0MWY3J 
 0MWY3K 0MWY4 0MX 0N5 0N80 0N81 0N82 0N83 0N84 0N85 0N86 0N87 0N88 0N8B0 0N8B4 0N8C 0N8D 0N8F 0N8G 0N8H 0N8J 
 0N8K 0N8L 0N8M 0N8N 0N8P 0N8Q 0N8R 0N8S 0N8T 0N8V 0N8X 0N900 0N904 0N910 0N914 0N92 0N930 0N934 0N940 0N944 
 0N950 0N954 0N960 0N964 0N970 0N974 0N98 0N9B0 0N9B4 0N9C0 0N9C4 0N9D 0N9F0 0N9F4 0N9G0 0N9G4 0N9H0 0N9H4 0N9J0 
 0N9J4 0N9K0 0N9K4 0N9L0 0N9L4 0N9M0 0N9M4 0N9N0 0N9N4 0N9P0 0N9P4 0N9Q0 0N9Q4 0N9R0 0N9R4 0N9S 0N9T0 0N9T4 
 0N9V0 0N9V4 0N9X0 0N9X4 0NB00 0NB03ZZ 0NB04 0NB10 0NB13ZZ 0NB14 0NB2 0NB30 0NB33ZZ 0NB34 0NB40 0NB43ZZ 0NB44 
 0NB50 0NB53ZZ 0NB54 0NB60 0NB63ZZ 0NB64 0NB70 0NB73ZZ 0NB74 0NB8 0NBB0 0NBB3ZZ 0NBB4 0NBC0 0NBC3ZZ 0NBC4 0NBD 
 0NBF0 0NBF3ZZ 0NBF4 0NBG0 0NBG3ZZ 0NBG4 0NBH0 0NBH3ZZ 0NBH4 0NBJ0 0NBJ3ZZ 0NBJ4 0NBK0 0NBK3ZZ 0NBK4 0NBL0 
 0NBL3ZZ 0NBL4 0NBM0 0NBM3ZZ 0NBM4 0NBN0 0NBN3ZZ 0NBN4 0NBP0 0NBP3ZZ 0NBP4 0NBQ0 0NBQ3ZZ 0NBQ4 0NBR0 0NBR3ZZ 
 0NBR4 0NBS 0NBT0 0NBT3ZZ 0NBT4 0NBV0 0NBV3ZZ 0NBV4 0NBX0 0NBX3ZZ 0NBX4 0NC1 0NC2 0NC3 0NC4 0NC5 0NC6 0NC7 0NC8 
 0NCB0 0NCB4 0NCC 0NCD 0NCF 0NCG 0NCH 0NCJ 0NCK 0NCL 0NCM 0NCN 0NCP 0NCQ 0NCR0 0NCR4 0NCT0 0NCT4 0NCV0 0NCV4 
 0NCX 0ND 0NH00 0NH033 0NH034 0NH03M 0NH04 0NH1 0NH2 0NH3 0NH4 0NH5 0NH6 0NH7 0NH8 0NHB0 0NHB4 0NHC 0NHD 0NHF 
 0NHG 0NHH 0NHJ 0NHK 0NHL 0NHM 0NHN 0NHP 0NHQ 0NHR 0NHS 0NHT 0NHV 0NHW 0NHX 0NJ00 0NJ04 0NJB0 0NJB4 0NJW0 0NJW4 
 0NN1 0NN2 0NN3 0NN4 0NN5 0NN6 0NN7 0NN8 0NNB0 0NNB4 0NNC 0NND 0NNF 0NNG 0NNH 0NNJ 0NNK 0NNL 0NNM 0NNN 0NNP 0NNQ 
 0NNR 0NNS 0NNT 0NNV 0NNX 0NP00 0NP030 0NP033 0NP034 0NP037 0NP03J 0NP03K 0NP03M 0NP03S 0NP04 0NP0X4 0NP0XM 
 0NP0XS 0NPB0 0NPB4 0NPW0 0NPW30 0NPW34 0NPW37 0NPW3J 0NPW3K 0NPW3M 0NPW4 0NPWX4 0NQ00 0NQ03 0NQ04 0NQ10 0NQ13 
 0NQ14 0NQ2 0NQ30 0NQ33 0NQ34 0NQ40 0NQ43 0NQ44 0NQ50 0NQ53 0NQ54 0NQ60 0NQ63 0NQ64 0NQ70 0NQ73 0NQ74 0NQ8 0NQB0 
 0NQB3 0NQB4 0NQC0 0NQC3 0NQC4 0NQD 0NQF0 0NQF3 0NQF4 0NQG0 0NQG3 0NQG4 0NQH0 0NQH3 0NQH4 0NQJ0 0NQJ3 0NQJ4 
 0NQK0 0NQK3 0NQK4 0NQL0 0NQL3 0NQL4 0NQM0 0NQM3 0NQM4 0NQN0 0NQN3 0NQN4 0NQP0 0NQP3 0NQP4 0NQQ0 0NQQ3 0NQQ4 
 0NQR0 0NQR3 0NQR4 0NQS 0NQT0 0NQT3 0NQT4 0NQV0 0NQV3 0NQV4 0NQX0 0NQX3 0NQX4 0NR 0NS00 0NS03 0NS04 0NS10 0NS13 
 0NS14 0NS2 0NS30 0NS33 0NS34 0NS40 0NS43 0NS44 0NS50 0NS53 0NS54 0NS60 0NS63 0NS64 0NS70 0NS73 0NS74 0NS8 0NSB0 
 0NSB4 0NSC0 0NSC4 0NSD 0NSF0 0NSF4 0NSG0 0NSG4 0NSH0 0NSH4 0NSJ0 0NSJ4 0NSK0 0NSK4 0NSL0 0NSL4 0NSM0 0NSM4 
 0NSN0 0NSN4 0NSP0 0NSP4 0NSQ0 0NSQ4 0NSR0 0NSR4 0NSS 0NST0 0NST4 0NSV0 0NSV4 0NSX0 0NSX4 0NT 0NU 0NW00 0NW03 
 0NW04 0NWB0 0NWB4 0NWW0 0NWW3 0NWW4 0P5 0P8 0P900 0P904 0P910 0P914 0P920 0P924 0P930 0P934 0P940 0P944 0P950 
 0P954 0P960 0P964 0P970 0P974 0P980 0P984 0P990 0P994 0P9B0 0P9B4 0P9C0 0P9C4 0P9D0 0P9D4 0P9F0 0P9F4 0P9G0 
 0P9G4 0P9H0 0P9H4 0P9J0 0P9J4 0P9K0 0P9K4 0P9L0 0P9L4 0P9M0 0P9M4 0P9N0 0P9N4 0P9P0 0P9P4 0P9Q0 0P9Q4 0P9R0 
 0P9R4 0P9S0 0P9S4 0P9T0 0P9T4 0P9V0 0P9V4 0PB00 0PB03ZZ 0PB04 0PB10 0PB13ZZ 0PB14 0PB20 0PB23ZZ 0PB24 0PB30 
 0PB33ZZ 0PB34 0PB40 0PB43ZZ 0PB44 0PB50 0PB53ZZ 0PB54 0PB60 0PB63ZZ 0PB64 0PB70 0PB73ZZ 0PB74 0PB80 0PB83ZZ 
 0PB84 0PB90 0PB93ZZ 0PB94 0PBB0 0PBB3ZZ 0PBB4 0PBC0 0PBC3ZZ 0PBC4 0PBD0 0PBD3ZZ 0PBD4 0PBF0 0PBF3ZZ 0PBF4 0PBG0 
 0PBG3ZZ 0PBG4 0PBH0 0PBH3ZZ 0PBH4 0PBJ0 0PBJ3ZZ 0PBJ4 0PBK0 0PBK3ZZ 0PBK4 0PBL0 0PBL3ZZ 0PBL4 0PBM0 0PBM3ZZ 
 0PBM4 0PBN0 0PBN3ZZ 0PBN4 0PBP0 0PBP3ZZ 0PBP4 0PBQ0 0PBQ3ZZ 0PBQ4 0PBR0 0PBR3ZZ 0PBR4 0PBS0 0PBS3ZZ 0PBS4 0PBT0 
 0PBT3ZZ 0PBT4 0PBV0 0PBV3ZZ 0PBV4 0PC 0PD 0PH0 0PH1 0PH2 0PH3 0PH4 0PH5 0PH6 0PH7 0PH8 0PH9 0PHB 0PHC0 0PHC34 
 0PHC35 0PHC36 0PHC3B 0PHC3C 0PHC3D 0PHC4 0PHD0 0PHD34 0PHD35 0PHD36 0PHD3B 0PHD3C 0PHD3D 0PHD4 0PHF0 0PHF34 
 0PHF35 0PHF36 0PHF37 0PHF3B 0PHF3C 0PHF3D 0PHF4 0PHG0 0PHG34 0PHG35 0PHG36 0PHG37 0PHG3B 0PHG3C 0PHG3D 0PHG4 
 0PHH0 0PHH34 0PHH35 0PHH36 0PHH3B 0PHH3C 0PHH3D 0PHH4 0PHJ0 0PHJ34 0PHJ35 0PHJ36 0PHJ3B 0PHJ3C 0PHJ3D 0PHJ4 
 0PHK0 0PHK34 0PHK35 0PHK36 0PHK3B 0PHK3C 0PHK3D 0PHK4 0PHL0 0PHL34 0PHL35 0PHL36 0PHL3B 0PHL3C 0PHL3D 0PHL4 
 0PHM 0PHN 0PHP 0PHQ 0PHR 0PHS 0PHT 0PHV 0PHY 0PJY0 0PJY4 0PN 0PP00 0PP03 0PP04 0PP10 0PP13 0PP14 0PP20 0PP23 
 0PP24 0PP30 0PP33 0PP34 0PP40 0PP43 0PP44 0PP50 0PP53 0PP54 0PP60 0PP63 0PP64 0PP70 0PP73 0PP74 0PP80 0PP83 
 0PP84 0PP90 0PP93 0PP94 0PPB0 0PPB3 0PPB4 0PPC0 0PPC3 0PPC4 0PPD0 0PPD3 0PPD4 0PPF0 0PPF3 0PPF4 0PPG0 0PPG3 
 0PPG4 0PPH0 0PPH3 0PPH4 0PPJ0 0PPJ3 0PPJ4 0PPK0 0PPK3 0PPK4 0PPL0 0PPL3 0PPL4 0PPM0 0PPM3 0PPM4 0PPN0 0PPN3 
 0PPN4 0PPP0 0PPP3 0PPP4 0PPQ0 0PPQ3 0PPQ4 0PPR0 0PPR3 0PPR4 0PPS0 0PPS3 0PPS4 0PPT0 0PPT3 0PPT4 0PPV0 0PPV3 
 0PPV4 0PPY0 0PPY3M 0PPY4 0PQ00 0PQ03 0PQ04 0PQ10 0PQ13 0PQ14 0PQ20 0PQ23 0PQ24 0PQ30 0PQ33 0PQ34 0PQ40 0PQ43 
 0PQ44 0PQ50 0PQ53 0PQ54 0PQ60 0PQ63 0PQ64 0PQ70 0PQ73 0PQ74 0PQ80 0PQ83 0PQ84 0PQ90 0PQ93 0PQ94 0PQB0 0PQB3 
 0PQB4 0PQC0 0PQC3 0PQC4 0PQD0 0PQD3 0PQD4 0PQF0 0PQF3 0PQF4 0PQG0 0PQG3 0PQG4 0PQH0 0PQH3 0PQH4 0PQJ0 0PQJ3 
 0PQJ4 0PQK0 0PQK3 0PQK4 0PQL0 0PQL3 0PQL4 0PQM0 0PQM3 0PQM4 0PQN0 0PQN3 0PQN4 0PQP0 0PQP3 0PQP4 0PQQ0 0PQQ3 
 0PQQ4 0PQR0 0PQR3 0PQR4 0PQS0 0PQS3 0PQS4 0PQT0 0PQT3 0PQT4 0PQV0 0PQV3 0PQV4 0PR 0PS00 0PS030 0PS034 0PS04 
 0PS10 0PS134 0PS14 0PS20 0PS234 0PS24 0PS30 0PS33 0PS34 0PS40 0PS43 0PS44 0PS50 0PS534 0PS54 0PS60 0PS634 0PS64 
 0PS70 0PS734 0PS74 0PS80 0PS834 0PS84 0PS90 0PS934 0PS94 0PSB0 0PSB34 0PSB4 0PSC0 0PSC34 0PSC35 0PSC36 0PSC3B 
 0PSC3C 0PSC3D 0PSC4 0PSD0 0PSD34 0PSD35 0PSD36 0PSD3B 0PSD3C 0PSD3D 0PSD4 0PSF0 0PSF34 0PSF35 0PSF36 0PSF3B 
 0PSF3C 0PSF3D 0PSF4 0PSG0 0PSG34 0PSG35 0PSG36 0PSG3B 0PSG3C 0PSG3D 0PSG4 0PSH0 0PSH34 0PSH35 0PSH36 0PSH3B 
 0PSH3C 0PSH3D 0PSH4 0PSJ0 0PSJ34 0PSJ35 0PSJ36 0PSJ3B 0PSJ3C 0PSJ3D 0PSJ4 0PSK0 0PSK34 0PSK35 0PSK36 0PSK3B 
 0PSK3C 0PSK3D 0PSK4 0PSL0 0PSL34 0PSL35 0PSL36 0PSL3B 0PSL3C 0PSL3D 0PSL4 0PSM0 0PSM34 0PSM35 0PSM4 0PSN0 
 0PSN34 0PSN35 0PSN4 0PSP0 0PSP34 0PSP35 0PSP4 0PSQ0 0PSQ34 0PSQ35 0PSQ4 0PSR0 0PSR34 0PSR35 0PSR4 0PSS0 0PSS34 
 0PSS35 0PSS4 0PST0 0PST34 0PST35 0PST4 0PSV0 0PSV34 0PSV35 0PSV4 0PT 0PU 0PW00 0PW03 0PW04 0PW10 0PW13 0PW14 
 0PW20 0PW23 0PW24 0PW30 0PW33 0PW34 0PW40 0PW43 0PW44 0PW50 0PW53 0PW54 0PW60 0PW63 0PW64 0PW70 0PW73 0PW74 
 0PW80 0PW83 0PW84 0PW90 0PW93 0PW94 0PWB0 0PWB3 0PWB4 0PWC0 0PWC3 0PWC4 0PWD0 0PWD3 0PWD4 0PWF0 0PWF3 0PWF4 
 0PWG0 0PWG3 0PWG4 0PWH0 0PWH3 0PWH4 0PWJ0 0PWJ3 0PWJ4 0PWK0 0PWK3 0PWK4 0PWL0 0PWL3 0PWL4 0PWM0 0PWM3 0PWM4 
 0PWN0 0PWN3 0PWN4 0PWP0 0PWP3 0PWP4 0PWQ0 0PWQ3 0PWQ4 0PWR0 0PWR3 0PWR4 0PWS0 0PWS3 0PWS4 0PWT0 0PWT3 0PWT4 
 0PWV0 0PWV3 0PWV4 0PWY0 0PWY3 0PWY4 0Q5 0Q8 0Q900 0Q904 0Q910 0Q914 0Q920 0Q924 0Q930 0Q934 0Q940 0Q944 0Q950 
 0Q954 0Q960 0Q964 0Q970 0Q974 0Q980 0Q984 0Q990 0Q994 0Q9B0 0Q9B4 0Q9C0 0Q9C4 0Q9D0 0Q9D4 0Q9F0 0Q9F4 0Q9G0 
 0Q9G4 0Q9H0 0Q9H4 0Q9J0 0Q9J4 0Q9K0 0Q9K4 0Q9L0 0Q9L4 0Q9M0 0Q9M4 0Q9N0 0Q9N4 0Q9P0 0Q9P4 0Q9Q0 0Q9Q4 0Q9R0 
 0Q9R4 0Q9S0 0Q9S4 0QB00 0QB03ZZ 0QB04 0QB10 0QB13ZZ 0QB14 0QB20 0QB23ZZ 0QB24 0QB30 0QB33ZZ 0QB34 0QB40 0QB43ZZ 
 0QB44 0QB50 0QB53ZZ 0QB54 0QB60 0QB63ZZ 0QB64 0QB70 0QB73ZZ 0QB74 0QB80 0QB83ZZ 0QB84 0QB90 0QB93ZZ 0QB94 0QBB0 
 0QBB3ZZ 0QBB4 0QBC0 0QBC3ZZ 0QBC4 0QBD0 0QBD3ZZ 0QBD4 0QBF0 0QBF3ZZ 0QBF4 0QBG0 0QBG3ZZ 0QBG4 0QBH0 0QBH3ZZ 
 0QBH4 0QBJ0 0QBJ3ZZ 0QBJ4 0QBK0 0QBK3ZZ 0QBK4 0QBL0 0QBL3ZZ 0QBL4 0QBM0 0QBM3ZZ 0QBM4 0QBN0 0QBN3Z2 0QBN3ZZ 
 0QBN4 0QBP0 0QBP3Z2 0QBP3ZZ 0QBP4 0QBQ0 0QBQ3ZZ 0QBQ4 0QBR0 0QBR3ZZ 0QBR4 0QBS0 0QBS3ZZ 0QBS4 0QC 0QD 0QH0 0QH1 
 0QH2 0QH3 0QH4 0QH5 0QH60 0QH634 0QH635 0QH636 0QH63B 0QH63C 0QH63D 0QH64 0QH70 0QH734 0QH735 0QH736 0QH73B 
 0QH73C 0QH73D 0QH74 0QH80 0QH834 0QH835 0QH836 0QH837 0QH83B 0QH83C 0QH83D 0QH84 0QH90 0QH934 0QH935 0QH936 
 0QH937 0QH93B 0QH93C 0QH93D 0QH94 0QHB0 0QHB34 0QHB35 0QHB36 0QHB3B 0QHB3C 0QHB3D 0QHB4 0QHC0 0QHC34 0QHC35 
 0QHC36 0QHC3B 0QHC3C 0QHC3D 0QHC4 0QHD 0QHF 0QHG0 0QHG34 0QHG35 0QHG36 0QHG37 0QHG3B 0QHG3C 0QHG3D 0QHG4 0QHH0 
 0QHH34 0QHH35 0QHH36 0QHH37 0QHH3B 0QHH3C 0QHH3D 0QHH4 0QHJ0 0QHJ34 0QHJ35 0QHJ36 0QHJ3B 0QHJ3C 0QHJ3D 0QHJ4 
 0QHK0 0QHK34 0QHK35 0QHK36 0QHK3B 0QHK3C 0QHK3D 0QHK4 0QHL 0QHM 0QHN 0QHP 0QHQ 0QHR 0QHS 0QHY 0QJY0 0QJY4 0QN 
 0QP00 0QP03 0QP04 0QP10 0QP13 0QP14 0QP20 0QP23 0QP24 0QP30 0QP33 0QP34 0QP40 0QP43 0QP44 0QP50 0QP53 0QP54 
 0QP60 0QP63 0QP64 0QP70 0QP73 0QP74 0QP80 0QP83 0QP84 0QP90 0QP93 0QP94 0QPB0 0QPB3 0QPB4 0QPC0 0QPC3 0QPC4 
 0QPD0 0QPD3 0QPD4 0QPF0 0QPF3 0QPF4 0QPG0 0QPG3 0QPG4 0QPH0 0QPH3 0QPH4 0QPJ0 0QPJ3 0QPJ4 0QPK0 0QPK3 0QPK4 
 0QPL0 0QPL3 0QPL4 0QPM0 0QPM3 0QPM4 0QPN0 0QPN3 0QPN4 0QPP0 0QPP3 0QPP4 0QPQ0 0QPQ3 0QPQ4 0QPR0 0QPR3 0QPR4 
 0QPS0 0QPS3 0QPS4 0QPY0 0QPY3M 0QPY4 0QQ00 0QQ03 0QQ04 0QQ10 0QQ13 0QQ14 0QQ20 0QQ23 0QQ24 0QQ30 0QQ33 0QQ34 
 0QQ40 0QQ43 0QQ44 0QQ50 0QQ53 0QQ54 0QQ60 0QQ63 0QQ64 0QQ70 0QQ73 0QQ74 0QQ80 0QQ83 0QQ84 0QQ90 0QQ93 0QQ94 
 0QQB0 0QQB3 0QQB4 0QQC0 0QQC3 0QQC4 0QQD0 0QQD3 0QQD4 0QQF0 0QQF3 0QQF4 0QQG0 0QQG3 0QQG4 0QQH0 0QQH3 0QQH4 
 0QQJ0 0QQJ3 0QQJ4 0QQK0 0QQK3 0QQK4 0QQL0 0QQL3 0QQL4 0QQM0 0QQM3 0QQM4 0QQN0 0QQN3 0QQN4 0QQP0 0QQP3 0QQP4 
 0QQQ0 0QQQ3 0QQQ4 0QQR0 0QQR3 0QQR4 0QQS0 0QQS3 0QQS4 0QR 0QS00 0QS03 0QS04 0QS10 0QS13 0QS14 0QS20 0QS234 
 0QS235 0QS24 0QS30 0QS334 0QS335 0QS34 0QS40 0QS434 0QS44 0QS50 0QS534 0QS54 0QS60 0QS634 0QS635 0QS636 0QS63B 
 0QS63C 0QS63D 0QS64 0QS70 0QS734 0QS735 0QS736 0QS73B 0QS73C 0QS73D 0QS74 0QS80 0QS834 0QS835 0QS836 0QS83B 
 0QS83C 0QS83D 0QS84 0QS90 0QS934 0QS935 0QS936 0QS93B 0QS93C 0QS93D 0QS94 0QSB0 0QSB34 0QSB35 0QSB36 0QSB3B 
 0QSB3C 0QSB3D 0QSB4 0QSC0 0QSC34 0QSC35 0QSC36 0QSC3B 0QSC3C 0QSC3D 0QSC4 0QSD0 0QSD34 0QSD35 0QSD4 0QSF0 
 0QSF34 0QSF35 0QSF4 0QSG0 0QSG34 0QSG35 0QSG36 0QSG3B 0QSG3C 0QSG3D 0QSG4 0QSH0 0QSH34 0QSH35 0QSH36 0QSH3B 
 0QSH3C 0QSH3D 0QSH4 0QSJ0 0QSJ34 0QSJ35 0QSJ36 0QSJ3B 0QSJ3C 0QSJ3D 0QSJ4 0QSK0 0QSK34 0QSK35 0QSK36 0QSK3B 
 0QSK3C 0QSK3D 0QSK4 0QSL0 0QSL34 0QSL35 0QSL4 0QSM0 0QSM34 0QSM35 0QSM4 0QSN0 0QSN34 0QSN35 0QSN4 0QSP0 0QSP34 
 0QSP35 0QSP4 0QSQ0 0QSQ34 0QSQ35 0QSQ4 0QSR0 0QSR34 0QSR35 0QSR4 0QSS0 0QSS3 0QSS4 0QT 0QU 0QW00 0QW03 0QW04 
 0QW10 0QW13 0QW14 0QW20 0QW23 0QW24 0QW30 0QW33 0QW34 0QW40 0QW43 0QW44 0QW50 0QW53 0QW54 0QW60 0QW63 0QW64 
 0QW70 0QW73 0QW74 0QW80 0QW83 0QW84 0QW90 0QW93 0QW94 0QWB0 0QWB3 0QWB4 0QWC0 0QWC3 0QWC4 0QWD0 0QWD3 0QWD4 
 0QWF0 0QWF3 0QWF4 0QWG0 0QWG3 0QWG4 0QWH0 0QWH3 0QWH4 0QWJ0 0QWJ3 0QWJ4 0QWK0 0QWK3 0QWK4 0QWL0 0QWL3 0QWL4 
 0QWM0 0QWM3 0QWM4 0QWN0 0QWN3 0QWN4 0QWP0 0QWP3 0QWP4 0QWQ0 0QWQ3 0QWQ4 0QWR0 0QWR3 0QWR4 0QWS0 0QWS3 0QWS4 
 0QWY0 0QWY3 0QWY4 0R50 0R51 0R530 0R534 0R54 0R550 0R554 0R56 0R590 0R594 0R5A 0R5B0 0R5B4 0R5C 0R5D 0R5E 0R5F 
 0R5G 0R5H 0R5J 0R5K 0R5L 0R5M 0R5N 0R5P 0R5Q 0R5R 0R5S 0R5T 0R5U 0R5V 0R5W 0R5X 0R900 0R904 0R910 0R914 0R930 
 0R934 0R940 0R944 0R950 0R954 0R960 0R964 0R990 0R994 0R9A0 0R9A4 0R9B0 0R9B4 0R9C0 0R9C4 0R9D0 0R9D4 0R9E0 
 0R9E4 0R9F0 0R9F4 0R9G0 0R9G4 0R9H0 0R9H4 0R9J0 0R9J4 0R9K0 0R9K4 0R9L0 0R9L4 0R9M0 0R9M4 0R9N0 0R9N4 0R9P0 
 0R9P4 0R9Q0 0R9Q4 0R9R0 0R9R4 0R9S0 0R9S4 0R9T0 0R9T4 0R9U0 0R9U4 0R9V0 0R9V4 0R9W0 0R9W4 0R9X0 0R9X4 0RB00 
 0RB03ZZ 0RB04 0RB10 0RB13ZZ 0RB14 0RB30 0RB33ZZ 0RB34 0RB40 0RB43ZZ 0RB44 0RB50 0RB53ZZ 0RB54 0RB60 0RB63ZZ 
 0RB64 0RB90 0RB93ZZ 0RB94 0RBA0 0RBA3ZZ 0RBA4 0RBB0 0RBB3ZZ 0RBB4 0RBC0 0RBC3ZZ 0RBC4 0RBD0 0RBD3ZZ 0RBD4 0RBE0 
 0RBE3ZZ 0RBE4 0RBF0 0RBF3ZZ 0RBF4 0RBG0 0RBG3ZZ 0RBG4 0RBH0 0RBH3ZZ 0RBH4 0RBJ0 0RBJ3ZZ 0RBJ4 0RBK0 0RBK3ZZ 
 0RBK4 0RBL0 0RBL3ZZ 0RBL4 0RBM0 0RBM3ZZ 0RBM4 0RBN0 0RBN3ZZ 0RBN4 0RBP0 0RBP3ZZ 0RBP4 0RBQ0 0RBQ3ZZ 0RBQ4 0RBR0 
 0RBR3ZZ 0RBR4 0RBS0 0RBS3ZZ 0RBS4 0RBT0 0RBT3ZZ 0RBT4 0RBU0 0RBU3ZZ 0RBU4 0RBV0 0RBV3ZZ 0RBV4 0RBW0 0RBW3ZZ 
 0RBW4 0RBX0 0RBX3ZZ 0RBX4 0RC 0RG0 0RG1 0RG2 0RG4 0RG6 0RG7 0RG8 0RGA07 0RGA0A 0RGA0J 0RGA0K 0RGA0Z 0RGA37 
 0RGA3A 0RGA3J 0RGA3K 0RGA3Z 0RGA47 0RGA4A 0RGA4J 0RGA4K 0RGA4Z 0RGC 0RGD 0RGE 0RGF 0RGG 0RGH 0RGJ 0RGK 0RGL 
 0RGM 0RGN 0RGP 0RGQ 0RGR 0RGS 0RGT 0RGU 0RGV 0RGW 0RGX 0RH00 0RH034 0RH03B 0RH03C 0RH03D 0RH04 0RH10 0RH134 
 0RH13B 0RH13C 0RH13D 0RH14 0RH30 0RH34 0RH40 0RH434 0RH43B 0RH43C 0RH43D 0RH44 0RH50 0RH54 0RH60 0RH634 0RH63B 
 0RH63C 0RH63D 0RH64 0RH90 0RH94 0RHA0 0RHA34 0RHA3B 0RHA3C 0RHA3D 0RHA4 0RHB0 0RHB4 0RHC0 0RHC34 0RHC4 0RHD0 
 0RHD34 0RHD4 0RHE0 0RHE34 0RHE4 0RHF0 0RHF34 0RHF4 0RHG0 0RHG34 0RHG4 0RHH0 0RHH34 0RHH4 0RHJ0 0RHJ34 0RHJ4 
 0RHK0 0RHK34 0RHK4 0RHL0 0RHL34 0RHL35 0RHL4 0RHM0 0RHM34 0RHM35 0RHM4 0RHN0 0RHN34 0RHN35 0RHN4 0RHP0 0RHP34 
 0RHP35 0RHP4 0RHQ0 0RHQ34 0RHQ35 0RHQ4 0RHR0 0RHR34 0RHR35 0RHR4 0RHS0 0RHS34 0RHS35 0RHS4 0RHT0 0RHT34 0RHT35 
 0RHT4 0RHU0 0RHU34 0RHU35 0RHU4 0RHV0 0RHV34 0RHV35 0RHV4 0RHW0 0RHW34 0RHW35 0RHW4 0RHX0 0RHX34 0RHX35 0RHX4 
 0RJ00 0RJ04 0RJ10 0RJ14 0RJ30 0RJ34 0RJ40 0RJ44 0RJ50 0RJ54 0RJ60 0RJ64 0RJ90 0RJ94 0RJA0 0RJA4 0RJB0 0RJB4 
 0RJC0 0RJC4 0RJD0 0RJD4 0RJE0 0RJE4 0RJF0 0RJF4 0RJG0 0RJG4 0RJH0 0RJH4 0RJJ0 0RJJ4 0RJK0 0RJK4 0RJL0 0RJL4 
 0RJM0 0RJM4 0RJN0 0RJN4 0RJP0 0RJP4 0RJQ0 0RJQ4 0RJR0 0RJR4 0RJS0 0RJS4 0RJT0 0RJT4 0RJU0 0RJU4 0RJV0 0RJV4 
 0RJW0 0RJW4 0RJX0 0RJX4 0RN00 0RN03 0RN04 0RN10 0RN13 0RN14 0RN30 0RN33 0RN34 0RN40 0RN43 0RN44 0RN50 0RN53 
 0RN54 0RN60 0RN63 0RN64 0RN90 0RN93 0RN94 0RNA0 0RNA3 0RNA4 0RNB0 0RNB3 0RNB4 0RNC0 0RNC3 0RNC4 0RND0 0RND3 
 0RND4 0RNE0 0RNE3 0RNE4 0RNF0 0RNF3 0RNF4 0RNG0 0RNG3 0RNG4 0RNH0 0RNH3 0RNH4 0RNJ0 0RNJ3 0RNJ4 0RNK0 0RNK3 
 0RNK4 0RNL0 0RNL3 0RNL4 0RNM0 0RNM3 0RNM4 0RNN0 0RNN3 0RNN4 0RNP0 0RNP3 0RNP4 0RNQ0 0RNQ3 0RNQ4 0RNR0 0RNR3 
 0RNR4 0RNS0 0RNS3 0RNS4 0RNT0 0RNT3 0RNT4 0RNU0 0RNU3 0RNU4 0RNV0 0RNV3 0RNV4 0RNW0 0RNW3 0RNW4 0RNX0 0RNX3 
 0RNX4 0RP00 0RP034 0RP037 0RP03A 0RP03J 0RP03K 0RP04 0RP10 0RP134 0RP137 0RP13A 0RP13J 0RP13K 0RP14 0RP30 
 0RP337 0RP33J 0RP33K 0RP34 0RP40 0RP434 0RP437 0RP43A 0RP43J 0RP43K 0RP44 0RP50 0RP537 0RP53J 0RP53K 0RP54 
 0RP60 0RP634 0RP637 0RP63A 0RP63J 0RP63K 0RP64 0RP90 0RP937 0RP93J 0RP93K 0RP94 0RPA0 0RPA34 0RPA37 0RPA3A 
 0RPA3J 0RPA3K 0RPA4 0RPB0 0RPB37 0RPB3J 0RPB3K 0RPB4 0RPC0 0RPC34 0RPC37 0RPC3J 0RPC3K 0RPC4 0RPCX4 0RPD0 
 0RPD34 0RPD37 0RPD3J 0RPD3K 0RPD4 0RPDX4 0RPE0 0RPE34 0RPE37 0RPE3J 0RPE3K 0RPE4 0RPF0 0RPF34 0RPF37 0RPF3J 
 0RPF3K 0RPF4 0RPG0 0RPG34 0RPG37 0RPG3J 0RPG3K 0RPG4 0RPH0 0RPH34 0RPH37 0RPH3J 0RPH3K 0RPH4 0RPJ0 0RPJ34 
 0RPJ37 0RPJ3J 0RPJ3K 0RPJ4 0RPK0 0RPK34 0RPK37 0RPK3J 0RPK3K 0RPK4 0RPL0 0RPL34 0RPL35 0RPL37 0RPL3J 0RPL3K 
 0RPL4 0RPM0 0RPM34 0RPM35 0RPM37 0RPM3J 0RPM3K 0RPM4 0RPN0 0RPN34 0RPN35 0RPN37 0RPN3J 0RPN3K 0RPN4 0RPP0 
 0RPP34 0RPP35 0RPP37 0RPP3J 0RPP3K 0RPP4 0RPQ0 0RPQ34 0RPQ35 0RPQ37 0RPQ3J 0RPQ3K 0RPQ4 0RPR0 0RPR34 0RPR35 
 0RPR37 0RPR3J 0RPR3K 0RPR4 0RPS0 0RPS34 0RPS35 0RPS37 0RPS3J 0RPS3K 0RPS4 0RPT0 0RPT34 0RPT35 0RPT37 0RPT3J 
 0RPT3K 0RPT4 0RPU0 0RPU34 0RPU35 0RPU37 0RPU3J 0RPU3K 0RPU4 0RPV0 0RPV34 0RPV35 0RPV37 0RPV3J 0RPV3K 0RPV4 
 0RPW0 0RPW34 0RPW35 0RPW37 0RPW3J 0RPW3K 0RPW4 0RPX0 0RPX34 0RPX35 0RPX37 0RPX3J 0RPX3K 0RPX4 0RQ00 0RQ03 0RQ04 
 0RQ10 0RQ13 0RQ14 0RQ30 0RQ33 0RQ34 0RQ40 0RQ43 0RQ44 0RQ50 0RQ53 0RQ54 0RQ60 0RQ63 0RQ64 0RQ90 0RQ93 0RQ94 
 0RQA0 0RQA3 0RQA4 0RQB0 0RQB3 0RQB4 0RQC0 0RQC3 0RQC4 0RQD0 0RQD3 0RQD4 0RQE0 0RQE3 0RQE4 0RQF0 0RQF3 0RQF4 
 0RQG0 0RQG3 0RQG4 0RQH0 0RQH3 0RQH4 0RQJ0 0RQJ3 0RQJ4 0RQK0 0RQK3 0RQK4 0RQL0 0RQL3 0RQL4 0RQM0 0RQM3 0RQM4 
 0RQN0 0RQN3 0RQN4 0RQP0 0RQP3 0RQP4 0RQQ0 0RQQ3 0RQQ4 0RQR0 0RQR3 0RQR4 0RQS0 0RQS3 0RQS4 0RQT0 0RQT3 0RQT4 
 0RQU0 0RQU3 0RQU4 0RQV0 0RQV3 0RQV4 0RQW0 0RQW3 0RQW4 0RQX0 0RQX3 0RQX4 0RR0 0RR1 0RR3 0RR4 0RR5 0RR6 0RR9 0RRA 
 0RRB 0RRC 0RRD 0RRE 0RRF 0RRG 0RRH 0RRJ00Z 0RRJ07 0RRJ0J6 0RRJ0J7 0RRJ0JZ 0RRJ0K 0RRK00Z 0RRK07 0RRK0J6 0RRK0J7 
 0RRK0JZ 0RRK0K 0RRL 0RRM 0RRN 0RRP 0RRQ 0RRR 0RRS 0RRT 0RRU 0RRV 0RRW 0RRX 0RS00 0RS04 0RS10 0RS14 0RS40 0RS44 
 0RS60 0RS64 0RSA0 0RSA4 0RSC0 0RSC4 0RSD0 0RSD4 0RSE0 0RSE4 0RSF0 0RSF4 0RSG0 0RSG4 0RSH0 0RSH4 0RSJ0 0RSJ4 
 0RSK0 0RSK4 0RSL0 0RSL4 0RSM0 0RSM4 0RSN0 0RSN4 0RSP0 0RSP4 0RSQ0 0RSQ4 0RSR0 0RSR4 0RSS0 0RSS4 0RST0 0RST4 
 0RSU0 0RSU4 0RSV0 0RSV4 0RSW0 0RSW4 0RSX0 0RSX4 0RT 0RU 0RW00 0RW03 0RW04 0RW10 0RW13 0RW14 0RW30 0RW33 0RW34 
 0RW40 0RW43 0RW44 0RW50 0RW53 0RW54 0RW60 0RW63 0RW64 0RW90 0RW93 0RW94 0RWA0 0RWA3 0RWA4 0RWB0 0RWB3 0RWB4 
 0RWC0 0RWC3 0RWC4 0RWD0 0RWD3 0RWD4 0RWE0 0RWE3 0RWE4 0RWF0 0RWF3 0RWF4 0RWG0 0RWG3 0RWG4 0RWH0 0RWH3 0RWH4 
 0RWJ0 0RWJ3 0RWJ4 0RWK0 0RWK3 0RWK4 0RWL0 0RWL3 0RWL4 0RWM0 0RWM3 0RWM4 0RWN0 0RWN3 0RWN4 0RWP0 0RWP3 0RWP4 
 0RWQ0 0RWQ3 0RWQ4 0RWR0 0RWR3 0RWR4 0RWS0 0RWS3 0RWS4 0RWT0 0RWT3 0RWT4 0RWU0 0RWU3 0RWU4 0RWV0 0RWV3 0RWV4 
 0RWW0 0RWW3 0RWW4 0RWX0 0RWX3 0RWX4 0S5 0S900 0S904 0S920 0S924 0S930 0S934 0S940 0S944 0S950 0S954 0S960 0S964 
 0S970 0S974 0S980 0S984 0S990 0S994 0S9B0 0S9B4 0S9C0 0S9C4 0S9D0 0S9D4 0S9F0 0S9F4 0S9G0 0S9G4 0S9H0 0S9H4 
 0S9J0 0S9J4 0S9K0 0S9K4 0S9L0 0S9L4 0S9M0 0S9M4 0S9N0 0S9N4 0S9P0 0S9P4 0S9Q0 0S9Q4 0SB00 0SB03ZZ 0SB04 0SB20 
 0SB23ZZ 0SB24 0SB30 0SB33ZZ 0SB34 0SB40 0SB43ZZ 0SB44 0SB50 0SB53ZZ 0SB54 0SB60 0SB63ZZ 0SB64 0SB70 0SB73ZZ 
 0SB74 0SB80 0SB83ZZ 0SB84 0SB90 0SB93ZZ 0SB94 0SBB0 0SBB3ZZ 0SBB4 0SBC0 0SBC3ZZ 0SBC4 0SBD0 0SBD3ZZ 0SBD4 0SBF0 
 0SBF3ZZ 0SBF4 0SBG0 0SBG3ZZ 0SBG4 0SBH0 0SBH3ZZ 0SBH4 0SBJ0 0SBJ3ZZ 0SBJ4 0SBK0 0SBK3ZZ 0SBK4 0SBL0 0SBL3ZZ 
 0SBL4 0SBM0 0SBM3ZZ 0SBM4 0SBN0 0SBN3ZZ 0SBN4 0SBP0 0SBP3ZZ 0SBP4 0SBQ0 0SBQ3ZZ 0SBQ4 0SC 0SG007 0SG00A 0SG00J 
 0SG00K 0SG00Z 0SG037 0SG03A 0SG03J 0SG03K 0SG03Z 0SG047 0SG04A 0SG04J 0SG04K 0SG04Z 0SG107 0SG10A 0SG10J 0SG10K 
 0SG10Z 0SG137 0SG13A 0SG13J 0SG13K 0SG13Z 0SG147 0SG14A 0SG14J 0SG14K 0SG14Z 0SG307 0SG30A 0SG30J 0SG30K 0SG30Z 
 0SG337 0SG33A 0SG33J 0SG33K 0SG33Z 0SG347 0SG34A 0SG34J 0SG34K 0SG34Z 0SG5 0SG6 0SG7 0SG8 0SG9 0SGB 0SGC 0SGD 
 0SGF 0SGG 0SGH 0SGJ 0SGK 0SGL 0SGM 0SGN 0SGP 0SGQ 0SH00 0SH034 0SH03B 0SH03C 0SH03D 0SH04 0SH20 0SH24 0SH30 
 0SH334 0SH33B 0SH33C 0SH33D 0SH34 0SH40 0SH44 0SH50 0SH534 0SH54 0SH60 0SH634 0SH64 0SH70 0SH734 0SH74 0SH80 
 0SH834 0SH84 0SH90 0SH934 0SH935 0SH94 0SHB0 0SHB34 0SHB35 0SHB4 0SHC0 0SHC34 0SHC35 0SHC4 0SHD0 0SHD34 0SHD35 
 0SHD4 0SHF0 0SHF34 0SHF35 0SHF4 0SHG0 0SHG34 0SHG35 0SHG4 0SHH0 0SHH34 0SHH35 0SHH4 0SHJ0 0SHJ34 0SHJ35 0SHJ4 
 0SHK0 0SHK34 0SHK35 0SHK4 0SHL0 0SHL34 0SHL35 0SHL4 0SHM0 0SHM34 0SHM35 0SHM4 0SHN0 0SHN34 0SHN35 0SHN4 0SHP0 
 0SHP34 0SHP35 0SHP4 0SHQ0 0SHQ34 0SHQ35 0SHQ4 0SJ00 0SJ04 0SJ20 0SJ24 0SJ30 0SJ34 0SJ40 0SJ44 0SJ50 0SJ54 0SJ60 
 0SJ64 0SJ70 0SJ74 0SJ80 0SJ84 0SJ90 0SJ94 0SJB0 0SJB4 0SJC0 0SJC4 0SJD0 0SJD4 0SJF0 0SJF4 0SJG0 0SJG4 0SJH0 
 0SJH4 0SJJ0 0SJJ4 0SJK0 0SJK4 0SJL0 0SJL4 0SJM0 0SJM4 0SJN0 0SJN4 0SJP0 0SJP4 0SJQ0 0SJQ4 0SN00 0SN03 0SN04 
 0SN20 0SN23 0SN24 0SN30 0SN33 0SN34 0SN40 0SN43 0SN44 0SN50 0SN53 0SN54 0SN60 0SN63 0SN64 0SN70 0SN73 0SN74 
 0SN80 0SN83 0SN84 0SN90 0SN93 0SN94 0SNB0 0SNB3 0SNB4 0SNC0 0SNC3 0SNC4 0SND0 0SND3 0SND4 0SNF0 0SNF3 0SNF4 
 0SNG0 0SNG3 0SNG4 0SNH0 0SNH3 0SNH4 0SNJ0 0SNJ3 0SNJ4 0SNK0 0SNK3 0SNK4 0SNL0 0SNL3 0SNL4 0SNM0 0SNM3 0SNM4 
 0SNN0 0SNN3 0SNN4 0SNP0 0SNP3 0SNP4 0SNQ0 0SNQ3 0SNQ4 0SP00 0SP034 0SP037 0SP03A 0SP03J 0SP03K 0SP04 0SP20 
 0SP237 0SP23J 0SP23K 0SP24 0SP30 0SP334 0SP337 0SP33A 0SP33J 0SP33K 0SP34 0SP40 0SP437 0SP43J 0SP43K 0SP44 
 0SP50 0SP534 0SP537 0SP53J 0SP53K 0SP54 0SP60 0SP634 0SP637 0SP63J 0SP63K 0SP64 0SP70 0SP734 0SP737 0SP73J 
 0SP73K 0SP74 0SP80 0SP834 0SP837 0SP83J 0SP83K 0SP84 0SP90 0SP934 0SP935 0SP937 0SP93J 0SP93K 0SP94 0SPA 0SPB0 
 0SPB34 0SPB35 0SPB37 0SPB3J 0SPB3K 0SPB4 0SPC0 0SPC34 0SPC35 0SPC37 0SPC3J 0SPC3K 0SPC3L 0SPC3M 0SPC3N 0SPC4 
 0SPD0 0SPD34 0SPD35 0SPD37 0SPD3J 0SPD3K 0SPD3L 0SPD3M 0SPD3N 0SPD4 0SPE 0SPF0 0SPF34 0SPF35 0SPF37 0SPF3J 
 0SPF3K 0SPF4 0SPG0 0SPG34 0SPG35 0SPG37 0SPG3J 0SPG3K 0SPG4 0SPH0 0SPH34 0SPH35 0SPH37 0SPH3J 0SPH3K 0SPH4 
 0SPJ0 0SPJ34 0SPJ35 0SPJ37 0SPJ3J 0SPJ3K 0SPJ4 0SPK0 0SPK34 0SPK35 0SPK37 0SPK3J 0SPK3K 0SPK4 0SPL0 0SPL34 
 0SPL35 0SPL37 0SPL3J 0SPL3K 0SPL4 0SPM0 0SPM34 0SPM35 0SPM37 0SPM3J 0SPM3K 0SPM4 0SPN0 0SPN34 0SPN35 0SPN37 
 0SPN3J 0SPN3K 0SPN4 0SPP0 0SPP34 0SPP35 0SPP37 0SPP3J 0SPP3K 0SPP4 0SPQ0 0SPQ34 0SPQ35 0SPQ37 0SPQ3J 0SPQ3K 
 0SPQ4 0SPR 0SPS 0SPT 0SPU 0SPV 0SPW 0SQ00 0SQ03 0SQ04 0SQ20 0SQ23 0SQ24 0SQ30 0SQ33 0SQ34 0SQ40 0SQ43 0SQ44 
 0SQ50 0SQ53 0SQ54 0SQ60 0SQ63 0SQ64 0SQ70 0SQ73 0SQ74 0SQ80 0SQ83 0SQ84 0SQ90 0SQ93 0SQ94 0SQB0 0SQB3 0SQB4 
 0SQC0 0SQC3 0SQC4 0SQD0 0SQD3 0SQD4 0SQF0 0SQF3 0SQF4 0SQG0 0SQG3 0SQG4 0SQH0 0SQH3 0SQH4 0SQJ0 0SQJ3 0SQJ4 
 0SQK0 0SQK3 0SQK4 0SQL0 0SQL3 0SQL4 0SQM0 0SQM3 0SQM4 0SQN0 0SQN3 0SQN4 0SQP0 0SQP3 0SQP4 0SQQ0 0SQQ3 0SQQ4 
 0SR0 0SR2 0SR3 0SR4 0SR5 0SR6 0SR7 0SR8 0SR9 0SRA 0SRB 0SRC06 0SRC07Z 0SRC0E 0SRC0J 0SRC0KZ 0SRC0L 0SRC0M 
 0SRC0N 0SRD06 0SRD07Z 0SRD0E 0SRD0J 0SRD0KZ 0SRD0L 0SRD0M 0SRD0N 0SRE 0SRF 0SRG 0SRH 0SRJ 0SRK 0SRL 0SRM 0SRN 
 0SRP 0SRQ 0SRR 0SRS 0SRT 0SRU 0SRV 0SRW 0SS00 0SS034 0SS04 0SS30 0SS334 0SS34 0SS50 0SS534 0SS54 0SS60 0SS634 
 0SS64 0SS70 0SS734 0SS74 0SS80 0SS834 0SS84 0SS90 0SS934 0SS94 0SSB0 0SSB34 0SSB4 0SSC0 0SSC4 0SSD0 0SSD4 0SSF0 
 0SSF4 0SSG0 0SSG4 0SSH0 0SSH4 0SSJ0 0SSJ4 0SSK0 0SSK4 0SSL0 0SSL4 0SSM0 0SSM4 0SSN0 0SSN4 0SSP0 0SSP4 0SSQ0 
 0SSQ4 0ST 0SU 0SW00 0SW03 0SW04 0SW20 0SW23 0SW24 0SW30 0SW33 0SW34 0SW40 0SW43 0SW44 0SW50 0SW53 0SW54 0SW60 
 0SW63 0SW64 0SW70 0SW73 0SW74 0SW80 0SW83 0SW84 0SW90 0SW93 0SW94 0SWA0 0SWA3 0SWA4 0SWB0 0SWB3 0SWB4 0SWC0 
 0SWC3 0SWC4 0SWD0 0SWD3 0SWD4 0SWE0 0SWE3 0SWE4 0SWF0 0SWF3 0SWF4 0SWG0 0SWG3 0SWG4 0SWH0 0SWH3 0SWH4 0SWJ0 
 0SWJ3 0SWJ4 0SWK0 0SWK3 0SWK4 0SWL0 0SWL3 0SWL4 0SWM0 0SWM3 0SWM4 0SWN0 0SWN3 0SWN4 0SWP0 0SWP3 0SWP4 0SWQ0 
 0SWQ3 0SWQ4 0SWR0 0SWR3 0SWR4 0SWS0 0SWS3 0SWS4 0SWT0 0SWT3 0SWT4 0SWU0 0SWU3 0SWU4 0SWV0 0SWV3 0SWV4 0SWW0 
 0SWW3 0SWW4 0T1 0T50 0T51 0T53 0T54 0T56 0T57 0T5B 0T5C 0T5D0 0T5D4 0T73 0T74 0T760 0T763Z 0T764 0T770 0T773Z 
 0T774 0T780 0T783Z 0T784 0T7B0 0T7B3 0T7B4 0T7C0 0T7C4 0T7D0 0T7D3Z 0T7D4 0T8 0T900 0T904 0T9070 0T907ZZ 0T9080 
 0T908ZZ 0T910 0T914 0T9170 0T917ZZ 0T9180 0T918ZZ 0T930 0T934 0T9370 0T937ZZ 0T9380 0T938ZZ 0T940 0T944 0T9470 
 0T947ZZ 0T9480 0T948ZZ 0T960 0T964 0T967ZZ 0T968ZZ 0T970 0T974 0T977ZZ 0T978ZZ 0T980 0T984 0T987ZZ 0T988ZZ 
 0T9B0 0T9B4 0T9C0 0T9C4 0T9D0 0T9D4 0TB00 0TB03ZZ 0TB04 0TB07ZZ 0TB08ZZ 0TB10 0TB13ZZ 0TB14 0TB17ZZ 0TB18ZZ 
 0TB30 0TB33ZZ 0TB34 0TB37ZZ 0TB38ZZ 0TB40 0TB43ZZ 0TB44 0TB47ZZ 0TB48ZZ 0TB60 0TB63ZZ 0TB64 0TB67ZZ 0TB68ZZ 
 0TB70 0TB73ZZ 0TB74 0TB77ZZ 0TB78ZZ 0TBB 0TBC 0TBD0 0TBD3ZZ 0TBD4 0TC00 0TC03 0TC04 0TC10 0TC13 0TC14 0TC30 
 0TC33 0TC34 0TC40 0TC43 0TC44 0TC60 0TC63 0TC64 0TC70 0TC73 0TC74 0TCB0 0TCB3 0TCB4 0TCC0 0TCC3 0TCC4 0TCD0 
 0TCD3 0TCD4 0TD 0TF30 0TF33 0TF34 0TF40 0TF43 0TF44 0TF60 0TF64 0TF70 0TF74 0TFB0 0TFB4 0TFC0 0TFC4 0TFD0 0TFD4 
 0TH50 0TH532 0TH54 0TH58Y 0TH90 0TH932 0TH93M 0TH94 0TH97M 0TH98M 0TH98Y 0THB0 0THB32 0THB3L 0THB3M 0THB4 
 0THB7L 0THB7M 0THB8L 0THB8M 0THB8Y 0THC 0THD0 0THD32 0THD3L 0THD4 0THD7L 0THD8L 0THDX2 0THDXL 0TJ50 0TJ54 0TJ90 
 0TJ94 0TJB0 0TJB4 0TJD0 0TJD4 0TL 0TM 0TN 0TP50 0TP530 0TP532 0TP533 0TP537 0TP53C 0TP53D 0TP53J 0TP53K 0TP54 
 0TP577 0TP57C 0TP57J 0TP57K 0TP587 0TP58C 0TP58J 0TP58K 0TP58Y 0TP90 0TP930 0TP932 0TP933 0TP937 0TP93C 0TP93D 
 0TP93J 0TP93K 0TP93M 0TP94 0TP977 0TP97C 0TP97J 0TP97K 0TP97M 0TP987 0TP98C 0TP98J 0TP98K 0TP98M 0TP98Y 0TP9XM 
 0TPB0 0TPB30 0TPB32 0TPB33 0TPB37 0TPB3C 0TPB3D 0TPB3J 0TPB3K 0TPB3L 0TPB3M 0TPB4 0TPB77 0TPB7C 0TPB7J 0TPB7K 
 0TPB7L 0TPB7M 0TPB87 0TPB8C 0TPB8J 0TPB8K 0TPB8L 0TPB8M 0TPB8Y 0TPBXM 0TPD0 0TPD30 0TPD32 0TPD33 0TPD37 0TPD3C 
 0TPD3D 0TPD3J 0TPD3K 0TPD3L 0TPD4 0TPD77 0TPD7C 0TPD7J 0TPD7K 0TPD7L 0TPD87 0TPD8C 0TPD8J 0TPD8K 0TPD8L 0TPDXL 
 0TQ0 0TQ1 0TQ3 0TQ4 0TQ6 0TQ7 0TQB 0TQC0 0TQC4 0TQD 0TR 0TS 0TT00ZZ 0TT04 0TT10ZZ 0TT14 0TT2 0TT3 0TT4 0TT6 
 0TT7 0TTB 0TTC 0TTD0 0TTD4 0TU 0TV 0TW50 0TW530 0TW532 0TW533 0TW537 0TW53C 0TW53D 0TW53J 0TW53K 0TW54 0TW570 
 0TW572 0TW573 0TW577 0TW57C 0TW57D 0TW57J 0TW57K 0TW58 0TW90 0TW930 0TW932 0TW933 0TW937 0TW93C 0TW93D 0TW93J 
 0TW93K 0TW93M 0TW94 0TW970 0TW972 0TW973 0TW977 0TW97C 0TW97D 0TW97J 0TW97K 0TW97M 0TW98 0TWB0 0TWB30 0TWB32 
 0TWB33 0TWB37 0TWB3C 0TWB3D 0TWB3J 0TWB3K 0TWB3L 0TWB3M 0TWB4 0TWB77 0TWB7C 0TWB7D 0TWB7J 0TWB7K 0TWB7L 0TWB7M 
 0TWB87 0TWB8C 0TWB8D 0TWB8J 0TWB8K 0TWB8L 0TWB8M 0TWB8Y 0TWD0 0TWD30 0TWD32 0TWD33 0TWD37 0TWD3C 0TWD3D 0TWD3J 
 0TWD3K 0TWD3L 0TWD4 0TWD72 0TWD73 0TWD77 0TWD7C 0TWD7D 0TWD7J 0TWD7K 0TWD7L 0TWD82 0TWD83 0TWD87 0TWD8C 0TWD8D 
 0TWD8J 0TWD8K 0TWD8L 0TY 0U1 0U5 0U75 0U76 0U77 0U79 0U7C0 0U7C4 0U7G0 0U7G3 0U7G4 0U7K 0U80 0U81 0U82 0U84 
 0U900 0U904 0U908 0U90X 0U910 0U914 0U918 0U91X 0U920 0U924 0U928 0U92X 0U940 0U944 0U948 0U950 0U954 0U957 
 0U958 0U960 0U964 0U967 0U968 0U970 0U974 0U977 0U978 0U990 0U994 0U997 0U998 0U9C0 0U9C4 0U9C8 0U9F0 0U9F4 
 0U9F7 0U9F8 0U9G0 0U9G4 0U9G8 0U9GX 0U9J 0U9K00 0U9K0ZZ 0U9K4 0U9L0ZZ 0U9M 0UB 0UC0 0UC1 0UC2 0UC4 0UC5 0UC6 
 0UC7 0UC90 0UC93 0UC94 0UCB 0UCC0 0UCC3 0UCC4 0UCC8 0UCF 0UCG0 0UCG3 0UCG4 0UCJ 0UCK0 0UCK4 0UCL 0UCM0 0UD 
 0UF50 0UF53 0UF54 0UF57 0UF58 0UF60 0UF63 0UF64 0UF67 0UF68 0UF70 0UF73 0UF74 0UF77 0UF78 0UF90 0UF93 0UF94 
 0UF97 0UF98 0UH30 0UH34 0UH80 0UH84 0UH90 0UHC0 0UHC4 0UHD0 0UHD4 0UHG0 0UHG4 0UHH0 0UHH33 0UHH4 0UJ30 0UJ34 
 0UJ80 0UJ84 0UJD0 0UJD4 0UJH0 0UJH4 0UJM0 0UL 0UM 0UN 0UP30 0UP330 0UP333 0UP34 0UP80 0UP830 0UP833 0UP837 
 0UP83C 0UP83D 0UP83J 0UP83K 0UP84 0UP877 0UP87C 0UP87J 0UP87K 0UP887 0UP88C 0UP88J 0UP88K 0UPD0 0UPD30 0UPD33 
 0UPD37 0UPD3D 0UPD3H 0UPD3J 0UPD3K 0UPD4 0UPD77 0UPD7J 0UPD7K 0UPD87 0UPD8J 0UPD8K 0UPH0 0UPH30 0UPH33 0UPH37 
 0UPH3D 0UPH3J 0UPH3K 0UPH4 0UPH77 0UPH7J 0UPH7K 0UPH87 0UPH8J 0UPH8K 0UPM0 0UQ0 0UQ1 0UQ2 0UQ4 0UQ5 0UQ6 0UQ7 
 0UQ9 0UQC 0UQF 0UQG0 0UQG3 0UQG4 0UQG8 0UQJ 0UQK0 0UQK3 0UQK4 0UQK7 0UQK8 0UQL 0UQM0 0US0 0US1 0US2 0US4 0US5 
 0US6 0US7 0US90 0US94 0US97 0US98 0USC 0USF 0USG 0UT 0UU 0UV 0UW30 0UW330 0UW333 0UW34 0UW80 0UW830 0UW833 
 0UW837 0UW83C 0UW83D 0UW83J 0UW83K 0UW84 0UW870 0UW873 0UW877 0UW87C 0UW87D 0UW87J 0UW87K 0UW880 0UW883 0UW887 
 0UW88C 0UW88D 0UW88J 0UW88K 0UWD0 0UWD30 0UWD33 0UWD37 0UWD3C 0UWD3D 0UWD3H 0UWD3J 0UWD3K 0UWD4 0UWD70 0UWD73 
 0UWD77 0UWD7C 0UWD7D 0UWD7H 0UWD7J 0UWD7K 0UWD80 0UWD83 0UWD87 0UWD8C 0UWD8D 0UWD8H 0UWD8J 0UWD8K 0UWH0 0UWH30 
 0UWH33 0UWH37 0UWH3D 0UWH3J 0UWH3K 0UWH4 0UWH70 0UWH73 0UWH77 0UWH7D 0UWH7J 0UWH7K 0UWH80 0UWH83 0UWH87 0UWH8D 
 0UWH8J 0UWH8K 0UWM0 0UY 0V1 0V50 0V51 0V52 0V53 0V550 0V554 0V56 0V57 0V59 0V5B 0V5C 0V5F 0V5G 0V5H 0V5J 0V5K 
 0V5L 0V5N0 0V5N4 0V5P0 0V5P4 0V5Q0 0V5Q4 0V5S 0V5T 0V7 0V900 0V904 0V9070 0V907ZZ 0V9080 0V908ZZ 0V910 0V914 
 0V920 0V924 0V930 0V934 0V950 0V954 0V960 0V964 0V970 0V974 0V990 0V994 0V9B0 0V9B4 0V9C0 0V9C4 0V9F0 0V9F4 
 0V9G0 0V9G4 0V9H0 0V9H4 0V9J0 0V9J4 0V9K0 0V9K4 0V9L0 0V9L4 0V9N0 0V9N4 0V9P0 0V9P4 0V9Q0 0V9Q4 0V9S0 0V9S4 
 0V9SX 0V9T0 0V9T4 0V9TX 0VB00 0VB03ZZ 0VB04 0VB07ZZ 0VB08ZZ 0VB10 0VB13ZZ 0VB14 0VB20 0VB23ZZ 0VB24 0VB30 
 0VB33ZZ 0VB34 0VB50 0VB54 0VB60 0VB63ZZ 0VB64 0VB70 0VB73ZZ 0VB74 0VB90 0VB93ZZ 0VB94 0VBB0 0VBB3ZZ 0VBB4 0VBC0 
 0VBC3ZZ 0VBC4 0VBF0 0VBF3ZZ 0VBF4 0VBF8ZZ 0VBG0 0VBG3ZZ 0VBG4 0VBG8ZZ 0VBH0 0VBH3ZZ 0VBH4 0VBH8ZZ 0VBJ0 0VBJ3ZZ 
 0VBJ4 0VBJ8ZZ 0VBK0 0VBK3ZZ 0VBK4 0VBK8ZZ 0VBL0 0VBL3ZZ 0VBL4 0VBL8ZZ 0VBN0 0VBN4 0VBP0 0VBP4 0VBQ0 0VBQ4 0VBS0 
 0VBS3ZZ 0VBS4 0VBSX 0VBT0 0VBT3ZZ 0VBT4 0VBTX 0VC0 0VC1 0VC2 0VC3 0VC50 0VC54 0VC60 0VC64 0VC70 0VC74 0VC9 0VCB 
 0VCC 0VCF 0VCG 0VCH 0VCJ 0VCK 0VCL 0VCN0 0VCN4 0VCP0 0VCP4 0VCQ0 0VCQ4 0VCS0 0VCS3 0VCS4 0VCT 0VH00 0VH04 0VH40 
 0VH44 0VH80 0VH84 0VHD0 0VHD4 0VHM0 0VHM4 0VHR0 0VHR4 0VHS0 0VHS4 0VJ40 0VJ44 0VJ80 0VJ84 0VJD0 0VJD4 0VJM0 
 0VJM4 0VJR0 0VJR4 0VJS0 0VJS4 0VLF0 0VLF4 0VLG0 0VLG4 0VLH0 0VLH4 0VLN0 0VLN3D 0VLN4 0VLN8D 0VLP0 0VLP3D 0VLP4 
 0VLP8D 0VLQ0 0VLQ3D 0VLQ4 0VLQ8D 0VM 0VN0 0VN1 0VN2 0VN3 0VN5 0VN6 0VN7 0VN90 0VN94 0VNB0 0VNB4 0VNC0 0VNC4 
 0VNF 0VNG 0VNH 0VNJ 0VNK 0VNL 0VNN 0VNP 0VNQ 0VNS 0VNT0 0VNT4 0VP40 0VP430 0VP433 0VP437 0VP43J 0VP43K 0VP44 
 0VP477 0VP47J 0VP47K 0VP487 0VP48J 0VP48K 0VP80 0VP84 0VPD0 0VPD30 0VPD33 0VPD37 0VPD3J 0VPD3K 0VPD4 0VPD77 
 0VPD7J 0VPD7K 0VPD87 0VPD8J 0VPD8K 0VPM0 0VPM30 0VPM33 0VPM37 0VPM3C 0VPM3J 0VPM3K 0VPM4 0VPM77 0VPM7C 0VPM7J 
 0VPM7K 0VPM87 0VPM8C 0VPM8J 0VPM8K 0VPR0 0VPR3D 0VPR4 0VPS0 0VPS30 0VPS33 0VPS37 0VPS3J 0VPS3K 0VPS4 0VPS77 
 0VPS7J 0VPS7K 0VPS87 0VPS8J 0VPS8K 0VQ0 0VQ1 0VQ2 0VQ3 0VQ50 0VQ54 0VQ60 0VQ64 0VQ70 0VQ74 0VQ9 0VQB 0VQC 0VQF 
 0VQG 0VQH 0VQJ 0VQK 0VQL 0VQN 0VQP 0VQQ 0VQS 0VQT 0VR 0VS 0VT00ZZ 0VT04ZZ 0VT07ZZ 0VT08ZZ 0VT1 0VT2 0VT3 0VT50 
 0VT54 0VT6 0VT7 0VT9 0VTB 0VTC 0VTF 0VTG 0VTH 0VTJ 0VTK 0VTL 0VTN 0VTP 0VTQ 0VTS 0VTT0 0VTT4 0VU1 0VU2 0VU3 
 0VU5 0VU6 0VU7 0VU9 0VUB 0VUC 0VUF 0VUG 0VUH 0VUJ 0VUK 0VUL 0VUN 0VUP 0VUQ 0VUS0 0VUS4 0VUT 0VW40 0VW430 0VW433 
 0VW437 0VW43J 0VW43K 0VW44 0VW470 0VW473 0VW477 0VW47J 0VW47K 0VW480 0VW483 0VW487 0VW48J 0VW48K 0VW80 0VW84 
 0VWD0 0VWD30 0VWD33 0VWD37 0VWD3J 0VWD3K 0VWD4 0VWD70 0VWD73 0VWD77 0VWD7J 0VWD7K 0VWD80 0VWD83 0VWD87 0VWD8J 
 0VWD8K 0VWM0 0VWM30 0VWM33 0VWM37 0VWM3C 0VWM3J 0VWM3K 0VWM4 0VWM70 0VWM73 0VWM77 0VWM7C 0VWM7J 0VWM7K 0VWM80 
 0VWM83 0VWM87 0VWM8C 0VWM8J 0VWM8K 0VWR0 0VWR4 0VWS0 0VWS30 0VWS33 0VWS37 0VWS3J 0VWS3K 0VWS4 0VWS70 0VWS73 
 0VWS77 0VWS7J 0VWS7K 0VWS80 0VWS83 0VWS87 0VWS8J 0VWS8K 0VX 0VY 0W0 0W11 0W190 0W193J9 0W193JB 0W193JG 0W193JJ 
 0W193JW 0W193JY 0W194 0W1B0 0W1B3J9 0W1B3JB 0W1B3JG 0W1B3JJ 0W1B3JW 0W1B3JY 0W1B4 0W1G0 0W1G3J6 0W1G3J9 0W1G3JB 
 0W1G3JG 0W1G3JJ 0W1G3JW 0W1G3JY 0W1G4 0W1J0 0W1J3J9 0W1J3JB 0W1J3JG 0W1J3JJ 0W1J3JW 0W1J3JY 0W1J4 0W30 0W31 
 0W32 0W33 0W34 0W35 0W36 0W38 0W39 0W3B 0W3C 0W3D 0W3F 0W3G 0W3H 0W3J 0W3K 0W3L 0W3M 0W3N 0W3P0 0W3P3 0W3P4 
 0W3P7 0W3Q 0W3R 0W4 0W904 0W910 0W914 0W9200 0W920ZZ 0W924 0W9300 0W930ZZ 0W934 0W9400 0W940ZZ 0W944 0W9500 
 0W950ZZ 0W954 0W9600 0W960ZZ 0W964 0W984 0W9940Z 0W994Z 0W9B40Z 0W9B4Z 0W9C00Z 0W9C0Z 0W9C40Z 0W9C4Z 0W9D0 
 0W9D4 0W9F0 0W9F4 0W9G0 0W9G4 0W9H0 0W9H4 0W9J0 0W9J4 0W9K4 0W9L4 0W9M4 0W9N00 0W9N0ZZ 0W9N4 0WB00ZZ 0WB03ZZ 
 0WB04 0WB0XZZ 0WB20ZZ 0WB23ZZ 0WB24 0WB2XZZ 0WB30 0WB33ZZ 0WB34 0WB3XZZ 0WB40ZZ 0WB43ZZ 0WB44 0WB4XZZ 0WB50ZZ 
 0WB53ZZ 0WB54 0WB5XZZ 0WB60ZZ 0WB63ZZ 0WB64 0WB6XZ2 0WB6XZZ 0WB80ZZ 0WB83ZZ 0WB84 0WB8XZZ 0WBC0 0WBC3ZZ 0WBC4 
 0WBF0 0WBF3ZZ 0WBF4 0WBFX 0WBH0 0WBH3ZZ 0WBH4 0WBK0ZZ 0WBK3ZZ 0WBK4 0WBKXZZ 0WBL0ZZ 0WBL3ZZ 0WBL4 0WBLXZZ 
 0WBM0ZZ 0WBM3ZZ 0WBM4 0WBMXZZ 0WBN0 0WBN3ZZ 0WBN4 0WBNX 0WC10 0WC13 0WC14 0WC30 0WC33 0WC34 0WC40 0WC44 0WC50 
 0WC54 0WC90 0WC94 0WCB0 0WCB4 0WCC0 0WCC3 0WCC4 0WCD0 0WCD3 0WCD4 0WCG0 0WCG3 0WCG4 0WCH0 0WCH3 0WCH4 0WCJ0 
 0WCJ3 0WCJ4 0WCP0 0WCP3 0WCP4 0WCQ0 0WCQ4 0WCQ7 0WCQ8 0WCR0 0WCR3 0WCR4 0WF10 0WF13 0WF14 0WF30 0WF33 0WF34 
 0WF90 0WF93 0WF94 0WFB0 0WFB3 0WFB4 0WFC0 0WFC3 0WFC4 0WFD 0WFG0 0WFG3 0WFG4 0WFJ0 0WFJ4 0WFP0 0WFP4 0WFQ0 
 0WFQ3 0WFQ4 0WFR0 0WFR4 0WH00 0WH04 0WH10 0WH13Y 0WH14 0WH20 0WH24 0WH30 0WH333 0WH33Y 0WH34 0WH40 0WH44 0WH50 
 0WH54 0WH60 0WH64 0WH80 0WH84 0WH90 0WH94 0WHB0 0WHB4 0WHC0 0WHC33 0WHC3G 0WHC3Y 0WHC4 0WHD0 0WHD33 0WHD3Y 
 0WHD4 0WHF0 0WHF33 0WHF3Y 0WHF4 0WHG0 0WHG3Y 0WHG4 0WHH0 0WHH33 0WHH3Y 0WHH4 0WHJ0 0WHJ33 0WHJ3Y 0WHJ4 0WHK0 
 0WHK4 0WHL0 0WHL4 0WHM0 0WHM4 0WHN0 0WHN33 0WHN3Y 0WHN4 0WHP0 0WHP4 0WHQ0 0WHQ33 0WHQ3Y 0WHQ4 0WHR0 0WHR4 0WJ04 
 0WJ10 0WJ14 0WJ24 0WJ34 0WJ44 0WJ54 0WJ60 0WJ64 0WJ80 0WJ84 0WJ90 0WJ94 0WJB0 0WJB4 0WJC0 0WJC4 0WJD4 0WJF0 
 0WJF4 0WJG0 0WJG4 0WJH0 0WJH4 0WJJ0 0WJJ4 0WJK4 0WJL4 0WJM4 0WJN0 0WJN4 0WJP0 0WJP4 0WJQ0 0WJQ4 0WJR0 0WJR4 0WM 
 0WP001 0WP007 0WP00J 0WP00K 0WP04 0WP100 0WP101 0WP10J 0WP10Y 0WP130 0WP13J 0WP13Y 0WP14 0WP201 0WP207 0WP20J 
 0WP20K 0WP24 0WP401 0WP407 0WP40J 0WP40K 0WP44 0WP501 0WP507 0WP50J 0WP50K 0WP54 0WP601 0WP607 0WP60J 0WP60K 
 0WP64 0WP801 0WP807 0WP80J 0WP80K 0WP84 0WP901 0WP90J 0WP94 0WPB01 0WPB0J 0WPB4 0WPC0 0WPC30 0WPC33 0WPC37 
 0WPC3G 0WPC3J 0WPC3K 0WPC3Y 0WPC4 0WPD0 0WPD30 0WPD33 0WPD3Y 0WPD4 0WPF0 0WPF30 0WPF33 0WPF37 0WPF3J 0WPF3K 
 0WPF3Y 0WPF4 0WPG0 0WPG30 0WPG33 0WPG3J 0WPG3Y 0WPG4 0WPH0 0WPH30 0WPH33 0WPH3Y 0WPH4 0WPJ01 0WPJ0J 0WPJ4 
 0WPK01 0WPK07 0WPK0J 0WPK0K 0WPK4 0WPL01 0WPL07 0WPL0J 0WPL0K 0WPL4 0WPM01 0WPM07 0WPM0J 0WPM0K 0WPM37 0WPM3K 
 0WPM4 0WPMX7 0WPMXJ 0WPMXK 0WPN0 0WPN30 0WPN33 0WPN37 0WPN3J 0WPN3K 0WPN3Y 0WPN4 0WPP0 0WPP4 0WPQ01 0WPQ33 
 0WPQ3Y 0WPQ4 0WPR01 0WPR4 0WQ0 0WQ2 0WQ3 0WQ4 0WQ5 0WQ6 0WQ8 0WQC 0WQF 0WQK 0WQL 0WQM 0WQN0 0WQN3 0WQN4 0WU 
 0WW00 0WW04 0WW10 0WW130 0WW133 0WW13J 0WW13Y 0WW14 0WW20 0WW24 0WW40 0WW44 0WW50 0WW54 0WW60 0WW64 0WW80 0WW84 
 0WW90 0WW94 0WWB0 0WWB4 0WWC0 0WWC30 0WWC33 0WWC37 0WWC3G 0WWC3J 0WWC3K 0WWC3Y 0WWC4 0WWD0 0WWD30 0WWD33 0WWD3Y 
 0WWD4 0WWF0 0WWF30 0WWF33 0WWF37 0WWF3J 0WWF3K 0WWF3Y 0WWF4 0WWG0 0WWG30 0WWG33 0WWG3J 0WWG3Y 0WWG4 0WWH0 
 0WWH30 0WWH33 0WWH3Y 0WWH4 0WWJ0 0WWJ30 0WWJ33 0WWJ3J 0WWJ3Y 0WWJ4 0WWK0 0WWK4 0WWL0 0WWL4 0WWM0 0WWM37 0WWM3K 
 0WWM4 0WWN0 0WWN30 0WWN33 0WWN37 0WWN3J 0WWN3K 0WWN3Y 0WWN4 0WWP0 0WWP4 0WWQ0 0WWQ33 0WWQ3Y 0WWQ4 0WWR0 0WWR4 
 0WY 0X0 0X3 0X6 0X924 0X934 0X944 0X954 0X964 0X974 0X984 0X994 0X9B4 0X9C4 0X9D4 0X9F4 0X9G4 0X9H4 0X9J4 0X9K4 
 0XB20ZZ 0XB23ZZ 0XB24 0XB30ZZ 0XB33ZZ 0XB34 0XB40ZZ 0XB43ZZ 0XB44 0XB50ZZ 0XB53ZZ 0XB54 0XB60ZZ 0XB63ZZ 0XB64 
 0XB70ZZ 0XB73ZZ 0XB74 0XB80ZZ 0XB83ZZ 0XB84 0XB90ZZ 0XB93ZZ 0XB94 0XBB0ZZ 0XBB3ZZ 0XBB4 0XBC0ZZ 0XBC3ZZ 0XBC4 
 0XBD0ZZ 0XBD3ZZ 0XBD4 0XBF0ZZ 0XBF3ZZ 0XBF4 0XBG0ZZ 0XBG3ZZ 0XBG4 0XBH0ZZ 0XBH3ZZ 0XBH4 0XBJ0ZZ 0XBJ3ZZ 0XBJ4 
 0XBK0ZZ 0XBK3ZZ 0XBK4 0XH20 0XH24 0XH30 0XH34 0XH40 0XH44 0XH50 0XH54 0XH60 0XH64 0XH70 0XH74 0XH80 0XH84 0XH90 
 0XH94 0XHB0 0XHB4 0XHC0 0XHC4 0XHD0 0XHD4 0XHF0 0XHF4 0XHG0 0XHG4 0XHH0 0XHH4 0XHJ0 0XHJ4 0XHK0 0XHK4 0XJ20 
 0XJ24 0XJ30 0XJ34 0XJ40 0XJ44 0XJ50 0XJ54 0XJ60 0XJ64 0XJ70 0XJ74 0XJ80 0XJ84 0XJ90 0XJ94 0XJB0 0XJB4 0XJC0 
 0XJC4 0XJD0 0XJD4 0XJF0 0XJF4 0XJG0 0XJG4 0XJH0 0XJH4 0XJJ0 0XJJ4 0XJK0 0XJK4 0XM 0XP601 0XP607 0XP60J 0XP60K 
 0XP64 0XP701 0XP707 0XP70J 0XP70K 0XP74 0XQ20 0XQ23 0XQ24 0XQ30 0XQ33 0XQ34 0XQ4 0XQ5 0XQ6 0XQ7 0XQ8 0XQ9 0XQB0 
 0XQB3 0XQB4 0XQC0 0XQC3 0XQC4 0XQD 0XQF 0XQG0 0XQG3 0XQG4 0XQH0 0XQH3 0XQH4 0XQJ 0XQK 0XQL 0XQM 0XQN 0XQP 0XQQ 
 0XQR 0XQS 0XQT 0XQV 0XQW 0XR 0XU 0XW60 0XW64 0XW70 0XW74 0XX 0XY 0Y0 0Y3 0Y6 0Y904 0Y914 0Y950 0Y954 0Y960 
 0Y964 0Y974 0Y984 0Y994 0Y9B4 0Y9C4 0Y9D4 0Y9F4 0Y9G4 0Y9H4 0Y9J4 0Y9K4 0Y9L4 0Y9M4 0Y9N4 0YB00ZZ 0YB03ZZ 0YB04 
 0YB10ZZ 0YB13ZZ 0YB14 0YB50 0YB53ZZ 0YB54 0YB60 0YB63ZZ 0YB64 0YB70 0YB73ZZ 0YB74 0YB80 0YB83ZZ 0YB84 0YB90ZZ 
 0YB93ZZ 0YB94 0YBB0ZZ 0YBB3ZZ 0YBB4 0YBC0ZZ 0YBC3ZZ 0YBC4 0YBD0ZZ 0YBD3ZZ 0YBD4 0YBF0ZZ 0YBF3ZZ 0YBF4 0YBG0ZZ 
 0YBG3ZZ 0YBG4 0YBH0ZZ 0YBH3ZZ 0YBH4 0YBJ0ZZ 0YBJ3ZZ 0YBJ4 0YBK0ZZ 0YBK3ZZ 0YBK4 0YBL0ZZ 0YBL3ZZ 0YBL4 0YBM0ZZ 
 0YBM3ZZ 0YBM4 0YBN0ZZ 0YBN3ZZ 0YBN4 0YH00 0YH04 0YH10 0YH14 0YH50 0YH54 0YH60 0YH64 0YH70 0YH74 0YH80 0YH84 
 0YH90 0YH94 0YHB0 0YHB4 0YHC0 0YHC4 0YHD0 0YHD4 0YHF0 0YHF4 0YHG0 0YHG4 0YHH0 0YHH4 0YHJ0 0YHJ4 0YHK0 0YHK4 
 0YHL0 0YHL4 0YHM0 0YHM4 0YHN0 0YHN4 0YJ00 0YJ04 0YJ10 0YJ14 0YJ50 0YJ54 0YJ60 0YJ64 0YJ70 0YJ74 0YJ80 0YJ84 
 0YJ90 0YJ94 0YJA0 0YJA4 0YJB0 0YJB4 0YJC0 0YJC4 0YJD0 0YJD4 0YJE0 0YJE4 0YJF0 0YJF4 0YJG0 0YJG4 0YJH0 0YJH4 
 0YJJ0 0YJJ4 0YJK0 0YJK4 0YJL0 0YJL4 0YJM0 0YJM4 0YJN0 0YJN4 0YM 0YP901 0YP907 0YP90J 0YP90K 0YP94 0YPB01 0YPB07 
 0YPB0J 0YPB0K 0YPB4 0YQ0 0YQ1 0YQ50 0YQ53 0YQ54 0YQ60 0YQ63 0YQ64 0YQ70 0YQ73 0YQ74 0YQ80 0YQ83 0YQ84 0YQ9 
 0YQA0 0YQA3 0YQA4 0YQB 0YQC 0YQD 0YQE0 0YQE3 0YQE4 0YQF0 0YQF3 0YQF4 0YQG0 0YQG3 0YQG4 0YQH 0YQJ 0YQK0 0YQK3 
 0YQK4 0YQL0 0YQL3 0YQL4 0YQM 0YQN 0YQP 0YQQ 0YQR 0YQS 0YQT 0YQU 0YQV 0YQW 0YQX 0YQY 0YU 0YW90 0YW94 0YWB0 0YWB4 
 10A00 10A03 10A04 10A07ZZ 10A08 10D00 10D17 10D18 10D2 10H00 10J00 10J04 10J10 10J14 10J20 10J24 10P00 10S2 10T 
 3E030T 3E040T 3E070G 3E074 3E080G 3E084 3E0E4 3E0F4 3E0G4 3E0H4 3E0J4 3E0K4 3E0L0 3E0L4 3E0M0 3E0M4 3E0N4 3E0P0 
 3E0P4 3E0Q0 3E0R0 3E0U02 3E0U0GB 3E0U4 3E0V0 3E0V4 3E0Y4 3E1M4 3E1U4 4A04052 4A040B2 4A040J2 4A044 4A060 4A0C4 
 4A14052 4A140B2 4A140J2 4A140R2 4A160 6AB D0Y0K D0Y1K D0Y6K D0Y7K DBY0K DBY1K DBY2K DBY5K DBY6K DBY7K DBY8K 
 DDY0K DDY1K DDY2K DDY3K DDY4K DDY5K DDY7K DDY8K DFY0K DFY1K DFY2K DFY3K DGY0K DGY1K DGY2K DGY4K DGY5K DMY0K 
 DMY1K DVY0K X051 X0HK X0HQ3 X27H X27J X27K X27L X27M X27N X27P38 X27P39 X27P3B X27P3C X27P3T X27Q38 X27Q39 
 X27Q3B X27Q3C X27Q3T X27R38 X27R39 X27R3B X27R3C X27R3T X27S38 X27S39 X27S3B X27S3C X27S3T X27T38 X27T39 X27T3B 
 X27T3C X27T3T X27U38 X27U39 X27U3B X27U3C X27U3T X28F3V X2A5 X2A6 X2AH33 X2AJ33 X2C X2H13R X2H2 X2H3 X2H6 X2HK 
 X2HL X2HM0 X2HX X2KB X2KC X2KH X2KJ X2R5 X2R6 X2R7 X2R8 X2RF0 X2RF33 X2RF4 X2RJ X2RX X2U4 X2UQ X2UR X2V7 X2VE 
 X2VW0 XD2G4 XD2H4 XHR XK XNH605 XNH635 XNH705 XNH735 XNHG XNHH XNR XNS0 XNS3 XNS403 XNS40C XNS433 XNS43C XNS44 
 XNU XR2 XRG0 XRG109 XRG10F XRG209 XRG20F XRG409 XRG40F XRG6 XRG7 XRG8 XRGA XRGB XRGC XRGD XRGE05 XRGE35 XRGF05 
 XRGF35 XRGJ XRGK XRGL XRGM XRH60F XRH63F XRH64F XRH7 XRH8 XRHA XRHB XRHC XRHD XRR XV XW020 XW0J XW0K XW0L XW0M 
 XW0U0G XW0V0P XW0V3 '

// Appendix F, MDC14PRINDX
define "Pregnancy And Childbirth Principal Diagnoses":
  ' A34 O Z332 Z390 Z640 '

// Appendix F, MDC15PRINDX
define "Newborn Principal Diagnoses":
  ' A33 E8411 P000 P001 P003 P004 P005 P006 P007 P0081 P009 P01 P02 P03 P04 P05 P07 P08 P1 P22 P23 P24 P25 P26 P28 
 P29 P3 P5 P6 P7 P8 P90 P910 P911 P913 P914 P915 P916 P918 P919 P920 P921 P922 P923 P924 P925 P928 P929 P93 P94 
 P95 P96 Q86 Z38 '

// BURNDX
// codes: icd-10-cm
define "Severe Burns":
  {
    'T3120', 'T3121', 'T3122', 'T3130', 'T3131', 'T3132', 'T3133', 'T3140', 'T3141', 'T3142', 'T3143', 'T3144',
    'T3150', 'T3151', 'T3152', 'T3153', 'T3154', 'T3155', 'T3160', 'T3161', 'T3162', 'T3163', 'T3164', 'T3165',
    'T3166', 'T3170', 'T3171', 'T3172', 'T3173', 'T3174', 'T3175', 'T3176', 'T3177', 'T3180', 'T3181', 'T3182',
    'T3183', 'T3184', 'T3185', 'T3186', 'T3187', 'T3188', 'T3190', 'T3191', 'T3192', 'T3193', 'T3194', 'T3195',
    'T3196', 'T3197', 'T3198', 'T3199', 'T3220', 'T3221', 'T3222', 'T3230', 'T3231', 'T3232', 'T3233', 'T3240',
    'T3241', 'T3242', 'T3243', 'T3244', 'T3250', 'T3251', 'T3252', 'T3253', 'T3254', 'T3255', 'T3260', 'T3261',
    'T3262', 'T3263', 'T3264', 'T3265', 'T3266', 'T3270', 'T3271', 'T3272', 'T3273', 'T3274', 'T3275', 'T3276',
    'T3277', 'T3280', 'T3281', 'T3282', 'T3283', 'T3284', 'T3285', 'T3286', 'T3287', 'T3288', 'T3290', 'T3291',
    'T3292', 'T3293', 'T3294', 'T3295', 'T3296', 'T3297', 'T3298', 'T3299'
  }

// EXFOLIATXD
// codes: icd-10-cm
define "Exfoliative Skin Disorders":
  {
    'L492', 'L493', 'L494', 'L495', 'L496', 'L497', 'L498', 'L499'
  }

// PINELBOWD, PINBACKD, PINHIPD, PINBUTTD, PINANKLED, PINHEELD, PIUNSPECD
// codes: icd-10-cm
define "Pressure Ulcers Of Unspecified Site":
  {
    'L89000', 'L89003', 'L89004', 'L89100', 'L89103', 'L89104', 'L89200', 'L89203', 'L89204', 'L89300', 'L89303',
    'L89304', 'L89500', 'L89503', 'L89504', 'L89600', 'L89603', 'L89604', 'L8993', 'L8994', 'L8995'
  }

// One entry for each place on the body: ulcers of stage 3 or 4 or unstageable (PI~D), ulcers that cannot
// be staged and deep tissue injury (DTI~EXD), and all of these as a principal diagnosis (PI~EXD).
define "Pressure Ulcer Sites":
  {
    // RELBOW
    Tuple {
      acquired: { 'L89010', 'L89013', 'L89014' },
      deepInjury: { 'L89010', 'L89016' },
      onArrival: { 'L89000', 'L89003', 'L89004', 'L89006', 'L89010', 'L89013', 'L89014', 'L89016' }
    },
    // LELBOW
    Tuple {
      acquired: { 'L89020', 'L89023', 'L89024' },
      deepInjury: { 'L89020', 'L89026' },
      onArrival: { 'L89000', 'L89003', 'L89004', 'L89006', 'L89020', 'L89023', 'L89024', 'L89026' }
    },
    // RUPBACK
    Tuple {
      acquired: { 'L89110', 'L89113', 'L89114' },
      deepInjury: { 'L89110', 'L89116' },
      onArrival: { 'L89100', 'L89103', 'L89104', 'L89106', 'L89110', 'L89113', 'L89114', 'L89116' }
    },
    // LUPBACK
    Tuple {
      acquired: { 'L89120', 'L89123', 'L89124' },
      deepInjury: { 'L89120', 'L89126' },
      onArrival: { 'L89100', 'L89103', 'L89104', 'L89106', 'L89120', 'L89123', 'L89124', 'L89126' }
    },
    // RLOBACK
    Tuple {
      acquired: { 'L89130', 'L89133', 'L89134' },
      deepInjury: { 'L89130', 'L89136' },
      onArrival: { 'L89100', 'L89103', 'L89104', 'L89106', 'L89130', 'L89133', 'L89134', 'L89136' }
    },
    // LLOBACK
    Tuple {
      acquired: { 'L89140', 'L89143', 'L89144' },
      deepInjury: { 'L89140', 'L89146' },
      onArrival: { 'L89100', 'L89103', 'L89104', 'L89106', 'L89140', 'L89143', 'L89144', 'L89146' }
    },
    // SACRAL
    Tuple {
      acquired: { 'L89150', 'L89153', 'L89154' },
      deepInjury: { 'L89150', 'L89156' },
      onArrival: { 'L89150', 'L89153', 'L89154', 'L89156' }
    },
    // RHIP
    Tuple {
      acquired: { 'L89210', 'L89213', 'L89214' },
      deepInjury: { 'L89210', 'L89216' },
      onArrival: { 'L89200', 'L89203', 'L89204', 'L89206', 'L89210', 'L89213', 'L89214', 'L89216' }
    },
    // LHIP
    Tuple {
      acquired: { 'L89220', 'L89223', 'L89224' },
      deepInjury: { 'L89220', 'L89226' },
      onArrival: { 'L89200', 'L89203', 'L89204', 'L89206', 'L89220', 'L89223', 'L89224', 'L89226' }
    },
    // RBUTT
    Tuple {
      acquired: { 'L89310', 'L89313', 'L89314' },
      deepInjury: { 'L89310', 'L89316' },
      onArrival: { 'L89300', 'L89303', 'L89304', 'L89306', 'L89310', 'L89313', 'L89314', 'L89316' }
    },
    // LBUTT
    Tuple {
      acquired: { 'L89320', 'L89323', 'L89324' },
      deepInjury: { 'L89320', 'L89326' },
      onArrival: { 'L89300', 'L89303', 'L89304', 'L89306', 'L89320', 'L89323', 'L89324', 'L89326' }
    },
    // CONTIGBBH
    Tuple {
      acquired: { 'L8943', 'L8944', 'L8945' },
      deepInjury: { 'L8945', 'L8946' },
      onArrival: { 'L8943', 'L8944', 'L8945', 'L8946' }
    },
    // RANKLE
    Tuple {
      acquired: { 'L89510', 'L89513', 'L89514' },
      deepInjury: { 'L89510', 'L89516' },
      onArrival: { 'L89500', 'L89503', 'L89504', 'L89506', 'L89510', 'L89513', 'L89514', 'L89516' }
    },
    // LANKLE
    Tuple {
      acquired: { 'L89520', 'L89523', 'L89524' },
      deepInjury: { 'L89520', 'L89526' },
      onArrival: { 'L89500', 'L89503', 'L89504', 'L89506', 'L89520', 'L89523', 'L89524', 'L89526' }
    },
    // RHEEL
    Tuple {
      acquired: { 'L89610', 'L89613', 'L89614' },
      deepInjury: { 'L89610', 'L89616' },
      onArrival: { 'L89600', 'L89603', 'L89604', 'L89606', 'L89610', 'L89613', 'L89614', 'L89616' }
    },
    // LHEEL
    Tuple {
      acquired: { 'L89620', 'L89623', 'L89624' },
      deepInjury: { 'L89620', 'L89626' },
      onArrival: { 'L89600', 'L89603', 'L89604', 'L89606', 'L89620', 'L89623', 'L89624', 'L89626' }
    },
    // HEAD
    Tuple {
      acquired: { 'L89810', 'L89813', 'L89814' },
      deepInjury: { 'L89810', 'L89816' },
      onArrival: { 'L89810', 'L89813', 'L89814', 'L89816' }
    },
    // OTHER
    Tuple {
      acquired: { 'L89890', 'L89893', 'L89894' },
      deepInjury: { 'L89890', 'L89896' },
      onArrival: { 'L89890', 'L89893', 'L89894', 'L89896' }
    }
  }

// IATROID
// codes: icd-10-cm
define "Iatrogenic Pneumothorax":
  {
    'J95811'
  }

// IATPTXD
// codes: icd-10-cm
define "Other Pneumothorax":
  {
    'J930', 'J9311', 'J9312', 'J9381', 'J9382', 'J9383', 'J939', 'J95811', 'J95812'
  }

// CTRAUMD
// codes: icd-10-cm
define "Chest Trauma":
  {
    'M96A2', 'M96A3', 'M96A4', 'M96A9', 'S21101A', 'S21102A', 'S21109A', 'S21111A', 'S21112A', 'S21119A',
    'S21121A', 'S21122A', 'S21129A', 'S21131A', 'S21132A', 'S21139A', 'S21141A', 'S21142A', 'S21149A', 'S21151A',
    'S21152A', 'S21159A', 'S21201A', 'S21202A', 'S21209A', 'S21211A', 'S21212A', 'S21219A', 'S21221A', 'S21222A',
    'S21229A', 'S21231A', 'S21232A', 'S21239A', 'S21241A', 'S21242A', 'S21249A', 'S21251A', 'S21252A', 'S21259A',
    'S21301A', 'S21302A', 'S21309A', 'S21311A', 'S21312A', 'S21319A', 'S21321A', 'S21322A', 'S21329A', 'S21331A',
    'S21332A', 'S21339A', 'S21341A', 'S21342A', 'S21349A', 'S21351A', 'S21352A', 'S21359A', 'S21401A', 'S21402A',
    'S21409A', 'S21411A', 'S21412A', 'S21419A', 'S21421A', 'S21422A', 'S21429A', 'S21431A', 'S21432A', 'S21439A',
    'S21441A', 'S21442A', 'S21449A', 'S21451A', 'S21452A', 'S21459A', 'S2190XA', 'S2191XA', 'S2192XA', 'S2193XA',
    'S2194XA', 'S2195XA', 'S2220XB', 'S2221XB', 'S2222XB', 'S2223XB', 'S2224XB', 'S2231XA', 'S2231XB', 'S2232XA',
    'S2232XB', 'S2239XA', 'S2239XB', 'S2241XA', 'S2241XB', 'S2242XA', 'S2242XB', 'S2243XA', 'S2243XB', 'S2249XA',
    'S2249XB', 'S225XXA', 'S225XXB', 'S229XXA', 'S229XXB', 'S2501XA', 'S2502XA', 'S25101A', 'S25102A', 'S25109A',
    'S25111A', 'S25112A', 'S25119A', 'S25121A', 'S25122A', 'S25129A', 'S25191A', 'S25192A', 'S25199A', 'S2520XA',
    'S2521XA', 'S2522XA', 'S2529XA', 'S25301A', 'S25302A', 'S25309A', 'S25311A', 'S25312A', 'S25319A', 'S25321A',
    'S25322A', 'S25329A', 'S25391A', 'S25392A', 'S25399A', 'S25401A', 'S25402A', 'S25409A', 'S25411A', 'S25412A',
    'S25419A', 'S25421A', 'S25422A', 'S25429A', 'S25491A', 'S25492A', 'S25499A', 'S25501A', 'S25502A', 'S25509A',
    'S25511A', 'S25512A', 'S25519A', 'S25591A', 'S25592A', 'S25599A', 'S25801A', 'S25802A', 'S25809A', 'S25811A',
    'S25812A', 'S25819A', 'S25891A', 'S25892A', 'S25899A', 'S2590XA', 'S2591XA', 'S2599XA', 'S2600XA', 'S26020A',
    'S26021A', 'S26022A', 'S2609XA', 'S2610XA', 'S2612XA', 'S2692XA', 'S270XXA', 'S271XXA', 'S272XXA', 'S27301A',
    'S27302A', 'S27309A', 'S27311A', 'S27312A', 'S27319A', 'S27321A', 'S27322A', 'S27329A', 'S27331A', 'S27332A',
    'S27339A', 'S27391A', 'S27392A', 'S27399A', 'S27401A', 'S27402A', 'S27409A', 'S27411A', 'S27412A', 'S27419A',
    'S27421A', 'S27422A', 'S27429A', 'S27431A', 'S27432A', 'S27439A', 'S27491A', 'S27492A', 'S27499A', 'S2750XA',
    'S2751XA', 'S2752XA', 'S2753XA', 'S2759XA', 'S2760XA', 'S2763XA', 'S2769XA', 'S27803A', 'S27808A', 'S27809A',
    'S27813A', 'S27818A', 'S27819A', 'S27893A', 'S280XXA', 'S281XXA'
  }

// PLEURAD
// codes: icd-10-cm
define "Pleural Effusion":
  {
    'A156', 'C782', 'J860', 'J869', 'J90', 'J910', 'J918', 'J940', 'J942', 'J948'
  }

// THORAIP
define "Chest Surgery":
  ' 0152 015L 0182 018L 0192 019L 01B2 01BL 01C2 01CL 01D2 01DL 01N2 01N30 01NL 01Q2 01QL 01R2 01S2 01U2 01X2 02JA0 
 02JA4 02JY0 02JY4 03N30 03N40 05N50 05N60 0717 0718 0719 071K 071L 07570 07574 0758 0759 075K 075L 075M 07970 
 07974 07980 07983 07984 07990 07993 07994 079K 079L 079M 07B70 07B8 07B9 07BK 07BL 07BM 07C70 07C74 07C8 07C9 
 07CK 07CL 07CM 07D74 07D83 07D84 07D93 07D94 07DK3 07DK4 07DL3 07DL4 07DM 07HK 07HL 07HM 07JK 07JL 07JM 07L70 
 07L74 07L8 07L9 07LK 07LL 07N70 07N74 07N8 07N9 07NK 07NL 07NM 07PK0 07PK3 07PK4 07PL0 07PL3 07PL4 07PM0 07PM3 
 07PM4 07Q70 07Q74 07Q80 07Q83 07Q84 07Q90 07Q93 07Q94 07QK 07QL 07QM 07SM 07T70 07T8 07T9 07TK 07TL 07TM 07U7 
 07U8 07U9 07UK 07UL 07V70 07V74 07V8 07V9 07VK 07VL 07WK0 07WK3 07WK4 07WL0 07WL3 07WL4 07WM0 07WM3 07WM4 07YM 
 0B110D 0B114 0B510 0B514 0B520 0B523 0B524 0B530 0B533 0B534 0B540 0B543 0B544 0B550 0B553 0B554 0B560 0B563 
 0B564 0B570 0B573 0B574 0B580 0B583 0B584 0B590 0B593 0B594 0B5B0 0B5B3 0B5B4 0B5C 0B5D 0B5F 0B5G 0B5H 0B5J 
 0B5K 0B5L 0B5M 0B5N 0B5P 0B5R 0B5S 0B5T 0B710 0B714 0B720 0B723 0B724 0B730 0B733 0B734 0B740 0B743 0B744 0B750 
 0B753 0B754 0B760 0B763 0B764 0B770 0B773 0B774 0B780 0B783 0B784 0B790 0B793 0B794 0B7B0 0B7B3 0B7B4 0B910 
 0B914 0B920 0B923 0B924 0B930 0B933 0B934 0B940 0B943 0B944 0B950 0B953 0B954 0B960 0B963 0B964 0B970 0B973 
 0B974 0B980 0B983 0B984 0B990 0B993 0B994 0B9B0 0B9B3 0B9B4 0B9C0 0B9C3 0B9C4 0B9C7Z 0B9C8Z 0B9D0 0B9D3 0B9D4 
 0B9D7Z 0B9D8Z 0B9F0 0B9F3 0B9F4 0B9F7Z 0B9F8Z 0B9G0 0B9G3 0B9G4 0B9G7Z 0B9G8Z 0B9H0 0B9H3 0B9H4 0B9H7Z 0B9H8Z 
 0B9J0 0B9J3 0B9J4 0B9J7Z 0B9J8Z 0B9K0 0B9K3 0B9K4 0B9K7Z 0B9K8Z 0B9L0 0B9L3 0B9L4 0B9L7Z 0B9L8Z 0B9M0 0B9M3 
 0B9M4 0B9M7Z 0B9M8Z 0B9N0 0B9N30 0B9N3ZX 0B9N4 0B9N8 0B9P0 0B9P30 0B9P3ZX 0B9P4 0B9P8 0B9R 0B9S 0B9T 0BB10 
 0BB14 0BB20 0BB23 0BB24 0BB30 0BB33 0BB34 0BB40 0BB43 0BB44 0BB50 0BB53 0BB54 0BB60 0BB63 0BB64 0BB70 0BB73 
 0BB74 0BB80 0BB83 0BB84 0BB90 0BB93 0BB94 0BBB0 0BBB3 0BBB4 0BBC 0BBD 0BBF 0BBG 0BBH 0BBJ 0BBK 0BBL 0BBM 0BBN 
 0BBP 0BBR 0BBS 0BBT 0BC10 0BC14 0BC20 0BC23 0BC24 0BC30 0BC33 0BC34 0BC40 0BC43 0BC44 0BC50 0BC53 0BC54 0BC60 
 0BC63 0BC64 0BC70 0BC73 0BC74 0BC80 0BC83 0BC84 0BC90 0BC93 0BC94 0BCB0 0BCB3 0BCB4 0BCC 0BCD 0BCF 0BCG 0BCH 
 0BCJ 0BCK 0BCL 0BCM 0BCN 0BCP 0BCR 0BCS 0BCT 0BD14 0BD24 0BD34 0BD44 0BD54 0BD64 0BD74 0BD84 0BD94 0BDB4 0BDC 
 0BDD 0BDF 0BDG 0BDH 0BDJ 0BDK 0BDL 0BDM 0BDN 0BDP 0BF10 0BF14 0BF20 0BF23 0BF24 0BF30 0BF33 0BF34 0BF40 0BF43 
 0BF44 0BF50 0BF53 0BF54 0BF60 0BF63 0BF64 0BF70 0BF73 0BF74 0BF80 0BF83 0BF84 0BF90 0BF93 0BF94 0BFB0 0BFB3 
 0BFB4 0BH00 0BH03 0BH04 0BH10 0BH14 0BH3 0BH4 0BH5 0BH6 0BH7 0BH8 0BH9 0BHB 0BHK0 0BHK3 0BHK4 0BHL0 0BHL3 0BHL4 
 0BHQ 0BHR 0BHS 0BHT 0BJ00 0BJ03 0BJ04 0BJ0X 0BJ10 0BJ14 0BJK0 0BJK3 0BJK4 0BJK7 0BJKX 0BJL0 0BJL3 0BJL4 0BJL7 
 0BJLX 0BJQ 0BJT 0BL10 0BL14 0BL2 0BL3 0BL4 0BL5 0BL6 0BL7 0BL8 0BL9 0BLB 0BM 0BN10 0BN14 0BN20 0BN23 0BN24 
 0BN30 0BN33 0BN34 0BN40 0BN43 0BN44 0BN50 0BN53 0BN54 0BN60 0BN63 0BN64 0BN70 0BN73 0BN74 0BN80 0BN83 0BN84 
 0BN90 0BN93 0BN94 0BNB0 0BNB3 0BNB4 0BNC 0BND 0BNF 0BNG 0BNH 0BNJ 0BNK 0BNL 0BNM 0BNN 0BNP 0BNR 0BNS 0BNT 0BP00 
 0BP03 0BP04 0BP100 0BP102 0BP107 0BP10C 0BP10D 0BP10J 0BP10K 0BP14 0BPK0 0BPK3 0BPK4 0BPL0 0BPL3 0BPL4 0BPQ0 
 0BPQ3 0BPQ4 0BPQ7 0BPQ8 0BPQX1 0BPQX2 0BPT0 0BPT3 0BPT4 0BPT7 0BPT8 0BQ10 0BQ14 0BQ20 0BQ23 0BQ24 0BQ30 0BQ33 
 0BQ34 0BQ40 0BQ43 0BQ44 0BQ50 0BQ53 0BQ54 0BQ60 0BQ63 0BQ64 0BQ70 0BQ73 0BQ74 0BQ80 0BQ83 0BQ84 0BQ90 0BQ93 
 0BQ94 0BQB0 0BQB3 0BQB4 0BQC 0BQD 0BQF 0BQG 0BQH 0BQJ 0BQK 0BQL 0BQM 0BQN 0BQP 0BQR 0BQS 0BQT 0BR 0BS 0BT 0BU10 
 0BU14 0BU20 0BU24 0BU30 0BU34 0BU40 0BU44 0BU50 0BU54 0BU60 0BU64 0BU70 0BU74 0BU80 0BU84 0BU90 0BU94 0BUB0 
 0BUB4 0BUR 0BUS 0BUT 0BV10 0BV14 0BV2 0BV3 0BV4 0BV5 0BV6 0BV7 0BV8 0BV9 0BVB 0BW00 0BW03 0BW04 0BW100 0BW102 
 0BW107 0BW10C 0BW10D 0BW10J 0BW10K 0BW14 0BWK0 0BWK3 0BWK4 0BWL0 0BWL3 0BWL4 0BWQ0 0BWQ3 0BWQ4 0BWQ7 0BWQ8 
 0BWQX2 0BWT0 0BWT3 0BWT4 0BWT7 0BWT8 0BY 0D110 0D113 0D114 0D120 0D123 0D124 0D130 0D133 0D134 0D150 0D153 
 0D154 0D510 0D513 0D514 0D520 0D523 0D524 0D530 0D533 0D534 0D540 0D543 0D544 0D550 0D553 0D554 0D710 0D713 
 0D714 0D720 0D723 0D724 0D730 0D733 0D734 0D740 0D743 0D744 0D750 0D753 0D754 0D840 0D843 0D844 0D910 0D913 
 0D914 0D920 0D923 0D924 0D930 0D933 0D934 0D940 0D943 0D944 0D950 0D953 0D954 0DB10 0DB13 0DB14 0DB20 0DB23 
 0DB24 0DB30 0DB33 0DB34 0DB40 0DB43 0DB44 0DB50 0DB53 0DB54 0DC10 0DC13 0DC14 0DC20 0DC23 0DC24 0DC30 0DC33 
 0DC34 0DC40 0DC43 0DC44 0DC50 0DC53 0DC54 0DD13 0DD14 0DD23 0DD24 0DD33 0DD34 0DD43 0DD44 0DD53 0DD54 0DF50 
 0DF53 0DF54 0DH50 0DH53 0DH54 0DL10 0DL13 0DL14 0DL20 0DL23 0DL24 0DL30 0DL33 0DL34 0DL40 0DL43 0DL44 0DL50 
 0DL53 0DL54 0DM5 0DN10 0DN13 0DN14 0DN20 0DN23 0DN24 0DN30 0DN33 0DN34 0DN40 0DN43 0DN44 0DN50 0DN53 0DN54 
 0DP50 0DP53 0DP54 0DQ10 0DQ13 0DQ14 0DQ20 0DQ23 0DQ24 0DQ30 0DQ33 0DQ34 0DQ40 0DQ43 0DQ44 0DQ50 0DQ53 0DQ54 
 0DR50 0DR54 0DS50 0DS54 0DT10 0DT14 0DT20 0DT24 0DT30 0DT34 0DT40 0DT44 0DT50 0DT54 0DT60 0DT64 0DU10 0DU14 
 0DU20 0DU24 0DU30 0DU34 0DU40 0DU44 0DU50 0DU54 0DV10 0DV13 0DV14 0DV20 0DV23 0DV24 0DV30 0DV33 0DV34 0DV40 
 0DV43 0DV44 0DV50 0DV53 0DV54 0DW50 0DW53 0DW54 0DX6 0DX80Z5 0DX84Z5 0DXE0Z5 0DXE4Z5 0DY5 0K5H4 0K5J4 0K8H4 
 0K8J4 0K9H4 0K9J4 0KBH4 0KBJ4 0KCH4 0KCJ4 0KMH4 0KMJ4 0KNH4 0KNJ4 0KQH4 0KQJ4 0KRH4 0KRJ4 0KSH4 0KSJ4 0KTH4 
 0KTJ4 0KUH4 0KUJ4 0KXH4 0KXJ4 0L5C4 0L5D4 0L8C4 0L8D4 0L9C4 0L9D4 0LBC4 0LBD4 0LCC4 0LCD4 0LMC4 0LMD4 0LNC4 
 0LND4 0LQC4 0LQD4 0LRC4 0LRD4 0LSC4 0LSD4 0LTC4 0LTD4 0LUC4 0LUD4 0LXC4 0LXD4 0M5F0 0M5F4 0M5G0 0M5G4 0M8F0 
 0M8F4 0M8G0 0M8G4 0M9F4 0M9G4 0MBF0ZZ 0MBF4 0MBG0ZZ 0MBG4 0MCF4 0MCG4 0MDF4 0MDG4 0MMF4 0MMG4 0MNF4 0MNG4 0MQF0 
 0MQF4 0MQG0 0MQG4 0MRF 0MRG 0MSF 0MSG 0MTF 0MTG 0MUF4 0MUG4 0MXF 0MXG 0P500 0P504 0P510 0P514 0P520 0P524 0P800 
 0P804 0P810 0P814 0P820 0P824 0P904 0P914 0P924 0PB00ZZ 0PB04 0PB10ZZ 0PB14 0PB20ZZ 0PB24 0PC04 0PC14 0PC24 
 0PH00 0PH04 0PH10 0PH14 0PH20 0PH24 0PN04 0PN14 0PN24 0PP004 0PP04 0PP104 0PP14 0PP204 0PP24 0PQ00 0PQ04 0PQ10 
 0PQ14 0PQ20 0PQ24 0PR00 0PR04 0PR10 0PR14 0PR20 0PR24 0PS00 0PS04 0PS10 0PS14 0PS20 0PS24 0PT0 0PT1 0PT2 0PU04 
 0PU14 0PU24 0PW004 0PW04 0PW104 0PW14 0PW204 0PW24 0RG6070 0RG60A0 0RG60J0 0RG60K0 0RG60Z0 0RG6370 0RG63A0 
 0RG63J0 0RG63K0 0RG63Z0 0RG6470 0RG64A0 0RG64J0 0RG64K0 0RG64Z0 0RG7070 0RG70A0 0RG70J0 0RG70K0 0RG70Z0 0RG7370 
 0RG73A0 0RG73J0 0RG73K0 0RG73Z0 0RG7470 0RG74A0 0RG74J0 0RG74K0 0RG74Z0 0RG8070 0RG80A0 0RG80J0 0RG80K0 0RG80Z0 
 0RG8370 0RG83A0 0RG83J0 0RG83K0 0RG83Z0 0RG8470 0RG84A0 0RG84J0 0RG84K0 0RG84Z0 0RGA070 0RGA0A0 0RGA0J0 0RGA0K0 
 0RGA0Z0 0RGA370 0RGA3A0 0RGA3J0 0RGA3K0 0RGA3Z0 0RGA470 0RGA4A0 0RGA4J0 0RGA4K0 0RGA4Z0 0W084 0W19 0W1B 0W29XY 
 0W2BXY 0W384 0W39 0W3B 0W3C 0W3D0 0W3D4 0W3Q0 0W3Q4 0W980 0W984 0W9900Z 0W990Z 0W993ZX 0W9940Z 0W994Z 0W9B00Z 
 0W9B0Z 0W9B3ZX 0W9B40Z 0W9B4Z 0W9C00Z 0W9C0Z 0W9C30Z 0W9C3Z 0W9C40Z 0W9C4Z 0W9D4 0WB80 0WB84 0WBC 0WC9 0WCB 
 0WCC0 0WCC3 0WCC4 0WCD4 0WCQ0 0WCQ3 0WCQ4 0WCQ7 0WCQ8 0WF90 0WF93 0WF94 0WFB0 0WFB3 0WFB4 0WFC0 0WFC3 0WFC4 
 0WFD4 0WFQ0 0WFQ3 0WFQ4 0WFQ7 0WFQ8 0WH803 0WH80Y 0WH84 0WH9 0WHB 0WHC 0WHD4 0WHQ0 0WHQ3 0WHQ4 0WJ80 0WJ84 0WJ9 
 0WJB 0WJC 0WJD4 0WJQ 0WM8 0WP80 0WP84 0WP90 0WP931 0WP933 0WP93J 0WP93Y 0WP94 0WP9X1 0WP9X3 0WPB0 0WPB31 0WPB33 
 0WPB3J 0WPB3Y 0WPB4 0WPBX1 0WPBX3 0WPC0 0WPC3 0WPC4 0WPD4 0WPQ0 0WPQ3 0WPQ4 0WPQ73 0WPQ7Y 0WQ80 0WQ84 0WQC 0WU8 
 0WUC 0WW80 0WW84 0WW90 0WW931 0WW933 0WW93J 0WW93Y 0WW94 0WW9X1 0WW9X3 0WW9XJ 0WW9XY 0WWB0 0WWB31 0WWB33 0WWB3J 
 0WWB3Y 0WWB4 0WWBX1 0WWBX3 0WWBXJ 0WWBXY 0WWC0 0WWC3 0WWC4 0WWD4 0WWQ0 0WWQ3 0WWQ4 0WWQ73 0WWQ7Y 0WWQ83 0WWQ8Y 
 3E0L0 3E0L30 3E0L32 3E0L33 3E0L35 3E0L36 3E0L37 3E0L3B 3E0L3H 3E0L3K 3E0L3N 3E0L3S 3E0L4 3E0L7 3E1L '

// CARDSIP
define "Heart Procedures Through The Pleura":
  ' 02100 02104 02110 02114 02120 02124 02130 02134 02160 02164 02170 02174 021K 021L 021P 021Q 021R 021V 021W 021X 
 024 02540 02544 02550 02554 02560 02564 02570 02574 02580 02584 02590 02594 025D0 025D4 025F0 025F4 025G0 025G4 
 025H0 025H4 025J0 025J4 025K0 025K4 025L0 025L4 025M0 025M4 025N 025P0 025P4 025Q0 025Q4 025R0 025R4 025S0 
 025S4 025T0 025T4 025V0 025V4 025W0 025W4 025X0 025X4 02700 02710 02720 02730 027F0 027G0 027H0 027J0 027K0 
 027K4 027L0 027L4 027P0 027Q0 027R0 027R44T 027R4DT 027R4ZT 027S0 027T0 027V0 027W0 027X0 02884 02890 02894 
 028D0 028D4 02B40ZZ 02B44 02B50ZZ 02B54 02B60ZZ 02B64 02B70ZK 02B70ZZ 02B74 02B80ZZ 02B84 02B90ZZ 02B94 02BD0ZZ 
 02BD4 02BF0 02BF4 02BG0 02BG4 02BH0 02BH4 02BJ0 02BJ4 02BK0ZZ 02BK4 02BL0ZZ 02BL4 02BM0ZZ 02BM4 02BN0ZZ 02BN3ZZ 
 02BN4 02BP0 02BP4 02BQ0 02BQ4 02BR0 02BR4 02BS0 02BS4 02BT0 02BT4 02BV0 02BV4 02BW0 02BW4 02BX0 02BX4 02C00 
 02C10 02C20 02C30 02C40 02C44 02C50 02C54 02C60 02C64 02C70 02C74 02C80 02C84 02C90 02C94 02CD0 02CD4 02CF0 
 02CG0 02CH0 02CJ0 02CK0 02CK4 02CL0 02CL4 02CM0 02CM4 02CN 02CP0 02CP4 02CQ0 02CQ4 02CR0 02CR4 02CS0 02CS4 
 02CT0 02CT4 02CV0 02CV4 02CW0 02CW4 02CX0 02CX4 02FN0 02FN3 02FN4 02H00 02H04 02H10 02H14 02H20 02H24 02H30 
 02H34 02H40 02H442 02H443 02H44D 02H44J 02H44K 02H44M 02H44N 02H44Y 02H60 02H642 02H643 02H64D 02H64J 02H64K 
 02H64M 02H64N 02H64Y 02H70 02H742 02H743 02H74D 02H74J 02H74K 02H74M 02H74N 02H74Y 02HA0 02HA3RJ 02HA4 02HK0 
 02HK43 02HK4D 02HK4J 02HK4K 02HK4M 02HK4N 02HK4Y 02HL0 02HL42 02HL43 02HL4D 02HL4J 02HL4K 02HL4M 02HL4N 02HL4Y 
 02HN 02HP0 02HP4D 02HP4Y 02HQ0 02HQ4D 02HQ4Y 02HR0 02HR4D 02HR4Y 02HS0 02HS42 02HS4D 02HS4Y 02HT0 02HT42 02HT4D 
 02HT4Y 02HV0 02HV4Y 02HW0 02HW42 02HW4D 02HW4Y 02HX0 02HX42 02HX4D 02JA4 02JY0 02JY4 02L70 02L73C 02L74C 02L74Z 
 02LH0 02LH4C 02LP0 02LP4C 02LP4Z 02LQ0 02LQ3C 02LQ4 02LR0 02LR3C 02LR4C 02LR4DZ 02LR4Z 02LS0 02LS3C 02LS4C 
 02LS4Z 02LT0 02LT3C 02LT4C 02LT4Z 02LV0 02LV4C 02N00 02N04 02N10 02N14 02N20 02N24 02N30 02N34 02N40 02N44 
 02N50 02N54 02N60 02N64 02N70 02N74 02N80 02N84 02N90 02N94 02ND0 02ND4 02NF0 02NG0 02NH0 02NJ0 02NK0 02NK4 
 02NL0 02NL4 02NM0 02NM4 02NN 02NP0 02NQ0 02NR0 02NS0 02NT0 02NV0 02NW0 02NX0 02PA0 02PA3C 02PA4 02PY0 02PY3C 
 02PY4 02Q00 02Q04 02Q10 02Q14 02Q20 02Q24 02Q30 02Q34 02Q40 02Q44 02Q50 02Q54 02Q60 02Q64 02Q70 02Q74 02Q80 
 02Q84 02Q90 02Q94 02QA0 02QA4 02QB0 02QB4 02QC0 02QC4 02QD0 02QD4 02QF0 02QF4 02QG0 02QG4 02QH0 02QH4 02QJ0 
 02QJ4 02QK0 02QK4 02QL0 02QL4 02QM0 02QM4 02QN 02QP0 02QQ0 02QR0 02QS0 02QT0 02QV0 02QW0 02QX0 02R5 02R6 02R7 
 02R9 02RA 02RD 02RF0 02RF37H 02RF38H 02RF3JH 02RF3KH 02RF4 02RG0 02RG37H 02RG38H 02RG3JH 02RG3KH 02RG4 02RH0 
 02RH37H 02RH38H 02RH3JH 02RH3KH 02RH4 02RJ0 02RJ37H 02RJ38H 02RJ3JH 02RJ3KH 02RJ4 02RK 02RL 02RM 02RN 02RP 02RQ 
 02RR 02RS 02RT 02RV 02RW 02RX 02SP 02SQ 02SR 02SS 02ST 02SV 02SW 02SX 02T50 02T54 02T80 02T84 02T90 02T94 02TD0 
 02TD4 02TH0 02TH4 02TM0 02TM4 02TN 02U00 02U04 02U10 02U14 02U20 02U24 02U30 02U34 02U50 02U54 02U60 02U64 
 02U70 02U74 02U90 02U94 02UA0 02UA4 02UD0 02UD4 02UF0 02UF4 02UG0 02UG4 02UH0 02UH4 02UJ0 02UJ4 02UK0 02UK4 
 02UL0 02UL4 02UM0 02UM4 02UN 02UP0 02UP4 02UQ0 02UQ4 02UR0 02UR4 02US0 02US4 02UT0 02UT4 02UV0 02UV4 02UW0 
 02UW4 02UX0 02UX4 02VA0 02VA3C 02VA4 02VG0 02VG4 02VL0 02VL3C 02VL4 02VP0 02VP4C 02VQ0 02VQ3C 02VQ4C 02VR0 
 02VR3CZ 02VR4C 02VS0 02VS4C 02VT0 02VT4C 02VV0 02VV4C 02VW0 02VW4C 02VX0 02VX4C 02W5 02WA0 02WA3C 02WA4 02WF0 
 02WF4 02WG0 02WG4 02WH0 02WH4 02WJ0 02WJ4 02WM 02WY0 02WY3C 02WY4 02Y 031309M 031309N 03130AM 03130AN 03130JM 
 03130JN 03130KM 03130KN 03130ZM 03130ZN 031409M 031409N 03140AM 03140AN 03140JM 03140JN 03140KM 03140KN 03140ZM 
 03140ZN 031509V 03150AV 03150JV 03150KV 03150ZV 031609V 03160AV 03160JV 03160KV 03160ZV 031709V 03170AV 03170JV 
 03170KV 03170ZV 031809V 03180AV 03180JV 03180KV 03180ZV 031H09J 031H09K 031H09Y 031H0AJ 031H0AK 031H0AY 031H0JJ 
 031H0JK 031H0JY 031H0KJ 031H0KK 031H0KY 031H0ZJ 031H0ZK 031H0ZY 031J09J 031J09K 031J09Y 031J0AJ 031J0AK 031J0AY 
 031J0JJ 031J0JK 031J0JY 031J0KJ 031J0KK 031J0KY 031J0ZJ 031J0ZK 031J0ZY 0350 0351 03520 03524 03530 03534 03540 
 03544 03B00ZZ 03B03ZZ 03B04ZZ 03B10ZZ 03B13ZZ 03B14ZZ 03B20ZZ 03B24ZZ 03B30ZZ 03B34ZZ 03B40ZZ 03B44ZZ 03C00 
 03C04 03C10 03C14 03C20 03C24 03C30 03C34 03C40 03C44 03L00 03L03C 03L04 03L10 03L13C 03L14 03L20 03L23C 03L24 
 03L30 03L33C 03L34 03L40 03L43C 03L44 03R0 03R1 03R2 03R3 03R4 04500 04504 04B00ZZ 04B04ZZ 04C00 04C04 04L00 
 04L03C 04L04 04R0 0510 0511 0513 0514 0515 0516 05500 05504 05510 05514 05530 05534 05540 05544 05550 05554 
 05560 05564 05B00ZZ 05B04ZZ 05B10ZZ 05B14ZZ 05B30ZZ 05B34ZZ 05B40ZZ 05B44 05B50ZZ 05B54ZZ 05B60ZZ 05B64ZZ 05C00 
 05C04 05C10 05C14 05C30 05C34 05C40 05C44 05C50 05C54 05C60 05C64 05L00 05L03C 05L04 05L10 05L13C 05L14 05L30 
 05L33C 05L34 05L40 05L43C 05L44 05L50 05L53C 05L54 05L60 05L63C 05L64 05N34 05N44 05Q34 05Q44 05R0 05R1 05R3 
 05R4 05R5 05R6 05S34 05S44 05U34 05U44 05V34C 05V44C 061007P 061007Q 061007R 061009P 061009Q 061009R 06100AP 
 06100AQ 06100AR 06100JP 06100JQ 06100JR 06100KP 06100KQ 06100KR 06100ZP 06100ZQ 06100ZR 061047P 061047Q 061047R 
 061049P 061049Q 061049R 06104AP 06104AQ 06104AR 06104JP 06104JQ 06104JR 06104KP 06104KQ 06104KR 06104ZP 06104ZQ 
 06104ZR 0W9D 0WCD0 0WCD3 0WCD4 0WFD 0WHD03 0WHD0Y 0WHD33 0WHD3Y 0WHD43 0WHD4Y 0WPD0 0WPD3 0WPD4 0WWD0 0WWD3 
 0WWD4 3E070 3E0L4 X2RF0 X2RF4 X2RX X2VW0 '

// FXID
define "Fractures":
  ' M80051A M80052A M80059A M80851A M80852A M80859A S020XXA S020XXB S02101A S02101B S02102A S02102B S02109A S02109B 
 S0210X S02110A S02110B S02111A S02111B S02112A S02112B S02113A S02113B S02118A S02118B S02119A S02119B S0211AA 
 S0211AB S0211BA S0211BB S0211CA S0211CB S0211DA S0211DB S0211EA S0211EB S0211FA S0211FB S0211GA S0211GB S0211HA 
 S0211HB S02121A S02121B S02122A S02122B S02129A S02129B S0219XA S0219XB S022XXA S022XXB S0230XA S0230XB S0231XA 
 S0231XB S0232XA S0232XB S023X S02400A S02400B S02401A S02401B S02402A S02402B S0240AA S0240AB S0240BA S0240BB 
 S0240CA S0240CB S0240DA S0240DB S0240EA S0240EB S0240FA S0240FB S02411A S02411B S02412A S02412B S02413A S02413B 
 S02600A S02600B S02601A S02601B S02602A S02602B S02609A S02609B S02610A S02610B S02611A S02611B S02612A S02612B 
 S0261X S02620A S02620B S02621A S02621B S02622A S02622B S0262X S02630A S02630B S02631A S02631B S02632A S02632B 
 S0263X S02640A S02640B S02641A S02641B S02642A S02642B S0264X S02650A S02650B S02651A S02651B S02652A S02652B 
 S0265X S0266XA S0266XB S0269XA S0269XB S0280XA S0280XB S0281XA S0281XB S0282XA S0282XB S02831A S02831B S02832A 
 S02832B S02839A S02839B S02841A S02841B S02842A S02842B S02849A S02849B S0285XA S0285XB S028X S0291XA S0291XB 
 S0292XA S0292XB S12000A S12000B S12001A S12001B S1201XA S1201XB S1202XA S1202XB S12030A S12030B S12031A S12031B 
 S12040A S12040B S12041A S12041B S12090A S12090B S12091A S12091B S12100A S12100B S12101A S12101B S12110A S12110B 
 S12111A S12111B S12112A S12112B S12120A S12120B S12121A S12121B S12130A S12130B S12131A S12131B S1214XA S1214XB 
 S12150A S12150B S12151A S12151B S12190A S12190B S12191A S12191B S12200A S12200B S12201A S12201B S12230A S12230B 
 S12231A S12231B S1224XA S1224XB S12250A S12250B S12251A S12251B S12290A S12290B S12291A S12291B S12300A S12300B 
 S12301A S12301B S12330A S12330B S12331A S12331B S1234XA S1234XB S12350A S12350B S12351A S12351B S12390A S12390B 
 S12391A S12391B S12400A S12400B S12401A S12401B S12430A S12430B S12431A S12431B S1244XA S1244XB S12450A S12450B 
 S12451A S12451B S12490A S12490B S12491A S12491B S12500A S12500B S12501A S12501B S12530A S12530B S12531A S12531B 
 S1254XA S1254XB S12550A S12550B S12551A S12551B S12590A S12590B S12591A S12591B S12600A S12600B S12601A S12601B 
 S12630A S12630B S12631A S12631B S1264XA S1264XB S12650A S12650B S12651A S12651B S12690A S12690B S12691A S12691B 
 S128XXA S129XXA S22000A S22000B S22001A S22001B S22002A S22002B S22008A S22008B S22009A S22009B S22010A S22010B 
 S22011A S22011B S22012A S22012B S22018A S22018B S22019A S22019B S22020A S22020B S22021A S22021B S22022A S22022B 
 S22028A S22028B S22029A S22029B S22030A S22030B S22031A S22031B S22032A S22032B S22038A S22038B S22039A S22039B 
 S22040A S22040B S22041A S22041B S22042A S22042B S22048A S22048B S22049A S22049B S22050A S22050B S22051A S22051B 
 S22052A S22052B S22058A S22058B S22059A S22059B S22060A S22060B S22061A S22061B S22062A S22062B S22068A S22068B 
 S22069A S22069B S22070A S22070B S22071A S22071B S22072A S22072B S22078A S22078B S22079A S22079B S22080A S22080B 
 S22081A S22081B S22082A S22082B S22088A S22088B S22089A S22089B S229XXA S229XXB S32000A S32000B S32001A S32001B 
 S32002A S32002B S32008A S32008B S32009A S32009B S32010A S32010B S32011A S32011B S32012A S32012B S32018A S32018B 
 S32019A S32019B S32020A S32020B S32021A S32021B S32022A S32022B S32028A S32028B S32029A S32029B S32030A S32030B 
 S32031A S32031B S32032A S32032B S32038A S32038B S32039A S32039B S32040A S32040B S32041A S32041B S32042A S32042B 
 S32048A S32048B S32049A S32049B S32050A S32050B S32051A S32051B S32052A S32052B S32058A S32058B S32059A S32059B 
 S3210XA S3210XB S32110A S32110B S32111A S32111B S32112A S32112B S32119A S32119B S32120A S32120B S32121A S32121B 
 S32122A S32122B S32129A S32129B S32130A S32130B S32131A S32131B S32132A S32132B S32139A S32139B S3214XA S3214XB 
 S3215XA S3215XB S3216XA S3216XB S3217XA S3217XB S3219XA S3219XB S322XXA S322XXB S32301A S32301B S32302A S32302B 
 S32309A S32309B S32311A S32311B S32312A S32312B S32313A S32313B S32314A S32314B S32315A S32315B S32316A S32316B 
 S32391A S32391B S32392A S32392B S32399A S32399B S32401A S32401B S32402A S32402B S32409A S32409B S32411A S32411B 
 S32412A S32412B S32413A S32413B S32414A S32414B S32415A S32415B S32416A S32416B S32421A S32421B S32422A S32422B 
 S32423A S32423B S32424A S32424B S32425A S32425B S32426A S32426B S32431A S32431B S32432A S32432B S32433A S32433B 
 S32434A S32434B S32435A S32435B S32436A S32436B S32441A S32441B S32442A S32442B S32443A S32443B S32444A S32444B 
 S32445A S32445B S32446A S32446B S32451A S32451B S32452A S32452B S32453A S32453B S32454A S32454B S32455A S32455B 
 S32456A S32456B S32461A S32461B S32462A S32462B S32463A S32463B S32464A S32464B S32465A S32465B S32466A S32466B 
 S32471A S32471B S32472A S32472B S32473A S32473B S32474A S32474B S32475A S32475B S32476A S32476B S32481A S32481B 
 S32482A S32482B S32483A S32483B S32484A S32484B S32485A S32485B S32486A S32486B S32491A S32491B S32492A S32492B 
 S32499A S32499B S32501A S32501B S32502A S32502B S32509A S32509B S32511A S32511B S32512A S32512B S32519A S32519B 
 S32591A S32591B S32592A S32592B S32599A S32599B S32601A S32601B S32602A S32602B S32609A S32609B S32611A S32611B 
 S32612A S32612B S32613A S32613B S32614A S32614B S32615A S32615B S32616A S32616B S32691A S32691B S32692A S32692B 
 S32699A S32699B S32810A S32810B S32811A S32811B S3282XA S3282XB S3289XA S3289XB S329XXA S329XXB S42001A S42001B 
 S42002A S42002B S42009A S42009B S42011A S42011B S42012A S42012B S42013A S42013B S42014A S42014B S42015A S42015B 
 S42016A S42016B S42017A S42017B S42018A S42018B S42019A S42019B S42021A S42021B S42022A S42022B S42023A S42023B 
 S42024A S42024B S42025A S42025B S42026A S42026B S42031A S42031B S42032A S42032B S42033A S42033B S42034A S42034B 
 S42035A S42035B S42036A S42036B S42101A S42101B S42102A S42102B S42109A S42109B S42111A S42111B S42112A S42112B 
 S42113A S42113B S42114A S42114B S42115A S42115B S42116A S42116B S42121A S42121B S42122A S42122B S42123A S42123B 
 S42124A S42124B S42125A S42125B S42126A S42126B S42131A S42131B S42132A S42132B S42133A S42133B S42134A S42134B 
 S42135A S42135B S42136A S42136B S42141A S42141B S42142A S42142B S42143A S42143B S42144A S42144B S42145A S42145B 
 S42146A S42146B S42151A S42151B S42152A S42152B S42153A S42153B S42154A S42154B S42155A S42155B S42156A S42156B 
 S42191A S42191B S42192A S42192B S42199A S42199B S42201A S42201B S42202A S42202B S42209A S42209B S42211A S42211B 
 S42212A S42212B S42213A S42213B S42214A S42214B S42215A S42215B S42216A S42216B S42221A S42221B S42222A S42222B 
 S42223A S42223B S42224A S42224B S42225A S42225B S42226A S42226B S42231A S42231B S42232A S42232B S42239A S42239B 
 S42241A S42241B S42242A S42242B S42249A S42249B S42251A S42251B S42252A S42252B S42253A S42253B S42254A S42254B 
 S42255A S42255B S42256A S42256B S42261A S42261B S42262A S42262B S42263A S42263B S42264A S42264B S42265A S42265B 
 S42266A S42266B S42271A S42272A S42279A S42291A S42291B S42292A S42292B S42293A S42293B S42294A S42294B S42295A 
 S42295B S42296A S42296B S42301A S42301B S42302A S42302B S42309A S42309B S42311A S42312A S42319A S42321A S42321B 
 S42322A S42322B S42323A S42323B S42324A S42324B S42325A S42325B S42326A S42326B S42331A S42331B S42332A S42332B 
 S42333A S42333B S42334A S42334B S42335A S42335B S42336A S42336B S42341A S42341B S42342A S42342B S42343A S42343B 
 S42344A S42344B S42345A S42345B S42346A S42346B S42351A S42351B S42352A S42352B S42353A S42353B S42354A S42354B 
 S42355A S42355B S42356A S42356B S42361A S42361B S42362A S42362B S42363A S42363B S42364A S42364B S42365A S42365B 
 S42366A S42366B S42391A S42391B S42392A S42392B S42399A S42399B S42401A S42401B S42402A S42402B S42409A S42409B 
 S42411A S42411B S42412A S42412B S42413A S42413B S42414A S42414B S42415A S42415B S42416A S42416B S42421A S42421B 
 S42422A S42422B S42423A S42423B S42424A S42424B S42425A S42425B S42426A S42426B S42431A S42431B S42432A S42432B 
 S42433A S42433B S42434A S42434B S42435A S42435B S42436A S42436B S42441A S42441B S42442A S42442B S42443A S42443B 
 S42444A S42444B S42445A S42445B S42446A S42446B S42447A S42447B S42448A S42448B S42449A S42449B S42451A S42451B 
 S42452A S42452B S42453A S42453B S42454A S42454B S42455A S42455B S42456A S42456B S42461A S42461B S42462A S42462B 
 S42463A S42463B S42464A S42464B S42465A S42465B S42466A S42466B S42471A S42471B S42472A S42472B S42473A S42473B 
 S42474A S42474B S42475A S42475B S42476A S42476B S42481A S42482A S42489A S42491A S42491B S42492A S42492B S42493A 
 S42493B S42494A S42494B S42495A S42495B S42496A S42496B S4290XA S4290XB S4291XA S4291XB S4292XA S4292XB S52001A 
 S52001B S52001C S52002A S52002B S52002C S52009A S52009B S52009C S52011A S52012A S52019A S52021A S52021B S52021C 
 S52022A S52022B S52022C S52023A S52023B S52023C S52024A S52024B S52024C S52025A S52025B S52025C S52026A S52026B 
 S52026C S52031A S52031B S52031C S52032A S52032B S52032C S52033A S52033B S52033C S52034A S52034B S52034C S52035A 
 S52035B S52035C S52036A S52036B S52036C S52041A S52041B S52041C S52042A S52042B S52042C S52043A S52043B S52043C 
 S52044A S52044B S52044C S52045A S52045B S52045C S52046A S52046B S52046C S52091A S52091B S52091C S52092A S52092B 
 S52092C S52099A S52099B S52099C S52101A S52101B S52101C S52102A S52102B S52102C S52109A S52109B S52109C S52111A 
 S52112A S52119A S52121A S52121B S52121C S52122A S52122B S52122C S52123A S52123B S52123C S52124A S52124B S52124C 
 S52125A S52125B S52125C S52126A S52126B S52126C S52131A S52131B S52131C S52132A S52132B S52132C S52133A S52133B 
 S52133C S52134A S52134B S52134C S52135A S52135B S52135C S52136A S52136B S52136C S52181A S52181B S52181C S52182A 
 S52182B S52182C S52189A S52189B S52189C S52201A S52201B S52201C S52202A S52202B S52202C S52209A S52209B S52209C 
 S52211A S52212A S52219A S52221A S52221B S52221C S52222A S52222B S52222C S52223A S52223B S52223C S52224A S52224B 
 S52224C S52225A S52225B S52225C S52226A S52226B S52226C S52231A S52231B S52231C S52232A S52232B S52232C S52233A 
 S52233B S52233C S52234A S52234B S52234C S52235A S52235B S52235C S52236A S52236B S52236C S52241A S52241B S52241C 
 S52242A S52242B S52242C S52243A S52243B S52243C S52244A S52244B S52244C S52245A S52245B S52245C S52246A S52246B 
 S52246C S52251A S52251B S52251C S52252A S52252B S52252C S52253A S52253B S52253C S52254A S52254B S52254C S52255A 
 S52255B S52255C S52256A S52256B S52256C S52261A S52261B S52261C S52262A S52262B S52262C S52263A S52263B S52263C 
 S52264A S52264B S52264C S52265A S52265B S52265C S52266A S52266B S52266C S52271A S52271B S52271C S52272A S52272B 
 S52272C S52279A S52279B S52279C S52281A S52281B S52281C S52282A S52282B S52282C S52283A S52283B S52283C S52291A 
 S52291B S52291C S52292A S52292B S52292C S52299A S52299B S52299C S52301A S52301B S52301C S52302A S52302B S52302C 
 S52309A S52309B S52309C S52311A S52312A S52319A S52321A S52321B S52321C S52322A S52322B S52322C S52323A S52323B 
 S52323C S52324A S52324B S52324C S52325A S52325B S52325C S52326A S52326B S52326C S52331A S52331B S52331C S52332A 
 S52332B S52332C S52333A S52333B S52333C S52334A S52334B S52334C S52335A S52335B S52335C S52336A S52336B S52336C 
 S52341A S52341B S52341C S52342A S52342B S52342C S52343A S52343B S52343C S52344A S52344B S52344C S52345A S52345B 
 S52345C S52346A S52346B S52346C S52351A S52351B S52351C S52352A S52352B S52352C S52353A S52353B S52353C S52354A 
 S52354B S52354C S52355A S52355B S52355C S52356A S52356B S52356C S52361A S52361B S52361C S52362A S52362B S52362C 
 S52363A S52363B S52363C S52364A S52364B S52364C S52365A S52365B S52365C S52366A S52366B S52366C S52371A S52371B 
 S52371C S52372A S52372B S52372C S52379A S52379B S52379C S52381A S52381B S52381C S52382A S52382B S52382C S52389A 
 S52389B S52389C S52391A S52391B S52391C S52392A S52392B S52392C S52399A S52399B S52399C S52501A S52501B S52501C 
 S52502A S52502B S52502C S52509A S52509B S52509C S52511A S52511B S52511C S52512A S52512B S52512C S52513A S52513B 
 S52513C S52514A S52514B S52514C S52515A S52515B S52515C S52516A S52516B S52516C S52521A S52522A S52529A S52531A 
 S52531B S52531C S52532A S52532B S52532C S52539A S52539B S52539C S52541A S52541B S52541C S52542A S52542B S52542C 
 S52549A S52549B S52549C S52551A S52551B S52551C S52552A S52552B S52552C S52559A S52559B S52559C S52561A S52561B 
 S52561C S52562A S52562B S52562C S52569A S52569B S52569C S52571A S52571B S52571C S52572A S52572B S52572C S52579A 
 S52579B S52579C S52591A S52591B S52591C S52592A S52592B S52592C S52599A S52599B S52599C S52601A S52601B S52601C 
 S52602A S52602B S52602C S52609A S52609B S52609C S52611A S52611B S52611C S52612A S52612B S52612C S52613A S52613B 
 S52613C S52614A S52614B S52614C S52615A S52615B S52615C S52616A S52616B S52616C S52621A S52622A S52629A S52691A 
 S52691B S52691C S52692A S52692B S52692C S52699A S52699B S52699C S5290XA S5290XB S5290XC S5291XA S5291XB S5291XC 
 S5292XA S5292XB S5292XC S62001A S62001B S62002A S62002B S62009A S62009B S62011A S62011B S62012A S62012B S62013A 
 S62013B S62014A S62014B S62015A S62015B S62016A S62016B S62021A S62021B S62022A S62022B S62023A S62023B S62024A 
 S62024B S62025A S62025B S62026A S62026B S62031A S62031B S62032A S62032B S62033A S62033B S62034A S62034B S62035A 
 S62035B S62036A S62036B S62101A S62101B S62102A S62102B S62109A S62109B S62111A S62111B S62112A S62112B S62113A 
 S62113B S62114A S62114B S62115A S62115B S62116A S62116B S62121A S62121B S62122A S62122B S62123A S62123B S62124A 
 S62124B S62125A S62125B S62126A S62126B S62131A S62131B S62132A S62132B S62133A S62133B S62134A S62134B S62135A 
 S62135B S62136A S62136B S62141A S62141B S62142A S62142B S62143A S62143B S62144A S62144B S62145A S62145B S62146A 
 S62146B S62151A S62151B S62152A S62152B S62153A S62153B S62154A S62154B S62155A S62155B S62156A S62156B S62161A 
 S62161B S62162A S62162B S62163A S62163B S62164A S62164B S62165A S62165B S62166A S62166B S62171A S62171B S62172A 
 S62172B S62173A S62173B S62174A S62174B S62175A S62175B S62176A S62176B S62181A S62181B S62182A S62182B S62183A 
 S62183B S62184A S62184B S62185A S62185B S62186A S62186B S62201A S62201B S62202A S62202B S62209A S62209B S62211A 
 S62211B S62212A S62212B S62213A S62213B S62221A S62221B S62222A S62222B S62223A S62223B S62224A S62224B S62225A 
 S62225B S62226A S62226B S62231A S62231B S62232A S62232B S62233A S62233B S62234A S62234B S62235A S62235B S62236A 
 S62236B S62241A S62241B S62242A S62242B S62243A S62243B S62244A S62244B S62245A S62245B S62246A S62246B S62251A 
 S62251B S62252A S62252B S62253A S62253B S62254A S62254B S62255A S62255B S62256A S62256B S62291A S62291B S62292A 
 S62292B S62299A S62299B S62300A S62300B S62301A S62301B S62302A S62302B S62303A S62303B S62304A S62304B S62305A 
 S62305B S62306A S62306B S62307A S62307B S62308A S62308B S62309A S62309B S62310A S62310B S62311A S62311B S62312A 
 S62312B S62313A S62313B S62314A S62314B S62315A S62315B S62316A S62316B S62317A S62317B S62318A S62318B S62319A 
 S62319B S62320A S62320B S62321A S62321B S62322A S62322B S62323A S62323B S62324A S62324B S62325A S62325B S62326A 
 S62326B S62327A S62327B S62328A S62328B S62329A S62329B S62330A S62330B S62331A S62331B S62332A S62332B S62333A 
 S62333B S62334A S62334B S62335A S62335B S62336A S62336B S62337A S62337B S62338A S62338B S62339A S62339B S62340A 
 S62340B S62341A S62341B S62342A S62342B S62343A S62343B S62344A S62344B S62345A S62345B S62346A S62346B S62347A 
 S62347B S62348A S62348B S62349A S62349B S62350A S62350B S62351A S62351B S62352A S62352B S62353A S62353B S62354A 
 S62354B S62355A S62355B S62356A S62356B S62357A S62357B S62358A S62358B S62359A S62359B S62360A S62360B S62361A 
 S62361B S62362A S62362B S62363A S62363B S62364A S62364B S62365A S62365B S62366A S62366B S62367A S62367B S62368A 
 S62368B S62369A S62369B S62390A S62390B S62391A S62391B S62392A S62392B S62393A S62393B S62394A S62394B S62395A 
 S62395B S62396A S62396B S62397A S62397B S62398A S62398B S62399A S62399B S6290XA S6290XB S6291XA S6291XB S6292XA 
 S6292XB S72001A S72001B S72001C S72002A S72002B S72002C S72009A S72009B S72009C S72011A S72011B S72011C S72012A 
 S72012B S72012C S72019A S72019B S72019C S72031A S72031B S72031C S72032A S72032B S72032C S72033A S72033B S72033C 
 S72034A S72034B S72034C S72035A S72035B S72035C S72036A S72036B S72036C S72041A S72041B S72041C S72042A S72042B 
 S72042C S72043A S72043B S72043C S72044A S72044B S72044C S72045A S72045B S72045C S72046A S72046B S72046C S72051A 
 S72051B S72051C S72052A S72052B S72052C S72059A S72059B S72059C S72061A S72061B S72061C S72062A S72062B S72062C 
 S72063A S72063B S72063C S72064A S72064B S72064C S72065A S72065B S72065C S72066A S72066B S72066C S72091A S72091B 
 S72091C S72092A S72092B S72092C S72099A S72099B S72099C S72101A S72101B S72101C S72102A S72102B S72102C S72109A 
 S72109B S72109C S72111A S72111B S72111C S72112A S72112B S72112C S72113A S72113B S72113C S72114A S72114B S72114C 
 S72115A S72115B S72115C S72116A S72116B S72116C S72121A S72121B S72121C S72122A S72122B S72122C S72123A S72123B 
 S72123C S72124A S72124B S72124C S72125A S72125B S72125C S72126A S72126B S72126C S72141A S72141B S72141C S72142A 
 S72142B S72142C S72143A S72143B S72143C S72144A S72144B S72144C S72145A S72145B S72145C S72146A S72146B S72146C 
 S7221XA S7221XB S7221XC S7222XA S7222XB S7222XC S7223XA S7223XB S7223XC S7224XA S7224XB S7224XC S7225XA S7225XB 
 S7225XC S7226XA S7226XB S7226XC S72301A S72301B S72301C S72302A S72302B S72302C S72309A S72309B S72309C S72321A 
 S72321B S72321C S72322A S72322B S72322C S72323A S72323B S72323C S72324A S72324B S72324C S72325A S72325B S72325C 
 S72326A S72326B S72326C S72331A S72331B S72331C S72332A S72332B S72332C S72333A S72333B S72333C S72334A S72334B 
 S72334C S72335A S72335B S72335C S72336A S72336B S72336C S72341A S72341B S72341C S72342A S72342B S72342C S72343A 
 S72343B S72343C S72344A S72344B S72344C S72345A S72345B S72345C S72346A S72346B S72346C S72351A S72351B S72351C 
 S72352A S72352B S72352C S72353A S72353B S72353C S72354A S72354B S72354C S72355A S72355B S72355C S72356A S72356B 
 S72356C S72361A S72361B S72361C S72362A S72362B S72362C S72363A S72363B S72363C S72364A S72364B S72364C S72365A 
 S72365B S72365C S72366A S72366B S72366C S72391A S72391B S72391C S72392A S72392B S72392C S72399A S72399B S72399C 
 S72401A S72401B S72401C S72402A S72402B S72402C S72409A S72409B S72409C S72411A S72411B S72411C S72412A S72412B 
 S72412C S72413A S72413B S72413C S72414A S72414B S72414C S72415A S72415B S72415C S72416A S72416B S72416C S72421A 
 S72421B S72421C S72422A S72422B S72422C S72423A S72423B S72423C S72424A S72424B S72424C S72425A S72425B S72425C 
 S72426A S72426B S72426C S72431A S72431B S72431C S72432A S72432B S72432C S72433A S72433B S72433C S72434A S72434B 
 S72434C S72435A S72435B S72435C S72436A S72436B S72436C S72451A S72451B S72451C S72452A S72452B S72452C S72453A 
 S72453B S72453C S72454A S72454B S72454C S72455A S72455B S72455C S72456A S72456B S72456C S72461A S72461B S72461C 
 S72462A S72462B S72462C S72463A S72463B S72463C S72464A S72464B S72464C S72465A S72465B S72465C S72466A S72466B 
 S72466C S72471A S72472A S72479A S72491A S72491B S72491C S72492A S72492B S72492C S72499A S72499B S72499C S728X1A 
 S728X1B S728X1C S728X2A S728X2B S728X2C S728X9A S728X9B S728X9C S7290XA S7290XB S7290XC S7291XA S7291XB S7291XC 
 S7292XA S7292XB S7292XC S82001A S82001B S82001C S82002A S82002B S82002C S82009A S82009B S82009C S82011A S82011B 
 S82011C S82012A S82012B S82012C S82013A S82013B S82013C S82014A S82014B S82014C S82015A S82015B S82015C S82016A 
 S82016B S82016C S82021A S82021B S82021C S82022A S82022B S82022C S82023A S82023B S82023C S82024A S82024B S82024C 
 S82025A S82025B S82025C S82026A S82026B S82026C S82031A S82031B S82031C S82032A S82032B S82032C S82033A S82033B 
 S82033C S82034A S82034B S82034C S82035A S82035B S82035C S82036A S82036B S82036C S82041A S82041B S82041C S82042A 
 S82042B S82042C S82043A S82043B S82043C S82044A S82044B S82044C S82045A S82045B S82045C S82046A S82046B S82046C 
 S82091A S82091B S82091C S82092A S82092B S82092C S82099A S82099B S82099C S82101A S82101B S82101C S82102A S82102B 
 S82102C S82109A S82109B S82109C S82111A S82111B S82111C S82112A S82112B S82112C S82113A S82113B S82113C S82114A 
 S82114B S82114C S82115A S82115B S82115C S82116A S82116B S82116C S82121A S82121B S82121C S82122A S82122B S82122C 
 S82123A S82123B S82123C S82124A S82124B S82124C S82125A S82125B S82125C S82126A S82126B S82126C S82131A S82131B 
 S82131C S82132A S82132B S82132C S82133A S82133B S82133C S82134A S82134B S82134C S82135A S82135B S82135C S82136A 
 S82136B S82136C S82141A S82141B S82141C S82142A S82142B S82142C S82143A S82143B S82143C S82144A S82144B S82144C 
 S82145A S82145B S82145C S82146A S82146B S82146C S82151A S82151B S82151C S82152A S82152B S82152C S82153A S82153B 
 S82153C S82154A S82154B S82154C S82155A S82155B S82155C S82156A S82156B S82156C S82161A S82162A S82169A S82191A 
 S82191B S82191C S82192A S82192B S82192C S82199A S82199B S82199C S82201A S82201B S82201C S82202A S82202B S82202C 
 S82209A S82209B S82209C S82221A S82221B S82221C S82222A S82222B S82222C S82223A S82223B S82223C S82224A S82224B 
 S82224C S82225A S82225B S82225C S82226A S82226B S82226C S82231A S82231B S82231C S82232A S82232B S82232C S82233A 
 S82233B S82233C S82234A S82234B S82234C S82235A S82235B S82235C S82236A S82236B S82236C S82241A S82241B S82241C 
 S82242A S82242B S82242C S82243A S82243B S82243C S82244A S82244B S82244C S82245A S82245B S82245C S82246A S82246B 
 S82246C S82251A S82251B S82251C S82252A S82252B S82252C S82253A S82253B S82253C S82254A S82254B S82254C S82255A 
 S82255B S82255C S82256A S82256B S82256C S82261A S82261B S82261C S82262A S82262B S82262C S82263A S82263B S82263C 
 S82264A S82264B S82264C S82265A S82265B S82265C S82266A S82266B S82266C S82291A S82291B S82291C S82292A S82292B 
 S82292C S82299A S82299B S82299C S82301A S82301B S82301C S82302A S82302B S82302C S82309A S82309B S82309C S82311A 
 S82312A S82319A S82391A S82391B S82391C S82392A S82392B S82392C S82399A S82399B S82399C S82401A S82401B S82401C 
 S82402A S82402B S82402C S82409A S82409B S82409C S82421A S82421B S82421C S82422A S82422B S82422C S82423A S82423B 
 S82423C S82424A S82424B S82424C S82425A S82425B S82425C S82426A S82426B S82426C S82431A S82431B S82431C S82432A 
 S82432B S82432C S82433A S82433B S82433C S82434A S82434B S82434C S82435A S82435B S82435C S82436A S82436B S82436C 
 S82441A S82441B S82441C S82442A S82442B S82442C S82443A S82443B S82443C S82444A S82444B S82444C S82445A S82445B 
 S82445C S82446A S82446B S82446C S82451A S82451B S82451C S82452A S82452B S82452C S82453A S82453B S82453C S82454A 
 S82454B S82454C S82455A S82455B S82455C S82456A S82456B S82456C S82461A S82461B S82461C S82462A S82462B S82462C 
 S82463A S82463B S82463C S82464A S82464B S82464C S82465A S82465B S82465C S82466A S82466B S82466C S82491A S82491B 
 S82491C S82492A S82492B S82492C S82499A S82499B S82499C S8251XA S8251XB S8251XC S8252XA S8252XB S8252XC S8253XA 
 S8253XB S8253XC S8254XA S8254XB S8254XC S8255XA S8255XB S8255XC S8256XA S8256XB S8256XC S8261XA S8261XB S8261XC 
 S8262XA S8262XB S8262XC S8263XA S8263XB S8263XC S8264XA S8264XB S8264XC S8265XA S8265XB S8265XC S8266XA S8266XB 
 S8266XC S82811A S82812A S82819A S82821A S82822A S82829A S82831A S82831B S82831C S82832A S82832B S82832C S82839A 
 S82839B S82839C S82841A S82841B S82841C S82842A S82842B S82842C S82843A S82843B S82843C S82844A S82844B S82844C 
 S82845A S82845B S82845C S82846A S82846B S82846C S82851A S82851B S82851C S82852A S82852B S82852C S82853A S82853B 
 S82853C S82854A S82854B S82854C S82855A S82855B S82855C S82856A S82856B S82856C S82861A S82861B S82861C S82862A 
 S82862B S82862C S82863A S82863B S82863C S82864A S82864B S82864C S82865A S82865B S82865C S82866A S82866B S82866C 
 S82871A S82871B S82871C S82872A S82872B S82872C S82873A S82873B S82873C S82874A S82874B S82874C S82875A S82875B 
 S82875C S82876A S82876B S82876C S82891A S82891B S82891C S82892A S82892B S82892C S82899A S82899B S82899C S8290XA 
 S8290XB S8290XC S8291XA S8291XB S8291XC S8292XA S8292XB S8292XC '

// PROSFXID
// codes: icd-10-cm
define "Fractures Around A Joint Prosthesis":
  {
    'M96621', 'M96622', 'M96631', 'M96632', 'M9665', 'M96661', 'M96662', 'M96671', 'M96672', 'M9669', 'M9701XA',
    'M9702XA', 'M9711XA', 'M9712XA', 'M9721XA', 'M9722XA', 'M9731XA', 'M9732XA', 'M9741XA', 'M9742XA', 'M978XXA'
  }

// POHMRI2D
// codes: icd-10-cm
define "Hemorrhage Or Hematoma After A Procedure":
  {
    'D7821', 'D7822', 'D7831', 'D7832', 'E89810', 'E89811', 'E89820', 'E89821', 'G9751', 'G9752', 'G9761', 'G9762',
    'H59311', 'H59312', 'H59313', 'H59319', 'H59321', 'H59322', 'H59323', 'H59329', 'H59331', 'H59332', 'H59333',
    'H59339', 'H59341', 'H59342', 'H59343', 'H59349', 'H9541', 'H9542', 'H9551', 'H9552', 'I97610', 'I97611',
    'I97618', 'I9762', 'I97620', 'I97621', 'I97630', 'I97631', 'I97638', 'J95830', 'J95831', 'J95860', 'J95861',
    'K91840', 'K91841', 'K91870', 'K91871', 'L7621', 'L7622', 'L7631', 'L7632', 'M96830', 'M96831', 'M96840',
    'M96841', 'N99820', 'N99821', 'N99840', 'N99841'
  }

// HEMOTH2P
define "Treatments Of Hemorrhage Or Hematoma":
  ' 009000 00900ZZ 009030 00903ZZ 009040 00904ZZ 009100 00910ZZ 009200 00920ZZ 009300 00930ZZ 009330 00933ZZ 009340 
 00934ZZ 009400 00940ZZ 009500 00950ZZ 00960ZZ 009700 00970ZZ 009730 00973ZZ 009740 00974ZZ 009B00 009B0ZZ 
 009B30 009B3ZZ 009B40 009B4ZZ 009C00 009C0ZZ 009C30 009C3ZZ 009C40 009C4ZZ 009D00 009D0ZZ 009D30 009D3ZZ 009D40 
 009D4ZZ 009T00 009T0ZZ 009T30 009T3ZZ 009T40 009T4ZZ 009U00 009U0ZZ 009W00 009W0ZZ 009W30 009W3ZZ 009W40 
 009W4ZZ 009X00 009X0ZZ 009X30 009X3ZZ 009X40 009X4ZZ 009Y00 009Y0ZZ 009Y30 009Y3ZZ 009Y40 009Y4ZZ 00C0 00C1 
 00C2 00C3 00C4 00C5 00C6 00C7 00CB 00CC 00CD 00CU 00W000 00W030 00W040 00W600 00W630 00W640 0254 02B40ZZ 
 02B43ZZ 02B44ZZ 02LP 02LQ 02LR0CZ 02LR0DZ 02LR0ZZ 02LR3CZ 02LR3DZ 02LR3ZZ 02LR4CZ 02LR4DZ 02LR4ZZ 02LS 02LT 
 02LV 02LW 02Q0 02Q1 02Q2 02Q3 02Q4 02QA 02QB0 02QC0 02QP 02QQ 02QR 02QS 02QT 02QV 02QW 02QX 02U70J 02WA08 
 02WA0D 02WA0K 02WA38 02WA3D 02WA3J 02WA3K 02WA48 02WA4D 02WA4J 02WA4K 02WY08 02WY0D 02WY0J 02WY0K 02WY38 02WY3D 
 02WY3J 02WY3K 02WY48 02WY4D 02WY4J 02WY4K 03L 03Q 03VG0D 03VG0H 03VG3D 03VG3H 03VG4D 03VG4H 03VH0D 03VH0H 
 03VH3D 03VH3H 03VH4D 03VH4H 03VJ0D 03VJ0H 03VJ3D 03VJ3H 03VJ4D 03VJ4H 03VK0D 03VK0H 03VK3D 03VK3H 03VK4D 03VK4H 
 03VL0D 03VL0H 03VL3D 03VL3H 03VL4D 03VL4H 03VM0D 03VM0H 03VM3D 03VM3H 03VM4D 03VM4H 03VN0D 03VN0H 03VN3D 03VN3H 
 03VN4D 03VN4H 03VP0D 03VP0H 03VP3D 03VP3H 03VP4D 03VP4H 03VQ0D 03VQ0H 03VQ3D 03VQ3H 03VQ4D 03VQ4H 03VR0D 03VR3D 
 03VR4D 03VS0D 03VS3D 03VS4D 03VT0D 03VT3D 03VT4D 03VU0D 03VU3D 03VU4D 03VV0D 03VV3D 03VV4D 03WY0D 03WY0J 03WY0K 
 03WY3D 03WY3J 03WY3K 03WY4D 03WY4J 03WY4K 04L 04Q 04WY0D 04WY0J 04WY0K 04WY3D 04WY3J 04WY3K 04WY4D 04WY4J 
 04WY4K 05L 05Q 05WY0D 05WY0J 05WY0K 05WY3D 05WY3J 05WY3K 05WY4D 05WY4J 05WY4K 06L 06Q 06WY0D 06WY0J 06WY0K 
 06WY3D 06WY3J 06WY3K 06WY4D 06WY4J 06WY4K 079M00 079M0ZZ 079M30 079M3ZZ 079M40 079M4ZZ 079P00 079P0ZZ 07CM0 
 07CM3 07CP0 07WM00 07WM30 07WM40 07WP00 07WP30 07WP40 085G 085H 0896X0 0896XZZ 0897X0 0897XZZ 089A00 089A0ZZ 
 089A30 089A3ZZ 089B00 089B0ZZ 089B30 089B3ZZ 089E30 089E3ZZ 089F30 089F3ZZ 089G30 089G3ZZ 089H30 089H3ZZ 089N00 
 089N0ZZ 089N30 089N3ZZ 089NX0 089NXZZ 089P00 089P0ZZ 089P30 089P3ZZ 089PX0 089PXZZ 089Q00 089Q0ZZ 089Q30 
 089Q3ZZ 089QX0 089QXZZ 089R00 089R0ZZ 089R30 089R3ZZ 089RX0 089RXZZ 08CN0 08CN3 08CP0 08CP3 08CQ0 08CQ3 08CR0 
 08CR3 093 095K0 095K3 095K4 095K8 095M8 099300 09930ZZ 099330 09933ZZ 099340 09934ZZ 099370 09937ZZ 099380 
 09938ZZ 0993X0 0993XZZ 099400 09940ZZ 099430 09943ZZ 099440 09944ZZ 099470 09947ZZ 099480 09948ZZ 0994X0 
 0994XZZ 099500 09950ZZ 099570 09957ZZ 099580 09958ZZ 099600 09960ZZ 099670 09967ZZ 099680 09968ZZ 099700 
 09970ZZ 099730 09973ZZ 099740 09974ZZ 099770 09977ZZ 099780 09978ZZ 099800 09980ZZ 099830 09983ZZ 099840 
 09984ZZ 099870 09987ZZ 099880 09988ZZ 099B00 099B0ZZ 099B30 099B3ZZ 099B40 099B4ZZ 099B70 099B7ZZ 099B80 
 099B8ZZ 099C00 099C0ZZ 099C30 099C3ZZ 099C40 099C4ZZ 099C70 099C7ZZ 099C80 099C8ZZ 099K00 099K0ZZ 099K30 
 099K3ZZ 099K40 099K4ZZ 099K70 099K7ZZ 099K80 099K8ZZ 099KX0 099KXZZ 099L00 099L0ZZ 099L30 099L3ZZ 099L40 
 099L4ZZ 099L70 099L7ZZ 099L80 099L8ZZ 099M00 099M0ZZ 099M30 099M3ZZ 099M40 099M4ZZ 099M70 099M7ZZ 099M80 
 099M8ZZ 099P70 099P7ZZ 099P80 099P8ZZ 099Q00 099Q0ZZ 099Q70 099Q7ZZ 099Q80 099Q8ZZ 099R00 099R0ZZ 099R70 
 099R7ZZ 099R80 099R8ZZ 099S00 099S0ZZ 099S70 099S7ZZ 099S80 099S8ZZ 099T00 099T0ZZ 099T70 099T7ZZ 099T80 
 099T8ZZ 099U00 099U0ZZ 099U70 099U7ZZ 099U80 099U8ZZ 099V00 099V0ZZ 099V70 099V7ZZ 099V80 099V8ZZ 099W00 
 099W0ZZ 099W70 099W7ZZ 099W80 099W8ZZ 099X00 099X0ZZ 099X70 099X7ZZ 099X80 099X8ZZ 09C30 09C33 09C34 09C40 
 09C43 09C44 09C5 09C6 09C7 09C8 09CB 09CC 09CK0 09CK3 09CK4 09CK8 09CL 09CM 09CP8 09CQ 09CR 09CS 09CT 09CU 09CV 
 09CW 09CX 09WK00 09WK30 09WK40 09WK70 09WK80 0B9C00 0B9C0ZZ 0B9D00 0B9D0ZZ 0B9F00 0B9F0ZZ 0B9G00 0B9G0ZZ 0B9H00 
 0B9H0ZZ 0B9J00 0B9J0ZZ 0B9K00 0B9K0ZZ 0B9L00 0B9L0ZZ 0B9M00 0B9M0ZZ 0B9N00 0B9N0ZZ 0B9N30 0B9N80 0B9N8ZZ 0B9P00 
 0B9P0ZZ 0B9P30 0B9P80 0B9P8ZZ 0BCC0 0BCC3 0BCC4 0BCD0 0BCD3 0BCD4 0BCF0 0BCF3 0BCF4 0BCG0 0BCG3 0BCG4 0BCH0 
 0BCH3 0BCH4 0BCJ0 0BCJ3 0BCJ4 0BCK0 0BCK3 0BCK4 0BCL0 0BCL3 0BCL4 0BCM0 0BCM3 0BCM4 0BCN 0BCP 0BW17F 0BW18F 
 0BWK00 0BWK30 0BWK40 0BWL00 0BWL30 0BWL40 0BWQ00 0BWQ30 0BWQ40 0C9000 0C900ZZ 0C9030 0C903ZZ 0C90X0 0C90XZZ 
 0C9100 0C910ZZ 0C9130 0C913ZZ 0C91X0 0C91XZZ 0C9400 0C940ZZ 0C9430 0C943ZZ 0C94X0 0C94XZZ 0C9P00 0C9P0ZZ 0C9P30 
 0C9P3ZZ 0C9PX0 0C9PXZZ 0C9R00 0C9R0ZZ 0C9R30 0C9R3ZZ 0C9R40 0C9R4ZZ 0C9R70 0C9R7ZZ 0C9R80 0C9R8ZZ 0C9S00 
 0C9S0ZZ 0C9S30 0C9S3ZZ 0C9S40 0C9S4ZZ 0C9S70 0C9S7ZZ 0C9S80 0C9S8ZZ 0C9T00 0C9T0ZZ 0C9T30 0C9T3ZZ 0C9T40 
 0C9T4ZZ 0C9T70 0C9T7ZZ 0C9T80 0C9T8ZZ 0C9V00 0C9V0ZZ 0C9V30 0C9V3ZZ 0C9V40 0C9V4ZZ 0C9V70 0C9V7ZZ 0C9V80 
 0C9V8ZZ 0CC8 0CC9 0CCB 0CCC 0CCD 0CCF 0CCG 0CCH 0CCJ 0CCR 0CCS0 0CCS3 0CCS4 0CCT 0CCV 0CWS00 0CWS30 0CWS70 
 0CWS80 0D510ZZ 0D513ZZ 0D514ZZ 0D517 0D518 0D520ZZ 0D523ZZ 0D524ZZ 0D527 0D528 0D530ZZ 0D533ZZ 0D534ZZ 0D537 
 0D538 0D540ZZ 0D543ZZ 0D544ZZ 0D547 0D548 0D550ZZ 0D553ZZ 0D554ZZ 0D557 0D558 0D564ZZ 0D568 0D574ZZ 0D578 
 0D5E0ZZ 0D5E3ZZ 0D5E4ZZ 0D5E7 0D5E8 0D5F0ZZ 0D5F3ZZ 0D5F4ZZ 0D5F7 0D5F8 0D5G0ZZ 0D5G3ZZ 0D5G4ZZ 0D5G7 0D5G8 
 0D5H0ZZ 0D5H3ZZ 0D5H4ZZ 0D5H7 0D5H8 0D5K0ZZ 0D5K3ZZ 0D5K4ZZ 0D5K7 0D5K8 0D5L0ZZ 0D5L3ZZ 0D5L4ZZ 0D5L7 0D5L8 
 0D5M0ZZ 0D5M3ZZ 0D5M4ZZ 0D5M7 0D5M8 0D5N0ZZ 0D5N3ZZ 0D5N4ZZ 0D5N7 0D5N8 0D9S00 0D9S0ZZ 0D9T00 0D9T0ZZ 0D9U00 
 0D9U0ZZ 0D9U30 0D9U3ZZ 0D9U40 0D9U4ZZ 0D9V00 0D9V0ZZ 0D9W00 0D9W0ZZ 0DB10ZZ 0DB13ZZ 0DB14ZZ 0DB17ZZ 0DB18ZZ 
 0DB20ZZ 0DB23ZZ 0DB24ZZ 0DB27ZZ 0DB28ZZ 0DB30ZZ 0DB33ZZ 0DB34ZZ 0DB37ZZ 0DB38ZZ 0DB40ZZ 0DB43ZZ 0DB47ZZ 0DB48ZZ 
 0DB50ZZ 0DB53ZZ 0DB54ZZ 0DB57ZZ 0DB58ZZ 0DB64ZZ 0DB68ZZ 0DB74ZZ 0DB78ZZ 0DQ6 0DQ9 0F9000 0F900ZZ 0F9100 0F910ZZ 
 0F9200 0F920ZZ 0FC0 0FC1 0FC2 0FCG 0FW000 0FW030 0FW040 0G9200 0G920ZZ 0G9230 0G923ZZ 0G9240 0G924ZZ 0G9300 
 0G930ZZ 0G9330 0G933ZZ 0G9340 0G934ZZ 0G9400 0G940ZZ 0G9430 0G943ZZ 0G9440 0G944ZZ 0G9G00 0G9G0ZZ 0G9H00 
 0G9H0ZZ 0G9K00 0G9K0ZZ 0GC2 0GC3 0GC4 0GCG 0GCH 0GCK 0GW50 0GW53 0GW54 0GWK0 0GWK3 0GWK4 0H91X0 0H91XZZ 0H98X0 
 0H98XZZ 0H9T00 0H9T0ZZ 0H9TX 0H9U00 0H9U0ZZ 0H9UX 0H9V00 0H9V0ZZ 0H9VX 0H9W00 0H9W0ZZ 0H9WX0 0H9WXZZ 0H9X00 
 0H9X0ZZ 0H9XX0 0H9XXZZ 0HCT 0HCU 0HCV 0HCW 0HCX 0HWT00 0HWT30 0HWT70 0HWT80 0HWU00 0HWU30 0HWU70 0HWU80 0J900ZZ 
 0J9100 0J910ZZ 0J9130 0J940ZZ 0J950ZZ 0J960ZZ 0J970ZZ 0J980ZZ 0J990ZZ 0J9B0ZZ 0J9C0ZZ 0J9D0ZZ 0J9F0ZZ 0J9G0ZZ 
 0J9H0ZZ 0J9J00 0J9J0ZZ 0J9J30 0J9J3ZZ 0J9K00 0J9K0ZZ 0J9K30 0J9K3ZZ 0J9L0ZZ 0J9M0ZZ 0J9N0ZZ 0J9P0ZZ 0J9Q0ZZ 
 0J9R0ZZ 0JC 0JWS00 0JWS30 0JWT00 0JWT0X 0JWT30 0JWT3X 0JWV00 0JWV0X 0JWV30 0JWV3X 0JWW00 0JWW0X 0JWW30 0JWW3X 
 0K9000 0K900ZZ 0K9030 0K9040 0K904ZZ 0K9100 0K910ZZ 0K9130 0K9140 0K914ZZ 0K9200 0K920ZZ 0K9230 0K9240 0K924ZZ 
 0K9300 0K930ZZ 0K9330 0K9340 0K934ZZ 0K9400 0K940ZZ 0K9430 0K9440 0K944ZZ 0K9500 0K950ZZ 0K9530 0K9540 0K954ZZ 
 0K9600 0K960ZZ 0K9630 0K9640 0K964ZZ 0K9700 0K970ZZ 0K9730 0K9740 0K974ZZ 0K9800 0K980ZZ 0K9830 0K9840 0K984ZZ 
 0K9900 0K990ZZ 0K9930 0K9940 0K994ZZ 0K9B00 0K9B0ZZ 0K9B30 0K9B40 0K9B4ZZ 0K9C00 0K9C0ZZ 0K9C30 0K9C40 0K9D00 
 0K9D0ZZ 0K9D30 0K9D40 0K9F00 0K9F0ZZ 0K9F30 0K9F40 0K9F4ZZ 0K9G00 0K9G0ZZ 0K9G30 0K9G40 0K9G4ZZ 0K9H00 0K9H0ZZ 
 0K9H30 0K9H40 0K9H4ZZ 0K9J00 0K9J0ZZ 0K9J30 0K9J40 0K9J4ZZ 0K9K00 0K9K0ZZ 0K9K30 0K9K40 0K9K4ZZ 0K9L00 0K9L0ZZ 
 0K9L30 0K9L40 0K9L4ZZ 0K9M00 0K9M0ZZ 0K9M30 0K9M40 0K9M4ZZ 0K9N00 0K9N0ZZ 0K9N30 0K9N40 0K9N4ZZ 0K9P00 0K9P0ZZ 
 0K9P30 0K9P40 0K9P4ZZ 0K9Q00 0K9Q0ZZ 0K9Q30 0K9Q40 0K9Q4ZZ 0K9R00 0K9R0ZZ 0K9R30 0K9R40 0K9R4ZZ 0K9S00 0K9S0ZZ 
 0K9S30 0K9S40 0K9S4ZZ 0K9T00 0K9T0ZZ 0K9T30 0K9T40 0K9T4ZZ 0K9V00 0K9V0ZZ 0K9V30 0K9V40 0K9V4ZZ 0K9W00 0K9W0ZZ 
 0K9W30 0K9W40 0K9W4ZZ 0KC 0KWX00 0KWX30 0KWX40 0KWY00 0KWY30 0KWY40 0N9P00 0N9P0ZZ 0N9P30 0N9P40 0N9P4ZZ 0N9Q00 
 0N9Q0ZZ 0N9Q30 0N9Q40 0N9Q4ZZ 0R9000 0R900ZZ 0R9100 0R910ZZ 0R9400 0R940ZZ 0R9600 0R960ZZ 0R9A00 0R9A0ZZ 0R9C00 
 0R9C0ZZ 0R9D00 0R9D0ZZ 0R9J00 0R9J0ZZ 0R9K00 0R9K0ZZ 0R9L00 0R9L0ZZ 0R9M00 0R9M0ZZ 0R9N00 0R9N0ZZ 0R9P00 
 0R9P0ZZ 0R9Q00 0R9Q0ZZ 0R9R00 0R9R0ZZ 0R9S00 0R9S0ZZ 0R9T00 0R9T0ZZ 0R9U00 0R9U0ZZ 0R9V00 0R9V0ZZ 0R9W00 
 0R9W0ZZ 0R9X00 0R9X0ZZ 0S9000 0S900ZZ 0S9300 0S930ZZ 0S9500 0S950ZZ 0S9600 0S960ZZ 0S9700 0S970ZZ 0S9800 
 0S980ZZ 0S9900 0S990ZZ 0S9B00 0S9B0ZZ 0S9C00 0S9C0ZZ 0S9D00 0S9D0ZZ 0S9F00 0S9F0ZZ 0S9G00 0S9G0ZZ 0S9K00 
 0S9K0ZZ 0S9L00 0S9L0ZZ 0S9M00 0S9M0ZZ 0S9N00 0S9N0ZZ 0S9P00 0S9P0ZZ 0S9Q00 0S9Q0ZZ 0T9000 0T900ZZ 0T9030 
 0T903ZZ 0T9040 0T904ZZ 0T9100 0T910ZZ 0T9130 0T913ZZ 0T9140 0T914ZZ 0T9300 0T9330 0T9340 0T9400 0T9430 0T9440 
 0T9B00 0T9C00 0TC00 0TC07 0TC08 0TC10 0TC17 0TC18 0TC30 0TC40 0TCB0 0TCB3 0TCB4 0TCC0 0TCC3 0TCC4 0TW500 0TW530 
 0TW540 0TW570 0TW580 0TWB00 0TWB03 0TWB30 0TWB33 0TWB40 0TWB43 0TWB70 0TWB73 0TWB80 0TWB83 0U9000 0U900ZZ 
 0U9040 0U904ZZ 0U9080 0U908ZZ 0U9100 0U910ZZ 0U9140 0U914ZZ 0U9180 0U918ZZ 0U9200 0U920ZZ 0U9240 0U924ZZ 0U9280 
 0U928ZZ 0U950ZZ 0U960ZZ 0U970ZZ 0U9900 0U990ZZ 0U9930 0U993ZZ 0U9940 0U994ZZ 0U9970 0U997ZZ 0U9980 0U998ZZ 
 0U9C00 0U9C0ZZ 0U9C30 0U9C3ZZ 0U9C40 0U9C4ZZ 0U9C70 0U9C7ZZ 0U9C80 0U9C8ZZ 0U9F00 0U9F0ZZ 0U9F30 0U9F3ZZ 0U9F40 
 0U9F4ZZ 0U9F70 0U9F7ZZ 0U9F80 0U9F8ZZ 0UC0 0UC1 0UC2 0UC5 0UC6 0UC7 0UC90 0UC93 0UC94 0UCF 0UW300 0UW330 0UW340 
 0UW800 0UW830 0UW840 0UW870 0UW880 0UWD00 0UWD30 0UWD40 0UWD70 0UWD80 0UWH00 0UWH30 0UWH40 0UWH70 0UWH80 0V9S00 
 0V9S0ZZ 0V9S30 0V9S3ZZ 0V9S40 0V9S4ZZ 0V9SX0 0V9SXZZ 0V9T00 0V9T0ZZ 0V9T30 0V9T3ZZ 0V9T40 0V9T4ZZ 0V9TX0 
 0V9TXZZ 0VC0 0VC9 0VCB 0VCC 0VCS0 0VCS3 0VCS4 0VWS00 0VWS30 0VWS40 0VWS70 0VWS80 0W3 0W9100 0W910ZZ 0W9200 
 0W920ZZ 0W9230 0W923ZZ 0W9240 0W924ZZ 0W9300 0W930ZZ 0W9330 0W933ZZ 0W9340 0W934ZZ 0W9400 0W940ZZ 0W9430 
 0W943ZZ 0W9440 0W944ZZ 0W9500 0W950ZZ 0W9530 0W953ZZ 0W9540 0W954ZZ 0W9600 0W960ZZ 0W9630 0W963ZZ 0W9640 
 0W964ZZ 0W9900Z 0W990ZZ 0W994ZZ 0W9B00Z 0W9B0ZZ 0W9B4ZZ 0W9C00Z 0W9C0ZZ 0W9C30Z 0W9C3ZZ 0W9C40Z 0W9C4ZZ 0W9D30 
 0W9D3ZZ 0W9D40 0W9D4ZZ 0W9G00 0W9G0ZZ 0W9J00 0W9J0ZZ 0W9J40 0W9J4ZZ 0W9J7 0W9J8 0WC10 0WC13 0WC14 0WC90 0WC93 
 0WC94 0WCB0 0WCB3 0WCB4 0WCC0 0WCC3 0WCC4 0WCJ0 0WCP0 0WCQ0 0WCQ3 0WCQ4 0WCR0 0WW000 0WW030 0WW040 0WW100 
 0WW130 0WW140 0WW200 0WW230 0WW240 0WW400 0WW430 0WW440 0WW500 0WW530 0WW540 0WW600 0WW630 0WW640 0WW900 0WW930 
 0WW940 0WWB00 0WWB30 0WWB40 0WWC00 0WWC30 0WWC40 0WWG00 0WWG30 0WWG40 0WWH00 0WWH30 0WWH40 0WWJ00 0WWJ30 0WWJ40 
 0WWK00 0WWK30 0WWK40 0WWL00 0WWL30 0WWL40 0WWM00 0WWM30 0WWM40 0X3 0X9J00 0X9J0ZZ 0X9J30 0X9J3ZZ 0X9J40 0X9J4ZZ 
 0X9K00 0X9K0ZZ 0X9K30 0X9K3ZZ 0X9K40 0X9K4ZZ 0XW600 0XW630 0XW640 0XW700 0XW730 0XW740 0Y3 0YW900 0YW930 0YW940 
 0YWB00 0YWB30 0YWB40 2Y41 3E050T 3E053T 3E060T 3E063T 3E093T 3E097T 3E09XT 3E0D3T 3E0D7T 3E0DXT 3E0G3T 3E0G7T 
 3E0G8T 3E0H3T 3E0H7T 3E0H8T 3E0K3T 3E0K7T 3E0K8T 3E0N7T 3E0N8T XW0G8 XW0H8 '

// COAGDID
// codes: icd-10-cm
define "Coagulation Disorders":
  {
    'D473', 'D6102', 'D6103', 'D6109', 'D611', 'D612', 'D613', 'D61810', 'D61811', 'D61818', 'D6182', 'D6189',
    'D619', 'D65', 'D66', 'D67', 'D680', 'D6800', 'D6801', 'D68020', 'D68021', 'D68022', 'D68023', 'D68029',
    'D6803', 'D6804', 'D6809', 'D681', 'D682', 'D68311', 'D68312', 'D68318', 'D684', 'D688', 'D689', 'D691',
    'D693', 'D6941', 'D6942', 'D6949', 'D6951', 'D6959', 'D696', 'D698', 'D699', 'Z7901', 'Z7902'
  }

// MEDBLEEDD
// codes: icd-10-cm
define "Bleeding From Medication":
  {
    'D6832', 'T45515A', 'T45525A', 'T45615A'
  }

// THROMBOLYTICP
// codes: icd-10-pcs
define "Thrombolytic Administration":
  {
    '3E03017', '3E03317', '3E04017', '3E04317', '3E05017', '3E05317', '3E06017', '3E06317', '3E07017', '3E07317',
    '3E08017', '3E08317'
  }

// PHYSIDB
// codes: icd-10-cm
define "Acute Kidney Failure":
  {
    'N170', 'N171', 'N172', 'N178', 'N179', 'N19', 'N990'
  }

// DIALYIP
// codes: icd-10-pcs
define "Dialysis":
  {
    '3E1M39Z', '5A1D00Z', '5A1D60Z', '5A1D70Z', '5A1D80Z', '5A1D90Z'
  }

// DIALY2P
// codes: icd-10-pcs
define "Dialysis Access":
  {
    '031509D', '031509F', '031509V', '031509W', '03150AD', '03150AF', '03150AV', '03150AW', '03150JD', '03150JF',
    '03150JV', '03150JW', '03150KD', '03150KF', '03150KV', '03150KW', '03150ZD', '03150ZF', '03150ZV', '03150ZW',
    '031609D', '031609F', '031609V', '031609W', '03160AD', '03160AF', '03160AV', '03160AW', '03160JD', '03160JF',
    '03160JV', '03160JW', '03160KD', '03160KF', '03160KV', '03160KW', '03160ZD', '03160ZF', '03160ZV', '03160ZW',
    '031709D', '031709F', '031709V', '031709W', '03170AD', '03170AF', '03170AV', '03170AW', '03170JD', '03170JF',
    '03170JV', '03170JW', '03170KD', '03170KF', '03170KV', '03170KW', '03170ZD', '03170ZF', '03170ZV', '03170ZW',
    '03173ZF', '031809D', '031809F', '031809V', '031809W', '03180AD', '03180AF', '03180AV', '03180AW', '03180JD',
    '03180JF', '03180JV', '03180JW', '03180KD', '03180KF', '03180KV', '03180KW', '03180ZD', '03180ZF', '03180ZV',
    '03180ZW', '03183ZF', '031909F', '03190AF', '03190JF', '03190KF', '03190ZF', '03193ZF', '031A09F', '031A0AF',
    '031A0JF', '031A0KF', '031A0ZF', '031A3ZF', '031B09F', '031B0AF', '031B0JF', '031B0KF', '031B0ZF', '031B3ZF',
    '031C09F', '031C0AF', '031C0JF', '031C0KF', '031C0ZF', '031C3ZF', '041K09S', '041K0AS', '041K0JS', '041K0KS',
    '041K0ZS', '041K3JS', '041L09S', '041L0AS', '041L0JS', '041L0KS', '041L0ZS', '041L3JS', 'X2KB317', 'X2KC317'
  }

// CARDIID
// codes: icd-10-cm
define "Cardiac Arrest":
  {
    'I462', 'I468', 'I469'
  }

// CARDRID
// codes: icd-10-cm
define "Severe Heart Rhythm Disorders":
  {
    'I442', 'I470', 'I472', 'I4720', 'I4721', 'I4729', 'I4901', 'I4902'
  }

// SHOCKID
// codes: icd-10-cm
define "Shock":
  {
    'O0331', 'O0381', 'O0481', 'O0731', 'O083', 'O751', 'R570', 'R571', 'R578', 'R579', 'R6521', 'T782XXA',
    'T8051XA', 'T8052XA', 'T8059XA', 'T8110XA', 'T8111XA', 'T8112XA', 'T8119XA', 'T882XXA', 'T886XXA'
  }

// CRENLFD
// codes: icd-10-cm
define "Kidney Disease Stage 5":
  {
    'I120', 'I1311', 'I132', 'N185', 'N186'
  }

// URINARYOBSID
// codes: icd-10-cm
define "Urinary Tract Obstruction":
  {
    'N13721', 'N13722', 'N13729', 'N13731', 'N13732', 'N13739', 'N138', 'N139', 'N320', 'N35010', 'N35011',
    'N35012', 'N35013', 'N35014', 'N35016', 'N35021', 'N35028', 'N35111', 'N35112', 'N35113', 'N35114', 'N35116',
    'N35119', 'N3512', 'N358', 'N35811', 'N35812', 'N35813', 'N35814', 'N35816', 'N35819', 'N3582', 'N359',
    'N35911', 'N35912', 'N35913', 'N35914', 'N35916', 'N35919', 'N3592', 'N401', 'N403', 'N99110', 'N99111',
    'N99112', 'N99113', 'N99114', 'N99115', 'N99116', 'N9912', 'Q642', 'Q6431', 'Q6432', 'Q6433', 'Q6439'
  }

// SOLKIDD
// codes: icd-10-cm
define "Single Kidney":
  {
    'Q600', 'Q602', 'Q606', 'T8610', 'T8611', 'T8612', 'T8613', 'T8619', 'Z905'
  }

// PNEPHREP
// codes: icd-10-pcs
define "Kidney Removal":
  {
    '0TB00ZZ', '0TB04ZZ', '0TB10ZZ', '0TB14ZZ', '0TT00ZZ', '0TT04ZG', '0TT04ZZ', '0TT10ZZ', '0TT14ZG', '0TT14ZZ'
  }

// ACURF2D
// codes: icd-10-cm
define "Acute Respiratory Failure After A Procedure":
  {
    'J95821', 'J95822'
  }

// PR9672P
// codes: icd-10-pcs
define "Ventilation Over 96 Hours":
  {
    '5A1955Z'
  }

// PR9671P
// codes: icd-10-pcs
define "Ventilation 24 To 96 Hours":
  {
    '5A1945Z'
  }

// PR9604P
// codes: icd-10-pcs
define "Intubation":
  {
    '0BH13EZ', '0BH17EZ', '0BH18EZ'
  }

// ACURF3D
// codes: icd-10-cm
define "Acute Respiratory Failure":
  {
    'J80', 'J95821', 'J95822', 'J9600', 'J9601', 'J9602', 'J9610', 'J9611', 'J9612', 'J9620', 'J9621', 'J9622',
    'J9690', 'J9691', 'J9692', 'Z9911', 'Z9912'
  }

// ESHFD
// codes: icd-10-cm
define "End Stage Heart Failure":
  {
    'I5084'
  }

// TRACHID
// codes: icd-10-cm
define "Tracheostomy Status Or Complication":
  {
    'J9500', 'J9501', 'J9502', 'J9503', 'J9504', 'J9509', 'Z430', 'Z930'
  }

// TRACHIP
// codes: icd-10-pcs
define "Tracheostomy":
  {
    '0B110F4', '0B110Z4', '0B113F4', '0B113Z4', '0B114F4', '0B114Z4', '0BW10FZ', '0BW13FZ', '0BW14FZ', '0WB6XZ2'
  }

// MALHYPD
// codes: icd-10-cm
define "Malignant Hyperthermia":
  {
    'T883XXA'
  }

// NEUROMD
// codes: icd-10-cm
define "Neuromuscular Disorders":
  {
    'E7402', 'G121', 'G1220', 'G1221', 'G1222', 'G1223', 'G1224', 'G1225', 'G1229', 'G128', 'G129', 'G14', 'G610',
    'G7000', 'G7001', 'G701', 'G702', 'G7080', 'G7081', 'G7089', 'G709', 'G710', 'G7100', 'G7101', 'G7102',
    'G71031', 'G71032', 'G71033', 'G710340', 'G710341', 'G710342', 'G710349', 'G71035', 'G71038', 'G71039',
    'G7109', 'G7111', 'G7112', 'G7113', 'G7119', 'G712', 'G7120', 'G7121', 'G71220', 'G71228', 'G7129', 'G713',
    'G718', 'G719', 'G720', 'G721', 'G722', 'G723', 'G7241', 'G7249', 'G7281', 'G7289', 'G729', 'G731', 'G733',
    'G737', 'G800', 'G8250', 'G8251', 'G8252', 'G8253', 'G8254', 'M0540', 'M05411', 'M05412', 'M05419', 'M05421',
    'M05422', 'M05429', 'M05431', 'M05432', 'M05439', 'M05441', 'M05442', 'M05449', 'M05451', 'M05452', 'M05459',
    'M05461', 'M05462', 'M05469', 'M05471', 'M05472', 'M05479', 'M0549', 'M3301', 'M3311', 'M3321', 'M3391',
    'M3482', 'M3503', 'M4143', 'M4144', 'M4145'
  }

// DGNEUID
// codes: icd-10-cm
define "Degenerative Neurological Disorders":
  {
    'F0151', 'F01C0', 'F01C11', 'F01C18', 'F01C2', 'F01C3', 'F01C4', 'F0281', 'F02C0', 'F02C11', 'F02C18', 'F02C2',
    'F02C3', 'F02C4', 'F0391', 'F03C0', 'F03C11', 'F03C18', 'F03C2', 'F03C3', 'F03C4', 'F04', 'F05', 'F060',
    'F061', 'F068', 'F070', 'F0789', 'F079', 'F09', 'F482', 'G3101', 'G3109', 'G311', 'G3180', 'G3183', 'G3185',
    'G3186', 'G9382'
  }

// PRESOPP
// codes: icd-10-pcs
define "Esophageal Surgery":
  {
    '0D11074', '0D11076', '0D11079', '0D1107A', '0D1107B', '0D110J4', '0D110J6', '0D110J9', '0D110JA', '0D110JB',
    '0D110K4', '0D110K6', '0D110K9', '0D110KA', '0D110KB', '0D110Z4', '0D110Z6', '0D110Z9', '0D110ZA', '0D110ZB',
    '0D11474', '0D11476', '0D11479', '0D1147A', '0D1147B', '0D114J4', '0D114J6', '0D114J9', '0D114JA', '0D114JB',
    '0D114K4', '0D114K6', '0D114K9', '0D114KA', '0D114KB', '0D114Z4', '0D114Z6', '0D114Z9', '0D114ZA', '0D114ZB',
    '0D12074', '0D12076', '0D12079', '0D1207A', '0D1207B', '0D120J4', '0D120J6', '0D120J9', '0D120JA', '0D120JB',
    '0D120K4', '0D120K6', '0D120K9', '0D120KA', '0D120KB', '0D120Z4', '0D120Z6', '0D120Z9', '0D120ZA', '0D120ZB',
    '0D12474', '0D12476', '0D12479', '0D1247A', '0D1247B', '0D124J4', '0D124J6', '0D124J9', '0D124JA', '0D124JB',
    '0D124K4', '0D124K6', '0D124K9', '0D124KA', '0D124KB', '0D124Z4', '0D124Z6', '0D124Z9', '0D124ZA', '0D124ZB',
    '0D13074', '0D13076', '0D13079', '0D1307A', '0D1307B', '0D130J4', '0D130J6', '0D130J9', '0D130JA', '0D130JB',
    '0D130K4', '0D130K6', '0D130K9', '0D130KA', '0D130KB', '0D130Z4', '0D130Z6', '0D130Z9', '0D130ZA', '0D130ZB',
    '0D13474', '0D13476', '0D13479', '0D1347A', '0D1347B', '0D134J4', '0D134J6', '0D134J9', '0D134JA', '0D134JB',
    '0D134K4', '0D134K6', '0D134K9', '0D134KA', '0D134KB', '0D134Z4', '0D134Z6', '0D134Z9', '0D134ZA', '0D134ZB',
    '0D15074', '0D15076', '0D15079', '0D1507A', '0D1507B', '0D150J4', '0D150J6', '0D150J9', '0D150JA', '0D150JB',
    '0D150K4', '0D150K6', '0D150K9', '0D150KA', '0D150KB', '0D150Z4', '0D150Z6', '0D150Z9', '0D150ZA', '0D150ZB',
    '0D15474', '0D15476', '0D15479', '0D1547A', '0D1547B', '0D154J4', '0D154J6', '0D154J9', '0D154JA', '0D154JB',
    '0D154K4', '0D154K6', '0D154K9', '0D154KA', '0D154KB', '0D154Z4', '0D154Z6', '0D154Z9', '0D154ZA', '0D154ZB',
    '0DB10ZZ', '0DB14ZZ', '0DB20ZZ', '0DB24ZZ', '0DB30ZZ', '0DB34ZZ', '0DB40ZZ', '0DB44ZZ', '0DB50ZZ', '0DB54ZZ',
    '0DR507Z', '0DR50JZ', '0DR50KZ', '0DR547Z', '0DR54JZ', '0DR54KZ', '0DT10ZZ', '0DT14ZZ', '0DT17ZZ', '0DT18ZZ',
    '0DT20ZZ', '0DT24ZZ', '0DT27ZZ', '0DT28ZZ', '0DT30ZZ', '0DT34ZZ', '0DT37ZZ', '0DT38ZZ', '0DT40ZZ', '0DT44ZZ',
    '0DT47ZZ', '0DT48ZZ', '0DT50ZZ', '0DT54ZZ', '0DT57ZZ', '0DT58ZZ', '0DX60Z5', '0DX64Z5', '0DX80Z5', '0DX84Z5',
    '0DXE0Z5', '0DXE4Z5'
  }

// LUNGCIP
// codes: icd-10-pcs
define "Lung Cancer Surgery":
  {
    '0BB20ZZ', '0BB30ZZ', '0BB40ZZ', '0BB50ZZ', '0BB60ZZ', '0BB70ZZ', '0BB80ZZ', '0BB90ZZ', '0BBB0ZZ', '0BBC0ZZ',
    '0BBC4ZZ', '0BBD0ZZ', '0BBD4ZZ', '0BBF0ZZ', '0BBF4ZZ', '0BBG0ZZ', '0BBG4ZZ', '0BBH0ZZ', '0BBH4ZZ', '0BBJ0ZZ',
    '0BBJ4ZZ', '0BBK0ZZ', '0BBK4ZZ', '0BBL0ZZ', '0BBL4ZZ', '0BBM0ZZ', '0BBM4ZZ', '0BBT0ZZ', '0BBT4ZZ', '0BT20ZZ',
    '0BT24ZZ', '0BT30ZZ', '0BT34ZZ', '0BT40ZZ', '0BT44ZZ', '0BT50ZZ', '0BT54ZZ', '0BT60ZZ', '0BT64ZZ', '0BT70ZZ',
    '0BT74ZZ', '0BT80ZZ', '0BT84ZZ', '0BT90ZZ', '0BT94ZZ', '0BTB0ZZ', '0BTB4ZZ', '0BTC0ZZ', '0BTC4ZZ', '0BTD0ZZ',
    '0BTD4ZZ', '0BTF0ZZ', '0BTF4ZZ', '0BTG0ZZ', '0BTG4ZZ', '0BTH0ZZ', '0BTH4ZZ', '0BTJ0ZZ', '0BTJ4ZZ', '0BTK0ZZ',
    '0BTK4ZZ', '0BTL0ZZ', '0BTL4ZZ', '0BTM0ZZ', '0BTM4ZZ', '0BTT0ZZ', '0BTT4ZZ', '0PB20ZZ', '0PB24ZZ', '0PT20ZZ',
    '0WB80ZZ', '0WB84ZZ', '0WBC0ZZ', '0WBC4ZZ', '0WU807Z', '0WU80JZ', '0WU80KZ', '0WU847Z', '0WU84JZ', '0WU84KZ'
  }

// LUNGHEARTTXP
// codes: icd-10-pcs
define "Lung Or Heart Transplant":
  {
    '02HA0QZ', '02HA0RS', '02HA0RZ', '02HA3QZ', '02HA3RS', '02HA3RZ', '02HA4QZ', '02HA4RS', '02HA4RZ', '02RA0LZ',
    '02RA0MZ', '02YA0Z0', '02YA0Z1', '02YA0Z2', '0BYC0Z0', '0BYC0Z1', '0BYC0Z2', '0BYD0Z0', '0BYD0Z1', '0BYD0Z2',
    '0BYF0Z0', '0BYF0Z1', '0BYF0Z2', '0BYG0Z0', '0BYG0Z1', '0BYG0Z2', '0BYH0Z0', '0BYH0Z1', '0BYH0Z2', '0BYJ0Z0',
    '0BYJ0Z1', '0BYJ0Z2', '0BYK0Z0', '0BYK0Z1', '0BYK0Z2', '0BYL0Z0', '0BYL0Z1', '0BYL0Z2', '0BYM0Z0', '0BYM0Z1',
    '0BYM0Z2'
  }

// NUCRANP
define "Airway And Face Surgery":
  ' 008P 008Q 07T1 07T2 095N0 095N3 095N4 095P0 095Q0 095R0 095S0 095T0 095U0 095V0 095W0 095X0 097N 099N00 099N0ZZ 
 099N30 099N40 099P00 099P0ZZ 099Q00 099Q0ZZ 099R00 099R0ZZ 099S00 099S0ZZ 099T00 099T0ZZ 099U00 099U0ZZ 099V00 
 099V0ZZ 099W00 099W0ZZ 099X00 099X0ZZ 09BN0ZZ 09BP0ZZ 09BQ0ZZ 09BR0ZZ 09BS0ZZ 09BT0ZZ 09BU0ZZ 09BV0ZZ 09BW0ZZ 
 09BX0ZZ 09CN0 09CN3 09CN7 09CN8 09CP0 09CQ0 09CR0 09CS0 09CT0 09CU0 09CV0 09CW0 09CX0 09DP0 09DQ0 09DR0 09DS0 
 09DT0 09DU0 09DV0 09DW0 09DX0 09NN 09NP0 09NQ0 09NR0 09NS0 09NT0 09NU0 09NV0 09NW0 09NX0 09QN0 09QN3 09QN7 
 09QN8 09QP0 09QQ0 09QR0 09QS0 09QT0 09QU0 09QV0 09QW0 09QX0 09RN 09TN 09TP0 09TQ0 09TR0 09TS0 09TT0 09TU0 09TV0 
 09TW0 09TX0 09UN 09UP0 09UQ0 09UR0 09US0 09UT0 09UU0 09UV0 09UW0 09UX0 0B110D 0B51 0B52 0B71 0B72 0B9100 
 0B910ZZ 0B9130 0B913ZZ 0B9140 0B914ZZ 0B9200 0B920ZZ 0B9230 0B923ZZ 0B9240 0B924ZZ 0BB10ZZ 0BB13ZZ 0BB14ZZ 
 0BB17ZZ 0BB18ZZ 0BB20ZZ 0BB23ZZ 0BB24ZZ 0BB27ZZ 0BB28ZZ 0BC10 0BC13 0BC14 0BC20 0BC23 0BC24 0BF10 0BF13 0BF14 
 0BF17 0BF18 0BF20 0BF23 0BF24 0BF27 0BF28 0BH10 0BH13D 0BH13Y 0BH14 0BH172 0BH17D 0BH17Y 0BH182 0BH18D 0BH18Y 
 0BL1 0BL2 0BM1 0BM2 0BN1 0BN2 0BP10 0BP13 0BP14 0BP170 0BP172 0BP177 0BP17C 0BP17D 0BP17J 0BP17K 0BP180 0BP182 
 0BP187 0BP18C 0BP18D 0BP18J 0BP18K 0BQ1 0BQ2 0BR1 0BR2 0BS1 0BS2 0BT1 0BT2 0BU1 0BU2 0BV1 0BV2 0BW100 0BW102 
 0BW107 0BW10C 0BW10D 0BW10J 0BW10K 0BW130 0BW132 0BW137 0BW13C 0BW13D 0BW13J 0BW13K 0BW140 0BW142 0BW147 0BW14C 
 0BW14D 0BW14J 0BW14K 0BW170 0BW172 0BW177 0BW17C 0BW17D 0BW17J 0BW17K 0BW180 0BW182 0BW187 0BW18C 0BW18D 0BW18J 
 0BW18K 0C52 0C53 0C540 0C57 0C5M 0C5R 0C5S 0C5T 0C5V 0C7M 0C7S 0C9200 0C920ZZ 0C9300 0C930ZZ 0C9330 0C933ZZ 
 0C93X0 0C93XZZ 0C9400 0C940ZZ 0C9700 0C970ZZ 0C9730 0C973ZZ 0C97X0 0C97XZZ 0C9M00 0C9M0ZZ 0C9M30 0C9M3ZZ 0C9M40 
 0C9M4ZZ 0C9R00 0C9R0ZZ 0C9R30 0C9R3ZZ 0C9R40 0C9R4ZZ 0C9R70 0C9R7ZZ 0C9R80 0C9R8ZZ 0C9S00 0C9S0ZZ 0C9S30 
 0C9S3ZZ 0C9S40 0C9S4ZZ 0C9T00 0C9T0ZZ 0C9T30 0C9T3ZZ 0C9T40 0C9T4ZZ 0C9T70 0C9T7ZZ 0C9T80 0C9T8ZZ 0C9V00 
 0C9V0ZZ 0C9V30 0C9V3ZZ 0C9V40 0C9V4ZZ 0C9V70 0C9V7ZZ 0C9V80 0C9V8ZZ 0CB20ZZ 0CB23ZZ 0CB30ZZ 0CB33ZZ 0CB3XZZ 
 0CB40ZZ 0CB70ZZ 0CB73ZZ 0CBM0ZZ 0CBM3ZZ 0CBM4ZZ 0CBM7ZZ 0CBM8ZZ 0CBR0ZZ 0CBR3ZZ 0CBR4ZZ 0CBR7ZZ 0CBR8ZZ 0CBS0ZZ 
 0CBS3ZZ 0CBS4ZZ 0CBS7ZZ 0CBS8ZZ 0CBT0ZZ 0CBT3ZZ 0CBT4ZZ 0CBT7ZZ 0CBT8ZZ 0CBV0ZZ 0CBV3ZZ 0CBV4ZZ 0CBV7ZZ 0CBV8ZZ 
 0CC20 0CC23 0CC30 0CC33 0CC40 0CC70 0CC73 0CCM0 0CCM3 0CCM4 0CCR 0CCS0 0CCS3 0CCS4 0CCT 0CCV 0CDT 0CDV 0CM3 
 0CM7 0CMN 0CN2 0CN3 0CN40 0CNM 0CNR 0CNS 0CNT 0CNV 0CPS0 0CPS3 0CPS7 0CPS8 0CQ20 0CQ23 0CQ3 0CQ40 0CQ70 0CQ73 
 0CQM 0CQR 0CQS 0CQT 0CQV 0CR007 0CR107 0CR2 0CR3 0CR40 0CR4X 0CR7 0CRM 0CRN 0CRR 0CRS 0CRT 0CRV 0CS2 0CS3 0CS7 
 0CSR 0CSS 0CST 0CSV 0CT2 0CT3 0CT7 0CTM 0CTN 0CTR 0CTS 0CTT 0CTV 0CU2 0CU3 0CU40 0CU4X 0CU7 0CUM 0CUN 0CUR 0CUS 
 0CUT 0CUV 0CWS0 0CWS3 0CWS7 0CWS8 0CWY00 0CWY01 0CWY0D 0CWY0J 0CWY0K 0CWY0Y 0CWY3 0CWY7 0CWY8 0CX3 0CX4 0CX7 
 0J9100 0J910ZZ 0JB40ZZ 0K84 0NBC0ZZ 0NBD0ZZ 0NBF0ZZ 0NBG0ZZ 0NBK0ZZ 0NBL0ZZ 0NBT0ZZ 0NBV0ZZ 0NBX0ZZ 0NBX3ZZ 
 0NBX4ZZ 0NNC0 0NND0 0NNF0 0NNG0 0NNK0 0NNL0 0NNX 0NQC0 0NQD0 0NQF0 0NQG0 0NQK0 0NQL0 0NQX 0NRC0 0NRD0 0NRF0 
 0NRG0 0NRK 0NRL 0NRT 0NRV 0NRX 0NSC0 0NSD 0NSF0 0NSG0 0NSK0 0NSL0 0NSX 0NTC 0NTD 0NTF 0NTG 0NTK 0NTL 0NTT 0NTV 
 0NTX 0NUC0 0NUD0 0NUF0 0NUG0 0NUK0 0NUL0 0NUT 0NUV 0NUX 0RGC 0RGD 0RNC0 0RNC3 0RNC4 0RND0 0RND3 0RND4 0RPC04 
 0RPC34 0RPC44 0RPD04 0RPD34 0RPD44 0RSC0 0RSC3 0RSC4 0RSD0 0RSD3 0RSD4 0RTC 0RTD 0W9200 0W920ZZ 0W9300 0W930ZZ 
 0W9330 0W933ZZ 0W9340 0W934ZZ 0W9400 0W940ZZ 0W9500 0W950ZZ 0WC30 0WC33 0WC34 0WF30 0WF33 0WF34 0WH303 0WH30Y '

// Major diagnostic category 4, from appendix B of the CMS MS-DRG Definitions Manual, versions 40.1, 41 and 42
define "Respiratory Principal Diagnoses":
  ' A0222 A065 A15 A202 A212 A221 A310 A37 A420 A430 A481 A5272 B012 B052 B250 B330 B371 B380 B381 B382 B390 B391 
 B392 B440 B4481 B583 B59 B664 B671 B909 C33 C34 C381 C382 C383 C384 C388 C399 C450 C465 C761 C780 C781 C782 
 C783 C7A090 D021 D022 D023 D024 D142 D143 D144 D152 D157 D159 D167 D174 D190 D381 D382 D383 D384 D385 D386 
 D3A090 D491 D86 E662 E840 G4732 I26 I2782 J041 J09X1 J09X2 J100 J101 J110 J12 J13 J14 J15 J160 J168 J17 J18 J2 
 J398 J4 J6 J7 J8 J90 J91 J92 J93 J94 J950 J951 J952 J953 J954 J955 J9581 J9582 J9584 J95851 J95859 J9587 J9588 
 J9589 J96 J98 J99 K7681 M051 M3481 M940 M96A4 M9918 N80B1 N80B2 N80B3 P27 Q33 Q34 Q790 Q791 R042 R048 R049 R05 
 R060 R061 R062 R063 R064 R066 R068 R069 R071 R0781 R090 R091 R092 R093 R683 R761 R91 R942 S11021A S11022A 
 S11023A S11024A S11025A S11029A S2231XA S2231XB S2232XA S2232XB S2239XA S2239XB S2241XA S2241XB S2242XA S2242XB 
 S2243XA S2243XB S2249XA S2249XB S225XXA S225XXB S2341XA S23420A S23421A S23428A S23429A S2600XS S2601XS S26020S 
 S26021S S26022S S2609XS S2610XS S2611XS S2612XS S2619XS S2690XS S2691XS S2692XS S2699XS S270XXA S270XXS S271XXA 
 S271XXS S272XXA S272XXS S27301A S27301S S27302A S27302S S27309A S27309S S27311A S27311S S27312A S27312S S27319A 
 S27319S S27321A S27321S S27322A S27322S S27329A S27329S S27331A S27331S S27332A S27332S S27339A S27339S S27391A 
 S27391S S27392A S27392S S27399A S27399S S27401A S27401S S27402A S27402S S27409A S27409S S27411A S27411S S27412A 
 S27412S S27419A S27419S S27421A S27421S S27422A S27422S S27429A S27429S S27431A S27431S S27432A S27432S S27439A 
 S27439S S27491A S27491S S27492A S27492S S27499A S27499S S2750XA S2750XS S2751XA S2751XS S2752XA S2752XS S2753XA 
 S2753XS S2759XA S2759XS S2760XA S2760XS S2763XA S2763XS S2769XA S2769XS S27802A S27802S S27803A S27803S S27808A 
 S27808S S27809A S27809S S27812S S27813S S27818S S27819S S27892A S27892S S27893A S27893S S27898A S27898S S27899A 
 S27899S S279XXS S43201A S43202A S43203A S43204A S43205A S43206A S43211A S43212A S43213A S43214A S43215A S43216A 
 S43221A S43222A S43223A S43224A S43225A S43226A T17400A T17408A T17410A T17418A T17420A T17428A T17490A T17498A 
 T17500A T17508A T17510A T17518A T17520A T17528A T17590A T17598A T17800A T17808A T17810A T17818A T17820A T17828A 
 T17890A T17898A T17900A T17908A T17910A T17918A T17920A T17928A T17990A T17998A T270XXA T271XXA T272XXA T273XXA 
 T274XXA T275XXA T276XXA T277XXA T790XXA T791XXA T797XXA T800XXA T8681 U07 Z430 Z902 Z942 '

// DEEPVIB
// codes: icd-10-cm
define "Proximal Deep Vein Thrombosis":
  {
    'I8010', 'I8011', 'I8012', 'I8013', 'I80201', 'I80202', 'I80203', 'I80209', 'I80211', 'I80212', 'I80213',
    'I80219', 'I80221', 'I80222', 'I80223', 'I80229', 'I80291', 'I80292', 'I80293', 'I80299', 'I82401', 'I82402',
    'I82403', 'I82409', 'I82411', 'I82412', 'I82413', 'I82419', 'I82421', 'I82422', 'I82423', 'I82429', 'I82431',
    'I82432', 'I82433', 'I82439', 'I824Y1', 'I824Y2', 'I824Y3', 'I824Y9'
  }

// PULMOID
// codes: icd-10-cm
define "Pulmonary Embolism":
  {
    'I2602', 'I2609', 'I2692', 'I2694', 'I2699'
  }

// HITD
// codes: icd-10-cm
define "Heparin-Induced Thrombocytopenia":
  {
    'D75822', 'D75828', 'D7584'
  }

// VENACIP
// codes: icd-10-pcs
define "Vena Cava Interruption":
  {
    '06H00DZ', '06H03DZ', '06H04DZ', '06L00CZ', '06L00DZ', '06L00ZZ', '06L03CZ', '06L03DZ', '06L03ZZ', '06L04CZ',
    '06L04DZ', '06L04ZZ', '06V00CZ', '06V00DZ', '06V00ZZ', '06V03CZ', '06V03DZ', '06V03ZZ', '06V04CZ', '06V04DZ',
    '06V04ZZ'
  }

// THROMP
// codes: icd-10-pcs
define "Lung Or Dialysis Access Clot Removal":
  {
    '02C60ZZ', '02C63ZZ', '02C64ZZ', '02CK0ZZ', '02CK3ZZ', '02CK4ZZ', '02CP0ZZ', '02CP3ZZ', '02CP4ZZ', '02CQ0ZZ',
    '02CQ3ZZ', '02CQ4ZZ', '02CR0ZZ', '02CR3ZZ', '02CR4ZZ', '02CV0ZZ', '02CV3ZZ', '02CV4ZZ', '02FP3Z0', '02FQ3Z0',
    '02FR3Z0', '03C50ZZ', '03C53ZZ', '03C54ZZ', '03C60ZZ', '03C63ZZ', '03C64ZZ', '03C70ZZ', '03C73ZZ', '03C74ZZ',
    '03C80ZZ', '03C83ZZ', '03C84ZZ', '03C90ZZ', '03C93ZZ', '03C94ZZ', '03CA0ZZ', '03CA3ZZ', '03CA4ZZ', '03CB0ZZ',
    '03CB3ZZ', '03CB4ZZ', '03CC0ZZ', '03CC3ZZ', '03CC4ZZ', '03WY07Z', '03WY0JZ', '03WY0KZ', '03WY37Z', '03WY3JZ',
    '03WY3KZ', '03WY47Z', '03WY4JZ', '03WY4KZ', '05C70ZZ', '05C73ZZ', '05C74ZZ', '05C80ZZ', '05C83ZZ', '05C84ZZ',
    '05C90ZZ', '05C93ZZ', '05C94ZZ', '05CA0ZZ', '05CA3ZZ', '05CA4ZZ', '05CB0ZZ', '05CB3ZZ', '05CB4ZZ', '05CC0ZZ',
    '05CC3ZZ', '05CC4ZZ', '05CD0ZZ', '05CD3ZZ', '05CD4ZZ', '05CF0ZZ', '05CF3ZZ', '05CF4ZZ', '05CY0ZZ', '05CY3ZZ',
    '05CY4ZZ', '05WY07Z', '05WY0JZ', '05WY0KZ', '05WY37Z', '05WY3JZ', '05WY3KZ', '05WY47Z', '05WY4JZ', '05WY4KZ',
    '06C00ZZ', '06C03ZZ', '06C04ZZ', '06CC0ZZ', '06CC3ZZ', '06CC4ZZ', '06CD0ZZ', '06CD3ZZ', '06CD4ZZ', '06CF0ZZ',
    '06CF3ZZ', '06CF4ZZ', '06CG0ZZ', '06CG3ZZ', '06CG4ZZ', '06CM0ZZ', '06CM3ZZ', '06CM4ZZ', '06CN0ZZ', '06CN3ZZ',
    '06CN4ZZ', '06CY0ZZ', '06CY3ZZ', '06CY4ZZ', '06WY07Z', '06WY0JZ', '06WY0KZ', '06WY37Z', '06WY3JZ', '06WY3KZ',
    '06WY47Z', '06WY4JZ', '06WY4KZ', '3E03017', '3E03317', '3E04017', '3E04317', '3E06017', '3E06317', 'X2CQ3T7',
    'X2CR3T7', 'X2CU3T7', 'X2CV3T7', 'X2CY3T7'
  }

// NEURTRAD
// codes: icd-10-cm
define "Acute Brain Or Spinal Injury":
  {
    'G9731', 'G9732', 'I6000', 'I6001', 'I6002', 'I6010', 'I6011', 'I6012', 'I602', 'I6020', 'I6021', 'I6022',
    'I6030', 'I6031', 'I6032', 'I604', 'I6050', 'I6051', 'I6052', 'I606', 'I607', 'I608', 'I609', 'I610', 'I611',
    'I612', 'I613', 'I614', 'I615', 'I616', 'I618', 'I619', 'I6200', 'I6201', 'I6202', 'I6203', 'I621', 'I629',
    'S061X0A', 'S061X1A', 'S061X2A', 'S061X3A', 'S061X4A', 'S061X5A', 'S061X6A', 'S061X7A', 'S061X8A', 'S061X9A',
    'S061XAA', 'S062X0A', 'S062X1A', 'S062X2A', 'S062X3A', 'S062X4A', 'S062X5A', 'S062X6A', 'S062X7A', 'S062X8A',
    'S062X9A', 'S062XAA', 'S06300A', 'S06301A', 'S06302A', 'S06303A', 'S06304A', 'S06305A', 'S06306A', 'S06307A',
    'S06308A', 'S06309A', 'S0630AA', 'S06310A', 'S06311A', 'S06312A', 'S06313A', 'S06314A', 'S06315A', 'S06316A',
    'S06317A', 'S06318A', 'S06319A', 'S0631AA', 'S06320A', 'S06321A', 'S06322A', 'S06323A', 'S06324A', 'S06325A',
    'S06326A', 'S06327A', 'S06328A', 'S06329A', 'S0632AA', 'S06330A', 'S06331A', 'S06332A', 'S06333A', 'S06334A',
    'S06335A', 'S06336A', 'S06337A', 'S06338A', 'S06339A', 'S0633AA', 'S06340A', 'S06341A', 'S06342A', 'S06343A',
    'S06344A', 'S06345A', 'S06346A', 'S06347A', 'S06348A', 'S06349A', 'S0634AA', 'S06350A', 'S06351A', 'S06352A',
    'S06353A', 'S06354A', 'S06355A', 'S06356A', 'S06357A', 'S06358A', 'S06359A', 'S0635AA', 'S06360A', 'S06361A',
    'S06362A', 'S06363A', 'S06364A', 'S06365A', 'S06366A', 'S06367A', 'S06368A', 'S06369A', 'S0636AA', 'S06370A',
    'S06371A', 'S06372A', 'S06373A', 'S06374A', 'S06375A', 'S06376A', 'S06377A', 'S06378A', 'S06379A', 'S0637AA',
    'S06380A', 'S06381A', 'S06382A', 'S06383A', 'S06384A', 'S06385A', 'S06386A', 'S06387A', 'S06388A', 'S06389A',
    'S0638AA', 'S064X0A', 'S064X1A', 'S064X2A', 'S064X3A', 'S064X4A', 'S064X5A', 'S064X6A', 'S064X7A', 'S064X8A',
    'S064X9A', 'S064XAA', 'S065X0A', 'S065X1A', 'S065X2A', 'S065X3A', 'S065X4A', 'S065X5A', 'S065X6A', 'S065X7A',
    'S065X8A', 'S065X9A', 'S065XAA', 'S066X0A', 'S066X1A', 'S066X2A', 'S066X3A', 'S066X4A', 'S066X5A', 'S066X6A',
    'S066X7A', 'S066X8A', 'S066X9A', 'S066XAA', 'S06810A', 'S06811A', 'S06812A', 'S06813A', 'S06814A', 'S06815A',
    'S06816A', 'S06817A', 'S06818A', 'S06819A', 'S0681AA', 'S06820A', 'S06821A', 'S06822A', 'S06823A', 'S06824A',
    'S06825A', 'S06826A', 'S06827A', 'S06828A', 'S06829A', 'S0682AA', 'S06890A', 'S06891A', 'S06892A', 'S06893A',
    'S06894A', 'S06895A', 'S06896A', 'S06897A', 'S06898A', 'S06899A', 'S0689AA', 'S068A0A', 'S068A1A', 'S068A2A',
    'S068A3A', 'S068A4A', 'S068A5A', 'S068A6A', 'S068A7A', 'S068A8A', 'S068A9A', 'S068AAA', 'S069XAA', 'S06A0XA',
    'S06A1XA', 'S140XXA', 'S14101A', 'S14102A', 'S14103A', 'S14104A', 'S14105A', 'S14106A', 'S14107A', 'S14108A',
    'S14109A', 'S14111A', 'S14112A', 'S14113A', 'S14114A', 'S14115A', 'S14116A', 'S14117A', 'S14118A', 'S14119A',
    'S14121A', 'S14122A', 'S14123A', 'S14124A', 'S14125A', 'S14126A', 'S14127A', 'S14128A', 'S14129A', 'S14131A',
    'S14132A', 'S14133A', 'S14134A', 'S14135A', 'S14136A', 'S14137A', 'S14138A', 'S14139A', 'S14141A', 'S14142A',
    'S14143A', 'S14144A', 'S14145A', 'S14146A', 'S14147A', 'S14148A', 'S14149A', 'S14151A', 'S14152A', 'S14153A',
    'S14154A', 'S14155A', 'S14156A', 'S14157A', 'S14158A', 'S14159A', 'S240XXA', 'S24101A', 'S24102A', 'S24103A',
    'S24104A', 'S24111A', 'S24112A', 'S24113A', 'S24114A', 'S24119A', 'S24131A', 'S24132A', 'S24133A', 'S24134A',
    'S24139A', 'S24141A', 'S24142A', 'S24143A', 'S24144A', 'S24149A', 'S24151A', 'S24152A', 'S24153A', 'S24154A',
    'S24159A', 'S3401XA', 'S3402XA', 'S34101A', 'S34102A', 'S34103A', 'S34104A', 'S34105A', 'S34109A', 'S34111A',
    'S34112A', 'S34113A', 'S34114A', 'S34115A', 'S34119A', 'S34121A', 'S34122A', 'S34123A', 'S34124A', 'S34125A',
    'S34129A', 'S34131A', 'S34132A', 'S34139A', 'S343XXA'
  }

// ECMOP
// codes: icd-10-pcs
define "Extracorporeal Membrane Oxygenation":
  {
    '5A15223', '5A1522F', '5A1522G', '5A1522H', '5A15A2F', '5A15A2G', '5A15A2H'
  }

// SEPTI2D
// codes: icd-10-cm
define "Sepsis":
  {
    'A021', 'A227', 'A267', 'A327', 'A400', 'A401', 'A403', 'A408', 'A409', 'A4101', 'A4102', 'A411', 'A412',
    'A413', 'A414', 'A4150', 'A4151', 'A4152', 'A4153', 'A4154', 'A4159', 'A4181', 'A4189', 'A419', 'A427',
    'A5486', 'B377', 'R6520', 'R6521', 'T8112XA', 'T8144XA'
  }

// Appendix D, INFECID
define "Infections":
  ' A00 A01 A02 A03 A04 A05 A20 A21 A22 A23 A24 A25 A26 A28 A32 A33 A34 A35 A36 A37 A38 A39 A40 A41 A42 A43 A46 A48 
 A490 A491 A492 A498 A499 A54 B376 B377 B95 B961 B962 B963 B964 B965 B966 B967 B968 D733 E0852 E0952 E1052 E1152 
 E1352 E321 G00 G01 G039 G042 G06 G07 H000 H0100 H0101 H0400 H0401 H0430 H0432 H0433 H0501 H0502 H0503 H0504 
 H1002 H1022 H103 H1050 H1052 H109 H1631 H440 H600 H601 H602 H603 H624 H66 H67 H6800 H6801 H700 H7020 H7021 
 H7300 I301 I308 I309 I32 I33 I39 I400 I7026 I7036 I7046 I7056 I7066 I7076 I7301 I96 J01 J02 J03 J051 J13 J14 
 J150 J151 J152 J153 J154 J155 J156 J158 J159 J17 J180 J181 J188 J189 J200 J201 J202 J340 J36 J390 J391 J40 J440 
 J470 J471 J85 J86 J9502 K040 K046 K047 K050 K052 K113 K122 K35 K36 K37 K50014 K50114 K50814 K50914 K51014 
 K51214 K51314 K51414 K51514 K51814 K51914 K570 K5712 K5713 K572 K5732 K5733 K574 K5752 K5753 K578 K5792 K5793 
 K61 K630 K65 K67 K681 K750 K800 K8012 K8013 K803 K8042 K8043 K8046 K8047 K8062 K8063 K8066 K8067 K810 K812 K819 
 K822 K8309 K830= K832 K8502 K850= K8512 K851= K8522 K8532 K8582 K858= K8592 K859= K9081 K9402 K9412 K9422 K9432 
 K9501 K9581 L00 L01 L020 L021 L02211 L02212 L02213 L02214 L02215 L02216 L02219 L02221 L02222 L02223 L02224 
 L02225 L02226 L02229 L0223 L023 L024 L025 L026 L028 L029 L030 L031 L032 L03311 L03312 L03313 L03314 L03315 
 L03316 L03317 L03319 L03321 L03322 L03323 L03324 L03325 L03326 L03327 L03329 L038 L039 L04 L050 L08 L89003 
 L89004 L89009 L89013 L89014 L89019 L89023 L89024 L89029 L89103 L89104 L89109 L89113 L89114 L89119 L89123 L89124 
 L89129 L89133 L89134 L89139 L89143 L89144 L89149 L89153 L89154 L89159 L89203 L89204 L89209 L89213 L89214 L89219 
 L89223 L89224 L89229 L89303 L89304 L89309 L89313 L89314 L89319 L89323 L89324 L89329 L8940 L8943 L8944 L89503 
 L89504 L89509 L89513 L89514 L89519 L89523 L89524 L89529 L89603 L89604 L89609 L89613 L89614 L89619 L89623 L89624 
 L89629 L89813 L89814 L89819 L89893 L89894 L89899 L8990 L8993 L8994 M00 M01X0 M01X19 M01X29 M01X39 M01X49 M01X59 
 M01X69 M01X79 M01X8 M01X9 M462 M463 M600 M650 M651 M710 M711 M726 M86 N10 N11 N12 N136 N151 N159 N16 N2884 
 N2885 N2886 N300 N308 N309 N340 N390 N41 N431 N45 N476 N481 N482 N49 N610 N611 N61= N70 N710 N719 N72 N730 N731 
 N732 N733 N735 N739 N751 N760 N761 N762 N763 N764 N980 N99511 N99521 N99531 O030 O0337 O0338 O035 O0387 O0388 
 O045 O0487 O0488 O070 O0737 O0738 O080 O0882 O0883 O23 O411 O753 O85 O8600 O8601 O8602 O8603 O8604 O8609 O861 
 O862 O868 O883 O910 O911 O9123 O982 O988 O989 O9983 P36 P38 P390 P392 P393 P394 P398 P399 P77 R6510 R652 R7881 
 T80211A T80212A T80218A T80219A T8022XA T8029XA T8112XA T8140XA T8141XA T8142XA T8143XA T8144XA T8149XA T814X 
 T826XXA T827XXA T83510A T83511A T83512A T83518A T8351X T83590A T83591A T83592A T83593A T83598A T8359X T8361XA 
 T8362XA T8369XA T836X T8450XA T8451XA T8452XA T8453XA T8454XA T8459XA T8460XA T84610A T84611A T84612A T84613A 
 T84614A T84615A T84619A T84620A T84621A T84622A T84623A T84624A T84625A T84629A T8463XA T8469XA T847XXA T8571XA 
 T8572XA T85730A T85731A T85732A T85733A T85734A T85735A T85738A T8579XA T8603 T8613 T8623 T8633 T8643 T86812 
 T86822 T86832 T86842 T86852 T86892 T8693 T874 '

// RECLOIP
// codes: icd-10-pcs
define "Abdominal Wall Repair":
  {
    '0JB80ZX', '0JB80ZZ', '0JB83ZX', '0JB83ZZ', '0JBC0ZX', '0JBC0ZZ', '0JBC3ZX', '0JBC3ZZ', '0JJT0ZZ', '0JJT3ZZ',
    '0JQ80ZZ', '0JQ83ZZ', '0JQC0ZZ', '0JQC3ZZ', '0JR807Z', '0JR80JZ', '0JR80KZ', '0JR837Z', '0JR83JZ', '0JR83KZ',
    '0JRC07Z', '0JRC0JZ', '0JRC0KZ', '0JRC37Z', '0JRC3JZ', '0JRC3KZ', '0JU807Z', '0JU80JZ', '0JU80KZ', '0JU837Z',
    '0JU83JZ', '0JU83KZ', '0JUC07Z', '0JUC0JZ', '0JUC0KZ', '0JUC37Z', '0JUC3JZ', '0JUC3KZ', '0KBK0ZX', '0KBK0ZZ',
    '0KBK3ZX', '0KBK3ZZ', '0KBK4ZX', '0KBK4ZZ', '0KBL0ZX', '0KBL0ZZ', '0KBL3ZX', '0KBL3ZZ', '0KBL4ZX', '0KBL4ZZ',
    '0KQK0ZZ', '0KQK3ZZ', '0KQK4ZZ', '0KQL0ZZ', '0KQL3ZZ', '0KQL4ZZ', '0KRK07Z', '0KRK0JZ', '0KRK0KZ', '0KRK47Z',
    '0KRK4JZ', '0KRK4KZ', '0KRL07Z', '0KRL0JZ', '0KRL0KZ', '0KRL47Z', '0KRL4JZ', '0KRL4KZ', '0KUK07Z', '0KUK0JZ',
    '0KUK0KZ', '0KUK47Z', '0KUK4JZ', '0KUK4KZ', '0KUL07Z', '0KUL0JZ', '0KUL0KZ', '0KUL47Z', '0KUL4JZ', '0KUL4KZ',
    '0WBF0ZZ', '0WBF3ZX', '0WBF3ZZ', '0WBF4ZX', '0WBF4ZZ', '0WBFXZ2', '0WBFXZX', '0WBFXZZ', '0WJF0ZZ', '0WJF3ZZ',
    '0WJF4ZZ', '0WPF07Z', '0WPF0JZ', '0WPF0KZ', '0WPF37Z', '0WPF3JZ', '0WPF3KZ', '0WPF47Z', '0WPF4JZ', '0WPF4KZ',
    '0WPFX7Z', '0WPFXJZ', '0WPFXKZ', '0WQF0ZZ', '0WQF3ZZ', '0WQF4ZZ', '0WQFXZ2', '0WQFXZZ', '0WUF07Z', '0WUF0JZ',
    '0WUF0KZ', '0WUF47Z', '0WUF4JZ', '0WUF4KZ', '0WWF07Z', '0WWF0JZ', '0WWF0KZ', '0WWF37Z', '0WWF3JZ', '0WWF3KZ',
    '0WWF47Z', '0WWF4JZ', '0WWF4KZ', '0WWFX7Z', '0WWFXJZ', '0WWFXKZ'
  }

// ABWALLCD
// codes: icd-10-cm
define "Internal Surgical Wound Disruption":
  {
    'T81321A', 'T81329A', 'T8132XA'
  }

// ABDOMIPOPEN
define "Open Abdominal Surgery":
  ' 008Q0 01590 015A0 015B0 015C0 015M0 015N0 015P0 015Q0 015R0 01890 018A0 018B0 018C0 018M0 018N0 018P0 018Q0 
 018R0 01990 019A0 019B0 019C0 019M0 019N0 019P0 019Q0 019R0 01B90 01BA0 01BB0 01BC0 01BM0 01BN0 01BP0 01BQ0 
 01BR0 01C90 01CA0 01CB0 01CC0 01CM0 01CN0 01CP0 01CQ0 01CR0 01D90 01DA0 01DB0 01DC0 01DM0 01DN0 01DP0 01DQ0 
 01DR0 01N90 01NA0 01NB0 01NC0 01NM0 01NN0 01NP0 01NQ0 01NR0 01Q90 01QA0 01QB0 01QC0 01QM0 01QN0 01QP0 01QQ0 
 01QR0 01RB0 01RC0 01RR0 01S90 01SA0 01SB0 01SC0 01SQ0 01SR0 01UB0 01UC0 01UR0 01XB0 01XC0 04100 04130 04140 
 041C0 041D0 041E0 041F0 041H0 041J0 04500 04510 04520 04530 04540 04550 04560 04570 04580 04590 045A0 045B0 
 045C0 045D0 045E0 045F0 045H0 045J0 04700 04710 04720 04730 04740 04750 04760 04770 04780 04790 047A0 047B0 
 047C0 047D0 047E0 047F0 047H0 047J0 04900 04910 04920 04930 04940 04950 04960 04970 04980 04990 049A0 049B0 
 049C0 049D0 049E0 049F0 049H0 049J0 04B00 04B10 04B20 04B30 04B40 04B50 04B60 04B70 04B80 04B90 04BA0 04BB0 
 04BC0 04BD0 04BE0 04BF0 04BH0 04BJ0 04C00 04C10 04C20 04C30 04C40 04C50 04C60 04C70 04C80 04C90 04CA0 04CB0 
 04CC0 04CD0 04CE0 04CF0 04CH0 04CJ0 04H00 04H10 04H20 04H30 04H40 04H50 04H60 04H70 04H80 04H90 04HA0 04HB0 
 04HC0 04HD0 04HE0 04HF0 04HH0 04HJ0 04L00 04L10 04L20 04L30 04L40 04L50 04L60 04L70 04L80 04L90 04LA0 04LB0 
 04LC0 04LD0 04LE0 04LF0 04LH0 04LJ0 04N00 04N10 04N20 04N30 04N40 04N50 04N60 04N70 04N80 04N90 04NA0 04NB0 
 04NC0 04ND0 04NE0 04NF0 04NH0 04NJ0 04Q00 04Q10 04Q20 04Q30 04Q40 04Q50 04Q60 04Q70 04Q80 04Q90 04QA0 04QB0 
 04QC0 04QD0 04QE0 04QF0 04QH0 04QJ0 04R00 04R10 04R20 04R30 04R40 04R50 04R60 04R70 04R80 04R90 04RA0 04RB0 
 04RC0 04RD0 04RE0 04RF0 04RH0 04RJ0 04S00 04S10 04S20 04S30 04S40 04S50 04S60 04S70 04S80 04S90 04SA0 04SB0 
 04SC0 04SD0 04SE0 04SF0 04SH0 04SJ0 04U00 04U10 04U20 04U30 04U40 04U50 04U60 04U70 04U80 04U90 04UA0 04UB0 
 04UC0 04UD0 04UE0 04UF0 04UH0 04UJ0 04V00 04V10 04V20 04V30 04V40 04V50 04V60 04V70 04V80 04V90 04VA0 04VB0 
 04VC0 04VD0 04VE0 04VF0 04VH0 04VJ0 06100 06110 06120 06130 06140 06150 06160 06170 06180 06190 061B0 061C0 
 061D0 061F0 061G0 061H0 061J0 06500 06510 06520 06530 06540 06550 06560 06570 06580 06590 065B0 065C0 065D0 
 065F0 065G0 065H0 065J0 06700 06710 06720 06730 06740 06750 06760 06770 06780 06790 067B0 067C0 067D0 067F0 
 067G0 067H0 067J0 06900 06910 06920 06930 06940 06950 06960 06970 06980 06990 069B0 069C0 069D0 069F0 069G0 
 069H0 069J0 06B00 06B10 06B20 06B30 06B40 06B50 06B60 06B70 06B80 06B90 06BB0 06BC0 06BD0 06BF0 06BG0 06BH0 
 06BJ0 06C00 06C10 06C20 06C30 06C40 06C50 06C60 06C70 06C80 06C90 06CB0 06CC0 06CD0 06CF0 06CG0 06CH0 06CJ0 
 06H00 06H10 06H20 06H30 06H40 06H50 06H60 06H70 06H80 06H90 06HB0 06HC0 06HD0 06HF0 06HG0 06HH0 06HJ0 06L00 
 06L10 06L20 06L30 06L40 06L50 06L60 06L70 06L80 06L90 06LB0 06LC0 06LD0 06LF0 06LG0 06LH0 06LJ0 06N00 06N10 
 06N20 06N30 06N40 06N50 06N60 06N70 06N80 06N90 06NB0 06NC0 06ND0 06NF0 06NG0 06NH0 06NJ0 06Q00 06Q10 06Q20 
 06Q30 06Q40 06Q50 06Q60 06Q70 06Q80 06Q90 06QB0 06QC0 06QD0 06QF0 06QG0 06QH0 06QJ0 06R00 06R10 06R20 06R30 
 06R40 06R50 06R60 06R70 06R80 06R90 06RB0 06RC0 06RD0 06RF0 06RG0 06RH0 06RJ0 06S00 06S10 06S20 06S30 06S40 
 06S50 06S60 06S70 06S80 06S90 06SB0 06SC0 06SD0 06SF0 06SG0 06SH0 06SJ0 06U00 06U10 06U20 06U30 06U40 06U50 
 06U60 06U70 06U80 06U90 06UB0 06UC0 06UD0 06UF0 06UG0 06UH0 06UJ0 06V00 06V10 06V20 06V30 06V40 06V50 06V60 
 06V70 06V80 06V90 06VB0 06VC0 06VD0 06VF0 06VG0 06VH0 06VJ0 071B0 071C0 071D0 075B0 075C0 075D0 075P0 079B0 
 079C0 079D0 079P0 07BB0 07BC0 07BD0 07BP0 07CB0 07CC0 07CD0 07CP0 07HP0 07JP0 07LB0 07LC0 07LD0 07NB0 07NC0 
 07ND0 07NP0 07PP0 07QB0 07QC0 07QD0 07QP0 07SP 07TB0 07TC0 07TD0 07TP0 07TP4ZG 07UB0 07UC0 07UD0 07VB0 07VC0 
 07VD0 07WP0 07YP 0B5R0 0B5S0 0B5T0 0B9R0 0B9S0 0B9T0 0BBR0 0BBS0 0BBT0 0BCR0 0BCS0 0BCT0 0BHR0 0BHS0 0BHT0 
 0BJT0 0BMR 0BMS 0BMT 0BNR0 0BNS0 0BNT0 0BPT0 0BQR0 0BQS0 0BQT0 0BRT0 0BSR 0BSS 0BST 0BTR0 0BTS0 0BTT0 0BUR0 
 0BUS0 0BUT0 0BWT0 0D11076 0D11079 0D1107A 0D1107B 0D110J6 0D110J9 0D110JA 0D110JB 0D110K6 0D110K9 0D110KA 
 0D110KB 0D110Z6 0D110Z9 0D110ZA 0D110ZB 0D12076 0D12079 0D1207A 0D1207B 0D120J6 0D120J9 0D120JA 0D120JB 0D120K6 
 0D120K9 0D120KA 0D120KB 0D120Z6 0D120Z9 0D120ZA 0D120ZB 0D130 0D15076 0D15079 0D1507A 0D1507B 0D150J6 0D150J9 
 0D150JA 0D150JB 0D150K6 0D150K9 0D150KA 0D150KB 0D150Z6 0D150Z9 0D150ZA 0D150ZB 0D160 0D180 0D190 0D1A0 0D1B0 
 0D1E0 0D1H0 0D1K0 0D1L0 0D1M0 0D1N0 0D530 0D540 0D560 0D570 0D580 0D590 0D5A0 0D5B0 0D5C0 0D5E0 0D5F0 0D5G0 
 0D5H0 0D5J0 0D5K0 0D5L0 0D5M0 0D5N0 0D5P0 0D5S0 0D5T0 0D5U0 0D5V0 0D5W0 0D740 0D760 0D770 0D780 0D790 0D7A0 
 0D7B0 0D7C0 0D7E0 0D7F0 0D7G0 0D7H0 0D7K0 0D7L0 0D7M0 0D7N0 0D7P0 0D840 0D870 0D940 0D960 0D970 0D980 0D990 
 0D9A0 0D9B0 0D9C0 0D9E0 0D9F0 0D9G0 0D9H0 0D9J0 0D9K0 0D9L0 0D9M0 0D9N0 0D9P0 0D9S0 0D9T0 0D9U0 0D9V0 0D9W0 
 0DB30 0DB40 0DB50 0DB60 0DB70 0DB80 0DB90 0DBA0 0DBB0 0DBC0 0DBE0 0DBF0 0DBF4ZG 0DBG0 0DBG4ZG 0DBH0 0DBJ0 
 0DBJ4ZG 0DBK0 0DBL0 0DBL4ZG 0DBM0 0DBM4ZG 0DBN0 0DBN4ZG 0DBP0 0DBS0 0DBT0 0DBU0 0DBV0 0DBW0 0DC40 0DC60 0DC70 
 0DC80 0DC90 0DCA0 0DCB0 0DCC0 0DCE0 0DCF0 0DCG0 0DCH0 0DCJ0 0DCK0 0DCL0 0DCM0 0DCN0 0DCP0 0DCS0 0DCT0 0DCU0 
 0DCV0 0DCW0 0DF60 0DF80 0DF90 0DFA0 0DFB0 0DFE0 0DFF0 0DFG0 0DFH0 0DFJ0 0DFK0 0DFL0 0DFM0 0DFN0 0DFP0 0DH00 
 0DH60 0DH80 0DH90 0DHA0 0DHB0 0DHD0 0DHE0 0DHP0 0DJ00 0DJ60 0DJD0 0DJU0 0DJV0 0DJW0 0DL40 0DL60 0DL70 0DL80 
 0DL90 0DLA0 0DLB0 0DLC0 0DLE0 0DLF0 0DLG0 0DLH0 0DLK0 0DLL0 0DLM0 0DLN0 0DLP0 0DM60 0DM80 0DM90 0DMA0 0DMB0 
 0DME0 0DMF0 0DMG0 0DMH0 0DMK0 0DML0 0DMM0 0DMN0 0DMP0 0DN40 0DN60 0DN70 0DN80 0DN90 0DNA0 0DNB0 0DNC0 0DNE0 
 0DNF0 0DNG0 0DNH0 0DNJ0 0DNK0 0DNL0 0DNM0 0DNN0 0DNP0 0DNS0 0DNT0 0DNU0 0DNV0 0DNW0 0DP00 0DP60 0DPD0 0DPP0 
 0DPU0 0DPV0 0DPW0 0DQ40 0DQ60 0DQ70 0DQ80 0DQ90 0DQA0 0DQB0 0DQC0 0DQE0 0DQF0 0DQG0 0DQH0 0DQJ0 0DQK0 0DQL0 
 0DQM0 0DQN0 0DQP0 0DQS0 0DQT0 0DQU0 0DQV0 0DQW0 0DRS0 0DRT0 0DRU0 0DRV0 0DRW0 0DS60 0DS80 0DS90 0DSA0 0DSB0 
 0DSE0 0DSH0 0DSK0 0DSL0 0DSM0 0DSN0 0DSP0 0DT30 0DT40 0DT50 0DT60 0DT70 0DT80 0DT90 0DTA0 0DTB0 0DTC0 0DTE0 
 0DTF0 0DTF4ZG 0DTG0 0DTG4ZG 0DTH0 0DTJ0 0DTJ4ZG 0DTK0 0DTL0 0DTL4ZG 0DTM0 0DTM4ZG 0DTN0 0DTN4ZG 0DTP0 0DTS0 
 0DTT0 0DTU0 0DU40 0DU60 0DU70 0DU80 0DU90 0DUA0 0DUB0 0DUC0 0DUE0 0DUF0 0DUG0 0DUH0 0DUK0 0DUL0 0DUM0 0DUN0 
 0DUP0 0DUS0 0DUT0 0DUU0 0DUV0 0DUW0 0DV40 0DV60 0DV70 0DV80 0DV90 0DVA0 0DVB0 0DVC0 0DVE0 0DVF0 0DVG0 0DVH0 
 0DVK0 0DVL0 0DVM0 0DVN0 0DVP0 0DW00 0DW60 0DW80 0DWD0 0DWE0 0DWU0 0DWV0 0DWW0 0DX60 0DX80Z5 0DX80ZB 0DX80ZC 
 0DX80ZD 0DX80ZF 0DXE0 0DY6 0DY8 0DYE 0F140 0F150 0F160 0F170 0F180 0F190 0F1D0 0F1F0 0F1G0 0F500 0F510 0F520 
 0F540 0F550 0F560 0F570 0F580 0F590 0F5C0 0F5D0 0F5F0 0F5G0 0F750 0F760 0F770 0F780 0F790 0F7C0 0F7D0 0F7F0 
 0F800 0F810 0F820 0F8G0 0F900 0F910 0F920 0F940 0F950 0F960 0F970 0F980 0F990 0F9C0 0F9D0 0F9F0 0F9G0 0FB00 
 0FB04ZG 0FB10 0FB14ZG 0FB20 0FB24ZG 0FB40 0FB50 0FB60 0FB70 0FB80 0FB90 0FBC0 0FBD0 0FBF0 0FBG0 0FBG4ZG 0FC00 
 0FC10 0FC20 0FC40 0FC50 0FC60 0FC70 0FC80 0FC90 0FCC0 0FCD0 0FCF0 0FCG0 0FF40 0FF50 0FF60 0FF70 0FF80 0FF90 
 0FFC0 0FFD0 0FFF0 0FH00 0FH10 0FH20 0FH40 0FHB0 0FHD0 0FHG0 0FJ00 0FJ40 0FJB0 0FJD0 0FJG0 0FL50 0FL60 0FL70 
 0FL80 0FL90 0FLC0 0FLD0 0FLF0 0FM00 0FM10 0FM20 0FM40 0FM50 0FM60 0FM70 0FM80 0FM90 0FMC0 0FMD0 0FMF0 0FMG0 
 0FN00 0FN10 0FN20 0FN40 0FN50 0FN60 0FN70 0FN80 0FN90 0FNC0 0FND0 0FNF0 0FNG0 0FP00 0FP40 0FPB0 0FPD0 0FPG0 
 0FQ00 0FQ10 0FQ20 0FQ40 0FQ50 0FQ60 0FQ70 0FQ80 0FQ90 0FQC0 0FQD0 0FQF0 0FQG0 0FR50 0FR60 0FR70 0FR80 0FR90 
 0FRC0 0FRD0 0FRF0 0FS00 0FS40 0FS50 0FS60 0FS70 0FS80 0FS90 0FSC0 0FSD0 0FSF0 0FSG0 0FT00 0FT04ZG 0FT10 0FT14ZG 
 0FT20 0FT24ZG 0FT40 0FT44ZG 0FT50 0FT60 0FT70 0FT80 0FT90 0FTC0 0FTD0 0FTF0 0FTG0 0FTG4ZG 0FU50 0FU60 0FU70 
 0FU80 0FU90 0FUC0 0FUD0 0FUF0 0FV50 0FV60 0FV70 0FV80 0FV90 0FVC0 0FVD0 0FVF0 0FW00 0FW40 0FWB0 0FWD0 0FWG0 0FY 
 0G520 0G530 0G540 0G920 0G930 0G940 0GB20 0GB30 0GB40 0GC20 0GC30 0GC40 0GM20 0GM30 0GN20 0GN30 0GN40 0GQ20 
 0GQ30 0GQ40 0GS20 0GS30 0GT20 0GT30 0GT40 0SG0070 0SG00A0 0SG00J0 0SG00K0 0SG00Z0 0SG1070 0SG10A0 0SG10J0 
 0SG10K0 0SG10Z0 0SG3070 0SG30A0 0SG30J0 0SG30K0 0SG30Z0 0T130 0T140 0T160 0T170 0T180 0T1B0 0T500 0T510 0T530 
 0T540 0T560 0T570 0T5B0 0T730 0T740 0T760 0T770 0T780 0T7B0 0T820 0T900 0T910 0T930 0T940 0T960 0T970 0T980 
 0T9B0 0TB00 0TB10 0TB30 0TB40 0TB60 0TB70 0TBB0 0TC00 0TC10 0TC30 0TC40 0TC60 0TC70 0TCB0 0TD00 0TD10 0TF30 
 0TF40 0TF60 0TF70 0TFB0 0TH50 0TH90 0THB0 0TJ50 0TJ90 0TJB0 0TL30 0TL40 0TL60 0TL70 0TLB0 0TM00 0TM10 0TM20 
 0TM30 0TM40 0TM60 0TM70 0TM80 0TMB0 0TN00 0TN10 0TN30 0TN40 0TN60 0TN70 0TNB0 0TP50 0TP90 0TPB0 0TQ00 0TQ10 
 0TQ30 0TQ40 0TQ60 0TQ70 0TQB0 0TR30 0TR40 0TR60 0TR70 0TRB0 0TRC0 0TS00 0TS10 0TS20 0TS30 0TS40 0TS60 0TS70 
 0TS80 0TSB0 0TT00ZZ 0TT04ZG 0TT10ZZ 0TT14ZG 0TT20 0TT24ZG 0TT30 0TT40 0TT60 0TT70 0TTB0 0TTD0 0TU30 0TU40 0TU60 
 0TU70 0TUB0 0TV30 0TV40 0TV60 0TV70 0TVB0 0TW50 0TW90 0TWB0 0TY 0U150 0U160 0U500 0U510 0U520 0U540 0U550 0U560 
 0U570 0U590 0U5B0 0U5C0 0U5G0 0U750 0U760 0U770 0U790 0U7C0 0U7G0 0U800 0U810 0U820 0U840 0U900 0U910 0U920 
 0U940 0U950 0U960 0U970 0U990 0U9C0 0U9G0 0UB00 0UB10 0UB20 0UB40 0UB50 0UB60 0UB70 0UB90 0UBC0 0UBG0 0UC00 
 0UC10 0UC20 0UC40 0UC50 0UC60 0UC70 0UC90 0UCB0 0UCC0 0UCG0 0UF50 0UF60 0UF70 0UF90 0UH30 0UH80 0UH90 0UHC0 
 0UHD0 0UHG0 0UHH0 0UJ30 0UJ80 0UJD0 0UJH0 0UL50 0UL60 0UL70 0UM00 0UM10 0UM20 0UM40 0UM50 0UM60 0UM70 0UM90 
 0UMC0 0UMG0 0UN00 0UN10 0UN20 0UN40 0UN50 0UN60 0UN70 0UN90 0UNC0 0UNG0 0UP30 0UP80 0UPD0 0UPH0 0UQ00 0UQ10 
 0UQ20 0UQ40 0UQ50 0UQ60 0UQ70 0UQ90 0UQC0 0UQG0 0US00 0US10 0US20 0US40 0US50 0US60 0US70 0US90 0USC0 0USG0 
 0UT00 0UT10 0UT20 0UT40 0UT50 0UT60 0UT70 0UT90 0UTC0 0UTG0 0UU40 0UU50 0UU60 0UU70 0UUG0 0UVC0 0UW30 0UW80 
 0UWD0 0UWH0 0UY 0V500 0V510 0V520 0V530 0V900 0V910 0V920 0V930 0VB00 0VB10 0VB20 0VB30 0VC00 0VC10 0VC20 0VC30 
 0VH00 0VH40 0VJ40 0VN00 0VN10 0VN20 0VN30 0VP40 0VQ00 0VQ10 0VQ20 0VQ30 0VT00ZZ 0VT10 0VT20 0VT30 0VU10 0VU20 
 0VU30 0VW40 0W0F0 0W1G0 0W1J0 0W3F0 0W3G0 0W3H0 0W3J0 0W3P0 0W3R0 0W9F0 0W9G0 0W9H0 0W9J0 0WBF0 0WBH0 0WCG0 
 0WCJ0 0WCP0 0WCR0 0WFG0 0WFJ0 0WFP0 0WFR0 0WHF0 0WHG0 0WHH0 0WHJ0 0WHP0 0WHR0 0WJF0 0WJG0 0WJH0 0WJJ0 0WJP0 
 0WJR0 0WMF 0WPF0 0WPG0 0WPH0 0WPJ0 0WPP0 0WPR0 0WQF0 0WUF0 0WWF0 0WWG0 0WWH0 0WWJ0 0WWP0 0WWR0 0Y350 0Y360 
 0Y950 0Y960 0YB50 0YB60 0YB70ZZ 0YB80ZZ 0YH50 0YH60 0YJ50 0YJ60 0YJ70 0YJA0 0YM5 0YM6 0YQ50 0YQ60 0YQ70 0YQ80 
 0YQA0 0YQE0 0YU50 0YU60 0YU70 0YU80 0YUA0 0YUE0 XRGB09 XRGB0F XRGC09 XRGC0F XRGD09 XRGD0F '

// ABDOMIPOTHER
define "Abdominal Surgery Not Open":
  ' 008Q4 01594 015A4 015B4 015C4 015M4 015N4 015P4 015Q4 015R4 01894 018A4 018B4 018C4 018M4 018N4 018P4 018Q4 
 018R4 01994 019A4 019B4 019C4 019M4 019N4 019P4 019Q4 019R4 01B94 01BA4 01BB4 01BC4 01BM4 01BN4 01BP4 01BQ4 
 01BR4 01C94 01CA4 01CB4 01CC4 01CM4 01CN4 01CP4 01CQ4 01CR4 01D94 01DA4 01DB4 01DC4 01DM4 01DN4 01DP4 01DQ4 
 01DR4 01N94 01NA4 01NB4 01NC4 01NM4 01NN4 01NP4 01NQ4 01NR4 01Q94 01QA4 01QB4 01QC4 01QM4 01QN4 01QP4 01QQ4 
 01QR4 01RB4 01RC4 01RR4 01S94 01SA4 01SB4 01SC4 01SQ4 01SR4 01UB4 01UC4 01UR4 01XB4 01XC4 04104 04134 04144 
 041C4 041D4 041E4 041F4 041H4 041J4 04504 04514 04524 04534 04544 04554 04564 04574 04584 04594 045A4 045B4 
 045C4 045D4 045E4 045F4 045H4 045J4 04704 04714 04724 04734 04744 04754 04764 04774 04784 04794 047A4 047B4 
 047C4 047D4 047E4 047F4 047H4 047J4 04904 04914 04924 04934 04944 04954 04964 04974 04984 04994 049A4 049B4 
 049C4 049D4 049E4 049F4 049H4 049J4 04B04 04B14 04B24 04B34 04B44 04B54 04B64 04B74 04B84 04B94 04BA4 04BB4 
 04BC4 04BD4 04BE4 04BF4 04BH4 04BJ4 04C04 04C14 04C24 04C34 04C44 04C54 04C64 04C74 04C84 04C94 04CA4 04CB4 
 04CC4 04CD4 04CE4 04CF4 04CH4 04CJ4 04H04 04H14 04H24 04H34 04H44 04H54 04H64 04H74 04H84 04H94 04HA4 04HB4 
 04HC4 04HD4 04HE4 04HF4 04HH4 04HJ4 04L04 04L14 04L24 04L34 04L44 04L54 04L64 04L74 04L84 04L94 04LA4 04LB4 
 04LC4 04LD4 04LE4 04LF4 04LH4 04LJ4 04N04 04N14 04N24 04N34 04N44 04N54 04N64 04N74 04N84 04N94 04NA4 04NB4 
 04NC4 04ND4 04NE4 04NF4 04NH4 04NJ4 04Q04 04Q14 04Q24 04Q34 04Q44 04Q54 04Q64 04Q74 04Q84 04Q94 04QA4 04QB4 
 04QC4 04QD4 04QE4 04QF4 04QH4 04QJ4 04R04 04R14 04R24 04R34 04R44 04R54 04R64 04R74 04R84 04R94 04RA4 04RB4 
 04RC4 04RD4 04RE4 04RF4 04RH4 04RJ4 04S04 04S14 04S24 04S34 04S44 04S54 04S64 04S74 04S84 04S94 04SA4 04SB4 
 04SC4 04SD4 04SE4 04SF4 04SH4 04SJ4 04U04 04U14 04U24 04U34 04U44 04U54 04U64 04U74 04U84 04U94 04UA4 04UB4 
 04UC4 04UD4 04UE4 04UF4 04UH4 04UJ4 04V04 04V14 04V24 04V34 04V44 04V54 04V64 04V74 04V84 04V94 04VA4 04VB4 
 04VC4 04VD4 04VE4 04VF4 04VH4 04VJ4 06104 06114 06124 06134 06144 06154 06164 06174 06184 06194 061B4 061C4 
 061D4 061F4 061G4 061H4 061J4 06504 06514 06524 06534 06544 06554 06564 06574 06584 06594 065B4 065C4 065D4 
 065F4 065G4 065H4 065J4 06704 06714 06724 06734 06744 06754 06764 06774 06784 06794 067B4 067C4 067D4 067F4 
 067G4 067H4 067J4 06904 06914 06924 06934 06944 06954 06964 06974 06984 06994 069B4 069C4 069D4 069F4 069G4 
 069H4 069J4 06B04 06B14 06B24 06B34 06B44 06B54 06B64 06B74 06B84 06B94 06BB4 06BC4 06BD4 06BF4 06BG4 06BH4 
 06BJ4 06C04 06C14 06C24 06C34 06C44 06C54 06C64 06C74 06C84 06C94 06CB4 06CC4 06CD4 06CF4 06CG4 06CH4 06CJ4 
 06H04 06H14 06H24 06H34 06H44 06H54 06H64 06H74 06H84 06H94 06HB4 06HC4 06HD4 06HF4 06HG4 06HH4 06HJ4 06L04 
 06L14 06L24 06L34 06L44 06L54 06L64 06L74 06L84 06L94 06LB4 06LC4 06LD4 06LF4 06LG4 06LH4 06LJ4 06N04 06N14 
 06N24 06N34 06N44 06N54 06N64 06N74 06N84 06N94 06NB4 06NC4 06ND4 06NF4 06NG4 06NH4 06NJ4 06Q04 06Q14 06Q24 
 06Q34 06Q44 06Q54 06Q64 06Q74 06Q84 06Q94 06QB4 06QC4 06QD4 06QF4 06QG4 06QH4 06QJ4 06R04 06R14 06R24 06R34 
 06R44 06R54 06R64 06R74 06R84 06R94 06RB4 06RC4 06RD4 06RF4 06RG4 06RH4 06RJ4 06S04 06S14 06S24 06S34 06S44 
 06S54 06S64 06S74 06S84 06S94 06SB4 06SC4 06SD4 06SF4 06SG4 06SH4 06SJ4 06U04 06U14 06U24 06U34 06U44 06U54 
 06U64 06U74 06U84 06U94 06UB4 06UC4 06UD4 06UF4 06UG4 06UH4 06UJ4 06V04 06V14 06V24 06V34 06V44 06V54 06V64 
 06V74 06V84 06V94 06VB4 06VC4 06VD4 06VF4 06VG4 06VH4 06VJ4 071B4 071C4 071D4 075B4 075C4 075D4 075P4 079B4 
 079C4 079D4 079P4 07BB4 07BC4 07BD4 07BP4 07CB4 07CC4 07CD4 07CP4 07DB4 07DC4 07DD4 07DP4 07HP4 07JP4 07LB4 
 07LC4 07LD4 07NB4 07NC4 07ND4 07NP4 07PP4 07QB4 07QC4 07QD4 07QP4 07TB4 07TC4 07TD4 07TP4ZZ 07UB4 07UC4 07UD4 
 07VB4 07VC4 07VD4 07WP4 0B5R4 0B5S4 0B5T4 0B9R4 0B9S4 0B9T4 0BBR4 0BBS4 0BBT4 0BCR4 0BCS4 0BCT4 0BHR4 0BHS4 
 0BHT4 0BJT4 0BNR4 0BNS4 0BNT4 0BPT4 0BQR4 0BQS4 0BQT4 0BRT4 0BTR4 0BTS4 0BTT4 0BUR4 0BUS4 0BUT4 0BWT4 0D11476 
 0D11479 0D1147A 0D1147B 0D114J6 0D114J9 0D114JA 0D114JB 0D114K6 0D114K9 0D114KA 0D114KB 0D114Z6 0D114Z9 0D114ZA 
 0D114ZB 0D12476 0D12479 0D1247A 0D1247B 0D124J6 0D124J9 0D124JA 0D124JB 0D124K6 0D124K9 0D124KA 0D124KB 0D124Z6 
 0D124Z9 0D124ZA 0D124ZB 0D134 0D15476 0D15479 0D1547A 0D1547B 0D154J6 0D154J9 0D154JA 0D154JB 0D154K6 0D154K9 
 0D154KA 0D154KB 0D154Z6 0D154Z9 0D154ZA 0D154ZB 0D164 0D184 0D194 0D1A4 0D1B4 0D1E4 0D1H4 0D1K4 0D1L4 0D1M4 
 0D1N4 0D534 0D544 0D564 0D574 0D584 0D594 0D5A4 0D5B4 0D5C4 0D5E4 0D5F4 0D5G4 0D5H4 0D5J4 0D5K4 0D5L4 0D5M4 
 0D5N4 0D5P4 0D5S4 0D5T4 0D5U4 0D5V4 0D5W4 0D744 0D764 0D774 0D784 0D794 0D7A4 0D7B4 0D7C4 0D7E4 0D7F4 0D7G4 
 0D7H4 0D7K4 0D7L4 0D7M4 0D7N4 0D7P4 0D844 0D874 0D944 0D964 0D974 0D984 0D994 0D9A4 0D9B4 0D9C4 0D9E4 0D9F4 
 0D9G4 0D9H4 0D9J4 0D9K4 0D9L4 0D9M4 0D9N4 0D9P4 0D9S4 0D9T4 0D9U4 0D9V4 0D9W4 0DB34 0DB44 0DB54 0DB64 0DB74 
 0DB84 0DB94 0DBA4 0DBB4 0DBC4 0DBE4 0DBF4ZX 0DBF4ZZ 0DBG4ZX 0DBG4ZZ 0DBH4 0DBJ4ZX 0DBJ4ZZ 0DBK4 0DBL4ZX 0DBL4ZZ 
 0DBM4ZX 0DBM4ZZ 0DBN4ZX 0DBN4ZZ 0DBP4 0DBS4 0DBT4 0DBU4 0DBV4 0DBW4 0DC44 0DC64 0DC74 0DC84 0DC94 0DCA4 0DCB4 
 0DCC4 0DCE4 0DCF4 0DCG4 0DCH4 0DCJ4 0DCK4 0DCL4 0DCM4 0DCN4 0DCP4 0DCS4 0DCT4 0DCU4 0DCV4 0DCW4 0DD34 0DD44 
 0DD54 0DD64 0DD74 0DD84 0DD94 0DDA4 0DDB4 0DDC4 0DDE4 0DDF4 0DDG4 0DDH4 0DDJ4 0DDK4 0DDL4 0DDM4 0DDN4 0DDP4 
 0DF64 0DF84 0DF94 0DFA4 0DFB4 0DFE4 0DFF4 0DFG4 0DFH4 0DFJ4 0DFK4 0DFL4 0DFM4 0DFN4 0DFP4 0DH04 0DH64 0DH84 
 0DH94 0DHA4 0DHB4 0DHD4 0DHE4 0DHP4 0DJ04 0DJ64 0DJD4 0DJU4 0DJV4 0DJW4 0DL44 0DL64 0DL74 0DL84 0DL94 0DLA4 
 0DLB4 0DLC4 0DLE4 0DLF4 0DLG4 0DLH4 0DLK4 0DLL4 0DLM4 0DLN4 0DLP4 0DM64 0DM84 0DM94 0DMA4 0DMB4 0DME4 0DMF4 
 0DMG4 0DMH4 0DMK4 0DML4 0DMM4 0DMN4 0DMP4 0DN44 0DN64 0DN74 0DN84 0DN94 0DNA4 0DNB4 0DNC4 0DNE4 0DNF4 0DNG4 
 0DNH4 0DNJ4 0DNK4 0DNL4 0DNM4 0DNN4 0DNP4 0DNS4 0DNT4 0DNU4 0DNV4 0DNW4 0DP04 0DP64 0DPD4 0DPP4 0DPU4 0DPV4 
 0DPW4 0DQ44 0DQ64 0DQ74 0DQ84 0DQ94 0DQA4 0DQB4 0DQC4 0DQE4 0DQF4 0DQG4 0DQH4 0DQJ4 0DQK4 0DQL4 0DQM4 0DQN4 
 0DQP4 0DQS4 0DQT4 0DQU4 0DQV4 0DQW4 0DRS4 0DRT4 0DRU4 0DRV4 0DRW4 0DS64 0DS84 0DS94 0DSA4 0DSB4 0DSE4 0DSH4 
 0DSK4 0DSL4 0DSM4 0DSN4 0DSP4 0DT34 0DT44 0DT54 0DT64 0DT74 0DT84 0DT94 0DTA4 0DTB4 0DTC4 0DTE4 0DTF4ZZ 0DTG4ZZ 
 0DTH4 0DTJ4ZZ 0DTK4 0DTL4ZZ 0DTM4ZZ 0DTN4ZZ 0DTP4 0DTS4 0DTT4 0DTU4 0DU44 0DU64 0DU74 0DU84 0DU94 0DUA4 0DUB4 
 0DUC4 0DUE4 0DUF4 0DUG4 0DUH4 0DUK4 0DUL4 0DUM4 0DUN4 0DUP4 0DUS4 0DUT4 0DUU4 0DUV4 0DUW4 0DV44 0DV64 0DV74 
 0DV84 0DV94 0DVA4 0DVB4 0DVC4 0DVE4 0DVF4 0DVG4 0DVH4 0DVK4 0DVL4 0DVM4 0DVN4 0DVP4 0DW04 0DW64 0DW84 0DWD4 
 0DWE4 0DWU4 0DWV4 0DWW4 0DX64 0DX84Z5 0DX84ZB 0DX84ZC 0DX84ZD 0DX84ZF 0DXE4 0F144 0F154 0F164 0F174 0F184 0F194 
 0F1D4 0F1F4 0F1G4 0F504 0F514 0F524 0F544 0F554 0F564 0F574 0F584 0F594 0F5C4 0F5D4 0F5F4 0F5G4 0F754 0F764 
 0F774 0F784 0F794 0F7C4 0F7D4 0F7F4 0F804 0F814 0F824 0F8G4 0F904 0F914 0F924 0F944 0F954 0F964 0F974 0F984 
 0F994 0F9C4 0F9D4 0F9F4 0F9G4 0FB04ZX 0FB04ZZ 0FB14ZX 0FB14ZZ 0FB24ZX 0FB24ZZ 0FB44 0FB54 0FB64 0FB74 0FB84 
 0FB94 0FBC4 0FBD4 0FBF4 0FBG4ZX 0FBG4ZZ 0FC04 0FC14 0FC24 0FC44 0FC54 0FC64 0FC74 0FC84 0FC94 0FCC4 0FCD4 0FCF4 
 0FCG4 0FD04 0FD14 0FD24 0FD44 0FD54 0FD64 0FD74 0FD84 0FD94 0FDC4 0FDD4 0FDF4 0FDG4 0FF44 0FF54 0FF64 0FF74 
 0FF84 0FF94 0FFC4 0FFD4 0FFF4 0FH04 0FH14 0FH24 0FH44 0FHB4 0FHD4 0FHG4 0FJ04 0FJ44 0FJB4 0FJD4 0FJG4 0FL54 
 0FL64 0FL74 0FL84 0FL94 0FLC4 0FLD4 0FLF4 0FM04 0FM14 0FM24 0FM44 0FM54 0FM64 0FM74 0FM84 0FM94 0FMC4 0FMD4 
 0FMF4 0FMG4 0FN04 0FN14 0FN24 0FN44 0FN54 0FN64 0FN74 0FN84 0FN94 0FNC4 0FND4 0FNF4 0FNG4 0FP04 0FP44 0FPB4 
 0FPD4 0FPG4 0FQ04 0FQ14 0FQ24 0FQ44 0FQ54 0FQ64 0FQ74 0FQ84 0FQ94 0FQC4 0FQD4 0FQF4 0FQG4 0FR54 0FR64 0FR74 
 0FR84 0FR94 0FRC4 0FRD4 0FRF4 0FS04 0FS44 0FS54 0FS64 0FS74 0FS84 0FS94 0FSC4 0FSD4 0FSF4 0FSG4 0FT04ZZ 0FT14ZZ 
 0FT24ZZ 0FT44ZZ 0FT54 0FT64 0FT74 0FT84 0FT94 0FTC4 0FTD4 0FTF4 0FTG4ZZ 0FU54 0FU64 0FU74 0FU84 0FU94 0FUC4 
 0FUD4 0FUF4 0FV54 0FV64 0FV74 0FV84 0FV94 0FVC4 0FVD4 0FVF4 0FW04 0FW44 0FWB4 0FWD4 0FWG4 0G524 0G534 0G544 
 0G924 0G934 0G944 0GB24 0GB34 0GB44 0GC24 0GC34 0GC44 0GM24 0GM34 0GN24 0GN34 0GN44 0GQ24 0GQ34 0GQ44 0GS24 
 0GS34 0GT24 0GT34 0GT44 0SG0470 0SG04A0 0SG04J0 0SG04K0 0SG04Z0 0SG1470 0SG14A0 0SG14J0 0SG14K0 0SG14Z0 0SG3470 
 0SG34A0 0SG34J0 0SG34K0 0SG34Z0 0T134 0T144 0T164 0T174 0T184 0T1B4 0T504 0T514 0T534 0T544 0T564 0T574 0T5B4 
 0T734 0T744 0T764 0T774 0T784 0T7B4 0T824 0T904 0T914 0T934 0T944 0T964 0T974 0T984 0T9B4 0TB04 0TB14 0TB34 
 0TB44 0TB64 0TB74 0TBB4 0TC04 0TC14 0TC34 0TC44 0TC64 0TC74 0TCB4 0TD04 0TD14 0TF34 0TF44 0TF64 0TF74 0TFB4 
 0TH54 0TH94 0THB4 0TJ54 0TJ94 0TJB4 0TL34 0TL44 0TL64 0TL74 0TLB4 0TM04 0TM14 0TM24 0TM34 0TM44 0TM64 0TM74 
 0TM84 0TMB4 0TN04 0TN14 0TN34 0TN44 0TN64 0TN74 0TNB4 0TP54 0TP94 0TPB4 0TQ04 0TQ14 0TQ34 0TQ44 0TQ64 0TQ74 
 0TQB4 0TR34 0TR44 0TR64 0TR74 0TRB4 0TRC4 0TS04 0TS14 0TS24 0TS34 0TS44 0TS64 0TS74 0TS84 0TSB4 0TT04ZZ 0TT14ZZ 
 0TT24ZZ 0TT34 0TT44 0TT64 0TT74 0TTB4 0TTD4 0TU34 0TU44 0TU64 0TU74 0TUB4 0TV34 0TV44 0TV64 0TV74 0TVB4 0TW54 
 0TW94 0TWB4 0U154 0U164 0U504 0U514 0U524 0U544 0U554 0U564 0U574 0U594 0U5B4 0U5C4 0U5G4 0U754 0U764 0U774 
 0U794 0U7C4 0U7G4 0U804 0U814 0U824 0U844 0U904 0U914 0U924 0U944 0U954 0U964 0U974 0U994 0U9C4 0U9G4 0UB04 
 0UB14 0UB24 0UB44 0UB54 0UB64 0UB74 0UB94 0UBC4 0UBG4 0UC04 0UC14 0UC24 0UC44 0UC54 0UC64 0UC74 0UC94 0UCB4 
 0UCC4 0UCG4 0UF54 0UF64 0UF74 0UF94 0UH34 0UH84 0UHC4 0UHD4 0UHG4 0UHH4 0UJ34 0UJ84 0UJD4 0UJH4 0UL54 0UL64 
 0UL74 0UM04 0UM14 0UM24 0UM44 0UM54 0UM64 0UM74 0UM94 0UMC4 0UMG4 0UN04 0UN14 0UN24 0UN44 0UN54 0UN64 0UN74 
 0UN94 0UNC4 0UNG4 0UP34 0UP84 0UPD4 0UPH4 0UQ04 0UQ14 0UQ24 0UQ44 0UQ54 0UQ64 0UQ74 0UQ94 0UQC4 0UQG4 0US04 
 0US14 0US24 0US44 0US54 0US64 0US74 0US94 0USC4 0USG4 0UT04 0UT14 0UT24 0UT44 0UT54 0UT64 0UT74 0UT94 0UTC4 
 0UTG4 0UU44 0UU54 0UU64 0UU74 0UUG4 0UVC4 0UW34 0UW84 0UWD4 0UWH4 0V504 0V514 0V524 0V534 0V904 0V914 0V924 
 0V934 0VB04 0VB14 0VB24 0VB34 0VC04 0VC14 0VC24 0VC34 0VH04 0VH44 0VJ44 0VN04 0VN14 0VN24 0VN34 0VP44 0VQ04 
 0VQ14 0VQ24 0VQ34 0VT04ZZ 0VT14 0VT24 0VT34 0VU14 0VU24 0VU34 0VW44 0W0F4 0W1G4 0W1J4 0W3F4 0W3G4 0W3H4 0W3J4 
 0W3P4 0W3R4 0W9F4 0W9G4 0W9H4 0W9J4 0WBF4 0WBH4 0WCG4 0WCJ4 0WCP4 0WCR4 0WFG4 0WFJ4 0WFP4 0WFR4 0WHF4 0WHG4 
 0WHH4 0WHJ4 0WHP4 0WHR4 0WJF4 0WJG4 0WJH4 0WJJ4 0WJP4 0WJR4 0WPF4 0WPG4 0WPH4 0WPJ4 0WPP4 0WPR4 0WQF4 0WUF4 
 0WWF4 0WWG4 0WWH4 0WWJ4 0WWP4 0WWR4 0Y354 0Y364 0Y954 0Y964 0YB54 0YB64 0YB74ZZ 0YB84ZZ 0YH54 0YH64 0YJ54 0YJ64 
 0YJA4 0YQ54 0YQ64 0YQ74 0YQ84 0YQA4 0YQE4 0YU54 0YU64 0YU74 0YU84 0YUA4 0YUE4 '

// ABDOMI15P
define "Abdominopelvic Procedures":
  ' 008Q 0159 015A 015B 015C 015M 015N 015P 015Q 015R 0189 018A 018B 018C 018M 018N 018P 018Q 018R 0199 019A 019B 
 019C 019M 019N 019P 019Q 019R 01B9 01BA 01BB 01BC 01BM 01BN 01BP 01BQ 01BR 01C9 01CA 01CB 01CC 01CM 01CN 01CP 
 01CQ 01CR 01D9 01DA 01DB 01DC 01DM 01DN 01DP 01DQ 01DR 01N9 01NA 01NB 01NC 01NM 01NN 01NP 01NQ 01NR 01Q9 01QA 
 01QB 01QC 01QM 01QN 01QP 01QQ 01QR 01RB 01RC 01RR 01S9 01SA 01SB 01SC 01SQ 01SR 01UB 01UC 01UR 01XB 01XC 0410 
 0413 0414 041C 041D 041E 041F 041H 041J 0450 0451 0452 0453 0454 0455 0456 0457 0458 0459 045A 045B 045C 045D 
 045E 045F 045H 045J 0470 0471 0472 0473 0474 0475 0476 0477 0478 0479 047A 047B 047C 047D 047E 047F 047H 047J 
 0490 0491 0492 0493 0494 0495 0496 0497 0498 0499 049A 049B 049C 049D 049E 049F 049H 049J 04B0 04B1 04B2 04B3 
 04B4 04B5 04B6 04B7 04B8 04B9 04BA 04BB 04BC 04BD 04BE 04BF 04BH 04BJ 04C0 04C1 04C2 04C3 04C4 04C5 04C6 04C7 
 04C8 04C9 04CA 04CB 04CC 04CD 04CE 04CF 04CH 04CJ 04FC 04FD 04FE 04FF 04FH 04FJ 04H0 04H1 04H2 04H3 04H4 04H5 
 04H6 04H7 04H8 04H9 04HA 04HB 04HC 04HD 04HE 04HF 04HH 04HJ 04L0 04L1 04L2 04L3 04L4 04L5 04L6 04L7 04L8 04L9 
 04LA 04LB 04LC 04LD 04LE 04LF 04LH 04LJ 04N0 04N1 04N2 04N3 04N4 04N5 04N6 04N7 04N8 04N9 04NA 04NB 04NC 04ND 
 04NE 04NF 04NH 04NJ 04Q0 04Q1 04Q2 04Q3 04Q4 04Q5 04Q6 04Q7 04Q8 04Q9 04QA 04QB 04QC 04QD 04QE 04QF 04QH 04QJ 
 04R0 04R1 04R2 04R3 04R4 04R5 04R6 04R7 04R8 04R9 04RA 04RB 04RC 04RD 04RE 04RF 04RH 04RJ 04S0 04S1 04S2 04S3 
 04S4 04S5 04S6 04S7 04S8 04S9 04SA 04SB 04SC 04SD 04SE 04SF 04SH 04SJ 04U00 04U037 04U03J 04U03K 04U04 04U1 
 04U2 04U3 04U4 04U5 04U6 04U7 04U8 04U9 04UA 04UB 04UC 04UD 04UE 04UF 04UH 04UJ 04V0 04V1 04V2 04V3 04V4 04V5 
 04V6 04V7 04V8 04V9 04VA 04VB 04VC 04VD 04VE 04VF 04VH 04VJ 0610 0611 0612 0613 0614 0615 0616 0617 0618 0619 
 061B 061C 061D 061F 061G 061H 061J 0650 0651 0652 0653 0654 0655 0656 0657 0658 0659 065B 065C 065D 065F 065G 
 065H 065J 0670 0671 0672 0673 0674 0675 0676 0677 0678 0679 067B 067C 067D 067F 067G 067H 067J 0690 0691 0692 
 0693 0694 0695 0696 0697 0698 0699 069B 069C 069D 069F 069G 069H 069J 06B0 06B1 06B2 06B3 06B4 06B5 06B6 06B7 
 06B8 06B9 06BB 06BC 06BD 06BF 06BG 06BH 06BJ 06C0 06C1 06C2 06C3 06C4 06C5 06C6 06C7 06C8 06C9 06CB 06CC 06CD 
 06CF 06CG 06CH 06CJ 06FC 06FD 06FF 06FG 06FH 06FJ 06H0 06H1 06H2 06H3 06H4 06H5 06H6 06H7 06H8 06H9 06HB 06HC 
 06HD 06HF 06HG 06HH 06HJ 06L0 06L1 06L2 06L3 06L4 06L5 06L6 06L7 06L8 06L9 06LB 06LC 06LD 06LF 06LG 06LH 06LJ 
 06N0 06N1 06N2 06N3 06N4 06N5 06N6 06N7 06N8 06N9 06NB 06NC 06ND 06NF 06NG 06NH 06NJ 06Q0 06Q1 06Q2 06Q3 06Q4 
 06Q5 06Q6 06Q7 06Q8 06Q9 06QB 06QC 06QD 06QF 06QG 06QH 06QJ 06R0 06R1 06R2 06R3 06R4 06R5 06R6 06R7 06R8 06R9 
 06RB 06RC 06RD 06RF 06RG 06RH 06RJ 06S0 06S1 06S2 06S3 06S4 06S5 06S6 06S7 06S8 06S9 06SB 06SC 06SD 06SF 06SG 
 06SH 06SJ 06U0 06U1 06U2 06U3 06U4 06U5 06U6 06U7 06U8 06U9 06UB 06UC 06UD 06UF 06UG 06UH 06UJ 06V0 06V1 06V2 
 06V3 06V4 06V5 06V6 06V7 06V8 06V9 06VB 06VC 06VD 06VF 06VG 06VH 06VJ 071B 071C 071D 072P 075B 075C 075D 075P 
 079B 079C 079D 079P 07BB 07BC 07BD 07BP 07CB 07CC 07CD 07CP 07DB 07DC 07DD 07DP 07HP 07JP0 07JP3 07JP4 07LB 
 07LC 07LD 07NB 07NC 07ND 07NP 07PP 07QB 07QC 07QD 07QP 07SP 07TB 07TC 07TD 07TP 07UB 07UC 07UD 07VB 07VC 07VD 
 07WP 07YP 0B2T 0B5R 0B5S 0B5T 0B9R 0B9S 0B9T 0BBR 0BBS 0BBT 0BCR 0BCS 0BCT 0BHR 0BHS 0BHT 0BJT0 0BJT3 0BJT4 
 0BJT7 0BJT8 0BMR 0BMS 0BMT 0BNR 0BNS 0BNT 0BPT 0BQR 0BQS 0BQT 0BRT 0BSR 0BSS 0BST 0BTR 0BTS 0BTT 0BUR 0BUS 0BUT 
 0BWT 0D11076 0D11079 0D1107A 0D1107B 0D110J6 0D110J9 0D110JA 0D110JB 0D110K6 0D110K9 0D110KA 0D110KB 0D110Z6 
 0D110Z9 0D110ZA 0D110ZB 0D11476 0D11479 0D1147A 0D1147B 0D114J6 0D114J9 0D114JA 0D114JB 0D114K6 0D114K9 0D114KA 
 0D114KB 0D114Z6 0D114Z9 0D114ZA 0D114ZB 0D11876 0D11879 0D1187A 0D1187B 0D118J6 0D118J9 0D118JA 0D118JB 0D118K6 
 0D118K9 0D118KA 0D118KB 0D118Z6 0D118Z9 0D118ZA 0D118ZB 0D12076 0D12079 0D1207A 0D1207B 0D120J6 0D120J9 0D120JA 
 0D120JB 0D120K6 0D120K9 0D120KA 0D120KB 0D120Z6 0D120Z9 0D120ZA 0D120ZB 0D12476 0D12479 0D1247A 0D1247B 0D124J6 
 0D124J9 0D124JA 0D124JB 0D124K6 0D124K9 0D124KA 0D124KB 0D124Z6 0D124Z9 0D124ZA 0D124ZB 0D12876 0D12879 0D1287A 
 0D1287B 0D128J6 0D128J9 0D128JA 0D128JB 0D128K6 0D128K9 0D128KA 0D128KB 0D128Z6 0D128Z9 0D128ZA 0D128ZB 0D13 
 0D15076 0D15079 0D1507A 0D1507B 0D150J6 0D150J9 0D150JA 0D150JB 0D150K6 0D150K9 0D150KA 0D150KB 0D150Z6 0D150Z9 
 0D150ZA 0D150ZB 0D15476 0D15479 0D1547A 0D1547B 0D154J6 0D154J9 0D154JA 0D154JB 0D154K6 0D154K9 0D154KA 0D154KB 
 0D154Z6 0D154Z9 0D154ZA 0D154ZB 0D15876 0D15879 0D1587A 0D1587B 0D158J6 0D158J9 0D158JA 0D158JB 0D158K6 0D158K9 
 0D158KA 0D158KB 0D158Z6 0D158Z9 0D158ZA 0D158ZB 0D16 0D18 0D19 0D1A 0D1B 0D1E 0D1H 0D1K 0D1L 0D1M 0D1N 0D2 0D53 
 0D54 0D56 0D57 0D58 0D59 0D5A 0D5B 0D5C 0D5E 0D5F 0D5G 0D5H 0D5J 0D5K 0D5L 0D5M 0D5N 0D5P 0D5S 0D5T 0D5U 0D5V 
 0D5W 0D74 0D76 0D77 0D78 0D79 0D7A 0D7B 0D7C 0D7E 0D7F 0D7G 0D7H 0D7K 0D7L 0D7M 0D7N 0D7P 0D84 0D87 0D94 0D960 
 0D963 0D964 0D968 0D970 0D973 0D974 0D978 0D98 0D99 0D9A 0D9B 0D9C 0D9E 0D9F 0D9G 0D9H 0D9J 0D9K 0D9L 0D9M 0D9N 
 0D9P 0D9S 0D9T 0D9U 0D9V 0D9W 0DB3 0DB4 0DB5 0DB6 0DB7 0DB8 0DB9 0DBA 0DBB 0DBC 0DBE 0DBF 0DBG 0DBH 0DBJ 0DBK 
 0DBL 0DBM 0DBN 0DBP 0DBS 0DBT 0DBU 0DBV 0DBW 0DC4 0DC6 0DC7 0DC8 0DC9 0DCA 0DCB 0DCC 0DCE 0DCF 0DCG 0DCH 0DCJ 
 0DCK 0DCL 0DCM 0DCN 0DCP 0DCS 0DCT 0DCU 0DCV 0DCW 0DD3 0DD4 0DD5 0DD6 0DD7 0DD8 0DD9 0DDA 0DDB 0DDC 0DDE 0DDF 
 0DDG 0DDH 0DDJ 0DDK 0DDL 0DDM 0DDN 0DDP 0DF6 0DF8 0DF9 0DFA 0DFB 0DFE 0DFF 0DFG 0DFH 0DFJ 0DFK 0DFL 0DFM 0DFN 
 0DFP 0DH0 0DH6 0DH8 0DH9 0DHA 0DHB 0DHD 0DHE 0DHP 0DJ00 0DJ03 0DJ04 0DJ07 0DJ08 0DJ60 0DJ63 0DJ64 0DJ67 0DJ68 
 0DJD0 0DJD3 0DJD4 0DJD7 0DJD8 0DJU0 0DJU3 0DJU4 0DJV0 0DJV3 0DJV4 0DJW0 0DJW3 0DJW4 0DL4 0DL6 0DL7 0DL8 0DL9 
 0DLA 0DLB 0DLC 0DLE 0DLF 0DLG 0DLH 0DLK 0DLL 0DLM 0DLN 0DLP 0DM6 0DM8 0DM9 0DMA 0DMB 0DME 0DMF 0DMG 0DMH 0DMK 
 0DML 0DMM 0DMN 0DMP 0DN4 0DN6 0DN7 0DN8 0DN9 0DNA 0DNB 0DNC 0DNE 0DNF 0DNG 0DNH 0DNJ 0DNK 0DNL 0DNM 0DNN 0DNP 
 0DNS 0DNT 0DNU 0DNV 0DNW 0DP0 0DP6 0DPD 0DPP 0DPU 0DPV 0DPW 0DQ4 0DQ6 0DQ7 0DQ8 0DQ9 0DQA 0DQB 0DQC 0DQE 0DQF 
 0DQG 0DQH 0DQJ 0DQK 0DQL 0DQM 0DQN 0DQP 0DQS 0DQT 0DQU 0DQV 0DQW 0DRS 0DRT 0DRU 0DRV 0DRW 0DS6 0DS8 0DS9 0DSA 
 0DSB 0DSE 0DSH 0DSK 0DSL 0DSM 0DSN 0DSP 0DT3 0DT4 0DT5 0DT6 0DT7 0DT8 0DT9 0DTA 0DTB 0DTC 0DTE 0DTF 0DTG 0DTH 
 0DTJ 0DTK 0DTL 0DTM 0DTN 0DTP 0DTS 0DTT 0DTU 0DU4 0DU6 0DU7 0DU8 0DU9 0DUA 0DUB 0DUC 0DUE 0DUF 0DUG 0DUH 0DUK 
 0DUL 0DUM 0DUN 0DUP 0DUS 0DUT 0DUU 0DUV 0DUW 0DV4 0DV6 0DV7 0DV8 0DV9 0DVA 0DVB 0DVC 0DVE 0DVF 0DVG 0DVH 0DVK 
 0DVL 0DVM 0DVN 0DVP 0DW0 0DW6 0DW8 0DWD 0DWE 0DWU 0DWV 0DWW 0DX6 0DX80Z5 0DX80ZB 0DX80ZC 0DX80ZD 0DX80ZF 
 0DX84Z5 0DX84ZB 0DX84ZC 0DX84ZD 0DX84ZF 0DXE 0DY6 0DY8 0DYE 0F14 0F15 0F16 0F17 0F18 0F190 0F194 0F1D 0F1F 0F1G 
 0F2 0F5 0F7 0F8 0F90 0F91 0F92 0F940 0F943 0F944 0F9480Z 0F948Z 0F950 0F953 0F954 0F957 0F9580Z 0F958Z 0F960 
 0F963 0F964 0F967 0F9680Z 0F968Z 0F970 0F973 0F974 0F977 0F9780Z 0F978Z 0F980 0F983 0F984 0F987 0F9880Z 0F988Z 
 0F990 0F993 0F994 0F997 0F9980Z 0F998Z 0F9C0 0F9C3 0F9C4 0F9C7 0F9C80Z 0F9C8Z 0F9D0 0F9D3 0F9D4 0F9D7 0F9D80Z 
 0F9D8Z 0F9F0 0F9F3 0F9F4 0F9F7 0F9F80Z 0F9F8Z 0F9G0 0F9G3 0F9G4 0F9G80Z 0F9G8Z 0FB 0FC 0FD 0FF 0FH 0FJ00 0FJ03 
 0FJ04 0FJ40 0FJ43 0FJ44 0FJ48 0FJB 0FJD 0FJG0 0FJG3 0FJG4 0FJG8 0FL 0FM 0FN 0FP 0FQ 0FR 0FS 0FT 0FU 0FV 0FW 0FY 
 0G52 0G53 0G54 0G92 0G93 0G94 0GB2 0GB3 0GB4 0GC2 0GC3 0GC4 0GM2 0GM3 0GN2 0GN3 0GN4 0GQ2 0GQ3 0GQ4 0GS2 0GS3 
 0GT2 0GT3 0GT4 0HQ6 0HQ7 0HQ9 0Q52 0Q53 0Q82 0Q83 0Q92 0Q93 0QB2 0QB3 0QC2 0QC3 0QH2 0QH3 0QN2 0QN3 0QP2 0QP3 
 0QQ2 0QQ3 0QR2 0QR3 0QS2 0QS3 0QT2 0QT3 0QU2 0QU3 0QW2 0QW3 0SG0070 0SG00A0 0SG00J0 0SG00K0 0SG00Z0 0SG0370 
 0SG03A0 0SG03J0 0SG03K0 0SG03Z0 0SG0470 0SG04A0 0SG04J0 0SG04K0 0SG04Z0 0SG1070 0SG10A0 0SG10J0 0SG10K0 0SG10Z0 
 0SG1370 0SG13A0 0SG13J0 0SG13K0 0SG13Z0 0SG1470 0SG14A0 0SG14J0 0SG14K0 0SG14Z0 0SG3070 0SG30A0 0SG30J0 0SG30K0 
 0SG30Z0 0SG3370 0SG33A0 0SG33J0 0SG33K0 0SG33Z0 0SG3470 0SG34A0 0SG34J0 0SG34K0 0SG34Z0 0T1 0T25 0T29 0T2B 0T50 
 0T51 0T53 0T54 0T56 0T57 0T5B 0T73 0T74 0T76 0T77 0T78 0T7B 0T82 0T90 0T91 0T93 0T94 0T96 0T97 0T98 0T9B0 0T9B3 
 0T9B4 0T9B8 0TB0 0TB1 0TB3 0TB4 0TB6 0TB7 0TBB 0TC0 0TC1 0TC3 0TC4 0TC6 0TC7 0TCB 0TD 0TF3 0TF4 0TF6 0TF7 0TFB 
 0TH5 0TH9 0THB 0TJ50 0TJ53 0TJ54 0TJ57 0TJ58 0TJ90 0TJ93 0TJ94 0TJ97 0TJ98 0TJB0 0TJB3 0TJB4 0TJB7 0TJB8 0TL3 
 0TL4 0TL6 0TL7 0TLB 0TM0 0TM1 0TM2 0TM3 0TM4 0TM6 0TM7 0TM8 0TMB 0TN0 0TN1 0TN3 0TN4 0TN6 0TN7 0TNB 0TP5 0TP9 
 0TPB 0TQ0 0TQ1 0TQ3 0TQ4 0TQ6 0TQ7 0TQB 0TR3 0TR4 0TR6 0TR7 0TRB 0TRC 0TS0 0TS1 0TS2 0TS3 0TS4 0TS6 0TS7 0TS8 
 0TSB 0TT00ZZ 0TT04 0TT10ZZ 0TT14 0TT2 0TT3 0TT4 0TT6 0TT7 0TTB 0TTD 0TU3 0TU4 0TU6 0TU7 0TUB 0TV3 0TV4 0TV6 
 0TV7 0TVB 0TW5 0TW9 0TWB 0TY 0U1 0U23 0U28 0U2D 0U50 0U51 0U52 0U54 0U55 0U56 0U57 0U59 0U5B 0U5C 0U5G0 0U5G4 
 0U75 0U76 0U77 0U79 0U7C0 0U7C3 0U7C4 0U7C7DZ 0U7C7Z 0U7C8 0U7G0 0U7G4 0U80 0U81 0U82 0U84 0U90 0U91 0U92 0U94 
 0U95 0U96 0U97 0U99 0U9C 0U9G0 0U9G4 0UB0 0UB1 0UB2 0UB4 0UB5 0UB6 0UB7 0UB9 0UBC 0UBG0 0UBG4 0UC0 0UC1 0UC2 
 0UC4 0UC5 0UC6 0UC7 0UC9 0UCB 0UCC 0UCG0 0UCG4 0UDB 0UF 0UH3 0UH8 0UH9 0UHC 0UHD 0UHG0 0UHG4 0UHH0 0UHH3 0UHH4 
 0UJ30 0UJ33 0UJ34 0UJ38 0UJ80 0UJ83 0UJ84 0UJ87 0UJ88 0UJD0 0UJD3 0UJD4 0UJD7 0UJD8 0UJH0 0UJH3 0UJH4 0UL5 0UL6 
 0UL7 0UM0 0UM1 0UM2 0UM4 0UM5 0UM6 0UM7 0UM9 0UMC 0UMG 0UN0 0UN1 0UN2 0UN4 0UN5 0UN6 0UN7 0UN9 0UNC 0UNG0 0UNG4 
 0UP3 0UP8 0UPD 0UPH0 0UPH3 0UPH4 0UQ0 0UQ1 0UQ2 0UQ4 0UQ5 0UQ6 0UQ7 0UQ9 0UQC 0UQG0 0UQG4 0US0 0US1 0US2 0US4 
 0US5 0US6 0US7 0US9 0USC 0USG0 0USG4 0UT0 0UT1 0UT2 0UT4 0UT5 0UT6 0UT7 0UT9 0UTC 0UTG0 0UTG4 0UU4 0UU5 0UU6 
 0UU7 0UUG0 0UUG4 0UV 0UW3 0UW8 0UWD 0UWH0 0UWH3 0UWH4 0UY 0V24 0V50 0V51 0V52 0V53 0V90 0V91 0V92 0V93 0VB0 
 0VB1 0VB2 0VB3 0VC0 0VC1 0VC2 0VC3 0VH0 0VH4 0VJ40 0VJ43 0VJ44 0VN0 0VN1 0VN2 0VN3 0VP4 0VQ0 0VQ1 0VQ2 0VQ3 
 0VT00ZZ 0VT04ZZ 0VT07ZZ 0VT08ZZ 0VT1 0VT2 0VT3 0VU1 0VU2 0VU3 0VW4 0W0F 0W1G 0W1J 0W2F 0W2G 0W2H 0W2J 0W3F 0W3G 
 0W3H 0W3J 0W3P 0W3R 0W9F 0W9G 0W9H 0W9J 0WBF 0WBH 0WCG 0WCJ 0WCP 0WCR 0WFG 0WFJ 0WFP 0WFR 0WHF 0WHG 0WHH 0WHJ 
 0WHP 0WHR 0WJF0 0WJF3 0WJF4 0WJG 0WJH 0WJJ 0WJP 0WJR 0WMF 0WPF 0WPG 0WPH 0WPJ 0WPP 0WPR 0WQF 0WUF 0WWF 0WWG 
 0WWH 0WWJ 0WWP 0WWR 0Y35 0Y36 0Y95 0Y96 0YB5 0YB6 0YB70ZZ 0YB73ZZ 0YB74ZZ 0YB80ZZ 0YB83ZZ 0YB84ZZ 0YH5 0YH6 
 0YJ50 0YJ53 0YJ54 0YJ60 0YJ63 0YJ64 0YJ70 0YJ73 0YJ74 0YJ80 0YJ83 0YJ84 0YJA0 0YJA3 0YJA4 0YJE0 0YJE3 0YJE4 
 0YM5 0YM6 0YQ5 0YQ6 0YQ7 0YQ8 0YQA 0YQE 0YU5 0YU6 0YU7 0YU8 0YUA 0YUE X051 X2CP X2H03R X2VE XF5 XFJB8A XFJD8A 
 XNH605 XNH635 XNH705 XNH735 XRGB09 XRGB0F XRGC09 XRGC0F XRGD09 XRGD0F XV '

// SPLEEN15D
// codes: icd-10-cm
define "Spleen Injuries":
  {
    'D7811', 'D7812'
  }

// SPLEEN15P
define "Spleen Repairs":
  ' 04540 04544 04L4 04LY 04V4 04VY 075P0 075P4 079P 07BP0 07BP4 07JP0 07JP4 07NP0 07NP4 07QP 07SP 07TP 0D9W 0DJW0 
 0DJW4 0DN40 0DN44 0DS60 0DS64 0DSE0 0DSE4 0DSL0 0DSL4 0DSM0 0DSM4 0FS0 0FSG 0GS2 0TS1 0W3G 0W9G 0W9J0 0W9J3 
 0W9J4 0WCG0 0WCG4 0WCJ0 0WCJ4 0WJG0 0WJG4 0WJJ0 0WJJ4 '

// ADRENAL15D
// codes: icd-10-cm
define "Adrenal Gland Injuries":
  {
    'E3611', 'E3612'
  }

// ADRENAL15P
define "Adrenal Gland Repairs":
  ' 04LY 04VY 07NP0 07NP4 07SP 0D9W 0DJW0 0DJW4 0DS60 0DS64 0DS90 0DS94 0DSE0 0DSE4 0DSK0 0DSK4 0DSL0 0DSL4 0DSM0 
 0DSM4 0FS0 0FSG 0G520ZZ 0G524ZZ 0G530ZZ 0G534ZZ 0G540ZZ 0G544ZZ 0G920 0G924 0G930 0G934 0G940 0G944 0GB20 0GB24 
 0GB30 0GB34 0GB40 0GB44 0GQ2 0GQ3 0GQ4 0GS2 0GS3 0GT2 0GT3 0GT4 0TS0 0TS1 0TS2 0W3G 0W3H 0W9G 0W9H 0W9J0 0W9J3 
 0W9J4 0WBH0 0WBH4 0WCG0 0WCG4 0WCJ0 0WCJ4 0WJG0 0WJG4 0WJH0 0WJH4 0WJJ0 0WJJ4 '

// VESSEL15D
// codes: icd-10-cm
define "Blood Vessel Injuries":
  {
    'I9751', 'I9752'
  }

// VESSEL15P
define "Blood Vessel Repairs":
  ' 0410 0413093 0413094 0413095 04130A3 04130A4 04130A5 04130J3 04130J4 04130J5 04130K3 04130K4 04130K5 04130Z3 
 04130Z4 04130Z5 0413493 0413494 0413495 04134A3 04134A4 04134A5 04134J3 04134J4 04134J5 04134K3 04134K4 04134K5 
 04134Z3 04134Z4 04134Z5 0414093 0414094 0414095 04140A3 04140A4 04140A5 04140J3 04140J4 04140J5 04140K3 04140K4 
 04140K5 04140Z3 04140Z4 04140Z5 0414493 0414494 0414495 04144A3 04144A4 04144A5 04144J3 04144J4 04144J5 04144K3 
 04144K4 04144K5 04144Z3 04144Z4 04144Z5 041C 041D 041E 041F 041H 041J 04500 04504 04510 04514 04520 04524 04530 
 04534 04540 04544 04550 04554 04560 04564 04570 04574 04580 04584 04590 04594 045A0 045A4 045B0 045B4 045C0 
 045C4 045D0 045D4 045E0 045E4 045F0 045F4 045H0 045H4 045J0 045J4 04B00 04B04 04B10 04B14 04B20 04B24 04B30 
 04B34 04B40 04B44 04B50 04B54 04B60 04B64 04B70 04B74 04B80 04B84 04B90 04B94 04BA0 04BA4 04BB0 04BB4 04BC0 
 04BC4 04BD0 04BD4 04BE0 04BE4 04BF0 04BF4 04BH0 04BH4 04BJ0 04BJ4 04C0 04C1 04C2 04C3 04C4 04C5 04C6 04C7 04C8 
 04C9 04CA 04CB 04CC 04CD 04CE 04CF 04CH 04CJ 04L0 04L1 04L2 04L3 04L4 04L5 04L6 04L7 04L8 04L9 04LA 04LB 04LC 
 04LD 04LE0CT 04LE0CZ 04LE0DT 04LE0DZ 04LE0ZT 04LE0ZZ 04LE3CT 04LE3CZ 04LE3DT 04LE3DZ 04LE3ZT 04LE3ZZ 04LE4CT 
 04LE4CZ 04LE4DT 04LE4DZ 04LE4ZT 04LE4ZZ 04LF0CU 04LF0CZ 04LF0DU 04LF0DZ 04LF0ZU 04LF0ZZ 04LF3CU 04LF3CZ 04LF3DU 
 04LF3DZ 04LF3ZU 04LF3ZZ 04LF4CU 04LF4CZ 04LF4DU 04LF4DZ 04LF4ZU 04LF4ZZ 04LH 04LJ 04LY 04Q0 04Q1 04Q2 04Q3 04Q4 
 04Q5 04Q6 04Q7 04Q8 04Q9 04QA 04QB 04QC 04QD 04QE 04QF 04QH 04QJ 04R0 04R1 04R2 04R3 04R4 04R5 04R6 04R7 04R8 
 04R9 04RA 04RB 04RC 04RD 04RE 04RF 04RH 04RJ 04U00 04U037 04U03J 04U03K 04U04 04U1 04U2 04U3 04U4 04U5 04U6 
 04U7 04U8 04U9 04UA 04UB 04UC 04UD 04UE 04UF 04UH 04UJ 04V0 04V1 04V2 04V3 04V4 04V5 04V6 04V7 04V8 04V9 04VA 
 04VB 04VC 04VD 04VE 04VF 04VH 04VJ 04VY 0610 0611 0612 0614 0615 0616 0617 06180 06184 0619 061B 061C 061D 061F 
 061G 061H 061J 06500 06504 06510 06514 06520 06524 06530 06534 06540 06544 06550 06554 06560 06564 06570 06574 
 06580 06584 06590 06594 065B0 065B4 065C0 065C4 065D0 065D4 065F0 065F4 065G0 065G4 065H0 065H4 065J0 065J4 
 06B00 06B04 06B10 06B14 06B20 06B24 06B30 06B34 06B40 06B44 06B50 06B54 06B60 06B64 06B70 06B74 06B80 06B84 
 06B90 06B94 06BB0 06BB4 06BC0 06BC4 06BD0 06BD4 06BF0 06BF4 06BG0 06BG4 06BH0 06BH4 06BJ0 06BJ4 06C0 06C1 06C2 
 06C3 06C4 06C5 06C6 06C7 06C8 06C9 06CB 06CC 06CD 06CF 06CG 06CH 06CJ 06L0 06L1 06L2 06L3 06L4 06L5 06L6 06L7 
 06L8 06L9 06LB 06LC 06LD 06LF 06LG 06LH 06LJ 06Q0 06Q1 06Q2 06Q3 06Q4 06Q5 06Q6 06Q7 06Q8 06Q9 06QB 06QC 06QD 
 06QF 06QG 06QH 06QJ 06R0 06R1 06R2 06R3 06R4 06R5 06R6 06R7 06R8 06R9 06RB 06RC 06RD 06RF 06RG 06RH 06RJ 06U0 
 06U1 06U2 06U3 06U4 06U5 06U6 06U7 06U8 06U9 06UB 06UC 06UD 06UF 06UG 06UH 06UJ 06V0 06V1 06V2 06V3 06V4 06V5 
 06V6 06V7 06V8 06V9 06VB 06VC 06VD 06VF 06VG 06VH 06VJ 07NP0 07NP4 07SP 07TP 0D110 0D114 0D120 0D124 0D130 
 0D134 0D150 0D154 0D160 0D164 0D18074 0D18078 0D1807H 0D1807K 0D1807L 0D1807M 0D1807N 0D1807P 0D180J4 0D180J8 
 0D180JH 0D180JK 0D180JL 0D180JM 0D180JN 0D180JP 0D180K4 0D180K8 0D180KH 0D180KK 0D180KL 0D180KM 0D180KN 0D180KP 
 0D180Z4 0D180Z8 0D180ZH 0D180ZK 0D180ZL 0D180ZM 0D180ZN 0D180ZP 0D18474 0D18478 0D1847H 0D1847K 0D1847L 0D1847M 
 0D1847N 0D1847P 0D184J4 0D184J8 0D184JH 0D184JK 0D184JL 0D184JM 0D184JN 0D184JP 0D184K4 0D184K8 0D184KH 0D184KK 
 0D184KL 0D184KM 0D184KN 0D184KP 0D184Z4 0D184Z8 0D184ZH 0D184ZK 0D184ZL 0D184ZM 0D184ZN 0D184ZP 0D190 0D194 
 0D1A074 0D1A07A 0D1A07B 0D1A07H 0D1A07K 0D1A07L 0D1A07M 0D1A07N 0D1A07P 0D1A0J4 0D1A0JA 0D1A0JB 0D1A0JH 0D1A0JK 
 0D1A0JL 0D1A0JM 0D1A0JN 0D1A0JP 0D1A0K4 0D1A0KA 0D1A0KB 0D1A0KH 0D1A0KK 0D1A0KL 0D1A0KM 0D1A0KN 0D1A0KP 0D1A0Z4 
 0D1A0ZA 0D1A0ZB 0D1A0ZH 0D1A0ZK 0D1A0ZL 0D1A0ZM 0D1A0ZN 0D1A0ZP 0D1A474 0D1A47A 0D1A47B 0D1A47H 0D1A47K 0D1A47L 
 0D1A47M 0D1A47N 0D1A47P 0D1A4J4 0D1A4JA 0D1A4JB 0D1A4JH 0D1A4JK 0D1A4JL 0D1A4JM 0D1A4JN 0D1A4JP 0D1A4K4 0D1A4KA 
 0D1A4KB 0D1A4KH 0D1A4KK 0D1A4KL 0D1A4KM 0D1A4KN 0D1A4KP 0D1A4Z4 0D1A4ZA 0D1A4ZB 0D1A4ZH 0D1A4ZK 0D1A4ZL 0D1A4ZM 
 0D1A4ZN 0D1A4ZP 0D1B074 0D1B07B 0D1B07H 0D1B07K 0D1B07L 0D1B07M 0D1B07N 0D1B07P 0D1B0J4 0D1B0JB 0D1B0JH 0D1B0JK 
 0D1B0JL 0D1B0JM 0D1B0JN 0D1B0JP 0D1B0K4 0D1B0KB 0D1B0KH 0D1B0KK 0D1B0KL 0D1B0KM 0D1B0KN 0D1B0KP 0D1B0Z4 0D1B0ZB 
 0D1B0ZH 0D1B0ZK 0D1B0ZL 0D1B0ZM 0D1B0ZN 0D1B0ZP 0D1B474 0D1B47B 0D1B47H 0D1B47K 0D1B47L 0D1B47M 0D1B47N 0D1B47P 
 0D1B4J4 0D1B4JB 0D1B4JH 0D1B4JK 0D1B4JL 0D1B4JM 0D1B4JN 0D1B4JP 0D1B4K4 0D1B4KB 0D1B4KH 0D1B4KK 0D1B4KL 0D1B4KM 
 0D1B4KN 0D1B4KP 0D1B4Z4 0D1B4ZB 0D1B4ZH 0D1B4ZK 0D1B4ZL 0D1B4ZM 0D1B4ZN 0D1B4ZP 0D1E0 0D1E4 0D1H0 0D1H4 0D1K0 
 0D1K4 0D1L0 0D1L4 0D1M0 0D1M4 0D1N0 0D1N4 0D940 0D944 0D960 0D964 0D970 0D974 0D980 0D984 0D990 0D994 0D9A0 
 0D9A4 0D9B0 0D9B4 0D9C0 0D9C4 0D9E0 0D9E4 0D9F0 0D9F4 0D9G0 0D9G4 0D9H0 0D9H4 0D9J0 0D9J4 0D9K0 0D9K4 0D9L0 
 0D9L4 0D9M0 0D9M4 0D9N0 0D9N4 0D9P0 0D9P4 0D9S 0D9T 0D9U 0D9V 0D9W 0DB30 0DB34 0DB40 0DB44 0DB50 0DB54 0DB60 
 0DB64 0DB70 0DB74 0DB80 0DB84 0DB90 0DB94 0DBA0 0DBA4 0DBB0 0DBB4 0DBC0 0DBC4 0DBE0 0DBE4 0DBF0 0DBF4 0DBG0 
 0DBG4 0DBH0 0DBH4 0DBJ0 0DBJ4 0DBK0 0DBK4 0DBL0 0DBL4 0DBM0 0DBM4 0DBN0 0DBN4 0DBP0 0DBP4 0DBS0 0DBS4 0DBT0 
 0DBT4 0DBU0 0DBU4 0DBV0 0DBV4 0DBW0 0DBW4 0DJ00 0DJ04 0DJ60 0DJ64 0DJD0 0DJD4 0DJV0 0DJV4 0DL40 0DL44 0DL60 
 0DL64 0DL70 0DL74 0DL80 0DL84 0DL90 0DL94 0DLA0 0DLA4 0DLB0 0DLB4 0DLC0 0DLC4 0DLE0 0DLE4 0DLF0 0DLF4 0DLG0 
 0DLG4 0DLH0 0DLH4 0DLK0 0DLK4 0DLL0 0DLL4 0DLM0 0DLM4 0DLN0 0DLN4 0DLP0 0DLP4 0DN40 0DN44 0DQ40 0DQ43 0DQ44 
 0DQ48 0DQ60 0DQ63 0DQ64 0DQ68 0DQ70 0DQ73 0DQ74 0DQ78 0DQ80 0DQ83 0DQ84 0DQ88 0DQ90 0DQ93 0DQ94 0DQ98 0DQA0 
 0DQA3 0DQA4 0DQA8 0DQB0 0DQB3 0DQB4 0DQB8 0DQC0 0DQC3 0DQC4 0DQC8 0DQE0 0DQE3 0DQE4 0DQE8 0DQF0 0DQF3 0DQF4 
 0DQF8 0DQG0 0DQG3 0DQG4 0DQG8 0DQH0 0DQH3 0DQH4 0DQH8 0DQJ0 0DQJ3 0DQJ4 0DQJ8 0DQK0 0DQK3 0DQK4 0DQK8 0DQL0 
 0DQL3 0DQL4 0DQL8 0DQM0 0DQM3 0DQM4 0DQM8 0DQN0 0DQN3 0DQN4 0DQN8 0DQP0 0DQP3 0DQP4 0DQP8 0DS60 0DS64 0DS80 
 0DS84 0DS90 0DS94 0DSA0 0DSA4 0DSB0 0DSB4 0DSE0 0DSE4 0DSH0 0DSH4 0DSK0 0DSK4 0DSL0 0DSL4 0DSM0 0DSM4 0DSN0 
 0DSN4 0DSP0 0DSP4 0DT30 0DT34 0DT40 0DT44 0DT50 0DT54 0DT60 0DT64 0DT70 0DT74 0DT80 0DT84 0DT90 0DT94 0DTA0 
 0DTA4 0DTB0 0DTB4 0DTC0 0DTC4 0DTE0 0DTE4 0DTF0 0DTF4 0DTG0 0DTG4 0DTH0 0DTH4 0DTJ0 0DTJ4 0DTK0 0DTK4 0DTL0 
 0DTL4 0DTM0 0DTM4 0DTN0 0DTN4 0DTP0 0DTP4 0DU40 0DU44 0DU60 0DU64 0DU70 0DU74 0DU80 0DU84 0DU90 0DU94 0DUA0 
 0DUA4 0DUB0 0DUB4 0DUC0 0DUC4 0DUE0 0DUE4 0DUF0 0DUF4 0DUG0 0DUG4 0DUH0 0DUH4 0DUK0 0DUK4 0DUL0 0DUL4 0DUM0 
 0DUM4 0DUN0 0DUN4 0DUP0 0DUP4 0F90 0F91 0F92 0F940 0F944 0FJ00 0FJ04 0FJ40 0FJ44 0FJG0 0FJG4 0FS0 0FSG 0GS2 
 0GS3 0TJ50 0TJ54 0TS0 0TS1 0TS2 0TS6 0TS7 0TS8 0TT00ZZ 0TT04 0TT10ZZ 0TT14 0UN00 0UN04 0UN10 0UN14 0UN20 0UN24 
 0UN50 0UN54 0UN60 0UN64 0UN70 0UN74 0UN90 0UN94 0W3F 0W3G 0W3H 0W3J 0W9F 0W9G 0W9H 0W9J0 0W9J3 0W9J4 0WCG0 
 0WCG4 0WCJ0 0WCJ4 0WJG0 0WJG4 0WJH0 0WJH4 0WJJ0 0WJJ4 0WJP0 0WJP4 0Y35 0Y36 0Y950 0Y954 0Y960 0Y964 0YJ50 0YJ54 
 0YJ60 0YJ64 0YJ70 0YJ74 0YJ80 0YJ84 0YJA0 0YJA4 0YJE0 0YJE4 X2CP X2VE '

// DIAPHR15D
// codes: icd-10-cm
define "Diaphragm Injuries":
  {
    'J9572'
  }

// DIAPHR15P
define "Diaphragm Repairs":
  ' 04LY 04VY 07NP0 07NP4 07SP 0B5R0 0B5R4 0B5S0 0B5S4 0B5T0 0B5T4 0B9R0 0B9R4 0B9S0 0B9S4 0B9T0 0B9T4 0BBR0 0BBR4 
 0BBS0 0BBS4 0BBT0 0BBT4 0BJT0 0BJT4 0BQR 0BQS 0BQT 0BUR 0BUS 0BUT 0D5W0 0D5W4 0D9W 0DJW0 0DJW4 0DN40 0DN44 
 0DS60 0DS64 0FS0 0GS2 0GS3 0TS0 0TS1 0TS2 0W3G 0W3H 0WJG0 0WJG4 0WJH0 0WJH4 '

// GI15D
// codes: icd-10-cm
define "Digestive Organ Injuries":
  {
    'K9171', 'K9172'
  }

// GI15P
define "Digestive Organ Repairs":
  ' 04L1 04L2 04L3 04L5 04L6 04L7 04L8 04LB 04LE0CZ 04LE0DZ 04LE0ZZ 04LE3CZ 04LE3DZ 04LE3ZZ 04LE4CZ 04LE4DZ 04LE4ZZ 
 04LF0CZ 04LF0DZ 04LF0ZZ 04LF3CZ 04LF3DZ 04LF3ZZ 04LF4CZ 04LF4DZ 04LF4ZZ 04LY 04V1 04V2 04V3 04V5 04V6 04V7 04V8 
 04VB 04VE 04VF 04VY 07NP0 07NP4 07SP 0D110 0D114 0D120 0D124 0D130 0D134 0D150 0D154 0D160 0D164 0D18074 
 0D18078 0D1807H 0D1807K 0D1807L 0D1807M 0D1807N 0D1807P 0D180J4 0D180J8 0D180JH 0D180JK 0D180JL 0D180JM 0D180JN 
 0D180JP 0D180K4 0D180K8 0D180KH 0D180KK 0D180KL 0D180KM 0D180KN 0D180KP 0D180Z4 0D180Z8 0D180ZH 0D180ZK 0D180ZL 
 0D180ZM 0D180ZN 0D180ZP 0D18474 0D18478 0D1847H 0D1847K 0D1847L 0D1847M 0D1847N 0D1847P 0D184J4 0D184J8 0D184JH 
 0D184JK 0D184JL 0D184JM 0D184JN 0D184JP 0D184K4 0D184K8 0D184KH 0D184KK 0D184KL 0D184KM 0D184KN 0D184KP 0D184Z4 
 0D184Z8 0D184ZH 0D184ZK 0D184ZL 0D184ZM 0D184ZN 0D184ZP 0D190 0D194 0D1A074 0D1A07A 0D1A07B 0D1A07H 0D1A07K 
 0D1A07L 0D1A07M 0D1A07N 0D1A07P 0D1A0J4 0D1A0JA 0D1A0JB 0D1A0JH 0D1A0JK 0D1A0JL 0D1A0JM 0D1A0JN 0D1A0JP 0D1A0K4 
 0D1A0KA 0D1A0KB 0D1A0KH 0D1A0KK 0D1A0KL 0D1A0KM 0D1A0KN 0D1A0KP 0D1A0Z4 0D1A0ZA 0D1A0ZB 0D1A0ZH 0D1A0ZK 0D1A0ZL 
 0D1A0ZM 0D1A0ZN 0D1A0ZP 0D1A474 0D1A47A 0D1A47B 0D1A47H 0D1A47K 0D1A47L 0D1A47M 0D1A47N 0D1A47P 0D1A4J4 0D1A4JA 
 0D1A4JB 0D1A4JH 0D1A4JK 0D1A4JL 0D1A4JM 0D1A4JN 0D1A4JP 0D1A4K4 0D1A4KA 0D1A4KB 0D1A4KH 0D1A4KK 0D1A4KL 0D1A4KM 
 0D1A4KN 0D1A4KP 0D1A4Z4 0D1A4ZA 0D1A4ZB 0D1A4ZH 0D1A4ZK 0D1A4ZL 0D1A4ZM 0D1A4ZN 0D1A4ZP 0D1B074 0D1B07B 0D1B07H 
 0D1B07K 0D1B07L 0D1B07M 0D1B07N 0D1B07P 0D1B0J4 0D1B0JB 0D1B0JH 0D1B0JK 0D1B0JL 0D1B0JM 0D1B0JN 0D1B0JP 0D1B0K4 
 0D1B0KB 0D1B0KH 0D1B0KK 0D1B0KL 0D1B0KM 0D1B0KN 0D1B0KP 0D1B0Z4 0D1B0ZB 0D1B0ZH 0D1B0ZK 0D1B0ZL 0D1B0ZM 0D1B0ZN 
 0D1B0ZP 0D1B474 0D1B47B 0D1B47H 0D1B47K 0D1B47L 0D1B47M 0D1B47N 0D1B47P 0D1B4J4 0D1B4JB 0D1B4JH 0D1B4JK 0D1B4JL 
 0D1B4JM 0D1B4JN 0D1B4JP 0D1B4K4 0D1B4KB 0D1B4KH 0D1B4KK 0D1B4KL 0D1B4KM 0D1B4KN 0D1B4KP 0D1B4Z4 0D1B4ZB 0D1B4ZH 
 0D1B4ZK 0D1B4ZL 0D1B4ZM 0D1B4ZN 0D1B4ZP 0D1E0 0D1E4 0D1H0 0D1H4 0D1K0 0D1K4 0D1L0 0D1L4 0D1M0 0D1M4 0D1N0 0D1N4 
 0D530ZZ 0D534ZZ 0D540ZZ 0D544ZZ 0D560ZZ 0D564ZZ 0D570ZZ 0D574ZZ 0D580ZZ 0D584ZZ 0D590ZZ 0D594ZZ 0D5A0ZZ 0D5A4ZZ 
 0D5B0ZZ 0D5B4ZZ 0D5C0ZZ 0D5C4ZZ 0D5E0ZZ 0D5E4ZZ 0D5F0ZZ 0D5F4ZZ 0D5G0ZZ 0D5G4ZZ 0D5H0ZZ 0D5H4ZZ 0D5J0ZZ 0D5J4ZZ 
 0D5K0ZZ 0D5K4ZZ 0D5L0ZZ 0D5L4ZZ 0D5M0ZZ 0D5M4ZZ 0D5N0ZZ 0D5N4ZZ 0D5P0ZZ 0D5P4ZZ 0D5S0 0D5S4 0D5T0 0D5T4 0D5U0 
 0D5U4 0D5V0 0D5V4 0D5W0 0D5W4 0D940 0D944 0D960 0D964 0D970 0D974 0D980 0D984 0D990 0D994 0D9A0 0D9A4 0D9B0 
 0D9B4 0D9C0 0D9C4 0D9E0 0D9E4 0D9F0 0D9F4 0D9G0 0D9G4 0D9H0 0D9H4 0D9J0 0D9J4 0D9K0 0D9K4 0D9L0 0D9L4 0D9M0 
 0D9M4 0D9N0 0D9N4 0D9P0 0D9P4 0D9S 0D9T 0D9U 0D9V 0D9W 0DB30 0DB34 0DB40 0DB44 0DB50 0DB54 0DB60 0DB64 0DB70 
 0DB74 0DB80 0DB84 0DB90 0DB94 0DBA0 0DBA4 0DBB0 0DBB4 0DBC0 0DBC4 0DBE0 0DBE4 0DBF0 0DBF4 0DBG0 0DBG4 0DBH0 
 0DBH4 0DBJ0 0DBJ4 0DBK0 0DBK4 0DBL0 0DBL4 0DBM0 0DBM4 0DBN0 0DBN4 0DBP0 0DBP4 0DBS0 0DBS4 0DBT0 0DBT4 0DBU0 
 0DBU4 0DBV0 0DBV4 0DBW0 0DBW4 0DH68D 0DH88D 0DH98D 0DHA8D 0DHB8D 0DHE8D 0DHP8D 0DJ00 0DJ04 0DJ60 0DJ64 0DJD0 
 0DJD4 0DJU0 0DJU4 0DJV0 0DJV4 0DL40 0DL44 0DL60 0DL64 0DL70 0DL74 0DL80 0DL84 0DL90 0DL94 0DLA0 0DLA4 0DLB0 
 0DLB4 0DLC0 0DLC4 0DLE0 0DLE4 0DLF0 0DLF4 0DLG0 0DLG4 0DLH0 0DLH4 0DLK0 0DLK4 0DLL0 0DLL4 0DLM0 0DLM4 0DLN0 
 0DLN4 0DLP0 0DLP4 0DN40 0DN44 0DN60 0DN64 0DN70 0DN74 0DN80 0DN84 0DN90 0DN94 0DNA0 0DNA4 0DNB0 0DNB4 0DNC0 
 0DNC4 0DNE0 0DNE4 0DNF0 0DNF4 0DNG0 0DNG4 0DNH0 0DNH4 0DNJ0 0DNJ4 0DNK0 0DNK4 0DNL0 0DNL4 0DNM0 0DNM4 0DNN0 
 0DNN4 0DNP0 0DNP4 0DNS0 0DNS4 0DNT0 0DNT4 0DNU0 0DNU4 0DNV0 0DNV4 0DNW0 0DNW4 0DQ40 0DQ43 0DQ44 0DQ48 0DQ60 
 0DQ63 0DQ64 0DQ68 0DQ70 0DQ73 0DQ74 0DQ78 0DQ80 0DQ83 0DQ84 0DQ88 0DQ90 0DQ93 0DQ94 0DQ98 0DQA0 0DQA3 0DQA4 
 0DQA8 0DQB0 0DQB3 0DQB4 0DQB8 0DQC0 0DQC3 0DQC4 0DQC8 0DQE0 0DQE3 0DQE4 0DQE8 0DQF0 0DQF3 0DQF4 0DQF8 0DQG0 
 0DQG3 0DQG4 0DQG8 0DQH0 0DQH3 0DQH4 0DQH8 0DQJ0 0DQJ3 0DQJ4 0DQJ8 0DQK0 0DQK3 0DQK4 0DQK8 0DQL0 0DQL3 0DQL4 
 0DQL8 0DQM0 0DQM3 0DQM4 0DQM8 0DQN0 0DQN3 0DQN4 0DQN8 0DQP0 0DQP3 0DQP4 0DQP8 0DQS 0DQT 0DQU 0DQV 0DQW 0DS60 
 0DS64 0DS80 0DS84 0DS90 0DS94 0DSA0 0DSA4 0DSB0 0DSB4 0DSE0 0DSE4 0DSH0 0DSH4 0DSK0 0DSK4 0DSL0 0DSL4 0DSM0 
 0DSM4 0DSN0 0DSN4 0DSP0 0DSP4 0DT30 0DT34 0DT40 0DT44 0DT50 0DT54 0DT60 0DT64 0DT70 0DT74 0DT80 0DT84 0DT90 
 0DT94 0DTA0 0DTA4 0DTB0 0DTB4 0DTC0 0DTC4 0DTE0 0DTE4 0DTF0 0DTF4 0DTG0 0DTG4 0DTH0 0DTH4 0DTJ0 0DTJ4 0DTK0 
 0DTK4 0DTL0 0DTL4 0DTM0 0DTM4 0DTN0 0DTN4 0DTP0 0DTP4 0DU40 0DU44 0DU60 0DU64 0DU70 0DU74 0DU80 0DU84 0DU90 
 0DU94 0DUA0 0DUA4 0DUB0 0DUB4 0DUC0 0DUC4 0DUE0 0DUE4 0DUF0 0DUF4 0DUG0 0DUG4 0DUH0 0DUH4 0DUK0 0DUK4 0DUL0 
 0DUL4 0DUM0 0DUM4 0DUN0 0DUN4 0DUP0 0DUP4 0DUS 0DUT 0DUU 0DUV 0DUW 0F14 0F15 0F16 0F17 0F18 0F190 0F194 0F1D 
 0F1F 0F1G 0F500ZF 0F500ZZ 0F504ZF 0F504ZZ 0F510ZF 0F510ZZ 0F514ZF 0F514ZZ 0F520ZF 0F520ZZ 0F524ZF 0F524ZZ 
 0F540ZZ 0F544ZZ 0F550ZZ 0F554ZZ 0F560ZZ 0F564ZZ 0F570ZZ 0F574ZZ 0F580ZZ 0F584ZZ 0F590ZZ 0F594ZZ 0F5C0ZZ 0F5C4ZZ 
 0F5D0ZZ 0F5D4ZZ 0F5F0ZZ 0F5F4ZZ 0F5G0ZF 0F5G0ZZ 0F5G4ZF 0F5G4ZZ 0F90 0F91 0F92 0F940 0F944 0F950 0F953 0F954 
 0F9580Z 0F958Z 0F960 0F963 0F964 0F9680Z 0F968Z 0F970 0F973 0F974 0F9780Z 0F978Z 0F980 0F984 0F990 0F993 0F994 
 0F9980Z 0F998Z 0F9C0 0F9C3 0F9C4 0F9C80Z 0F9C8Z 0F9D0 0F9D3 0F9D4 0F9D80Z 0F9D8Z 0F9F0 0F9F3 0F9F4 0F9F80Z 
 0F9F8Z 0F9G0 0F9G3 0F9G4 0F9G80Z 0F9G8Z 0FB00 0FB04 0FB10 0FB14 0FB20 0FB24 0FB50 0FB54 0FB60 0FB64 0FB70 0FB74 
 0FB80 0FB84 0FB90 0FB94 0FBC0 0FBC4 0FBD0 0FBD4 0FBF0 0FBF4 0FBG0 0FBG4 0FJ00 0FJ04 0FJ40 0FJ44 0FJB0 0FJB4 
 0FJD0 0FJD4 0FJG0 0FJG4 0FL50 0FL54 0FL60 0FL64 0FL70 0FL74 0FL80 0FL84 0FL90 0FL94 0FLC0 0FLC4 0FLD0 0FLD4 
 0FLF0 0FLF4 0FM5 0FM6 0FM7 0FM9 0FQ0 0FQ1 0FQ2 0FQ4 0FQ50 0FQ53 0FQ54 0FQ58 0FQ60 0FQ63 0FQ64 0FQ68 0FQ70 0FQ73 
 0FQ74 0FQ78 0FQ80 0FQ83 0FQ84 0FQ88 0FQ90 0FQ93 0FQ94 0FQ98 0FQC0 0FQC3 0FQC4 0FQC8 0FQD0 0FQD3 0FQD4 0FQD8 
 0FQF0 0FQF3 0FQF4 0FQF8 0FQG 0FR50 0FR54 0FR60 0FR64 0FR70 0FR74 0FR90 0FR94 0FRD0 0FRD4 0FRF0 0FRF4 0FS0 0FSG 
 0FT50 0FT54 0FT60 0FT64 0FT70 0FT74 0FT80 0FT84 0FT90 0FT94 0FTC0 0FTC4 0FTD0 0FTD4 0FTF0 0FTF4 0FTG 0FU50 
 0FU53 0FU54 0FU60 0FU63 0FU64 0FU70 0FU73 0FU74 0FU80 0FU83 0FU84 0FU90 0FU93 0FU94 0FUC0 0FUC3 0FUC4 0FUD0 
 0FUD3 0FUD4 0FUF0 0FUF3 0FUF4 0UN00 0UN04 0UN10 0UN14 0UN20 0UN24 0UN50 0UN54 0UN60 0UN64 0UN70 0UN74 0UN90 
 0UN94 0W3G 0W3H 0W3J 0W3P 0W9F 0W9G 0W9H 0W9J0 0W9J3 0W9J4 0WBF0 0WBF4 0WBFXZX 0WBFXZZ 0WBH0 0WBH4 0WCG0 0WCG4 
 0WCJ0 0WCJ4 0WJG0 0WJG4 0WJH0 0WJH4 0WJJ0 0WJJ4 0WJP0 0WJP4 0WQFXZ2 0Y950 0Y954 0Y960 0Y964 0YB50 0YB54 0YB60 
 0YB64 0YB70ZZ 0YB74ZZ 0YB80ZZ 0YB84ZZ 0YJ50 0YJ54 0YJ60 0YJ64 0YJA0 0YJA4 0YQ50 0YQ53 0YQ54 0YQ60 0YQ63 0YQ64 
 0YQ70 0YQ73 0YQ74 0YQ80 0YQ83 0YQ84 0YQA0 0YQA3 0YQA4 0YQE0 0YQE3 0YQE4 '

// GU15D
// codes: icd-10-cm
define "Genitourinary Organ Injuries":
  {
    'N9971', 'N9972'
  }

// GU15P
define "Genitourinary Organ Repairs":
  ' 04590 04594 045A0 045A4 045E0 045E4 045F0 045F4 04L9 04LA 04LE0CT 04LE0CZ 04LE0DT 04LE0DZ 04LE0ZT 04LE0ZZ 
 04LE3CT 04LE3CZ 04LE3DT 04LE3DZ 04LE3ZT 04LE3ZZ 04LE4CT 04LE4CZ 04LE4DT 04LE4DZ 04LE4ZT 04LE4ZZ 04LF0CU 04LF0CZ 
 04LF0DU 04LF0DZ 04LF0ZU 04LF0ZZ 04LF3CU 04LF3CZ 04LF3DU 04LF3DZ 04LF3ZU 04LF3ZZ 04LF4CU 04LF4CZ 04LF4DU 04LF4DZ 
 04LF4ZU 04LF4ZZ 04LY 04V9 04VA 04VE 04VF 04VY 07NP0 07NP4 07SP 0D5W0 0D5W4 0D9W 0DS80 0DS84 0DSA0 0DSA4 0DSB0 
 0DSB4 0DSE0 0DSE4 0DSH0 0DSH4 0DSK0 0DSK4 0DSL0 0DSL4 0DSM0 0DSM4 0DSN0 0DSN4 0DSP0 0DSP4 0GS2 0GS3 0T1 0T500 
 0T504 0T510 0T514 0T530 0T534 0T540 0T544 0T560 0T564 0T570 0T574 0T5B0 0T5B4 0T900 0T903 0T904 0T908 0T910 
 0T913 0T914 0T918 0T930 0T933 0T934 0T938 0T940 0T943 0T944 0T948 0T960 0T963 0T964 0T968 0T970 0T973 0T974 
 0T978 0T980 0T983 0T984 0T988 0T9B0 0T9B4 0TB00 0TB04 0TB10 0TB14 0TB30 0TB34 0TB40 0TB44 0TB60 0TB64 0TB70 
 0TB74 0TBB0 0TBB4 0TCB0 0TCB4 0TJ50 0TJ54 0TJ90 0TJ94 0TJB0 0TJB4 0TL30 0TL34 0TL40 0TL44 0TL60 0TL64 0TL70 
 0TL74 0TLB0 0TLB4 0TM6 0TM7 0TM8 0TQ00 0TQ03 0TQ04 0TQ08 0TQ10 0TQ13 0TQ14 0TQ18 0TQ30 0TQ33 0TQ34 0TQ38 0TQ40 
 0TQ43 0TQ44 0TQ48 0TQ60 0TQ63 0TQ64 0TQ68 0TQ70 0TQ73 0TQ74 0TQ78 0TQB0 0TQB3 0TQB4 0TQB8 0TR30 0TR34 0TR40 
 0TR44 0TR60 0TR64 0TR70 0TR74 0TS0 0TS1 0TS2 0TS6 0TS7 0TS8 0TT00ZZ 0TT04 0TT10ZZ 0TT14 0TT30 0TT34 0TT40 0TT44 
 0TT60 0TT64 0TT70 0TT74 0TU30 0TU34 0TU40 0TU44 0TU60 0TU64 0TU70 0TU74 0TUB0 0TUB4 0U1 0U500 0U504 0U510 0U514 
 0U520 0U524 0U540 0U544 0U550 0U554 0U560 0U564 0U570 0U574 0U590 0U594 0U5B0 0U5B4 0U5C0 0U5C4 0U5G0 0U5G4 
 0U900 0U903 0U904 0U910 0U913 0U914 0U920 0U923 0U924 0U940 0U944 0U950 0U954 0U960 0U964 0U970 0U974 0U990 
 0U994 0U9C0 0U9C4 0U9G0 0U9G4 0UB00 0UB04 0UB10 0UB14 0UB20 0UB24 0UB40 0UB44 0UB50 0UB54 0UB60 0UB64 0UB70 
 0UB74 0UB90 0UB94 0UBC0 0UBC4 0UBG0 0UBG4 0UJ30 0UJ34 0UJ80 0UJ84 0UJD0 0UJD4 0UJH0 0UJH4 0UN00 0UN04 0UN10 
 0UN14 0UN20 0UN24 0UN50 0UN54 0UN60 0UN64 0UN70 0UN74 0UN90 0UN94 0UQ0 0UQ1 0UQ2 0UQ4 0UQ50 0UQ53 0UQ54 0UQ58 
 0UQ60 0UQ63 0UQ64 0UQ68 0UQ70 0UQ73 0UQ74 0UQ78 0UQ90 0UQ93 0UQ94 0UQ98 0UQC0 0UQC3 0UQC4 0UQC8 0UQG0 0UQG4 
 0UT00 0UT04 0UT10 0UT14 0UT20 0UT24 0UT40 0UT44 0UT50 0UT54 0UT60 0UT64 0UT70 0UT74 0UT9 0UTC0 0UTC4 0UU4 0UU50 
 0UU54 0UU60 0UU64 0UU70 0UU74 0UUG0 0UUG4 0V500ZZ 0V504ZZ 0V510 0V514 0V520 0V524 0V530 0V534 0V900 0V903 0V904 
 0V91 0V92 0V93 0VB00 0VB04 0VB10 0VB14 0VB20 0VB24 0VB30 0VB34 0VJ40 0VJ44 0VQ00 0VQ03 0VQ04 0VQ08 0VQ1 0VQ2 
 0VQ3 0VT00ZZ 0VT04ZZ 0VT07ZZ 0VT08ZZ 0VT1 0VT2 0VT3 0VU10 0VU14 0VU20 0VU24 0VU30 0VU34 0W3G 0W3H 0W3J 0W3R 
 0W9F 0W9G 0W9H 0W9J0 0W9J3 0W9J4 0WBF0 0WBF4 0WBFXZX 0WBFXZZ 0WBH0 0WBH4 0WCG0 0WCG4 0WCJ0 0WCJ4 0WCR0 0WCR4 
 0WJG0 0WJG4 0WJH0 0WJH4 0WJJ0 0WJJ4 0WJR0 0WJR4 0Y950 0Y954 0Y960 0Y964 0YB50 0YB54 0YB60 0YB64 0YB70ZZ 0YB74ZZ 
 0YB80ZZ 0YB84ZZ 0YJ50 0YJ54 0YJ60 0YJ64 0YJA0 0YJA4 '
