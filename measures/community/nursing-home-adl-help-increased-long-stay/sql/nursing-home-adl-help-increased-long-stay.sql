/*
@name: NursingHomeADLHelpIncreasedLongStay
@title: Percent of Residents Whose Need for Help with Activities of Daily Living Has Increased (Long Stay)
@description: One row for each resident in the initial population, with 1 or 0 for each population.
@version: 0.1.0
@status: draft
*/
-- @param: measurement_period_start dateTime First moment of the target period, UTC
-- @param: measurement_period_end dateTime Last moment of the target period, UTC
-- @relatedDependency: http://openquality.us/ViewDefinition/nursing-home-adl-help-increased-long-stay-mds_record_coding as mds_record_coding
-- @relatedDependency: http://openquality.us/ViewDefinition/nursing-home-adl-help-increased-long-stay-mds_item as mds_item

-- ------------------------------------------------ 1. MDS records, oldest first
WITH mds_observations AS (
  -- DISTINCT, because a record can carry a whole-instrument code and an item set code.
  SELECT DISTINCT patient_id, record_id, COALESCE(facility, '') AS facility,
         DATE_TRUNC('second', CAST(issued AS TIMESTAMPTZ)) AS issued_second
  FROM mds_record_coding
  WHERE status IN ('final', 'amended', 'corrected')
    AND system = 'http://loinc.org'
    -- Swing bed item sets (SP, SD) are left out: they come from hospitals, not nursing homes.
    AND code IN (
      -- Whole instrument, every version
      '108256-9', '103563-3', '101104-8', '90472-2', '88956-8', '88278-7', '86521-2', '54580-6',
      -- Item sets of version 1.20.1
      '108255-1', '108258-5', '108263-5', '108257-7', '108261-9', '108262-7', '108260-1',
      -- Item sets of version 1.19.1
      '103564-1', '104554-1', '104552-5', '104606-9', '105008-7', '105201-8', '104608-5',
      -- Item sets of version 1.18.11
      '101105-5', '101106-3', '101110-5', '101107-1', '101108-9', '101109-7', '101111-3',
      -- Item sets of version 1.17
      '90473-0', '90475-5', '90474-8', '90477-1', '90479-7', '90478-9', '90480-5', '90481-3',
      -- Item sets of version 1.16.1
      '88954-3', '88955-0', '88949-3', '88945-1', '88953-5', '88948-5', '88951-9', '88947-7',
      '88952-7', '88946-9',
      -- Item sets of version 1.15.1
      '88282-9', '88292-8', '88287-8', '88283-7', '88281-1', '88286-0', '88279-5', '88285-2',
      '88280-3', '88284-5',
      -- Item sets of version 1.14.1
      '86522-0', '86856-2', '86872-9', '86875-2', '86877-8', '86870-3', '86873-7', '86874-5',
      '86871-1'
    )
),
-- Where a record repeats an item, the first one is read, even if it has no answer.
answers AS (
  SELECT patient_id, record_id, item_code AS item,
         CASE WHEN answer_system = 'http://loinc.org' THEN answer_code END AS answer,
         -- The date as recorded. A date without a day cannot place a record and is not used.
         CASE WHEN LENGTH(answer_date) >= 10 THEN CAST(SUBSTRING(answer_date FROM 1 FOR 10) AS DATE) END AS answer_date
  FROM (
    SELECT i.*, MIN(item_position) OVER (PARTITION BY patient_id, record_id, item_code) AS first_position
    FROM mds_item i
    WHERE item_system = 'http://loinc.org'
  ) numbered
  WHERE item_position = first_position
),
-- One row for each record, with the items that place it in time and say what it is.
record_items AS (
  SELECT o.patient_id, o.record_id, o.facility, o.issued_second,
         -- A0310F, entry/discharge reporting
         COALESCE(BOOL_OR(a.item = '58108-2' AND a.answer = 'LA12627-8'), FALSE) AS is_entry,
         COALESCE(BOOL_OR(a.item = '58108-2' AND a.answer = 'LA12628-6'), FALSE) AS is_return_not_anticipated,
         COALESCE(BOOL_OR(a.item = '58108-2' AND a.answer = 'LA12629-4'), FALSE) AS is_return_anticipated,
         COALESCE(BOOL_OR(a.item = '58108-2' AND a.answer = 'LA12630-2'), FALSE) AS is_death,
         COALESCE(BOOL_OR(a.item = '58108-2' AND a.answer = 'LA9-3'), FALSE) AS is_neither,
         -- A0310A, OBRA reason for assessment: 01 admission; 01, 03, 04, 05 comprehensive; 01 to 06 any
         COALESCE(BOOL_OR(a.item = '54583-0' AND a.answer = 'LA10-4'), FALSE) AS is_obra_admission,
         COALESCE(BOOL_OR(a.item = '54583-0'
           AND a.answer IN ('LA10-4', 'LA12-0', 'LA13-8', 'LA10888-8')), FALSE) AS is_comprehensive,
         COALESCE(BOOL_OR(a.item = '54583-0'
           AND a.answer IN ('LA10-4', 'LA15-3', 'LA12-0', 'LA13-8', 'LA10888-8', 'LA10889-6')), FALSE) AS is_obra,
         -- A0310B, PPS 5-day assessment
         COALESCE(BOOL_OR(a.item = '54584-8' AND a.answer = 'LA10894-6'), FALSE) AS is_five_day,
         -- A1700, type of entry
         COALESCE(BOOL_OR(a.item = '54590-5' AND a.answer = 'LA54-2'), FALSE) AS is_reentry,
         MAX(CASE WHEN a.item = '50786-3' THEN a.answer_date END) AS entry_date,      -- A1600
         MAX(CASE WHEN a.item = '52525-3' THEN a.answer_date END) AS discharge_date,  -- A2000
         MAX(CASE WHEN a.item = '54593-9' THEN a.answer_date END) AS assessment_date  -- A2300
  FROM mds_observations o
  JOIN answers a ON a.patient_id = o.patient_id AND a.record_id = o.record_id
  GROUP BY o.patient_id, o.record_id, o.facility, o.issued_second
),
mds_records AS (
  SELECT patient_id, record_id, facility, issued_second, entry_date,
         is_reentry, is_return_anticipated,
         CASE WHEN is_entry THEN 'entry'
              WHEN is_return_not_anticipated OR is_return_anticipated OR is_death THEN 'discharge'
              WHEN is_neither THEN 'assessment'
         END AS kind,
         CASE WHEN is_entry THEN entry_date
              WHEN is_return_not_anticipated OR is_return_anticipated OR is_death THEN discharge_date
              WHEN is_neither THEN assessment_date
         END AS target_date,
         is_obra OR is_five_day OR is_return_not_anticipated OR is_return_anticipated AS has_qualifying_reason,
         -- Greatest number of days an entry can precede this record, if the entry record is missing.
         CASE WHEN is_five_day THEN 7
              WHEN is_obra_admission THEN 13
              WHEN is_obra THEN 106
         END AS longest_days_since_entry,
         -- Order of records that share a target date.
         CASE WHEN is_entry THEN 1
              WHEN is_death THEN 10
              WHEN is_return_anticipated THEN 9
              WHEN is_return_not_anticipated THEN 8
              WHEN is_comprehensive THEN 7
              WHEN is_obra THEN 6
              WHEN is_five_day THEN 5
              ELSE 2
         END AS record_rank
  FROM record_items
),
-- newest_first = 1 is the resident's latest record in any facility. The record id
-- settles only what the specification leaves open: records alike in all else.
dated_records AS (
  SELECT r.*,
         ROW_NUMBER() OVER (
           PARTITION BY patient_id
           ORDER BY target_date DESC, record_rank DESC, issued_second DESC NULLS LAST, record_id DESC
         ) AS newest_first
  FROM mds_records r
  WHERE target_date <= CAST(:measurement_period_end AS DATE)
),
-- Stays and episodes never cross facilities.
facility_records AS (
  SELECT r.*,
         LEAD(r.kind) OVER (PARTITION BY r.patient_id ORDER BY r.newest_first DESC) AS next_kind
  FROM dated_records r
  JOIN dated_records latest
    ON latest.patient_id = r.patient_id AND latest.newest_first = 1 AND latest.facility = r.facility
),
-- Of adjacent entry records, and of adjacent discharge records, only the last counts.
data_stream AS (
  SELECT f.*,
         ROW_NUMBER() OVER (PARTITION BY patient_id ORDER BY newest_first DESC) AS stream_position
  FROM facility_records f
  WHERE kind = 'assessment' OR next_kind IS NULL OR next_kind <> kind
),

