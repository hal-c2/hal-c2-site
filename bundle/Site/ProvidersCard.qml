pragma Scripts: JavaScript
import Ljos.Ui
import Ljos.Core
import Ljos.Layout
import Site
import "../nav.js" as Nav

// One provider in the /providers/ grid: a theme-safe mark (asset picture on
// a contrasting tile, or a tinted monogram where no asset exists), its name,
// an optional status pill (e.g. beta), one line on how it connects, and a
// quiet mono footer tag.
Panel {
    id: card

    property string name: ""
    property string badge: ""
    property string how: ""
    property string meta: ""
    // Asset path under /harnesses/... or "" for a monogram tile.
    property string logo: ""
    // "dark" for light/white/brand SVGs on a dark tile; "light" for dark-ink
    // marks (such as antigravity.png) on a light tile.
    property string logoTone: "dark"
    property string monogram: ""
    // "accent" | "accent2" | "accent3"
    property string tone: "accent"

    readonly property color monogramInk: tone === "accent2" ? Theme.accent2Text : tone === "accent3" ? Theme.accent3 : Theme.accent
    readonly property color monogramBg: tone === "accent2" ? Theme.accent2 : tone === "accent3" ? Theme.accent3 : Theme.accent
    readonly property int contentHeight: bodyCol.implicitHeight + 2 * card.padding

    padding: Theme.l
    radius: Theme.radiusLarge
    raised: true

    Column {
        id: bodyCol
        width: card.innerWidth
        spacing: Theme.m

        // Top row: logo/monogram tile + name + optional badge.
        Row {
            width: parent.width
            spacing: Theme.s

            Rectangle {
                id: tile
                width: card.logo.length === 0 ? Math.max(42, monogramText.implicitWidth + 12) : 42
                height: card.logo.length === 0 ? Math.max(42, monogramText.implicitHeight + 8) : 42
                radius: Theme.radiusSmall
                fill: card.logo.length > 0
                    ? (card.logoTone === "light"
                        ? (Theme.dark ? Theme.onCanvasStrong : Theme.surfaceRaised)
                        : (Theme.dark ? Theme.codeBg : Theme.onCanvasStrong))
                    : "transparent"
                border.width: 1
                border.color: card.logo.length > 0 ? Theme.divider : Theme.border
                clip: true

                // Subtle tinted fill for monogram tiles.
                Rectangle {
                    visible: card.logo.length === 0
                    anchors.fill: parent
                    radius: parent.radius
                    fill: card.monogramBg
                    opacity: Theme.dark ? 0.16 : 0.12
                }

                // Asset picture rendered via Nav.picture so it paints in SSR too.
                Text {
                    visible: card.logo.length > 0
                    anchors.centerIn: parent
                    width: 24
                    height: 24
                    format: Text.RichText
                    text: card.logo.length > 0 ? Nav.picture("/providers/", card.logo, 24, 24, "") : ""
                    Accessible.ignored: true
                }

                // Neat mono monogram for providers without a logo file.
                Text {
                    id: monogramText
                    visible: card.logo.length === 0
                    anchors.centerIn: parent
                    text: card.monogram
                    color: card.monogramInk
                    font.family: Theme.mono
                    font.size: card.monogram.length > 2 ? 12 : 15
                    font.weight: Font.Bold
                    Accessible.ignored: true
                }
            }

            Column {
                width: Math.max(0, parent.width - tile.width - Theme.s)
                Layout.alignment: Align.VCenter
                spacing: 4

                Flow {
                    width: parent.width
                    spacing: Theme.xs

                    Text {
                        text: card.name
                        color: Theme.onCanvasStrong
                        font.family: Theme.display
                        font.size: 18
                        font.weight: Font.DemiBold
                        lineHeightMode: Text.FixedHeight
                        lineHeight: 24
                        wrap: Text.Wrap
                    }

                    Item {
                        visible: card.badge.length > 0
                        width: badgeText.implicitWidth + 14
                        height: Math.max(22, badgeText.implicitHeight + 6)

                        Rectangle {
                            anchors.fill: parent
                            radius: Theme.radiusSmall
                            fill: Theme.accent3
                            opacity: Theme.dark ? 0.18 : 0.12
                            border.width: 1
                            border.color: Theme.accent3
                        }
                        Text {
                            id: badgeText
                            anchors.centerIn: parent
                            text: card.badge
                            color: Theme.accent3
                            font.family: Theme.mono
                            font.size: 11
                            font.weight: Font.DemiBold
                        }
                    }
                }

                Text {
                    visible: card.meta.length > 0
                    width: parent.width
                    text: card.meta
                    color: Theme.textMuted
                    font.family: Theme.mono
                    font.size: Theme.captionSize
                    lineHeightMode: Text.FixedHeight
                    lineHeight: Theme.captionLine
                    wrap: Text.Wrap
                }
            }
        }

        // One line on how the provider connects.
        Text {
            width: parent.width
            format: Text.RichText
            text: card.how
            color: Theme.text
            linkColor: Theme.link
            font.family: Theme.sans
            font.size: Theme.bodySize - 1
            lineHeightMode: Text.FixedHeight
            lineHeight: Theme.bodyLine - 2
            wrap: Text.Wrap
        }
    }
}
