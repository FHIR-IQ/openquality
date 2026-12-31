---
id: cms1017-2026-002
title: A fall with no present-on-admission flag counts as an injury
type: defect
measure: cms/hospital-harm-falls-with-injury
measureVersion: "0.2.000"
measurementPeriod: 2026
status: open
categories: [measure-logic, cql]
reporter: claude
---

## Summary

In the published CQL, a claim diagnosis with no present-on-admission flag meets the
injury test whatever the diagnosis is. A patient who fell and was not hurt is counted as
a fall with injury when the fall itself is billed without a flag.

## Detail

`Encounter Where A Fall And Major Injury Occurred Not POA`, and the same definition for
moderate injury, filter the claim diagnoses like this:

```cql
where MajorFallOccurred.onAdmission is null
  or MajorFallOccurred.onAdmission in "Not Present On Admission or Documentation Insufficient to Determine"
    and ( MajorFallOccurred.diagnosis in "Major Injuries"
        or MajorFallOccurred.diagnosis.getCondition ( ).code in "Major Injuries"
    )
```

`and` binds before `or` in CQL, so the injury value set is checked only when a flag is
present. The indentation suggests that one was meant to apply to both.

We took the upstream case `NUMERPass-RVBMI`, whose claim lists a fall and an injury with no
flags, and changed only the claim:

| Claim diagnoses | Flag | Numerator, published CQL | Numerator, corrected copy |
|---|---|---|---|
| Fall and injury | None | 1 | 1 |
| Fall and injury | N | 1 | 1 |
| Fall only | N | 0 | 0 |
| **Fall only** | **None** | **1** | **0** |

No published case has a fall, no injury and no flag, so the test deck does not show this.

The function that decides whether the fall itself was present on admission,
`hasDiagnosisNotPresentOnAdmissionOrNull`, mixes `and` and `or` in the same way. We did not
test what that changes.

The rate comes out too high wherever flags are missing. A claim can lack them for a good
reason: some diagnosis codes and some hospitals are exempt from reporting the flag.

## Resolution

Open. In the corrected copy the two flag conditions are in parentheses:

```cql
where ( MajorFallOccurred.onAdmission is null
    or MajorFallOccurred.onAdmission in "Not Present On Admission or Documentation Insufficient to Determine" )
  and ( ... )
```

The package here keeps the published text. This has not been reported to the measure
steward. Until it is settled, list the numerator encounters whose claim has no injury
diagnosis before you act on the rate.
