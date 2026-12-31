/*
@name: ScreeningForMetabolicDisordersIPF
@title: Screening for Metabolic Disorders in Inpatient Psychiatric Facilities
@description: One row for each patient discharged from inpatient psychiatric care in the period, with the number of stays in each population.
@version: 0.1.0
@status: draft
*/
-- @param: measurement_period_start dateTime First moment of the measurement period, UTC
-- @param: measurement_period_end dateTime Last moment of the measurement period, UTC
-- @relatedDependency: http://openquality.us/ViewDefinition/screening-for-metabolic-disorders-ipf-dosage_instruction as dosage_instruction
-- @relatedDependency: http://openquality.us/ViewDefinition/screening-for-metabolic-disorders-ipf-encounter as encounter
-- @relatedDependency: http://openquality.us/ViewDefinition/screening-for-metabolic-disorders-ipf-encounter_disposition as encounter_disposition
-- @relatedDependency: http://openquality.us/ViewDefinition/screening-for-metabolic-disorders-ipf-encounter_location as encounter_location
-- @relatedDependency: http://openquality.us/ViewDefinition/screening-for-metabolic-disorders-ipf-location_type as location_type
-- @relatedDependency: http://openquality.us/ViewDefinition/screening-for-metabolic-disorders-ipf-medication_code as medication_code
-- @relatedDependency: http://openquality.us/ViewDefinition/screening-for-metabolic-disorders-ipf-medication_request as medication_request
-- @relatedDependency: http://openquality.us/ViewDefinition/screening-for-metabolic-disorders-ipf-medication_request_code as medication_request_code
-- @relatedDependency: http://openquality.us/ViewDefinition/screening-for-metabolic-disorders-ipf-observation as observation
-- @relatedDependency: http://openquality.us/ViewDefinition/screening-for-metabolic-disorders-ipf-observation_component as observation_component
-- @relatedDependency: http://openquality.us/ViewDefinition/screening-for-metabolic-disorders-ipf-observation_not_done as observation_not_done
-- @relatedDependency: http://openquality.us/ViewDefinition/screening-for-metabolic-disorders-ipf-observation_performer as observation_performer

-- -------------------------------------------------------------- 1. The stay

-- The parts of the Encounter that were spent at a psychiatric hospital or on a psychiatric unit.
-- A planned or reserved location was never used.
WITH psychiatric_locations AS (
  SELECT encounter_id, location_start, location_end
  FROM encounter_location
  WHERE (location_status IS NULL OR location_status NOT IN ('planned', 'reserved'))
    AND location_id IN (
      SELECT location_id FROM location_type
      WHERE system = 'http://terminology.hl7.org/CodeSystem/v3-RoleCode'
        AND code IN ('PHU', 'PSYCHF')  -- psychiatric hospital unit, psychiatric care facility
    )
),
-- The specification asks for the dates of inpatient psychiatric care. On a unit of a general
-- hospital those are the dates of the unit, from its first start to its last end. A date that
-- the location does not have is taken from the Encounter. Dates are kept as recorded.
psychiatric_stays AS (
  SELECT e.patient_id, e.encounter_id,
         MIN(CAST(SUBSTRING(COALESCE(p.location_start, e.period_start) FROM 1 FOR 10) AS DATE)) AS admission_date,
         MAX(CAST(SUBSTRING(COALESCE(p.location_end, e.period_end) FROM 1 FOR 10) AS DATE)) AS discharge_date,
         -- The day the patient left the hospital, which can be after the unit.
         MAX(CAST(SUBSTRING(COALESCE(e.period_end, '9999-12-31') FROM 1 FOR 10) AS DATE)) AS left_hospital_date
  FROM encounter e
  JOIN psychiatric_locations p ON p.encounter_id = e.encounter_id
  WHERE e.status = 'finished'
    AND e.class_system = 'http://terminology.hl7.org/CodeSystem/v3-ActCode'
    AND e.class_code IN ('IMP', 'ACUTE')
  GROUP BY e.patient_id, e.encounter_id
),
initial_population AS (
  SELECT *
  FROM psychiatric_stays
  WHERE discharge_date BETWEEN CAST(:measurement_period_start AS DATE) AND CAST(:measurement_period_end AS DATE)
),

-- ------------------------------------------------------------ 2. Denominator

