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

## Provider profile

The FHIR IQ profile describes directory data only. Add this paragraph before the first listing:

> It also maintains Open Quality (openquality.us), an open collection of healthcare quality measures as code, with their owners' notices, known issues and synthetic test cases. Terms for Open Quality listings are at openquality.us/terms.
