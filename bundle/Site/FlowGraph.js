.pragma library

// Pure graph data, geometry, bezier math, validation and run simulation for
// the interactive mini node editor on /flows/. Node specs mirror HAL-C2's
// built-in flow nodes (apps/server-ex/lib/hal_c2/flows/nodes/*.ex).

var WORLD_W = 816;
var WORLD_H = 336;

var NODE_W = 168;
var HEADER_H = 26;
var META_H = 22;
var ROW_H = 21;
var PAD_Y = 6;
var RUN_H = 24;
var SOCKET_R = 5;

var SPECS = {
    "trigger.schedule": {
        type: "trigger.schedule",
        label: "On a schedule",
        category: "trigger",
        role: "source",
        description: "Starts the flow every so many minutes, or at a local time of day, while it is on.",
        inputs: [],
        outputs: [{ id: "event", label: "Event", type: "event" }]
    },
    "trigger.manual": {
        type: "trigger.manual",
        label: "Run by hand",
        category: "trigger",
        role: "source",
        description: "Starts the flow when you run it.",
        inputs: [],
        outputs: [{ id: "event", label: "Event", type: "event" }]
    },
    "trigger.slack": {
        type: "trigger.slack",
        label: "Slack mention",
        category: "trigger",
        role: "source",
        description: "Starts the flow when someone mentions the bot in Slack.",
        inputs: [],
        outputs: [
            { id: "message", label: "Message", type: "slackMessage" },
            { id: "text", label: "Text", type: "text" }
        ]
    },
    "trigger.mcpTool": {
        type: "trigger.mcpTool",
        label: "Tool for agents",
        category: "trigger",
        role: "source",
        description: "Offers agents a tool; a call starts the flow with its arguments.",
        inputs: [],
        outputs: [{ id: "arguments", label: "Arguments", type: "json" }]
    },
    "text.template": {
        type: "text.template",
        label: "Template",
        category: "transform",
        role: "step",
        description: "Writes text, filling in {{names}} from its variables.",
        inputs: [{ id: "variables", label: "Variables", type: "any", optional: true }],
        outputs: [{ id: "text", label: "Text", type: "text" }]
    },
    "agent.run": {
        type: "agent.run",
        label: "Agent",
        category: "ai",
        role: "step",
        description: "Starts a thread with the prompt and passes on the agent's answer.",
        inputs: [{ id: "prompt", label: "Prompt", type: "text" }],
        outputs: [
            { id: "text", label: "Answer", type: "text" },
            { id: "thread", label: "Thread", type: "thread" }
        ]
    },
    "agent.send": {
        type: "agent.send",
        label: "Send a prompt",
        category: "ai",
        role: "step",
        description: "Sends the prompt into a thread, or starts a thread with it, and passes the thread on.",
        inputs: [
            { id: "event", label: "Event", type: "event", optional: true },
            { id: "prompt", label: "Prompt", type: "text", optional: true }
        ],
        outputs: [
            { id: "thread", label: "Thread", type: "thread" },
            { id: "text", label: "Sent", type: "text" }
        ]
    },
    "image.generate": {
        type: "image.generate",
        label: "Make an image",
        category: "ai",
        role: "step",
        description: "Makes an image from the prompt and keeps it in a Space.",
        inputs: [{ id: "prompt", label: "Prompt", type: "text" }],
        outputs: [{ id: "image", label: "Image", type: "image" }]
    },
    "state.read": {
        type: "state.read",
        label: "Read state",
        category: "read",
        role: "step",
        description: "Reads a value the flow kept from an earlier run.",
        inputs: [],
        outputs: [{ id: "value", label: "Value", type: "any" }]
    },
    "setting": {
        type: "setting",
        label: "Setting",
        category: "read",
        role: "step",
        description: "Reads one of the settings of the plugin that ships the flow.",
        inputs: [],
        outputs: [{ id: "value", label: "Value", type: "any" }]
    },
    "aws.billing": {
        type: "aws.billing",
        label: "AWS Cost Explorer",
        category: "read",
        role: "step",
        description: "Reads AWS billing and cost data through read-only connections.",
        inputs: [{ id: "requests", label: "Requests", type: "list" }],
        outputs: [
            { id: "answers", label: "Answers", type: "json" },
            { id: "identities", label: "Identities", type: "json" }
        ]
    },
    "page.write": {
        type: "page.write",
        label: "Write a page",
        category: "effect",
        role: "sink",
        description: "Writes the text into a Space page.",
        inputs: [
            { id: "text", label: "Text", type: "text" },
            { id: "page", label: "Page", type: "page", optional: true }
        ],
        outputs: []
    },
    "slack.post": {
        type: "slack.post",
        label: "Post to Slack",
        category: "effect",
        role: "sink",
        description: "Posts the text to a Slack channel.",
        inputs: [{ id: "text", label: "Text", type: "text" }],
        outputs: []
    },
    "state.write": {
        type: "state.write",
        label: "Write state",
        category: "effect",
        role: "sink",
        description: "Keeps a value for the flow's later runs.",
        inputs: [{ id: "value", label: "Value", type: "any" }],
        outputs: []
    },
    "topic.publish": {
        type: "topic.publish",
        label: "Publish",
        category: "effect",
        role: "sink",
        description: "Publishes the value on a topic clients watch.",
        inputs: [{ id: "value", label: "Value", type: "any" }],
        outputs: []
    },
    "tool.answer": {
        type: "tool.answer",
        label: "Tool answer",
        category: "control",
        role: "sink",
        description: "Answers the agent that called the flow's tool.",
        inputs: [{ id: "value", label: "Answer", type: "any" }],
        outputs: []
    }
};

