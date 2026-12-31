/*
@name: ContinuityAfterMedicallyManagedWithdrawal
@title: Continuity of Care After Medically Managed Withdrawal from Alcohol and/or Drugs
@description: Up to four rows for each patient with an episode in the initial population. Groups 0 and 1 are follow-up within 7 and 14 days for all episodes, and groups 2 and 3 the same for episodes with a stay. Each column counts episodes.
@version: 0.1.0
@status: draft
*/
-- @param: measurement_period_start dateTime First moment of the measurement period, UTC
-- @param: measurement_period_end dateTime Last moment of the measurement period, UTC
-- @relatedDependency: http://openquality.us/ViewDefinition/continuity-after-medically-managed-withdrawal-patient as patient
-- @relatedDependency: http://openquality.us/ViewDefinition/continuity-after-medically-managed-withdrawal-claim as claim
-- @relatedDependency: http://openquality.us/ViewDefinition/continuity-after-medically-managed-withdrawal-claim_code as claim_code
-- @relatedDependency: http://openquality.us/ViewDefinition/continuity-after-medically-managed-withdrawal-claim_diagnosis as claim_diagnosis
-- @relatedDependency: http://openquality.us/ViewDefinition/continuity-after-medically-managed-withdrawal-claim_procedure as claim_procedure
-- @relatedDependency: http://openquality.us/ViewDefinition/continuity-after-medically-managed-withdrawal-claim_line as claim_line
-- @relatedDependency: http://openquality.us/ViewDefinition/continuity-after-medically-managed-withdrawal-claim_line_code as claim_line_code
-- @relatedDependency: http://openquality.us/ViewDefinition/continuity-after-medically-managed-withdrawal-coverage as coverage

