/*
@name: ContraceptiveCarePostpartum
@title: Contraceptive Care - Postpartum
@description: Four rows for each patient with a delivery in the initial population: groups 0 and 1 for a most or moderately effective method within 3 and 90 days, groups 2 and 3 for a long-acting reversible method within 3 and 90 days. Each column counts deliveries.
@version: 0.1.0
@status: draft
*/
-- @param: measurement_period_start dateTime First moment of the measurement period, UTC
-- @param: measurement_period_end dateTime Last moment of the measurement period, UTC
-- @relatedDependency: http://openquality.us/ViewDefinition/contraceptive-care-postpartum-patient as patient
-- @relatedDependency: http://openquality.us/ViewDefinition/contraceptive-care-postpartum-coverage as coverage
-- @relatedDependency: http://openquality.us/ViewDefinition/contraceptive-care-postpartum-claim as claim
-- @relatedDependency: http://openquality.us/ViewDefinition/contraceptive-care-postpartum-claim_service as claim_service

-- The logic starts at "Reading claims", after the code lists. No published value set holds these
-- lists. They are copied from the CQL, which names the steward's tables they come from and the 285
-- drug codes that are left out.

-- ---- Code lists ----

-- HCPCS is written with http or, in CARIN Blue Button, with https.
WITH code_system (name, url) AS (
  VALUES
    ('ICD10CM', 'http://hl7.org/fhir/sid/icd-10-cm'),
    ('ICD10PCS', 'http://www.cms.gov/Medicare/Coding/ICD10'),
    ('CPT', 'http://www.ama-assn.org/go/cpt'),
    ('HCPCS', 'http://www.cms.gov/Medicare/Coding/HCPCSReleaseCodeSets'),
    ('HCPCS', 'https://www.cms.gov/Medicare/Coding/HCPCSReleaseCodeSets'),
    ('NDC', 'http://hl7.org/fhir/sid/ndc')
),
-- Delivery of a live birth.
live_birth (system, code) AS (
  VALUES
    ('ICD10CM', 'O80'), ('ICD10CM', 'O82'), ('ICD10CM', 'Z37.0'), ('ICD10CM', 'Z37.2'), ('ICD10CM', 'Z37.3'),
    ('ICD10CM', 'Z37.50'), ('ICD10CM', 'Z37.51'), ('ICD10CM', 'Z37.52'), ('ICD10CM', 'Z37.53'),
    ('ICD10CM', 'Z37.54'), ('ICD10CM', 'Z37.59'), ('ICD10CM', 'Z37.60'), ('ICD10CM', 'Z37.61'),
    ('ICD10CM', 'Z37.62'), ('ICD10CM', 'Z37.63'), ('ICD10CM', 'Z37.64'), ('ICD10CM', 'Z37.69'),
    ('ICD10PCS', '10D00Z0'), ('ICD10PCS', '10D00Z1'), ('ICD10PCS', '10D00Z2'), ('ICD10PCS', '10D07Z3'),
    ('ICD10PCS', '10D07Z4'), ('ICD10PCS', '10D07Z5'), ('ICD10PCS', '10D07Z6'), ('ICD10PCS', '10D07Z7'),
    ('ICD10PCS', '10D07Z8'), ('ICD10PCS', '10E0XZZ'),
    ('CPT', '59400'), ('CPT', '59409'), ('CPT', '59410'), ('CPT', '59510'), ('CPT', '59514'), ('CPT', '59515'),
    ('CPT', '59610'), ('CPT', '59612'), ('CPT', '59614'), ('CPT', '59618'), ('CPT', '59620'), ('CPT', '59622')
),
-- Miscarriage, ectopic pregnancy, stillbirth or induced abortion.
pregnancy_without_a_live_birth (system, code) AS (
  VALUES
    ('ICD10CM', 'O00.00'), ('ICD10CM', 'O00.01'), ('ICD10CM', 'O00.101'), ('ICD10CM', 'O00.102'),
    ('ICD10CM', 'O00.109'), ('ICD10CM', 'O00.111'), ('ICD10CM', 'O00.112'), ('ICD10CM', 'O00.119'),
    ('ICD10CM', 'O00.201'), ('ICD10CM', 'O00.202'), ('ICD10CM', 'O00.209'), ('ICD10CM', 'O00.211'),
    ('ICD10CM', 'O00.212'), ('ICD10CM', 'O00.219'), ('ICD10CM', 'O00.80'), ('ICD10CM', 'O00.81'),
    ('ICD10CM', 'O00.90'), ('ICD10CM', 'O00.91'), ('ICD10CM', 'O01.0'), ('ICD10CM', 'O01.1'), ('ICD10CM', 'O01.9'),
    ('ICD10CM', 'O02.0'), ('ICD10CM', 'O02.1'), ('ICD10CM', 'O02.81'), ('ICD10CM', 'O02.89'), ('ICD10CM', 'O03.0'),
    ('ICD10CM', 'O03.1'), ('ICD10CM', 'O03.2'), ('ICD10CM', 'O03.30'), ('ICD10CM', 'O03.31'),
    ('ICD10CM', 'O03.32'), ('ICD10CM', 'O03.33'), ('ICD10CM', 'O03.34'), ('ICD10CM', 'O03.35'),
    ('ICD10CM', 'O03.36'), ('ICD10CM', 'O03.37'), ('ICD10CM', 'O03.38'), ('ICD10CM', 'O03.39'),
    ('ICD10CM', 'O03.4'), ('ICD10CM', 'O03.5'), ('ICD10CM', 'O03.6'), ('ICD10CM', 'O03.7'), ('ICD10CM', 'O03.80'),
    ('ICD10CM', 'O03.81'), ('ICD10CM', 'O03.82'), ('ICD10CM', 'O03.83'), ('ICD10CM', 'O03.84'),
    ('ICD10CM', 'O03.85'), ('ICD10CM', 'O03.86'), ('ICD10CM', 'O03.87'), ('ICD10CM', 'O03.88'),
    ('ICD10CM', 'O03.89'), ('ICD10CM', 'O03.9'), ('ICD10CM', 'O04.5'), ('ICD10CM', 'O04.6'), ('ICD10CM', 'O04.7'),
    ('ICD10CM', 'O04.80'), ('ICD10CM', 'O04.81'), ('ICD10CM', 'O04.82'), ('ICD10CM', 'O04.83'),
    ('ICD10CM', 'O04.84'), ('ICD10CM', 'O04.85'), ('ICD10CM', 'O04.86'), ('ICD10CM', 'O04.87'),
    ('ICD10CM', 'O04.88'), ('ICD10CM', 'O04.89'), ('ICD10CM', 'O08.0'), ('ICD10CM', 'O08.1'), ('ICD10CM', 'O08.2'),
    ('ICD10CM', 'O08.3'), ('ICD10CM', 'O08.4'), ('ICD10CM', 'O08.5'), ('ICD10CM', 'O08.6'), ('ICD10CM', 'O08.7'),
    ('ICD10CM', 'O08.81'), ('ICD10CM', 'O08.82'), ('ICD10CM', 'O08.83'), ('ICD10CM', 'O08.89'),
    ('ICD10CM', 'O08.9'), ('ICD10CM', 'O36.4XX0'), ('ICD10CM', 'O36.4XX1'), ('ICD10CM', 'O36.4XX2'),
    ('ICD10CM', 'O36.4XX3'), ('ICD10CM', 'O36.4XX4'), ('ICD10CM', 'O36.4XX5'), ('ICD10CM', 'O36.4XX9'),
    ('ICD10CM', 'Z33.2'), ('ICD10CM', 'Z37.1'), ('ICD10CM', 'Z37.4'), ('ICD10CM', 'Z37.7'),
    ('ICD10PCS', '10A00ZZ'), ('ICD10PCS', '10A03ZZ'), ('ICD10PCS', '10A04ZZ'), ('ICD10PCS', '10A07Z6'),
    ('ICD10PCS', '10A07ZW'), ('ICD10PCS', '10A07ZX'), ('ICD10PCS', '10A07ZZ'), ('ICD10PCS', '10A08ZZ'),
    ('ICD10PCS', '10D20ZZ'), ('ICD10PCS', '10D24ZZ'), ('ICD10PCS', '10D27ZZ'), ('ICD10PCS', '10D28ZZ'),
    ('ICD10PCS', '10J20ZZ'), ('ICD10PCS', '10J23ZZ'), ('ICD10PCS', '10J24ZZ'), ('ICD10PCS', '10J27ZZ'),
    ('ICD10PCS', '10J2XZZ'), ('ICD10PCS', '10S20ZZ'), ('ICD10PCS', '10S23ZZ'), ('ICD10PCS', '10S24ZZ'),
    ('ICD10PCS', '10S27ZZ'), ('ICD10PCS', '10S28ZZ'), ('ICD10PCS', '10T20ZZ'), ('ICD10PCS', '10T23ZZ'),
    ('ICD10PCS', '10T24ZZ'), ('ICD10PCS', '10T27ZZ'), ('ICD10PCS', '10T28ZZ'),
    ('CPT', '59100'), ('CPT', '59120'), ('CPT', '59121'), ('CPT', '59130'), ('CPT', '59136'), ('CPT', '59140'),
    ('CPT', '59150'), ('CPT', '59151'), ('CPT', '59812'), ('CPT', '59820'), ('CPT', '59821'), ('CPT', '59830'),
    ('CPT', '59840'), ('CPT', '59841'), ('CPT', '59850'), ('CPT', '59851'), ('CPT', '59852'), ('CPT', '59855'),
    ('CPT', '59856'), ('CPT', '59857'), ('CPT', '59870')
),
sterilization (system, code) AS (
  VALUES
    ('ICD10CM', 'Z30.2'),
    ('ICD10PCS', '0U570ZZ'), ('ICD10PCS', '0U573ZZ'), ('ICD10PCS', '0U574ZZ'), ('ICD10PCS', '0U577ZZ'),
    ('ICD10PCS', '0U578ZZ'), ('ICD10PCS', '0UL70CZ'), ('ICD10PCS', '0UL70DZ'), ('ICD10PCS', '0UL70ZZ'),
    ('ICD10PCS', '0UL73CZ'), ('ICD10PCS', '0UL73DZ'), ('ICD10PCS', '0UL73ZZ'), ('ICD10PCS', '0UL74CZ'),
    ('ICD10PCS', '0UL74DZ'), ('ICD10PCS', '0UL74ZZ'), ('ICD10PCS', '0UL77DZ'), ('ICD10PCS', '0UL77ZZ'),
    ('ICD10PCS', '0UL78DZ'), ('ICD10PCS', '0UL78ZZ'), ('ICD10PCS', '0UT70ZZ'), ('ICD10PCS', '0UT74ZZ'),
    ('ICD10PCS', '0UT77ZZ'), ('ICD10PCS', '0UT78ZZ'), ('ICD10PCS', '0UT7FZZ'),
    ('CPT', '58565'), ('CPT', '58600'), ('CPT', '58605'), ('CPT', '58611'), ('CPT', '58615'), ('CPT', '58670'),
    ('CPT', '58671'),
    ('HCPCS', 'A4264')
),
iud (system, code) AS (
  VALUES
    ('ICD10CM', 'T83.31XA'), ('ICD10CM', 'T83.31XD'), ('ICD10CM', 'T83.31XS'), ('ICD10CM', 'T83.32XA'),
    ('ICD10CM', 'T83.32XD'), ('ICD10CM', 'T83.32XS'), ('ICD10CM', 'T83.39XA'), ('ICD10CM', 'T83.39XD'),
    ('ICD10CM', 'T83.39XS'), ('ICD10CM', 'Z30.014'), ('ICD10CM', 'Z30.430'), ('ICD10CM', 'Z30.431'),
    ('ICD10CM', 'Z30.433'),
    ('ICD10PCS', '0UH90HZ'), ('ICD10PCS', '0UH97HZ'), ('ICD10PCS', '0UH98HZ'), ('ICD10PCS', '0UHC7HZ'),
    ('ICD10PCS', '0UHC8HZ'),
    ('CPT', '58300'),
    ('HCPCS', 'J7296'), ('HCPCS', 'J7297'), ('HCPCS', 'J7298'), ('HCPCS', 'J7300'), ('HCPCS', 'J7301'),
    ('HCPCS', 'S4981'), ('HCPCS', 'S4989'),
    ('NDC', '00023585801'), ('NDC', '50419042101'), ('NDC', '50419042201'), ('NDC', '50419042208'),
    ('NDC', '50419042271'), ('NDC', '50419042301'), ('NDC', '50419042308'), ('NDC', '50419042401'),
    ('NDC', '50419042408'), ('NDC', '50419042471'), ('NDC', '59365512801'), ('NDC', '59365512901')
),
implant (system, code) AS (
  VALUES
    ('ICD10CM', 'Z30.017'), ('ICD10CM', 'Z30.46'),
    ('ICD10PCS', '0JHD0HZ'), ('ICD10PCS', '0JHD3HZ'), ('ICD10PCS', '0JHF0HZ'), ('ICD10PCS', '0JHF3HZ'),
    ('ICD10PCS', '0JHG0HZ'), ('ICD10PCS', '0JHG3HZ'), ('ICD10PCS', '0JHH0HZ'), ('ICD10PCS', '0JHH3HZ'),
    ('CPT', '11981'), ('CPT', '11983'),
    ('HCPCS', 'J7306'), ('HCPCS', 'J7307'),
    ('NDC', '00052433001'), ('NDC', '78206014501')
),
injectable (system, code) AS (
  VALUES
    ('ICD10CM', 'Z30.013'), ('ICD10CM', 'Z30.42'),
    ('HCPCS', 'J1050'),
    ('NDC', '00009074630'), ('NDC', '00009074635'), ('NDC', '00009470913'), ('NDC', '00009737611'),
    ('NDC', '00548540000'), ('NDC', '00548540025'), ('NDC', '00548540125'), ('NDC', '00548541000'),
    ('NDC', '00548541025'), ('NDC', '00548570100'), ('NDC', '00548571100'), ('NDC', '00703680101'),
    ('NDC', '00703680104'), ('NDC', '16714002801'), ('NDC', '16714002825'), ('NDC', '16714098101'),
    ('NDC', '16714098102'), ('NDC', '16714099901'), ('NDC', '24201015001'), ('NDC', '24201015025'),
    ('NDC', '50090088300'), ('NDC', '50090332800'), ('NDC', '50090561900'), ('NDC', '50090574700'),
    ('NDC', '50090592500'), ('NDC', '50102059140'), ('NDC', '55150032901'), ('NDC', '55150032925'),
    ('NDC', '55150033001'), ('NDC', '59762453701'), ('NDC', '59762453702'), ('NDC', '59762453802'),
    ('NDC', '62756009040'), ('NDC', '62756009045'), ('NDC', '62756009140'), ('NDC', '63629874401'),
    ('NDC', '66993037025'), ('NDC', '66993037083'), ('NDC', '66993037179'), ('NDC', '67457088701'),
    ('NDC', '67457088799'), ('NDC', '69097053931'), ('NDC', '70121146702'), ('NDC', '70121146705'),
    ('NDC', '70121148001'), ('NDC', '70518432400'), ('NDC', '70700031522'), ('NDC', '70700031525'),
    ('NDC', '70700031527'), ('NDC', '71205011801')
),
oral_pill (system, code) AS (
  VALUES
    ('ICD10CM', 'Z30.011'), ('ICD10CM', 'Z30.41'),
    ('HCPCS', 'S4993'),
    ('NDC', '00023586229'), ('NDC', '00023586230'), ('NDC', '00023586231'), ('NDC', '00023603003'),
    ('NDC', '00093214062'), ('NDC', '00093313482'), ('NDC', '00093313491'), ('NDC', '00093330416'),
    ('NDC', '00093400062'), ('NDC', '00093532862'), ('NDC', '00093542362'), ('NDC', '00093603182'),
    ('NDC', '00093614882'), ('NDC', '00093614891'), ('NDC', '00093807316'), ('NDC', '00113810101'),
    ('NDC', '00113810103'), ('NDC', '00113810104'), ('NDC', '00113810106'), ('NDC', '00254202980'),
    ('NDC', '00254202991'), ('NDC', '00254203080'), ('NDC', '00254203273'), ('NDC', '00254203280'),
    ('NDC', '00254203373'), ('NDC', '00254203380'), ('NDC', '00378655053'), ('NDC', '00378655056'),
    ('NDC', '00378727253'), ('NDC', '00378727453'), ('NDC', '00378728053'), ('NDC', '00378728098'),
    ('NDC', '00378728153'), ('NDC', '00378728253'), ('NDC', '00378728353'), ('NDC', '00378728490'),
    ('NDC', '00378728590'), ('NDC', '00378728653'), ('NDC', '00378728753'), ('NDC', '00378728756'),
    ('NDC', '00378728853'), ('NDC', '00378729253'), ('NDC', '00378729256'), ('NDC', '00378729353'),
    ('NDC', '00378729653'), ('NDC', '00378729656'), ('NDC', '00378729753'), ('NDC', '00378729953'),
    ('NDC', '00378730053'), ('NDC', '00378730153'), ('NDC', '00378730353'), ('NDC', '00378730653'),
    ('NDC', '00378730753'), ('NDC', '00378730853'), ('NDC', '00378731685'), ('NDC', '00430042014'),
    ('NDC', '00430042095'), ('NDC', '00430054050'), ('NDC', '00480347224'), ('NDC', '00480347516'),
    ('NDC', '00480400062'), ('NDC', '00555900867'), ('NDC', '00555900942'), ('NDC', '00555901058'),
    ('NDC', '00555901258'), ('NDC', '00555901467'), ('NDC', '00555901658'), ('NDC', '00555901858'),
    ('NDC', '00555902058'), ('NDC', '00555902542'), ('NDC', '00555902658'), ('NDC', '00555902742'),
    ('NDC', '00555902858'), ('NDC', '00555903270'), ('NDC', '00555903458'), ('NDC', '00555904358'),
    ('NDC', '00555904558'), ('NDC', '00555904758'), ('NDC', '00555904958'), ('NDC', '00555905058'),
    ('NDC', '00555905167'), ('NDC', '00555906458'), ('NDC', '00555906667'), ('NDC', '00555912366'),
    ('NDC', '00555913167'), ('NDC', '00603752117'), ('NDC', '00603752149'), ('NDC', '00603752517'),
    ('NDC', '00603752549'), ('NDC', '00603764217'), ('NDC', '00642747001'), ('NDC', '00642747002'),
    ('NDC', '00642747101'), ('NDC', '00642747102'), ('NDC', '00781407515'), ('NDC', '00781410315'),
    ('NDC', '00781410352'), ('NDC', '00781411015'), ('NDC', '16714015503'), ('NDC', '16714034001'),
    ('NDC', '16714034002'), ('NDC', '16714034003'), ('NDC', '16714034004'), ('NDC', '16714034601'),
    ('NDC', '16714034602'), ('NDC', '16714034603'), ('NDC', '16714034604'), ('NDC', '16714034701'),
    ('NDC', '16714034702'), ('NDC', '16714034703'), ('NDC', '16714034704'), ('NDC', '16714034801'),
    ('NDC', '16714034802'), ('NDC', '16714034803'), ('NDC', '16714034804'), ('NDC', '16714035901'),
    ('NDC', '16714035902'), ('NDC', '16714035903'), ('NDC', '16714035904'), ('NDC', '16714036001'),
    ('NDC', '16714036002'), ('NDC', '16714036003'), ('NDC', '16714036004'), ('NDC', '16714036301'),
    ('NDC', '16714036302'), ('NDC', '16714036303'), ('NDC', '16714036304'), ('NDC', '16714036501'),
    ('NDC', '16714036502'), ('NDC', '16714036503'), ('NDC', '16714036504'), ('NDC', '16714036603'),
    ('NDC', '16714037001'), ('NDC', '16714037002'), ('NDC', '16714037003'), ('NDC', '16714037004'),
    ('NDC', '16714040401'), ('NDC', '16714040402'), ('NDC', '16714040403'), ('NDC', '16714040404'),
    ('NDC', '16714040501'), ('NDC', '16714040502'), ('NDC', '16714040503'), ('NDC', '16714040504'),
    ('NDC', '16714040601'), ('NDC', '16714040602'), ('NDC', '16714040603'), ('NDC', '16714040604'),
    ('NDC', '16714040701'), ('NDC', '16714040702'), ('NDC', '16714040703'), ('NDC', '16714040704'),
    ('NDC', '16714040801'), ('NDC', '16714040802'), ('NDC', '16714040803'), ('NDC', '16714040804'),
    ('NDC', '16714041601'), ('NDC', '16714041602'), ('NDC', '16714041603'), ('NDC', '16714041604'),
    ('NDC', '16714044001'), ('NDC', '16714044002'), ('NDC', '16714044003'), ('NDC', '16714044004'),
    ('NDC', '16714044101'), ('NDC', '16714044102'), ('NDC', '16714044103'), ('NDC', '16714044104'),
    ('NDC', '16714046401'), ('NDC', '16714046402'), ('NDC', '16714046403'), ('NDC', '16714046404'),
    ('NDC', '31722093431'), ('NDC', '31722093432'), ('NDC', '31722094432'), ('NDC', '31722094531'),
    ('NDC', '31722094532'), ('NDC', '42192062303'), ('NDC', '42192062328'), ('NDC', '42291055384'),
    ('NDC', '42291056584'), ('NDC', '42291059084'), ('NDC', '43386037132'), ('NDC', '50090138000'),
    ('NDC', '50090139500'), ('NDC', '50090145600'), ('NDC', '50090147700'), ('NDC', '50090147800'),
    ('NDC', '50090209700'), ('NDC', '50090218300'), ('NDC', '50090219100'), ('NDC', '50090225900'),
    ('NDC', '50090232600'), ('NDC', '50090242900'), ('NDC', '50090248100'), ('NDC', '50090249400'),
    ('NDC', '50090250500'), ('NDC', '50090259400'), ('NDC', '50090260300'), ('NDC', '50090312200'),
    ('NDC', '50090322900'), ('NDC', '50090323700'), ('NDC', '50090323900'), ('NDC', '50090430300'),
    ('NDC', '50090488100'), ('NDC', '50090558000'), ('NDC', '50090616100'), ('NDC', '50090632100'),
    ('NDC', '50090637400'), ('NDC', '50090678200'), ('NDC', '50102010001'), ('NDC', '50102010003'),
    ('NDC', '50102010048'), ('NDC', '50102012003'), ('NDC', '50102012048'), ('NDC', '50102012803'),
    ('NDC', '50102013003'), ('NDC', '50102013048'), ('NDC', '50102015403'), ('NDC', '50102020013'),
    ('NDC', '50102022023'), ('NDC', '50102022423'), ('NDC', '50102022823'), ('NDC', '50102023023'),
    ('NDC', '50102023113'), ('NDC', '50102023311'), ('NDC', '50102023313'), ('NDC', '50102023511'),
    ('NDC', '50102023513'), ('NDC', '50102024023'), ('NDC', '50102025423'), ('NDC', '50102030013'),
    ('NDC', '50419040203'), ('NDC', '50419040300'), ('NDC', '50419040303'), ('NDC', '50419040370'),
    ('NDC', '50419040375'), ('NDC', '50419040503'), ('NDC', '50419040700'), ('NDC', '50419040703'),
    ('NDC', '50419040770'), ('NDC', '50419040775'), ('NDC', '50419040900'), ('NDC', '50419040903'),
    ('NDC', '50419040973'), ('NDC', '50419040976'), ('NDC', '50458017606'), ('NDC', '50458017806'),
    ('NDC', '50458017820'), ('NDC', '50458019120'), ('NDC', '50458025106'), ('NDC', '50742065928'),
    ('NDC', '50742065968'), ('NDC', '50742065984'), ('NDC', '51285008787'), ('NDC', '51285009287'),
    ('NDC', '51285012058'), ('NDC', '51285012570'), ('NDC', '51285012797'), ('NDC', '51285012870'),
    ('NDC', '51285013197'), ('NDC', '51285043165'), ('NDC', '51285043187'), ('NDC', '51660012786'),
    ('NDC', '51660057286'), ('NDC', '51862000706'), ('NDC', '51862001206'), ('NDC', '51862002806'),
    ('NDC', '51862003603'), ('NDC', '51862004791'), ('NDC', '51862007206'), ('NDC', '51862009706'),
    ('NDC', '51862023803'), ('NDC', '51862025800'), ('NDC', '51862025801'), ('NDC', '51862026006'),
    ('NDC', '51862027906'), ('NDC', '51862028403'), ('NDC', '51862029206'), ('NDC', '51862031803'),
    ('NDC', '51862047106'), ('NDC', '51862051006'), ('NDC', '51862051401'), ('NDC', '51862051402'),
    ('NDC', '51862051403'), ('NDC', '51862051406'), ('NDC', '51862054506'), ('NDC', '51862056406'),
    ('NDC', '51862064501'), ('NDC', '51862064502'), ('NDC', '51862064503'), ('NDC', '51862064506'),
    ('NDC', '51862064601'), ('NDC', '51862064602'), ('NDC', '51862064603'), ('NDC', '51862064606'),
    ('NDC', '51862064801'), ('NDC', '51862064802'), ('NDC', '51862064803'), ('NDC', '51862064806'),
    ('NDC', '51862086601'), ('NDC', '51862086602'), ('NDC', '51862086603'), ('NDC', '51862086606'),
    ('NDC', '51862086801'), ('NDC', '51862086802'), ('NDC', '51862086803'), ('NDC', '51862086806'),
    ('NDC', '51862087001'), ('NDC', '51862087002'), ('NDC', '51862087003'), ('NDC', '51862087006'),
    ('NDC', '51862087201'), ('NDC', '51862087202'), ('NDC', '51862087203'), ('NDC', '51862087206'),
    ('NDC', '51862088403'), ('NDC', '51862088603'), ('NDC', '51862089001'), ('NDC', '51862089002'),
    ('NDC', '51862089003'), ('NDC', '51862089006'), ('NDC', '51862089201'), ('NDC', '51862089202'),
    ('NDC', '51862089203'), ('NDC', '51862089206'), ('NDC', '51862089401'), ('NDC', '51862089403'),
    ('NDC', '51862089406'), ('NDC', '51862089601'), ('NDC', '51862089602'), ('NDC', '51862089603'),
    ('NDC', '51862089606'), ('NDC', '52544005872'), ('NDC', '52544006431'), ('NDC', '52544029528'),
    ('NDC', '52544062928'), ('NDC', '53002118801'), ('NDC', '53002118803'), ('NDC', '53002153901'),
    ('NDC', '53002153903'), ('NDC', '53002153906'), ('NDC', '53002154901'), ('NDC', '53002154906'),
    ('NDC', '53002156501'), ('NDC', '53002156503'), ('NDC', '53002156506'), ('NDC', '53002156601'),
    ('NDC', '53002156603'), ('NDC', '53002156606'), ('NDC', '53002157701'), ('NDC', '53002157703'),
    ('NDC', '53002160101'), ('NDC', '53002160102'), ('NDC', '53002160103'), ('NDC', '53002163101'),
    ('NDC', '53002163103'), ('NDC', '53002163106'), ('NDC', '53002163701'), ('NDC', '53002163703'),
    ('NDC', '53002163706'), ('NDC', '53002172501'), ('NDC', '53002173201'), ('NDC', '53002173203'),
    ('NDC', '53002173206'), ('NDC', '53002173401'), ('NDC', '53002173403'), ('NDC', '53002173406'),
    ('NDC', '53002173501'), ('NDC', '53002173503'), ('NDC', '53002173506'), ('NDC', '53002177501'),
    ('NDC', '53002177503'), ('NDC', '53002177506'), ('NDC', '53002177601'), ('NDC', '53002177603'),
    ('NDC', '53002177606'), ('NDC', '53002177701'), ('NDC', '53002177703'), ('NDC', '53002177706'),
    ('NDC', '53002177801'), ('NDC', '53002177803'), ('NDC', '53002177806'), ('NDC', '53002177901'),
    ('NDC', '53002177903'), ('NDC', '53002177906'), ('NDC', '53002178001'), ('NDC', '53002178003'),
    ('NDC', '53002178006'), ('NDC', '53002178301'), ('NDC', '53002178303'), ('NDC', '53002178306'),
    ('NDC', '53002178901'), ('NDC', '53002178903'), ('NDC', '53002178906'), ('NDC', '53002179301'),
    ('NDC', '53002179303'), ('NDC', '53002181201'), ('NDC', '53002181203'), ('NDC', '53002181206'),
    ('NDC', '53002181301'), ('NDC', '53002181303'), ('NDC', '53002181306'), ('NDC', '53002181401'),
    ('NDC', '53002181403'), ('NDC', '53002181406'), ('NDC', '53002261601'), ('NDC', '53002261603'),
    ('NDC', '53002261606'), ('NDC', '53002268301'), ('NDC', '53002268303'), ('NDC', '53002268306'),
    ('NDC', '53002269201'), ('NDC', '53002269203'), ('NDC', '53002269206'), ('NDC', '53002272201'),
    ('NDC', '53002272203'), ('NDC', '53002272206'), ('NDC', '53002356701'), ('NDC', '53002356703'),
    ('NDC', '53002356706'), ('NDC', '53002371101'), ('NDC', '53002371103'), ('NDC', '53002371106'),
    ('NDC', '59651002987'), ('NDC', '59651002988'), ('NDC', '59651003028'), ('NDC', '59651003085'),
    ('NDC', '59651003087'), ('NDC', '59651003088'), ('NDC', '59651050488'), ('NDC', '59762159905'),
    ('NDC', '60219103107'), ('NDC', '60219153106'), ('NDC', '60219155406'), ('NDC', '63187045828'),
    ('NDC', '63187074828'), ('NDC', '63187075428'), ('NDC', '63187088928'), ('NDC', '63187089028'),
    ('NDC', '63187091128'), ('NDC', '63629193101'), ('NDC', '63629233301'), ('NDC', '63629233501'),
    ('NDC', '63629233601'), ('NDC', '63629234301'), ('NDC', '63629234401'), ('NDC', '63629234501'),
    ('NDC', '63629234901'), ('NDC', '63629235001'), ('NDC', '63629235101'), ('NDC', '63629244901'),
    ('NDC', '63629874601'), ('NDC', '63629875101'), ('NDC', '65162055815'), ('NDC', '65862077628'),
    ('NDC', '65862077685'), ('NDC', '65862077686'), ('NDC', '65862077687'), ('NDC', '65862077688'),
    ('NDC', '65862077692'), ('NDC', '65862077728'), ('NDC', '65862077785'), ('NDC', '65862077786'),
    ('NDC', '65862077787'), ('NDC', '65862077788'), ('NDC', '65862077792'), ('NDC', '65862077828'),
    ('NDC', '65862077885'), ('NDC', '65862077886'), ('NDC', '65862077887'), ('NDC', '65862077888'),
    ('NDC', '65862077892'), ('NDC', '65862084888'), ('NDC', '65862084892'), ('NDC', '65862084988'),
    ('NDC', '65862084992'), ('NDC', '65862086495'), ('NDC', '65862086583'), ('NDC', '65862086695'),
    ('NDC', '65862088688'), ('NDC', '65862088692'), ('NDC', '65862088788'), ('NDC', '65862088792'),
    ('NDC', '65862089788'), ('NDC', '65862089792'), ('NDC', '65862089888'), ('NDC', '65862089892'),
    ('NDC', '65862089988'), ('NDC', '65862089992'), ('NDC', '65862092528'), ('NDC', '65862092585'),
    ('NDC', '65862092586'), ('NDC', '65862092587'), ('NDC', '65862092588'), ('NDC', '65862092592'),
    ('NDC', '65862092658'), ('NDC', '65862092687'), ('NDC', '65862092688'), ('NDC', '65862092697'),
    ('NDC', '65862093458'), ('NDC', '65862093487'), ('NDC', '65862093488'), ('NDC', '65862093554'),
    ('NDC', '65862093574'), ('NDC', '65862093954'), ('NDC', '65862093988'), ('NDC', '65862094058'),
    ('NDC', '65862094088'), ('NDC', '65862094158'), ('NDC', '65862094188'), ('NDC', '67296095201'),
    ('NDC', '67296115901'), ('NDC', '67296165201'), ('NDC', '67296193802'), ('NDC', '68180027573'),
    ('NDC', '68180073973'), ('NDC', '68180083713'), ('NDC', '68180083773'), ('NDC', '68180083813'),
    ('NDC', '68180083873'), ('NDC', '68180084013'), ('NDC', '68180084073'), ('NDC', '68180084313'),
    ('NDC', '68180084413'), ('NDC', '68180084473'), ('NDC', '68180084613'), ('NDC', '68180084813'),
    ('NDC', '68180085413'), ('NDC', '68180085473'), ('NDC', '68180085713'), ('NDC', '68180085773'),
    ('NDC', '68180086012'), ('NDC', '68180086413'), ('NDC', '68180086473'), ('NDC', '68180086573'),
    ('NDC', '68180086613'), ('NDC', '68180086673'), ('NDC', '68180086873'), ('NDC', '68180087313'),
    ('NDC', '68180087373'), ('NDC', '68180087513'), ('NDC', '68180087573'), ('NDC', '68180087613'),
    ('NDC', '68180087673'), ('NDC', '68180087713'), ('NDC', '68180087773'), ('NDC', '68180088213'),
    ('NDC', '68180088613'), ('NDC', '68180088673'), ('NDC', '68180089113'), ('NDC', '68180089173'),
    ('NDC', '68180089213'), ('NDC', '68180089273'), ('NDC', '68180089313'), ('NDC', '68180089373'),
    ('NDC', '68180089413'), ('NDC', '68180089473'), ('NDC', '68180090213'), ('NDC', '68180090273'),
    ('NDC', '68180090313'), ('NDC', '68180090373'), ('NDC', '68180090413'), ('NDC', '68180090473'),
    ('NDC', '68180091113'), ('NDC', '68180091173'), ('NDC', '68462013281'), ('NDC', '68462030329'),
    ('NDC', '68462030529'), ('NDC', '68462030929'), ('NDC', '68462031629'), ('NDC', '68462031829'),
    ('NDC', '68462037629'), ('NDC', '68462038829'), ('NDC', '68462039429'), ('NDC', '68462041929'),
    ('NDC', '68462050329'), ('NDC', '68462050481'), ('NDC', '68462055629'), ('NDC', '68462056529'),
    ('NDC', '68462063729'), ('NDC', '68462064693'), ('NDC', '68462065629'), ('NDC', '68462065690'),
    ('NDC', '68462065729'), ('NDC', '68462065790'), ('NDC', '68462067295'), ('NDC', '68462071929'),
    ('NDC', '68462072029'), ('NDC', '68462073129'), ('NDC', '68462073329'), ('NDC', '68462084929'),
    ('NDC', '68462085229'), ('NDC', '68788632502'), ('NDC', '68788683202'), ('NDC', '68788742902'),
    ('NDC', '68788789402'), ('NDC', '68788811302'), ('NDC', '68788844202'), ('NDC', '69238103107'),
    ('NDC', '69238153106'), ('NDC', '69238155106'), ('NDC', '69238155406'), ('NDC', '69238158103'),
    ('NDC', '69238158203'), ('NDC', '69238158306'), ('NDC', '69238160706'), ('NDC', '69238168603'),
    ('NDC', '70518084200'), ('NDC', '70518421100'), ('NDC', '70700010185'), ('NDC', '70700011385'),
    ('NDC', '70700011485'), ('NDC', '70700011585'), ('NDC', '70700011685'), ('NDC', '70700011787'),
    ('NDC', '70700011885'), ('NDC', '70700011985'), ('NDC', '70700012085'), ('NDC', '70700012185'),
    ('NDC', '70700012285'), ('NDC', '70700012387'), ('NDC', '70700012487'), ('NDC', '70700015285'),
    ('NDC', '70700020693'), ('NDC', '70700020793'), ('NDC', '70700020888'), ('NDC', '71205014428'),
    ('NDC', '71205017028'), ('NDC', '71205019128'), ('NDC', '71205028728'), ('NDC', '71205052628'),
    ('NDC', '71205068528'), ('NDC', '71205074628'), ('NDC', '71205080328'), ('NDC', '71225013001'),
    ('NDC', '72189021528'), ('NDC', '72789043479'), ('NDC', '72789043579'), ('NDC', '72789043979'),
    ('NDC', '72789045079'), ('NDC', '75834011529'), ('NDC', '75834011584'), ('NDC', '75834011629'),
    ('NDC', '75834011684'), ('NDC', '75834012929'), ('NDC', '75834012990'), ('NDC', '75834013029'),
    ('NDC', '75834013090'), ('NDC', '75854060202'), ('NDC', '75854060203'), ('NDC', '75854060228'),
    ('NDC', '75907007432'), ('NDC', '75907007532'), ('NDC', '75907007855'), ('NDC', '75907007955'),
    ('NDC', '75907008128'), ('NDC', '75907008162'), ('NDC', '75907008228'), ('NDC', '75907008262'),
    ('NDC', '75907008321'), ('NDC', '75907008363'), ('NDC', '75907008421'), ('NDC', '75907008463'),
    ('NDC', '75907008528'), ('NDC', '75907008532'), ('NDC', '75907008628'), ('NDC', '75907008632'),
    ('NDC', '75907008728'), ('NDC', '75907008762'), ('NDC', '75907008955'), ('NDC', '75907009055'),
    ('NDC', '75907009128'), ('NDC', '75907009162'), ('NDC', '79929000307'), ('NDC', '79929000407'),
    ('NDC', '79929000507'), ('NDC', '79929000607'), ('NDC', '79929000707'), ('NDC', '79929000807'),
    ('NDC', '79929000907'), ('NDC', '79929001507'), ('NDC', '79929001907'), ('NDC', '79929002007'),
    ('NDC', '82804009628'), ('NDC', '82804015828'), ('NDC', '82804017221'), ('NDC', '82804017528')
),
patch (system, code) AS (
  VALUES
    ('ICD10CM', 'Z30.016'), ('ICD10CM', 'Z30.45'),
    ('HCPCS', 'J7304'),
    ('NDC', '00378334032'), ('NDC', '00378334053'), ('NDC', '42291093003'), ('NDC', '50090168300'),
    ('NDC', '65162035803'), ('NDC', '69238152103'), ('NDC', '70710119003'), ('NDC', '70771177703'),
    ('NDC', '71671010001'), ('NDC', '71671010003'), ('NDC', '72162222001')
),
vaginal_ring (system, code) AS (
  VALUES
    ('ICD10CM', 'Z30.015'), ('ICD10CM', 'Z30.44'),
    ('HCPCS', 'J7294'), ('HCPCS', 'J7295'),
    ('NDC', '00052027303'), ('NDC', '00093767902'), ('NDC', '16714002903'), ('NDC', '42291047803'),
    ('NDC', '50090100800'), ('NDC', '50090561100'), ('NDC', '50261031301'), ('NDC', '59212014603'),
    ('NDC', '65162046935'), ('NDC', '66993060536'), ('NDC', '68308075201'), ('NDC', '78206014603')
),
-- Provision of an IUD or implant. The surveillance and complication codes above are not in this list.
long_acting_reversible_contraception (system, code) AS (
  VALUES
    ('ICD10CM', 'Z30.014'), ('ICD10CM', 'Z30.017'), ('ICD10CM', 'Z30.430'), ('ICD10CM', 'Z30.433'),
    ('ICD10PCS', '0JHD0HZ'), ('ICD10PCS', '0JHD3HZ'), ('ICD10PCS', '0JHF0HZ'), ('ICD10PCS', '0JHF3HZ'),
    ('ICD10PCS', '0JHG0HZ'), ('ICD10PCS', '0JHG3HZ'), ('ICD10PCS', '0JHH0HZ'), ('ICD10PCS', '0JHH3HZ'),
    ('ICD10PCS', '0UH90HZ'), ('ICD10PCS', '0UH97HZ'), ('ICD10PCS', '0UH98HZ'), ('ICD10PCS', '0UHC7HZ'),
    ('ICD10PCS', '0UHC8HZ'),
    ('CPT', '11981'), ('CPT', '11983'), ('CPT', '58300'),
    ('HCPCS', 'J7296'), ('HCPCS', 'J7297'), ('HCPCS', 'J7298'), ('HCPCS', 'J7300'), ('HCPCS', 'J7301'),
    ('HCPCS', 'J7306'), ('HCPCS', 'J7307'), ('HCPCS', 'S4981'), ('HCPCS', 'S4989'),
    ('NDC', '00023585801'), ('NDC', '00052433001'), ('NDC', '50419042101'), ('NDC', '50419042201'),
    ('NDC', '50419042208'), ('NDC', '50419042271'), ('NDC', '50419042301'), ('NDC', '50419042308'),
    ('NDC', '50419042401'), ('NDC', '50419042408'), ('NDC', '50419042471'), ('NDC', '59365512801'),
    ('NDC', '78206014501')
),
code_list AS (
  SELECT 'Live birth' AS list, system, code FROM live_birth
  UNION ALL
  SELECT 'Pregnancy without a live birth' AS list, system, code FROM pregnancy_without_a_live_birth
  UNION ALL
  SELECT 'Sterilization' AS list, system, code FROM sterilization
  UNION ALL
  SELECT 'IUD' AS list, system, code FROM iud
  UNION ALL
  SELECT 'Implant' AS list, system, code FROM implant
  UNION ALL
  SELECT 'Injectable' AS list, system, code FROM injectable
  UNION ALL
  SELECT 'Oral pill' AS list, system, code FROM oral_pill
  UNION ALL
  SELECT 'Patch' AS list, system, code FROM patch
  UNION ALL
  SELECT 'Vaginal ring' AS list, system, code FROM vaginal_ring
  UNION ALL
  SELECT 'Long-acting reversible contraception' AS list, system, code FROM long_acting_reversible_contraception
),

