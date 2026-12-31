/*
@name: LTCHSpontaneousBreathingTrialDay2
@title: Compliance with Spontaneous Breathing Trial (SBT) by Day 2 of the LTCH Stay
@description: Two rows for each patient with a stay in the period, one for each rate. Each population is a number of stays.
@version: 0.1.0
@status: draft
*/
-- @param: measurement_period_start dateTime First moment of the target period, UTC
-- @param: measurement_period_end dateTime Last moment of the target period, UTC
-- @relatedDependency: http://openquality.us/ViewDefinition/ltch-spontaneous-breathing-trial-day-2-lcds_record_coding as lcds_record_coding
-- @relatedDependency: http://openquality.us/ViewDefinition/ltch-spontaneous-breathing-trial-day-2-lcds_item as lcds_item

-- ------------------------------------------------------------ 1. LCDS records
WITH lcds_observations AS (
  -- DISTINCT, because a record can carry a whole data set code and an item set code.
  SELECT DISTINCT patient_id, record_id, COALESCE(facility, '') AS facility,
         DATE_TRUNC('second', CAST(issued AS TIMESTAMPTZ)) AS issued_second
  FROM lcds_record_coding
  WHERE status IN ('final', 'amended', 'corrected')
    AND system = 'http://loinc.org'
    -- Whole data set, admission, planned discharge, unplanned discharge, expired
    AND code IN (
      '113118-4', '113119-2', '113166-3', '113165-5', '113164-8',  -- version 5.3
      '107612-4', '103949-4', '103946-0', '103947-8', '103948-6',  -- version 5.1
      '93223-6', '93222-8', '93221-0', '93220-2', '93219-4'        -- version 5.0
    )
),
-- Where a record repeats an item, the first one is read, even if it has no answer.
answers AS (
  SELECT patient_id, record_id, item_code AS item,
         CASE WHEN answer_system = 'http://loinc.org' THEN answer_code END AS answer,
         -- The date as recorded. A date without a day cannot place a record and is not used.
         CASE WHEN LENGTH(answer_date) >= 10 THEN CAST(SUBSTRING(answer_date FROM 1 FOR 10) AS DATE) END AS answer_date
  FROM (
    SELECT i.*,
           MIN(item_position) OVER (PARTITION BY patient_id, record_id, item_code) AS first_position
    FROM lcds_item i
    WHERE item_system = 'http://loinc.org'
  ) items
  WHERE item_position = first_position
),
-- closing_rank orders records that close a stay on the same date: the value of A0250, highest first.
lcds_records AS (
  SELECT o.patient_id, o.record_id, o.facility, o.issued_second,
         BOOL_OR(a.item = '52454-6' AND a.answer = 'LA10922-5') AS is_admission,     -- A0250 = 01
         MAX(CASE WHEN a.item = '52454-6' AND a.answer = 'LA10325-1' THEN 3          -- 12, expired
                  WHEN a.item = '52454-6' AND a.answer = 'LA18068-9' THEN 2          -- 11, unplanned discharge
                  WHEN a.item = '52454-6' AND a.answer = 'LA18067-1' THEN 1          -- 10, planned discharge
                  ELSE 0
             END) AS closing_rank,
         MAX(CASE WHEN a.item = '52455-3' THEN a.answer_date END) AS admission_date, -- A0220
         MAX(CASE WHEN a.item = '52525-3' THEN a.answer_date END) AS closing_date    -- A0270
  FROM lcds_observations o
  JOIN answers a ON a.patient_id = o.patient_id AND a.record_id = o.record_id
  GROUP BY o.patient_id, o.record_id, o.facility, o.issued_second
),
-- use_first = 1 is the record to use for a facility and admission date. The record id
-- settles only what the specification leaves open: records alike in all else.
admission_records AS (
  SELECT r.*,
         ROW_NUMBER() OVER (
           PARTITION BY patient_id, facility, admission_date
           ORDER BY issued_second DESC NULLS LAST, record_id DESC
         ) AS use_first
  FROM lcds_records r
  WHERE is_admission AND admission_date IS NOT NULL
),
closing_records AS (
  SELECT r.*,
         ROW_NUMBER() OVER (
           PARTITION BY patient_id, facility, admission_date
           ORDER BY closing_date DESC, closing_rank DESC, issued_second DESC NULLS LAST, record_id DESC
         ) AS use_first
  FROM lcds_records r
  WHERE closing_rank > 0 AND admission_date IS NOT NULL AND closing_date IS NOT NULL
),

