---
title: Code systems and value sets for quality measures
summary: Who owns each code system, its licence, release cycle and FHIR URL, how value sets and versions go wrong, and how to check a code with a terminology server.
section: Data
order: 40
checked: "2026-12-31"
---

A measure finds patients by code. If the code, its system or its version is wrong, the measure does not fail. It finds nobody.

This page is a reference for the code systems that US quality measures use, then a guide to the faults we have seen.

## The code systems

| System | Owner | What it codes in measures | Licence position | New versions |
|---|---|---|---|---|
| LOINC | [Regenstrief](https://www.regenstrief.org/article/loinc-version-2-83-enhances-global-health-data-exchange/) | Lab tests, vital signs, surveys, documents | [No cost, under the LOINC licence](https://hl7.org/fhir/R4/loinc.html) | Twice a year. 2.83 came out August 19, 2026 |
| SNOMED CT | SNOMED International. NLM issues the US Edition | Diagnoses, procedures, findings, reasons | [Free in the US through a UMLS licence](https://www.nlm.nih.gov/healthit/snomedct/snomed_licensing.html). Fees may apply in non-member countries | [US Edition in March and September](https://www.nlm.nih.gov/healthit/snomedct/us_edition.html) |
| ICD-10-CM | [CDC, NCHS](https://www.cdc.gov/nchs/icd/icd-10-cm/files.html) | Diagnoses on claims and visits | Public files | October 1, with an update on April 1 |
| ICD-10-PCS | [CMS](https://www.cms.gov/medicare/coding-billing/icd-10-codes) | Inpatient procedures | Public files | October 1, with an update on April 1 |
| CPT | American Medical Association | Outpatient procedures and visits | [Copyright AMA. Use needs a licence](https://www.ama-assn.org/practice-management/cpt/cpt-licensing-frequently-asked-questions-faqs) | Yearly |
| HCPCS Level II | [CMS](https://www.cms.gov/medicare/coding-billing/healthcare-common-procedure-system) | Supplies, drugs given in clinic, some services | Public files | [Quarterly](https://www.cms.gov/medicare/coding-billing/healthcare-common-procedure-system/quarterly-update) |
| RxNorm | [NLM](https://www.nlm.nih.gov/research/umls/rxnorm/docs/rxnormfiles.html) | Drugs, by ingredient, strength and form | UMLS licence for the full files. None for the Current Prescribable Content | Monthly, with weekly updates |
| NDC | [FDA](https://www.fda.gov/drugs/drug-approvals-and-databases/national-drug-code-directory) | Drug packages on pharmacy claims | Public files | Daily |
| CVX | [CDC](https://www2.cdc.gov/vaccines/iis/iisstandards/vaccines.asp?rpt=cvx) | Vaccines given | Public list | As vaccines change |
| UCUM | [Regenstrief](https://ucum.org/license) | Units | Free, under the UCUM licence | Occasional. [2.3 is dated December 8, 2026](https://ucum.org/ucum) |
| NUBC codes | [American Hospital Association](https://www.nubc.org/license) | Revenue codes, type of bill, discharge status | Licensed | Set by the NUBC |

HCPCS Level I **is** CPT. A CPT licence question therefore also applies to Level I codes in a HCPCS file.

## The exact FHIR URL

FHIR compares the system as text. One letter wrong means no match. These come from [HL7 Terminology 7.6.0](https://terminology.hl7.org/).

| System | URL |
|---|---|
| LOINC | `http://loinc.org` |
| SNOMED CT | `http://snomed.info/sct` |
| ICD-10-CM | `http://hl7.org/fhir/sid/icd-10-cm` |
| ICD-10-PCS | `http://www.cms.gov/Medicare/Coding/ICD10` |
| CPT | `http://www.ama-assn.org/go/cpt` |
| HCPCS Level II | `http://www.cms.gov/Medicare/Coding/HCPCSReleaseCodeSets` |
| RxNorm | `http://www.nlm.nih.gov/research/umls/rxnorm` |
| NDC | `http://hl7.org/fhir/sid/ndc` |
| CVX | `http://hl7.org/fhir/sid/cvx` |
| UCUM | `http://unitsofmeasure.org` |
| Revenue codes | `https://www.nubc.org/CodeSystem/RevenueCodes` |
| Discharge status | `https://www.nubc.org/CodeSystem/PatDischargeStatus` |

HCPCS is a trap. HL7 also lists the same URL with `https`, and the CARIN Blue Button guide for claims uses that form. Measures here that read such claims, like [hospice visits](/measures/hospice-visits-last-days-of-life), accept both.

## Value sets

A value set is a named list of codes, such as "HbA1c Laboratory Test". Most CMS measures name value sets held in the [Value Set Authority Center](https://www.nlm.nih.gov/vsac/support/usingvsac/vsacfhirapi.html) (VSAC), run by the National Library of Medicine. You need a free UMLS licence and an API key to download them.

Each set has a number called an OID. In FHIR and CQL it becomes a URL:

```cql
valueset "HbA1c Laboratory Test":
  'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113883.3.464.1003.198.12.1013'
```

Always cite the OID or the URL, never the name alone. VSAC's own guide says [names are not unique](https://www.nlm.nih.gov/vsac/support/usingvsac/vsacfhirapi.html).

Three words that people mix up:

- **Definition:** the rule or list that says what belongs in the set.
- **Expansion:** the actual codes on a given day, for given code system versions.
- **Version:** which definition you used. Without it, two people can run one measure on different codes.

For reporting, use the expansion published for your measurement year. CMS posted [the 2027 eCQM value sets in May 2026](https://mmshub.cms.gov/news/2026/2026-05/now-available-updated-ecqm-specifications-and-implementation-resources-2027).

## Ask a terminology server

These calls go to HL7's public test server, `tx.fhir.org`. It needs no account. Send codes only, never patient data, and use VSAC for reporting. We ran each call on 2026-12-31.

**Is this a real code?**

```bash
curl -s -H 'Accept: application/fhir+json' \
  'https://tx.fhir.org/r4/CodeSystem/$validate-code?url=http://loinc.org&code=4548-4'
```

The answer, shortened:

```json
{ "resourceType": "Parameters", "parameter": [
  { "name": "result", "valueBoolean": true },
  { "name": "version", "valueString": "2.83" },
  { "name": "display", "valueString": "Hemoglobin A1c/Hemoglobin.total in Blood" } ] }
```

Change the last digit to 4548-5 and `result` is false.

**Is this code in this value set?**

```bash
curl -s -H 'Accept: application/fhir+json' \
  'https://tx.fhir.org/r4/ValueSet/$validate-code?url=http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113883.3.464.1003.198.12.1013&system=http://loinc.org&code=2345-7'
```

This gives false. 2345-7 is a real LOINC code for glucose, but it is not in the HbA1c set.

**How many codes are in the set?**

```bash
curl -s -H 'Accept: application/fhir+json' \
  'https://tx.fhir.org/r4/ValueSet/$expand?url=http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113883.3.464.1003.198.12.1013&count=0'
```

`count=0` [asks for the size only](https://hl7.org/fhir/R4/valueset-operation-expand.html). The total was 5, against LOINC 2.83. Leave `count` out to get the codes.

## What goes wrong

### Only the first page was loaded

Servers send long lists in pages. In one upstream repository, [45 of 1,529 value set files](https://github.com/FHIR-IQ/openquality/blob/main/knowledge/corpus/2026-013-value-sets-published-with-one-page-of-codes.md) stop at about 1,000 codes. One file holds 1,000 of 3,412 injury codes. Compare the number of codes you hold with `expansion.total`, every time.

### The wrong edition of SNOMED CT

The US Edition adds codes to the International Edition. The code for an annual wellness visit, 444971000124105, exists only in the US Edition. The public server uses the International Edition unless told otherwise.

| Request for value set 2.16.840.1.113883.3.526.3.1240 | Codes returned | CMS122 test cases that match |
|---|---|---|
| Default | 6 | 55 of 56 |
| With the US Edition named | 8 | 56 of 56 |

No error appeared in the first run. To name the US Edition, add this to the `$expand` call:

```text
&system-version=http://snomed.info/sct%7Chttp://snomed.info/sct/731000124108
```

### A copied list went out of date

[One package here](/measures/glycemic-status-assessment-sql-on-fhir) lists three HbA1c codes in its SQL-on-FHIR view. The public test server returned five for the published set today. [The entry](https://github.com/FHIR-IQ/openquality/blob/main/knowledge/cms122/2026-002-value-set-versus-enumerated-loinc.md) warned that the two would drift. If you must copy a list, record its source and date, and compare it on every release.

### Codes changed inside the year

ICD-10 codes change on October 1, and often again on April 1. A calendar-year measure therefore spans two or three versions. A set made in spring does not hold a code that starts in October.

### The format is different

| System | In FHIR | Often found in files |
|---|---|---|
| ICD-10-CM | `E11.9` | `E119` |
| NDC | [10 digits in several layouts](https://www.fda.gov/drugs/electronic-drug-registration-and-listing-system-edrls/national-drug-code-format), often stored as 11 | 9 or 10 digits, after a spreadsheet removed leading zeros |
| Revenue code | `0116` | `116` |
| UCUM | `mm[Hg]`, `mg/dL` | `mmHg`, `MG/DL` |

The server rejected `E119`, `mmHg` and `MG/DL`. On March 7, 2033, the FDA [moves NDC to one 12-digit format](https://www.fda.gov/drugs/electronic-drug-registration-and-listing-system-edrls/national-drug-code-format), with a three-year transition for labels.

### A real code with the wrong meaning

This is the hardest to see. The code exists, the label beside it looks right, and they do not describe the same thing. Only reading both side by side finds it.

## How this repository checks codes

[TERMINOLOGY.md](https://github.com/FHIR-IQ/openquality/blob/main/TERMINOLOGY.md) has the rules. In short:

- Packages name value sets by OID or URL and do not carry the lists.
- LOINC and SNOMED CT names may be shown.
- CPT codes may be cited by number. A CPT description given as display text is an error, and the package fails Level 1. The check does not see a description used as a code's name in CQL, and [nine imported packages](/knowledge/corpus-2026-016) have one.

For packages written here, a tool looks up every code in the CQL and the test cases:

```bash
node --import tsx tools/check-codes.ts dialysis-hypercalcemia
```

One of its 28 lines:

```text
ok      http://loinc.org 17861-6  author: Calcium, mass per volume  server: Calcium [Mass/volume] in Serum or Plasma
```

`ok` means only that the code exists. A person or a reviewing agent must compare the two descriptions. The server does not hold the NUBC systems, so revenue and discharge codes need another check.

## Before you run a measure

1. List every code system and value set the measure names.
2. Download expansions for your measurement year, and record the versions.
3. Compare each set's code count with its stated total.
4. Check that no set is empty.
5. Match the system URLs in your data against the table above.
6. Count how many of your records hit each value set. A set with no hits is a mapping fault until you show that it is not.

See [EHR data quality](/learn/ehr-data-quality) for unmapped codes and [claims data quality](/learn/claims-data-quality) for code positions on claims.

An AI agent wrote this page. No human expert has reviewed it yet. The licence notes are a summary, not legal advice.

## Sources

All read on 2026-12-31.

- LOINC Version 2.83. Regenstrief Institute, August 19, 2026. <https://www.regenstrief.org/article/loinc-version-2-83-enhances-global-health-data-exchange/>
- Using LOINC with FHIR, R4. HL7. <https://hl7.org/fhir/R4/loinc.html>. The LOINC site refused automated reading, so its licence page was not read.
- SNOMED CT United States Edition, and SNOMED CT Licensing. National Library of Medicine. <https://www.nlm.nih.gov/healthit/snomedct/us_edition.html>, <https://www.nlm.nih.gov/healthit/snomedct/snomed_licensing.html>
- RxNorm Files. National Library of Medicine. <https://www.nlm.nih.gov/research/umls/rxnorm/docs/rxnormfiles.html>
- ICD-10-CM Files. CDC, National Center for Health Statistics. <https://www.cdc.gov/nchs/icd/icd-10-cm/files.html>
- ICD-10 Codes, HCPCS and HCPCS Quarterly Update pages. CMS. <https://www.cms.gov/medicare/coding-billing/icd-10-codes>, <https://www.cms.gov/medicare/coding-billing/healthcare-common-procedure-system>, <https://www.cms.gov/medicare/coding-billing/healthcare-common-procedure-system/quarterly-update>
- CPT Licensing FAQ. American Medical Association. <https://www.ama-assn.org/practice-management/cpt/cpt-licensing-frequently-asked-questions-faqs>
- National Drug Code Directory, and NDC Format. FDA. <https://www.fda.gov/drugs/drug-approvals-and-databases/national-drug-code-directory>, <https://www.fda.gov/drugs/electronic-drug-registration-and-listing-system-edrls/national-drug-code-format>
- CVX code list. CDC. <https://www2.cdc.gov/vaccines/iis/iisstandards/vaccines.asp?rpt=cvx>
- UCUM specification 2.3, December 8, 2026, and licence. Regenstrief Institute. <https://ucum.org/ucum>, <https://ucum.org/license>
- UB-04 licence page. National Uniform Billing Committee. <https://www.nubc.org/license>
- HL7 Terminology 7.6.0. HL7, December 30, 2026. <https://terminology.hl7.org/>
- VSAC FHIR API. National Library of Medicine. <https://www.nlm.nih.gov/vsac/support/usingvsac/vsacfhirapi.html>
- Updated eCQM specifications for 2027. CMS, May 14, 2026. <https://mmshub.cms.gov/news/2026/2026-05/now-available-updated-ecqm-specifications-and-implementation-resources-2027>
- ValueSet $expand, R4. HL7. <https://hl7.org/fhir/R4/valueset-operation-expand.html>
