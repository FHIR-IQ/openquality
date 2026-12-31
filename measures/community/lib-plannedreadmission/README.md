# PlannedReadmission

> Draft written by AI agents from the public specification named below, and reviewed by AI agents.
> No clinician and no measure steward has reviewed it. Do not use it for reporting or for care.

## Intent

Shared CQL for the CMS measures of unplanned readmission within 30 days. It finds the first admission after a stay,
decides whether that admission was planned, and removes stays that cannot start a new 30-day period.

The planned readmission rules are the CMS Planned Readmission Algorithm, version 4.0, with the 2026 code lists.

## What it decides

An admission is planned when any of these is true:

1. It has a procedure that is always planned, such as a kidney transplant.
2. Its principal diagnosis is always planned, such as maintenance chemotherapy.
3. It has a potentially planned procedure, and its principal diagnosis is not acute.

`edition` selects the lists: `standard`, `bypass-surgery` or `hip-or-knee-replacement`. In the 2026 files the AMI,
COPD, heart failure and pneumonia readmission measures share one set of lists. The bypass surgery measure has fewer
potentially planned procedures. The hip and knee replacement measure has fewer of those and more acute diagnoses.

Procedures are read from every claim of the admission, and the principal diagnosis from the claim that ends it.

Only the first admission within 30 days counts. If it was planned, a later unplanned one does not count. Days run from
the discharge to the first day of care at the next hospital. Of two admissions with the same first day, the one that
ended first counts.

When a hospital bills a second stay for the same condition from the day the first one ended, the two are one admission.
`Continues In A Second Claim` finds the first of the two, so that the last one stands for the admission.
`First Admission Date` gives the day it began. Use that date for age and for enrollment before admission, and use
`Without Stays Within 30 Days Of An Index Admission` for the 30 days since an earlier index stay.
`Without Stays Within 30 Days Of An Index Stay` does not know the condition and takes each stay as an admission of its
own.

That applies to the index admission only. When a readmission is billed as two such stays, each is read alone, and the
first decides whether it was planned. A planned procedure that is only on the second does not count. The 2026 R pack does
the same: it joins such stays for the index admission, and applies the algorithm to each later claim.

## The code lists

CMS publishes the lists as AHRQ clinical categories plus single ICD-10 codes, with a separate map from categories to
codes. Together they select 121 always planned procedures, 40 always planned diagnoses, 47,818 potentially planned
procedures and 20,091 acute diagnoses. No value set is published for them.

This library stores the shortest beginnings of codes that select the same codes. They were computed from the CMS
files, and then every code in the CMS map was run through this CQL: for each list and each edition, the codes it
selects are the codes CMS lists.

## Known Limitations

- The lists are for the 2026 measures. A code created after them is matched by its beginning, so check new codes
  against the next CMS files.
- Measures for skilled nursing facilities, dialysis and hospital-wide readmission use other lists. Do not use this
  library for them without comparing the lists.

## Provenance

Original CQL. Rules and code lists come from CMS files retrieved 2026-12-31. No code was copied from the R pack.

- [2026 condition-specific readmission report](https://qualitynet.cms.gov/files/6a03778f0bc8b455c239e213?filename=2026_CSR_AUS_Report.pdf_v2.0)
- [2026 heart failure readmission code specifications](https://qualitynet.cms.gov/files/6a0378440bc8b455c239e33d?filename=2026_HF_Readmission_v0.1.xlsx), tables PR.1 to PR.4, and the same tables in the files for the other measures
- [2026 map from AHRQ categories to ICD-10 codes](https://qualitynet.cms.gov/files/6a0dd165b58870567d26e47e?filename=2026_CCStoICD10_Mappings.xlsx), as modified by the measure developer, the Yale New Haven Health Services Corporation Center for Outcomes Research and Evaluation
- [2026 readmission R pack](https://qualitynet.cms.gov/files/6aa1756b8f3395fafef8bd80?filename=2026-Readmission-RPack.zip)
