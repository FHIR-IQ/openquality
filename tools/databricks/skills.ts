/**
 * Puts the agent skills into Databricks and shares them. Skills have no SQL, so
 * this uses the skills API. The schema must sit on our own S3 storage, because
 * Databricks' default storage refuses skill files. It was made once by hand.
 */
import type { SharedObject } from './load.js'

export const SKILLS_SCHEMA = 'openquality.agent_skills'
export const SKILLS_SHARE = 'openquality-agent-skills'
const API = '/api/2.1/unity-catalog/skills'

export interface SkillWorkspace {
  /** Runs the `databricks` command line tool and returns what it prints. */
  databricks(...args: string[]): string
  /** What the share holds now. The share must exist. */
  shared(): SharedObject[]
}

export interface Skill {
  name: string
  file: string
  text: string
}

export function publishSkills(skills: Skill[], { databricks, shared }: SkillWorkspace): void {
  const expected = new Set(skills.map(({ name }) => `${SKILLS_SCHEMA}.${name}`))
  const problems = () => shared().filter((o) => o.data_object_type !== 'SKILL' || !expected.has(o.name)).map((o) => `${o.name} should not be in the share`)
  const before = problems()
  if (before.length > 0) throw new Error(before.join('\n'))

  const listed = JSON.parse(databricks('api', 'get', `${API}?parent=schemas/${SKILLS_SCHEMA}`)) as { skills?: { name: string }[] }
  const existing = new Set((listed.skills ?? []).map(({ name }) => name))
  for (const { name, file, text } of skills) {
    const folder = `dbfs:/Skills/${SKILLS_SCHEMA.replace('.', '/')}/${name}`
    if (!existing.has(`skills/${SKILLS_SCHEMA}.${name}`)) {
      databricks('api', 'post', `${API}?parent=schemas/${SKILLS_SCHEMA}&skill_id=${name}`, '--json', '{}')
    }
    // Also on a second run, in case the first stopped between the two steps.
    databricks('fs', 'mkdir', folder)
    databricks('fs', 'cp', file, `${folder}/SKILL.md`, '--overwrite')
    if (databricks('fs', 'cat', `${folder}/SKILL.md`) !== text) throw new Error(`${name}: the file did not arrive whole`)
    databricks('api', 'post', `${API}/${SKILLS_SCHEMA}.${name}/finalize`, '--json', '{}')
  }

  const held = new Set(shared().map(({ name }) => name))
  for (const name of [...expected].filter((n) => !held.has(n))) {
    const data_object = { name, data_object_type: 'SKILL' }
    databricks('shares', 'update', SKILLS_SHARE, '--json', JSON.stringify({ updates: [{ action: 'ADD', data_object }] }))
  }
  const after = new Set(shared().map(({ name }) => name))
  const missing = [...expected].filter((n) => !after.has(n)).map((n) => `${n} is missing from the share`)
  if (missing.length > 0) throw new Error(missing.join('\n'))
}
