/*
@name: HomeHealthImprovementOralMedications
@title: Improvement in Management of Oral Medications
@description: One row for each patient with a reported quality episode, with the number of episodes in each population.
@version: 0.1.0
@status: draft
*/
-- @param: measurement_period_start dateTime First moment of the measurement period, UTC
-- @param: measurement_period_end dateTime Last moment of the measurement period, UTC
-- @relatedDependency: http://openquality.us/ViewDefinition/home-health-improvement-oral-medications-patient as patient
-- @relatedDependency: http://openquality.us/ViewDefinition/home-health-improvement-oral-medications-oasis_record_coding as oasis_record_coding
-- @relatedDependency: http://openquality.us/ViewDefinition/home-health-improvement-oral-medications-oasis_performer as oasis_performer
-- @relatedDependency: http://openquality.us/ViewDefinition/home-health-improvement-oral-medications-oasis_item as oasis_item

-- Home health quality episodes in which the patient got better at taking oral medicines between the
-- start or resumption of care and discharge. This is the observed result, not adjusted for risk.
-- Sections 1 and 2 build the quality episodes and hold nothing about this measure. Section 3 is the measure.

-- ----------------------------------------------------------- 1. OASIS records
WITH oasis_observations AS (
  -- DISTINCT, because a record can carry a whole-instrument code and a time point code.
  SELECT DISTINCT patient_id, record_id,
         DATE_TRUNC('second', CAST(issued AS TIMESTAMPTZ)) AS issued_second
  FROM oasis_record_coding
  WHERE status IN ('final', 'amended', 'corrected')
    AND system = 'http://loinc.org'
    AND code IN (
      -- Version E2: whole instrument, start, resumption, transfer, death, discharge
      '108290-8', '108291-6', '108292-4', '108294-0', '108295-7', '108293-2',
      -- Version E1: whole instrument, start, resumption, transfer, death, discharge
      '106524-2', '106523-4', '106525-9', '106527-5', '106526-7', '106529-1',
      -- Version E: whole instrument, start, resumption, transfer, death, discharge
      '99130-7', '99131-5', '99160-4', '99174-5', '99158-8', '99178-6',
      -- Version D and D1: whole instrument (D1, then D), start, resumption, transfer, death, discharge
      '93055-2', '88372-8', '88373-6', '88368-6', '88367-8', '88370-2', '88371-0',
      -- Version C2: whole instrument, start, resumption, transfer, death, discharge
      '86905-7', '85907-4', '86189-8', '86259-9', '86261-5', '86264-9'
    )
),
-- The first performer that is an organization. A clinician can be listed too and is passed over.
agencies AS (
  SELECT patient_id, record_id, COALESCE(reference, identifier) AS agency
  FROM (
    SELECT p.*, ROW_NUMBER() OVER (PARTITION BY patient_id, record_id ORDER BY performer_position) AS listed
    FROM oasis_performer p
    WHERE type = 'Organization' OR reference LIKE '%Organization/%'
  ) organizations
  WHERE listed = 1
),
-- A row for each code of each coded answer. Only M0150 is read past its first answer.
coded_answers AS (
  SELECT patient_id, record_id, item_code AS item,
         CASE WHEN answer_system = 'http://loinc.org' THEN answer_code END AS answer,
         item_position = MIN(item_position) OVER (PARTITION BY patient_id, record_id, item_code) AS is_first_answer
  FROM oasis_item
  WHERE item_system = 'http://loinc.org' AND has_coded_answer
),
-- The number of the M0100 answer, reason for assessment. Follow-up records (04, 05) get none and drop out.
reasons AS (
  SELECT patient_id, record_id,
         MIN(CASE answer
               WHEN 'LA6390-4' THEN 1  -- start of care
               WHEN 'LA6366-4' THEN 3  -- resumption of care
               WHEN 'LA6402-7' THEN 6  -- transfer, not discharged
               WHEN 'LA6401-9' THEN 7  -- transfer, discharged
               WHEN 'LA6179-1' THEN 8  -- death at home
               WHEN 'LA6184-1' THEN 9  -- discharge from agency
             END) AS reason
  FROM coded_answers
  WHERE item = '57200-8' AND is_first_answer
  GROUP BY patient_id, record_id
),
-- M0150, current payment sources: Medicare and Medicaid, each fee-for-service or managed care.
-- A record that does not answer the item has no row here.
payers AS (
  SELECT patient_id, record_id,
         COALESCE(BOOL_OR(answer IN ('LA6259-1', 'LA12092-5', 'LA6257-5', 'LA6256-7')), FALSE) AS is_medicare_or_medicaid
  FROM coded_answers
  WHERE item = '57199-2'
  GROUP BY patient_id, record_id
),
-- Dates as recorded. A date without a day cannot place a record and is not used.
item_dates AS (
  SELECT patient_id, record_id,
         MAX(CASE WHEN item = '46497-4' THEN answer_date END) AS start_of_care,                  -- M0030
         MAX(CASE WHEN item = '46498-2' THEN answer_date END) AS resumption_date,                -- M0032
         MAX(CASE WHEN item = '46582-3' THEN answer_date END) AS discharge_transfer_death_date  -- M0906
  FROM (
    SELECT patient_id, record_id, item_code AS item, item_position,
           CASE WHEN LENGTH(answer_date) >= 10 THEN CAST(SUBSTRING(answer_date FROM 1 FOR 10) AS DATE) END AS answer_date,
           MIN(item_position) OVER (PARTITION BY patient_id, record_id, item_code) AS first_position
    FROM oasis_item
    WHERE item_system = 'http://loinc.org'
  ) dated
  WHERE item_position = first_position
  GROUP BY patient_id, record_id
),
dated_oasis_records AS (
  SELECT o.patient_id, o.record_id, o.issued_second,
         -- Records that name no organization are grouped together.
         COALESCE(a.agency, '') AS agency,
         d.start_of_care, r.reason, p.is_medicare_or_medicaid,
         CASE WHEN r.reason = 1 THEN d.start_of_care
              WHEN r.reason = 3 THEN d.resumption_date
              WHEN r.reason >= 6 THEN d.discharge_transfer_death_date
         END AS effective_date
  FROM oasis_observations o
  JOIN reasons r ON r.patient_id = o.patient_id AND r.record_id = o.record_id
  JOIN item_dates d ON d.patient_id = o.patient_id AND d.record_id = o.record_id
  LEFT JOIN agencies a ON a.patient_id = o.patient_id AND a.record_id = o.record_id
  LEFT JOIN payers p ON p.patient_id = o.patient_id AND p.record_id = o.record_id
),
-- Of several records for the same agency, start of care date, reason and effective date,
-- only the one issued last is kept. The record id settles a tie.
oasis_records AS (
  SELECT *
  FROM (
    SELECT d.*,
           ROW_NUMBER() OVER (
             PARTITION BY patient_id, agency, start_of_care, reason, effective_date
             ORDER BY issued_second DESC NULLS LAST, record_id DESC
           ) AS latest_first
    FROM dated_oasis_records d
    WHERE start_of_care IS NOT NULL AND effective_date IS NOT NULL
  ) versions
  WHERE latest_first = 1
),

