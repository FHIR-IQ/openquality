/*
@name: FollowUpAfterPsychiatricHospitalization
@title: Follow-Up After Psychiatric Hospitalization
@description: Two rows for each patient with a discharge in the initial population: group 0 for visits within 7 days and group 1 for visits within 30 days. Each column counts discharges.
@version: 0.1.0
@status: draft
*/
-- @param: measurement_period_start dateTime First moment of the measurement period, UTC
-- @param: measurement_period_end dateTime Last moment of the measurement period, UTC
-- @relatedDependency: http://openquality.us/ViewDefinition/follow-up-after-psychiatric-hospitalization-patient as patient
-- @relatedDependency: http://openquality.us/ViewDefinition/follow-up-after-psychiatric-hospitalization-claim as claim
-- @relatedDependency: http://openquality.us/ViewDefinition/follow-up-after-psychiatric-hospitalization-claim_code as claim_code
-- @relatedDependency: http://openquality.us/ViewDefinition/follow-up-after-psychiatric-hospitalization-claim_line as claim_line
-- @relatedDependency: http://openquality.us/ViewDefinition/follow-up-after-psychiatric-hospitalization-claim_line_code as claim_line_code
-- @relatedDependency: http://openquality.us/ViewDefinition/follow-up-after-psychiatric-hospitalization-organization_identifier as organization_identifier
-- @relatedDependency: http://openquality.us/ViewDefinition/follow-up-after-psychiatric-hospitalization-coverage as coverage
-- @relatedDependency: http://openquality.us/ViewDefinition/follow-up-after-psychiatric-hospitalization-coverage_class as coverage_class

