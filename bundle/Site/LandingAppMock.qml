import Ljos.Ui
import Ljos.Core
import Ljos.Layout
import Site
import "../nav.js" as Nav
import "kinds.ts" as K

// A live, QML-drawn miniature of HAL-C2's desktop window: a thread
// sidebar with provider tags and status dots, a conversation pane where
// one agent delegates work to another provider, and a composer row with
// a switchable provider chip. Everything reads from Theme tokens so it
// re-skins live when the reader switches shells, and all motion settles
// cleanly under Theme.calm without ever shifting layout.
Item {
    id: mock

    property bool wide: true
    readonly property bool showSidebar: width >= 540
    readonly property int pad: wide ? Theme.m : Theme.xs
    readonly property int winRadius: Theme.brackets ? 0 : Theme.radius
    readonly property int washRadius: Theme.brackets ? 0 : Theme.radiusLarge + Math.round(pad / 2)
    readonly property bool live: !Theme.calm && Nav.inBrowser()

    // Subtle live state: blinking composer caret, pulsing active dot,
    // and a delegated task running to completion. Settled at step 2
    // during prerender and under Theme.calm.
    property bool caretOn: true
    property bool pulseOn: true
    property int step: 2
    property int composerIndex: 0

    readonly property list<K.Composer> composerProviders: [
        { name: t`Claude Code`, dot: Theme.accent2 },
        { name: t`Codex`, dot: Theme.accent },
        { name: t`Antigravity`, dot: Theme.accent3 }
    ]
    readonly property K.Composer activeComposer: composerProviders[composerIndex] ?? K.noComposer

    implicitHeight: wash.height
    height: implicitHeight

    Component.onCompleted: {
        if (mock.live)
            mock.step = 0;
    }
    onLiveChanged: {
        if (!live) {
            caretOn = true;
            pulseOn = true;
            step = 2;
        }
    }

    Timer {
        interval: 620
        running: mock.live
        repeat: true
        onTriggered: mock.caretOn = !mock.caretOn
    }
    Timer {
        interval: 920
        running: mock.live
        repeat: true
        onTriggered: mock.pulseOn = !mock.pulseOn
    }
    Timer {
        interval: mock.step === 2 ? 3600 : 2200
        running: mock.live
        repeat: true
        onTriggered: mock.step = (mock.step + 1) % 3
    }

    // Soft ambient wash behind the miniature window.
    Rectangle {
        id: wash
        width: mock.width
        height: windowFrame.height + 2 * mock.pad
        radius: mock.washRadius
        Accessible.ignored: true
        gradient: Gradient {
            orientation: Gradient.Horizontal
            GradientStop { position: 0.0; color: Theme.washStart }
            GradientStop { position: 1.0; color: Theme.washEnd }
        }
        border.color: Theme.brackets ? Theme.divider : "transparent"
        border.width: Theme.brackets ? 1 : 0
    }

    // Window elevation shadow & dark-mode glow.
    RectangularShadow {
        visible: Theme.shadowBlur > 0
        anchors.fill: windowFrame
        radius: mock.winRadius
        offset.y: Math.round(Theme.shadowY * 0.75)
        blur: Theme.shadowBlur
        spread: -Math.round(Theme.shadowBlur / 4)
        color: Theme.stageShadow
        Accessible.ignored: true
    }
    RectangularShadow {
        visible: !Theme.brackets
        anchors.fill: windowFrame
        radius: mock.winRadius
        blur: 28
        color: Theme.glow
        Accessible.ignored: true
    }

    // The miniature HAL-C2 window itself.
    Rectangle {
        id: windowFrame
        x: mock.pad
        y: mock.pad
        width: mock.width - 2 * mock.pad
        height: titleBar.height + bodyArea.height
        radius: mock.winRadius
        fill: Theme.paper
        border.color: Theme.brackets ? Theme.accent : Theme.stageEdge
        border.width: 1
        clip: true
        Accessible.role: Accessible.Pane
        Accessible.name: t`HAL-C2 desktop preview showing threads across providers and a delegated Codex task`

        // Title bar: brand marks, active branch, and live local MC indicator.
        Rectangle {
            id: titleBar
            width: parent.width
            height: 36
            fill: Theme.surface

            Row {
                x: Theme.s
                anchors.verticalCenter: parent.verticalCenter
                spacing: 6

                Repeater {
                    model: [Theme.accent3, Theme.accent2, Theme.accent]
                    Rectangle {
                        required property color modelData
                        width: 8
                        height: 8
                        radius: Theme.brackets ? 0 : 4
                        fill: modelData
                        opacity: 0.75
                        Accessible.ignored: true
                    }
                }
            }

            Row {
                x: Theme.s + 44
                anchors.verticalCenter: parent.verticalCenter
                spacing: Theme.xs
                width: Math.max(0, mcPill.x - x - Theme.xs)
                clip: true

                Text {
                    id: titleBrand
                    text: t`HAL-C2`
                    color: Theme.onCanvasStrong
                    font.family: Theme.mono
                    font.size: Theme.captionSize - 1
                    font.weight: Font.DemiBold
                    Layout.alignment: Align.VCenter
                }
                Text {
                    visible: mock.width >= 340
                    text: t`· feat/flows-editor`
                    color: Theme.textMuted
                    font.family: Theme.mono
                    font.size: Theme.captionSize - 1
                    elide: Text.ElideRight
                    Accessible.description: text
                    width: Math.max(0, parent.width - titleBrand.implicitWidth - Theme.xs)
                    Layout.alignment: Align.VCenter
                }
            }

            Rectangle {
                id: mcPill
                x: parent.width - width - Theme.s
                anchors.verticalCenter: parent.verticalCenter
                width: mcRow.implicitWidth + Theme.s
                height: 20
                radius: Theme.brackets ? 0 : 10
                fill: Theme.surfaceRaised
                border.color: Theme.divider
                border.width: 1

                Row {
                    id: mcRow
                    anchors.centerIn: parent
                    spacing: 5

                    Rectangle {
                        width: 6
                        height: 6
                        radius: Theme.brackets ? 0 : 3
                        fill: Theme.accent2
                        opacity: mock.live ? (mock.pulseOn ? 1.0 : 0.45) : 0.9
                        Layout.alignment: Align.VCenter
                        Behavior on opacity {
                            NumberAnimation { duration: 420; easing.type: Easing.InOutSine }
                        }
                    }
                    Text {
                        text: t`local MC`
                        color: Theme.textMuted
                        font.family: Theme.mono
                        font.size: Theme.captionSize - 2
                        Layout.alignment: Align.VCenter
                    }
                }
            }

            // Signature bright edge under the title bar.
            Rectangle {
                y: parent.height - 1
                width: parent.width
                height: 1
                fill: Theme.divider
            }
            Rectangle {
                y: parent.height - 1
                width: Math.min(180, parent.width)
                height: 1
                gradient: Gradient {
                    orientation: Gradient.Horizontal
                    GradientStop { position: 0.0; color: Theme.accent2 }
                    GradientStop { position: 0.5; color: Theme.accent }
                    GradientStop { position: 1.0; color: "transparent" }
                }
            }
        }

        // Main app body: sidebar + conversation pane on desktop,
        // compact thread bar + conversation pane on phone.
        Item {
            id: bodyArea
            y: titleBar.height
            width: parent.width
            height: mock.showSidebar
                ? Math.max(sidebarCol.implicitHeight + 2 * Theme.s, convoCol.implicitHeight + 2 * Theme.m)
                : compactThreads.height + convoCol.implicitHeight + 2 * Theme.s

            readonly property int sidebarWidth: mock.showSidebar ? 188 : 0

            // Compact thread strip on narrow screens (phone).
            Rectangle {
                id: compactThreads
                visible: !mock.showSidebar
                width: parent.width
                height: visible ? compactRow.implicitHeight + Theme.s : 0
                fill: Theme.surface

                Flow {
                    id: compactRow
                    x: Theme.s
                    y: Theme.xs
                    width: parent.width - 2 * Theme.s
                    spacing: Theme.xs

                    // Active parent thread chip
                    Rectangle {
                        width: c1Row.implicitWidth + Theme.s
                        height: 24
                        radius: Theme.brackets ? 0 : Theme.radiusSmall
                        fill: Theme.surfaceSelected
                        border.color: Theme.accent
                        border.width: 1

                        Row {
                            id: c1Row
                            anchors.centerIn: parent
                            spacing: 5
                            Rectangle {
                                width: 6
                                height: 6
                                radius: Theme.brackets ? 0 : 3
                                fill: Theme.accent2
                                Layout.alignment: Align.VCenter
                            }
                            Text {
                                text: t`Claude · Flow sockets`
                                color: Theme.text
                                font.family: Theme.mono
                                font.size: Theme.captionSize - 2
                                font.weight: Font.DemiBold
                                Layout.alignment: Align.VCenter
                            }
                        }
                    }

                    // Delegated Codex child thread chip
                    Rectangle {
                        width: c2Row.implicitWidth + Theme.s
                        height: 24
                        radius: Theme.brackets ? 0 : Theme.radiusSmall
                        fill: Theme.surfaceRaised
                        border.color: Theme.divider
                        border.width: 1

                        Row {
                            id: c2Row
                            anchors.centerIn: parent
                            spacing: 5
                            Rectangle {
                                width: 6
                                height: 6
                                radius: Theme.brackets ? 0 : 3
                                fill: mock.step === 2 ? Theme.accent : Theme.accent2
                                opacity: mock.step < 2 && mock.live ? (mock.pulseOn ? 1.0 : 0.35) : 1.0
                                Layout.alignment: Align.VCenter
                                Behavior on opacity {
                                    NumberAnimation { duration: 400; easing.type: Easing.InOutSine }
                                }
                            }
                            Text {
                                text: t`Codex · Review`
                                color: Theme.textMuted
                                font.family: Theme.mono
                                font.size: Theme.captionSize - 2
                                Layout.alignment: Align.VCenter
                            }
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

            // Wide sidebar: thread list across providers.
            Rectangle {
                id: sidebar
                visible: mock.showSidebar
                width: bodyArea.sidebarWidth
                height: parent.height
                fill: Theme.surface

                Column {
                    id: sidebarCol
                    x: Theme.xs
                    y: Theme.s
                    width: parent.width - 2 * Theme.xs
                    spacing: Theme.xxs

                    Text {
                        leftPadding: Theme.xs
                        bottomPadding: Theme.xxs
                        text: t`THREADS`
                        color: Theme.textMuted
                        font.family: Theme.mono
                        font.size: Theme.captionSize - 2
                        font.weight: Font.DemiBold
                        font.letterSpacing: 0.9
                    }

                    // Thread 1: selected parent thread (Claude)
                    Rectangle {
                        width: parent.width
                        height: t1Col.implicitHeight + Theme.s
                        radius: Theme.brackets ? 0 : Theme.radiusSmall
                        fill: Theme.surfaceSelected

                        Rectangle {
                            width: 2
                            height: parent.height - 10
                            y: 5
                            fill: Theme.accent
                        }
                        Column {
                            id: t1Col
                            x: Theme.xs + 4
                            y: 6
                            width: parent.width - x - Theme.xs
                            spacing: 3

                            Text {
                                width: parent.width
                                text: t`Flow node sockets`
                                color: Theme.onCanvasStrong
                                font.family: Theme.sans
                                font.size: Theme.captionSize
                                font.weight: Font.DemiBold
                                maximumLineCount: 1
                                elide: Text.ElideRight
                                Accessible.description: text
                            }
                            Row {
                                spacing: 5
                                Rectangle {
                                    width: 6
                                    height: 6
                                    radius: Theme.brackets ? 0 : 3
                                    fill: Theme.accent2
                                    opacity: mock.live ? (mock.pulseOn ? 1.0 : 0.45) : 1.0
                                    Layout.alignment: Align.VCenter
                                    Behavior on opacity {
                                        NumberAnimation { duration: 400; easing.type: Easing.InOutSine }
                                    }
                                }
                                Text {
                                    text: t`Claude`
                                    color: Theme.accent2Text
                                    font.family: Theme.mono
                                    font.size: Theme.captionSize - 2
                                    font.weight: Font.Medium
                                    Layout.alignment: Align.VCenter
                                }
                            }
                        }
                    }

                    // Thread 2: delegated child thread (Codex)
                    Rectangle {
                        width: parent.width
                        height: t2Col.implicitHeight + Theme.s
                        radius: Theme.brackets ? 0 : Theme.radiusSmall
                        fill: "transparent"

                        Column {
                            id: t2Col
                            x: Theme.s + 2
                            y: 6
                            width: parent.width - x - Theme.xs
                            spacing: 3

                            Text {
                                width: parent.width
                                text: t`↳ Review cycle guard`
                                color: Theme.text
                                font.family: Theme.sans
                                font.size: Theme.captionSize
                                maximumLineCount: 1
                                elide: Text.ElideRight
                                Accessible.description: text
                            }
                            Row {
                                spacing: 5
                                Rectangle {
                                    width: 6
                                    height: 6
                                    radius: Theme.brackets ? 0 : 3
                                    fill: mock.step === 2 ? Theme.accent : Theme.accent2
                                    opacity: mock.step < 2 && mock.live ? (mock.pulseOn ? 1.0 : 0.35) : 1.0
                                    Layout.alignment: Align.VCenter
                                    Behavior on opacity {
                                        NumberAnimation { duration: 400; easing.type: Easing.InOutSine }
                                    }
                                }
                                Text {
                                    text: mock.step === 2 ? t`Codex · done` : t`Codex · running`
                                    color: mock.step === 2 ? Theme.link : Theme.accent2Text
                                    font.family: Theme.mono
                                    font.size: Theme.captionSize - 2
                                    Layout.alignment: Align.VCenter
                                }
                            }
                        }
                    }

                    // Thread 3: Antigravity
                    Rectangle {
                        width: parent.width
                        height: t3Col.implicitHeight + Theme.s
                        radius: Theme.brackets ? 0 : Theme.radiusSmall
                        fill: "transparent"

                        Column {
                            id: t3Col
                            x: Theme.xs + 4
                            y: 6
                            width: parent.width - x - Theme.xs
                            spacing: 3

                            Text {
                                width: parent.width
                                text: t`Glass shell layout`
                                color: Theme.textMuted
                                font.family: Theme.sans
                                font.size: Theme.captionSize
                                maximumLineCount: 1
                                elide: Text.ElideRight
                                Accessible.description: text
                            }
                            Row {
                                spacing: 5
                                Rectangle {
                                    width: 6
                                    height: 6
                                    radius: Theme.brackets ? 0 : 3
                                    fill: Theme.accent3
                                    opacity: 0.75
                                    Layout.alignment: Align.VCenter
                                }
                                Text {
                                    text: t`Antigravity`
                                    color: Theme.textMuted
                                    font.family: Theme.mono
                                    font.size: Theme.captionSize - 2
                                    Layout.alignment: Align.VCenter
                                }
                            }
                        }
                    }

                    // Thread 4: Cursor
                    Rectangle {
                        width: parent.width
                        height: t4Col.implicitHeight + Theme.s
                        radius: Theme.brackets ? 0 : Theme.radiusSmall
                        fill: "transparent"

                        Column {
                            id: t4Col
                            x: Theme.xs + 4
                            y: 6
                            width: parent.width - x - Theme.xs
                            spacing: 3

                            Text {
                                width: parent.width
                                text: t`PR wake-up hooks`
                                color: Theme.textMuted
                                font.family: Theme.sans
                                font.size: Theme.captionSize
                                maximumLineCount: 1
                                elide: Text.ElideRight
                                Accessible.description: text
                            }
                            Row {
                                spacing: 5
                                Rectangle {
                                    width: 6
                                    height: 6
                                    radius: Theme.brackets ? 0 : 3
                                    fill: Theme.border
                                    Layout.alignment: Align.VCenter
                                }
                                Text {
                                    text: t`Cursor`
                                    color: Theme.textMuted
                                    font.family: Theme.mono
                                    font.size: Theme.captionSize - 2
                                    Layout.alignment: Align.VCenter
                                }
                            }
                        }
                    }

                    // Sidebar footer status line
                    Item { width: 1; height: Theme.xs }
                    Rectangle {
                        width: parent.width
                        height: 1
                        fill: Theme.divider
                    }
                    Text {
                        leftPadding: Theme.xs
                        topPadding: Theme.xxs
                        width: parent.width
                        text: mock.step === 2 ? t`worktree · 1 active` : t`worktree · 2 active`
                        color: Theme.textMuted
                        font.family: Theme.mono
                        font.size: Theme.captionSize - 2
                        maximumLineCount: 1
                        elide: Text.ElideRight
                        Accessible.description: text
                    }
                }
            }

            // Vertical divider between sidebar and conversation pane.
            Rectangle {
                visible: mock.showSidebar
                x: bodyArea.sidebarWidth
                width: 1
                height: parent.height
                fill: Theme.divider
            }

            // Conversation + composer pane.
            Item {
                id: convoPane
                x: mock.showSidebar ? bodyArea.sidebarWidth + 1 : 0
                y: mock.showSidebar ? 0 : compactThreads.height
                width: parent.width - x
                height: parent.height - y

                Column {
                    id: convoCol
                    x: mock.showSidebar ? Theme.m : Theme.s
                    y: mock.showSidebar ? Theme.m : Theme.s
                    width: parent.width - 2 * x
                    spacing: Theme.s

                    // Conversation header row
                    Item {
                        width: parent.width
                        height: Math.max(convoTitle.implicitHeight, handoffPill.height)

                        Text {
                            id: convoTitle
                            anchors.verticalCenter: parent.verticalCenter
                            width: Math.max(0, handoffPill.x - Theme.xs)
                            text: t`Flow node sockets`
                            color: Theme.onCanvasStrong
                            font.family: Theme.sans
                            font.size: Theme.captionSize + 2
                            font.weight: Font.DemiBold
                            maximumLineCount: 1
                            elide: Text.ElideRight
                            Accessible.description: text
                        }
                        Rectangle {
                            id: handoffPill
                            x: parent.width - width
                            anchors.verticalCenter: parent.verticalCenter
                            width: handoffText.implicitWidth + Theme.s
                            height: 22
                            radius: Theme.brackets ? 0 : 11
                            fill: Theme.surfaceRaised
                            border.color: Theme.divider
                            border.width: 1

                            Text {
                                id: handoffText
                                anchors.centerIn: parent
                                text: t`Claude → Codex`
                                color: Theme.textMuted
                                font.family: Theme.mono
                                font.size: Theme.captionSize - 2
                            }
                        }
                    }

                    // User prompt bubble
                    Rectangle {
                        width: parent.width
                        height: userMsg.implicitHeight + 2 * Theme.xs + 4
                        radius: Theme.brackets ? 0 : Theme.radiusSmall
                        fill: Theme.surface
                        border.color: Theme.divider
                        border.width: 1

                        Column {
                            id: userMsg
                            x: Theme.s
                            y: Theme.xs + 2
                            width: parent.width - 2 * Theme.s
                            spacing: 2

                            Text {
                                text: t`You`
                                color: Theme.textMuted
                                font.family: Theme.mono
                                font.size: Theme.captionSize - 2
                                font.weight: Font.Medium
                            }
                            Text {
                                width: parent.width
                                text: t`Wire typed sockets in the flow editor and have Codex verify the cycle guard.`
                                color: Theme.text
                                font.family: Theme.sans
                                font.size: Theme.captionSize
                                lineHeightMode: Text.FixedHeight
                                lineHeight: Theme.captionLine - 1
                                wrap: Text.WordWrap
                            }
                        }
                    }

                    // Agent response + live cross-provider delegation block
                    Column {
                        width: parent.width
                        spacing: Theme.xs

                        Row {
                            spacing: 6
                            Rectangle {
                                width: 7
                                height: 7
                                radius: Theme.brackets ? 0 : 4
                                fill: Theme.accent2
                                Layout.alignment: Align.VCenter
                            }
                            Text {
                                text: t`Claude Code`
                                color: Theme.accent2Text
                                font.family: Theme.sans
                                font.size: Theme.captionSize
                                font.weight: Font.DemiBold
                                Layout.alignment: Align.VCenter
                            }
                            Text {
                                text: t`· delegate_task`
                                color: Theme.textMuted
                                font.family: Theme.mono
                                font.size: Theme.captionSize - 2
                                Layout.alignment: Align.VCenter
                            }
                        }

                        Text {
                            width: parent.width
                            text: t`Wiring port types in the canvas now. Delegating the cycle guard review to Codex.`
                            color: Theme.text
                            font.family: Theme.sans
                            font.size: Theme.captionSize
                            lineHeightMode: Text.FixedHeight
                            lineHeight: Theme.captionLine - 1
                            wrap: Text.WordWrap
                        }

                        // Delegated child task card
                        Rectangle {
                            id: taskCard
                            width: parent.width
                            height: taskInner.implicitHeight + 2 * Theme.xs + 4
                            radius: Theme.brackets ? 0 : Theme.radiusSmall
                            fill: Theme.surfaceRaised
                            border.color: Theme.divider
                            border.width: 1
                            clip: true

                            // Left accent indicator bar
                            Rectangle {
                                width: 3
                                height: parent.height
                                fill: mock.step === 2 ? Theme.accent : Theme.accent2
                            }

                            Column {
                                id: taskInner
                                x: Theme.s + 2
                                y: Theme.xs + 2
                                width: parent.width - x - Theme.s
                                spacing: 4

                                Item {
                                    width: parent.width
                                    height: Math.max(taskLeft.implicitHeight, statusChip.height)

                                    Row {
                                        id: taskLeft
                                        anchors.verticalCenter: parent.verticalCenter
                                        spacing: 6
                                        width: Math.max(0, statusChip.x - Theme.xs)
                                        clip: true

                                        Rectangle {
                                            width: codexTag.implicitWidth + 10
                                            height: 18
                                            radius: Theme.brackets ? 0 : 4
                                            fill: Theme.surfaceSelected
                                            Layout.alignment: Align.VCenter

                                            Text {
                                                id: codexTag
                                                anchors.centerIn: parent
                                                text: t`Codex`
                                                color: Theme.link
                                                font.family: Theme.mono
                                                font.size: Theme.captionSize - 2
                                                font.weight: Font.DemiBold
                                            }
                                        }
                                        Text {
                                            text: t`Review cycle guard`
                                            color: Theme.onCanvasStrong
                                            font.family: Theme.sans
                                            font.size: Theme.captionSize
                                            font.weight: Font.Medium
                                            maximumLineCount: 1
                                            elide: Text.ElideRight
                                            Accessible.description: text
                                            width: Math.max(0, parent.width - codexTag.implicitWidth - 16)
                                            Layout.alignment: Align.VCenter
                                        }
                                    }

                                    // Fixed-width status badge to prevent any horizontal jump.
                                    Rectangle {
                                        id: statusChip
                                        x: parent.width - width
                                        anchors.verticalCenter: parent.verticalCenter
                                        width: 80
                                        height: 20
                                        radius: Theme.brackets ? 0 : 10
                                        fill: Theme.surface
                                        border.color: mock.step === 2 ? Theme.accent : Theme.divider
                                        border.width: 1

                                        Row {
                                            anchors.centerIn: parent
                                            spacing: 4

                                            Rectangle {
                                                width: 6
                                                height: 6
                                                radius: Theme.brackets ? 0 : 3
                                                fill: mock.step === 2 ? Theme.accent : Theme.accent2
                                                opacity: mock.step < 2 && mock.live ? (mock.pulseOn ? 1.0 : 0.35) : 1.0
                                                Layout.alignment: Align.VCenter
                                                Behavior on opacity {
                                                    NumberAnimation { duration: 400; easing.type: Easing.InOutSine }
                                                }
                                            }
                                            Text {
                                                text: mock.step === 2 ? t`Done` : t`Running`
                                                color: mock.step === 2 ? Theme.link : Theme.accent2Text
                                                font.family: Theme.mono
                                                font.size: Theme.captionSize - 2
                                                font.weight: Font.DemiBold
                                                Layout.alignment: Align.VCenter
                                            }
                                        }
                                    }
                                }

                                // Single fixed line of task output: never wraps or changes height.
                                Text {
                                    width: parent.width
                                    text: mock.step === 0
                                        ? t`Reading typed port definitions…`
                                        : mock.step === 1
                                            ? t`Checking cycle refusal on graph wiring…`
                                            : t`Cycle guard verified · woke parent thread`
                                    color: Theme.textMuted
                                    font.family: Theme.mono
                                    font.size: Theme.captionSize - 2
                                    maximumLineCount: 1
                                    elide: Text.ElideRight
                                    Accessible.description: text
                                }
                            }
                        }
                    }

                    // Composer row with blinking caret & interactive provider chip.
                    Rectangle {
                        width: parent.width
                        height: composerCol.implicitHeight + 2 * Theme.xs + 4
                        radius: Theme.brackets ? 0 : Theme.radiusSmall
                        fill: Theme.surface
                        border.color: Theme.border
                        border.width: 1

                        Column {
                            id: composerCol
                            x: Theme.s
                            y: Theme.xs + 2
                            width: parent.width - 2 * Theme.s
                            spacing: Theme.xs

                            Row {
                                width: parent.width
                                spacing: 2

                                Text {
                                    text: t`Message or switch provider…`
                                    color: Theme.textMuted
                                    font.family: Theme.sans
                                    font.size: Theme.captionSize
                                    maximumLineCount: 1
                                    elide: Text.ElideRight
                                    Accessible.description: text
                                    width: Math.min(implicitWidth, parent.width - 8)
                                    Layout.alignment: Align.VCenter
                                }
                                Rectangle {
                                    width: 2
                                    height: 14
                                    fill: Theme.accent
                                    opacity: mock.live ? (mock.caretOn ? 1.0 : 0.0) : 0.65
                                    Layout.alignment: Align.VCenter
                                    Accessible.ignored: true
                                    Behavior on opacity {
                                        NumberAnimation { duration: 120 }
                                    }
                                }
                            }

                            Item {
                                width: parent.width
                                height: Theme.narrow ? Theme.target : 26

                                // Clickable provider/model chip
                                Rectangle {
                                    id: providerChip
                                    anchors.verticalCenter: parent.verticalCenter
                                    width: chipRow.implicitWidth + (Theme.narrow ? Theme.l : Theme.s + 4)
                                    height: Theme.narrow ? Theme.target : 24
                                    radius: Theme.brackets ? 0 : height / 2
                                    fill: chipArea.pressed ? Theme.surfacePressed : chipArea.containsMouse ? Theme.surfaceHover : Theme.surfaceSelected
                                    border.color: providerChip.activeFocus ? Theme.focusRing : Theme.divider
                                    border.width: providerChip.activeFocus ? 2 : 1
                                    activeFocusOnTab: true
                                    Accessible.role: Accessible.Button
                                    Accessible.name: t`Switch preview composer provider`
                                    Accessible.onPressAction: () => mock.composerIndex = (mock.composerIndex + 1) % mock.composerProviders.length
                                    Keys.onPressed: (event) => {
                                        if (event.key === Key.Return || event.key === Key.Enter || event.key === Key.Space) {
                                            mock.composerIndex = (mock.composerIndex + 1) % mock.composerProviders.length;
                                            event.accepted = true;
                                        }
                                    }

                                    Row {
                                        id: chipRow
                                        anchors.centerIn: parent
                                        spacing: 5

                                        Rectangle {
                                            width: 6
                                            height: 6
                                            radius: Theme.brackets ? 0 : 3
                                            fill: mock.activeComposer.dot
                                            Layout.alignment: Align.VCenter
                                        }
                                        Text {
                                            text: mock.activeComposer.name
                                            color: Theme.text
                                            font.family: Theme.mono
                                            font.size: Theme.captionSize - 2
                                            font.weight: Font.Medium
                                            Layout.alignment: Align.VCenter
                                        }
                                        Text {
                                            text: "▾"
                                            color: Theme.textMuted
                                            font.family: Theme.sans
                                            font.size: Theme.captionSize - 2
                                            Layout.alignment: Align.VCenter
                                        }
                                    }
                                    PointerArea {
                                        id: chipArea
                                        anchors.fill: parent
                                        hoverEnabled: true
                                        cursorShape: Cursor.PointingHand
                                        Accessible.ignored: true
                                        onClicked: mock.composerIndex = (mock.composerIndex + 1) % mock.composerProviders.length
                                    }
                                }

                                // Send button indicator
                                Rectangle {
                                    x: parent.width - width
                                    anchors.verticalCenter: parent.verticalCenter
                                    width: 26
                                    height: 24
                                    radius: Theme.brackets ? 0 : 6
                                    fill: Theme.accent
                                    Accessible.ignored: true

                                    Text {
                                        anchors.centerIn: parent
                                        text: "↑"
                                        color: Theme.textOnAccent
                                        font.family: Theme.sans
                                        font.size: Theme.captionSize
                                        font.weight: Font.Bold
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}
