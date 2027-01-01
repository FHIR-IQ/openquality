# Open prevention measures: design

Date: 2026-12-31
Status: Approved by the maintainer on 2026-12-31: approach C, colorectal screening first. AHRQ's
permission, the legal questions and the reviewing clinician are open. No check is shown to anyone
before a clinician has reviewed it.

Bracketed numbers point to Sources, all accessed 2026-12-31. This is not legal advice.

## Goals

1. Write our own prevention checks from published recommendations, without NCQA logic.
2. Answer for one person: is this due, when, and what is missing from the record?
3. Keep enough evidence to show where every rule came from.

## Non-goals

- HEDIS logic or plan rates.
- Diagnosis, treatment or ordering.
- Publishing value sets or CPT wording.
- Children, pregnancy and vaccines in the first set.

## What is known

### Is VSAC free for anyone to use? Only partly

| Question | Finding |
|---|---|
| Cost | No fee, but each person needs a UMLS licence. Makers and customers of a product containing UMLS data need one too [1] |
| Redistribution | Only inside an application built for another purpose. Publishing expansions alone is not allowed. Licensees tell NLM before distributing an application, and report yearly [2] |
| CPT, CDT | UMLS category 3 [3]: internal research and development, not routine patient data or public internet systems [2]. The AMA wants a licence for each product containing CPT codes [4] |
| ICD-10-CM | UMLS category 4 for US users [3]: US use and distribution only [2]. CMS also offers the files directly, with no terms on that page [5] |
| SNOMED CT | No fee in member countries such as the US. A public system may not charge for access or expose a substantial part, with narrow exceptions [6] |
| LOINC | Commercial use allowed with attribution, but not to build another standard (search extract) [7] |
| RxNorm | NLM's own names and codes are public domain. Other sources in the full files have their own terms [8] |

**NCQA value sets.** NCQA says HEDIS value sets may not be used with other measures without
permission [9]. We found no statement on its eCQM sets in VSAC. In our local VSAC copies, NCQA
is a publisher of 28 of the 29 value sets used by the CMS colorectal, breast, cervical and HIV
screening measures.

**Alternatives.** Our copies include CDC and CMS contractor sets, such as HIV tests and blood
glucose. None we saw was made for these recommendations. CDC's PHIN VADS site has closed [10].

**A lawyer must answer:** whether a paid service may use SNOMED CT or VSAC content at run time,
whether customers need their own UMLS licences, and whether NCQA's terms reach its VSAC sets.

### May we reuse the recommendations?

| Source | Reuse |
|---|---|
| USPSTF | Free to reproduce unchanged. Adaptations need a no-endorsement disclaimer. AHRQ must agree in writing to a fee, a sale, or work "incorporated into a profit-making venture" [11] |
| CDC, ACIP | Mostly public domain. Credit CDC, disclaim endorsement, keep the substance unchanged, say it is free from CDC [12]. Reproducing HHS publications for a fee needs authorization [13] |
| ACS | No commercial use, adaptation or electronic formats [14] |
| ADA | Permission needed to adapt or distribute, and for machine learning (search extract) [15] |
| ACC/AHA | Permission needed to modify or distribute (search extract) [16] |
| ACOG | Written permission. Bars use in retrieval systems (search extract) [17] |

US copyright does not cover ideas, procedures or methods [18]. So writing our own logic from the
facts should be lower risk than copying text. Whether that settles AHRQ's commercial clause is a
lawyer's question.

### Current adult USPSTF A and B recommendations

From the Task Force's list [19] and topics in progress [20]. "Computable" is our judgment of
whether ordinary FHIR records hold the inputs. \* means under revision.

