.pragma library
.import "nodeTypes.js" as NodeTypes

// The site's stand-in for HAL-C2's flows controller and the MC behind it:
// what `flow.*` does to one flow held here in the page, answered as the MC
// answers (apps/desktop-ljos/shell/src/controllers/flows/state.rs and the
// fake MC of its tests, flows_fake.rs). `publish()` is what the controller
// publishes as Shell.state.flows; the real NodeEditor and NodeInspector read
// it and send their edits back through Shell.dispatch, as they do in the app.
// A run is played, not run: each node is shown working in turn with a
// sample of what it would make.

var ids = 0;
var resets = 0;
function nextId(prefix) { ids += 1; return prefix + "-" + ids; }
function now() { return new Date().toISOString(); }
function copy(v) { return JSON.parse(JSON.stringify(v)); }

var flow = null;
var nodes = {};
var edges = {};
var runs = [];
var replies = {};
var replyOrder = [];
var error = "";
var value = null;

function specOf(type) {
    for (var i = 0; i < NodeTypes.all.length; ++i)
        if (NodeTypes.all[i].type === type)
            return NodeTypes.all[i];
    return null;
}

function portOf(nodeId, side, port) {
    var node = nodes[nodeId];
    var spec = node ? specOf(node.type) : null;
    if (!spec)
        return null;
    var list = side === "out" ? spec.outputs : spec.inputs;
    for (var i = 0; i < list.length; ++i)
        if (list[i].id === port)
            return list[i];
    return null;
}

function addNode(type, position, config, label, id) {
    id = id || nextId("node");
    nodes[id] = { id: id, flowId: flow.id, type: type, label: label === undefined ? null : label, config: config || {}, position: position, collapsed: false, origin: "user", overrides: [], hidden: false };
    return id;
}

function addEdge(from, to) {
    var id = nextId("edge");
    edges[id] = { id: id, flowId: flow.id, from: from, to: to, origin: "user", hidden: false };
    return id;
}

// The flow the page opens on: a morning digest, as a flow a user would make.
function seed(t, narrow) {
    ids = 0;
    // A new id each time, so the editor takes it as another flow: its undo,
    // selection and view start again.
    resets += 1;
    flow = { id: "flow-digest-" + resets, name: t.name, description: "", enabled: true, concurrency: 1, owner: { type: "user" }, held: null, createdAt: now(), updatedAt: now() };
    nodes = {};
    edges = {};
    runs = [];
    replies = {};
    replyOrder = [];
    error = "";
    value = null;
    // Left to right as in the app; on a phone, two columns down the page.
    var at = narrow ? {
        schedule: { x: 0, y: 0 }, manual: { x: 220, y: 0 }, template: { x: 110, y: 120 },
        agent: { x: 110, y: 240 }, slack: { x: 0, y: 400 }, state: { x: 220, y: 400 }
    } : {
        schedule: { x: 0, y: 0 }, manual: { x: 0, y: 150 }, template: { x: 250, y: 60 },
        agent: { x: 500, y: 40 }, slack: { x: 750, y: 0 }, state: { x: 750, y: 140 }
    };
    addNode("trigger.schedule", at.schedule, { everyMinutes: 1440 }, t.morning, "n-schedule");
    addNode("trigger.manual", at.manual, {}, null, "n-manual");
    addNode("text.template", at.template, { template: t.template }, null, "n-template");
    addNode("agent.run", at.agent, { projectId: "hal-c2" }, t.agent, "n-agent");
    addNode("slack.post", at.slack, { channel: "#team" }, null, "n-slack");
    addNode("state.write", at.state, { key: "digest.last" }, null, "n-state");
    addEdge({ nodeId: "n-schedule", port: "event" }, { nodeId: "n-template", port: "variables" });
    addEdge({ nodeId: "n-manual", port: "event" }, { nodeId: "n-template", port: "variables" });
    addEdge({ nodeId: "n-template", port: "text" }, { nodeId: "n-agent", port: "prompt" });
    addEdge({ nodeId: "n-agent", port: "text" }, { nodeId: "n-slack", port: "text" });
    addEdge({ nodeId: "n-agent", port: "text" }, { nodeId: "n-state", port: "value" });
}

function list(map) {
    return Object.keys(map).sort().map(function (k) { return map[k]; }).filter(function (e) { return !e.hidden; });
}

