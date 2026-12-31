---
title: Star ratings
summary: How a measure score becomes a star, a worked Medicare Advantage example, what changes through 2029, and which packages here touch each rating.
section: Measures
order: 30
checked: "2026-12-31"
---
A star rating compares your results with other organizations or with a fixed baseline. This page follows one score all the way to an overall rating for Medicare Advantage and Part D, then covers the other CMS star systems in brief.

**Nothing in this repository calculates a star.** Stars need national data, and often surveys, inspections, staffing records or risk models. The packages here can help you find patients to review. They cannot tell you your rating.

## Five systems, one symbol

| You run | Rating | What sets it |
|---|---|---|
| Medicare Advantage or Part D plan | Part C and D Star Ratings | Weighted average of measure stars, compared with other contracts |
| Hospital | Overall Hospital Quality Star Rating | Five groups of measures, compared with peer hospitals |
| Nursing home | Five-Star Quality Rating System | Inspections first, then staffing and quality measures |
| Home health agency | Quality of Patient Care Star Rating | Seven measures, ranked nationally |
| Dialysis facility | Quality of Patient Care Star Rating | Four domains, scored against a fixed baseline |

Marketplace plans have a sixth, the [Quality Rating System](https://www.cms.gov/marketplace/about/health-insurance-quality-initiatives/quality-rating-system), not covered here.

## Medicare Advantage and Part D: from score to star

Unless another link is given, the facts in this part come from the [2027 Star Ratings Technical Notes](https://www.cms.gov/files/document/2027-star-ratings-technical-notes.pdf), updated November 4, 2026.

### Step 1: the score meets the cut points

Each measure has four cut points. For most measures CMS finds them by clustering the scores of all contracts. A cut point can move at most 5 percentage points a year on a 0 to 100 scale. That limit does not cover a new measure in its first three years ([42 CFR 422.166](https://www.ecfr.gov/current/title-42/section-422.166)). Survey (CAHPS) measures use percentiles and significance tests instead.

These are real 2027 cut points:

| Measure | 2 stars | 3 stars | 4 stars | 5 stars | Weight |
|---|---|---|---|---|---|
| Breast Cancer Screening | 63% | 70% | 77% | 83% | 1 |
| Colorectal Cancer Screening | 59% | 68% | 75% | 82% | 1 |
| Diabetes Care, Eye Exam | 61% | 72% | 79% | 86% | 1 |
| Diabetes Care, Blood Sugar Controlled | 59% | 82% | 89% | 92% | 3 |
| Controlling Blood Pressure | 72% | 79% | 84% | 90% | 3 |

Scores are rounded before they meet the cut points. For a whole-percent measure, 83.4 becomes 83 and 83.5 becomes 84. For blood pressure, that is the difference between 3 and 4 stars.

### Step 2: the stars are weighted

| Kind of measure | Weight |
|---|---|
| Improvement | 5 |
| Outcome and intermediate outcome | 3 |
| Patient experience, complaints and access | 2 |
| Process | 1 |

New measures weigh 1 in their first year.

### Step 3: a worked example

This contract is invented, and it has nine rated measures so the sum fits on a page. A real one needs at least 19 (21 if it has a Special Needs Plan). The cut points are the real 2027 ones.

| Measure | Score | Star | Weight | Star x weight |
|---|---|---|---|---|
| Breast Cancer Screening | 78% | 4 | 1 | 4 |
| Colorectal Cancer Screening | 74% | 3 | 1 | 3 |
| Diabetes Care, Eye Exam | 80% | 4 | 1 | 4 |
| Diabetes Care, Blood Sugar Controlled | 90% | 4 | 3 | 12 |
| Controlling Blood Pressure | 84% | 4 | 3 | 12 |
| Plan All-Cause Readmissions (lower is better) | 10% | 4 | 3 | 12 |
| Getting Needed Care (survey) | star assumed | 4 | 2 | 8 |
| Adherence, hypertension drugs | 91% | 4 | 3 | 12 |
| Statin Use in Persons with Diabetes | 88% | 3 | 1 | 3 |
| **Total** | | | **18** | **70** |

```text
Weighted mean             70 / 18  = 3.889
Reward factor                      + 0.200   high and steady results
Categorical adjustment             + 0.030   assumed value
Result                             = 4.119   rounds to 4 stars
```

- **Reward factor.** CMS adds 0.1 to 0.4 when the mean is high and the stars vary little. Here the mean is between the 65th percentile (3.603) and the 85th (3.896), and the variance is low, so the reward is 0.2.
- **Categorical Adjustment Index.** It moves the rating up or down for the share of members who have low income, are dually eligible or are disabled. The 0.03 above is made up. Yours is in the Technical Notes tables.
- **Rounding.** The result goes to the nearest half star. Four stars starts at 3.75, and five stars needs 4.75.

### Step 4: the improvement measures

CMS runs the sum twice, with and without the two improvement measures (weight 5 each). Say both earn 2 stars:

```text
With improvement          (70 + 10 + 10) / 28 = 3.214
Reward factor                                 + 0.000
Categorical adjustment                        + 0.030
Result                                        = 3.244   rounds to 3 stars
```

This contract has 4 stars without them, so it keeps the better result, 4 stars. A contract below 4 stars gets no such protection: the improvement measures always count ([42 CFR 422.166(g)](https://www.ecfr.gov/current/title-42/section-422.166)).

### What one cut point is worth

If blood pressure had come in at 83%, its star would drop from 4 to 3. The mean falls by 3/18, or 0.17, in this small example. A contract rated on every measure carries a total weight of 81 (our sum of the weight tables). There the same drop costs 3/81, or 0.04.

### Why four stars matters

A Medicare Advantage plan rated 4 stars or higher qualifies for a higher payment benchmark ([42 CFR 422.258(d)(7)](https://www.ecfr.gov/current/title-42/section-422.258)). The payment comes much later than the care:

| Care given mostly in | Ratings year | Published | Plan payments affected |
|---|---|---|---|
| 2025 | 2027 | October 2026 | 2028 |
| 2026 | 2028 | October 2027 | 2029 |
| 2027 | 2029 | October 2028 | 2030 |

The first two columns follow the Technical Notes and the [April 2026 final rule](https://www.govinfo.gov/content/pkg/FR-2026-04-06/html/2026-06600.htm), which ties 2028 ratings to 2029 payments and 2029 ratings to 2030. We inferred the first row's payment year and the future publication months from the pattern.

## What changes next

| Ratings year | Change |
|---|---|
| 2027 (now) | Physical and mental health outcome measures rise from weight 1 to 3. Four measures enter or return at weight 1: Colorectal Cancer Screening (respecified), Functional Status Assessment, opioids with benzodiazepines, and multiple anticholinergic drugs. Two measures retired: Care for Older Adults, Pain Assessment, and Medication Reconciliation Post-Discharge. The planned equity-based reward was not adopted |
| 2028 | Both call center measures and Statin Therapy for Patients with Cardiovascular Disease leave. The three drug adherence measures become case-mix adjusted, and their weight drops from 3 to 1 for that year |
| 2029 | The adherence measures go back to weight 3. Leaving: Special Needs Plan Care Management, both appeals measures, complaints, Members Choosing to Leave the Plan, Customer Service, Rating of Health Care Quality, and price accuracy. Arriving: Depression Screening and Follow-Up. Returning: the medication therapy management review measure |

The 2027 row and the returning measure are in the Technical Notes. The adherence weights are in the [April 2023 final rule](https://www.govinfo.gov/content/pkg/FR-2023-04-12/html/2023-07115.htm). The rest is in the April 2026 final rule and its [fact sheet](https://www.cms.gov/newsroom/fact-sheets/contract-year-2027-medicare-advantage-part-d-final-rule).

**The 2027 measurement year starts on January 1, 2027.** It feeds the 2029 ratings, so plan against that list.

## Which packages touch a star

Most clinical star measures are HEDIS measures owned by NCQA. This repository holds no HEDIS logic. The packages below are eCQMs on the same topics, built for clinicians and hospitals. Their populations differ, so **never use an eCQM rate to calculate or predict a star**. Use your certified HEDIS vendor for that.

| Star measure | Package here | How close |
|---|---|---|
| Breast Cancer Screening | [breast-cancer-screening](/measures/breast-cancer-screening) | Same topic |
| Colorectal Cancer Screening | [colorectal-cancer-screening](/measures/colorectal-cancer-screening) | Same topic |
| Controlling Blood Pressure | [controlling-high-blood-pressure](/measures/controlling-high-blood-pressure) | Same topic |
| Diabetes Care, Blood Sugar Controlled | [diabetes-glycemic-status-assessment-greater-than-9](/measures/diabetes-glycemic-status-assessment-greater-than-9) | Same topic, opposite direction: it counts poor control |
| Diabetes Care, Eye Exam | [diabetes-eye-exam](/measures/diabetes-eye-exam) | Same topic |
| Kidney Health Evaluation | [kidney-health-evaluation](/measures/kidney-health-evaluation) | Same topic |
| Special Needs Plan Care Management | [snp-care-management](/measures/snp-care-management) | Same measure, AI-written draft; leaves the stars in 2029 |
| Drug adherence, readmissions, surveys, complaints, appeals | None | Nothing here |

The [full table](https://github.com/FHIR-IQ/openquality/blob/main/docs/star-ratings.md) covers more measures.

## The other four systems

**Hospitals.** Mortality, safety, readmission and patient experience weigh 22% each, and timely and effective care 12%. Hospitals are grouped by how many measure groups they report, then clustered into stars. In 2026 a hospital in the lowest quarter for safety could not get more than 4 stars. From 2027 it loses one star, with a floor of 1 ([42 CFR 412.190](https://www.ecfr.gov/current/title-42/section-412.190)). Packages: [safe-use-of-opioids-concurrent-prescribing](/measures/safe-use-of-opioids-concurrent-prescribing) and [abdomen-ct-contrast](/measures/abdomen-ct-contrast) are on measure topics in the timely care group. We could not confirm the current measure list on a CMS page, so check QualityNet.

**Nursing homes.** Start with the inspection stars. Add one for five-star staffing, or take one away for one-star staffing. Do the same for quality measures. A one-star inspection rating can rise by only one star ([Five-Star guide](https://www.cms.gov/medicare/provider-enrollment-and-certification/certificationandcomplianc/downloads/usersguide.pdf), September 2026). Seven drafts follow rated quality measures, such as [nursing-home-pressure-ulcers-long-stay](/measures/nursing-home-pressure-ulcers-long-stay). CMS risk-adjusts three of the seven (walking, pressure ulcers and catheters). The drafts do not.

**Home health.** Each agency's score on seven measures is placed in a national tenth, worth 0.5 to 5. A score that is not clearly different from the national median moves half a point toward the middle. The average is rounded and mapped to stars. You need 5 of the 7 measures ([methodology](https://www.cms.gov/files/document/quality-patient-care-star-ratings-methodologyjuly-2024.pdf), July 2024). Six drafts cover six of the seven, such as [home-health-improvement-bathing](/measures/home-health-improvement-bathing), without risk adjustment.

**Dialysis.** Measures are averaged in four domains, and the third counts half as much as the others. The cut points are fixed from a baseline, so one facility can gain a star without another losing one ([Quarterly Dialysis Facility Care Compare guide](https://dialysisdata.org/sites/default/files/content/Methodology/Guide%20to%20QDFCC_0.pdf)). Four Kt/V drafts, such as [dialysis-adequacy-adult-hemodialysis](/measures/dialysis-adequacy-adult-hemodialysis), sit in that third domain. The [hypercalcemia draft](/measures/dialysis-hypercalcemia) asks only whether calcium was reported. That is not the star measure.

## Working on a star through the year

The dates for plan previews come from the [2027 Rate Announcement](https://www.cms.gov/files/document/2027-announcement.pdf). The rest is the author's advice, not a CMS rule.

| When | For a Medicare Advantage plan |
|---|---|
| January | Fix the measure list for this measurement year. Load past screenings and prior-year claims |
| February to June | Close gaps that need a visit or test. Start with members who have several |
| Monthly | Count the denominator, exclusions and numerator separately. Investigate any sudden move |
| July to October | Reach members whose adherence is slipping. Late refills cannot be made up in December |
| August | First plan preview: check your own data |
| September | Second plan preview: check cut points and stars |
| October | Ratings published. Compare them with your forecast |
| November and December | Finish visits, collect missing records, and check that exclusions have evidence |

To rank measures, multiply the weight by the stars you could realistically gain, then ask how many members stand between you and the cut point:

```text
Blood pressure at 81%, 4,000 members in the denominator, next cut point 84%
Members needed = (0.84 - 0.81) x 4,000 = 120     weight 3
```

Rank by harm to patients first.

To find gaps in your own data, see [Running measures](https://github.com/FHIR-IQ/openquality/blob/main/docs/running-measures.md).

## Common mistakes

- **Treating an eCQM rate as a star forecast.** The eCQM counts patients with a visit. The star counts a contract's members.
- **Planning against this year's cut points.** They move every year.
- **Reading the wrong year.** The 2027 ratings describe mostly 2025 care. A fix made today cannot change them.
- **Forgetting direction.** Lower is better for readmissions, and for the diabetes eCQM. [Fifteen Measure resources here code the direction backwards](https://github.com/FHIR-IQ/openquality/blob/main/knowledge/corpus/2026-011-improvement-direction-coded-backwards.md).
- **Adding exclusions to lift a rate.** See [Exclusions](/learn/exclusions).
- **Treating to the number.** A reporting threshold is not a personal goal ([blood pressure note](https://github.com/FHIR-IQ/openquality/blob/main/knowledge/cms165/2026-001-reporting-threshold-and-treatment-goal.md)).

An AI agent wrote this page. No human expert has reviewed it yet.

## Sources

All read on 2026-12-31.

- [Medicare 2027 Part C and D Star Ratings Technical Notes](https://www.cms.gov/files/document/2027-star-ratings-technical-notes.pdf), CMS, updated 2026-11-04
- [Contract Year 2027 final rule, 91 FR 17384](https://www.govinfo.gov/content/pkg/FR-2026-04-06/html/2026-06600.htm), CMS, 2026-04-06, and its [fact sheet](https://www.cms.gov/newsroom/fact-sheets/contract-year-2027-medicare-advantage-part-d-final-rule)
- [Contract Year 2024 final rule, 88 FR 22120](https://www.govinfo.gov/content/pkg/FR-2023-04-12/html/2023-07115.htm), CMS, 2023-04-12
- [2027 Rate Announcement](https://www.cms.gov/files/document/2027-announcement.pdf), CMS, April 2026
- [42 CFR 422.166](https://www.ecfr.gov/current/title-42/section-422.166), [422.258](https://www.ecfr.gov/current/title-42/section-422.258) and [412.190](https://www.ecfr.gov/current/title-42/section-412.190), eCFR, as of 2026-12-28
- [About the Quality Rating System](https://www.cms.gov/marketplace/about/health-insurance-quality-initiatives/quality-rating-system), CMS, undated page
- [Five-Star Quality Rating System Technical Users' Guide](https://www.cms.gov/medicare/provider-enrollment-and-certification/certificationandcomplianc/downloads/usersguide.pdf), CMS, September 2026
- [Quality of Patient Care Star Ratings Methodology](https://www.cms.gov/files/document/quality-patient-care-star-ratings-methodologyjuly-2024.pdf), CMS, July 2024
- [Guide to the Quarterly Dialysis Facility Care Compare Report](https://dialysisdata.org/sites/default/files/content/Methodology/Guide%20to%20QDFCC_0.pdf), CMS contractor, October 2026
