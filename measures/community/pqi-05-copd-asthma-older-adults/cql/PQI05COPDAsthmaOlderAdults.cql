library PQI05COPDAsthmaOlderAdults version '0.1.0'

// Hospital discharges are read from inpatient claims as ExplanationOfBenefit, in the shape of the
// CARIN Blue Button Inpatient Institutional profile. QI-Core has no profile for that type.
using FHIR version '4.0.1'

include FHIRHelpers version '4.4.000' called FHIRHelpers

codesystem "ICD10CM": 'http://hl7.org/fhir/sid/icd-10-cm'
codesystem "ICD10PCS": 'http://www.cms.gov/Medicare/Coding/ICD10'
codesystem "ClaimType": 'http://terminology.hl7.org/CodeSystem/claim-type'
codesystem "DiagnosisType": 'http://terminology.hl7.org/CodeSystem/ex-diagnosistype'
codesystem "C4BBInstitutionalClaimSubType": 'http://hl7.org/fhir/us/carin-bb/CodeSystem/C4BBInstitutionalClaimSubType'
codesystem "C4BBSupportingInfoType": 'http://hl7.org/fhir/us/carin-bb/CodeSystem/C4BBSupportingInfoType'
codesystem "NUBCPointOfOrigin": 'https://www.nubc.org/CodeSystem/PointOfOrigin'
codesystem "NUBCDischargeStatus": 'https://www.nubc.org/CodeSystem/PatDischargeStatus'
codesystem "NUBCTypeOfBill": 'https://www.nubc.org/CodeSystem/TypeOfBill'
codesystem "MSDRG": 'https://www.cms.gov/Medicare/Medicare-Fee-for-Service-Payment/AcuteInpatientPPS/MS-DRG-Classifications-and-Software'

code "Institutional claim": 'institutional' from "ClaimType"
code "Inpatient claim": 'inpatient' from "C4BBInstitutionalClaimSubType"
code "Principal diagnosis": 'principal' from "DiagnosisType"
code "Admitting diagnosis": 'admitting' from "DiagnosisType"
code "Admission period": 'admissionperiod' from "C4BBSupportingInfoType"
code "Point of origin": 'pointoforigin' from "C4BBSupportingInfoType"
code "Discharge status": 'discharge-status' from "C4BBSupportingInfoType"
code "Type of bill": 'typeofbill' from "C4BBSupportingInfoType"
code "Diagnosis related group": 'drg' from "C4BBSupportingInfoType"

code "Still a patient": '30' from "NUBCDischargeStatus"

// Hospital inpatient type of bill, written with or without a leading zero. The last digit says
// what part of the stay the bill covers.
code "0111 Admit through discharge": '0111' from "NUBCTypeOfBill"
code "111 Admit through discharge": '111' from "NUBCTypeOfBill"
code "0114 Interim, last claim": '0114' from "NUBCTypeOfBill"
code "114 Interim, last claim": '114' from "NUBCTypeOfBill"
code "0112 Interim, first claim": '0112' from "NUBCTypeOfBill"
code "112 Interim, first claim": '112' from "NUBCTypeOfBill"
code "0113 Interim, continuing claim": '0113' from "NUBCTypeOfBill"
code "113 Interim, continuing claim": '113' from "NUBCTypeOfBill"
code "0118 Void of a prior claim": '0118' from "NUBCTypeOfBill"
code "118 Void of a prior claim": '118' from "NUBCTypeOfBill"
concept "Bill that ends with the discharge": {
  "0111 Admit through discharge",
  "111 Admit through discharge",
  "0114 Interim, last claim",
  "114 Interim, last claim"
}
concept "Interim bill before discharge or voided bill": {
  "0112 Interim, first claim",
  "112 Interim, first claim",
  "0113 Interim, continuing claim",
  "113 Interim, continuing claim",
  "0118 Void of a prior claim",
  "118 Void of a prior claim"
}

code "Ungroupable DRG": '999' from "MSDRG"

// Appendix A of the specification, for patients who are not newborns.
code "From a different hospital": '4' from "NUBCPointOfOrigin"
code "From a nursing or intermediate care facility": '5' from "NUBCPointOfOrigin"
code "From another health care facility": '6' from "NUBCPointOfOrigin"
code "From a hospice facility": 'F' from "NUBCPointOfOrigin"
concept "Transfer from another institution": {
  "From a different hospital",
  "From a nursing or intermediate care facility",
  "From another health care facility",
  "From a hospice facility"
}

