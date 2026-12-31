---
title: Exclusions and exceptions
summary: Who may leave a measure, what evidence that takes, how it changes the rate, and how to test it, with real logic from the packages here.
section: Measures
order: 20
checked: "2026-12-31"
---
An exclusion takes someone out of a rate for a stated reason. Miss a valid one and you are scored on patients the measure was never meant for. Apply one too widely and patients who need care drop off your list.

The logic below comes from CMS eCQM packages and community drafts in this repository. Other programs use other rules, even on the same topic.

## Five ways to leave a rate

| Name | When it is tested | Who leaves | Example here |
|---|---|---|---|
| Removal | Before the measure starts | Anyone not in the initial population | Telehealth visits in [elder-maltreatment-screen-follow-up](/measures/elder-maltreatment-screen-follow-up) |
| Denominator exclusion | Before the numerator | Everyone who meets it, whether or not they got the care | Hospice in [breast-cancer-screening](/measures/breast-cancer-screening) |
| Denominator exception | After the numerator | Only those who did not get the care and have a valid reason | Declined screening in [depression screening](/measures/preventive-care-and-screening-screening-for-depression-and-follow-up-plan) |
| Numerator exclusion | After the numerator | The case stays in the denominator and leaves the numerator | [severe-obstetric-complications](/measures/severe-obstetric-complications) |
| Measure population exclusion | Before the value is measured | Cases left out of a median or average | Deaths in [median-time-ed-arrival-to-departure](/measures/median-time-ed-arrival-to-departure) |