-- -------------------------------------------------------- 2. Quality episodes
-- Each record beside the next one for the same agency and start of care date.
paired_records AS (
  SELECT patient_id, record_id, reason, effective_date, is_medicare_or_medicaid,
         LEAD(record_id) OVER (PARTITION BY patient_id, agency, start_of_care ORDER BY effective_date, reason) AS next_record_id,
         LEAD(reason) OVER (PARTITION BY patient_id, agency, start_of_care ORDER BY effective_date, reason) AS next_reason,
         LEAD(effective_date) OVER (PARTITION BY patient_id, agency, start_of_care ORDER BY effective_date, reason) AS next_date,
         LEAD(is_medicare_or_medicaid) OVER (PARTITION BY patient_id, agency, start_of_care ORDER BY effective_date, reason) AS next_is_medicare_or_medicaid,
         -- The answer on the start of care record. There is at most one such record in the group.
         BOOL_OR(CASE WHEN reason = 1 THEN is_medicare_or_medicaid END)
           OVER (PARTITION BY patient_id, agency, start_of_care) AS start_of_care_is_medicare_or_medicaid
  FROM oasis_records
),
-- A quality episode is a start or resumption of care whose next record is a transfer, death or
-- discharge. A start with another start after it, and an end with no start before it, belong to none.
quality_episodes AS (
  SELECT patient_id,
         record_id AS start_record_id, effective_date AS start_date,
         next_record_id AS end_record_id, next_date AS end_date, next_reason AS end_reason,
         -- M0150 is asked at the start of care only, so a resumption takes the answer from there.
         COALESCE(is_medicare_or_medicaid, start_of_care_is_medicare_or_medicaid,
                  next_is_medicare_or_medicaid, FALSE) AS is_medicare_or_medicaid
  FROM paired_records
  WHERE reason IN (1, 3) AND next_reason IN (6, 7, 8, 9)
),
-- FHIR allows a birth date without a day or month. It is then read as the latest day it can be,
-- so that only a patient who is certainly an adult counts as one.
eighteenth_birthdays AS (
  SELECT patient_id,
         CAST(CASE LENGTH(birth_date)
                WHEN 4 THEN CAST(birth_date || '-12-31' AS DATE)
                WHEN 7 THEN CAST(birth_date || '-01' AS DATE) + INTERVAL '1 month' - INTERVAL '1 day'
                ELSE CAST(SUBSTRING(birth_date FROM 1 FOR 10) AS DATE)
              END + INTERVAL '18 years' AS DATE) AS turns_18
  FROM patient
),
reported_episodes AS (
  SELECT e.*
  FROM quality_episodes e
  JOIN eighteenth_birthdays b ON b.patient_id = e.patient_id AND b.turns_18 <= e.start_date
  WHERE e.end_date BETWEEN CAST(:measurement_period_start AS DATE) AND CAST(:measurement_period_end AS DATE)
    AND e.start_date >= DATE '2017-01-01'
    AND e.is_medicare_or_medicaid
),