// Code list ACCOPDD in the specification.
code "J41.0 Simple chronic bronchitis": 'J41.0' from "ICD10CM"
code "J41.1 Mucopurulent chronic bronchitis": 'J41.1' from "ICD10CM"
code "J41.8 Mixed simple and mucopurulent chronic bronchitis": 'J41.8' from "ICD10CM"
code "J42 Unspecified chronic bronchitis": 'J42' from "ICD10CM"
code "J43.0 Unilateral pulmonary emphysema [macleod's syndrome]": 'J43.0' from "ICD10CM"
code "J43.1 Panlobular emphysema": 'J43.1' from "ICD10CM"
code "J43.2 Centrilobular emphysema": 'J43.2' from "ICD10CM"
code "J43.8 Other emphysema": 'J43.8' from "ICD10CM"
code "J43.9 Emphysema, unspecified": 'J43.9' from "ICD10CM"
code "J44.0 Chronic obstructive pulmonary disease with (acute) lower respiratory infection": 'J44.0' from "ICD10CM"
code "J44.1 Chronic obstructive pulmonary disease with (acute) exacerbation": 'J44.1' from "ICD10CM"
code "J44.9 Chronic obstructive pulmonary disease, unspecified": 'J44.9' from "ICD10CM"
code "J47.0 Bronchiectasis with acute lower respiratory infection": 'J47.0' from "ICD10CM"
code "J47.1 Bronchiectasis with (acute) exacerbation": 'J47.1' from "ICD10CM"
code "J47.9 Bronchiectasis, uncomplicated": 'J47.9' from "ICD10CM"
concept "Chronic obstructive pulmonary disease": {
  "J41.0 Simple chronic bronchitis",
  "J41.1 Mucopurulent chronic bronchitis",
  "J41.8 Mixed simple and mucopurulent chronic bronchitis",
  "J42 Unspecified chronic bronchitis",
  "J43.0 Unilateral pulmonary emphysema [macleod's syndrome]",
  "J43.1 Panlobular emphysema",
  "J43.2 Centrilobular emphysema",
  "J43.8 Other emphysema",
  "J43.9 Emphysema, unspecified",
  "J44.0 Chronic obstructive pulmonary disease with (acute) lower respiratory infection",
  "J44.1 Chronic obstructive pulmonary disease with (acute) exacerbation",
  "J44.9 Chronic obstructive pulmonary disease, unspecified",
  "J47.0 Bronchiectasis with acute lower respiratory infection",
  "J47.1 Bronchiectasis with (acute) exacerbation",
  "J47.9 Bronchiectasis, uncomplicated"
}

// Code list ACSASTD in the specification.
code "J45.21 Mild intermittent asthma with (acute) exacerbation": 'J45.21' from "ICD10CM"
code "J45.22 Mild intermittent asthma with status asthmaticus": 'J45.22' from "ICD10CM"
code "J45.31 Mild persistent asthma with (acute) exacerbation": 'J45.31' from "ICD10CM"
code "J45.32 Mild persistent asthma with status asthmaticus": 'J45.32' from "ICD10CM"
code "J45.41 Moderate persistent asthma with (acute) exacerbation": 'J45.41' from "ICD10CM"
code "J45.42 Moderate persistent asthma with status asthmaticus": 'J45.42' from "ICD10CM"
code "J45.51 Severe persistent asthma with (acute) exacerbation": 'J45.51' from "ICD10CM"
code "J45.52 Severe persistent asthma with status asthmaticus": 'J45.52' from "ICD10CM"
code "J45.901 Unspecified asthma with (acute) exacerbation": 'J45.901' from "ICD10CM"
code "J45.902 Unspecified asthma with status asthmaticus": 'J45.902' from "ICD10CM"
code "J45.990 Exercise induced bronchospasm": 'J45.990' from "ICD10CM"
code "J45.991 Cough variant asthma": 'J45.991' from "ICD10CM"
code "J45.998 Other asthma": 'J45.998' from "ICD10CM"
concept "Asthma": {
  "J45.21 Mild intermittent asthma with (acute) exacerbation",
  "J45.22 Mild intermittent asthma with status asthmaticus",
  "J45.31 Mild persistent asthma with (acute) exacerbation",
  "J45.32 Mild persistent asthma with status asthmaticus",
  "J45.41 Moderate persistent asthma with (acute) exacerbation",
  "J45.42 Moderate persistent asthma with status asthmaticus",
  "J45.51 Severe persistent asthma with (acute) exacerbation",
  "J45.52 Severe persistent asthma with status asthmaticus",
  "J45.901 Unspecified asthma with (acute) exacerbation",
  "J45.902 Unspecified asthma with status asthmaticus",
  "J45.990 Exercise induced bronchospasm",
  "J45.991 Cough variant asthma",
  "J45.998 Other asthma"
}

