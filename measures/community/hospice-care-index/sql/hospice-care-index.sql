/*
@name: HospiceCareIndex
@title: Hospice Care Index
@description: One row for each patient and rate, with the number of hospice claims in each population. The rates are indicators 2, 3, 4, 5, 6 and 10, as group_index 0 to 5.
@version: 0.1.0
@status: draft
*/
-- @param: measurement_period_start dateTime First moment of the measurement period, UTC
-- @param: measurement_period_end dateTime Last moment of the measurement period, UTC
-- @relatedDependency: http://openquality.us/ViewDefinition/hospice-care-index-patient as patient
-- @relatedDependency: http://openquality.us/ViewDefinition/hospice-care-index-claim as claim
-- @relatedDependency: http://openquality.us/ViewDefinition/hospice-care-index-claim_info as claim_info
-- @relatedDependency: http://openquality.us/ViewDefinition/hospice-care-index-claim_line as claim_line
-- @relatedDependency: http://openquality.us/ViewDefinition/hospice-care-index-claim_line_code as claim_line_code

-- ----------------------------------------------------------- 1. Claim lines

-- What the codes on a line say it is. HCPCS is written with http or, in CARIN Blue Button, with https.
WITH line_kind AS (
  SELECT claim_id, line_position,
         BOOL_OR(is_revenue AND code IN ('0651', '0652', '0655', '0656')) AS is_level_of_care,
         BOOL_OR(is_revenue AND code = '0652') AS is_continuous_home_care,
         BOOL_OR(is_revenue AND code = '0656') AS is_general_inpatient,
         -- The specification writes 055x and 056x: any fourth digit in the category.
         BOOL_OR(is_revenue AND code LIKE '055%') AS is_skilled_nursing,
         BOOL_OR(is_revenue AND code LIKE '056%') AS is_medical_social_services,
         BOOL_OR(field = 'modifier' AND code = 'PM'
                 AND system IN ('http://www.cms.gov/Medicare/Coding/HCPCSReleaseCodeSets',
                                'https://www.cms.gov/Medicare/Coding/HCPCSReleaseCodeSets')) AS is_post_mortem
  FROM (
    SELECT c.*, field = 'revenue' AND system = 'https://www.nubc.org/CodeSystem/RevenueCodes' AS is_revenue
    FROM claim_line_code c
  ) codes
  GROUP BY claim_id, line_position
),
-- Dates are kept as recorded. A visit that crosses midnight is dated on the day it ended.
dated_line AS (
  SELECT k.*, l.units,
         CAST(SUBSTRING(COALESCE(l.serviced_date, l.serviced_start) FROM 1 FOR 10) AS DATE) AS first_day,
         CAST(SUBSTRING(COALESCE(l.serviced_date, l.serviced_end, l.serviced_start) FROM 1 FOR 10) AS DATE) AS visit_day
  FROM claim_line l
  JOIN line_kind k ON k.claim_id = l.claim_id AND k.line_position = l.line_position
),
-- A level of care line is dated on its first day and its units are days. Continuous home care
-- is the exception: each day has its own line and the units are 15 minutes.
line AS (
  SELECT l.*,
         CASE WHEN is_continuous_home_care THEN first_day
              WHEN units >= 1 THEN first_day + (CAST(FLOOR(units) AS INTEGER) - 1)
              ELSE COALESCE(visit_day, first_day)
         END AS last_day_billed
  FROM dated_line l
),

-- ------------------------------------------------------------ 2. The claims

