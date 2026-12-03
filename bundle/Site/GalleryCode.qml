import QtQuick
import Site
import Ljos.Core

// A syntax-highlighted code panel on Theme.codeBg with a file-path header
// and horizontal scrolling so long lines never overflow a 390 px phone.
Rectangle {
    id: panel

    property string filePath: ""
    property string lang: ""
    property string html: ""
    property string plainText: ""
    property bool compact: false

    readonly property int padX: compact ? Theme.s : Theme.m
    readonly property int padY: compact ? Theme.s : Theme.m
    readonly property int headerHeight: filePath !== "" || lang !== "" ? 38 : 0

    width: parent ? parent.width : 400
    height: headerHeight + codeScroll.height + 2
    radius: Theme.brackets ? 0 : Theme.radius
    color: Theme.codeBg
    border.color: Theme.divider
    border.width: 1
    clip: true

    // Header bar with file path and language badge.
    Rectangle {
        id: header
        visible: panel.headerHeight > 0
        x: 1
        y: 1
        width: Math.max(0, panel.width - 2)
        height: panel.headerHeight
        color: Theme.surface

        // Subtle left accent bar on the header.
        Rectangle {
            x: 0
            y: 8
            width: 2
            height: parent.height - 16
            color: Theme.accent
        }

        Text {
            id: pathLabel
            x: panel.padX
            anchors.verticalCenter: parent.verticalCenter
            width: Math.max(0, parent.width - 2 * panel.padX - (langBadge.visible ? langBadge.width + Theme.xs : 0))
            text: panel.filePath
            textFormat: Text.PlainText
            color: Theme.text
            font.family: Theme.mono
            font.pixelSize: Theme.captionSize
            elide: Text.ElideMiddle
        }

        Rectangle {
            id: langBadge
            visible: panel.lang !== ""
            x: Math.max(panel.padX, parent.width - width - panel.padX)
            anchors.verticalCenter: parent.verticalCenter
            width: langText.implicitWidth + 14
            height: 22
            radius: Theme.brackets ? 0 : Theme.radiusSmall
            color: Theme.surfaceRaised
            border.color: Theme.divider
            border.width: 1

            Text {
                id: langText
                anchors.centerIn: parent
                text: panel.lang.toUpperCase()
                textFormat: Text.PlainText
                color: Theme.textMuted
                font.family: Theme.mono
                font.pixelSize: Theme.captionSize - 2
                font.weight: Font.Medium
            }
        }

        Rectangle {
            y: parent.height - 1
            width: parent.width
            height: 1
            color: Theme.divider
        }
    }

    // Horizontally scrollable code body: full height so it never traps
    // vertical page scrolling, horizontal scroll on narrow screens.
    Flickable {
        id: codeScroll
        x: 1
        y: panel.headerHeight + 1
        width: Math.max(0, panel.width - 2)
        height: codeText.implicitHeight + 2 * panel.padY
        contentWidth: Math.max(width, codeText.implicitWidth + 2 * panel.padX)
        contentHeight: height
        flickableDirection: Flickable.HorizontalFlick
        boundsBehavior: Flickable.StopAtBounds
        interactive: contentWidth > width
        clip: true

        Text {
            id: codeText
            x: panel.padX
            y: panel.padY
            text: panel.html !== "" ? panel.html : panel.plainText
            textFormat: panel.html !== "" ? Text.RichText : Text.PlainText
            color: Theme.codeFg
            font.family: Theme.mono
            font.pixelSize: Theme.codeSize
            lineHeightMode: Text.FixedHeight
            lineHeight: Theme.codeLine
            wrapMode: Text.NoWrap
        }
    }

    // Corner brackets in the Terminal shell look, matching Panel.qml.
    Repeater {
        model: Theme.brackets ? 4 : 0
        Item {
            required property int index
            readonly property bool right: index === 1 || index === 3
            readonly property bool bottom: index >= 2
            x: right ? panel.width - 8 : 0
            y: bottom ? panel.height - 8 : 0
            width: 8
            height: 8

            Rectangle {
                x: 0
                y: bottom ? 7 : 0
                width: 8
                height: 1
                color: Theme.accent
            }
            Rectangle {
                x: right ? 7 : 0
                y: 0
                width: 1
                height: 8
                color: Theme.accent
            }
        }
    }
}
