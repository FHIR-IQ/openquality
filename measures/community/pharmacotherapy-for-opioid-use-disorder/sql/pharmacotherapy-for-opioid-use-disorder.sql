/*
@name: PharmacotherapyForOpioidUseDisorder
@title: Use of Pharmacotherapy for Opioid Use Disorder
@description: Five rows for each patient in the denominator, with 1 or 0 for each population. Group 0 is any medication, 1 buprenorphine, 2 oral naltrexone, 3 injectable naltrexone and 4 methadone.
@version: 0.1.0
@status: draft
*/
-- @param: measurement_period_start dateTime First moment of the measurement period, UTC
-- @param: measurement_period_end dateTime Last moment of the measurement period, UTC
-- @relatedDependency: http://openquality.us/ViewDefinition/pharmacotherapy-for-opioid-use-disorder-patient as patient
-- @relatedDependency: http://openquality.us/ViewDefinition/pharmacotherapy-for-opioid-use-disorder-claim as claim
-- @relatedDependency: http://openquality.us/ViewDefinition/pharmacotherapy-for-opioid-use-disorder-claim_code as claim_code
-- @relatedDependency: http://openquality.us/ViewDefinition/pharmacotherapy-for-opioid-use-disorder-claim_line as claim_line
-- @relatedDependency: http://openquality.us/ViewDefinition/pharmacotherapy-for-opioid-use-disorder-claim_line_code as claim_line_code
-- @relatedDependency: http://openquality.us/ViewDefinition/pharmacotherapy-for-opioid-use-disorder-coverage as coverage

-- ---- Reading claims ----

-- Dates are kept as recorded.
WITH line_first_day AS (
  SELECT claim_id, line_number,
         CAST(SUBSTRING(COALESCE(serviced_date, serviced_start) FROM 1 FOR 10) AS DATE) AS first_day
  FROM claim_line
),
-- Claims that were cancelled or entered in error do not count. A claim without a start date starts on
-- its first line.
claims AS (
  SELECT c.claim_id, c.patient_id,
         COALESCE(CAST(SUBSTRING(c.billable_start FROM 1 FOR 10) AS DATE), l.first_day) AS first_day,
         CAST(SUBSTRING(c.billable_end FROM 1 FOR 10) AS DATE) AS last_day
  FROM claim c
  LEFT JOIN (SELECT claim_id, MIN(first_day) AS first_day FROM line_first_day GROUP BY claim_id) l ON l.claim_id = c.claim_id
  WHERE c.status = 'active' AND c.claim_use = 'claim'
),

-- ---- Diagnosis ----

-- Any position on any claim for care. A pharmacy claim is not an encounter.
has_opioid_use_disorder AS (
  SELECT DISTINCT c.patient_id
  FROM claims c
  JOIN claim_code d ON d.claim_id = c.claim_id
  WHERE d.field = 'diagnosis' AND d.system = 'http://hl7.org/fhir/sid/icd-10-cm'
    AND d.code IN ('F11.1', 'F11.10', 'F11.11', 'F11.12', 'F11.120', 'F11.121', 'F11.122', 'F11.129', 'F11.13',
                   'F11.14', 'F11.15', 'F11.150', 'F11.151', 'F11.159', 'F11.18', 'F11.181', 'F11.182',
                   'F11.188', 'F11.19', 'F11.2', 'F11.20', 'F11.21', 'F11.22', 'F11.220', 'F11.221', 'F11.222',
                   'F11.229', 'F11.23', 'F11.24', 'F11.25', 'F11.250', 'F11.251', 'F11.259', 'F11.28', 'F11.281',
                   'F11.282', 'F11.288', 'F11.29')
    AND NOT EXISTS (
      SELECT 1 FROM claim_code t
      WHERE t.claim_id = c.claim_id AND t.field = 'type'
        AND t.system = 'http://terminology.hl7.org/CodeSystem/claim-type' AND t.code = 'pharmacy'
    )
    -- Any day of the claim is in the year. Without an end, or with one before the start, a claim is one day long.
    AND c.first_day <= CAST(:measurement_period_end AS DATE)
    AND GREATEST(c.first_day, COALESCE(c.last_day, c.first_day)) >= CAST(:measurement_period_start AS DATE)
),

-- ---- Enrollment in the year ----

