// The site's stand-in for what HAL-C2's controllers publish as Shell.state,
// for the real DefaultShell (and the example shells) in the page's window:
// one project, a few threads, and the open one's conversation. The shapes
// are the controllers' own (apps/desktop-ljos/shell/src/controllers); only
// what is in them is made up. Nothing here talks to an MC: an action sent
// through Shell.dispatch is shown, not done (Shell.qml).

// What the page says, in the reader's language (Shell.qml `demoWords`).
export interface DemoWords {
    readonly project: string
    readonly boxSelect: string
    readonly glassEdge: string
    readonly usageMeter: string
    readonly scrollback: string
    readonly flowsDocs: string
    readonly ask: string
    readonly read: string
    readonly edited: string
    readonly ran: string
    readonly passed: string
    readonly reply: string
    readonly placeholder: string
    readonly thisComputer: string
    readonly commit: string
    readonly fullAccess: string
    readonly fullAccessHint: string
    readonly supervised: string
    readonly supervisedHint: string
    readonly effort: string
    readonly low: string
    readonly medium: string
    readonly high: string
    readonly working: string
    readonly notSent: string
}

export type Slice = { readonly [key: string]: unknown }

// A row of the open thread's timeline, with every role the Timeline reads.
export type Row = Slice

const PROJECT = "local:p1"
const OPEN = "local:t1"
const BRANCH = "node-editor/box-select"

// Minutes before `now`, in ISO 8601.
const ago = (now: string, minutes: number): string => new Date(Date.parse(now) - minutes * 60000).toISOString()

function thread(key: string, title: string, status: string, statusLabel: string, at: string, branch: string, extra: Slice = {}): Slice {
    return {
        key: key,
        threadId: key.slice("local:".length),
        environmentId: "local",
        projectKey: PROJECT,
        title: title,
        status: status,
        statusLabel: statusLabel,
        unread: false,
        branch: branch,
        createdAt: at,
        latestUserMessageAt: at,
        updatedAt: at,
        timeAt: at,
        pinned: false,
        snoozedUntil: null,
        wakeLabel: "",
        wakeDescription: "",
        workingLabel: "",
        selected: false,
        jumpLabel: "",
        preview: { project: "hal-c2", branch: branch, activity: "" },
        wokeAt: null,
        offline: false,
        unsentDraft: false,
        movingTo: null,
        canSettle: true,
        canSnooze: true,
        plugin: null,
        ...extra
    }
}

function sidebar(t: DemoWords, now: string): Slice {
    const open = thread(OPEN, t.boxSelect, "ready", "", ago(now, 2), BRANCH, { selected: true })
    const glass = thread("local:t2", t.glassEdge, "working", t.working, ago(now, 3), "shells/glass-edge", { workingLabel: "3m" })
    const usage = thread("local:t3", t.usageMeter, "ready", "", ago(now, 40), "codex/usage-meter", { unread: true })
    const scroll = thread("local:t4", t.scrollback, "settled", "", ago(now, 60 * 26), "terminal/scrollback")
    const docs = thread("local:t5", t.flowsDocs, "settled", "", ago(now, 60 * 50), "docs/flows")
    return {
        localEnvironmentId: "local",
        localProjects: [],
        localFolders: [],
        projects: [
            {
                key: PROJECT,
                displayName: t.project,
                environmentId: "local",
                projectId: "p1",
                workspaceRoot: "~/dev/hal-c2",
                memberKeys: [PROJECT],
                threadCount: 5,
                status: "ready"
            }
        ],
        scopeProjectKey: null,
        mode: "inbox",
        tree: [],
        pinned: [],
        active: [open, usage],
        working: [glass],
        workingShelf: true,
        snoozed: [],
        settled: [scroll, docs],
        settledTotal: 2,
        settledPage: 20,
        drafts: [],
        activeThreadKey: OPEN,
        activeDraftId: null,
        selectedKeys: []
    }
}

// The models of each provider the picker offers.
function model(slug: string, name: string, shortName: string, hasEffort: boolean): Slice {
    return {
        slug: slug,
        name: name,
        shortName: shortName,
        subProvider: "",
        isFavorite: false,
        isCustom: false,
        isNew: false,
        isLegacy: false,
        isUnavailable: false,
        hasEffort: hasEffort,
        disabledReason: ""
    }
}

