/*
@name: FASI1PersonalPriorities
@title: Identifying Personal Priorities for Functional Needs (FASI-1)
@description: One row for each person in the initial population, with 1 or 0 for each population.
@version: 0.1.0
@status: draft
*/
-- @param: measurement_period_start dateTime First moment of the measurement period, UTC
-- @param: measurement_period_end dateTime Last moment of the measurement period, UTC
-- @relatedDependency: http://openquality.us/ViewDefinition/fasi-1-personal-priorities-patient as patient
-- @relatedDependency: http://openquality.us/ViewDefinition/fasi-1-personal-priorities-assessment_coding as assessment_coding
-- @relatedDependency: http://openquality.us/ViewDefinition/fasi-1-personal-priorities-assessment_item as assessment_item

-- The 43 activities of the form. Each has two LOINC codes: one for usual performance and one for most
-- dependent performance. The wheelchair codes are the same for a manual and a motorized chair.
WITH activities (area, activity, usual, most_dependent) AS (
  VALUES
    ('self-care', 'GG0130A Eating', '95019-6', '94933-9'),
    ('self-care', 'GG0130B Oral hygiene', '95018-8', '94934-7'),
    ('self-care', 'GG0130CC Toileting hygiene', '95017-0', '95043-6'),
    ('self-care', 'GG0130D Wash upper body', '95016-2', '94935-4'),
    ('self-care', 'GG0130EE Shower/bathe self', '95015-4', '94936-2'),
    ('self-care', 'GG0130F Upper body dressing', '95014-7', '94937-0'),
    ('self-care', 'GG0130G Lower body dressing', '95013-9', '94938-8'),
    ('self-care', 'GG0130H Putting on/taking off footwear', '95012-1', '94939-6'),
    ('bed mobility and transfer', 'GG0170A Roll left and right', '95011-3', '94940-4'),
    ('bed mobility and transfer', 'GG0170B Sit to lying', '95010-5', '94941-2'),
    ('bed mobility and transfer', 'GG0170C Lying to sitting on side of bed', '95009-7', '94942-0'),
    ('bed mobility and transfer', 'GG0170D Sit to stand', '95008-9', '94943-8'),
    ('bed mobility and transfer', 'GG0170E Chair/bed-to-chair transfer', '95007-1', '94944-6'),
    ('bed mobility and transfer', 'GG0170F Toilet transfer', '95006-3', '94945-3'),
    ('bed mobility and transfer', 'GG0170G Car transfer', '95005-5', '94946-1'),
    ('walking', 'GG0170I Walks 10 feet', '95004-8', '94947-9'),
    ('walking', 'GG0170J Walks 50 feet with two turns', '95003-0', '94948-7'),
    ('walking', 'GG0170K Walks 150 feet', '95002-2', '94949-5'),
    ('walking', 'GG0170L Walks 10 feet on uneven surfaces', '95001-4', '94950-3'),
    ('walking', 'GG0170M 1 step (curb)', '95000-6', '94951-1'),
    ('walking', 'GG0170N 4 steps', '94999-0', '94952-9'),
    ('walking', 'GG0170O 12 steps', '94998-2', '94953-7'),
    ('walking', 'GG0170P Picking up object', '94997-4', '94954-5'),
    ('walking', 'GG0170U Walk indoors', '94996-6', '94955-2'),
    ('walking', 'GG0170V Carries something in both hands', '94995-8', '94956-0'),
    ('walking', 'GG0170W Walks for 15 minutes', '94994-1', '94957-8'),
    ('walking', 'GG0170X Walks across a street', '94993-3', '94958-6'),
    ('wheelchair', 'GG0175B/G Wheel 50 feet with two turns', '94992-5', '94959-4'),
    ('wheelchair', 'GG0175C/H Wheels 150 feet', '94991-7', '94960-2'),
    ('wheelchair', 'GG0175D/I Wheels for 15 minutes', '94990-9', '94961-0'),
    ('wheelchair', 'GG0175E/J Wheels across a street', '94989-1', '94962-8'),
    ('household', 'GG0185A Makes a light cold meal', '94976-8', '94963-6'),
    ('household', 'GG0185B Makes a light hot meal', '94977-6', '94964-4'),
    ('household', 'GG0185C Light daily housework', '94978-4', '94965-1'),
    ('household', 'GG0185D Heavier periodic housework', '94979-2', '94966-9'),
    ('household', 'GG0185E Light shopping', '94980-0', '94967-7'),
    ('household', 'GG0185F Telephone-answering call', '94981-8', '94968-5'),
    ('household', 'GG0185G Telephone-placing call', '94982-6', '94969-3'),
    ('household', 'GG0185H Medication management-oral medications', '94983-4', '94970-1'),
    ('household', 'GG0185I Medication management-inhalant/mist medications', '94984-2', '94971-9'),
    ('household', 'GG0185J Medication management-injectable medications', '94985-9', '94972-7'),
    ('household', 'GG0185K Simple financial management', '94986-7', '94973-5'),
    ('household', 'GG0185L Complex financial management', '94987-5', '94974-3')
),

