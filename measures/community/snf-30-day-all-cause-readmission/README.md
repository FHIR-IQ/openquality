# Skilled Nursing Facility 30-Day All-Cause Readmission Measure

> Draft written by AI agents from the public specification named below, and reviewed by AI agents.
> No clinician and no measure steward has reviewed it. Do not use it for reporting or for care.

## Intent

The share of skilled nursing stays, for people with Original Medicare who came from a hospital, with an unplanned return to an acute care hospital within 30 days of leaving the first hospital.

CMS programs that list this measure: Skilled Nursing Facility Value-Based Purchasing Program. CMS Measures Inventory Tool (CMIT) measure ID 00679. Steward: Centers for Medicare & Medicaid Services.
The steward did not write, review or endorse this package.

### Why it is measured

Many people sent from a hospital to skilled nursing are back in a hospital within a month. CMS found that about one in five such stays had an unplanned readmission. The measure encourages facilities to prevent the returns that good care and good handoffs can avoid.

### What this package computes

The unadjusted patient-level part of the measure: which skilled nursing stays are index stays, which are excluded, and which had an unplanned hospital readmission. The rate it gives is an observed, unadjusted rate. CMS publishes a risk-standardized rate, which comes from a statistical model fitted to every facility in the country, and this package does not compute it. Never present the result as the CMS measure rate.

## How the specification was read

- The unit counted is the skilled nursing stay. Facilities bill by the month, so claims from one facility with the same admission date are one stay. The last claim stands for it and gives the discharge status.
- A skilled nursing stay is recognized by the CMS certification number: last four digits 5000 to 6499, or U, W or Z in the third place for swing beds. Z is a critical access hospital, and those stays are excluded.
- The initial population is every skilled nursing stay that begins in the period, as in the cohort figure of the 2024 report. A stay with no hospital discharge on the day it begins or the day before is an exclusion.
- The hospital stay before is the last stay in a short-term, critical access or psychiatric hospital that ended on or before the day skilled nursing began. Exempt cancer hospitals have short-term hospital numbers. Psychiatric units of hospitals count as psychiatric hospitals.
- The 30 days start at the hospital discharge and not at the start of skilled nursing. Days are counted to the admission date.
- Only admissions to short-term and critical access hospitals count as readmissions. Admissions to psychiatric hospitals and units do not, although the measure is called all-cause: the 2015 report classes them as planned, and the 2023 report defines the outcome as readmission to a short-term acute care hospital.
- The first two characters of a certification number are the state code. Newer state codes begin with a letter, such as A0, and hospitals with them count like any other. Section 2779A1 of the CMS State Operations Manual lists these codes.
- Any unplanned admission in the 30 days counts, also after a planned one. The CMS hospital measures look only at the first admission. The reports for this measure say that one readmission is counted and do not say that a planned one ends the window.
- Another skilled nursing, rehabilitation or long-term care hospital stay in the 30 days excludes the stay, unless a hospital stay lies between the two. The hospital stay must begin on or after the day the first stay began and end by the day the next one begins. The reports do not state that condition. Without it, nearly every resident who is readmitted and then returns to skilled nursing would be dropped. The reports show that this is not what CMS does: the 2024 report removes only 2.5% of stays for this reason while about 20% have a readmission.
- Original Medicare is read as Part A and no Medicare Advantage plan, for the calendar month of the hospital discharge, the 12 months before it and the month after. The 2015 and 2019 reports name Part A and count 11 months before. The 2023 report says 12, and it is followed. After a death, enrollment is needed only until the date of death, which the reports do not discuss.
- Medical treatment of cancer means a principal diagnosis in the cancer categories (11 to 45) and no surgical procedure in the stay. The report does not list the codes. The categories and the surgical procedures are those in the CMS workbook for the skilled nursing within-stay readmission measure, tables 2 and 3.
- Rehabilitation care is clinical category 254 and pregnancy is categories 176 to 196, read from the principal diagnosis of the hospital stay before.
- Planned admissions follow the CMS Planned Readmission Algorithm version 4.0 with the additions for post-acute care. The shared library PlannedReadmission has the hospital lists. They differ from the lists for skilled nursing, so this package adds and removes the codes that make the result equal to the published tables. The additions include procedures such as feeding tube placement, and pregnancy and delivery care, which is always planned.
- The tables name 35 procedures that count only with an encounter diagnosis for wound closure or stoma care. All 35 are also listed without that condition through a clinical category, so the condition changes nothing and is not written.
- A stay billed in several claims is read as a whole for procedures, because a later claim need not repeat them. The principal diagnosis comes from the last claim.

## Data needed

