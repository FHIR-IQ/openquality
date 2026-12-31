/*
@name: NursingHomeIncontinenceLongStay
@title: Percent of Residents with New or Worsened Bowel or Bladder Incontinence (Long Stay)
@description: One row for each resident in the initial population, with 1 or 0 for each population.
@version: 0.1.0
@status: draft
*/
-- @param: measurement_period_start dateTime First moment of the target period, UTC
-- @param: measurement_period_end dateTime Last moment of the target period, UTC
-- @relatedDependency: http://openquality.us/ViewDefinition/nursing-home-incontinence-long-stay-mds_record_coding as mds_record_coding
-- @relatedDependency: http://openquality.us/ViewDefinition/nursing-home-incontinence-long-stay-mds_item as mds_item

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
         is_obra_admission OR is_five_day AS is_admission_or_five_day,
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
target_assessment AS (
  SELECT patient_id, record_id, target_date, is_admission_or_five_day
  FROM (
    SELECT d.patient_id, d.record_id, d.target_date, d.is_admission_or_five_day,
           ROW_NUMBER() OVER (PARTITION BY d.patient_id ORDER BY d.stream_position DESC) AS latest_first
    FROM data_stream d
    JOIN initial_population e ON e.patient_id = d.patient_id
    WHERE d.stream_position >= e.start_position
      AND d.has_qualifying_reason
      AND e.end_date - d.target_date <= 120
  ) candidates
  WHERE latest_first = 1
),

-- -------------------------------------------------------- 5. Prior assessment
-- MATERIALIZED changes no result. It makes a database work a step out once, and not
-- again for each resident.

