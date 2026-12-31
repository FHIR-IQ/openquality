/*
@name: LTCHChangesInSkinIntegrity
@title: Changes in Skin Integrity Post-Acute Care: Pressure Ulcer/Injury, in Long-Term Care Hospitals
@description: One row for each patient with a stay in the period. Each population is a number of stays. Unadjusted.
@version: 0.1.0
@status: draft
*/
-- @param: measurement_period_start dateTime First moment of the target period, UTC
-- @param: measurement_period_end dateTime Last moment of the target period, UTC
-- @relatedDependency: http://openquality.us/ViewDefinition/ltch-changes-in-skin-integrity-lcds_record_coding as lcds_record_coding
-- @relatedDependency: http://openquality.us/ViewDefinition/ltch-changes-in-skin-integrity-lcds_item as lcds_item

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
         answer_count,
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

-- --------------------------------------------------------- 3. Pressure ulcers
-- The number now, and the number of these present on admission. Both are on the discharge record.
ulcer_kinds AS (
  -- M0300B1, M0300B2
  SELECT 'Stage 2' AS kind, '55124-2' AS present_item, '54886-7' AS on_admission_item
  UNION ALL
  SELECT 'Stage 3', '55125-9', '54887-5'                                    -- M0300C1, M0300C2
  UNION ALL
  SELECT 'Stage 4', '55126-7', '54890-9'                                    -- M0300D1, M0300D2
  UNION ALL
  SELECT 'Unstageable, dressing or device', '54893-3', '54894-1'            -- M0300E1, M0300E2
  UNION ALL
  SELECT 'Unstageable, slough or eschar', '54946-9', '54947-7'              -- M0300F1, M0300F2
  UNION ALL
  SELECT 'Deep tissue injury', '54950-1', '54951-9'                         -- M0300G1, M0300G2
),
-- Stays that end with a discharge record. An expired record closes a stay but is not in the denominator.
denominator_stays AS (
  SELECT s.patient_id, s.closing_record_id,
         -- M0210, any unhealed pressure ulcer or injury: 0 no
         COALESCE(BOOL_OR(a.item = '58214-8' AND a.answer = 'LA32-8'), FALSE) AS has_no_ulcer
  FROM ltch_stays s
  LEFT JOIN answers a ON a.patient_id = s.patient_id AND a.record_id = s.closing_record_id
  WHERE s.is_discharged_alive
  GROUP BY s.patient_id, s.closing_record_id
),
-- One row for each of these stays and each kind of ulcer. A count is null for a dash and for an item left out.
ulcer_counts AS (
  SELECT s.patient_id, s.closing_record_id, s.has_no_ulcer, k.kind,
         MAX(CASE WHEN a.item = k.present_item THEN a.answer_count END) AS present,
         MAX(CASE WHEN a.item = k.on_admission_item THEN a.answer_count END) AS on_admission,
         COALESCE(BOOL_OR(a.item = k.present_item AND a.is_dash), FALSE) AS is_present_dash,
         COALESCE(BOOL_OR(a.item = k.on_admission_item AND a.is_dash), FALSE) AS is_on_admission_dash
  FROM denominator_stays s
  CROSS JOIN ulcer_kinds k
  LEFT JOIN answers a ON a.patient_id = s.patient_id AND a.record_id = s.closing_record_id
  GROUP BY s.patient_id, s.closing_record_id, s.has_no_ulcer, k.kind
),
-- The form skips all counts when M0210 is 0, and the number on admission when the number
-- present is 0. A dash is missing data all the same.
stay_results AS (
  SELECT patient_id, closing_record_id,
         COALESCE(BOOL_OR(present > on_admission), FALSE) AS has_new_or_worsened_ulcer,
         NOT BOOL_OR(
           (present IS NOT NULL OR (has_no_ulcer AND NOT is_present_dash))
           AND (on_admission IS NOT NULL
                OR ((has_no_ulcer OR COALESCE(present = 0, FALSE)) AND NOT is_on_admission_dash))
         ) AS is_every_kind_missing
  FROM ulcer_counts
  GROUP BY patient_id, closing_record_id
)
-- A new or worsened ulcer needs both numbers of a kind, so no excluded stay is in the numerator.
SELECT s.patient_id,
       COUNT(*) AS initial_population,
       SUM(CASE WHEN s.is_discharged_alive THEN 1 ELSE 0 END) AS denominator,
       SUM(CASE WHEN r.is_every_kind_missing THEN 1 ELSE 0 END) AS denominator_exclusion,
       SUM(CASE WHEN r.has_new_or_worsened_ulcer THEN 1 ELSE 0 END) AS numerator
FROM ltch_stays s
LEFT JOIN stay_results r ON r.patient_id = s.patient_id AND r.closing_record_id = s.closing_record_id
GROUP BY s.patient_id