// Code list RESPAN in the specification.
code "E84.0 Cystic fibrosis with pulmonary manifestations": 'E84.0' from "ICD10CM"
code "E84.11 Meconium ileus in cystic fibrosis": 'E84.11' from "ICD10CM"
code "E84.19 Cystic fibrosis with other intestinal manifestations": 'E84.19' from "ICD10CM"
code "E84.8 Cystic fibrosis with other manifestations": 'E84.8' from "ICD10CM"
code "E84.9 Cystic fibrosis, unspecified": 'E84.9' from "ICD10CM"
code "J84.83 Surfactant mutations of the lung": 'J84.83' from "ICD10CM"
code "J84.841 Neuroendocrine cell hyperplasia of infancy": 'J84.841' from "ICD10CM"
code "J84.842 Pulmonary interstitial glycogenosis": 'J84.842' from "ICD10CM"
code "J84.843 Alveolar capillary dysplasia with vein misalignment": 'J84.843' from "ICD10CM"
code "J84.848 Other interstitial lung diseases of childhood": 'J84.848' from "ICD10CM"
code "P27.0 Wilson-Mikity syndrome": 'P27.0' from "ICD10CM"
code "P27.1 Bronchopulmonary dysplasia originating in the perinatal period": 'P27.1' from "ICD10CM"
code "P27.8 Other chronic respiratory diseases originating in the perinatal period": 'P27.8' from "ICD10CM"
code "P27.9 Unspecified chronic respiratory disease originating in the perinatal period": 'P27.9' from "ICD10CM"
code "Q25.4 Other congenital malformations of aorta": 'Q25.4' from "ICD10CM"
code "Q25.45 Double aortic arch": 'Q25.45' from "ICD10CM"
code "Q25.47 Right aortic arch": 'Q25.47' from "ICD10CM"
code "Q25.48 Anomalous origin of subclavian artery": 'Q25.48' from "ICD10CM"
code "Q31.1 Congenital subglottic stenosis": 'Q31.1' from "ICD10CM"
code "Q31.2 Laryngeal hypoplasia": 'Q31.2' from "ICD10CM"
code "Q31.3 Laryngocele": 'Q31.3' from "ICD10CM"
code "Q31.5 Congenital laryngomalacia": 'Q31.5' from "ICD10CM"
code "Q31.8 Other congenital malformations of larynx": 'Q31.8' from "ICD10CM"
code "Q31.9 Congenital malformation of larynx, unspecified": 'Q31.9' from "ICD10CM"
code "Q32.0 Congenital tracheomalacia": 'Q32.0' from "ICD10CM"
code "Q32.1 Other congenital malformations of trachea": 'Q32.1' from "ICD10CM"
code "Q32.2 Congenital bronchomalacia": 'Q32.2' from "ICD10CM"
code "Q32.3 Congenital stenosis of bronchus": 'Q32.3' from "ICD10CM"
code "Q32.4 Other congenital malformations of bronchus": 'Q32.4' from "ICD10CM"
code "Q33.0 Congenital cystic lung": 'Q33.0' from "ICD10CM"
code "Q33.1 Accessory lobe of lung": 'Q33.1' from "ICD10CM"
code "Q33.2 Sequestration of lung": 'Q33.2' from "ICD10CM"
code "Q33.3 Agenesis of lung": 'Q33.3' from "ICD10CM"
code "Q33.4 Congenital bronchiectasis": 'Q33.4' from "ICD10CM"
code "Q33.5 Ectopic tissue in lung": 'Q33.5' from "ICD10CM"
code "Q33.6 Congenital hypoplasia and dysplasia of lung": 'Q33.6' from "ICD10CM"
code "Q33.8 Other congenital malformations of lung": 'Q33.8' from "ICD10CM"
code "Q33.9 Congenital malformation of lung, unspecified": 'Q33.9' from "ICD10CM"
code "Q34.0 Anomaly of pleura": 'Q34.0' from "ICD10CM"
code "Q34.1 Congenital cyst of mediastinum": 'Q34.1' from "ICD10CM"
code "Q34.8 Other specified congenital malformations of respiratory system": 'Q34.8' from "ICD10CM"
code "Q34.9 Congenital malformation of respiratory system, unspecified": 'Q34.9' from "ICD10CM"
code "Q39.0 Atresia of esophagus without fistula": 'Q39.0' from "ICD10CM"
code "Q39.1 Atresia of esophagus with tracheo-esophageal fistula": 'Q39.1' from "ICD10CM"
code "Q39.2 Congenital tracheo-esophageal fistula without atresia": 'Q39.2' from "ICD10CM"
code "Q39.3 Congenital stenosis and stricture of esophagus": 'Q39.3' from "ICD10CM"
code "Q39.4 Esophageal web": 'Q39.4' from "ICD10CM"
code "Q89.3 Situs inversus": 'Q89.3' from "ICD10CM"
concept "Cystic fibrosis or respiratory system anomaly": {
  "E84.0 Cystic fibrosis with pulmonary manifestations",
  "E84.11 Meconium ileus in cystic fibrosis",
  "E84.19 Cystic fibrosis with other intestinal manifestations",
  "E84.8 Cystic fibrosis with other manifestations",
  "E84.9 Cystic fibrosis, unspecified",
  "J84.83 Surfactant mutations of the lung",
  "J84.841 Neuroendocrine cell hyperplasia of infancy",
  "J84.842 Pulmonary interstitial glycogenosis",
  "J84.843 Alveolar capillary dysplasia with vein misalignment",
  "J84.848 Other interstitial lung diseases of childhood",
  "P27.0 Wilson-Mikity syndrome",
  "P27.1 Bronchopulmonary dysplasia originating in the perinatal period",
  "P27.8 Other chronic respiratory diseases originating in the perinatal period",
  "P27.9 Unspecified chronic respiratory disease originating in the perinatal period",
  "Q25.4 Other congenital malformations of aorta",
  "Q25.45 Double aortic arch",
  "Q25.47 Right aortic arch",
  "Q25.48 Anomalous origin of subclavian artery",
  "Q31.1 Congenital subglottic stenosis",
  "Q31.2 Laryngeal hypoplasia",
  "Q31.3 Laryngocele",
  "Q31.5 Congenital laryngomalacia",
  "Q31.8 Other congenital malformations of larynx",
  "Q31.9 Congenital malformation of larynx, unspecified",
  "Q32.0 Congenital tracheomalacia",
  "Q32.1 Other congenital malformations of trachea",
  "Q32.2 Congenital bronchomalacia",
  "Q32.3 Congenital stenosis of bronchus",
  "Q32.4 Other congenital malformations of bronchus",
  "Q33.0 Congenital cystic lung",
  "Q33.1 Accessory lobe of lung",
  "Q33.2 Sequestration of lung",
  "Q33.3 Agenesis of lung",
  "Q33.4 Congenital bronchiectasis",
  "Q33.5 Ectopic tissue in lung",
  "Q33.6 Congenital hypoplasia and dysplasia of lung",
  "Q33.8 Other congenital malformations of lung",
  "Q33.9 Congenital malformation of lung, unspecified",
  "Q34.0 Anomaly of pleura",
  "Q34.1 Congenital cyst of mediastinum",
  "Q34.8 Other specified congenital malformations of respiratory system",
  "Q34.9 Congenital malformation of respiratory system, unspecified",
  "Q39.0 Atresia of esophagus without fistula",
  "Q39.1 Atresia of esophagus with tracheo-esophageal fistula",
  "Q39.2 Congenital tracheo-esophageal fistula without atresia",
  "Q39.3 Congenital stenosis and stricture of esophagus",
  "Q39.4 Esophageal web",
  "Q89.3 Situs inversus"
}

