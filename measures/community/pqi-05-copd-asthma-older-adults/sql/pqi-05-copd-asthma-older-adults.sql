/*
@name: PQI05COPDAsthmaOlderAdults
@title: PQI 05: Chronic Obstructive Pulmonary Disease (COPD) or Asthma in Older Adults Admission Rate
@description: One row for each patient with a discharge that counts. initial_population is the number of discharges.
@version: 0.1.0
@status: draft
*/
-- @param: measurement_period_start dateTime First moment of the measurement period, UTC
-- @param: measurement_period_end dateTime Last moment of the measurement period, UTC
-- @relatedDependency: http://openquality.us/ViewDefinition/pqi-05-copd-asthma-older-adults-patient as patient
-- @relatedDependency: http://openquality.us/ViewDefinition/pqi-05-copd-asthma-older-adults-claim as claim
-- @relatedDependency: http://openquality.us/ViewDefinition/pqi-05-copd-asthma-older-adults-claim_info as claim_info
-- @relatedDependency: http://openquality.us/ViewDefinition/pqi-05-copd-asthma-older-adults-claim_diagnosis as claim_diagnosis
-- @relatedDependency: http://openquality.us/ViewDefinition/pqi-05-copd-asthma-older-adults-claim_procedure as claim_procedure

-- ---- What the supporting information on a claim says ----

WITH claim_facts AS (
  SELECT claim_id,
         BOOL_OR(category_code = 'discharge-status' AND system = 'https://www.nubc.org/CodeSystem/PatDischargeStatus'
                 AND code = '30') AS is_still_a_patient,
         -- A discharge status other than 30, or a bill that by its type runs through the discharge:
         -- 0111 is admission through discharge, 0114 the last bill of a series.
         BOOL_OR((category_code = 'discharge-status' AND system = 'https://www.nubc.org/CodeSystem/PatDischargeStatus'
                  AND code <> '30')
                 OR (category_code = 'typeofbill' AND system = 'https://www.nubc.org/CodeSystem/TypeOfBill'
                     AND code IN ('0111', '111', '0114', '114'))) AS states_a_discharge,
         -- First interim bill, continuing interim bill, and void of an earlier claim.
         BOOL_OR(category_code = 'typeofbill' AND system = 'https://www.nubc.org/CodeSystem/TypeOfBill'
                 AND code IN ('0112', '112', '0113', '113', '0118', '118')) AS is_interim_or_voided_bill,
         -- Hospital inpatient bills are type 11x. Skilled nursing bills, for example, are 21x.
         BOOL_OR(category_code = 'typeofbill' AND system = 'https://www.nubc.org/CodeSystem/TypeOfBill'
                 AND code NOT LIKE '011%' AND code NOT LIKE '11%') AS is_not_a_hospital_bill,
         -- From another hospital, a nursing facility, another health care facility or a hospice.
         BOOL_OR(category_code = 'pointoforigin' AND system = 'https://www.nubc.org/CodeSystem/PointOfOrigin'
                 AND code IN ('4', '5', '6', 'F')) AS is_transfer_in,
         BOOL_OR(category_code = 'drg' AND code = '999'
                 AND system = 'https://www.cms.gov/Medicare/Medicare-Fee-for-Service-Payment/AcuteInpatientPPS/MS-DRG-Classifications-and-Software'
                ) AS has_ungroupable_drg
  FROM claim_info
  WHERE category_system = 'http://hl7.org/fhir/us/carin-bb/CodeSystem/C4BBSupportingInfoType'
  GROUP BY claim_id
),

-- ---- Hospital discharges ----

-- Final inpatient hospital claims, each with its two dates as recorded, in the time zone they were
-- recorded in. IS NOT TRUE also holds for a claim that does not state the fact at all.
hospital_claims AS (
  SELECT DISTINCT c.claim_id, c.patient_id,
         SUBSTRING(COALESCE(c.admission_start, c.billable_start) FROM 1 FOR 10) AS admission_date,
         -- The end of the admission period. The end of the billing period stands in for it when the claim
         -- has no admission period, or has one with no end but says in another way that the patient left.
         SUBSTRING(COALESCE(c.admission_end,
                            CASE WHEN NOT c.has_admission_period OR f.states_a_discharge THEN c.billable_end END)
                   FROM 1 FOR 10) AS discharge_date
  FROM claim c
  LEFT JOIN claim_facts f ON f.claim_id = c.claim_id
  WHERE c.status = 'active'
    AND c.claim_use = 'claim'
    AND c.outcome = 'complete'
    AND c.type_system = 'http://terminology.hl7.org/CodeSystem/claim-type' AND c.type_code = 'institutional'
    AND c.subtype_system = 'http://hl7.org/fhir/us/carin-bb/CodeSystem/C4BBInstitutionalClaimSubType'
    AND c.subtype_code = 'inpatient'
    AND f.is_not_a_hospital_bill IS NOT TRUE
    AND f.is_interim_or_voided_bill IS NOT TRUE
    AND f.is_still_a_patient IS NOT TRUE
),
hospital_discharges AS (
  SELECT claim_id, patient_id, admission_date
  FROM hospital_claims
  WHERE CASE WHEN LENGTH(discharge_date) = 10
             THEN CAST(discharge_date AS DATE)
                  BETWEEN CAST(:measurement_period_start AS DATE) AND CAST(:measurement_period_end AS DATE)
             -- A date with no day, such as 2026-03, counts only when it is after the month (or year) in which
             -- the period starts and before the one in which it ends. CQL compares partial dates in this way.
             ELSE discharge_date > SUBSTRING(CAST(CAST(:measurement_period_start AS DATE) AS VARCHAR) FROM 1 FOR LENGTH(discharge_date))
              AND discharge_date < SUBSTRING(CAST(CAST(:measurement_period_end AS DATE) AS VARCHAR) FROM 1 FOR LENGTH(discharge_date))
        END
),

