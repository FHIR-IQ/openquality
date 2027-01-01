/*
@name: DialysisAdequacyPediatricHemodialysis
@title: Pediatric Hemodialysis Adequacy (Kt/V)
@description: One row for each patient in the initial population, with 1 or 0 for each population.
@version: 0.1.0
@status: draft
*/
-- @param: measurement_period_start dateTime First moment of the reporting month, UTC
-- @param: measurement_period_end dateTime Last moment of the reporting month, UTC
-- @relatedDependency: http://openquality.us/ViewDefinition/dialysis-adequacy-pediatric-hemodialysis-patient as patient
-- @relatedDependency: http://openquality.us/ViewDefinition/dialysis-adequacy-pediatric-hemodialysis-order_coding as order_coding
-- @relatedDependency: http://openquality.us/ViewDefinition/dialysis-adequacy-pediatric-hemodialysis-order_performer as order_performer
-- @relatedDependency: http://openquality.us/ViewDefinition/dialysis-adequacy-pediatric-hemodialysis-order_setting as order_setting
-- @relatedDependency: http://openquality.us/ViewDefinition/dialysis-adequacy-pediatric-hemodialysis-observation_coding as observation_coding

-- FHIR allows a date without a day, or without a month and a day. A death or a start of
-- treatment written that way is read as the latest day it can be, and a birth or the end of a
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
    ('67970008', 'home hemodialysis'),       -- Maintenance hemodialysis at home
    ('1231768001', 'home hemodialysis'),     -- Nocturnal home hemodialysis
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
         COALESCE(timing_end, period_end) AS ends,
         -- Three listed weekdays, 3 times in 1 week and 1 time in 2 days are 3, 3 and 3.5 a week.
         CASE WHEN days_of_week > 0 THEN days_of_week
              WHEN frequency_period_unit = 'wk' THEN frequency / NULLIF(frequency_period, 0)
              WHEN frequency_period_unit = 'd' THEN frequency * 7 / NULLIF(frequency_period, 0)
         END AS sessions_per_week
  FROM order_coding
),
-- One row for each prescription. It counts while it is active, or up to its end date once completed.
dialysis_orders AS (
  SELECT p.patient_id, p.order_id, p.sessions_per_week,
         CAST(CAST(SUBSTRING(p.starts || '-01-01' FROM 1 FOR 10) AS DATE)
              + CASE LENGTH(p.starts) WHEN 4 THEN INTERVAL '1 year' WHEN 7 THEN INTERVAL '1 month' ELSE INTERVAL '1 day' END
              - INTERVAL '1 day' AS DATE) AS start_date,
         CAST(SUBSTRING(p.ends || '-01-01' FROM 1 FOR 10) AS DATE) AS end_date,
         BOOL_OR(t.dialysis_type IN ('hemodialysis', 'home hemodialysis', 'hemodiafiltration')) AS is_hemodialysis,
         BOOL_OR(t.dialysis_type = 'hemodiafiltration') AS is_hemodiafiltration,
         BOOL_OR(t.dialysis_type = 'home hemodialysis') AS is_home_hemodialysis_code
  FROM prescriptions p
  JOIN dialysis_types t ON t.system = p.system AND t.code = p.code
  WHERE p.intent IN ('order', 'original-order', 'filler-order', 'instance-order')
    AND COALESCE(p.do_not_perform, FALSE) = FALSE
    AND p.starts IS NOT NULL
    AND (p.status = 'active' OR (p.status = 'completed' AND p.ends IS NOT NULL))
  GROUP BY p.patient_id, p.order_id, p.starts, p.ends, p.sessions_per_week
),
dialysis_orders_in_month AS (
  SELECT o.*
  FROM dialysis_orders o
  JOIN reporting_month m ON o.start_date <= m.last_day
                        AND (o.end_date IS NULL OR o.end_date >= m.first_day)
),
-- Hemodiafiltration is a form of hemodialysis here, so that its exclusion has patients to act on.
-- Dialysis at the patient's residence or in a nursing facility is home hemodialysis.
in_center_hemodialysis_orders_in_month AS (
  SELECT o.*
  FROM dialysis_orders_in_month o
  WHERE o.is_hemodialysis
    AND NOT o.is_home_hemodialysis_code
    AND NOT EXISTS (
      SELECT 1 FROM order_setting s
      WHERE s.order_id = o.order_id
        AND s.system = 'http://terminology.hl7.org/CodeSystem/v3-RoleCode'
        AND s.code IN ('PTRES', 'SNF', 'NCCF')
    )
),

-- ---- Initial population ----

-- Under 18 on the first day of the month, with a prescription for in-center hemodialysis in it.
initial_population AS (
  SELECT p.patient_id, m.first_day, m.last_day,
         CAST(CAST(SUBSTRING(p.deceased_date || '-01-01' FROM 1 FOR 10) AS DATE)
              + CASE LENGTH(p.deceased_date) WHEN 4 THEN INTERVAL '1 year' WHEN 7 THEN INTERVAL '1 month' ELSE INTERVAL '1 day' END
              - INTERVAL '1 day' AS DATE) AS date_of_death
  FROM patient p
  CROSS JOIN reporting_month m
  WHERE CAST(SUBSTRING(p.birth_date || '-01-01' FROM 1 FOR 10) AS DATE) + INTERVAL '18 years' > m.first_day
    AND EXISTS (SELECT 1 FROM in_center_hemodialysis_orders_in_month o WHERE o.patient_id = p.patient_id)
),