// Code list EBVLUNGREDP in the specification.
code "0BBC0ZZ Excision of right upper lung lobe, open approach": '0BBC0ZZ' from "ICD10PCS"
code "0BBC4ZZ Excision of right upper lung lobe, percutaneous endoscopic approach": '0BBC4ZZ' from "ICD10PCS"
code "0BBD0ZZ Excision of right middle lung lobe, open approach": '0BBD0ZZ' from "ICD10PCS"
code "0BBD4ZZ Excision of right middle lung lobe, percutaneous endoscopic approach": '0BBD4ZZ' from "ICD10PCS"
code "0BBF0ZZ Excision of right lower lung lobe, open approach": '0BBF0ZZ' from "ICD10PCS"
code "0BBF4ZZ Excision of right lower lung lobe, percutaneous endoscopic approach": '0BBF4ZZ' from "ICD10PCS"
code "0BBG0ZZ Excision of left upper lung lobe, open approach": '0BBG0ZZ' from "ICD10PCS"
code "0BBG4ZZ Excision of left upper lung lobe, percutaneous endoscopic approach": '0BBG4ZZ' from "ICD10PCS"
code "0BBH0ZZ Excision of lung lingula, open approach": '0BBH0ZZ' from "ICD10PCS"
code "0BBH4ZZ Excision of lung lingula, percutaneous endoscopic approach": '0BBH4ZZ' from "ICD10PCS"
code "0BBJ0ZZ Excision of left lower lung lobe, open approach": '0BBJ0ZZ' from "ICD10PCS"
code "0BBJ4ZZ Excision of left lower lung lobe, percutaneous endoscopic approach": '0BBJ4ZZ' from "ICD10PCS"
code "0BH38GZ Insertion of endobronchial valve into right main bronchus, via natural or artificial opening endoscopic": '0BH38GZ' from "ICD10PCS"
code "0BH48GZ Insertion of endobronchial valve into right upper lobe bronchus, via natural or artificial opening endoscopic": '0BH48GZ' from "ICD10PCS"
code "0BH58GZ Insertion of endobronchial valve into right middle lobe bronchus, via natural or artificial opening endoscopic": '0BH58GZ' from "ICD10PCS"
code "0BH68GZ Insertion of endobronchial valve into right lower lobe bronchus, via natural or artificial opening endoscopic": '0BH68GZ' from "ICD10PCS"
code "0BH78GZ Insertion of endobronchial valve into left main bronchus, via natural or artificial opening endoscopic": '0BH78GZ' from "ICD10PCS"
code "0BH88GZ Insertion of endobronchial valve into left upper lobe bronchus, via natural or artificial opening endoscopic": '0BH88GZ' from "ICD10PCS"
code "0BH98GZ Insertion of endobronchial valve into lingula bronchus, via natural or artificial opening endoscopic": '0BH98GZ' from "ICD10PCS"
code "0BHB8GZ Insertion of endobronchial valve into left lower lobe bronchus, via natural or artificial opening endoscopic": '0BHB8GZ' from "ICD10PCS"
code "0BTC0ZZ Resection of right upper lung lobe, open approach": '0BTC0ZZ' from "ICD10PCS"
code "0BTC4ZZ Resection of right upper lung lobe, percutaneous endoscopic approach": '0BTC4ZZ' from "ICD10PCS"
code "0BTD0ZZ Resection of right middle lung lobe, open approach": '0BTD0ZZ' from "ICD10PCS"
code "0BTD4ZZ Resection of right middle lung lobe, percutaneous endoscopic approach": '0BTD4ZZ' from "ICD10PCS"
code "0BTF0ZZ Resection of right lower lung lobe, open approach": '0BTF0ZZ' from "ICD10PCS"
code "0BTF4ZZ Resection of right lower lung lobe, percutaneous endoscopic approach": '0BTF4ZZ' from "ICD10PCS"
code "0BTG0ZZ Resection of left upper lung lobe, open approach": '0BTG0ZZ' from "ICD10PCS"
code "0BTG4ZZ Resection of left upper lung lobe, percutaneous endoscopic approach": '0BTG4ZZ' from "ICD10PCS"
code "0BTH0ZZ Resection of lung lingula, open approach": '0BTH0ZZ' from "ICD10PCS"
code "0BTH4ZZ Resection of lung lingula, percutaneous endoscopic approach": '0BTH4ZZ' from "ICD10PCS"
code "0BTJ0ZZ Resection of left lower lung lobe, open approach": '0BTJ0ZZ' from "ICD10PCS"
code "0BTJ4ZZ Resection of left lower lung lobe, percutaneous endoscopic approach": '0BTJ4ZZ' from "ICD10PCS"
concept "Endobronchial valve or lung reduction procedure": {
  "0BBC0ZZ Excision of right upper lung lobe, open approach",
  "0BBC4ZZ Excision of right upper lung lobe, percutaneous endoscopic approach",
  "0BBD0ZZ Excision of right middle lung lobe, open approach",
  "0BBD4ZZ Excision of right middle lung lobe, percutaneous endoscopic approach",
  "0BBF0ZZ Excision of right lower lung lobe, open approach",
  "0BBF4ZZ Excision of right lower lung lobe, percutaneous endoscopic approach",
  "0BBG0ZZ Excision of left upper lung lobe, open approach",
  "0BBG4ZZ Excision of left upper lung lobe, percutaneous endoscopic approach",
  "0BBH0ZZ Excision of lung lingula, open approach",
  "0BBH4ZZ Excision of lung lingula, percutaneous endoscopic approach",
  "0BBJ0ZZ Excision of left lower lung lobe, open approach",
  "0BBJ4ZZ Excision of left lower lung lobe, percutaneous endoscopic approach",
  "0BH38GZ Insertion of endobronchial valve into right main bronchus, via natural or artificial opening endoscopic",
  "0BH48GZ Insertion of endobronchial valve into right upper lobe bronchus, via natural or artificial opening endoscopic",
  "0BH58GZ Insertion of endobronchial valve into right middle lobe bronchus, via natural or artificial opening endoscopic",
  "0BH68GZ Insertion of endobronchial valve into right lower lobe bronchus, via natural or artificial opening endoscopic",
  "0BH78GZ Insertion of endobronchial valve into left main bronchus, via natural or artificial opening endoscopic",
  "0BH88GZ Insertion of endobronchial valve into left upper lobe bronchus, via natural or artificial opening endoscopic",
  "0BH98GZ Insertion of endobronchial valve into lingula bronchus, via natural or artificial opening endoscopic",
  "0BHB8GZ Insertion of endobronchial valve into left lower lobe bronchus, via natural or artificial opening endoscopic",
  "0BTC0ZZ Resection of right upper lung lobe, open approach",
  "0BTC4ZZ Resection of right upper lung lobe, percutaneous endoscopic approach",
  "0BTD0ZZ Resection of right middle lung lobe, open approach",
  "0BTD4ZZ Resection of right middle lung lobe, percutaneous endoscopic approach",
  "0BTF0ZZ Resection of right lower lung lobe, open approach",
  "0BTF4ZZ Resection of right lower lung lobe, percutaneous endoscopic approach",
  "0BTG0ZZ Resection of left upper lung lobe, open approach",
  "0BTG4ZZ Resection of left upper lung lobe, percutaneous endoscopic approach",
  "0BTH0ZZ Resection of lung lingula, open approach",
  "0BTH4ZZ Resection of lung lingula, percutaneous endoscopic approach",
  "0BTJ0ZZ Resection of left lower lung lobe, open approach",
  "0BTJ4ZZ Resection of left lower lung lobe, percutaneous endoscopic approach"
}