function instance(instanceId: string, driverKind: string, displayName: string, accentColor: string, initials: string, models: readonly Slice[]): Slice {
    return {
        instanceId: instanceId,
        driverKind: driverKind,
        displayName: displayName,
        accentColor: accentColor,
        iconUrl: "",
        initials: initials,
        showBadge: false,
        status: "ready",
        canSetUp: false,
        isAvailable: true,
        unavailableReason: "",
        models: models
    }
}

const INSTANCES: readonly Slice[] = [
    instance("codex", "codex", "Codex", "#10a37f", "CX", [model("gpt-5-codex", "GPT-5 Codex", "GPT-5 Codex", true), model("gpt-5", "GPT-5", "GPT-5", true)]),
    instance("claude", "claudeAgent", "Claude", "#d97757", "CL", [
        model("claude-opus-5-5", "Claude Opus 5.5", "Opus 5.5", true),
        model("claude-sonnet-5-5", "Claude Sonnet 5.5", "Sonnet 5.5", true)
    ]),
    instance("cursor", "cursor", "Cursor", "#6b7280", "CU", [model("auto", "Auto", "Auto", false)]),
    instance("grok", "grok", "Grok Build", "#111827", "GR", [model("grok-code", "Grok Code", "Grok Code", false)])
]

function modelPicker(): Slice {
    return {
        instances: INSTANCES,
        locked: false,
        noProvider: null,
        favorites: [],
        supportsMultiple: false,
        multiple: null,
        shortcut: "",
        previousProvider: null,
        nextProvider: null,
        jump: [null, null, null, null, null, null, null, null, null]
    }
}

// What the reader has done with the composer: what is typed, and what is
// chosen (Shell.qml keeps it, from what the composer dispatches).
export interface Chosen {
    readonly text: string
    readonly instanceId: string
    readonly model: string
    readonly effort: string
    readonly runtimeMode: string
}

export const firstChosen: Chosen = { text: "", instanceId: "codex", model: "gpt-5-codex", effort: "medium", runtimeMode: "full-access" }

// The name the picker gives a provider's model.
export function modelName(instanceId: string, slug: string): string {
    const models = (INSTANCES.find((one) => one.instanceId === instanceId)?.models ?? []) as readonly Slice[]
    return String(models.find((one) => one.slug === slug)?.name ?? slug)
}

// The composer for the open thread.
export function composer(t: DemoWords, chosen: Chosen): Slice {
    const text = chosen.text
    return {
        target: OPEN,
        routeKind: "server",
        showContextStrip: false,
        edit: null,
        text: text,
        cursor: text.length,
        triggerKind: null,
        suggestions: [],
        suggestionsEmptyText: "",
        attachments: [],
        terminalContexts: [],
        reviewComments: [],
        citations: [],
        placeholder: t.placeholder,
        editorDisabled: false,
        canSend: text.trim().length > 0,
        sendDisabledReason: "",
        isRunning: false,
        followUpBehavior: "steer",
        effortDisplay: "label",
        enterIntents: { singleLine: { "": "foreground" }, multiline: { "": "foreground" } },
        isSendBusy: false,
        isConnecting: false,
        pendingApprovalCount: 0,
        pendingUserInputCount: 0,
        showPlanFollowUpPrompt: false,
        planAction: null,
        selectedInstanceId: chosen.instanceId,
        selectedModel: chosen.model,
        options: [
            {
                id: "effort",
                label: t.effort,
                type: "select",
                value: chosen.effort,
                effort: true,
                choices: [
                    { id: "low", label: t.low },
                    { id: "medium", label: t.medium },
                    { id: "high", label: t.high }
                ]
            }
        ],
        runtimeMode: chosen.runtimeMode,
        defaultRuntimeMode: "full-access",
        runtimeModes: [
            { value: "full-access", label: t.fullAccess, description: t.fullAccessHint },
            { value: "approval-required", label: t.supervised, description: t.supervisedHint }
        ],
        interactionMode: "default",
        showInteractionModeToggle: false,
        usageLimits: null,
        editingQueuedRunId: null
    }
}