-- ------------------------------------------------------------------- 2. Stays
with_previous AS (
  SELECT d.*,
         LAG(kind) OVER (PARTITION BY patient_id ORDER BY stream_position) AS previous_kind,
         LAG(target_date) OVER (PARTITION BY patient_id ORDER BY stream_position) AS previous_date,
         LAG(is_return_anticipated) OVER (PARTITION BY patient_id ORDER BY stream_position) AS previous_return_anticipated
  FROM data_stream d
),
-- A stay starts at an entry record. Where that record is missing, it starts at
-- the first record after a discharge, or at the first record of all.
stay_starts AS (
  SELECT w.*,
         LEAD(stream_position) OVER (PARTITION BY patient_id ORDER BY stream_position) AS next_start,
         CASE WHEN longest_days_since_entry IS NULL THEN COALESCE(entry_date, target_date)
              WHEN entry_date BETWEEN target_date - longest_days_since_entry AND target_date THEN entry_date
              ELSE target_date - longest_days_since_entry
         END AS tentative_entry_date
  FROM with_previous w
  WHERE previous_kind IS NULL OR kind = 'entry' OR previous_kind = 'discharge'
),
stay_bounds AS (
  SELECT s.patient_id, s.stream_position, s.previous_kind, s.previous_date, s.previous_return_anticipated, s.is_reentry,
         CASE WHEN s.kind = 'entry' THEN s.entry_date
              WHEN s.previous_kind IS NULL THEN s.tentative_entry_date
              ELSE GREATEST(s.previous_date + 1, s.tentative_entry_date)
         END AS start_date,
         s.next_start IS NULL AND final_record.kind <> 'discharge' AS is_ongoing,
         CASE WHEN s.next_start IS NULL AND final_record.kind <> 'discharge' THEN CAST(:measurement_period_end AS DATE)
              ELSE final_record.target_date
         END AS end_date,
         s.next_start IS NULL AS is_latest_stay
  FROM stay_starts s
  -- The last record of the stay: the one before the next stay, or the last of all.
  JOIN (
    SELECT patient_id, stream_position, kind, target_date,
           LEAD(stream_position) OVER (PARTITION BY patient_id ORDER BY stream_position) AS following_position
    FROM data_stream
  ) final_record
    ON final_record.patient_id = s.patient_id
   AND (final_record.following_position = s.next_start
        OR (final_record.following_position IS NULL AND s.next_start IS NULL))
),
stays AS (
  SELECT patient_id, stream_position, end_date, is_latest_stay,
         CASE WHEN previous_kind IS NULL THEN TRUE
              WHEN previous_kind = 'discharge' THEN NOT (previous_return_anticipated AND start_date - previous_date <= 30)
              ELSE NOT is_reentry
         END AS is_admission,
         -- The day of discharge is not a day in the facility, unless it is also the day of
         -- entry. The last day of the target period is one for a resident still there.
         CASE WHEN is_ongoing THEN end_date - start_date + 1
              ELSE GREATEST(1, end_date - start_date)
         END AS days_in_facility
  FROM stay_bounds
),

