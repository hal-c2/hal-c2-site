import Ljos.Ui
import Ljos.Core
import Ljos.Layout
import Site
import "kinds.ts" as K

// QML-drawn diagram of the HAL-C2 window with UI plugin slots highlighted
// (`sidebar.footer`, `composer.actions`, `statusbar`) and a plugin snapping
// into the selected slot. Animates subtly, and not at all when Theme.calm.
Panel {
    id: diagram

    property bool wide: true
    property int activeSlot: 2 // 0: sidebar.footer, 1: composer.actions, 2: statusbar
    property bool userPicked: false
    // The badge glides between slots only once it stands where it starts:
    // before that it is put there, so it never sweeps in as the page shows.
    property bool placed: false
    Timer {
        interval: 600
        running: true
        onTriggered: diagram.placed = true
    }

    readonly property list<K.Slot> slotInfo: [
        {
            name: "sidebar.footer",
            where: t`Under the thread list`,
            sample: t`Quota · 42%`
        },
        {
            name: "composer.actions",
            where: t`Beside the composer's own actions`,
            sample: t`+ Snippets`
        },
        {
            name: "statusbar",
            where: t`Along the bottom of the window`,
            sample: t`14:08:22`
        }
    ]

    readonly property K.Slot current: slotInfo[activeSlot] ?? K.noSlot

    padding: wide ? Theme.l : Theme.m
    raised: true

    // Gentle auto-cycle between slots when the user hasn't picked one
    // manually and reduced motion (Theme.calm) is off.
    Timer {
        interval: 3400
        running: !Theme.calm && !diagram.userPicked
        repeat: true
        onTriggered: diagram.activeSlot = (diagram.activeSlot + 1) % 3
    }

    Column {
        width: diagram.innerWidth
        spacing: Theme.m

        // Slot selector pills + description.
        Flow {
            width: parent.width
            spacing: Theme.xs

            Repeater {
                model: diagram.slotInfo

                Rectangle {
                    id: pill
                    required property K.Slot modelData
                    required property int index
                    readonly property bool selected: diagram.activeSlot === index

                    width: Math.min(pillText.implicitWidth + 22, parent.width)
                    height: Theme.narrow ? Theme.target : 32
                    radius: Theme.brackets ? 0 : Theme.radiusSmall
                    fill: selected ? Theme.surfaceSelected
                        : pillMouse.containsMouse ? Theme.surfaceHover : Theme.surfaceRaised
                    border.color: pill.activeFocus ? Theme.focusRing
                        : selected ? Theme.accent : Theme.divider
                    border.width: pill.activeFocus ? 2 : 1
                    activeFocusOnTab: true
                    Accessible.role: Accessible.RadioButton
                    Accessible.name: modelData.name + " — " + modelData.where
                    Accessible.checked: selected
                    Accessible.onPressAction: {
                        diagram.userPicked = true;
                        diagram.activeSlot = index;
                    }
                    Keys.onReturnPressed: {
                        diagram.userPicked = true;
                        diagram.activeSlot = index;
                    }
                    Keys.onSpacePressed: {
                        diagram.userPicked = true;
                        diagram.activeSlot = index;
                    }

                    Text {
                        id: pillText
                        anchors.centerIn: parent
                        text: pill.modelData.name
                        format: Text.PlainText
                        color: pill.selected ? Theme.accent : Theme.textMuted
                        font.family: Theme.mono
                        font.size: Theme.captionSize
                        font.weight: pill.selected ? Font.DemiBold : Font.Normal
                    }

                    PointerArea {
                        id: pillMouse
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Cursor.PointingHand
                        onClicked: {
                            diagram.userPicked = true;
                            diagram.activeSlot = pill.index;
                        }
                    }
                }
            }
        }

        // Mock HAL-C2 window with the three slots highlighted.
        Rectangle {
            id: win
            width: parent.width
            height: diagram.wide ? 280 : 252
            radius: Theme.brackets ? 0 : Theme.radius
            fill: Theme.stage
            border.color: Theme.divider
            border.width: 1
            clip: true

            readonly property int sideW: diagram.wide ? Math.round(width * 0.28) : Math.round(width * 0.36)
            readonly property int topH: 34
            readonly property int statusH: 32

            // Top tab strip (Threads + plugin page tab).
            Rectangle {
                x: 1
                y: 1
                width: Math.max(0, win.width - 2)
                height: win.topH
                fill: Theme.surface

                Row {
                    x: 12
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: 8

                    Rectangle {
                        width: threadsLbl.implicitWidth + 16
                        height: 22
                        radius: Theme.brackets ? 0 : 4
                        fill: Theme.surfaceRaised
                        border.color: Theme.divider
                        border.width: 1
                        Text {
                            id: threadsLbl
                            anchors.centerIn: parent
                            text: t`Threads`
                            format: Text.PlainText
                            color: Theme.text
                            font.family: Theme.sans
                            font.size: Theme.captionSize - 1
                            font.weight: Font.Medium
                        }
                    }

                    Rectangle {
                        width: tabLbl.implicitWidth + 16
                        height: 22
                        radius: Theme.brackets ? 0 : 4
                        fill: "transparent"
                        border.color: Theme.divider
                        border.width: 1
                        Text {
                            id: tabLbl
                            anchors.centerIn: parent
                            text: t`Reviews`
                            format: Text.PlainText
                            color: Theme.textMuted
                            font.family: Theme.sans
                            font.size: Theme.captionSize - 1
                        }
                    }
                }

                Rectangle {
                    y: parent.height - 1
                    width: parent.width
                    height: 1
                    fill: Theme.divider
                }
            }

            // Left sidebar with thread lines and `sidebar.footer` slot.
            Rectangle {
                id: sideCol
                x: 1
                y: win.topH + 1
                width: win.sideW
                height: Math.max(0, win.height - win.topH - win.statusH - 2)
                fill: Theme.surface

                Column {
                    x: 10
                    y: 12
                    width: Math.max(0, parent.width - 20)
                    spacing: 8

                    Repeater {
                        model: 3
                        Rectangle {
                            required property int index
                            width: Math.round(parent.width * (index === 0 ? 0.95 : index === 1 ? 0.78 : 0.65))
                            height: index === 0 ? 12 : 8
                            radius: Theme.brackets ? 0 : 3
                            fill: index === 0 ? Theme.surfaceSelected : Theme.surfaceRaised
                            border.color: index === 0 ? Theme.accent : "transparent"
                            border.width: index === 0 ? 1 : 0
                        }
                    }
                }

                // SLOT 0: sidebar.footer
                Rectangle {
                    id: sidebarFooterSlot
                    readonly property bool active: diagram.activeSlot === 0
                    x: 8
                    y: Math.max(12, parent.height - height - 8)
                    width: Math.max(0, parent.width - 16)
                    height: 36
                    radius: Theme.brackets ? 0 : Theme.radiusSmall
                    fill: active ? Theme.surfaceSelected : Theme.surfaceRaised
                    border.color: active ? Theme.accent : Theme.divider
                    border.width: active ? 2 : 1

                    Behavior on border.color {
                        enabled: !Theme.calm
                        ColorAnimation { duration: 90 }
                    }

                    Text {
                        x: 8
                        anchors.verticalCenter: parent.verticalCenter
                        width: Math.max(0, parent.width - 16)
                        text: sidebarFooterSlot.active ? (diagram.slotInfo[0] ?? K.noSlot).sample : "sidebar.footer"
                        format: Text.PlainText
                        color: sidebarFooterSlot.active ? Theme.accent : Theme.textMuted
                        font.family: Theme.mono
                        font.size: Theme.captionSize - 2
                        font.weight: sidebarFooterSlot.active ? Font.DemiBold : Font.Normal
                        elide: Text.ElideRight
                    }

                    Tap {
                        gesturePolicy: Tap.ReleaseWithinBounds; longPressThreshold: 0
                        onTapped: {
                            diagram.userPicked = true;
                            diagram.activeSlot = 0;
                        }
                    } Hover { cursorShape: Cursor.PointingHand }
                }

                Rectangle {
                    x: parent.width - 1
                    width: 1
                    height: parent.height
                    fill: Theme.divider
                }
            }

            // Centre thread + composer with `composer.actions` slot.
            Item {
                id: centreCol
                x: sideCol.x + sideCol.width
                y: win.topH + 1
                width: Math.max(0, win.width - sideCol.width - 2)
                height: sideCol.height

                // Thread messages placeholder.
                Column {
                    x: 16
                    y: 16
                    width: Math.max(0, parent.width - 32)
                    spacing: 10

                    Rectangle {
                        width: Math.round(parent.width * 0.68)
                        height: 22
                        radius: Theme.brackets ? 0 : Theme.radiusSmall
                        fill: Theme.surface
                        border.color: Theme.divider
                        border.width: 1
                    }
                    Rectangle {
                        width: Math.round(parent.width * 0.88)
                        height: 8
                        radius: Theme.brackets ? 0 : 3
                        fill: Theme.surfaceRaised
                    }
                    Rectangle {
                        width: Math.round(parent.width * 0.72)
                        height: 8
                        radius: Theme.brackets ? 0 : 3
                        fill: Theme.surfaceRaised
                    }
                }

                // Composer bar at bottom of centre.
                Rectangle {
                    id: composerBox
                    x: 14
                    y: Math.max(16, parent.height - height - 10)
                    width: Math.max(0, parent.width - 28)
                    height: 46
                    radius: Theme.brackets ? 0 : Theme.radiusSmall
                    fill: Theme.surface
                    border.color: Theme.divider
                    border.width: 1

                    Text {
                        x: 12
                        anchors.verticalCenter: parent.verticalCenter
                        visible: diagram.wide
                        text: t`Ask an agent…`
                        format: Text.PlainText
                        color: Theme.textMuted
                        font.family: Theme.sans
                        font.size: Theme.captionSize
                    }

                    // SLOT 1: composer.actions
                    Rectangle {
                        id: composerSlot
                        readonly property bool active: diagram.activeSlot === 1
                        x: Math.max(8, sendPill.x - width - 8)
                        anchors.verticalCenter: parent.verticalCenter
                        width: Math.min(composerSlotTxt.implicitWidth + 16, parent.width - sendPill.width - 24)
                        height: 28
                        radius: Theme.brackets ? 0 : Theme.radiusSmall
                        fill: active ? Theme.surfaceSelected : Theme.surfaceRaised
                        border.color: active ? Theme.accent : Theme.divider
                        border.width: active ? 2 : 1

                        Behavior on border.color {
                            enabled: !Theme.calm
                            ColorAnimation { duration: 90 }
                        }

                        Text {
                            id: composerSlotTxt
                            anchors.centerIn: parent
                            width: Math.min(implicitWidth, parent.width - 10)
                            text: composerSlot.active ? (diagram.slotInfo[1] ?? K.noSlot).sample : "composer.actions"
                            format: Text.PlainText
                            color: composerSlot.active ? Theme.accent : Theme.textMuted
                            font.family: Theme.mono
                            font.size: Theme.captionSize - 2
                            font.weight: composerSlot.active ? Font.DemiBold : Font.Normal
                            elide: Text.ElideRight
                        }

                        Tap {
                            gesturePolicy: Tap.ReleaseWithinBounds; longPressThreshold: 0
                            onTapped: {
                                diagram.userPicked = true;
                                diagram.activeSlot = 1;
                            }
                        } Hover { cursorShape: Cursor.PointingHand }
                    }

                    Rectangle {
                        id: sendPill
                        x: parent.width - width - 8
                        anchors.verticalCenter: parent.verticalCenter
                        width: 28
                        height: 28
                        radius: Theme.brackets ? 0 : Theme.radiusSmall
                        fill: Theme.accent

                        Text {
                            anchors.centerIn: parent
                            text: "↑"
                            format: Text.PlainText
                            color: Theme.textOnAccent
                            font.size: 13
                            font.weight: Font.Bold
                        }
                    }
                }
            }

            // Bottom status bar with `statusbar` slot.
            Rectangle {
                id: statusBar
                x: 1
                y: win.height - win.statusH - 1
                width: Math.max(0, win.width - 2)
                height: win.statusH
                fill: Theme.surface

                Rectangle {
                    width: parent.width
                    height: 1
                    fill: Theme.divider
                }

                Text {
                    x: 12
                    anchors.verticalCenter: parent.verticalCenter
                    text: t`HAL-C2 · connected`
                    format: Text.PlainText
                    color: Theme.textMuted
                    font.family: Theme.mono
                    font.size: Theme.captionSize - 2
                }

                // SLOT 2: statusbar
                Rectangle {
                    id: statusSlot
                    readonly property bool active: diagram.activeSlot === 2
                    x: parent.width - width - 8
                    anchors.verticalCenter: parent.verticalCenter
                    width: statusSlotTxt.implicitWidth + 16
                    height: 22
                    radius: Theme.brackets ? 0 : 4
                    fill: active ? Theme.surfaceSelected : Theme.surfaceRaised
                    border.color: active ? Theme.accent : Theme.divider
                    border.width: active ? 2 : 1

                    Behavior on border.color {
                        enabled: !Theme.calm
                        ColorAnimation { duration: 90 }
                    }

                    Text {
                        id: statusSlotTxt
                        anchors.centerIn: parent
                        text: statusSlot.active ? (diagram.slotInfo[2] ?? K.noSlot).sample : "statusbar"
                        format: Text.PlainText
                        color: statusSlot.active ? Theme.accent : Theme.textMuted
                        font.family: Theme.mono
                        font.size: Theme.captionSize - 2
                        font.weight: statusSlot.active ? Font.DemiBold : Font.Normal
                        // The slot's picture, not a status: the pills above say which is picked.
                        Accessible.ignored: true
                    }

                    Tap {
                        gesturePolicy: Tap.ReleaseWithinBounds; longPressThreshold: 0
                        onTapped: {
                            diagram.userPicked = true;
                            diagram.activeSlot = 2;
                        }
                    } Hover { cursorShape: Cursor.PointingHand }
                }
            }

            // Snapping indicator badge showing Contribution { slot: "…" }
            Rectangle {
                id: snapBadge
                readonly property real targetX: diagram.activeSlot === 0
                    ? Math.min(win.width - width - 12, sideCol.x + 8)
                    : diagram.activeSlot === 1
                        ? Math.min(win.width - width - 12, centreCol.x + composerBox.x + composerSlot.x)
                        : Math.max(12, win.width - width - 10)
                readonly property real targetY: diagram.activeSlot === 0
                    ? sideCol.y + sidebarFooterSlot.y - height - 6
                    : diagram.activeSlot === 1
                        ? centreCol.y + composerBox.y - height - 6
                        : statusBar.y - height - 6

                x: targetX
                y: targetY
                width: snapTxt.implicitWidth + 16
                height: 24
                radius: Theme.brackets ? 0 : 12
                fill: Theme.accent

                Behavior on x {
                    enabled: !Theme.calm && diagram.placed
                    NumberAnimation { duration: 320; easing.type: Easing.OutCubic }
                }
                Behavior on y {
                    enabled: !Theme.calm && diagram.placed
                    NumberAnimation { duration: 320; easing.type: Easing.OutCubic }
                }

                Text {
                    id: snapTxt
                    anchors.centerIn: parent
                    text: "slot: \"" + diagram.current.name + "\""
                    format: Text.PlainText
                    color: Theme.textOnAccent
                    font.family: Theme.mono
                    font.size: Theme.captionSize - 2
                    font.weight: Font.DemiBold
                }
            }
        }

        // Caption summarizing the active slot.
        Text {
            width: parent.width
            text: t`${diagram.current.name} — ${diagram.current.where}. Click any slot above to snap a contribution in.`
            format: Text.PlainText
            color: Theme.textMuted
            font.family: Theme.sans
            font.size: Theme.captionSize
            lineHeightMode: Text.FixedHeight
            lineHeight: Theme.captionLine
            wrap: Text.Wrap
        }
    }
}
