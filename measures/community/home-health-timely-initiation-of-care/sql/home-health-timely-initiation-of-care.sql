/*
@name: HomeHealthTimelyInitiationOfCare
@title: Timely Initiation of Care
@description: One row for each patient with a reported quality episode, with the number of episodes in each population.
@version: 0.1.0
@status: draft
*/
-- @param: measurement_period_start dateTime First moment of the measurement period, UTC
-- @param: measurement_period_end dateTime Last moment of the measurement period, UTC
-- @relatedDependency: http://openquality.us/ViewDefinition/home-health-timely-initiation-of-care-patient as patient
-- @relatedDependency: http://openquality.us/ViewDefinition/home-health-timely-initiation-of-care-oasis_record_coding as oasis_record_coding
-- @relatedDependency: http://openquality.us/ViewDefinition/home-health-timely-initiation-of-care-oasis_item as oasis_item

-- -------------------------------------------- 1. OASIS records, oldest first
WITH oasis_observations AS (
  -- DISTINCT, because a record can carry a whole-instrument code and a time point code.
  SELECT DISTINCT patient_id, record_id, COALESCE(agency, '') AS agency,
         DATE_TRUNC('second', CAST(issued AS TIMESTAMPTZ)) AS issued_second
  FROM oasis_record_coding
  WHERE status IN ('final', 'amended', 'corrected')
    AND system = 'http://loinc.org'
    -- Whole instrument, start of care, resumption of care, transfer, death at home, discharge
    AND code IN (
      '108290-8', '108291-6', '108292-4', '108294-0', '108295-7', '108293-2',  -- OASIS-E2
      '106524-2', '106523-4', '106525-9', '106527-5', '106526-7', '106529-1',  -- OASIS-E1
      '99130-7', '99131-5', '99160-4', '99174-5', '99158-8', '99178-6',        -- OASIS-E
      '93055-2',                                                               -- OASIS-D1, whole instrument
      '88372-8', '88373-6', '88368-6', '88367-8', '88370-2', '88371-0',        -- OASIS-D, and D1 by time point
      '86905-7', '85907-4', '86189-8', '86259-9', '86261-5', '86264-9'         -- OASIS-C2
    )
),
-- Where a record repeats an item, a date is read from the first one, even if it has no
-- date, and a single coded answer from the first one that has a coded answer.
answers AS (
  SELECT patient_id, record_id, item_code AS item, has_coded_answer,
         CASE WHEN absent_reason_system = 'http://terminology.hl7.org/CodeSystem/data-absent-reason'
              THEN absent_reason_code END AS absent_reason,
         CASE WHEN answer_system = 'http://loinc.org' THEN answer_code END AS answer,
         item_position = MIN(CASE WHEN has_coded_answer THEN item_position END)
           OVER (PARTITION BY patient_id, record_id, item_code) AS is_first_coded,
         -- The date as recorded. A date without a day cannot place a record and is not used.
         CASE WHEN item_position = MIN(item_position) OVER (PARTITION BY patient_id, record_id, item_code)
                AND LENGTH(answer_date) >= 10
              THEN CAST(SUBSTRING(answer_date FROM 1 FOR 10) AS DATE) END AS first_date
  FROM oasis_item
  WHERE item_system = 'http://loinc.org'
),
-- One row for each record, with the items that place it in time, say what it is and who pays.
record_items AS (
  SELECT o.patient_id, o.record_id, o.agency, o.issued_second,
         -- M0100, reason for assessment. Follow-up records (04, 05) get no reason and drop out.
         MIN(CASE WHEN a.item = '57200-8' AND a.is_first_coded THEN
               CASE a.answer WHEN 'LA6390-4' THEN 1    -- start of care
                             WHEN 'LA6366-4' THEN 3    -- resumption of care
                             WHEN 'LA6402-7' THEN 6    -- transfer, not discharged
                             WHEN 'LA6401-9' THEN 7    -- transfer, discharged
                             WHEN 'LA6179-1' THEN 8    -- death at home
                             WHEN 'LA6184-1' THEN 9    -- discharge from agency
               END END) AS reason,
         MAX(CASE WHEN a.item = '46497-4' THEN a.first_date END) AS start_of_care,    -- M0030
         MAX(CASE WHEN a.item = '46498-2' THEN a.first_date END) AS resumption_date,  -- M0032
         MAX(CASE WHEN a.item = '46582-3' THEN a.first_date END) AS end_of_care,      -- M0906
         -- M0150, payment sources. It allows several answers, and one of 1 to 4 is enough:
         -- Medicare or Medicaid, fee-for-service or managed care.
         COALESCE(BOOL_OR(a.item = '57199-2' AND a.has_coded_answer), FALSE) AS has_payer,
         COALESCE(BOOL_OR(a.item = '57199-2'
           AND a.answer IN ('LA6259-1', 'LA12092-5', 'LA6257-5', 'LA6256-7')), FALSE) AS is_medicare_or_medicaid
  FROM oasis_observations o
  JOIN answers a ON a.patient_id = o.patient_id AND a.record_id = o.record_id
  GROUP BY o.patient_id, o.record_id, o.agency, o.issued_second
),
oasis_submissions AS (
  SELECT r.*,
         CASE WHEN reason = 1 THEN start_of_care
              WHEN reason = 3 THEN resumption_date
              WHEN reason >= 6 THEN end_of_care
         END AS effective_date
  FROM record_items r
),
-- A corrected record repeats the agency, start of care date, reason and effective date
-- of the record it replaces. Of such records only the one issued last is kept.
oasis_records AS (
  SELECT *
  FROM (
    SELECT s.*,
           ROW_NUMBER() OVER (
             PARTITION BY patient_id, agency, start_of_care, reason, effective_date
             ORDER BY issued_second DESC NULLS LAST, record_id DESC
           ) AS newest_first
    FROM oasis_submissions s
    WHERE start_of_care IS NOT NULL AND effective_date IS NOT NULL
  ) numbered
  WHERE newest_first = 1
),

