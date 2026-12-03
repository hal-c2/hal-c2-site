import Ljos.Ui
import Ljos.Layout
import Site
import Ljos.Core
import Ljos.Controls as C
import "../site.ts" as S

// The switcher's popover (Site/ShellSwitcher.qml): the shells and what
// each is. It comes the first time the switcher is pressed
// (Site/later.js), with Ljós's own controls it is drawn in. It stands
// over the switcher's button, the item the popover opens beside.
Item {
    id: choices

    property Preferences preferences
    property string shown: "hal"
    readonly property bool opened: popover.opened
    // The switcher's presses (ShellSwitcher `asks`): each opens or closes it.
    property int asks: 0
    // Says it opened or closed, to the switcher it stands over.
    signal showing(bool open)

    onAsksChanged: toggle()
    onOpenedChanged: choices.showing(opened)

    function toggle(): void {
        popover.opened ? popover.close() : popover.open();
    }

    C.Popover {
        id: popover
        edge: Edge.Bottom
        width: 320
        padding: Theme.xs

        contentItem: Column {
            spacing: Theme.xxs

            Text {
                leftPadding: Theme.xs
                topPadding: Theme.xxs
                bottomPadding: Theme.xxs
                text: t`Shell`
                color: Theme.textMuted
                font.family: Theme.sans
                font.size: Theme.captionSize
                font.weight: Font.DemiBold
            }
            Text {
                width: 304
                leftPadding: Theme.xs
                rightPadding: Theme.xs
                bottomPadding: Theme.xs
                text: t`Same site, different shell, just as HAL-C2 itself swaps its shell.qml live. Your page and scroll position stay put.`
                color: Theme.textMuted
                font.family: Theme.sans
                font.size: Theme.captionSize
                lineHeightMode: Text.FixedHeight
                lineHeight: 18
                wrap: Text.Wrap
            }
            Repeater {
                model: choices.preferences !== null ? choices.preferences.shells : []

                Rectangle {
                    id: row
                    required property S.ShellChoice modelData
                    readonly property bool picked: choices.preferences !== null && choices.preferences.shell === modelData.name

                    width: 304
                    height: words.implicitHeight + 2 * Theme.xs
                    radius: Theme.radiusSmall
                    fill: rowArea.pressed ? Theme.surfacePressed : row.picked ? Theme.surfaceSelected : rowArea.containsMouse ? Theme.surfaceHover : "transparent"
                    activeFocusOnTab: true
                    Accessible.role: Accessible.RadioButton
                    Accessible.name: modelData.label
                    Accessible.description: modelData.about
                    Accessible.checkable: true
                    Accessible.checked: row.picked
                    Accessible.onPressAction: () => row.pick()
                    Keys.onPressed: (event) => {
                        if (event.key === Key.Return || event.key === Key.Enter || event.key === Key.Space) {
                            row.pick();
                            event.accepted = true;
                        }
                    }

                    function pick(): void {
                        if (choices.preferences !== null)
                            choices.preferences.setShell(modelData.name);
                        popover.close();
                    }

                    C.Icon {
                        x: Theme.xs
                        y: Theme.xs + 2
                        name: "check"
                        size: 16
                        color: Theme.accent
                        visible: row.picked
                    }
                    Column {
                        id: words
                        x: Theme.xs + 24
                        y: Theme.xs
                        width: row.width - x - Theme.xs
                        spacing: 2

                        Text {
                            width: parent.width
                            text: row.modelData.label
                            color: Theme.text
                            font.family: Theme.sans
                            font.size: Theme.captionSize + 1
                            font.weight: Font.DemiBold
                        }
                        Text {
                            width: parent.width
                            text: row.modelData.about
                            color: Theme.textMuted
                            font.family: Theme.sans
                            font.size: Theme.captionSize
                            lineHeightMode: Text.FixedHeight
                            lineHeight: 18
                            wrap: Text.Wrap
                        }
                    }
                    PointerArea {
                        id: rowArea
                        anchors.fill: parent
                        Accessible.ignored: true
                        hoverEnabled: true
                        cursorShape: Cursor.PointingHand
                        onClicked: row.pick()
                    }
                }
            }
        }
    }
}
