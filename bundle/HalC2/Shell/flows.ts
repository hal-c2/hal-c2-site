// The site's stand-in for HAL-C2's flows controller and the MC behind it:
// what `flow.*` does to one flow held here in the page, answered as the MC
// answers (apps/desktop-ljos/shell/src/controllers/flows/state.rs and the
// fake MC of its tests, flows_fake.rs). `publish()` is what the controller
// publishes as Shell.state.flows; the real NodeEditor and NodeInspector read
// it and send their edits back through Shell.dispatch, as they do in the app.
// A run is played, not run: each node is shown working in turn with a
// sample of what it would make.
//
// What the app sends is a payload of no fixed shape, so each field is
// decoded where it is read. The state is records replaced, never changed
// in place: what was published stays as it was. The time is the page's
// (Shell.qml), given to each call that stamps something: `at`, in ISO 8601.
import { all as nodeTypes } from "./nodeTypes.ts"
import type { NodeSpec, Input, Output } from "./nodeTypes.ts"

// What the page says, in the reader's language (Shell.qml `words`).
export interface Words {
    readonly name: string
    readonly morning: string
    readonly agent: string
    readonly template: string
    readonly digest: string
    readonly byHand: string
    readonly onTime: string
    readonly noType: string
    readonly noNode: string
    readonly noPort: string
    readonly types: string
    readonly loop: string
    readonly noValue: string
}

export interface Point {
    readonly x: number
    readonly y: number
}

// One end of a wire: a node and its socket.
export interface End {
    readonly nodeId: string
    readonly port: string
}

export type Config = { readonly [key: string]: unknown }

export interface FlowNode {
    readonly id: string
    readonly flowId: string
    readonly type: string
    // Left out where the node goes by its type's label.
    readonly label?: string
    readonly config: Config
    readonly position: Point
    readonly collapsed: boolean
    readonly origin: string
    readonly overrides: readonly string[]
    readonly hidden: boolean
}

export interface Edge {
    readonly id: string
    readonly flowId: string
    readonly from: End
    readonly to: End
    readonly origin: string
    readonly hidden: boolean
}

export interface Owner {
    readonly type: string
}

export interface Flow {
    readonly id: string
    readonly name: string
    readonly description: string
    readonly enabled: boolean
    readonly concurrency: number
    readonly owner: Owner
    readonly createdAt: string
    readonly updatedAt: string
}

// What one node did in a run.
export interface RunEntry {
    readonly status: string
    readonly type?: string
    readonly full?: unknown
    readonly preview?: string
    readonly startedAt?: string
}

export type RunEntries = { readonly [nodeId: string]: RunEntry | undefined }

export interface Run {
    readonly id: string
    readonly flowId: string
    readonly summary: string
    readonly status: string
    readonly startedAt: string
    readonly endedAt?: string
    readonly nodes: RunEntries
}

// A value of a run the inspector asked for in full (flow.run.value).
export interface RunValue {
    readonly runId: string
    readonly nodeId: string
    readonly port: string
    readonly type?: string
    readonly value?: unknown
    readonly loading: boolean
    readonly error: string
}

// The MC's answer to a call that carried a token.
export interface Reply {
    readonly result?: unknown
    readonly error?: string
}

export type Replies = { readonly [token: string]: Reply | undefined }

// Shell.state.flows, as FlowsController publishes it.
export interface Published {
    readonly flows: readonly Flow[]
    readonly openFlowId: string
    readonly flow: Flow | undefined
    readonly loading: boolean
    readonly nodes: readonly FlowNode[]
    readonly edges: readonly Edge[]
    readonly run: Run | undefined
    readonly runs: readonly Run[]
    readonly nodeTypes: readonly NodeSpec[]
    readonly value: RunValue | undefined
    readonly error: string
    readonly followsRuns: boolean
    readonly replies: Replies
}

// A category of node types, named and in order, for the page's catalogue.
export interface Group {
    readonly category: string
    readonly title: string
}

export interface Listed {
    readonly type: string
    readonly label: string
    readonly detail: string
}

export interface Catalogued {
    readonly category: string
    readonly title: string
    readonly nodes: readonly Listed[]
}