parameter "Measurement Period" Interval<DateTime>

context Patient

// Each population is a list of claims, one for each hospital discharge.

// The discharges this patient adds to the numerator of the area rate. The denominator is a
// count of people, or of months enrolled, that comes from outside the patient's record.
define "Initial Population":
  "Numerator" except "Numerator Exclusions"

define "Numerator":
  "Hospital Discharges" Discharge
    where AgeInYearsAt("Admission Date"(Discharge)) >= 40
      and "Has Qualifying Principal Diagnosis"(Discharge)

define "Numerator Exclusions":
  "Numerator" Discharge
    where "Is Transfer In"(Discharge)
      or "Has Cystic Fibrosis Or Respiratory Anomaly"(Discharge)
      or "Has Excluded Procedure"(Discharge)
      or "Has Ungroupable DRG"(Discharge)
      or "Sex Is Missing"

// ---- Hospital discharges ----

define "Hospital Discharges":
  [ExplanationOfBenefit] Claim
    where Claim.status = 'active'
      and Claim.use = 'claim'
      and Claim.outcome = 'complete'
      and Claim.type ~ "Institutional claim"
      and Claim.subType ~ "Inpatient claim"
      and "Is Hospital Bill Or Unstated"(Claim)
      and not "Is Interim Or Voided Bill"(Claim)
      and not exists (Claim.supportingInfo Info where Info.category ~ "Discharge status" and Info.code ~ "Still a patient")
      and "Discharge Date"(Claim) in day of "Measurement Period Dates"

