/*
@name: DialysisHypercalcemia
@title: Hypercalcemia (Calcium Reporting for Dialysis Patients)
@description: One row for each patient in the initial population, with 1 or 0 for each population.
@version: 0.1.0
@status: draft
*/
-- @param: measurement_period_start dateTime First moment of the reporting month, UTC
-- @param: measurement_period_end dateTime Last moment of the reporting month, UTC
-- @relatedDependency: http://openquality.us/ViewDefinition/dialysis-hypercalcemia-patient as patient
-- @relatedDependency: http://openquality.us/ViewDefinition/dialysis-hypercalcemia-order_coding as order_coding
-- @relatedDependency: http://openquality.us/ViewDefinition/dialysis-hypercalcemia-order_performer as order_performer
-- @relatedDependency: http://openquality.us/ViewDefinition/dialysis-hypercalcemia-observation_coding as observation_coding

-- FHIR allows a date without a day, or without a month and a day. A birth, a death or a start of
-- treatment written that way is read as the latest day it can be, and the end of a
-- prescription as the earliest. The SQL adds the missing parts to the text to do this.

-- ---- The reporting month ----

-- The measure counts patient-months. Any period other than one calendar month leaves this
-- table empty, and then nobody is counted.
WITH reporting_month AS (
  SELECT first_day, last_day
  FROM (
    SELECT CAST(:measurement_period_start AS DATE) AS first_day,
           CAST(:measurement_period_end AS DATE) AS last_day
  ) measurement_period
  WHERE EXTRACT(DAY FROM first_day) = 1
    AND last_day = CAST(first_day + INTERVAL '1 month' - INTERVAL '1 day' AS DATE)
),
days_of_the_month AS (
  SELECT m.first_day + CAST(s.n AS INTEGER) AS calendar_day
  FROM reporting_month m
  CROSS JOIN generate_series(0, 30) AS s(n)
  WHERE m.first_day + CAST(s.n AS INTEGER) <= m.last_day
),

-- ---- Dialysis prescriptions ----

dialysis_types AS (
  SELECT 'http://snomed.info/sct' AS system, code, dialysis_type
  FROM (VALUES
    ('302497006', 'hemodialysis'),           -- Hemodialysis
    ('233575001', 'hemodialysis'),           -- Intermittent hemodialysis
    ('708931003', 'hemodialysis'),           -- Maintenance hemodialysis
    ('34897002', 'hemodialysis'),            -- Maintenance hemodialysis in hospital
    ('67970008', 'hemodialysis'),            -- Maintenance hemodialysis at home
    ('1231768001', 'hemodialysis'),          -- Nocturnal home hemodialysis
    ('233586004', 'hemodiafiltration'),      -- Hemodiafiltration
    ('233587008', 'hemodiafiltration'),      -- Intermittent hemodiafiltration
    ('708930002', 'hemodiafiltration'),      -- Maintenance hemodiafiltration
    ('71192002', 'peritoneal dialysis'),     -- Peritoneal dialysis
    ('225230008', 'peritoneal dialysis'),    -- Chronic peritoneal dialysis
    ('238318009', 'peritoneal dialysis'),    -- Continuous ambulatory peritoneal dialysis
    ('238319001', 'peritoneal dialysis'),    -- Continuous cycling peritoneal dialysis
    ('428648006', 'peritoneal dialysis')     -- Automated peritoneal dialysis
  ) AS t(code, dialysis_type)
),
prescriptions AS (
  SELECT patient_id, order_id, status, intent, do_not_perform, system, code,
         COALESCE(timing_start, period_start) AS starts,
         COALESCE(timing_end, period_end) AS ends
  FROM order_coding
),
-- One row for each prescription. It counts while it is active, or up to its end date once completed.
dialysis_orders AS (
  SELECT p.patient_id, p.order_id,
         CAST(CAST(SUBSTRING(p.starts || '-01-01' FROM 1 FOR 10) AS DATE)
              + CASE LENGTH(p.starts) WHEN 4 THEN INTERVAL '1 year' WHEN 7 THEN INTERVAL '1 month' ELSE INTERVAL '1 day' END
              - INTERVAL '1 day' AS DATE) AS start_date,
         CAST(SUBSTRING(p.ends || '-01-01' FROM 1 FOR 10) AS DATE) AS end_date
  FROM prescriptions p
  JOIN dialysis_types t ON t.system = p.system AND t.code = p.code
  WHERE p.intent IN ('order', 'original-order', 'filler-order', 'instance-order')
    AND COALESCE(p.do_not_perform, FALSE) = FALSE
    AND p.starts IS NOT NULL
    AND (p.status = 'active' OR (p.status = 'completed' AND p.ends IS NOT NULL))
  GROUP BY p.patient_id, p.order_id, p.starts, p.ends
),
dialysis_orders_in_month AS (
  SELECT o.*
  FROM dialysis_orders o
  JOIN reporting_month m ON o.start_date <= m.last_day
                        AND (o.end_date IS NULL OR o.end_date >= m.first_day)
),

-- ---- Initial population ----

