/**
 * Whether a higher or a lower rate is better, for scorecards.
 *
 * These Measure resources code the opposite of what CMS publishes, so a
 * scorecard that trusts them reports good care as bad. The packages keep what
 * upstream wrote. See knowledge/corpus/2026-011-improvement-direction-coded-backwards.md,
 * which gives the CMS page read for each one.
 */

export type Direction = 'increase' | 'decrease'

export const PUBLISHED_DIRECTION: Record<string, Direction> = {
  'cms/children-who-have-dental-decay-or-cavities': 'decrease',
  'cms/diabetes-glycemic-status-assessment-greater-than-9': 'decrease',
  'cms-dqm/use-of-high-risk-medications-in-older-adults': 'decrease',
  'cms/excessive-radiation-dose-or-inadequate-image-quality-for-diagnostic-computed-tomography-in-adults-clinician': 'decrease',
  'cms/excessive-radiation-dose-or-inadequate-image-quality-for-diagnostic-computed-tomography-in-adults-facility-iqr': 'decrease',
  'cms/excessive-radiation-dose-or-inadequate-image-quality-for-diagnostic-computed-tomography-in-adults-facility-oqr': 'decrease',
  'cms/preventive-care-and-screening-screening-for-depression-and-follow-up-plan': 'increase',
  'cms/preventive-care-and-screening-screening-for-high-blood-pressure-and-follow-up-documented': 'increase',
  'cms/closing-the-referral-loop-receipt-of-specialist-report': 'increase',
  'cms/documentation-of-current-medications-in-the-medical-record': 'increase',
  'cms/preventive-care-and-screening-body-mass-index-bmi-screening-and-follow-up-plan': 'increase',
  'cms/cataracts-20-40-or-better-visual-acuity-within-90-days-following-cataract-surgery': 'increase',
  'cms/primary-open-angle-glaucoma-poag-optic-nerve-evaluation': 'increase',
  'cms/dementia-cognitive-assessment': 'increase',
  'cms/hiv-screening': 'increase',
}

type Json = Record<string, any>

/** `corrected` when CMS's published direction replaced the coded one. No direction when none is coded, or groups differ. */
export function directionOf(id: string, measure: Json): { direction?: Direction; corrected: boolean } {
  const concepts = [
    measure.improvementNotation,
    ...(measure.group ?? []).flatMap((g: Json) => (g.extension ?? []).map((e: Json) => e.valueCodeableConcept)),
  ]
  const coded = new Set<string>(concepts.flatMap((c) => (c?.coding ?? []).map((x: Json) => x.code)).filter((c) => c === 'increase' || c === 'decrease'))
  const own = coded.size === 1 ? ([...coded][0] as Direction) : undefined
  const published = Object.hasOwn(PUBLISHED_DIRECTION, id) ? PUBLISHED_DIRECTION[id] : undefined
  if (published && published !== own) return { direction: published, corrected: true }
  return own ? { direction: own, corrected: false } : { corrected: false }
}