-- The logic starts at "Reading claims", after the two long code lists. No published value set holds
-- them. They are copied from the CQL, which has them from the steward's data dictionary.
WITH medication_for_substance_use_disorder (code) AS (
  -- National Drug Codes, with 11 digits and no hyphens.
  VALUES
  ('67296212303'), ('72189057960'), ('72189058060'), ('72189058090'), ('71335095001'), ('71335095002'),
  ('71335095003'), ('71335095004'), ('71335095005'), ('71335095006'), ('71335095007'), ('71335095008'),
  ('72888018230'), ('72888018290'), ('72888018330'), ('72888018390'), ('50742039730'), ('50742039830'),
  ('67296209603'), ('67296209609'), ('58118046008'), ('58118017608'), ('58118017708'), ('58118050208'),
  ('58118050108'), ('60687062665'), ('50268012815'), ('60687063765'), ('76420053430'), ('50268012915'),
  ('58118800508'), ('58118802008'), ('71335185800'), ('71335185801'), ('71335185802'), ('71335185803'),
  ('71335185804'), ('71335185805'), ('71335185806'), ('71335185807'), ('71335185808'), ('71335185809'),
  ('00121101830'), ('42858050103'), ('00054018813'), ('42858050203'), ('63629947501'), ('00121101930'),
  ('42858060103'), ('42858060203'), ('63629948301'), ('63629948201'), ('58284020801'), ('50090755900'),
  ('58284022801'), ('58284021601'), ('58284022401'), ('58284023201'), ('71335151401'), ('71335151402'),
  ('58284026401'), ('58284029601'), ('43598058030'), ('43598057930'), ('43598058130'), ('43598058230'),
  ('00054017613'), ('00228315303'), ('70518338900'), ('00228315403'), ('00904715404'), ('71335115400'),
  ('71335115401'), ('71335115402'), ('71335115403'), ('71335115404'), ('71335115405'), ('71335115406'),
  ('71335115407'), ('71335115408'), ('71335115409'), ('00228315503'), ('16729054910'), ('72162134503'),
  ('71335116300'), ('71335116301'), ('71335116302'), ('71335116303'), ('71335116304'), ('71335116305'),
  ('71335116306'), ('71335116307'), ('71335116308'), ('71335116309'), ('72162134403'), ('72162134603'),
  ('16729055010'), ('72162134703'), ('00228315603'), ('00904715504'), ('63629507400'), ('63629507401'),
  ('63629507402'), ('63629507403'), ('63629507404'), ('63629507405'), ('63629507406'), ('63629507407'),
  ('63629507408'), ('63629507409'), ('00904700906'), ('50268014515'), ('58118445908'), ('72189058260'),
  ('50268014415'), ('00904701006'), ('71335165301'), ('62756045964'), ('62756045983'), ('70518348700'),
  ('62756046064'), ('62756046083'), ('67296186203'), ('67296187703'), ('67296187709'), ('00054018913'),
  ('63629726901'), ('60687048121'), ('60687049221'), ('65162041503'), ('65162041509'), ('62756096964'),
  ('62756096983'), ('62756097064'), ('62756097083'), ('65162041603'), ('65162041609'), ('70518201400'),
  ('00378876593'), ('54123011430'), ('71335129601'), ('71335129602'), ('71335172001'), ('71335172002'),
  ('54123095730'), ('00378876693'), ('54123090730'), ('54123091430'), ('00054017713'), ('71335172500'),
  ('71335172501'), ('71335172502'), ('71335172503'), ('71335172504'), ('71335172505'), ('71335172506'),
  ('71335172507'), ('71335172508'), ('71335172509'), ('54123092930'), ('00121203630'), ('54123098630'),
  ('67296193301'), ('67296193309'), ('00378876793'), ('00121203830'), ('00378876893'), ('47781035703'),
  ('47781035503'), ('70518400100'), ('47781035603'), ('62175045232'), ('70518400200'), ('00406800503'),
  ('62175045832'), ('47781035803'), ('67296150603'), ('71335137800'), ('71335137801'), ('71335137802'),
  ('71335137803'), ('71335137804'), ('71335137805'), ('71335137806'), ('71335137807'), ('71335137808'),
  ('71335137809'), ('12496120203'), ('50742036530'), ('12496010001'), ('67296206303'), ('00406802003'),
  ('12496030001'), ('50742036430'), ('12496120403'), ('12496120803'), ('12496121203'), ('70518222600'),
  ('70518222602'), ('70518222603'), ('63629727001'), ('63629727002'), ('00228315309'), ('00378092377'),
  ('47781047374'), ('61786091102'), ('76519117002'), ('55154496204'), ('71335035303'), ('47781047574'),
  ('70518222604'), ('49349055402'), ('70518386200'), ('71335035302'), ('00378092405'), ('12496128302'),
  ('63629409201'), ('70518312900'), ('00228315573'), ('67046099430'), ('70518071101'), ('00228315473'),
  ('63629403402'), ('55154307504'), ('52440010014'), ('60429058733'), ('60429058630'), ('43063075306'),
  ('63629712507'), ('00781723864'), ('54868570702'), ('67046099730'), ('00093572056'), ('51862060830'),
  ('55700030230'), ('60846097103'), ('69189059101'), ('54569573902'), ('63629712601'), ('50090580500'),
  ('52427069203'), ('55154307604'), ('50383029493'), ('52427069803'), ('59385001430'), ('52427071203'),
  ('71335035305'), ('50090157100'), ('64725192404'), ('70518201401'), ('00781724964'), ('12496130602'),
  ('63629402801'), ('50383028793'), ('47781047274'), ('76519117004'), ('43063018407'), ('70518232700'),
  ('61786067802'), ('00093537956'), ('76519117003'), ('43063018430'), ('47781040074'), ('63629712603'),
  ('59385001630'), ('64725093003'), ('54569640800'), ('70518221600'), ('70518360300'), ('55154307500'),
  ('55700090130'), ('42291017430'), ('67046099130'), ('70518071100'), ('71335035307'), ('63629712506'),
  ('64725093004'), ('60846097003'), ('12496127802'), ('54569657800'), ('59385001230'), ('50383093093'),
  ('54868570701'), ('55700030330'), ('76519117005'), ('50383092493'), ('70518065202'), ('63629712609'),
  ('00781721664'), ('50090292400'), ('54569573900'), ('00378092305'), ('67046099230'), ('70518162500'),
  ('35356055630'), ('63629712602'), ('35356000430'), ('70518222601'), ('53217013830'), ('60505705305'),
  ('00093537856'), ('00228315509'), ('00228315673'), ('63629409202'), ('63629712501'), ('63629712503'),
  ('67046099930'), ('35356000407'), ('70518065201'), ('63629712508'), ('63629712607'), ('61786091202'),
  ('68308020830'), ('63629403404'), ('00093572156'), ('52125064902'), ('63629712604'), ('63629712605'),
  ('67046099830'), ('71335035301'), ('68071259203'), ('71335035306'), ('55154307600'), ('63629402802'),
  ('71335035304'), ('67046099530'), ('70518044200'), ('67046099030'), ('24555800503'), ('49349042102'),
  ('53217024630'), ('64725192403'), ('76519117001'), ('52427069403'), ('70518384400'), ('00228315609'),
  ('00406192409'), ('00378092493'), ('70518168400'), ('47781047474'), ('54569573901'), ('70518221700'),
  ('60429058730'), ('43063066706'), ('54868570704'), ('00781722764'), ('24555000203'), ('63629712502'),
  ('24555000803'), ('24555222203'), ('60429058633'), ('47781042574'), ('47781047174'), ('55154496200'),
  ('63629712504'), ('70518221800'), ('63629712608'), ('70518155700'), ('54868570700'), ('54569639900'),
  ('63629403401'), ('76519117000'), ('00228315409'), ('00378092393'), ('24555097003'), ('67046099630'),
  ('42291017530'), ('70518071102'), ('70518100700'), ('00228315373'), ('12496131002'), ('00406192303'),
  ('63629712606'), ('63629403403'), ('68308020230'), ('70518065200'), ('53217032801'), ('71335035308'),
  ('52125067802'), ('00406192309'), ('67046099330'), ('54868570703'), ('68071291503'), ('70518231100'),
  ('54868575000'), ('60505705405'), ('55700014730'), ('58118315608'), ('63629712505'), ('58284010014'),
  ('24555888803'), ('00406192403'), ('71335206201'), ('71335206202'), ('71335206203'), ('71335206204'),
  ('71335206205'), ('71335206206'), ('47335032608'), ('47335032618'), ('47335032683'), ('47335032688'),
  ('00904703604'), ('00406117001'), ('00406117003'), ('71335148001'), ('71335148002'), ('71335148003'),
  ('71335148004'), ('71335148005'), ('71335148006'), ('82804019930'), ('70518434400'), ('68094085361'),
  ('68094085362'), ('68094085366'), ('71335241901'), ('71335241902'), ('71335241903'), ('71335241904'),
  ('71335241905'), ('71335241906'), ('68094090930'), ('68094090950'), ('51224020630'), ('51224020650'),
  ('72162231101'), ('72162231103'), ('71335001401'), ('71335001402'), ('71335001403'), ('71335001404'),
  ('71335001405'), ('71335001406'), ('42291063230'), ('68071365403'), ('71335248101'), ('71335248001'),
  ('72162156601'), ('72162156603'), ('68084029121'), ('70518271800'), ('23155088601'), ('23155088603'),
  ('62135024230'), ('62135024260'), ('62135024290'), ('65757030001'), ('50090492500'), ('70518420600'),
  ('65757030101'), ('16729008101'), ('16729008110'), ('63629104601'), ('63629104701'), ('50090682000'),
  ('72162215403'), ('70518114601'), ('68071215603'), ('69189049901'), ('68788708402'), ('63629530405'),
  ('68788708403'), ('43063046915'), ('51285027501'), ('70518271801'), ('54868557400'), ('63629530401'),
  ('50090392900'), ('43063059115'), ('76519116005'), ('00555090202'), ('60505424208'), ('50090286600'),
  ('50090492600'), ('50090307600'), ('00185003930'), ('52125072702'), ('68788708401'), ('60505424209'),
  ('68071272103'), ('00185003901'), ('68788708406'), ('70518131200'), ('63629530402'), ('63629530404'),
  ('50436010501'), ('63629530403'), ('60505424201'), ('70518114600'), ('53217026130'), ('60505424203'),
  ('00555090201'), ('63459030042'), ('68788708409'), ('47781060730'), ('63629546601'), ('60429019601'),
  ('60429019630'), ('42794002808'), ('42794002908'), ('62135043130'), ('62135043190'), ('62135043230'),
  ('62135043290'), ('00603343228'), ('51285052302'), ('00603343219'), ('00054035625'), ('64980017101'),
  ('00378414001'), ('00054035613'), ('64980017103'), ('64980017201'), ('00093503501'), ('00378414005'),
  ('68151269400'), ('00603343319'), ('00603343328'), ('00093503601'), ('54868503402'), ('00054035725'),
  ('00603343321'), ('54868503400'), ('00378414105'), ('00378414101'), ('54868503401'), ('63629685401'),
  ('00054035713'), ('00603343221'), ('47781060701'), ('51285052402'), ('64980017203'), ('00904721304'),
  ('60687012125'), ('00378633380'), ('68382056901'), ('68382056905'), ('68382056906'), ('68382056910'),
  ('68382056916'), ('68382056928'), ('00615856039'), ('68462043511'), ('68462043518'), ('70771105700'),
  ('70771105701'), ('70771105703'), ('70771105705'), ('70771105708'), ('70771105709'), ('42291010418'),
  ('00456333001'), ('00093535286'), ('00258400060'), ('54868529300'), ('68151476000'), ('69189043701'),
  ('00456333063'), ('00456333060'), ('10135063632'), ('00378633305'), ('51079024106'), ('00093323940'),
  ('00093360040'), ('00093360140'), ('00093360240'), ('00093360340'), ('00093365640'), ('00093365740'),
  ('00093365840'), ('00093365940'), ('00143924605'), ('00409201232'), ('21695051510'), ('38779088703'),
  ('38779088704'), ('38779088705'), ('38779088706'), ('38779088708'), ('38779088800'), ('38779088801'),
  ('38779088803'), ('38779088805'), ('38779088806'), ('38779088809'), ('38779197102'), ('38779197105'),
  ('38779197108'), ('38779197109'), ('42023017905'), ('42858035340'), ('42858049340'), ('42858058640'),
  ('42858075040'), ('42858083940'), ('47781040604'), ('47781040704'), ('47781040804'), ('47781041904'),
  ('49452483401'), ('49452483402'), ('49452483403'), ('49452483405'), ('49452483406'), ('49452483501'),
  ('49452483502'), ('49452483503'), ('49452483504'), ('49452483505'), ('49452825301'), ('49452825302'),
  ('49452825303'), ('49452825304'), ('49452825305'), ('51552073701'), ('51552073702'), ('51552073704'),
  ('51552073705'), ('51552076501'), ('51552076503'), ('51552076506'), ('51552076509'), ('51927101200'),
  ('51927312100'), ('51927437700'), ('51927508600'), ('52372075101'), ('52372075102'), ('52372075103'),
  ('55390010010'), ('55700056804'), ('55700057904'), ('60505707505'), ('60505707605'), ('60505707705'),
  ('60505707805'), ('60505707905'), ('60966014404'), ('60966024403'), ('60966034402'), ('62991124301'),
  ('62991124302'), ('62991124303'), ('62991124304'), ('62991158301'), ('62991158302'), ('62991158303'),
  ('62991158306'), ('62991158307'), ('62991158308'), ('62991312501'), ('62991312502'), ('62991312503'),
  ('62991312504'), ('69238120202'), ('69238120302'), ('69238120402'), ('69238120502'), ('69238150502'),
  ('71052022110'), ('71052022120'), ('71052022150'), ('71052064825'), ('82393011503'), ('82393011504'),
  ('82393011505'), ('82393011507'), ('82393011508'), ('00395808319'), ('00395808335'), ('00395808362'),
  ('10695004305'), ('10695004310'), ('10695006014'), ('10695006017'), ('62991158304'), ('63275987401'),
  ('63275987402'), ('63275987404'), ('63275987409'), ('63275990101'), ('63275990102'), ('63275990103'),
  ('63275990104'), ('63275990105'), ('63275992201'), ('63275992202'), ('63275992203'), ('63275992204'),
  ('63275992205'), ('63275992207'), ('63275992209'), ('75839064801'), ('75839064810'), ('75839064825'),
  ('00517072505'), ('42023017910'), ('31722085030'), ('31722085130'), ('70518457000'), ('70518457100'),
  ('31722087030'), ('31722087130'), ('71335282801'), ('67296193303'), ('87441000101'), ('87441000201'),
  ('87441000301'), ('87441001101'), ('67296206306'), ('03215652130'), ('03215652230'), ('03215652330'),
  ('03215652430'), ('71335315200'), ('71335315201'), ('71335315202'), ('71335315203'), ('71335315204'),
  ('71335315205'), ('71335315206'), ('71335315207'), ('71335315208'), ('71335315209'), ('72162134500'),
  ('72162134502'), ('72162134504'), ('72162134505'), ('72162134506'), ('72162134507'), ('72162134508'),
  ('72162134509'), ('67296216401'), ('67296216406'), ('87441008201'), ('67296217303'), ('51407094830'),
  ('51407094930'), ('67296219101'), ('67296219106'), ('67877060630'), ('67877060684'), ('67877060690'),
  ('67877060730'), ('67877060784'), ('67877060790'), ('71335298100'), ('71335298101'), ('71335298102'),
  ('71335298103'), ('71335298104'), ('71335298105'), ('71335298106'), ('71335298107'), ('71335298108'),
  ('71335298109'), ('58118054908'), ('58118118808'), ('58118118908'), ('82111020130'), ('82111020230'),
  ('82111020330'), ('82111020430'), ('82111020530'), ('82111020630'), ('67296222801'), ('67296222803'),
  ('00406701203'), ('31722047930'), ('31722048030'), ('31722048130'), ('31722048230'), ('00406701803'),
  ('71335310401'), ('71335310402'), ('71335310403'), ('71335310404'), ('71335310405'), ('71335310406'),
  ('71335310407'), ('71335241907'), ('42291063260'), ('53401000831'), ('64850030001'), ('64850030030'),
  ('72162252901'), ('72162252903'), ('51407095901'), ('51407095930'), ('71335001407'), ('71610091931'),
  ('71335274301'), ('67046030603'), ('71335298701'), ('69238279401'), ('71335301101'), ('71335301201'),
  ('71610096431'), ('00615857939'), ('71335303901'), ('71335304001'), ('49884015401'), ('49884015301'),
  ('70518461600'), ('69452035325')
),
overdose (code) AS (
  -- ICD-10-CM
  VALUES
  ('T36.0X1A'), ('T36.0X4A'), ('T36.1X1A'), ('T36.1X4A'), ('T36.2X1A'), ('T36.2X4A'), ('T36.3X1A'), ('T36.3X4A'),
  ('T36.4X1A'), ('T36.4X4A'), ('T36.5X1A'), ('T36.5X4A'), ('T36.6X1A'), ('T36.6X4A'), ('T36.7X1A'), ('T36.7X4A'),
  ('T36.8X1A'), ('T36.8X4A'), ('T36.91XA'), ('T36.94XA'), ('T37.0X1A'), ('T37.0X4A'), ('T37.1X1A'), ('T37.1X4A'),
  ('T37.2X1A'), ('T37.2X4A'), ('T37.3X1A'), ('T37.3X4A'), ('T37.4X1A'), ('T37.4X4A'), ('T37.5X1A'), ('T37.5X4A'),
  ('T37.8X1A'), ('T37.8X4A'), ('T37.91XA'), ('T37.94XA'), ('T38.0X1A'), ('T38.0X4A'), ('T38.1X1A'), ('T38.1X4A'),
  ('T38.2X1A'), ('T38.2X4A'), ('T38.3X1A'), ('T38.3X4A'), ('T38.4X1A'), ('T38.4X4A'), ('T38.5X1A'), ('T38.5X4A'),
  ('T38.6X1A'), ('T38.6X4A'), ('T38.7X1A'), ('T38.7X4A'), ('T38.801A'), ('T38.804A'), ('T38.811A'), ('T38.814A'),
  ('T38.891A'), ('T38.894A'), ('T38.901A'), ('T38.904A'), ('T38.991A'), ('T38.994A'), ('T39.011A'), ('T39.014A'),
  ('T39.091A'), ('T39.094A'), ('T39.1X1A'), ('T39.1X4A'), ('T39.2X1A'), ('T39.2X4A'), ('T39.311A'), ('T39.314A'),
  ('T39.391A'), ('T39.394A'), ('T39.4X1A'), ('T39.4X4A'), ('T39.8X1A'), ('T39.8X4A'), ('T39.91XA'), ('T39.94XA'),
  ('T40.0X1A'), ('T40.0X4A'), ('T40.1X1A'), ('T40.1X4A'), ('T40.2X1A'), ('T40.2X4A'), ('T40.3X1A'), ('T40.3X4A'),
  ('T40.411A'), ('T40.414A'), ('T40.421A'), ('T40.424A'), ('T40.491A'), ('T40.494A'), ('T40.5X1A'), ('T40.5X4A'),
  ('T40.601A'), ('T40.604A'), ('T40.691A'), ('T40.694A'), ('T40.711A'), ('T40.714A'), ('T40.721A'), ('T40.724A'),
  ('T40.8X1A'), ('T40.8X4A'), ('T40.901A'), ('T40.904A'), ('T40.991A'), ('T40.994A'), ('T41.0X1A'), ('T41.0X4A'),
  ('T41.1X1A'), ('T41.1X4A'), ('T41.201A'), ('T41.204A'), ('T41.291A'), ('T41.294A'), ('T41.3X1A'), ('T41.3X4A'),
  ('T41.41XA'), ('T41.44XA'), ('T41.5X1A'), ('T41.5X4A'), ('T42.0X1A'), ('T42.0X4A'), ('T42.1X1A'), ('T42.1X4A'),
  ('T42.2X1A'), ('T42.2X4A'), ('T42.3X1A'), ('T42.3X4A'), ('T42.4X1A'), ('T42.4X4A'), ('T42.5X1A'), ('T42.5X4A'),
  ('T42.6X1A'), ('T42.6X4A'), ('T42.71XA'), ('T42.74XA'), ('T42.8X1A'), ('T42.8X4A'), ('T43.011A'), ('T43.014A'),
  ('T43.021A'), ('T43.024A'), ('T43.1X1A'), ('T43.1X4A'), ('T43.201A'), ('T43.204A'), ('T43.211A'), ('T43.214A'),
  ('T43.221A'), ('T43.224A'), ('T43.291A'), ('T43.294A'), ('T43.3X1A'), ('T43.3X4A'), ('T43.4X1A'), ('T43.4X4A'),
  ('T43.501A'), ('T43.504A'), ('T43.591A'), ('T43.594A'), ('T43.601A'), ('T43.604A'), ('T43.611A'), ('T43.614A'),
  ('T43.621A'), ('T43.624A'), ('T43.631A'), ('T43.634A'), ('T43.641A'), ('T43.644A'), ('T43.651A'), ('T43.654A'),
  ('T43.691A'), ('T43.694A'), ('T43.8X1A'), ('T43.8X4A'), ('T43.91XA'), ('T43.94XA'), ('T44.0X1A'), ('T44.0X4A'),
  ('T44.1X1A'), ('T44.1X4A'), ('T44.2X1A'), ('T44.2X4A'), ('T44.3X1A'), ('T44.3X4A'), ('T44.4X1A'), ('T44.4X4A'),
  ('T44.5X1A'), ('T44.5X4A'), ('T44.6X1A'), ('T44.6X4A'), ('T44.7X1A'), ('T44.7X4A'), ('T44.8X1A'), ('T44.8X4A'),
  ('T44.901A'), ('T44.904A'), ('T44.991A'), ('T44.994A'), ('T45.0X1A'), ('T45.0X4A'), ('T45.1X1A'), ('T45.1X4A'),
  ('T45.2X1A'), ('T45.2X4A'), ('T45.3X1A'), ('T45.3X4A'), ('T45.4X1A'), ('T45.4X4A'), ('T45.511A'), ('T45.514A'),
  ('T45.521A'), ('T45.524A'), ('T45.601A'), ('T45.604A'), ('T45.611A'), ('T45.614A'), ('T45.621A'), ('T45.624A'),
  ('T45.691A'), ('T45.694A'), ('T45.7X1A'), ('T45.7X4A'), ('T45.8X1A'), ('T45.8X4A'), ('T45.91XA'), ('T45.94XA'),
  ('T46.0X1A'), ('T46.0X4A'), ('T46.1X1A'), ('T46.1X4A'), ('T46.2X1A'), ('T46.2X4A'), ('T46.3X1A'), ('T46.3X4A'),
  ('T46.4X1A'), ('T46.4X4A'), ('T46.5X1A'), ('T46.5X4A'), ('T46.6X1A'), ('T46.6X4A'), ('T46.7X1A'), ('T46.7X4A'),
  ('T46.8X1A'), ('T46.8X4A'), ('T46.901A'), ('T46.904A'), ('T46.991A'), ('T46.994A'), ('T47.0X1A'), ('T47.0X4A'),
  ('T47.1X1A'), ('T47.1X4A'), ('T47.2X1A'), ('T47.2X4A'), ('T47.3X1A'), ('T47.3X4A'), ('T47.4X1A'), ('T47.4X4A'),
  ('T47.5X1A'), ('T47.5X4A'), ('T47.6X1A'), ('T47.6X4A'), ('T47.7X1A'), ('T47.7X4A'), ('T47.8X1A'), ('T47.8X4A'),
  ('T47.91XA'), ('T47.94XA'), ('T48.0X1A'), ('T48.0X4A'), ('T48.1X1A'), ('T48.1X4A'), ('T48.201A'), ('T48.204A'),
  ('T48.291A'), ('T48.294A'), ('T48.3X1A'), ('T48.3X4A'), ('T48.4X1A'), ('T48.4X4A'), ('T48.5X1A'), ('T48.5X4A'),
  ('T48.6X1A'), ('T48.6X4A'), ('T48.901A'), ('T48.904A'), ('T48.991A'), ('T48.994A'), ('T49.0X1A'), ('T49.0X4A'),
  ('T49.1X1A'), ('T49.1X4A'), ('T49.2X1A'), ('T49.2X4A'), ('T49.3X1A'), ('T49.3X4A'), ('T49.4X1A'), ('T49.4X4A'),
  ('T49.5X1A'), ('T49.5X4A'), ('T49.6X1A'), ('T49.6X4A'), ('T49.7X1A'), ('T49.7X4A'), ('T49.8X1A'), ('T49.8X4A'),
  ('T49.91XA'), ('T49.94XA'), ('T50.0X1A'), ('T50.0X4A'), ('T50.1X1A'), ('T50.1X4A'), ('T50.2X1A'), ('T50.2X4A'),
  ('T50.3X1A'), ('T50.3X4A'), ('T50.4X1A'), ('T50.4X4A'), ('T50.5X1A'), ('T50.5X4A'), ('T50.6X1A'), ('T50.6X4A'),
  ('T50.7X1A'), ('T50.7X4A'), ('T50.8X1A'), ('T50.8X4A'), ('T50.901A'), ('T50.904A'), ('T50.911A'), ('T50.914A'),
  ('T50.991A'), ('T50.994A'), ('T50.A11A'), ('T50.A14A'), ('T50.A21A'), ('T50.A24A'), ('T50.A91A'), ('T50.A94A'),
  ('T50.B11A'), ('T50.B14A'), ('T50.B91A'), ('T50.B94A'), ('T50.Z11A'), ('T50.Z14A'), ('T50.Z91A'), ('T50.Z94A')
),

