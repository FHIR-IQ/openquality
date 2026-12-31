# Working on a CMS star rating

An AI agent wrote this page on 2026-12-31. No human quality executive or clinician has reviewed it. The CMS methods come from the sources linked beside them. The advice is the agent's own, and is marked as such.

It is for quality directors and analysts. It says what drives each CMS star rating, which packages here touch the same ground, and how to use [`oq score`](running-measures.md#your-own-patients) in the work.

**No package here calculates a star rating.** Stars depend on how you compare with other organizations or with a CMS baseline, and often on risk models, surveys, inspections or staffing. None of that is here.

## Which section is yours

| You run | Rating | Overlap with packages here |
|---|---|---|
| Medicare Advantage or Part D plan | Part C and D Star Ratings | Same topics, different measures. One draft package follows a real star measure |
| Hospital | Overall Hospital Quality Star Rating | Small |
| Nursing home | Five-Star Quality Rating System | Seven draft packages, in one of three domains |
| Home health agency | Quality of Patient Care Star Rating | Six draft packages, for six of seven measures |
| Dialysis facility | Quality of Patient Care Star Rating | Draft Kt/V packages, in the lowest-weighted domain |

The tables use three labels:

- **Same measure**: follows the CMS specification for that measure, for one patient. It may still lack risk adjustment.
- **Same topic**: a different specification. The rate will differ from the one behind your star.
- **Nothing here**: no package.

**Draft** marks a package AI agents wrote from a public CMS specification. It is awaiting human clinical review, and its README says not to use it for reporting or care.

## Medicare Advantage and Part D

Source: [2027 Star Ratings Technical Notes](https://www.cms.gov/files/document/2027-star-ratings-technical-notes.pdf) (updated 2026-11-04), unless another link is given.

**How it works.** CMS turns each measure score into 1 to 5 stars. The overall rating is the weighted average of those stars, plus a reward for high and stable results and an adjustment for low-income, dual-eligible and disabled members. It is rounded to the nearest half star, so 5 stars needs 4.75.

- Most cut points come from clustering all contracts' scores. A cut point can move at most 5 points a year on a 0 to 100 scale. CAHPS survey measures use percentiles and significance tests instead.
- Weights: improvement 5; outcomes and intermediate outcomes 3; experience, complaints and access 2; process 1.
- A contract rated on every measure carries a total weight of 81 (our sum of the tables in Attachment G). Experience, complaints and access make up 28 of it, the two improvement measures 10, and the three drug adherence measures 9.

**Data and timing.** The 2027 ratings mostly use care given in 2025, plus surveys from 2025 and 2026. So the 2026 year mostly feeds the 2028 ratings. Plans preview data in August and stars in September, and CMS publishes in October ([2027 Rate Announcement](https://www.cms.gov/files/document/2027-announcement.pdf), April 2026).

**Most clinical measures are HEDIS, owned by NCQA.** This repository holds no HEDIS logic and never will. The packages below are eCQMs, built for clinicians and hospitals. Most count patients who had a visit; the star measures count a contract's members. **Do not use an eCQM rate to calculate or predict a star.** Use your certified HEDIS vendor.

| Star measure (weight) | Package | Label |
|---|---|---|
| Breast Cancer Screening (1) | [breast-cancer-screening](../measures/cms-fhir-2026/breast-cancer-screening/) | Same topic |
| Colorectal Cancer Screening (1) | [colorectal-cancer-screening](../measures/cms-fhir-2026/colorectal-cancer-screening/) | Same topic |
| Diabetes Care, Eye Exam (1) | [diabetes-eye-exam](../measures/cms-dqm-2026/diabetes-eye-exam/) | Same topic |
| Diabetes Care, Blood Sugar Controlled (3) | [diabetes-glycemic-status-assessment-greater-than-9](../measures/cms-fhir-2026/diabetes-glycemic-status-assessment-greater-than-9/) | Same topic; counts poor control, so lower is better |
| Kidney Health Evaluation for Patients with Diabetes (1) | [kidney-health-evaluation](../measures/cms-dqm-2026/kidney-health-evaluation/) | Same topic |
| Controlling Blood Pressure (3) | [controlling-high-blood-pressure](../measures/cms-fhir-2026/controlling-high-blood-pressure/) | Same topic |
| Statin Therapy for Patients with Cardiovascular Disease (1); Statin Use in Persons with Diabetes (1) | [statin-therapy-for-the-prevention-and-treatment-of-cardiovascular-disease](../measures/cms-dqm-2026/statin-therapy-for-the-prevention-and-treatment-of-cardiovascular-disease/) | Same topic |
| Reducing the Risk of Falling (1) | [falls-screening-for-future-fall-risk](../measures/cms-dqm-2026/falls-screening-for-future-fall-risk/) | Same topic; the star measure is a member survey |
| Concurrent Use of Opioids and Benzodiazepines (1) | [safe-use-of-opioids-concurrent-prescribing](../measures/cms-fhir-2026/safe-use-of-opioids-concurrent-prescribing/) | Same topic; the package looks at hospital discharge |
| Special Needs Plan (SNP) Care Management (1) | [snp-care-management](../measures/community/snp-care-management/) | Same measure, draft |
| Adherence for diabetes, hypertension and cholesterol drugs (3 each); Plan All-Cause Readmissions (3); Improving or Maintaining Physical and Mental Health (3 each) | None | Nothing here |
| CAHPS, complaints, appeals, call center, improvement and all other star measures | None | Nothing here |

SNP Care Management is the exception to the HEDIS rule. CMS owns it, and plans report it through the Part C Reporting Requirements. The draft gives two rates. CMS adds both numerators and divides by both denominators.

**What changes next** ([final rule, 91 FR 17384](https://www.govinfo.gov/content/pkg/FR-2026-04-06/html/2026-06600.htm), April 2026):

- 2028 ratings: the call center measures and Statin Therapy for Patients with Cardiovascular Disease leave. The three drug adherence measures become case-mix adjusted and drop from weight 3 to 1 for that year.
- 2029 ratings: SNP Care Management, appeals, complaints, Members Choosing to Leave the Plan, Customer Service, Rating of Health Care Quality and MPF Price Accuracy leave. The health risk assessment itself is still required.
- 2029 ratings: the medication therapy management review measure returns, and a Depression Screening and Follow-Up measure arrives. The [eCQM on that topic](../measures/cms-fhir-2026/preventive-care-and-screening-screening-for-depression-and-follow-up-plan/) is a different specification.

## Hospitals

Sources: [42 CFR 412.190](https://www.ecfr.gov/current/title-42/section-412.190) and the CMS-sponsored [April 2026 refresh webinar](https://mp.qualityreportingcenter.com/globalassets/iqr2026events/012826iqr/2026-overall-star-rating-npc-slides_final_508.pdf) ([transcript](https://www.qualityreportingcenter.com/globalassets/iqr2026events/012826iqr/iqr_012826_npc_transcript_vfinal_508.pdf)), January 2026.

**How it works.** The 2026 rating uses 52 measures in five groups. Mortality, Safety of Care, Readmission and Patient Experience weigh 22% each; Timely and Effective Care weighs 12%. Each score becomes a z-score, the distance from the national mean in standard deviations. Hospitals are then compared with peers that report the same number of groups, and k-means clustering sets the stars.

- You need three measures in at least three groups, and one of those groups must be Mortality or Safety of Care.
- In 2026, a hospital in the lowest quarter for Safety of Care could not get more than 4 stars. **From 2027 it loses one star**, whatever its rating, down to a floor of 1. Both rules need at least three safety measures.

**Data and timing.** CMS rates once a year, on data already published within the past 12 months. The 2026 rating used October 2025 data. Hospitals get at least 30 days to preview, but cannot correct the data then.

| Star component | Package | Label |
|---|---|---|
| Safe Use of Opioids, Concurrent Prescribing (Timely and Effective Care) | [safe-use-of-opioids-concurrent-prescribing](../measures/cms-fhir-2026/safe-use-of-opioids-concurrent-prescribing/) | Same measure; upstream calls this FHIR translation a draft |
| Abdomen CT, Use of Contrast Material (Timely and Effective Care) | [abdomen-ct-contrast](../measures/community/abdomen-ct-contrast/) | Same measure, draft; counts claims where CMS counts studies |
| Median emergency department time (Timely and Effective Care) | [median-time-ed-arrival-to-departure](../measures/community/median-time-ed-arrival-to-departure/) | Same topic, draft; has all four rates, OP-18b (the one used for reporting) among them, but no median or sampling |
| MRSA and C. difficile infection (Safety of Care) | [nhsn-hospital-onset-mrsa-bacteremia-labid](../measures/community/nhsn-hospital-onset-mrsa-bacteremia-labid/), [nhsn-hospital-onset-c-difficile-labid](../measures/community/nhsn-hospital-onset-c-difficile-labid/) | Part of the measure, draft; observed events only, not the ratio CMS scores |
| Hybrid Hospital-Wide Mortality (Mortality) | [core-clinical-data-elements-hw-mortality](../measures/cms-dqm-2026/core-clinical-data-elements-hw-mortality/) | Input data only; it produces no rate |
| Other mortality, readmission, PSI-90 and complication measures; patient surveys; sepsis bundle | None | Nothing here |

The Hospital Harm packages cover safety, but the webinar does not name them in the Safety of Care group. That group is six infection measures, a complication measure and PSI-90. Hospital Harm work may help patients; do not expect it to move this star.

## Nursing homes

Source: [Five-Star Technical Users' Guide](https://www.cms.gov/medicare/provider-enrollment-and-certification/certificationandcomplianc/downloads/usersguide.pdf), September 2026.

**How it works.** Start with the health inspection stars. Add one star if staffing has five, or take one away if it has one. Then do the same for quality measures. If inspection is one star, the total gain is limited to one.

- Inspection stars are ranked within your state. The top 10% get five stars and the bottom 20% get one.
- Staffing uses payroll data: three staffing levels and three turnover measures. Four or more days in a quarter with residents but no registered nurse hours means one star for staffing.
- Quality uses 15 measures: 10 from MDS assessments and 5 from claims. National deciles or quintiles set the points. CMS plans to raise the star thresholds every six months, by half of the average gain in scores.

So a home with three inspection stars needs five in both other domains to reach five overall.

**Data and timing.** Inspection cut points are reset monthly. Payroll data is due 45 days after each quarter. Most quality measures use the latest four quarters.

| Star measure (maximum points) | Package | Label |
|---|---|---|
| Ability to walk independently worsened, long stay (150) | [nursing-home-walking-worsened-long-stay](../measures/community/nursing-home-walking-worsened-long-stay/) | Same measure, draft; no risk adjustment |
| Need for help with daily activities increased, long stay (150) | [nursing-home-adl-help-increased-long-stay](../measures/community/nursing-home-adl-help-increased-long-stay/) | Same measure, draft |
| Pressure ulcers, long stay (100) | [nursing-home-pressure-ulcers-long-stay](../measures/community/nursing-home-pressure-ulcers-long-stay/) | Same measure, draft; no risk adjustment |
| Catheter left in bladder, long stay (100) | [nursing-home-catheter-long-stay](../measures/community/nursing-home-catheter-long-stay/) | Same measure, draft; no risk adjustment |
| Urinary tract infection, long stay (100) | [nursing-home-urinary-tract-infection-long-stay](../measures/community/nursing-home-urinary-tract-infection-long-stay/) | Same measure, draft |
| New antipsychotic, short stay (100) | [nursing-home-new-antipsychotic-short-stay](../measures/community/nursing-home-new-antipsychotic-short-stay/) | Same measure, draft |
| Antipsychotic use, long stay | [nursing-home-antipsychotic-long-stay](../measures/community/nursing-home-antipsychotic-long-stay/) | Same measure, draft |
| Falls with major injury, long stay; discharge function and pressure injury, short stay | None | Nothing here; the long-term care hospital drafts cover a different setting |
| Five claims measures; health inspections; staffing | None | Nothing here |

The restraint, vaccine, weight loss, incontinence, depressive symptom and antianxiety drafts are not among the 15 rated measures.

## Home health agencies

Sources: [methodology](https://www.cms.gov/files/document/quality-patient-care-star-ratings-methodologyjuly-2024.pdf) (July 2024, the version CMS still links) and the [January 2027 sample preview report](https://www.cms.gov/files/document/hh-quality-patient-care-star-rating-jan2027-sample-provider-preview-pdf.pdf).

**How it works.** Seven measures count equally. Each agency is placed in a national decile, worth 0.5 to 5. If its result is not statistically different from the national middle, that score moves half a point toward the middle. The average is rounded and converted to stars. An average that rounds to 4.5 earns 5 stars. You need 5 of the 7 measures, with at least 20 episodes each.

**Data and timing.** Ratings are updated [quarterly](https://www.cms.gov/medicare/quality/home-health/home-health-star-ratings), with previews about 3.5 months ahead. The January 2027 rating uses OASIS assessments from April 2025 to March 2026 and claims from 2025. The patient survey has its own star rating.

| Star measure | Package | Label |
|---|---|---|
| Timely Initiation of Care | [home-health-timely-initiation-of-care](../measures/community/home-health-timely-initiation-of-care/) | Same measure, draft |
| Improvement in Ambulation, Bed Transferring, Bathing, Dyspnea, and Management of Oral Medications | `community/home-health-improvement-` followed by `ambulation`, `bed-transferring`, `bathing`, `dyspnea` or `oral-medications` | Same measures, draft; no risk adjustment |
| Within-Stay Potentially Preventable Hospitalization | None | Nothing here |

The dressing and influenza drafts are not in the star rating.

## Dialysis facilities

Sources: [Guide to the Quarterly Dialysis Facility Care Compare Report](https://dialysisdata.org/sites/default/files/content/Methodology/Guide%20to%20QDFCC_0.pdf) (October 2026), [scoring tables](https://dialysisdata.org/sites/default/files/content/Methodology/Star_Rating_Measure_Scoring_Tables_and_Instructions_July%202026.pdf) (July 2026) and [technical notes](https://dialysisdata.org/sites/default/files/content/Methodology/Dialysis%20Facility%20Star%20Rating%20Technical%20Notes%20-%20FINAL.pdf) (February 2023), all from CMS's contractor.

**How it works.** Measures are scored against a fixed baseline and averaged in four domains. The cut points stay fixed until CMS resets them, so your facility can gain a star without another losing one.

| Domain (weight) | Measures | Package | Label |
|---|---|---|---|
| 1 (2/7) | Mortality, hospitalization, readmission and transfusion ratios | None | Nothing here |
| 2 (2/7) | Fistula rate, long-term catheter rate | None | Nothing here |
| 3 (1/7) | Total Kt/V | `community/dialysis-adequacy-` followed by `adult-hemodialysis`, `adult-peritoneal`, `pediatric-hemodialysis` or `pediatric-peritoneal` | Same measures, draft; follow the ESRD Quality Incentive Program text, one patient-month at a time |
| 3 (1/7) | Hypercalcemia | [dialysis-hypercalcemia](../measures/community/dialysis-hypercalcemia/) | **Same topic only**, draft |
| 4 (2/7) | Two transplant waitlist measures | None | Nothing here |

The hypercalcemia draft asks whether a calcium value was reported. The star measure asks whether average calcium was above 10.2 mg/dL. A perfect rate on the draft says nothing about the star.

**Data and timing.** Measures refresh in [January, April, July and October](https://www.cms.gov/training-education/cms-open-door-forums/end-stage-renal-disease-esrd-dialysis-facility-care-compare/star-ratings-data-refreshes); some change only once or twice a year. In May 2026 a [CMS expert panel](https://mmshub.cms.gov/sites/default/files/Dialysis-Facility-Quality-of-Patient-Care-Star-Rating-TEP-Summary-Report-May-2026.pdf) voted to remove the fistula rate and add a high-phosphorus measure. That is advice, not a CMS decision.

## Using `oq score`

[Running measures](running-measures.md) covers setup and value sets. For example:

```bash
pnpm oq score measures/cms-fhir-2026/controlling-high-blood-pressure measures/cms-dqm-2026/diabetes-eye-exam \
  --patients path/to/bundles --period 2026 --json scores.json
```

- **Match the period to the package.** The long-stay nursing home drafts in the table need one calendar quarter, such as `--period 2026-01-01/2026-03-31`. The new antipsychotic draft needs six months. The dialysis drafts need one calendar month; any other length counts nobody.
- **Convert first.** MDS and OASIS records must be put into the FHIR shape each README describes. No tool here does that.
- **Load enough history.** Long stays, dialysis start dates and past screenings begin before the period.
- **Protect the JSON file.** It lists patient ids.

## A working rhythm

This is the agent's advice, not a CMS requirement.

**Every month**

1. Score the same packages on the same day, and record the commit, value set release, period and patient count.
2. Read the warnings before the rates. Skipped files, unscored patients and "sex not stated" all distort a rate.
3. Send each gap list to a named owner. Someone checks the chart before anyone contacts the patient.
4. Sort each gap: care not given, care given but not recorded, not right for this patient, or patient declined.
5. Count last month's resolved gaps by type, to see whether the fix belongs in care or in data.

**Every quarter**

1. Put the `oq score` trend beside your official CMS or vendor rate. Explain the difference; do not blend them.
2. Check the current CMS guide for new cut points, weights and retired measures.
3. Rank work by harm to patients first, then by weight and distance to the next cut point.
4. Review what no package covers, such as surveys, staffing, inspections, adherence and readmissions.
5. Use every CMS preview period, and correct data before the deadline, not after it.

**When a rate moves, check the data before the care**

1. Did the denominator move? Look for a lost feed, a new clinic, a merged record or a shorter history.
2. Did the package, value sets, codes or period change? Rerun last month's patients with this month's setup.
3. Is a result arriving in a form the logic does not read? [CMS125 misses mammograms](../knowledge/cms125/2026-002-mammogram-sent-as-report-or-procedure.md) sent as a report or a procedure.
4. Is missing data counted as poor care? In CMS122, [no HbA1c result counts as poor control](../knowledge/cms122/2026-001-missing-hba1c-counts-as-poor-control.md).
5. Is the direction right? [Fifteen Measure resources code it backwards](../knowledge/corpus/2026-011-improvement-direction-coded-backwards.md), including CMS122. `oq score` corrects those and says so. Another tool may list your well-controlled patients as gaps.
6. Is the group too small? A few patients can swing a small rate. Look at counts, not only percentages.
7. If all of that holds, treat it as a change in care. Review charts with the clinical team.

## Clinical cautions

- **A gap is a prompt, not a verdict.** The clinician and patient decide. "Not appropriate" is a valid answer, with the reason recorded.
- **Never add an exclusion or a diagnosis to improve a rate.** Record only what is true and supported in the chart. CMS audits schizophrenia coding in nursing homes; inaccurate coding drops the quality rating to one star for six months (Five-Star guide, September 2026).
- **Do not treat to the threshold.** Pushing glucose or blood pressure too low can hurt frail older people. The [HbA1c](../knowledge/cms122/2026-006-poor-control-is-not-a-treatment-target.md) and [blood pressure](../knowledge/cms165/2026-001-reporting-threshold-and-treatment-goal.md) notes explain why a cutoff is not a personal goal.
- **Do not stop drugs abruptly to clear a list.** Opioids, benzodiazepines and antipsychotics need a clinician's plan. See the [opioid note](../knowledge/cms506/2026-001-concurrent-prescribing-and-clinical-judgment.md).
- **Watch for the opposite harm.** Pair each target with a safety check: low blood sugar with glucose control, falls with blood pressure control, retention with catheter removal. Do not discourage a needed hospital visit or avoid sicker patients.

## Equity check

Each quarter, compare rates and gap closure by race and ethnicity, language, sex, age, disability, dual eligibility and location. `oq score` does not do this. Put each group's patients in a separate directory and score it. The JSON file names only patients with a gap, so on its own it cannot give a rate by group.

- Show counts, hide small groups in anything you share, and report missing demographics as a result.
- If the overall rate rises while one group's falls, treat that as a problem, and ask why before outreach.

CMS did not adopt its planned equity-based reward for the 2027 Part C and D ratings ([fact sheet](https://www.cms.gov/newsroom/fact-sheets/contract-year-2027-medicare-advantage-part-d-final-rule), April 2026). The check is still worth doing for patients.

## What could not be verified

- **The hospital measure list.** The CMS page on data.cms.gov refused an automated request, and the version 5.0 methodology report was not retrieved. The three Timely and Effective Care rows rest on a search engine's summary of that CMS page. The webinar gives six infection measures without naming them; MRSA and C. difficile are inferred. Check both on [QualityNet](https://qualitynet.cms.gov/inpatient/public-reporting/overall-ratings).
- **The 2027 hospital release date.** No CMS date was found.
- **Line-by-line equivalence.** "Same measure" rests on the measure's name and each package's README. No draft was compared with CMS results. The dialysis drafts were not checked against the Care Compare definitions.
- **Real data.** None of the workflow above has been tested in a working quality department.