var ADD_PALETTE = [
    "trigger.manual",
    "state.read",
    "image.generate",
    "topic.publish"
];

function specOf(type) {
    return SPECS[type] || {
        type: type,
        label: type,
        category: "transform",
        role: "step",
        description: "",
        inputs: [],
        outputs: []
    };
}

function initialNodes() {
    return [
        {
            id: "n1",
            type: "trigger.schedule",
            x: 16,
            y: 102,
            meta: "weekdays 09:00",
            chip: ""
        },
        {
            id: "n2",
            type: "text.template",
            x: 222,
            y: 90,
            meta: "Summarise yesterday's PRs in {{repo}}",
            chip: ""
        },
        {
            id: "n3",
            type: "agent.run",
            x: 428,
            y: 78,
            meta: "PR digest thread",
            chip: "Codex"
        },
        {
            id: "n4",
            type: "page.write",
            x: 634,
            y: 22,
            meta: "Daily PR digest",
            chip: ""
        },
        {
            id: "n5",
            type: "slack.post",
            x: 634,
            y: 196,
            meta: "#eng-daily",
            chip: ""
        }
    ];
}

function initialEdges() {
    return [
        { id: "e1", fromNode: "n1", fromPort: "event", toNode: "n2", toPort: "variables" },
        { id: "e2", fromNode: "n2", fromPort: "text", toNode: "n3", toPort: "prompt" },
        { id: "e3", fromNode: "n3", fromPort: "text", toNode: "n4", toPort: "text" },
        { id: "e4", fromNode: "n3", fromPort: "text", toNode: "n5", toPort: "text" }
    ];
}

function defaultMeta(type) {
    switch (type) {
    case "trigger.manual": return "Run now";
    case "state.read": return "key: last_sha";
    case "image.generate": return "Space: releases";
    case "topic.publish": return "topic: digest.ready";
    default: return "";
    }
}

function nodeById(nodes, id) {
    for (var i = 0; i < nodes.length; i++) {
        if (nodes[i].id === id)
            return nodes[i];
    }
    return null;
}

function hasMeta(node) {
    return Boolean(node && ((node.meta && node.meta.length > 0) || (node.chip && node.chip.length > 0)));
}

function nodeHeight(node, showRun) {
    var spec = specOf(node.type);
    var rows = spec.outputs.length + spec.inputs.length;
    var h = HEADER_H + (hasMeta(node) ? META_H : 0) + PAD_Y * 2 + rows * ROW_H;
    if (showRun)
        h += RUN_H;
    return h;
}

