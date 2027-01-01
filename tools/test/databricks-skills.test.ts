import { readFileSync, readdirSync } from 'node:fs'
import { join } from 'node:path'
import { describe, expect, it } from 'vitest'
import type { SharedObject } from '../databricks/load.js'
import { SKILLS_SCHEMA, SKILLS_SHARE, publishSkills, type Skill } from '../databricks/skills.js'

const skill = (name: string): Skill => ({ name, file: `/repo/${name}/SKILL.md`, text: `about ${name}` })
const SKILLS = [skill('find'), skill('run')]
const shared = (name: string, data_object_type = 'SKILL'): SharedObject => ({ name: `${SKILLS_SCHEMA}.${name}`, data_object_type })
const path = (name: string) => `dbfs:/Skills/openquality/agent_skills/${name}/SKILL.md`

/** Keeps what it is sent, and refuses what Databricks would. `existing` skills hold an old file. */
function fake(options: { share?: SharedObject[]; existing?: string[]; arrives?: string; drops?: boolean } = {}) {
  const ran: string[] = []
  const share = [...(options.share ?? [])]
  const skills = new Set(options.existing ?? [])
  const files = new Map([...skills].map((name) => [path(name), 'old']))
  const folders = new Set([...files.keys()].map((file) => file.replace('/SKILL.md', '')))
  const finalized: string[] = []
  const databricks = (...args: string[]): string => {
    ran.push(args.join(' '))
    const [group, verb, a = '', b = ''] = args
    if (verb === 'get') return JSON.stringify({ skills: [...skills].map((n) => ({ name: `skills/${SKILLS_SCHEMA}.${n}` })) })
    if (verb === 'mkdir') folders.add(a)
    if (verb === 'cat') return files.get(a)!
    if (verb === 'cp') {
      if (!folders.has(b.replace('/SKILL.md', ''))) throw new Error(`no folder for ${b}`)
      if (files.has(b) && !args.includes('--overwrite')) throw new Error(`${b} exists`)
      files.set(b, options.arrives ?? SKILLS.find(({ file }) => file === a)!.text)
    }
    if (verb === 'post' && a.endsWith('/finalize')) finalized.push(`${a.split('/').at(-2)}: ${files.get(path(a.split('/').at(-2)!.split('.').at(-1)!))}`)
    if (group === 'shares' && a === SKILLS_SHARE && !options.drops) share.push((JSON.parse(args[4]!) as { updates: { data_object: SharedObject }[] }).updates[0]!.data_object)
    return '{}'
  }
  return { ran, share, files, finalized, workspace: { shared: () => [...share], databricks } }
}

describe('publishing the skills', () => {
  it('uploads, finalizes and shares each skill, and makes only the new one', () => {
    const { ran, share, files, finalized, workspace } = fake({ existing: ['run'] })
    publishSkills(SKILLS, workspace)
    expect(ran.filter((c) => c.includes('skill_id='))).toEqual([expect.stringContaining('skill_id=find')])
    expect(Object.fromEntries(files)).toEqual({ [path('find')]: 'about find', [path('run')]: 'about run' })
    expect(finalized).toEqual([`${SKILLS_SCHEMA}.find: about find`, `${SKILLS_SCHEMA}.run: about run`])
    expect(share).toEqual([shared('find'), shared('run')])
  })

  it('does not finalize a file that arrived changed', () => {
    const { finalized, workspace } = fake({ arrives: 'other' })
    expect(() => publishSkills(SKILLS, workspace)).toThrow('did not arrive whole')
    expect(finalized).toEqual([])
  })

  it.each([shared('old'), shared('find', 'TABLE')])('stops before any change when the share holds something else: %o', (other) => {
    const { ran, workspace } = fake({ share: [other] })
    expect(() => publishSkills(SKILLS, workspace)).toThrow('should not be in the share')
    expect(ran).toEqual([])
  })

  it('does not add a skill that is already shared', () => {
    const { ran, workspace } = fake({ share: [shared('find'), shared('run')] })
    publishSkills(SKILLS, workspace)
    expect(ran.some((c) => c.startsWith('shares update'))).toBe(false)
  })

  it('notices a skill the share did not take', () => {
    expect(() => publishSkills(SKILLS, fake({ drops: true }).workspace)).toThrow('missing from the share')
  })
})

it('names each skill after its folder', () => {
  const root = join(import.meta.dirname, '../../databricks/skills')
  const names = readdirSync(root, { withFileTypes: true }).filter((d) => d.isDirectory()).map((d) => d.name)
  for (const name of names) expect(readFileSync(join(root, name, 'SKILL.md'), 'utf8')).toContain(`\nname: ${name}\n`)
})