-- ---- Reading claims ----

-- Dates are kept as recorded. A line without an end, or with one before the start, is one day long.
line AS (
  SELECT claim_id, line_number, first_day,
         CASE WHEN last_day > first_day THEN last_day ELSE first_day END AS last_day
  FROM (
    SELECT claim_id, line_number,
           CAST(SUBSTRING(COALESCE(serviced_date, serviced_start) FROM 1 FOR 10) AS DATE) AS first_day,
           CAST(SUBSTRING(serviced_end FROM 1 FOR 10) AS DATE) AS last_day
    FROM claim_line
  ) dated
),
-- Claims that were cancelled or entered in error do not count. A claim without a start date starts on
-- its first line.
claims AS (
  SELECT claim_id, patient_id, is_inpatient, is_pharmacy, first_day,
         CASE WHEN last_day > first_day THEN last_day ELSE first_day END AS last_day
  FROM (
    SELECT c.claim_id, c.patient_id,
           COALESCE(CAST(SUBSTRING(c.billable_start FROM 1 FOR 10) AS DATE),
                    (SELECT MIN(l.first_day) FROM line l WHERE l.claim_id = c.claim_id)) AS first_day,
           CAST(SUBSTRING(c.billable_end FROM 1 FOR 10) AS DATE) AS last_day,
           EXISTS (SELECT 1 FROM claim_code k
                   WHERE k.claim_id = c.claim_id AND k.field = 'subtype' AND k.code = 'inpatient'
                     AND k.system = 'http://hl7.org/fhir/us/carin-bb/CodeSystem/C4BBInstitutionalClaimSubType') AS is_inpatient,
           EXISTS (SELECT 1 FROM claim_code k
                   WHERE k.claim_id = c.claim_id AND k.field = 'type' AND k.code = 'pharmacy'
                     AND k.system = 'http://terminology.hl7.org/CodeSystem/claim-type') AS is_pharmacy
    FROM claim c
    WHERE c.status = 'active' AND c.claim_use = 'claim'
  ) dated
),
-- Every code on a line, and every procedure listed beside the lines. CARIN Blue Button writes the HCPCS
-- and ICD-10-PCS addresses with https. Both forms are accepted.
service_code AS (
  SELECT claim_id, line_number, field, procedure_date, code,
         system = 'http://www.ama-assn.org/go/cpt' AS is_cpt,
         system IN ('http://www.cms.gov/Medicare/Coding/HCPCSReleaseCodeSets',
                    'https://www.cms.gov/Medicare/Coding/HCPCSReleaseCodeSets') AS is_hcpcs,
         system IN ('http://www.cms.gov/Medicare/Coding/ICD10',
                    'https://www.cms.gov/Medicare/Coding/ICD10') AS is_icd10pcs,
         system = 'https://www.nubc.org/CodeSystem/RevenueCodes' AS is_revenue_code,
         system = 'http://hl7.org/fhir/sid/ndc' AS is_drug_code
  FROM (
    SELECT claim_id, line_number, field, NULL AS procedure_date, system, code FROM claim_line_code
    UNION ALL
    SELECT claim_id, NULL, 'procedure', procedure_date, system, code FROM claim_procedure
  ) coded
),
-- What each code says about its line or its claim.
service_kind AS (
  SELECT s.claim_id, s.line_number, s.field, s.procedure_date,
         s.field IN ('service', 'procedure')
           AND ( (s.is_icd10pcs AND s.code IN ('HZ2ZZZZ'))
              OR (s.is_hcpcs AND s.code IN ('H0008', 'H0009', 'H0010', 'H0011')) ) AS is_withdrawal_during_a_stay,
         s.field IN ('service', 'procedure')
           AND s.is_hcpcs AND s.code IN ('H0012', 'H0013', 'H0014', 'S9475') AS is_ambulatory_withdrawal,
         s.field = 'revenue'
           AND s.is_revenue_code AND s.code IN ('0116', '0126', '0136', '0146', '0156') AS is_withdrawal_room,
         s.field IN ('service', 'procedure')
           AND ( (s.is_cpt AND s.code IN (
                    '90832', '90833', '90834', '90836', '90837', '90838', '90839', '90840', '90845', '90847',
                    '90849', '90853', '90863', '90870', '90875', '90876', '90880'))
              OR (s.is_hcpcs AND s.code IN (
                    'G0137', 'G0466', 'G0467', 'G0468', 'G0470', 'G0533', 'G2067', 'G2068', 'G2069', 'G2070',
                    'G2072', 'G2073', 'G2074', 'G2075', 'G2078', 'G2079', 'G2080', 'G2086', 'G2087', 'G2088',
                    'H0004', 'H0005', 'H0006', 'H0007', 'H0015', 'H0016', 'H0017', 'H0018', 'H0019', 'H0020',
                    'H0022', 'H0033', 'H0034', 'H0035', 'H0036', 'H0037', 'H0038', 'H0039', 'H0040', 'H0047',
                    'H2001', 'H2010', 'H2011', 'H2012', 'H2013', 'H2014', 'H2017', 'H2018', 'H2019', 'H2020',
                    'H2027', 'H2034', 'H2035', 'H2036', 'H2038', 'J0570', 'J0571', 'J0572', 'J0573', 'J0574',
                    'J0575', 'J0576', 'J0577', 'J0578', 'J0592', 'J2315', 'Q9991', 'Q9992', 'S0109', 'S9480',
                    'S9482', 'S9484', 'S9485', 'T1006', 'T1007', 'T1012', 'T1016', 'T1017', 'T1040', 'T1041'))
              OR (s.is_icd10pcs AND s.code IN (
                    'HZ30ZZZ', 'HZ31ZZZ', 'HZ32ZZZ', 'HZ33ZZZ', 'HZ34ZZZ', 'HZ35ZZZ', 'HZ36ZZZ', 'HZ37ZZZ',
                    'HZ38ZZZ', 'HZ39ZZZ', 'HZ3BZZZ', 'HZ40ZZZ', 'HZ41ZZZ', 'HZ42ZZZ', 'HZ43ZZZ', 'HZ44ZZZ',
                    'HZ45ZZZ', 'HZ46ZZZ', 'HZ47ZZZ', 'HZ48ZZZ', 'HZ49ZZZ', 'HZ4BZZZ', 'HZ50ZZZ', 'HZ51ZZZ',
                    'HZ52ZZZ', 'HZ53ZZZ', 'HZ54ZZZ', 'HZ55ZZZ', 'HZ56ZZZ', 'HZ57ZZZ', 'HZ58ZZZ', 'HZ59ZZZ',
                    'HZ5BZZZ', 'HZ5CZZZ', 'HZ5DZZZ', 'HZ63ZZZ', 'HZ81ZZZ', 'HZ83ZZZ', 'HZ84ZZZ', 'HZ91ZZZ',
                    'HZ93ZZZ', 'HZ94ZZZ')) ) AS is_listed_treatment,
         (s.field = 'service' AND s.is_cpt AND s.code IN ('99281', '99282', '99283', '99284', '99285'))
           OR (s.field = 'revenue' AND s.is_revenue_code
               AND s.code IN ('0450', '0451', '0452', '0456', '0459', '0762', '0981')) AS is_emergency,
         (s.field = 'service' AND s.is_hcpcs
            AND s.code IN ('G0477', 'G0478', 'G0479', 'G0480', 'G0481', 'G0482', 'G0483', 'G0659'))
           OR (s.field = 'revenue' AND s.is_revenue_code
               AND s.code IN ('0300', '0301', '0302', '0303', '0304', '0305', '0306', '0307', '0309', '0310',
                              '0311', '0312', '0314', '0319', '0540', '0541', '0542', '0543', '0544', '0545',
                              '0546', '0547', '0548', '0549', '0971')) AS is_laboratory_or_transport,
         -- A drug code can sit on the line itself or on a detail under it, as for a compound.
         s.field IN ('service', 'detail') AND s.is_drug_code AND m.code IS NOT NULL AS is_medication
  FROM service_code s
  LEFT JOIN medication_for_substance_use_disorder m ON m.code = s.code
),
line_kind AS (
  SELECT claim_id, line_number,
         BOOL_OR(is_withdrawal_during_a_stay OR is_ambulatory_withdrawal OR is_withdrawal_room) AS is_withdrawal,
         BOOL_OR(is_listed_treatment) AS is_listed_treatment,
         BOOL_OR(is_emergency) AS is_emergency,
         BOOL_OR(is_laboratory_or_transport) AS is_laboratory_or_transport,
         BOOL_OR(is_medication) AS is_medication
  FROM service_kind
  WHERE field <> 'procedure'
  GROUP BY claim_id, line_number
),