-- ---------------------------------------------------------- 3. Latest episode
latest_episode AS (
  SELECT s.patient_id, a.start_position,
         MAX(CASE WHEN s.is_latest_stay THEN s.end_date END) AS end_date,
         SUM(s.days_in_facility) AS cumulative_days_in_facility
  FROM stays s
  JOIN (
    SELECT patient_id, MAX(stream_position) AS start_position
    FROM stays
    WHERE is_admission
    GROUP BY patient_id
  ) a ON a.patient_id = s.patient_id AND s.stream_position >= a.start_position
  GROUP BY s.patient_id, a.start_position
),
initial_population AS (
  SELECT patient_id, start_position, end_date
  FROM latest_episode
  WHERE end_date >= CAST(:measurement_period_start AS DATE)
    AND cumulative_days_in_facility >= 101
),

-- ------------------------------------------------------- 4. Target assessment
target_assessment AS MATERIALIZED (
  SELECT patient_id, record_id, target_date
  FROM (
    SELECT d.patient_id, d.record_id, d.target_date,
           ROW_NUMBER() OVER (PARTITION BY d.patient_id ORDER BY d.stream_position DESC) AS latest_first
    FROM data_stream d
    JOIN initial_population e ON e.patient_id = d.patient_id
    WHERE d.stream_position >= e.start_position
      AND d.has_qualifying_reason
      AND e.end_date - d.target_date <= 120
  ) candidates
  WHERE latest_first = 1
),

