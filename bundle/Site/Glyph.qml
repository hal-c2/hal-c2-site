pragma Scripts: JavaScript
import Ljos.Ui
import Site

// Crisp line icons drawn in pure rectangles so they prerender cleanly,
// react to theme colours without repainting a canvas, and keep the
// bundle free of extra vector engines. Used by shells for navigation
// rails, toolbars and drawers.
Item {
    id: glyph

    property string name: ""
    property color color: Theme.text
    property real size: 18

    readonly property real s: size / 18
    readonly property real stroke: Math.max(1.5, Math.round(1.6 * s * 2) / 2)

    implicitWidth: size
    implicitHeight: size
    width: size
    height: size
    Accessible.ignored: true

    // Home: pitched roof, walls and doorway.
    Item {
        anchors.fill: parent
        visible: glyph.name === "home"

        Item {
            x: 1 * glyph.s
            y: 1 * glyph.s
            width: 16 * glyph.s
            height: 8.5 * glyph.s
            clip: true

            Rectangle {
                x: 3 * glyph.s
                y: 3.5 * glyph.s
                width: 10 * glyph.s
                height: 10 * glyph.s
                radius: 1.5 * glyph.s
                rotation: 45
                fill: "transparent"
                border.color: glyph.color
                border.width: glyph.stroke
            }
        }
        Rectangle {
            x: 3.5 * glyph.s
            y: 7.8 * glyph.s
            width: glyph.stroke
            height: 8.2 * glyph.s
            radius: glyph.stroke / 2
            fill: glyph.color
        }
        Rectangle {
            x: 14.5 * glyph.s - glyph.stroke
            y: 7.8 * glyph.s
            width: glyph.stroke
            height: 8.2 * glyph.s
            radius: glyph.stroke / 2
            fill: glyph.color
        }
        Rectangle {
            x: 3.5 * glyph.s
            y: 16 * glyph.s - glyph.stroke
            width: 11 * glyph.s
            height: glyph.stroke
            radius: glyph.stroke / 2
            fill: glyph.color
        }
        Rectangle {
            x: 7.2 * glyph.s
            y: 11.2 * glyph.s
            width: 3.6 * glyph.s
            height: 4.8 * glyph.s
            topLeftRadius: 1.2 * glyph.s
            topRightRadius: 1.2 * glyph.s
            fill: "transparent"
            border.color: glyph.color
            border.width: glyph.stroke
        }
    }

    // Providers: processor chip with pins for multi-agent routing.
    Item {
        anchors.fill: parent
        visible: glyph.name === "providers"

        Rectangle {
            x: 4.5 * glyph.s
            y: 4.5 * glyph.s
            width: 9 * glyph.s
            height: 9 * glyph.s
            radius: 2 * glyph.s
            fill: "transparent"
            border.color: glyph.color
            border.width: glyph.stroke
        }
        Rectangle {
            x: 7.25 * glyph.s
            y: 7.25 * glyph.s
            width: 3.5 * glyph.s
            height: 3.5 * glyph.s
            radius: 0.75 * glyph.s
            fill: glyph.color
        }
        Repeater {
            model: [
                { x: 6.5, y: 1.5, w: 0, h: 3.2 },
                { x: 10.7, y: 1.5, w: 0, h: 3.2 },
                { x: 6.5, y: 13.3, w: 0, h: 3.2 },
                { x: 10.7, y: 13.3, w: 0, h: 3.2 },
                { x: 1.5, y: 6.5, w: 3.2, h: 0 },
                { x: 1.5, y: 10.7, w: 3.2, h: 0 },
                { x: 13.3, y: 6.5, w: 3.2, h: 0 },
                { x: 13.3, y: 10.7, w: 3.2, h: 0 }
            ]
            Rectangle {
                required property unknown modelData
                x: modelData.x * glyph.s
                y: modelData.y * glyph.s
                width: modelData.w > 0 ? modelData.w * glyph.s : glyph.stroke
                height: modelData.h > 0 ? modelData.h * glyph.s : glyph.stroke
                radius: glyph.stroke / 2
                fill: glyph.color
            }
        }
    }

    // Shells: swappable window layout panes.
    Item {
        anchors.fill: parent
        visible: glyph.name === "shells"

        Rectangle {
            x: 1.5 * glyph.s
            y: 2.5 * glyph.s
            width: 15 * glyph.s
            height: 13 * glyph.s
            radius: 2.5 * glyph.s
            fill: "transparent"
            border.color: glyph.color
            border.width: glyph.stroke
        }
        Rectangle {
            x: 6 * glyph.s
            y: 2.5 * glyph.s
            width: glyph.stroke
            height: 13 * glyph.s
            fill: glyph.color
        }
        Rectangle {
            x: 6 * glyph.s
            y: 6.5 * glyph.s
            width: 10.5 * glyph.s
            height: glyph.stroke
            fill: glyph.color
        }
    }

    // Plugins: three docked blocks with a fourth plugging in.
    Item {
        anchors.fill: parent
        visible: glyph.name === "plugins"

        Repeater {
            model: [
                { x: 2, y: 3, w: 6, h: 6 },
                { x: 2, y: 10, w: 6, h: 6 },
                { x: 9, y: 10, w: 6, h: 6 },
                { x: 10.4, y: 1.6, w: 5.6, h: 5.6 }
            ]
            Rectangle {
                required property unknown modelData
                x: modelData.x * glyph.s
                y: modelData.y * glyph.s
                width: modelData.w * glyph.s
                height: modelData.h * glyph.s
                radius: 1.6 * glyph.s
                fill: "transparent"
                border.color: glyph.color
                border.width: glyph.stroke
            }
        }
    }

    // Flows: node editor graph with orthogonal edges.
    Item {
        anchors.fill: parent
        visible: glyph.name === "flows"

        Rectangle {
            x: 1.5 * glyph.s
            y: 6.5 * glyph.s
            width: 5 * glyph.s
            height: 5 * glyph.s
            radius: 2.5 * glyph.s
            fill: "transparent"
            border.color: glyph.color
            border.width: glyph.stroke
        }
        Rectangle {
            x: 11.5 * glyph.s
            y: 2.5 * glyph.s
            width: 5 * glyph.s
            height: 5 * glyph.s
            radius: 2.5 * glyph.s
            fill: "transparent"
            border.color: glyph.color
            border.width: glyph.stroke
        }
        Rectangle {
            x: 11.5 * glyph.s
            y: 10.5 * glyph.s
            width: 5 * glyph.s
            height: 5 * glyph.s
            radius: 2.5 * glyph.s
            fill: "transparent"
            border.color: glyph.color
            border.width: glyph.stroke
        }
        Rectangle {
            x: 6 * glyph.s
            y: 9 * glyph.s - glyph.stroke / 2
            width: 3 * glyph.s
            height: glyph.stroke
            fill: glyph.color
        }
        Rectangle {
            x: 8.5 * glyph.s - glyph.stroke / 2
            y: 5 * glyph.s - glyph.stroke / 2
            width: glyph.stroke
            height: 8 * glyph.s + glyph.stroke
            radius: glyph.stroke / 2
            fill: glyph.color
        }
        Rectangle {
            x: 8.5 * glyph.s
            y: 5 * glyph.s - glyph.stroke / 2
            width: 3.5 * glyph.s
            height: glyph.stroke
            fill: glyph.color
        }
        Rectangle {
            x: 8.5 * glyph.s
            y: 13 * glyph.s - glyph.stroke / 2
            width: 3.5 * glyph.s
            height: glyph.stroke
            fill: glyph.color
        }
    }

    // Download: downward arrow into a tray.
    Item {
        anchors.fill: parent
        visible: glyph.name === "download"

        Rectangle {
            x: 9 * glyph.s - glyph.stroke / 2
            y: 2 * glyph.s
            width: glyph.stroke
            height: 9.2 * glyph.s
            radius: glyph.stroke / 2
            fill: glyph.color
        }
        Item {
            x: 3.5 * glyph.s
            y: 7.4 * glyph.s
            width: 11 * glyph.s
            height: 5.6 * glyph.s
            clip: true

            Rectangle {
                x: 2.5 * glyph.s
                y: -2.4 * glyph.s
                width: 6 * glyph.s
                height: 6 * glyph.s
                radius: 0.8 * glyph.s
                rotation: 45
                fill: "transparent"
                border.color: glyph.color
                border.width: glyph.stroke
            }
        }
        Rectangle {
            x: 2.5 * glyph.s
            y: 11.5 * glyph.s
            width: glyph.stroke
            height: 4.5 * glyph.s
            radius: glyph.stroke / 2
            fill: glyph.color
        }
        Rectangle {
            x: 15.5 * glyph.s - glyph.stroke
            y: 11.5 * glyph.s
            width: glyph.stroke
            height: 4.5 * glyph.s
            radius: glyph.stroke / 2
            fill: glyph.color
        }
        Rectangle {
            x: 2.5 * glyph.s
            y: 16 * glyph.s - glyph.stroke
            width: 13 * glyph.s
            height: glyph.stroke
            radius: glyph.stroke / 2
            fill: glyph.color
        }
    }

    // Dashboard: 2x2 rounded grid.
    Item {
        anchors.fill: parent
        visible: glyph.name === "dashboard"

        Repeater {
            model: [
                { x: 2, y: 2 },
                { x: 10, y: 2 },
                { x: 2, y: 10 },
                { x: 10, y: 10 }
            ]
            Rectangle {
                required property unknown modelData
                x: modelData.x * glyph.s
                y: modelData.y * glyph.s
                width: 6 * glyph.s
                height: 6 * glyph.s
                radius: 1.8 * glyph.s
                fill: "transparent"
                border.color: glyph.color
                border.width: glyph.stroke
            }
        }
    }

    // Settings: three staggered sliders.
    Item {
        anchors.fill: parent
        visible: glyph.name === "settings"

        Repeater {
            model: [
                { y: 4, knob: 6 },
                { y: 9, knob: 12 },
                { y: 14, knob: 7.5 }
            ]
            Item {
                required property unknown modelData
                anchors.fill: parent

                Rectangle {
                    x: 2 * glyph.s
                    y: modelData.y * glyph.s - glyph.stroke / 2
                    width: 14 * glyph.s
                    height: glyph.stroke
                    radius: glyph.stroke / 2
                    fill: glyph.color
                }
                Rectangle {
                    x: (modelData.knob - 2) * glyph.s
                    y: (modelData.y - 2) * glyph.s
                    width: 4 * glyph.s
                    height: 4 * glyph.s
                    radius: 2 * glyph.s
                    fill: glyph.color
                }
            }
        }
    }

    // Sidebar: window frame with left source-list column.
    Item {
        anchors.fill: parent
        visible: glyph.name === "sidebar"

        Rectangle {
            x: 1.5 * glyph.s
            y: 2.5 * glyph.s
            width: 15 * glyph.s
            height: 13 * glyph.s
            radius: 2.5 * glyph.s
            fill: "transparent"
            border.color: glyph.color
            border.width: glyph.stroke
        }
        Rectangle {
            x: 6.5 * glyph.s
            y: 2.5 * glyph.s
            width: glyph.stroke
            height: 13 * glyph.s
            fill: glyph.color
        }
        Rectangle {
            x: 3.3 * glyph.s
            y: 6 * glyph.s
            width: 1.9 * glyph.s
            height: glyph.stroke
            radius: glyph.stroke / 2
            fill: glyph.color
        }
        Rectangle {
            x: 3.3 * glyph.s
            y: 9.2 * glyph.s
            width: 1.9 * glyph.s
            height: glyph.stroke
            radius: glyph.stroke / 2
            fill: glyph.color
        }
    }

    // Close: crisp X cross.
    Item {
        anchors.fill: parent
        visible: glyph.name === "close"

        Rectangle {
            anchors.centerIn: parent
            width: 12 * glyph.s
            height: glyph.stroke
            radius: glyph.stroke / 2
            rotation: 45
            fill: glyph.color
        }
        Rectangle {
            anchors.centerIn: parent
            width: 12 * glyph.s
            height: glyph.stroke
            radius: glyph.stroke / 2
            rotation: -45
            fill: glyph.color
        }
    }
}
