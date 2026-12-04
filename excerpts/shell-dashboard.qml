import QtQuick
import QtQuick.Controls.Basic
import QtQuick.Layouts
import HalC2.Shell
import HalC2.Bricks

// Rosé dashboard: an icon rail owns project scope and settings, and its
// Dashboard button slides a widget drawer over the centre.
ShellWindow {
    id: root

    readonly property var sidebarState: Shell.state.sidebar ?? null
    readonly property var workspace: Shell.state.workspace ?? null
    readonly property var git: workspace ? workspace.git : null
    readonly property int threadCount: sidebarState
        ? sidebarState.active.length + sidebarState.pinned.length : 0

    property bool drawerOpen: false
    readonly property color canvas: Theme.palette.color("chrome", "#ecd6cc")
    readonly property color card: Theme.palette.color("surface", "#fbf1ed")
    readonly property color accent: Theme.palette.color("accent", "#9a3e33")
    // …

    component RailButton: AbstractButton {
        id: button
        property string kind
        property bool active: false
        implicitWidth: 36
        implicitHeight: 36
        background: Rectangle {
            radius: 12
            color: button.active ? root.accent : button.hovered ? root.accentSoft : "transparent"
        }
        contentItem: ShellIcon {
            anchors.centerIn: parent
            name: button.kind
            color: button.active ? root.accentInk : root.accentDeep
        }
    }
    // … icon rail, thread sidebar, widget drawer (today, month, meters, CatPlaying)
}