let ids = 0
let resets = 0
function nextId(prefix: string): string {
    ids += 1
    return `${prefix}-${ids}`
}

let flow: Flow | undefined = undefined
const nodes = new Map<string, FlowNode>()
const edges = new Map<string, Edge>()
let runs: readonly Run[] = []
const replies = new Map<string, Reply>()
let replyOrder: readonly string[] = []
let error = ""
let value: RunValue | undefined = undefined
// Runs, played: `start` lays out the order, `step` moves one node on,
// and `working` is the node the run is at.
let plan: readonly FlowNode[] = []
let working: string | undefined = undefined

// What the app sends, decoded a field at a time: each is missing where the
// payload has no such field or it is not of its type.
function had(v: unknown): object | undefined {
    return typeof v === "object" && v !== null ? v : undefined
}
function text(v: unknown): string | undefined {
    return typeof v === "string" ? v : undefined
}
function texts(v: unknown): readonly string[] {
    if (!Array.isArray(v))
        return []
    const out: string[] = []
    for (const x of v)
        if (typeof x === "string")
            out.push(x)
    return out
}
function point(v: unknown): Point | undefined {
    if (typeof v !== "object" || v === null || !("x" in v) || !("y" in v))
        return undefined
    const { x, y } = v
    return typeof x === "number" && typeof y === "number" ? { x, y } : undefined
}
function end(v: unknown): End | undefined {
    if (typeof v !== "object" || v === null || !("nodeId" in v) || !("port" in v))
        return undefined
    const { nodeId, port } = v
    return typeof nodeId === "string" && typeof port === "string" ? { nodeId, port } : undefined
}
function typeIn(p: unknown): unknown { return typeof p === "object" && p !== null && "type" in p ? p.type : undefined }
function positionIn(p: unknown): unknown { return typeof p === "object" && p !== null && "position" in p ? p.position : undefined }
function configIn(p: unknown): unknown { return typeof p === "object" && p !== null && "config" in p ? p.config : undefined }
function labelIn(p: unknown): unknown { return typeof p === "object" && p !== null && "label" in p ? p.label : undefined }
// Whether the payload names a label at all, null among them (the type's own again).
function namesLabel(p: unknown): boolean { return typeof p === "object" && p !== null && "label" in p }
function nodeIdIn(p: unknown): unknown { return typeof p === "object" && p !== null && "nodeId" in p ? p.nodeId : undefined }
function collapsedIn(p: unknown): unknown { return typeof p === "object" && p !== null && "collapsed" in p ? p.collapsed : undefined }
function movesIn(p: unknown): unknown { return typeof p === "object" && p !== null && "moves" in p ? p.moves : undefined }
function nodeIdsIn(p: unknown): unknown { return typeof p === "object" && p !== null && "nodeIds" in p ? p.nodeIds : undefined }
function fromIn(p: unknown): unknown { return typeof p === "object" && p !== null && "from" in p ? p.from : undefined }
function toIn(p: unknown): unknown { return typeof p === "object" && p !== null && "to" in p ? p.to : undefined }
function edgeIdsIn(p: unknown): unknown { return typeof p === "object" && p !== null && "edgeIds" in p ? p.edgeIds : undefined }
function nameIn(p: unknown): unknown { return typeof p === "object" && p !== null && "name" in p ? p.name : undefined }
function enabledIn(p: unknown): unknown { return typeof p === "object" && p !== null && "enabled" in p ? p.enabled : undefined }
function runIdIn(p: unknown): unknown { return typeof p === "object" && p !== null && "runId" in p ? p.runId : undefined }
function portIn(p: unknown): unknown { return typeof p === "object" && p !== null && "port" in p ? p.port : undefined }
function tokenIn(p: unknown): unknown { return typeof p === "object" && p !== null && "token" in p ? p.token : undefined }

function specOf(type: string): NodeSpec | undefined {
    return nodeTypes.find((spec) => spec.type === type)
}

function inputOf(nodeId: string, port: string): Input | undefined {
    const node = nodes.get(nodeId)
    const spec = node === undefined ? undefined : specOf(node.type)
    return spec === undefined ? undefined : spec.inputs.find((one) => one.id === port)
}
function outputOf(nodeId: string, port: string): Output | undefined {
    const node = nodes.get(nodeId)
    const spec = node === undefined ? undefined : specOf(node.type)
    return spec === undefined ? undefined : spec.outputs.find((one) => one.id === port)
}