define "Measurement Period Dates":
  Interval[date from start of "Measurement Period", date from end of "Measurement Period"]

define function "Admission Date"(claim FHIR.ExplanationOfBenefit):
  date from Coalesce(
    First(claim.supportingInfo Info where Info.category ~ "Admission period" return (Info.timing as FHIR.Period)."start".value),
    claim.billablePeriod."start".value
  )

// The end of the admission period is the discharge date. An admission period with no end means no
// discharge yet, unless the claim says in another way that the patient left. Only then, or when the
// claim has no admission period at all, does the end of the billing period stand in for it.
define function "Discharge Date"(claim FHIR.ExplanationOfBenefit):
  date from Coalesce(
    First(claim.supportingInfo Info where Info.category ~ "Admission period" return (Info.timing as FHIR.Period)."end".value),
    if "Has Admission Period"(claim) and not "States A Discharge"(claim) then null
      else claim.billablePeriod."end".value
  )

define function "Has Admission Period"(claim FHIR.ExplanationOfBenefit):
  exists (claim.supportingInfo Info where Info.category ~ "Admission period")

// A discharge status other than 30, or a bill that by its type runs through the discharge.
define function "States A Discharge"(claim FHIR.ExplanationOfBenefit):
  exists (
    claim.supportingInfo Info
      where ( Info.category ~ "Discharge status"
              and exists (Info.code.coding Coding
                where Coding.system.value = 'https://www.nubc.org/CodeSystem/PatDischargeStatus'
                  and Coding.code.value != '30') )
        or ( Info.category ~ "Type of bill" and Info.code ~ "Bill that ends with the discharge" )
  )

