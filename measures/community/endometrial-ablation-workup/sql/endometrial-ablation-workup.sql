/*
@name: EndometrialAblationWorkup
@title: Appropriate Workup Prior to Endometrial Ablation
@description: One row for each patient in the initial population, with 1 or 0 for each population.
@version: 0.1.0
@status: draft
*/
-- @param: measurement_period_start dateTime First moment of the measurement period, UTC
-- @param: measurement_period_end dateTime Last moment of the measurement period, UTC
-- @relatedDependency: http://openquality.us/ViewDefinition/endometrial-ablation-workup-patient as patient
-- @relatedDependency: http://openquality.us/ViewDefinition/endometrial-ablation-workup-procedure_coding as procedure_coding

WITH completed_procedure AS (
  SELECT patient_id, system, code,
         -- The date as recorded, in the time zone it was recorded in.
         CAST(SUBSTRING(performed_start FROM 1 FOR 10) AS DATE) AS performed_on
  FROM procedure_coding
  WHERE status = 'completed' AND performed_start IS NOT NULL
),
ablation AS (
  SELECT patient_id, performed_on
  FROM completed_procedure
  WHERE (system = 'http://www.ama-assn.org/go/cpt' AND code IN ('58353', '58356', '58563'))
     OR (system = 'http://www.cms.gov/Medicare/Coding/ICD10'
         AND code IN ('0U5B0ZZ', '0U5B3ZZ', '0U5B4ZZ', '0U5B7ZZ', '0U5B8ZZ'))
),
-- The first endometrial ablation in the measurement period sets the index date.
index_ablation AS (
  SELECT patient_id, MIN(performed_on) AS index_date
  FROM ablation
  WHERE performed_on BETWEEN CAST(:measurement_period_start AS DATE) AND CAST(:measurement_period_end AS DATE)
  GROUP BY patient_id
),
initial_population AS (
  SELECT i.patient_id, i.index_date
  FROM index_ablation i
  JOIN patient p ON p.patient_id = i.patient_id
  WHERE CAST(p.birth_date AS DATE) + INTERVAL '18 years' <= i.index_date
),
-- Quality data codes count only when they are dated on the index date.
reported AS (
  SELECT DISTINCT i.patient_id, c.code
  FROM initial_population i
  JOIN completed_procedure c ON c.patient_id = i.patient_id AND c.performed_on = i.index_date
  WHERE c.system = 'http://www.cms.gov/Medicare/Coding/HCPCSReleaseCodeSets' AND c.code IN ('G9822', 'G9823')
),
excluded AS (
  SELECT patient_id FROM reported WHERE code = 'G9822'
  UNION
  SELECT i.patient_id
  FROM initial_population i
  JOIN ablation a ON a.patient_id = i.patient_id
  WHERE a.performed_on >= i.index_date - INTERVAL '12 months' AND a.performed_on < i.index_date
)
SELECT i.patient_id,
       1 AS initial_population,
       1 AS denominator,
       CASE WHEN e.patient_id IS NOT NULL THEN 1 ELSE 0 END AS denominator_exclusion,
       -- A patient who is excluded from the denominator is not counted in the numerator.
       CASE WHEN e.patient_id IS NULL AND r.patient_id IS NOT NULL THEN 1 ELSE 0 END AS numerator
FROM initial_population i
LEFT JOIN excluded e ON e.patient_id = i.patient_id
LEFT JOIN reported r ON r.patient_id = i.patient_id AND r.code = 'G9823'