function named(node: FlowNode, label: string | undefined): FlowNode {
    const { id, flowId, type, config, position, collapsed, origin, overrides, hidden } = node
    const bare: FlowNode = { id, flowId, type, config, position, collapsed, origin, overrides, hidden }
    return label === undefined ? bare : { ...bare, label }
}

function addNode(owner: Flow, type: string, position: Point, settings: Config, label: string | undefined, given: string | undefined): string {
    const id = given ?? nextId("node")
    nodes.set(id, named({ id, flowId: owner.id, type, config: settings, position, collapsed: false, origin: "user", overrides: [], hidden: false }, label))
    return id
}

function addEdge(owner: Flow, from: End, to: End): string {
    const id = nextId("edge")
    edges.set(id, { id, flowId: owner.id, from, to, origin: "user", hidden: false })
    return id
}

// The flow the page opens on: a morning digest, as a flow a user would make.
export function seed(t: Words, narrow: boolean, at: string): void {
    ids = 0
    // A new id each time, so the editor takes it as another flow: its undo,
    // selection and view start again.
    resets += 1
    const made: Flow = { id: `flow-digest-${resets}`, name: t.name, description: "", enabled: true, concurrency: 1, owner: { type: "user" }, createdAt: at, updatedAt: at }
    flow = made
    nodes.clear()
    edges.clear()
    runs = []
    replies.clear()
    replyOrder = []
    error = ""
    value = undefined
    plan = []
    working = undefined
    // Left to right as in the app; on a phone, two columns down the page.
    const spot = narrow ? {
        schedule: { x: 0, y: 0 }, manual: { x: 220, y: 0 }, template: { x: 110, y: 120 },
        agent: { x: 110, y: 240 }, slack: { x: 0, y: 400 }, state: { x: 220, y: 400 }
    } : {
        schedule: { x: 0, y: 0 }, manual: { x: 0, y: 150 }, template: { x: 250, y: 60 },
        agent: { x: 500, y: 40 }, slack: { x: 750, y: 0 }, state: { x: 750, y: 140 }
    }
    addNode(made, "trigger.schedule", spot.schedule, { everyMinutes: 1440 }, t.morning, "n-schedule")
    addNode(made, "trigger.manual", spot.manual, {}, undefined, "n-manual")
    addNode(made, "text.template", spot.template, { template: t.template }, undefined, "n-template")
    addNode(made, "agent.run", spot.agent, { projectId: "hal-c2" }, t.agent, "n-agent")
    addNode(made, "slack.post", spot.slack, { channel: "#team" }, undefined, "n-slack")
    addNode(made, "state.write", spot.state, { key: "digest.last" }, undefined, "n-state")
    addEdge(made, { nodeId: "n-schedule", port: "event" }, { nodeId: "n-template", port: "variables" })
    addEdge(made, { nodeId: "n-manual", port: "event" }, { nodeId: "n-template", port: "variables" })
    addEdge(made, { nodeId: "n-template", port: "text" }, { nodeId: "n-agent", port: "prompt" })
    addEdge(made, { nodeId: "n-agent", port: "text" }, { nodeId: "n-slack", port: "text" })
    addEdge(made, { nodeId: "n-agent", port: "text" }, { nodeId: "n-state", port: "value" })
}

function shownNodes(): readonly FlowNode[] {
    const out: FlowNode[] = []
    for (const [, n] of nodes)
        if (!n.hidden)
            out.push(n)
    return out.sort((a, b) => a.id < b.id ? -1 : a.id > b.id ? 1 : 0)
}
function shownEdges(): readonly Edge[] {
    const out: Edge[] = []
    for (const [, e] of edges)
        if (!e.hidden)
            out.push(e)
    return out.sort((a, b) => a.id < b.id ? -1 : a.id > b.id ? 1 : 0)
}

function repliesNow(): Replies {
    const out: { [token: string]: Reply | undefined } = {}
    for (const [token, reply] of replies)
        out[token] = reply
    return out
}