define function "Is Interim Or Voided Bill"(claim FHIR.ExplanationOfBenefit):
  exists (
    claim.supportingInfo Info
      where Info.category ~ "Type of bill"
        and Info.code ~ "Interim bill before discharge or voided bill"
  )

// Skilled nursing claims are also inpatient institutional claims. Hospital inpatient bills are
// type 11x, written with or without a leading zero. "Is Interim Or Voided Bill" tests the last digit.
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

// ---- Numerator ----

define function "Has Qualifying Principal Diagnosis"(claim FHIR.ExplanationOfBenefit):
  exists (
    claim.diagnosis Diagnosis
      where exists (Diagnosis.type Type where Type ~ "Principal diagnosis")
        and ( (Diagnosis.diagnosis as FHIR.CodeableConcept) ~ "Chronic obstructive pulmonary disease"
              or (Diagnosis.diagnosis as FHIR.CodeableConcept) ~ "Asthma" )
  )

// ---- Numerator exclusions ----

define function "Is Transfer In"(claim FHIR.ExplanationOfBenefit):
  exists (
    claim.supportingInfo Info
      where Info.category ~ "Point of origin"
        and Info.code ~ "Transfer from another institution"
  )

define function "Has Ungroupable DRG"(claim FHIR.ExplanationOfBenefit):
  exists (
    claim.supportingInfo Info
      where Info.category ~ "Diagnosis related group"
        and Info.code ~ "Ungroupable DRG"
  )

define "Sex Is Missing":
  Patient.gender is null
    or not (Patient.gender.value in { 'male', 'female' })

// Any diagnosis on the discharge, in any position. A diagnosis marked only as admitting is not a
// discharge diagnosis.
define function "Has Cystic Fibrosis Or Respiratory Anomaly"(claim FHIR.ExplanationOfBenefit):
  exists (
    claim.diagnosis Diagnosis
      where (Diagnosis.diagnosis as FHIR.CodeableConcept) ~ "Cystic fibrosis or respiratory system anomaly"
        and ( not exists (Diagnosis.type)
            or exists (Diagnosis.type Type where not (Type ~ "Admitting diagnosis")) )
  )

define function "Has Excluded Procedure"(claim FHIR.ExplanationOfBenefit):
  exists (
    claim.procedure Procedure
      where (Procedure.procedure as FHIR.CodeableConcept) ~ "Endobronchial valve or lung reduction procedure"
  )
