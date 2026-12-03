import Ljos.Ui
import Ljos.Core
import Ljos.Layout
import Ljos.Blocks
import "../site.ts" as S

// Terminal shell: Tokyo Night on a tiling desktop. Sharp corners, a
// hairline 1 px frame around the viewport, a prompt-like top bar with
// tab-framed navigation, and a status line along the bottom reporting
// mode, route, scroll percentage, hydration time and the 16-colour
// palette chip. Narrow, a phone's, the top bar trims to prompt and
// menu while the status line keeps only the essentials.
Rectangle {
    id: shell
    objectName: "terminalShell"

    property S.Site site
    readonly property S.MaybeRouter router: S.given(site) ? site.router : undefined
    readonly property bool wide: S.given(site) ? site.preferences.wide : width >= 1000
    readonly property bool calm: S.given(site) ? site.preferences.calm : false
    readonly property bool menuOpen: S.given(site) ? site.menuOpen && !wide : false
    readonly property string route: router !== undefined && S.given(router) ? router.route : "/"
    readonly property string routeTitle: router !== undefined && S.given(router) ? router.nameOf(route) : ""
    readonly property string promptPath: route === "/" ? "~" : "~/" + route.replace(/^\/+|\/+$/g, "")
    readonly property int hydratedMs: S.given(site) ? site.hydratedIn : -1
    readonly property int scrollPct: {
        if (!S.given(site))
            return 0;
        const len = Math.max(1, site.pageLength);
        return Math.max(0, Math.min(100, Math.round((site.pageOffset / len) * 100)));
    }
    readonly property int pageWidest: 1120
    readonly property int topHeight: wide ? 50 : 48
    readonly property int statusHeight: wide ? 30 : 28

    onMenuOpenChanged: {
        if (menuOpen)
            shell.forceActiveFocus();
    }
    Keys.onEscapePressed: {
        if (shell.menuOpen && S.given(shell.site))
            shell.site.closeMenu();
    }

    // Colours and type drawn solely from site.theme.
    Object {
        id: look
        readonly property bool dark: S.given(shell.site) ? shell.site.theme.dark : true
        readonly property color canvas: S.given(shell.site) ? shell.site.theme.canvas : "transparent"
        readonly property color surface: S.given(shell.site) ? shell.site.theme.surface : "transparent"
        readonly property color surfaceRaised: S.given(shell.site) ? shell.site.theme.surfaceRaised : "transparent"
        readonly property color surfaceHover: S.given(shell.site) ? shell.site.theme.surfaceHover : "transparent"
        readonly property color border: S.given(shell.site) ? shell.site.theme.border : "transparent"
        readonly property color divider: S.given(shell.site) ? shell.site.theme.divider : "transparent"
        readonly property color accent: S.given(shell.site) ? shell.site.theme.accent : "transparent"
        readonly property color accentHover: S.given(shell.site) ? shell.site.theme.accentHover : "transparent"
        readonly property color textOnAccent: S.given(shell.site) ? shell.site.theme.textOnAccent : "transparent"
        readonly property color text: S.given(shell.site) ? shell.site.theme.text : "transparent"
        readonly property color textMuted: S.given(shell.site) ? shell.site.theme.textMuted : "transparent"
        readonly property color link: S.given(shell.site) ? shell.site.theme.link : "transparent"
        readonly property color danger: S.given(shell.site) ? shell.site.theme.danger : "transparent"
        readonly property color accent2: S.given(shell.site) ? shell.site.theme.accent2 : "transparent"
        readonly property color accent2Text: S.given(shell.site) ? shell.site.theme.accent2Text : "transparent"
        readonly property color accent3: S.given(shell.site) ? shell.site.theme.accent3 : "transparent"
        readonly property color stage: S.given(shell.site) ? shell.site.theme.stage : "transparent"
        readonly property color stageEdge: S.given(shell.site) ? shell.site.theme.stageEdge : "transparent"
        readonly property color onCanvasStrong: S.given(shell.site) ? shell.site.theme.onCanvasStrong : "transparent"
        readonly property string mono: S.given(shell.site) ? shell.site.theme.mono : "monospace"
    }

    // 16-colour swatch strip derived exclusively from site.theme roles.
    readonly property list<color> swatches: {
        const shift = (c: color): color => look.dark ? Color.of(c).lighter(1.18) : Color.of(c).darker(1.14);
        return [
            look.stage, look.danger, look.accent2, look.accent3,
            look.accent, look.link, look.border, look.textMuted,
            look.surfaceRaised, shift(look.danger), shift(look.accent2), shift(look.accent3),
            look.accentHover, shift(look.link), look.text, look.onCanvasStrong
        ];
    }

    width: parent !== null ? parent.width : 1440
    height: parent !== null ? parent.height : 900
    fill: look.canvas
    border.width: 1
    border.color: look.stageEdge

    // Top bar: prompt-like wordmark, tab-framed nav, switcher and choices.
    Rectangle {
        id: topBar
        z: 3
        x: 1
        y: 1
        width: Math.max(0, parent.width - 2)
        height: shell.topHeight
        fill: look.canvas
        Accessible.role: Accessible.Section
        Accessible.name: "HAL-C2"

        // Bottom hairline under the bar.
        Rectangle {
            y: parent.height - 1
            width: parent.width
            height: 1
            fill: look.stageEdge
        }

        // Left: brand mark, prompt path, and desktop tab strip.
        Row {
            id: leftBar
            x: shell.wide ? 12 : 10
            height: parent.height - 1
            spacing: shell.wide ? 14 : 8

            Row {
                Layout.alignment: Align.VCenter
                Slot { name: "site.mark" }
            }

            // Prompt-like wordmark: `hal-c2 ❯ ~/shells`
            Row {
                id: promptRow
                Layout.alignment: Align.VCenter
                spacing: 6

                Text {
                    id: promptHost
                    Layout.alignment: Align.VCenter
                    text: "hal-c2"
                    color: look.accent
                    font.family: look.mono
                    font.size: 13
                    font.weight: Font.Bold
                    Accessible.ignored: true
                }
                Text {
                    Layout.alignment: Align.VCenter
                    text: "❯"
                    color: look.accent3
                    font.family: look.mono
                    font.size: 13
                    font.weight: Font.Bold
                    Accessible.ignored: true
                }
                Text {
                    id: promptDir
                    Layout.alignment: Align.VCenter
                    readonly property real room: shell.wide
                        ? Math.max(48, topBar.width - rightBar.width - navFrame.width - 170)
                        : Math.max(48, topBar.width - 170)
                    width: Math.min(implicitWidth, room)
                    elide: Text.ElideRight
                    text: shell.promptPath
                    color: look.link
                    font.family: look.mono
                    font.size: 13
                    font.weight: Font.DemiBold
                }
                Rectangle {
                    Layout.alignment: Align.VCenter
                    width: 7
                    height: 14
                    fill: look.accent
                    opacity: 0.85
                    visible: shell.wide
                }
            }

            // Tab-like navigation container on desktop.
            Rectangle {
                id: navFrame
                visible: shell.wide
                Layout.alignment: Align.VCenter
                width: navSlotWrap.implicitWidth + 28
                height: 32
                fill: look.surface
                border.width: 1
                border.color: look.divider

                Rectangle {
                    width: 2
                    height: parent.height
                    fill: look.accent
                }

                Row {
                    id: navSlotWrap
                    x: 14
                    anchors.verticalCenter: parent.verticalCenter
                    Slot { name: "site.nav" }
                }
            }
        }

        // Right: switcher, preferences, GitHub, CTA (desktop) or menu (phone).
        Row {
            id: rightBar
            x: parent.width - width - (shell.wide ? 12 : 6)
            anchors.verticalCenter: parent.verticalCenter
            spacing: 6

            Row {
                visible: shell.wide
                Layout.alignment: Align.VCenter
                Slot { name: "site.switcher" }
            }
            Rectangle {
                visible: shell.wide
                Layout.alignment: Align.VCenter
                width: 1
                height: 20
                fill: look.divider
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
            Row {
                visible: !shell.wide
                Layout.alignment: Align.VCenter
                Slot { name: "site.menu" }
            }
        }
    }

    // Page area: framed inside the 1 px outer border, between top bar and status line.
    Item {
        id: pageArea
        x: 1
        y: 1 + shell.topHeight
        width: Math.max(0, parent.width - 2)
        height: Math.max(0, parent.height - 2 - shell.topHeight - shell.statusHeight)
        Slot { name: "site.page" }
    }

    // Phone menu: sharp bordered overlay between top bar and status line.
    Rectangle {
        id: menu
        z: 2
        Accessible.role: Accessible.Section
        Accessible.name: t`Menu`
        x: 1
        y: 1 + shell.topHeight + (shell.menuOpen || shell.calm ? 0 : -10)
        width: Math.max(0, parent.width - 2)
        height: Math.max(0, parent.height - 2 - shell.topHeight - shell.statusHeight)
        visible: !shell.wide && (shell.menuOpen || opacity > 0)
        opacity: shell.menuOpen ? 1 : 0
        fill: look.canvas

        Behavior on opacity {
            NumberAnimation {
                duration: shell.calm ? 0 : (shell.menuOpen ? 180 : 100)
                easing.type: Easing.OutCubic
            }
        }
        Behavior on y {
            NumberAnimation {
                duration: shell.calm ? 0 : (shell.menuOpen ? 180 : 100)
                easing.type: Easing.OutCubic
            }
        }

        Loader {
            anchors.fill: parent
            active: shell.menuOpen || menu.opacity > 0
            component: Component {
                Flickable {
                    anchors.fill: parent
                    contentWidth: width
                    contentHeight: menuCol.implicitHeight + 40
                    clip: true

                    Column {
                        id: menuCol
                        x: 20
                        y: 18
                        width: parent.width - 40
                        spacing: 18

                        Text {
                            text: "// navigation"
                            color: look.textMuted
                            font.family: look.mono
                            font.size: 11
                        }
                        Column {
                            width: parent.width
                            Slot { name: "site.nav.large" }
                        }
                        Rectangle {
                            width: parent.width
                            height: 1
                            fill: look.divider
                        }
                        Text {
                            text: "// session"
                            color: look.textMuted
                            font.family: look.mono
                            font.size: 11
                        }
                        Row {
                            Slot { name: "site.switcher" }
                        }
                        Row {
                            spacing: 8
                            Slot { name: "site.preferences" }
                            Slot { name: "site.github" }
                        }
                        Row {
                            Slot { name: "site.cta" }
                        }
                    }
                }
            }
        }
    }

    // Bottom status line: mode block, route, title, 16-colour chip, hydration ms, scroll %.
    Rectangle {
        id: statusBar
        z: 3
        x: 1
        y: parent.height - 1 - shell.statusHeight
        width: Math.max(0, parent.width - 2)
        height: shell.statusHeight
        fill: look.stage
        Accessible.role: Accessible.Section
        Accessible.name: t`Status`

        Rectangle {
            width: parent.width
            height: 1
            fill: look.stageEdge
        }

        // Left status blocks: mode, route, page title.
        Row {
            id: statusLeft
            y: 1
            height: parent.height - 1
            spacing: 0

            // Solid mode block.
            Rectangle {
                width: modeLabel.implicitWidth + 20
                height: parent.height
                fill: shell.menuOpen ? look.accent3 : look.accent

                Text {
                    id: modeLabel
                    anchors.centerIn: parent
                    text: shell.menuOpen ? "MENU" : "NORMAL"
                    color: look.textOnAccent
                    font.family: look.mono
                    font.size: 11
                    font.weight: Font.Bold
                    font.letterSpacing: 0.8
                }
            }

            // Route block.
            Rectangle {
                width: Math.min(routeLabel.implicitWidth + 20, shell.wide ? 220 : Math.max(80, statusBar.width - 150))
                height: parent.height
                fill: look.surfaceRaised

                Text {
                    id: routeLabel
                    anchors.verticalCenter: parent.verticalCenter
                    x: 10
                    width: parent.width - 20
                    elide: Text.ElideRight
                    text: shell.promptPath
                    color: look.link
                    font.family: look.mono
                    font.size: 11
                    font.weight: Font.DemiBold
                }
                Rectangle {
                    x: parent.width - 1
                    width: 1
                    height: parent.height
                    fill: look.divider
                }
            }

            // Page title (desktop only).
            Item {
                visible: shell.wide && shell.routeTitle.length > 0
                width: titleStatus.implicitWidth + 20
                height: parent.height

                Text {
                    id: titleStatus
                    anchors.centerIn: parent
                    text: shell.routeTitle
                    color: look.textMuted
                    font.family: look.mono
                    font.size: 11
                }
            }
        }

        // Right status blocks: 16-colour chip, hydration time, scroll percentage.
        Row {
            id: statusRight
            x: parent.width - width
            y: 1
            height: parent.height - 1
            spacing: 0

            // 16-colour palette chip (8x2 grid, desktop only).
            Item {
                visible: shell.wide
                width: swatchChip.width + 16
                height: parent.height

                Rectangle {
                    id: swatchChip
                    anchors.centerIn: parent
                    width: 8 * 7 + 7 * 1 + 6
                    height: 2 * 7 + 1 + 6
                    fill: look.canvas
                    border.width: 1
                    border.color: look.divider

                    Repeater {
                        model: shell.swatches

                        Rectangle {
                            required property color modelData
                            required property int index
                            x: 3 + (index % 8) * 8
                            y: 3 + Math.floor(index / 8) * 8
                            width: 7
                            height: 7
                            fill: modelData
                        }
                    }
                }
            }

            // Divider before hydration readout.
            Rectangle {
                visible: shell.wide
                width: 1
                height: parent.height
                fill: look.divider
            }

            // Hydration timing readout.
            Item {
                visible: shell.wide
                width: hydrateText.implicitWidth + 20
                height: parent.height

                Text {
                    id: hydrateText
                    anchors.centerIn: parent
                    text: shell.hydratedMs >= 0 ? ("hydrated in " + shell.hydratedMs + " ms") : "prerendered"
                    color: look.accent2Text
                    font.family: look.mono
                    font.size: 11
                }
            }

            // Scroll percentage block with top micro-progress edge.
            Rectangle {
                width: Math.max(54, scrollText.implicitWidth + 20)
                height: parent.height
                fill: look.surfaceRaised

                Rectangle {
                    width: 1
                    height: parent.height
                    fill: look.divider
                }
                Rectangle {
                    x: 1
                    width: Math.round((parent.width - 1) * (shell.scrollPct / 100))
                    height: 2
                    fill: look.accent
                }
                Text {
                    id: scrollText
                    anchors.centerIn: parent
                    text: shell.scrollPct + "%"
                    color: look.text
                    font.family: look.mono
                    font.size: 11
                    font.weight: Font.Bold
                }
            }
        }
    }
}