-- ---- Numerator ----

has_qualifying_principal_diagnosis AS (
  SELECT DISTINCT claim_id
  FROM claim_diagnosis
  WHERE is_principal
    AND system = 'http://hl7.org/fhir/sid/icd-10-cm'
    AND code IN (
               -- Chronic obstructive pulmonary disease
               'J41.0', 'J41.1', 'J41.8', 'J42', 'J43.0', 'J43.1', 'J43.2', 'J43.8', 'J43.9', 'J44.0',
               'J44.1', 'J44.9', 'J47.0', 'J47.1', 'J47.9',
               -- Asthma
               'J45.21', 'J45.22', 'J45.31', 'J45.32', 'J45.41', 'J45.42', 'J45.51', 'J45.52', 'J45.901',
               'J45.902', 'J45.990', 'J45.991', 'J45.998'
    )
),
-- When a birth date or an admission date gives only a year or a month, the age has to be right for every
-- day it could be. So the last possible birthday is set against the first possible day of admission.
numerator AS (
  SELECT d.patient_id, d.claim_id, p.gender
  FROM hospital_discharges d
  JOIN patient p ON p.patient_id = d.patient_id
  WHERE d.claim_id IN (SELECT claim_id FROM has_qualifying_principal_diagnosis)
    -- Aged 40 or older on the day of admission.
    AND CAST(CAST(SUBSTRING(p.birth_date || '-01-01' FROM 1 FOR 10) AS DATE)
             + CASE LENGTH(p.birth_date) WHEN 4 THEN INTERVAL '1 year' WHEN 7 THEN INTERVAL '1 month' ELSE INTERVAL '1 day' END
             - INTERVAL '1 day' AS DATE)
        + INTERVAL '40 years' <= CAST(SUBSTRING(d.admission_date || '-01-01' FROM 1 FOR 10) AS DATE)
),

-- ---- Numerator exclusions ----

-- Any diagnosis on the discharge, in any position. A diagnosis marked only as admitting is not a
-- discharge diagnosis.
has_cystic_fibrosis_or_respiratory_anomaly AS (
  SELECT DISTINCT claim_id
  FROM claim_diagnosis
  WHERE NOT is_only_admitting
    AND system = 'http://hl7.org/fhir/sid/icd-10-cm'
    AND code IN (
               'E84.0', 'E84.11', 'E84.19', 'E84.8', 'E84.9', 'J84.83', 'J84.841', 'J84.842', 'J84.843',
               'J84.848', 'P27.0', 'P27.1', 'P27.8', 'P27.9', 'Q25.4', 'Q25.45', 'Q25.47', 'Q25.48', 'Q31.1',
               'Q31.2', 'Q31.3', 'Q31.5', 'Q31.8', 'Q31.9', 'Q32.0', 'Q32.1', 'Q32.2', 'Q32.3', 'Q32.4',
               'Q33.0', 'Q33.1', 'Q33.2', 'Q33.3', 'Q33.4', 'Q33.5', 'Q33.6', 'Q33.8', 'Q33.9', 'Q34.0',
               'Q34.1', 'Q34.8', 'Q34.9', 'Q39.0', 'Q39.1', 'Q39.2', 'Q39.3', 'Q39.4', 'Q89.3'
    )
),
has_excluded_procedure AS (
  SELECT DISTINCT claim_id
  FROM claim_procedure
  WHERE system = 'http://www.cms.gov/Medicare/Coding/ICD10'
    AND code IN (
               -- Endobronchial valve or lung reduction procedure
               '0BBC0ZZ', '0BBC4ZZ', '0BBD0ZZ', '0BBD4ZZ', '0BBF0ZZ', '0BBF4ZZ', '0BBG0ZZ', '0BBG4ZZ',
               '0BBH0ZZ', '0BBH4ZZ', '0BBJ0ZZ', '0BBJ4ZZ', '0BH38GZ', '0BH48GZ', '0BH58GZ', '0BH68GZ',
               '0BH78GZ', '0BH88GZ', '0BH98GZ', '0BHB8GZ', '0BTC0ZZ', '0BTC4ZZ', '0BTD0ZZ', '0BTD4ZZ',
               '0BTF0ZZ', '0BTF4ZZ', '0BTG0ZZ', '0BTG4ZZ', '0BTH0ZZ', '0BTH4ZZ', '0BTJ0ZZ', '0BTJ4ZZ'
    )
),
numerator_exclusions AS (
  SELECT n.claim_id
  FROM numerator n
  LEFT JOIN claim_facts f ON f.claim_id = n.claim_id
  WHERE f.is_transfer_in
     OR f.has_ungroupable_drg
     OR n.claim_id IN (SELECT claim_id FROM has_cystic_fibrosis_or_respiratory_anomaly)
     OR n.claim_id IN (SELECT claim_id FROM has_excluded_procedure)
     -- Sex is missing.
     OR n.gender IS NULL
     OR n.gender NOT IN ('male', 'female')
)
-- The initial population is the numerator without the numerator exclusions, counted in discharges.
SELECT patient_id,
       COUNT(*) AS initial_population
FROM numerator
WHERE claim_id NOT IN (SELECT claim_id FROM numerator_exclusions)
GROUP BY patient_id
