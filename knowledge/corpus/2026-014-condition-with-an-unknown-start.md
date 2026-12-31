---
id: corpus-2026-014
title: A condition with an unknown start can count as present for all time
scope: corpus
type: interpretation-issue
measurementPeriod: 2026
status: open
categories: [measure-logic, engine-behavior]
reporter: claude
---

## Summary

When a condition gives its onset as a period with an end and no start, the shared
function `prevalenceInterval()` in QICoreCommon can return an interval that covers
all time. The condition then overlaps any visit.

## Detail

`prevalenceInterval()` builds `Interval[start of onset, end of abatement]`. For an
onset period with no start, `cql-execution` 3.3.3 evaluates `start of` to null. A
closed interval whose start is null begins at the earliest possible date. If the
condition is active and has no abatement, the end is open in the same way.

There are two readings:

- **Null start means since the beginning of time.** This is what the function gives
  in the engine used here.
- **Null start means unknown.** Under the CQL 2.0 ballot text, the start of an
  interval with an open null boundary is an uncertainty, and the overlap test should
  then not be true.

The upstream dementia test case `IPFail-DementiaDxNullOnsetPeriodStart` expects the
second reading: the patient should not be in the initial population. The engine puts
the patient in it. Checked on 2026-12-31.

## Resolution

Open. If your data has onset periods without a start, find those patients and
check them by hand before you trust the result.