function socketOffsetY(node, side, portId) {
    var spec = specOf(node.type);
    var top = HEADER_H + (hasMeta(node) ? META_H : 0) + PAD_Y;
    if (side === "out") {
        for (var i = 0; i < spec.outputs.length; i++) {
            if (spec.outputs[i].id === portId)
                return top + i * ROW_H + ROW_H / 2;
        }
    } else {
        for (var j = 0; j < spec.inputs.length; j++) {
            if (spec.inputs[j].id === portId)
                return top + (spec.outputs.length + j) * ROW_H + ROW_H / 2;
        }
    }
    return top + ROW_H / 2;
}

function socketPos(node, side, portId) {
    return {
        x: node.x + (side === "out" ? NODE_W : 0),
        y: node.y + socketOffsetY(node, side, portId)
    };
}

function portSpec(type, side, portId) {
    var spec = specOf(type);
    var list = side === "out" ? spec.outputs : spec.inputs;
    for (var i = 0; i < list.length; i++) {
        if (list[i].id === portId)
            return list[i];
    }
    return null;
}

function wireCurve(a, b) {
    var d = Math.max(36, Math.abs(b.x - a.x) * 0.5);
    return {
        sx: a.x,
        sy: a.y,
        c1x: a.x + d,
        c1y: a.y,
        c2x: b.x - d,
        c2y: b.y,
        ex: b.x,
        ey: b.y
    };
}

function edgeCurve(edge, nodes) {
    var fromNode = nodeById(nodes, edge.fromNode);
    var toNode = nodeById(nodes, edge.toNode);
    if (!fromNode || !toNode)
        return { sx: 0, sy: 0, c1x: 0, c1y: 0, c2x: 0, c2y: 0, ex: 0, ey: 0 };
    return wireCurve(
        socketPos(fromNode, "out", edge.fromPort),
        socketPos(toNode, "in", edge.toPort)
    );
}

function cubicPoint(c, t) {
    var u = 1 - t;
    var u2 = u * u;
    var t2 = t * t;
    return {
        x: u2 * u * c.sx + 3 * u2 * t * c.c1x + 3 * u * t2 * c.c2x + t2 * t * c.ex,
        y: u2 * u * c.sy + 3 * u2 * t * c.c1y + 3 * u * t2 * c.c2y + t2 * t * c.ey
    };
}

function segmentDistance(px, py, ax, ay, bx, by) {
    var dx = bx - ax;
    var dy = by - ay;
    var len2 = dx * dx + dy * dy;
    var t = len2 > 0 ? ((px - ax) * dx + (py - ay) * dy) / len2 : 0;
    t = Math.max(0, Math.min(1, t));
    var cx = ax + t * dx;
    var cy = ay + t * dy;
    var ex = px - cx;
    var ey = py - cy;
    return Math.sqrt(ex * ex + ey * ey);
}

function hitEdge(edges, nodes, x, y, threshold) {
    var limit = threshold || 10;
    var best = null;
    var bestDist = limit;
    for (var i = 0; i < edges.length; i++) {
        var c = edgeCurve(edges[i], nodes);
        var prev = { x: c.sx, y: c.sy };
        for (var s = 1; s <= 16; s++) {
            var next = cubicPoint(c, s / 16);
            var dist = segmentDistance(x, y, prev.x, prev.y, next.x, next.y);
            if (dist < bestDist) {
                bestDist = dist;
                best = edges[i];
            }
            prev = next;
        }
    }
    return best;
}

function hitSocket(nodes, x, y, sideFilter, radius) {
    var r = radius || 13;
    var r2 = r * r;
    var best = null;
    var bestD2 = r2;
    for (var i = nodes.length - 1; i >= 0; i--) {
        var node = nodes[i];
        var spec = specOf(node.type);
        var sides = sideFilter ? [sideFilter] : ["out", "in"];
        for (var si = 0; si < sides.length; si++) {
            var side = sides[si];
            var ports = side === "out" ? spec.outputs : spec.inputs;
            for (var pi = 0; pi < ports.length; pi++) {
                var pos = socketPos(node, side, ports[pi].id);
                var dx = x - pos.x;
                var dy = y - pos.y;
                var d2 = dx * dx + dy * dy;
                if (d2 <= bestD2) {
                    bestD2 = d2;
                    best = {
                        nodeId: node.id,
                        side: side,
                        portId: ports[pi].id,
                        portType: ports[pi].type,
                        portLabel: ports[pi].label,
                        x: pos.x,
                        y: pos.y
                    };
                }
            }
        }
    }
    return best;
}