-- An ended span may be recorded as cancelled. A span without an end is still open.
enrolled_spans AS (
  SELECT patient_id,
         CAST(SUBSTRING(period_start FROM 1 FOR 10) AS DATE) AS first_day,
         CAST(SUBSTRING(COALESCE(period_end, '2999-12-31') FROM 1 FOR 10) AS DATE) AS last_day
  FROM coverage
  WHERE status IN ('active', 'cancelled') AND period_start IS NOT NULL
),
-- Enrolled on the first day, and no span ends before the last day of the year without another one
-- that covers the next day.
enrolled_all_year AS (
  SELECT DISTINCT s.patient_id
  FROM enrolled_spans s
  WHERE CAST(:measurement_period_start AS DATE) BETWEEN s.first_day AND s.last_day
    AND NOT EXISTS (
      SELECT 1 FROM enrolled_spans ending
      WHERE ending.patient_id = s.patient_id
        AND ending.last_day >= CAST(:measurement_period_start AS DATE)
        AND ending.last_day < CAST(:measurement_period_end AS DATE)
        AND NOT EXISTS (
          SELECT 1 FROM enrolled_spans next
          WHERE next.patient_id = s.patient_id
            AND ending.last_day + 1 BETWEEN next.first_day AND next.last_day
        )
    )
),
initial_population AS (
  SELECT p.patient_id
  FROM patient p
  JOIN enrolled_all_year e ON e.patient_id = p.patient_id
  JOIN has_opioid_use_disorder d ON d.patient_id = p.patient_id
  -- Age on the first day of the year.
  WHERE CAST(p.birth_date AS DATE) <= CAST(:measurement_period_start AS DATE) - INTERVAL '18 years'
),

-- ---- Medication services ----

