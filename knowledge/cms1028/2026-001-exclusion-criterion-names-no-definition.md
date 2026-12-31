---
id: cms1028-2026-001
title: One numerator exclusion names a definition that does not exist
type: defect
measure: cms/severe-obstetric-complications
measureVersion: "0.3.000"
measurementPeriod: 2026
status: open
categories: [measure-logic, measure-metadata]
reporter: claude
---

## Summary

The numerator exclusion of the first group in the CMS1028 Measure resource points
to a CQL definition by a name that differs in letter case. CQL names are case
sensitive, so the criterion matches nothing.

## Detail

| Where | Name |
|---|---|
| Measure, group 1 `numerator-exclusion` | `SOC with Hysterectomy or Blood Transfusion with Placenta Increta or Placenta Percreta Without Additional SOC` |
| CQL library | `SOC With Hysterectomy Or Blood Transfusion With Placenta Increta Or Placenta Percreta Without Additional SOC` |

An engine that looks the name up exactly finds no such definition. The one used
here (`fqm-execution`) raises no error and answers 0, so an encounter that should be
excluded stays in the numerator, and the complication rate reads too high.

The upstream test case `NUMEXPass-HystWithIncreta` shows it: 1 exclusion is expected
and 0 is returned. Correcting the spelling in a copy of the Measure gives the
expected result. Checked on 2026-12-31.

## Resolution

Open. The package keeps the upstream text, because it is a copy. `oq test` reports
the criterion and does not compare that population. Correct the name in your own
copy before you report this measure.
