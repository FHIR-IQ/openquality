# cms-dqm-2026

26 CMS-program measures against FHIR R4 / QI-Core, redistributed from the
[cqframework/dqm-content-qicore-2025](https://github.com/cqframework/dqm-content-qicore-2025)
content. They add to [`cms-fhir-2026`](../cms-fhir-2026/), which comes from an earlier
repository by the same publisher.

These are not reimplementations. Each package carries the upstream CQL and a `provenance`
block naming the exact commit it came from and any modification made to it.

**Status: Draft.** Three packages have versions that end in `-draft`, because upstream labels
those measures as drafts. Nothing here is a final specification or clinical guidance.

## Why a second collection

- 22 of these measures are absent from `cms-fhir-2026`.
- The other four are later versions of measures that are there: CMS1056, CMS135, CMS144 and
  CMS145. The CQL in the earlier repository has translator errors that these versions do not.
- Both repositories publish shared libraries under the same names and versions with different
  content. One collection cannot hold both, so each has its own library packages.

The package list is in [`../import-report-dqm.md`](../import-report-dqm.md).

## Running them

Every measure has the synthetic test patients its authors published, 1,192 in all. See
[Running measures](../../docs/running-measures.md).

On 2026-12-31, with the value set expansions of the 2025 Annual Update release, 1,191 of the
1,192 gave the published result. The one that differs is in CMS145,
`DENEXCEPPop2Pass-Carvedilol25MGOralTabletPatRsn2`. The result depends on the value set
release, so another release can give other numbers.

## Provenance

Open Quality is not a measure steward and is not affiliated with or endorsed by CMS, NCQA, or
any other steward named on these packages.

20 of the 39 packages are marked `relationship: derived`. The `modifications` list in each
manifest says what was changed. See [TERMINOLOGY](../../TERMINOLOGY.md).

## Rights

The upstream repository is offered under CC0-1.0. Each of the 26 Measure resources also
carries its own `copyright` and `disclaimer` text. Which of these governs the measure content
is unresolved, and Open Quality takes no position on it. Each measure package therefore
declares `license: NOASSERTION` and reproduces both texts verbatim. Read them before you reuse
a package. Six contain "without modification, for noncommercial purposes" and seven contain
"internal, noncommercial purposes".

The 13 shared library packages keep `license: CC0-1.0`, the upstream repository's license.

## About the steward line

`steward` is copied from the upstream `Measure.publisher`. NCQA appears on eight packages.
That does not make them HEDIS content, which Open Quality excludes: they are CMS-program
measures, and NCQA's own notice is reproduced in each.
