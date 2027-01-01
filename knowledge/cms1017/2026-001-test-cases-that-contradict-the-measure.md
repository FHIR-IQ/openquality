---
id: cms1017-2026-001
title: Seven falls test cases cannot pass as published
type: defect
measure: cms/hospital-harm-falls-with-injury
measureVersion: "0.2.0"
measurementPeriod: 2026
status: open
categories: [test-data]
reporter: claude
---

## Summary

Seven of the upstream CMS1017 test cases do not match the published CQL. In each one
the cause is the case, not the logic. An implementer who sees these failures should
not change the measure to make them pass.

## Detail

| Case | What is wrong in it |
|---|---|
| `DENEXFail-MajorInjuryPOAandNPOA` | The claim lists an injury but no fall, and the numerator needs both on the claim |
| `DENEXPass-Enc1FallPOAEnc2FallNPOA…` | Claims reference an encounter that is not there, an ICD-10-CM code is labelled SNOMED CT, and conditions are linked through `Encounter.diagnosis`, where the CQL reads `reasonReference`, and carry a profile it does not read |
| `NUMERPass-MajorInjuryPOAandModInjNPOA`, `NUMERPass-TwoInjuriesOnePOAOneNPOAOneFallNPOA` | The encounter carries the profile `qicore-encounter-condition-diagnosis`, so an engine that filters by profile, as this one does, does not see it |
| `NUMEXPass-1stEncExcluded2ndEncNumHit`, `OBSERVFail-MOFailDueToFallPOA` | They expect a numerator exclusion for an encounter that is not in the numerator. Four other cases in the same deck have the same state and expect 0 |
| `OBSERVFail-DenomMOFailsLT12HrIPStayWithFall` | Two different conditions share one id, so `singleton from` meets two items and the engine stops |

For the first, third and fifth rows, repairing only the named fault in a copy gave the
expected counts. For the second row, the repairs give 1 exclusion and 1
numerator, and leave the numerator exclusion at 0 for the reason in the fourth row.
Checked with fqm-execution 1.8 on 2026-12-31.

## Resolution

Open. The cases are kept as upstream published them, so `oq test` reports them as
different.

A later upstream draft, version 1.0.000 in
[dqm-content-qicore-2025](https://github.com/cqframework/dqm-content-qicore-2025/tree/c0d733412bcc868feaba91d0f87b2e6e607e57a7), rebuilds all
seven cases. We compared the files on 2027-01-01 and did not run them. Three still
look wrong:

- `DENEXFail-MajorInjuryPOAandNPOA`: the claims list an injury and no fall.
- `DENEXPass-Enc1FallPOAEnc2FallNPOA…`: one condition has a misspelled profile,
  `qicore-condition-enounter-diagnosis`.
- `NUMEXPass-1stEncExcluded2ndEncNumHit`: it still expects a numerator exclusion.
