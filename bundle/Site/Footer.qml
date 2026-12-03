pragma Scripts: JavaScript
import Ljos.Ui
import Ljos.Core
import Ljos.Layout
import Site
import "../nav.js" as Nav

// Under every page: what HAL-C2 is in a line, and where to go. On a wide page it stands on the page's
// grid, the name and its line on the first five columns and the links
// on the last ones; on a phone or beside the docs it stacks.
Rectangle {
    id: footer
    Accessible.role: Accessible.Footer

    property int gutter: Theme.gutterWide
    property int measure: Theme.pageWidth
    // The route of the page the footer closes, which the mark's address
    // is written from.
    property string route: "/"
    readonly property int innerWidth: Math.min(footer.measure, footer.width - 2 * footer.gutter)
    readonly property bool spread: innerWidth >= 900
    readonly property real column: (innerWidth - (Theme.columns - 1) * Theme.columnGap) / Theme.columns

    height: inner.implicitHeight + Theme.xxl + Theme.xl
    fill: Theme.surface

    Rectangle {
        anchors.left: parent.left
        anchors.right: parent.right
        height: 1
        fill: Theme.divider
    }

    Column {
        id: inner
        width: footer.innerWidth
        x: Math.round((footer.width - width) / 2)
        y: Theme.xxl
        spacing: Theme.xl

        Item {
            width: parent.width
            height: footer.spread ? Math.max(said.implicitHeight, links.implicitHeight) : said.implicitHeight + Theme.xl + links.implicitHeight

            Column {
                id: said
                width: footer.spread ? Math.round(5 * footer.column + 4 * Theme.columnGap) : parent.width
                spacing: Theme.s

                Brand {
                    route: footer.route
                    logoHeight: 32
                    accessibleName: t`HAL-C2, home (footer)`
                }
                Text {
                    width: parent.width
                    wrap: Text.Wrap
                    text: t`The open-source control plane for coding agents.`
                    color: Theme.text
                    font.family: Theme.sans
                    font.size: Theme.bodySize
                    font.weight: Font.DemiBold
                    lineHeightMode: Text.FixedHeight
                    lineHeight: Theme.bodyLine
                }
            }
            Row {
                id: links
                x: footer.spread ? parent.width - width : 0
                y: footer.spread ? Theme.xs : said.implicitHeight + Theme.xl
                spacing: footer.spread ? Theme.xxxl : Theme.xxl

                Column {
                    spacing: Theme.s
                    Text {
                        text: t`Product`
                        color: Theme.textMuted
                        font.family: Theme.sans
                        font.size: Theme.captionSize
                        font.weight: Font.DemiBold
                        font.letterSpacing: 1.1
                        font.capitalization: Font.AllUppercase
                        Accessible.ignored: true
                    }
                    NavLink { label: t`Providers`; accessibleName: t`Providers (footer)`; to: "/providers/"; size: Theme.captionSize + 1; line: Theme.captionLine + 4 }
                    NavLink { label: t`Shells`; accessibleName: t`Shells (footer)`; to: "/shells/"; size: Theme.captionSize + 1; line: Theme.captionLine + 4 }
                    NavLink { label: t`Plugins`; accessibleName: t`Plugins (footer)`; to: "/plugins/"; size: Theme.captionSize + 1; line: Theme.captionLine + 4 }
                    NavLink { label: t`Flows`; accessibleName: t`Flows (footer)`; to: "/flows/"; size: Theme.captionSize + 1; line: Theme.captionLine + 4 }
                }
                Column {
                    spacing: Theme.s
                    Text {
                        text: t`Project`
                        color: Theme.textMuted
                        font.family: Theme.sans
                        font.size: Theme.captionSize
                        font.weight: Font.DemiBold
                        font.letterSpacing: 1.1
                        font.capitalization: Font.AllUppercase
                        Accessible.ignored: true
                    }
                    NavLink { label: t`Download`; accessibleName: t`Download (footer)`; to: "/download/"; size: Theme.captionSize + 1; line: Theme.captionLine + 4 }
                    NavLink { label: t`GitHub`; accessibleName: t`GitHub (footer)`; to: Content.github; size: Theme.captionSize + 1; line: Theme.captionLine + 4 }
                    NavLink { label: t`Releases`; accessibleName: t`Releases (footer)`; to: Content.releases; size: Theme.captionSize + 1; line: Theme.captionLine + 4 }
                    NavLink { label: t`Built with Ljós`; to: "https://ljos.dev/"; size: Theme.captionSize + 1; line: Theme.captionLine + 4 }
                }
            }
        }
        Rectangle {
            width: parent.width
            height: 1
            fill: Theme.divider
        }
        Text {
            width: parent.width
            text: t`This site is a Ljós app, QML written to HTML when it’s built and live in your browser, with shells you can swap like HAL-C2’s own.`
            color: Theme.textMuted
            font.family: Theme.sans
            font.size: Theme.captionSize
            lineHeightMode: Text.FixedHeight
            lineHeight: Theme.captionLine
            wrap: Text.Wrap
        }
    }
}
