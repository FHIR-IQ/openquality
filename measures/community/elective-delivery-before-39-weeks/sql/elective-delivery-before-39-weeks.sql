/*
@name: ElectiveDeliveryBefore39Weeks
@title: Maternity Care: Elective Delivery (Without Medical Indication) at < 39 Weeks (Overuse)
@description: One row for each patient with a delivery in the initial population. Each column is a number of deliveries.
@version: 0.1.0
@status: draft
*/
-- @param: measurement_period_start dateTime First moment of the measurement period, UTC
-- @param: measurement_period_end dateTime Last moment of the measurement period, UTC
-- @relatedDependency: http://openquality.us/ViewDefinition/elective-delivery-before-39-weeks-procedure_coding as procedure_coding
-- @relatedDependency: http://openquality.us/ViewDefinition/elective-delivery-before-39-weeks-condition_coding as condition_coding

-- SUBSTRING keeps the date as recorded, in the time zone it was recorded in. A date without a day matches nothing.
WITH completed_procedure AS (
  SELECT procedure_id, patient_id, encounter_reference, system, code,
         CASE WHEN LENGTH(performed_start) >= 10
              THEN CAST(SUBSTRING(performed_start FROM 1 FOR 10) AS DATE) END AS performed_on
  FROM procedure_coding
  WHERE status = 'completed'
),
delivery AS (
  SELECT DISTINCT procedure_id, patient_id, encounter_reference, performed_on
  FROM completed_procedure
  WHERE system = 'http://www.ama-assn.org/go/cpt'
    AND code IN ('59400', '59409', '59410', '59510', '59514', '59515',
                 '59610', '59612', '59614', '59618', '59620', '59622')
    AND performed_on BETWEEN CAST(:measurement_period_start AS DATE) AND CAST(:measurement_period_end AS DATE)
),
-- Z37.0, an encounter diagnosis or a problem list entry.
single_live_birth AS (
  SELECT patient_id, encounter_reference,
         CASE WHEN LENGTH(recorded_date) >= 10
              THEN CAST(SUBSTRING(recorded_date FROM 1 FOR 10) AS DATE) END AS recorded_on,
         CASE WHEN LENGTH(onset_start) >= 10
              THEN CAST(SUBSTRING(onset_start FROM 1 FOR 10) AS DATE) END AS onset_on
  FROM condition_coding
  WHERE system = 'http://hl7.org/fhir/sid/icd-10-cm' AND code = 'Z37.0'
    AND (is_confirmed OR NOT has_verification_status)
),
-- The quality data codes reported for each delivery: same encounter, or same day.
reported AS (
  SELECT DISTINCT d.patient_id, d.procedure_id, r.code
  FROM delivery d
  JOIN completed_procedure r
    ON r.patient_id = d.patient_id
   AND (r.encounter_reference = d.encounter_reference OR r.performed_on = d.performed_on)
  WHERE r.system = 'http://www.cms.gov/Medicare/Coding/HCPCSReleaseCodeSets'
    AND r.code IN ('M1444', 'G9355', 'G9361', 'G9356')
),
initial_population AS (
  SELECT d.patient_id, d.procedure_id
  FROM delivery d
  WHERE EXISTS (
      SELECT 1 FROM single_live_birth b
      WHERE b.patient_id = d.patient_id
        AND (b.encounter_reference = d.encounter_reference
             OR b.recorded_on = d.performed_on
             OR b.onset_on = d.performed_on))
    -- M1444: delivery before 39 weeks.
    AND EXISTS (SELECT 1 FROM reported r
                WHERE r.patient_id = d.patient_id AND r.procedure_id = d.procedure_id AND r.code = 'M1444')
),
-- One row for each delivery, with the first code found in the order the specification checks them.
delivery_result AS (
  SELECT i.patient_id, i.procedure_id,
         CASE WHEN MAX(CASE WHEN r.code = 'G9355' THEN 1 END) = 1 THEN 'not elective'
              WHEN MAX(CASE WHEN r.code = 'G9361' THEN 1 END) = 1 THEN 'medical indication'
              WHEN MAX(CASE WHEN r.code = 'G9356' THEN 1 END) = 1 THEN 'elective'
              ELSE 'not reported'
         END AS outcome
  FROM initial_population i
  LEFT JOIN reported r ON r.patient_id = i.patient_id AND r.procedure_id = i.procedure_id
  GROUP BY i.patient_id, i.procedure_id
)
SELECT patient_id,
       COUNT(*) AS initial_population,
       COUNT(*) AS denominator,
       SUM(CASE WHEN outcome = 'medical indication' THEN 1 ELSE 0 END) AS denominator_exception,
       SUM(CASE WHEN outcome = 'elective' THEN 1 ELSE 0 END) AS numerator
FROM delivery_result
GROUP BY patient_id