-- The logic starts at "Reading a claim", after the diagnosis codes. No published value set holds
-- them. They are the "Diagnosis Codes" tab of the CMS codebook, copied from the CQL.
WITH qualifying_diagnosis (code) AS (
  VALUES
  -- Mental illness
  ('F01.50'), ('F01.51'), ('F01.511'), ('F01.518'), ('F01.52'), ('F01.53'), ('F01.54'), ('F01.A0'), ('F01.A11'),
  ('F01.A18'), ('F01.A2'), ('F01.A3'), ('F01.A4'), ('F01.B0'), ('F01.B11'), ('F01.B18'), ('F01.B2'), ('F01.B3'),
  ('F01.B4'), ('F01.C0'), ('F01.C11'), ('F01.C18'), ('F01.C2'), ('F01.C3'), ('F01.C4'), ('F02.80'), ('F02.81'),
  ('F02.811'), ('F02.818'), ('F02.82'), ('F02.83'), ('F02.84'), ('F02.A0'), ('F02.A11'), ('F02.A18'), ('F02.A2'),
  ('F02.A3'), ('F02.A4'), ('F02.B0'), ('F02.B11'), ('F02.B18'), ('F02.B2'), ('F02.B3'), ('F02.B4'), ('F02.C0'),
  ('F02.C11'), ('F02.C18'), ('F02.C2'), ('F02.C3'), ('F02.C4'), ('F03.90'), ('F03.91'), ('F03.911'), ('F03.918'),
  ('F03.92'), ('F03.93'), ('F03.94'), ('F03.A0'), ('F03.A11'), ('F03.A18'), ('F03.A2'), ('F03.A3'), ('F03.A4'),
  ('F03.B0'), ('F03.B11'), ('F03.B18'), ('F03.B2'), ('F03.B3'), ('F03.B4'), ('F03.C0'), ('F03.C11'), ('F03.C18'),
  ('F03.C2'), ('F03.C3'), ('F03.C4'), ('F04'), ('F05'), ('F06.0'), ('F06.1'), ('F06.2'), ('F06.30'), ('F06.31'),
  ('F06.32'), ('F06.33'), ('F06.34'), ('F06.4'), ('F06.8'), ('F20.0'), ('F20.1'), ('F20.2'), ('F20.3'),
  ('F20.5'), ('F20.81'), ('F20.89'), ('F20.9'), ('F21'), ('F22'), ('F23'), ('F24'), ('F25.0'), ('F25.1'),
  ('F25.8'), ('F25.9'), ('F28'), ('F29'), ('F30.10'), ('F30.11'), ('F30.12'), ('F30.13'), ('F30.2'), ('F30.3'),
  ('F30.4'), ('F30.8'), ('F30.9'), ('F31.0'), ('F31.10'), ('F31.11'), ('F31.12'), ('F31.13'), ('F31.2'),
  ('F31.30'), ('F31.31'), ('F31.32'), ('F31.4'), ('F31.5'), ('F31.60'), ('F31.61'), ('F31.62'), ('F31.63'),
  ('F31.64'), ('F31.70'), ('F31.71'), ('F31.72'), ('F31.73'), ('F31.74'), ('F31.75'), ('F31.76'), ('F31.77'),
  ('F31.78'), ('F31.81'), ('F31.89'), ('F31.9'), ('F32.0'), ('F32.1'), ('F32.2'), ('F32.3'), ('F32.4'),
  ('F32.5'), ('F32.81'), ('F32.89'), ('F32.9'), ('F32.A'), ('F33.0'), ('F33.1'), ('F33.2'), ('F33.3'),
  ('F33.40'), ('F33.41'), ('F33.42'), ('F33.8'), ('F33.9'), ('F34.0'), ('F34.1'), ('F34.81'), ('F34.89'),
  ('F34.9'), ('F39'), ('F40.00'), ('F40.01'), ('F40.02'), ('F40.10'), ('F40.11'), ('F41.0'), ('F41.1'),
  ('F41.3'), ('F41.8'), ('F41.9'), ('F42.2'), ('F42.3'), ('F42.4'), ('F42.8'), ('F42.9'), ('F43.0'), ('F43.10'),
  ('F43.11'), ('F43.12'), ('F43.20'), ('F43.21'), ('F43.22'), ('F43.23'), ('F43.24'), ('F43.25'), ('F43.29'),
  ('F43.8'), ('F43.81'), ('F43.89'), ('F43.9'), ('F44.0'), ('F44.1'), ('F44.2'), ('F44.4'), ('F44.5'), ('F44.6'),
  ('F44.7'), ('F44.81'), ('F44.89'), ('F44.9'), ('F45.0'), ('F45.1'), ('F45.20'), ('F45.21'), ('F45.22'),
  ('F45.29'), ('F45.41'), ('F45.42'), ('F45.8'), ('F45.9'), ('F48.1'), ('F48.2'), ('F50.00'), ('F50.01'),
  ('F50.010'), ('F50.011'), ('F50.012'), ('F50.013'), ('F50.014'), ('F50.019'), ('F50.02'), ('F50.020'),
  ('F50.021'), ('F50.022'), ('F50.023'), ('F50.024'), ('F50.029'), ('F50.2'), ('F50.20'), ('F50.21'), ('F50.22'),
  ('F50.23'), ('F50.24'), ('F50.25'), ('F50.81'), ('F50.810'), ('F50.811'), ('F50.812'), ('F50.813'),
  ('F50.814'), ('F50.819'), ('F50.82'), ('F50.83'), ('F50.84'), ('F50.89'), ('F50.9'), ('F53'), ('F53.0'),
  ('F53.1'), ('F60.0'), ('F60.1'), ('F60.2'), ('F60.3'), ('F60.4'), ('F60.5'), ('F60.6'), ('F60.7'), ('F60.81'),
  ('F60.89'), ('F60.9'), ('F63.0'), ('F63.1'), ('F63.2'), ('F63.3'), ('F63.81'), ('F63.89'), ('F63.9'),
  ('F68.10'), ('F68.11'), ('F68.12'), ('F68.13'), ('F68.8'), ('F68.A'), ('F84.0'), ('F84.2'), ('F84.3'),
  ('F84.5'), ('F84.8'), ('F84.9'), ('F90.0'), ('F90.1'), ('F90.2'), ('F90.8'), ('F90.9'), ('F91.0'), ('F91.1'),
  ('F91.2'), ('F91.3'), ('F91.8'), ('F91.9'), ('F93.0'), ('F93.8'), ('F93.9'), ('F94.0'), ('F94.1'), ('F94.2'),
  ('F94.8'), ('F94.9'), ('F95.0'), ('F95.1'), ('F95.2'), ('F95.8'), ('F95.9'), ('G30.0'), ('G30.1'), ('G30.8'),
  ('G30.9'), ('G31.01'), ('G31.09'), ('G31.1'), ('G31.83'),
  -- Substance use disorder
  ('F10.10'), ('F10.120'), ('F10.121'), ('F10.129'), ('F10.130'), ('F10.131'), ('F10.132'), ('F10.139'),
  ('F10.14'), ('F10.150'), ('F10.151'), ('F10.159'), ('F10.180'), ('F10.181'), ('F10.182'), ('F10.188'),
  ('F10.19'), ('F10.20'), ('F10.220'), ('F10.221'), ('F10.229'), ('F10.230'), ('F10.231'), ('F10.232'),
  ('F10.239'), ('F10.24'), ('F10.250'), ('F10.251'), ('F10.259'), ('F10.26'), ('F10.27'), ('F10.280'),
  ('F10.281'), ('F10.282'), ('F10.288'), ('F10.29'), ('F11.10'), ('F11.120'), ('F11.121'), ('F11.122'),
  ('F11.129'), ('F11.14'), ('F11.150'), ('F11.151'), ('F11.159'), ('F11.181'), ('F11.182'), ('F11.188'),
  ('F11.19'), ('F11.20'), ('F11.220'), ('F11.221'), ('F11.222'), ('F11.229'), ('F11.23'), ('F11.24'),
  ('F11.250'), ('F11.251'), ('F11.259'), ('F11.281'), ('F11.282'), ('F11.288'), ('F11.29'), ('F12.10'),
  ('F12.120'), ('F12.121'), ('F12.122'), ('F12.129'), ('F12.150'), ('F12.151'), ('F12.159'), ('F12.180'),
  ('F12.188'), ('F12.19'), ('F12.20'), ('F12.220'), ('F12.221'), ('F12.222'), ('F12.229'), ('F12.23'),
  ('F12.250'), ('F12.251'), ('F12.259'), ('F12.280'), ('F12.288'), ('F12.29'), ('F12.93'), ('F13.10'),
  ('F13.120'), ('F13.121'), ('F13.129'), ('F13.14'), ('F13.150'), ('F13.151'), ('F13.159'), ('F13.180'),
  ('F13.181'), ('F13.182'), ('F13.188'), ('F13.19'), ('F13.20'), ('F13.220'), ('F13.221'), ('F13.229'),
  ('F13.230'), ('F13.231'), ('F13.232'), ('F13.239'), ('F13.24'), ('F13.250'), ('F13.251'), ('F13.259'),
  ('F13.26'), ('F13.27'), ('F13.280'), ('F13.281'), ('F13.282'), ('F13.288'), ('F13.29'), ('F14.10'),
  ('F14.120'), ('F14.121'), ('F14.122'), ('F14.129'), ('F14.13'), ('F14.14'), ('F14.150'), ('F14.151'),
  ('F14.159'), ('F14.180'), ('F14.181'), ('F14.182'), ('F14.188'), ('F14.19'), ('F14.20'), ('F14.220'),
  ('F14.221'), ('F14.222'), ('F14.229'), ('F14.23'), ('F14.24'), ('F14.250'), ('F14.251'), ('F14.259'),
  ('F14.280'), ('F14.281'), ('F14.282'), ('F14.288'), ('F14.29'), ('F15.10'), ('F15.120'), ('F15.121'),
  ('F15.122'), ('F15.129'), ('F15.13'), ('F15.14'), ('F15.150'), ('F15.151'), ('F15.159'), ('F15.180'),
  ('F15.181'), ('F15.182'), ('F15.188'), ('F15.19'), ('F15.20'), ('F15.220'), ('F15.221'), ('F15.222'),
  ('F15.229'), ('F15.23'), ('F15.24'), ('F15.250'), ('F15.251'), ('F15.259'), ('F15.280'), ('F15.281'),
  ('F15.282'), ('F15.288'), ('F15.29'), ('F16.10'), ('F16.120'), ('F16.121'), ('F16.122'), ('F16.129'),
  ('F16.14'), ('F16.150'), ('F16.151'), ('F16.159'), ('F16.180'), ('F16.183'), ('F16.188'), ('F16.19'),
  ('F16.20'), ('F16.220'), ('F16.221'), ('F16.229'), ('F16.24'), ('F16.250'), ('F16.251'), ('F16.259'),
  ('F16.280'), ('F16.283'), ('F16.288'), ('F16.29'), ('F18.10'), ('F18.120'), ('F18.121'), ('F18.129'),
  ('F18.14'), ('F18.150'), ('F18.151'), ('F18.159'), ('F18.17'), ('F18.180'), ('F18.188'), ('F18.19'),
  ('F18.20'), ('F18.220'), ('F18.221'), ('F18.229'), ('F18.24'), ('F18.250'), ('F18.251'), ('F18.259'),
  ('F18.27'), ('F18.280'), ('F18.288'), ('F18.29'), ('F19.10'), ('F19.120'), ('F19.121'), ('F19.122'),
  ('F19.129'), ('F19.14'), ('F19.150'), ('F19.151'), ('F19.159'), ('F19.16'), ('F19.17'), ('F19.180'),
  ('F19.181'), ('F19.182'), ('F19.188'), ('F19.19'), ('F19.20'), ('F19.220'), ('F19.221'), ('F19.222'),
  ('F19.229'), ('F19.230'), ('F19.231'), ('F19.232'), ('F19.239'), ('F19.24'), ('F19.250'), ('F19.251'),
  ('F19.259'), ('F19.26'), ('F19.27'), ('F19.280'), ('F19.281'), ('F19.282'), ('F19.288'), ('F19.29'),
  -- Intentional self-harm
  ('T14.91XA'), ('T14.91XD'), ('T14.91XS'), ('T36.0X2A'), ('T36.0X2D'), ('T36.0X2S'), ('T36.1X2A'), ('T36.1X2D'),
  ('T36.1X2S'), ('T36.2X2A'), ('T36.2X2D'), ('T36.2X2S'), ('T36.3X2A'), ('T36.3X2D'), ('T36.3X2S'), ('T36.4X2A'),
  ('T36.4X2D'), ('T36.4X2S'), ('T36.5X2A'), ('T36.5X2D'), ('T36.5X2S'), ('T36.6X2A'), ('T36.6X2D'), ('T36.6X2S'),
  ('T36.7X2A'), ('T36.7X2D'), ('T36.7X2S'), ('T36.8X2A'), ('T36.8X2D'), ('T36.8X2S'), ('T36.92XA'), ('T36.92XD'),
  ('T36.92XS'), ('T37.0X2A'), ('T37.0X2D'), ('T37.0X2S'), ('T37.1X2A'), ('T37.1X2D'), ('T37.1X2S'), ('T37.2X2A'),
  ('T37.2X2D'), ('T37.2X2S'), ('T37.3X2A'), ('T37.3X2D'), ('T37.3X2S'), ('T37.4X2A'), ('T37.4X2D'), ('T37.4X2S'),
  ('T37.5X2A'), ('T37.5X2D'), ('T37.5X2S'), ('T37.8X2A'), ('T37.8X2D'), ('T37.8X2S'), ('T37.92XA'), ('T37.92XD'),
  ('T37.92XS'), ('T38.0X2A'), ('T38.0X2D'), ('T38.0X2S'), ('T38.1X2A'), ('T38.1X2D'), ('T38.1X2S'), ('T38.2X2A'),
  ('T38.2X2D'), ('T38.2X2S'), ('T38.3X2A'), ('T38.3X2D'), ('T38.3X2S'), ('T38.4X2A'), ('T38.4X2D'), ('T38.4X2S'),
  ('T38.5X2A'), ('T38.5X2D'), ('T38.5X2S'), ('T38.6X2A'), ('T38.6X2D'), ('T38.6X2S'), ('T38.7X2A'), ('T38.7X2D'),
  ('T38.7X2S'), ('T38.802A'), ('T38.802D'), ('T38.802S'), ('T38.812A'), ('T38.812D'), ('T38.812S'), ('T38.892A'),
  ('T38.892D'), ('T38.892S'), ('T38.902A'), ('T38.902D'), ('T38.902S'), ('T38.992A'), ('T38.992D'), ('T38.992S'),
  ('T39.012A'), ('T39.012D'), ('T39.012S'), ('T39.092A'), ('T39.092D'), ('T39.092S'), ('T39.1X2A'), ('T39.1X2D'),
  ('T39.1X2S'), ('T39.2X2A'), ('T39.2X2D'), ('T39.2X2S'), ('T39.312A'), ('T39.312D'), ('T39.312S'), ('T39.392A'),
  ('T39.392D'), ('T39.392S'), ('T39.4X2A'), ('T39.4X2D'), ('T39.4X2S'), ('T39.8X2A'), ('T39.8X2D'), ('T39.8X2S'),
  ('T39.92XA'), ('T39.92XD'), ('T39.92XS'), ('T40.0X2A'), ('T40.0X2D'), ('T40.0X2S'), ('T40.1X2A'), ('T40.1X2D'),
  ('T40.1X2S'), ('T40.2X2A'), ('T40.2X2D'), ('T40.2X2S'), ('T40.3X2A'), ('T40.3X2D'), ('T40.3X2S'), ('T40.412A'),
  ('T40.412D'), ('T40.412S'), ('T40.422A'), ('T40.422D'), ('T40.422S'), ('T40.492A'), ('T40.492D'), ('T40.492S'),
  ('T40.5X2A'), ('T40.5X2D'), ('T40.5X2S'), ('T40.602A'), ('T40.602D'), ('T40.602S'), ('T40.692A'), ('T40.692D'),
  ('T40.692S'), ('T40.712A'), ('T40.712D'), ('T40.712S'), ('T40.722A'), ('T40.722D'), ('T40.722S'), ('T40.8X2A'),
  ('T40.8X2D'), ('T40.8X2S'), ('T40.902A'), ('T40.902D'), ('T40.902S'), ('T40.992A'), ('T40.992D'), ('T40.992S'),
  ('T41.0X2A'), ('T41.0X2D'), ('T41.0X2S'), ('T41.1X2A'), ('T41.1X2D'), ('T41.1X2S'), ('T41.202A'), ('T41.202D'),
  ('T41.202S'), ('T41.292A'), ('T41.292D'), ('T41.292S'), ('T41.3X2A'), ('T41.3X2D'), ('T41.3X2S'), ('T41.42XA'),
  ('T41.42XD'), ('T41.42XS'), ('T41.5X2A'), ('T41.5X2D'), ('T41.5X2S'), ('T42.0X2A'), ('T42.0X2D'), ('T42.0X2S'),
  ('T42.1X2A'), ('T42.1X2D'), ('T42.1X2S'), ('T42.2X2A'), ('T42.2X2D'), ('T42.2X2S'), ('T42.3X2A'), ('T42.3X2D'),
  ('T42.3X2S'), ('T42.4X2A'), ('T42.4X2D'), ('T42.4X2S'), ('T42.5X2A'), ('T42.5X2D'), ('T42.5X2S'), ('T42.6X2A'),
  ('T42.6X2D'), ('T42.6X2S'), ('T42.72XA'), ('T42.72XD'), ('T42.72XS'), ('T42.8X2A'), ('T42.8X2D'), ('T42.8X2S'),
  ('T43.012A'), ('T43.012D'), ('T43.012S'), ('T43.022A'), ('T43.022D'), ('T43.022S'), ('T43.1X2A'), ('T43.1X2D'),
  ('T43.1X2S'), ('T43.202A'), ('T43.202D'), ('T43.202S'), ('T43.212A'), ('T43.212D'), ('T43.212S'), ('T43.222A'),
  ('T43.222D'), ('T43.222S'), ('T43.292A'), ('T43.292D'), ('T43.292S'), ('T43.3X2A'), ('T43.3X2D'), ('T43.3X2S'),
  ('T43.4X2A'), ('T43.4X2D'), ('T43.4X2S'), ('T43.502A'), ('T43.502D'), ('T43.502S'), ('T43.592A'), ('T43.592D'),
  ('T43.592S'), ('T43.602A'), ('T43.602D'), ('T43.602S'), ('T43.612A'), ('T43.612D'), ('T43.612S'), ('T43.622A'),
  ('T43.622D'), ('T43.622S'), ('T43.632A'), ('T43.632D'), ('T43.632S'), ('T43.642A'), ('T43.642D'), ('T43.642S'),
  ('T43.652A'), ('T43.692A'), ('T43.692D'), ('T43.692S'), ('T43.8X2A'), ('T43.8X2D'), ('T43.8X2S'), ('T43.92XA'),
  ('T43.92XD'), ('T43.92XS'), ('T44.0X2A'), ('T44.0X2D'), ('T44.0X2S'), ('T44.1X2A'), ('T44.1X2D'), ('T44.1X2S'),
  ('T44.2X2A'), ('T44.2X2D'), ('T44.2X2S'), ('T44.3X2A'), ('T44.3X2D'), ('T44.3X2S'), ('T44.4X2A'), ('T44.4X2D'),
  ('T44.4X2S'), ('T44.5X2A'), ('T44.5X2D'), ('T44.5X2S'), ('T44.6X2A'), ('T44.6X2D'), ('T44.6X2S'), ('T44.7X2A'),
  ('T44.7X2D'), ('T44.7X2S'), ('T44.8X2A'), ('T44.8X2D'), ('T44.8X2S'), ('T44.902A'), ('T44.902D'), ('T44.902S'),
  ('T44.992A'), ('T44.992D'), ('T44.992S'), ('T45.0X2A'), ('T45.0X2D'), ('T45.0X2S'), ('T45.1X2A'), ('T45.1X2D'),
  ('T45.1X2S'), ('T45.2X2A'), ('T45.2X2D'), ('T45.2X2S'), ('T45.3X2A'), ('T45.3X2D'), ('T45.3X2S'), ('T45.4X2A'),
  ('T45.4X2D'), ('T45.4X2S'), ('T45.512A'), ('T45.512D'), ('T45.512S'), ('T45.522A'), ('T45.522D'), ('T45.522S'),
  ('T45.602A'), ('T45.602D'), ('T45.602S'), ('T45.612A'), ('T45.612D'), ('T45.612S'), ('T45.622A'), ('T45.622D'),
  ('T45.622S'), ('T45.692A'), ('T45.692D'), ('T45.692S'), ('T45.7X2A'), ('T45.7X2D'), ('T45.7X2S'), ('T45.8X2A'),
  ('T45.8X2D'), ('T45.8X2S'), ('T45.92XA'), ('T45.92XD'), ('T45.92XS'), ('T45.AX2A'), ('T45.AX2D'), ('T45.AX2S'),
  ('T46.0X2A'), ('T46.0X2D'), ('T46.0X2S'), ('T46.1X2A'), ('T46.1X2D'), ('T46.1X2S'), ('T46.2X2A'), ('T46.2X2D'),
  ('T46.2X2S'), ('T46.3X2A'), ('T46.3X2D'), ('T46.3X2S'), ('T46.4X2A'), ('T46.4X2D'), ('T46.4X2S'), ('T46.5X2A'),
  ('T46.5X2D'), ('T46.5X2S'), ('T46.6X2A'), ('T46.6X2D'), ('T46.6X2S'), ('T46.7X2A'), ('T46.7X2D'), ('T46.7X2S'),
  ('T46.8X2A'), ('T46.8X2D'), ('T46.8X2S'), ('T46.902A'), ('T46.902D'), ('T46.902S'), ('T46.992A'), ('T46.992D'),
  ('T46.992S'), ('T47.0X2A'), ('T47.0X2D'), ('T47.0X2S'), ('T47.1X2A'), ('T47.1X2D'), ('T47.1X2S'), ('T47.2X2A'),
  ('T47.2X2D'), ('T47.2X2S'), ('T47.3X2A'), ('T47.3X2D'), ('T47.3X2S'), ('T47.4X2A'), ('T47.4X2D'), ('T47.4X2S'),
  ('T47.5X2A'), ('T47.5X2D'), ('T47.5X2S'), ('T47.6X2A'), ('T47.6X2D'), ('T47.6X2S'), ('T47.7X2A'), ('T47.7X2D'),
  ('T47.7X2S'), ('T47.8X2A'), ('T47.8X2D'), ('T47.8X2S'), ('T47.92XA'), ('T47.92XD'), ('T47.92XS'), ('T48.0X2A'),
  ('T48.0X2D'), ('T48.0X2S'), ('T48.1X2A'), ('T48.1X2D'), ('T48.1X2S'), ('T48.202A'), ('T48.202D'), ('T48.202S'),
  ('T48.292A'), ('T48.292D'), ('T48.292S'), ('T48.3X2A'), ('T48.3X2D'), ('T48.3X2S'), ('T48.4X2A'), ('T48.4X2D'),
  ('T48.4X2S'), ('T48.5X2A'), ('T48.5X2D'), ('T48.5X2S'), ('T48.6X2A'), ('T48.6X2D'), ('T48.6X2S'), ('T48.902A'),
  ('T48.902D'), ('T48.902S'), ('T48.992A'), ('T48.992D'), ('T48.992S'), ('T49.0X2A'), ('T49.0X2D'), ('T49.0X2S'),
  ('T49.1X2A'), ('T49.1X2D'), ('T49.1X2S'), ('T49.2X2A'), ('T49.2X2D'), ('T49.2X2S'), ('T49.3X2A'), ('T49.3X2D'),
  ('T49.3X2S'), ('T49.4X2A'), ('T49.4X2D'), ('T49.4X2S'), ('T49.5X2A'), ('T49.5X2D'), ('T49.5X2S'), ('T49.6X2A'),
  ('T49.6X2D'), ('T49.6X2S'), ('T49.7X2A'), ('T49.7X2D'), ('T49.7X2S'), ('T49.8X2A'), ('T49.8X2D'), ('T49.8X2S'),
  ('T49.92XA'), ('T49.92XD'), ('T49.92XS'), ('T50.0X2A'), ('T50.0X2D'), ('T50.0X2S'), ('T50.1X2A'), ('T50.1X2D'),
  ('T50.1X2S'), ('T50.2X2A'), ('T50.2X2D'), ('T50.2X2S'), ('T50.3X2A'), ('T50.3X2D'), ('T50.3X2S'), ('T50.4X2A'),
  ('T50.4X2D'), ('T50.4X2S'), ('T50.5X2A'), ('T50.5X2D'), ('T50.5X2S'), ('T50.6X2A'), ('T50.6X2D'), ('T50.6X2S'),
  ('T50.7X2A'), ('T50.7X2D'), ('T50.7X2S'), ('T50.8X2A'), ('T50.8X2D'), ('T50.8X2S'), ('T50.902A'), ('T50.902D'),
  ('T50.902S'), ('T50.912A'), ('T50.912D'), ('T50.912S'), ('T50.992A'), ('T50.992D'), ('T50.992S'), ('T50.A12A'),
  ('T50.A12D'), ('T50.A12S'), ('T50.A22A'), ('T50.A22D'), ('T50.A22S'), ('T50.A92A'), ('T50.A92D'), ('T50.A92S'),
  ('T50.B12A'), ('T50.B12D'), ('T50.B12S'), ('T50.B92A'), ('T50.B92D'), ('T50.B92S'), ('T50.Z12A'), ('T50.Z12D'),
  ('T50.Z12S'), ('T50.Z92A'), ('T50.Z92D'), ('T50.Z92S'), ('T51.0X2A'), ('T51.0X2D'), ('T51.0X2S'), ('T51.1X2A'),
  ('T51.1X2D'), ('T51.1X2S'), ('T51.2X2A'), ('T51.2X2D'), ('T51.2X2S'), ('T51.3X2A'), ('T51.3X2D'), ('T51.3X2S'),
  ('T51.8X2A'), ('T51.8X2D'), ('T51.8X2S'), ('T51.92XA'), ('T51.92XD'), ('T51.92XS'), ('T52.0X2A'), ('T52.0X2D'),
  ('T52.0X2S'), ('T52.1X2A'), ('T52.1X2D'), ('T52.1X2S'), ('T52.2X2A'), ('T52.2X2D'), ('T52.2X2S'), ('T52.3X2A'),
  ('T52.3X2D'), ('T52.3X2S'), ('T52.4X2A'), ('T52.4X2D'), ('T52.4X2S'), ('T52.8X2A'), ('T52.8X2D'), ('T52.8X2S'),
  ('T52.92XA'), ('T52.92XD'), ('T52.92XS'), ('T53.0X2A'), ('T53.0X2D'), ('T53.0X2S'), ('T53.1X2A'), ('T53.1X2D'),
  ('T53.1X2S'), ('T53.2X2A'), ('T53.2X2D'), ('T53.2X2S'), ('T53.3X2A'), ('T53.3X2D'), ('T53.3X2S'), ('T53.4X2A'),
  ('T53.4X2D'), ('T53.4X2S'), ('T53.5X2A'), ('T53.5X2D'), ('T53.5X2S'), ('T53.6X2A'), ('T53.6X2D'), ('T53.6X2S'),
  ('T53.7X2A'), ('T53.7X2D'), ('T53.7X2S'), ('T53.92XA'), ('T53.92XD'), ('T53.92XS'), ('T54.0X2A'), ('T54.0X2D'),
  ('T54.0X2S'), ('T54.1X2A'), ('T54.1X2D'), ('T54.1X2S'), ('T54.2X2A'), ('T54.2X2D'), ('T54.2X2S'), ('T54.3X2A'),
  ('T54.3X2D'), ('T54.3X2S'), ('T54.92XA'), ('T54.92XD'), ('T54.92XS'), ('T55.0X2A'), ('T55.0X2D'), ('T55.0X2S'),
  ('T55.1X2A'), ('T55.1X2D'), ('T55.1X2S'), ('T56.0X2A'), ('T56.0X2D'), ('T56.0X2S'), ('T56.1X2A'), ('T56.1X2D'),
  ('T56.1X2S'), ('T56.2X2A'), ('T56.2X2D'), ('T56.2X2S'), ('T56.3X2A'), ('T56.3X2D'), ('T56.3X2S'), ('T56.4X2A'),
  ('T56.4X2D'), ('T56.4X2S'), ('T56.5X2A'), ('T56.5X2D'), ('T56.5X2S'), ('T56.6X2A'), ('T56.6X2D'), ('T56.6X2S'),
  ('T56.7X2A'), ('T56.7X2D'), ('T56.7X2S'), ('T56.812A'), ('T56.812D'), ('T56.812S'), ('T56.822A'), ('T56.822D'),
  ('T56.822S'), ('T56.892A'), ('T56.892D'), ('T56.892S'), ('T56.92XA'), ('T56.92XD'), ('T56.92XS'), ('T57.0X2A'),
  ('T57.0X2D'), ('T57.0X2S'), ('T57.1X2A'), ('T57.1X2D'), ('T57.1X2S'), ('T57.2X2A'), ('T57.2X2D'), ('T57.2X2S'),
  ('T57.3X2A'), ('T57.3X2D'), ('T57.3X2S'), ('T57.8X2A'), ('T57.8X2D'), ('T57.8X2S'), ('T57.92XA'), ('T57.92XD'),
  ('T57.92XS'), ('T58.02XA'), ('T58.02XD'), ('T58.02XS'), ('T58.12XA'), ('T58.12XD'), ('T58.12XS'), ('T58.2X2A'),
  ('T58.2X2D'), ('T58.2X2S'), ('T58.8X2A'), ('T58.8X2D'), ('T58.8X2S'), ('T58.92XA'), ('T58.92XD'), ('T58.92XS'),
  ('T59.0X2A'), ('T59.0X2D'), ('T59.0X2S'), ('T59.1X2A'), ('T59.1X2D'), ('T59.1X2S'), ('T59.2X2A'), ('T59.2X2D'),
  ('T59.2X2S'), ('T59.3X2A'), ('T59.3X2D'), ('T59.3X2S'), ('T59.4X2A'), ('T59.4X2D'), ('T59.4X2S'), ('T59.5X2A'),
  ('T59.5X2D'), ('T59.5X2S'), ('T59.6X2A'), ('T59.6X2D'), ('T59.6X2S'), ('T59.7X2A'), ('T59.7X2D'), ('T59.7X2S'),
  ('T59.812A'), ('T59.812D'), ('T59.812S'), ('T59.892A'), ('T59.892D'), ('T59.892S'), ('T59.92XA'), ('T59.92XD'),
  ('T59.92XS'), ('T60.0X2A'), ('T60.0X2D'), ('T60.0X2S'), ('T60.1X2A'), ('T60.1X2D'), ('T60.1X2S'), ('T60.2X2A'),
  ('T60.2X2D'), ('T60.2X2S'), ('T60.3X2A'), ('T60.3X2D'), ('T60.3X2S'), ('T60.4X2A'), ('T60.4X2D'), ('T60.4X2S'),
  ('T60.8X2A'), ('T60.8X2D'), ('T60.8X2S'), ('T60.92XA'), ('T60.92XD'), ('T60.92XS'), ('T61.02XA'), ('T61.02XD'),
  ('T61.02XS'), ('T61.12XA'), ('T61.12XD'), ('T61.12XS'), ('T61.772A'), ('T61.772D'), ('T61.772S'), ('T61.782A'),
  ('T61.782D'), ('T61.782S'), ('T61.8X2A'), ('T61.8X2D'), ('T61.8X2S'), ('T61.92XA'), ('T61.92XD'), ('T61.92XS'),
  ('T62.0X2A'), ('T62.0X2D'), ('T62.0X2S'), ('T62.1X2A'), ('T62.1X2D'), ('T62.1X2S'), ('T62.2X2A'), ('T62.2X2D'),
  ('T62.2X2S'), ('T62.8X2A'), ('T62.8X2D'), ('T62.8X2S'), ('T62.92XA'), ('T62.92XD'), ('T62.92XS'), ('T63.002A'),
  ('T63.002D'), ('T63.002S'), ('T63.012A'), ('T63.012D'), ('T63.012S'), ('T63.022A'), ('T63.022D'), ('T63.022S'),
  ('T63.032A'), ('T63.032D'), ('T63.032S'), ('T63.042A'), ('T63.042D'), ('T63.042S'), ('T63.062A'), ('T63.062D'),
  ('T63.062S'), ('T63.072A'), ('T63.072D'), ('T63.072S'), ('T63.082A'), ('T63.082D'), ('T63.082S'), ('T63.092A'),
  ('T63.092D'), ('T63.092S'), ('T63.112A'), ('T63.112D'), ('T63.112S'), ('T63.122A'), ('T63.122D'), ('T63.122S'),
  ('T63.192A'), ('T63.192D'), ('T63.192S'), ('T63.2X2A'), ('T63.2X2D'), ('T63.2X2S'), ('T63.302A'), ('T63.302D'),
  ('T63.302S'), ('T63.312A'), ('T63.312D'), ('T63.312S'), ('T63.322A'), ('T63.322D'), ('T63.322S'), ('T63.332A'),
  ('T63.332D'), ('T63.332S'), ('T63.392A'), ('T63.392D'), ('T63.392S'), ('T63.412A'), ('T63.412D'), ('T63.412S'),
  ('T63.422A'), ('T63.422D'), ('T63.422S'), ('T63.432A'), ('T63.432D'), ('T63.432S'), ('T63.442A'), ('T63.442D'),
  ('T63.442S'), ('T63.452A'), ('T63.452D'), ('T63.452S'), ('T63.462A'), ('T63.462D'), ('T63.462S'), ('T63.482A'),
  ('T63.482D'), ('T63.482S'), ('T63.512A'), ('T63.512D'), ('T63.512S'), ('T63.592A'), ('T63.592D'), ('T63.592S'),
  ('T63.612A'), ('T63.612D'), ('T63.612S'), ('T63.622A'), ('T63.622D'), ('T63.622S'), ('T63.632A'), ('T63.632D'),
  ('T63.632S'), ('T63.692A'), ('T63.692D'), ('T63.692S'), ('T63.712A'), ('T63.712D'), ('T63.712S'), ('T63.792A'),
  ('T63.792D'), ('T63.792S'), ('T63.812A'), ('T63.812D'), ('T63.812S'), ('T63.822A'), ('T63.822D'), ('T63.822S'),
  ('T63.832A'), ('T63.832D'), ('T63.832S'), ('T63.892A'), ('T63.892D'), ('T63.892S'), ('T63.92XA'), ('T63.92XD'),
  ('T63.92XS'), ('T64.02XA'), ('T64.02XD'), ('T64.02XS'), ('T64.82XA'), ('T64.82XD'), ('T64.82XS'), ('T65.0X2A'),
  ('T65.0X2D'), ('T65.0X2S'), ('T65.1X2A'), ('T65.1X2D'), ('T65.1X2S'), ('T65.212A'), ('T65.212D'), ('T65.212S'),
  ('T65.222A'), ('T65.222D'), ('T65.222S'), ('T65.292A'), ('T65.292D'), ('T65.292S'), ('T65.3X2A'), ('T65.3X2D'),
  ('T65.3X2S'), ('T65.4X2A'), ('T65.4X2D'), ('T65.4X2S'), ('T65.5X2A'), ('T65.5X2D'), ('T65.5X2S'), ('T65.6X2A'),
  ('T65.6X2D'), ('T65.6X2S'), ('T65.812A'), ('T65.812D'), ('T65.812S'), ('T65.822A'), ('T65.822D'), ('T65.822S'),
  ('T65.832A'), ('T65.832D'), ('T65.832S'), ('T65.892A'), ('T65.892D'), ('T65.892S'), ('T65.92XA'), ('T65.92XD'),
  ('T65.92XS'), ('T71.112A'), ('T71.112D'), ('T71.112S'), ('T71.122A'), ('T71.122D'), ('T71.122S'), ('T71.132A'),
  ('T71.132D'), ('T71.132S'), ('T71.152A'), ('T71.152D'), ('T71.152S'), ('T71.162A'), ('T71.162D'), ('T71.162S'),
  ('T71.192A'), ('T71.192D'), ('T71.192S'), ('T71.222A'), ('T71.222D'), ('T71.222S'), ('T71.232A'), ('T71.232D'),
  ('T71.232S')
),

