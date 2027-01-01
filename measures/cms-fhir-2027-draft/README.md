# cms-fhir-2027-draft

Five draft CMS measures for the 2027 annual update, redistributed from
[cqframework/dqm-content-cms-2027](https://github.com/cqframework/dqm-content-cms-2027) at commit
`1467b811717bc6e9ec38e10d6d4b8d7eb9093998`.

**Status: Draft, for testing only.** The upstream README says: "This repository contains draft 2027AU measure
content. All content is under development and included here for the purposes of testing only." Do not report with
these. The 2026 measures are in [`cms-fhir-2026`](../cms-fhir-2026/).

- **Period.** Each Measure resource gives 2028-01-01 to 2028-12-31 as its effective period.
- **Status in the file.** Each Measure resource has `status: active`. The draft status comes from the upstream README.
- **Model.** US Quality Core 0.5.0. The measures include some libraries from published FHIR packages, which
  `oq test` downloads. See [Running measures](../../docs/running-measures.md#measures-written-for-us-quality-core).

These five were chosen because the 2026 versions are the ones in the
[connectathon guide](../../docs/connectathon-guide.md). The other 75 upstream measures are not here. See the
[import report](../import-report-2027-draft.md).

## Results

`oq test-all` on 2027-01-01, with the synthetic cases upstream publishes. We do not change a case to make it match.

| Measure | Package | Cases that match |
|---|---|---|
| CMS2 | `preventive-care-and-screening-screening-for-depression-and-follow-up-plan` | 37 of 37 |
| CMS122 | `diabetes-glycemic-status-assessment-greater-than-9` | 60 of 60 |
| CMS125 | `breast-cancer-screening` | 66 of 67 |
| CMS130 | `colorectal-cancer-screening` | 63 of 63 |
| CMS165 | `controlling-high-blood-pressure` | 68 of 68 |

The CMS125 case that differs is `IPPass-VirtualEnc`. Its visit uses CPT 98016, which our copy of the Virtual Encounter
value set lacks. Another copy with the same version label has the code. With that copy, one CMS165 case differs
instead ([#77](https://github.com/FHIR-IQ/openquality/issues/77)).

These counts used value sets from more than one source. Upstream tests against the latest drafts in VSAC, so your
counts can differ. To run four of the five without a VSAC key, do step 1 of
[the guide's five-measure section](../../docs/connectathon-guide.md), then:

```bash
pnpm oq valuesets measures/cms-fhir-2027-draft --upstream .cache/expansions --server https://tx.fhir.org/r4
pnpm oq test-all measures/cms-fhir-2027-draft
```

CMS2 is then blocked. HL7's public server returns no codes for one of its value sets, and `oq valuesets` does not fetch
another (`2.16.840.1.113762.1.4.1186.8`), because only a library from a published package names it.

A match shows that the logic gives the expected answer for a synthetic patient. It does not show that the measure is
clinically valid.

## Before you load the cases into a server

- 287 of the 295 patients have the same id as a patient in the 2026 cases, with different content. Load the two sets into
  separate servers, or one overwrites the other.
- 15 references, in CMS2 and CMS130, name a Practitioner or Organization that upstream does not include in the case. A
  server that checks references can refuse those cases.
- Upstream also has a Group file for each measure that lists its patients. Those are not here.

## Rights

The upstream repository has a CC0-1.0 `LICENSE` file. Its ImplementationGuide file also says CC0-1.0, beside the comment
"TODO: Identify the license for this content". Each of the five Measure resources carries its own `copyright` and
`disclaimer` text. Which of these governs is unresolved, and Open Quality takes no position on it. Each measure package
declares `license: NOASSERTION` and reproduces both texts verbatim. Read them before you reuse a package.

Four of the five (CMS122, CMS125, CMS130 and CMS165) carry a notice from the National Committee for Quality Assurance.
It allows internal, noncommercial use, and says that all other uses, including commercial use, need its approval.

The eight shared library packages are marked `license: CC0-1.0`, the upstream repository's license. No CQL file in them
carries a copyright or license notice.

## Changes from upstream

All five measure packages are marked `relationship: derived`, because of their test cases. Upstream publishes each
resource of a case as its own file, and the importer puts them in one Bundle. Licensed wording for CPT codes was removed
from the cases of every measure but CMS2. In CMS122 it was also removed from the CQL and the Measure resource, and three codes were renamed to their
system and number. The other CQL files and Measure resources are as published. Each package's
`modifications` list names every code affected.

## About the steward line

`steward` is copied from `Measure.publisher`. The steward is not the publisher of these packages. Open Quality is not a
measure steward, and is not affiliated with or endorsed by CMS, NCQA or cqframework. These are CMS-program measures, not
HEDIS content.