-- ------------------------------------------- 3. Change from start to discharge
measure_answers AS (
  SELECT patient_id, record_id,
         -- The number of the M2020 answer, management of oral medications. A higher number is a worse level.
         MIN(CASE
           WHEN item = '57285-9' AND answer = 'LA6135-3'  THEN 0  -- takes oral medicines independently
           WHEN item = '57285-9' AND answer = 'LA12322-6' THEN 1  -- takes oral medicines if prepared or charted by another
           WHEN item = '57285-9' AND answer = 'LA12323-4' THEN 2  -- takes oral medicines if reminded
           WHEN item = '57285-9' AND answer = 'LA12324-2' THEN 3  -- takes oral medicines only if given by another
         END) AS level,
         BOOL_OR(item = '57285-9') AS has_medication_answer,
         BOOL_OR(item = '57285-9' AND answer = 'LA6290-6') AS has_no_oral_medicines,  -- answer NA
         -- M1700 cognitive functioning = 4, or NA in M1710 (when confused) or M1720 (when anxious)
         BOOL_OR((item = '46589-8' AND answer = 'LA6399-5')
                 OR (item IN ('58104-1', '86495-9') AND answer = 'LA6335-9')) AS is_nonresponsive,
         -- M2420 discharge disposition = 3, non-institutional hospice
         BOOL_OR(item = '55128-3' AND answer = 'LA12376-2') AS is_to_hospice
  FROM coded_answers
  WHERE is_first_answer
  GROUP BY patient_id, record_id
),
-- The start record is the start of care record, or the resumption record when care resumed.
-- Without an answer on either record no improvement can be shown.
episodes_ending_in_discharge AS (
  SELECT e.patient_id, e.end_record_id,
         COALESCE(last_answers.level < first_answers.level, FALSE) AS is_improved,
         COALESCE(first_answers.level = 0, FALSE)  -- already at the best level
           OR COALESCE(first_answers.is_nonresponsive, FALSE)
           -- No answer at the start means that the item was skipped.
           OR NOT COALESCE(first_answers.has_medication_answer, FALSE)
           OR COALESCE(first_answers.has_no_oral_medicines, FALSE)
           OR COALESCE(last_answers.has_no_oral_medicines, FALSE)
           OR COALESCE(last_answers.is_to_hospice, FALSE) AS is_excluded
  FROM reported_episodes e
  LEFT JOIN measure_answers first_answers
    ON first_answers.patient_id = e.patient_id AND first_answers.record_id = e.start_record_id
  LEFT JOIN measure_answers last_answers
    ON last_answers.patient_id = e.patient_id AND last_answers.record_id = e.end_record_id
  WHERE e.end_reason = 9
)
-- Each episode is counted by its end record.
SELECT r.patient_id,
       COUNT(*) AS initial_population,
       COUNT(d.end_record_id) AS denominator,
       COUNT(CASE WHEN d.is_excluded THEN 1 END) AS denominator_exclusion,
       -- An episode that is excluded from the denominator is not counted in the numerator.
       COUNT(CASE WHEN d.is_improved AND NOT d.is_excluded THEN 1 END) AS numerator
FROM reported_episodes r
LEFT JOIN episodes_ending_in_discharge d
  ON d.patient_id = r.patient_id AND d.end_record_id = r.end_record_id
GROUP BY r.patient_id