-- ---- Reading a claim ----

-- What the codes on a claim say about it.
claim_kind AS (
  SELECT c.claim_id,
         BOOL_OR(c.field = 'type' AND c.system = 'http://terminology.hl7.org/CodeSystem/claim-type'
                 AND c.code = 'institutional') AS is_institutional,
         BOOL_OR(c.field = 'type' AND c.system = 'http://terminology.hl7.org/CodeSystem/claim-type'
                 AND c.code = 'professional') AS is_professional,
         BOOL_OR(c.field = 'subtype' AND c.system = 'http://hl7.org/fhir/us/carin-bb/CodeSystem/C4BBInstitutionalClaimSubType'
                 AND c.code = 'inpatient') AS is_inpatient,
         BOOL_OR(c.field = 'subtype' AND c.system = 'http://hl7.org/fhir/us/carin-bb/CodeSystem/C4BBInstitutionalClaimSubType'
                 AND c.code = 'outpatient') AS is_outpatient,
         BOOL_OR(c.field = 'principal_diagnosis' AND q.code IS NOT NULL) AS has_qualifying_principal_diagnosis,
         BOOL_OR(c.field = 'diagnosis' AND q.code IS NOT NULL) AS has_qualifying_diagnosis,
         BOOL_OR(c.field = 'discharge_status' AND c.system = 'https://www.nubc.org/CodeSystem/PatDischargeStatus'
                 AND c.code IS NOT NULL) AS has_discharge_status,
         -- 20 is died. 30 is still a patient, so that claim is not a discharge.
         BOOL_OR(c.field = 'discharge_status' AND c.system = 'https://www.nubc.org/CodeSystem/PatDischargeStatus'
                 AND c.code IN ('20', '30')) AS died_or_still_a_patient,
         BOOL_OR(c.field = 'discharge_status' AND c.system = 'https://www.nubc.org/CodeSystem/PatDischargeStatus'
                 AND c.code = '07') AS left_against_medical_advice
  FROM claim_code c
  LEFT JOIN qualifying_diagnosis q ON q.code = c.code AND c.system = 'http://hl7.org/fhir/sid/icd-10-cm'
  GROUP BY c.claim_id
),
-- Dates are kept as recorded. The admission period on the claim comes before the billing period.
active_claims AS (
  SELECT c.claim_id, c.patient_id, c.provider_id, c.provider_ccn, c.bill_type,
         CAST(SUBSTRING(COALESCE(c.admission_start, c.billable_start) FROM 1 FOR 10) AS DATE) AS admission_date,
         CAST(SUBSTRING(COALESCE(c.admission_end, c.billable_end) FROM 1 FOR 10) AS DATE) AS discharge_date,
         CAST(SUBSTRING(c.billable_start FROM 1 FOR 10) AS DATE) AS from_date,
         CAST(SUBSTRING(COALESCE(c.billable_end, c.billable_start) FROM 1 FOR 10) AS DATE) AS through_date
  FROM claim c
  WHERE c.status = 'active' AND c.claim_use = 'claim'
),
-- What the codes on a claim line say it is. HCPCS is written with http or, in CARIN Blue Button, with https.
line_kind AS (
  SELECT claim_id, line_number,
         BOOL_OR(field = 'service' AND system = 'http://www.ama-assn.org/go/cpt'
                 AND code IN ('90832', '90833', '90834', '90836', '90837', '90838', '90839', '90840', '90867',
                              '90868', '90869', '98960', '98961', '98962', '98966', '98967', '98968', '99202',
                              '99203', '99204', '99205', '99211', '99212', '99213', '99214', '99215', '99242',
                              '99243', '99244', '99245', '99341', '99342', '99344', '99345', '99347', '99348',
                              '99349', '99350', '99366', '99383', '99384', '99385', '99386', '99387', '99391',
                              '99392', '99393', '99394', '99395', '99396', '99397', '99401', '99402', '99403',
                              '99404', '99408', '99409', '99411', '99412', '99441', '99442', '99443', '99487',
                              '99490', '99492', '99493', '99495', '99496', '99510')) AS has_visit_cpt_in_any_setting,
         BOOL_OR(field = 'service' AND system IN ('http://www.cms.gov/Medicare/Coding/HCPCSReleaseCodeSets',
                                                  'https://www.cms.gov/Medicare/Coding/HCPCSReleaseCodeSets')
                 AND code IN ('G0155', 'G0177', 'G0396', 'G0397', 'G0409', 'G0410', 'G0411', 'G0443', 'G0463',
                              'G0466', 'G0467', 'G0469', 'G0470', 'G0511', 'G0512', 'H0001', 'H0002', 'H0004',
                              'H0005', 'H0007', 'H0016', 'H0022', 'H0031', 'H0034', 'H0035', 'H0036', 'H0037',
                              'H0039', 'H0040', 'H0046', 'H0047', 'H0050', 'H2000', 'H2001', 'H2010', 'H2011',
                              'H2012', 'H2013', 'H2014', 'H2015', 'H2016', 'H2017', 'H2018', 'H2019', 'H2020',
                              'H2036', 'S0201', 'S0220', 'S0221', 'S9475', 'S9480', 'S9484', 'S9485', 'T1006',
                              'T1007', 'T1012', 'T1015', 'T1040', 'T1041')) AS has_visit_hcpcs_in_any_setting,
         BOOL_OR(field = 'service' AND system = 'http://www.ama-assn.org/go/cpt'
                 AND code IN ('90791', '90792', '90845', '90847', '90849', '90853', '90863', '90870', '90875',
                              '90876', '99381', '99382', '99383', '99384', '99385', '99386', '99387')) AS has_visit_cpt_for_place_list_1,
         BOOL_OR(field = 'place' AND system = 'https://www.cms.gov/Medicare/Coding/place-of-service-codes/Place_of_Service_Code_Set'
                 AND code IN ('02', '03', '05', '07', '09', '10', '11', '12', '13', '14', '15', '16', '17', '18',
                              '19', '20', '22', '24', '33', '49', '50', '52', '53', '71', '72')) AS is_at_place_list_1,
         BOOL_OR(field = 'service' AND system = 'http://www.ama-assn.org/go/cpt'
                 AND code IN ('90791', '90792', '90832', '90833', '90834', '90836', '90837', '90838', '90839',
                              '90840', '90845', '90847', '90849', '90853', '90875', '90876')) AS has_visit_cpt_for_place_list_2,
         BOOL_OR(field = 'place' AND system = 'https://www.cms.gov/Medicare/Coding/place-of-service-codes/Place_of_Service_Code_Set'
                 AND code IN ('02', '03', '05', '07', '09', '10', '11', '12', '13', '14', '15', '16', '17', '18',
                              '19', '20', '22', '33', '49', '50', '52', '53', '57', '71', '72')) AS is_at_place_list_2,
         BOOL_OR(field = 'service' AND system = 'http://www.ama-assn.org/go/cpt'
                 AND code IN ('99221', '99222', '99223', '99231', '99232', '99233', '99238', '99239', '99252',
                              '99253', '99254', '99255')) AS has_visit_cpt_for_place_list_3,
         BOOL_OR(field = 'place' AND system = 'https://www.cms.gov/Medicare/Coding/place-of-service-codes/Place_of_Service_Code_Set'
                 AND code IN ('02', '52', '53')) AS is_at_place_list_3,
         BOOL_OR(field = 'service' AND system = 'http://www.ama-assn.org/go/cpt'
                 AND code IN ('90791', '90792', '90845', '90847', '90849', '90853', '90863', '90870', '90875',
                              '90876', '99221', '99222', '99223', '99231', '99232', '99233', '99238', '99239',
                              '99252', '99253', '99254', '99255', '99381', '99382', '99383', '99384', '99385',
                              '99386', '99387')) AS has_visit_cpt_for_outpatient_facility,
         BOOL_OR(field = 'revenue' AND system = 'https://www.nubc.org/CodeSystem/RevenueCodes'
                 AND code IN ('0510', '0513', '0515', '0516', '0517', '0519', '0520', '0521', '0522', '0523',
                              '0526', '0527', '0528', '0529', '0900', '0901', '0902', '0903', '0904', '0905',
                              '0906', '0907', '0911', '0912', '0913', '0914', '0915', '0916', '0917', '0919',
                              '0944', '0945', '0982', '0983')) AS has_visit_revenue,
         BOOL_OR(( field = 'service' AND system = 'http://www.ama-assn.org/go/cpt'
                   AND code IN ('99281', '99282', '99283', '99284', '99285') )
              OR ( field = 'revenue' AND system = 'https://www.nubc.org/CodeSystem/RevenueCodes'
                   AND code IN ('0450', '0451', '0452', '0456', '0459', '0981') )
              OR ( field = 'place' AND system = 'https://www.cms.gov/Medicare/Coding/place-of-service-codes/Place_of_Service_Code_Set'
                   AND code = '23' )) AS is_emergency,
         BOOL_OR(field = 'revenue' AND system = 'https://www.nubc.org/CodeSystem/RevenueCodes'
                 AND code IN ('0100', '0101', '0110', '0111', '0112', '0113', '0114', '0116', '0117', '0118',
                              '0119', '0120', '0121', '0122', '0123', '0124', '0126', '0127', '0128', '0129',
                              '0130', '0131', '0132', '0133', '0134', '0136', '0137', '0138', '0139', '0140',
                              '0141', '0142', '0143', '0144', '0146', '0147', '0148', '0149', '0150', '0151',
                              '0152', '0153', '0154', '0156', '0157', '0158', '0159', '0160', '0164', '0167',
                              '0169', '0170', '0171', '0172', '0173', '0174', '0179', '0190', '0191', '0192',
                              '0193', '0194', '0199', '0200', '0201', '0202', '0203', '0204', '0206', '0207',
                              '0208', '0209', '0210', '0211', '0212', '0213', '0214', '0219', '1000', '1001',
                              '1002')) AS has_room_and_board_revenue,
         BOOL_OR(( field = 'service' AND system = 'http://www.ama-assn.org/go/cpt'
                   AND code IN ('99377', '99378') )
              OR ( field = 'service' AND system IN ('http://www.cms.gov/Medicare/Coding/HCPCSReleaseCodeSets',
                                                    'https://www.cms.gov/Medicare/Coding/HCPCSReleaseCodeSets')
                   AND code IN ('G0182', 'G9473', 'G9474', 'G9475', 'G9476', 'G9477', 'G9478', 'G9479', 'Q5003',
                                'Q5004', 'Q5005', 'Q5006', 'Q5007', 'Q5008', 'Q5010', 'S9126', 'T2042', 'T2043',
                                'T2044', 'T2045', 'T2046') )
              OR ( field = 'revenue' AND system = 'https://www.nubc.org/CodeSystem/RevenueCodes'
                   AND code IN ('0115', '0125', '0135', '0145', '0155', '0235', '0650', '0651', '0652', '0655',
                                '0656', '0657', '0658', '0659') )) AS is_hospice
  FROM claim_line_code
  GROUP BY claim_id, line_number
),
-- The number is on the claim itself or on the Organization the claim points to.
certification_numbers AS (
  SELECT claim_id, provider_ccn AS number
  FROM active_claims
  UNION ALL
  SELECT c.claim_id, o.value
  FROM active_claims c
  JOIN organization_identifier o ON o.organization_id = c.provider_id
                                AND o.system = 'http://terminology.hl7.org/NamingSystem/CCN'
),
-- CMS names a psychiatric hospital by the last four digits of its certification number,
-- and a psychiatric unit by the letter in the third place.
inpatient_psychiatric_facility_claims AS (
  SELECT DISTINCT claim_id
  FROM certification_numbers
  WHERE LENGTH(number) = 6
    AND (SUBSTRING(number FROM 3) BETWEEN '4000' AND '4499' OR SUBSTRING(number FROM 3 FOR 1) IN ('S', 'M'))
),