-- ---- The assessment ----

completed_assessments AS (
  SELECT DISTINCT patient_id, assessment_id, effective,
         -- The date as recorded, in the time zone it was recorded in. A date without a day is not used.
         CASE WHEN LENGTH(effective) >= 10
              THEN CAST(SUBSTRING(effective FROM 1 FOR 10) AS DATE) END AS assessed_on
  FROM assessment_coding
  WHERE status IN ('final', 'amended', 'corrected')
    AND system = 'http://loinc.org'
    AND code IN ('106517-6', '105175-4', '94848-9')  -- FASI versions 1.2, 1.1 and 1.0
),
-- newest_first = 1 is the latest assessment. The specification does not order two with one effective value.
-- The id settles that, to give one answer.
assessments_in_period AS (
  SELECT patient_id, assessment_id, assessed_on,
         ROW_NUMBER() OVER (
           PARTITION BY patient_id
           ORDER BY CASE WHEN LENGTH(effective) >= 10 THEN CAST(effective AS TIMESTAMPTZ) END DESC, assessment_id DESC
         ) AS newest_first
  FROM completed_assessments
  WHERE assessed_on BETWEEN CAST(:measurement_period_start AS DATE) AND CAST(:measurement_period_end AS DATE)
),
initial_population AS (
  SELECT a.patient_id, a.assessment_id
  FROM assessments_in_period a
  JOIN patient p ON p.patient_id = a.patient_id
  WHERE a.newest_first = 1
    AND CAST(p.birth_date AS DATE) + INTERVAL '18 years' <= a.assessed_on
),
latest_items AS (
  SELECT i.patient_id, i.item_position, i.item_code, i.answer_text,
         CASE WHEN i.answer_system = 'http://loinc.org' THEN i.answer_code END AS answer_code
  FROM initial_population a
  JOIN assessment_item i ON i.patient_id = a.patient_id AND i.assessment_id = a.assessment_id
  WHERE i.item_system = 'http://loinc.org'
),

-- ---- Needs ----

-- What the form says about walking and wheelchairs. LA33-6 is yes.
mobility AS (
  SELECT patient_id,
         MAX(CASE WHEN item_code = '94932-1' THEN 1 ELSE 0 END) AS walks,
         MAX(CASE WHEN item_code = '95021-2' THEN 1 ELSE 0 END)
           + MAX(CASE WHEN item_code = '95022-0' THEN 1 ELSE 0 END) AS chair_kinds_used
  FROM latest_items
  WHERE answer_code = 'LA33-6'
  GROUP BY patient_id
),
-- Answers 05, 04, 03, 02, 01 and 88, in that order.
need_answers AS (
  SELECT patient_id, item_code, COUNT(DISTINCT item_position) AS answers
  FROM latest_items
  WHERE answer_code IN ('LA10073-7', 'LA28225-3', 'LA10055-4', 'LA11759-0', 'LA27665-1', 'LA26735-3')
  GROUP BY patient_id, item_code
),
-- The usual and the most dependent answer are about one activity, so together they are one need. A person who
-- uses both kinds of chair has the same item twice, once for each chair, and can have two needs in it.
activities_with_need AS (
  SELECT n.patient_id, a.area, a.activity, MAX(n.answers) AS answers
  FROM need_answers n
  JOIN activities a ON n.item_code IN (a.usual, a.most_dependent)
  GROUP BY n.patient_id, a.area, a.activity
),
needs AS (
  SELECT w.patient_id,
         SUM(CASE WHEN w.area = 'walking' THEN COALESCE(m.walks, 0)
                  WHEN w.area = 'wheelchair' THEN LEAST(COALESCE(m.chair_kinds_used, 0), w.answers)
                  ELSE 1
             END) AS number_of_needs
  FROM activities_with_need w
  LEFT JOIN mobility m ON m.patient_id = w.patient_id
  GROUP BY w.patient_id
),

-- ---- Personal priorities ----

-- Self-care, mobility and household priorities. One item is one priority. A box left empty is not a priority,
-- and neither is one with only spaces, line breaks or no-break spaces, CHR(160).
priorities AS (
  SELECT patient_id, COUNT(DISTINCT item_position) AS number_of_priorities
  FROM latest_items
  WHERE item_code IN ('94876-0', '94877-8', '94878-6')
    AND REGEXP_REPLACE(REPLACE(answer_text, CHR(160), ' '), '\s', '', 'g') <> ''
  GROUP BY patient_id
)
SELECT i.patient_id,
       1 AS initial_population,
       CASE WHEN n.number_of_needs >= 1 THEN 1 ELSE 0 END AS denominator,
       -- As many priorities as needs, and three are always enough.
       CASE WHEN n.number_of_needs >= 1
             AND COALESCE(p.number_of_priorities, 0) >= LEAST(n.number_of_needs, 3) THEN 1 ELSE 0 END AS numerator
FROM initial_population i
LEFT JOIN needs n ON n.patient_id = i.patient_id
LEFT JOIN priorities p ON p.patient_id = i.patient_id