-- ------------------------------------------------------------------- 2. Stays
-- One stay for each facility and admission date that has both an admission record and a closing record.
matched_stays AS (
  SELECT c.patient_id, c.facility, c.admission_date, c.closing_date,
         a.record_id AS admission_record_id,
         c.record_id AS closing_record_id,
         c.closing_rank < 3 AS is_discharged_alive
  FROM closing_records c
  JOIN admission_records a
    ON a.patient_id = c.patient_id AND a.facility = c.facility AND a.admission_date = c.admission_date
  WHERE c.use_first = 1 AND a.use_first = 1
    AND c.closing_date >= c.admission_date
),
-- Two stays in one facility overlap when the later one starts before the earlier one ends. Both are left out.
stays_without_overlap AS (
  SELECT s.*
  FROM matched_stays s
  WHERE NOT EXISTS (
    SELECT 1
    FROM matched_stays other
    WHERE other.patient_id = s.patient_id
      AND other.facility = s.facility
      AND other.admission_date <> s.admission_date
      AND other.admission_date < s.closing_date
      AND s.admission_date < other.closing_date
  )
),
ltch_stays AS (
  SELECT *
  FROM stays_without_overlap
  WHERE closing_date BETWEEN CAST(:measurement_period_start AS DATE) AND CAST(:measurement_period_end AS DATE)
),

-- ---------------------------------------- 3. Weaning and readiness on admission
-- All of these items are on the admission record. A dash carries no answer, so it counts as not done.
admission_answers AS (
  SELECT s.patient_id, s.closing_record_id,
         -- O0150A = 1, on invasive mechanical ventilation, and O0150A2 = 1, determined to be weaning
         COALESCE(BOOL_OR(a.item = '87539-3' AND a.answer = 'LA30353-9'), FALSE)
           AND COALESCE(BOOL_OR(a.item = '93202-0' AND a.answer = 'LA30355-4'), FALSE) AS is_weaning_on_admission,
         COALESCE(BOOL_OR(a.item = '87538-5' AND a.answer = 'LA33-6'), FALSE) AS is_assessed,             -- O0150B = 1
         COALESCE(BOOL_OR(a.item = '87540-1' AND a.answer = 'LA33-6'), FALSE) AS is_ready,                -- O0150C = 1
         COALESCE(BOOL_OR(a.item = '87541-9' AND a.answer = 'LA33-6'), FALSE) AS is_reason_documented,    -- O0150D = 1
         COALESCE(BOOL_OR(a.item = '87542-7' AND a.answer = 'LA33-6'), FALSE) AS is_breathing_trial_done  -- O0150E = 1
  FROM ltch_stays s
  LEFT JOIN answers a ON a.patient_id = s.patient_id AND a.record_id = s.admission_record_id
  GROUP BY s.patient_id, s.closing_record_id
),
stay_results AS (
  SELECT patient_id, is_weaning_on_admission, is_breathing_trial_done,
         -- Assessed, and either ready or not ready with a documented reason.
         is_assessed AND (is_ready OR is_reason_documented) AS is_assessed_for_readiness,
         is_weaning_on_admission AND is_assessed AND is_ready AS is_ready_for_breathing_trial
  FROM admission_answers
)
-- First rate: assessed for readiness by day 2, among patients expected to wean.
SELECT patient_id,
       0 AS group_index,
       COUNT(*) AS initial_population,
       SUM(CASE WHEN is_weaning_on_admission THEN 1 ELSE 0 END) AS denominator,
       SUM(CASE WHEN is_weaning_on_admission AND is_assessed_for_readiness THEN 1 ELSE 0 END) AS numerator
FROM stay_results
GROUP BY patient_id
UNION ALL
-- Second rate: breathing trial done by day 2, among patients found ready for one.
SELECT patient_id,
       1 AS group_index,
       COUNT(*) AS initial_population,
       SUM(CASE WHEN is_ready_for_breathing_trial THEN 1 ELSE 0 END) AS denominator,
       SUM(CASE WHEN is_ready_for_breathing_trial AND is_breathing_trial_done THEN 1 ELSE 0 END) AS numerator
FROM stay_results
GROUP BY patient_id