-- ---- The discharge ----

psychiatric_discharges AS (
  SELECT c.claim_id, c.patient_id, c.admission_date, c.discharge_date, k.left_against_medical_advice,
         CAST(SUBSTRING(p.deceased_date FROM 1 FOR 10) AS DATE) AS date_of_death,
         -- The month of discharge and the month after it.
         CAST(DATE_TRUNC('month', c.discharge_date) AS DATE) AS enrollment_start,
         CAST(DATE_TRUNC('month', c.discharge_date) + INTERVAL '2 months' - INTERVAL '1 day' AS DATE) AS enrollment_end
  FROM active_claims c
  JOIN claim_kind k ON k.claim_id = c.claim_id
  JOIN inpatient_psychiatric_facility_claims f ON f.claim_id = c.claim_id
  JOIN patient p ON p.patient_id = c.patient_id
  WHERE k.is_institutional AND k.is_inpatient
    AND c.discharge_date BETWEEN CAST(:measurement_period_start AS DATE) AND CAST(:measurement_period_end AS DATE)
    AND k.has_qualifying_principal_diagnosis
    AND k.has_discharge_status AND NOT k.died_or_still_a_patient
    AND CAST(p.birth_date AS DATE) <= c.discharge_date - INTERVAL '6 years'
    AND c.discharge_date - c.admission_date < 180
),

