import { describe, expect, it } from 'vitest'
import type { SharedObject } from '../databricks/load.js'
import { SKILLS_SCHEMA, publishSkills, type Skill } from '../databricks/skills.js'

const skill = (name: string): Skill => ({ name, file: `/repo/${name}/SKILL.md`, text: `about ${name}` })
const SKILLS = [skill('find'), skill('run')]

function fake(options: { share?: SharedObject[]; existing?: string[]; arrives?: string; drops?: boolean } = {}) {
  const ran: string[] = []
  const share = [...(options.share ?? [])]
  return {
    ran,
    share,
    workspace: {
      shared: () => [...share],
      databricks: (...args: string[]) => {
        ran.push(args.join(' '))
        if (args[1] === 'get') return JSON.stringify({ skills: (options.existing ?? []).map((n) => ({ name: `skills/${SKILLS_SCHEMA}.${n}` })) })
        if (args[1] === 'cat') return options.arrives ?? SKILLS.find(({ name }) => args[2]!.includes(`/${name}/`))!.text
        if (args[0] === 'shares' && !options.drops) share.push((JSON.parse(args[4]!) as { updates: { data_object: SharedObject }[] }).updates[0]!.data_object)
        return '{}'
      },
    },
  }
}

describe('publishing the skills', () => {
  it('makes, checks, finalizes and shares each skill', () => {
    const { ran, share, workspace } = fake({ existing: ['run'] })
    publishSkills(SKILLS, workspace)
    expect(ran.filter((c) => c.includes('skill_id='))).toHaveLength(1)
    expect(ran.findIndex((c) => c.startsWith('fs cat'))).toBeLessThan(ran.findIndex((c) => c.includes('/finalize')))
    expect(share.map(({ name }) => name)).toEqual([`${SKILLS_SCHEMA}.find`, `${SKILLS_SCHEMA}.run`])
  })

  it('does not finalize a file that arrived changed', () => {
    const { ran, workspace } = fake({ arrives: 'other' })
    expect(() => publishSkills(SKILLS, workspace)).toThrow('did not arrive whole')
    expect(ran.some((c) => c.includes('/finalize'))).toBe(false)
  })

  it('stops before any change when the share holds something else', () => {
    const { ran, workspace } = fake({ share: [{ name: `${SKILLS_SCHEMA}.old`, data_object_type: 'SKILL' }] })
    expect(() => publishSkills(SKILLS, workspace)).toThrow('should not be in the share')
    expect(ran).toEqual([])
  })

  it('does not add a skill that is already shared', () => {
    const { ran, workspace } = fake({ share: SKILLS.map(({ name }) => ({ name: `${SKILLS_SCHEMA}.${name}`, data_object_type: 'SKILL' })) })
    publishSkills(SKILLS, workspace)
    expect(ran.some((c) => c.startsWith('shares update'))).toBe(false)
  })

  it('notices a skill the share did not take', () => {
    expect(() => publishSkills(SKILLS, fake({ drops: true }).workspace)).toThrow('missing from the share')
  })
})
