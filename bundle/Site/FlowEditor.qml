pragma Scripts: JavaScript
import Ljos.Ui
import Ljos.Core
import Ljos.Layout
import Site
import "FlowGraph.js" as Graph

// Live, interactive mini node editor for /flows/.
// Prerenders the complete wired graph via QtQuick.Shapes SVG cubic beziers on
// first paint, and hydrates with node dragging, typed socket wiring, loop and
// type checks, wire deletion, Shift+A add menu, animated Run (with Calm mode
// step-through), Reset, and a responsive inspector.
Item {
    id: editor

    property unknown nodes: Graph.initialNodes()
    property unknown edges: Graph.initialEdges()
    property string selectedNodeId: "n3"
    property int layoutTick: 0
    property int addedCounter: 0
    property int edgeCounter: 10

    // Interaction state
    property bool addMenuOpen: false
    property bool phoneInteract: false
    property string hoveredEdgeId: ""
    property unknown hoveredSocket: null
    property unknown nodeDrag: null
    property unknown wireDrag: null

    // Feedback & shake state
    property string toastText: ""
    property bool toastError: false
    property string shakeNodeId: ""
    property int shakeTick: 0

    // Run simulation state
    property bool running: false
    property unknown runOrder: []
    property int runIndex: -1
    property string activeNodeId: ""
    property unknown activeEdgeIds: []
    property real pulseProgress: 0
    property unknown runResults: ({})
    property unknown runLog: []
    property int runVersion: 0

    readonly property bool wideLayout: width >= 820
    readonly property bool compactPhone: width < 680
    readonly property bool canDrag: !compactPhone || phoneInteract
    readonly property int frameRadius: Theme.brackets ? 0 : Theme.radius
    readonly property int chipRadius: Theme.brackets ? 0 : Theme.radiusSmall
    readonly property unknown selectedNode: Graph.nodeById(nodes, selectedNodeId)
    readonly property unknown selectedSpec: selectedNode ? Graph.specOf(selectedNode.type) : null

    implicitHeight: frame.implicitHeight
    height: implicitHeight
    objectName: "flowEditor"

    function colourForCategory(category) {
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

    function colourForPort(portType) {
        switch (portType) {
        case "event":
            return Theme.accent2;
        case "text":
            return Theme.accent;
        case "thread":
            return Theme.accent3;
        case "page":
            return Color.of(Theme.accent).tint(Color.of(Theme.accent2).alpha(0.5));
        case "image":
            return Color.of(Theme.accent3).tint(Color.of(Theme.accent2).alpha(0.45));
        case "json":
        case "list":
            return Theme.link;
        default:
            return Theme.textMuted;
        }
    }

    function edgeSourcePortType(edge) {
        var fromNode = Graph.nodeById(nodes, edge.fromNode);
        if (!fromNode)
            return "any";
        var p = Graph.portSpec(fromNode.type, "out", edge.fromPort);
        return p ? p.type : "any";
    }

    function showToast(message, isError) {
        toastText = message;
        toastError = Boolean(isError);
        toastTimer.restart();
    }

    function clearRun() {
        stepTimer.stop();
        pulseAnim.stop();
        running = false;
        runOrder = [];
        runIndex = -1;
        activeNodeId = "";
        activeEdgeIds = [];
        pulseProgress = 0;
        runResults = ({});
        runLog = [];
        runVersion += 1;
    }

    function startRun() {
        addMenuOpen = false;
        clearRun();
        var order = Graph.topoOrder(nodes, edges);
        if (order.length === 0) {
            showToast(t`Add a node to run the flow`, true);
            return;
        }
        runOrder = order;
        running = true;
        runIndex = 0;
        advanceRunStep();
    }

    function advanceRunStep() {
        if (!running || runIndex < 0 || runIndex >= runOrder.length) {
            running = false;
            activeNodeId = "";
            activeEdgeIds = [];
            pulseProgress = 0;
            return;
        }
        var nodeId = runOrder[runIndex];
        activeNodeId = nodeId;
        var incoming = Graph.incomingEdges(edges, nodeId);
        var ids = [];
        for (var i = 0; i < incoming.length; i++)
            ids.push(incoming[i].id);
        activeEdgeIds = ids;

        if (!Theme.calm && ids.length > 0) {
            pulseProgress = 0;
            pulseAnim.restart();
        } else {
            stepTimer.restart();
        }
    }

    function finishCurrentStep() {
        if (!running || runIndex < 0 || runIndex >= runOrder.length)
            return;
        var nodeId = runOrder[runIndex];
        var node = Graph.nodeById(nodes, nodeId);
        if (node) {
            var nextResults = Object.assign({}, runResults);
            nextResults[nodeId] = Graph.runSummary(node);
            runResults = nextResults;
            var nextLog = runLog.slice();
            nextLog.push({ id: nodeId, line: Graph.runLogLine(node) });
            runLog = nextLog;
            runVersion += 1;
        }
        runIndex += 1;
        if (runIndex >= runOrder.length) {
            running = false;
            activeNodeId = "";
            activeEdgeIds = [];
            pulseProgress = 0;
        } else {
            advanceRunStep();
        }
    }

    function resetFlow() {
        clearRun();
        addMenuOpen = false;
        wireDrag = null;
        nodeDrag = null;
        hoveredEdgeId = "";
        hoveredSocket = null;
        nodes = Graph.initialNodes();
        edges = Graph.initialEdges();
        selectedNodeId = "n3";
        addedCounter = 0;
        layoutTick += 1;
        showToast(t`Reset to the morning PR digest flow`, false);
    }

    function addNodeOfType(type) {
        clearRun();
        addedCounter += 1;
        var pos = Graph.pickDropPosition(nodes, addedCounter - 1);
        var id = "u" + addedCounter;
        var next = nodes.slice();
        next.push({
            id: id,
            type: type,
            x: pos.x,
            y: pos.y,
            meta: Graph.defaultMeta(type),
            chip: ""
        });
        nodes = next;
        selectedNodeId = id;
        addMenuOpen = false;
        layoutTick += 1;
        var spec = Graph.specOf(type);
        showToast(t`Added ${spec.label}`, false);
    }

    function removeNode(nodeId) {
        if (nodes.length <= 1) {
            showToast(t`Keep at least one node on the canvas`, true);
            return;
        }
        clearRun();
        var nextNodes = [];
        for (var i = 0; i < nodes.length; i++) {
            if (nodes[i].id !== nodeId)
                nextNodes.push(nodes[i]);
        }
        var nextEdges = [];
        for (var j = 0; j < edges.length; j++) {
            if (edges[j].fromNode !== nodeId && edges[j].toNode !== nodeId)
                nextEdges.push(edges[j]);
        }
        nodes = nextNodes;
        edges = nextEdges;
        if (selectedNodeId === nodeId)
            selectedNodeId = nextNodes.length > 0 ? nextNodes[0].id : "";
        layoutTick += 1;
        showToast(t`Removed node`, false);
    }

    function removeEdge(edgeId) {
        clearRun();
        var next = [];
        for (var i = 0; i < edges.length; i++) {
            if (edges[i].id !== edgeId)
                next.push(edges[i]);
        }
        edges = next;
        if (hoveredEdgeId === edgeId)
            hoveredEdgeId = "";
        layoutTick += 1;
    }

    function edgeToInput(nodeId, portId) {
        for (var i = 0; i < edges.length; i++) {
            if (edges[i].toNode === nodeId && edges[i].toPort === portId)
                return edges[i];
        }
        return null;
    }

    Timer {
        id: toastTimer
        interval: 2600
        onTriggered: editor.toastText = ""
    }

    Timer {
        id: stepTimer
        interval: Theme.calm ? 340 : 280
        onTriggered: editor.finishCurrentStep()
    }

    NumberAnimation {
        id: pulseAnim
        target: editor
        property: "pulseProgress"
        from: 0
        to: 1
        duration: 420
        easing.type: Easing.InOutQuad
        onFinished: editor.finishCurrentStep()
    }

    Keys.onPressed: function (event) {
        if (event.key === Key.A && (event.modifiers & Modifier.Shift)) {
            editor.addMenuOpen = !editor.addMenuOpen;
            event.accepted = true;
        } else if (event.key === Key.Escape && editor.addMenuOpen) {
            editor.addMenuOpen = false;
            event.accepted = true;
        } else if ((event.key === Key.Delete || event.key === Key.X) && editor.selectedNodeId !== "" && !editor.addMenuOpen) {
            editor.removeNode(editor.selectedNodeId);
            event.accepted = true;
        }
    }

    Rectangle {
        id: frame
        width: parent.width
        implicitHeight: bodyCol.implicitHeight
        height: implicitHeight
        radius: editor.frameRadius
        fill: Theme.surface
        border.width: 1
        border.color: Theme.divider

        // One bright accent hairline along the top edge
        Rectangle {
            x: 1
            y: 0
            width: parent.width - 2
            height: 2
            gradient: Gradient {
                orientation: Gradient.Horizontal
                GradientStop { position: 0.0; color: Theme.accent }
                GradientStop { position: 0.5; color: Theme.accent2 }
                GradientStop { position: 1.0; color: "transparent" }
            }
        }

        Column {
            id: bodyCol
            width: parent.width

            // --- Toolbar ---
            Rectangle {
                id: toolbar
                width: parent.width
                height: toolbarContent.implicitHeight + 20
                fill: Theme.surfaceRaised
                radius: Math.max(0, editor.frameRadius - 1)

                Rectangle {
                    anchors.left: parent.left
                    anchors.right: parent.right
                    anchors.bottom: parent.bottom
                    height: 1
                    fill: Theme.divider
                }

                Flow {
                    id: toolbarContent
                    x: 14
                    y: 10
                    width: parent.width - 28
                    spacing: 10

                    // Title + counts
                    Row {
                        height: 32
                        spacing: 8

                        Rectangle {
                            Layout.alignment: Align.VCenter
                            width: 8
                            height: 8
                            radius: Theme.brackets ? 0 : 4
                            fill: editor.running ? Theme.accent2 : Theme.accent
                        }

                        Text {
                            Layout.alignment: Align.VCenter
                            text: t`Morning PR digest`
                            color: Theme.text
                            font.family: Theme.sans
                            font.size: Theme.uiSize
                            font.weight: Font.DemiBold
                        }

                        Text {
                            Layout.alignment: Align.VCenter
                            text: t`${editor.nodes.length} nodes · ${editor.edges.length} wires`
                            color: Theme.textMuted
                            font.family: Theme.mono
                            font.size: Theme.captionSize
                        }
                    }

                    // Spacer on wide screens
                    Item {
                        visible: editor.width >= 640
                        width: Math.max(8, toolbarContent.width - 230 - actionRow.implicitWidth - 20)
                        height: 1
                    }

                    // Action buttons
                    Flow {
                        id: actionRow
                        spacing: 8

                        // Phone scroll/interact toggle
                        Rectangle {
                            id: interactBtn
                            visible: editor.compactPhone
                            objectName: "flowInteractBtn"
                            width: interactLabel.implicitWidth + 20
                            height: 32
                            radius: editor.chipRadius
                            fill: editor.phoneInteract ? Color.of(Theme.accent).alpha(0.2) : Theme.surface
                            border.width: 1
                            border.color: editor.phoneInteract ? Theme.accent : Theme.border

                            Text {
                                id: interactLabel
                                anchors.centerIn: parent
                                text: editor.phoneInteract ? t`Done editing` : t`Edit canvas`
                                color: editor.phoneInteract ? Theme.link : Theme.text
                                font.family: Theme.sans
                                font.size: Theme.captionSize
                                font.weight: Font.DemiBold
                            }

                            Tap {
                                gesturePolicy: Tap.ReleaseWithinBounds; longPressThreshold: 0
                                onTapped: editor.phoneInteract = !editor.phoneInteract
                            } Hover { cursorShape: Cursor.PointingHand }
                        }

                        // + Add node button
                        Rectangle {
                            id: addBtn
                            objectName: "flowAddBtn"
                            width: addRow.implicitWidth + 20
                            height: Theme.narrow ? Theme.target : 32
                            radius: editor.chipRadius
                            fill: editor.addMenuOpen ? Theme.surfaceSelected : (addMouse.containsMouse ? Theme.surfaceHover : Theme.surface)
                            border.width: 1
                            border.color: editor.addMenuOpen ? Theme.accent : Theme.border
                            Accessible.role: Accessible.Button
                            Accessible.name: t`Add node`
                            activeFocusOnTab: true
                            Accessible.onPressAction: () => { editor.addMenuOpen = !editor.addMenuOpen; }
                            Keys.onPressed: (event) => {
                                if (event.key === Key.Return || event.key === Key.Enter || event.key === Key.Space) {
                                    editor.addMenuOpen = !editor.addMenuOpen;
                                    event.accepted = true;
                                }
                            }

                            Rectangle {
                                visible: addBtn.activeFocus
                                x: -3
                                y: -3
                                width: parent.width + 6
                                height: parent.height + 6
                                radius: editor.chipRadius + 3
                                fill: "transparent"
                                border.width: 2
                                border.color: Theme.focusRing
                            }

                            Row {
                                id: addRow
                                anchors.centerIn: parent
                                spacing: 6

                                Text {
                                    text: t`+ Add node`
                                    color: Theme.text
                                    font.family: Theme.sans
                                    font.size: Theme.captionSize
                                    font.weight: Font.DemiBold
                                }

                                Text {
                                    visible: !editor.compactPhone
                                    text: t`Shift+A`
                                    color: Theme.textMuted
                                    font.family: Theme.mono
                                    font.size: 10
                                    Layout.alignment: Align.VCenter
                                }
                            }

                            PointerArea {
                                id: addMouse
                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: Cursor.PointingHand
                                onClicked: {
                                    editor.forceActiveFocus();
                                    editor.addMenuOpen = !editor.addMenuOpen;
                                }
                            }
                        }

                        // Run button (primary accent)
                        Rectangle {
                            id: runBtn
                            objectName: "flowRunBtn"
                            width: runLabel.implicitWidth + 24
                            height: Theme.narrow ? Theme.target : 32
                            radius: editor.chipRadius
                            fill: runMouse.pressed ? Theme.accentPressed : (runMouse.containsMouse ? Theme.accentHover : Theme.accent)
                            Accessible.role: Accessible.Button
                            Accessible.name: t`Run flow`
                            activeFocusOnTab: true
                            Accessible.onPressAction: () => { editor.startRun(); }
                            Keys.onPressed: (event) => {
                                if (event.key === Key.Return || event.key === Key.Enter || event.key === Key.Space) {
                                    editor.startRun();
                                    event.accepted = true;
                                }
                            }

                            Rectangle {
                                visible: runBtn.activeFocus
                                x: -3
                                y: -3
                                width: parent.width + 6
                                height: parent.height + 6
                                radius: editor.chipRadius + 3
                                fill: "transparent"
                                border.width: 2
                                border.color: Theme.focusRing
                            }

                            Text {
                                id: runLabel
                                anchors.centerIn: parent
                                text: editor.running ? t`Running…` : t`▶ Run`
                                color: Theme.textOnAccent
                                font.family: Theme.sans
                                font.size: Theme.captionSize
                                font.weight: Font.DemiBold
                            }

                            PointerArea {
                                id: runMouse
                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: Cursor.PointingHand
                                onClicked: {
                                    editor.forceActiveFocus();
                                    editor.startRun();
                                }
                            }
                        }

                        // Reset button
                        Rectangle {
                            id: resetBtn
                            objectName: "flowResetBtn"
                            width: resetLabel.implicitWidth + 20
                            height: Theme.narrow ? Theme.target : 32
                            radius: editor.chipRadius
                            fill: resetMouse.pressed ? Theme.surfacePressed : (resetMouse.containsMouse ? Theme.surfaceHover : Theme.surface)
                            border.width: 1
                            border.color: Theme.border
                            Accessible.role: Accessible.Button
                            Accessible.name: t`Reset flow`
                            activeFocusOnTab: true
                            Accessible.onPressAction: () => { editor.resetFlow(); }
                            Keys.onPressed: (event) => {
                                if (event.key === Key.Return || event.key === Key.Enter || event.key === Key.Space) {
                                    editor.resetFlow();
                                    event.accepted = true;
                                }
                            }

                            Rectangle {
                                visible: resetBtn.activeFocus
                                x: -3
                                y: -3
                                width: parent.width + 6
                                height: parent.height + 6
                                radius: editor.chipRadius + 3
                                fill: "transparent"
                                border.width: 2
                                border.color: Theme.focusRing
                            }

                            Text {
                                id: resetLabel
                                anchors.centerIn: parent
                                text: t`Reset`
                                color: Theme.text
                                font.family: Theme.sans
                                font.size: Theme.captionSize
                                font.weight: Font.DemiBold
                            }

                            PointerArea {
                                id: resetMouse
                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: Cursor.PointingHand
                                onClicked: {
                                    editor.forceActiveFocus();
                                    editor.resetFlow();
                                }
                            }
                        }
                    }
                }
            }

            // --- Main body: Canvas + side/bottom Inspector ---
            Item {
                id: mainArea
                width: parent.width
                readonly property int inspectorWideW: 256
                readonly property real stageW: editor.wideLayout ? (width - inspectorWideW - 1) : width
                readonly property real worldScale: Math.min(1.0, Math.max(0.36, (stageW - 16) / Graph.WORLD_W))
                readonly property int stageH: Math.max(204, Math.round(Graph.WORLD_H * worldScale) + 28)
                height: editor.wideLayout ? Math.max(stageH, inspectorCol.implicitHeight + 28) : (stageH + 1 + inspectorCol.implicitHeight + 28)

                // --- Interactive Graph Stage ---
                Rectangle {
                    id: stage
                    objectName: "flowCanvas"
                    Accessible.role: Accessible.Graphic
                    Accessible.name: t`Flow canvas: drag a node to move it, or from a socket to wire it`
                    x: 0
                    y: 0
                    width: mainArea.stageW
                    height: editor.wideLayout ? mainArea.height : mainArea.stageH
                    fill: Theme.stage
                    clip: true

                    // Subtle calm background grid (lightweight hairlines)
                    Repeater {
                        model: 7
                        delegate: Rectangle {
                            required property int index
                            x: Math.round((index + 1) * stage.width / 8)
                            y: 0
                            width: 1
                            height: stage.height
                            fill: Color.of(Theme.divider).alpha(0.45)
                        }
                    }
                    Repeater {
                        model: 4
                        delegate: Rectangle {
                            required property int index
                            x: 0
                            y: Math.round((index + 1) * stage.height / 5)
                            width: stage.width
                            height: 1
                            fill: Color.of(Theme.divider).alpha(0.45)
                        }
                    }

                    // Scaled world containing SVG bezier wires, node cards, and run pulses
                    Item {
                        id: world
                        x: Math.round((stage.width - Graph.WORLD_W * mainArea.worldScale) / 2)
                        y: Math.round((stage.height - Graph.WORLD_H * mainArea.worldScale) / 2)
                        width: Graph.WORLD_W
                        height: Graph.WORLD_H
                        scale: mainArea.worldScale
                        transformOrigin: Item.TopLeft

                        // --- Committed Bezier Wires (SVG via QtQuick.Shapes, prerenders cleanly!) ---
                        Repeater {
                            model: editor.edges

                            delegate: Shape {
                                id: wireItem
                                required property unknown modelData

                                readonly property unknown curve: editor.layoutTick >= 0 ? Graph.edgeCurve(modelData, editor.nodes) : Graph.edgeCurve(modelData, editor.nodes)
                                readonly property bool hovered: editor.hoveredEdgeId === modelData.id
                                readonly property bool active: editor.activeEdgeIds.indexOf(modelData.id) >= 0
                                readonly property color wireColour: hovered ? Theme.danger : editor.colourForPort(editor.edgeSourcePortType(modelData))

                                objectName: "flowEdge:" + modelData.id

                                ShapePath {
                                    fillColor: "transparent"
                                    strokeColor: wireItem.wireColour
                                    strokeWidth: wireItem.hovered ? 3.5 : (wireItem.active ? 3.2 : 2.2)
                                    capStyle: ShapePath.RoundCap
                                    startX: wireItem.curve.sx
                                    startY: wireItem.curve.sy

                                    PathCubic {
                                        control1X: wireItem.curve.c1x
                                        control1Y: wireItem.curve.c1y
                                        control2X: wireItem.curve.c2x
                                        control2Y: wireItem.curve.c2y
                                        x: wireItem.curve.ex
                                        y: wireItem.curve.ey
                                    }
                                }
                            }
                        }

                        // --- Live Wire Preview while dragging from socket ---
                        Shape {
                            id: previewWire
                            visible: editor.wireDrag !== null
                            z: 5

                            readonly property unknown pCurve: {
                                if (!editor.wireDrag)
                                    return { sx: 0, sy: 0, c1x: 0, c1y: 0, c2x: 0, c2y: 0, ex: 0, ey: 0 };
                                return Graph.wireCurve(
                                    { x: editor.wireDrag.sx, y: editor.wireDrag.sy },
                                    { x: editor.wireDrag.x, y: editor.wireDrag.y }
                                );
                            }

                            ShapePath {
                                fillColor: "transparent"
                                strokeColor: editor.wireDrag
                                    ? (editor.wireDrag.targetNodeId && !editor.wireDrag.targetValid ? Theme.danger : editor.colourForPort(editor.wireDrag.portType))
                                    : Theme.accent
                                strokeWidth: 2.5
                                capStyle: ShapePath.RoundCap
                                strokeStyle: ShapePath.DashLine
                                dashPattern: [4, 3]
                                startX: previewWire.pCurve.sx
                                startY: previewWire.pCurve.sy

                                PathCubic {
                                    control1X: previewWire.pCurve.c1x
                                    control1Y: previewWire.pCurve.c1y
                                    control2X: previewWire.pCurve.c2x
                                    control2Y: previewWire.pCurve.c2y
                                    x: previewWire.pCurve.ex
                                    y: previewWire.pCurve.ey
                                }
                            }
                        }

                        // --- Node Cards ---
                        Repeater {
                            model: editor.nodes

                            delegate: FlowNode {
                                required property unknown modelData
                                nodeData: modelData
                                layoutTick: editor.layoutTick
                                selected: editor.selectedNodeId === modelData.id
                                activeRun: editor.activeNodeId === modelData.id
                                runText: editor.runVersion >= 0 && editor.runResults[modelData.id] ? editor.runResults[modelData.id] : ""
                                targetPortId: editor.wireDrag && editor.wireDrag.targetNodeId === modelData.id ? editor.wireDrag.targetPortId : ""
                                targetValid: editor.wireDrag ? editor.wireDrag.targetValid : true
                                shakeTick: editor.shakeNodeId === modelData.id ? editor.shakeTick : 0
                                z: editor.selectedNodeId === modelData.id ? 3 : 2
                            }
                        }

                        // --- Travelling Pulse Dots during Run (disabled in Calm mode) ---
                        Repeater {
                            model: !Theme.calm && editor.running ? editor.activeEdgeIds : []

                            delegate: Item {
                                id: pulseWrap
                                required property string modelData
                                z: 8

                                readonly property unknown edgeObj: {
                                    for (var i = 0; i < editor.edges.length; i++) {
                                        if (editor.edges[i].id === modelData)
                                            return editor.edges[i];
                                    }
                                    return null;
                                }
                                readonly property unknown pt: {
                                    if (!edgeObj)
                                        return { x: -100, y: -100 };
                                    var c = Graph.edgeCurve(edgeObj, editor.nodes);
                                    return Graph.cubicPoint(c, editor.pulseProgress);
                                }
                                readonly property color dotColor: edgeObj ? editor.colourForPort(editor.edgeSourcePortType(edgeObj)) : Theme.accent

                                // Soft outer halo
                                Rectangle {
                                    x: pulseWrap.pt.x - 9
                                    y: pulseWrap.pt.y - 9
                                    width: 18
                                    height: 18
                                    radius: Theme.brackets ? 0 : 9
                                    fill: Color.of(pulseWrap.dotColor).alpha(0.3)
                                }

                                // Crisp inner pulse
                                Rectangle {
                                    x: pulseWrap.pt.x - 4.5
                                    y: pulseWrap.pt.y - 4.5
                                    width: 9
                                    height: 9
                                    radius: Theme.brackets ? 0 : 4.5
                                    fill: pulseWrap.dotColor
                                    border.width: 1.5
                                    border.color: Theme.surfaceRaised
                                }
                            }
                        }
                    }

                    // --- Unified Canvas Pointer Area ---
                    // On desktop (or phone when "Edit canvas" is active), preventStealing
                    // enables smooth dragging; on phone by default it stays false so vertical
                    // swipes scroll the page naturally past the editor.
                    PointerArea {
                        id: canvasMouse
                        objectName: "flowCanvasInput"
                        Accessible.ignored: true
                        anchors.fill: parent
                        hoverEnabled: true
                        preventStealing: editor.canDrag
                        z: 10

                        cursorShape: {
                            if (editor.nodeDrag)
                                return Cursor.ClosedHand;
                            if (editor.wireDrag || editor.hoveredSocket || editor.hoveredEdgeId !== "")
                                return Cursor.PointingHand;
                            return Cursor.Arrow;
                        }

                        function toWorld(mx, my) {
                            return {
                                x: (mx - world.x) / mainArea.worldScale,
                                y: (my - world.y) / mainArea.worldScale
                            };
                        }

                        onPressed: function (mouse) {
                            editor.forceActiveFocus();
                            if (editor.addMenuOpen)
                                editor.addMenuOpen = false;
                            var pt = toWorld(mouse.x, mouse.y);

                            // Scroll-safe phone mode: tap selects a node without dragging.
                            if (!editor.canDrag) {
                                var tapped = Graph.hitNode(editor.nodes, pt.x, pt.y, editor.runResults);
                                if (tapped)
                                    editor.selectedNodeId = tapped.id;
                                return;
                            }

                            // 1. Output socket -> start dragging a new wire
                            var outSock = Graph.hitSocket(editor.nodes, pt.x, pt.y, "out", 14);
                            if (outSock) {
                                editor.wireDrag = {
                                    fromNode: outSock.nodeId,
                                    fromPort: outSock.portId,
                                    portType: outSock.portType,
                                    sx: outSock.x,
                                    sy: outSock.y,
                                    x: pt.x,
                                    y: pt.y,
                                    targetNodeId: "",
                                    targetPortId: "",
                                    targetValid: true,
                                    detached: false
                                };
                                editor.hoveredEdgeId = "";
                                return;
                            }

                            // 2. Wired input socket -> detach wire end to re-route or drop to delete
                            var inSock = Graph.hitSocket(editor.nodes, pt.x, pt.y, "in", 14);
                            if (inSock) {
                                var existing = editor.edgeToInput(inSock.nodeId, inSock.portId);
                                if (existing) {
                                    var srcNode = Graph.nodeById(editor.nodes, existing.fromNode);
                                    var srcPos = srcNode ? Graph.socketPos(srcNode, "out", existing.fromPort) : { x: pt.x, y: pt.y };
                                    var srcType = editor.edgeSourcePortType(existing);
                                    editor.removeEdge(existing.id);
                                    editor.wireDrag = {
                                        fromNode: existing.fromNode,
                                        fromPort: existing.fromPort,
                                        portType: srcType,
                                        sx: srcPos.x,
                                        sy: srcPos.y,
                                        x: pt.x,
                                        y: pt.y,
                                        targetNodeId: "",
                                        targetPortId: "",
                                        targetValid: true,
                                        detached: true
                                    };
                                    return;
                                }
                            }

                            // 3. Node card -> select and start dragging
                            var hit = Graph.hitNode(editor.nodes, pt.x, pt.y, editor.runResults);
                            if (hit) {
                                editor.selectedNodeId = hit.id;
                                editor.nodeDrag = {
                                    id: hit.id,
                                    offsetX: pt.x - hit.x,
                                    offsetY: pt.y - hit.y
                                };
                                editor.hoveredEdgeId = "";
                                return;
                            }

                            // 4. Wire click -> remove wire
                            var edge = Graph.hitEdge(editor.edges, editor.nodes, pt.x, pt.y, 12);
                            if (edge) {
                                editor.removeEdge(edge.id);
                                editor.showToast(t`Wire removed`, false);
                                return;
                            }
                        }

                        onPositionChanged: function (mouse) {
                            var pt = toWorld(mouse.x, mouse.y);

                            if (editor.nodeDrag) {
                                var node = Graph.nodeById(editor.nodes, editor.nodeDrag.id);
                                if (node) {
                                    var showRun = Boolean(editor.runResults[node.id]);
                                    var h = Graph.nodeHeight(node, showRun);
                                    node.x = Math.round(Math.max(8, Math.min(Graph.WORLD_W - Graph.NODE_W - 8, pt.x - editor.nodeDrag.offsetX)));
                                    node.y = Math.round(Math.max(8, Math.min(Graph.WORLD_H - h - 8, pt.y - editor.nodeDrag.offsetY)));
                                    editor.layoutTick += 1;
                                }
                                return;
                            }

                            if (editor.wireDrag) {
                                var cand = Graph.hitSocket(editor.nodes, pt.x, pt.y, "in", 18);
                                var tNode = "";
                                var tPort = "";
                                var valid = true;
                                if (cand) {
                                    tNode = cand.nodeId;
                                    tPort = cand.portId;
                                    var check = Graph.validateWire(
                                        editor.nodes,
                                        editor.edges,
                                        editor.wireDrag.fromNode,
                                        editor.wireDrag.fromPort,
                                        cand.nodeId,
                                        cand.portId,
                                        null
                                    );
                                    valid = check.ok;
                                }
                                editor.wireDrag = {
                                    fromNode: editor.wireDrag.fromNode,
                                    fromPort: editor.wireDrag.fromPort,
                                    portType: editor.wireDrag.portType,
                                    sx: editor.wireDrag.sx,
                                    sy: editor.wireDrag.sy,
                                    x: cand ? cand.x : pt.x,
                                    y: cand ? cand.y : pt.y,
                                    targetNodeId: tNode,
                                    targetPortId: tPort,
                                    targetValid: valid,
                                    detached: editor.wireDrag.detached
                                };
                                return;
                            }

                            // Hover feedback
                            if (!editor.canDrag)
                                return;
                            var sock = Graph.hitSocket(editor.nodes, pt.x, pt.y, null, 13);
                            editor.hoveredSocket = sock;
                            if (sock) {
                                editor.hoveredEdgeId = "";
                            } else {
                                var hitNodeCard = Graph.hitNode(editor.nodes, pt.x, pt.y, editor.runResults);
                                if (hitNodeCard) {
                                    editor.hoveredEdgeId = "";
                                } else {
                                    var e = Graph.hitEdge(editor.edges, editor.nodes, pt.x, pt.y, 10);
                                    editor.hoveredEdgeId = e ? e.id : "";
                                }
                            }
                        }

                        onReleased: function (mouse) {
                            if (editor.nodeDrag) {
                                editor.nodeDrag = null;
                                return;
                            }
                            if (editor.wireDrag) {
                                var drag = editor.wireDrag;
                                var pt = toWorld(mouse.x, mouse.y);
                                var target = Graph.hitSocket(editor.nodes, pt.x, pt.y, "in", 20);
                                editor.wireDrag = null;
                                if (target) {
                                    var check = Graph.validateWire(
                                        editor.nodes,
                                        editor.edges,
                                        drag.fromNode,
                                        drag.fromPort,
                                        target.nodeId,
                                        target.portId,
                                        null
                                    );
                                    if (!check.ok) {
                                        editor.shakeNodeId = target.nodeId;
                                        editor.shakeTick += 1;
                                        editor.showToast(check.reason, true);
                                        return;
                                    }
                                    editor.clearRun();
                                    var next = [];
                                    for (var i = 0; i < editor.edges.length; i++) {
                                        var existing = editor.edges[i];
                                        if (existing.toNode === target.nodeId && existing.toPort === target.portId)
                                            continue;
                                        next.push(existing);
                                    }
                                    editor.edgeCounter += 1;
                                    next.push({
                                        id: "e" + editor.edgeCounter,
                                        fromNode: drag.fromNode,
                                        fromPort: drag.fromPort,
                                        toNode: target.nodeId,
                                        toPort: target.portId
                                    });
                                    editor.edges = next;
                                    editor.layoutTick += 1;
                                    editor.showToast(t`Connected ${drag.fromPort} → ${target.portId}`, false);
                                } else if (drag.detached) {
                                    editor.showToast(t`Wire disconnected`, false);
                                }
                            }
                        }

                        onExited: {
                            if (!editor.wireDrag && !editor.nodeDrag) {
                                editor.hoveredEdgeId = "";
                                editor.hoveredSocket = null;
                            }
                        }
                    }

                    // Subtle wire hover cue
                    Rectangle {
                        visible: editor.hoveredEdgeId !== "" && !editor.wireDrag && !editor.nodeDrag
                        z: 15
                        anchors.top: parent.top
                        anchors.right: parent.right
                        anchors.margins: 10
                        width: hoverHintText.implicitWidth + 16
                        height: 24
                        radius: editor.chipRadius
                        fill: Theme.surfaceRaised
                        border.width: 1
                        border.color: Theme.danger

                        Text {
                            id: hoverHintText
                            anchors.centerIn: parent
                            text: t`Click wire to remove`
                            color: Theme.danger
                            font.family: Theme.sans
                            font.size: 11
                            font.weight: Font.DemiBold
                        }
                    }

                    // Phone scroll-safe pill reminder
                    Rectangle {
                        visible: editor.compactPhone && !editor.phoneInteract
                        z: 14
                        anchors.bottom: parent.bottom
                        anchors.right: parent.right
                        anchors.margins: 8
                        width: scrollNote.implicitWidth + 14
                        height: 22
                        radius: editor.chipRadius
                        fill: Theme.surfaceRaised
                        border.width: 1
                        border.color: Theme.divider

                        Text {
                            id: scrollNote
                            anchors.centerIn: parent
                            text: t`Tap a node to inspect · Edit canvas to drag`
                            color: Theme.textMuted
                            font.family: Theme.sans
                            font.size: 10
                        }
                    }

                    // Feedback toast (ports must match, no loops, etc.)
                    Rectangle {
                        id: toastPill
                        objectName: "flowToast"
                        visible: editor.toastText.length > 0
                        z: 18
                        anchors.bottom: parent.bottom
                        anchors.horizontalCenter: parent.horizontalCenter
                        anchors.bottomMargin: 10
                        width: Math.min(parent.width - 24, toastLabel.implicitWidth + 22)
                        height: 28
                        radius: editor.chipRadius
                        fill: Theme.surfaceRaised
                        border.width: 1.5
                        border.color: editor.toastError ? Theme.danger : Theme.accent

                        Text {
                            id: toastLabel
                            anchors.centerIn: parent
                            width: Math.min(implicitWidth, parent.width - 16)
                            align: Text.AlignHCenter
                            text: editor.toastText
                            color: editor.toastError ? Theme.danger : Theme.text
                            font.family: Theme.sans
                            font.size: 11
                            font.weight: Font.DemiBold
                            elide: Text.ElideRight
                        }
                    }

                    // Floating "+ Add node" menu (Shift+A)
                    Rectangle {
                        id: addMenu
                        objectName: "flowAddMenu"
                        visible: editor.addMenuOpen
                        z: 22
                        x: 12
                        y: 12
                        width: Math.min(248, parent.width - 24)
                        height: menuCol.implicitHeight + 16
                        radius: editor.chipRadius
                        fill: Theme.surfaceRaised
                        border.width: 1
                        border.color: Theme.border

                        Column {
                            id: menuCol
                            x: 8
                            y: 8
                            width: parent.width - 16
                            spacing: 4

                            Text {
                                Layout.leftMargin: 6
                                text: t`Add a node`
                                color: Theme.textMuted
                                font.family: Theme.mono
                                font.size: 10
                                font.weight: Font.DemiBold
                                bottomPadding: 4
                            }

                            Repeater {
                                model: Graph.ADD_PALETTE

                                delegate: Rectangle {
                                    id: optRow
                                    required property string modelData
                                    readonly property unknown optSpec: Graph.specOf(modelData)

                                    objectName: "flowAddOption:" + modelData
                                    width: menuCol.width
                                    height: 40
                                    radius: editor.chipRadius
                                    fill: optMouse.containsMouse ? Theme.surfaceHover : "transparent"

                                    Row {
                                        x: 8
                                        anchors.verticalCenter: parent.verticalCenter
                                        spacing: 8
                                        width: parent.width - 16

                                        Rectangle {
                                            Layout.alignment: Align.VCenter
                                            width: 8
                                            height: 8
                                            radius: Theme.brackets ? 0 : 4
                                            fill: editor.colourForCategory(optRow.optSpec.category)
                                        }

                                        Column {
                                            width: parent.width - 20
                                            spacing: 1

                                            Text {
                                                text: optRow.optSpec.label
                                                color: Theme.text
                                                font.family: Theme.sans
                                                font.size: 12
                                                font.weight: Font.DemiBold
                                            }

                                            Text {
                                                width: parent.width
                                                text: optRow.optSpec.type
                                                color: Theme.textMuted
                                                font.family: Theme.mono
                                                font.size: 10
                                                elide: Text.ElideRight
                                            }
                                        }
                                    }

                                    PointerArea {
                                        id: optMouse
                                        anchors.fill: parent
                                        hoverEnabled: true
                                        cursorShape: Cursor.PointingHand
                                        onClicked: editor.addNodeOfType(optRow.modelData)
                                    }
                                }
                            }
                        }
                    }
                }

                // --- Divider between canvas and inspector ---
                Rectangle {
                    x: editor.wideLayout ? mainArea.stageW : 0
                    y: editor.wideLayout ? 0 : mainArea.stageH
                    width: editor.wideLayout ? 1 : mainArea.width
                    height: editor.wideLayout ? mainArea.height : 1
                    fill: Theme.divider
                }

                // --- Inspector Pane (side on desktop, bottom on narrow/phone) ---
                Rectangle {
                    id: inspector
                    objectName: "flowInspector"
                    x: editor.wideLayout ? (mainArea.stageW + 1) : 0
                    y: editor.wideLayout ? 0 : (mainArea.stageH + 1)
                    width: editor.wideLayout ? mainArea.inspectorWideW : mainArea.width
                    height: editor.wideLayout ? mainArea.height : (inspectorCol.implicitHeight + 28)
                    fill: Theme.surface

                    Column {
                        id: inspectorCol
                        x: 16
                        y: 14
                        width: parent.width - 32
                        spacing: 10

                        // Inspector header row
                        Item {
                            width: parent.width
                            height: Theme.narrow ? Theme.target : 24

                            Text {
                                anchors.verticalCenter: parent.verticalCenter
                                text: t`INSPECTOR`
                                color: Theme.textMuted
                                font.family: Theme.mono
                                font.size: 10
                                font.weight: Font.DemiBold
                                font.letterSpacing: 1
                            }

                            // A button of the least size a press needs, its word at its right.
                            Item {
                                id: removeBtn
                                visible: editor.selectedNode !== null && editor.nodes.length > 1
                                anchors.right: parent.right
                                anchors.verticalCenter: parent.verticalCenter
                                width: Math.max(removeWord.implicitWidth + 8, Theme.narrow ? Theme.target : 24)
                                height: Theme.narrow ? Theme.target : 24
                                activeFocusOnTab: visible
                                Accessible.role: Accessible.Button
                                Accessible.name: t`Remove the selected node`
                                Accessible.onPressAction: () => { if (editor.selectedNode) editor.removeNode(editor.selectedNode.id); }
                                Keys.onPressed: (event) => {
                                    if ((event.key === Key.Return || event.key === Key.Enter || event.key === Key.Space) && editor.selectedNode) {
                                        editor.removeNode(editor.selectedNode.id);
                                        event.accepted = true;
                                    }
                                }

                                Text {
                                    id: removeWord
                                    anchors.right: parent.right
                                    anchors.rightMargin: 4
                                    anchors.verticalCenter: parent.verticalCenter
                                    text: t`Remove`
                                    color: removeMouse.containsMouse ? Theme.danger : Theme.textMuted
                                    font.family: Theme.sans
                                    font.size: 11
                                    font.weight: Font.DemiBold
                                    font.underline: removeMouse.containsMouse || removeBtn.activeFocus
                                    Accessible.ignored: true
                                }

                                PointerArea {
                                    id: removeMouse
                                    anchors.fill: parent
                                    Accessible.ignored: true
                                    hoverEnabled: true
                                    cursorShape: Cursor.PointingHand
                                    onClicked: {
                                        if (editor.selectedNode)
                                            editor.removeNode(editor.selectedNode.id);
                                    }
                                }
                            }
                        }

                        // Selected node label + category dot
                        Row {
                            visible: editor.selectedSpec !== null
                            spacing: 8
                            width: parent.width

                            Rectangle {
                                Layout.alignment: Align.VCenter
                                width: 9
                                height: 9
                                radius: Theme.brackets ? 0 : 4.5
                                fill: editor.selectedSpec ? editor.colourForCategory(editor.selectedSpec.category) : Theme.accent
                            }

                            Text {
                                objectName: "flowInspectorTitle"
                                text: editor.selectedSpec ? editor.selectedSpec.label : ""
                                color: Theme.text
                                font.family: Theme.sans
                                font.size: Theme.bodySize
                                font.weight: Font.DemiBold
                            }
                        }

                        // Type id & category pills
                        Flow {
                            visible: editor.selectedSpec !== null
                            width: parent.width
                            spacing: 6

                            Rectangle {
                                width: typeIdText.implicitWidth + 12
                                height: 20
                                radius: editor.chipRadius
                                fill: Theme.codeBg
                                border.width: 1
                                border.color: Theme.divider

                                Text {
                                    id: typeIdText
                                    objectName: "flowInspectorType"
                                    anchors.centerIn: parent
                                    text: editor.selectedSpec ? editor.selectedSpec.type : ""
                                    color: Theme.codeFg
                                    font.family: Theme.mono
                                    font.size: 11
                                }
                            }

                            Rectangle {
                                width: catTagText.implicitWidth + 12
                                height: 20
                                radius: editor.chipRadius
                                fill: editor.selectedSpec ? Color.of(editor.colourForCategory(editor.selectedSpec.category)).alpha(Theme.dark ? 0.22 : 0.14) : Theme.surfaceRaised

                                Text {
                                    id: catTagText
                                    anchors.centerIn: parent
                                    text: editor.selectedSpec ? Graph.categoryName(editor.selectedSpec.category) : ""
                                    color: Theme.text
                                    font.family: Theme.sans
                                    font.size: 11
                                }
                            }

                            Rectangle {
                                visible: Boolean(editor.selectedNode && editor.selectedNode.chip && editor.selectedNode.chip.length > 0)
                                width: chipBadgeText.implicitWidth + 12
                                height: 20
                                radius: editor.chipRadius
                                fill: Color.of(Theme.accent).alpha(Theme.dark ? 0.22 : 0.14)

                                Text {
                                    id: chipBadgeText
                                    anchors.centerIn: parent
                                    text: editor.selectedNode && editor.selectedNode.chip ? editor.selectedNode.chip : ""
                                    color: Theme.link
                                    font.family: Theme.mono
                                    font.size: 11
                                    font.weight: Font.DemiBold
                                }
                            }
                        }

                        // Description
                        Text {
                            visible: editor.selectedSpec !== null
                            width: parent.width
                            text: editor.selectedSpec ? editor.selectedSpec.description : ""
                            color: Theme.textMuted
                            font.family: Theme.sans
                            font.size: Theme.captionSize
                            lineHeightMode: Text.FixedHeight
                            lineHeight: Theme.captionLine
                            wrap: Text.WordWrap
                        }

                        // Config preview line when present
                        Rectangle {
                            visible: Boolean(editor.selectedNode && editor.selectedNode.meta && editor.selectedNode.meta.length > 0)
                            width: parent.width
                            height: metaValText.implicitHeight + 10
                            radius: editor.chipRadius
                            fill: Theme.surfaceRaised
                            border.width: 1
                            border.color: Theme.divider

                            Text {
                                id: metaValText
                                x: 8
                                y: 5
                                width: parent.width - 16
                                text: editor.selectedNode ? editor.selectedNode.meta : ""
                                color: Theme.text
                                font.family: Theme.mono
                                font.size: 11
                                wrap: Text.WordWrap
                            }
                        }

                        // Ports section
                        Column {
                            visible: editor.selectedSpec !== null
                            width: parent.width
                            spacing: 5

                            Text {
                                text: t`PORTS`
                                color: Theme.textMuted
                                font.family: Theme.mono
                                font.size: 10
                                font.weight: Font.DemiBold
                                font.letterSpacing: 1
                            }

                            Repeater {
                                model: editor.selectedSpec ? editor.selectedSpec.inputs : []
                                delegate: Row {
                                    required property unknown modelData
                                    spacing: 6
                                    width: inspectorCol.width

                                    Rectangle {
                                        Layout.alignment: Align.VCenter
                                        width: 8
                                        height: 8
                                        radius: Theme.brackets ? 0 : 4
                                        fill: editor.colourForPort(modelData.type)
                                    }

                                    Text {
                                        text: t`In`
                                        color: Theme.textMuted
                                        font.family: Theme.mono
                                        font.size: 10
                                        width: 22
                                        Layout.alignment: Align.VCenter
                                    }

                                    Text {
                                        text: modelData.label
                                        color: Theme.text
                                        font.family: Theme.sans
                                        font.size: 12
                                        Layout.alignment: Align.VCenter
                                    }

                                    Text {
                                        text: modelData.optional ? (modelData.type + "?") : modelData.type
                                        color: Theme.textMuted
                                        font.family: Theme.mono
                                        font.size: 10
                                        Layout.alignment: Align.VCenter
                                    }
                                }
                            }

                            Repeater {
                                model: editor.selectedSpec ? editor.selectedSpec.outputs : []
                                delegate: Row {
                                    required property unknown modelData
                                    spacing: 6
                                    width: inspectorCol.width

                                    Rectangle {
                                        Layout.alignment: Align.VCenter
                                        width: 8
                                        height: 8
                                        radius: Theme.brackets ? 0 : 4
                                        fill: editor.colourForPort(modelData.type)
                                    }

                                    Text {
                                        text: t`Out`
                                        color: Theme.textMuted
                                        font.family: Theme.mono
                                        font.size: 10
                                        width: 22
                                        Layout.alignment: Align.VCenter
                                    }

                                    Text {
                                        text: modelData.label
                                        color: Theme.text
                                        font.family: Theme.sans
                                        font.size: 12
                                        Layout.alignment: Align.VCenter
                                    }

                                    Text {
                                        text: modelData.type
                                        color: Theme.textMuted
                                        font.family: Theme.mono
                                        font.size: 10
                                        Layout.alignment: Align.VCenter
                                    }
                                }
                            }
                        }

                        // Latest run record for selected node
                        Rectangle {
                            width: parent.width
                            height: runRecordText.implicitHeight + 12
                            radius: editor.chipRadius
                            fill: Theme.surfaceRaised
                            border.width: 1
                            border.color: editor.runVersion >= 0 && editor.selectedNode && editor.runResults[editor.selectedNode.id]
                                ? Theme.accent
                                : Theme.divider

                            Text {
                                id: runRecordText
                                objectName: "flowInspectorRun"
                                x: 8
                                y: 6
                                width: parent.width - 16
                                text: {
                                    if (editor.runVersion >= 0 && editor.selectedNode && editor.runResults[editor.selectedNode.id])
                                        return "✓ " + Graph.runLogLine(editor.selectedNode);
                                    return t`Press Run to record what each node does.`;
                                }
                                color: editor.runVersion >= 0 && editor.selectedNode && editor.runResults[editor.selectedNode.id]
                                    ? Theme.text
                                    : Theme.textMuted
                                font.family: editor.runVersion >= 0 && editor.selectedNode && editor.runResults[editor.selectedNode.id]
                                    ? Theme.mono
                                    : Theme.sans
                                font.size: 11
                                wrap: Text.WordWrap
                            }
                        }
                    }
                }
            }

            // --- Footer Run Log / Hints Strip ---
            Rectangle {
                id: statusBar
                width: parent.width
                height: statusText.implicitHeight + 16
                fill: Theme.surfaceRaised
                radius: Math.max(0, editor.frameRadius - 1)

                Rectangle {
                    x: 0
                    y: 0
                    width: parent.width
                    height: 1
                    fill: Theme.divider
                }

                Text {
                    id: statusText
                    objectName: "flowStatus"
                    Accessible.role: Accessible.StatusBar
                    x: 14
                    y: 8
                    width: parent.width - 28
                    color: editor.runLog.length > 0 ? Theme.text : Theme.textMuted
                    font.family: editor.runLog.length > 0 ? Theme.mono : Theme.sans
                    font.size: 11
                    wrap: Text.WordWrap
                    text: {
                        if (editor.running)
                            return t`Running flow… stepping node by node (${editor.runLog.length}/${editor.runOrder.length})`;
                        if (editor.runLog.length > 0) {
                            var last = editor.runLog[editor.runLog.length - 1];
                            return t`Recorded ${editor.runLog.length} nodes · latest: ${last.line}`;
                        }
                        if (Theme.calm)
                            return t`Drag nodes, wire matching sockets, or click a wire to remove it. Calm mode steps checkmarks without pulses.`;
                        return t`Drag nodes, wire matching sockets, click a wire to disconnect, or press Run.`;
                    }
                }
            }
        }
    }
}