-- ---- Medicare enrollment ----

-- Blue Button writes one Coverage for each part of Medicare and names the part in the plan class.
-- A part that has ended is 'cancelled' and still shows what the patient had.
enrolled_periods AS (
  SELECT v.patient_id, k.value AS part,
         CAST(SUBSTRING(v.period_start FROM 1 FOR 10) AS DATE) AS first_day,
         CAST(SUBSTRING(COALESCE(v.period_end, '9999-12-31') FROM 1 FOR 10) AS DATE) AS last_day
  FROM coverage v
  JOIN coverage_class k ON k.coverage_id = v.coverage_id
  WHERE v.status IN ('active', 'cancelled') AND v.period_start IS NOT NULL
    AND k.system = 'http://terminology.hl7.org/CodeSystem/coverage-class' AND k.code = 'plan'
),
-- A part covers both months when it covers the first day, and no period of it ends before the
-- last day without another one that covers the next day.
enrolled_throughout AS (
  SELECT d.claim_id, first.part
  FROM psychiatric_discharges d
  JOIN enrolled_periods first ON first.patient_id = d.patient_id
                             AND d.enrollment_start BETWEEN first.first_day AND first.last_day
  WHERE NOT EXISTS (
    SELECT 1 FROM enrolled_periods ending
    WHERE ending.patient_id = d.patient_id AND ending.part = first.part
      AND ending.last_day >= d.enrollment_start AND ending.last_day < d.enrollment_end
      AND NOT EXISTS (
        SELECT 1 FROM enrolled_periods next
        WHERE next.patient_id = d.patient_id AND next.part = first.part
          AND ending.last_day + 1 BETWEEN next.first_day AND next.last_day
      )
  )
),
-- Part C is a Medicare health plan, so its claims are not in the fee-for-service files.
in_a_health_plan AS (
  SELECT d.claim_id
  FROM psychiatric_discharges d
  JOIN enrolled_periods e ON e.patient_id = d.patient_id AND e.part = 'Part C'
  WHERE e.first_day <= d.enrollment_end AND e.last_day >= d.enrollment_start
),
initial_population AS (
  SELECT d.*
  FROM psychiatric_discharges d
  WHERE d.claim_id IN (SELECT claim_id FROM enrolled_throughout WHERE part = 'Part A')
    AND d.claim_id IN (SELECT claim_id FROM enrolled_throughout WHERE part = 'Part B')
    AND d.claim_id NOT IN (SELECT claim_id FROM in_a_health_plan)
),