-- ---- Episodes of withdrawal management ----

-- An inpatient claim covers the stay from admission to discharge. Any other claim can also hold later
-- care, so only the lines for withdrawal management are used if they have dates.
withdrawal_claims AS (
  SELECT c.claim_id, c.patient_id, k.without_stay,
         CASE WHEN c.is_inpatient OR l.first_day IS NULL THEN c.first_day ELSE l.first_day END AS first_day,
         CASE WHEN c.is_inpatient OR l.first_day IS NULL THEN c.last_day ELSE l.last_day END AS last_day
  FROM claims c
  JOIN (
    SELECT claim_id,
           BOOL_OR(is_ambulatory_withdrawal) AND NOT BOOL_OR(is_withdrawal_during_a_stay) AS without_stay
    FROM service_kind
    WHERE is_withdrawal_during_a_stay OR is_ambulatory_withdrawal OR is_withdrawal_room
    GROUP BY claim_id
  ) k ON k.claim_id = c.claim_id
  LEFT JOIN (
    SELECT l.claim_id, MIN(l.first_day) AS first_day, MAX(l.last_day) AS last_day
    FROM line l
    JOIN line_kind w ON w.claim_id = l.claim_id AND w.line_number = l.line_number AND w.is_withdrawal
    GROUP BY l.claim_id
  ) l ON l.claim_id = c.claim_id
),
-- A claim starts a new episode when it starts more than two days after every earlier claim has ended.
-- The number of starts so far is then the number of the episode.
numbered_withdrawal_claims AS (
  SELECT w.*, SUM(starts_an_episode) OVER (PARTITION BY patient_id ORDER BY first_day, claim_id) AS episode_number
  FROM (
    SELECT w.*,
           CASE WHEN first_day <= 2 + MAX(last_day) OVER (PARTITION BY patient_id ORDER BY first_day, claim_id
                                                         ROWS BETWEEN UNBOUNDED PRECEDING AND 1 PRECEDING)
                THEN 0 ELSE 1 END AS starts_an_episode
    FROM withdrawal_claims w
    WHERE first_day IS NOT NULL
  ) w
),
episode_days AS (
  SELECT patient_id, episode_number, MIN(first_day) AS first_day, MAX(last_day) AS last_day
  FROM numbered_withdrawal_claims
  GROUP BY patient_id, episode_number
),
-- The first claim gives the setting. If several claims start on the first day, one with a stay decides.
episodes AS (
  SELECT e.patient_id, e.episode_number, e.last_day AS discharge_date, BOOL_AND(w.without_stay) AS without_stay
  FROM episode_days e
  JOIN numbered_withdrawal_claims w ON w.patient_id = e.patient_id AND w.episode_number = e.episode_number
                                   AND w.first_day = e.first_day
  GROUP BY e.patient_id, e.episode_number, e.last_day
),