-- The drug is named on the order itself or in the Medication the order points to.
order_drug AS (
  SELECT order_id, system, code
  FROM medication_request_code
  UNION ALL
  SELECT r.order_id, m.system, m.code
  FROM medication_request r
  JOIN medication_code m ON m.medication_id = r.medication_id
),
-- Products that contain a drug in Table 1 of Appendix B, without short-acting injections and
-- suppositories. The specification names drugs, not codes. The codes come from RxNorm (version
-- of December 7, 2026).
routinely_scheduled_antipsychotic AS (
  SELECT order_id
  FROM order_drug
  WHERE system = 'http://www.nlm.nih.gov/research/umls/rxnorm'
    AND code IN (
      -- aripiprazole
      '349490', '349545', '349547', '349553', '352307', '352308', '352309', '352310', '402131', '404602',
      '485496', '602964', '615172', '643019', '643022', '643027', '643058', '1602163', '1602171', '1602604',
      '1602607', '1659812', '1659814', '1659816', '1659818', '1998451', '1998453', '1998454', '1998455', '1998456',
      '1998457', '1998458', '1998459', '1998460', '1998461', '1998462', '1998463', '2636637', '2636640', '2636645',
      '2636646', '2697158', '2697164', '2697165', '2697167', '2697168', '2697170',
      -- aripiprazole lauroxil
      '1673269', '1673274', '1673277', '1673278', '1673279', '1673280', '1925262', '1925264', '2049341', '2049343',
      -- asenapine
      '859975', '859979', '859981', '859983', '1606337', '1606490', '2261741', '2261750', '2261758', '2265729',
      '2265732', '2265735',
      -- brexpiprazole
      '1658319', '1658325', '1658327', '1658329', '1658331', '1658333', '1658335', '1658337', '1658339', '1658341',
      '1658343', '1658345',
      -- cariprazine
      '1667660', '1667666', '1667668', '1667670', '1667672', '1667674', '1667676', '1667678', '1741746', '1741747',
      '2729792', '2729794', '2729796', '2729798',
      -- chlorpromazine
      '991039', '991044', '991053', '991184', '991188', '991194', '991238', '991241', '991332', '991336',
      '991344', '991366',
      -- clozapine
      '104775', '104776', '197535', '197536', '309374', '404669', '429212', '476177', '476179', '721773',
      '996921', '1006801', '1369825', '1369831', '2269079', '2269081',
      -- fluphenazine
      '859824', '859835', '859841', '860918', '861848', '865117', '865123', '865143', '865146', '865148',
      -- haloperidol
      '108375', '108872', '108873', '141935', '197754', '199319', '249960', '310670', '310671', '310672',
      '310673', '314034', '314035', '859867', '859871', '1719803', '1719847', '1719862', '1720026',
      -- iloperidone
      '848722', '848726', '848728', '848730', '848732', '848734', '848736', '848738', '848740', '848742',
      '848744', '848746', '848748', '848750', '848751', '848752', '2714234', '2714235', '2720356', '2720357',
      -- loxapine
      '311385', '311386', '314075', '314078', '1367518', '1367521',
      -- lumateperone
      '2275607', '2275613', '2607529', '2607531', '2607533', '2607535',
      -- lurasidone
      '1040031', '1040036', '1040041', '1040043', '1235247', '1235249', '1297278', '1297357', '1431235', '1431237',
      -- olanzapine
      '153046', '153047', '153048', '200034', '212405', '261337', '283639', '284514', '312076', '312077',
      '312078', '312079', '314154', '314155', '351107', '351108', '403969', '403970', '403971', '403972',
      '721787', '725064', '725080', '754503', '754504', '754505', '754506', '1718925', '1718928', '1718930',
      '1718932', '1718934', '1718936', '2570392', '2570398', '2570399', '2570401', '2570402', '2570404', '2570405',
      '2570407',
      -- paliperidone
      '672567', '672569', '672571', '686441', '686443', '686445', '858048', '858051', '858052', '858053',
      '858054', '858055', '858056', '858057', '858073', '858074', '866103', '866105', '1650966', '1650968',
      '1650971', '1650972', '1650973', '1650974', '1650975', '1650976', '2570418', '2570419', '2570420', '2570421',
      '2699342', '2699348', '2699350', '2699351', '2699352', '2699353', '2699354',
      -- perphenazine
      '108874', '108875', '198075', '198076', '198077', '198078', '856706', '856720', '856797', '856825',
      '856840',
      -- pimozide
      '104748', '198103', '312439',
      -- quetiapine
      '153638', '153639', '153640', '284509', '312743', '312744', '312745', '317174', '389201', '616483',
      '616485', '616487', '616489', '721791', '721793', '721794', '721795', '721796', '721797', '853201',
      '853202', '895670', '895671', '1648646', '1648647',
      -- risperidone
      '104781', '104782', '104783', '104784', '153791', '199387', '211489', '262222', '312828', '312829',
      '312830', '312831', '312832', '314211', '401953', '401954', '402010', '402011', '402012', '403825',
      '616698', '616705', '645037', '706822', '706825', '706827', '706829', '706831', '2055667', '2055672',
      '2055675', '2055676', '2636033', '2636039', '2636041', '2636042', '2636043', '2636044', '2636045', '2636046',
      '2636047', '2636048', '2636049', '2636050', '2636051', '2636052', '2639732', '2639734', '2639736', '2639738',
      -- thioridazine
      '108878', '198270', '198271', '198272', '198273', '198274', '198275', '246229', '313352', '313353',
      '313354', '313357', '313358', '392994',
      -- thiothixene
      '313361', '313362', '313364', '313366', '313368',
      -- trifluoperazine
      '104762', '104763', '104764', '198322', '198323', '198324', '198325', '245380', '313473', '483998',
      '756203',
      -- xanomeline
      '2694843', '2694850', '2694853', '2694855', '2694989', '2694991', '2694992', '2694993', '2695671', '2695672',
      -- ziprasidone
      '284548', '284549', '284550', '285127', '313776', '313777', '313778', '314286'
    )
),
-- An order is as needed when every one of its instructions says so, by a true flag or by a
-- reason. An order with a scheduled instruction and an as-needed instruction is still scheduled.
taken_only_as_needed AS (
  SELECT order_id
  FROM dosage_instruction
  GROUP BY order_id
  HAVING BOOL_AND(COALESCE(as_needed, has_as_needed_reason))
),
scheduled_antipsychotic_discharge_orders AS (
  SELECT patient_id, order_id,
         CASE WHEN LENGTH(authored_on) >= 10 THEN CAST(SUBSTRING(authored_on FROM 1 FOR 10) AS DATE) END AS order_date
  FROM medication_request
  WHERE status IN ('active', 'completed')
    AND intent IN ('order', 'original-order', 'reflex-order', 'filler-order', 'instance-order')
    AND do_not_perform IS NOT TRUE
    AND category_system = 'http://terminology.hl7.org/CodeSystem/medicationrequest-category'
    AND category_code = 'discharge'
    AND order_id IN (SELECT order_id FROM routinely_scheduled_antipsychotic)
    AND order_id NOT IN (SELECT order_id FROM taken_only_as_needed)
),
denominator AS (
  SELECT s.*
  FROM initial_population s
  WHERE EXISTS (
    SELECT 1 FROM scheduled_antipsychotic_discharge_orders o
    WHERE o.patient_id = s.patient_id
      -- Where no start is recorded, only the end of the stay limits the order.
      AND (o.order_date >= s.admission_date OR s.admission_date IS NULL)
      AND o.order_date <= s.left_hospital_date
  )
),

