/** One generated collection: where it comes from, where it goes, and what its pages say. */
export interface Collection {
  /** Directory the packages are written to. */
  dir: string
  /** Where the import report is written. */
  report: string
  /** First part of every package id. Two collections share library names, so each has its own. */
  namespace: string
  repo: string
  url: string
  /** Pinned, never floating. */
  ref: string
  /** The Measure resources to import, by name. Every one when absent. */
  measures?: string[]
  /** Said at the top of each measure and library page. */
  notice?: string[]
  /** What upstream says about the state of its content, for the Provenance section. */
  status: string[]
}

const upstream = (repo: string) => ({ repo, url: `https://github.com/${repo}` })

export const CMS_2026: Collection = {
  dir: 'measures/cms-fhir-2026',
  report: 'measures/import-report.md',
  namespace: 'cms',
  ...upstream('cqframework/ecqm-content-qicore-2025'),
  ref: 'd4e0edd01b7da2a3b43d5360156b43761438190a',
  status: [
    'Upstream describes this content as draft, translated from the QDM eCQMs as they',
    'existed in MADiE. The package version is the upstream version and reflects that.',
  ],
}

export const CMS_2027_DRAFT: Collection = {
  dir: 'measures/cms-fhir-2027-draft',
  report: 'measures/import-report-2027-draft.md',
  namespace: 'cms-2027-draft',
  ...upstream('cqframework/dqm-content-cms-2027'),
  ref: '1467b811717bc6e9ec38e10d6d4b8d7eb9093998',
  measures: [
    'CMS0002FHIRPCSDepScreenAndFollowUp',
    'CMS0122FHIRDiabetesAssessGT9Pct',
    'CMS0125FHIRBreastCancerScreen',
    'CMS0130FHIRColorectalCancerScrn',
    'CMS0165FHIRControllingHighBP',
  ],
  notice: [
    '**Draft for the 2027 annual update. For testing only.** Upstream says that all of this content is',
    'under development and is included for the purposes of testing only.',
  ],
  status: ['The package version is the upstream version.'],
}

export const COLLECTIONS = [CMS_2026, CMS_2027_DRAFT]
