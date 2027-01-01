# Databricks Marketplace listings

The wording of each listing, reviewed here before it is used. Listings are free, instantly
available and by FHIR IQ. The maintainer approves each one before it goes public.

Listings are made by hand in the provider console. Marketplace can drop a field without an
error, so read each listing back after saving it. Name another listing only once it is live.

| Field | Value |
|---|---|
| Subject category | Health |
| Terms of service | https://openquality.us/terms |
| Privacy policy | https://openquality.us/privacy |
| Updates | None promised |

## Open Quality MCP server

- **Type:** MCP server. **Product category:** AI
- **Live since:** 2026-12-31. **Listing id:** `b7fbce8f-8d61-4180-9cac-cf835c62e75f`
- **Host:** `https://openquality.us`. **Port:** 443. **Base path:** `/mcp`. **Sign-in:** bearer token
- **Subtitle:** Five read-only tools to find quality measures and read their code, terms and known issues. No account needed.
- **Documentation:** https://openquality.us/mcp-setup. **License link:** https://github.com/FHIR-IQ/openquality/blob/main/LICENSE

> A read-only server that lets an agent find a healthcare quality measure and read its code, its owner's notices and what implementers have learned about it. Shared free, for the benefit of the community.
>
> **Use it at your own risk.** We make no claim that any measure, code or answer is valid, accurate or complete. Check it yourself before you rely on it.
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
> **Read the terms before you use a measure.** Open Quality asserts no license for the 52 CMS measures, and some of their notices limit commercial use. `get_measure`, `get_artifact` and `get_bundle` return the notices.
>
> **Tell us what you need:** https://github.com/FHIR-IQ/openquality/issues/new?template=tell-us-what-you-need.yml. That form is public, so do not include patient data.
>
> Open Quality is not a measure steward. It is not affiliated with or endorsed by CMS, NCQA, any steward it names, or Databricks.

To take it down, unpublish it in the console. The server itself keeps running at openquality.us/mcp.

## Open Quality measures

- **Live since:** 2026-12-31. **Listing id:** `f0faad10-a777-4fb4-b1f8-f8872bb2f6b1`
- **Share:** `openquality-measures`. **Notebook:** `databricks/notebooks/find-a-measure.py`
- **Subtitle:** 54 quality measures as code, with terms, known issues and synthetic test cases. Not endorsed by CMS.
- **Documentation:** https://openquality.us/library. **License link:** https://openquality.us/terms

> **Read the terms before you use a measure.** The governing terms of 52 of the 54 measures are unresolved. Their files carry copyright and disclaimer text from their owners, and Open Quality asserts no license for them. Some notices limit commercial use, including those on the nine CMS measures whose notices come from NCQA. Every row about a package carries its notices, word for word.
>
> **Use it at your own risk.** The tables are shared free, for the benefit of the community. We make no claim that any measure, code or test case is valid, accurate or complete.
>
> **What is in it**
> - `packages`: 54 measures and the 17 shared CQL libraries they use, with version, steward, origin and what was changed.
> - `files`: the text of every file except the test cases, including CQL and FHIR Measure resources.
> - `test_cases`: 2,653 synthetic test cases, all but one with the counts it should give. No real people.
> - `value_set_references`: the identifiers of the value sets each package names.
> - `dependencies`: which shared libraries each package uses.
> - `known_issues`: 28 entries on defects, interpretation questions and lessons from implementers.
>
> Every table and column has a description. `source_commit` names the exact version in the public repository. The notebook finds a measure and shows its terms, logic, value sets, known issues and test cases.
>
> **What is not in it**
> - The codes in value sets. Get those from VSAC with your own free UMLS account.
> - A way to run measures inside Databricks. The open-source runner works on your own machine.
> - Real performance results, or HEDIS logic.
>
> The 52 CMS measures are for the 2026 performance period and were imported from a public repository on 2026-08-01. Of the other two, this project wrote a partial SQL on FHIR example for glycemic status, and an outside contributor wrote Hospital at Home eligibility. Each README says who wrote it. Level 1 in `packages` means that a package is described. It does not mean that anyone verified its logic.
>
> LOINC and SNOMED CT codes and names appear in the files. Their attributions and terms are at https://openquality.us/terms.
>
> **Related listings:** Open Quality MCP server and Open Quality skills.
>
> **Tell us what you need:** https://github.com/FHIR-IQ/openquality/issues/new?template=tell-us-what-you-need.yml. That form is public, so do not include patient data.
>
> Open Quality is not a measure steward. It is not affiliated with or endorsed by CMS, NCQA, any steward it names, or Databricks.

To take it down, unpublish it in the console and remove the tables from the share. Then drop the
tables in `openquality.measures` and `openquality.staging`, and the files in the staging volume.
Query the share from a workspace that installed it, to confirm that nothing can be read. Copies
that a customer already made are out of reach.

## Open Quality skills

- **Type:** Agent skills. **Product category:** AI. **Share:** `openquality-agent-skills`
- **Live since:** 2027-01-01. **Listing id:** `b43305dd-e047-4a60-9baf-1ba448378c7f`
- **Subtitle:** Three agent skills to find quality measures, load their value sets and run them on test patients.
- **Documentation:** https://github.com/FHIR-IQ/openquality/tree/main/databricks/skills. **License link:** https://github.com/FHIR-IQ/openquality/blob/main/LICENSE

> Three agent skills for working with healthcare quality measures. They go with the Open Quality measures and Open Quality MCP server listings. Shared free, for the benefit of the community.
>
> - `find-a-measure` finds a measure and explains it, and tells the agent to give its version, terms and known issues.
> - `load-value-sets` lists the value sets a measure needs, and gets them with your own VSAC account.
> - `run-a-measure` runs a measure on synthetic patients and explains the result. It needs a copy of the public repository and Node 22, so it works in a coding agent such as Claude Code, not inside Databricks.
>
> **Use them at your own risk.** An agent can still be wrong. We make no claim that its answers, or the measures, are valid, accurate or complete.
>
> **Requirements.** Databricks agent skills are in preview, and your workspace may need the preview turned on. The same skills are in the public repository.
>
> The skills hold instructions, not data. Each tells the agent not to read real patient data into a chat.
>
> **Tell us what you need:** https://github.com/FHIR-IQ/openquality/issues/new?template=tell-us-what-you-need.yml. That form is public, so do not include patient data.
>
> Open Quality is not a measure steward. It is not affiliated with or endorsed by CMS, NCQA, any steward it names, or Databricks.

To take it down, unpublish it in the console, remove the skills from the share, and delete them
from `openquality.agent_skills`.

## Provider profile

The FHIR IQ profile describes directory data. Databricks limits it to 1,000 characters, so only
this line was added, on 2026-12-31:

> Open Quality (openquality.us) is a separate project with its own terms.