// What is published before any flow is seeded: nothing, as the MC
// publishes before its first answer. The page starts from it, not from
// publish(), whose module state a prerender of another page may have
// left seeded, so the prerender and the browser make the same elements.
export const unpublished: Published = {
    flows: [],
    openFlowId: "",
    flow: undefined,
    loading: false,
    nodes: [],
    edges: [],
    run: undefined,
    runs: [],
    nodeTypes: [],
    value: undefined,
    error: "",
    followsRuns: true,
    replies: {}
}

export function publish(): Published {
    return {
        flows: flow === undefined ? [] : [flow],
        openFlowId: flow === undefined ? "" : flow.id,
        flow,
        loading: false,
        nodes: shownNodes(),
        edges: shownEdges(),
        run: runs[0],
        runs,
        nodeTypes,
        value,
        error,
        followsRuns: true,
        replies: repliesNow()
    }
}

function answered(token: string, result: unknown, refusal: string | undefined): void {
    error = refusal ?? ""
    if (token === "")
        return
    replies.set(token, refusal === undefined ? { result } : { error: refusal })
    replyOrder = [...replyOrder, token]
    while (replyOrder.length > 32) {
        const [oldest, ...rest] = replyOrder
        if (oldest !== undefined)
            replies.delete(oldest)
        replyOrder = rest
    }
}

// Whether wiring `from` into `to` makes a loop: `from` is reached from `to`.
function loops(from: string, to: string): boolean {
    const seen = new Map<string, boolean>()
    const stack: string[] = [to]
    while (stack.length > 0) {
        const at = stack.pop()
        if (at === undefined)
            break
        if (at === from)
            return true
        if (seen.has(at))
            continue
        seen.set(at, true)
        for (const [, edge] of edges)
            if (edge.from.nodeId === at)
                stack.push(edge.to.nodeId)
    }
    return false
}

// The MC's answer to one call: what it gives, or why it refuses.
interface Answer {
    readonly result?: unknown
    readonly refused?: string
}

function call(owner: Flow, action: string, p: unknown, t: Words): Answer {
    switch (action) {
    case "flow.node.add": {
        const type = text(typeIn(p)) ?? ""
        if (specOf(type) === undefined)
            return { refused: t.noType }
        const place = point(positionIn(p)) ?? { x: 0, y: 0 }
        const settings = had(configIn(p))
        return { result: { nodeId: addNode(owner, type, place, settings === undefined ? {} : { ...settings }, text(labelIn(p)), undefined) } }
    }
    case "flow.node.update": {
        const id = text(nodeIdIn(p)) ?? ""
        const node = nodes.get(id)
        if (node === undefined)
            return { refused: t.noNode }
        const changes = had(configIn(p))
        const collapsed = collapsedIn(p)
        const settled: FlowNode = {
            ...node,
            config: changes === undefined ? node.config : { ...node.config, ...changes },
            collapsed: typeof collapsed === "boolean" ? collapsed : node.collapsed
        }
        // A label of null is the type's own again.
        nodes.set(id, namesLabel(p) ? named(settled, text(labelIn(p))) : settled)
        return { result: {} }
    }
    case "flow.node.move": {
        const moves = movesIn(p)
        if (Array.isArray(moves))
            for (const move of moves) {
                const id = text(nodeIdIn(move)) ?? ""
                const node = nodes.get(id)
                const to = point(positionIn(move))
                if (node !== undefined && to !== undefined)
                    nodes.set(id, { ...node, position: to })
            }
        return { result: {} }
    }
    case "flow.node.remove": {
        const doomed = texts(nodeIdsIn(p))
        for (const [id, edge] of [...edges])
            if (doomed.includes(edge.from.nodeId) || doomed.includes(edge.to.nodeId))
                edges.delete(id)
        for (const id of doomed)
            nodes.delete(id)
        return { result: {} }
    }
    case "flow.edge.connect": {
        const from = end(fromIn(p))
        const to = end(toIn(p))
        const out = from === undefined ? undefined : outputOf(from.nodeId, from.port)
        const into = to === undefined ? undefined : inputOf(to.nodeId, to.port)
        if (from === undefined || to === undefined || out === undefined || into === undefined)
            return { refused: t.noPort }
        if (!(out.type === into.type || out.type === "any" || into.type === "any"))
            return { refused: t.types }
        for (const [id, w] of edges)
            if (w.from.nodeId === from.nodeId && w.from.port === from.port && w.to.nodeId === to.nodeId && w.to.port === to.port)
                return { result: { edgeId: id } }
        if (loops(from.nodeId, to.nodeId))
            return { refused: t.loop }
        return { result: { edgeId: addEdge(owner, from, to) } }
    }
    case "flow.edge.disconnect":
        for (const id of texts(edgeIdsIn(p)))
            edges.delete(id)
        return { result: {} }
    case "flow.rename":
        flow = { ...owner, name: text(nameIn(p)) ?? owner.name }
        return { result: {} }
    case "flow.setEnabled": {
        const enabled = enabledIn(p)
        flow = { ...owner, enabled: typeof enabled === "boolean" ? enabled : owner.enabled }
        return { result: {} }
    }
    case "flow.run.value": {
        const runId = text(runIdIn(p)) ?? ""
        const nodeId = text(nodeIdIn(p)) ?? ""
        const port = text(portIn(p)) ?? ""
        const run = runs[0]
        const entry = run !== undefined && run.id === runId ? run.nodes[nodeId] : undefined
        value = entry === undefined
            ? { runId, nodeId, port, loading: false, error: t.noValue }
            : entry.type === undefined
                ? { runId, nodeId, port, value: entry.full, loading: false, error: "" }
                : { runId, nodeId, port, type: entry.type, value: entry.full, loading: false, error: "" }
        return { result: {} }
    }
    case "flow.run.value.clear":
        value = undefined
        return { result: {} }
    default:
        return { result: {} }
    }
}