claims AS (
  SELECT DISTINCT c.patient_id, c.claim_id,
         COALESCE(c.provider_reference, c.provider_identifier, '') AS hospice_key,
         CAST(SUBSTRING(c.billable_start FROM 1 FOR 10) AS DATE) AS from_date,
         CAST(SUBSTRING(c.billable_end FROM 1 FOR 10) AS DATE) AS through_date,
         COALESCE(c.subtype_system = 'http://hl7.org/fhir/us/carin-bb/CodeSystem/C4BBInstitutionalClaimSubType'
                  AND c.subtype_code = 'inpatient', FALSE) AS is_inpatient,
         EXISTS (SELECT 1 FROM line l WHERE l.claim_id = c.claim_id AND l.is_level_of_care) AS is_hospice
  FROM claim c
  WHERE c.status = 'active'
    AND c.claim_use = 'claim'
    AND c.type_system = 'http://terminology.hl7.org/CodeSystem/claim-type' AND c.type_code = 'institutional'
),
-- What each discharge status on a claim says. One with no NUBC code does not show a discharge.
discharge_status AS (
  SELECT claim_id, info_position,
         BOOL_OR(code IN ('40', '41', '42')) AS is_death,
         -- Still a patient, or moved to a home hospice or a facility hospice.
         BOOL_OR(code IN ('30', '50', '51')) AS is_still_in_hospice_care,
         NOT BOOL_OR(code IN ('30', '40', '41', '42', '50', '51')) AS is_live_discharge
  FROM claim_info
  WHERE category_system = 'http://hl7.org/fhir/us/carin-bb/CodeSystem/C4BBSupportingInfoType'
    AND category_code = 'discharge-status'
    AND system = 'https://www.nubc.org/CodeSystem/PatDischargeStatus'
  GROUP BY claim_id, info_position
),
-- Claims are assigned to the period by their through date.
hospice_claims AS (
  SELECT DISTINCT patient_id, claim_id, hospice_key, from_date, through_date,
         COALESCE(through_date BETWEEN CAST(:measurement_period_start AS DATE)
                                   AND CAST(:measurement_period_end AS DATE), FALSE) AS is_in_period
  FROM claims
  WHERE is_hospice
),
-- The days billed on each level of care line.
care_days AS (
  SELECT c.patient_id, c.claim_id, c.hospice_key, c.is_in_period, l.first_day, l.last_day_billed AS last_day
  FROM hospice_claims c
  JOIN line l ON l.claim_id = c.claim_id
  WHERE l.is_level_of_care AND l.first_day IS NOT NULL
),

-- ----------------------------- 3. Indicator 2: gaps in skilled nursing visits

-- A stay is a run of days billed by one hospice without a break, in the claims of the period.
-- A new stay starts where no earlier line reaches the day before.
stays AS (
  SELECT patient_id, hospice_key, MIN(first_day) AS first_day, MAX(last_day) AS last_day
  FROM (
    SELECT d.*, SUM(CASE WHEN first_day <= reached + 1 THEN 0 ELSE 1 END)
                  OVER (PARTITION BY patient_id, hospice_key ORDER BY first_day, last_day
                        ROWS UNBOUNDED PRECEDING) AS stay_number
    FROM (
      SELECT c.*, MAX(last_day) OVER (PARTITION BY patient_id, hospice_key ORDER BY first_day, last_day
                                      ROWS BETWEEN UNBOUNDED PRECEDING AND 1 PRECEDING) AS reached
      FROM care_days c
      WHERE is_in_period
    ) d
  ) numbered
  GROUP BY patient_id, hospice_key, stay_number
),
-- One claim stands for one stay: the claim that bills its last day. Of several, the first stay is taken.
stay_ending_on AS (
  SELECT c.patient_id, c.claim_id, c.hospice_key, MIN(s.first_day) AS first_day, MIN(s.last_day) AS last_day
  FROM care_days c
  JOIN stays s ON s.patient_id = c.patient_id AND s.hospice_key = c.hospice_key AND s.last_day = c.last_day
  WHERE c.is_in_period
  GROUP BY c.patient_id, c.claim_id, c.hospice_key
),
-- Days with a skilled nursing visit, and days of continuous home care or general inpatient care,
-- which are taken to include one.
nursing_days AS (
  SELECT c.patient_id, c.hospice_key,
         CASE WHEN l.is_skilled_nursing THEN l.visit_day ELSE l.first_day END AS first_day,
         CASE WHEN l.is_skilled_nursing THEN l.visit_day ELSE l.last_day_billed END AS last_day
  FROM hospice_claims c
  JOIN line l ON l.claim_id = c.claim_id
  WHERE c.is_in_period
    AND (l.is_skilled_nursing OR l.is_continuous_home_care OR l.is_general_inpatient)
),
-- A run of days without nursing starts on the first day of the stay or on the day after nursing.
has_eight_days_without_nursing AS (
  SELECT DISTINCT f.claim_id
  FROM (
    SELECT s.*, s.first_day AS gap_start FROM stay_ending_on s
    UNION ALL
    SELECT s.*, n.last_day + 1 AS gap_start
    FROM stay_ending_on s
    JOIN nursing_days n ON n.patient_id = s.patient_id AND n.hospice_key = s.hospice_key
  ) f
  WHERE f.gap_start >= f.first_day
    AND f.gap_start + 7 <= f.last_day
    AND NOT EXISTS (
      SELECT 1 FROM nursing_days n
      WHERE n.patient_id = f.patient_id AND n.hospice_key = f.hospice_key
        AND n.first_day <= f.gap_start + 7 AND n.last_day >= f.gap_start
    )
),

