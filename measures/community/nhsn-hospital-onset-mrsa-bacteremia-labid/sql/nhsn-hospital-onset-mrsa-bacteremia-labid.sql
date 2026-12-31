/*
@name: HospitalOnsetMRSABacteremiaLabID
@title: Hospital-Onset MRSA Bacteremia LabID Events (Observed Events Only)
@description: One row for each patient with an observed event, with the number of events. This is the numerator of the infection ratio, not the ratio.
@version: 0.1.0
@status: draft
*/
-- @param: measurement_period_start dateTime First moment of the measurement period, UTC
-- @param: measurement_period_end dateTime Last moment of the measurement period, UTC
-- @relatedDependency: http://openquality.us/ViewDefinition/nhsn-hospital-onset-mrsa-bacteremia-labid-encounter as encounter
-- @relatedDependency: http://openquality.us/ViewDefinition/nhsn-hospital-onset-mrsa-bacteremia-labid-encounter_location as encounter_location
-- @relatedDependency: http://openquality.us/ViewDefinition/nhsn-hospital-onset-mrsa-bacteremia-labid-lab_result as lab_result
-- @relatedDependency: http://openquality.us/ViewDefinition/nhsn-hospital-onset-mrsa-bacteremia-labid-lab_result_code as lab_result_code
-- @relatedDependency: http://openquality.us/ViewDefinition/nhsn-hospital-onset-mrsa-bacteremia-labid-lab_result_link as lab_result_link
-- @relatedDependency: http://openquality.us/ViewDefinition/nhsn-hospital-onset-mrsa-bacteremia-labid-location_type as location_type
-- @relatedDependency: http://openquality.us/ViewDefinition/nhsn-hospital-onset-mrsa-bacteremia-labid-specimen as specimen
-- @relatedDependency: http://openquality.us/ViewDefinition/nhsn-hospital-onset-mrsa-bacteremia-labid-specimen_type as specimen_type

-- Two readings of a time are used. The calendar date is the one written in the record, in the
-- hospital's own offset. The order of two times is the order in which they happened. A time
-- recorded as a date only is given an hour, so that any two times can be ordered.

-- ------------------------------------------------------- 1. MRSA in blood

