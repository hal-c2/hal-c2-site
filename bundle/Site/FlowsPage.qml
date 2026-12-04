import Ljos.Ui
import Ljos.Core
import Ljos.Layout
import Site
import HalC2.Shell as Hal
import "kinds.ts" as K
import "../HalC2/Shell/flows.ts" as Flows

PageBase {
    id: page

    readonly property int cardGap: wide ? Theme.l : Theme.m
    readonly property int smallRadius: Theme.brackets ? 0 : Theme.radiusSmall

    function colourForCategory(category: string): color {
        switch (category) {
        case "trigger":
            return Theme.accent2;
        case "transform":
            return Color.of(Theme.accent).tint(Color.of(Theme.accent2).alpha(0.5));
        case "ai":
            return Theme.accent;
        case "read":
            return Color.of(Theme.accent2).tint(Color.of(Theme.accent3).alpha(0.45));
        case "effect":
            return Theme.accent3;
        default:
            return Theme.textMuted;
        }
    }

    readonly property list<K.Shortcut> shortcuts: [
        { keys: "Shift+A", action: t`Add a node from the catalogue` },
        { keys: "X / Delete", action: t`Remove selected nodes or wires` },
        { keys: "H", action: t`Collapse or expand a node card` },
        { keys: "Home", action: t`Fit the whole graph into view` },
        { keys: "Box drag", action: t`Box-select multiple nodes on the canvas` },
        { keys: "Scroll / + −", action: t`Zoom in steps` },
        { keys: "Ctrl+Z / Ctrl+Shift+Z", action: t`Undo and redo graph edits` },
        { keys: "Drag input socket", action: t`Re-route or pull off an existing wire` }
    ]

    readonly property string asciiPicture:
        "+---------------------+\n" +
        "| On a schedule       |\n" +
        "| weekdays 09:00      |\n" +
        "+----------+----------+\n" +
        "           | event\n" +
        "           v\n" +
        "+---------------------+\n" +
        "| Template            |\n" +
        "+----------+----------+\n" +
        "           | text\n" +
        "           v\n" +
        "+---------------------+\n" +
        "| Agent (Codex)       |\n" +
        "+----+-----------+----+\n" +
        "     | text      | text\n" +
        "     v           v\n" +
        "+----------+ +--------------+\n" +
        "| Write a  | | Post to      |\n" +
        "| page     | | Slack        |\n" +
        "+----------+ +--------------+"

    // =========================================================================
    // 1. Hero
    // =========================================================================
    Column {
        width: page.width
        spacing: Theme.m

        // Small "New" badge on "The canvas node editor"
        Flow {
            width: parent.width
            spacing: Theme.xs

            Rectangle {
                width: newBadgeLabel.implicitWidth + 14
                height: 24
                radius: page.smallRadius
                fill: Color.of(Theme.accent).alpha(Theme.dark ? 0.2 : 0.14)
                border.width: 1
                border.color: Theme.accent

                Text {
                    id: newBadgeLabel
                    anchors.centerIn: parent
                    text: t`New`
                    color: Theme.link
                    font.family: Theme.mono
                    font.size: 11
                    font.weight: Font.Bold
                }
            }

            Rectangle {
                width: Math.min(parent.width, editorBadgeLabel.implicitWidth + 18)
                height: 24
                radius: page.smallRadius
                fill: Theme.surfaceRaised
                border.width: 1
                border.color: Theme.divider

                Text {
                    id: editorBadgeLabel
                    anchors.centerIn: parent
                    text: t`The canvas node editor`
                    color: Theme.text
                    font.family: Theme.sans
                    font.size: Theme.captionSize
                    font.weight: Font.DemiBold
                }
            }
        }

        Heading {
            width: Math.min(page.width, 820)
            level: "hero"
            wide: page.wide
            text: t`Flows that run on your MC`
        }

        Text {
            width: Math.min(page.width, Theme.measure)
            text: t`Flows are graphs of typed nodes (triggers, agents, state and effects) that run on the MC, the server on your own machine. Wire them together, press Run, and inspect what every node did.`
            color: Theme.textMuted
            font.family: Theme.sans
            font.size: page.wide ? Theme.subtitleSize : Theme.bodySize
            lineHeightMode: Text.FixedHeight
            lineHeight: page.wide ? Theme.subtitleLine : Theme.bodyLine
            wrap: Text.WordWrap
        }
    }

    // =========================================================================
    // 2. HAL-C2's own node editor, live (LiveFlowEditor)
    // =========================================================================
    Column {
        width: page.width
        spacing: Theme.s

        LiveFlowEditor {
            id: liveEditor
            width: page.width
        }

        Text {
            width: page.width
            text: Theme.narrow ? t`This is HAL-C2's own node editor, running in the page against a pretend MC. Tap a node to edit it, tap one socket then another to wire them, pinch to zoom, press and hold to add a node, or press Run.` : t`This is HAL-C2's own node editor, running in the page against a pretend MC. Drag nodes, drag a wire between sockets (mismatched types are refused), select one and press X to delete it, Shift+A to add a node, Ctrl+Z to undo, or press Run.`
            color: Theme.textMuted
            font.family: Theme.sans
            font.size: Theme.captionSize
            lineHeightMode: Text.FixedHeight
            lineHeight: Theme.captionLine
            wrap: Text.WordWrap
        }
    }

    // =========================================================================
    // 3. "Built like Blender's"
    // =========================================================================
    Rise {
        width: page.width

        Column {
            width: parent.width
            spacing: Theme.l

            Column {
                width: Math.min(parent.width, Theme.measure)
                spacing: Theme.s

                Heading {
                    width: parent.width
                    level: "headline"
                    wide: page.wide
                    text: t`Built like Blender's`
                }

                Text {
                    width: parent.width
                    text: t`Smooth bezier wires, typed sockets, and keyboard controls that stay out of your way. The same keys work in the editor above and in the HAL-C2 app.`
                    color: Theme.textMuted
                    font.family: Theme.sans
                    font.size: Theme.bodySize
                    lineHeightMode: Text.FixedHeight
                    lineHeight: Theme.bodyLine
                    wrap: Text.WordWrap
                }
            }

            Panel {
                width: parent.width
                padding: page.wide ? Theme.l : Theme.m

                Flow {
                    id: shortcutGrid
                    width: parent.width
                    spacing: Theme.m

                    readonly property int cols: page.wide ? 2 : 1
                    readonly property real cellW: cols === 2 ? Math.floor((width - spacing) / 2) : width

                    Repeater {
                        model: page.shortcuts

                        delegate: Item {
                            required property K.Shortcut modelData
                            width: shortcutGrid.cellW
                            height: Math.max(keyPill.height, actionText.implicitHeight) + 6

                            Rectangle {
                                id: keyPill
                                x: 0
                                anchors.verticalCenter: parent.verticalCenter
                                width: Math.max(108, keyText.implicitWidth + 16)
                                height: 26
                                radius: page.smallRadius
                                fill: Theme.codeBg
                                border.width: 1
                                border.color: Theme.divider

                                Text {
                                    id: keyText
                                    anchors.centerIn: parent
                                    text: modelData.keys
                                    color: Theme.codeFg
                                    font.family: Theme.mono
                                    font.size: 11
                                    font.weight: Font.DemiBold
                                }
                            }

                            Text {
                                id: actionText
                                x: keyPill.width + Theme.s
                                width: parent.width - x
                                anchors.verticalCenter: parent.verticalCenter
                                text: modelData.action
                                color: Theme.text
                                font.family: Theme.sans
                                font.size: Theme.uiSize
                                lineHeightMode: Text.FixedHeight
                                lineHeight: Theme.uiLine
                                wrap: Text.WordWrap
                            }
                        }
                    }
                }
            }
        }
    }

    // =========================================================================
    // 4. Node Catalogue
    // =========================================================================
    Rise {
        width: page.width

        Column {
            width: parent.width
            spacing: Theme.l

            Column {
                width: Math.min(parent.width, Theme.measure)
                spacing: Theme.s

                Heading {
                    width: parent.width
                    level: "headline"
                    wide: page.wide
                    text: t`Built-in node catalogue`
                }

                Text {
                    width: parent.width
                    text: t`Every node declares its typed inputs and outputs. Only matching ports connect, and the MC refuses loops before a run starts.`
                    color: Theme.textMuted
                    font.family: Theme.sans
                    font.size: Theme.bodySize
                    lineHeightMode: Text.FixedHeight
                    lineHeight: Theme.bodyLine
                    wrap: Text.WordWrap
                }
            }

            // Highlight card: Tool for agents
            Panel {
                width: parent.width
                padding: page.wide ? Theme.l : Theme.m
                color: Theme.surfaceRaised

                Column {
                    width: parent.width
                    spacing: Theme.xs

                    Flow {
                        width: parent.width
                        spacing: Theme.xs

                        Rectangle {
                            width: mcpTagText.implicitWidth + 14
                            height: 22
                            radius: page.smallRadius
                            fill: Color.of(Theme.accent2).alpha(Theme.dark ? 0.24 : 0.16)
                            border.width: 1
                            border.color: Color.of(Theme.accent2).alpha(0.55)

                            Text {
                                id: mcpTagText
                                anchors.centerIn: parent
                                text: t`MCP tool`
                                color: Theme.text
                                font.family: Theme.mono
                                font.size: 11
                                font.weight: Font.DemiBold
                            }
                        }

                        Rectangle {
                            width: mcpIdText.implicitWidth + 14
                            height: 22
                            radius: page.smallRadius
                            fill: Theme.codeBg
                            border.width: 1
                            border.color: Theme.divider

                            Text {
                                id: mcpIdText
                                anchors.centerIn: parent
                                text: t`trigger.mcpTool → tool.answer`
                                color: Theme.codeFg
                                font.family: Theme.mono
                                font.size: 11
                            }
                        }
                    }

                    Heading {
                        width: parent.width
                        level: "title"
                        wide: page.wide
                        text: t`Turn any flow into a "Tool for agents"`
                    }

                    Text {
                        width: Math.min(parent.width, Theme.measure)
                        text: t`Start a flow with a Tool for agents node and it appears as an MCP tool any agent can call. A call runs the flow with the tool's arguments and returns whatever reaches Tool answer.`
                        color: Theme.textMuted
                        font.family: Theme.sans
                        font.size: Theme.bodySize
                        lineHeightMode: Text.FixedHeight
                        lineHeight: Theme.bodyLine
                        wrap: Text.WordWrap
                    }
                }
            }

            // Grouped categories
            Flow {
                id: catalogueGrid
                width: parent.width
                spacing: page.cardGap

                readonly property int cols: page.wide ? 2 : 1
                readonly property real cardW: cols === 2 ? Math.floor((width - spacing) / 2) : width

                Repeater {
                    model: Hal.Shell.catalogue

                    delegate: Panel {
                        id: catPanel
                        required property Flows.Catalogued modelData
                        readonly property color catColour: page.colourForCategory(modelData.category)

                        width: catalogueGrid.cardW
                        padding: page.wide ? Theme.l : Theme.m
                        raised: false

                        Column {
                            width: parent.width
                            spacing: Theme.s

                            Row {
                                spacing: Theme.xs
                                width: parent.width

                                Rectangle {
                                    Layout.alignment: Align.VCenter
                                    width: 10
                                    height: 10
                                    radius: Theme.brackets ? 0 : 5
                                    fill: catPanel.catColour
                                }

                                Text {
                                    text: catPanel.modelData.title
                                    color: Theme.text
                                    font.family: Theme.sans
                                    font.size: Theme.titleSize - 2
                                    font.weight: Font.DemiBold
                                }
                            }

                            Rectangle {
                                width: parent.width
                                height: 2
                                fill: Color.of(catPanel.catColour).alpha(0.45)
                            }

                            Column {
                                width: parent.width
                                spacing: Theme.s

                                Repeater {
                                    model: catPanel.modelData.nodes

                                    delegate: Column {
                                        required property Flows.Listed modelData
                                        width: parent.width
                                        spacing: 2

                                        Flow {
                                            width: parent.width
                                            spacing: Theme.xs

                                            Text {
                                                text: modelData.label
                                                color: Theme.text
                                                font.family: Theme.sans
                                                font.size: Theme.uiSize
                                                font.weight: Font.DemiBold
                                            }

                                            Text {
                                                text: modelData.type
                                                color: Theme.textMuted
                                                font.family: Theme.mono
                                                font.size: Theme.captionSize
                                            }
                                        }

                                        Text {
                                            width: parent.width
                                            text: modelData.detail
                                            color: Theme.textMuted
                                            font.family: Theme.sans
                                            font.size: Theme.captionSize
                                            lineHeightMode: Text.FixedHeight
                                            lineHeight: Theme.captionLine
                                            wrap: Text.WordWrap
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

    // =========================================================================
    // 5. "A scheduled task is a flow"
    // =========================================================================
    Rise {
        width: page.width

        Panel {
            width: parent.width
            padding: page.wide ? Theme.xl : Theme.m

            Flow {
                id: schedLayout
                width: parent.width
                spacing: Theme.l

                readonly property bool split: page.wide && width >= 720
                readonly property real leftW: split ? Math.floor(width * 0.46) : width
                readonly property real rightW: split ? (width - leftW - spacing) : width

                Column {
                    width: schedLayout.leftW
                    spacing: Theme.s

                    Heading {
                        width: parent.width
                        level: "headline"
                        wide: page.wide
                        text: t`A scheduled task is a flow`
                    }

                    Text {
                        width: parent.width
                        text: t`A scheduled task in HAL-C2 is just a two-node flow under the hood — and agents can create them themselves with schedule_task.`
                        color: Theme.textMuted
                        font.family: Theme.sans
                        font.size: Theme.bodySize
                        lineHeightMode: Text.FixedHeight
                        lineHeight: Theme.bodyLine
                        wrap: Text.WordWrap
                    }
                }

                // Mini two-node diagram: On a schedule -> Send a prompt
                Rectangle {
                    id: schedStage
                    width: schedLayout.rightW
                    height: 118
                    radius: page.smallRadius
                    fill: Theme.stage
                    border.width: 1
                    border.color: Theme.divider
                    clip: true

                    readonly property real pairW: 376
                    readonly property real pairH: 82
                    readonly property real pairScale: Math.min(1.0, Math.max(0.65, (width - 24) / pairW))

                    Item {
                        x: Math.round((schedStage.width - schedStage.pairW * schedStage.pairScale) / 2)
                        y: Math.round((schedStage.height - schedStage.pairH * schedStage.pairScale) / 2)
                        width: schedStage.pairW
                        height: schedStage.pairH
                        scale: schedStage.pairScale
                        transformOrigin: Item.TopLeft

                        // Smooth bezier connecting On a schedule.Event -> Send a prompt.Event
                        Shape {
                            ShapePath {
                                fillColor: "transparent"
                                strokeColor: Theme.accent2
                                strokeWidth: 2.2
                                capStyle: ShapePath.RoundCap
                                startX: 158
                                startY: 59
                                PathCubic {
                                    control1X: 188
                                    control1Y: 59
                                    control2X: 188
                                    control2Y: 59
                                    x: 218
                                    y: 59
                                }
                            }
                        }

                        // Node 1: On a schedule
                        Rectangle {
                            x: 0
                            y: 3
                            width: 158
                            height: 76
                            radius: page.smallRadius
                            fill: Theme.surfaceRaised
                            border.width: 1
                            border.color: Theme.divider

                            Rectangle {
                                x: 1; y: 1; width: parent.width - 2; height: 25
                                fill: Color.of(Theme.accent2).alpha(Theme.dark ? 0.24 : 0.16)
                                Rectangle { x: 0; y: 0; width: parent.width; height: 2; fill: Theme.accent2 }
                                Text {
                                    x: 10; anchors.verticalCenter: parent.verticalCenter
                                    text: t`On a schedule`
                                    color: Theme.text
                                    font.family: Theme.sans
                                    font.size: 12
                                    font.weight: Font.DemiBold
                                }
                            }

                            Text {
                                x: 10; y: 31
                                text: t`every 60m`
                                color: Theme.textMuted
                                font.family: Theme.mono
                                font.size: 10
                                lineHeightMode: Text.FixedHeight
                                lineHeight: 14
                            }

                            Text {
                                anchors.right: parent.right; anchors.rightMargin: 12; y: 49
                                text: t`Event`
                                color: Theme.text
                                font.family: Theme.sans
                                font.size: 11
                            }

                            Rectangle {
                                x: parent.width - 5; y: 51; width: 10; height: 10
                                radius: Theme.brackets ? 0 : 5
                                fill: Theme.accent2
                                border.width: 1.5; border.color: Theme.surfaceRaised
                            }
                        }

                        // Node 2: Send a prompt
                        Rectangle {
                            x: 218
                            y: 3
                            width: 158
                            height: 76
                            radius: page.smallRadius
                            fill: Theme.surfaceRaised
                            border.width: 1
                            border.color: Theme.divider

                            Rectangle {
                                x: 1; y: 1; width: parent.width - 2; height: 25
                                fill: Color.of(Theme.accent).alpha(Theme.dark ? 0.24 : 0.16)
                                Rectangle { x: 0; y: 0; width: parent.width; height: 2; fill: Theme.accent }
                                Text {
                                    x: 10; anchors.verticalCenter: parent.verticalCenter
                                    text: t`Send a prompt`
                                    color: Theme.text
                                    font.family: Theme.sans
                                    font.size: 12
                                    font.weight: Font.DemiBold
                                }
                            }

                            Text {
                                x: 10; y: 31
                                text: t`schedule_task`
                                color: Theme.textMuted
                                font.family: Theme.mono
                                font.size: 10
                                lineHeightMode: Text.FixedHeight
                                lineHeight: 14
                            }

                            Text {
                                x: 12; y: 49
                                text: t`Event`
                                color: Theme.text
                                font.family: Theme.sans
                                font.size: 11
                            }

                            Rectangle {
                                x: -5; y: 51; width: 10; height: 10
                                radius: Theme.brackets ? 0 : 5
                                fill: Theme.accent2
                                border.width: 1.5; border.color: Theme.surfaceRaised
                            }
                        }
                    }
                }
            }
        }
    }

    // =========================================================================
    // 6. "Works everywhere" (Terminal Picture + Plugins)
    // =========================================================================
    Rise {
        width: page.width

        Flow {
            id: everywhereGrid
            width: parent.width
            spacing: page.cardGap

            readonly property bool split: page.wide && width >= 760
            readonly property real leftW: split ? Math.floor(width * 0.52) : width
            readonly property real rightW: split ? (width - leftW - spacing) : width

            Column {
                width: everywhereGrid.leftW
                spacing: Theme.m

                Heading {
                    width: parent.width
                    level: "headline"
                    wide: page.wide
                    text: t`Works everywhere`
                }

                Text {
                    width: parent.width
                    text: t`Over SSH or in a terminal window, the TUI edits the exact same flows with pick lists and asks the MC to draw the graph as a text Picture.`
                    color: Theme.textMuted
                    font.family: Theme.sans
                    font.size: Theme.bodySize
                    lineHeightMode: Text.FixedHeight
                    lineHeight: Theme.bodyLine
                    wrap: Text.WordWrap
                }

                Text {
                    width: parent.width
                    text: t`Plugins can register new node types and ship ready-made flows you can edit in place without losing your changes on update.`
                    color: Theme.textMuted
                    font.family: Theme.sans
                    font.size: Theme.bodySize
                    lineHeightMode: Text.FixedHeight
                    lineHeight: Theme.bodyLine
                    wrap: Text.WordWrap
                }

                LinkButton {
                    quiet: true
                    href: "/plugins/"
                    label: t`Explore plugins →`
                }
            }

            // Tiny monospace ASCII "Picture" of the demo flow
            Panel {
                width: everywhereGrid.rightW
                padding: Theme.m
                color: Theme.codeBg
                raised: false

                Column {
                    width: parent.width
                    spacing: Theme.xs

                    Row {
                        spacing: Theme.xs

                        Text {
                            text: t`hal-c2 tui`
                            color: Theme.accent
                            font.family: Theme.mono
                            font.size: 11
                            font.weight: Font.DemiBold
                        }

                        Text {
                            text: t`· Flows › Morning PR digest › Picture`
                            color: Theme.codeGutter
                            font.family: Theme.mono
                            font.size: 11
                        }
                    }

                    Rectangle {
                        width: parent.width
                        height: 1
                        fill: Theme.divider
                    }

                    Text {
                        width: parent.width
                        text: page.asciiPicture
                        color: Theme.codeFg
                        font.family: Theme.mono
                        font.size: page.wide ? 12 : 11
                        lineHeightMode: Text.FixedHeight
                        lineHeight: page.wide ? 16 : 15
                    }
                }
            }
        }
    }

    // =========================================================================
    // 7. CTA to /download/
    // =========================================================================
    Rise {
        width: page.width

        Panel {
            width: parent.width
            padding: page.wide ? Theme.xl : Theme.l
            color: Theme.surfaceRaised

            Column {
                width: parent.width
                spacing: Theme.m

                Heading {
                    width: Math.min(parent.width, Theme.measure)
                    level: "display"
                    wide: page.wide
                    text: t`Wire your first flow`
                }

                Text {
                    width: Math.min(parent.width, Theme.measure)
                    text: t`Start the MC on your machine, then build and edit flows from the desktop or terminal client.`
                    color: Theme.textMuted
                    font.family: Theme.sans
                    font.size: Theme.bodySize
                    lineHeightMode: Text.FixedHeight
                    lineHeight: Theme.bodyLine
                    wrap: Text.WordWrap
                }

                Flow {
                    width: parent.width
                    spacing: Theme.m

                    LinkButton {
                        primary: true
                        href: "/download/"
                        label: t`Download HAL-C2`
                    }

                    LinkButton {
                        href: "/plugins/"
                        label: t`Browse plugins`
                    }
                }
            }
        }
    }
}
