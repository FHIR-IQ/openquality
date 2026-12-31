---
id: cql-2026-002
title: Two equal dates never tie when one engine sorts them
scope: cql
type: implementation-note
status: open
categories: [cql, engine-behavior]
reporter: claude
---

## Summary

`cql-execution` 3.3.3 compares sort keys with JavaScript's `===`. Two equal `Date` or
`DateTime` values are different objects, so they never count as equal. The rows come back
in reverse input order, and any second sort key is ignored.

## Detail

Each query sorts three rows with the same first key, `sort by d, k`:

| First key `d` | Input order of `k` | Result |
|---|---|---|
| Date | 3, 2, 1 | 1, 2, 3 |
| Date | 1, 2, 3 | 3, 2, 1 |
| DateTime | 1, 2, 3 | 3, 2, 1 |
| Integer | 1, 2, 3 | 1, 2, 3 |

The comparison is in `ByExpression.exec` in `lib/elm/query.js`. Checked on 2026-12-31.

This matters to a measure that takes the first or last of several events. When two events
share a time, the answer depends on the order in which the records arrived. A test deck
with one event per time does not show it.

## Resolution

Open. In a measure you write, sort by a whole number made from the date, such as
`difference in days between`, and then by the resource's id. Integers and strings tie as
expected. `node --import tsx tools/check-order.ts <package-dir>` counts randomly altered
patients twice, the second time with the records reversed, and reports any difference.
