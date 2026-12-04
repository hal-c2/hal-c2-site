pragma Singleton
import Ljos.Ui
import Ljos.Core
import Site as Site

// The site's stand-in for HAL-C2's Theme singleton, as the bricks read it
// (palette roles, type steps, spacing, control and icon sizes, radii),
// drawn from the site's Theme: HAL-C2's own bricks wear whichever look and
// scheme the reader has on.
Object {
    id: theme

    readonly property unknown palette: theme
    readonly property bool dark: Site.Theme.dark
    readonly property string appearance: dark ? "dark" : "light"

    readonly property unknown roles: ({
            canvas: Site.Theme.canvas,
            surface: Site.Theme.surface,
            surfaceRaised: Site.Theme.surfaceRaised,
            surfaceOverlay: Site.Theme.surfaceRaised,
            inset: Site.Theme.canvas,
            input: Site.Theme.border,
            inputSurface: Site.Theme.canvas,
            border: Site.Theme.divider,
            borderStrong: Site.Theme.border,
            text: Site.Theme.text,
            textMuted: Site.Theme.textMuted,
            inkSecondary: Site.Theme.textMuted,
            inkTertiary: Site.Theme.textMuted,
            secondaryLabel: Site.Theme.textMuted,
            placeholder: Site.Theme.textMuted,
            iconMuted: Site.Theme.textMuted,
            focus: Site.Theme.focusRing,
            accent: Site.Theme.accent,
            accentForeground: Site.Theme.textOnAccent,
            accentText: Site.Theme.link,
            accentSurface: Site.Theme.surfaceSelected,
            errorForeground: Site.Theme.danger,
            destructive: Site.Theme.danger,
            destructiveFill: Site.Theme.danger,
            success: theme.dark ? "#4ade80" : "#15803d",
            warningForeground: theme.dark ? "#fbbf24" : "#a16207",
            // Socket colours in a light scheme: the dark ones, deepened.
            portAny: theme.dark ? undefined : "#71717a",
            portSignal: theme.dark ? undefined : "#3f3f46",
            portEvent: theme.dark ? undefined : "#db2777",
            portText: theme.dark ? undefined : "#2563eb",
            portNumber: theme.dark ? undefined : "#65a30d",
            portBoolean: theme.dark ? undefined : "#dc2626",
            portJson: theme.dark ? undefined : "#9333ea",
            portList: theme.dark ? undefined : "#0d9488",
            portThread: theme.dark ? undefined : "#d97706",
            portProject: theme.dark ? undefined : "#ea580c",
            portSlackMessage: theme.dark ? undefined : "#be185d",
            portPage: theme.dark ? undefined : "#3b82f6",
            portImage: theme.dark ? undefined : "#ca8a04"
        })

    function color(role: string, fallback: string): string {
        const c = roles[role];
        return c === undefined ? fallback : c;
    }

    readonly property real radius: Site.Theme.radiusSmall
    readonly property real radiusXs: Math.round(radius * 0.5)
    readonly property real radiusSm: Math.round(radius * 0.75)
    readonly property real radiusMd: radius
    readonly property real radiusLg: Math.round(radius * 1.5)
    readonly property real radiusXl: Math.round(radius * 2)
    readonly property real radiusPill: 9999

    readonly property string fontUi: Site.Theme.sans
    readonly property string fontMono: Site.Theme.mono
    readonly property real fontScale: 1

    readonly property unknown type: ({
            caption: { size: 11, lineHeight: 16, weight: 500 },
            meta: { size: 12, lineHeight: 16, weight: 400 },
            body: { size: 13, lineHeight: 18, weight: 400 },
            prose: { size: 14, lineHeight: 22, weight: 400 },
            title: { size: 16, lineHeight: 22, weight: 600 }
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
