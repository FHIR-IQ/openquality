/*
@name: HospiceComprehensiveAssessmentAtAdmission
@title: Hospice and Palliative Care Composite Process Measure: Comprehensive Assessment at Admission
@description: One row for each patient with a hospice stay that ended in the period, with the number of stays in each population.
@version: 0.1.0
@status: draft
*/
-- @param: measurement_period_start dateTime First moment of the measurement period, UTC
-- @param: measurement_period_end dateTime Last moment of the measurement period, UTC
-- @relatedDependency: http://openquality.us/ViewDefinition/hospice-comprehensive-assessment-at-admission-patient as patient
-- @relatedDependency: http://openquality.us/ViewDefinition/hospice-comprehensive-assessment-at-admission-hope_record_coding as hope_record_coding
-- @relatedDependency: http://openquality.us/ViewDefinition/hospice-comprehensive-assessment-at-admission-hope_item as hope_item

-- ------------------------------------------------------------ 1. HOPE records
WITH answers AS (
  SELECT patient_id, record_id, item_code AS item,
         CASE WHEN answer_system = 'http://loinc.org' THEN answer_code END AS answer,
         -- The date as recorded. A date without a day cannot be counted from and is not used.
         CASE WHEN LENGTH(answer_date) >= 10 THEN CAST(SUBSTRING(answer_date FROM 1 FOR 10) AS DATE) END AS answer_date,
         -- Where a record repeats an item, the first one is read, even if it has no answer.
         item_position = MIN(item_position) OVER (PARTITION BY patient_id, record_id, item_code) AS is_first
  FROM hope_item
  WHERE item_system = 'http://loinc.org'
),
-- One row for each record, with the items that the seven care processes need.
record_items AS (
  SELECT patient_id, record_id,
         MAX(CASE WHEN item = '52455-3' THEN answer_date END) AS admission_date,  -- A0220
         MAX(CASE WHEN item = '52525-3' THEN answer_date END) AS discharge_date,  -- A0270
         -- Preferences. The patient was asked, and either talked about it or refused to.
         BOOL_OR(item = '106637-2' AND answer IN ('LA34599-3', 'LA34600-9')) AS asked_about_cpr,                   -- F2000A
         MAX(CASE WHEN item = '106635-6' THEN answer_date END) AS date_asked_about_cpr,                            -- F2000B
         BOOL_OR(item = '106639-8' AND answer IN ('LA34599-3', 'LA34600-9')) AS asked_about_other_treatment,       -- F2100A
         MAX(CASE WHEN item = '106640-6' THEN answer_date END) AS date_asked_about_other_treatment,                -- F2100B
         BOOL_OR(item = '106646-3' AND answer IN ('LA34599-3', 'LA34600-9')) AS asked_about_hospitalization,       -- F2200A
         MAX(CASE WHEN item = '106645-5' THEN answer_date END) AS date_asked_about_hospitalization,                -- F2200B
         BOOL_OR(item = '106643-0' AND answer IN ('LA34599-3', 'LA34600-9')) AS asked_about_spiritual_concerns,    -- F3000A
         MAX(CASE WHEN item = '106642-2' THEN answer_date END) AS date_asked_about_spiritual_concerns,             -- F3000B
         -- Pain
         MAX(CASE WHEN item = '106666-1' THEN answer_date END) AS pain_screening_date,                             -- J0900B
         BOOL_OR(item = '106667-9' AND answer = 'LA137-2') AS has_no_pain,                                         -- J0900C, none
         BOOL_OR(item = '106667-9' AND answer IN ('LA6752-5', 'LA6751-7', 'LA6750-9')) AS has_pain,                -- J0900C, mild to severe
         BOOL_OR(item = '106669-5'
           AND answer IN ('LA34570-4', 'LA34608-2', 'LA34609-0', 'LA34610-8')) AS used_pain_tool,                  -- J0900D
         MAX(CASE WHEN item = '106672-9' THEN answer_date END) AS pain_assessment_date,                            -- J0910B
         -- Shortness of breath
         MAX(CASE WHEN item = '106677-8' THEN answer_date END) AS dyspnea_screening_date,                          -- J2030B
         BOOL_OR(item = '106678-6' AND answer = 'LA32-8') AS has_no_dyspnea,                                       -- J2030C, no
         BOOL_OR(item = '106678-6' AND answer = 'LA33-6') AS has_dyspnea,                                          -- J2030C, yes
         BOOL_OR(item = '106680-2' AND answer = 'LA34625-6') AS declined_dyspnea_treatment,                        -- J2040A
         MAX(CASE WHEN item = '106681-0' THEN answer_date END) AS dyspnea_treatment_date,                          -- J2040B
         -- Opioid and bowel regimen
         BOOL_OR(item = '106719-8' AND answer = 'LA32-8') AS has_no_scheduled_opioid,                              -- N0500A, no
         BOOL_OR(item = '106719-8' AND answer = 'LA33-6') AS has_scheduled_opioid,                                 -- N0500A, yes
         MAX(CASE WHEN item = '106720-6' THEN answer_date END) AS scheduled_opioid_date,                           -- N0500B
         BOOL_OR(item = '106713-1' AND answer = 'LA34636-3') AS has_reason_for_no_bowel_regimen,                   -- N0520A
         MAX(CASE WHEN item = '106712-3' THEN answer_date END) AS bowel_regimen_date                               -- N0520B
  FROM answers
  WHERE is_first
  GROUP BY patient_id, record_id
),
-- J0910C is a list of boxes: one component for each box checked, so every one is read.
pain_characteristics_assessed AS (
  SELECT patient_id, record_id, COUNT(DISTINCT answer) AS characteristics
  FROM answers
  WHERE item = '106673-7'
    -- Location, severity, character, duration, frequency, what relieves or worsens it, effect on function
    AND answer IN ('LA34614-0', 'LA34615-7', 'LA34616-5', 'LA34617-3', 'LA34619-9', 'LA34620-7', 'LA34621-5')
  GROUP BY patient_id, record_id
),
-- Records of one stay share the hospice and the admission date. Of the records of one
-- kind for a stay, the one submitted last is used.
hope_records AS (
  SELECT k.kind, k.patient_id, k.record_id, k.hospice, i.admission_date, i.discharge_date,
         ROW_NUMBER() OVER (
           PARTITION BY k.kind, k.patient_id, k.hospice, i.admission_date
           ORDER BY k.issued_second DESC NULLS LAST, k.record_id DESC
         ) AS latest
  FROM (
    SELECT DISTINCT patient_id, record_id, COALESCE(hospice, '') AS hospice,
           DATE_TRUNC('second', CAST(issued AS TIMESTAMPTZ)) AS issued_second,
           CASE WHEN code IN ('106623-2', '107632-2') THEN 'admission' ELSE 'discharge' END AS kind
    FROM hope_record_coding
    WHERE status IN ('final', 'amended', 'corrected')
      AND system = 'http://loinc.org'
      -- HOPE admission and discharge records, versions 1.0 and 1.01
      AND code IN ('106623-2', '107632-2', '106625-7', '107631-4')
  ) k
  JOIN record_items i ON i.patient_id = k.patient_id AND i.record_id = k.record_id
  WHERE i.admission_date IS NOT NULL
),

