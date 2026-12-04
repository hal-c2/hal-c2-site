import QtQuick
import QtQuick.Layouts
import HalC2.Shell
import HalC2.Bricks

// Native macOS: Liquid Glass sidebar under a transparent title bar with
// real AppKit traffic lights and Qt Quick macOS controls.
ShellWindow {
    id: root

    readonly property color canvas: Theme.palette.color("canvas", "#fafafa")
    readonly property real chromeHeight: Math.max(40, body.SafeArea.margins.top)
    readonly property real lightsInset: 80

    color: Theme.windowTransparent ? "transparent" : root.canvas
    flags: Qt.Window | Qt.ExpandedClientAreaHint | Qt.NoTitleBarBackgroundHint

    FocusScope {
        id: body
        anchors.fill: parent

        Rectangle {
            id: content
            anchors.fill: parent
            anchors.leftMargin: root.sidebarOverlay ? 0 : navigation.width
            color: root.canvas

            ColumnLayout {
                anchors.fill: parent
                TitleBand {
                    Layout.fillWidth: true
                    MacToolbarButton {
                        icon.name: "sidebar.left"
                        visible: !navigation.visible
                        x: root.lightsInset
                        onClicked: Shell.dispatch("sidebar.toggle")
                    }
                    Workspace { anchors.fill: parent; color: "transparent" }
                    // … inspector & settings MacToolbarButtons
                }
                // … CentreHost, Composer, TerminalDrawer
            }
        }
    }
}
