import type { Manifest } from './manifest.js'
import type { Finding } from './report.js'
import { NOASSERTION, carriesCopyright } from './rights.js'

/**
 * SPDX identifiers Open Quality accepts. Deliberately short. Non-commercial
 * and no-derivatives variants are excluded because they block the reuse the
 * registry exists to enable.
 */
export const ALLOWED_LICENSES = [
  'Apache-2.0',
  'MIT',
  'BSD-2-Clause',
  'BSD-3-Clause',
  'CC0-1.0',
  'CC-BY-4.0',
  'CC-BY-SA-4.0',
  'GPL-3.0-only',
  'GPL-3.0-or-later',
  'LGPL-3.0-only',
  'MPL-2.0',
] as const

/**
 * NOASSERTION is accepted in one case only: redistributed content whose own
 * files carry a copyright notice, which the manifest reproduces. There the
 * allowlist has nothing true to say, because the package can neither grant a
 * licence over the content nor settle which terms govern it. Everywhere else it
 * would be a way to publish without choosing a licence.
 */
export function checkLicense(license: string, manifest?: Manifest): Finding[] {
  if ((ALLOWED_LICENSES as readonly string[]).includes(license)) return []
  if (license === NOASSERTION && manifest?.provenance && carriesCopyright(manifest)) return []
  return [{
    check: 'manifest.license',
    severity: 'error',
    message:
      `license "${license}" is not on the Open Quality allowlist. ` +
      `Allowed: ${ALLOWED_LICENSES.join(', ')}`,
    path: 'openquality.yaml',
  }]
}
