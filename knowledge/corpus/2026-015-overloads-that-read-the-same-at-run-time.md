---
id: corpus-2026-015
title: One heart failure function has two meanings that an engine cannot tell apart
scope: corpus
type: defect
measurementPeriod: 2026
status: open
categories: [cql, measure-logic]
reporter: claude
---

## Summary

AHAOverall defines `isOrderedDuringHeartFailureOutpatientEncounter` twice: once for
`MedicationRequest` and once for `MedicationNotRequested`. Both QI-Core types are the same
FHIR resource type, so the two look identical in translated logic. The CQL translator
(5.10.0) reports this as an error.

## Detail

The two versions differ. The first accepts a status of `active` or `completed`. The second
accepts only `completed`.

The error appears in `cms/lib-ahaoverall` and in the three measures of `cms-fhir-2026` that
use it: CMS135, CMS144 and CMS145. The translator still writes ELM. With it, every
upstream test case for the three measures matches: 35, 39 and 51. The decks therefore do
not show a wrong result, and they do not prove there is none.

Checked on 2026-12-31 with `oq test`, which reports these packages as `INVALID`.

## Resolution

Open. The packages keep the upstream text, because they are copies. The translator's advice
is to declare one function on the shared type, or to give the two different names.