-- What the codes of a result say about it. The CQL names each code.
WITH result_kind AS (
  SELECT result_id,
         -- The organism that grew
         BOOL_OR(field = 'value' AND system = 'http://snomed.info/sct' AND code = '115329001') AS is_mrsa,
         BOOL_OR(field = 'value' AND system = 'http://snomed.info/sct' AND code = '3092008') AS is_staphylococcus_aureus,
         -- What was tested
         BOOL_OR(field = 'test' AND system = 'http://loinc.org'
                 AND code IN ('13317-3', '35492-8', '114607-5')) AS is_test_for_mrsa,
         BOOL_OR(field = 'test' AND system = 'http://loinc.org'
                 AND code IN ('600-7', '17928-3', '17934-1')) AS is_blood_culture,
         BOOL_OR(field = 'test' AND system = 'http://loinc.org'
                 AND code IN (
                   '18961-3', '383-0', '384-8', '7039-1',               -- oxacillin
                   '18888-8', '106433-6', '116-4', '117-2', '6991-4',   -- cefoxitin
                   '18945-6', '323-6', '324-4', '7030-0'                -- methicillin
                 )) AS is_susceptibility_test,
         -- The finding, in the value or in the interpretation
         BOOL_OR(field IN ('value', 'interpretation')
                 AND ((system = 'http://snomed.info/sct' AND code IN ('10828004', '260373001'))
                      OR (system = 'http://loinc.org' AND code IN ('LA6576-8', 'LA11882-0'))
                      OR (system = 'http://terminology.hl7.org/CodeSystem/v3-ObservationInterpretation'
                          AND code IN ('POS', 'DET')))) AS is_positive,
         BOOL_OR(field IN ('value', 'interpretation')
                 AND ((system = 'http://snomed.info/sct' AND code = '30714006')
                      OR (system = 'http://loinc.org' AND code = 'LA6676-6')
                      OR (system = 'http://terminology.hl7.org/CodeSystem/v3-ObservationInterpretation'
                          AND code = 'R'))) AS is_resistant
  FROM lab_result_code
  GROUP BY result_id
),
final_lab_results AS (
  SELECT r.patient_id, r.result_id, r.specimen_id, r.effective_date_time, r.effective_start,
         k.is_mrsa, k.is_staphylococcus_aureus, k.is_test_for_mrsa, k.is_blood_culture,
         k.is_susceptibility_test, k.is_positive, k.is_resistant
  FROM lab_result r
  JOIN result_kind k ON k.result_id = r.result_id
  WHERE r.status IN ('final', 'amended', 'corrected')
),
-- The susceptibility result must be tied to the organism, because one culture can grow two. The
-- organism points to the test as a member, or the test points to the organism it derives from.
tied_results AS (
  SELECT result_id AS organism_id, linked_result_id AS susceptibility_id FROM lab_result_link WHERE link = 'hasMember'
  UNION
  SELECT linked_result_id AS organism_id, result_id AS susceptibility_id FROM lab_result_link WHERE link = 'derivedFrom'
),
has_methicillin_resistance AS (
  SELECT DISTINCT s.patient_id, t.organism_id
  FROM final_lab_results s
  JOIN tied_results t ON t.susceptibility_id = s.result_id
  WHERE s.is_susceptibility_test AND s.is_resistant
),
-- MRSA is named as the organism, or found by a test for MRSA, or is Staphylococcus aureus that
-- tested resistant to oxacillin, cefoxitin or methicillin.
positive_mrsa_results AS (
  SELECT r.*
  FROM final_lab_results r
  LEFT JOIN has_methicillin_resistance h ON h.patient_id = r.patient_id AND h.organism_id = r.result_id
  WHERE r.is_mrsa
     OR (r.is_test_for_mrsa AND r.is_positive)
     OR (r.is_staphylococcus_aureus AND h.organism_id IS NOT NULL)
),
blood_specimens AS (
  SELECT DISTINCT specimen_id
  FROM specimen_type
  WHERE system = 'http://snomed.info/sct'
    AND code IN ('119297000', '446131002', '122561005', '122555007', '122551003', '122552005', '119298005',
                 '122554006', '122562003', '258580003', '878861003', '866033003', '866032008')
),
positive_mrsa_blood_results AS (
  SELECT patient_id, result_id,
         CAST(SUBSTRING(collected FROM 1 FOR 10) AS DATE) AS collected_date,
         LENGTH(collected) > 10 AS has_collected_time,
         CAST(CASE WHEN LENGTH(collected) > 10 THEN collected ELSE collected || 'T23:59:00Z' END AS TIMESTAMPTZ) AS moment
  FROM (
    SELECT r.patient_id, r.result_id,
           -- The specimen's own collection time, or else the clinically relevant time of the result.
           COALESCE(s.collected_date_time, s.collected_start, r.effective_date_time, r.effective_start) AS collected
    FROM positive_mrsa_results r
    LEFT JOIN specimen s ON s.specimen_id = r.specimen_id
    LEFT JOIN blood_specimens b ON b.specimen_id = r.specimen_id
    WHERE r.is_blood_culture OR b.specimen_id IS NOT NULL
  ) from_blood
  WHERE LENGTH(collected) >= 10
),

-- ------------------------------------------- 2. Units the patient was in