-- ---- Exclusions ----

was_admitted_or_transferred AS (
  SELECT i.claim_id
  FROM initial_population i
  JOIN active_claims next ON next.patient_id = i.patient_id AND next.claim_id <> i.claim_id
  JOIN line_kind l ON l.claim_id = next.claim_id AND l.has_room_and_board_revenue
  WHERE next.admission_date - i.discharge_date BETWEEN 0 AND 30
),
-- Any hospice claim with a day in the measurement period.
-- One with an end and no start is taken to have begun earlier. One with no dates is not counted, because
-- nothing shows that it falls in the period. The CQL does count it.
used_hospice AS (
  SELECT c.patient_id
  FROM active_claims c
  WHERE COALESCE(c.from_date, DATE '0001-01-01') <= CAST(:measurement_period_end AS DATE)
    AND c.through_date >= CAST(:measurement_period_start AS DATE)
    AND ( c.bill_type IN ('0810', '0811', '0812', '0813', '0814', '0815', '0817', '0818', '0819', '081A', '081B',
                          '081C', '081D', '081E', '081F', '081G', '081H', '081I', '081J', '081K', '081M', '081O',
                          '081X', '081Y', '081Z', '0820', '0821', '0822', '0823', '0824', '0825', '0827', '0828',
                          '0829', '082A', '082B', '082C', '082D', '082E', '082F', '082G', '082H', '082I', '082J',
                          '082K', '082M', '082O', '082X', '082Y', '082Z')
          OR EXISTS (SELECT 1 FROM line_kind l WHERE l.claim_id = c.claim_id AND l.is_hospice) )
),
denominator_exclusions AS (
  SELECT claim_id
  FROM initial_population
  WHERE claim_id IN (SELECT claim_id FROM was_admitted_or_transferred)
     OR left_against_medical_advice
     -- Died during follow-up. Day 0 is the day of discharge.
     OR date_of_death - discharge_date BETWEEN 0 AND 30
     OR patient_id IN (SELECT patient_id FROM used_hospice)
),