-- Every drug or service code on a claim given in the year. A drug code can sit on the line itself or on
-- a detail under it, as for a compound. A line without a date takes the first day of the claim.
services_in_the_year AS (
  SELECT c.patient_id, k.code,
         k.system = 'http://hl7.org/fhir/sid/ndc' AS is_drug_code,
         -- HCPCS is written with http or, in CARIN Blue Button, with https.
         k.system IN ('http://www.cms.gov/Medicare/Coding/HCPCSReleaseCodeSets',
                      'https://www.cms.gov/Medicare/Coding/HCPCSReleaseCodeSets') AS is_hcpcs
  FROM claims c
  JOIN line_first_day l ON l.claim_id = c.claim_id
  JOIN claim_line_code k ON k.claim_id = l.claim_id AND k.line_number = l.line_number
  WHERE k.field IN ('service', 'detail')
    AND COALESCE(l.first_day, c.first_day) BETWEEN CAST(:measurement_period_start AS DATE)
                                               AND CAST(:measurement_period_end AS DATE)
),
-- The four groups of the steward's value sets. The numbers are the groups of the result.
medications_received AS (
  -- Buprenorphine
  SELECT patient_id, 1 AS group_index
  FROM services_in_the_year
  WHERE (is_hcpcs AND code IN ('J0570', 'J0571', 'J0572', 'J0573', 'J0574', 'J0575', 'J0592', 'Q9991', 'Q9992',
                               'G2068', 'G2069', 'G2070', 'G2072', 'G2079', 'G2215', 'G2216'))
     OR (is_drug_code AND code IN (
          '00054017613', '00054017713', '00054018813', '00054018913', '00093537856', '00093537956',
          '00093572056', '00093572156', '00228315303', '00228315403', '00228315473', '00228315503',
          '00228315573', '00228315603', '00378092393', '00378092493', '00378876593', '00378876693',
          '00378876793', '00378876893', '00406192303', '00406192403', '00406800503', '00406802003',
          '00781721664', '00781722764', '00781723864', '00781724964', '00904700906', '00904701006',
          '12496010001', '12496030001', '12496120203', '12496120403', '12496120803', '12496121203',
          '12496127802', '12496128302', '12496130602', '12496131002', '16729054910', '16729055010',
          '35356000407', '35356000430', '35356055630', '38779088800', '38779088801', '38779088803',
          '38779088805', '38779088806', '38779088809', '42291017430', '42291017530', '42858050103',
          '42858050203', '43063018407', '43063018430', '43063075306', '43598057930', '43598058030',
          '43598058130', '43598058230', '47781035503', '47781035603', '47781035703', '47781035803',
          '49452825301', '49452825302', '49452825303', '49452825304', '49452825305', '50090292400',
          '50268014415', '50268014515', '50383028793', '50383029493', '50383092493', '50383093093',
          '51552076501', '51552076506', '51552076509', '51927101200', '52427069203', '52427069403',
          '52427069803', '52427071203', '52440010014', '53217013830', '53217024630', '54123011430',
          '54123090730', '54123091430', '54123092930', '54123095730', '54123098630', '54569573900',
          '54569573901', '54569573902', '54569639900', '54569640800', '54569657800', '54868570700',
          '54868570701', '54868570702', '54868570703', '54868570704', '54868575000', '55700014730',
          '55700030230', '55700030330', '55700090130', '58284010014', '59385001230', '59385001430',
          '59385001630', '60429058630', '60429058633', '60429058730', '60429058733', '60687048121',
          '60687049221', '62175045232', '62175045832', '62756045983', '62756046083', '62756096983',
          '62756097083', '62991158301', '62991158302', '62991158303', '62991158304', '62991158306',
          '62991158307', '62991158308', '63275992201', '63275992202', '63275992203', '63275992204',
          '63275992205', '63275992207', '63275992209', '63629402801', '63629403401', '63629403402',
          '63629403403', '63629409201', '65162041503', '65162041603', '68308020230', '68308020830',
          '71335095001', '71335095002', '71335095003', '71335115401', '71335115402', '71335115403',
          '71335116301', '71335116302', '71335116303', '71335129601', '43063066706', '00228315373',
          '00228315673', '61786091102', '61786091202', '00517072505', '42023017910', '49349055402',
          '50090157100', '52125067802', '55154496204', '63629409202', '64725093004', '64725192404',
          '00406192309', '00406192409', '63629507401', '65162041509', '65162041609', '61786067802',
          '63629402802', '63629403404', '00121101830', '00121101930', '00121203630', '00121203830',
          '00904715404', '00904715504', '42858060103', '42858060203', '50742036430', '50742036530',
          '51552076503', '51862060830', '58284020801', '58284021601', '58284022401', '58284022801',
          '58284023201', '58284026401', '58284029601', '60687062665', '60687063765', '63629712501',
          '63629712502', '63629712601', '63629712602', '63629947501', '63629948201', '63629948301',
          '70518100700', '70518162500', '70518201400', '70518201401', '70518221700', '70518221800',
          '70518222600', '70518222601', '70518222602', '70518222603', '70518231100', '70518312900',
          '70518338900', '71335137801', '71335172501', '71335172502', '71335185801', '71335185802',
          '82393011503', '82393011504', '82393011505', '82393011507', '82393011508'))
  UNION
  -- Oral naltrexone
  SELECT patient_id, 2
  FROM services_in_the_year
  WHERE (is_hcpcs AND code IN ('G2073'))
     OR (is_drug_code AND code IN (
          '00185003901', '00185003930', '00395808319', '00395808335', '00395808362', '00406117001',
          '00406117003', '00555090201', '00555090202', '00904703604', '10695004305', '10695004310',
          '10695006014', '10695006017', '16729008101', '16729008110', '38779088703', '38779088704',
          '38779088705', '38779088706', '38779088708', '42291063230', '43063059115', '47335032683',
          '47335032688', '49452483401', '49452483402', '49452483403', '49452483405', '49452483406',
          '49452483501', '49452483502', '49452483503', '49452483504', '49452483505', '50090286600',
          '50090307600', '50436010501', '51224020630', '51224020650', '51285027501', '51552073701',
          '51552073702', '51552073704', '51552073705', '51927437700', '51927508600', '52372075101',
          '52372075102', '52372075103', '53217026130', '54868557400', '60966014404', '60966024403',
          '60966034402', '62991124301', '62991124302', '62991124303', '62991124304', '62991312501',
          '62991312502', '62991312503', '62991312504', '63275987401', '63275987402', '63275987404',
          '63275987409', '63275990101', '63275990102', '63275990103', '63275990104', '63275990105',
          '63629104601', '63629104701', '68084029121', '68094085362', '68788708401', '68788708402',
          '68788708403', '68788708409', '71052064825', '75839064801', '75839064810', '75839064825',
          '43063046915', '52125072702', '63629530402', '50090492500', '62135024230', '62135024290',
          '68981003701', '68981003702', '71052064810', '71052068201', '71052068225', '82393011104',
          '82393011105', '82393011107', '82393011108', '82393021110', '82393021111', '82393021113',
          '82393021114'))
  UNION
  -- Injectable naltrexone
  SELECT patient_id, 3
  FROM services_in_the_year
  WHERE (is_hcpcs AND code IN ('J2315'))
     OR (is_drug_code AND code IN ('63459030042', '65757030001'))
  UNION
  -- Methadone
  SELECT patient_id, 4
  FROM services_in_the_year
  WHERE is_hcpcs AND code IN ('H0020', 'S0109', 'G2067', 'G2078')
),
-- Group 0 counts a patient once, however many of the four medications they received.
numerator AS (
  SELECT patient_id, group_index FROM medications_received
  UNION
  SELECT patient_id, 0 FROM medications_received
),
rate (group_index) AS (
  VALUES (0), (1), (2), (3), (4)
)
SELECT i.patient_id,
       r.group_index,
       1 AS initial_population,
       1 AS denominator,
       CASE WHEN n.patient_id IS NOT NULL THEN 1 ELSE 0 END AS numerator
FROM initial_population i
CROSS JOIN rate r
LEFT JOIN numerator n ON n.patient_id = i.patient_id AND n.group_index = r.group_index
