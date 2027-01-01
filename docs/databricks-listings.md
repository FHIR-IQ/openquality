# Databricks Marketplace listings

The wording of the three listings, reviewed here before it is used. All are free, instantly
available and by FHIR IQ. The maintainer approves each one before it goes public. Design:
[Open Quality on Databricks](superpowers/specs/2026-12-31-databricks-marketplace-design.md).

`pnpm databricks-publish` loads the tables and skills, and shares them from a commit on `main`.
The listings are made in the provider console. Marketplace can drop a field without an error,
so read each listing back after saving it.

Shared by all three:

| Field | Value |
|---|---|
| Subject category | Health |
| Terms of service | https://openquality.us/terms |
| Privacy policy | https://openquality.us/privacy |
| Updates | None promised. Reloaded by hand when the corpus changes |

## 1. Open Quality measures

- **Share:** `openquality-measures`. **Notebook:** `databricks/notebooks/find-a-measure.py`
- **Subtitle:** 54 quality measures as code, with terms, known issues and synthetic test cases. Not endorsed by CMS.
- **Documentation:** https://openquality.us/library. **License link:** https://openquality.us/terms

> **Read the terms before you use a measure.** The governing terms of 52 of the 54 measures are unresolved. Their files carry copyright and disclaimer text from their owners, and Open Quality asserts no license for them. Some notices limit commercial use, including those on the nine CMS measures whose notices come from NCQA. Every row about a package carries its notices, word for word.
>
> **What is in it**
> - `packages`: 54 measures and the 17 shared CQL libraries they use, with version, steward, origin and what was changed.
> - `files`: the text of every file, including CQL and FHIR Measure resources.
> - `test_cases`: 2,653 synthetic patients with the counts each should give. No real people.
> - `value_set_references`: the identifiers of the value sets each package names.
> - `dependencies`: which shared libraries each package uses.
> - `known_issues`: 28 entries on defects, interpretation questions and lessons from implementers.
>
> Every table and column has a description. `source_commit` names the exact version in the public repository. The notebook finds one measure and shows its terms, logic, value sets, known issues and test cases.
>
> **What is not in it**
> - The codes in value sets. Get those from VSAC with your own free UMLS account.
> - A way to run measures inside Databricks. The open-source runner works on your own machine.
> - Real performance results, or HEDIS logic.
>
> The measures are for the 2026 performance period, imported from a public repository on 2026-08-01. Level 1 in `packages` means that a package is described. It does not mean that anyone verified its logic.
>
> **Related listings:** Open Quality MCP server and Open Quality skills.
>
> **Tell us what you need:** https://github.com/FHIR-IQ/openquality/issues/new?template=tell-us-what-you-need.yml. That form is public, so do not include patient data.
>
> Open Quality is not a measure steward. It is not affiliated with or endorsed by CMS, NCQA, any steward named here, or Databricks.

## 2. Open Quality MCP server

- **Type:** MCP server. **Product category:** AI
- **Host:** `https://openquality.us`. **Port:** 443. **Base path:** `/mcp`. **Sign-in:** bearer token
- **Subtitle:** Five read-only tools to find quality measures and read their code, terms and known issues. No account needed.
- **Documentation:** https://openquality.us/mcp-setup. **License link:** https://github.com/FHIR-IQ/openquality/blob/main/LICENSE

> A read-only server that lets an agent find a healthcare quality measure and read its code, its owner's notices and what implementers have learned about it.
>
> **The token.** The server needs no account. Databricks asks for a bearer token, so enter any word, such as `none`. Never enter a real password or key.
>
> **Tools**
> - `search_measures`: find a measure by CMS id, title, steward or package id.
> - `get_measure`: its version, terms, origin, value set references, file list and known issues.
> - `get_artifact`: the text of one file, such as CQL.
> - `get_bundle`: the measure and its libraries as one FHIR Bundle.
> - `known_issues`: defects, interpretation questions and implementation notes in full.
>
> The server answers from the Open Quality repository at the commit each result names. It does not run measures, give out value set codes or accept patient data. Never send it any.
>
> **Read the terms before you use a measure.** Open Quality asserts no license for the 52 CMS measures, and some of their notices limit commercial use. Results include the notices.
>
> **Related listings:** Open Quality measures and Open Quality skills.
>
> **Tell us what you need:** https://github.com/FHIR-IQ/openquality/issues/new?template=tell-us-what-you-need.yml. That form is public, so do not include patient data.
>
> Open Quality is not a measure steward. It is not affiliated with or endorsed by CMS, NCQA, any steward named here, or Databricks.

## 3. Open Quality skills

- **Type:** Agent skills. **Product category:** AI. **Share:** `openquality-agent-skills`
- **Subtitle:** Three agent skills to find quality measures, load their value sets and run them on test patients.
- **Documentation:** https://github.com/FHIR-IQ/openquality/tree/main/databricks/skills. **License link:** https://github.com/FHIR-IQ/openquality/blob/main/LICENSE

> Three agent skills for working with healthcare quality measures. They go with the Open Quality measures and Open Quality MCP server listings.
>
> - `find-a-measure` finds a measure and explains it, always with its version, terms and known issues.
> - `load-value-sets` lists the value sets a measure needs, and gets them with your own VSAC account.
> - `run-a-measure` runs a measure on synthetic patients and explains the result. It needs a copy of the public repository and Node 22, so it works in a coding agent such as Claude Code, not inside Databricks.
>
> **Requirements.** Databricks agent skills are in preview, and your workspace may need the preview turned on. The same skills are in the public repository.
>
> The skills hold instructions, not data. They tell the agent not to read real patient data into a chat.
>
> **Tell us what you need:** https://github.com/FHIR-IQ/openquality/issues/new?template=tell-us-what-you-need.yml. That form is public, so do not include patient data.
>
> Open Quality is not a measure steward. It is not affiliated with or endorsed by CMS, NCQA, any steward named here, or Databricks.

## Provider profile

The FHIR IQ profile describes directory data only. Add this paragraph before the first listing:

> It also maintains Open Quality (openquality.us), an open collection of healthcare quality measures as code, with their owners' notices, known issues and synthetic test cases. Terms for Open Quality listings are at openquality.us/terms.

## Taking a listing down

Unpublish it in the console, remove the object from its share, then drop the table and its old
files. Copies a customer already made are out of reach.
