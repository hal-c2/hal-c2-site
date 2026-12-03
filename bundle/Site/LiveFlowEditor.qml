pragma Scripts: JavaScript
import Ljos.Ui
import Ljos.Core
import Ljos.Layout
import HalC2.Bricks
import HalC2.Shell as Hal

// HAL-C2's own node editor and inspector (bundle/HalC2/Bricks, copied from
// HAL-C2 unchanged), running in the page against a stand-in of the flows
// controller (bundle/HalC2/Shell). Every edit is the flow.* action the app
// sends its MC; the stand-in answers it as the MC does, and the editor
// redraws from what comes back. The toolbar is the site's.
Rectangle {
    id: live

    readonly property unknown model: Hal.Shell.state.flows
    readonly property bool sideBySide: width >= 820
    readonly property int frameRadius: Theme.brackets ? 0 : Theme.radius
    readonly property unknown lastSent: Hal.Shell.sent.length > 0 ? Hal.Shell.sent[Hal.Shell.sent.length - 1] : null

    implicitHeight: toolbar.height + body.height + status.height + 2
    height: implicitHeight
    radius: frameRadius
    fill: Theme.surface
    border.width: 1
    border.color: Theme.border
    clip: true
    objectName: "liveFlowEditor"
    // The editor frames with a wide margin and stepped zoom, which leaves
    // a phone's flow at half size; there it is shown at 80%, across.
    function fit() {
        if (!Theme.narrow) {
            editor.frameAll();
            return;
        }
        let right = 0;
        for (const node of editor.nodes)
            right = Math.max(right, node.position.x + 184);
        editor.zoom = 0.8;
        editor.panX = Math.max(Theme.s, (editor.width - right * 0.8) / 2);
        editor.panY = Theme.l;
    }

    Component.onCompleted: {
        if (Hal.Shell.narrow !== Theme.narrow)
            Hal.Shell.reset(Theme.narrow);
    }

    Column {
        anchors.fill: parent
        anchors.margins: 1

        // The site's toolbar over HAL-C2's canvas.
        Rectangle {
            id: toolbar
            width: parent.width
            height: tools.implicitHeight + 2 * Theme.s
            fill: Theme.surfaceRaised

            Flow {
                id: tools
                x: Theme.s
                y: Theme.s
                width: parent.width - 2 * Theme.s
                spacing: Theme.xs

                Text {
                    height: Theme.narrow ? Theme.target : 32
                    verticalAlignment: Text.AlignVCenter
                    rightPadding: Theme.s
                    text: live.model && live.model.flow ? live.model.flow.name : ""
                    color: Theme.text
                    font.family: Theme.sans
                    font.size: Theme.uiSize
                    font.weight: Font.DemiBold
                }

                ToolButton {
                    label: Hal.Shell.running ? t`Running…` : t`▶ Run`
                    primary: true
                    onActivated: Hal.Shell.dispatch("flow.runNow", { flowId: live.model.openFlowId })
                }
                ToolButton {
                    label: t`+ Add`
                    hint: "Shift+A"
                    onActivated: editor.openAddMenu()
                }
                ToolButton {
                    label: t`Undo`
                    hint: "Ctrl+Z"
                    available: editor.canUndo
                    onActivated: editor.undo()
                }
                ToolButton {
                    label: t`Redo`
                    available: editor.canRedo
                    onActivated: editor.redo()
                }
                ToolButton {
                    label: t`Fit`
                    hint: "Home"
                    onActivated: live.fit()
                }
                ToolButton {
                    label: t`Reset`
                    accessibleName: t`Reset the flow`
                    onActivated: Hal.Shell.reset(Theme.narrow)
                }
            }
        }

        Rectangle {
            width: parent.width
            height: 1
            fill: Theme.divider
        }

        Item {
            id: body
            width: parent.width
            height: live.sideBySide ? 480 : (editor.selectedNode !== null ? 420 + 320 : 460)

            NodeEditor {
                id: editor
                x: 0
                y: 0
                width: live.sideBySide ? parent.width - inspector.width - 1 : parent.width
                height: live.sideBySide || editor.selectedNode === null ? parent.height : 420
                flowId: live.model ? live.model.openFlowId : ""
                nodes: live.model ? live.model.nodes : []
                edges: live.model ? live.model.edges : []
                nodeTypes: live.model ? live.model.nodeTypes : []
                run: live.model ? live.model.run : null
                replies: live.model ? live.model.replies : ({})
                error: live.model ? live.model.error : ""
                touchTargets: Theme.narrow
                pinchZoom: Theme.narrow
                longPressAddMenu: Theme.narrow
                tapToConnect: Theme.narrow
                Accessible.name: t`HAL-C2's node editor: drag a node to move it, drag from a socket to wire it, Shift A to add`
                // The editor frames a flow when its nodes come; here they
                // are there before the canvas has a width. Frame it once it
                // has one, and again whenever the width changes (a shell
                // with a sidebar, a turned phone).
                onWidthChanged: {
                    if (width <= 0 || nodes.length === 0)
                        return;
                    if (framedFlowId !== flowId)
                        framedFlowId = flowId;
                    else
                        later(live.fit);
                }
                onFramedFlowIdChanged: later(live.fit)
            }

            // Where the keyboard is: the canvas draws no ring of its own.
            Rectangle {
                visible: editor.activeFocus
                x: editor.x + 1
                y: editor.y + 1
                width: editor.width - 2
                height: editor.height - 2
                fill: "transparent"
                border.width: 2
                border.color: Theme.focusRing
            }

            Rectangle {
                visible: inspector.visible
                x: live.sideBySide ? editor.width : 0
                y: live.sideBySide ? 0 : editor.height
                width: live.sideBySide ? 1 : parent.width
                height: live.sideBySide ? parent.height : 1
                fill: Theme.divider
            }

            NodeInspector {
                id: inspector
                visible: live.sideBySide || editor.selectedNode !== null
                x: live.sideBySide ? parent.width - width : 0
                y: live.sideBySide ? 0 : editor.height + 1
                width: live.sideBySide ? 300 : parent.width
                height: live.sideBySide ? parent.height : parent.height - editor.height - 1
                flowId: live.model ? live.model.openFlowId : ""
                node: editor.selectedNode
                nodeTypes: live.model ? live.model.nodeTypes : []
                run: live.model ? live.model.run : null
                value: live.model ? live.model.value : null
                onEdited: (node, changes) => editor.update(node, changes)
            }
        }

        Rectangle {
            width: parent.width
            height: 1
            fill: Theme.divider
        }

        // What the editor sent last, as the app sends it to the MC.
        Rectangle {
            id: status
            width: parent.width
            height: Math.max(32, sentText.implicitHeight + 2 * Theme.xs)
            fill: Theme.surfaceRaised

            Text {
                id: sentText
                x: Theme.s
                width: parent.width - 2 * Theme.s
                anchors.verticalCenter: parent.verticalCenter
                text: live.model && live.model.error.length > 0 ? live.model.error : live.lastSent ? t`Sent ${live.lastSent.action}` : t`Every edit goes out as a flow.* action, as it does to the MC.`
                color: live.model && live.model.error.length > 0 ? Theme.danger : Theme.textMuted
                font.family: Theme.mono
                font.size: Theme.captionSize
                elide: Text.ElideRight
                Accessible.description: text
            }
        }
    }
}
