import { createRequire } from 'node:module'
import fhirpath from 'fhirpath'

const r4 = createRequire(import.meta.url)('fhirpath/fhir-context/r4')

/** The parts of a SQL on FHIR ViewDefinition that this evaluator reads. */
export interface ViewDefinition {
  resourceType?: 'ViewDefinition'
  url?: string
  name?: string
  resource: string
  constant?: ({ name: string } & Record<string, unknown>)[]
  where?: { path: string }[]
  select: Select[]
}
export interface Column { name: string; path: string; type?: string; collection?: boolean }
interface Select {
  column?: Column[]
  select?: Select[]
  forEach?: string
  forEachOrNull?: string
  repeat?: string[]
  unionAll?: Select[]
}
export type Row = Record<string, unknown>
type Environment = Record<string, unknown>

/** `Patient/123` and `http://host/Patient/123/_history/4` both give `123`; undefined when the type is not the one asked for. */
function referenceKey(node: { reference?: string }, type?: string): string | undefined {
  const parts = (node.reference ?? '').split('/_history')[0].split('/')
  return !type || parts.at(-2) === type ? parts.at(-1) || undefined : undefined
}

const present = <T>(values: (T | undefined)[]): T[] => values.filter((v): v is T => v !== undefined)

/** The two functions SQL on FHIR adds to FHIRPath. A key here is the resource's logical id. */
const options = {
  userInvocationTable: {
    getResourceKey: { fn: (nodes: any[]) => present(nodes.map((n) => (n.data ?? n).id)), arity: { 0: [] } },
    getReferenceKey: {
      fn: (nodes: any[], type?: { name: string }) => present(nodes.map((n) => referenceKey(n.data ?? n, type?.name))),
      arity: { 0: [], 1: ['TypeSpecifier'] },
    },
  },
}

const compiled = new Map<string, (node: unknown, environment: Environment) => unknown[]>()

function evaluate(node: unknown, path: string, environment: Environment): unknown[] {
  let run = compiled.get(path)
  if (!run) {
    run = fhirpath.compile(path, r4, options as never) as unknown as typeof run
    compiled.set(path, run!)
  }
  return run!(node, environment)
}

/** Every combination of one row from each part, as nested selects are joined. */
function product(parts: Row[][]): Row[] {
  return parts.reduce<Row[]>((rows, part) => rows.flatMap((row) => part.map((next) => ({ ...row, ...next }))), [{}])
}

function descend(node: unknown, paths: string[], environment: Environment): unknown[] {
  return paths.flatMap((path) =>
    evaluate(node, path, environment).flatMap((child) => (typeof child === 'object' && child !== null ? [child, ...descend(child, paths, environment)] : [])),
  )
}

function rowsOf(select: Select, node: unknown, environment: Environment): Row[] {
  const { forEach, forEachOrNull, repeat, ...rest } = select
  const iterate = forEach ?? forEachOrNull
  if (iterate !== undefined || repeat) {
    const nodes = repeat ? descend(node, repeat, environment) : evaluate(node, iterate!, environment)
    if (nodes.length === 0 && forEachOrNull !== undefined) nodes.push({})
    return nodes.flatMap((child, rowIndex) => rowsOf(rest, child, { ...environment, rowIndex }))
  }
  const parts: Row[][] = []
  if (select.column) {
    const row: Row = {}
    for (const { name, path, collection } of select.column) {
      const values = evaluate(node, path, environment)
      if (!collection && values.length > 1) throw new Error(`column ${name} has ${values.length} values and is not marked as a collection`)
      row[name] = collection ? values : (values[0] ?? null)
    }
    parts.push([row])
  }
  for (const inner of select.select ?? []) parts.push(rowsOf(inner, node, environment))
  if (select.unionAll) parts.push(select.unionAll.flatMap((branch) => rowsOf(branch, node, environment)))
  return product(parts)
}

/** The columns a view returns, in the order the specification gives them. */
export function columnsOf(selects: Select[]): Column[] {
  return selects.flatMap((select) => {
    const branches = (select.unionAll ?? []).map((branch) => columnsOf([branch]))
    const names = branches.map((columns) => columns.map((c) => c.name).join())
    if (new Set(names).size > 1) throw new Error(`the branches of a unionAll return different columns: ${names.join(' and ')}`)
    return [...(select.column ?? []), ...columnsOf(select.select ?? []), ...(branches[0] ?? [])]
  })
}

/** A constant's value. Dates and times become FHIRPath dates and times, or they would compare as text and never match. */
function constantOf(name: string, value: Record<string, unknown>): unknown {
  const [type, given] = Object.entries(value).find(([key]) => key.startsWith('value')) ?? []
  if (type === undefined) throw new Error(`the constant ${name} has no value`)
  const literal = { valueDate: '@', valueDateTime: '@', valueInstant: '@', valueTime: '@T' }[type]
  if (!literal) return given
  return fhirpath.evaluate({}, `${literal}${given}`, {}, r4, { resolveInternalTypes: false })[0]
}

/** Runs a view over resources. Throws on a view the specification calls invalid. */
export function runView(view: ViewDefinition, resources: { resourceType?: string }[]): Row[] {
  if (!view.resource) throw new Error('the view names no resource type')
  if (!Array.isArray(view.select) || view.select.length === 0) throw new Error('the view has no select')
  const names = columnsOf(view.select).map((c) => c.name)
  const repeated = names.find((name, i) => names.indexOf(name) !== i)
  if (repeated) throw new Error(`two columns are both named ${repeated}`)
  const environment: Environment = { rowIndex: 0 }
  for (const { name, ...value } of view.constant ?? []) {
    environment[name] = constantOf(name, value)
  }
  return resources
    .filter((resource) => resource.resourceType === view.resource)
    .filter((resource) =>
      (view.where ?? []).every(({ path }) => {
        const [holds] = evaluate(resource, path, environment)
        if (holds !== undefined && typeof holds !== 'boolean') throw new Error(`where path does not return true or false: ${path}`)
        return holds === true
      }),
    )
    .flatMap((resource) => rowsOf({ select: view.select }, resource, environment))
}
