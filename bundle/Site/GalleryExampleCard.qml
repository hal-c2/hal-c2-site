pragma Scripts: JavaScript
import Ljos.Ui
import Ljos.Core
import Ljos.Layout
import Site

// One card in the Shells example gallery: mini layout mock in the example's
// own theme.json colours, title + description, palette chip row, "View
// shell.qml" toggle/selector, and optional "Try it on this page" switcher.
Panel {
    id: card

    required property unknown example
    property bool codeSelected: false
    signal inspectCode(string id)

    readonly property string activeShell: SiteState.site && SiteState.site.preferences
        ? SiteState.site.preferences.shell : "hal"
    readonly property bool isLiveShell: example.siteShell !== "" && activeShell === example.siteShell

    function tryShell() {
        if (example.siteShell !== "" && SiteState.site && SiteState.site.preferences)
            SiteState.site.preferences.setShell(example.siteShell);
    }

    padding: Theme.m
    raised: true

    Column {
        width: card.innerWidth
        spacing: Theme.s

        // Mini wireframe mock in the example's real theme.json palette.
        GalleryMock {
            width: parent.width
            kind: card.example.id
            bgCanvas: card.example.mock.canvas
            bgChrome: card.example.mock.chrome
            bgSurface: card.example.mock.surface
            bgSidebar: card.example.mock.sidebar
            lineColor: card.example.mock.border
            inkColor: card.example.mock.text
            mutedColor: card.example.mock.muted
            accentColor: card.example.mock.accent
            accent2Color: card.example.mock.accent2
            accent3Color: card.example.mock.accent3
            cornerRadius: card.example.mock.radius
        }

        // Title + folder tag.
        Item {
            width: parent.width
            height: Math.max(nameText.implicitHeight, tagPill.height)

            Text {
                id: nameText
                anchors.verticalCenter: parent.verticalCenter
                width: Math.max(0, parent.width - tagPill.width - Theme.xs)
                text: card.example.name
                format: Text.PlainText
                color: Theme.text
                font.family: Theme.sans
                font.size: Theme.subtitleSize
                font.weight: Font.DemiBold
                elide: Text.ElideRight
            }

            Rectangle {
                id: tagPill
                x: parent.width - width
                anchors.verticalCenter: parent.verticalCenter
                width: tagText.implicitWidth + 14
                height: 22
                radius: Theme.brackets ? 0 : Theme.radiusSmall
                fill: Theme.surfaceRaised
                border.color: Theme.divider
                border.width: 1

                Text {
                    id: tagText
                    anchors.centerIn: parent
                    text: card.example.id
                    format: Text.PlainText
                    color: Theme.textMuted
                    font.family: Theme.mono
                    font.size: Theme.captionSize - 2
                }
            }
        }

        // Short description from verified facts.
        Text {
            width: parent.width
            text: card.example.summary
            format: Text.PlainText
            color: Theme.textMuted
            font.family: Theme.sans
            font.size: Theme.bodySize - 1
            lineHeightMode: Text.FixedHeight
            lineHeight: Theme.bodyLine - 2
            wrap: Text.Wrap
        }

        // Palette chip row from theme.json.
        Row {
            width: parent.width
            spacing: Theme.xs

            Row {
                Layout.alignment: Align.VCenter
                spacing: 5
                Repeater {
                    model: card.example.swatches
                    Rectangle {
                        required property color modelData
                        width: 16
                        height: 16
                        radius: Theme.brackets ? 0 : 4
                        fill: modelData
                        border.color: Theme.divider
                        border.width: 1
                    }
                }
            }

            Text {
                Layout.alignment: Align.VCenter
                width: Math.max(0, parent.width - card.example.swatches.length * 21 - Theme.xs)
                text: card.example.themeLabel
                format: Text.PlainText
                color: Theme.textMuted
                font.family: Theme.mono
                font.size: Theme.captionSize - 1
                elide: Text.ElideRight
            }
        }

        // Actions row: View shell.qml + optional Try it on this page.
        Flow {
            width: parent.width
            spacing: Theme.xs

            Rectangle {
                id: viewBtn
                width: Math.min(viewLabel.implicitWidth + 24, parent.width)
                height: Theme.narrow ? Theme.target : 36
                radius: Theme.brackets ? 0 : Theme.radiusSmall
                fill: card.codeSelected ? Theme.surfaceSelected
                    : viewMouse.containsMouse ? Theme.surfaceHover : Theme.surfaceRaised
                border.color: viewBtn.activeFocus ? Theme.focusRing
                    : card.codeSelected ? Theme.accent : Theme.divider
                border.width: viewBtn.activeFocus ? 2 : 1
                activeFocusOnTab: true
                Accessible.role: Accessible.Button
                Accessible.name: t`View ${card.example.id} shell code`
                Accessible.onPressAction: card.inspectCode(card.example.id)
                Keys.onReturnPressed: card.inspectCode(card.example.id)
                Keys.onSpacePressed: card.inspectCode(card.example.id)

                Text {
                    id: viewLabel
                    anchors.centerIn: parent
                    text: card.codeSelected ? t`Showing source` : t`View shell.qml`
                    format: Text.PlainText
                    color: card.codeSelected ? Theme.accent : Theme.text
                    font.family: Theme.mono
                    font.size: Theme.captionSize
                    font.weight: Font.Medium
                }

                PointerArea {
                    id: viewMouse
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Cursor.PointingHand
                    onClicked: card.inspectCode(card.example.id)
                }
            }

            Rectangle {
                id: tryBtn
                visible: card.example.siteShell !== ""
                width: Math.min(tryLabel.implicitWidth + 24, parent.width)
                height: Theme.narrow ? Theme.target : 36
                radius: Theme.brackets ? 0 : Theme.radiusSmall
                fill: card.isLiveShell ? Theme.accent
                    : tryMouse.containsMouse ? Theme.accentHover : Theme.surfaceRaised
                border.color: tryBtn.activeFocus ? Theme.focusRing : Theme.accent
                border.width: tryBtn.activeFocus ? 2 : 1
                activeFocusOnTab: visible
                Accessible.role: Accessible.Button
                Accessible.name: t`Try ${card.example.name} on this page`
                Accessible.onPressAction: card.tryShell()
                Keys.onReturnPressed: card.tryShell()
                Keys.onSpacePressed: card.tryShell()

                Text {
                    id: tryLabel
                    anchors.centerIn: parent
                    text: card.isLiveShell ? t`Active on this page` : t`Try it on this page`
                    format: Text.PlainText
                    color: card.isLiveShell || tryMouse.containsMouse ? Theme.textOnAccent : Theme.accent
                    font.family: Theme.sans
                    font.size: Theme.captionSize
                    font.weight: Font.DemiBold
                }

                PointerArea {
                    id: tryMouse
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Cursor.PointingHand
                    onClicked: card.tryShell()
                }
            }
        }
    }
}