function workspace(t: DemoWords): Slice {
    return {
        threadKey: OPEN,
        projectTitle: t.project,
        projectRoot: "~/dev/hal-c2",
        projectTrusted: true,
        threadTitle: t.boxSelect,
        isDraft: false,
        envMode: "worktree",
        envModeLabel: "Worktree",
        currentWorkspaceLabel: BRANCH,
        envModeHint: "",
        envModeChangeable: false,
        startFromOrigin: false,
        branch: BRANCH,
        worktreePath: "~/.local/share/hal-c2/worktrees/hal-c2/box-select",
        git: { isRepo: true, hasWorkingTreeChanges: true, aheadCount: 1, behindCount: 0, hasUpstream: true, pullRequest: null },
        canOpenPullRequest: true,
        preferredEditorId: "vscode",
        editors: [{ id: "vscode", label: "VS Code" }],
        openOverSsh: false,
        noSshRoute: false,
        revealLabel: "",
        scripts: [],
        preferredScriptId: null,
        environments: [{ environmentId: "local", key: "local", label: t.thisComputer, current: true }],
        environmentShown: false,
        activeEnvironmentId: "local",
        offline: false,
        environmentChangeable: false,
        renameRequestId: 0,
        branchQuery: "",
        branches: [],
        branchesTotal: 0,
        branchesLoading: false,
        branchSwitchPending: false,
        branchChangeable: true,
        previousWorktree: null
    }
}

const CHANGED = [
    { path: "packages/qml/bricks/NodeEditor.qml", insertions: 84, deletions: 12 },
    { path: "packages/qml/bricks/js/selection.js", insertions: 41, deletions: 0 },
    { path: "apps/mobile-qt/tests/tst_NodeEditor.qml", insertions: 37, deletions: 2 }
]

function git(t: DemoWords): Slice {
    return {
        available: true,
        isRepo: true,
        busy: false,
        initPending: false,
        quickAction: { label: t.commit, disabledReason: "", kind: "run_action" },
        menu: [{ id: "commit", label: t.commit, disabledReason: "" }],
        canPublish: false,
        hints: [],
        branch: BRANCH,
        isDefaultRef: false,
        files: CHANGED,
        pendingDefaultBranch: null,
        publishing: null,
        progress: null
    }
}

function panel(): Slice {
    return {
        threadKey: OPEN,
        isOpen: false,
        transitionMs: 180,
        activeId: null,
        floatingDevice: null,
        tabs: [],
        width: 540,
        stage: { tabs: [], panes: [], layout: "single", focusedPane: 0, focus: false, chatWidth: 0 },
        shownTabs: [],
        detailsOpen: false,
        details: null,
        spaceProjectId: null,
        onWorktree: true,
        canAdd: {},
        addReasons: {}
    }
}

// Whether two published values are the same value, as QVariant's == has
// them: lists and maps by what is in them.
export function same(one: unknown, other: unknown): boolean {
    if (one === other)
        return true;
    if (Array.isArray(one) || Array.isArray(other)) {
        if (!Array.isArray(one) || !Array.isArray(other) || one.length !== other.length)
            return false;
        return one.every((value, index) => same(value, other[index]));
    }
    if (one === null || other === null || typeof one !== "object" || typeof other !== "object")
        return false;
    const held = one as Slice;
    const given = other as Slice;
    const keys = Object.keys(held);
    return keys.length === Object.keys(given).length && keys.every(key => key in given && same(held[key], given[key]));
}

// Shell.state once `next` is published over `held`, as ShellBridge::publish
// does it, key by key: a key whose value is the same as before is not
// published again, and keeps the value it has, so nothing that reads it
// is told of a change. `held` itself when no key changed.
export function published<T extends Slice>(held: T, next: T): T {
    let changed = Object.keys(held).length !== Object.keys(next).length;
    const kept: { [key: string]: unknown } = {};
    for (const key of Object.keys(next)) {
        if (key in held && same(held[key], next[key])) {
            kept[key] = held[key];
        } else {
            kept[key] = next[key];
            changed = true;
        }
    }
    return changed ? kept as T : held;
}

