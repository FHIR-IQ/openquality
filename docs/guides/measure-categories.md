---
title: Measure categories
summary: How the website sorts measures by program, payment, timing, scoring and enrollment, with a real example of each and how to spot it in the files.
section: Measures
order: 10
checked: "2026-12-31"
---
This page sorts measures in five ways. Each one answers a different question:

| Question | Category |
|---|---|
| Who asks for it? | Program family |
| What does it do to payment? | Value-based care or pay-for-reporting |
| Can I still change the answer? | Retrospective or prospective use |
| What kind of number is it? | Proportion, ratio, continuous variable or cohort |
| Who has to be enrolled, and for how long? | Continuous enrollment, episode-based, or none |

The filters on the website follow these ideas, with two differences. The payment tags sit in the Program filter. The Enrollment filter says only whether continuous enrollment is required, and a separate Counts filter tells patients from stays, visits or records.

**Timing is partly a guess.** A measure that counts patients is filed as prospective, and one that counts events as retrospective, unless its logic was read and says otherwise. The measure page gives the reason where it was read. The list is in [measure-traits.yaml](https://github.com/FHIR-IQ/openquality/blob/main/docs/guides/data/measure-traits.yaml).

A measure can sit in several families. Breast cancer screening is used for clinicians, ACOs and health plans, under different specifications. The grouping is this project's own, not a CMS list. The program data is in [program-families.yaml](https://github.com/FHIR-IQ/openquality/blob/main/docs/guides/data/program-families.yaml), and it uses the program codes of the CMS Measures Inventory Tool (CMIT).

**Versions matter.** CMS programs can use the same measure under different specifications. A package follows one of them. Its tags are the programs that use that version, and its page lists the programs that use other versions separately.

**A category describes the measure, not the package.** A tag such as "Medicare" means a CMS program lists the measure. It does not mean the package here is approved for reporting to that program.

## By program family

| Family | What it covers | Example here |
|---|---|---|
| Medicare | Any program for Original Medicare, Medicare Advantage or Part D | [hospice-visits-last-days-of-life](/measures/hospice-visits-last-days-of-life) |
| Health plans | Part C and D Star Ratings; the Marketplace Quality Rating System | [snp-care-management](/measures/snp-care-management) |
| Medicaid | Child and Adult Core Sets, health homes, long-term services and supports | [contraceptive-care-all-women](/measures/contraceptive-care-all-women) |
| ACO | Medicare Shared Savings Program with its APP Plus measure set, and ACO models | [controlling-high-blood-pressure](/measures/controlling-high-blood-pressure) |

**How to tell.** Look up the measure's CMIT number, or its title, in the [CMS measure inventory](https://github.com/FHIR-IQ/openquality/blob/main/docs/cms-measure-inventory.md). The READMEs of the AI-written drafts also have a line that starts "CMS programs that list this measure".

**How it changes the work.** The program decides who is counted. A clinician program counts patients with a visit. A health plan counts members, seen or not. A state counts beneficiaries. The same clinical topic gives three different rates, and none of them is wrong.

### Medicaid

States report the Core Sets. They must report the whole Child Core Set and the behavioral health measures in the Adult Core Set. States with a health home program must report the Health Home Core Set ([42 CFR 437.15](https://www.ecfr.gov/current/title-42/section-437.15)). For federal fiscal year 2026 that means 25 child measures and 10 adult behavioral health measures ([91 FR 43643](https://www.federalregister.gov/documents/2026/07/16/2026-14359/medicaid-and-childrens-health-insurance-program-chip-generic-information-collection-activities)).

### ACOs and APP Plus

ACOs in the Shared Savings Program must report the APP Plus measure set ([42 CFR 425.510](https://www.ecfr.gov/current/title-42/section-425.510)). For 2026 it has eight measures ([CMS, December 2025](https://www.cms.gov/sites/default/files/2025-12/py2026_performance_score_40th_percentile.pdf)). The ACO reports five of them:

| Quality ID | 2026 eCQM | Package on the topic |
|---|---|---|
| 001 | CMS122v14 | [diabetes-glycemic-status-assessment-greater-than-9](/measures/diabetes-glycemic-status-assessment-greater-than-9) |
| 112 | CMS125v14 | [breast-cancer-screening](/measures/breast-cancer-screening) |
| 113 | CMS130v14 | [colorectal-cancer-screening](/measures/colorectal-cancer-screening) |
| 134 | CMS2v15 | [preventive-care-and-screening-screening-for-depression-and-follow-up-plan](/measures/preventive-care-and-screening-screening-for-depression-and-follow-up-plan) |
| 236 | CMS165v14 | [controlling-high-blood-pressure](/measures/controlling-high-blood-pressure) |

The eCQM versions are on the [eCQI Resource Center](https://ecqi.healthit.gov/reporting-option/app-plus). The packages are draft FHIR translations, not those published versions. The other three measures are the CAHPS for MIPS survey (321) and two that CMS works out from claims: readmissions (479) and admissions for patients with multiple chronic conditions (484).

**For 2027 the set stays at the same eight.** The [2027 final rule](https://www.cms.gov/newsroom/fact-sheets/calendar-year-cy-2027-medicare-physician-fee-schedule-final-rule-cms-1848-f-medicare-shared-savings) (November 2026) removed two measures that had been planned for later years: substance use disorder treatment (305) and adult immunization (493). It also:

- keeps MIPS CQMs as a way to report. CMS's December 2025 document said 2026 would be the last year, so older slides are out of date;
- adds a new way to report, called Medicare eCQMs.

Among ACO models, [ACO REACH](https://www.cms.gov/priorities/innovation/innovation-models/aco-reach) ends its last performance year on December 31, 2026. [LEAD](https://www.cms.gov/priorities/innovation/innovation-models/lead) follows on January 1, 2027.

## By payment

**Value-based care** here means results on measures change what an organization is paid or keeps. **Pay-for-reporting** means payment depends on sending the data. A poor score costs nothing directly.

| Program | What is at stake |
|---|---|
| **Value-based care** | |
| MIPS | Payment moves up or down with the final score ([42 CFR 414.1405](https://www.ecfr.gov/current/title-42/section-414.1405)) |
| Hospital Value-Based Purchasing | Hospital payments adjusted for quality of care ([CMS](https://www.cms.gov/medicare/quality/value-based-programs/hospital-purchasing)) |
| Hospital Readmissions Reduction | Cut of up to 3% ([42 CFR 412.152](https://www.ecfr.gov/current/title-42/section-412.152)) |
| Hospital-Acquired Condition Reduction | 1% cut for the worst quarter of hospitals ([CMS](https://www.cms.gov/medicare/quality/value-based-programs/hospital-acquired-conditions)) |
| Skilled Nursing Facility VBP | 2% withheld, part of it paid back by score ([CMS](https://www.cms.gov/medicare/quality/nursing-home-improvement/value-based-purchasing)) |
| Home Health VBP | Up to 5% either way ([42 CFR 484.345](https://www.ecfr.gov/current/title-42/section-484.345)) |
| ESRD Quality Incentive Program | Cut of up to 2% ([CMS 2026 report](https://mmshub.cms.gov/sites/default/files/2026-CMS-Needs-and-Priorities-Report-508.pdf)) |
| Shared Savings Program | Quality decides the share of savings an ACO keeps ([42 CFR 425.512](https://www.ecfr.gov/current/title-42/section-425.512)) |
| Medicare Advantage stars | Higher payment benchmark at 4 stars or more ([42 CFR 422.258](https://www.ecfr.gov/current/title-42/section-422.258)) |
| **Pay-for-reporting** | |
| Hospital Inpatient Quality Reporting | A quarter of the annual payment update |
| Hospital Outpatient Quality Reporting | 2 percentage points ([42 CFR 419.46](https://www.ecfr.gov/current/title-42/section-419.46)) |
| Ambulatory surgery, inpatient psychiatry, rehabilitation, long-term care hospital, skilled nursing | 2 percentage points |
| Home health | 2% |
| Hospice | 4% since fiscal year 2024 |
| Cancer hospitals and rural emergency hospitals | No payment effect; results are published |

Rows without a link come from the [CMS 2026 report](https://mmshub.cms.gov/sites/default/files/2026-CMS-Needs-and-Priorities-Report-508.pdf) (March 2026). The Marketplace ratings and the Medicaid Core Sets carry neither tag. A state may still tie its own payments to them.

**Examples.** [dialysis-adequacy-adult-hemodialysis](/measures/dialysis-adequacy-adult-hemodialysis) is on the ESRD Quality Incentive Program list, so it is value-based. [abdomen-ct-contrast](/measures/abdomen-ct-contrast) is in Hospital Outpatient Quality Reporting, so it is pay-for-reporting.

**How it changes the work.** For pay-for-reporting, the first risk is a missed deadline or an incomplete file. For value-based care, it is the score itself. A measure can be both: home health agencies send data once, and it feeds the reporting program and the purchasing model.

## By timing

This tag is about how you can use the result, not about the formula.

**Retrospective:** the answer is settled when the event is over. [hospital-harm-pressure-injury](/measures/hospital-harm-pressure-injury) looks at a finished hospital stay. You can learn from the case, but you cannot close it. The work is prevention and review.

**Prospective use:** an open gap can still be closed before the period ends. In [colorectal-cancer-screening](/measures/colorectal-cancer-screening), a patient without a test in March can have one in October. The work is a list of names, updated often.

Some measures can also go backwards. [controlling-high-blood-pressure](/measures/controlling-high-blood-pressure) uses the most recent day with a reading. A patient who counts as controlled in June can fall out in November.

**How to tell.** Read the numerator in `cql/`:

- It looks inside a stay, or ends at discharge: retrospective.
- It accepts an event on any day of the measurement period, or in a look-back that runs to the end of the period: prospective.
- It takes the `Last(...)` event: prospective, and it can reverse.

## By scoring

| Scoring | What it gives | Example |
|---|---|---|
| Proportion | A share: numerator over denominator, 0 to 100% | [breast-cancer-screening](/measures/breast-cancer-screening) |
| Ratio | One count over a different count | [hospital-harm-falls-with-injury](/measures/hospital-harm-falls-with-injury): stays with an injury from a fall, over days in hospital |
| Continuous variable | A value for each case, then a median or average | [median-time-ed-arrival-to-departure](/measures/median-time-ed-arrival-to-departure): minutes in the emergency department |
| Cohort | Only who or what is in the group; no rate | [core-clinical-data-elements-hw-mortality](/measures/core-clinical-data-elements-hw-mortality): stays whose data feeds a model run elsewhere |

The [explorer](/explore) shows how many packages have each. A package with no FHIR Measure file has no scoring there.

**How to tell.** Look for the code in `fhir/Measure-*.json`. It is in `scoring`, or in the `cqfm-scoring` extension on a group:

```bash
grep -o '"code": *"\(proportion\|ratio\|continuous-variable\|cohort\)"' \
  measures/community/median-time-ed-arrival-to-departure/fhir/Measure-*.json | sort -u
```

**How it changes the work.** Only a proportion gives you a clean list of gaps. A ratio needs its second count, such as patient days, from complete data. A median hides the long waits, so read the spread too. A cohort has no good or bad result: check that it is complete. Exceptions exist only in proportion measures ([eCQI](https://ecqi.healthit.gov/glossary/denominator-exception)).

## By enrollment

**Continuous enrollment required.** The person must have been covered for a set time, with only a small gap allowed. Without that rule, a plan or state would be scored on care it could not see. In [contraceptive-care-all-women](/measures/contraceptive-care-all-women) the define reads:

```text
define "Continuously Enrolled":
  exists ("Enrolled Spans In The Year" Span where end of Span same day as end of "Measurement Period Dates")
    and "Number Of Gaps" <= 1
    and "Days Not Enrolled" <= 45
```

The rule differs from measure to measure. [pharmacotherapy-for-opioid-use-disorder](/measures/pharmacotherapy-for-opioid-use-disorder) allows no gap at all.

**Episode-based.** The unit is a stay, a visit or a course of treatment, not a year of coverage. A person can count more than once. [hospital-harm-pressure-injury](/measures/hospital-harm-pressure-injury) counts inpatient stays.

**Not required.** Most clinician eCQMs ask only for an age, a diagnosis or a visit. [breast-cancer-screening](/measures/breast-cancer-screening) needs a qualifying visit and never checks coverage.

**How to tell.** Search the CQL for `[Coverage`. If the logic compares its period with the year, enrollment matters. If it only checks who the payer is, or fills "SDE Payer", it is not an enrollment rule. For episodes, look at the `cqfm-populationBasis` extension: `boolean` means one answer per person. A resource type means one answer per record: `Encounter` for a stay or visit, `ExplanationOfBenefit` for a claim.

**How it changes the work.** Continuous enrollment needs enrollment files, not only claims. It also shrinks the denominator, so a member who joined in March may matter to patients but not to the rate. Episode measures need clean admission and discharge times.

## "Continuous" has two meanings

- **Continuous enrollment** is about people: no long break in coverage.
- **Continuous variable** is about numbers: the result is a measured amount, such as minutes, instead of yes or no.

The two are unrelated. The emergency department measure above is a continuous variable and asks for no enrollment.

## Put it together

| Measure | Family | Payment | Timing | Scoring | Enrollment |
|---|---|---|---|---|---|
| [controlling-high-blood-pressure](/measures/controlling-high-blood-pressure) | Medicare, ACO | Value-based | Prospective, can reverse | Proportion | Not required |
| [abdomen-ct-contrast](/measures/abdomen-ct-contrast) | Medicare | Pay-for-reporting | Retrospective | Proportion | Episode-based |
| [contraceptive-care-all-women](/measures/contraceptive-care-all-women) | Medicaid | Neither | Prospective | Proportion | Continuous |

The third row also shows the limit of a label. A high contraception rate is not a goal in itself, because the method is the patient's choice. Read the package README before you set a target.

Next: [Exclusions](/learn/exclusions), [Star ratings](/learn/star-ratings), or [Anatomy of a measure](/learn/anatomy-of-a-measure).

An AI agent wrote this page. No human expert has reviewed it yet.

## Sources

All read on 2026-12-31. eCFR text is as of 2026-12-28.

- [CMS Program Measure Needs and Priorities](https://mmshub.cms.gov/sites/default/files/2026-CMS-Needs-and-Priorities-Report-508.pdf), CMS, March 2026
- [Performance Year 2026 quality performance standard](https://www.cms.gov/sites/default/files/2025-12/py2026_performance_score_40th_percentile.pdf), CMS, December 2025
- [2027 Physician Fee Schedule final rule: Shared Savings Program fact sheet](https://www.cms.gov/newsroom/fact-sheets/calendar-year-cy-2027-medicare-physician-fee-schedule-final-rule-cms-1848-f-medicare-shared-savings), CMS, 2026-11-04
- [Reporting option: APP Plus](https://ecqi.healthit.gov/reporting-option/app-plus) and [Denominator exception](https://ecqi.healthit.gov/glossary/denominator-exception), eCQI Resource Center
- [42 CFR 412.152](https://www.ecfr.gov/current/title-42/section-412.152), [414.1405](https://www.ecfr.gov/current/title-42/section-414.1405), [419.46](https://www.ecfr.gov/current/title-42/section-419.46), [422.258](https://www.ecfr.gov/current/title-42/section-422.258), [425.510](https://www.ecfr.gov/current/title-42/section-425.510), [425.512](https://www.ecfr.gov/current/title-42/section-425.512), [437.15](https://www.ecfr.gov/current/title-42/section-437.15) and [484.345](https://www.ecfr.gov/current/title-42/section-484.345), eCFR
- [Child and Adult Core Set information collection notice](https://www.federalregister.gov/documents/2026/07/16/2026-14359/medicaid-and-childrens-health-insurance-program-chip-generic-information-collection-activities), CMS, 2026-07-16
- CMS program pages: [Hospital VBP](https://www.cms.gov/medicare/quality/value-based-programs/hospital-purchasing), [HAC Reduction](https://www.cms.gov/medicare/quality/value-based-programs/hospital-acquired-conditions), [SNF VBP](https://www.cms.gov/medicare/quality/nursing-home-improvement/value-based-purchasing), [ACO REACH](https://www.cms.gov/priorities/innovation/innovation-models/aco-reach), [LEAD](https://www.cms.gov/priorities/innovation/innovation-models/lead)
- [Quality Measure Implementation Guide, measure conformance](https://hl7.org/fhir/us/cqfmeasures/measure-conformance.html), HL7
- Medicaid.gov refused automated reading, so Medicaid facts come from the regulation and the Federal Register.