| Topic and population | Interval | Grade, date | Computable |
|---|---|---|---|
| Colorectal cancer, 45 to 75 | By test | B at 45 to 49, A from 50, 2021-05 | Yes |
| Breast cancer, women 40 to 74 | 2 years | B, 2024-04 | Yes |
| Hepatitis C, 18 to 79 | Once for most | B, 2020-03 | Yes |
| High blood pressure, 18 and over | 1 year, or 3 to 5 | A, 2021-04 | Yes |
| Prediabetes and diabetes, 35 to 70 with BMI 25 or more | 3 years may be reasonable | B, 2021-08 | Yes |
| Osteoporosis, women 65 and over, and younger postmenopausal women at risk | Not set | B, 2025-01 | Yes from 65, partly before |
| HIV, 15 to 65 \* | Not set | A, 2019-06 | Yes |
| Cervical cancer, women 21 to 65 \* | 3 or 5 years | A, 2018-08 | Yes |
| Aortic aneurysm, men 65 to 75 who ever smoked | Once | B, 2019-12 | Partly |
| Lung cancer, 50 to 80, 20 pack-years, smoking or quit within 15 years | 1 year | B, 2021-03 | Partly |
| Statin, 40 to 75, a risk factor and 10-year risk of 10% or more | Not applicable | B, 2022-08 | Partly |
| Depression, adults (B, 2023-06). Anxiety, 64 and under (B, 2023-06). Drug use, 18 and over (B, 2020-06). Alcohol, 18 and over \* (B, 2018-11). Tobacco, adults \* (A, 2021-01) | Not set | As shown | Partly |
| Obesity programs, BMI 30 or more | Not applicable | B, 2018-09 | Partly |
| Chlamydia and gonorrhea, sexually active women 24 and under, or older at risk | Not set | B, 2021-09 | Poorly |
| People at risk: syphilis (A, 2022-09), hepatitis B (B, 2020-12), latent TB (B, 2023-05), HIV prevention medicine (A, 2023-08) | Not set | As shown | Poorly |
| Women at risk: BRCA assessment \* (B, 2019-08), breast cancer medicine from 35 \* (B, 2019-09) | Not applicable | As shown | Poorly |
| Partner violence, women of reproductive age | Not set | B, 2025-06 | Poorly |
| Counseling: heart risk diet and activity \* (B, 2020-11), STI \* (B, 2020-08), falls exercise from 65 (B, 2024-06), skin cancer to 24 (B, 2018-03) | Not applicable | As shown | Poorly |

Pregnancy items (aspirin, bacteriuria, diabetes, weight, blood pressure, hepatitis B, HIV,
syphilis, Rh(D), tobacco, breastfeeding, depression, folic acid) come later, as they need
pregnancy dates. Their grades are in [19].

**Vaccines wait.** The CDC adult page we could read is dated July 2025 [21]. The August 2026
CDC rule data reversed some changes because of a court stay [22]. Later, start from CDC's
published logic.

## Approaches

| | Trade-off |
|---|---|
| A. Adapt the CMS eCQMs | Fastest. Keeps NCQA's commercial limit and a yearly reporting design |
| B. Write new logic, reuse VSAC value sets | Less coding work. Most screening sets we hold are NCQA's |
| **C. Write new logic and our own short code lists (recommended)** | More work and clinical review. Clearest origin |

C declares LOINC, SNOMED CT, ICD-10-CM and RxNorm codes in the CQL, which
[TERMINOLOGY.md](../../../TERMINOLOGY.md) permits. Long lists go into VSAC under our own steward
name, referenced by OID. We use no CPT or CDT, so a procedure recorded only in CPT is missed.
Results must say "not found in your records".

### Writing independently

**Start from:** the USPSTF statement and evidence report, code system browsers, and the FHIR and
CQL specifications.

**Do not open while writing:** HEDIS, any eCQM on the topic, `measures/`, NCQA value sets, or our
draft `guidelines.yaml`, which describes eCQM logic. Do not use the shared hospice, palliative
care, or advanced illness and frailty libraries.

**Exclusions** come only from the recommendation. Where it is silent, we add nothing and say so.

**Keep a record in each package:**

- Source URL, grade, dates, and the hash of a privately saved copy.
- A table linking each CQL definition to a source section or a named clinical decision.
- The author, AI model, instructions, and files the session could open.
- How each code was found, who reviewed it, and a statement of what was not consulted.

