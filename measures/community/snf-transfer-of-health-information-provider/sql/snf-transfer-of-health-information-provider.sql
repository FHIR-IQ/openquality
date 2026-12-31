/*
@name: SNFTransferOfHealthInformationProvider
@title: Transfer of Health Information to the Provider (SNF)
@description: One row for each resident with a Type 1 Medicare Part A stay that ended in the period, with the number of stays in each population.
@version: 0.1.0
@status: draft
*/
-- @param: measurement_period_start dateTime First moment of the measurement period, UTC
-- @param: measurement_period_end dateTime Last moment of the measurement period, UTC
-- @relatedDependency: http://openquality.us/ViewDefinition/snf-transfer-of-health-information-provider-mds_record_coding as mds_record_coding
-- @relatedDependency: http://openquality.us/ViewDefinition/snf-transfer-of-health-information-provider-mds_item as mds_item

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
-- 5-day assessments and Part A discharges that can close a stay in the target period,
-- newest first.
pps_records AS (
  SELECT r.*,
         ROW_NUMBER() OVER (
           PARTITION BY patient_id, facility
           ORDER BY stay_start DESC, target_date DESC, type_rank DESC, issued_second DESC NULLS LAST, record_id DESC
         ) AS newest_first
  FROM mds_records r
  WHERE (is_five_day OR is_part_a_discharge)
    AND stay_start IS NOT NULL
    AND placed_on BETWEEN CAST(:measurement_period_start AS DATE) AND CAST(:measurement_period_end AS DATE)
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
-- A Type 1 stay has a Part A discharge, a 5-day assessment with the same start date,
-- and no death. A stay with a death is a Type 2 stay, which this measure leaves out.
type_1_stays AS (
  SELECT n.patient_id, n.record_id AS discharge_record_id
  FROM newest_records n
  WHERE n.is_part_a_discharge
    AND n.stay_end BETWEEN CAST(:measurement_period_start AS DATE) AND CAST(:measurement_period_end AS DATE)
    AND EXISTS (
      SELECT 1 FROM mds_records f
      WHERE f.patient_id = n.patient_id AND f.facility = n.facility
        AND f.is_five_day
        AND f.stay_start = n.stay_start
        AND f.target_date BETWEEN n.stay_start AND n.stay_end
    )
    AND NOT EXISTS (
      SELECT 1 FROM mds_records d
      WHERE d.patient_id = n.patient_id AND d.facility = n.facility
        AND d.is_death_in_medicare_stay
        AND d.target_date BETWEEN n.stay_start AND n.stay_end
    )
),

-- ------------------------------- 3. Where the resident went, and with what list
transfers AS (
  SELECT t.patient_id, t.discharge_record_id,
         -- A2105, discharge status, answers 02 to 12: nursing home, skilled nursing facility,
         -- acute hospital, long-term care hospital, rehabilitation facility, psychiatric facility,
         -- intermediate care facility, hospice at home, hospice in an institution,
         -- critical access hospital, home health
         COALESCE(BOOL_OR(a.item = '55128-3'
           AND a.answer IN ('LA30345-5', 'LA30346-3', 'LA30347-1', 'LA10000-0', 'LA30348-9', 'LA30349-7',
                            'LA30350-5', 'LA30351-3', 'LA27342-7', 'LA30261-4', 'LA27340-1')), FALSE) AS is_to_provider,
         -- A2121, reconciled medication list given to the next provider: yes
         COALESCE(BOOL_OR(a.item = '93182-4' AND a.answer = 'LA30263-0'), FALSE) AS is_list_provided
  FROM type_1_stays t
  JOIN answers a ON a.patient_id = t.patient_id AND a.record_id = t.discharge_record_id
  GROUP BY t.patient_id, t.discharge_record_id
)
SELECT patient_id,
       COUNT(*) AS initial_population,
       SUM(CASE WHEN is_to_provider THEN 1 ELSE 0 END) AS denominator,
       SUM(CASE WHEN is_to_provider AND is_list_provided THEN 1 ELSE 0 END) AS numerator
FROM transfers
GROUP BY patient_id
