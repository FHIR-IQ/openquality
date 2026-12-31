/*
@name: HospiceVisitsLastDaysOfLife
@title: Hospice Visits in the Last Days of Life
@description: One row for each patient in the initial population, with 1 or 0 for each population.
@version: 0.1.0
@status: draft
*/
-- @param: measurement_period_start dateTime First moment of the measurement period, UTC
-- @param: measurement_period_end dateTime Last moment of the measurement period, UTC
-- @relatedDependency: http://openquality.us/ViewDefinition/hospice-visits-last-days-of-life-claim as claim
-- @relatedDependency: http://openquality.us/ViewDefinition/hospice-visits-last-days-of-life-claim_info as claim_info
-- @relatedDependency: http://openquality.us/ViewDefinition/hospice-visits-last-days-of-life-claim_line as claim_line
-- @relatedDependency: http://openquality.us/ViewDefinition/hospice-visits-last-days-of-life-claim_line_code as claim_line_code

-- ---- Claim lines ----

-- What the codes on a line say it is. HCPCS is written with http or, in CARIN Blue Button, with https.
WITH line_kind AS (
  SELECT claim_id, line_number,
         BOOL_OR(field = 'revenue' AND system = 'https://www.nubc.org/CodeSystem/RevenueCodes'
                 AND code IN ('0651', '0652', '0655', '0656')) AS is_level_of_care,
         BOOL_OR(field = 'revenue' AND system = 'https://www.nubc.org/CodeSystem/RevenueCodes'
                 AND code = '0652') AS is_continuous_home_care,
         -- Inpatient respite care and general inpatient care.
         BOOL_OR(field = 'revenue' AND system = 'https://www.nubc.org/CodeSystem/RevenueCodes'
                 AND code IN ('0655', '0656')) AS is_inpatient_level_of_care,
         -- The specification writes 055x and 056x: any fourth digit in the category.
         BOOL_OR(field = 'revenue' AND system = 'https://www.nubc.org/CodeSystem/RevenueCodes'
                 AND code LIKE '055%') AS has_nursing_revenue,
         BOOL_OR(field = 'revenue' AND system = 'https://www.nubc.org/CodeSystem/RevenueCodes'
                 AND code LIKE '056%') AS has_social_work_revenue,
         BOOL_OR(field = 'revenue' AND system = 'https://www.nubc.org/CodeSystem/RevenueCodes'
                 AND code = '0569') AS is_social_worker_phone_call,
         BOOL_OR(field = 'service' AND code = 'G0299'
                 AND system IN ('http://www.cms.gov/Medicare/Coding/HCPCSReleaseCodeSets',
                                'https://www.cms.gov/Medicare/Coding/HCPCSReleaseCodeSets')) AS has_rn_visit_code,
         BOOL_OR(field = 'service' AND code = 'G0155'
                 AND system IN ('http://www.cms.gov/Medicare/Coding/HCPCSReleaseCodeSets',
                                'https://www.cms.gov/Medicare/Coding/HCPCSReleaseCodeSets')) AS has_social_worker_visit_code,
         BOOL_OR(field = 'modifier' AND code = 'PM'
                 AND system IN ('http://www.cms.gov/Medicare/Coding/HCPCSReleaseCodeSets',
                                'https://www.cms.gov/Medicare/Coding/HCPCSReleaseCodeSets')) AS is_post_mortem
  FROM claim_line_code
  GROUP BY claim_id, line_number
),
-- Dates are kept as recorded. A visit that crosses midnight is dated on the day it ended.
line AS (
  SELECT k.*, l.units,
         CAST(SUBSTRING(COALESCE(l.serviced_date, l.serviced_start) FROM 1 FOR 10) AS DATE) AS first_day,
         CAST(SUBSTRING(COALESCE(l.serviced_date, l.serviced_end, l.serviced_start) FROM 1 FOR 10) AS DATE) AS last_day
  FROM claim_line l
  JOIN line_kind k ON k.claim_id = l.claim_id AND k.line_number = l.line_number
),

-- ---- The stay that ended in death ----

