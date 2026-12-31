---
id: cms125-2026-004
type: implementation-note
measure: cms/breast-cancer-screening
measureVersion: "0.4.0"
measurementPeriod: 2026
status: open
categories: [terminology, measure-logic, data-mapping]
reporter: aks129
---

## Summary

Two public copies of the CMS125 Mammography value set carry the same version,
20210304, and different codes. One has 97 codes and one has 92. The 92-code list
is the one that matches the 2026 measure. The version number alone does not tell
you which list you loaded, and the choice can change a patient's result.

## Detail

### The two lists

Both are value set `2.16.840.1.113883.3.464.1003.108.12.1018`, version `20210304`.
All codes in both are LOINC.

| | Older list | 2026 list |
|---|---|---|
| Published in | [ecqm-content-cms-2025](https://github.com/cqframework/ecqm-content-cms-2025/blob/30a627013f1c41e00d6386e256d5c0337c375d1a/input/vocabulary/valueset/external/valueset-2.16.840.1.113883.3.464.1003.108.12.1018.json) | [dqm-content-qicore-2025](https://github.com/cqframework/dqm-content-qicore-2025/blob/c0d733412bcc868feaba91d0f87b2e6e607e57a7/input/vocabulary/valueset/external/ValueSet-2.16.840.1.113883.3.464.1003.108.12.1018-20210304.json) |
| Codes | 97 | 92 |
| LOINC version in the expansion | 2.76 | 2.78 |
| Expansion made | 2025-01-10, labelled `20240502` | 2025-08-28 |
| Only in this list | 39150-8, 39152-4, 39153-2, 39154-0, 42168-5, 42169-3, 42174-3, 46342-2, 46354-7, 46355-4 | 103885-0, 103886-8, 103892-6, 103893-4, 103894-2 |

They share 87 codes. The ten that were removed are older codes for full-field
digital mammograms, and LOINC 2.83 marks all ten as discouraged. The five that were added are four codes for
patients with implants and 103892-6, a screening code for digital breast
tomosynthesis.

### Why it happened

The change was deliberate. The CMS release notes for the 2026 measure,
[CMS125v14](https://ecqi.healthit.gov/ecqm/ec/2026/cms0125v14), list exactly these
five additions and ten deletions.

What is easy to miss is where the change was made. Mammography is a grouping value
set: its definition only points to another value set, `...108.11.1047`, without
naming a version. The codes changed in that inner value set, which has its own
version, `20241107`. The outer one still says `20210304`.

### What it does to a result

We ran the same synthetic patient as case B in
[`cms125-2026-003`](https://github.com/FHIR-IQ/openquality/blob/main/knowledge/cms125/test-cases/2026-003-same-mammogram-three-resource-types.md)
in fqm-execution 1.8.5, on 2026-12-30, and changed only the mammogram code and the
value set file.

| Mammogram code | Numerator, older list | Numerator, 2026 list |
|---|---|---|
| 24606-6 (in both) | 1 | 1 |
| 39153-2 (older list only) | 1 | 0 |
| 103892-6 (2026 list only) | 0 | 1 |

All 66 upstream CMS125 test cases pass with either list, so they do not show that
the wrong one is loaded.

## What the implementation guides say

- **A value set and its code list are different things.** [Using CQL with FHIR 2.0.0](https://hl7.org/fhir/uv/cql/using-cql.html)
  separates the definition (the rules) from the expansion (the resulting codes), and
  warns that the expansion depends on code system versions.
- **This exact risk is described.** [CRMI 2.0.0](https://hl7.org/fhir/uv/crmi/STU2/en/version-manifest.html)
  explains that an unpinned expansion can differ by time and place, and that one code
  can move a patient in or out of a numerator.
- **The fix is a manifest.** The [Quality Measure IG 5.0.0](https://hl7.org/fhir/us/cqfmeasures/measure-conformance.html)
  uses a CRMI manifest to record the versions of every dependency, recursively. It
  gives the eCQM Annual Update as a use case. Recursion matters here, because the
  version that changed was one level down.
- **The measure itself does not pin a version.** The CQL and the Measure resource
  refer to Mammography by URL only. The Quality Measure IG allows this and expects
  the version to come from the manifest.

VSAC, where the value sets are published, works the same way. Each expansion is a
[snapshot in time](https://www.nlm.nih.gov/vsac/support/authorguidelines/definitions-and-expansions.html),
and each eCQM annual update has its own expansion profile, such as
`eCQM Update 2025-05-08`.

### What they say about where a mammogram goes

The measure's guidance text sends implementers to the QI-Core mapping page.
[QI-Core 6.0.0](https://hl7.org/fhir/us/qicore/STU6/qdm-to-qicore.html) says there that
an individual study may be shared as a DiagnosticReport, but that a measure looking
for a specific result value should retrieve an Observation. It leaves implementers to
work out the best source for that observation. CMS125 asks whether a mammogram was
done, not for a value, and it follows the Observation pattern. That is how the gap in
[`cms125-2026-002`](https://github.com/FHIR-IQ/openquality/blob/main/knowledge/cms125/2026-002-mammogram-sent-as-report-or-procedure.md)
arises with each side following its own guide: US Core requires servers to support
[Radiology as a DiagnosticReport category](https://hl7.org/fhir/us/core/clinical-notes.html).

## How the measure guidance fits together

No single document tells an implementer everything. For CMS125 you need:

1. **The measure**, for the logic, the measurement period and the guidance text.
2. **The release notes for that year**, for changes to logic and codes. This is where
   the 15 code changes are written down.
3. **The value set expansions for that year**, from VSAC.
4. **QI-Core and US Core**, for how the data should look.
5. **Local mapping**, for how your EHR actually sends it.

The first four are published. The fifth is usually learned in testing.

## Claims, EHR data and chart review

The same question, "did she have a mammogram?", has a different answer depending on
where you look.

| Source | How a mammogram appears | What it can miss |
|---|---|---|
| Claims | A billed service, under procedure codes | Services that were not billed to that payer |
| EHR data | A report, observation, procedure or scanned document, with LOINC, local or no codes | Mammograms done elsewhere, and results held only as text |
| Chart review | A person reads the record and decides | Little that is in the record, but it is slow and usually done on a sample |

**The sources disagree most on referred services.** A study of Medicaid patients at 43
Oregon health centers used manual chart review as the standard. Agreement for breast
cancer screening was moderate for automated EHR extraction (kappa 0.42). For claims it
was substantial, within a range of 0.67 to 0.80 reported for a group of screenings and
flu vaccination. Completed referrals were more often in claims, and ordered or unbilled
services were mostly in the EHR ([Preventive care across three data sources, 2016](https://doi.org/10.1016/j.amepre.2016.07.004)).
The data are from 2011, so read this as the shape of the problem, not today's rates.

**The codes differ too.** Every code in this measure's Mammography value set is LOINC.
Turning a claim into FHIR does not make it count, because a claim carries procedure
codes. Someone has to map it and be able to defend the mapping.

**One topic can be several measures.** In the [2026 Medicare Part B claims version](https://qpp.cms.gov/docs/QPP_quality_measure_specifications/Claims-Registry-Measures/2026_Measure_112_MedicarePartBClaims.pdf)
(Quality ID 112), the clinician submits a code stating that the mammogram results were
documented and reviewed. The report can be one the patient brought in. The eCQM looks for
a coded result in the data. A rate from one is not a check on the other.

### From abstractors to digital measures

An abstractor who opens a chart and finds a scanned mammogram report counts it. The
person supplies the mapping without writing it down. A digital measure has no such
step: the evidence has to arrive in the expected resource, with an expected code and
status, or it does not exist.

The move is under way:

- **CMS** plans to move its programs to digital quality measures, and lists [less manual chart
  review](https://ecqi.healthit.gov/sites/default/files/CMS-Digital-Quality-Measures-101-Fact-Sheet.pdf)
  as a benefit. Its [2022 roadmap](https://ecqi.healthit.gov/sites/default/files/CMSdQMStrategicRoadmap_032822.pdf)
  also says some chart-abstracted measures may not be fully digitized soon, because they
  depend on clinical judgment.
- **NCQA** plans to end its hybrid method, which samples charts, [by measurement year 2029](https://www.ncqa.org/resources/hedis-electronic-clinical-data-systems-ecds-reporting/).
  It moved breast cancer screening to electronic reporting only [in 2023](https://www.ncqa.org/blog/transition-to-ecds-reporting-breast-cancer-screening/).
  Claims are still an accepted source there.

Our reading, not a statement from either body: a drop in a rate after going digital can
mean that care changed, or that an abstractor's unwritten rule was never turned into a
mapping. Chart review is the best way to tell which. Before retiring it, compare both on
the same patients and write down every reason they differ. Those reasons belong in a
shared record like this one.

## What to do

1. Load the expansions for your measurement period, all from one release.
2. Record the expansion date, the code system version and the number of codes. The value
   set version is not enough.
3. Check for a code that changed. For CMS125 in 2026, 103892-6 should be in the list and
   39153-2 should not.
4. Count the mammograms in your data that use codes outside the list, and the resource
   type each one arrives in.
5. Check again each year. This entry covers 2026 only.

## Resolution

Open. The two lists are explained by the 2026 release notes, so this is not recorded as
a defect in the measure. We have not compared the other value sets this measure uses.

Sources were read on 2026-12-30.
