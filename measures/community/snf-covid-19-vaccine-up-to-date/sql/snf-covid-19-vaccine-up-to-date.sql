/*
@name: SNFCOVID19VaccineUpToDate
@title: COVID-19 Vaccine: Percent of Residents Who Are Up to Date (SNF)
@description: One row for each resident with a Medicare Part A stay that ended in the period, with the number of stays in each population.
@version: 0.1.0
@status: draft
*/
-- @param: measurement_period_start dateTime First moment of the measurement period, UTC
-- @param: measurement_period_end dateTime Last moment of the measurement period, UTC
-- @relatedDependency: http://openquality.us/ViewDefinition/snf-covid-19-vaccine-up-to-date-mds_record_coding as mds_record_coding
-- @relatedDependency: http://openquality.us/ViewDefinition/snf-covid-19-vaccine-up-to-date-mds_item as mds_item

-- ------------------------------------------------------------- 1. MDS records
-- RECURSIVE is for the search for stays in section 2.
WITH RECURSIVE mds_observations AS (
  -- DISTINCT, because a record can carry a whole-instrument code and an item set code.
  SELECT DISTINCT patient_id, record_id, COALESCE(facility, '') AS facility,
         DATE_TRUNC('second', CAST(issued AS TIMESTAMPTZ)) AS issued_second
  FROM mds_record_coding
  WHERE status IN ('final', 'amended', 'corrected')
    AND system = 'http://loinc.org'
    -- Whole instrument, then item sets NC, NQ, NP, ND, NPE, SP, SD, NT/ST. The interim
    -- payment set is left out: it is never a 5-day assessment, a discharge or a death record.
    AND code IN (
      -- Version 1.20.1
      '108256-9', '108255-1', '108258-5', '108263-5', '108257-7', '108262-7', '108264-3', '108259-3', '108261-9',
      -- Version 1.19.1
      '103563-3', '103564-1', '104554-1', '104552-5', '104606-9', '105201-8', '104609-3', '104607-7', '105008-7'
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
-- One row for each record, with the items that place it in time, say what it is and name the Part A stay.
record_items AS (
  SELECT o.patient_id, o.record_id, o.facility, o.issued_second,
         -- A0310F, entry/discharge reporting: discharge with or without return anticipated,
         -- death in facility, or none of these
         COALESCE(BOOL_OR(a.item = '58108-2' AND a.answer IN ('LA12628-6', 'LA12629-4')), FALSE) AS is_obra_discharge,
         COALESCE(BOOL_OR(a.item = '58108-2' AND a.answer = 'LA12630-2'), FALSE) AS is_death,
         COALESCE(BOOL_OR(a.item = '58108-2' AND a.answer = 'LA9-3'), FALSE) AS is_neither,
         -- A0310B, PPS 5-day assessment
         COALESCE(BOOL_OR(a.item = '54584-8' AND a.answer = 'LA10894-6'), FALSE) AS is_five_day,
         -- A0310H, Part A PPS discharge
         COALESCE(BOOL_OR(a.item = '86525-3' AND a.answer = 'LA33-6'), FALSE) AS is_part_a_discharge,
         -- A2400A, Medicare-covered stay since the last entry
         COALESCE(BOOL_OR(a.item = '54594-7' AND a.answer = 'LA33-6'), FALSE) AS is_medicare_stay,
         MAX(CASE WHEN a.item = '52525-3' THEN a.answer_date END) AS discharge_date,   -- A2000
         MAX(CASE WHEN a.item = '54593-9' THEN a.answer_date END) AS assessment_date,  -- A2300
         MAX(CASE WHEN a.item = '54595-4' THEN a.answer_date END) AS stay_start,       -- A2400B
         MAX(CASE WHEN a.item = '54596-2' THEN a.answer_date END) AS stay_end          -- A2400C
  FROM mds_observations o
  JOIN answers a ON a.patient_id = o.patient_id AND a.record_id = o.record_id
  GROUP BY o.patient_id, o.record_id, o.facility, o.issued_second
),
dated_records AS (
  SELECT r.*,
         -- Entry records are not used. They get no target date and drop out.
         CASE WHEN is_obra_discharge OR is_death THEN discharge_date
              WHEN is_neither THEN assessment_date
         END AS target_date
  FROM record_items r
),
mds_records AS (
  SELECT d.*,
         is_death AND is_medicare_stay AS is_death_in_medicare_stay,
         -- Order of records that share a stay and a target date.
         CASE WHEN is_five_day THEN 2
              WHEN is_part_a_discharge THEN 3
              WHEN is_death THEN 4
              ELSE 1
         END AS type_rank,
         -- A Part A discharge combined with an OBRA discharge can be dated one day after
         -- the stay ends. Its place is then the last day of the stay, not the target date.
         CASE WHEN is_part_a_discharge AND is_obra_discharge AND stay_end = target_date - 1 THEN stay_end
              ELSE target_date
         END AS placed_on
  FROM dated_records d
  WHERE target_date IS NOT NULL
),

-- ------------------------------------------------- 2. Medicare Part A stays
-- For each 5-day assessment, the newest death in the target period during the same
-- Medicare stay, on or after the assessment.
later_deaths AS (
  SELECT patient_id, five_day_record_id, target_date, stay_end
  FROM (
    SELECT f.patient_id, f.record_id AS five_day_record_id, d.target_date, d.stay_end,
           ROW_NUMBER() OVER (
             PARTITION BY f.patient_id, f.record_id
             ORDER BY d.target_date DESC, d.issued_second DESC NULLS LAST, d.record_id DESC
           ) AS newest_first
    FROM mds_records f
    JOIN mds_records d
      ON d.patient_id = f.patient_id AND d.facility = f.facility
     AND d.is_death_in_medicare_stay
     AND d.stay_start = f.stay_start
     AND d.target_date >= f.target_date
     AND d.target_date BETWEEN CAST(:measurement_period_start AS DATE) AND CAST(:measurement_period_end AS DATE)
    WHERE f.is_five_day
  ) numbered
  WHERE newest_first = 1
),
-- Part A discharges that closed a stay before the target period. The target date stands
-- in for a stay end date that is missing.
discharges_before_period AS (
  SELECT patient_id, facility, stay_start
  FROM mds_records
  WHERE is_part_a_discharge
    AND COALESCE(stay_end, target_date) < CAST(:measurement_period_start AS DATE)
),
-- 5-day assessments and Part A discharges that can close a stay in the target period,
-- newest first. An assessment before the period is kept when the resident died in the
-- period, unless a Part A discharge had already closed that stay before the period.
pps_records AS (
  SELECT r.*,
         ROW_NUMBER() OVER (
           PARTITION BY patient_id, facility
           ORDER BY stay_start DESC, target_date DESC, type_rank DESC, issued_second DESC NULLS LAST, record_id DESC
         ) AS newest_first
  FROM mds_records r
  WHERE (is_five_day OR is_part_a_discharge)
    AND stay_start IS NOT NULL
    AND ( placed_on BETWEEN CAST(:measurement_period_start AS DATE) AND CAST(:measurement_period_end AS DATE)
          OR ( placed_on < CAST(:measurement_period_start AS DATE)
               AND is_five_day
               AND EXISTS (
                 SELECT 1 FROM later_deaths d
                 WHERE d.patient_id = r.patient_id AND d.five_day_record_id = r.record_id
               )
               AND NOT EXISTS (
                 SELECT 1 FROM discharges_before_period c
                 WHERE c.patient_id = r.patient_id AND c.facility = r.facility AND c.stay_start = r.stay_start
               ) ) )
),
-- The manual searches back in time: take the newest record, then look only at records
-- dated before that record's stay began, and so on. Each facility is searched separately.
-- This walks through the records one by one and keeps the start of the last stay taken.
search AS (
  SELECT patient_id, facility, newest_first, record_id,
         TRUE AS is_taken,
         stay_start AS look_before
  FROM pps_records
  WHERE newest_first = 1
  UNION ALL
  SELECT r.patient_id, r.facility, r.newest_first, r.record_id,
         r.placed_on < s.look_before,
         CASE WHEN r.placed_on < s.look_before THEN r.stay_start ELSE s.look_before END
  FROM search s
  JOIN pps_records r
    ON r.patient_id = s.patient_id AND r.facility = s.facility AND r.newest_first = s.newest_first + 1
),
newest_records AS (
  SELECT r.*
  FROM pps_records r
  JOIN search s ON s.patient_id = r.patient_id AND s.record_id = r.record_id AND s.is_taken
),
-- The newest record is a Part A discharge. Each 5-day assessment with the same start date
-- is matched to it, the newest first.
matched_five_day_assessments AS (
  SELECT n.patient_id, n.record_id AS discharge_record_id, f.record_id AS five_day_record_id,
         ROW_NUMBER() OVER (
           PARTITION BY n.patient_id, n.record_id
           ORDER BY f.target_date DESC, f.issued_second DESC NULLS LAST, f.record_id DESC
         ) AS newest_first
  FROM newest_records n
  JOIN mds_records f
    ON f.patient_id = n.patient_id AND f.facility = n.facility
   AND f.is_five_day
   AND f.stay_start = n.stay_start
   AND f.target_date BETWEEN n.stay_start AND n.stay_end
  WHERE n.is_part_a_discharge
),
deaths_within AS (
  SELECT n.patient_id, n.record_id AS discharge_record_id, MAX(d.target_date) AS date_of_death
  FROM newest_records n
  JOIN mds_records d
    ON d.patient_id = n.patient_id AND d.facility = n.facility
   AND d.is_death_in_medicare_stay
   AND d.target_date BETWEEN n.stay_start AND n.stay_end
  WHERE n.is_part_a_discharge
  GROUP BY n.patient_id, n.record_id
),
-- Without a 5-day assessment there is no stay to report. A stay that ended in discharge
-- (Type 1) is answered for by the discharge record. A death within the stay makes it a
-- Type 2 stay, which ends on the day of death and is answered for by the 5-day assessment.
stays_with_discharge AS (
  SELECT n.patient_id,
         CASE WHEN d.date_of_death IS NULL THEN n.record_id ELSE f.five_day_record_id END AS answering_record_id,
         COALESCE(d.date_of_death, n.stay_end) AS end_date
  FROM newest_records n
  JOIN matched_five_day_assessments f
    ON f.patient_id = n.patient_id AND f.discharge_record_id = n.record_id AND f.newest_first = 1
  LEFT JOIN deaths_within d
    ON d.patient_id = n.patient_id AND d.discharge_record_id = n.record_id
),
-- The newest record is a 5-day assessment. Only a death that ended the Medicare stay
-- makes this a stay to report, always of Type 2.
stays_ended_by_death AS (
  SELECT n.patient_id, n.record_id AS answering_record_id, d.target_date AS end_date
  FROM newest_records n
  JOIN later_deaths d ON d.patient_id = n.patient_id AND d.five_day_record_id = n.record_id
  WHERE NOT n.is_part_a_discharge
    AND (d.stay_end IS NULL OR d.stay_end >= d.target_date)
),
part_a_stays AS (
  SELECT patient_id, answering_record_id
  FROM (
    SELECT * FROM stays_with_discharge
    UNION
    SELECT * FROM stays_ended_by_death
  ) stay
  WHERE end_date BETWEEN CAST(:measurement_period_start AS DATE) AND CAST(:measurement_period_end AS DATE)
),

-- -------------------------------------------------------------- 3. Vaccination
-- O0350, COVID-19 vaccination up to date: yes. LOINC has one item code and one answer
-- code for MDS version 1.20.1, and another pair for version 1.19.1.
vaccination AS (
  SELECT s.patient_id, s.answering_record_id,
         COALESCE(BOOL_OR((a.item = '103568-2' AND a.answer = 'LA33894-9')
                       OR (a.item = '103569-0' AND a.answer = 'LA34102-6')), FALSE) AS is_up_to_date
  FROM part_a_stays s
  JOIN answers a ON a.patient_id = s.patient_id AND a.record_id = s.answering_record_id
  GROUP BY s.patient_id, s.answering_record_id
)
SELECT patient_id,
       COUNT(*) AS initial_population,
       COUNT(*) AS denominator,
       SUM(CASE WHEN is_up_to_date THEN 1 ELSE 0 END) AS numerator
FROM vaccination
GROUP BY patient_id