-- ----------------------------------------------------------- 3. Screenings

-- FHIR allows a date without a day, or without a month and a day. Such a date is read as the
-- first and the last day it can be, and both must fit.
dated_observations AS (
  SELECT o.*,
         CAST(observed_from + CASE LENGTH(observed) WHEN 4 THEN INTERVAL '1 year' WHEN 7 THEN INTERVAL '1 month' ELSE INTERVAL '1 day' END
              - INTERVAL '1 day' AS DATE) AS observed_to,
         CAST(SUBSTRING(issued FROM 1 FOR 10) AS DATE) AS issued_date
  FROM (
    SELECT v.*, CAST(SUBSTRING(observed || '-01-01' FROM 1 FOR 10) AS DATE) AS observed_from
    FROM (
      SELECT x.*, COALESCE(effective_date_time, effective_end) AS observed
      FROM observation x
      WHERE status IN ('final', 'amended', 'corrected')
        AND system = 'http://loinc.org'
    ) v
  ) o
),
-- The specification asks for the result date, so for laboratory tests the time of issue comes
-- first. A value written as greater than or less than a number is not a value.
reported_observations AS (
  SELECT patient_id, observation_id, code, observed_from, observed_to,
         COALESCE(issued_date, observed_from) AS result_from,
         COALESCE(issued_date, observed_to) AS result_to,
         value IS NOT NULL AND value_comparator IS NULL
           AND COALESCE(value_unit_system, 'http://unitsofmeasure.org') = 'http://unitsofmeasure.org' AS has_value,
         COALESCE(absent_reason_system = 'http://terminology.hl7.org/CodeSystem/data-absent-reason'
                  AND absent_reason_code = 'not-a-number', FALSE) AS could_not_be_calculated
  FROM dated_observations
),
-- A reading needs both numbers. One that the patient reported does not count.
blood_pressure_dates AS (
  SELECT o.patient_id, o.observed_from, o.observed_to
  FROM reported_observations o
  JOIN observation_component c ON c.observation_id = o.observation_id
  WHERE o.code = '85354-9'
    AND c.system = 'http://loinc.org'
    AND c.code IN ('8480-6', '8462-4')  -- systolic, diastolic
    AND c.value IS NOT NULL AND c.value_comparator IS NULL
    AND COALESCE(c.value_unit_system, 'http://unitsofmeasure.org') = 'http://unitsofmeasure.org'
    AND NOT EXISTS (
      SELECT 1 FROM observation_performer p
      WHERE p.observation_id = o.observation_id AND p.performer_patient_id = o.patient_id
    )
  GROUP BY o.patient_id, o.observation_id, o.observed_from, o.observed_to
  HAVING COUNT(DISTINCT c.code) = 2
),
screenings AS (
  SELECT patient_id, 'body mass index' AS screening, observed_from AS first_day, observed_to AS last_day
  FROM reported_observations
  WHERE code = '39156-5' AND has_value
  UNION ALL
  SELECT patient_id, 'blood pressure', observed_from, observed_to
  FROM blood_pressure_dates
  UNION ALL
  -- Hemoglobin A1c, fasting glucose in serum or plasma, or glucose two hours after 75 g by mouth.
  SELECT patient_id, 'blood glucose', result_from, result_to
  FROM reported_observations
  WHERE code IN ('4548-4', '17856-6', '59261-8', '4549-2', '71875-9', '1558-6', '14771-0', '1518-0', '14995-5')
    AND has_value
  UNION ALL
  -- A lipid value that the laboratory reports as not calculable counts.
  SELECT patient_id,
         CASE WHEN code IN ('2093-3', '14647-2') THEN 'total cholesterol'
              WHEN code IN ('2571-8', '14927-8', '1644-4') THEN 'triglycerides'
              WHEN code IN ('2085-9', '14646-4') THEN 'HDL cholesterol'
              WHEN code IN ('2089-1', '13457-7', '18262-6', '22748-8', '39469-2', '69419-0', '96259-7') THEN 'LDL cholesterol'
         END,
         result_from, result_to
  FROM reported_observations
  WHERE has_value OR could_not_be_calculated
),
-- All seven are needed. The same calendar day one year before discharge counts, and so does
-- the day of discharge.
screening_is_complete AS (
  SELECT s.encounter_id
  FROM denominator s
  JOIN screenings r ON r.patient_id = s.patient_id
   AND r.first_day >= CAST(s.discharge_date - INTERVAL '12 months' AS DATE)
   AND r.last_day <= s.discharge_date
  GROUP BY s.encounter_id
  HAVING COUNT(DISTINCT r.screening) = 7
),

