// What a shell is given as its `site` (Main.qml), and what a page asks of
// it through SiteState: the site's state, and what may be asked of it.
// The shapes are Site/Router.qml's, Site/Preferences.qml's and
// Site/Theme.qml's, as the shells and pages read them.

// A page of the site (Router `pages`). `short` is what a tight bar says;
// `icon` names the glyph a shell may draw beside it (Site/Glyph.qml).
export interface Page {
    readonly route: string
    readonly label: string
    readonly short: string
    readonly icon: string
}

// A page as a shell lists it, with whether the reader is on it (Router
// `all`, `sections`, `download`).
export interface Link {
    readonly label: string
    readonly short: string
    readonly to: string
    readonly icon: string
    readonly current: boolean
}

// What a page shown in place is told (nav.js `follow`).
export interface Follower {
    title(to: string): string | undefined
    reading(to: string): unknown
    page(): unknown
    show(to: string, fragment: string, offset: number | undefined, reading: unknown): void
    offset(): number
}

// Site/Router.qml.
export interface Router {
    readonly route: string
    readonly title: string
    readonly github: string
    readonly pages: readonly Page[]
    readonly all: readonly Link[]
    readonly sections: readonly Link[]
    readonly download: Link
    nameOf(to: string): string
    address(to: string): string
    go(to: string): void
    follow(href: string): void
}

// A shell the reader may pick (Preferences `shells`).
export interface ShellChoice {
    readonly name: string
    readonly label: string
    readonly about: string
}

// A colour scheme the reader may pick (Preferences `schemes`).
export interface SchemeChoice {
    readonly name: string
    readonly label: string
}

// Site/Preferences.qml.
export interface Preferences {
    readonly scheme: string
    readonly dark: boolean
    readonly calm: boolean
    readonly shell: string
    readonly wide: boolean
    readonly shown: string
    readonly shells: readonly ShellChoice[]
    readonly schemes: readonly SchemeChoice[]
    labelOf(name: string): string
    setScheme(name: string): void
    setCalm(wanted: boolean): void
    setShell(name: string): void
}

// The site's colours and faces (Site/Theme.qml), as a shell reads them.
export interface Theme {
    readonly dark: boolean
    readonly canvas: string
    readonly surface: string
    readonly surfaceRaised: string
    readonly surfaceHover: string
    readonly surfacePressed: string
    readonly surfaceSelected: string
    readonly border: string
    readonly divider: string
    readonly focusRing: string
    readonly accent: string
    readonly accentHover: string
    readonly accent2: string
    readonly accent2Text: string
    readonly accent3: string
    readonly textOnAccent: string
    readonly text: string
    readonly textMuted: string
    readonly link: string
    readonly danger: string
    readonly scrim: string
    readonly stage: string
    readonly stageEdge: string
    readonly stageShadow: string
    readonly glow: string
    readonly washStart: string
    readonly washEnd: string
    readonly shadow: string
    readonly onCanvasStrong: string
    readonly sans: string
    readonly mono: string
}

// Main.qml, as a shell and a page see it.
export interface Site {
    readonly router: Router
    readonly preferences: Preferences
    readonly theme: Theme
    readonly menuOpen: boolean
    readonly hydratedIn: number
    readonly pageOffset: number
    readonly pageLength: number
    closeMenu(): void
    keep(name: string, state: unknown): void
    kept(name: string): unknown
}

// Each is missing until the site is had.
export type MaybeSite = Site | undefined
export type MaybeRouter = Router | undefined

// Whether a value is had: an object property of a QML file that was
// given nothing reads as null at run time, though its type says
// undefined, so both are missing here.
export function given<T extends object>(value: T | undefined): value is T {
    return typeof value === "object" && value !== null
}

// The colours a shell draws with before the site is had: none, so
// nothing shows until it is (an inline component's own default too).
export const noTheme: Theme = {
    dark: true,
    canvas: "transparent",
    surface: "transparent",
    surfaceRaised: "transparent",
    surfaceHover: "transparent",
    surfacePressed: "transparent",
    surfaceSelected: "transparent",
    border: "transparent",
    divider: "transparent",
    focusRing: "transparent",
    accent: "transparent",
    accentHover: "transparent",
    accent2: "transparent",
    accent2Text: "transparent",
    accent3: "transparent",
    textOnAccent: "transparent",
    text: "transparent",
    textMuted: "transparent",
    link: "transparent",
    danger: "transparent",
    scrim: "transparent",
    stage: "transparent",
    stageEdge: "transparent",
    stageShadow: "transparent",
    glow: "transparent",
    washStart: "transparent",
    washEnd: "transparent",
    shadow: "transparent",
    onCanvasStrong: "transparent",
    sans: "sans-serif",
    mono: "monospace",
}

// The site's colours, or none while it is missing.
export function themeOf(site: Site | undefined): Theme {
    return site !== undefined && given(site) ? site.theme : noTheme
}

// What a shell says of the widest its page may be, if it says
// (`pageWidest`): the HAL shell's is wider than a dashboard's middle
// column.
export function widestIn(shell: unknown): number | undefined {
    return typeof shell === "object" && shell !== null && "pageWidest" in shell && typeof shell.pageWidest === "number" ? shell.pageWidest : undefined
}

// Gives a shell the site, if it takes one and has another: the shells
// that come when first picked are given it once they are in.
export function hand(shell: unknown, site: unknown): void {
    if (typeof shell === "object" && shell !== null && "site" in shell && shell.site !== site)
        shell.site = site
}

// Whether the Glass shell's sidebar was open, if it kept that (`keep`):
// what is kept comes back as it went in, but is read as unknown.
export function sidebarOpenIn(kept: unknown): boolean | undefined {
    if (typeof kept === "object" && kept !== null && "sidebarOpen" in kept && typeof kept.sidebarOpen === "boolean")
        return kept.sidebarOpen
    return undefined
}

// A shell's own pickers: a colour scheme by its name, and motion.
export interface SchemeOption {
    readonly id: string
    readonly label: string
}

export interface MotionOption {
    readonly calm: boolean
    readonly label: string
}