-- NHSN location types, CDC Healthcare Service Location codes. The CQL names each code.
unit_kind AS (
  SELECT location_id,
         BOOL_OR(code IN (
           -- Critical care units
           '1026-4', '1028-0', '1027-2', '1029-8', '1035-5', '1031-4', '1223-7', '1224-5', '1225-2', '1034-8',
           '1033-0', '1032-2', '1030-6', '1025-6', '1233-6', '1042-1', '1043-9', '1044-7', '1045-4', '1046-2',
           '1047-0', '1048-8', '1049-6', '1272-4',
           -- Neonatal units
           '1038-9', '1039-7', '1040-5', '1269-0', '1041-3',
           -- Wards
           '1051-2', '1052-0', '1270-8', '1053-8', '1054-6', '1055-3', '1056-1', '1057-9', '1171-8', '1172-6',
           '1058-7', '1059-5', '1060-3', '1061-1', '1062-9', '1063-7', '1064-5', '1065-2', '1066-0', '1067-8',
           '1068-6', '1069-4', '1070-2', '1071-0', '1072-8', '1073-6', '1226-0', '1228-6', '1229-4', '1230-2',
           '1231-0', '1232-8', '1208-8', '1205-4', '1075-1', '1076-9', '1077-7', '1078-5', '1079-3', '1080-1',
           '1081-9', '1082-7', '1083-5', '1084-3', '1085-0', '1086-8', '1234-4', '1235-1', '1271-6',
           -- Specialty, step-down and mixed acuity units
           '1198-1', '1091-8', '1093-4', '1092-6', '1099-1', '1100-7', '1227-8', '1210-4', '1211-2', '1212-0',
           '1236-9',
           -- Chronic care units in a hospital
           '1165-0', '1103-1', '1104-9', '1105-6', '1102-3', '1164-3'
         )) AS has_beds,
         -- Inpatient areas without beds start a hospital stay, but an event is never placed in them.
         BOOL_OR(code IN (
           '1096-7', '1095-9', '1203-9', '1005-8', '1097-5'
         )) AS is_inpatient_area_without_beds,
         -- Places a patient goes to for a test or treatment while still assigned to a unit.
         BOOL_OR(code IN (
           '1007-4', '1008-2', '1009-0', '1017-3', '1018-1', '1019-9', '1175-9', '1178-3', '1207-0', '1209-6',
           '1242-7', '1248-4'
         )) AS is_test_or_treatment_area,
         BOOL_OR(code IN (
           '1108-0', '1109-8', '1162-7'
         )) AS is_emergency_or_observation,
         -- Rehabilitation and psychiatric units certified by CMS under their own number (CCN)
         BOOL_OR(code IN (
           '1264-1', '1265-8'
         )) AS is_separately_certified
  FROM location_type
  WHERE system = 'https://www.cdc.gov/nhsn/cdaportal/terminology/codesystem/hsloc.html'
  GROUP BY location_id
),
-- A finished visit with no end is left out. Any other visit with no end is still going on.
hospital_visits AS (
  SELECT patient_id, encounter_id, period_start, period_end,
         CAST(SUBSTRING(period_start FROM 1 FOR 10) AS DATE) AS first_day,
         CAST(SUBSTRING(COALESCE(period_end, '9999-12-30') FROM 1 FOR 10) AS DATE) AS last_day
  FROM encounter
  WHERE status IN ('arrived', 'triaged', 'in-progress', 'onleave', 'finished')
    AND period_start IS NOT NULL
    AND (period_end IS NOT NULL OR status <> 'finished')
),
visit_units AS (
  SELECT v.*, l.location_id, l.location_position, l.location_start, l.location_end,
         COUNT(*) OVER (PARTITION BY v.encounter_id) AS units_in_visit,
         COUNT(l.location_start) OVER (PARTITION BY v.encounter_id) AS units_with_start
  FROM hospital_visits v
  JOIN encounter_location l ON l.encounter_id = v.encounter_id
  WHERE l.location_status IS NULL OR l.location_status IN ('active', 'completed')
),
-- A visit's only unit may take its start from the visit. When one of several units has no start,
-- their order is not known, so no event can be placed in any of them. A unit with no Location
-- record, or with a type not listed above, is kept: the patient was somewhere, but no event can
-- be placed there.
unit_stays AS (
  SELECT u.patient_id, u.encounter_id, u.location_position, u.location_id AS unit,
         u.first_day AS visit_first_day, u.last_day AS visit_last_day,
         CASE WHEN LENGTH(u.period_end) > 10 THEN CAST(u.period_end AS TIMESTAMPTZ) END AS visit_ends_at,
         CAST(SUBSTRING(u.begins FROM 1 FOR 10) AS DATE) AS begins_date,
         CAST(CASE WHEN LENGTH(u.begins) > 10 THEN u.begins ELSE u.begins || 'T00:00:00Z' END AS TIMESTAMPTZ) AS begins_at,
         CAST(CASE WHEN LENGTH(u.location_end) > 10 THEN u.location_end ELSE u.location_end || 'T23:59:00Z' END AS TIMESTAMPTZ) AS ends_at,
         (u.units_in_visit = 1 OR u.units_with_start = u.units_in_visit)
           AND COALESCE(k.has_beds OR k.is_emergency_or_observation, FALSE) AS can_hold_events,
         COALESCE(k.is_inpatient_area_without_beds OR k.is_test_or_treatment_area, FALSE) AS is_passed_over,
         COALESCE(k.has_beds, FALSE) AS has_beds,
         COALESCE(k.has_beds OR k.is_inpatient_area_without_beds, FALSE) AS is_inpatient,
         COALESCE(k.is_separately_certified, FALSE) AS is_separately_certified
  FROM (
    SELECT v.*, COALESCE(location_start, CASE WHEN units_in_visit = 1 THEN period_start END) AS begins
    FROM visit_units v
  ) u
  LEFT JOIN unit_kind k ON k.location_id = u.location_id
  WHERE u.begins IS NOT NULL
),

-- ------------------------------------------------------- 3. Hospital stays