function publish() {
    return copy({
        flows: flow ? [flow] : [],
        openFlowId: flow ? flow.id : "",
        flow: flow,
        loading: false,
        nodes: list(nodes),
        edges: list(edges),
        run: runs.length > 0 ? runs[0] : null,
        runs: runs,
        nodeTypes: NodeTypes.all,
        value: value,
        error: error,
        followsRuns: true,
        replies: replies
    });
}

function answered(token, result, refusal) {
    error = refusal || "";
    if (!token)
        return;
    replies[token] = refusal ? { result: null, error: refusal } : { result: result, error: null };
    replyOrder.push(token);
    while (replyOrder.length > 32)
        delete replies[replyOrder.shift()];
}

// Whether wiring `from` into `to` makes a loop: `from` is reached from `to`.
function loops(from, to) {
    var seen = {};
    var stack = [to];
    while (stack.length > 0) {
        var at = stack.pop();
        if (at === from)
            return true;
        if (seen[at])
            continue;
        seen[at] = true;
        for (var id in edges)
            if (edges[id].from.nodeId === at)
                stack.push(edges[id].to.nodeId);
    }
    return false;
}

// The MC's answer to one call: {result} or {refused}.
function call(action, p, t) {
    switch (action) {
    case "flow.node.add":
        if (!specOf(p.type))
            return { refused: t.noType };
        return { result: { nodeId: addNode(p.type, p.position, p.config, p.label) } };
    case "flow.node.update":
        var node = nodes[p.nodeId];
        if (!node)
            return { refused: t.noNode };
        if (p.config)
            for (var k in p.config)
                node.config[k] = p.config[k];
        if (p.label !== undefined)
            node.label = p.label;
        if (p.collapsed !== undefined)
            node.collapsed = p.collapsed;
        return { result: {} };
    case "flow.node.move":
        (p.moves || []).forEach(function (m) {
            if (nodes[m.nodeId])
                nodes[m.nodeId].position = m.position;
        });
        return { result: {} };
    case "flow.node.remove":
        var doomed = p.nodeIds || [];
        for (var e in edges)
            if (doomed.indexOf(edges[e].from.nodeId) >= 0 || doomed.indexOf(edges[e].to.nodeId) >= 0)
                delete edges[e];
        doomed.forEach(function (id) { delete nodes[id]; });
        return { result: {} };
    case "flow.edge.connect":
        var out = portOf(p.from.nodeId, "out", p.from.port);
        var into = portOf(p.to.nodeId, "in", p.to.port);
        if (!out || !into)
            return { refused: t.noPort };
        if (!(out.type === into.type || out.type === "any" || into.type === "any"))
            return { refused: t.types };
        for (var id in edges) {
            var w = edges[id];
            if (w.from.nodeId === p.from.nodeId && w.from.port === p.from.port && w.to.nodeId === p.to.nodeId && w.to.port === p.to.port)
                return { result: { edgeId: id } };
        }
        if (loops(p.from.nodeId, p.to.nodeId))
            return { refused: t.loop };
        return { result: { edgeId: addEdge(p.from, p.to) } };
    case "flow.edge.disconnect":
        (p.edgeIds || []).forEach(function (id) { delete edges[id]; });
        return { result: {} };
    case "flow.rename":
        flow.name = p.name;
        return { result: {} };
    case "flow.setEnabled":
        flow.enabled = p.enabled;
        return { result: {} };
    case "flow.run.value":
        var run = runs[0];
        var entry = run && run.id === p.runId ? run.nodes[p.nodeId] : null;
        value = { runId: p.runId, nodeId: p.nodeId, port: p.port, type: entry ? entry.type : null, value: entry ? entry.full : null, loading: false, error: entry ? "" : t.noValue };
        return { result: {} };
    case "flow.run.value.clear":
        value = null;
        return { result: {} };
    default:
        return { result: {} };
    }
}

function dispatch(action, payload, t) {
    if (!flow)
        return false;
    if (action === "flow.runNow" || action === "flow.run.cancel")
        return false; // the page plays runs (start, step)
    var answer = call(action, payload || {}, t);
    answered(payload ? payload.token : "", answer.result, answer.refused);
    flow.updatedAt = now();
    return true;
}

// Runs, played: `start` lays out the order, `step` moves one node on.
var plan = [];

