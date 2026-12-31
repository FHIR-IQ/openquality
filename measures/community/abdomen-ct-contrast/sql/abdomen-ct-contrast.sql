/*
@name: AbdomenCTContrast
@title: Abdomen Computed Tomography (CT) - Use of Contrast Material
@description: One row for each patient with a claim in the initial population, with the number of claims in each population.
@version: 0.1.0
@status: draft
*/
-- @param: measurement_period_start dateTime First moment of the measurement period, UTC
-- @param: measurement_period_end dateTime Last moment of the measurement period, UTC
-- @relatedDependency: http://openquality.us/ViewDefinition/abdomen-ct-contrast-claim as claim
-- @relatedDependency: http://openquality.us/ViewDefinition/abdomen-ct-contrast-claim_type_coding as claim_type_coding
-- @relatedDependency: http://openquality.us/ViewDefinition/abdomen-ct-contrast-claim_subtype_coding as claim_subtype_coding
-- @relatedDependency: http://openquality.us/ViewDefinition/abdomen-ct-contrast-claim_line_coding as claim_line_coding
-- @relatedDependency: http://openquality.us/ViewDefinition/abdomen-ct-contrast-claim_diagnosis_coding as claim_diagnosis_coding
-- @relatedDependency: http://openquality.us/ViewDefinition/abdomen-ct-contrast-claim_diagnosis_type_coding as claim_diagnosis_type_coding
-- @relatedDependency: http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113883.3.3157.1 as abdomen_ct_without_contrast
-- @relatedDependency: http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113883.3.3157.2 as abdomen_ct_with_contrast
-- @relatedDependency: http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113883.3.3157.21 as abdomen_ct_without_then_with_contrast
-- @relatedDependency: http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113883.3.3157.1017 as adrenal_mass
-- @relatedDependency: http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113883.3.3157.1019 as urinary_system_disease
-- @relatedDependency: http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113883.3.3157.1020 as hematuria
-- @relatedDependency: http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113883.3.3157.1021 as kidney_infection
-- @relatedDependency: http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113883.3.3157.1022 as jaundice
-- @relatedDependency: http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113883.3.3157.1023 as liver_lesion
-- @relatedDependency: http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113883.3.3157.1024 as bladder_cancer
-- @relatedDependency: http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113883.3.3157.1025 as pancreatic_cancer
-- @relatedDependency: http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113883.3.3157.1026 as aortic_disease
-- @relatedDependency: http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113883.3.3157.1027 as pancreatic_disease
-- @relatedDependency: http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113883.3.3157.1028 as kidney_ureter_disorder

