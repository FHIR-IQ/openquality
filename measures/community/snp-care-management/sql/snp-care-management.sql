/*
@name: SNPCareManagement
@title: Special Needs Plan (SNP) Care Management
@description: Two rows for each member in the initial population: group_index 0 is the initial assessment and 1 the reassessment.
@version: 0.1.0
@status: draft
*/
-- @param: measurement_period_start dateTime First moment of the measurement period, UTC
-- @param: measurement_period_end dateTime Last moment of the measurement period, UTC
-- @relatedDependency: http://openquality.us/ViewDefinition/snp-care-management-coverage as coverage
-- @relatedDependency: http://openquality.us/ViewDefinition/snp-care-management-procedure_coding as procedure_coding

-- ---- Enrollment ----

WITH period AS (
  SELECT CAST(:measurement_period_start AS DATE) AS first_day, CAST(:measurement_period_end AS DATE) AS last_day
),
-- SUBSTRING keeps the date as recorded. A record whose start has no day cannot be placed and is not used.
-- One with no end date is still open.
active_coverage AS (
  SELECT patient_id, contract,
         CASE WHEN LENGTH(period_start) >= 10
              THEN CAST(SUBSTRING(period_start FROM 1 FOR 10) AS DATE) END AS first_date,
         CASE WHEN period_end IS NULL THEN DATE '9999-12-31'
              WHEN LENGTH(period_end) >= 10 THEN CAST(SUBSTRING(period_end FROM 1 FOR 10) AS DATE) END AS last_date
  FROM coverage
  WHERE status = 'active' AND contract IS NOT NULL
),
-- Days after the measurement period are cut off, because no rule looks past it.
enrollment_records AS (
  SELECT c.patient_id, c.contract, c.first_date, LEAST(c.last_date, p.last_day) AS last_date
  FROM active_coverage c
  CROSS JOIN period p
  WHERE c.first_date <= p.last_day AND c.first_date <= c.last_date
),
-- The contract the person joined last, out of those with enrollment in the year. Two contracts that start
-- on one date cannot be ordered by the specification. The higher number is taken, to give one answer.
contract_joined_last AS (
  SELECT patient_id, contract
  FROM (
    SELECT r.patient_id, r.contract,
           ROW_NUMBER() OVER (PARTITION BY r.patient_id ORDER BY r.first_date DESC, r.contract DESC) AS newest_first
    FROM enrollment_records r
    CROSS JOIN period p
    WHERE r.last_date >= p.first_day
  ) ranked
  WHERE newest_first = 1
),
-- Records that overlap, or that follow each other without a day between them, are one enrollment. A new
-- enrollment starts where every earlier record ended more than a day before.
contract_records AS (
  SELECT r.patient_id, r.first_date, r.last_date,
         MAX(r.last_date) OVER (PARTITION BY r.patient_id ORDER BY r.first_date, r.last_date
                                ROWS BETWEEN UNBOUNDED PRECEDING AND 1 PRECEDING) AS enrolled_until
  FROM enrollment_records r
  JOIN contract_joined_last c ON c.patient_id = r.patient_id AND c.contract = r.contract
),
numbered_records AS (
  SELECT patient_id, first_date, last_date,
         SUM(CASE WHEN first_date <= enrolled_until + 1 THEN 0 ELSE 1 END)
           OVER (PARTITION BY patient_id ORDER BY first_date, last_date
                 ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW) AS enrollment_number
  FROM contract_records
),
enrollments AS (
  SELECT patient_id, MIN(first_date) AS start_date, MAX(last_date) AS end_date
  FROM numbered_records
  GROUP BY patient_id, enrollment_number
),
enrollments_in_year AS (
  SELECT e.patient_id, e.start_date, e.end_date, p.first_day
  FROM enrollments e
  CROSS JOIN period p
  WHERE e.end_date >= p.first_day
),

-- ---- Health risk assessments ----

-- SNOMED CT 710824005, assessment of health and social care needs, dated by the day it was completed.
assessment_dates AS (
  SELECT DISTINCT a.patient_id, a.assessed_on
  FROM (
    SELECT patient_id,
           CASE WHEN LENGTH(performed_end) >= 10
                THEN CAST(SUBSTRING(performed_end FROM 1 FOR 10) AS DATE) END AS assessed_on
    FROM procedure_coding
    WHERE status = 'completed' AND system = 'http://snomed.info/sct' AND code = '710824005'
  ) a
  CROSS JOIN period p
  WHERE a.assessed_on <= p.last_day
),
-- An assessment that belongs to an earlier enrollment with the same contract still counts when the person
-- returns within 365 days of it.
carried_over AS (
  SELECT DISTINCT e.patient_id, e.start_date, a.assessed_on
  FROM enrollments_in_year e
  JOIN enrollments earlier ON earlier.patient_id = e.patient_id AND earlier.end_date < e.start_date
  JOIN assessment_dates a
    ON a.patient_id = e.patient_id
   AND a.assessed_on BETWEEN earlier.start_date - 90 AND earlier.end_date
  WHERE a.assessed_on + 365 >= e.start_date
),
-- Every assessment that belongs to an enrollment: made from 90 days before it until its last day, or carried
-- over to it. The effective date is day 0, so the window for the initial assessment ends 90 days after it.
counted_assessments AS (
  SELECT e.patient_id, e.start_date, a.assessed_on,
         a.assessed_on BETWEEN e.start_date - 90 AND e.start_date + 90 AS is_in_window,
         c.assessed_on IS NOT NULL AS is_carried_over
  FROM enrollments_in_year e
  JOIN assessment_dates a ON a.patient_id = e.patient_id
  LEFT JOIN carried_over c
    ON c.patient_id = e.patient_id AND c.start_date = e.start_date AND c.assessed_on = a.assessed_on
  WHERE a.assessed_on BETWEEN e.start_date - 90 AND e.end_date
     OR c.assessed_on IS NOT NULL
),

