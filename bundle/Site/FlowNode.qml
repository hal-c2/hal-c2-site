import QtQuick
import Site
import Ljos.Core
import "FlowGraph.js" as Graph

// A single node card on the interactive flow canvas. Geometry matches
// FlowGraph.js exactly so prerendered SVG bezier wires meet each socket
// cleanly on first paint and while dragging.
Item {
    id: card

    property var nodeData: null
    property int layoutTick: 0
    property bool selected: false
    property bool activeRun: false
    property string runText: ""
    property string targetPortId: ""
    property bool targetValid: true
    property int shakeTick: 0
    property bool dim: false

    readonly property var spec: nodeData ? Graph.specOf(nodeData.type) : Graph.specOf("trigger.manual")
    readonly property bool hasMeta: Graph.hasMeta(nodeData)
    readonly property bool showRun: runText.length > 0
    readonly property int cardRadius: Theme.brackets ? 0 : Theme.radiusSmall
    readonly property color categoryColor: colourForCategory(spec.category)

    function colourForCategory(category) {
        switch (category) {
        case "trigger":
            return Theme.accent2;
        case "transform":
            return Qt.tint(Theme.accent, Qt.alpha(Theme.accent2, 0.5));
        case "ai":
            return Theme.accent;
        case "read":
            return Qt.tint(Theme.accent2, Qt.alpha(Theme.accent3, 0.45));
        case "effect":
            return Theme.accent3;
        default:
            return Theme.textMuted;
        }
    }

    function colourForPort(portType) {
        switch (portType) {
        case "event":
            return Theme.accent2;
        case "text":
            return Theme.accent;
        case "thread":
            return Theme.accent3;
        case "page":
            return Qt.tint(Theme.accent, Qt.alpha(Theme.accent2, 0.5));
        case "image":
            return Qt.tint(Theme.accent3, Qt.alpha(Theme.accent2, 0.45));
        case "json":
        case "list":
            return Theme.link;
        default:
            return Theme.textMuted;
        }
    }

    property real shakeX: 0
    onShakeTickChanged: {
        if (shakeTick > 0 && !Theme.calm)
            shakeAnim.restart();
    }

    SequentialAnimation {
        id: shakeAnim
        NumberAnimation { target: card; property: "shakeX"; to: -6; duration: 45 }
        NumberAnimation { target: card; property: "shakeX"; to: 6; duration: 60 }
        NumberAnimation { target: card; property: "shakeX"; to: -4; duration: 50 }
        NumberAnimation { target: card; property: "shakeX"; to: 3; duration: 45 }
        NumberAnimation { target: card; property: "shakeX"; to: 0; duration: 40 }
    }

    x: (layoutTick >= 0 && nodeData ? nodeData.x : 0) + shakeX
    y: layoutTick >= 0 && nodeData ? nodeData.y : 0
    width: Graph.NODE_W
    height: nodeData ? Graph.nodeHeight(nodeData, showRun) : 80
    opacity: dim ? 0.55 : 1

    objectName: nodeData ? ("flowNode:" + nodeData.id) : "flowNode"
    Accessible.role: Accessible.Pane
    Accessible.name: spec.label

    // Card surface
    Rectangle {
        id: shell
        anchors.fill: parent
        radius: card.cardRadius
        color: Theme.surfaceRaised
        border.width: card.selected || card.activeRun ? 2 : 1
        border.color: card.activeRun ? card.categoryColor : (card.selected ? Theme.focusRing : Theme.divider)

        // Category-tinted header
        Rectangle {
            id: header
            x: 1
            y: 1
            width: parent.width - 2
            height: Graph.HEADER_H - 1
            radius: Math.max(0, card.cardRadius - 1)
            color: Qt.alpha(card.categoryColor, Theme.dark ? 0.24 : 0.16)

            // Square off the bottom corners of the header
            Rectangle {
                visible: card.cardRadius > 0
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.bottom: parent.bottom
                height: Math.min(card.cardRadius, 6)
                color: parent.color
            }

            // Crisp top category accent bar
            Rectangle {
                x: 0
                y: 0
                width: parent.width
                height: 2
                color: card.categoryColor
            }

            // Category dot + node label + status tick
            Rectangle {
                x: 8
                anchors.verticalCenter: parent.verticalCenter
                anchors.verticalCenterOffset: 1
                width: 6
                height: 6
                radius: Theme.brackets ? 0 : 3
                color: card.categoryColor
            }

            Text {
                x: 19
                y: 4
                width: parent.width - (card.showRun || card.activeRun ? 42 : 26)
                text: card.spec.label
                color: Theme.text
                font.family: Theme.sans
                font.pixelSize: 12
                font.weight: Font.DemiBold
                elide: Text.ElideRight
            }

            // Completed checkmark badge (high contrast against surfaceRaised)
            Rectangle {
                visible: card.showRun
                anchors.right: parent.right
                anchors.rightMargin: 6
                anchors.verticalCenter: parent.verticalCenter
                anchors.verticalCenterOffset: 1
                width: 16
                height: 16
                radius: Theme.brackets ? 0 : 8
                color: Theme.surfaceRaised
                border.width: 1.5
                border.color: card.categoryColor

                Text {
                    anchors.centerIn: parent
                    text: t`✓`
                    color: Theme.text
                    font.family: Theme.sans
                    font.pixelSize: 10
                    font.weight: Font.Bold
                }
            }

            // Active running indicator dot
            Rectangle {
                visible: card.activeRun && !card.showRun
                anchors.right: parent.right
                anchors.rightMargin: 8
                anchors.verticalCenter: parent.verticalCenter
                anchors.verticalCenterOffset: 1
                width: 8
                height: 8
                radius: Theme.brackets ? 0 : 4
                color: card.categoryColor
            }
        }

        // Header bottom hairline
        Rectangle {
            x: 1
            y: Graph.HEADER_H
            width: parent.width - 2
            height: 1
            color: Theme.divider
        }

        // Optional subtitle / provider chip row
        Item {
            id: metaRow
            visible: card.hasMeta
            x: 8
            y: Graph.HEADER_H + 1
            width: parent.width - 16
            height: Graph.META_H

            // Provider chip (e.g. Codex) when present
            Rectangle {
                id: providerChip
                visible: Boolean(card.nodeData && card.nodeData.chip && card.nodeData.chip.length > 0)
                anchors.verticalCenter: parent.verticalCenter
                width: chipText.implicitWidth + 10
                height: 16
                radius: Theme.brackets ? 0 : 8
                color: Qt.alpha(Theme.accent, Theme.dark ? 0.24 : 0.14)
                border.width: 1
                border.color: Qt.alpha(Theme.accent, 0.45)

                Text {
                    id: chipText
                    anchors.centerIn: parent
                    text: card.nodeData && card.nodeData.chip ? card.nodeData.chip : ""
                    color: Theme.link
                    font.family: Theme.mono
                    font.pixelSize: 9
                    font.weight: Font.DemiBold
                }
            }

            Text {
                x: providerChip.visible ? providerChip.width + 6 : 0
                width: parent.width - x
                anchors.verticalCenter: parent.verticalCenter
                text: card.nodeData && card.nodeData.meta ? card.nodeData.meta : ""
                color: Theme.textMuted
                font.family: card.nodeData && card.nodeData.type === "trigger.schedule" ? Theme.mono : Theme.sans
                font.pixelSize: 10
                elide: Text.ElideRight
            }
        }

        // Outputs (right edge)
        Repeater {
            model: card.spec.outputs

            delegate: Item {
                id: outRow
                required property var modelData
                required property int index

                x: 0
                y: Graph.HEADER_H + (card.hasMeta ? Graph.META_H : 0) + Graph.PAD_Y + index * Graph.ROW_H
                width: shell.width
                height: Graph.ROW_H

                Text {
                    anchors.right: parent.right
                    anchors.rightMargin: 12
                    anchors.verticalCenter: parent.verticalCenter
                    text: outRow.modelData.label
                    color: Theme.text
                    font.family: Theme.sans
                    font.pixelSize: 11
                }

                // Output socket straddling the right border
                Rectangle {
                    x: parent.width - Graph.SOCKET_R
                    y: Math.round((parent.height - Graph.SOCKET_R * 2) / 2)
                    width: Graph.SOCKET_R * 2
                    height: Graph.SOCKET_R * 2
                    radius: Theme.brackets ? 0 : Graph.SOCKET_R
                    color: card.colourForPort(outRow.modelData.type)
                    border.width: 1.5
                    border.color: Theme.surfaceRaised
                }
            }
        }

        // Inputs (left edge, below outputs)
        Repeater {
            model: card.spec.inputs

            delegate: Item {
                id: inRow
                required property var modelData
                required property int index

                readonly property bool isTarget: card.targetPortId === modelData.id

                x: 0
                y: Graph.HEADER_H + (card.hasMeta ? Graph.META_H : 0) + Graph.PAD_Y + (card.spec.outputs.length + index) * Graph.ROW_H
                width: shell.width
                height: Graph.ROW_H

                // Target highlight halo while dragging a wire near this input
                Rectangle {
                    visible: inRow.isTarget
                    x: -Graph.SOCKET_R - 4
                    y: Math.round((parent.height - (Graph.SOCKET_R * 2 + 8)) / 2)
                    width: Graph.SOCKET_R * 2 + 8
                    height: Graph.SOCKET_R * 2 + 8
                    radius: Theme.brackets ? 0 : Graph.SOCKET_R + 4
                    color: Qt.alpha(card.targetValid ? Theme.accent : Theme.danger, 0.25)
                    border.width: 1.5
                    border.color: card.targetValid ? Theme.accent : Theme.danger
                }

                // Input socket straddling the left border
                Rectangle {
                    x: -Graph.SOCKET_R
                    y: Math.round((parent.height - Graph.SOCKET_R * 2) / 2)
                    width: Graph.SOCKET_R * 2
                    height: Graph.SOCKET_R * 2
                    radius: Theme.brackets ? 0 : Graph.SOCKET_R
                    color: card.colourForPort(inRow.modelData.type)
                    border.width: 1.5
                    border.color: Theme.surfaceRaised
                }

                Text {
                    x: 12
                    width: parent.width - 20
                    anchors.verticalCenter: parent.verticalCenter
                    text: inRow.modelData.optional ? inRow.modelData.label : (inRow.modelData.label + " *")
                    color: inRow.modelData.optional ? Theme.textMuted : Theme.text
                    font.family: Theme.sans
                    font.pixelSize: 11
                    elide: Text.ElideRight
                }
            }
        }

        // One-line "what it did" footer bar after Run
        Rectangle {
            visible: card.showRun
            x: 1
            y: parent.height - Graph.RUN_H
            width: parent.width - 2
            height: Graph.RUN_H - 1
            radius: Math.max(0, card.cardRadius - 1)
            color: Qt.alpha(card.categoryColor, Theme.dark ? 0.14 : 0.1)

            Rectangle {
                x: 0
                y: 0
                width: parent.width
                height: 1
                color: Theme.divider
            }

            Text {
                x: 8
                width: parent.width - 16
                anchors.verticalCenter: parent.verticalCenter
                text: card.runText
                color: Theme.text
                font.family: Theme.mono
                font.pixelSize: 9.5
                elide: Text.ElideRight
            }
        }
    }
}
