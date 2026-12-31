import { mkdir, readFile, rename, writeFile } from 'node:fs/promises'
import { join } from 'node:path'

/**
 * The model definitions the translator needs to type-check a `using` line.
 * Fetched at a pinned commit and cached, not vendored: they are 5 MB that this
 * project does not maintain. The one small copy is a test fixture, so that the
 * tests need no network; its source and licence are beside it.
 */
export const MODELINFO = {
  repo: 'cqframework/clinical_quality_language',
  ref: '1035ab2414039bf60ac3529343d5f16ec4747dd0',
} as const

const QUICK = 'quick/src/main/resources/org/hl7/fhir'

/** `using` name and version, to its file in the pinned repository. */
const FILES: Record<string, string> = {
  'System|1.0.0': 'cql/src/commonMain/resources/org/hl7/elm/r1/system-modelinfo.xml',
  'FHIR|4.0.1': `${QUICK}/fhir-modelinfo-4.0.1.xml`,
  'QICore|6.0.0': `${QUICK}/qicore-modelinfo-6.0.0.xml`,
  'USCore|6.1.0': `${QUICK}/uscore-modelinfo-6.1.0.xml`,
}

const CACHE_DIR = join('.cache', 'modelinfo', MODELINFO.ref)

/** Every supported model definition, keyed `name|version`, downloaded once. */
export async function loadModelInfo(): Promise<Map<string, string>> {
  await mkdir(CACHE_DIR, { recursive: true })
  const loaded = await Promise.all(
    Object.entries(FILES).map(async ([key, path]) => {
      const cached = join(CACHE_DIR, `${key.replace('|', '-')}.xml`)
      const hit = await readFile(cached, 'utf8').catch(() => undefined)
      if (hit !== undefined) return [key, hit] as const
      const url = `https://raw.githubusercontent.com/${MODELINFO.repo}/${MODELINFO.ref}/${path}`
      const response = await fetch(url)
      if (!response.ok) throw new Error(`cannot download ${url}: HTTP ${response.status}`)
      const xml = await response.text()
      // Written beside and renamed, so an interrupted download is never read as a whole file.
      const partial = `${cached}.${process.pid}.partial`
      await writeFile(partial, xml)
      await rename(partial, cached)
      return [key, xml] as const
    }),
  )
  return new Map(loaded)
}