function hitNode(nodes, x, y, runNodes) {
    for (var i = nodes.length - 1; i >= 0; i--) {
        var node = nodes[i];
        var showRun = Boolean(runNodes && runNodes[node.id]);
        var h = nodeHeight(node, showRun);
        if (x >= node.x && x <= node.x + NODE_W && y >= node.y && y <= node.y + h)
            return node;
    }
    return null;
}

function portsCompatible(fromType, toType) {
    return fromType === toType || fromType === "any" || toType === "any";
}

function createsCycle(edges, fromNodeId, toNodeId) {
    if (fromNodeId === toNodeId)
        return true;
    var visited = {};
    var queue = [toNodeId];
    visited[toNodeId] = true;
    while (queue.length > 0) {
        var current = queue.shift();
        for (var i = 0; i < edges.length; i++) {
            if (edges[i].fromNode === current) {
                var next = edges[i].toNode;
                if (next === fromNodeId)
                    return true;
                if (!visited[next]) {
                    visited[next] = true;
                    queue.push(next);
                }
            }
        }
    }
    return false;
}

function validateWire(nodes, edges, fromNodeId, fromPortId, toNodeId, toPortId, ignoreEdgeId) {
    var fromNode = nodeById(nodes, fromNodeId);
    var toNode = nodeById(nodes, toNodeId);
    if (!fromNode || !toNode)
        return { ok: false, reason: "Missing node" };
    var fromPort = portSpec(fromNode.type, "out", fromPortId);
    var toPort = portSpec(toNode.type, "in", toPortId);
    if (!fromPort || !toPort)
        return { ok: false, reason: "Missing port" };
    if (!portsCompatible(fromPort.type, toPort.type))
        return { ok: false, reason: "Ports must match (" + fromPort.type + " \u2192 " + toPort.type + ")" };
    var remaining = [];
    for (var i = 0; i < edges.length; i++) {
        var e = edges[i];
        if (e.id === ignoreEdgeId)
            continue;
        if (e.toNode === toNodeId && e.toPort === toPortId)
            continue;
        remaining.push(e);
    }
    if (createsCycle(remaining, fromNodeId, toNodeId))
        return { ok: false, reason: "No loops \u2014 flows run in one direction" };
    return { ok: true, reason: "" };
}

function topoOrder(nodes, edges) {
    var byId = {};
    var indeg = {};
    var out = {};
    for (var i = 0; i < nodes.length; i++) {
        var id = nodes[i].id;
        byId[id] = nodes[i];
        indeg[id] = 0;
        out[id] = [];
    }
    for (var j = 0; j < edges.length; j++) {
        var e = edges[j];
        if (byId[e.fromNode] && byId[e.toNode]) {
            out[e.fromNode].push(e.toNode);
            indeg[e.toNode] += 1;
        }
    }
    var ready = [];
    for (var k = 0; k < nodes.length; k++) {
        if (indeg[nodes[k].id] === 0)
            ready.push(nodes[k].id);
    }
    function compare(a, b) {
        var na = byId[a];
        var nb = byId[b];
        if (na.x !== nb.x)
            return na.x - nb.x;
        return na.y - nb.y;
    }
    ready.sort(compare);
    var order = [];
    while (ready.length > 0) {
        var cur = ready.shift();
        order.push(cur);
        var nexts = out[cur];
        for (var m = 0; m < nexts.length; m++) {
            var n = nexts[m];
            indeg[n] -= 1;
            if (indeg[n] === 0) {
                ready.push(n);
                ready.sort(compare);
            }
        }
    }
    return order;
}

function incomingEdges(edges, nodeId) {
    var list = [];
    for (var i = 0; i < edges.length; i++) {
        if (edges[i].toNode === nodeId)
            list.push(edges[i]);
    }
    return list;
}