-- ---- Reading claims ----

measurement_period AS (
  SELECT CAST(:measurement_period_start AS DATE) AS first_day, CAST(:measurement_period_end AS DATE) AS last_day
),
-- Paid, pending and denied claims all count. Claims that were cancelled or entered in error do not.
claims AS (
  SELECT claim_id, patient_id,
         CAST(SUBSTRING(billable_start FROM 1 FOR 10) AS DATE) AS billable_start,
         CAST(SUBSTRING(billable_end FROM 1 FOR 10) AS DATE) AS billable_end
  FROM claim
  WHERE status = 'active' AND claim_use = 'claim'
),
-- The dates of the procedure or line itself, as recorded. A diagnosis has none.
service_dates AS (
  SELECT claim_id, field, system, code,
         CAST(SUBSTRING(service_start FROM 1 FOR 10) AS DATE) AS service_start,
         CAST(SUBSTRING(service_end FROM 1 FOR 10) AS DATE) AS service_end
  FROM claim_service
),
first_line_day AS (
  SELECT claim_id, MIN(service_start) AS first_day
  FROM service_dates
  WHERE field = 'line'
  GROUP BY claim_id
),
-- A code without a date of its own has the dates of the whole claim.
all_services AS (
  SELECT c.patient_id, c.claim_id, s.system, s.code,
         s.service_start IS NOT NULL AS is_dated,
         CASE WHEN s.service_start IS NOT NULL THEN s.service_start
              ELSE COALESCE(c.billable_start, l.first_day)
         END AS first_day,
         CASE WHEN s.service_start IS NOT NULL THEN s.service_end ELSE c.billable_end END AS recorded_end
  FROM claims c
  JOIN service_dates s ON s.claim_id = c.claim_id
  LEFT JOIN first_line_day l ON l.claim_id = c.claim_id
),
-- One row for each code that is in a list. Without an end, or with one before the start, the
-- service is one day long.
listed_services AS (
  SELECT s.patient_id, s.claim_id, l.list, s.is_dated, s.first_day,
         CASE WHEN s.recorded_end > s.first_day THEN s.recorded_end ELSE s.first_day END AS last_day
  FROM all_services s
  JOIN code_system y ON y.url = s.system
  JOIN code_list l ON l.system = y.name AND l.code = s.code
),