hospice_claims AS (
  SELECT DISTINCT c.patient_id, c.claim_id,
         COALESCE(c.provider_reference, c.provider_identifier) AS hospice_key,
         CAST(SUBSTRING(c.admission_start FROM 1 FOR 10) AS DATE) AS admission_start,
         CAST(SUBSTRING(c.billable_start FROM 1 FOR 10) AS DATE) AS from_date,
         CAST(SUBSTRING(COALESCE(c.billable_end, c.admission_end,
                                 -- An admission period with a start and no end is still open.
                                 CASE WHEN c.admission_start IS NOT NULL THEN '9999-12-31' END)
              FROM 1 FOR 10) AS DATE) AS through_date
  FROM claim c
  WHERE c.status = 'active'
    AND c.claim_use = 'claim'
    AND c.type_system = 'http://terminology.hl7.org/CodeSystem/claim-type' AND c.type_code = 'institutional'
    AND EXISTS (SELECT 1 FROM line l WHERE l.claim_id = c.claim_id AND l.is_level_of_care)
),
-- The latest claim in the period that shows a death, and the lower claim id when
-- two end on the same day.
ranked_death_claim AS (
  SELECT h.*, ROW_NUMBER() OVER (PARTITION BY h.patient_id ORDER BY h.through_date DESC, h.claim_id) AS latest
  FROM hospice_claims h
  WHERE h.through_date BETWEEN CAST(:measurement_period_start AS DATE) AND CAST(:measurement_period_end AS DATE)
    AND EXISTS (
      SELECT 1 FROM claim_info i
      WHERE i.claim_id = h.claim_id
        AND i.category_system = 'http://hl7.org/fhir/us/carin-bb/CodeSystem/C4BBSupportingInfoType'
        AND i.category_code = 'discharge-status'
        AND i.system = 'https://www.nubc.org/CodeSystem/PatDischargeStatus'
        AND i.code IN ('40', '41', '42')
    )
),
-- The last claim of a hospice stay runs through the date of death.
death_claim AS (
  SELECT patient_id, claim_id, hospice_key, admission_start,
         through_date AS date_of_death,
         through_date - 2 AS final_three_days_start
  FROM ranked_death_claim
  WHERE latest = 1
),
-- Claims are monthly, so the final three days can fall on two claims.
claims_from_the_same_hospice AS (
  SELECT h.patient_id, h.claim_id, h.from_date, h.through_date, d.date_of_death, d.final_three_days_start
  FROM death_claim d
  JOIN hospice_claims h ON h.patient_id = d.patient_id
                       AND (h.claim_id = d.claim_id OR h.hospice_key = d.hospice_key)
),
-- The stay starts with the latest claim that has no claim by the same hospice covering the day before.
first_day_billed_in_the_stay AS (
  SELECT c.patient_id, MAX(c.from_date) AS first_day_billed
  FROM claims_from_the_same_hospice c
  WHERE c.from_date <= c.date_of_death
    AND NOT EXISTS (
      SELECT 1 FROM claims_from_the_same_hospice earlier
      WHERE earlier.patient_id = c.patient_id
        AND earlier.from_date < c.from_date
        AND earlier.through_date >= c.from_date - 1
    )
  GROUP BY c.patient_id
),

-- ---- Exclusions ----

-- The day of admission counts: admission two days before death is three calendar days.
enrolled_fewer_than_three_calendar_days AS (
  SELECT d.patient_id
  FROM death_claim d
  LEFT JOIN first_day_billed_in_the_stay f ON f.patient_id = d.patient_id
  WHERE COALESCE(d.admission_start, f.first_day_billed) > d.final_three_days_start
),
higher_level_of_care_in_final_three_days AS (
  SELECT c.patient_id
  FROM claims_from_the_same_hospice c
  JOIN line l ON l.claim_id = c.claim_id
  WHERE l.first_day <= c.date_of_death
    AND ( ((l.is_continuous_home_care OR l.is_inpatient_level_of_care) AND l.last_day >= c.final_three_days_start)
          -- An inpatient line is dated on its first day and its units are days.
          OR (l.is_inpatient_level_of_care AND c.final_three_days_start - l.first_day < l.units) )
),
denominator_exclusions AS (
  SELECT patient_id FROM enrolled_fewer_than_three_calendar_days
  UNION
  SELECT patient_id FROM higher_level_of_care_in_final_three_days
),

-- ---- Visits ----

final_days_with_a_qualifying_visit AS (
  SELECT DISTINCT c.patient_id, l.last_day AS visit_day
  FROM claims_from_the_same_hospice c
  JOIN line l ON l.claim_id = c.claim_id
  WHERE ( (l.has_nursing_revenue AND l.has_rn_visit_code)
          OR (l.has_social_work_revenue AND NOT l.is_social_worker_phone_call AND l.has_social_worker_visit_code) )
    AND NOT l.is_post_mortem
    AND l.last_day BETWEEN c.final_three_days_start AND c.date_of_death
),
visited_on_two_days AS (
  SELECT patient_id
  FROM final_days_with_a_qualifying_visit
  GROUP BY patient_id
  HAVING COUNT(*) >= 2
)
SELECT d.patient_id,
       1 AS initial_population,
       1 AS denominator,
       CASE WHEN e.patient_id IS NOT NULL THEN 1 ELSE 0 END AS denominator_exclusion,
       -- A patient who is excluded from the denominator is not counted in the numerator.
       CASE WHEN e.patient_id IS NULL AND v.patient_id IS NOT NULL THEN 1 ELSE 0 END AS numerator
FROM death_claim d
LEFT JOIN denominator_exclusions e ON e.patient_id = d.patient_id
LEFT JOIN visited_on_two_days v ON v.patient_id = d.patient_id