-- ------------------------------------------------------- 2. Quality episodes
-- A quality episode is a start or resumption of care whose next record, for the same
-- agency and start of care date, is a transfer, death or discharge. A start with
-- another start after it, and an end with no start before it, belong to no episode.
with_next AS (
  SELECT r.*,
         LEAD(record_id) OVER (
           PARTITION BY patient_id, agency, start_of_care ORDER BY effective_date, reason
         ) AS next_record_id
  FROM oasis_records r
),
quality_episodes AS (
  SELECT f.patient_id,
         f.record_id AS start_record_id, f.effective_date AS start_date,
         l.record_id AS end_record_id, l.effective_date AS end_date, l.reason AS end_reason,
         -- M0150 is asked at the start of care only.
         CASE WHEN f.has_payer THEN f.is_medicare_or_medicaid
              WHEN s.record_id IS NOT NULL THEN s.is_medicare_or_medicaid
              ELSE l.is_medicare_or_medicaid
         END AS is_medicare_or_medicaid
  FROM with_next f
  JOIN oasis_records l ON l.patient_id = f.patient_id AND l.record_id = f.next_record_id
  LEFT JOIN oasis_records s
    ON s.patient_id = f.patient_id AND s.agency = f.agency AND s.start_of_care = f.start_of_care
   AND s.reason = 1 AND s.has_payer
  WHERE f.reason IN (1, 3) AND l.reason IN (6, 7, 8, 9)
),
-- A birth date without a day, or without a month, is read as the latest day it can be.
births AS (
  SELECT patient_id,
         CAST(SUBSTRING(birth_date || '-01-01' FROM 1 FOR 10) AS DATE)
           + CASE LENGTH(birth_date) WHEN 4 THEN INTERVAL '1 year' WHEN 7 THEN INTERVAL '1 month' ELSE INTERVAL '1 day' END
           - INTERVAL '1 day' AS birth_date
  FROM patient
),
reported_episodes AS (
  SELECT e.*
  FROM quality_episodes e
  JOIN births b ON b.patient_id = e.patient_id
  WHERE e.end_date BETWEEN CAST(:measurement_period_start AS DATE) AND CAST(:measurement_period_end AS DATE)
    AND e.start_date >= DATE '2017-01-01'
    AND e.is_medicare_or_medicaid
    -- Aged 18 or over when care started or resumed.
    AND b.birth_date + INTERVAL '18 years' <= e.start_date
),

-- ------------------------------------------------- 3. When care was started
-- The start record's answers. start_date is the start of care date, or the resumption
-- date when care resumed.
start_answers AS (
  SELECT e.patient_id, e.end_record_id, e.start_date,
         MAX(CASE WHEN a.item = '57201-6' THEN a.first_date END) AS ordered_date,               -- M0102
         COALESCE(BOOL_OR(a.item = '57201-6' AND a.absent_reason = 'not-applicable'), FALSE) AS no_ordered_date,
         MAX(CASE WHEN a.item = '57202-4' THEN a.first_date END) AS referral_date,              -- M0104
         -- M1000, any of the seven inpatient facilities
         COALESCE(BOOL_OR(a.item = '57204-0'
           AND a.answer IN ('LA12115-4', 'LA10080-2', 'LA10078-6', 'LA10000-0', 'LA9986-6', 'LA10065-3', 'LA6310-2')),
           FALSE) AS had_inpatient_stay,
         MAX(CASE WHEN a.item = '86470-2' THEN a.first_date END) AS inpatient_discharge_date,   -- M1005
         COALESCE(BOOL_OR(a.item = '86470-2' AND a.absent_reason = 'unknown'), FALSE) AS discharge_date_unknown
  FROM reported_episodes e
  JOIN answers a ON a.patient_id = e.patient_id AND a.record_id = e.start_record_id
  GROUP BY e.patient_id, e.end_record_id, e.start_date
),
assessed_episodes AS (
  SELECT patient_id,
         COALESCE(start_date = ordered_date, FALSE) AS is_on_ordered_date,
         COALESCE(no_ordered_date
           AND start_date <= referral_date + 2, FALSE) AS is_within_two_days_of_referral,
         COALESCE(no_ordered_date
           AND had_inpatient_stay
           AND inpatient_discharge_date > referral_date
           AND start_date <= inpatient_discharge_date + 2, FALSE) AS is_within_two_days_of_inpatient_discharge,
         COALESCE(no_ordered_date
           AND start_date > referral_date + 2
           AND had_inpatient_stay
           AND discharge_date_unknown, FALSE) AS is_late_with_unknown_discharge
  FROM start_answers
)
SELECT patient_id,
       COUNT(*) AS initial_population,
       COUNT(*) AS denominator,
       SUM(CASE WHEN is_late_with_unknown_discharge THEN 1 ELSE 0 END) AS denominator_exclusion,
       -- An episode that is excluded from the denominator is not counted in the numerator.
       SUM(CASE WHEN NOT is_late_with_unknown_discharge
                 AND (is_on_ordered_date
                      OR is_within_two_days_of_referral
                      OR is_within_two_days_of_inpatient_discharge) THEN 1 ELSE 0 END) AS numerator
FROM assessed_episodes
GROUP BY patient_id