-- ---- Delivery dates ----

-- A delivery procedure that falls on one known day gives the delivery date. Without one, the first
-- day of any live birth code on the claim is used.
-- The CQL first keeps the claims with a service that starts in the year. The two steps after this
-- one keep only dates in the year, which gives the same births.
live_birth_claims AS (
  SELECT patient_id, claim_id,
         MIN(CASE WHEN is_dated AND first_day = last_day THEN first_day END) AS procedure_date,
         COALESCE(MIN(CASE WHEN is_dated AND first_day = last_day THEN first_day END), MIN(first_day)) AS birth_date
  FROM listed_services
  WHERE list = 'Live birth'
  GROUP BY patient_id, claim_id
),
live_birth_dates AS (
  SELECT b.patient_id, b.birth_date
  FROM live_birth_claims b
  JOIN measurement_period m ON b.birth_date BETWEEN m.first_day AND m.last_day
),
delivery_procedure_dates AS (
  SELECT b.patient_id, b.procedure_date
  FROM live_birth_claims b
  JOIN measurement_period m ON b.procedure_date BETWEEN m.first_day AND m.last_day
),
-- Codes less than 180 days apart belong to one delivery. The date of the delivery procedure on any
-- of its claims is the delivery date. Without one, it is the first day of the earliest claim.
first_delivery AS (
  SELECT e.patient_id, COALESCE(MIN(p.procedure_date), e.earliest) AS delivered
  FROM (SELECT patient_id, MIN(birth_date) AS earliest FROM live_birth_dates GROUP BY patient_id) e
  LEFT JOIN delivery_procedure_dates p ON p.patient_id = e.patient_id
                                      AND p.procedure_date BETWEEN e.earliest AND e.earliest + 179
  GROUP BY e.patient_id, e.earliest
),
-- Live birth codes are repeated on later claims. A date 180 days or more after the first delivery
-- is a new one. A third could only fall in the last week of the year, where it would be excluded.
second_delivery AS (
  SELECT e.patient_id, COALESCE(MIN(p.procedure_date), e.earliest) AS delivered
  FROM (
    SELECT b.patient_id, MIN(b.birth_date) AS earliest
    FROM live_birth_dates b
    JOIN first_delivery f ON f.patient_id = b.patient_id AND b.birth_date >= f.delivered + 180
    GROUP BY b.patient_id
  ) e
  LEFT JOIN delivery_procedure_dates p ON p.patient_id = e.patient_id
                                      AND p.procedure_date BETWEEN e.earliest AND e.earliest + 179
  GROUP BY e.patient_id, e.earliest
),

