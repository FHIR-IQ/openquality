---
title: Electronic prior authorization
summary: Who must support electronic prior authorization, the dates in force at the end of 2026, how CRD, DTR and PAS work, and how to measure the process.
section: Standards
order: 20
checked: "2026-12-31"
---
Prior authorization means a payer must approve a service before it is provided. The main federal rule is the CMS Interoperability and Prior Authorization final rule, CMS-0057-F. Its decision deadlines and public metrics began in 2026. Its API requirements begin in 2027, on January 1 for most payers it covers. We found no rule that delays that date.

This repository has no prior authorization package. This page covers the rules, the standards and how you could measure the process yourself. It is not legal advice.

## What is in force, and what is only proposed

| Date | What happens | Status |
|---|---|---|
| January 1, 2026 | Decision time limits and specific denial reasons begin | [In force](https://www.ecfr.gov/current/title-42/section-422.122) |
| March 31, 2026 | First public metrics due, for calendar year 2025 | [In force](https://www.federalregister.gov/documents/2024/02/08/2024-00895/medicare-and-medicaid-programs-patient-protection-and-affordable-care-act-advancing-interoperability) |
| January 1, 2027 | Prior Authorization, Provider Access and Payer-to-Payer APIs begin; prior authorization data added to the Patient Access API | Final |
| March 31, 2027 | Second public metrics due, for calendar year 2026 | Final |
| 2027 | Clinician and hospital measure is optional, for 10 bonus points | [Final, changed in 2026](https://www.federalregister.gov/documents/2026/11/09/2026-22743/medicare-and-medicaid-programs-cy-2027-payment-policies-under-the-physician-fee-schedule-and-other) |
| October 1, 2027 | Drug prior authorization and mandatory FHIR guides for payers | [Proposed](https://www.federalregister.gov/documents/2026/04/14/2026-07205/medicare-and-medicaid-programs-patient-protection-and-affordable-care-act-interoperability-standards), April 2026 |
| 2028 | Clinician and hospital measure becomes required; clinicians get a second one for prescription drugs | Final |

Two proposals to watch:

- **CMS-0062-P, April 14, 2026.** It would extend the rules to drugs, require payers to use the FHIR guides, add metrics, and make FHIR the HIPAA standard for prior authorization. Comments closed on June 15, 2026. We found no final rule by December 31, 2026.
- **Medicare Advantage rule for 2028, [November 25, 2026](https://www.federalregister.gov/documents/2026/11/25/2026-23960/medicare-program-contract-year-2028-policy-and-technical-changes-to-the-medicare-advantage-program).** It would make plans require in-network providers, by contract, to use the plan's Prior Authorization API and test it each year. Comments are open until January 19, 2027.

## Who must comply

| Payer | Standard decision | Expedited decision | API starts |
|---|---|---|---|
| Medicare Advantage | [7 calendar days](https://www.ecfr.gov/current/title-42/section-422.568) | [72 hours](https://www.ecfr.gov/current/title-42/section-422.572) | January 1, 2027 |
| Medicaid fee-for-service | [7 calendar days](https://www.ecfr.gov/current/title-42/section-440.230), or less if state law says so | 72 hours, or less if state law says so | January 1, 2027, unless CMS grants an [extension or exemption](https://www.ecfr.gov/current/title-42/section-431.80) |
| CHIP fee-for-service | [7 calendar days](https://www.ecfr.gov/current/title-42/section-457.495), or as existing state law sets | 72 hours, or as existing state law sets | [January 1, 2027](https://www.ecfr.gov/current/title-42/section-457.732), unless CMS grants an extension or exemption |
| Medicaid and CHIP managed care | [Up to 7 calendar days](https://www.ecfr.gov/current/title-42/section-438.210), for rating periods starting in 2026 or later | 72 hours | Rating period starting on or after January 1, 2027 |
| Marketplace plans on the federal exchange | This rule did not change their limits | This rule did not change their limits | [Plan years](https://www.ecfr.gov/current/title-45/section-156.223) starting on or after January 1, 2027, with an exception process |

Limits can often be extended by up to 14 days, for example when the patient asks. Drugs are outside all of these CMS-0057-F requirements. They have their own rules.

Employer plans and other coverage outside these programs are not covered by CMS-0057-F. CMS encourages them to adopt it voluntarily.

**Denials.** Since January 1, 2026, a covered payer must give the provider a specific reason, whatever channel was used. CMS says a reason could cite the plan provision, the coverage criteria, or how the documentation fell short.

**State law.** States add their own rules for the plans they regulate. Washington, for example, gives carriers [three calendar days, excluding holidays](https://app.leg.wa.gov/RCW/default.aspx?cite=48.43.830), for a standard request sent electronically, and one calendar day for an expedited one. The clock starts when the request has the necessary information. Check each state where you operate.

## X12 278 and FHIR

HIPAA names the X12 278 transaction as the [standard for dental, professional and institutional prior authorization](https://www.ecfr.gov/current/title-45/section-162.1302). Retail pharmacy drugs have a separate NCPDP standard. On February 28, 2024, HHS [announced enforcement discretion](https://www.cms.gov/files/document/discretion-x12-278-enforcement-guidance-letter-remediated-2024-02-28.pdf): it will not act against HIPAA covered entities that use an all-FHIR Prior Authorization API without the X12 278. The [2026 proposed rule](https://www.federalregister.gov/documents/2026/04/14/2026-07205/medicare-and-medicaid-programs-patient-protection-and-affordable-care-act-interoperability-standards) expects this to last through its proposed compliance dates.

The X12 278 remains the adopted standard. Write down which path you and each trading partner use. A separate [HIPAA attachments rule of March 24, 2026](https://www.federalregister.gov/documents/2026/03/24/2026-05676/administrative-simplification-adoption-of-standards-for-health-care-claims-attachments-transactions) covers claims only. HHS chose not to finalize attachments for prior authorization.

## How the three guides work together

| Step | Guide | What happens |
|---|---|---|
| 1. Ask | CRD, Coverage Requirements Discovery | The clinician signs an order. The EHR asks the payer whether approval and documents are needed. |
| 2. Document | DTR, Documentation Templates and Rules | The EHR or an app opens the payer's form and fills in what the record already holds. The clinician checks it. |
| 3. Submit | PAS, Prior Authorization Support | The EHR sends the request. The payer approves, denies or pends it. |

Federal rules now list [CRD 2.2.1, DTR 2.2.0 and PAS 2.2.1](https://www.ecfr.gov/current/title-45/section-170.215) for certified EHRs. For payers, CMS-0057-F recommends CRD, DTR and PAS and does not require them. [FHIR implementation guides](/learn/fhir-implementation-guides) has the full version table.

### Step 1: a CRD call

CRD uses CDS Hooks. This request is illustrative and shortened. Real calls also carry authorization and prefetched data.

```json
{
  "hook": "order-sign",
  "hookInstance": "d1577c69-dfbe-44ad-ba6d-3e05e953b2ea",
  "context": {
    "userId": "Practitioner/example",
    "patientId": "example",
    "draftOrders": { "resourceType": "Bundle", "type": "collection", "entry": [
      { "resource": {
          "resourceType": "ServiceRequest", "id": "order-1",
          "status": "draft", "intent": "order",
          "code": { "text": "Home health visit" },
          "subject": { "reference": "Patient/example" } } } ] }
  }
}
```

The payer answers by updating the order with a [coverage-information extension](https://hl7.org/fhir/us/davinci-crd/2.2.1/en/hooks.html). The key parts look like this:

```json
{
  "url": "http://hl7.org/fhir/us/davinci-crd/StructureDefinition/ext-coverage-information",
  "extension": [
    { "url": "coverage", "valueReference": { "reference": "Coverage/example" } },
    { "url": "covered", "valueCode": "covered" },
    { "url": "pa-needed", "valueCode": "auth-needed" },
    { "url": "doc-needed", "valueCode": "clinical" },
    { "url": "questionnaire", "valueCanonical": "http://example.org/Questionnaire/home-health" },
    { "url": "date", "valueDate": "2027-01-15" },
    { "url": "coverage-assertion-id", "valueString": "example-123" }
  ]
}
```

A `pa-needed` value of `no-auth` means no prior authorization is needed. The payer can still ask for documents for another purpose, so read `doc-needed` too.

### Step 2: CQL in DTR

A DTR form is a FHIR Questionnaire. [CQL fills in answers](https://hl7.org/fhir/us/davinci-dtr/2.2.0/en/specification.html) from the EHR and can decide which questions to show. This is the same language the measures here use, so the same skills and data problems apply. The logic should rely on US Core or HRex data elements.

This example finds the latest oxygen saturation. It is our illustration, not a payer's rule. It translates without errors in this repository's CQL translator. We have not run it against patient data.

```text
library HomeOxygenPrepopulation version '0.1.0'

using FHIR version '4.0.1'

include FHIRHelpers version '4.4.000' called FHIRHelpers

codesystem "LOINC": 'http://loinc.org'
code "Oxygen saturation by pulse oximetry": '59408-5' from "LOINC"

context Patient

define "Final Oxygen Saturations":
  [Observation: "Oxygen saturation by pulse oximetry"] O
    where O.status in { 'final', 'amended', 'corrected' }
    return Tuple { taken: O.effective as FHIR.dateTime, result: O.value as FHIR.Quantity }

define "Latest Oxygen Saturation":
  Last("Final Oxygen Saturations" S sort by taken.value).result
```

The form points to the CQL library with the `cqf-library` extension. A question then names the expression to use. If the EHR stores the value under another code, the answer stays blank and someone types it in.

### Step 3: a PAS request

The EHR posts a Bundle to `[base]/Claim/$submit`. The first entry is a Claim. This one is cut down from [the guide's home care example](https://hl7.org/fhir/us/davinci-pas/2.2.1/en/Claim-HomecareAuthorizationExample.html). It leaves out required parts, including the identifier and item extensions, so it will not validate.

```json
{
  "resourceType": "Claim",
  "status": "active",
  "type": { "coding": [{
    "system": "http://terminology.hl7.org/CodeSystem/claim-type", "code": "professional" }] },
  "use": "preauthorization",
  "patient": { "reference": "Patient/SubscriberExample" },
  "created": "2019-07-20T11:01:00+05:00",
  "insurer": { "reference": "Organization/InsurerExample" },
  "provider": { "reference": "Organization/UMOExample" },
  "priority": { "coding": [{
    "system": "http://terminology.hl7.org/CodeSystem/processpriority", "code": "normal" }] },
  "insurance": [{ "sequence": 1, "focal": true,
    "coverage": { "reference": "Coverage/InsuranceExample" } }],
  "item": [{ "sequence": 1, "productOrService": { "coding": [{
    "system": "http://www.cms.gov/Medicare/Coding/HCPCSReleaseCodeSets", "code": "G0154" }] } }]
}
```

The reply is a ClaimResponse. The review action code on each item gives the result. The guide's examples use `A1` for approved, `A3` for not approved and `A4` for pending. [The guide](https://hl7.org/fhir/us/davinci-pas/2.2.1/en/specification.html) says the user should see a response within 15 seconds. If a request is pended, the EHR subscribes to updates.

`use: preauthorization` matters for quality work. A request is not a claim, and it does not show that care took place. The [PQI 08](/measures/pqi-08-heart-failure) logic accepts only `use = 'claim'` for this reason.

## Drugs use a different path

Drugs under a pharmacy benefit use the NCPDP SCRIPT standard, not CRD, DTR and PAS. [Part D rules](https://www.ecfr.gov/current/title-42/section-423.160) list its prior authorization messages: `PAInitiationRequest`, `PARequest`, `PAAppealRequest`, `PACancelRequest` and their responses, plus `PANotification`. SCRIPT version 2017071 [expires on January 1, 2028](https://www.ecfr.gov/current/title-45/section-170.205). Version 2023011 is the other adopted version.

CMS-0062-P would split drugs this way: medical benefit drugs through the FHIR API, pharmacy benefit drugs through NCPDP standards.

## Clinician and hospital reporting

CMS-0057-F first made the Electronic Prior Authorization measure required from 2027. CMS [changed that for clinicians](https://www.federalregister.gov/documents/2026/11/09/2026-22743/medicare-and-medicaid-programs-cy-2027-payment-policies-under-the-physician-fee-schedule-and-other) in November 2026 and [for hospitals](https://www.federalregister.gov/documents/2026/08/04/2026-15833/medicare-program-hospital-inpatient-prospective-payment-systems-for-acute-care-hospitals-ipps-and) in August 2026.

| | 2027 | 2028 |
|---|---|---|
| Clinicians, MIPS Promoting Interoperability | Optional, 10 bonus points. One request through a Prior Authorization API using certified technology. | Required, not scored. One request using all three steps: coverage check, documentation, submission. |
| Hospitals, Medicare Promoting Interoperability | Optional, 10 bonus points | Required, not scored |
| Clinicians, prescription drugs | No measure | Required, not scored. One electronic request for a drug under a pharmacy benefit. |

These are yes/no attestations, with exclusions for the required years. In 2028 a MIPS clinician who neither attests "yes" nor claims an exclusion scores zero for the category. The measures show that the technology was used once. They do not show faster or fairer decisions.

## How to measure it

Covered payers must post these figures on their websites by March 31 each year. The list is in [42 CFR 422.122(c)](https://www.ecfr.gov/current/title-42/section-422.122) for Medicare Advantage, and it is much the same for the others. Drugs are excluded. Plans report by contract, state, plan or issuer, and combine all services.

The last column is our assessment, not part of the rule.

| Required figure | Can you compute it from PAS data? |
|---|---|
| List of items and services needing approval | No. It comes from payer policy. |
| Standard requests: percent approved | Yes, from priority and final review action |
| Standard requests: percent denied | Yes, same fields |
| Standard requests: percent approved after appeal | No. Needs the appeals system. |
| Requests with an extended review: percent approved | Partly. The extension must be recorded elsewhere. |
| Expedited requests: percent approved | Yes, if priority is reliable |
| Expedited requests: percent denied | Yes, if priority is reliable |
| Standard requests: average and median time to decision | Yes, if you keep receipt and final decision times |
| Expedited requests: average and median time to decision | Yes, same condition |

PAS data covers only requests sent that way. Fax, phone and portal requests count in the public figures too, so use the payer's utilization management system as the main source.

Decide and write down:

- How to count a request with several items and mixed results.
- How to count withdrawn, duplicate and incomplete requests.
- Whether a pended request keeps one clock from first receipt to final decision.
- Which time zone and time stamp you use. Report the median beside the average, because a few long cases move the average.

Useful figures the rule does not ask for include the share of requests sent electronically, the share of CRD answers that say no approval is needed, the share of form answers filled in automatically, and results by service type. Compare payers with care. A low denial rate can mean good requests, or a list full of services that did not need review.

## Readiness checklist

**Payer**

- List every line of business and its start date.
- Publish the list of services that need approval, and load the same list in the API.
- Record receipt, extension, decision and appeal times for every channel.
- Replace generic denial text with specific reasons.
- Record the guide versions you support, and test with at least one EHR.
- Reconcile the public metrics with source counts before March 31.
- Decide on X12, FHIR or both for each trading partner.

**Provider**

- Ask the EHR vendor when it will be certified for 45 CFR 170.315(g)(31), (32) and (33).
- List your top payers and services by request volume.
- Ask each payer for its API address, guide versions and test environment.
- Decide who checks pre-filled answers, and who works pended requests and denials.
- Keep a fax or portal fallback for payers not covered by the rule.
- Try one full request in 2027, before the measure is required in 2028.

An AI agent wrote this page, and no human expert has reviewed it yet.

## Sources

All read on 2026-12-31. eCFR text is as of December 28, 2026.

- CMS, [Interoperability and Prior Authorization final rule, CMS-0057-F](https://www.federalregister.gov/documents/2024/02/08/2024-00895/medicare-and-medicaid-programs-patient-protection-and-affordable-care-act-advancing-interoperability), 89 FR 8758, February 8, 2024.
- CMS and ONC, [Interoperability Standards and Prior Authorization for Drugs proposed rule, CMS-0062-P](https://www.federalregister.gov/documents/2026/04/14/2026-07205/medicare-and-medicaid-programs-patient-protection-and-affordable-care-act-interoperability-standards), 91 FR 19890, April 14, 2026.
- CMS, [Statement of enforcement discretion for the X12 278 standard, GL-2024-02](https://www.cms.gov/files/document/discretion-x12-278-enforcement-guidance-letter-remediated-2024-02-28.pdf), February 28, 2024.
- CMS, [CY 2027 Physician Fee Schedule final rule](https://www.federalregister.gov/documents/2026/11/09/2026-22743/medicare-and-medicaid-programs-cy-2027-payment-policies-under-the-physician-fee-schedule-and-other), 91 FR 70992, November 9, 2026.
- CMS, [FY 2027 hospital inpatient final rule](https://www.federalregister.gov/documents/2026/08/04/2026-15833/medicare-program-hospital-inpatient-prospective-payment-systems-for-acute-care-hospitals-ipps-and), 91 FR 49570, August 4, 2026.
- CMS, [Contract Year 2028 Medicare Advantage proposed rule](https://www.federalregister.gov/documents/2026/11/25/2026-23960/medicare-program-contract-year-2028-policy-and-technical-changes-to-the-medicare-advantage-program), 91 FR 76314, November 25, 2026.
- HHS, [Health Care Claims Attachments final rule](https://www.federalregister.gov/documents/2026/03/24/2026-05676/administrative-simplification-adoption-of-standards-for-health-care-claims-attachments-transactions), 91 FR 14350, March 24, 2026.
- eCFR, 42 CFR [422.122](https://www.ecfr.gov/current/title-42/section-422.122), [422.568](https://www.ecfr.gov/current/title-42/section-422.568), [422.572](https://www.ecfr.gov/current/title-42/section-422.572), [423.160](https://www.ecfr.gov/current/title-42/section-423.160), [431.80](https://www.ecfr.gov/current/title-42/section-431.80), [438.210](https://www.ecfr.gov/current/title-42/section-438.210), [440.230](https://www.ecfr.gov/current/title-42/section-440.230), [457.495](https://www.ecfr.gov/current/title-42/section-457.495), [457.732](https://www.ecfr.gov/current/title-42/section-457.732); 45 CFR [156.223](https://www.ecfr.gov/current/title-45/section-156.223), [162.1302](https://www.ecfr.gov/current/title-45/section-162.1302), [170.205](https://www.ecfr.gov/current/title-45/section-170.205), [170.215](https://www.ecfr.gov/current/title-45/section-170.215), [170.315](https://www.ecfr.gov/current/title-45/section-170.315).
- CMS, [Electronic Prior Authorization overview](https://www.cms.gov/priorities/electronic-prior-authorization/overview), which still gives January 1, 2027.
- HL7 International, [CRD 2.2.1](https://hl7.org/fhir/us/davinci-crd/2.2.1/en/hooks.html), [DTR 2.2.0](https://hl7.org/fhir/us/davinci-dtr/2.2.0/en/specification.html) and [PAS 2.2.1](https://hl7.org/fhir/us/davinci-pas/2.2.1/en/specification.html), March 27, 2026. [CDS Hooks 2.0](https://cds-hooks.hl7.org/2.0/).
- Washington State Legislature, [RCW 48.43.830](https://app.leg.wa.gov/RCW/default.aspx?cite=48.43.830). An amended version takes effect on January 1, 2027, with the same limits for electronic requests.
