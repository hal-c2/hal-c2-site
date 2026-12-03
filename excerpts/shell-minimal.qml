import QtQuick
import QtQuick.Layouts
import HalC2.Shell
import HalC2.Bricks

ShellWindow {
    id: root
    readonly property bool pluginTab: (root.route?.tab ?? "threads") !== "threads" && !root.settingsActive

    ColumnLayout {
        anchors.fill: parent
        spacing: 0

        RowLayout {
            Layout.fillWidth: true
            Layout.fillHeight: true
            spacing: 0

            Sidebar {
                Layout.fillHeight: true
                Layout.preferredWidth: root.sidebarCollapsed ? 0 : 256
                visible: !root.settingsActive && (!root.sidebarCollapsed || width > 0)
                window: root
            }

            ColumnLayout {
                Layout.fillWidth: true
                Layout.fillHeight: true
                // … Workspace, SettingsHost, CentreHost, Composer, TerminalDrawer
            }
            // … PluginPages, RightPanel
        }

        // Title bar moved to the bottom instead of the top.
        TitleBar {
            Layout.fillWidth: true
            visible: Theme.frameless
            window: root
        }
    }
}
