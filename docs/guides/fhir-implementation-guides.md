---
title: FHIR implementation guides for measure teams
summary: Which FHIR implementation guide covers which data, the version published now, whether a US rule names it, and what a quality measure reads from it.
section: Standards
order: 10
checked: "2026-12-31"
---
FHIR defines general records such as Patient, Observation and ExplanationOfBenefit. An implementation guide (IG) narrows them for one job: which fields are required, which code systems to use, and which API calls to support. A measure team meets about twenty of them. This page says which one covers your data, which version is current, and which versions a US rule names.

The published version and the regulated version are often different. Check both before you write "conformant" in a contract.

## I have this data, which guide?

| I have | Start with | What a measure gets |
|---|---|---|
| Clinical data from a certified EHR | US Core | Conditions, labs, vital signs, medications, encounters |
| Clinical data for an eCQM written in CQL | QI-Core | US Core plus what measures need, such as "not done, with a reason" |
| Paid claims from a health plan | CARIN Blue Button | Diagnoses, procedures, dates, bill type, discharge status |
| Claims and clinical data from another payer | Da Vinci PDex | Payer-held clinical data, claims, prior authorizations |
| A plan's provider directory | PDex Plan-Net | Networks, locations, specialties |
| A list of members assigned to a provider | Da Vinci ATR | Who belongs in the denominator |
| Data for thousands of patients | Bulk Data Access | Files of FHIR resources, one JSON record per line |
| Chart documents a payer asked for | Da Vinci CDex | C-CDA documents, PDFs or FHIR resources |
| FHIR data to query with SQL | SQL on FHIR | Flat tables defined once and reused |
| Measure logic to publish | Quality Measure IG and CRMI | Measure and Library resources, versions, packages |
| Measure results or gap lists to send | DEQM | MeasureReport resources and gaps in care |
| Coverage details from an ID card | CARIN Digital Insurance Card | Member and plan identifiers |

## Current versions and the versions rules name

Published versions and dates come from each guide's history file on hl7.org, read on 2026-12-31. Ballots are drafts and are not counted as current. "Named in regulation" means listed in [45 CFR 170.215](https://www.ecfr.gov/current/title-45/section-170.215), where the Office of the National Coordinator for Health IT (ONC) adopts API standards for HHS.

### Measures and clinical data

