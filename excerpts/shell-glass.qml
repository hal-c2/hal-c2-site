import QtQuick
import QtQuick.Layouts
import HalC2.Shell
import HalC2.Bricks

// Graphite glass: rounded window with a hairline edge, traffic lights,
// a translucent sidebar for the compositor to blur, and an opaque column.
ShellWindow {
    id: root

    readonly property color canvas: Theme.palette.color("canvas", "#1e1e1e")
    readonly property color line: Theme.palette.color("border", "#ffffff14")
    readonly property real corner: Theme.radius
    readonly property real lightsInset: root.sidebarCollapsed && !root.settingsActive ? 66 : 0

    Rectangle {
        anchors.fill: parent
        radius: root.corner
        color: "transparent"
        border.color: root.line
        border.width: 1

        RowLayout {
            anchors.fill: parent
            anchors.margins: 1
            spacing: 0

            // Translucent sidebar: alpha lets the compositor blur behind it.
            Rectangle {
                id: sidebarColumn
                Layout.fillHeight: true
                Layout.preferredWidth: root.sidebarCollapsed ? 0 : 248
                color: Theme.palette.color("sidebar", "#202020b8")
                topLeftRadius: root.corner - 1
                bottomLeftRadius: root.corner - 1
                // … lightsBand, Sidebar, SettingsNav
            }

            // Opaque content column so text stays crisp over the desktop.
            Rectangle {
                Layout.fillWidth: true
                Layout.fillHeight: true
                color: root.canvas
                // … ShellTabs, Workspace, CentreHost, Composer, RightPanel
            }
        }
    }
}
