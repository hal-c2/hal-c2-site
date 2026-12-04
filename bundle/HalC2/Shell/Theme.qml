pragma Singleton
import Ljos.Ui
import Ljos.Core
import Site as Site
import "palette.ts" as Palette
import "shellThemes.ts" as ShellThemes
import "roles.ts" as Roles

// The site's stand-in for HAL-C2's Theme singleton (ThemeStore), with the
// members HAL-C2's own test stand-in has (apps/mobile-qt/tests/imports/
// HalC2/Shell/Theme.qml). The colours are HAL-C2's standard theme
// (palette.ts, from themes.json) in the reader's scheme, and over them the
// theme file of the example shell showing (shellThemes.ts), as ThemeStore
// reads a shell's theme.json: the shell in a window looks as HAL-C2 does.
Object {
    id: theme

    // The example shell whose theme file is read ("" for none: the
    // standard theme, as DefaultShell has it).
    property string shell: ""
    // A ShellThemes.ShellTheme, or null (QML has no nullable property type).
    readonly property unknown file: ShellThemes.all[shell] ?? null

    readonly property unknown palette: theme
    readonly property bool dark: file ? file.appearance === "dark" : Site.Theme.dark
    readonly property string appearance: dark ? "dark" : "light"
    readonly property bool loaded: file !== null
    readonly property string name: file?.name ?? ""
    readonly property string path: file ? "~/.hal-c2/shell/theme.json" : ""
    readonly property bool followsSystemAppearance: file === null
    readonly property string lastError: ""

    readonly property Palette.Palette base: dark ? Palette.dark : Palette.light
    readonly property color link: color("accentText", "#60a5fa")

    // A role's colour, as ThemeStore's color() (roles.ts): the shell's
    // theme file, then the standard theme, then the brick's fallback.
    function color(role: string, fallback: string): string {
        return Roles.color(file?.colors ?? {}, base, !dark, role, fallback);
    }

    // "8", "8px" or "0.5rem" (a 16px root), as ThemeStore's file_radius.
    readonly property real radius: {
        const v = (file?.radius ?? "").trim();
        const n = parseFloat(v);
        return isNaN(n) ? Palette.radius : v.endsWith("rem") ? n * 16 : n;
    }
    // The scale ThemeStore derives from radius.
    readonly property real radiusXs: Math.round(radius * 0.5)
    readonly property real radiusSm: Math.round(radius * 0.75)
    readonly property real radiusMd: radius
    readonly property real radiusLg: Math.round(radius * 1.5)
    readonly property real radiusXl: Math.round(radius * 2)
    readonly property real radiusPill: 9999

    readonly property string fontUi: file?.fonts.ui ?? Palette.fonts.ui
    readonly property string fontMono: file?.fonts.mono ?? Palette.fonts.mono
    // Whether the interface face is a fixed-pitch one: ThemeStore measures
    // it; here its first family is read for a monospace name.
    readonly property bool monospace: /mono|menlo|consolas|courier/i.test(fontUi.split(",")[0])
    readonly property real fontScale: 1
    readonly property string fontPrompt: ""
    readonly property string fontTerminal: fontMono
    readonly property int fontSizePrompt: 14
    readonly property int fontSizeCode: 13
    readonly property int fontSizeTerminal: 12
    readonly property int headerHeight: 52
    readonly property bool frameless: file?.window.frameless ?? false
    readonly property real windowOpacity: file?.window.opacity ?? 1
    readonly property bool windowTransparent: file?.window.transparent ?? false

    function step(size: number, lineHeight: number, weight: number): unknown {
        return {
            size: Math.round(size * fontScale),
            lineHeight: Math.round(lineHeight * fontScale) + (monospace ? 2 : 0),
            weight: weight
        };
    }
    readonly property unknown type: ({
            caption: step(11, 16, 500),
            meta: step(12, 16, 400),
            body: step(13, 18, 400),
            prose: step(14, 22, 400),
            title: step(16, 22, 600),
            display: monospace ? ({ size: Math.round(22 * fontScale), lineHeight: Math.round(28 * fontScale), weight: 600 }) : step(24, 30, 600)
        })
    readonly property unknown space: ({ xxs: 2, xs: 4, sm: 8, md: 12, lg: 16, xl: 24, xxl: 32 })
    readonly property unknown control: ({ sm: 24, md: 28, lg: 32, xl: 36 })
    readonly property unknown icon: ({
            sm: 12,
            md: 16,
            lg: 20,
            xl: 24,
            stroke: function (size: number): number {
                return size <= 12 ? 2 : size <= 16 ? 1.75 : 1.5;
            }
        })
}
