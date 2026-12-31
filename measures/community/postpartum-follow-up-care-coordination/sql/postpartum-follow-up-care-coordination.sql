/*
@name: PostpartumFollowUpCareCoordination
@title: Maternity Care: Postpartum Follow-up and Care Coordination
@description: One row for each patient in the initial population, with 1 or 0 for each population.
@version: 0.1.0
@status: draft
*/
-- @param: measurement_period_start dateTime First moment of the measurement period, UTC
-- @param: measurement_period_end dateTime Last moment of the measurement period, UTC
-- @relatedDependency: http://openquality.us/ViewDefinition/postpartum-follow-up-care-coordination-procedure_coding as procedure_coding
-- @relatedDependency: http://openquality.us/ViewDefinition/postpartum-follow-up-care-coordination-encounter as encounter

-- Encounters by telehealth, unless cancelled or entered in error.
WITH virtual_encounter AS (
  SELECT patient_id, encounter_id
  FROM encounter
  WHERE class_system = 'http://terminology.hl7.org/CodeSystem/v3-ActCode' AND class_code = 'VR'
    AND status NOT IN ('cancelled', 'entered-in-error')
),
-- Completed procedures and quality data codes that do not name a telehealth encounter. SUBSTRING keeps the
-- date as recorded, in the time zone it was recorded in. A date without a day is not used.
completed_procedure AS (
  SELECT p.patient_id, p.procedure_id, p.system, p.code,
         CASE WHEN LENGTH(p.performed_start) >= 10
              THEN CAST(SUBSTRING(p.performed_start FROM 1 FOR 10) AS DATE) END AS performed_on
  FROM procedure_coding p
  LEFT JOIN virtual_encounter v ON v.patient_id = p.patient_id AND v.encounter_id = p.encounter_id
  WHERE p.status = 'completed'
    AND v.encounter_id IS NULL
),
maternity_procedure AS (
  SELECT DISTINCT patient_id, procedure_id, performed_on
  FROM completed_procedure
  WHERE system = 'http://www.ama-assn.org/go/cpt'
    AND code IN ('59400', '59410', '59430', '59510', '59515', '59610', '59614', '59618', '59622')
    AND performed_on BETWEEN CAST(:measurement_period_start AS DATE) AND CAST(:measurement_period_end AS DATE)
),
-- Quality data codes dated from the day of the maternity procedure through the day 12 weeks later.
reported_within_12_weeks AS (
  SELECT m.patient_id, m.procedure_id, r.code
  FROM maternity_procedure m
  JOIN completed_procedure r
    ON r.patient_id = m.patient_id
   AND r.performed_on BETWEEN m.performed_on AND m.performed_on + INTERVAL '84 days'
  WHERE r.system = 'http://www.cms.gov/Medicare/Coding/HCPCSReleaseCodeSets'
    AND r.code IN ('M1445', 'G9357')
),
-- M1445: postpartum visit within 12 weeks.
maternity_procedure_with_postpartum_visit AS (
  SELECT DISTINCT patient_id, procedure_id
  FROM reported_within_12_weeks
  WHERE code = 'M1445'
)
SELECT m.patient_id,
       1 AS initial_population,
       1 AS denominator,
       -- G9357: all postpartum components performed, after a maternity procedure that has a visit.
       MAX(CASE WHEN r.procedure_id IS NOT NULL THEN 1 ELSE 0 END) AS numerator
FROM maternity_procedure_with_postpartum_visit m
LEFT JOIN reported_within_12_weeks r
  ON r.patient_id = m.patient_id AND r.procedure_id = m.procedure_id AND r.code = 'G9357'
GROUP BY m.patient_id