The eCQI Resource Center defines the [exclusion](https://ecqi.healthit.gov/glossary/denominator-exclusion), the [exception](https://ecqi.healthit.gov/glossary/denominator-exception) and the [numerator exclusion](https://ecqi.healthit.gov/glossary/numerator-exclusion). Exceptions can be medical, patient or system reasons, and only proportion measures use them.

**The same fact can play different roles.** Hospice is a denominator exclusion in breast cancer screening. In [statin therapy](/measures/statin-therapy-for-the-prevention-and-treatment-of-cardiovascular-disease) it is a denominator exception, so a hospice patient who takes a statin still counts as a success. Never copy an exclusion list from one measure to the next.

## The arithmetic

HL7's [quality measure guide](https://hl7.org/fhir/us/cqfmeasures/measure-conformance.html) gives this formula for a proportion:

```text
rate = (numerator - numerator exclusions)
       / (denominator - denominator exclusions - denominator exceptions)
```

Take 1,000 patients. Eighty meet an exclusion. Of the 920 left, 500 got the care. Sixty have a documented reason for not getting it, but 20 of those 60 got it anyway.

| Method | Sum | Rate |
|---|---|---|
| Correct: only the 40 without the care are exceptions | 500 / (1,000 - 80 - 40) | 56.8% |
| Wrong: all 60 removed as if excluded | 480 / (1,000 - 80 - 60) | 55.8% |
| Wrong: nobody removed | 500 / 1,000 | 50.0% |

The third row assumes that none of the 80 got the care.

## Patterns you will meet

These come from three shared libraries: [Hospice](https://github.com/FHIR-IQ/openquality/blob/main/measures/cms-fhir-2026/lib-hospice/cql/Hospice.cql), [PalliativeCare](https://github.com/FHIR-IQ/openquality/blob/main/measures/cms-fhir-2026/lib-palliativecare/cql/PalliativeCare.cql) and [AdvancedIllnessandFrailty](https://github.com/FHIR-IQ/openquality/blob/main/measures/cms-fhir-2026/lib-advancedillnessandfrailty/cql/AdvancedIllnessandFrailty.cql). MP is the measurement period.

| Define | Evidence it accepts | Time test |
|---|---|---|
| "Has Hospice Services" | Inpatient discharge to hospice | Stay ends during the MP |
| | Hospice encounter, assessment, procedure or diagnosis | Overlaps the MP |
| | Hospice order | Written during the MP |
| "Has Palliative Care in the Measurement Period" | Assessment, diagnosis, encounter or procedure | Overlaps the MP |
| "Has Criteria Indicating Frailty" | Device order | Written during the MP |
| | Record of equipment in use | Ends during the MP |
| | Frailty diagnosis, encounter or symptom | Overlaps the MP |
| "Has Advanced Illness in Year Before or During Measurement Period" | Diagnosis | **Starts** in the year before the MP, or during it |
| "Has Dementia Medications in Year Before or During Measurement Period" | Active prescription | Overlaps the same two years |
| "Is Age 66 or Older Living Long Term in a Nursing Home" | Housing status assessment | The **last** one by the end of the MP says nursing home |

### Frailty needs a partner, except at 81

Breast cancer screening uses this define:

```text
define "Is Age 66 or Older with Advanced Illness and Frailty":
   AgeInYearsAt(date from end of "Measurement Period")>= 66
    and "Has Criteria Indicating Frailty"
    and ( "Has Advanced Illness in Year Before or During Measurement Period"
        or "Has Dementia Medications in Year Before or During Measurement Period"
    )
```

A walker alone does not exclude anyone from that measure. [Controlling high blood pressure](/measures/controlling-high-blood-pressure) uses a different define. There, frailty alone is enough from age 81, and ages 66 to 80 still need both parts. Tests `DENEXFail-Age80FrailtyOnly` and `DENEXPass-Age81FrailtyOnly` pin down that edge.

## Look-back windows

A window has a start, an end, and a rule for which date must fall in it. The third part is easy to miss.

**An old diagnosis can fail, even if it is still true.** The advanced illness test asks whether the condition *starts* in the window. In the breast cancer package's tests, for 2026:

| Test case | Dementia onset | Excluded? |
|---|---|---|
| `DENEXPass-AdvIllnessDxWithin2Yrs` | 2025-01-01 | Yes |
| `DENEXFail-AdvIllnessDxBefore2Yrs` | 2023-12-31 | No |

The second patient has no recorded end date for the condition and still stays in the measure. A query for "active dementia" would wrongly exclude them.

**Some windows have no start.** A double mastectomy counts whenever it happened, as long as it was by the end of the period ("Bilateral Mastectomy Procedure"). If your extract holds two years of history, you will miss a surgery from 2009. Load a lifetime of surgical history for these.

**A missing start date is a trap.** When an active condition's onset has an end and no start, the engine used here can read it as present for all time. See [corpus-2026-014](https://github.com/FHIR-IQ/openquality/blob/main/knowledge/corpus/2026-014-condition-with-an-unknown-start.md).

## Evidence and the audit trail

Keep enough to rebuild the decision a year later. For each excluded person, store:

| Field | Example |
|---|---|
| Measure, version, period | CMS125FHIR, package 0.4.0, 2026 |
| Define that was true | "Bilateral Mastectomy Procedure" |
| Source record | Procedure id, system it came from |
| Code, value set OID and release | The code found, and the VSAC release used |
| Date tested | Date of the procedure |
| Who recorded it, and when | Clinician or claim, entry date |

Three rules help:

1. **Record the fact, not the outcome.** "Hospice enrollment on March 3" is evidence. "Excluded from measure" is not.
2. **Keep every reason that was true.** If one is later withdrawn, another may still hold.
3. **Check status.** A draft order or an entered-in-error record is not evidence. `DENEXFail-HospiceServiceRequestDraft` tests this in the blood pressure package.

This list is the author's advice. Your program's audit rules come first.

## Negation: "not done" needs a reason

An empty chart is not an exception. Someone must record that the care was considered and not given, and why. [QI-Core](https://hl7.org/fhir/us/qicore/negation.html) asks for four things: what was not done, a clear marker that it was not done, when that was recorded, and the reason.

From the statin package, define "Has Medical Reason for Not Ordering Statin Therapy" ([source](https://github.com/FHIR-IQ/openquality/blob/main/measures/cms-dqm-2026/statin-therapy-for-the-prevention-and-treatment-of-cardiovascular-disease/cql/CMS347FHIRStatinPreventionTxCVD.cql), shortened to one of its three statin groups):

```text
exists ( [MedicationNotRequested: "High Intensity Statin Therapy"] NoStatinTherapyOrdered
    with "Qualifying Encounter During Day of Measurement Period" QualifyingEncounter
      such that NoStatinTherapyOrdered.authoredOn during day of QualifyingEncounter.period
        and NoStatinTherapyOrdered.status in { 'active', 'completed' }
        and NoStatinTherapyOrdered.reasonCode in "Medical Reason"
)
```

The record must be dated on the visit day and carry a coded reason. Free text in a note will not pass. Nor will a patient's refusal: this define accepts medical reasons only.

In FHIR the marker depends on the resource:

| What did not happen | Marker | Where the reason goes |
|---|---|---|
| Drug or service order | `doNotPerform` is true | `reasonCode` |
| Procedure | `status` is `not-done` | `statusReason` |
| Screening (observation) | `status` is `cancelled` | An extension, read in CQL as `notDoneReason` |

**Compare two copies of one measure.** The heart failure beta blocker measure is in two collections. The [later copy](https://github.com/FHIR-IQ/openquality/blob/main/measures/cms-dqm-2026/heart-failure-hf-beta-blocker-therapy-for-left-ventricular-systolic-dysfunction-lvsd/cql/CMS144FHIRHFBetaBlockerForLVSD.cql) checks for a medical or patient reason. In the [other copy](https://github.com/FHIR-IQ/openquality/blob/main/measures/cms-fhir-2026/heart-failure-hf-beta-blocker-therapy-for-left-ventricular-systolic-dysfunction-lvsd/cql/CMS144FHIRHFBetaBlockerTherapyforLVSD.cql) those lines are commented out upstream. There, any "not ordered" record on the visit day is an exception, with or without a reason. A define's name does not prove what it checks.

## Over-exclusion is a risk too

A missed exclusion hurts your rate, so someone will look for it. A false one helps your rate, so it can stay hidden, and it takes a patient off the outreach list.

Watch for these signs (the author's advice, not a CMS list):

- The exclusion share rises while the population is steady.
- One clinic or vendor excludes far more than its peers.
- One reason appears for many patients on one day.
- Exclusions are searched for only among patients with a gap. Test everyone, or the rate is biased.

Count exclusions by reason every month, and have a clinician read a random sample. Never add a diagnosis or an exclusion to improve a rate. CMS audits schizophrenia coding in nursing homes, where that diagnosis removes a resident from the antipsychotic measure. Inaccurate coding drops the quality rating to one star for six months ([Five-Star guide](https://www.cms.gov/medicare/provider-enrollment-and-certification/certificationandcomplianc/downloads/usersguide.pdf), September 2026).

An excluded patient may still need care.

## How to test exclusions

For each reason, write at least these cases. This list is also the author's advice:

1. The reason is true, with the date well inside the window: excluded.
2. The date is on the first day and on the last day of the window: excluded.
3. The date is one day outside, on each side: not excluded.
4. The record is draft, cancelled or entered in error: not excluded.
5. Half of a two-part rule, such as frailty without advanced illness: not excluded.
6. For an exception: the reason is true **and** the care was given. The patient counts in the numerator, not as an exception.

The breast cancer package has 48 exclusion cases among its 66: 35 that must be excluded and 13 that must not. The depression package covers point 6 with `DENEXCEPFail-AdultPtReasonForNoDepScreenandDepScreenAWeekAgo`.

One command runs a package's cases:

```text
$ pnpm oq test measures/community/elder-maltreatment-screen-follow-up
MATCHES  community/elder-maltreatment-screen-follow-up  44/44 cases match
```

A pass is not the end. In the obstetric package, the measure file names a numerator exclusion with different capital letters from the CQL. The engine used here raises no error and excludes nobody, so the complication rate reads too high ([cms1028-2026-001](https://github.com/FHIR-IQ/openquality/blob/main/knowledge/cms1028/2026-001-exclusion-criterion-names-no-definition.md)). **An exclusion count of zero is a question, not a result.**

Test cases can be wrong as well. Seven published falls cases contradict their own measure ([cms1017-2026-001](https://github.com/FHIR-IQ/openquality/blob/main/knowledge/cms1017/2026-001-test-cases-that-contradict-the-measure.md)). Find out which side is wrong first.

## How SQL gets exclusions wrong

**`NOT IN` with a null removes everyone.** Three patients, one in hospice, and one hospice row with no patient id:

```sql
SELECT COUNT(*) FROM denominator
WHERE patient_id NOT IN (SELECT patient_id FROM hospice);      -- 0

SELECT COUNT(*) FROM denominator d
WHERE NOT EXISTS (SELECT 1 FROM hospice h
                  WHERE h.patient_id = d.patient_id);          -- 2
```

**A join counts reasons, not people.** Patient B is in both hospice and palliative care:

```sql
SELECT COUNT(*) FROM denominator d
JOIN exclusion e ON e.patient_id = d.patient_id;               -- 2

SELECT COUNT(DISTINCT d.patient_id) FROM denominator d
JOIN exclusion e ON e.patient_id = d.patient_id;               -- 1
```

We ran all four in SQLite. The comments show the results.

**Other common slips:**

- An exception is applied before the numerator. The maltreatment draft gets the order right: `CASE WHEN not_eligible = 1 AND performance_met = 0 THEN 1 ELSE 0 END AS denominator_exception`.
- "Do not order" records are read as orders. A row with `doNotPerform` true sits in the same table as real prescriptions. Miss the flag and a refusal becomes a success.
- "Overlaps" is written as "starts in". Hospice that began last year and continues into January is lost.
- Excluded people are deleted from the output. Keep their rows, with a flag.

The [hospice visits draft](https://github.com/FHIR-IQ/openquality/blob/main/measures/community/hospice-visits-last-days-of-life/sql/hospice-visits-last-days-of-life.sql) joins its reasons with `UNION`, so each patient appears once, then sets a flag in the final row.

For the data behind these rules, see [EHR data quality](/learn/ehr-data-quality) and [Claims data quality](/learn/claims-data-quality).

The community drafts named here were written by AI agents from public specifications, and await human clinical review. An AI agent also wrote this page. No human expert has reviewed it yet.

## Sources

All read on 2026-12-31.

- [Denominator exclusion](https://ecqi.healthit.gov/glossary/denominator-exclusion), [Denominator exception](https://ecqi.healthit.gov/glossary/denominator-exception) (updated 2026-06-09) and [Numerator exclusion](https://ecqi.healthit.gov/glossary/numerator-exclusion), eCQI Resource Center
- [Quality Measure Implementation Guide, measure conformance](https://hl7.org/fhir/us/cqfmeasures/measure-conformance.html), HL7
- [QI-Core, negation](https://hl7.org/fhir/us/qicore/negation.html), HL7. The packages here use QI-Core 6.0.0, whose profile names can differ from the current page
- [Five-Star Quality Rating System Technical Users' Guide](https://www.cms.gov/medicare/provider-enrollment-and-certification/certificationandcomplianc/downloads/usersguide.pdf), CMS, September 2026
- CQL, SQL, test cases and knowledge entries in [this repository](https://github.com/FHIR-IQ/openquality), linked where they are used