-- ------------------------------------------------------------------- 2. Stays
-- A stay belongs to the period in which the patient was discharged.
discharged_stays AS (
  SELECT d.patient_id, d.record_id, d.admission_date, a.record_id AS admission_record_id
  FROM hope_records d
  LEFT JOIN hope_records a
    ON a.kind = 'admission' AND a.latest = 1
   AND a.patient_id = d.patient_id AND a.hospice = d.hospice AND a.admission_date = d.admission_date
  WHERE d.kind = 'discharge' AND d.latest = 1
    AND d.discharge_date BETWEEN CAST(:measurement_period_start AS DATE) AND CAST(:measurement_period_end AS DATE)
    AND d.discharge_date >= d.admission_date
),
denominator_exclusions AS (
  SELECT s.patient_id, s.record_id
  FROM discharged_stays s
  LEFT JOIN patient p ON p.patient_id = s.patient_id
  WHERE s.admission_record_id IS NULL
     -- Under 18 at admission. A birth date without a day or month is read as the earliest it can be.
     OR EXTRACT(YEAR FROM AGE(s.admission_date, CAST(SUBSTRING(p.birth_date || '-01-01' FROM 1 FOR 10) AS DATE))) < 18
),

-- ---------------------------------------------------------- 3. Care processes
-- Days are counted between two dates. A missing date never meets a criterion.
care_processes AS (
  SELECT i.patient_id, i.record_id,
         -- 1. Any one of the three preferences is enough, from 7 days before admission to 5 days after it.
         (i.asked_about_cpr AND i.date_asked_about_cpr - i.admission_date BETWEEN -7 AND 5)
           OR (i.asked_about_other_treatment AND i.date_asked_about_other_treatment - i.admission_date BETWEEN -7 AND 5)
           OR (i.asked_about_hospitalization AND i.date_asked_about_hospitalization - i.admission_date BETWEEN -7 AND 5)
           AS preferences_addressed,
         -- 2.
         i.asked_about_spiritual_concerns AND i.date_asked_about_spiritual_concerns - i.admission_date BETWEEN -7 AND 5
           AS beliefs_and_values_addressed,
         -- 3. A tool is required only when the patient has pain.
         i.pain_screening_date - i.admission_date <= 2 AND (i.has_no_pain OR (i.has_pain AND i.used_pain_tool))
           AS pain_screened,
         -- 4.
         i.has_no_pain
           OR (i.has_pain AND i.pain_assessment_date - i.pain_screening_date <= 1 AND c.characteristics >= 5)
           AS pain_assessed_or_no_pain,
         -- 5.
         i.dyspnea_screening_date - i.admission_date <= 2
           AS dyspnea_screened,
         -- 6.
         i.has_no_dyspnea
           OR (i.has_dyspnea
               AND (i.declined_dyspnea_treatment OR i.dyspnea_treatment_date - i.dyspnea_screening_date <= 1))
           AS dyspnea_treated_or_no_dyspnea,
         -- 7.
         i.has_no_scheduled_opioid
           OR (i.has_scheduled_opioid
               AND (i.has_reason_for_no_bowel_regimen OR i.bowel_regimen_date - i.scheduled_opioid_date <= 1))
           AS bowel_regimen_addressed_or_no_scheduled_opioid
  FROM record_items i
  LEFT JOIN pain_characteristics_assessed c ON c.patient_id = i.patient_id AND c.record_id = i.record_id
),
numerator AS (
  SELECT s.patient_id, s.record_id
  FROM discharged_stays s
  JOIN care_processes p ON p.patient_id = s.patient_id AND p.record_id = s.admission_record_id
  WHERE p.preferences_addressed
    AND p.beliefs_and_values_addressed
    AND p.pain_screened
    AND p.pain_assessed_or_no_pain
    AND p.dyspnea_screened
    AND p.dyspnea_treated_or_no_dyspnea
    AND p.bowel_regimen_addressed_or_no_scheduled_opioid
)
SELECT s.patient_id,
       COUNT(*) AS initial_population,
       COUNT(*) AS denominator,
       COUNT(e.record_id) AS denominator_exclusion,
       -- A stay that is excluded from the denominator is not counted in the numerator.
       COUNT(CASE WHEN e.record_id IS NULL THEN n.record_id END) AS numerator
FROM discharged_stays s
LEFT JOIN denominator_exclusions e ON e.patient_id = s.patient_id AND e.record_id = s.record_id
LEFT JOIN numerator n ON n.patient_id = s.patient_id AND n.record_id = s.record_id
GROUP BY s.patient_id