| Guide | Current version | Named in regulation |
|---|---|---|
| [US Core](https://hl7.org/fhir/us/core/history.html) | 9.0.0, 2026-05-31 | 6.1.0 |
| [QI-Core](https://hl7.org/fhir/us/qicore/history.html) | 7.0.2, 2026-04-04 | Not listed |
| [Quality Measure IG](https://hl7.org/fhir/us/cqfmeasures/history.html) (cqfmeasures) | 5.0.0, 2024-11-04 | Not listed |
| [CRMI](https://hl7.org/fhir/uv/crmi/history.html) | 2.0.0, 2026-07-02 | Not listed |
| [DEQM](https://hl7.org/fhir/us/davinci-deqm/history.html), includes Gaps in Care | 5.0.0, 2025-05-19 | Not listed |
| [Bulk Data Access](https://hl7.org/fhir/uv/bulkdata/history.html) | 4.0.0, 2026-12-18 | 1.0.0 |
| [SQL on FHIR](https://hl7.org/fhir/uv/sql-on-fhir/3.0.0-202609-ballot/en/index.html) | 2.0.0 at its original site; 3.0.0 is a ballot, 2026-08-14 | Not listed |

### Claims, payers and prior authorization

| Guide | Current version | Named in regulation |
|---|---|---|
| [CARIN Blue Button](https://hl7.org/fhir/us/carin-bb/history.html) | 2.2.0, 2026-03-27 | 2.2.0 |
| [CARIN Digital Insurance Card](https://hl7.org/fhir/us/insurance-card/history.html) | 1.1.0, 2024-04-16 | Not listed |
| [Da Vinci PDex](https://hl7.org/fhir/us/davinci-pdex/history.html) | 2.2.0, 2026-08-22 | 2.1.0 |
| [PDex Plan-Net](https://hl7.org/fhir/us/davinci-pdex-plan-net/history.html) | 1.2.0, 2025-02-25 | 1.2.0 |
| [Da Vinci HRex](https://hl7.org/fhir/us/davinci-hrex/history.html) | 1.2.0, 2026-03-24 | Not listed |
| [Da Vinci ATR](https://hl7.org/fhir/us/davinci-atr/history.html) | 2.1.0, 2025-05-16 | Not listed |
| [Da Vinci CRD](https://hl7.org/fhir/us/davinci-crd/history.html) | 2.2.1, 2026-03-27 | 2.2.1 |
| [Da Vinci DTR](https://hl7.org/fhir/us/davinci-dtr/history.html) | 2.2.0, 2026-03-27 | 2.2.0 |
| [Da Vinci PAS](https://hl7.org/fhir/us/davinci-pas/history.html) | 2.2.1, 2026-03-27 | 2.2.1 |
| [Da Vinci CDex](https://hl7.org/fhir/us/davinci-cdex/history.html) | 2.1.0, 2025-02-11 | 2.1.0 |
| [Da Vinci Risk Adjustment](https://hl7.org/fhir/us/davinci-ra/history.html) | 2.1.0, 2025-07-02 | Not listed |
| [Da Vinci VBPR](https://hl7.org/fhir/us/davinci-vbpr/history.html) | 1.1.0, 2025-12-08 | Not listed |

### What "named" does and does not mean

- **Listed is not the same as required of you.** CRD, DTR and PAS are tied to EHR certification criteria in [45 CFR 170.315(g)(31) to (33)](https://www.ecfr.gov/current/title-45/section-170.315). For payers, the 2024 CMS rule (CMS-0057-F) requires FHIR 4.0.1, US Core and other base standards, and only [recommends](https://www.federalregister.gov/documents/2024/02/08/2024-00895/medicare-and-medicaid-programs-patient-protection-and-affordable-care-act-advancing-interoperability) CARIN Blue Button, PDex, CRD, DTR and PAS.
- **That may change.** A [proposed rule of April 14, 2026](https://www.federalregister.gov/documents/2026/04/14/2026-07205/medicare-and-medicaid-programs-patient-protection-and-affordable-care-act-interoperability-standards) (CMS-0062-P) would make those payer guides mandatory from October 1, 2027. We found no final rule by December 31, 2026.
- **Payer rules point to an empty paragraph.** The Medicare Advantage API rule, [42 CFR 422.119(c)](https://www.ecfr.gov/current/title-42/section-422.119), still points to the paragraph that held US Core 3.1.1. The Medicaid and federal exchange rules do the same. That version expired on January 1, 2026, and [ONC's October 2026 rule](https://www.federalregister.gov/documents/2026/10/28/2026-21943/health-data-technology-and-interoperability-onc-deregulatory-actions-to-unleash-prosperity) removed it. US Core 6.1.0 is the only version now in the list. The proposed rule would update the references.
- **Newer versions can be allowed.** ONC approves some for voluntary use in certified software. The [2026 list](https://healthit.gov/resources/2026-standards-version-advancement-process-svap-fact-sheet/) adds US Core 9.0.0, and 7.0.0 and 8.0.0 stay available. Section 422.119(c)(4) lets Medicare Advantage plans use ONC-approved updates, with conditions.

## What each guide is for

### Guides that carry the measure

**US Core** sets the minimum profiles for US clinical data. It follows the federal data list, USCDI. Most measure inputs start here.

**QI-Core** builds on US Core for quality measures and decision support. Most CQL in this library declares `using QICore version '6.0.0'`, which is older than the current 7.0.2. Do not mix versions without testing. Watch [US Quality Core](https://hl7.org/fhir/us/quality-core/1.0.0-202609-ballot/en/index.html) too: a first ballot, dated 2026-08-13, profiles the federal USCDI+ Quality data list. It says itself that it is not an update to federal health IT certification rules.

**Quality Measure IG** says how to write a measure as FHIR `Measure` and `Library` resources with CQL: populations, scoring and stratifiers.

**CRMI** covers publishing those artifacts: versions, dependencies and packaging. In this repository `pnpm oq fhir-bundle <package>` writes a Bundle in the shape of the CRMI package operation.

**DEQM** moves data and results. It defines individual, summary and subject-list MeasureReports. Gaps in Care is part of it, with a `care-gaps` operation and a status for each gap.

### Guides that carry the data

**CARIN Blue Button** presents adjudicated claims as ExplanationOfBenefit. It has profiles for inpatient, outpatient, professional, pharmacy and oral claims. Each also has a "Basis" profile without the financial requirements.

**CARIN Digital Insurance Card** puts the contents of the ID card in Coverage, Patient and Organization. A measure might use it to check plan identity. It is not an enrollment history.

**PDex** shares payer-held data with members, providers and other payers. It also profiles ExplanationOfBenefit for prior authorizations. Filter these out before you count claims.

**PDex Plan-Net** describes plans, networks, organizations and practitioners. Use it for attribution by specialty or location, not for clinical logic.

**HRex** holds the shared profiles and operations that other Da Vinci guides build on. You rarely choose it directly.

**ATR** exchanges the member list for a value-based contract as a FHIR Group. It can set who is measured. It does not say who was continuously enrolled under a measure's own rules.

**CDex** lets a payer request clinical data or attachments from a provider. It can support chart review for measures that claims cannot answer.

**Bulk Data** exports data for a whole group in the background. It is transport only. It does not fix missing or poorly coded data.

**SQL on FHIR** defines a `ViewDefinition`, which turns resources into rows. Many community packages here carry views and SQL. See [how to run them](https://github.com/FHIR-IQ/openquality/blob/main/docs/running-measures.md).

### Guides that sit next to quality

**CRD, DTR and PAS** support prior authorization. See [Electronic prior authorization](/learn/electronic-prior-authorization).

**Risk Adjustment** reports coding gaps between payer and provider. A coding gap is not a care gap, even though both can travel in a MeasureReport.

**VBPR** reports financial and quality performance under a contract. It reuses DEQM's summary report and ATR's Group.

## Example: one hospital claim, field by field

Four Prevention Quality Indicator (PQI) packages count hospital admissions from claims: [PQI 01](/measures/pqi-01-diabetes-short-term-complications), [PQI 05](/measures/pqi-05-copd-asthma-older-adults), [PQI 08](/measures/pqi-08-heart-failure) and [PQI 15](/measures/pqi-15-asthma-younger-adults). They read ExplanationOfBenefit in the shape of the CARIN inpatient profile, because QI-Core has no profile for that type. All four are drafts written by AI agents and await human clinical review.

This is how PQI 08 reads one synthetic claim from its `one-admission` test case.

| Claim fact | ExplanationOfBenefit field | Value in the test | How PQI 08 uses it |
|---|---|---|---|
| Final claim | `status`, `use`, `outcome` | `active`, `claim`, `complete` | All three must match |
| Institutional | `type` | `institutional` | Must match |
| Inpatient | `subType` | `inpatient` | Must match |
| Stay dates | `supportingInfo`, category `admissionperiod`, `timingPeriod` | 2026-03-10 to 2026-03-14 | Start gives age; end gives the discharge date |
| Billing dates | `billablePeriod` | Same dates | Fallback for the stay dates |
| Bill type | `supportingInfo`, category `typeofbill` | `0111` | If present, must be hospital inpatient. First and continuing interim bills and voids are left out; the last bill of a series counts |
| Discharge status | `supportingInfo`, category `discharge-status` | `01` | `30`, still a patient, is left out |
| Point of origin | `supportingInfo`, category `pointoforigin` | `1` | Transfers in are excluded |
| Principal diagnosis | `diagnosis`, type `principal` | `I50.23` | Must be on the heart failure list |
| DRG | `supportingInfo`, category `drg` | Absent | `999`, ungroupable, is excluded |
| Procedures | `procedure` | Absent | Listed cardiac procedures are excluded |

The same claim as JSON, cut down to three of those facts:

```json
{
  "resourceType": "ExplanationOfBenefit",
  "status": "active",
  "use": "claim",
  "outcome": "complete",
  "supportingInfo": [{
    "sequence": 1,
    "category": { "coding": [{
      "system": "http://hl7.org/fhir/us/carin-bb/CodeSystem/C4BBSupportingInfoType",
      "code": "admissionperiod" }] },
    "timingPeriod": { "start": "2026-03-10", "end": "2026-03-14" }
  }],
  "diagnosis": [{
    "sequence": 1,
    "diagnosisCodeableConcept": { "coding": [{
      "system": "http://hl7.org/fhir/sid/icd-10-cm", "code": "I50.23" }] },
    "type": [{ "coding": [{
      "system": "http://terminology.hl7.org/CodeSystem/ex-diagnosistype",
      "code": "principal" }] }]
  }]
}
```

Three traps:

1. **A valid claim can still lack what you need.** In [CARIN Blue Button 2.2.0](https://hl7.org/fhir/us/carin-bb/STU2.2/StructureDefinition-C4BB-ExplanationOfBenefit-Inpatient-Institutional.html) the admission period is required. Bill type, point of origin, discharge status and DRG are optional. Count how often each is filled in.
2. **Codes must match exactly.** ICD-10-CM needs its decimal point: `I50.23`, not `I5023`.
3. **Cancelled and replaced claims must be resolved first.** The logic does not match a replacement bill to the original.

[Claims data quality](/learn/claims-data-quality) has more checks.

## Before you start

- Write down the exact version of every guide, not just its name.
- Ask the sender for its CapabilityStatement and ten sample records.
- Validate the samples against that version.
- Measure how often each field your logic reads is filled in. Conformance does not tell you this.
- Check the history page again before go-live. US Core, CRMI and Plan-Net posted new ballots in late 2026.

An AI agent wrote this page, and no human expert has reviewed it yet.

## Sources

All read on 2026-12-31.

- HL7 International, version history file (`package-list.json`) for each guide in the tables, at hl7.org/fhir. The history pages linked in the tables show the same releases.
- HL7 International, home pages of the guides described above, in the versions listed. SQL on FHIR and US Quality Core: ballot versions, August 2026.
- HL7 International, [CARIN Blue Button 2.2.0 inpatient profile](https://hl7.org/fhir/us/carin-bb/STU2.2/StructureDefinition-C4BB-ExplanationOfBenefit-Inpatient-Institutional.html), March 27, 2026, read from the published package.
- eCFR, [45 CFR 170.215](https://www.ecfr.gov/current/title-45/section-170.215), [45 CFR 170.315](https://www.ecfr.gov/current/title-45/section-170.315) and [42 CFR 422.119](https://www.ecfr.gov/current/title-42/section-422.119), text as of December 28, 2026.
- CMS, [Interoperability and Prior Authorization final rule, CMS-0057-F](https://www.federalregister.gov/documents/2024/02/08/2024-00895/medicare-and-medicaid-programs-patient-protection-and-affordable-care-act-advancing-interoperability), February 8, 2024.
- CMS, [Interoperability Standards and Prior Authorization for Drugs proposed rule, CMS-0062-P](https://www.federalregister.gov/documents/2026/04/14/2026-07205/medicare-and-medicaid-programs-patient-protection-and-affordable-care-act-interoperability-standards), April 14, 2026.
- ONC, [Deregulatory Actions final rule (HTI-5)](https://www.federalregister.gov/documents/2026/10/28/2026-21943/health-data-technology-and-interoperability-onc-deregulatory-actions-to-unleash-prosperity), October 28, 2026.
- ONC, [2026 SVAP fact sheet](https://healthit.gov/resources/2026-standards-version-advancement-process-svap-fact-sheet/), 2026.
- Open Quality, [PQI 08 package](https://github.com/FHIR-IQ/openquality/tree/main/measures/community/pqi-08-heart-failure): CQL, README and test cases.