-- ---- Enrollment ----

-- An ended span may be recorded as cancelled. A span without an end runs on.
coverage_spans AS (
  SELECT c.patient_id, c.first_day, GREATEST(c.first_day, COALESCE(c.recorded_end, m.last_day)) AS last_day
  FROM (
    SELECT patient_id,
           CAST(SUBSTRING(period_start FROM 1 FOR 10) AS DATE) AS first_day,
           CAST(SUBSTRING(period_end FROM 1 FOR 10) AS DATE) AS recorded_end
    FROM coverage
    WHERE status IN ('active', 'cancelled') AND period_start IS NOT NULL
  ) c
  CROSS JOIN measurement_period m
),
-- Spans that touch or overlap are joined. One that starts more than a day after every
-- earlier end begins a new span.
enrolled_spans AS (
  SELECT patient_id, MIN(first_day) AS first_day, MAX(last_day) AS last_day
  FROM (
    SELECT s.*, SUM(CASE WHEN first_day <= latest_end_before + 1 THEN 0 ELSE 1 END)
                  OVER (PARTITION BY patient_id ORDER BY first_day, last_day ROWS UNBOUNDED PRECEDING) AS span_number
    FROM (
      SELECT c.*, MAX(last_day) OVER (PARTITION BY patient_id ORDER BY first_day, last_day
                                      ROWS BETWEEN UNBOUNDED PRECEDING AND 1 PRECEDING) AS latest_end_before
      FROM coverage_spans c
    ) s
  ) numbered
  GROUP BY patient_id, span_number
),

