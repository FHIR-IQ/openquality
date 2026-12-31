# cms-fhir-2026

CMS-program eCQMs against FHIR R4 / QI-Core for the 2026 measurement year, redistributed
from the [cqframework/ecqm-content-qicore-2025](https://github.com/cqframework/ecqm-content-qicore-2025)
content. Seed content for Open Quality.

These are not reimplementations. Each package carries the upstream CQL, with a machine-readable
`provenance` block naming the exact commit it came from and any modification made to it.

**Status: Draft.** These packages are examples and works in progress, not final
specifications or clinical guidance.

This collection currently holds the measures listed in
[`../import-report.md`](../import-report.md), imported from the pinned upstream
commit recorded there.

## Provenance

Content is redistributed from the upstream repository named above, with the
commit pinned in every package's `provenance` block and restated in its README. Open Quality
is not a measure steward and is not affiliated with or endorsed by CMS, NCQA, or any other
steward named on these packages.

22 of the 52 measure packages are marked `relationship: derived` rather than `unmodified`,
because licensed wording for CPT or CDT codes was removed. The code and the code system are
kept. In 6 of the 22 it was removed from the CQL and the Measure resource. In the other 16
only test cases changed. The `modifications` list in the manifest names every code affected. See
[TERMINOLOGY](../../TERMINOLOGY.md).

## Rights

The upstream repository is offered under CC0-1.0. Each of the 52 Measure resources also carries
its own `copyright` and `disclaimer` text. Which of these governs the measure content is
unresolved, and Open Quality takes no position on it. Each measure package therefore declares
`license: NOASSERTION` and reproduces both texts verbatim in its manifest and README. Read them
before you reuse a package. By their wording:

| What the text says | Packages |
|---|---|
| "can be reproduced and distributed, without modification, for noncommercial purposes" | 14 |
| "may be used for internal, noncommercial purposes" | 5 |
| "Measure specifications are in the Public Domain" | 7 |
| CDT codes "require a license from the ADA" | 2 |
| Owned and stewarded by CMS, with none of the wording above | 5 |
| A copyright line for the measure, with no permission stated | 3 |
| Notices about code sets only, nothing about the measure itself | 16 |

Seven of the first 14 say it only in `disclaimer`, so reading `copyright` alone misses them.
This table sorts wording and is not legal advice. See
[`corpus-2026-010`](../../knowledge/corpus/2026-010-seeded-measures-carry-their-own-notices.md).

The 17 shared library packages keep `license: CC0-1.0`, the upstream repository's license. No
CQL file in them carries a copyright or license notice.

## About the steward line

Every package's `steward` field is copied straight from the upstream
`Measure.publisher`. Across the 52 imported packages: 18 show
`steward: Centers for Medicare & Medicaid Services (CMS)`, 9 show
`steward: National Committee for Quality Assurance`, 7 show
`steward: The Joint Commission`, and the remaining 18 are split across 11
other organizations — professional societies, specialty registries, and
public-health bodies — each stewarding one to three measures.

NCQA appearing as steward on 9 packages does not mean this collection
contains HEDIS content. HEDIS is a separate NCQA product with its own
licence, and Open Quality's content policy excludes it. These are
CMS-programme eCQMs published through MADiE. NCQA's own copyright notice on these 9
packages is reproduced in each of them; see Rights above. The steward of a
measure and the licensor of a specification are different things.
