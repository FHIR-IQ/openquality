# Connectathon guide for participants

How to take part in the Open Quality scenario at
[HL7 FHIR Connectathon 44](https://confluence.hl7.org/spaces/FHIR/pages/498537691/2027+-+01+Connectathon+44),
January 12-14, 2027, online. It is part of the
[Clinical Reasoning track](https://confluence.hl7.org/spaces/FHIR/pages/504662379/2027+-+01+Clinical+Reasoning).
Register with HL7 first. The full scenario is in
[connectathon-clinical-reasoning.md](connectathon-clinical-reasoning.md).

All patients here are synthetic. Do not bring or post real patient data.

## Choose what to do

| You have | Do this | Useful result |
|---|---|---|
| 15 minutes and a laptop | [Run CMS125](run-cms125.md) | It runs, or the message where it stops |
| A CQL engine or a measure server | [Load a measure](#use-your-own-engine) and compare counts | Any case where your count differs |
| An authoring tool | [Change a measure](#change-a-measure-and-send-it-back) | A pull request |
| EHR experience and no tools | [Record what you know](#record-what-you-find) | An entry that says where the logic and real data disagree |

## Before the event

1. Install [Git](https://git-scm.com) and [Node.js 22](https://nodejs.org) or later.
2. Follow [Run CMS125](run-cms125.md). If it prints `66 of 66 match`, your setup works.
3. Run the five measures below. The first run downloads about 80 MB, so do it before the event.
4. Optional: ask for a free [UMLS account](https://uts.nlm.nih.gov/uts/signup-login). You need one to get value
   sets from the Value Set Authority Center. The steps below do not use it.

## The five measures

These are the 2026 versions, with the synthetic test cases published with them.

| Measure | Package in [`measures/cms-fhir-2026/`](../measures/cms-fhir-2026/) | Cases |
|---|---|---|
| CMS2, depression screening and follow-up | `preventive-care-and-screening-screening-for-depression-and-follow-up-plan` | 36 |
| CMS122, diabetes, glycemic status over 9% | `diabetes-glycemic-status-assessment-greater-than-9` | 56 |
| CMS125, breast cancer screening | `breast-cancer-screening` | 66 |
| CMS130, colorectal cancer screening | `colorectal-cancer-screening` | 64 |
| CMS165, controlling high blood pressure | `controlling-high-blood-pressure` | 68 |

Each package carries its owner's copyright and disclaimer text in `openquality.yaml`, under `rights`. Four of the
five limit commercial use. Read it before you put a measure in a product.

From the `openquality` directory you cloned for CMS125, in bash or zsh:

```bash
# 1. Value set expansions, from a public repository at a fixed commit
for m in CMS2FHIRPCSDepScreenAndFollowUp CMS122FHIRDiabetesAssessGT9Pct CMS125FHIRBreastCancerScreen \
         CMS130FHIRColorectalCancerScrn CMS165FHIRControllingHighBP; do
  curl -fL --create-dirs -o ".cache/expansions/bundles/measure/$m/$m-bundle.json" \
    "https://raw.githubusercontent.com/cqframework/dqm-content-qicore-2025/c0d733412bcc868feaba91d0f87b2e6e607e57a7/bundles/measure/$m/$m-bundle.json"
done

# 2. A working copy of the five measures, and the one shared library that has its own value sets
mkdir -p .cache/five
for p in preventive-care-and-screening-screening-for-depression-and-follow-up-plan \
         diabetes-glycemic-status-assessment-greater-than-9 breast-cancer-screening \
         colorectal-cancer-screening controlling-high-blood-pressure lib-advancedillnessandfrailty; do
  cp -R "measures/cms-fhir-2026/$p" .cache/five/
done

# 3. Load the value sets. HL7's public test server supplies the ones that are incomplete
npx pnpm@10.28.2 oq valuesets .cache/five --upstream .cache/expansions --server https://tx.fhir.org/r4

# 4. Run all five
npx pnpm@10.28.2 oq test-all .cache/five
```

The last lines should be:

```text
5 packages with test cases: 5 match fully, 0 differ, 0 match but are not valid, 0 blocked
290 cases: 290 match, 0 differ, 0 not scored, 0 in blocked packages
```

We checked these steps in a new clone on 2027-01-01. `BLOCKED` means that a value set is missing, so nothing was
run. Run step 3 again. A match shows that the logic gives the expected answer for these patients. It does not show
that a result is right for reporting.

## Use your own engine

```bash
npx pnpm@10.28.2 oq fhir-bundle measures/cms-fhir-2026/colorectal-cancer-screening
```

This writes one FHIR Bundle with the measure and its libraries. It holds CQL text, not ELM, and no value sets. The
test patients are in the package's `tests/` directory, one Bundle each, with the expected counts in its
`MeasureReport`. [Two settings](run-cms125.md#if-you-use-another-engine) gave us wrong answers with no error, so
check them first.

Write down your engine and its version, where your value sets came from, and each case where a count differs.

## Change a measure and send it back

1. **Look first.** Each measure's page in the [library](https://openquality.us/library) lists its known issues.
   An AI assistant can read the same through our [MCP server](https://openquality.us/mcp-setup).
2. **Copy the package** into `measures/community/`. Do not edit `measures/cms-fhir-2026/`: it is generated.
3. **Edit `openquality.yaml`.** Give it your own `id` and `version`. Under `provenance`, set `relationship` to
   `derived` and name each change under `modifications`. Keep everything under `rights`.
4. **Change the CQL**, using the
   [CMS authoring patterns](https://build.fhir.org/ig/cqframework/cms-qmd/patterns.html).
5. **Add a test case** for each population you changed, then run `oq validate` and `oq test` on your package.
6. **Open a pull request.** A check comments on it.

Our test runner does not support US Quality Core yet
([#71](https://github.com/FHIR-IQ/openquality/issues/71)). If you move a measure to it, test in your authoring tool
and say so in the pull request.

A good first problem is CMS125: it
[misses a mammogram](../knowledge/cms125/2026-002-mammogram-sent-as-report-or-procedure.md) that an EHR sends as a
`DiagnosticReport` or a `Procedure`.

## Record what you find

[Open an issue](https://github.com/FHIR-IQ/openquality/issues/new/choose) and pick a form. You need a GitHub account
and nothing else. Useful things to report:

- a count that differs between two engines
- a place where the logic reads one resource type and EHRs send another
- an authoring pattern that two people applied differently
- a step in this guide that did not work

## Three days

| Day | Goal |
|---|---|
| Tuesday, January 12 | Everyone has one measure running. Record setup problems |
| Wednesday, January 13 | Compare counts between engines. Start changes to CMS125 |
| Thursday, January 14 | Open pull requests and issues. Agree what goes in the track report |

Ask questions, and look for session times, in
[`#cql` on FHIR Zulip](https://chat.fhir.org/#narrow/stream/179220-cql).

Open Quality is free and open source, shared for community benefit. Use it at your own discretion. We make no claim
that the content is valid or accurate. It is not affiliated with or endorsed by CMS, NCQA or HL7.
