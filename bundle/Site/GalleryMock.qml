import QtQuick

// QML-drawn wireframe mini-mock of a HAL-C2 shell layout in its own palette.
// Supports: "hal", "minimal", "terminal", "glass", "glass-macos",
// "dashboard", "folders".
Rectangle {
    id: mock

    property string kind: "hal"
    property color bgCanvas: "#0a0a0a"
    property color bgChrome: "#111111"
    property color bgSurface: "#191919"
    property color bgSidebar: "#111111"
    property color lineColor: "#26282e"
    property color inkColor: "#f2f3f5"
    property color mutedColor: "#8a8f99"
    property color accentColor: "#768efb"
    property color accent2Color: "#fba919"
    property color accent3Color: "#9ece6a"
    property int cornerRadius: 8
    property bool compact: false

    readonly property int r: kind === "terminal" ? 0 : cornerRadius
    readonly property bool isTerminal: kind === "terminal"
    readonly property bool isMinimal: kind === "minimal"
    readonly property bool isGlass: kind === "glass" || kind === "glass-macos"
    readonly property bool isDashboard: kind === "dashboard"
    readonly property bool isFolders: kind === "folders"
    readonly property int topH: isMinimal ? 0 : isTerminal ? 20 : isGlass ? 22 : isDashboard ? 0 : 20
    readonly property int bottomH: isMinimal ? 18 : 0
    readonly property int railW: isDashboard ? Math.round(width * 0.11) : 0
    readonly property int sideW: isDashboard ? Math.round(width * 0.25) : Math.round(width * 0.28)

    width: parent ? parent.width : 240
    height: compact ? 104 : 148
    radius: r
    color: isDashboard ? bgChrome : bgCanvas
    border.color: lineColor
    border.width: 1
    clip: true

    // --- TOP BAR (hal, terminal, glass, glass-macos, folders) ---
    Rectangle {
        id: topBar
        visible: mock.topH > 0
        x: 1
        y: 1
        width: Math.max(0, mock.width - 2)
        height: mock.topH
        color: mock.isGlass ? "transparent" : mock.bgChrome

        // Bottom hairline (accent gradient on HAL).
        Rectangle {
            y: parent.height - 1
            width: parent.width
            height: 1
            color: mock.lineColor
        }
        Rectangle {
            visible: mock.kind === "hal"
            x: 8
            y: parent.height - 1
            width: Math.round(parent.width * 0.45)
            height: 1
            color: mock.accentColor
        }

        // Terminal status line: wordmark, prompt ❯, counts, model pill.
        Row {
            visible: mock.isTerminal
            x: 8
            anchors.verticalCenter: parent.verticalCenter
            spacing: 6

            Rectangle {
                width: 24
                height: 6
                anchors.verticalCenter: parent.verticalCenter
                color: mock.inkColor
                opacity: 0.85
            }
            Text {
                text: "❯"
                color: mock.accent3Color
                font.pixelSize: 10
                font.bold: true
                anchors.verticalCenter: parent.verticalCenter
            }
            Rectangle {
                width: 22
                height: 5
                anchors.verticalCenter: parent.verticalCenter
                color: mock.accentColor
            }
            Rectangle {
                visible: !mock.compact
                width: 28
                height: 5
                anchors.verticalCenter: parent.verticalCenter
                color: mock.accent2Color
            }
        }
        // Terminal swatch chip on right.
        Row {
            visible: mock.isTerminal
            x: parent.width - width - 8
            anchors.verticalCenter: parent.verticalCenter
            spacing: 2
            Repeater {
                model: [mock.accentColor, mock.accent2Color, mock.accent3Color, mock.mutedColor]
                Rectangle {
                    required property color modelData
                    width: 6
                    height: 6
                    color: modelData
                }
            }
        }

        // Glass / Glass-macOS traffic lights + unified toolbar.
        Row {
            visible: mock.isGlass
            x: 8
            anchors.verticalCenter: parent.verticalCenter
            spacing: 4
            Repeater {
                model: ["#ff5f57", "#febc2e", "#28c840"]
                Rectangle {
                    required property color modelData
                    width: 6
                    height: 6
                    radius: 3
                    color: modelData
                    opacity: 0.9
                }
            }
        }
        Rectangle {
            visible: mock.isGlass
            x: mock.sideW + 10
            anchors.verticalCenter: parent.verticalCenter
            width: Math.round(mock.width * 0.28)
            height: 6
            radius: 3
            color: mock.mutedColor
            opacity: 0.55
        }
        Rectangle {
            visible: mock.kind === "glass-macos"
            x: parent.width - width - 8
            anchors.verticalCenter: parent.verticalCenter
            width: 14
            height: 10
            radius: 3
            color: mock.bgSurface
            border.color: mock.lineColor
            border.width: 1
        }

        // HAL & Folders header bars.
        Row {
            visible: mock.kind === "hal" || mock.isFolders
            x: 8
            anchors.verticalCenter: parent.verticalCenter
            spacing: 6
            Rectangle {
                width: 8
                height: 8
                radius: 2
                color: mock.accentColor
            }
            Rectangle {
                width: mock.isFolders ? 52 : 34
                height: 5
                radius: 2
                anchors.verticalCenter: parent.verticalCenter
                color: mock.inkColor
                opacity: 0.8
            }
        }
        Rectangle {
            visible: mock.isFolders
            x: parent.width - width - 8
            anchors.verticalCenter: parent.verticalCenter
            width: 34
            height: 8
            radius: 3
            color: mock.bgSurface
            border.color: mock.lineColor
            border.width: 1
        }
    }

    // --- BODY AREA ---
    Item {
        id: body
        x: 1
        y: mock.topH + 1
        width: Math.max(0, mock.width - 2)
        height: Math.max(0, mock.height - mock.topH - mock.bottomH - 2)

        // Dashboard left icon rail.
        Rectangle {
            id: rail
            visible: mock.isDashboard
            x: 4
            y: 4
            width: Math.max(16, mock.railW)
            height: Math.max(0, parent.height - 8)
            radius: Math.min(8, mock.r)
            color: mock.bgSurface
            border.color: mock.lineColor
            border.width: 1

            Column {
                anchors.horizontalCenter: parent.horizontalCenter
                y: 8
                spacing: 6
                Rectangle {
                    width: 10
                    height: 10
                    radius: 5
                    color: mock.accentColor
                }
                Rectangle {
                    width: 10
                    height: 10
                    radius: 3
                    color: mock.accent2Color
                    opacity: 0.75
                }
                Rectangle {
                    width: 10
                    height: 10
                    radius: 3
                    color: mock.mutedColor
                    opacity: 0.45
                }
            }
        }

        // Sidebar (translucent tint for glass, rounded card for dashboard, tree for folders).
        Rectangle {
            id: sidebar
            x: mock.isDashboard ? rail.x + rail.width + 4 : 0
            y: mock.isDashboard ? 4 : 0
            width: mock.sideW
            height: mock.isDashboard ? Math.max(0, parent.height - 8) : parent.height
            radius: mock.isDashboard ? Math.min(8, mock.r) : 0
            color: mock.bgSidebar
            border.color: mock.isDashboard ? mock.lineColor : "transparent"
            border.width: mock.isDashboard ? 1 : 0

            // Translucent frosted sheen on glass / glass-macos.
            Rectangle {
                visible: mock.isGlass
                anchors.fill: parent
                color: mock.accentColor
                opacity: mock.kind === "glass-macos" ? 0.1 : 0.06
            }

            // Right divider for non-card sidebars.
            Rectangle {
                visible: !mock.isDashboard
                x: parent.width - 1
                width: 1
                height: parent.height
                color: mock.lineColor
            }

            // Sidebar rows (threads or folder tree).
            Column {
                x: 7
                y: 8
                width: Math.max(0, parent.width - 14)
                spacing: mock.compact ? 5 : 6

                Rectangle {
                    width: parent.width
                    height: mock.compact ? 9 : 11
                    radius: mock.isTerminal ? 0 : 3
                    color: mock.accentColor
                    opacity: 0.24
                    Rectangle {
                        x: 4
                        anchors.verticalCenter: parent.verticalCenter
                        width: Math.round(parent.width * 0.62)
                        height: 4
                        radius: mock.isTerminal ? 0 : 2
                        color: mock.accentColor
                    }
                }
                Repeater {
                    model: mock.compact ? 3 : 4
                    Row {
                        required property int index
                        width: parent.width
                        spacing: 4
                        Rectangle {
                            visible: mock.isFolders
                            x: 0
                            width: 5
                            height: 5
                            radius: 1
                            anchors.verticalCenter: parent.verticalCenter
                            color: index % 2 === 0 ? mock.accent2Color : mock.mutedColor
                        }
                        Rectangle {
                            width: Math.round((parent.width - (mock.isFolders ? 10 : 0)) * (index % 2 === 0 ? 0.8 : 0.6))
                            height: 4
                            radius: mock.isTerminal ? 0 : 2
                            anchors.verticalCenter: parent.verticalCenter
                            color: mock.mutedColor
                            opacity: 0.55
                        }
                    }
                }
            }
        }

        // Main content column (thread + composer, or dashboard card + drawer widget).
        Rectangle {
            id: contentCol
            x: sidebar.x + sidebar.width + (mock.isDashboard ? 4 : 0)
            y: mock.isDashboard ? 4 : 0
            width: Math.max(0, parent.width - x - (mock.isDashboard ? 4 : 0))
            height: mock.isDashboard ? Math.max(0, parent.height - 8) : parent.height
            radius: mock.isDashboard ? Math.min(8, mock.r) : 0
            color: mock.isDashboard ? mock.bgSurface : mock.bgCanvas
            border.color: mock.isDashboard ? mock.lineColor : "transparent"
            border.width: mock.isDashboard ? 1 : 0

            // Dashboard widget drawer cards at top of centre.
            Row {
                visible: mock.isDashboard
                x: 8
                y: 8
                width: Math.max(0, parent.width - 16)
                spacing: 5
                Rectangle {
                    width: Math.round((parent.width - 5) * 0.52)
                    height: mock.compact ? 30 : 42
                    radius: Math.min(6, mock.r)
                    color: mock.bgChrome
                    opacity: 0.75
                    Rectangle {
                        x: 6
                        y: 7
                        width: Math.round(parent.width * 0.5)
                        height: 4
                        radius: 2
                        color: mock.accentColor
                    }
                    Rectangle {
                        x: 6
                        y: 16
                        width: Math.round(parent.width * 0.7)
                        height: 4
                        radius: 2
                        color: mock.inkColor
                        opacity: 0.65
                    }
                }
                Rectangle {
                    width: Math.round((parent.width - 5) * 0.48)
                    height: mock.compact ? 30 : 42
                    radius: Math.min(6, mock.r)
                    color: mock.bgChrome
                    opacity: 0.75
                    Row {
                        x: 6
                        y: parent.height - 14
                        spacing: 3
                        Rectangle { width: 8; height: 8; radius: 2; color: mock.accentColor }
                        Rectangle { width: 8; height: 6; radius: 2; y: 2; color: mock.accent2Color }
                        Rectangle { width: 8; height: 10; radius: 2; y: -2; color: mock.accent3Color }
                    }
                }
            }

            // Thread messages.
            Column {
                x: 10
                y: mock.isDashboard ? (mock.compact ? 45 : 58) : 10
                width: Math.max(0, parent.width - 20)
                spacing: mock.compact ? 5 : 7

                Rectangle {
                    width: Math.round(parent.width * 0.72)
                    height: mock.compact ? 10 : 14
                    radius: mock.isTerminal ? 0 : 4
                    color: mock.bgSurface
                    border.color: mock.lineColor
                    border.width: 1
                    Rectangle {
                        x: 6
                        anchors.verticalCenter: parent.verticalCenter
                        width: Math.round(parent.width * 0.65)
                        height: 4
                        radius: mock.isTerminal ? 0 : 2
                        color: mock.inkColor
                        opacity: 0.75
                    }
                }
                Rectangle {
                    visible: !mock.isDashboard || !mock.compact
                    width: Math.round(parent.width * 0.88)
                    height: 4
                    radius: mock.isTerminal ? 0 : 2
                    color: mock.mutedColor
                    opacity: 0.5
                }
                Rectangle {
                    visible: !mock.compact && !mock.isDashboard
                    width: Math.round(parent.width * 0.64)
                    height: 4
                    radius: mock.isTerminal ? 0 : 2
                    color: mock.mutedColor
                    opacity: 0.4
                }
            }

            // Composer bar at bottom of content column.
            Rectangle {
                x: 8
                y: Math.max(8, parent.height - height - 8)
                width: Math.max(0, parent.width - 16)
                height: mock.compact ? 16 : 20
                radius: mock.isTerminal ? 0 : Math.min(6, mock.r)
                color: mock.bgSurface
                border.color: mock.lineColor
                border.width: 1

                Rectangle {
                    x: 6
                    anchors.verticalCenter: parent.verticalCenter
                    width: Math.round(parent.width * 0.42)
                    height: 4
                    radius: mock.isTerminal ? 0 : 2
                    color: mock.mutedColor
                    opacity: 0.45
                }
                Rectangle {
                    x: parent.width - width - 4
                    anchors.verticalCenter: parent.verticalCenter
                    width: 12
                    height: 10
                    radius: mock.isTerminal ? 0 : 3
                    color: mock.accentColor
                }
            }
        }
    }

    // --- BOTTOM TITLE BAR (minimal example) ---
    Rectangle {
        visible: mock.bottomH > 0
        x: 1
        y: mock.height - mock.bottomH - 1
        width: Math.max(0, mock.width - 2)
        height: mock.bottomH
        color: mock.bgChrome

        Rectangle {
            width: parent.width
            height: 1
            color: mock.lineColor
        }
        Row {
            x: 8
            anchors.verticalCenter: parent.verticalCenter
            spacing: 5
            Rectangle { width: 22; height: 4; radius: 2; color: mock.inkColor; opacity: 0.75 }
            Rectangle { width: 14; height: 4; radius: 2; color: mock.accentColor }
        }
        Row {
            x: parent.width - width - 8
            anchors.verticalCenter: parent.verticalCenter
            spacing: 4
            Repeater {
                model: 3
                Rectangle {
                    width: 5
                    height: 5
                    radius: 2.5
                    color: mock.mutedColor
                    opacity: 0.6
                }
            }
        }
    }
}
