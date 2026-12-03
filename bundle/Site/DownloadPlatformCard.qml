pragma Scripts: JavaScript
import Ljos.Ui
import Ljos.Core
import Ljos.Layout
import Site

// One MC binary target on /download/ (macOS Apple Silicon, Linux x64,
// Linux arm64), linking directly to GitHub Releases with tag and checksum info.
Panel {
    id: card

    property string platform: ""
    property string arch: ""
    property string filename: ""
    property string serviceNote: ""
    property bool featured: false

    readonly property int contentHeight: innerCol.implicitHeight + 2 * card.padding

    padding: Theme.l
    radius: Theme.radiusLarge
    raised: true

    Column {
        id: innerCol
        width: card.innerWidth
        spacing: Theme.m

        Column {
            width: parent.width
            spacing: Theme.xs

            // Mono target chip + subtle accent hairline on featured card.
            Row {
                width: parent.width
                spacing: Theme.s

                Item {
                    id: archChip
                    width: archLabel.implicitWidth + 16
                    height: 24
                    Layout.alignment: Align.VCenter

                    Rectangle {
                        anchors.fill: parent
                        radius: Theme.radiusSmall
                        fill: Theme.accent
                        opacity: Theme.dark ? 0.16 : 0.11
                        border.width: 1
                        border.color: Theme.accent
                    }
                    Text {
                        id: archLabel
                        anchors.centerIn: parent
                        text: card.arch
                        color: Theme.accent
                        font.family: Theme.mono
                        font.size: 12
                        font.weight: Font.DemiBold
                    }
                }

                Rectangle {
                    width: Math.max(0, parent.width - archChip.width - Theme.s)
                    height: 1
                    Layout.alignment: Align.VCenter
                    fill: card.featured ? Theme.accent : Theme.divider
                    opacity: card.featured ? 0.45 : 1.0
                }
            }

            Text {
                width: parent.width
                text: card.platform
                color: Theme.onCanvasStrong
                font.family: Theme.display
                font.size: 20
                font.weight: Font.DemiBold
                lineHeightMode: Text.FixedHeight
                lineHeight: 26
                wrap: Text.Wrap
            }
        }

        Column {
            width: parent.width
            spacing: 6

            Rectangle {
                width: parent.width
                height: fileText.implicitHeight + 12
                radius: Theme.radiusSmall
                fill: Theme.codeBg
                border.width: 1
                border.color: Theme.divider

                Text {
                    id: fileText
                    x: 10
                    y: 6
                    width: parent.width - 20
                    text: card.filename
                    color: Theme.codeFg
                    font.family: Theme.mono
                    font.size: 12
                    lineHeightMode: Text.FixedHeight
                    lineHeight: 18
                    wrap: Text.WrapAnywhere
                }
            }

            Text {
                width: parent.width
                text: card.serviceNote
                color: Theme.textMuted
                font.family: Theme.sans
                font.size: Theme.captionSize + 1
                lineHeightMode: Text.FixedHeight
                lineHeight: Theme.captionLine + 2
                wrap: Text.Wrap
            }
        }

        LinkButton {
            label: t`GitHub Releases`
            accessibleName: t`${card.platform} on GitHub Releases`
            href: Content.releases
            primary: card.featured
        }
    }
}
