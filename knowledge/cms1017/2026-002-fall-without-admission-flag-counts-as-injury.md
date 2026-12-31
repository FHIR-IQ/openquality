---
id: cms1017-2026-002
title: A fall with no present-on-admission flag counts as an injury
type: defect
measure: cms/hospital-harm-falls-with-injury
measureVersion: "0.2.0"
measurementPeriod: 2026
status: open
categories: [measure-logic, cql]
reporter: claude
---

## Summary

In the published CQL, a claim diagnosis with no present-on-admission flag meets the
injury test whatever the diagnosis is. A patient who fell and was not hurt is counted as
a fall with injury when the fall, or any other diagnosis on the encounter's claims, is billed
without a flag.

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
present. The definition's name suggests that it was meant to be checked in both cases.

We took the upstream case `NUMERPass-RVBMI`, whose two claims list a fall and an injury with
no flags, and changed only the claims. We ran it on 2026-12-31 with fqm-execution 1.8.6 and
value set expansions from tx.fhir.org:

| Diagnoses on the encounter's claims (flag) | Numerator, published CQL | Numerator, corrected copy |
|---|---|---|
| Fall (none), injury (none) | 1 | 1 |
| Fall (N), injury (N) | 1 | 1 |
| Fall (N) | 0 | 0 |
| **Fall (none)** | **1** | **0** |
| **Fall (none), injury (Y)** | **1** | **0** |
| **Fall (N), unrelated diagnosis (none)** | **1** | **0** |

N means not present on admission, and Y means present on admission.

No published case has an encounter with an unflagged fall and no injury on any of its claims,
so the test deck does not show this.

The function that decides whether the fall itself was present on admission,
`hasDiagnosisNotPresentOnAdmissionOrNull`, mixes `and` and `or` in the same way. We did not
test what that changes.

The rate can come out too high when a patient fell in hospital, had no qualifying injury, and
any diagnosis on the encounter's claims has no flag. A flag can be missing for a good reason:
[CMS](https://www.cms.gov/medicare/payment/fee-for-service-providers/hospital-aquired-conditions-hac/coding)
exempts some diagnosis codes, and asks for the flag on admissions to general acute care
hospitals.

## Resolution

Open. In the corrected copy the two flag conditions are in parentheses:

```cql
where ( MajorFallOccurred.onAdmission is null
    or MajorFallOccurred.onAdmission in "Not Present On Admission or Documentation Insufficient to Determine" )
  and ( ... )
```

The package here keeps the published text. This has not been reported to the measure
steward. Until it is settled, list the numerator encounters whose claims have no major
or moderate injury that is either unflagged or flagged as not present on admission, before you
act on the rate.
