/*
@name: LTCHFallsWithMajorInjury
@title: Application of Percent of Residents Experiencing One or More Falls with Major Injury (Long Stay), in Long-Term Care Hospitals
@description: One row for each patient with a stay in the period. Each population is a number of stays.
@version: 0.1.0
@status: draft
*/
-- @param: measurement_period_start dateTime First moment of the target period, UTC
-- @param: measurement_period_end dateTime Last moment of the target period, UTC
-- @relatedDependency: http://openquality.us/ViewDefinition/ltch-falls-with-major-injury-lcds_record_coding as lcds_record_coding
-- @relatedDependency: http://openquality.us/ViewDefinition/ltch-falls-with-major-injury-lcds_item as lcds_item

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
         is_dash,
         -- The date as recorded. A date without a day cannot place a record and is not used.
         CASE WHEN LENGTH(answer_date) >= 10 THEN CAST(SUBSTRING(answer_date FROM 1 FOR 10) AS DATE) END AS answer_date
  FROM (
    SELECT i.*,
           -- A dash is an item without any value. An item that is left out has no row at all.
           BOOL_OR(NOT has_value) OVER (PARTITION BY patient_id, record_id, item_code) AS is_dash,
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

-- ------------------------------------------------------------------- 3. Falls
-- The fall items of the closing record, which is a discharge record or an expired record.
fall_answers AS (
  SELECT s.patient_id, s.closing_record_id,
         -- J1900C, falls with major injury: 1 one, 2 two or more, 0 none
         COALESCE(BOOL_OR(a.item = '54857-8' AND a.answer IN ('LA6306-0', 'LA11073-6')), FALSE) AS has_major_fall,
         COALESCE(BOOL_OR(a.item = '54857-8' AND a.answer = 'LA137-2'), FALSE) AS has_no_major_fall,
         COALESCE(BOOL_OR(a.item = '54857-8' AND a.is_dash), FALSE) AS is_major_fall_count_dash,
         -- J1800, any falls since admission: 0 no
         COALESCE(BOOL_OR(a.item = '83280-8' AND a.answer = 'LA32-8'), FALSE) AS has_no_fall
  FROM ltch_stays s
  LEFT JOIN answers a ON a.patient_id = s.patient_id AND a.record_id = s.closing_record_id
  GROUP BY s.patient_id, s.closing_record_id
),
-- The form skips J1900C when J1800 says that there was no fall. A dash is missing data all the same.
stay_results AS (
  SELECT patient_id, has_major_fall,
         NOT has_major_fall
           AND NOT has_no_major_fall
           AND NOT (has_no_fall AND NOT is_major_fall_count_dash) AS is_major_fall_count_missing
  FROM fall_answers
)
-- A stay with a missing count has no major fall, so no excluded stay is in the numerator.
SELECT patient_id,
       COUNT(*) AS initial_population,
       COUNT(*) AS denominator,
       SUM(CASE WHEN is_major_fall_count_missing THEN 1 ELSE 0 END) AS denominator_exclusion,
       SUM(CASE WHEN has_major_fall THEN 1 ELSE 0 END) AS numerator
FROM stay_results
GROUP BY patient_id