// What `flow.*` does to the flow, but a run: false where it changed nothing.
// Any other action is not the flows controller's (FlowsController::handle
// passes on it), so it leaves the flow and Shell.state.flows as they were:
// layout.window, which the window sends as it is measured, would otherwise
// publish the flows again each time.
export function dispatch(action: string, payload: unknown, t: Words, at: string): boolean {
    const owner = flow
    if (owner === undefined || !action.startsWith("flow."))
        return false
    if (action === "flow.runNow" || action === "flow.run.cancel")
        return false // the page plays runs (start, step)
    const answer = call(owner, action, payload, t)
    answered(text(tokenIn(payload)) ?? "", answer.result, answer.refused)
    const after = flow
    if (after !== undefined)
        flow = { ...after, updatedAt: at }
    return true
}

// The nodes in the order a run reaches them: each after what feeds it,
// left to right among the ready.
function order(): readonly FlowNode[] {
    const all = shownNodes()
    const wires = shownEdges()
    const incoming = new Map<string, number>()
    for (const n of all)
        incoming.set(n.id, 0)
    for (const e of wires) {
        const count = incoming.get(e.to.nodeId)
        if (count !== undefined)
            incoming.set(e.to.nodeId, count + 1)
    }
    let ready: readonly FlowNode[] = all.filter((n) => incoming.get(n.id) === 0)
    const out: FlowNode[] = []
    while (ready.length > 0) {
        const [next, ...rest] = [...ready].sort((a, b) => a.position.x - b.position.x !== 0 ? a.position.x - b.position.x : a.position.y - b.position.y)
        if (next === undefined)
            break
        out.push(next)
        ready = rest
        for (const e of wires) {
            if (e.from.nodeId !== next.id)
                continue
            const count = (incoming.get(e.to.nodeId) ?? 0) - 1
            incoming.set(e.to.nodeId, count)
            const fed = nodes.get(e.to.nodeId)
            if (count === 0 && fed !== undefined)
                ready = [...ready, fed]
        }
    }
    return out
}

interface Sample {
    readonly type: string
    readonly full: unknown
    readonly preview: string
}

function shown(v: unknown): string {
    return typeof v === "string" ? v : typeof v === "number" || typeof v === "boolean" ? `${v}` : ""
}