-- Hospital day 1 is the day the patient first reaches an inpatient area, whatever the billing
-- status.
inpatient_visits AS (
  SELECT patient_id, encounter_id, MIN(begins_date) AS first_day, visit_last_day AS last_day
  FROM unit_stays
  WHERE is_inpatient
  GROUP BY patient_id, encounter_id, visit_last_day
  HAVING MIN(begins_date) <= visit_last_day
),
-- Visits that overlap, or follow with no day missed, are one stay.
inpatient_periods AS (
  SELECT patient_id, MIN(first_day) AS first_day, MAX(last_day) AS last_day
  FROM (
    SELECT o.*, SUM(CASE WHEN first_day <= reached + 1 THEN 0 ELSE 1 END)
                  OVER (PARTITION BY patient_id ORDER BY first_day, last_day, encounter_id
                        ROWS UNBOUNDED PRECEDING) AS period_number
    FROM (
      SELECT v.*, MAX(last_day) OVER (PARTITION BY patient_id ORDER BY first_day, last_day, encounter_id
                                      ROWS BETWEEN UNBOUNDED PRECEDING AND 1 PRECEDING) AS reached
      FROM inpatient_visits v
    ) o
  ) numbered
  GROUP BY patient_id, period_number
),

-- --------------------------------------------------------- 4. LabID events

-- The unit the patient was assigned to when the specimen was collected: the last unit reached by
-- then that the patient had not left, or else the last unit reached. It may be a unit of unknown
-- type. Only visits that had not ended are used. If either time is a date only, the whole last
-- day belongs to the visit.
unit_at_collection AS (
  SELECT p.result_id, p.collected_date, p.moment, u.*,
         ROW_NUMBER() OVER (
           PARTITION BY p.result_id
           ORDER BY CASE WHEN u.ends_at IS NULL OR u.ends_at >= p.moment THEN 0 ELSE 1 END,
                    u.begins_at DESC, u.encounter_id DESC, u.location_position DESC
         ) AS choice
  FROM positive_mrsa_blood_results p
  JOIN unit_stays u ON u.patient_id = p.patient_id
  WHERE NOT u.is_passed_over
    AND u.begins_at <= p.moment
    AND p.collected_date BETWEEN u.visit_first_day AND u.visit_last_day
    AND NOT COALESCE(p.has_collected_time AND p.moment > u.visit_ends_at, FALSE)
),
positives_by_unit AS (
  SELECT u.patient_id, u.result_id, u.moment, u.collected_date, u.unit, u.has_beds, u.is_separately_certified
  FROM unit_at_collection u
  WHERE u.choice = 1
    AND u.can_hold_events
),
-- A positive result is an event unless the same unit had an earlier positive in the last 14 days,
-- counting the earlier collection date as day 1. Every positive restarts the count, including one
-- that was not itself an event.
labid_events AS (
  SELECT p.*
  FROM positives_by_unit p
  WHERE NOT EXISTS (
    SELECT 1 FROM positives_by_unit earlier
    WHERE earlier.patient_id = p.patient_id AND earlier.unit = p.unit
      AND (earlier.moment < p.moment OR (earlier.moment = p.moment AND earlier.result_id < p.result_id))
      AND p.collected_date - earlier.collected_date <= 13
  )
),
-- Collected on or after hospital day 4, where day 1 is the day of admission.
hospital_onset_labid_events AS (
  SELECT e.*
  FROM labid_events e
  WHERE e.has_beds
    AND EXISTS (
      SELECT 1 FROM inpatient_periods s
      WHERE s.patient_id = e.patient_id
        AND e.collected_date BETWEEN s.first_day AND s.last_day
        AND e.collected_date - s.first_day >= 3
    )
),
-- Left out: events in a unit with its own CCN, and events with an earlier event in the last 14
-- days in any inpatient, emergency or observation unit of the hospital.
observed_events_counted_in_the_sir AS (
  SELECT e.patient_id, e.result_id
  FROM hospital_onset_labid_events e
  WHERE NOT e.is_separately_certified
    AND e.collected_date BETWEEN CAST(:measurement_period_start AS DATE) AND CAST(:measurement_period_end AS DATE)
    AND NOT EXISTS (
      SELECT 1 FROM labid_events earlier
      WHERE earlier.patient_id = e.patient_id
        AND (earlier.moment < e.moment OR (earlier.moment = e.moment AND earlier.result_id < e.result_id))
        AND e.collected_date - earlier.collected_date <= 13
    )
)
SELECT patient_id, COUNT(*) AS initial_population
FROM observed_events_counted_in_the_sir
GROUP BY patient_id