-- The latest qualifying record of the episode dated 46 to 165 days before the target.
prior_assessment AS (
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

-- ------------------------------------------------------------ 6. Incontinence
-- The two assessments of each resident. The rules below apply to each of them.
assessments AS (
  SELECT patient_id, 'target' AS assessment, record_id FROM target_assessment
  UNION ALL
  SELECT patient_id, 'prior' AS assessment, record_id FROM prior_assessment
),
-- Lists of check boxes have a component for each checked box, so every component is
-- read here. A list with "none of the above", or any other answer, has been answered.
list_answers AS (
  SELECT patient_id, record_id, item_code AS item, has_answer,
         CASE WHEN answer_system = 'http://loinc.org' THEN answer_code END AS answer
  FROM mds_item
  WHERE item_system = 'http://loinc.org'
    AND item_code = '86624-4' -- H0100, appliances
),
-- "Is Checked": TRUE for a checked box, FALSE for an unchecked one, NULL for a dash or
-- no answer. The code of the single box decides when the record has it.
check_boxes AS MATERIALIZED (
  SELECT r.patient_id, r.assessment, box.name,
         CASE WHEN COUNT(single.item) > 0 THEN
                CASE WHEN BOOL_OR(single.answer = 'LA33-6') THEN TRUE   -- yes
                     WHEN BOOL_OR(single.answer = 'LA32-8') THEN FALSE  -- no
                END
              WHEN BOOL_OR(list.answer = box.checked_answer) THEN TRUE
              WHEN BOOL_OR(list.has_answer) THEN FALSE
         END AS is_checked
  FROM assessments r
  CROSS JOIN (VALUES
    -- name, code of the single box, code of the list, answer in the list
    ('indwelling catheter', '54762-0', '86624-4', 'LA27819-4'),
    ('ostomy', '54764-6', '86624-4', 'LA27821-0')
  ) AS box (name, single_item, list_item, checked_answer)
  LEFT JOIN answers single
    ON single.patient_id = r.patient_id AND single.record_id = r.record_id AND single.item = box.single_item
  LEFT JOIN list_answers list
    ON list.patient_id = r.patient_id AND list.record_id = r.record_id AND list.item = box.list_item
  GROUP BY r.patient_id, r.assessment, box.name
),
-- H0400 and H0300 each have a current and an older code. The current code decides
-- when the record has it, also when it carries a dash.
continence_answers AS MATERIALIZED (
  SELECT r.patient_id, r.assessment,
         CASE WHEN COUNT(CASE WHEN a.item = '95736-5' THEN 1 END) > 0 THEN '95736-5' ELSE '54771-1' END AS bowel_item,
         CASE WHEN COUNT(CASE WHEN a.item = '95735-7' THEN 1 END) > 0 THEN '95735-7' ELSE '54770-3' END AS bladder_item,
         -- B0100, comatose: only the answer "no" keeps the resident in.
         COALESCE(BOOL_OR(a.item = '54597-0' AND a.answer = 'LA32-8'), FALSE) AS is_not_comatose
  FROM assessments r
  LEFT JOIN answers a ON a.patient_id = r.patient_id AND a.record_id = r.record_id
  GROUP BY r.patient_id, r.assessment
),
-- 0 always continent, 1 occasionally, 2 frequently, 3 always incontinent, 9 not rated.
-- NULL: a dash or no answer.
continence_levels AS (
  SELECT r.patient_id, r.assessment, c.is_not_comatose,
         MIN(CASE WHEN a.item = c.bowel_item THEN
           CASE a.answer WHEN 'LA11042-1' THEN 0 WHEN 'LA11048-8' THEN 1 WHEN 'LA11049-6' THEN 2
                         WHEN 'LA11050-4' THEN 3 WHEN 'LA11051-2' THEN 9 END END) AS bowel,
         MIN(CASE WHEN a.item = c.bladder_item THEN
           CASE a.answer WHEN 'LA11042-1' THEN 0 WHEN 'LA11043-9' THEN 1 WHEN 'LA11044-7' THEN 2
                         WHEN 'LA11045-4' THEN 3 WHEN 'LA11046-2' THEN 9 END END) AS bladder
  FROM assessments r
  JOIN continence_answers c ON c.patient_id = r.patient_id AND c.assessment = r.assessment
  LEFT JOIN answers a ON a.patient_id = r.patient_id AND a.record_id = r.record_id
  GROUP BY r.patient_id, r.assessment, c.is_not_comatose
),
-- Comatose, indwelling catheter or ostomy, or no answer to one of these items.
excluding_conditions AS (
  SELECT l.patient_id, l.assessment
  FROM continence_levels l
  JOIN check_boxes b ON b.patient_id = l.patient_id AND b.assessment = l.assessment
  WHERE NOT l.is_not_comatose OR COALESCE(b.is_checked, TRUE)
),
incontinence AS (
  SELECT t.patient_id, t.is_admission_or_five_day,
         t.target_date AS target_date, p.target_date AS prior_date,
         -- New bowel incontinence, or a step up
         COALESCE(earlier.bowel = 0 AND latest.bowel IN (1, 2, 3), FALSE)
           OR COALESCE(earlier.bowel = 1 AND latest.bowel IN (2, 3), FALSE)
           OR COALESCE(earlier.bowel = 2 AND latest.bowel = 3, FALSE)
           -- Occasional bladder incontinence counts as a starting point, not as a new case.
           OR COALESCE(earlier.bladder IN (0, 1) AND latest.bladder IN (2, 3), FALSE)
           OR COALESCE(earlier.bladder = 2 AND latest.bladder = 3, FALSE) AS has_new_or_worsened_incontinence,
         earlier.bowel IS NULL OR latest.bowel IS NULL
           OR earlier.bladder IS NULL OR latest.bladder IS NULL AS has_item_without_answer
  FROM target_assessment t
  -- A resident without a prior assessment is not in the denominator.
  JOIN prior_assessment p ON p.patient_id = t.patient_id
  JOIN continence_levels latest ON latest.patient_id = t.patient_id AND latest.assessment = 'target'
  JOIN continence_levels earlier ON earlier.patient_id = t.patient_id AND earlier.assessment = 'prior'
),
denominator AS MATERIALIZED (
  SELECT i.patient_id, i.has_new_or_worsened_incontinence,
         i.is_admission_or_five_day
           OR i.prior_date < DATE '2023-10-01'
           OR i.target_date < DATE '2023-10-01'
           OR i.patient_id IN (SELECT patient_id FROM excluding_conditions)
           OR (NOT i.has_new_or_worsened_incontinence AND i.has_item_without_answer) AS is_excluded
  FROM incontinence i
)
SELECT i.patient_id,
       1 AS initial_population,
       CASE WHEN d.patient_id IS NOT NULL THEN 1 ELSE 0 END AS denominator,
       CASE WHEN d.is_excluded THEN 1 ELSE 0 END AS denominator_exclusion,
       CASE WHEN d.has_new_or_worsened_incontinence AND NOT d.is_excluded THEN 1 ELSE 0 END AS numerator
FROM initial_population i
LEFT JOIN denominator d ON d.patient_id = i.patient_id
