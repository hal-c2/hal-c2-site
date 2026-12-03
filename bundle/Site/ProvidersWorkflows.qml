import QtQuick
import Site
import Ljos.Core

// "Four ways to use more than one" — the heart of /providers/.
// Each workflow pairs short, calm prose with a theme-driven QML diagram
// on a stage surface that adapts cleanly from 302px phone widths to wide
// desktop layouts across all four shells and both colour schemes.
Column {
    id: workflows

    property bool wide: true
    readonly property bool split: width >= 780
    readonly property int gap: wide ? Theme.xl : Theme.l

    spacing: wide ? Theme.xl : Theme.l

    // -----------------------------------------------------------------
    // 01 · Pick per thread or per message
    // -----------------------------------------------------------------
    Panel {
        id: way1
        width: workflows.width
        padding: workflows.wide ? Theme.xl : Theme.l
        raised: true

        readonly property int proseWidth: workflows.split ? Math.round(innerWidth * 0.44) : innerWidth
        readonly property int stageWidth: workflows.split ? innerWidth - proseWidth - Theme.xl : innerWidth

        Item {
            width: way1.innerWidth
            height: workflows.split ? Math.max(way1Prose.implicitHeight, way1Stage.height) : way1Prose.implicitHeight + Theme.l + way1Stage.height

            Column {
                id: way1Prose
                width: way1.proseWidth
                y: workflows.split ? Math.max(0, Math.round((parent.height - implicitHeight) / 2)) : 0
                spacing: Theme.s

                Row {
                    spacing: Theme.s
                    Text {
                        text: "01"
                        color: Theme.accent
                        font.family: Theme.mono
                        font.pixelSize: Theme.captionSize
                        font.weight: Font.DemiBold
                        anchors.verticalCenter: parent.verticalCenter
                    }
                    Rectangle {
                        width: 28
                        height: 1
                        color: Theme.accent
                        opacity: 0.55
                        anchors.verticalCenter: parent.verticalCenter
                    }
                }
                Heading {
                    width: parent.width
                    level: "headline"
                    headingLevel: 3
                    wide: workflows.wide
                    text: t`Pick per thread, or per message`
                }
                Text {
                    width: parent.width
                    text: t`Start one thread on Claude Code and another on Codex, or switch provider and model right in the composer before sending your next message. Everything stays in one sidebar.`
                    color: Theme.textMuted
                    font.family: Theme.sans
                    font.pixelSize: Theme.bodySize
                    lineHeightMode: Text.FixedHeight
                    lineHeight: Theme.bodyLine
                    wrapMode: Text.Wrap
                }
            }

            // Diagram 1: Sidebar threads + per-message composer selector.
            Rectangle {
                id: way1Stage
                x: workflows.split ? way1.proseWidth + Theme.xl : 0
                y: workflows.split ? Math.max(0, Math.round((parent.height - height) / 2)) : way1Prose.implicitHeight + Theme.l
                width: way1.stageWidth
                height: d1Col.implicitHeight + 2 * Theme.m
                radius: Theme.radius
                color: Theme.stage
                border.width: 1
                border.color: Theme.stageEdge

                Column {
                    id: d1Col
                    x: Theme.m
                    y: Theme.m
                    width: parent.width - 2 * Theme.m
                    spacing: Theme.s

                    Text {
                        width: parent.width
                        text: t`THREADS`
                        color: Theme.textMuted
                        font.family: Theme.mono
                        font.pixelSize: 11
                        font.weight: Font.DemiBold
                        font.letterSpacing: 1.0
                    }

                    // Thread row 1
                    Rectangle {
                        width: parent.width
                        height: t1Row.implicitHeight + 16
                        radius: Theme.radiusSmall
                        color: Theme.surface
                        border.width: 1
                        border.color: Theme.divider

                        Flow {
                            id: t1Row
                            x: Theme.s
                            y: 8
                            width: parent.width - 2 * Theme.s
                            spacing: Theme.xs

                            Rectangle {
                                width: 8
                                height: 8
                                radius: 4
                                y: 6
                                color: Theme.accent
                            }
                            Text {
                                text: t`auth-refactor`
                                color: Theme.onCanvasStrong
                                font.family: Theme.mono
                                font.pixelSize: Theme.captionSize
                                font.weight: Font.DemiBold
                                lineHeightMode: Text.FixedHeight
                                lineHeight: 20
                            }
                            Text {
                                text: t`· Claude Code`
                                color: Theme.textMuted
                                font.family: Theme.sans
                                font.pixelSize: Theme.captionSize
                                lineHeightMode: Text.FixedHeight
                                lineHeight: 20
                            }
                        }
                    }

                    // Thread row 2
                    Rectangle {
                        width: parent.width
                        height: t2Row.implicitHeight + 16
                        radius: Theme.radiusSmall
                        color: Theme.surface
                        border.width: 1
                        border.color: Theme.divider

                        Flow {
                            id: t2Row
                            x: Theme.s
                            y: 8
                            width: parent.width - 2 * Theme.s
                            spacing: Theme.xs

                            Rectangle {
                                width: 8
                                height: 8
                                radius: 4
                                y: 6
                                color: Theme.accent2
                            }
                            Text {
                                text: t`api-tests`
                                color: Theme.onCanvasStrong
                                font.family: Theme.mono
                                font.pixelSize: Theme.captionSize
                                font.weight: Font.DemiBold
                                lineHeightMode: Text.FixedHeight
                                lineHeight: 20
                            }
                            Text {
                                text: t`· Codex`
                                color: Theme.textMuted
                                font.family: Theme.sans
                                font.pixelSize: Theme.captionSize
                                lineHeightMode: Text.FixedHeight
                                lineHeight: 20
                            }
                        }
                    }

                    Rectangle {
                        width: parent.width
                        height: 1
                        color: Theme.divider
                    }

                    // Composer bar showing per-message provider switch
                    Rectangle {
                        width: parent.width
                        height: compCol.implicitHeight + 20
                        radius: Theme.radiusSmall
                        color: Theme.surfaceRaised
                        border.width: 1
                        border.color: Theme.accent

                        Column {
                            id: compCol
                            x: Theme.s
                            y: 10
                            width: parent.width - 2 * Theme.s
                            spacing: Theme.xs

                            Text {
                                width: parent.width
                                text: t`Next message`
                                color: Theme.textMuted
                                font.family: Theme.sans
                                font.pixelSize: Theme.captionSize
                                wrapMode: Text.Wrap
                            }

                            Flow {
                                width: parent.width
                                spacing: Theme.xs

                                Item {
                                    width: pick1.implicitWidth + 16
                                    height: 24
                                    Rectangle {
                                        anchors.fill: parent
                                        radius: Theme.radiusSmall
                                        color: Theme.accent
                                        opacity: Theme.dark ? 0.2 : 0.14
                                        border.width: 1
                                        border.color: Theme.accent
                                    }
                                    Text {
                                        id: pick1
                                        anchors.centerIn: parent
                                        text: t`Cursor ▾`
                                        color: Theme.accent
                                        font.family: Theme.mono
                                        font.pixelSize: Theme.captionSize
                                        font.weight: Font.DemiBold
                                    }
                                }

                                Item {
                                    width: pick2.implicitWidth + 16
                                    height: 24
                                    Rectangle {
                                        anchors.fill: parent
                                        radius: Theme.radiusSmall
                                        color: Theme.surface
                                        border.width: 1
                                        border.color: Theme.divider
                                    }
                                    Text {
                                        id: pick2
                                        anchors.centerIn: parent
                                        text: t`Model selector`
                                        color: Theme.textMuted
                                        font.family: Theme.mono
                                        font.pixelSize: Theme.captionSize
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }
    }

    // -----------------------------------------------------------------
    // 02 · Switch mid-thread with a context handoff
    // -----------------------------------------------------------------
    Panel {
        id: way2
        width: workflows.width
        padding: workflows.wide ? Theme.xl : Theme.l
        raised: true

        readonly property int proseWidth: workflows.split ? Math.round(innerWidth * 0.44) : innerWidth
        readonly property int stageWidth: workflows.split ? innerWidth - proseWidth - Theme.xl : innerWidth

        Item {
            width: way2.innerWidth
            height: workflows.split ? Math.max(way2Prose.implicitHeight, way2Stage.height) : way2Prose.implicitHeight + Theme.l + way2Stage.height

            Column {
                id: way2Prose
                x: workflows.split ? way2.stageWidth + Theme.xl : 0
                y: workflows.split ? Math.max(0, Math.round((parent.height - implicitHeight) / 2)) : 0
                width: way2.proseWidth
                spacing: Theme.s

                Row {
                    spacing: Theme.s
                    Text {
                        text: "02"
                        color: Theme.accent3
                        font.family: Theme.mono
                        font.pixelSize: Theme.captionSize
                        font.weight: Font.DemiBold
                        anchors.verticalCenter: parent.verticalCenter
                    }
                    Rectangle {
                        width: 28
                        height: 1
                        color: Theme.accent3
                        opacity: 0.55
                        anchors.verticalCenter: parent.verticalCenter
                    }
                }
                Heading {
                    width: parent.width
                    level: "headline"
                    headingLevel: 3
                    wide: workflows.wide
                    text: t`Switch mid-thread with a context handoff`
                }
                Text {
                    width: parent.width
                    textFormat: Text.RichText
                    text: t`Hand an active thread to another provider whenever you want a second pair of eyes. Switching back resumes the earlier provider’s own session and injects an explicit, auditable handoff summary of the runs it missed. Cycle providers anytime with <code>mod+shift+↑/↓</code>.`
                    color: Theme.textMuted
                    font.family: Theme.sans
                    font.pixelSize: Theme.bodySize
                    lineHeightMode: Text.FixedHeight
                    lineHeight: Theme.bodyLine
                    wrapMode: Text.Wrap
                }
            }

            // Diagram 2: Alternating provider timeline with handoff summary chip.
            Rectangle {
                id: way2Stage
                x: 0
                y: workflows.split ? Math.max(0, Math.round((parent.height - height) / 2)) : way2Prose.implicitHeight + Theme.l
                width: way2.stageWidth
                height: d2Col.implicitHeight + 2 * Theme.m
                radius: Theme.radius
                color: Theme.stage
                border.width: 1
                border.color: Theme.stageEdge

                Column {
                    id: d2Col
                    x: Theme.m
                    y: Theme.m
                    width: parent.width - 2 * Theme.m
                    spacing: 0

                    // Turn 1: Claude Code
                    Rectangle {
                        width: parent.width
                        height: turn1Col.implicitHeight + 16
                        radius: Theme.radiusSmall
                        color: Theme.surface
                        border.width: 1
                        border.color: Theme.divider

                        Column {
                            id: turn1Col
                            x: Theme.s
                            y: 8
                            width: parent.width - 2 * Theme.s
                            spacing: 2

                            Row {
                                spacing: Theme.xs
                                Rectangle { width: 8; height: 8; radius: 4; color: Theme.accent; anchors.verticalCenter: parent.verticalCenter }
                                Text {
                                    text: t`Claude Code`
                                    color: Theme.onCanvasStrong
                                    font.family: Theme.mono
                                    font.pixelSize: Theme.captionSize
                                    font.weight: Font.DemiBold
                                }
                            }
                            Text {
                                width: parent.width
                                text: t`Drafts the plan and edits the schema`
                                color: Theme.textMuted
                                font.family: Theme.sans
                                font.pixelSize: Theme.captionSize
                                lineHeightMode: Text.FixedHeight
                                lineHeight: Theme.captionLine
                                wrapMode: Text.Wrap
                            }
                        }
                    }

                    // Connector
                    Item {
                        width: parent.width
                        height: 16
                        Rectangle { x: 18; width: 2; height: parent.height; color: Theme.divider }
                    }

                    // Turn 2: Codex
                    Rectangle {
                        width: parent.width
                        height: turn2Col.implicitHeight + 16
                        radius: Theme.radiusSmall
                        color: Theme.surface
                        border.width: 1
                        border.color: Theme.divider

                        Column {
                            id: turn2Col
                            x: Theme.s
                            y: 8
                            width: parent.width - 2 * Theme.s
                            spacing: 2

                            Row {
                                spacing: Theme.xs
                                Rectangle { width: 8; height: 8; radius: 4; color: Theme.accent2; anchors.verticalCenter: parent.verticalCenter }
                                Text {
                                    text: t`Codex`
                                    color: Theme.onCanvasStrong
                                    font.family: Theme.mono
                                    font.pixelSize: Theme.captionSize
                                    font.weight: Font.DemiBold
                                }
                            }
                            Text {
                                width: parent.width
                                text: t`Reviews the diff and fixes edge cases`
                                color: Theme.textMuted
                                font.family: Theme.sans
                                font.pixelSize: Theme.captionSize
                                lineHeightMode: Text.FixedHeight
                                lineHeight: Theme.captionLine
                                wrapMode: Text.Wrap
                            }
                        }
                    }

                    // Connector + Handoff summary chip
                    Item {
                        width: parent.width
                        height: handoffChip.height + 16

                        Rectangle { x: 18; width: 2; height: parent.height; color: Theme.accent3; opacity: 0.5 }

                        Item {
                            id: handoffChip
                            x: 30
                            y: 8
                            width: Math.min(parent.width - 30, handoffText.implicitWidth + 24)
                            height: handoffText.implicitHeight + 10

                            Rectangle {
                                anchors.fill: parent
                                radius: Theme.radiusSmall
                                color: Theme.accent3
                                opacity: Theme.dark ? 0.16 : 0.10
                                border.width: 1
                                border.color: Theme.accent3
                            }
                            Text {
                                id: handoffText
                                x: 12
                                y: 5
                                width: Math.min(parent.parent.width - 54, implicitWidth)
                                text: t`Handoff · summary of missed turns injected`
                                color: Theme.dark ? Theme.accent3 : Theme.onCanvasStrong
                                font.family: Theme.mono
                                font.pixelSize: 11
                                font.weight: Font.DemiBold
                                wrapMode: Text.Wrap
                            }
                        }
                    }

                    // Turn 3: Claude Code resumed
                    Rectangle {
                        width: parent.width
                        height: turn3Col.implicitHeight + 16
                        radius: Theme.radiusSmall
                        color: Theme.surfaceRaised
                        border.width: 1
                        border.color: Theme.accent

                        Column {
                            id: turn3Col
                            x: Theme.s
                            y: 8
                            width: parent.width - 2 * Theme.s
                            spacing: 2

                            Flow {
                                width: parent.width
                                spacing: Theme.xs
                                Rectangle { width: 8; height: 8; radius: 4; y: 5; color: Theme.accent }
                                Text {
                                    text: t`Claude Code`
                                    color: Theme.onCanvasStrong
                                    font.family: Theme.mono
                                    font.pixelSize: Theme.captionSize
                                    font.weight: Font.DemiBold
                                }
                                Text {
                                    text: t`· session resumed`
                                    color: Theme.accent
                                    font.family: Theme.mono
                                    font.pixelSize: 11
                                    y: 1
                                }
                            }
                            Text {
                                width: parent.width
                                text: t`Continues with full context of what Codex changed`
                                color: Theme.textMuted
                                font.family: Theme.sans
                                font.pixelSize: Theme.captionSize
                                lineHeightMode: Text.FixedHeight
                                lineHeight: Theme.captionLine
                                wrapMode: Text.Wrap
                            }
                        }
                    }

                    // Shortcut hint
                    Item { width: 1; height: Theme.s }
                    Text {
                        width: parent.width
                        text: t`Cycle providers · mod+shift+↑/↓`
                        color: Theme.textMuted
                        font.family: Theme.mono
                        font.pixelSize: 11
                        wrapMode: Text.Wrap
                    }
                }
            }
        }
    }

    // -----------------------------------------------------------------
    // 03 · Delegate across providers
    // -----------------------------------------------------------------
    Panel {
        id: way3
        width: workflows.width
        padding: workflows.wide ? Theme.xl : Theme.l
        raised: true

        readonly property int proseWidth: workflows.split ? Math.round(innerWidth * 0.44) : innerWidth
        readonly property int stageWidth: workflows.split ? innerWidth - proseWidth - Theme.xl : innerWidth

        Item {
            width: way3.innerWidth
            height: workflows.split ? Math.max(way3Prose.implicitHeight, way3Stage.height) : way3Prose.implicitHeight + Theme.l + way3Stage.height

            Column {
                id: way3Prose
                width: way3.proseWidth
                y: workflows.split ? Math.max(0, Math.round((parent.height - implicitHeight) / 2)) : 0
                spacing: Theme.s

                Row {
                    spacing: Theme.s
                    Text {
                        text: "03"
                        color: Theme.accent2Text
                        font.family: Theme.mono
                        font.pixelSize: Theme.captionSize
                        font.weight: Font.DemiBold
                        anchors.verticalCenter: parent.verticalCenter
                    }
                    Rectangle {
                        width: 28
                        height: 1
                        color: Theme.accent2
                        opacity: 0.65
                        anchors.verticalCenter: parent.verticalCenter
                    }
                }
                Heading {
                    width: parent.width
                    level: "headline"
                    headingLevel: 3
                    wide: workflows.wide
                    text: t`Delegate across providers`
                }
                Text {
                    width: parent.width
                    textFormat: Text.RichText
                    text: t`A thread on one provider can call <code>delegate_task</code> to start child threads on others—Claude handing a review to Codex while another agent implements a slice. Children show in the Agents panel and wake the parent when they finish.`
                    color: Theme.textMuted
                    font.family: Theme.sans
                    font.pixelSize: Theme.bodySize
                    lineHeightMode: Text.FixedHeight
                    lineHeight: Theme.bodyLine
                    wrapMode: Text.Wrap
                }
            }

            // Diagram 3: Parent -> child task tree diagram.
            Rectangle {
                id: way3Stage
                x: workflows.split ? way3.proseWidth + Theme.xl : 0
                y: workflows.split ? Math.max(0, Math.round((parent.height - height) / 2)) : way3Prose.implicitHeight + Theme.l
                width: way3.stageWidth
                height: d3Col.implicitHeight + 2 * Theme.m
                radius: Theme.radius
                color: Theme.stage
                border.width: 1
                border.color: Theme.stageEdge

                readonly property bool sideBySideChildren: (width - 2 * Theme.m) >= 340

                Column {
                    id: d3Col
                    x: Theme.m
                    y: Theme.m
                    width: parent.width - 2 * Theme.m
                    spacing: 0

                    // Parent node
                    Rectangle {
                        width: parent.width
                        height: parentNodeCol.implicitHeight + 18
                        radius: Theme.radiusSmall
                        color: Theme.surfaceRaised
                        border.width: 1
                        border.color: Theme.accent

                        Column {
                            id: parentNodeCol
                            x: Theme.s
                            y: 9
                            width: parent.width - 2 * Theme.s
                            spacing: 3

                            Flow {
                                width: parent.width
                                spacing: Theme.xs
                                Rectangle { width: 8; height: 8; radius: 4; y: 5; color: Theme.accent }
                                Text {
                                    text: t`Parent thread · Claude Code`
                                    color: Theme.onCanvasStrong
                                    font.family: Theme.mono
                                    font.pixelSize: Theme.captionSize
                                    font.weight: Font.DemiBold
                                }
                            }
                            Text {
                                width: parent.width
                                text: t`delegate_task → wakes when children finish`
                                color: Theme.textMuted
                                font.family: Theme.sans
                                font.pixelSize: Theme.captionSize
                                wrapMode: Text.Wrap
                            }
                        }
                    }

                    // Tree connector lines
                    Item {
                        width: parent.width
                        height: way3Stage.sideBySideChildren ? 28 : 18

                        // Stem down from parent center
                        Rectangle {
                            x: way3Stage.sideBySideChildren ? Math.round(parent.width / 2) - 1 : 20
                            y: 0
                            width: 2
                            height: way3Stage.sideBySideChildren ? 14 : parent.height
                            color: Theme.accent
                            opacity: 0.55
                        }
                        // Horizontal crossbar on wide stage
                        Rectangle {
                            visible: way3Stage.sideBySideChildren
                            x: Math.round(parent.width * 0.25)
                            y: 13
                            width: Math.round(parent.width * 0.5)
                            height: 2
                            color: Theme.accent
                            opacity: 0.55
                        }
                        // Left drop
                        Rectangle {
                            visible: way3Stage.sideBySideChildren
                            x: Math.round(parent.width * 0.25)
                            y: 14
                            width: 2
                            height: 14
                            color: Theme.accent
                            opacity: 0.55
                        }
                        // Right drop
                        Rectangle {
                            visible: way3Stage.sideBySideChildren
                            x: Math.round(parent.width * 0.75) - 2
                            y: 14
                            width: 2
                            height: 14
                            color: Theme.accent
                            opacity: 0.55
                        }
                    }

                    // Two child nodes
                    Grid {
                        width: parent.width
                        columns: way3Stage.sideBySideChildren ? 2 : 1
                        columnSpacing: Theme.s
                        rowSpacing: Theme.s

                        readonly property int childW: way3Stage.sideBySideChildren ? Math.floor((width - Theme.s) / 2) : width
                        readonly property int childH: Math.max(child1Col.implicitHeight, child2Col.implicitHeight) + 18

                        Rectangle {
                            width: parent.childW
                            height: way3Stage.sideBySideChildren ? parent.childH : child1Col.implicitHeight + 18
                            radius: Theme.radiusSmall
                            color: Theme.surface
                            border.width: 1
                            border.color: Theme.divider

                            Column {
                                id: child1Col
                                x: Theme.s
                                y: 9
                                width: parent.width - 2 * Theme.s
                                spacing: 4

                                Row {
                                    spacing: Theme.xs
                                    Rectangle { width: 8; height: 8; radius: 4; color: Theme.accent2; anchors.verticalCenter: parent.verticalCenter }
                                    Text {
                                        text: t`Codex`
                                        color: Theme.onCanvasStrong
                                        font.family: Theme.mono
                                        font.pixelSize: Theme.captionSize
                                        font.weight: Font.DemiBold
                                    }
                                }
                                Text {
                                    width: parent.width
                                    text: t`Review changes & report findings`
                                    color: Theme.textMuted
                                    font.family: Theme.sans
                                    font.pixelSize: Theme.captionSize
                                    lineHeightMode: Text.FixedHeight
                                    lineHeight: Theme.captionLine
                                    wrapMode: Text.Wrap
                                }
                                Text {
                                    width: parent.width
                                    text: t`Agents panel · child`
                                    color: Theme.accent2Text
                                    font.family: Theme.mono
                                    font.pixelSize: 11
                                    wrapMode: Text.Wrap
                                }
                            }
                        }

                        Rectangle {
                            width: parent.childW
                            height: way3Stage.sideBySideChildren ? parent.childH : child2Col.implicitHeight + 18
                            radius: Theme.radiusSmall
                            color: Theme.surface
                            border.width: 1
                            border.color: Theme.divider

                            Column {
                                id: child2Col
                                x: Theme.s
                                y: 9
                                width: parent.width - 2 * Theme.s
                                spacing: 4

                                Row {
                                    spacing: Theme.xs
                                    Rectangle { width: 8; height: 8; radius: 4; color: Theme.accent3; anchors.verticalCenter: parent.verticalCenter }
                                    Text {
                                        text: t`Antigravity`
                                        color: Theme.onCanvasStrong
                                        font.family: Theme.mono
                                        font.pixelSize: Theme.captionSize
                                        font.weight: Font.DemiBold
                                    }
                                }
                                Text {
                                    width: parent.width
                                    text: t`Implement parallel slice`
                                    color: Theme.textMuted
                                    font.family: Theme.sans
                                    font.pixelSize: Theme.captionSize
                                    lineHeightMode: Text.FixedHeight
                                    lineHeight: Theme.captionLine
                                    wrapMode: Text.Wrap
                                }
                                Text {
                                    width: parent.width
                                    text: t`Agents panel · child`
                                    color: Theme.accent3
                                    font.family: Theme.mono
                                    font.pixelSize: 11
                                    wrapMode: Text.Wrap
                                }
                            }
                        }
                    }
                }
            }
        }
    }

    // -----------------------------------------------------------------
    // 04 · Several accounts per provider, and several machines
    // -----------------------------------------------------------------
    Panel {
        id: way4
        width: workflows.width
        padding: workflows.wide ? Theme.xl : Theme.l
        raised: true

        readonly property int proseWidth: workflows.split ? Math.round(innerWidth * 0.44) : innerWidth
        readonly property int stageWidth: workflows.split ? innerWidth - proseWidth - Theme.xl : innerWidth

        Item {
            width: way4.innerWidth
            height: workflows.split ? Math.max(way4Prose.implicitHeight, way4Stage.height) : way4Prose.implicitHeight + Theme.l + way4Stage.height

            Column {
                id: way4Prose
                x: workflows.split ? way4.stageWidth + Theme.xl : 0
                y: workflows.split ? Math.max(0, Math.round((parent.height - implicitHeight) / 2)) : 0
                width: way4.proseWidth
                spacing: Theme.s

                Row {
                    spacing: Theme.s
                    Text {
                        text: "04"
                        color: Theme.accent
                        font.family: Theme.mono
                        font.pixelSize: Theme.captionSize
                        font.weight: Font.DemiBold
                        anchors.verticalCenter: parent.verticalCenter
                    }
                    Rectangle {
                        width: 28
                        height: 1
                        color: Theme.accent
                        opacity: 0.55
                        anchors.verticalCenter: parent.verticalCenter
                    }
                }
                Heading {
                    width: parent.width
                    level: "headline"
                    headingLevel: 3
                    wide: workflows.wide
                    text: t`Several accounts, and several machines`
                }
                Text {
                    width: parent.width
                    text: t`Add work and personal accounts side by side for the same provider. Run an MC on each of your machines and cluster them so they share one sidebar and move threads between hosts.`
                    color: Theme.textMuted
                    font.family: Theme.sans
                    font.pixelSize: Theme.bodySize
                    lineHeightMode: Text.FixedHeight
                    lineHeight: Theme.bodyLine
                    wrapMode: Text.Wrap
                }
            }

            // Diagram 4: Clustered MCs with multiple accounts per provider.
            Rectangle {
                id: way4Stage
                x: 0
                y: workflows.split ? Math.max(0, Math.round((parent.height - height) / 2)) : way4Prose.implicitHeight + Theme.l
                width: way4.stageWidth
                height: d4Col.implicitHeight + 2 * Theme.m
                radius: Theme.radius
                color: Theme.stage
                border.width: 1
                border.color: Theme.stageEdge

                Column {
                    id: d4Col
                    x: Theme.m
                    y: Theme.m
                    width: parent.width - 2 * Theme.m
                    spacing: 0

                    // Machine A
                    Rectangle {
                        width: parent.width
                        height: hostACol.implicitHeight + 18
                        radius: Theme.radiusSmall
                        color: Theme.surface
                        border.width: 1
                        border.color: Theme.divider

                        Column {
                            id: hostACol
                            x: Theme.s
                            y: 9
                            width: parent.width - 2 * Theme.s
                            spacing: Theme.xs

                            Text {
                                width: parent.width
                                text: t`Laptop · MC`
                                color: Theme.onCanvasStrong
                                font.family: Theme.mono
                                font.pixelSize: Theme.captionSize
                                font.weight: Font.DemiBold
                            }
                            Flow {
                                width: parent.width
                                spacing: Theme.xs

                                Rectangle {
                                    width: acc1.implicitWidth + 14
                                    height: 24
                                    radius: Theme.radiusSmall
                                    color: Theme.surfaceRaised
                                    border.width: 1
                                    border.color: Theme.divider
                                    Text {
                                        id: acc1
                                        anchors.centerIn: parent
                                        text: t`Claude · work`
                                        color: Theme.text
                                        font.family: Theme.mono
                                        font.pixelSize: 11
                                    }
                                }
                                Rectangle {
                                    width: acc2.implicitWidth + 14
                                    height: 24
                                    radius: Theme.radiusSmall
                                    color: Theme.surfaceRaised
                                    border.width: 1
                                    border.color: Theme.divider
                                    Text {
                                        id: acc2
                                        anchors.centerIn: parent
                                        text: t`Claude · personal`
                                        color: Theme.text
                                        font.family: Theme.mono
                                        font.pixelSize: 11
                                    }
                                }
                                Rectangle {
                                    width: acc3.implicitWidth + 14
                                    height: 24
                                    radius: Theme.radiusSmall
                                    color: Theme.surfaceRaised
                                    border.width: 1
                                    border.color: Theme.divider
                                    Text {
                                        id: acc3
                                        anchors.centerIn: parent
                                        text: t`Codex`
                                        color: Theme.text
                                        font.family: Theme.mono
                                        font.pixelSize: 11
                                    }
                                }
                            }
                        }
                    }

                    // Cluster bridge
                    Item {
                        width: parent.width
                        height: clusterPill.height + 16

                        Rectangle {
                            x: 18
                            width: 2
                            height: parent.height
                            color: Theme.accent
                            opacity: 0.55
                        }

                        Item {
                            id: clusterPill
                            x: 30
                            y: 8
                            width: Math.min(parent.width - 30, clusterText.implicitWidth + 24)
                            height: clusterText.implicitHeight + 10

                            Rectangle {
                                anchors.fill: parent
                                radius: Theme.radiusSmall
                                color: Theme.accent
                                opacity: Theme.dark ? 0.18 : 0.12
                                border.width: 1
                                border.color: Theme.accent
                            }
                            Text {
                                id: clusterText
                                x: 12
                                y: 5
                                width: Math.min(parent.parent.width - 54, implicitWidth)
                                text: t`MC cluster · one sidebar · move threads`
                                color: Theme.accent
                                font.family: Theme.mono
                                font.pixelSize: 11
                                font.weight: Font.DemiBold
                                wrapMode: Text.Wrap
                            }
                        }
                    }

                    // Machine B
                    Rectangle {
                        width: parent.width
                        height: hostBCol.implicitHeight + 18
                        radius: Theme.radiusSmall
                        color: Theme.surface
                        border.width: 1
                        border.color: Theme.divider

                        Column {
                            id: hostBCol
                            x: Theme.s
                            y: 9
                            width: parent.width - 2 * Theme.s
                            spacing: Theme.xs

                            Text {
                                width: parent.width
                                text: t`Workstation · MC`
                                color: Theme.onCanvasStrong
                                font.family: Theme.mono
                                font.pixelSize: Theme.captionSize
                                font.weight: Font.DemiBold
                            }
                            Flow {
                                width: parent.width
                                spacing: Theme.xs

                                Rectangle {
                                    width: acc4.implicitWidth + 14
                                    height: 24
                                    radius: Theme.radiusSmall
                                    color: Theme.surfaceRaised
                                    border.width: 1
                                    border.color: Theme.divider
                                    Text {
                                        id: acc4
                                        anchors.centerIn: parent
                                        text: t`Cursor`
                                        color: Theme.text
                                        font.family: Theme.mono
                                        font.pixelSize: 11
                                    }
                                }
                                Rectangle {
                                    width: acc5.implicitWidth + 14
                                    height: 24
                                    radius: Theme.radiusSmall
                                    color: Theme.surfaceRaised
                                    border.width: 1
                                    border.color: Theme.divider
                                    Text {
                                        id: acc5
                                        anchors.centerIn: parent
                                        text: t`Grok Build`
                                        color: Theme.text
                                        font.family: Theme.mono
                                        font.pixelSize: 11
                                    }
                                }
                                Rectangle {
                                    width: acc6.implicitWidth + 14
                                    height: 24
                                    radius: Theme.radiusSmall
                                    color: Theme.surfaceRaised
                                    border.width: 1
                                    border.color: Theme.divider
                                    Text {
                                        id: acc6
                                        anchors.centerIn: parent
                                        text: t`OpenCode`
                                        color: Theme.text
                                        font.family: Theme.mono
                                        font.pixelSize: 11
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
