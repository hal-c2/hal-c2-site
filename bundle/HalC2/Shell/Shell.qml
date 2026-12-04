pragma Singleton
import Ljos.Ui
import Ljos.Core
import "flows.ts" as Flows
import "demo.ts" as Demo
import "clock.js" as Time

// The site's stand-in for HAL-C2's Shell singleton: the state the
// controllers publish and the one door actions go through. The bricks in
// ../Bricks are HAL-C2's own, unchanged. `flows` answers from flows.ts,
// which does what the MC does to one flow held in the page; the rest is
// demo.ts's one project and its open thread, where the composer types,
// picks a model and sends, and the answer says nothing was sent.
Object {
    id: shell

    // What demo.ts says, in the reader's language.
    readonly property Demo.DemoWords demoWords: ({
            project: t`hal-c2`,
            boxSelect: t`Box select in the node editor`,
            glassEdge: t`Glass shell: hairline edge`,
            usageMeter: t`Codex usage meter`,
            scrollback: t`Terminal scrollback on reconnect`,
            flowsDocs: t`Docs for flows`,
            ask: t`Add box select to the node editor: drag on the canvas to select the nodes inside, shift adds to the selection. Keep undo working.`,
            read: t`Worked for 1m 52s`,
            edited: t`Edited`,
            ran: t`Ran the node editor's tests`,
            passed: t`Totals: 41 passed, 0 failed`,
            reply: t`Box select is in. Dragging on empty canvas draws a marquee and selects every node it touches; **Shift** adds to the selection and **Alt** takes away. The selection moves as one and a single undo puts it back.\n\nThe node editor's tests pass, with three new ones for the marquee.`,
            placeholder: t`Ask for follow-up changes`,
            thisComputer: t`This computer`,
            commit: t`Commit`,
            fullAccess: t`Full access`,
            fullAccessHint: t`The agent edits and runs commands without asking.`,
            supervised: t`Supervised`,
            supervisedHint: t`The agent asks before it edits or runs anything.`,
            effort: t`Effort`,
            low: t`Low`,
            medium: t`Medium`,
            high: t`High`,
            working: t`Working`,
            notSent: t`This is a preview on hal-c2.ai, so nothing was sent. Download HAL-C2 to run it with your own agents.`
        })

    // What the reader has done with the composer, and what they sent.
    property Demo.Chosen chosen: Demo.firstChosen
    property list<Demo.Row> rows: []
    readonly property string startedAt: Time.now()

    // Threads.timeline: the open thread's rows, as the TimelineModel has them.
    readonly property Object timeline: Object {
        readonly property string threadKey: "local:t1"
        readonly property int count: shell.rows.length
        readonly property string status: "live"
        readonly property string problem: ""
        readonly property bool working: false
        readonly property string workingSince: ""
        readonly property unknown contextWindow: ({ used: 38400, total: 272000 })
        readonly property bool hasEarlier: false
        readonly property bool loadingEarlier: false
        readonly property string latest: ""
        signal turnChanged()
        signal checkpointsChanged()
        function get(index: int): Demo.Row { return shell.rows[index]; }
        function workingLabel(): string { return shell.demoWords.working; }
        function timeTitle(rowId: string, entryId: string): string { return ""; }
        function loadEarlier(): void {}
        function toggle(rowId: string): void {}
        function indexOf(rowId: string): int { return shell.rows.findIndex(row => row.rowId === rowId); }
        function checkpointOf(rowId: string): unknown { return ({}); }
        function finishedRunOf(rowId: string): string { return ""; }
        function rewindPointOf(rowId: string): unknown { return ({}); }
        function subagentCard(rowId: string): unknown { return ({}); }
        function loadAttachment(id: string): void {}
    }

    // What flows.ts says, in the reader's language.
    readonly property Flows.Words words: ({
            name: t`Morning digest`,
            morning: t`Every morning`,
            agent: t`Summarise`,
            template: t`Summarise what merged in {{repo}} since yesterday, in five short bullets.`,
            digest: t`• Node editor: box select and undo\n• Glass shell: hairline edge\n• Codex: usage meter\n• Fixed: terminal scrollback on reconnect\n• Docs: flows`,
            byHand: t`Run by hand`,
            onTime: t`On time`,
            noType: t`That node type is not available.`,
            noNode: t`That node is not in this flow.`,
            noPort: t`That socket is not on the node.`,
            types: t`Those sockets carry different kinds of value.`,
            loop: t`That would make a loop.`,
            noValue: t`That run has no value there.`
        })

    // The MC's node types by category, for the page's catalogue.
    readonly property list<Flows.Catalogued> catalogue: Flows.catalogue([
            { category: "trigger", title: t`Triggers` },
            { category: "transform", title: t`Transform` },
            { category: "ai", title: t`AI` },
            { category: "read", title: t`Read` },
            { category: "effect", title: t`Effects` },
            { category: "control", title: t`Answers` }
        ])

    // Shell.state.flows, as FlowsController publishes it.
    property Flows.Published flows: Flows.unpublished
    // Shell.state, published as HAL-C2's controllers publish it: a value
    // set when what it is made of changes, not worked out at each read.
    // ShellBridge holds it key by key (a QQmlPropertyMap) and publishes a
    // key only when its value changed, so a flow's run, say, leaves the
    // sidebar's projects as they were: the scope menu's Instantiator keeps
    // its rows. Demo.published does the same with the one value.
    property Flows.State state: shell.made()
    function made(): Flows.State {
        return Object.assign(Demo.state(demoWords, startedAt, chosen), { flows: flows });
    }
    function publish(): void { state = Demo.published(state, made()); }
    onChosenChanged: publish()
    onFlowsChanged: publish()
    onDemoWordsChanged: publish()
    // Each action sent, newest last, for the page to show.
    property list<Flows.Sent> sent: []

    // Whether the flow is laid out for a phone.
    property bool narrow: false

    function reset(forPhone: bool): void {
        player.stop();
        narrow = forPhone;
        Flows.seed(words, narrow, Time.now());
        flows = Flows.publish();
        sent = [];
    }

    signal actionRequested(string action, unknown payload)
    signal windowCommandRequested(string command)

    function choose(change: unknown): void {
        chosen = Object.assign({}, chosen, change);
    }

    function dispatch(action: string, payload: unknown): void {
        sent = sent.concat([{ action: action, payload: payload }]).slice(-6);
        actionRequested(action, payload);
        if (action === "composer.text.set") {
            choose({ text: String(payload.text ?? "") });
            return;
        } else if (action === "composer.submit") {
            const text = String(payload.text ?? "").trim();
            if (text.length > 0)
                rows = rows.concat(Demo.exchange(demoWords, text, Time.now(), rows.length, Demo.modelName(chosen.instanceId, chosen.model)));
            choose({ text: "" });
            return;
        } else if (action === "composer.model.select") {
            choose({ instanceId: String(payload.instanceId), model: String(payload.model) });
            return;
        } else if (action === "composer.option.set" && payload.id === "effort") {
            choose({ effort: String(payload.value) });
            return;
        } else if (action === "composer.runtimeMode.set") {
            choose({ runtimeMode: String(payload.mode) });
            return;
        }
        if (action === "flow.runNow") {
            Flows.cancel(Time.now());
            Flows.start(words, Time.now());
            player.restart();
        } else if (action === "flow.run.cancel") {
            Flows.cancel(Time.now());
            player.stop();
        } else if (!Flows.dispatch(action, payload, words, Time.now())) {
            return;
        }
        flows = Flows.publish();
    }

    readonly property bool running: flows.run !== undefined && flows.run.status === "running"

    property Timer player: Timer {
        interval: 420
        repeat: true
        onTriggered: {
            if (!Flows.step(shell.words, Time.now()))
                stop();
            shell.flows = Flows.publish();
        }
    }

    // What the bricks ask of the app itself: the page has no files, no
    // clipboard of its own and no other apps.
    property string clipboard: ""
    readonly property bool localFolderImportEnabled: false
    function windowCommand(command: string): void { windowCommandRequested(command); }
    function openExternal(url: string): void { App.openUrlExternally(url); }
    function openWebLink(url: string): bool { App.openUrlExternally(url); return true; }
    function openApp(id: string): void {}
    function localDirectoryPath(url: string): string { return String(url).replace(/^file:\/\//, ""); }
    function readImageFiles(urls: unknown): list<unknown> { return []; }
    function readAttachmentFiles(urls: unknown): list<unknown> { return []; }
    function directoryPaths(urls: unknown): list<string> { return []; }
    function clipboardFiles(): list<unknown> { return []; }
    function clipboardText(): string { return clipboard; }
    function setClipboardText(text: string): void { clipboard = text; }
    function pasteAttaches(text: string, promptLength: int): bool { return false; }

    Component.onCompleted: {
        reset(false);
        rows = Demo.timeline(demoWords, startedAt, Demo.modelName(chosen.instanceId, chosen.model));
        Threads.activeThread = "local:t1";
        Threads.timeline = timeline;
        // No agents are running and no device is attached in the preview.
        Panel.agents = ({ liveAgentCount: 0, agents: [] });
    }
}
