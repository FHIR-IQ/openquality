/*
@name: ElderMaltreatmentScreenFollowUp
@title: Elder Maltreatment Screen and Follow-Up Plan
@description: One row for each patient in the initial population, with 1 or 0 for each population.
@version: 0.1.0
@status: draft
*/
-- @param: measurement_period_start dateTime First moment of the measurement period, UTC
-- @param: measurement_period_end dateTime Last moment of the measurement period, UTC
-- @relatedDependency: http://openquality.us/ViewDefinition/elder-maltreatment-screen-follow-up-patient as patient
-- @relatedDependency: http://openquality.us/ViewDefinition/elder-maltreatment-screen-follow-up-encounter_type_coding as encounter_type_coding
-- @relatedDependency: http://openquality.us/ViewDefinition/elder-maltreatment-screen-follow-up-procedure_coding as procedure_coding

-- A visit is dated by the day it starts. SUBSTRING keeps the date as recorded, in the time zone it was
-- recorded in. A date without a day cannot place a visit and is not used.
WITH finished_visit AS (
  SELECT DISTINCT patient_id, encounter_id, class_system, class_code,
         CASE WHEN LENGTH(period_start) >= 10
              THEN CAST(SUBSTRING(period_start FROM 1 FOR 10) AS DATE) END AS visit_date
  FROM encounter_type_coding
  WHERE status = 'finished'
    AND (
      (system = 'http://www.ama-assn.org/go/cpt' AND code IN (
        '90791', '90792', '90832', '90834', '90837', '92002', '92004', '92012', '92014', '92517', '92518',
        '92519', '92521', '92522', '92523', '92524', '92537', '92538', '92540', '92541', '92542', '92544',
        '92545', '92546', '92548', '92549', '92550', '92551', '92552', '92553', '92555', '92556', '92557',
        '92558', '92567', '92568', '92570', '92587', '92588', '92610', '92620', '92622', '92625', '92626',
        '92650', '92651', '92652', '92653', '96105', '96116', '96125', '96127', '96130', '96132', '96136',
        '96138', '96156', '96158', '97161', '97162', '97163', '97164', '97165', '97166', '97167', '97168',
        '97802', '97803', '99202', '99203', '99204', '99205', '99212', '99213', '99214', '99215', '99281',
        '99282', '99283', '99284', '99285', '99304', '99305', '99306', '99307', '99308', '99309', '99310',
        '99341', '99342', '99344', '99345', '99347', '99348', '99349', '99350', '99401', '99402', '99403',
        '99404', '99424', '99483', '99487', '99490', '99491', '99492'
      ))
      OR (system = 'http://www.cms.gov/Medicare/Coding/HCPCSReleaseCodeSets' AND code IN (
        'G0101', 'G0102', 'G0270', 'G0323', 'G0402', 'G0438', 'G0439'
      ))
    )
),
visit_at_age_60 AS (
  SELECT v.*
  FROM finished_visit v
  JOIN patient p ON p.patient_id = v.patient_id
  WHERE v.visit_date BETWEEN CAST(:measurement_period_start AS DATE) AND CAST(:measurement_period_end AS DATE)
    AND CAST(p.birth_date AS DATE) + INTERVAL '60 years' <= v.visit_date
),
-- The quality data codes reported for each visit. A code that names a visit belongs to that visit, whatever
-- the code's own date. A code that names no visit belongs to every visit that starts on the code's date.
reported AS (
  SELECT DISTINCT v.patient_id, v.encounter_id, r.code
  FROM visit_at_age_60 v
  JOIN procedure_coding r
    ON r.patient_id = v.patient_id
   AND (r.encounter_id = v.encounter_id
        OR (r.encounter_reference IS NULL
            AND CASE WHEN LENGTH(r.performed_start) >= 10
                     THEN CAST(SUBSTRING(r.performed_start FROM 1 FOR 10) AS DATE) END = v.visit_date))
  WHERE r.status = 'completed'
    AND r.system = 'http://www.cms.gov/Medicare/Coding/HCPCSReleaseCodeSets'
    AND r.code IN ('M1437', 'G8733', 'G8734', 'G8535')
),
-- Telehealth visits are left out: those reported with M1437 and those whose class is virtual.
eligible_encounter AS (
  SELECT v.patient_id, v.encounter_id
  FROM visit_at_age_60 v
  LEFT JOIN reported t ON t.patient_id = v.patient_id AND t.encounter_id = v.encounter_id AND t.code = 'M1437'
  WHERE t.encounter_id IS NULL
    AND NOT COALESCE(v.class_system = 'http://terminology.hl7.org/CodeSystem/v3-ActCode' AND v.class_code = 'VR', FALSE)
),
-- One row for each patient, over all eligible visits.
patient_result AS (
  SELECT v.patient_id,
         -- G8733 is a positive screen with a follow-up plan, G8734 a negative screen.
         MAX(CASE WHEN r.code IN ('G8733', 'G8734') THEN 1 ELSE 0 END) AS performance_met,
         MAX(CASE WHEN r.code = 'G8535' THEN 1 ELSE 0 END) AS not_eligible
  FROM eligible_encounter v
  LEFT JOIN reported r ON r.patient_id = v.patient_id AND r.encounter_id = v.encounter_id
  GROUP BY v.patient_id
)
SELECT patient_id,
       1 AS initial_population,
       1 AS denominator,
       -- A performance-met code at any visit is used before a not-eligible code.
       CASE WHEN not_eligible = 1 AND performance_met = 0 THEN 1 ELSE 0 END AS denominator_exception,
       performance_met AS numerator
FROM patient_result
