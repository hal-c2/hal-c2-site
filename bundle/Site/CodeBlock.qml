pragma Scripts: JavaScript
import Ljos.Ui
import Ljos.Core
import Site
import "../nav.js" as Nav

// Highlighted code on the site's code ground: shows pre-highlighted HTML
// from excerpts.js (`tok-*` spans styled by the head's CSS tokens) inside
// a horizontally scrollable well so long commands never break mid-flag on
// narrow viewports, with an optional header label and one-click copy.
Rectangle {
    id: block

    property string html: ""
    property string code: ""
    property string label: ""
    property bool copyable: true
    property bool copied: false

    readonly property bool hasHeader: block.label.length > 0 || (block.copyable && block.code.length > 0)
    readonly property int headerHeight: hasHeader ? (Theme.narrow ? Theme.target + Theme.xs : 40) : 0
    readonly property int padX: Theme.m
    readonly property int padY: Theme.m

    implicitHeight: headerHeight + (hasHeader ? 1 : 0) + codeText.implicitHeight + 2 * padY
    height: implicitHeight
    radius: Theme.radius
    fill: Theme.codeBg
    border.width: 1
    border.color: Theme.border
    clip: true

    function copyText() {
        if (!Nav.inBrowser() || !block.code)
            return;
        try {
            var nav = globalThis.navigator;
            if (nav && nav.clipboard && nav.clipboard.writeText) {
                nav.clipboard.writeText(block.code);
                block.copied = true;
                copiedTimer.restart();
            }
        } catch (e) {
            // Clipboard unavailable (e.g. non-secure context): fail quietly.
        }
    }

    Timer {
        id: copiedTimer
        interval: 1800
        onTriggered: block.copied = false
    }

    // Optional header bar with mono label and Copy action.
    Item {
        id: headerBar
        visible: block.hasHeader
        width: block.width
        height: block.headerHeight

        Text {
            x: block.padX
            anchors.verticalCenter: parent.verticalCenter
            width: Math.max(0, (copyBtn.visible ? copyBtn.x - Theme.s : parent.width - block.padX) - block.padX)
            elide: Text.ElideRight
            text: block.label
            Accessible.description: text
            color: Theme.textMuted
            font.family: Theme.mono
            font.size: Theme.captionSize
            font.weight: Font.Medium
        }

        Rectangle {
            id: copyBtn
            visible: block.copyable && block.code.length > 0
            x: parent.width - width - Theme.xs
            anchors.verticalCenter: parent.verticalCenter
            height: Theme.narrow ? Theme.target : 28
            width: Math.max(Theme.narrow ? Theme.target : 0, copyLabel.implicitWidth + 20)
            radius: Theme.radiusSmall
            fill: copyArea.pressed ? Theme.surfacePressed : copyArea.containsMouse ? Theme.surfaceHover : "transparent"
            border.width: copyBtn.activeFocus ? 2 : 1
            border.color: copyBtn.activeFocus ? Theme.focusRing : (block.copied ? Theme.accent : Theme.divider)

            activeFocusOnTab: true
            Accessible.role: Accessible.Button
            Accessible.name: block.copied
                ? (block.label.length > 0 ? t`Copied ${block.label}` : t`Copied`)
                : (block.label.length > 0 ? t`Copy ${block.label}` : t`Copy commands`)
            Accessible.onPressAction: () => block.copyText()
            Keys.onPressed: (event) => {
                if (event.key === Key.Return || event.key === Key.Enter || event.key === Key.Space) {
                    block.copyText();
                    event.accepted = true;
                }
            }

            Text {
                id: copyLabel
                anchors.centerIn: parent
                text: block.copied ? t`Copied` : t`Copy`
                color: block.copied ? Theme.accent : Theme.textMuted
                font.family: Theme.mono
                font.size: Theme.captionSize
                font.weight: Font.Medium
                Accessible.ignored: true
            }

            PointerArea {
                id: copyArea
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Cursor.PointingHand
                Accessible.ignored: true
                onClicked: block.copyText()
            }
        }
    }

    Rectangle {
        visible: block.hasHeader
        y: block.headerHeight
        width: block.width
        height: 1
        fill: Theme.divider
    }

    // Horizontally scrollable code well so lines keep their exact spacing.
    Flickable {
        id: scroller
        x: block.padX
        y: block.headerHeight + (block.hasHeader ? 1 : 0) + block.padY
        width: Math.max(0, block.width - 2 * block.padX)
        height: codeText.implicitHeight
        contentWidth: Math.max(width, codeText.implicitWidth)
        contentHeight: codeText.implicitHeight
        flickableDirection: Flickable.HorizontalFlick
        clip: true

        Text {
            id: codeText
            format: block.html.length > 0 ? Text.RichText : Text.PlainText
            text: block.html.length > 0 ? block.html : block.code
            color: Theme.codeFg
            font.family: Theme.mono
            font.size: Theme.codeSize
            lineHeightMode: Text.FixedHeight
            lineHeight: Theme.codeLine
            wrap: Text.NoWrap
        }
    }

    // Terminal shell corner brackets, matching Site/Panel.qml.
    Repeater {
        model: Theme.brackets ? 4 : 0
        Item {
            required property int index
            readonly property bool right: index === 1 || index === 3
            readonly property bool bottom: index === 2 || index === 3
            x: right ? block.width - 10 : 0
            y: bottom ? block.height - 10 : 0
            width: 10
            height: 10

            Rectangle {
                x: 0
                y: parent.bottom ? 9 : 0
                width: 10
                height: 1
                fill: Theme.accent
                opacity: 0.5
            }
            Rectangle {
                x: parent.right ? 9 : 0
                y: 0
                width: 1
                height: 10
                fill: Theme.accent
                opacity: 0.5
            }
        }
    }
}