-- ---- Exclusions ----

-- More than two and fewer than four, on every prescription in the month. An unknown
-- number of sessions is excluded too.
not_on_three_sessions_a_week AS (
  SELECT patient_id
  FROM in_center_hemodialysis_orders_in_month
  WHERE sessions_per_week IS NULL OR sessions_per_week <= 2 OR sessions_per_week >= 4
),
-- A day without an in-center hemodialysis prescription, or any other kind of dialysis in the month.
not_on_in_center_hemodialysis_for_the_entire_month AS (
  SELECT i.patient_id
  FROM initial_population i
  CROSS JOIN days_of_the_month d
  WHERE NOT EXISTS (
    SELECT 1 FROM in_center_hemodialysis_orders_in_month o
    WHERE o.patient_id = i.patient_id
      AND o.start_date <= d.calendar_day
      AND (o.end_date IS NULL OR o.end_date >= d.calendar_day)
  )
  UNION
  SELECT patient_id FROM dialysis_orders_in_month
  WHERE order_id NOT IN (SELECT order_id FROM in_center_hemodialysis_orders_in_month)
),
on_hemodiafiltration_during_the_month AS (
  SELECT patient_id FROM dialysis_orders_in_month WHERE is_hemodiafiltration
),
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
-- Facilities named on every dialysis prescription in the month.
facilities_on_every_order AS (
  SELECT f.patient_id, f.facility
  FROM (
    SELECT o.patient_id, p.facility, COUNT(DISTINCT o.order_id) AS order_count
    FROM dialysis_orders_in_month o
    JOIN order_performer p ON p.order_id = o.order_id
    WHERE p.facility IS NOT NULL
    GROUP BY o.patient_id, p.facility
  ) f
  JOIN (
    SELECT patient_id, COUNT(DISTINCT order_id) AS order_count FROM dialysis_orders_in_month GROUP BY patient_id
  ) every_order ON every_order.patient_id = f.patient_id AND every_order.order_count = f.order_count
),
-- The CQL also asks here that no day is uncovered. A month with an uncovered day is
-- already in not_on_in_center_hemodialysis_for_the_entire_month.
not_assigned_to_one_facility_for_the_entire_month AS (
  SELECT i.patient_id
  FROM initial_population i
  WHERE i.date_of_death <= i.last_day
     OR NOT EXISTS (SELECT 1 FROM facilities_on_every_order f WHERE f.patient_id = i.patient_id)
),
denominator_exclusions AS (
  SELECT patient_id FROM not_on_three_sessions_a_week
  UNION
  SELECT patient_id FROM not_on_in_center_hemodialysis_for_the_entire_month
  UNION
  SELECT patient_id FROM on_hemodiafiltration_during_the_month
  UNION
  SELECT patient_id FROM on_esrd_treatment_fewer_than_91_days
  UNION
  SELECT patient_id FROM not_assigned_to_one_facility_for_the_entire_month
),

-- ---- Kt/V ----

-- A result recorded over a period counts at the end of that period. A date without a day
-- cannot place a result and is not used.
kt_v_results AS (
  SELECT patient_id, observation_id, amount, taken,
         CASE WHEN LENGTH(taken) >= 10 THEN CAST(SUBSTRING(taken FROM 1 FOR 10) AS DATE) END AS day_taken
  FROM (
    SELECT o.*, COALESCE(effective_date_time, effective_instant, effective_end, effective_start) AS taken,
           COALESCE(amount_unit_code, amount_unit, '1') AS unit
    FROM observation_coding o
  ) results
  WHERE status IN ('final', 'amended', 'corrected')
    AND system = 'http://loinc.org'
    AND code IN ('70965-9',  -- Hemodialysis Kt/V by Daugirdas II
                 '70966-7')  -- Hemodialysis Kt/V by urea kinetic modeling
    -- Kt/V is a plain ratio: the unit 1, or a UCUM annotation such as {ratio}.
    AND amount_comparator IS NULL
    AND COALESCE(amount_unit_system, 'http://unitsofmeasure.org') = 'http://unitsofmeasure.org'
    AND (unit = '1' OR unit LIKE '{%}')
),
-- An out-of-range value is treated as missing, so the last value in range decides. The month is
-- taken from the date as recorded; the order allows for time zones, and a result with a date
-- and no time counts as the start of that day.
kt_v_in_range AS (
  SELECT r.patient_id, r.amount,
         ROW_NUMBER() OVER (PARTITION BY r.patient_id
                            ORDER BY CAST(r.taken AS TIMESTAMPTZ) DESC, r.observation_id DESC) AS latest_first
  FROM kt_v_results r
  JOIN reporting_month m ON r.day_taken BETWEEN m.first_day AND m.last_day
  WHERE r.amount <= 5.0
),
numerator AS (
  SELECT patient_id FROM kt_v_in_range WHERE latest_first = 1 AND amount >= 1.2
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
