---
id: corpus-2026-011
title: Fifteen seeded measures code their improvement direction backwards
scope: corpus
type: defect
measurementPeriod: 2026
status: open
categories: [measure-metadata]
reporter: claude
---

## Summary

Fifteen seeded Measure resources code their improvement direction backwards. A scorecard
that trusts `improvementNotation` would call good care bad for these measures, and
list the wrong patients as care gaps.

## Detail

Each Measure states whether a higher (`increase`) or lower (`decrease`) score is
better, in the `cqfm-improvementNotation` extension on its groups. For the packages
below, the code is the opposite of the Improvement Notation on the eCQI Resource
Center's 2026 page for the measure, read on 2026-12-31.

| Measure | Package | Version | Coded upstream | Published by CMS |
|---|---|---|---|---|
| CMS75 | `cms/children-who-have-dental-decay-or-cavities` | 1.1.000 | `increase` | [decrease](https://ecqi.healthit.gov/ecqm/ec/2026/cms0075v14) |
| CMS122 | `cms/diabetes-glycemic-status-assessment-greater-than-9` | 0.5.000 | `increase` | [decrease](https://ecqi.healthit.gov/ecqm/ec/2026/cms0122v14) |
| CMS156 | `cms-dqm/use-of-high-risk-medications-in-older-adults` | 1.0.000 | `increase` | [decrease](https://ecqi.healthit.gov/ecqm/ec/2026/cms0156v14) |
| CMS1056 | `cms/excessive-radiation-dose-or-inadequate-image-quality-for-diagnostic-computed-tomography-in-adults-clinician` | 0.6.000 | `increase` | [decrease](https://ecqi.healthit.gov/ecqm/ec/2026/cms1056v3) |
| CMS1074 | `cms/excessive-radiation-dose-or-inadequate-image-quality-for-diagnostic-computed-tomography-in-adults-facility-iqr` | 0.9.000 | `increase` | [decrease](https://ecqi.healthit.gov/ecqm/hosp-inpt/2026/cms1074v3) |
| CMS1206 | `cms/excessive-radiation-dose-or-inadequate-image-quality-for-diagnostic-computed-tomography-in-adults-facility-oqr` | 0.8.000 | `increase` | [decrease](https://ecqi.healthit.gov/ecqm/hosp-outpt/2026/cms1206v3) |
| CMS2 | `cms/preventive-care-and-screening-screening-for-depression-and-follow-up-plan` | 0.4.001 | `decrease` | [increase](https://ecqi.healthit.gov/ecqm/ec/2026/cms0002v15) |
| CMS22 | `cms/preventive-care-and-screening-screening-for-high-blood-pressure-and-follow-up-documented` | 0.3.000 | `decrease` | [increase](https://ecqi.healthit.gov/ecqm/ec/2026/cms0022v14) |
| CMS50* | `cms/closing-the-referral-loop-receipt-of-specialist-report` | 0.4.000 | `decrease` | [increase](https://ecqi.healthit.gov/ecqm/ec/2026/cms0050v14) |
| CMS68 | `cms/documentation-of-current-medications-in-the-medical-record` | 0.3.000 | `decrease` | [increase](https://ecqi.healthit.gov/ecqm/ec/2026/cms0068v15) |
| CMS69 | `cms/preventive-care-and-screening-body-mass-index-bmi-screening-and-follow-up-plan` | 0.3.000 | `decrease` | [increase](https://ecqi.healthit.gov/ecqm/ec/2026/cms0069v14) |
| CMS133* | `cms/cataracts-20-40-or-better-visual-acuity-within-90-days-following-cataract-surgery` | 0.2.000 | `decrease` | [increase](https://ecqi.healthit.gov/ecqm/ec/2026/cms0133v14) |
| CMS143* | `cms/primary-open-angle-glaucoma-poag-optic-nerve-evaluation` | 0.2.000 | `decrease` | [increase](https://ecqi.healthit.gov/ecqm/ec/2026/cms0143v14) |
| CMS149* | `cms/dementia-cognitive-assessment` | 0.2.000 | `decrease` | [increase](https://ecqi.healthit.gov/ecqm/ec/2026/cms0149v14) |
| CMS349* | `cms/hiv-screening` | 0.3.000 | `decrease` | [increase](https://ecqi.healthit.gov/ecqm/ec/2026/cms0349v8) |

For the measures marked *, the same resource also carries the text "Higher score
indicates better quality", so it contradicts itself.

The population logic is not affected. Numerators and denominators are the same
whichever way the score is read.

CMS1056 shows the mix-up most plainly: the later draft that Open Quality
packages from `dqm-content-qicore-2025` codes it `decrease`.

## What Open Quality does

The packages keep the upstream value: they are copies, and their provenance says
so. `oq score` uses the published direction for these packages and says that it did.
The list is in [direction.ts](https://github.com/FHIR-IQ/openquality/blob/main/packages/runner/src/direction.ts).

## Resolution

Open. The fix belongs upstream. It has not been reported there yet.
