---
id: corpus-2026-016
scope: corpus
type: defect
status: open
categories: [terminology, licensing]
reporter: claude
---

## Summary

Nine imported packages use the wording of a CPT code as the code's name in CQL. The
terminology check reads display text only, so it does not report them. `TERMINOLOGY.md`
allows CPT code numbers and not descriptions.

## Detail

A CQL code declaration has a name, a code and an optional display:

```cql
code "<name>": '97802' from "CPT" display '<display text>'
```

The importer strips the display clause, and the validator rejects one that is left. The
name is free text chosen by the author, and upstream often copies the CPT wording into it.
Thirteen codes are declared this way: 77427, 90839, 96112, 96136, 96138, 96156, 96158,
97802, 97803, 97804, 99024, 99211 and 99429. We did not compare each name with the
licensed CPT text, so some may differ from it.

| Package | Codes |
|---|---|
| `cms/appropriate-testing-for-pharyngitis` | 99429 |
| `cms/childhood-immunization-status` | 99211 |
| `cms/closing-the-referral-loop-receipt-of-specialist-report` | 90839, 96112, 96136, 96138, 96156 |
| `cms/diabetes-glycemic-status-assessment-greater-than-9` | 97802, 97803, 97804 |
| `cms/functional-status-assessment-for-total-hip-replacement` | 99024 |
| `cms/oncology-medical-and-radiation-pain-intensity-quantified` | 77427 |
| `cms-dqm/appropriate-treatment-for-upper-respiratory-infection-uri` | 99429 |
| `cms-dqm/preventive-care-and-screening-tobacco-use-screening-and-cessation-intervention` | 96156, 96158, 99024, 99429 |
| `cms-dqm/use-of-high-risk-medications-in-older-adults` | 99211 |

The same names appear in the generated Measure resources, and a few upstream test case
descriptions repeat them. Two packages outside the nine have such descriptions:
`cms-dqm/hiv-annual-retention-in-care` and
`cms-dqm/sexually-transmitted-infection-sti-testing-for-people-with-hiv`.

## Resolution

Open. The website shows the code number instead of the name. The packages keep the
published names, because changing them is a decision for the maintainer. All nine are
already `derived`, since their display text was removed at import. Renaming the codes would
add an entry to each package's `modifications`, and the check would need to read names too.