function runSummary(node) {
    switch (node.type) {
    case "trigger.schedule":
        return "Fired at 09:00";
    case "trigger.manual":
        return "Started by hand";
    case "text.template":
        return "Filled repo = hal-c2";
    case "agent.run":
        return "Codex: 6 bullet points";
    case "page.write":
        return "Updated Daily PR digest";
    case "slack.post":
        return "Posted to #eng-daily";
    case "state.read":
        return "Loaded last_sha = 9f4c2a1";
    case "image.generate":
        return "Saved cover.png to Space";
    case "topic.publish":
        return "Published on digest.ready";
    default:
        return "Completed";
    }
}

function runLogLine(node) {
    var spec = specOf(node.type);
    if (node.type === "agent.run" && node.chip)
        return spec.label + " \u00b7 " + node.chip + ": wrote 6 bullet points";
    return spec.label + " \u00b7 " + runSummary(node);
}

function pickDropPosition(nodes, index) {
    var candidates = [
        { x: 24, y: 224 },
        { x: 226, y: 224 },
        { x: 432, y: 228 },
        { x: 224, y: 18 },
        { x: 430, y: 18 }
    ];
    for (var i = 0; i < candidates.length; i++) {
        var c = candidates[(index + i) % candidates.length];
        var free = true;
        for (var j = 0; j < nodes.length; j++) {
            if (Math.abs(nodes[j].x - c.x) < 110 && Math.abs(nodes[j].y - c.y) < 70) {
                free = false;
                break;
            }
        }
        if (free)
            return c;
    }
    return {
        x: 32 + ((index * 36) % 420),
        y: 36 + ((index * 28) % 180)
    };
}

function categoryName(category) {
    switch (category) {
    case "trigger": return "Trigger";
    case "transform": return "Transform";
    case "ai": return "AI";
    case "read": return "Read";
    case "effect": return "Effect";
    case "control": return "Control";
    default: return category;
    }
}

var CATALOGUE = [
    {
        category: "trigger",
        title: "Triggers",
        nodes: [
            { type: "trigger.manual", label: "Run by hand", detail: "Start a run whenever you ask." },
            { type: "trigger.schedule", label: "On a schedule", detail: "Every N minutes or at a local time on chosen weekdays." },
            { type: "trigger.slack", label: "Slack mention", detail: "Hear mentions of the bot in one channel or all." },
            { type: "trigger.mcpTool", label: "Tool for agents", detail: "Expose the flow as an MCP tool any agent can call." }
        ]
    },
    {
        category: "transform",
        title: "Transform",
        nodes: [
            { type: "text.template", label: "Template", detail: "Fill {{names}} and {{a.b}} from incoming variables." }
        ]
    },
    {
        category: "ai",
        title: "AI",
        nodes: [
            { type: "agent.run", label: "Agent", detail: "Start a thread, wait for the turn, and pass on the answer." },
            { type: "agent.send", label: "Send a prompt", detail: "Queue a prompt in a thread or open a new one." },
            { type: "image.generate", label: "Make an image", detail: "Generate an image from a prompt into a Space." }
        ]
    },
    {
        category: "read",
        title: "Read",
        nodes: [
            { type: "state.read", label: "Read state", detail: "Load a value kept by an earlier run." },
            { type: "setting", label: "Setting", detail: "Read a plugin setting without baking secrets into the graph." },
            { type: "aws.billing", label: "AWS Cost Explorer", detail: "Query AWS billing through read-only connections." }
        ]
    },
    {
        category: "effect",
        title: "Effects",
        nodes: [
            { type: "page.write", label: "Write a page", detail: "Update the generated section of a Space page." },
            { type: "slack.post", label: "Post to Slack", detail: "Post text to a Slack channel as the bot." },
            { type: "state.write", label: "Write state", detail: "Save a value in the flow's own file for later runs." },
            { type: "topic.publish", label: "Publish", detail: "Publish a value on a topic clients and plugins watch." },
            { type: "tool.answer", label: "Tool answer", detail: "Return a value to the agent that called Tool for agents." }
        ]
    }
];
