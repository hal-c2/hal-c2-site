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
    readonly wide: boolean
    readonly schemes: readonly SchemeChoice[]
    setScheme(name: string): void
    setCalm(wanted: boolean): void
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
    closeMenu(): void
}

// Each is missing until the site is had.
export type MaybeRouter = Router | undefined

// Whether a value is had: an object property of a QML file that was
// given nothing reads as null at run time, though its type says
// undefined, so both are missing here.
export function given<T extends object>(value: T | undefined): value is T {
    return typeof value === "object" && value !== null
}
