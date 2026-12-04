import Ljos.Ui
import Ljos.Core
import Ljos.Layout
import Ljos.Blocks
import "../site.ts" as S

// The HAL-C2 shell, and every page's as the build writes it: a header
// with the name, where to go and the reader's choices, the page under it
// as wide as a front page wants. A hairline in the mark's colours runs
// under the header, the one bright edge. Narrow, a phone's, the header
// is the name and one menu button, and the menu holds the rest.
//
// Nothing here is the site's: each part is a place (a Slot) the site
// puts its pieces in by name, `site.page` the page itself. That is how
// HAL-C2's own shell.qml works: the app contributes, the shell places.
// `site` is the site's state: its router, the reader's preferences and
// the look.
Rectangle {
    id: shell
    objectName: "halShell"

    property S.Site site
    readonly property S.MaybeRouter router: S.given(site) ? site.router : undefined
    readonly property bool wide: S.given(site) ? site.preferences.wide : width >= 1000
    readonly property bool calm: S.given(site) ? site.preferences.calm : false
    readonly property int gutter: wide ? 32 : 20
    readonly property bool menuOpen: S.given(site) ? site.menuOpen && !wide : false
    // A page is this wide at most here: a front page has the room.
    readonly property int pageWidest: 1200
    // Escape closes the phone menu: the shell takes focus when it opens.
    onMenuOpenChanged: {
        if (menuOpen)
            shell.forceActiveFocus();
    }
    Keys.onEscapePressed: {
        if (shell.menuOpen && S.given(shell.site))
            shell.site.closeMenu();
    }
    // The header's row stands over the page's column, so the name lines
    // up with the page's left edge and the choices with its right.
    readonly property int inset: !wide ? gutter : Math.max(gutter, Math.round((width - pageWidest) / 2))

    // The colours the site draws in, for this shell's own lines: none of
    // its own before it is given the site.
    Object {
        id: look
        readonly property color canvas: S.given(shell.site) ? shell.site.theme.canvas : "transparent"
        readonly property color divider: S.given(shell.site) ? shell.site.theme.divider : "transparent"
        readonly property color accent: S.given(shell.site) ? shell.site.theme.accent : "transparent"
        readonly property color accent2: S.given(shell.site) ? shell.site.theme.accent2 : "transparent"
        readonly property color accent3: S.given(shell.site) ? shell.site.theme.accent3 : "transparent"
    }

    width: parent !== null ? parent.width : 1440
    height: parent !== null ? parent.height : 900
    fill: look.canvas

    // The header. Each part of the shell is a landmark.
    Rectangle {
        id: header
        z: 3
        width: parent.width
        height: 64
        fill: look.canvas
        Accessible.role: Accessible.Section
        Accessible.name: "HAL-C2"

        Rectangle {
            y: parent.height - 1
            width: parent.width
            height: 1
            fill: look.divider
        }
        // The bright edge: the mark's blue, fading out either side.
        Rectangle {
            y: parent.height - 1
            x: shell.inset
            width: Math.min(360, parent.width - 2 * shell.inset)
            height: 1
            gradient: Gradient {
                orientation: Gradient.Horizontal
                GradientStop { position: 0.0; color: look.accent }
                GradientStop { position: 0.55; color: look.accent3 }
                GradientStop { position: 1.0; color: "transparent" }
            }
        }
        Row {
            x: shell.inset
            height: header.height
            spacing: 36

            Row {
                Layout.alignment: Align.VCenter
                Slot { name: "site.brand" }
            }
            Row {
                visible: shell.wide
                Layout.alignment: Align.VCenter
                Slot { name: "site.nav" }
            }
        }
        Row {
            x: parent.width - width - (shell.wide ? shell.inset : shell.gutter - 8)
            anchors.verticalCenter: parent.verticalCenter
            spacing: 8

            Row {
                visible: shell.wide
                Layout.alignment: Align.VCenter
                Slot { name: "site.switcher" }
            }
            Row {
                visible: shell.wide
                Layout.alignment: Align.VCenter
                Slot { name: "site.preferences" }
            }
            Row {
                visible: shell.wide
                Layout.alignment: Align.VCenter
                Slot { name: "site.github" }
            }
            Row {
                visible: shell.wide
                Layout.alignment: Align.VCenter
                Slot { name: "site.cta" }
            }
            // A phone's one control: the menu.
            Row {
                visible: !shell.wide
                Layout.alignment: Align.VCenter
                Slot { name: "site.menu" }
            }
        }
    }

    // The page itself, the footer under it.
    Item {
        id: page
        y: header.height
        width: parent.width
        height: parent.height - y
        Slot { name: "site.page" }
    }

    // A phone's menu: where to go and the reader's choices. It rises into
    // place, or with reduced motion only fades.
    Rectangle {
        id: menu
        z: 2
        Accessible.role: Accessible.Section
        Accessible.name: t`Menu`
        width: parent.width
        y: header.height + (shell.menuOpen || shell.calm ? 0 : -16)
        height: parent.height - header.height
        visible: !shell.wide && (shell.menuOpen || opacity > 0)
        opacity: shell.menuOpen ? 1 : 0
        fill: look.canvas
        Behavior on opacity {
            NumberAnimation {
                duration: shell.menuOpen ? 250 : 100
                easing.type: Easing.OutCubic
            }
        }
        Behavior on y {
            NumberAnimation {
                duration: shell.menuOpen ? 250 : 100
                easing.type: Easing.OutCubic
            }
        }

        // Made when it opens and let go once it has faded.
        Loader {
            anchors.fill: parent
            active: shell.menuOpen || menu.opacity > 0
            component: Component {
                Flickable {
                    anchors.fill: parent
                    contentWidth: width
                    contentHeight: menuColumn.implicitHeight + 48
                    clip: true

                    Column {
                        id: menuColumn
                        x: shell.gutter
                        y: 24
                        width: parent.width - 2 * shell.gutter
                        spacing: 24

                        Column {
                            width: parent.width
                            Slot { name: "site.nav.large" }
                        }
                        Rectangle {
                            width: parent.width
                            height: 1
                            fill: look.divider
                        }
                        Row {
                            spacing: 8
                            Slot { name: "site.github" }
                            Slot { name: "site.preferences" }
                        }
                        Row {
                            Slot { name: "site.switcher" }
                        }
                        Row {
                            Slot { name: "site.cta" }
                        }
                    }
                }
            }
        }
    }
}
