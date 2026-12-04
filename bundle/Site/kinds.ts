import type { Excerpt } from "./excerpts.ts"

// The shapes of what the site's pages list: each a page's own words,
// written in the page (a Repeater's model) and read by its delegate as
// `modelData`.

// A provider and how to sign in with it (DownloadPage).
export interface SignIn {
    readonly name: string
    readonly cmd: string
}

// A key of the node editor and what it does (FlowsPage).
export interface Shortcut {
    readonly keys: string
    readonly action: string
}

// A numbered point: a capability, a promise (PluginsPage). A capability
// may link to more (`href`, or "").
export interface Point {
    readonly mark: string
    readonly title: string
    readonly body: string
}

export interface Capability {
    readonly mark: string
    readonly title: string
    readonly body: string
    readonly href: string
}

// A slot past the diagram's three: none.
export const noSlot: Slot = { name: "", where: "", sample: "" }

// A plugin that comes with HAL-C2 (PluginsPage).
export interface Bundled {
    readonly name: string
    readonly uses: string
    readonly about: string
}

// A slot a plugin may fill, where it is, and what one shows there
// (PluginSlotsDiagram).
export interface Slot {
    readonly name: string
    readonly where: string
    readonly sample: string
}

// One of the landing page's essentials, drawn with its own icon.
export interface Essential {
    readonly icon: string
    readonly title: string
    readonly body: string
}

// The parts of a glyph, in its 18-unit square (Glyph): a bar (with no
// width or height, a stroke's), a dot, and a slider with its knob.
export interface Bar {
    readonly x: number
    readonly y: number
    readonly w: number
    readonly h: number
}

export interface Dot {
    readonly x: number
    readonly y: number
}

export interface Slider {
    readonly y: number
    readonly knob: number
}

// One of HAL-C2's shells as the live preview offers it (ShellPreview): the
// folder of its example (bundle/HalC2/Examples), or "" for DefaultShell.
export interface Shown {
    readonly id: string
    readonly name: string
}

// One of HAL-C2's shells as the Shells page tells of it (ShellsPage): what
// it is, and its shell.qml as the page quotes it ("" and no lines for
// DefaultShell, which is built in).
export interface Example {
    readonly id: string
    readonly name: string
    readonly summary: string
    readonly themeLabel: string
    readonly filePath: string
    readonly excerpt: Excerpt
}

// What a shell's QML may call on HAL-C2, and what it does (ShellsPage).
export interface Api {
    readonly api: string
    readonly about: string
}

// No example: what the page shows before it has one.
export const noExample: Example = {
    id: "", name: "", summary: "", themeLabel: "", filePath: "",
    excerpt: { file: "", lang: "", lines: 0, code: "", html: "" },
}

// A provider by its logo, drawn at its own size (Landing).
export interface Logo {
    readonly name: string
    readonly icon: string
    readonly w: number
    readonly h: number
}