-- ---- Follow-up visits ----

-- One emergency room code anywhere removes the whole claim.
follow_up_claims AS (
  SELECT c.claim_id, c.patient_id, c.from_date, k.is_institutional, k.is_professional,
         -- The second character of a type of bill is the kind of facility and the third is the kind of service.
         ( SUBSTRING(c.bill_type FROM 2 FOR 1) IN ('1', '2', '3', '4', '6', '9')
             AND SUBSTRING(c.bill_type FROM 3 FOR 1) IN ('2', '3') )
           OR SUBSTRING(c.bill_type FROM 2 FOR 1) IN ('7', '8') AS is_outpatient_facility_bill
  FROM active_claims c
  JOIN claim_kind k ON k.claim_id = c.claim_id
  WHERE (k.is_professional OR (k.is_institutional AND k.is_outpatient))
    AND k.has_qualifying_diagnosis
    AND NOT EXISTS (SELECT 1 FROM line_kind l WHERE l.claim_id = c.claim_id AND l.is_emergency)
),
outpatient_visits AS (
  SELECT c.patient_id,
         COALESCE(CAST(SUBSTRING(COALESCE(l.serviced_date, l.serviced_start) FROM 1 FOR 10) AS DATE), c.from_date) AS visit_date
  FROM follow_up_claims c
  JOIN claim_line l ON l.claim_id = c.claim_id
  JOIN line_kind k ON k.claim_id = l.claim_id AND k.line_number = l.line_number
  WHERE k.has_visit_cpt_in_any_setting
     OR k.has_visit_hcpcs_in_any_setting
     OR ( c.is_professional
          AND ( (k.has_visit_cpt_for_place_list_1 AND k.is_at_place_list_1)
             OR (k.has_visit_cpt_for_place_list_2 AND k.is_at_place_list_2)
             OR (k.has_visit_cpt_for_place_list_3 AND k.is_at_place_list_3) ) )
     OR ( c.is_institutional
          AND ( k.has_visit_revenue
             OR (k.has_visit_cpt_for_outpatient_facility AND c.is_outpatient_facility_bill) ) )
),
-- A visit on the day of discharge counts, as day 0.
first_follow_up AS (
  SELECT i.claim_id, MIN(v.visit_date - i.discharge_date) AS days_after_discharge
  FROM initial_population i
  JOIN outpatient_visits v ON v.patient_id = i.patient_id AND v.visit_date >= i.discharge_date
  GROUP BY i.claim_id
),

-- ---- The two rates ----

rate (group_index, max_days) AS (
  VALUES (0, 7), (1, 30)
)
SELECT i.patient_id,
       r.group_index,
       COUNT(*) AS initial_population,
       COUNT(*) AS denominator,
       COUNT(e.claim_id) AS denominator_exclusion,
       -- A discharge that is excluded from the denominator is not counted in the numerator.
       COUNT(CASE WHEN e.claim_id IS NULL AND f.days_after_discharge <= r.max_days THEN 1 END) AS numerator
FROM initial_population i
CROSS JOIN rate r
LEFT JOIN denominator_exclusions e ON e.claim_id = i.claim_id
LEFT JOIN first_follow_up f ON f.claim_id = i.claim_id
GROUP BY i.patient_id, r.group_index
