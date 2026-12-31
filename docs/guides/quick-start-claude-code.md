---
title: Quick start with Claude Code
summary: Clone the library, test a measure, run it on a patient bundle, and connect Claude Code, in about fifteen minutes.
section: Start here
order: 10
checked: "2026-12-31"
---

You will run a real quality measure on your own machine, then ask an AI assistant about it. The first four steps need no patient data and no account.

You need Git, [Node 22](https://nodejs.org/) or later, pnpm, and [Claude Code](https://code.claude.com/docs/en/setup). Everything except steps 6 and 7 works without Claude Code.

The output below is real, from runs on 2026-12-31, with banners and log lines cut. Two commands we did not run for this page: `pnpm install`, and the value set download with a UMLS key.

## 1. Get the library

```bash
git clone https://github.com/FHIR-IQ/openquality.git
cd openquality
pnpm install
```

## 2. Validate a package

We use [Postpartum follow-up](/measures/postpartum-follow-up-care-coordination), a draft that AI agents wrote from a public CMS specification. It names its codes directly, so it needs no value set download.

```bash
pnpm oq validate measures/community/postpartum-follow-up-care-coordination
```

```text
warn   tests/visit-without-date.json file references the CPT code system, which is AMA licensed and cannot be redistributed

Level 1 (Described)

To reach the next level:
  - fhir.validate did not run
  - cql.translate did not run
  - sql.parse did not run
```

You will see that warning once per file. It is expected: the package holds CPT code numbers, never their descriptions. Level 1 means the manifest, license, provenance and references are in order. It says nothing about the logic. It is also the highest level any package can have today.

## 3. Run its test cases

```bash
pnpm oq test measures/community/postpartum-follow-up-care-coordination
```

```text
MATCHES  community/postpartum-follow-up-care-coordination  48/48 cases match
```

This translated the CQL, ran 48 synthetic patients through it, and compared every count with the expected one. The first run also downloads the data model files that the translator needs.

The package has a SQL version too:

```bash
pnpm oq test-sql measures/community/postpartum-follow-up-care-coordination
```

```text
MATCHES  community/postpartum-follow-up-care-coordination in DuckDB  48/48 cases match
MATCHES  community/postpartum-follow-up-care-coordination in PostgreSQL  48/48 cases match
```

You do not need a database. Both engines run inside the command.

## 4. Run it on a patient of your own

`oq score` reads a folder with one FHIR R4 Bundle per patient. Make a folder outside the repository, such as `~/oq-patients`, and save this invented patient there as `patient-1.json`:

```json
{
  "resourceType": "Bundle",
  "type": "collection",
  "entry": [
    { "resource": { "resourceType": "Patient", "id": "p1", "gender": "female", "birthDate": "1996-04-02" } },
    { "resource": { "resourceType": "Procedure", "id": "birth", "status": "completed",
        "subject": { "reference": "Patient/p1" }, "performedDateTime": "2026-03-01",
        "code": { "coding": [ { "system": "http://www.ama-assn.org/go/cpt", "code": "59400" } ] } } },
    { "resource": { "resourceType": "Procedure", "id": "visit", "status": "completed",
        "subject": { "reference": "Patient/p1" }, "performedDateTime": "2026-04-10",
        "code": { "coding": [ { "system": "http://www.cms.gov/Medicare/Coding/HCPCSReleaseCodeSets", "code": "M1445" } ] } } }
  ]
}
```

She has a maternity procedure in March and a postpartum visit code in April. Now score her:

```bash
pnpm oq score measures/community/postpartum-follow-up-care-coordination \
  --patients ~/oq-patients --period 2026 --json ~/oq-scores.json
```

```text
community/postpartum-follow-up-care-coordination
  Maternity Care: Postpartum Follow-up and Care Coordination
  0.0% (higher is better); initial-population 1, denominator 1, numerator 0; 1 patients with a gap
```

She is in the denominator but not the numerator, because nothing reports that all parts of the visit were done. Copy the last Procedure, change its `id` to `performed` and its code to `G9357`, and run the command again:

```text
  100.0% (higher is better); initial-population 1, denominator 1, numerator 1; 0 patients with a gap
```

That is the whole loop: data in, logic, counts, rate, gaps. The JSON file lists the ids of the patients with a gap. If the patients are real, it is patient data.

For a larger invented population, [Synthea](https://github.com/synthetichealth/synthea) writes FHIR R4 Bundles. See [Synthetic data](/learn/synthetic-data).

## 5. Run a measure that needs value sets

Most CMS measures need value sets: lists of codes that this repository points to but does not hold. The usual source is the National Library of Medicine's Value Set Authority Center (VSAC). It needs a [free UMLS license](https://www.nlm.nih.gov/vsac/support/usingvsac/vsacfhirapi.html), which gives you a key:

```bash
export UMLS_API_KEY=your-key
pnpm oq valuesets measures/cms-fhir-2026
pnpm oq test measures/cms-fhir-2026/breast-cancer-screening
```

We had no key for this page, so we tried the two sources that need none. The results are a useful lesson:

| Where the value sets came from | Result for Breast Cancer Screening |
|---|---|
| `--server https://tx.fhir.org/r4` only | `BLOCKED`: 1 of 32 value sets has no complete expansion |
| That server first, then `--upstream <dir>` for the rest | `DIFFERS`: 63 of 66 cases match |
| `--upstream <dir>` and `--server https://tx.fhir.org/r4` in one command | `MATCHES`: 66 of 66 |

`<dir>` is a clone of [ecqm-content-qicore-2025](https://github.com/cqframework/ecqm-content-qicore-2025), where the test cases come from. We used commit `d4e0edd`. It is a large download.

The logic and the patients were the same each time. Only the code lists changed. So record where your value sets came from, and when, beside every rate. The HL7 server is a shared test server. Do not use it for a reported result.

`oq valuesets` takes a collection folder, not one package. Given one package, it reports `0 of 0`. It also exits with an error when any value set is missing, even if your measure does not need that one.

### A result of zero is a warning

We took six synthetic patients who score 66.7% on Breast Cancer Screening and removed one field, the `us-core-sex` extension:

```text
  no rate; initial-population 0, denominator 0, denominator-exclusion 0, numerator 0
  WARNING: this logic reads the us-core-sex extension, and 6 of 6 patients do not carry it, so its tests of sex fail for them
```

Real exports often look like this. [EHR data quality](/learn/ehr-data-quality) has more examples.

## 6. Connect Claude Code

The library is also served over the [Model Context Protocol](https://code.claude.com/docs/en/mcp), so an assistant can read measures and known issues while you work. It is read-only and needs no account. Run this in your project folder:

```bash
claude mcp add --transport http openquality https://openquality.us/mcp
claude mcp list
```

```text
Added HTTP MCP server openquality with URL: https://openquality.us/mcp to local config

openquality: https://openquality.us/mcp (HTTP) - ✔ Connected
```

| Tool | Use it for |
|---|---|
| `search_measures` | Find a package by CMS number, title or steward |
| `get_measure` | Rights, provenance, value sets, file list |
| `get_artifact` | The text of one file |
| `get_bundle` | The measure and its libraries as one FHIR Bundle |
| `known_issues` | Problems other implementers have recorded |

For other editors, see [MCP setup](https://openquality.us/mcp-setup).

## 7. Prompts to start with

Type `claude` in the repository folder and try these. Each one asks for evidence, so you can check the answer. We checked that the files and tools they name exist. We did not grade the answers, so check them.

**Understand a measure**

> Explain who is in the denominator of measures/cms-fhir-2026/breast-cancer-screening. Quote the CQL line behind each statement, and follow the included libraries.

**Learn from others first**

> Use the openquality known_issues tool for cms/breast-cancer-screening. List each entry, its status, and what I should check in my own data.

**List the data you need**

> Make a table of every FHIR resource type, field and value set URL that this measure reads. Mark the ones that also come from an included library.

**Trace one synthetic patient**

> Take tests/DENEXPass-HospiceEncOverlapsMP.json in the breast cancer screening package. Walk through each population and say which record decided it. Then run oq test and compare.

**Find a missing test**

> Read the CQL and the test cases of measures/community/postpartum-follow-up-care-coordination. Which date or status boundary has no test? Propose one synthetic patient, and work out the expected counts from the specification before you run it.

**Compare the CQL with the SQL**

> Put each CQL definition of the postpartum package beside the SQL step that does the same work. Point out any place where the two could disagree.

**Explain a surprising rate**

> This measure returned an initial population of 0 on my synthetic patients. Test one criterion at a time and tell me which one fails. Do not change the measure.

## What the assistant must not decide

An assistant can read, trace, draft and test. A named person must decide:

- **Clinical meaning.** Whether an exclusion is right, or a code stands for the concept.
- **How to read an unclear specification.** Ask the measure steward. CMS measures have a public [issue tracker](https://oncprojectracking.healthit.gov/support/projects/CQM/summary).
- **Expected test results.** Never let it change an expected count to make a test pass.
- **What gets reported.** No output here is ready to submit.
- **Rights.** Whether your use of a measure needs the steward's permission.
- **Patient care.** A gap is a prompt to look at the record, not a finding about care.

[From draft to production](https://github.com/FHIR-IQ/openquality/blob/main/docs/from-draft-to-production.md) lists the checks to pass before you rely on a rate.

## Keep patient data safe

**Never paste protected health information (PHI) into a tool that your organization has no agreement for.** This includes screenshots, log lines and "just one record".

- Under HIPAA, a covered entity needs a [written agreement](https://www.ecfr.gov/current/title-45/section-164.502) before a vendor handles PHI for it.
- A Claude Code login does not give you that agreement. Anthropic's agreement covers Claude Code only [in certain setups](https://support.claude.com/en/articles/8114513-business-associate-agreements-baa-for-commercial-customers), and not every feature. Ask your privacy officer which setup you have.
- Files that an assistant opens, and command output that it reads, can leave your machine as part of the conversation. Keep real patient folders and `oq score` output out of any folder where it works.
- With real data, run `oq score` yourself in a separate terminal. The scoring runs on your machine. The code downloads model files and value sets, and does not upload patients.
- Do not put patient details in a search through the MCP server. The query goes to openquality.us.
- Use synthetic patients in tests, issues and pull requests. Removing names is not enough.

## Next steps

- [Anatomy of a measure](/learn/anatomy-of-a-measure) explains every part of a package.
- [Running measures](https://github.com/FHIR-IQ/openquality/blob/main/docs/running-measures.md) is the full command reference.
- [FAQ](/learn/faq) covers rights, HEDIS and reporting.

An AI agent wrote this page and ran the commands, except the two named at the top. No human expert has reviewed it yet.

## Sources

- [Connect Claude Code to tools via MCP](https://code.claude.com/docs/en/mcp) and [Set up Claude Code](https://code.claude.com/docs/en/setup), Anthropic. Read 2026-12-31.
- [Business Associate Agreements for commercial customers](https://support.claude.com/en/articles/8114513-business-associate-agreements-baa-for-commercial-customers), Anthropic. Read 2026-12-31.
- [45 CFR 164.502(e), Disclosures to business associates](https://www.ecfr.gov/current/title-45/section-164.502), eCFR, text as of 2026-12-01. Read 2026-12-31.
- [FHIR Terminology Service for VSAC Resources](https://www.nlm.nih.gov/vsac/support/usingvsac/vsacfhirapi.html), National Library of Medicine. Read 2026-12-31.
- [Synthea](https://github.com/synthetichealth/synthea), Synthea project, README. Read 2026-12-31.
- [Running measures](https://github.com/FHIR-IQ/openquality/blob/main/docs/running-measures.md), this repository.
