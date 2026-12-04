import QtQuick
import QtQuick.Layouts
import HalC2.Shell
import HalC2.Bricks

ShellWindow {
    id: root

    property bool showClock: false
    property bool showWindowControls: false
    property bool showSwatches: false

    readonly property var sidebarState: Shell.state.sidebar ?? null
    readonly property var composerState: Shell.state.composer ?? null
    readonly property color chrome: Theme.palette.color("chrome", "#14151e")
    readonly property color green: Theme.palette.color("ansiGreen", "#9ece6a")
    readonly property color cyan: Theme.palette.color("ansiCyan", "#7dcfff")
    readonly property color magenta: Theme.palette.color("ansiMagenta", "#bb9af7")
    // …

    Rectangle {
        Layout.fillWidth: true
        Layout.preferredHeight: 34
        color: root.chrome

        RowLayout {
            anchors.fill: parent
            HalC2Wordmark { Layout.leftMargin: 14; size: 10 }
            Segment { Layout.leftMargin: 12; text: "❯"; color: root.green; font.bold: true }
            Segment {
                Layout.leftMargin: 10
                color: root.cyan
                text: root.sidebarState
                    ? qsTr("%1 active").arg(root.sidebarState.active.length + root.sidebarState.pinned.length)
                    : qsTr("connecting")
            }
            Segment {
                Layout.leftMargin: 14
                color: root.magenta
                font.bold: true
                text: root.composerState?.selectedModel ?? ""
            }
            // … swatches chip, clock, window controls, Sidebar & thread columns
        }
    }
}