WITH measurement_period AS (
  SELECT CAST(:measurement_period_start AS DATE) AS first_day, CAST(:measurement_period_end AS DATE) AS last_day
),
hospital_outpatient_claim AS (
  SELECT claim_id, patient_id, billable_start
  FROM claim
  WHERE status = 'active' AND claim_use = 'claim' AND outcome = 'complete'
    AND claim_id IN (
      SELECT claim_id FROM claim_type_coding
      WHERE system = 'http://terminology.hl7.org/CodeSystem/claim-type' AND code = 'institutional')
    AND claim_id IN (
      SELECT claim_id FROM claim_subtype_coding
      WHERE system = 'http://hl7.org/fhir/us/carin-bb/CodeSystem/C4BBInstitutionalClaimSubType' AND code = 'outpatient')
),
-- The date on the line, as recorded, in the time zone it was recorded in.
-- A line with no date takes the first day of its claim.
dated_line AS (
  SELECT c.claim_id, l.system, l.code, SUBSTRING(COALESCE(l.serviced_start, c.billable_start) FROM 1 FOR 10) AS study_date
  FROM hospital_outpatient_claim c
  JOIN claim_line_coding l ON l.claim_id = c.claim_id
),
abdomen_ct AS (
  SELECT system, code, 0 AS is_combined FROM abdomen_ct_without_contrast
  UNION ALL
  SELECT system, code, 0 AS is_combined FROM abdomen_ct_with_contrast
  UNION ALL
  SELECT system, code, 1 AS is_combined FROM abdomen_ct_without_then_with_contrast
),
abdomen_ct_line AS (
  SELECT l.claim_id, a.is_combined
  FROM dated_line l
  JOIN abdomen_ct a ON a.system = l.system AND a.code = l.code
  CROSS JOIN measurement_period p
  WHERE CASE WHEN LENGTH(l.study_date) = 10
             THEN CAST(l.study_date AS DATE) BETWEEN p.first_day AND p.last_day
             -- A date with no day, such as 2026-01, counts only when it is after the month (or year) in which
             -- the period starts and before the one in which it ends. CQL compares partial dates in this way.
             ELSE l.study_date > SUBSTRING(CAST(p.first_day AS VARCHAR) FROM 1 FOR LENGTH(l.study_date))
              AND l.study_date < SUBSTRING(CAST(p.last_day AS VARCHAR) FROM 1 FOR LENGTH(l.study_date))
        END
),
-- One row per claim, however many abdomen CT lines it has.
initial_population AS (
  SELECT c.claim_id, c.patient_id, MAX(l.is_combined) AS has_combined_study
  FROM hospital_outpatient_claim c
  JOIN abdomen_ct_line l ON l.claim_id = c.claim_id
  GROUP BY c.claim_id, c.patient_id
),
excluded_condition AS (
  SELECT system, code FROM adrenal_mass
  UNION SELECT system, code FROM urinary_system_disease
  UNION SELECT system, code FROM hematuria
  UNION SELECT system, code FROM kidney_infection
  UNION SELECT system, code FROM jaundice
  UNION SELECT system, code FROM liver_lesion
  UNION SELECT system, code FROM bladder_cancer
  UNION SELECT system, code FROM pancreatic_cancer
  UNION SELECT system, code FROM aortic_disease
  UNION SELECT system, code FROM pancreatic_disease
  UNION SELECT system, code FROM kidney_ureter_disorder
),
-- One row for each type of each diagnosis: 1 when the type is admitting or patient reason for visit.
diagnosis_type AS (
  SELECT claim_id, diagnosis_index, type_index,
         MAX(CASE WHEN (system = 'http://terminology.hl7.org/CodeSystem/ex-diagnosistype' AND code = 'admitting')
                    OR (system = 'http://hl7.org/fhir/us/carin-bb/CodeSystem/C4BBClaimDiagnosisType' AND code = 'patientreasonforvisit')
                  THEN 1 ELSE 0 END) AS is_admitting_or_reason
  FROM claim_diagnosis_type_coding
  GROUP BY claim_id, diagnosis_index, type_index
),
-- Diagnoses that have a type and no type other than those two. All others count as principal or secondary.
not_principal_or_secondary AS (
  SELECT claim_id, diagnosis_index
  FROM diagnosis_type
  GROUP BY claim_id, diagnosis_index
  HAVING MIN(is_admitting_or_reason) = 1
),
denominator_exclusion AS (
  SELECT DISTINCT d.claim_id
  FROM claim_diagnosis_coding d
  JOIN excluded_condition e ON e.system = d.system AND e.code = d.code
  LEFT JOIN not_principal_or_secondary n ON n.claim_id = d.claim_id AND n.diagnosis_index = d.diagnosis_index
  WHERE n.claim_id IS NULL
)
SELECT i.patient_id,
       COUNT(*) AS initial_population,
       COUNT(*) AS denominator,
       COUNT(x.claim_id) AS denominator_exclusion,
       -- A claim that is excluded from the denominator is not counted in the numerator.
       SUM(CASE WHEN x.claim_id IS NULL THEN i.has_combined_study ELSE 0 END) AS numerator
FROM initial_population i
LEFT JOIN denominator_exclusion x ON x.claim_id = i.claim_id
GROUP BY i.patient_id