-- -------------------------------------------------- 4. Denominator exclusions

-- The specification accepts only this exact wording, so it is matched as text, ignoring
-- capital letters.
screening_could_not_be_completed AS (
  SELECT DISTINCT s.encounter_id
  FROM denominator s
  JOIN observation_not_done n ON n.patient_id = s.patient_id
  WHERE n.status = 'cancelled'
    AND (LOWER(n.reason_text) LIKE '%enduring unstable medical condition%'
         OR LOWER(n.reason_text) LIKE '%enduring unstable psychological condition%')
    AND CAST(SUBSTRING(n.issued FROM 1 FOR 10) AS DATE) <= s.discharge_date
    AND (CAST(SUBSTRING(n.issued FROM 1 FOR 10) AS DATE) >= s.admission_date OR s.admission_date IS NULL)
),
died AS (
  SELECT encounter_id
  FROM encounter_disposition
  WHERE (system = 'http://terminology.hl7.org/CodeSystem/discharge-disposition' AND code = 'exp')
     OR (system = 'http://snomed.info/sct' AND code = '371828006')
),
denominator_exclusions AS (
  SELECT encounter_id
  FROM denominator
  WHERE discharge_date - admission_date <= 3
     OR discharge_date - admission_date >= 365
     OR encounter_id IN (SELECT encounter_id FROM died)
     -- The reason removes a patient only if a screening is in fact missing.
     OR (encounter_id IN (SELECT encounter_id FROM screening_could_not_be_completed)
         AND encounter_id NOT IN (SELECT encounter_id FROM screening_is_complete))
)
SELECT i.patient_id,
       COUNT(*) AS initial_population,
       COUNT(d.encounter_id) AS denominator,
       COUNT(x.encounter_id) AS denominator_exclusion,
       -- A stay that is excluded from the denominator is not counted in the numerator.
       COUNT(CASE WHEN x.encounter_id IS NULL THEN c.encounter_id END) AS numerator
FROM initial_population i
LEFT JOIN denominator d ON d.encounter_id = i.encounter_id
LEFT JOIN denominator_exclusions x ON x.encounter_id = i.encounter_id
LEFT JOIN screening_is_complete c ON c.encounter_id = i.encounter_id
GROUP BY i.patient_id