- ExplanationOfBenefit for skilled nursing and inpatient hospital claims, in the CARIN Blue Button shape: type, subType, billablePeriod, diagnosis with principal type, procedure, and supportingInfo for the admission period and discharge status
- The CMS certification number of each facility, on ExplanationOfBenefit.provider.identifier or on the Organization it points to, with system http://terminology.hl7.org/NamingSystem/CCN
- Coverage for each part of Medicare, with the part (Part A, Part B or Part C) in class.value and the dates in period
- Patient.deceasedDateTime

## Terminology

The logic names codes directly and uses no value set.

## Run it

`pnpm oq test` on this directory translates `cql/SkilledNursingReadmission30Day.cql` and runs the 75 synthetic
cases in `tests/`. See [Running measures](../../../docs/running-measures.md).

## Known Limitations

- The result is unadjusted. It must not be used to compare facilities, because residents differ between them.
- A skilled nursing claim is recognized only by the CMS certification number. Claims without the number are not counted.
- Discharge status codes belong to the National Uniform Billing Committee. The terminology server does not hold them. The one used here is 07, for leaving against medical advice, which was not checked against the publisher's list, because the list is licensed.
- CMS also removes stays with missing or contradictory data, 22% of stays in the 2024 report. The report does not say how, so this package removes only stays that begin before the hospital stay ends.
- The report points to a data dictionary with the code lists for this measure. It is not on the CMS measures page. This package uses the lists that CMS published for the skilled nursing within-stay readmission measure, which are built on the same algorithm. Individual codes can differ.
- CMS has published two lists of surgical procedures for skilled nursing measures, and the SNFRM reports do not say which one applies. This package uses the newer one. The 2023 list for the discharge to community measure also has procedures on the lymphatic system (clinical category 67) and more heart procedures. A cancer patient whose only operation was, for example, removal of lymph nodes is excluded here and would stay in under the 2023 list.
- The planned admission lists come from the CMS workbook for data of fiscal years 2024 and 2025. Its clinical categories were expanded with the CMS 2026 category maps. Later years need the later lists.
- Twelve femur procedures (codes that begin with XNSA to XNSF) are on the hospital list of planned procedures and not on the skilled nursing list. They are in the CMS 2026 category map, but the terminology server does not know them yet, so no test case uses one.
- The terminology server also does not hold the CARIN Blue Button code systems for claims, or the billing codes for revenue and type of bill that the test cases carry. Those codes are unchecked. The measure logic does not read the billing codes.

## Provenance

Original CQL and synthetic test cases. The measure definition comes from:

- [2024 Measure Updates and Specifications Report: Skilled Nursing Facility 30-Day All-Cause Readmission Measure, Version 2.0](https://www.cms.gov/files/document/snfrm-pdf.pdf), August 2024, retrieved 2026-12-31. The current report. It refers to the 2023 report for the full rules.
- [2023 Measure Updates and Specifications Report: Skilled Nursing Facility 30-Day All-Cause Readmission Measure, Version 2.0](https://www.cms.gov/files/document/2023-snfrm-measure-updates-report.pdf), 2023, retrieved 2026-12-31. Cohort, exclusions, outcome and how planned readmissions are found.
- [SNFRM Technical Report Supplement](https://www.cms.gov/Medicare/Quality-Initiatives-Patient-Assessment-Instruments/Value-Based-Programs/SNF-VBP/Downloads/SNFRM-TechReportSupp-2019-.pdf), 2019, retrieved 2026-12-31. Read for details the later reports leave out.
- [Skilled Nursing Facility Readmission Measure Technical Report](https://www.cms.gov/medicare/quality-initiatives-patient-assessment-instruments/nursinghomequalityinits/downloads/snfrm-technical-report-3252015.pdf), March 2015, retrieved 2026-12-31. The list of cancer categories, and the exclusion counts.
- [Supplementary Code Lists: SNF Within-Stay Potentially Preventable Readmission Measure](https://www.cms.gov/files/document/supplementary-code-lists-snf-within-stay-potentially-preventable-readmission-measure.xlsx), Data of fiscal years 2024 and 2025, retrieved 2026-12-31. Tables PR.1 to PR.5 (planned admissions), 2 (surgery) and 3 (cancer and pregnancy).
- [2026 CCS to ICD-10 Mappings](https://qualitynet.cms.gov/files/6a0dd165b58870567d26e47e?filename=2026_CCStoICD10_Mappings.xlsx), 2026, retrieved 2026-12-31. Used to expand the clinical categories in the code lists into ICD-10 codes.
- [State Operations Manual, chapter 2, section 2779](https://www.cms.gov/Regulations-and-Guidance/Guidance/Manuals/downloads/som107c02.pdf), Sections revised 2020 and 2024, retrieved 2026-12-31. Certification number ranges for kinds of facility, and the state codes.