-- ---- Enrollment ----

-- An ended span may be recorded as cancelled. A span without an end is still open.
enrolled_spans AS (
  SELECT patient_id,
         CAST(SUBSTRING(period_start FROM 1 FOR 10) AS DATE) AS first_day,
         CAST(SUBSTRING(COALESCE(period_end, '2999-12-31') FROM 1 FOR 10) AS DATE) AS last_day
  FROM coverage
  WHERE status IN ('active', 'cancelled') AND period_start IS NOT NULL
),
qualifying_episodes AS (
  SELECT e.*
  FROM (
    SELECT e.*,
           -- All of the month of discharge and all of the next month.
           CAST(DATE_TRUNC('month', e.discharge_date) AS DATE) AS enrollment_start,
           CAST(DATE_TRUNC('month', e.discharge_date) + INTERVAL '2 months' - INTERVAL '1 day' AS DATE) AS enrollment_end
    FROM episodes e
  ) e
  JOIN patient p ON p.patient_id = e.patient_id
  -- Age on the first day of the year.
  WHERE CAST(p.birth_date AS DATE) <= CAST(:measurement_period_start AS DATE) - INTERVAL '18 years'
    -- January 1 through December 16.
    AND e.discharge_date BETWEEN CAST(:measurement_period_start AS DATE) AND CAST(:measurement_period_end AS DATE) - 15
    -- Enrolled on the first day, and no span ends before the last day without another one that covers
    -- the next day.
    AND EXISTS (
      SELECT 1 FROM enrolled_spans s
      WHERE s.patient_id = e.patient_id AND e.enrollment_start BETWEEN s.first_day AND s.last_day
    )
    AND NOT EXISTS (
      SELECT 1 FROM enrolled_spans ending
      WHERE ending.patient_id = e.patient_id
        AND ending.last_day >= e.enrollment_start AND ending.last_day < e.enrollment_end
        AND NOT EXISTS (
          SELECT 1 FROM enrolled_spans next
          WHERE next.patient_id = e.patient_id AND ending.last_day + 1 BETWEEN next.first_day AND next.last_day
        )
    )
),

