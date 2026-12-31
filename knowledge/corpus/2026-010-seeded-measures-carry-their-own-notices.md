---
id: corpus-2026-010
title: The seeded measures carry their own copyright and disclaimer text
scope: corpus
type: defect
measurementPeriod: 2026
status: open
categories: [licensing, measure-metadata, packaging]
reporter: claude
---

## Summary

Until 2026-12-24 this repository labelled all 52 imported measure packages CC0-1.0, the
license of the upstream repository. Every one of the 52 Measure resources also carries its
own `copyright` and `disclaimer` text, and 19 of them limit use to noncommercial purposes.
The packages now reproduce both texts and assert no license over the measure content. Which
terms govern is unresolved, and this entry takes no position on it.

## What was observed

At the pinned upstream commit
(`cqframework/ecqm-content-qicore-2025@d4e0edd01b7da2a3b43d5360156b43761438190a`), the
repository LICENSE file is CC0 1.0 Universal. Read from the 52 Measure JSON files in
`measures/cms-fhir-2026/`, sorted by literal wording, each measure counted once:

| What the text says | Count | Measures |
|---|---|---|
| "without modification, for noncommercial purposes", in `copyright` | 7 | CMS117, CMS128, CMS146, CMS155 (NCQA); CMS1056, CMS1074, CMS1206 (Alara Imaging) |
| The same wording, only in `disclaimer` | 7 | CMS133, CMS142, CMS143 (ophthalmology); CMS135, CMS144, CMS145 (cardiology); CMS157 (oncology) |
| "internal, noncommercial purposes", in `copyright` | 5 | CMS122, CMS124, CMS125, CMS130, CMS165 (NCQA) |
| "Measure specifications are in the Public Domain" | 7 | CMS71, CMS72, CMS104, CMS108, CMS190, CMS0334, CMS1028 (The Joint Commission) |
| CDT codes "require a license from the ADA" | 2 | CMS74, CMS75 |
| Owned and stewarded by CMS, none of the wording above | 5 | CMS2, CMS22, CMS50, CMS56, CMS69 |
| A copyright line for the measure, no permission stated | 3 | CMS149, CMS159, CMS986 |
| Notices about code sets only | 16 | CMS68, CMS349, CMS506, CMS645, CMS646, CMS771, CMS816, CMS819, CMS826, CMS832, CMS871, CMS996, CMS1017, CMS1218, CMS1244, CMS1264 |

Counting `copyright` alone finds 12 measures that say noncommercial. Counting both elements
finds 19. `tools/test/notices.test.ts` holds the counts by phrase to the files.

None of the CQL files in the 17 shared library packages carries a copyright or license
notice, and none of the upstream `Library` resources has a `copyright` element.

## What changed

- The importer copies both elements into `rights.notices`, verbatim, and writes
  `license: NOASSERTION` with `rights.upstreamLicense: CC0-1.0`.
- `oq validate` fails a redistributed package that drops, rewords or invents a notice, or
  that declares CC0-1.0 beside an embedded copyright notice (`manifest.rights`).
- The catalogue, the CRMI Bundle, the FHIR package and every MCP result about a package
  carry the text.

No measure was removed and no upstream text was edited.

## Open questions

1. Whether the repository's CC0 dedication or the text inside each file governs the measure
   content. Asking upstream and the stewards would settle it; reading the files does not.
2. 22 packages had CPT or CDT display text removed (see `modifications` in each manifest and
   [TERMINOLOGY](../../TERMINOLOGY.md)). In 6 it was removed from the CQL and the Measure
   resource, and in 16 only from the test cases. Fourteen notices describe distribution "without
   modification". Eight of the 22 packages carry one: CMS117, CMS146 and CMS157 among the 6, and
   CMS128, CMS135, CMS143, CMS144 and CMS145 among the 16. Whether removing display text matters under any of these notices has not
   been determined.
3. `community/glycemic-status-assessment-sql-on-fhir` is this project's own SQL
   implementation of CMS122, declared CC0-1.0. The CMS122 Measure resource carries NCQA's
   notice. Whether that notice has any bearing on an independent implementation has not been
   determined.
4. The shared libraries keep CC0-1.0 because nothing in them says otherwise. Six of the 17
   name NCQA as `publisher` on their upstream `Library` resource.
