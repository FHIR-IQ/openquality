---
title: Frequently asked questions
summary: Short answers on what Open Quality is, rights and HEDIS, value sets, engines, reporting, testing, and how to take part.
section: Start here
order: 30
checked: "2026-12-31"
---

Short answers, each with a link to more. If your question is missing, [open an issue](https://github.com/FHIR-IQ/openquality/issues/new/choose).

## About the project

### What is Open Quality?

It is an open library of healthcare quality measures, written in CQL, SQL and FHIR. Beside the measures it keeps a record of what people learned when they used them: unclear rules, defects and test cases. The [README](https://github.com/FHIR-IQ/openquality/blob/main/README.md) says what is finished and what is not.

### What is it not?

It is not a measure steward, a certified measure engine or a reporting service. It does not give clinical advice. It has no server that stores or scores patients. The [collection notes](https://github.com/FHIR-IQ/openquality/blob/main/measures/README.md) say that nothing in the library is a final specification.

### Is it affiliated with CMS, NCQA or HL7?

No. None of them runs, sponsors or endorses it. Some measures here come from CMS programs, and NCQA is the steward of some of those. A steward's name on a package tells you who owns the measure, not who published the copy. See [Governance](https://github.com/FHIR-IQ/openquality/blob/main/GOVERNANCE.md).

### Who runs it?

FHIR IQ founded it and runs it today, with one maintainer. The project has a written commitment to share control as more people contribute. See [Governance](https://github.com/FHIR-IQ/openquality/blob/main/GOVERNANCE.md).

## Rights and licenses

### Can I use these measures in a commercial product?

Check each package first. The tools are under the MIT license. The measures copied from CMS program content are not that simple: each carries its own copyright text, and some of it limits use to noncommercial purposes. Read the `rights` section of the package and ask the steward or your lawyer. The [knowledge entry on notices](https://github.com/FHIR-IQ/openquality/blob/main/knowledge/corpus/2026-010-seeded-measures-carry-their-own-notices.md) sets out the problem.

### What does NOASSERTION mean?

It means the project makes no claim about the license. The source repository is offered under one license, while the Measure files inside it carry other terms. Which one governs is unresolved, so the package shows you both. See [the package format](https://github.com/FHIR-IQ/openquality/blob/main/spec/README.md#rights).

### Is there any HEDIS content here?

No, and there will not be. NCQA owns HEDIS. Its [terms](https://store.ncqa.org/hedis-my-2026-volume-2-epub.html) allow internal, noncommercial use of a purchased copy, and require NCQA's approval for other uses, including publication. For HEDIS rates, work with NCQA or a certified vendor.

### NCQA is the steward of some packages. Is that not HEDIS?

No. Those are measures for CMS clinician programs, published through CMS tools, with NCQA as steward. A HEDIS measure on the same topic has its own specification and can give a different rate. NCQA's copyright notice still applies to its measures and is copied into each package. See the [collection notes](https://github.com/FHIR-IQ/openquality/blob/main/measures/cms-fhir-2026/README.md) and [Star ratings](/learn/star-ratings).

## Value sets and codes

### Why do I need a VSAC account?

Most measures refer to lists of codes, called value sets. Some of those codes are licensed, so this library links to the lists and does not copy them. The National Library of Medicine's Value Set Authority Center (VSAC) provides them, and needs a [free UMLS license](https://www.nlm.nih.gov/vsac/support/usingvsac/vsacfhirapi.html). Many packages in the community collection name their codes directly and need no account.

### Why are CPT codes shown without descriptions?

The American Medical Association licenses the CPT descriptions. The library keeps the code number and removes the display text. Some imported CQL still uses the wording as a code name, and these pages show the number instead ([details](/knowledge/corpus-2026-016)). See the [terminology policy](https://github.com/FHIR-IQ/openquality/blob/main/TERMINOLOGY.md) and [Code systems](/learn/code-systems).

## Running measures

### Should I use CQL or SQL?

Use CQL if you have FHIR data and a CQL engine, or want the form used by the FHIR versions of CMS measures. Use SQL if your data is in a warehouse. Some packages have both, tested on the same synthetic patients. The SQL reads tables made from FHIR resources, so you still have to map your data to them. See [Running measures](https://github.com/FHIR-IQ/openquality/blob/main/docs/running-measures.md#sql).

### Which engines work?

The CQL is tested here with one engine, [fqm-execution](https://github.com/projecttacoma/fqm-execution). The SQL is tested in DuckDB and PostgreSQL. Other engines may work, but we have not tried them. `oq fhir-bundle` writes a package in a standard FHIR form that you can load elsewhere. If you test another engine, please [tell us the result](https://github.com/FHIR-IQ/openquality/issues/new/choose).

### Can I submit the results to CMS or a health plan?

No. Treat a rate from here as a calculation for your own use. CMS says you must report with the [current version of its eCQM specifications](https://ecqi.healthit.gov/ecqms/about-ecqms), and the FHIR packages here are drafts, not those specifications. Use the reporting route that your program accepts.

### Can a package tell me my star rating?

No. Stars depend on how you compare with others, and often on surveys, inspections or risk models that are not here. See [Star ratings](/learn/star-ratings).

### Why is my initial population zero?

It is nearly always the data. The usual causes are a missing field, a code from another list, or a record sent as a different resource type. For example, some measures read sex only from the `us-core-sex` extension. See [EHR data quality](/learn/ehr-data-quality) and [Claims data quality](/learn/claims-data-quality).

## Trust and testing

### What does "draft" mean?

It means nobody should report from it or use it for care yet. AI agents wrote many packages in the community collection from public specifications. Those packages say so at the top of the README, and are waiting for review by a human clinician. The copied CMS measures are also drafts, because their source describes them that way. See [From draft to production](https://github.com/FHIR-IQ/openquality/blob/main/docs/from-draft-to-production.md).

### How are measures tested?

Most measures come with synthetic patients and the result expected for each. A command runs the logic and compares every count. A pass shows that the logic gives the expected answers. It does not show that the expected answers are right, or that your data fits. The [table of checks](https://github.com/FHIR-IQ/openquality/blob/main/docs/from-draft-to-production.md) says what each one proves.

### What does Level 1 mean?

The package has a valid manifest, clear rights and sources, well-formed value set references and a README with the required sections. It does not mean that the logic is correct. No package is above Level 1 today, because the checks for the next level are not built. See [the levels](https://github.com/FHIR-IQ/openquality/blob/main/spec/README.md#conformance-levels).

## Terms people mix up

### What is the difference between a CQM, an eCQM and a dQM?

| Term | Meaning |
|---|---|
| CQM | Clinical quality measure, the general term. "MIPS CQM" is narrower: one of the [collection types](https://www.ecfr.gov/current/title-42/section-414.1305) in the CMS clinician program |
| eCQM | A measure in a [standard electronic format](https://ecqi.healthit.gov/ecqms/about-ecqms), using data from electronic health records or other clinical systems |
| dQM | A digital measure that can use data from many sources through standards such as FHIR. CMS calls eCQMs a [subset of dQMs](https://ecqi.healthit.gov/dqm/about-dqms) |

One warning: the HL7 measure guide [calls dQM and eCQM synonyms](https://hl7.org/fhir/us/cqfmeasures/STU5/glossary.html). Ask what a speaker means.

### What is the difference between US Core and QI-Core?

US Core sets the basic rules for sharing health records in FHIR in the United States. QI-Core builds on it and adds what quality measures need, such as a way to say that something was not done. The current versions are [US Core 9.0.0](https://hl7.org/fhir/us/core/) and [QI-Core 7.0.2](https://hl7.org/fhir/us/qicore/). The copied CMS packages use QI-Core 6.0.0. See [FHIR implementation guides](/learn/fhir-implementation-guides).

## Taking part

### How do I report a problem?

[Open an issue](https://github.com/FHIR-IQ/openquality/issues/new/choose) and pick a form: question, unclear rule, defect, note or test case. You need a GitHub account but no code. You do not have to be sure you are right. If you need an official answer, ask the steward through the [eCQM issue tracker](https://oncprojectracking.healthit.gov/support/projects/CQM/summary).

### How do I add a measure?

Copy the [template](https://github.com/FHIR-IQ/openquality/blob/main/measures/TEMPLATE), fill it in, run `pnpm oq validate`, and open a pull request. You must have the right to publish it. [Contributing](https://github.com/FHIR-IQ/openquality/blob/main/CONTRIBUTING.md) has the steps, and [Authoring measures](https://github.com/FHIR-IQ/openquality/blob/main/docs/authoring-measures.md) covers writing one from a public specification.

### What happens when I sign in with GitHub?

The site reads your public GitHub profile and nothing else. It keeps your GitHub name in a cookie in your browser, for up to 30 days. It does not keep the GitHub access token, and it has no database. Signing in is only used to show you your own contributions, and nothing on the site needs it. The [code](https://github.com/FHIR-IQ/openquality/blob/main/site/api/_auth.ts) is public.

## Privacy

### Is patient data ever sent to Open Quality?

No. The site has no place to upload patient data, and the scoring command runs on your own machine. Do not put real patient details in an issue, a pull request or a search, even with the names removed. See [Patient data](https://github.com/FHIR-IQ/openquality/blob/main/docs/from-draft-to-production.md#patient-data).

### Can I use an AI assistant with these measures?

Yes, on the code and on synthetic patients. The [Quick start](/learn/quick-start-claude-code) shows how to connect one. Do not give it real patient data unless your organization has an agreement with the vendor that covers that use.

An AI agent wrote this page. No human expert has reviewed it yet.

## Sources

- [About eCQMs](https://ecqi.healthit.gov/ecqms/about-ecqms) and [About dQMs](https://ecqi.healthit.gov/dqm/about-dqms), eCQI Resource Center, CMS. Read 2026-12-31.
- [42 CFR 414.1305, definition of collection type](https://www.ecfr.gov/current/title-42/section-414.1305), eCFR, text as of 2026-12-01. Read 2026-12-31.
- [HEDIS MY 2026 Volume 2, license terms on the store page](https://store.ncqa.org/hedis-my-2026-volume-2-epub.html), NCQA. Read 2026-12-31.
- [FHIR Terminology Service for VSAC Resources](https://www.nlm.nih.gov/vsac/support/usingvsac/vsacfhirapi.html), National Library of Medicine. Read 2026-12-31.
- [Quality Measure Implementation Guide 5.0.0, glossary](https://hl7.org/fhir/us/cqfmeasures/STU5/glossary.html), HL7 International, 2024-11-04. Read 2026-12-31.
- [US Core 9.0.0 (STU 9)](https://hl7.org/fhir/us/core/), HL7 International, 2026-05-31. Read 2026-12-31.
- [QI-Core 7.0.2 (STU 7)](https://hl7.org/fhir/us/qicore/), HL7 International, 2026-04-04. Read 2026-12-31.
- [fqm-execution](https://github.com/projecttacoma/fqm-execution), project README. Read 2026-12-31.
- Policy and command pages in [this repository](https://github.com/FHIR-IQ/openquality), linked where used.
