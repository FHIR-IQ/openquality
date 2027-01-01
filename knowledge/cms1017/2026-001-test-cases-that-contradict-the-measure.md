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

Version 1.0.000, a draft in another upstream repository
([dqm-content-qicore-2025](https://github.com/cqframework/dqm-content-qicore-2025/tree/c0d733412bcc868feaba91d0f87b2e6e607e57a7)),
changes the CQL and all seven cases. This library does not carry it. On 2027-01-01 we
ran the measure in its
[published bundle](https://github.com/cqframework/dqm-content-qicore-2025/blob/c0d733412bcc868feaba91d0f87b2e6e607e57a7/bundles/measure/CMS1017FHIRHHFI/CMS1017FHIRHHFI-bundle.json),
unedited, and compared population counts only. All seven match the cases inside that
bundle. The draft also keeps its cases under `input/tests`, and there one differs:
`NUMEXPass-1stEncExcluded2ndEncNumHit`, which the draft's test list calls
`NUMERPass-1stEncExcluded2ndEncNumHit`, expects a numerator exclusion of 1 and gets 0.
The bundle's copy expects 0.

Those matches do not show that the cases are right. In 1.0.000,
`hasDiagnosisNotPresentOnAdmissionOrNull` applies `exists` to a list of lists. A claim
that passes its other filters passes the check whether or not it lists a fall. When we
flattened that list and changed nothing else, three of the seven stopped matching:
`DENEXFail-MajorInjuryPOAandNPOA`, `NUMERPass-MajorInjuryPOAandModInjNPOA` and
`NUMERPass-TwoInjuriesOnePOAOneNPOAOneFallNPOA`. Version 1.0.006 in
[dqm-content-cms-2027](https://github.com/cqframework/dqm-content-cms-2027/blob/1467b811717bc6e9ec38e10d6d4b8d7eb9093998/input/cql/CMS1017FHIRHHFI.cql)
no longer has that function. We have not run it.