-- ------------------------------- 4. Indicators 3 to 6: live discharges

live_discharges AS (
  SELECT c.patient_id, c.claim_id, c.through_date
  FROM hospice_claims c
  WHERE c.is_in_period
    AND EXISTS (SELECT 1 FROM discharge_status d WHERE d.claim_id = c.claim_id AND d.is_live_discharge)
),
-- Days billed by any hospice, up to and including the day of the discharge. Each day counts
-- once: a line adds only the days after the last one that earlier lines reached.
lifetime_hospice_days AS (
  SELECT claim_id,
         SUM(GREATEST(0, last_day - GREATEST(first_day - 1, COALESCE(reached, first_day - 1)))) AS days
  FROM (
    SELECT claim_id, first_day, last_day,
           MAX(last_day) OVER (PARTITION BY claim_id ORDER BY first_day, last_day
                               ROWS BETWEEN UNBOUNDED PRECEDING AND 1 PRECEDING) AS reached
    FROM (
      SELECT d.claim_id, c.first_day, LEAST(c.last_day, d.through_date) AS last_day
      FROM live_discharges d
      JOIN care_days c ON c.patient_id = d.patient_id AND c.first_day <= d.through_date
    ) up_to_discharge
  ) in_order
  GROUP BY claim_id
),
-- Inpatient claims. A hospice's own inpatient claim is not a hospital stay, and neither is a skilled
-- nursing claim: hospital inpatient bills are type 11x, written with or without a leading zero.
hospital_claims AS (
  SELECT c.patient_id, c.from_date, c.through_date
  FROM claims c
  WHERE c.is_inpatient AND NOT c.is_hospice
    AND c.from_date <= c.through_date
    AND NOT EXISTS (
      SELECT 1 FROM claim_info i
      WHERE i.claim_id = c.claim_id
        AND i.category_system = 'http://hl7.org/fhir/us/carin-bb/CodeSystem/C4BBSupportingInfoType'
        AND i.category_code = 'typeofbill'
        AND i.system = 'https://www.nubc.org/CodeSystem/TypeOfBill'
        AND i.code NOT LIKE '011%' AND i.code NOT LIKE '11%'
    )
),
-- Claims that overlap or follow on the next day are one hospitalization.
hospitalizations AS (
  SELECT patient_id, MIN(from_date) AS first_day, MAX(through_date) AS last_day
  FROM (
    SELECT h.*, SUM(CASE WHEN from_date <= reached + 1 THEN 0 ELSE 1 END)
                  OVER (PARTITION BY patient_id ORDER BY from_date, through_date
                        ROWS UNBOUNDED PRECEDING) AS hospitalization_number
    FROM (
      SELECT c.*, MAX(through_date) OVER (PARTITION BY patient_id ORDER BY from_date, through_date
                                          ROWS BETWEEN UNBOUNDED PRECEDING AND 1 PRECEDING) AS reached
      FROM hospital_claims c
    ) h
  ) numbered
  GROUP BY patient_id, hospitalization_number
),
-- Claims that start hospice care. A claim that takes over from one that ended the same day or the
-- day before, with the patient still in care or moved to another hospice, is not a new admission.
hospice_admissions AS (
  SELECT c.patient_id, c.claim_id, c.from_date
  FROM hospice_claims c
  WHERE NOT EXISTS (
    SELECT 1
    FROM hospice_claims earlier
    JOIN discharge_status d ON d.claim_id = earlier.claim_id AND d.is_still_in_hospice_care
    WHERE earlier.patient_id = c.patient_id AND earlier.claim_id <> c.claim_id
      AND c.from_date - earlier.through_date BETWEEN 0 AND 1
  )
),
-- The date of death on the patient record, or the end of the hospice claim that shows the death.
date_of_death AS (
  SELECT p.patient_id,
         CASE WHEN p.deceased_date IS NULL THEN d.last_claim_ended
              WHEN LENGTH(p.deceased_date) >= 10 THEN CAST(SUBSTRING(p.deceased_date FROM 1 FOR 10) AS DATE)
         END AS died_on
  FROM patient p
  LEFT JOIN (
    SELECT c.patient_id, MAX(c.through_date) AS last_claim_ended
    FROM hospice_claims c
    JOIN discharge_status s ON s.claim_id = c.claim_id AND s.is_death
    GROUP BY c.patient_id
  ) d ON d.patient_id = p.patient_id
),
-- The hospital stay starts on the day of the live discharge or up to 2 days later. In type 1 the
-- patient is back in hospice on the last hospital day or up to 2 days later. In type 2 the patient
-- died in the hospital.
burdensome_transitions AS (
  SELECT d.claim_id,
         BOOL_OR(EXISTS (
           SELECT 1 FROM hospice_admissions a
           WHERE a.patient_id = d.patient_id AND a.claim_id <> d.claim_id
             AND a.from_date - h.last_day BETWEEN 0 AND 2
         )) AS is_type_1,
         BOOL_OR(EXISTS (
           SELECT 1 FROM date_of_death x
           WHERE x.patient_id = d.patient_id AND x.died_on BETWEEN h.first_day AND h.last_day
         )) AS is_type_2
  FROM live_discharges d
  JOIN hospitalizations h ON h.patient_id = d.patient_id AND h.first_day - d.through_date BETWEEN 0 AND 2
  GROUP BY d.claim_id
),

