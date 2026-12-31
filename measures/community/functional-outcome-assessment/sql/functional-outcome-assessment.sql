/*
@name: FunctionalOutcomeAssessment
@title: Functional Outcome Assessment
@description: One row for each patient with a visit in the initial population. Each column is a number of visits.
@version: 0.1.0
@status: draft
*/
-- @param: measurement_period_start dateTime First moment of the measurement period, UTC
-- @param: measurement_period_end dateTime Last moment of the measurement period, UTC
-- @relatedDependency: http://openquality.us/ViewDefinition/functional-outcome-assessment-patient as patient
-- @relatedDependency: http://openquality.us/ViewDefinition/functional-outcome-assessment-encounter_type_coding as encounter_type_coding
-- @relatedDependency: http://openquality.us/ViewDefinition/functional-outcome-assessment-procedure_coding as procedure_coding

-- A visit is dated by the day it starts. SUBSTRING keeps the date as recorded, in the time zone it was
-- recorded in. A date without a day cannot place a visit and is not used.
WITH finished_visit AS (
  SELECT DISTINCT patient_id, encounter_id,
         CASE WHEN LENGTH(period_start) >= 10
              THEN CAST(SUBSTRING(period_start FROM 1 FOR 10) AS DATE) END AS visit_date
  FROM encounter_type_coding
  WHERE status = 'finished'
    AND system = 'http://www.ama-assn.org/go/cpt'
    AND code IN (
      '92540', '92541', '92542', '92544', '92546', '92548', '92549', '92605', '92607', '92610', '92611',
      '92612', '92614', '92616', '92622', '92626', '96125', '97129', '97161', '97162', '97163', '97164',
      '97165', '97166', '97167', '97168', '98000', '98001', '98002', '98003', '98004', '98005', '98006',
      '98007', '98008', '98009', '98010', '98011', '98012', '98013', '98014', '98015', '98016', '98940',
      '98941', '98942', '98943', '99202', '99203', '99204', '99205', '99212', '99213', '99214', '99215',
      '99341', '99342', '99344', '99345', '99347', '99348', '99349', '99350'
    )
),
initial_population AS (
  SELECT v.*
  FROM finished_visit v
  JOIN patient p ON p.patient_id = v.patient_id
  WHERE v.visit_date BETWEEN CAST(:measurement_period_start AS DATE) AND CAST(:measurement_period_end AS DATE)
    AND CAST(p.birth_date AS DATE) + INTERVAL '18 years' <= v.visit_date
),
-- The quality data codes reported for each visit. A code that names a visit belongs to that visit, whatever
-- the code's own date. A code that names no visit belongs to every visit that starts on the code's date.
reported AS (
  SELECT DISTINCT v.patient_id, v.encounter_id, r.code
  FROM initial_population v
  JOIN procedure_coding r
    ON r.patient_id = v.patient_id
   AND (r.encounter_id = v.encounter_id
        OR (r.encounter_reference IS NULL
            AND CASE WHEN LENGTH(r.performed_start) >= 10
                     THEN CAST(SUBSTRING(r.performed_start FROM 1 FOR 10) AS DATE) END = v.visit_date))
  WHERE r.status = 'completed'
    AND r.system = 'http://www.cms.gov/Medicare/Coding/HCPCSReleaseCodeSets'
    AND r.code IN ('G8539', 'G8542', 'G8942', 'G8540', 'G9227')
),
-- One row for each visit. A visit with no report, or with a not-met report, has 0 in both columns.
visit_result AS (
  SELECT v.patient_id, v.encounter_id,
         -- Care plan within two days, no deficits found, or assessed in the previous 30 days.
         MAX(CASE WHEN r.code IN ('G8539', 'G8542', 'G8942') THEN 1 ELSE 0 END) AS performance_met,
         -- Not eligible for the assessment, or for the care plan.
         MAX(CASE WHEN r.code IN ('G8540', 'G9227') THEN 1 ELSE 0 END) AS not_eligible
  FROM initial_population v
  LEFT JOIN reported r ON r.patient_id = v.patient_id AND r.encounter_id = v.encounter_id
  GROUP BY v.patient_id, v.encounter_id
)
SELECT patient_id,
       COUNT(*) AS initial_population,
       COUNT(*) AS denominator,
       -- A performance-met code is used before a not-eligible code.
       SUM(CASE WHEN not_eligible = 1 AND performance_met = 0 THEN 1 ELSE 0 END) AS denominator_exception,
       SUM(performance_met) AS numerator
FROM visit_result
GROUP BY patient_id
