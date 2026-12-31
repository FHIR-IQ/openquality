/*
@name: IRFDrugRegimenReview
@title: Drug Regimen Review Conducted with Follow-Up for Identified Issues (IRF)
@description: One row for each patient with a Medicare stay in the period, with the number of stays in each population.
@version: 0.1.0
@status: draft
*/
-- @param: measurement_period_start dateTime First moment of the measurement period, UTC
-- @param: measurement_period_end dateTime Last moment of the measurement period, UTC
-- @relatedDependency: http://openquality.us/ViewDefinition/irf-drug-regimen-review-irf_pai_record_coding as irf_pai_record_coding
-- @relatedDependency: http://openquality.us/ViewDefinition/irf-drug-regimen-review-irf_pai_item as irf_pai_item

-- -------------------------------------------------------- 1. IRF-PAI records
WITH irf_pai_observations AS (
  SELECT DISTINCT patient_id, record_id, COALESCE(facility, '') AS facility,
         DATE_TRUNC('second', CAST(issued AS TIMESTAMPTZ)) AS issued_second
  FROM irf_pai_record_coding
  WHERE status IN ('final', 'amended', 'corrected')
    AND system = 'http://loinc.org'
    AND code IN ('113114-3', '103991-6')  -- IRF-PAI versions 4.4 and 4.2
),
-- Where a record repeats an item, a date is read from the first one, even if it has no
-- date, and a single coded answer from the first one that has a coded answer.
answers AS (
  SELECT patient_id, record_id, item_code AS item,
         CASE WHEN answer_system = 'http://loinc.org' THEN answer_code END AS answer,
         item_position = MIN(CASE WHEN has_coded_answer THEN item_position END)
           OVER (PARTITION BY patient_id, record_id, item_code) AS is_first_coded,
         -- The date as recorded. A date without a day cannot place a stay and is not used.
         CASE WHEN item_position = MIN(item_position) OVER (PARTITION BY patient_id, record_id, item_code)
                AND LENGTH(answer_date) >= 10
              THEN CAST(SUBSTRING(answer_date FROM 1 FOR 10) AS DATE) END AS first_date
  FROM irf_pai_item
  WHERE item_system = 'http://loinc.org'
),
-- One row for each record. Every coded item but A1400 has one answer.
record_items AS (
  SELECT o.patient_id, o.record_id, o.facility, o.issued_second,
         MAX(CASE WHEN a.item = '52455-3' THEN a.first_date END) AS admission_date,  -- item 12
         MAX(CASE WHEN a.item = '52525-3' THEN a.first_date END) AS discharge_date,  -- item 40
         -- A1400, payers: original Medicare or Medicare Advantage, alone or among others
         COALESCE(BOOL_OR(a.item = '52556-8' AND a.answer IN ('LA6259-1', 'LA27554-7')), FALSE) AS is_medicare,
         -- N2001, drug regimen review at admission: no issues found, or no medications
         COALESCE(BOOL_OR(a.item = '57255-2' AND a.is_first_coded
           AND a.answer IN ('LA27634-7', 'LA30361-2')), FALSE) AS has_no_issues_at_admission,
         COALESCE(BOOL_OR(a.item = '57255-2' AND a.is_first_coded
           AND a.answer = 'LA27635-4'), FALSE) AS has_issues_at_admission,
         -- N2003, medication follow-up: yes
         COALESCE(BOOL_OR(a.item = '57281-8' AND a.is_first_coded
           AND a.answer = 'LA33-6'), FALSE) AS is_followed_up_at_admission,
         -- N2005, medication intervention: yes, or no issues during the stay
         COALESCE(BOOL_OR(a.item = '57256-0' AND a.is_first_coded
           AND a.answer IN ('LA33-6', 'LA30352-1')), FALSE) AS is_follow_up_during_stay_complete
  FROM irf_pai_observations o
  JOIN answers a ON a.patient_id = o.patient_id AND a.record_id = o.record_id
  GROUP BY o.patient_id, o.record_id, o.facility, o.issued_second
),
-- Records of Medicare patients discharged in the target period. Of several records with
-- the same facility and admission date, the one with the latest discharge comes first,
-- then the one issued last.
medicare_records AS (
  SELECT r.*,
         ROW_NUMBER() OVER (
           PARTITION BY patient_id, facility, admission_date
           ORDER BY discharge_date DESC, issued_second DESC NULLS LAST, record_id DESC
         ) AS latest_first
  FROM record_items r
  WHERE admission_date IS NOT NULL
    AND discharge_date BETWEEN CAST(:measurement_period_start AS DATE) AND CAST(:measurement_period_end AS DATE)
    AND is_medicare
),

-- ------------------------------------------------------------------ 2. Stays
records_without_duplicates AS (
  SELECT * FROM medicare_records WHERE latest_first = 1
),
-- Two stays in one facility overlap when the later one starts before the earlier one
-- ends. Neither can be trusted, so both are left out.
irf_stays AS (
  SELECT stay.*
  FROM records_without_duplicates stay
  WHERE NOT EXISTS (
    SELECT 1 FROM records_without_duplicates other
    WHERE other.patient_id = stay.patient_id
      AND other.facility = stay.facility
      AND ( (other.admission_date > stay.admission_date AND other.admission_date < stay.discharge_date)
            OR (other.admission_date < stay.admission_date AND stay.admission_date < other.discharge_date) )
  )
)

-- -------------------------------------------------------- 3. Medication review
SELECT patient_id,
       COUNT(*) AS initial_population,
       COUNT(*) AS denominator,
       SUM(CASE WHEN (has_no_issues_at_admission OR (has_issues_at_admission AND is_followed_up_at_admission))
                 AND is_follow_up_during_stay_complete THEN 1 ELSE 0 END) AS numerator
FROM irf_stays
GROUP BY patient_id