// A sample of what a node makes, from what feeds it.
function sample(node: FlowNode, fed: unknown, t: Words, at: string): Sample {
    switch (node.type) {
    case "trigger.manual":
    case "trigger.schedule":
    case "trigger.slack":
    case "trigger.mcpTool": {
        const byHand = node.type === "trigger.manual"
        return { type: "event", full: { at, by: byHand ? "you" : "schedule" }, preview: byHand ? t.byHand : t.onTime }
    }
    case "text.template": {
        const written = shown(node.config["template"])
        const filled = written.split("{{repo}}").join("hal-c2").split("{{date}}").join(at.slice(0, 10))
        return { type: "text", full: filled, preview: filled }
    }
    case "agent.run":
        return { type: "text", full: t.digest, preview: t.digest }
    case "image.generate":
        return { type: "image", full: { url: "image.png" }, preview: "image.png" }
    case "state.read":
    case "setting": {
        const fallback = shown(node.config["default"])
        return { type: "any", full: fallback, preview: fallback }
    }
    default:
        return { type: "any", full: fed, preview: shown(fed) }
    }
}

function withRun(run: Run): void {
    runs = [run, ...runs.slice(1)]
}

function withEntry(run: Run, nodeId: string, entry: RunEntry): Run {
    return { ...run, nodes: { ...run.nodes, [nodeId]: entry } }
}

// Starts a run by hand: every trigger but Run by hand is skipped, as the
// run started elsewhere.
export function start(t: Words, at: string): void {
    const owner = flow
    if (owner === undefined)
        return
    let run: Run = { id: nextId("run"), flowId: owner.id, summary: t.byHand, status: "running", startedAt: at, nodes: {} }
    const reached = order()
    for (const n of reached) {
        const spec = specOf(n.type)
        if (spec !== undefined && spec.category === "trigger" && n.type !== "trigger.manual")
            run = withEntry(run, n.id, { status: "skipped" })
    }
    const skipped = run.nodes
    plan = reached.filter((n) => skipped[n.id] === undefined)
    runs = [run, ...runs].slice(0, 5)
    working = undefined
    value = undefined
}

// Moves the run one node on; false once it is over.
export function step(t: Words, at: string): boolean {
    const run = runs[0]
    if (run === undefined || run.status !== "running")
        return false
    const was = working === undefined ? undefined : run.nodes[working]
    if (working !== undefined && was !== undefined) {
        withRun(withEntry(run, working, { ...was, status: "completed" }))
        working = undefined
        return true
    }
    const [next, ...rest] = plan
    plan = rest
    if (next === undefined) {
        withRun({ ...run, status: "completed", endedAt: at })
        return false
    }
    const done = shownEdges().filter((e) => e.to.nodeId === next.id && run.nodes[e.from.nodeId]?.status === "completed")
    const spec = specOf(next.type)
    if (spec !== undefined && spec.inputs.length > 0 && done.length === 0) {
        withRun(withEntry(run, next.id, { status: "skipped" }))
        return true
    }
    const first = done[0]
    const fed = first === undefined ? undefined : run.nodes[first.from.nodeId]?.full
    const made = sample(next, fed, t, at)
    withRun(withEntry(run, next.id, { status: "running", type: made.type, full: made.full, preview: made.preview, startedAt: at }))
    working = next.id
    return true
}

// Stops the run: what was working is cancelled.
export function cancel(at: string): void {
    const run = runs[0]
    if (run === undefined || run.status !== "running")
        return
    const stopped: Run = { ...run, status: "cancelled", endedAt: at }
    const was = working === undefined ? undefined : run.nodes[working]
    withRun(working !== undefined && was !== undefined ? withEntry(stopped, working, { ...was, status: "cancelled" }) : stopped)
    working = undefined
    plan = []
}

// The node types grouped as the add menu groups them: `groups` names each
// category in order, with its title; a category it leaves out is not shown.
export function catalogue(groups: readonly Group[]): readonly Catalogued[] {
    return groups.map((g) => ({
        category: g.category,
        title: g.title,
        nodes: nodeTypes.filter((n) => n.category === g.category).map((n) => ({ type: n.type, label: n.label, detail: n.description }))
    })).filter((g) => g.nodes.length > 0)
}

// Shell.state, as the bricks read it: `flows` from here, and the rest of
// what the controllers publish from demo.ts.
export interface State {
    readonly flows: Published
    readonly [slice: string]: unknown
}

// An action as the page sent it, for the page to show.
export interface Sent {
    readonly action: string
    readonly payload: unknown
}