// Shell.state, as the controllers publish it for the open thread.
export function state(t: DemoWords, now: string, chosen: Chosen): Slice {
    return {
        layout: { sidebarCollapsed: false, sidebarWidth: 256, sidebarMode: "full", sidebarOverlay: false, contentMinimumWidth: 480, zoom: 1 },
        route: {
            kind: "thread",
            threadKey: OPEN,
            draftId: null,
            projectKey: PROJECT,
            section: null,
            title: t.boxSelect,
            tab: "threads",
            plugin: null,
            canGoBack: false,
            target: null,
            targetSeq: 0,
            search: "",
            searchSeq: 0
        },
        stage: { label: "", artwork: null, pill: null },
        connection: {
            phase: "connected",
            state: "ready",
            status: "Connected",
            title: "",
            detail: "",
            settling: false,
            traceId: "",
            canRetry: false,
            needsPairing: false,
            pairing: false,
            pairingError: "",
            versionWarning: null
        },
        onboarding: { gate: "app", recovery: null },
        sidebar: sidebar(t, now),
        workspace: workspace(t),
        git: git(t),
        composer: composer(t, chosen),
        modelPicker: modelPicker(),
        turn: {
            threadKey: OPEN,
            kind: "thread",
            running: false,
            approvals: [],
            questions: [],
            plan: null,
            tasks: null,
            queue: [],
            waiting: [],
            queueHeld: false,
            queueResuming: false,
            queueBusy: false,
            queueEditBlocked: ""
        },
        panel: panel(),
        toasts: { items: [], expanded: false },
        noticeStack: { front: "", behind: 0, expanded: false, order: [] },
        folders: { open: false },
        composerStash: { entries: [], open: false, shortcut: "" },
        backendError: "",
        mcPlugins: { environments: [], pages: [], threadKinds: {}, slots: [] },
        plugins: [],
        projectIcons: { [PROJECT]: { kind: "monogram", tint: "#6366f1", text: "H" } },
        environmentIcons: {},
        space: null,
        threadComputer: null,
        menu: null,
        confirmation: null,
        quitHint: null,
        attachmentViewer: null,
        customSnooze: null,
        desktopUpdate: null,
        limitRecovery: null,
        lineage: null,
        planSave: null,
        projectActions: null,
        projectIconPicker: null,
        projectRemoval: null,
        projectRename: null,
        providerNotice: null,
        providerUpdates: null,
        pullRequestThread: null,
        rewind: null,
        serverUpdates: null,
        threadError: null,
        threadNotice: null,
        worktreeSetup: null
    }
}

// A timeline row with every role the Timeline asks for.
function row(fields: Slice): Row {
    return {
        rowId: "",
        kind: "message",
        author: "assistant",
        text: "",
        streaming: false,
        title: "",
        status: "",
        statusLabel: "",
        marker: null,
        entries: [],
        hiddenCount: 0,
        expanded: false,
        files: [],
        time: "",
        icon: "",
        intent: "",
        attribution: null,
        meta: null,
        model: "",
        messageId: "",
        attachments: [],
        ...fields
    }
}

function entry(id: string, type: string, label: string, icon: string, at: string, extra: Slice = {}): Slice {
    return {
        id: id,
        type: type,
        label: label,
        detail: "",
        command: "",
        status: "completed",
        statusLabel: "",
        exitCode: null,
        path: "",
        icon: icon,
        time: at,
        preview: null,
        ...extra
    }
}

// The open thread's conversation, oldest first.
export function timeline(t: DemoWords, now: string, modelName: string): readonly Row[] {
    const asked = ago(now, 6)
    const worked = ago(now, 4)
    const answered = ago(now, 2)
    return [
        row({ rowId: "m1", kind: "message", author: "user", text: t.ask, time: asked, messageId: "m1" }),
        row({
            rowId: "w1",
            kind: "work",
            title: t.read,
            status: "completed",
            time: worked,
            expanded: true,
            entries: [
                entry("e1", "file_read", "NodeEditor.qml", "file-text", worked, { path: "packages/qml/bricks/NodeEditor.qml" }),
                entry("e2", "file_change", "selection.js", "pencil", worked, { path: "packages/qml/bricks/js/selection.js", statusLabel: t.edited }),
                entry("e3", "file_change", "NodeEditor.qml", "pencil", worked, { path: "packages/qml/bricks/NodeEditor.qml", statusLabel: t.edited }),
                entry("e4", "command", t.ran, "terminal", worked, {
                    command: "qmltestrunner -input apps/mobile-qt/tests/tst_NodeEditor.qml",
                    detail: t.passed,
                    exitCode: 0
                })
            ],
            files: CHANGED.map((file) => ({ path: file.path, additions: file.insertions, deletions: file.deletions }))
        }),
        row({ rowId: "m2", kind: "message", author: "assistant", text: t.reply, time: answered, messageId: "m2", model: modelName })
    ]
}

// A message sent in the page, and the answer the page gives it: the
// preview has no agent behind it, and says so.
export function exchange(t: DemoWords, text: string, at: string, n: number, modelName: string): readonly Row[] {
    return [
        row({ rowId: `sent${n}`, kind: "message", author: "user", text: text, time: at, messageId: `sent${n}` }),
        row({ rowId: `answer${n}`, kind: "message", author: "assistant", text: t.notSent, time: at, messageId: `answer${n}`, model: modelName })
    ]
}
