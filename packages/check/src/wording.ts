import type { Status } from './result.js'

/**
 * What a person is told, per measure and result. Nothing is filled in from the
 * record. No clinician has reviewed these sentences.
 */
const WORDING: Record<string, { worth_checking: string; met: string }> = {
  'cms/hiv-screening': {
    worth_checking: 'We did not find an HIV test result in your records. It may be recorded somewhere else. Worth asking your clinician.',
    met: 'Your records show an HIV test result.',
  },
  'cms/preventive-care-and-screening-screening-for-high-blood-pressure-and-follow-up-documented': {
    worth_checking:
      'For at least one visit, your records do not show a normal blood pressure, or a high one with a follow-up plan. It may be recorded somewhere else. Worth asking your clinician.',
    met: 'Your records show a blood pressure check at the visits this measure looks at, with follow-up where the measure asks for it.',
  },
  'cms/preventive-care-and-screening-screening-for-depression-and-follow-up-plan': {
    worth_checking:
      'Your records do not show a negative depression screening, or a positive one with a follow-up plan. It may be recorded somewhere else. Worth asking your clinician.',
    met: 'Your records show a depression screening, with follow-up if the measure asks for it.',
  },
}

const EVERY_MEASURE = {
  not_applicable: 'This check did not apply, based on the records we have.',
  could_not_check: 'We could not check this.',
}

/** The measures the service offers. */
export const MEASURES = Object.keys(WORDING)

export const hasWording = (measure: string): boolean => Object.hasOwn(WORDING, measure)

/** Throws when the measure has no wording, whatever the status, so that it cannot be half supported. */
export function messageFor(measure: string, status: Status): string {
  if (!hasWording(measure)) throw new Error(`${measure} has no wording`)
  return { ...EVERY_MEASURE, ...WORDING[measure] }[status]
}