-- ---- Initial assessment ----

-- One row for each enrollment. An initial assessment is one in the window or one carried over.
initial_assessment AS (
  SELECT e.patient_id, e.start_date, e.end_date, e.first_day,
         MIN(CASE WHEN a.is_in_window THEN a.assessed_on END) AS first_in_window,
         MIN(CASE WHEN a.is_carried_over THEN a.assessed_on END) AS first_carried_over,
         MIN(CASE WHEN a.is_in_window OR a.is_carried_over THEN a.assessed_on END) AS first_of_either
  FROM enrollments_in_year e
  LEFT JOIN counted_assessments a ON a.patient_id = e.patient_id AND a.start_date = e.start_date
  GROUP BY e.patient_id, e.start_date, e.end_date, e.first_day
),
-- The deadline is 90 days after the effective date. A deadline after December 31 belongs to the next year
-- unless the assessment is done, and a member assessed before the year began is not due in it.
new_enrollments_due_for_initial_assessment AS (
  SELECT patient_id, first_of_either
  FROM initial_assessment
  WHERE (start_date + 90 <= end_date OR first_of_either IS NOT NULL)
    AND (start_date >= first_day
         OR (start_date + 90 >= first_day AND (first_of_either IS NULL OR first_of_either >= first_day)))
),

-- ---- Reassessment ----

-- A new enrollee whose initial assessment was completed in this year is not yet eligible for a reassessment
-- in it. For a person who returned in the year, an assessment around the return is preferred to one carried over.
enrollments_open_to_reassessment AS (
  SELECT patient_id, start_date, end_date, first_day, first_of_either
  FROM initial_assessment
  WHERE COALESCE(
      CASE WHEN start_date >= first_day THEN COALESCE(first_in_window, first_carried_over)
           ELSE first_of_either
      END < first_day, TRUE)
),
-- Each assessment starts a new 365-day clock. Only without an initial assessment does the first clock start
-- on the effective date.
clock_starts AS (
  SELECT e.patient_id, e.start_date, a.assessed_on AS clock_start
  FROM enrollments_open_to_reassessment e
  JOIN counted_assessments a ON a.patient_id = e.patient_id AND a.start_date = e.start_date
  UNION
  SELECT patient_id, start_date, start_date
  FROM enrollments_open_to_reassessment
  WHERE first_of_either IS NULL
),
clocks AS (
  SELECT e.patient_id, e.start_date, e.end_date, e.first_day, k.clock_start,
         -- The day on which 365 days of enrollment have passed without an assessment. Days before a return
         -- do not count, unless the assessment was in the 90 days before it.
         CASE WHEN k.clock_start < e.start_date - 90 THEN e.start_date + 365
              ELSE k.clock_start + 365
         END AS missed_on,
         MIN(a.assessed_on) AS next_assessment
  FROM enrollments_open_to_reassessment e
  JOIN clock_starts k ON k.patient_id = e.patient_id AND k.start_date = e.start_date
  LEFT JOIN counted_assessments a
    ON a.patient_id = e.patient_id AND a.start_date = e.start_date AND a.assessed_on > k.clock_start
  GROUP BY e.patient_id, e.start_date, e.end_date, e.first_day, k.clock_start
),
reassessment AS (
  SELECT patient_id,
         MAX(CASE WHEN next_assessment >= first_day
                   AND next_assessment >= start_date
                   AND next_assessment <= clock_start + 365 THEN 1 ELSE 0 END) AS was_timely,
         -- That day came while the person was enrolled, and no assessment had been done when the year began.
         MAX(CASE WHEN missed_on <= end_date
                   AND (next_assessment IS NULL
                        OR (next_assessment > missed_on AND next_assessment >= first_day))
                  THEN 1 ELSE 0 END) AS was_missed
  FROM clocks
  GROUP BY patient_id
)

-- ---- Populations ----

SELECT m.patient_id,
       0 AS group_index,
       1 AS initial_population,
       MAX(CASE WHEN n.patient_id IS NOT NULL THEN 1 ELSE 0 END) AS denominator,
       MAX(CASE WHEN n.first_of_either IS NOT NULL THEN 1 ELSE 0 END) AS numerator
FROM enrollments_in_year m
LEFT JOIN new_enrollments_due_for_initial_assessment n ON n.patient_id = m.patient_id
GROUP BY m.patient_id
UNION ALL
SELECT m.patient_id,
       1 AS group_index,
       1 AS initial_population,
       MAX(CASE WHEN r.was_timely = 1 OR r.was_missed = 1 THEN 1 ELSE 0 END) AS denominator,
       MAX(CASE WHEN r.was_timely = 1 THEN 1 ELSE 0 END) AS numerator
FROM enrollments_in_year m
LEFT JOIN reassessment r ON r.patient_id = m.patient_id
GROUP BY m.patient_id