-- ------------------------------------ 5. Indicator 10: visits near death

claims_with_care_in_final_three_days AS (
  SELECT DISTINCT c.patient_id, c.claim_id, c.hospice_key, c.from_date, x.died_on
  FROM hospice_claims c
  JOIN date_of_death x ON x.patient_id = c.patient_id
  JOIN care_days d ON d.claim_id = c.claim_id
  WHERE d.first_day <= x.died_on AND d.last_day >= x.died_on - 2
),
-- One claim stands for the patient at one hospice: the last one.
hospice_care_near_death AS (
  SELECT c.*
  FROM claims_with_care_in_final_three_days c
  WHERE c.died_on BETWEEN CAST(:measurement_period_start AS DATE) AND CAST(:measurement_period_end AS DATE)
    AND NOT EXISTS (
      SELECT 1 FROM claims_with_care_in_final_three_days later
      WHERE later.patient_id = c.patient_id AND later.hospice_key = c.hospice_key
        AND (later.from_date > c.from_date
             OR (later.from_date = c.from_date AND later.claim_id > c.claim_id))
    )
),
-- A day of general inpatient care is taken to include a visit.
hospice_care_near_death_with_a_visit AS (
  SELECT DISTINCT n.claim_id
  FROM hospice_care_near_death n
  JOIN hospice_claims c ON c.patient_id = n.patient_id AND c.hospice_key = n.hospice_key
  JOIN line l ON l.claim_id = c.claim_id
  WHERE ( (l.is_skilled_nursing OR l.is_medical_social_services)
          AND NOT l.is_post_mortem
          AND l.visit_day BETWEEN n.died_on - 2 AND n.died_on )
     OR ( l.is_general_inpatient
          AND l.first_day <= n.died_on AND l.last_day_billed >= n.died_on - 2 )
),

-- ------------------------------------------------------------ 6. The rates

-- One row for each claim in each rate.
rate_claims AS (
  SELECT s.patient_id, 0 AS group_index,
         s.last_day - s.first_day + 1 >= 30 AS in_denominator,
         g.claim_id IS NOT NULL AS in_numerator
  FROM stay_ending_on s
  LEFT JOIN has_eight_days_without_nursing g ON g.claim_id = s.claim_id
  UNION ALL
  SELECT d.patient_id, 1, TRUE, COALESCE(h.days, 0) <= 7
  FROM live_discharges d LEFT JOIN lifetime_hospice_days h ON h.claim_id = d.claim_id
  UNION ALL
  SELECT d.patient_id, 2, TRUE, COALESCE(h.days, 0) >= 180
  FROM live_discharges d LEFT JOIN lifetime_hospice_days h ON h.claim_id = d.claim_id
  UNION ALL
  SELECT d.patient_id, 3, TRUE, COALESCE(b.is_type_1, FALSE)
  FROM live_discharges d LEFT JOIN burdensome_transitions b ON b.claim_id = d.claim_id
  UNION ALL
  SELECT d.patient_id, 4, TRUE, COALESCE(b.is_type_2, FALSE)
  FROM live_discharges d LEFT JOIN burdensome_transitions b ON b.claim_id = d.claim_id
  UNION ALL
  SELECT n.patient_id, 5, TRUE, v.claim_id IS NOT NULL
  FROM hospice_care_near_death n LEFT JOIN hospice_care_near_death_with_a_visit v ON v.claim_id = n.claim_id
)
SELECT patient_id, group_index,
       COUNT(*) AS initial_population,
       COUNT(CASE WHEN in_denominator THEN 1 END) AS denominator,
       COUNT(CASE WHEN in_denominator AND in_numerator THEN 1 END) AS numerator
FROM rate_claims
GROUP BY patient_id, group_index