-- ---- Deliveries ----

-- Every claim in the year belongs to a delivery: those from day 180 on to the second delivery if
-- there is one, and all others to the first.
live_births AS (
  SELECT f.patient_id, f.delivered, m.first_day AS episode_start,
         CASE WHEN s.delivered IS NULL THEN m.last_day ELSE f.delivered + 179 END AS episode_end
  FROM first_delivery f
  CROSS JOIN measurement_period m
  LEFT JOIN second_delivery s ON s.patient_id = f.patient_id
  UNION ALL
  SELECT s.patient_id, s.delivered, f.delivered + 180 AS episode_start, m.last_day AS episode_end
  FROM second_delivery s
  CROSS JOIN measurement_period m
  JOIN first_delivery f ON f.patient_id = s.patient_id
),
-- Deliveries of women who are 15 to 44 on the last day of the year. No gap in enrollment is allowed
-- from delivery to day 90, or to the end of the year if that comes first.
initial_population AS (
  SELECT b.*
  FROM live_births b
  JOIN patient p ON p.patient_id = b.patient_id
  CROSS JOIN measurement_period m
  WHERE p.gender = 'female'
    AND CAST(p.birth_date AS DATE) + INTERVAL '15 years' <= m.last_day
    AND CAST(p.birth_date AS DATE) + INTERVAL '45 years' > m.last_day
    AND EXISTS (
      SELECT 1 FROM enrolled_spans s
      WHERE s.patient_id = b.patient_id
        AND s.first_day <= b.delivered AND s.last_day >= LEAST(b.delivered + 90, m.last_day)
    )
),
denominator_exclusions AS (
  -- Deliveries in the last three months
  SELECT b.patient_id, b.delivered
  FROM initial_population b
  JOIN measurement_period m ON b.delivered > m.last_day - INTERVAL '3 months'
  UNION
  -- Deliveries that share their part of the year with a pregnancy that ended without a live birth
  SELECT b.patient_id, b.delivered
  FROM initial_population b
  JOIN listed_services s ON s.patient_id = b.patient_id
                        AND s.list = 'Pregnancy without a live birth'
                        AND s.first_day BETWEEN b.episode_start AND b.episode_end
),