-- --------------------------------------------------------- 5. Prior assessment
-- MATERIALIZED changes no result. It makes a database work a step out once, and not
-- again for each resident.

-- The latest qualifying record of the episode dated 46 to 165 days before the target.
prior_assessment AS MATERIALIZED (
  SELECT patient_id, record_id, target_date
  FROM (
    SELECT d.patient_id, d.record_id, d.target_date,
           ROW_NUMBER() OVER (PARTITION BY d.patient_id ORDER BY d.stream_position DESC) AS latest_first
    FROM data_stream d
    JOIN initial_population e ON e.patient_id = d.patient_id
    JOIN target_assessment t ON t.patient_id = d.patient_id
    WHERE d.stream_position >= e.start_position
      AND d.has_qualifying_reason
      AND t.target_date - d.target_date BETWEEN 46 AND 165
  ) candidates
  WHERE latest_first = 1
),

-- --------------------------------------------------------- 6. Daily activities
-- "Level Of Answer": 6 is independent and 1 is dependent. An activity that was not
-- attempted (07, 09, 10 or 88) counts as 1. One row for each time a record has the item.
answer_levels AS (
  SELECT patient_id, record_id, item_code AS item, item_position,
         MAX(CASE WHEN answer_system = 'http://loinc.org' THEN
           CASE answer_code
             WHEN 'LA9983-3' THEN 6   -- independent
             WHEN 'LA10073-7' THEN 5  -- setup or clean-up assistance
             WHEN 'LA28225-3' THEN 4  -- supervision or touching assistance
             WHEN 'LA10055-4' THEN 3  -- partial or moderate assistance
             WHEN 'LA11759-0' THEN 2  -- substantial or maximal assistance
             WHEN 'LA27665-1' THEN 1  -- dependent
             WHEN 'LA10058-8' THEN 1  -- not attempted, refused
             WHEN 'LA28226-1' THEN 1  -- not attempted, not applicable
             WHEN 'LA28227-9' THEN 1  -- not attempted, environment
             WHEN 'LA26735-3' THEN 1  -- not attempted, medical or safety
           END
         END) AS level
  FROM mds_item
  WHERE item_system = 'http://loinc.org'
    AND item_code IN ('95010-5', '95008-9', '95019-6', '95006-3')
  GROUP BY patient_id, record_id, item_code, item_position
),
-- No level for a dash, or for an item sent twice with different answers, because the
-- LOINC code does not say which MDS column an answer is from.
performance_levels AS MATERIALIZED (
  SELECT patient_id, record_id, item,
         CASE WHEN COUNT(level) = COUNT(*) AND MIN(level) = MAX(level) THEN MIN(level) END AS level
  FROM answer_levels
  GROUP BY patient_id, record_id, item
),
-- One row for each of the four activities, with its level on both assessments.
activity_levels AS (
  SELECT t.patient_id, activity.item, prior.level AS prior_level, target.level AS target_level
  FROM target_assessment t
  JOIN prior_assessment p ON p.patient_id = t.patient_id
  CROSS JOIN (VALUES
    ('95010-5'),  -- GG0170B, sit to lying
    ('95008-9'),  -- GG0170D, sit to stand
    ('95019-6'),  -- GG0130A, eating
    ('95006-3')   -- GG0170F, toilet transfer
  ) AS activity (item)
  LEFT JOIN performance_levels prior
    ON prior.patient_id = p.patient_id AND prior.record_id = p.record_id AND prior.item = activity.item
  LEFT JOIN performance_levels target
    ON target.patient_id = t.patient_id AND target.record_id = t.record_id AND target.item = activity.item
),
-- An activity with a level on only one assessment cannot show a change.
activity_changes AS (
  SELECT patient_id,
         -- Two levels lower in one activity, or one level lower in two.
         COUNT(CASE WHEN target_level - prior_level < -1 THEN 1 END) >= 1
           OR COUNT(CASE WHEN target_level - prior_level < 0 THEN 1 END) >= 2 AS need_for_help_has_increased,
         COUNT(CASE WHEN prior_level IS NULL OR target_level IS NULL THEN 1 END) >= 1 AS has_activity_without_level,
         -- At least three at the lowest level, and the fourth no more than one above it.
         COUNT(CASE WHEN prior_level = 1 THEN 1 END) >= 3
           AND COUNT(CASE WHEN prior_level <= 2 THEN 1 END) = 4 AS prior_has_no_room_for_decline
  FROM activity_levels
  GROUP BY patient_id
),
-- Hospice care is a box in a list. The list has one component for each checked box, or one
-- for "none of the above", so every component is read. One dash leaves it unanswered.
treatments AS MATERIALIZED (
  SELECT patient_id, record_id,
         BOOL_AND(has_answer) AS is_answered,
         COALESCE(BOOL_OR(answer_system = 'http://loinc.org' AND answer_code = 'LA6217-9'), FALSE) AS has_hospice_care
  FROM mds_item
  WHERE item_system = 'http://loinc.org'
    AND item_code = '86761-4' -- O0110b, treatments while a resident
  GROUP BY patient_id, record_id
),
-- Comatose and end of life are read on the target assessment only. For B0100 and J1400
-- only the answer "no" keeps the resident in.
target_conditions AS (
  SELECT t.patient_id,
         COALESCE(BOOL_OR(a.item = '54597-0' AND a.answer = 'LA32-8'), FALSE) AS is_not_comatose,
         COALESCE(BOOL_OR(a.item = '54846-1' AND a.answer = 'LA32-8'), FALSE) AS has_longer_life_expectancy
  FROM target_assessment t
  LEFT JOIN answers a ON a.patient_id = t.patient_id AND a.record_id = t.record_id
  GROUP BY t.patient_id
),
denominator AS (
  SELECT t.patient_id, g.need_for_help_has_increased,
         -- Earlier assessments belong to version 15 of the manual.
         t.target_date < DATE '2023-10-01'
           OR p.target_date < DATE '2023-10-01'
           OR g.prior_has_no_room_for_decline
           OR NOT c.is_not_comatose
           OR NOT c.has_longer_life_expectancy
           OR COALESCE(h.has_hospice_care, FALSE)
           OR NOT COALESCE(h.is_answered, FALSE)
           OR (NOT g.need_for_help_has_increased AND g.has_activity_without_level) AS is_excluded
  FROM target_assessment t
  JOIN prior_assessment p ON p.patient_id = t.patient_id
  JOIN activity_changes g ON g.patient_id = t.patient_id
  JOIN target_conditions c ON c.patient_id = t.patient_id
  LEFT JOIN treatments h ON h.patient_id = t.patient_id AND h.record_id = t.record_id
)
SELECT i.patient_id,
       1 AS initial_population,
       CASE WHEN d.patient_id IS NOT NULL THEN 1 ELSE 0 END AS denominator,
       CASE WHEN d.is_excluded THEN 1 ELSE 0 END AS denominator_exclusion,
       CASE WHEN d.need_for_help_has_increased AND NOT d.is_excluded THEN 1 ELSE 0 END AS numerator
FROM initial_population i
LEFT JOIN denominator d ON d.patient_id = i.patient_id