function order() {
    var all = list(nodes);
    var incoming = {};
    all.forEach(function (n) { incoming[n.id] = 0; });
    list(edges).forEach(function (e) { if (incoming[e.to.nodeId] !== undefined) incoming[e.to.nodeId] += 1; });
    var ready = all.filter(function (n) { return incoming[n.id] === 0; });
    var out = [];
    while (ready.length > 0) {
        ready.sort(function (a, b) { return a.position.x - b.position.x || a.position.y - b.position.y; });
        var next = ready.shift();
        out.push(next);
        list(edges).forEach(function (e) {
            if (e.from.nodeId === next.id && --incoming[e.to.nodeId] === 0)
                ready.push(nodes[e.to.nodeId]);
        });
    }
    return out;
}

// A sample of what a node makes, as {type, full, preview}, from what feeds it.
function sample(node, fed, t) {
    var c = node.config || {};
    switch (node.type) {
    case "trigger.manual":
    case "trigger.schedule":
    case "trigger.slack":
    case "trigger.mcpTool":
        return { type: "event", full: { at: now(), by: node.type === "trigger.manual" ? "you" : "schedule" }, preview: node.type === "trigger.manual" ? t.byHand : t.onTime };
    case "text.template":
        var text = String(c.template || "").replace(/\{\{\s*([a-zA-Z0-9_.]+)\s*\}\}/g, function (_, k) { return k === "repo" ? "hal-c2" : k === "date" ? new Date().toDateString() : "…"; });
        return { type: "text", full: text, preview: text };
    case "agent.run":
        return { type: "text", full: t.digest, preview: t.digest };
    case "image.generate":
        return { type: "image", full: { url: "image.png" }, preview: "image.png" };
    case "state.read":
    case "setting":
        return { type: "any", full: c.default || "", preview: String(c.default || "") };
    default:
        return { type: "any", full: fed, preview: fed === null || fed === undefined ? "" : String(fed) };
    }
}

function start(t) {
    if (!flow)
        return;
    var run = { id: nextId("run"), flowId: flow.id, summary: t.byHand, status: "running", startedAt: now(), endedAt: null, error: null, nodes: {} };
    plan = order();
    // Every trigger but Run by hand is skipped: the run started elsewhere.
    plan.forEach(function (n) {
        var spec = specOf(n.type);
        if (spec && spec.category === "trigger" && n.type !== "trigger.manual")
            run.nodes[n.id] = { status: "skipped" };
    });
    plan = plan.filter(function (n) { return !run.nodes[n.id]; });
    runs.unshift(run);
    if (runs.length > 5)
        runs.pop();
    value = null;
}

// Moves the run one node on; false once it is over.
function step(t) {
    var run = runs[0];
    if (!run || run.status !== "running")
        return false;
    for (var id in run.nodes)
        if (run.nodes[id].status === "running") {
            run.nodes[id].status = "completed";
            return true;
        }
    var next = plan.shift();
    if (!next) {
        run.status = "completed";
        run.endedAt = now();
        return false;
    }
    var feeders = list(edges).filter(function (e) { return e.to.nodeId === next.id; });
    var done = feeders.filter(function (e) { return run.nodes[e.from.nodeId] && run.nodes[e.from.nodeId].status === "completed"; });
    var spec = specOf(next.type);
    if (spec && spec.inputs.length > 0 && done.length === 0) {
        run.nodes[next.id] = { status: "skipped" };
        return true;
    }
    var fed = done.length > 0 ? run.nodes[done[0].from.nodeId].full : null;
    var made = sample(next, fed, t);
    run.nodes[next.id] = { status: "running", type: made.type, full: made.full, preview: made.preview, startedAt: now() };
    return true;
}

function cancel() {
    var run = runs[0];
    if (!run || run.status !== "running")
        return;
    for (var id in run.nodes)
        if (run.nodes[id].status === "running")
            run.nodes[id].status = "cancelled";
    run.status = "cancelled";
    run.endedAt = now();
    plan = [];
}

// The node types grouped as the add menu groups them: `groups` names each
// category in order, with its title; a category it leaves out is not shown.
function catalogue(groups) {
    return groups.map(function (g) {
        return {
            category: g.category,
            title: g.title,
            nodes: NodeTypes.all.filter(function (n) { return n.category === g.category; })
                .map(function (n) { return { type: n.type, label: n.label, detail: n.description }; })
        };
    }).filter(function (g) { return g.nodes.length > 0; });
}