-- ---- Contraception after delivery ----

rates (group_index, long_acting_only, days_after_delivery) AS (
  VALUES (0, FALSE, 3), (1, FALSE, 90), (2, TRUE, 3), (3, TRUE, 90)
),
-- The day of delivery is day 0. A code that has only its claim's dates counts when any day of the
-- claim is in the window, so that care given during the delivery stay is not lost.
numerators AS (
  SELECT DISTINCT r.group_index, b.patient_id, b.delivered
  FROM initial_population b
  CROSS JOIN rates r
  JOIN listed_services s ON s.patient_id = b.patient_id
                        AND s.first_day <= b.delivered + r.days_after_delivery
                        AND s.last_day >= b.delivered
  WHERE (r.long_acting_only AND s.list = 'Long-acting reversible contraception')
     OR (NOT r.long_acting_only
         AND s.list IN ('Sterilization', 'IUD', 'Implant', 'Injectable', 'Oral pill', 'Patch', 'Vaginal ring'))
)
SELECT b.patient_id,
       r.group_index,
       COUNT(*) AS initial_population,
       COUNT(*) AS denominator,
       COUNT(e.delivered) AS denominator_exclusion,
       -- A delivery that is excluded from the denominator is not counted in the numerator.
       SUM(CASE WHEN e.delivered IS NULL AND n.delivered IS NOT NULL THEN 1 ELSE 0 END) AS numerator
FROM initial_population b
CROSS JOIN rates r
LEFT JOIN denominator_exclusions e ON e.patient_id = b.patient_id AND e.delivered = b.delivered
LEFT JOIN numerators n ON n.patient_id = b.patient_id AND n.delivered = b.delivered AND n.group_index = r.group_index
GROUP BY b.patient_id, r.group_index