**Limits.** This project's people and AI models have seen NCQA logic, so this is not a clean room.
Write in a new session without those files. Then someone else compares the result with the eCQM
and logs similarities. Shared ages and intervals are expected.

### What a personal check adds

| Need | Rule |
|---|---|
| Due date | Last qualifying service plus that test's interval, not a calendar year |
| No interval in the source | Show the last date. Do not invent a due date |
| Age start and stop | Use age today. Say when a check will start or has ended |
| Risk factors | Use those recorded. List those we could not find |
| Shared decisions | Grade C, or a source that asks for a discussion, gives "discuss", never "due" |
| Abnormal result | Leave screening and say "ask your clinician about follow-up" |
| Missing data | Say which fact is missing |

Results: `due`, `not_due_until`, `done_once`, `discuss`, `follow_up`, `not_applicable`,
`not_enough_information`, `could_not_check`. "Nothing is due" is never an answer.

Each package's CQL returns a result, reason, last date, next date and missing facts. A small
FHIR Measure counts results so the existing test runner works. The
[care gap demo](2026-12-31-care-gap-demo-design.md) deliberately shows no dates, so using them
there changes that design.

## First set

Ranked by our judgment of value, computability and licence clarity. All eight have the same
USPSTF terms. Populations and grades are above.

| # | Check and source | Interval | Exclusions the source states | Data needed | Open clinical questions |
|---|---|---|---|---|---|
| 1 | Colorectal cancer [23] | FIT or high-sensitivity stool blood 1 year. Stool DNA 1 to 3. CT colonography or sigmoidoscopy 5. Sigmoidoscopy with yearly FIT 10. Colonoscopy 10 | Symptoms, prior colorectal cancer, adenomas, inflammatory bowel disease, high-risk genetic syndromes | Procedures, labs, conditions, family history | Which stool DNA interval? How to treat an incomplete colonoscopy? "Discuss" at 76 to 85 (grade C) |
| 2 | High blood pressure [24] | 1 year from 40 or at raised risk. 3 to 5 years at 18 to 39 with a normal reading | Known hypertension | Blood pressure, conditions, BMI | 3 or 5 years? Which readings count? Should race count as risk, as in the source? |
| 3 | Hepatitis C [25] | Once. Periodic if risk continues | Symptoms, known liver disease | Antibody and RNA labs, conditions | How to treat known past infection? An old test may be missing |
| 4 | Breast cancer [26] | 2 years | Prior breast cancer, high-risk biopsy, BRCA variants, high-dose chest radiation when young | Mammograms, conditions, genetics, sex at birth | Mastectomy, which we did not find listed? Diagnostic mammograms? |
| 5 | Prediabetes and diabetes [27] | 3 years after a normal result, as an option | Pregnancy, symptoms. Known diabetes is implied | BMI, glucose, HbA1c, glucose tolerance | BMI 23 for Asian American people? Earlier start by risk? |
| 6 | Osteoporosis, women 65 and over [28] | None set | Known osteoporosis, fragility fracture, secondary osteoporosis, bone-loss medicines | DXA, conditions, medicines | Does one normal scan complete it? How much steroid use excludes? |
| 7 | HIV [29] | None set. Repeat if at risk | None listed. Known HIV is implied | HIV labs, conditions | Ask about risk, never infer it? Private wording? |
| 8 | Aortic aneurysm [30] | Once | Symptoms. Do not offer when surgery is not possible or life expectancy is short | Smoking history, ultrasound, sex at birth | Does a CT or MRI count? How to ask about 100 lifetime cigarettes? |

**Later:** cervical cancer, after its December 2024 draft is final [31]. Lung cancer, which needs
pack-years, quit dates and a shared decision [32]. Statins, which need a risk calculator.

Build colorectal first: it covers several intervals, both grades and "discuss".

## Review by a clinician

No clinician has reviewed this document. Before anyone sees a check, a clinician who did not
write it:

1. Confirms the population, interval and exclusions against the source.
2. Decides each open question, with a reason and date.
3. Reviews the code lists and about ten test people, with missing data and abnormal results.
4. Approves the wording.

Until then, checks stay marked draft. A new final recommendation sends a check back to review.

## Decisions for the maintainer

1. Approve approach C and the order of the first set.
2. Ask AHRQ for written permission before any paid use.
3. Ask a lawyer the questions above.
4. Name the reviewing clinician.
5. Approve a VSAC author account, which means accepting NLM's terms.
6. Include HIV now, or wait for the revision. We suggest building it last.
7. Decide whether CareAgents may show dates.
8. Update TERMINOLOGY.md, which omits the ICD-10-CM and SNOMED CT limits above.

## Not verified

- ADA, ACC/AHA, ACOG and LOINC terms at source: their pages refused us.
- Live VSAC content, which needs a login.
- CVX terms, and AHRQ's CDS Connect, which refused us.
- Recommendation pages were read through automated summaries. Recheck each when writing.

## Sources

1. https://www.nlm.nih.gov/research/umls/faq_main.html
2. https://www.nlm.nih.gov/research/umls/knowledge_sources/metathesaurus/release/license_agreement.html
3. https://www.nlm.nih.gov/research/umls/knowledge_sources/metathesaurus/release/license_agreement_appendix.html
4. https://www.ama-assn.org/practice-management/cpt/ama-cpt-licensing-overview
5. https://www.cms.gov/medicare/coding-billing/icd-10-codes
6. https://www.nlm.nih.gov/research/umls/knowledge_sources/metathesaurus/release/license_agreement_snomed.html
7. https://loinc.org/license/ (refused), https://loinc.org/?p=7451 (extract)
8. https://www.nlm.nih.gov/research/umls/rxnorm/docs/termsofservice.html
9. https://ncqa.org/hedis/using-hedis-measures
10. https://cdc.gov/phin/php/phinvads/
11. https://uspstf.ahrq.gov/uspstf/recommendation-topics/copyright-notice
12. https://www.cdc.gov/other/agencymaterials.html
13. https://www.law.cornell.edu/uscode/text/42/1320b-10
14. https://www.cancer.org/about-us/policies/content-usage.html
15. https://diabetesjournals.org/care/article/49/Supplement_1/S1/163916/Introduction-and-Methodology-Standards-of-Care-in (extract)
16. https://www.ahajournals.org/doi/pdf/10.1161/cir.0000000000000509?download=true (extract)
17. https://www.acog.org/en/Legal/Terms%20of%20Use (refused, extract)
18. https://www.law.cornell.edu/uscode/text/17/102
19. https://uspstf.ahrq.gov/uspstf/recommendation-topics/uspstf-and-b-recommendations
20. https://uspstf.ahrq.gov/uspstf/recommendation-topics/recommendations-in-progress
21. https://www.cdc.gov/vaccines/hcp/imz-schedules/adult-age.html
22. https://www.immregistries.org/clinical-decision-support
23. https://uspstf.ahrq.gov/uspstf/recommendation/colorectal-cancer-screening
24. https://uspstf.ahrq.gov/uspstf/recommendation/hypertension-in-adults-screening
25. https://uspstf.ahrq.gov/uspstf/recommendation/hepatitis-c-screening
26. https://uspstf.ahrq.gov/uspstf/recommendation/breast-cancer-screening
27. https://uspstf.ahrq.gov/uspstf/recommendation/screening-for-prediabetes-and-type-2-diabetes
28. https://uspstf.ahrq.gov/uspstf/recommendation/osteoporosis-screening
29. https://uspstf.ahrq.gov/uspstf/recommendation/human-immunodeficiency-virus-hiv-infection-screening
30. https://uspstf.ahrq.gov/uspstf/recommendation/abdominal-aortic-aneurysm-screening
31. https://uspstf.ahrq.gov/uspstf/draft-recommendation/cervical-cancer-screening-adults-adolescents
32. https://uspstf.ahrq.gov/uspstf/recommendation/lung-cancer-screening