-- Aged 18 or over on the first day of the month, with a prescription for dialysis in it.
initial_population AS (
  SELECT p.patient_id, m.first_day, m.last_day,
         CAST(CAST(SUBSTRING(p.deceased_date || '-01-01' FROM 1 FOR 10) AS DATE)
              + CASE LENGTH(p.deceased_date) WHEN 4 THEN INTERVAL '1 year' WHEN 7 THEN INTERVAL '1 month' ELSE INTERVAL '1 day' END
              - INTERVAL '1 day' AS DATE) AS date_of_death
  FROM patient p
  CROSS JOIN reporting_month m
  WHERE CAST(CAST(SUBSTRING(p.birth_date || '-01-01' FROM 1 FOR 10) AS DATE)
             + CASE LENGTH(p.birth_date) WHEN 4 THEN INTERVAL '1 year' WHEN 7 THEN INTERVAL '1 month' ELSE INTERVAL '1 day' END
             - INTERVAL '1 day' AS DATE)
        + INTERVAL '18 years' <= m.first_day
    AND EXISTS (SELECT 1 FROM dialysis_orders_in_month o WHERE o.patient_id = p.patient_id)
),

-- ---- Exclusions ----

recorded_dates_chronic_dialysis_began AS (
  SELECT patient_id,
         CAST(CAST(SUBSTRING(value_date || '-01-01' FROM 1 FOR 10) AS DATE)
              + CASE LENGTH(value_date) WHEN 4 THEN INTERVAL '1 year' WHEN 7 THEN INTERVAL '1 month' ELSE INTERVAL '1 day' END
              - INTERVAL '1 day' AS DATE) AS began
  FROM observation_coding
  WHERE status IN ('final', 'amended', 'corrected')
    AND system = 'http://loinc.org' AND code = '68358-1'
    AND value_date IS NOT NULL
),
-- The earliest of the recorded date and the first dialysis prescription at any facility.
first_date_of_esrd_treatment AS (
  SELECT patient_id, MIN(began) AS first_date
  FROM (
    SELECT patient_id, began FROM recorded_dates_chronic_dialysis_began
    UNION ALL
    SELECT patient_id, start_date FROM dialysis_orders
  ) starts
  GROUP BY patient_id
),
on_esrd_treatment_fewer_than_91_days AS (
  SELECT i.patient_id
  FROM initial_population i
  JOIN first_date_of_esrd_treatment t ON t.patient_id = i.patient_id
  WHERE i.first_day - t.first_date < 91
),
facilities_in_month AS (
  SELECT DISTINCT o.patient_id, p.facility
  FROM dialysis_orders_in_month o
  JOIN order_performer p ON p.order_id = o.order_id
  WHERE p.facility IS NOT NULL
),
-- Facilities whose own prescriptions leave no day of the month uncovered.
facilities_for_the_entire_month AS (
  SELECT f.patient_id, f.facility
  FROM facilities_in_month f
  WHERE NOT EXISTS (
    SELECT 1 FROM days_of_the_month d
    WHERE NOT EXISTS (
      SELECT 1
      FROM dialysis_orders_in_month o
      JOIN order_performer p ON p.order_id = o.order_id
      WHERE o.patient_id = f.patient_id
        AND p.facility = f.facility
        AND o.start_date <= d.calendar_day
        AND (o.end_date IS NULL OR o.end_date >= d.calendar_day)
    )
  )
),
-- Death on the last day of the month does not exclude.
not_assigned_to_the_same_facility_for_the_entire_month AS (
  SELECT i.patient_id
  FROM initial_population i
  WHERE i.date_of_death < i.last_day
     OR NOT EXISTS (SELECT 1 FROM facilities_for_the_entire_month f WHERE f.patient_id = i.patient_id)
),
denominator_exclusions AS (
  SELECT patient_id FROM on_esrd_treatment_fewer_than_91_days
  UNION
  SELECT patient_id FROM not_assigned_to_the_same_facility_for_the_entire_month
),

-- ---- Calcium ----

-- Any number counts, high or low: the measure asks whether a value was reported.
-- A result recorded over a period counts on the last day of that period.
calcium_results_in_month AS (
  SELECT c.patient_id
  FROM (
    SELECT patient_id, COALESCE(effective_date_time, effective_instant, effective_end, effective_start) AS measured
    FROM observation_coding
    WHERE status IN ('final', 'amended', 'corrected')
      AND system = 'http://loinc.org'
      AND code IN ('17861-6',  -- Calcium, mass per volume
                   '2000-8')   -- Calcium, moles per volume
      AND amount IS NOT NULL
      AND amount_comparator IS NULL
      AND COALESCE(amount_unit_system, 'http://unitsofmeasure.org') = 'http://unitsofmeasure.org'
  ) c
  JOIN reporting_month m
    ON CASE WHEN LENGTH(c.measured) >= 10 THEN CAST(SUBSTRING(c.measured FROM 1 FOR 10) AS DATE) END
       BETWEEN m.first_day AND m.last_day
),
numerator AS (
  SELECT DISTINCT patient_id FROM calcium_results_in_month
)
SELECT i.patient_id,
       1 AS initial_population,
       1 AS denominator,
       CASE WHEN e.patient_id IS NOT NULL THEN 1 ELSE 0 END AS denominator_exclusion,
       -- A patient who is excluded from the denominator is not counted in the numerator.
       CASE WHEN e.patient_id IS NULL AND n.patient_id IS NOT NULL THEN 1 ELSE 0 END AS numerator
FROM initial_population i
LEFT JOIN denominator_exclusions e ON e.patient_id = i.patient_id
LEFT JOIN numerator n ON n.patient_id = i.patient_id