-- ---- Follow-up ----

-- The days of each line. A line without a date takes the first day of the claim. Care during a hospital
-- stay is dated on the day of admission.
service_days AS (
  SELECT c.claim_id, c.patient_id, c.is_pharmacy, l.line_number,
         CASE WHEN c.is_inpatient OR l.first_day IS NULL THEN c.first_day ELSE l.first_day END AS first_day,
         CASE WHEN c.is_inpatient OR l.first_day IS NULL THEN c.first_day ELSE l.last_day END AS last_day
  FROM claims c
  JOIN line l ON l.claim_id = c.claim_id
),
medication_fill_days AS (
  SELECT s.patient_id, s.first_day AS fill_day
  FROM service_days s
  JOIN line_kind k ON k.claim_id = s.claim_id AND k.line_number = s.line_number
  WHERE s.is_pharmacy AND k.is_medication
),
-- Substance use disorder is a family of codes: abuse (.1) or dependence (.2) of each substance.
diagnosis AS (
  SELECT d.claim_id, d.diagnosis_number, d.is_principal,
         d.system = 'http://hl7.org/fhir/sid/icd-10-cm'
           AND SUBSTRING(d.code FROM 1 FOR 5) IN ('F10.1', 'F10.2', 'F11.1', 'F11.2', 'F12.1', 'F12.2', 'F13.1',
                                                  'F13.2', 'F14.1', 'F14.2', 'F15.1', 'F15.2', 'F16.1', 'F16.2',
                                                  'F18.1', 'F18.2', 'F19.1', 'F19.2') AS is_substance_use_disorder,
         d.system = 'http://hl7.org/fhir/sid/icd-10-cm' AND o.code IS NOT NULL AS is_overdose
  FROM claim_diagnosis d
  LEFT JOIN overdose o ON o.code = d.code
),
-- A pharmacy claim is not care. If no diagnosis is marked as principal, the first one listed is used.
claims_for_care AS (
  SELECT c.claim_id, c.patient_id, c.is_inpatient, c.first_day,
         BOOL_OR(d.is_overdose) AS is_overdose,
         BOOL_OR(d.is_substance_use_disorder AND d.is_principal)
           OR (BOOL_OR(d.is_substance_use_disorder AND d.diagnosis_number = 1) AND NOT BOOL_OR(d.is_principal))
           AS has_primary_substance_use_disorder
  FROM claims c
  JOIN diagnosis d ON d.claim_id = c.claim_id
  WHERE NOT c.is_pharmacy
  GROUP BY c.claim_id, c.patient_id, c.is_inpatient, c.first_day
  HAVING BOOL_OR(d.is_substance_use_disorder)
),
-- The first way: substance use disorder is the primary diagnosis, with some kinds of care left out.
care_for_substance_use_disorder AS (
  SELECT claim_id, patient_id, first_day
  FROM claims_for_care c
  WHERE has_primary_substance_use_disorder
    AND is_overdose IS NOT TRUE
    -- A patient admitted to hospital through the emergency department has more than an emergency visit.
    AND (is_inpatient OR NOT EXISTS (SELECT 1 FROM line_kind k WHERE k.claim_id = c.claim_id AND k.is_emergency))
),
-- Lines for withdrawal management, laboratory tests and ambulances do not count. Other lines on the same
-- claim do. A claim without lines is dated on its first day.
days_of_care_for_substance_use_disorder AS (
  SELECT s.patient_id, s.first_day, s.last_day
  FROM care_for_substance_use_disorder c
  JOIN service_days s ON s.claim_id = c.claim_id
  LEFT JOIN line_kind k ON k.claim_id = s.claim_id AND k.line_number = s.line_number
  WHERE k.is_laboratory_or_transport IS NOT TRUE AND k.is_withdrawal IS NOT TRUE
  UNION ALL
  SELECT c.patient_id, c.first_day, c.first_day
  FROM care_for_substance_use_disorder c
  WHERE NOT EXISTS (SELECT 1 FROM line l WHERE l.claim_id = c.claim_id)
),
-- The second way: a listed service, with substance use disorder as a diagnosis that is not primary.
days_of_listed_treatment_services AS (
  SELECT s.patient_id, s.first_day, s.last_day
  FROM claims_for_care c
  JOIN service_days s ON s.claim_id = c.claim_id
  JOIN line_kind k ON k.claim_id = s.claim_id AND k.line_number = s.line_number
  WHERE c.has_primary_substance_use_disorder IS NOT TRUE AND k.is_listed_treatment
  UNION ALL
  SELECT patient_id, treated_on, treated_on
  FROM (
    SELECT c.patient_id,
           CASE WHEN c.is_inpatient OR k.procedure_date IS NULL THEN c.first_day
                ELSE CAST(SUBSTRING(k.procedure_date FROM 1 FOR 10) AS DATE) END AS treated_on
    FROM claims_for_care c
    JOIN service_kind k ON k.claim_id = c.claim_id AND k.field = 'procedure'
    WHERE c.has_primary_substance_use_disorder IS NOT TRUE AND k.is_listed_treatment
  ) treatment
),
day_after_discharge (days) AS (
  VALUES (1), (2), (3), (4), (5), (6), (7), (8), (9), (10), (11), (12), (13), (14)
),
follow_up AS (
  -- Medication can be filled on the day of discharge. Other care counts from the next day.
  SELECT e.patient_id, e.episode_number, m.fill_day - e.discharge_date AS days
  FROM qualifying_episodes e
  JOIN medication_fill_days m ON m.patient_id = e.patient_id
                             AND m.fill_day - e.discharge_date BETWEEN 0 AND 14
  UNION ALL
  SELECT e.patient_id, e.episode_number, n.days
  FROM qualifying_episodes e
  CROSS JOIN day_after_discharge n
  JOIN days_of_care_for_substance_use_disorder c ON c.patient_id = e.patient_id
                                                AND e.discharge_date + n.days BETWEEN c.first_day AND c.last_day
  -- Days inside any withdrawal episode, first to last, belong to that episode whichever claim bills them.
  WHERE NOT EXISTS (
    SELECT 1 FROM episode_days w
    WHERE w.patient_id = e.patient_id AND e.discharge_date + n.days BETWEEN w.first_day AND w.last_day
  )
  UNION ALL
  SELECT e.patient_id, e.episode_number, n.days
  FROM qualifying_episodes e
  CROSS JOIN day_after_discharge n
  JOIN days_of_listed_treatment_services c ON c.patient_id = e.patient_id
                                          AND e.discharge_date + n.days BETWEEN c.first_day AND c.last_day
),
first_follow_up AS (
  SELECT patient_id, episode_number, MIN(days) AS days
  FROM follow_up
  GROUP BY patient_id, episode_number
),

-- ---- The four rates ----

-- The second pair leaves out withdrawal management given without a stay.
rate (group_index, max_days, only_with_stay) AS (
  VALUES (0, 7, FALSE), (1, 14, FALSE), (2, 7, TRUE), (3, 14, TRUE)
)
SELECT e.patient_id,
       r.group_index,
       COUNT(*) AS initial_population,
       COUNT(*) AS denominator,
       COUNT(CASE WHEN f.days <= r.max_days THEN 1 END) AS numerator
FROM qualifying_episodes e
JOIN rate r ON NOT (r.only_with_stay AND e.without_stay)
LEFT JOIN first_follow_up f ON f.patient_id = e.patient_id AND f.episode_number = e.episode_number
GROUP BY e.patient_id, r.group_index
